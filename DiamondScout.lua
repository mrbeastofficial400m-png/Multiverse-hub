-- Diamond Scout | Multiverse-hub
-- Client-side visual scanner only: finds locally replicated objects by name
-- and highlights them. It does not teleport, fire remotes, or collect items.

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local parent = (gethui and gethui()) or CoreGui

local old = parent:FindFirstChild("DiamondScout")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "DiamondScout"
gui.ResetOnSpawn = false
gui.Parent = parent

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.fromOffset(290, 245)
main.Position = UDim2.new(0.5, -145, 0.5, -122)
main.BackgroundColor3 = Color3.fromRGB(22, 27, 39)
main.BorderSizePixel = 0
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)

local function button(text, size, pos, color, parentObject)
    local b = Instance.new("TextButton")
    b.Size = size
    b.Position = pos
    b.BackgroundColor3 = color
    b.TextColor3 = Color3.fromRGB(245, 249, 255)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 13
    b.Text = text
    b.BorderSizePixel = 0
    b.Parent = parentObject
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
    return b
end

local header = Instance.new("TextLabel")
header.Size = UDim2.new(1, -48, 0, 38)
header.Position = UDim2.fromOffset(12, 0)
header.BackgroundTransparency = 1
header.Text = "DIAMOND SCOUT"
header.TextColor3 = Color3.fromRGB(91, 220, 255)
header.Font = Enum.Font.GothamBold
header.TextSize = 16
header.TextXAlignment = Enum.TextXAlignment.Left
header.Parent = main

local collapse = button("—", UDim2.fromOffset(28, 25), UDim2.new(1, -36, 0, 7), Color3.fromRGB(55, 65, 85), main)
local scan = button("SCAN", UDim2.new(1, -24, 0, 36), UDim2.fromOffset(12, 43), Color3.fromRGB(0, 135, 190), main)
local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -24, 0, 25)
status.Position = UDim2.fromOffset(12, 83)
status.BackgroundTransparency = 1
status.Text = "Ready — press SCAN"
status.TextColor3 = Color3.fromRGB(195, 207, 225)
status.Font = Enum.Font.Gotham
status.TextSize = 11
status.TextXAlignment = Enum.TextXAlignment.Left
status.Parent = main

local list = Instance.new("ScrollingFrame")
list.Position = UDim2.fromOffset(12, 111)
list.Size = UDim2.new(1, -24, 1, -123)
list.BackgroundColor3 = Color3.fromRGB(31, 38, 53)
list.BorderSizePixel = 0
list.ScrollBarThickness = 4
list.CanvasSize = UDim2.new()
list.Parent = main
Instance.new("UICorner", list).CornerRadius = UDim.new(0, 8)
local layout = Instance.new("UIListLayout", list)
layout.Padding = UDim.new(0, 4)

local mini = button("💎 SCOUT", UDim2.fromOffset(112, 34), UDim2.new(0, 18, 0.5, 0), Color3.fromRGB(0, 115, 165), gui)
mini.Visible = false

local highlights = {}
local function clear()
    for _, h in ipairs(highlights) do
        if h and h.Parent then h:Destroy() end
    end
    table.clear(highlights)
    for _, item in ipairs(list:GetChildren()) do
        if item:IsA("TextLabel") then item:Destroy() end
    end
end

local function isCandidate(obj)
    local n = obj.Name:lower()
    return n:find("diamond", 1, true)
        or n:find("gem", 1, true)
        or n:find("crystal", 1, true)
        or n:find("алмаз", 1, true)
end

local function scanWorld()
    clear()
    scan.Text = "SCANNING..."
    status.Text = "Checking replicated objects..."
    task.spawn(function()
        local found = 0
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("BasePart") and isCandidate(obj) then
                found += 1
                local h = Instance.new("Highlight")
                h.Adornee = obj
                h.FillColor = Color3.fromRGB(0, 220, 255)
                h.OutlineColor = Color3.fromRGB(255, 255, 255)
                h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                h.Parent = gui
                table.insert(highlights, h)

                local row = Instance.new("TextLabel")
                row.Size = UDim2.new(1, -8, 0, 30)
                row.BackgroundColor3 = Color3.fromRGB(43, 53, 72)
                row.TextColor3 = Color3.fromRGB(225, 240, 255)
                row.Font = Enum.Font.Gotham
                row.TextSize = 10
                row.TextXAlignment = Enum.TextXAlignment.Left
                row.Text = string.format("  %02d  %s  (%.0f, %.0f, %.0f)", found, obj.Name, obj.Position.X, obj.Position.Y, obj.Position.Z)
                row.Parent = list
            end
        end
        list.CanvasSize = UDim2.fromOffset(0, found * 34)
        status.Text = found > 0 and ("Found candidates: " .. found) or "No matching names found"
        scan.Text = "SCAN AGAIN"
    end)
end

scan.MouseButton1Click:Connect(scanWorld)
collapse.MouseButton1Click:Connect(function()
    main.Visible = false
    mini.Visible = true
end)
mini.MouseButton1Click:Connect(function()
    mini.Visible = false
    main.Visible = true
end)

-- Drag the window using the title area.
local dragging, dragInput, dragStart, startPos
header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)
