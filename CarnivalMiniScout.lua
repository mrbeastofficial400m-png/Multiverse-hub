-- CarnivalMiniScout.lua
-- Small read-only GUI for inspecting the Carnival minigame model.
-- Does not fire remotes, shoot, move the player, or modify game objects.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer

local old
local function getParent()
    if type(gethui) == "function" then
        local ok, hui = pcall(gethui)
        if ok and hui then return hui end
    end
    return player:WaitForChild("PlayerGui")
end

local parent = getParent()
pcall(function()
    old = parent:FindFirstChild("CarnivalMiniScout")
    if old then old:Destroy() end
end)

local gui = Instance.new("ScreenGui")
gui.Name = "CarnivalMiniScout"
gui.ResetOnSpawn = false
gui.DisplayOrder = 9999
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = parent

local frame = Instance.new("Frame")
frame.Name = "Main"
frame.Size = UDim2.fromOffset(390, 285)
frame.Position = UDim2.new(0.5, -195, 0.5, -142)
frame.BackgroundColor3 = Color3.fromRGB(25, 28, 36)
frame.BorderSizePixel = 0
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 9)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -42, 0, 30)
title.Position = UDim2.fromOffset(10, 4)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.Text = "CARNIVAL MINI SCOUT"
title.TextColor3 = Color3.fromRGB(255,255,255)
title.TextSize = 14
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = frame

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(28, 26)
close.Position = UDim2.new(1, -34, 0, 5)
close.Text = "X"
close.Font = Enum.Font.GothamBold
close.TextSize = 13
close.TextColor3 = Color3.new(1,1,1)
close.BackgroundColor3 = Color3.fromRGB(170, 55, 55)
close.Parent = frame
Instance.new("UICorner", close).CornerRadius = UDim.new(0, 6)
close.MouseButton1Click:Connect(function() gui:Destroy() end)

local scan = Instance.new("TextButton")
scan.Size = UDim2.fromOffset(170, 32)
scan.Position = UDim2.fromOffset(10, 38)
scan.Text = "SCAN CARNIVAL"
scan.Font = Enum.Font.GothamBold
scan.TextSize = 12
scan.TextColor3 = Color3.new(1,1,1)
scan.BackgroundColor3 = Color3.fromRGB(45, 115, 190)
scan.Parent = frame
Instance.new("UICorner", scan).CornerRadius = UDim.new(0, 6)

local copy = Instance.new("TextButton")
copy.Size = UDim2.fromOffset(190, 32)
copy.Position = UDim2.fromOffset(190, 38)
copy.Text = "COPY REPORT"
copy.Font = Enum.Font.GothamBold
copy.TextSize = 12
copy.TextColor3 = Color3.new(1,1,1)
copy.BackgroundColor3 = Color3.fromRGB(35, 145, 95)
copy.Parent = frame
Instance.new("UICorner", copy).CornerRadius = UDim.new(0, 6)

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -20, 0, 20)
status.Position = UDim2.fromOffset(10, 73)
status.BackgroundTransparency = 1
status.Font = Enum.Font.Gotham
status.Text = "Press SCAN CARNIVAL while the round is active."
status.TextColor3 = Color3.fromRGB(205, 210, 220)
status.TextSize = 10
status.TextXAlignment = Enum.TextXAlignment.Left
status.Parent = frame

local output = Instance.new("TextBox")
output.Size = UDim2.new(1, -20, 1, -105)
output.Position = UDim2.fromOffset(10, 96)
output.BackgroundColor3 = Color3.fromRGB(14, 17, 23)
output.BorderSizePixel = 0
output.ClearTextOnFocus = false
output.MultiLine = true
output.TextWrapped = false
output.TextXAlignment = Enum.TextXAlignment.Left
output.TextYAlignment = Enum.TextYAlignment.Top
output.Font = Enum.Font.Code
output.TextSize = 11
output.TextColor3 = Color3.fromRGB(225, 230, 238)
output.Text = "No report yet."
output.Parent = frame
Instance.new("UICorner", output).CornerRadius = UDim.new(0, 6)

local report = ""
local function scanNow()
    local lines = {
        "CARNIVAL TARGET REPORT",
        "Place: " .. tostring(game.PlaceId) .. " | " .. game.Name,
        "Scope: Workspace.Areas.Area14.Props.CarnivalMinigame",
        "Read-only scan; no remotes are called.",
        ""
    }

    local areas = workspace:FindFirstChild("Areas")
    local area14 = areas and areas:FindFirstChild("Area14")
    local props = area14 and area14:FindFirstChild("Props")
    local root = props and props:FindFirstChild("CarnivalMinigame")

    if not root then
        table.insert(lines, "CarnivalMinigame model not found at expected path.")
        table.insert(lines, "Check that the minigame area is loaded, then scan again.")
    else
        table.insert(lines, "Model: " .. root:GetFullName())
        local count = 0
        for _, obj in ipairs(root:GetDescendants()) do
            count += 1
            if count <= 180 then
                local line = string.format("%03d | %s | %s", count, obj.ClassName, obj:GetFullName())
                if obj:IsA("BasePart") then
                    local p = obj.Position
                    line ..= string.format(" | Pos %.1f, %.1f, %.1f", p.X, p.Y, p.Z)
                    line ..= string.format(" | Size %.1f, %.1f, %.1f", obj.Size.X, obj.Size.Y, obj.Size.Z)
                elseif obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") then
                    line ..= " | REMOTE (not invoked)"
                elseif obj:IsA("Script") or obj:IsA("LocalScript") or obj:IsA("ModuleScript") then
                    line ..= " | SCRIPT (not executed)"
                end
                table.insert(lines, line)
            end
        end
        table.insert(lines, "")
        table.insert(lines, "Descendants: " .. tostring(count) .. " (showing max 180)")
    end

    -- Include only carnival-named objects under ReplicatedStorage, not a world-wide scan.
    table.insert(lines, "")
    table.insert(lines, "== ReplicatedStorage carnival-named descendants ==")
    local matches = 0
    for _, obj in ipairs(ReplicatedStorage:GetDescendants()) do
        if string.find(string.lower(obj.Name), "carnival", 1, true) then
            matches += 1
            if matches <= 50 then
                table.insert(lines, obj.ClassName .. " | " .. obj:GetFullName())
            end
        end
    end
    table.insert(lines, "Matches: " .. tostring(matches) .. " (showing max 50)")

    report = table.concat(lines, "\n")
    output.Text = report
    status.Text = "Scan complete. Press COPY REPORT."
end

scan.MouseButton1Click:Connect(function()
    scan.Text = "SCANNING..."
    scanNow()
    scan.Text = "SCAN CARNIVAL"
end)

copy.MouseButton1Click:Connect(function()
    if report == "" then
        status.Text = "Scan first, then press COPY REPORT."
        return
    end
    local clipboard = setclipboard or toclipboard or (syn and syn.write_clipboard)
    if type(clipboard) == "function" then
        local ok = pcall(clipboard, report)
        if ok then
            status.Text = "COPIED! Paste the report here."
            return
        end
    end
    output:CaptureFocus()
    output.CursorPosition = #output.Text + 1
    output.SelectionStart = 1
    status.Text = "Clipboard API unavailable: report focused. Select all and copy manually."
end)

-- Make the compact window draggable.
local UserInputService = game:GetService("UserInputService")
local dragging, dragInput, dragStart, startPos
title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = frame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
title.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and input == dragInput then
        local delta = input.Position - dragStart
        frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

scanNow()
