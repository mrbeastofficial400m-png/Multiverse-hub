-- DiamondScout.lua | Mobile object inspector
-- Client-side inspection of locally replicated objects only.
-- Does not intercept RemoteEvent traffic, invoke remotes, teleport, or collect items.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local player = Players.LocalPlayer
local guiParent = player:WaitForChild("PlayerGui")

local old = guiParent:FindFirstChild("DiamondScout")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "DiamondScout"
gui.ResetOnSpawn = false
gui.Parent = guiParent

local function make(class, props, parent)
    local o = Instance.new(class)
    for k,v in pairs(props) do o[k] = v end
    o.Parent = parent
    return o
end

local panel = make("Frame", {
    Size=UDim2.fromOffset(310,390), Position=UDim2.new(0,10,0.22,0),
    BackgroundColor3=Color3.fromRGB(18,23,34), BorderSizePixel=0
},gui)
Instance.new("UICorner",panel).CornerRadius=UDim.new(0,12)
local edge=Instance.new("UIStroke",panel); edge.Color=Color3.fromRGB(45,170,225); edge.Thickness=1.5

local header=make("TextLabel",{
    Size=UDim2.new(1,-90,0,38),Position=UDim2.fromOffset(10,4),
    BackgroundTransparency=1,Text="SCOUT // OBJECT REPORT",TextColor3=Color3.new(1,1,1),
    TextSize=14,Font=Enum.Font.GothamBold,TextXAlignment=Enum.TextXAlignment.Left
},panel)
local minimize=make("TextButton",{
    Size=UDim2.fromOffset(32,30),Position=UDim2.new(1,-74,0,7),
    Text="—",TextSize=20,BackgroundColor3=Color3.fromRGB(65,75,95),
    TextColor3=Color3.new(1,1,1),BorderSizePixel=0
},panel)
local close=make("TextButton",{
    Size=UDim2.fromOffset(32,30),Position=UDim2.new(1,-38,0,7),
    Text="×",TextSize=20,BackgroundColor3=Color3.fromRGB(145,55,65),
    TextColor3=Color3.new(1,1,1),BorderSizePixel=0
},panel)

local scan=make("TextButton",{
    Size=UDim2.new(0.5,-16,0,42),Position=UDim2.fromOffset(10,46),
    Text="SCAN",TextSize=16,Font=Enum.Font.GothamBold,
    BackgroundColor3=Color3.fromRGB(20,125,200),TextColor3=Color3.new(1,1,1),BorderSizePixel=0
},panel)
local copy=make("TextButton",{
    Size=UDim2.new(0.5,-16,0,42),Position=UDim2.new(0.5,6,0,46),
    Text="COPY ALL",TextSize=15,Font=Enum.Font.GothamBold,
    BackgroundColor3=Color3.fromRGB(35,145,100),TextColor3=Color3.new(1,1,1),BorderSizePixel=0
},panel)
local status=make("TextLabel",{
    Size=UDim2.new(1,-20,0,24),Position=UDim2.fromOffset(10,91),
    BackgroundTransparency=1,Text="Нажми SCAN после входа в раунд",
    TextColor3=Color3.fromRGB(185,205,225),TextSize=11,Font=Enum.Font.Gotham,
    TextXAlignment=Enum.TextXAlignment.Left
},panel)
local log=make("TextBox",{
    Size=UDim2.new(1,-20,1,-125),Position=UDim2.fromOffset(10,117),
    BackgroundColor3=Color3.fromRGB(9,13,21),BorderSizePixel=0,
    TextColor3=Color3.fromRGB(220,235,245),TextSize=11,Font=Enum.Font.Code,
    TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,
    TextWrapped=false,MultiLine=true,ClearTextOnFocus=false,
    Text="Отчёт появится здесь. Нажми SCAN."
},panel)
Instance.new("UICorner",log).CornerRadius=UDim.new(0,8)
local pad=Instance.new("UIPadding",log)
pad.PaddingTop=UDim.new(0,7); pad.PaddingLeft=UDim.new(0,7)
for _,b in ipairs({minimize,close,scan,copy}) do Instance.new("UICorner",b).CornerRadius=UDim.new(0,8) end

local keywords={"gem","diamond","crystal","jewel","loot","pickup","collect","алмаз","кристалл"}
local highlights={}
local lastReport=""
local function clearHighlights()
    for _,h in ipairs(highlights) do if h and h.Parent then h:Destroy() end end
    table.clear(highlights)
end
local function relevant(inst)
    local function hit(s)
        s=string.lower(tostring(s))
        for _,w in ipairs(keywords) do if string.find(s,w,1,true) then return true end end
        return false
    end
    if hit(inst.Name) then return true end
    for k,v in pairs(inst:GetAttributes()) do
        if hit(k) or (type(v)=="string" and hit(v)) then return true end
    end
    return false
end
local function getPos(inst)
    if inst:IsA("BasePart") then return inst.Position end
    if inst:IsA("Model") then
        local ok,cf=pcall(function() return inst:GetPivot() end)
        if ok then return cf.Position end
    end
end
local function fmtPos(p)
    if not p then return "position unavailable" end
    return string.format("(%.2f, %.2f, %.2f)",p.X,p.Y,p.Z)
end
local function inspectRoot(root, rootName, lines, seen)
    table.insert(lines,"\n=== "..rootName.." ===")
    local count=0
    for _,inst in ipairs(root:GetDescendants()) do
        if relevant(inst) and not seen[inst] then
            seen[inst]=true
            count=count+1
            local p=getPos(inst)
            table.insert(lines,string.format("\n[%d] %s <%s>\nPath: %s\nPosition: %s",
                count,inst.Name,inst.ClassName,inst:GetFullName(),fmtPos(p)))
            local attrs=inst:GetAttributes()
            for k,v in pairs(attrs) do
                table.insert(lines,string.format("  Attribute %s = %s",tostring(k),tostring(v)))
            end
            local tags={}
            pcall(function() tags=CollectionService:GetTags(inst) end)
            if #tags>0 then table.insert(lines,"  Tags: "..table.concat(tags,", ")) end
            if inst:IsA("BasePart") or inst:IsA("Model") then
                local h=Instance.new("Highlight")
                h.Adornee=inst; h.FillColor=Color3.fromRGB(0,220,255)
                h.OutlineColor=Color3.new(1,1,1); h.FillTransparency=0.45
                h.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop; h.Parent=gui
                table.insert(highlights,h)
            end
        end
    end
    table.insert(lines,"Matches in "..rootName..": "..count)
end
local function doScan()
    clearHighlights()
    local lines={
        "DIAMOND SCOUT REPORT",
        "Place: "..game.Name.." | JobId: "..tostring(game.JobId),
        "Time: "..os.date("!%Y-%m-%d %H:%M:%S UTC"),
        "This is a client-visible object scan; not a server or RemoteEvent traffic log."
    }
    local seen={}
    inspectRoot(Workspace,"WORKSPACE",lines,seen)
    inspectRoot(ReplicatedStorage,"REPLICATED_STORAGE",lines,seen)
    local total=0
    for inst in pairs(seen) do total=total+1 end
    table.insert(lines,1,"Matched instances total: "..total)
    lastReport=table.concat(lines,"\n")
    log.Text=lastReport
    status.Text="Отчёт готов • совпадений: "..total
end

scan.Activated:Connect(function()
    scan.Text="SCANNING..."
    task.spawn(function()
        local ok,err=pcall(doScan)
        if not ok then status.Text="Ошибка сканирования"; log.Text=tostring(err) end
        scan.Text="SCAN"
    end)
end)
copy.Activated:Connect(function()
    local ok=false
    if type(setclipboard)=="function" then ok=pcall(setclipboard,log.Text)
    elseif type(toclipboard)=="function" then ok=pcall(toclipboard,log.Text) end
    if ok then
        status.Text="Скопировано! Вставь отчёт сюда."
    else
        status.Text="Буфер недоступен: удерживай текст отчёта и выбери Копировать."
        log:CaptureFocus()
    end
end)

local folded=false
minimize.Activated:Connect(function()
    folded=not folded
    scan.Visible=not folded; copy.Visible=not folded; status.Visible=not folded; log.Visible=not folded
    panel.Size=folded and UDim2.fromOffset(190,42) or UDim2.fromOffset(310,390)
    header.Text=folded and "SCOUT" or "SCOUT // OBJECT REPORT"
    minimize.Text=folded and "+" or "—"
end)
close.Activated:Connect(function() clearHighlights(); gui:Destroy() end)

-- Drag panel by title bar (touch or mouse)
local dragging=false
local dragInput,dragOrigin,panelOrigin
header.InputBegan:Connect(function(input)
    if input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseButton1 then
        dragging=true; dragOrigin=input.Position; panelOrigin=panel.Position
    end
end)
header.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseMovement) then
        local d=input.Position-dragOrigin
        panel.Position=UDim2.new(panelOrigin.X.Scale,panelOrigin.X.Offset+d.X,panelOrigin.Y.Scale,panelOrigin.Y.Offset+d.Y)
    end
end)
header.InputEnded:Connect(function(input)
    if input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseButton1 then dragging=false end
end)
