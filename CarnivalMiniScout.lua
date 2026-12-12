-- CarnivalMiniScout.lua | read-only local inspector
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local player = Players.LocalPlayer
local parent
if type(gethui) == "function" then
    local ok, hui = pcall(gethui)
    if ok then parent = hui end
end
parent = parent or player:WaitForChild("PlayerGui")
local old = parent:FindFirstChild("CarnivalMiniScout")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "CarnivalMiniScout"
gui.ResetOnSpawn = false
gui.DisplayOrder = 99999
gui.Parent = parent

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(360, 260)
frame.Position = UDim2.new(0.5, -180, 0.5, -130)
frame.BackgroundColor3 = Color3.fromRGB(25, 28, 36)
frame.BorderSizePixel = 0
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)

local function makeButton(text, x, w, color)
    local b = Instance.new("TextButton")
    b.Size = UDim2.fromOffset(w, 32)
    b.Position = UDim2.fromOffset(x, 38)
    b.Text = text
    b.Font = Enum.Font.GothamBold
    b.TextSize = 12
    b.TextColor3 = Color3.new(1,1,1)
    b.BackgroundColor3 = color
    b.Parent = frame
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    return b
end

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -45, 0, 30)
title.Position = UDim2.fromOffset(10, 4)
title.BackgroundTransparency = 1
title.Text = "CARNIVAL MINI SCOUT"
title.TextColor3 = Color3.new(1,1,1)
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = frame

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(28, 26)
close.Position = UDim2.new(1, -34, 0, 5)
close.Text = "X"
close.TextColor3 = Color3.new(1,1,1)
close.BackgroundColor3 = Color3.fromRGB(170,55,55)
close.Parent = frame
close.MouseButton1Click:Connect(function() gui:Destroy() end)

local scan = makeButton("SCAN NEARBY", 10, 155, Color3.fromRGB(45,115,190))
local copy = makeButton("COPY REPORT", 175, 175, Color3.fromRGB(35,145,95))

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -20, 0, 20)
status.Position = UDim2.fromOffset(10, 73)
status.BackgroundTransparency = 1
status.Text = "Scan during the active round."
status.TextColor3 = Color3.fromRGB(210,215,225)
status.Font = Enum.Font.Gotham
status.TextSize = 10
status.TextXAlignment = Enum.TextXAlignment.Left
status.Parent = frame

local output = Instance.new("TextBox")
output.Size = UDim2.new(1, -20, 1, -105)
output.Position = UDim2.fromOffset(10, 96)
output.BackgroundColor3 = Color3.fromRGB(14,17,23)
output.BorderSizePixel = 0
output.ClearTextOnFocus = false
output.MultiLine = true
output.TextWrapped = false
output.TextXAlignment = Enum.TextXAlignment.Left
output.TextYAlignment = Enum.TextYAlignment.Top
output.Font = Enum.Font.Code
output.TextSize = 10
output.TextColor3 = Color3.fromRGB(230,232,238)
output.Text = "Press SCAN NEARBY."
output.Parent = frame
Instance.new("UICorner", output).CornerRadius = UDim.new(0, 6)

local report = ""
local center = Vector3.new(-1742.3, 29.8, -146.9)
local keys = {"balloon","ball","target","duck","bottle","can","plate","clown","dart","projectile","cannon","launcher","carnival","shoot","aim","gun","pop","ring"}

local function scanNow()
    local lines = {
        "CARNIVAL TARGET REPORT",
        "SCOUT BUILD: CARNIVAL-NEARBY-03",
        "Place: " .. tostring(game.PlaceId) .. " | " .. game.Name,
        "Center: Area14 CarnivalMinigame (-1742.3, 29.8, -146.9)",
        "Read-only scan. No remotes invoked and no modules executed.",
        "",
        "== Workspace objects within 220 studs or matching target names =="
    }
    local found, seen = 0, {}
    for _, obj in ipairs(workspace:GetDescendants()) do
        local low = string.lower(obj.Name)
        local named = false
        for _, key in ipairs(keys) do
            if string.find(low, key, 1, true) then named = true break end
        end
        local part = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart")
        local dist
        if part then dist = (part.Position - center).Magnitude end
        if named or (dist and dist <= 220) then
            local path = obj:GetFullName()
            if not seen[path] then
                seen[path] = true
                found += 1
                if found <= 140 then
                    local line = string.format("%03d | %s | %s", found, obj.ClassName, path)
                    if part then
                        local p = part.Position
                        line ..= string.format(" | Pos %.1f, %.1f, %.1f | Dist %.1f", p.X,p.Y,p.Z,dist or 0)
                    end
                    if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") then
                        line ..= " | REMOTE (not called)"
                    elseif obj:IsA("Script") or obj:IsA("LocalScript") or obj:IsA("ModuleScript") then
                        line ..= " | SCRIPT (not run)"
                    end
                    table.insert(lines, line)
                end
            end
        end
    end
    table.insert(lines, "")
    table.insert(lines, "Matches: " .. found .. " (showing max 140)")
    table.insert(lines, "")
    table.insert(lines, "== Carnival server object names only ==")
    local rs = game:GetService("ReplicatedStorage")
    for _, path in ipairs({
        "Server.Functions.RequestCarnival",
        "Server.Modules.CarnivalConfig",
        "Server.Events.NotifyCarnival"
    }) do
        local node = rs
        for part in string.gmatch(path, "[^%.]+") do node = node and node:FindFirstChild(part) end
        table.insert(lines, path .. " | " .. (node and node.ClassName or "not found"))
    end
    report = table.concat(lines, "\n")
    output.Text = report
    status.Text = "Done: " .. found .. " matches. Press COPY REPORT."
end

scan.MouseButton1Click:Connect(function()
    scan.Text = "SCANNING..."
    status.Text = "Scanning Workspace around Carnival..."
    output.Text = "Building fresh report..."
    report = ""
    task.wait()
    scanNow()
    scan.Text = "SCAN NEARBY"
end)

copy.MouseButton1Click:Connect(function()
    if report == "" then status.Text = "Scan first."; return end
    local clip = setclipboard or toclipboard or (syn and syn.write_clipboard)
    if type(clip) == "function" then
        local ok = pcall(clip, report)
        if ok then status.Text = "COPIED BUILD 03! Paste the report here."; return end
    end
    output:CaptureFocus()
    output.CursorPosition = #output.Text + 1
    output.SelectionStart = 1
    status.Text = "Clipboard unsupported: select the focused report and copy."
end)

local dragging, dragInput, dragStart, startPos
title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging, dragStart, startPos = true, input.Position, frame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
title.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then dragInput = input end
end)
UIS.InputChanged:Connect(function(input)
    if dragging and input == dragInput then
        local d = input.Position - dragStart
        frame.Position = UDim2.new(startPos.X.Scale,startPos.X.Offset+d.X,startPos.Y.Scale,startPos.Y.Offset+d.Y)
    end
end)

scanNow()
