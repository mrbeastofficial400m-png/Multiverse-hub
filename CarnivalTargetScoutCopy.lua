-- CarnivalTargetScoutCopy.lua
-- Read-only GUI inspector for a mouse-aim Carnival minigame.
-- Does not fire, collect, or invoke remotes.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CoreGui = game:GetService("CoreGui")
local player = Players.LocalPlayer

local function getParent()
    local ok, hui = pcall(function() return gethui and gethui() end)
    if ok and hui then return hui end
    return player:WaitForChild("PlayerGui")
end

local parent = getParent()
pcall(function()
    local old = parent:FindFirstChild("CarnivalTargetScoutCopy")
    if old then old:Destroy() end
end)

local gui = Instance.new("ScreenGui")
gui.Name = "CarnivalTargetScoutCopy"
gui.ResetOnSpawn = false
gui.DisplayOrder = 100000
gui.Parent = parent

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(570, 420)
frame.Position = UDim2.new(0.5, -285, 0.5, -210)
frame.BackgroundColor3 = Color3.fromRGB(25, 28, 37)
frame.BorderSizePixel = 0
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -50, 0, 38)
title.Position = UDim2.fromOffset(12, 4)
title.BackgroundTransparency = 1
title.Text = "CARNIVAL TARGET SCOUT"
title.TextColor3 = Color3.fromRGB(255, 205, 75)
title.Font = Enum.Font.GothamBold
title.TextSize = 18
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = frame

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(34, 30)
close.Position = UDim2.new(1, -42, 0, 8)
close.Text = "X"
close.Font = Enum.Font.GothamBold
close.TextSize = 16
close.TextColor3 = Color3.new(1,1,1)
close.BackgroundColor3 = Color3.fromRGB(160, 55, 60)
close.Parent = frame
close.MouseButton1Click:Connect(function() gui:Destroy() end)

local scan = Instance.new("TextButton")
scan.Size = UDim2.fromOffset(150, 36)
scan.Position = UDim2.fromOffset(12, 46)
scan.Text = "SCAN TARGETS"
scan.Font = Enum.Font.GothamBold
scan.TextSize = 13
scan.TextColor3 = Color3.new(1,1,1)
scan.BackgroundColor3 = Color3.fromRGB(45, 125, 85)
scan.Parent = frame

local copy = Instance.new("TextButton")
copy.Size = UDim2.new(1, -24, 0, 42)
copy.Position = UDim2.new(0, 12, 1, -50)
copy.Text = "COPY REPORT TEXT"
copy.Font = Enum.Font.GothamBold
copy.TextSize = 12
copy.TextColor3 = Color3.new(1,1,1)
copy.BackgroundColor3 = Color3.fromRGB(35, 115, 210)
copy.BorderSizePixel = 0
copy.Visible = true
copy.ZIndex = 5
copy.Parent = frame
Instance.new("UICorner", copy).CornerRadius = UDim.new(0, 6)

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -175, 0, 32)
status.Position = UDim2.fromOffset(168, 46)
status.BackgroundTransparency = 1
status.Text = "GUI ready"
status.TextColor3 = Color3.fromRGB(210,215,225)
status.Font = Enum.Font.Gotham
status.TextSize = 12
status.TextXAlignment = Enum.TextXAlignment.Left
status.Parent = frame

local output = Instance.new("TextBox")
output.Size = UDim2.new(1, -24, 1, -194)
output.Position = UDim2.fromOffset(12, 84)
output.BackgroundColor3 = Color3.fromRGB(13, 16, 22)
output.TextColor3 = Color3.fromRGB(225, 230, 238)
output.Font = Enum.Font.Code
output.TextSize = 12
output.TextXAlignment = Enum.TextXAlignment.Left
output.TextYAlignment = Enum.TextYAlignment.Top
output.TextWrapped = false
output.MultiLine = true
output.ClearTextOnFocus = false
output.TextEditable = true
output.Text = "Press SCAN TARGETS while the Carnival minigame is active."
output.Parent = frame
Instance.new("UICorner", output).CornerRadius = UDim.new(0, 6)

local function posOf(obj)
    local ok, s = pcall(function()
        local p
        if obj:IsA("BasePart") then p = obj.Position
        elseif obj:IsA("Model") then p = obj:GetPivot().Position end
        if p then return string.format(" (%.1f, %.1f, %.1f)", p.X,p.Y,p.Z) end
        return ""
    end)
    return ok and s or ""
end

local function scanWorld()
    status.Text = "Scanning workspace..."
    local lines = {}
    local function add(s) if #lines < 230 then table.insert(lines,s) end end
    add("CARNIVAL TARGET REPORT")
    add("Place: "..tostring(game.PlaceId).." | "..tostring(game.Name))
    add("Scan while the minigame/round is running.")
    add("")
    local terms = {"balloon","target","dart","cannon","cannonball","projectile","bullet",
        "pop","shoot","aim","crosshair","reticle","gun","launcher","prize","duck",
        "bottle","can","plate","clown","ring","throw"," carnival"}
    local total, shown = 0, 0
    local roots = {workspace, ReplicatedStorage}
    for _, root in ipairs(roots) do
        add("== "..root.Name.." likely objects ==")
        local ok, desc = pcall(function() return root:GetDescendants() end)
        if ok then
            for _, obj in ipairs(desc) do
                local n = string.lower(obj.Name)
                local path = string.lower(obj:GetFullName())
                local hit = false
                for _, term in ipairs(terms) do
                    term = string.gsub(term, "^%s+", "")
                    if string.find(n,term,1,true) or string.find(path,term,1,true) then hit=true break end
                end
                if hit then
                    total = total + 1
                    if shown < 170 then
                        shown = shown + 1
                        add(string.format("%03d | %s | %s%s",total,obj.ClassName,obj:GetFullName(),posOf(obj)))
                    end
                end
            end
        else
            add("Scan error: "..tostring(desc))
        end
        add("")
    end
    add("Total matches: "..total.." (shown up to 170)")
    add("")
    add("== Relevant top-level folders ==")
    for _, obj in ipairs(workspace:GetChildren()) do
        if obj:IsA("Folder") or obj:IsA("Model") then
            add(obj.Name.." ["..obj.ClassName.."]")
        end
    end
    output.Text = table.concat(lines,"\n")
    status.Text = "Scan complete | "..total.." matches"
end

scan.MouseButton1Click:Connect(function()
    local ok, err = pcall(scanWorld)
    if not ok then
        status.Text = "Scan error"
        output.Text = "Error: "..tostring(err)
    end
end)

copy.MouseButton1Click:Connect(function()
    local copied = false
    pcall(function()
        if setclipboard then
            setclipboard(output.Text)
            copied = true
        end
    end)
    if copied then
        status.Text = "Report copied!"
    else
        output:CaptureFocus()
        output.CursorPosition = 1
        status.Text = "Select text in report and copy manually"
    end
end)
print("[CarnivalTargetScoutCopy] GUI loaded")
