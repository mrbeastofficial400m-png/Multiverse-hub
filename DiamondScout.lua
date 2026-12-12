-- DiamondScout.lua | mobile-friendly, client-side visual scanner
-- Scans locally replicated Workspace objects by name/attributes. No teleport, remotes, or auto-collect.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local old = playerGui:FindFirstChild("DiamondScout")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "DiamondScout"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(290, 350)
frame.Position = UDim2.new(0, 12, 0.28, 0)
frame.BackgroundColor3 = Color3.fromRGB(20, 25, 36)
frame.BorderSizePixel = 0
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 12)
local outline = Instance.new("UIStroke", frame)
outline.Color = Color3.fromRGB(35, 175, 235)
outline.Thickness = 2

local function make(class, props, parent)
    local obj = Instance.new(class)
    for k,v in pairs(props) do obj[k] = v end
    obj.Parent = parent
    return obj
end

local title = make("TextLabel", {Size=UDim2.new(1,-90,0,40),Position=UDim2.fromOffset(10,3),BackgroundTransparency=1,Text="💎 DIAMOND SCOUT",TextColor3=Color3.new(1,1,1),TextSize=16,Font=Enum.Font.GothamBold,TextXAlignment=Enum.TextXAlignment.Left}, frame)
local mini = make("TextButton", {Size=UDim2.fromOffset(32,30),Position=UDim2.new(1,-76,0,7),Text="—",TextSize=20,BackgroundColor3=Color3.fromRGB(65,75,95),TextColor3=Color3.new(1,1,1),BorderSizePixel=0}, frame)
local quit = make("TextButton", {Size=UDim2.fromOffset(32,30),Position=UDim2.new(1,-38,0,7),Text="×",TextSize=20,BackgroundColor3=Color3.fromRGB(155,55,65),TextColor3=Color3.new(1,1,1),BorderSizePixel=0}, frame)
local scan = make("TextButton", {Size=UDim2.new(0.5,-16,0,44),Position=UDim2.fromOffset(10,48),Text="SCAN",TextSize=17,Font=Enum.Font.GothamBold,BackgroundColor3=Color3.fromRGB(20,130,205),TextColor3=Color3.new(1,1,1),BorderSizePixel=0}, frame)
local copy = make("TextButton", {Size=UDim2.new(0.5,-16,0,44),Position=UDim2.new(0.5,6,0,48),Text="COPY",TextSize=17,Font=Enum.Font.GothamBold,BackgroundColor3=Color3.fromRGB(35,145,100),TextColor3=Color3.new(1,1,1),BorderSizePixel=0}, frame)
local status = make("TextLabel", {Size=UDim2.new(1,-20,0,25),Position=UDim2.fromOffset(10,96),BackgroundTransparency=1,Text="Нажми SCAN в лабиринте",TextColor3=Color3.fromRGB(190,210,230),TextSize=12,Font=Enum.Font.Gotham,TextXAlignment=Enum.TextXAlignment.Left}, frame)
local output = make("TextBox", {Size=UDim2.new(1,-20,1,-132),Position=UDim2.fromOffset(10,123),BackgroundColor3=Color3.fromRGB(10,14,22),TextColor3=Color3.fromRGB(225,240,250),TextSize=12,Font=Enum.Font.Code,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=false,MultiLine=true,ClearTextOnFocus=false,Text="Результаты появятся здесь."}, frame)
Instance.new("UICorner", output).CornerRadius = UDim.new(0,8)
for _,b in ipairs({mini,quit,scan,copy}) do Instance.new("UICorner",b).CornerRadius=UDim.new(0,8) end
local padding=Instance.new("UIPadding",output)
padding.PaddingTop=UDim.new(0,8); padding.PaddingLeft=UDim.new(0,8)

local words={"diamond","gem","crystal","алмаз","бриллиант"}
local marks={}
local function clearMarks()
    for _,h in ipairs(marks) do if h.Parent then h:Destroy() end end
    table.clear(marks)
end
local function positionOf(o)
    if o:IsA("BasePart") then return o.Position end
    if o:IsA("Model") then local ok,cf=pcall(function() return o:GetPivot() end); if ok then return cf.Position end end
end
local function matches(o)
    local function hasWord(s)
        s=string.lower(tostring(s))
        for _,w in ipairs(words) do if string.find(s,w,1,true) then return true end end
        return false
    end
    if hasWord(o.Name) then return true end
    for _,v in pairs(o:GetAttributes()) do if type(v)=="string" and hasWord(v) then return true end end
    return false
end

local function doScan()
    clearMarks()
    local lines={}
    for _,o in ipairs(Workspace:GetDescendants()) do
        if (o:IsA("BasePart") or o:IsA("Model")) and matches(o) then
            local p=positionOf(o)
            if p then
                local h=Instance.new("Highlight")
                h.Adornee=o; h.FillColor=Color3.fromRGB(0,220,255)
                h.OutlineColor=Color3.new(1,1,1); h.FillTransparency=0.4
                h.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop; h.Parent=gui
                table.insert(marks,h)
                table.insert(lines,string.format("%d) %s\nX %.1f | Y %.1f | Z %.1f",#lines+1,o:GetFullName(),p.X,p.Y,p.Z))
            end
        end
    end
    if #lines==0 then
        output.Text="Ничего не найдено по ключевым словам. Возможно, объекты названы иначе или не видны клиенту."
    else
        output.Text=table.concat(lines,"\n\n")
    end
    status.Text="Найдено кандидатов: "..#lines
end

scan.Activated:Connect(function()
    scan.Text="..."
    local ok,err=pcall(doScan)
    if not ok then status.Text="Ошибка"; output.Text=tostring(err) end
    scan.Text="SCAN"
end)
copy.Activated:Connect(function()
    local ok=false
    if type(setclipboard)=="function" then ok=pcall(setclipboard,output.Text)
    elseif type(toclipboard)=="function" then ok=pcall(toclipboard,output.Text) end
    if ok then status.Text="Скопировано — вставь сюда в чат"
    else status.Text="Буфер недоступен: удерживай текст и выбери Копировать"; output:CaptureFocus() end
end)
local minimized=false
mini.Activated:Connect(function()
    minimized=not minimized
    scan.Visible=not minimized; copy.Visible=not minimized
    status.Visible=not minimized; output.Visible=not minimized
    frame.Size=minimized and UDim2.fromOffset(180,42) or UDim2.fromOffset(290,350)
    title.Text=minimized and "💎 SCOUT" or "💎 DIAMOND SCOUT"
    mini.Text=minimized and "+" or "—"
end)
quit.Activated:Connect(function() clearMarks(); gui:Destroy() end)

-- Drag the panel by holding its title.
local dragging=false
local startInput,startPos
title.InputBegan:Connect(function(input)
    if input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseButton1 then
        dragging=true; startInput=input.Position; startPos=frame.Position
    end
end)
title.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseMovement) then
        local d=input.Position-startInput
        frame.Position=UDim2.new(startPos.X.Scale,startPos.X.Offset+d.X,startPos.Y.Scale,startPos.Y.Offset+d.Y)
    end
end)
title.InputEnded:Connect(function(input)
    if input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseButton1 then dragging=false end
end)
