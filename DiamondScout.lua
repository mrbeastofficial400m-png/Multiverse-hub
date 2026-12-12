-- DiamondScout.lua | Live Corn Maze gem tracker
-- Client-side tracking and navigation markers only.
-- Does not invoke remotes, teleport, or automate server-side collection.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local old = playerGui:FindFirstChild("DiamondScout")
if old then old:Destroy() end

local root = Workspace:FindFirstChild("CornMazeLocal")
if not root then
    warn("[DiamondScout] Workspace.CornMazeLocal not found yet; waiting...")
    root = Workspace:WaitForChild("CornMazeLocal", 30)
end
if not root then
    warn("[DiamondScout] CornMazeLocal did not appear.")
    return
end

local gui = Instance.new("ScreenGui")
gui.Name = "DiamondScout"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local panel = Instance.new("Frame")
panel.Size = UDim2.fromOffset(290, 142)
panel.Position = UDim2.new(0, 12, 0.22, 0)
panel.BackgroundColor3 = Color3.fromRGB(18, 23, 34)
panel.BorderSizePixel = 0
panel.Parent = gui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 12)
local stroke = Instance.new("UIStroke", panel)
stroke.Color = Color3.fromRGB(45, 170, 225)
stroke.Thickness = 1.5

local function label(y, height, size, color, bold)
    local l = Instance.new("TextLabel")
    l.Position = UDim2.fromOffset(12, y)
    l.Size = UDim2.new(1, -24, 0, height)
    l.BackgroundTransparency = 1
    l.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham
    l.TextSize = size
    l.TextColor3 = color
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.TextYAlignment = Enum.TextYAlignment.Center
    l.Parent = panel
    return l
end

local title = label(8, 24, 15, Color3.new(1,1,1), true)
title.Text = "CORN MAZE // LIVE TRACKER"
local countLabel = label(38, 24, 14, Color3.fromRGB(90, 225, 160), true)
local nearestLabel = label(64, 34, 12, Color3.fromRGB(225, 235, 245), false)
nearestLabel.TextWrapped = true
local stateLabel = label(108, 22, 11, Color3.fromRGB(170, 190, 210), false)

local gems = {}
local markers = {}
local collected = 0
local lastCount = -1
local function isGem(inst)
    return inst.Name == "Gem" and (inst:IsA("BasePart") or inst:IsA("Model"))
end

local function getPosition(inst)
    if not inst or not inst.Parent then return nil end
    if inst:IsA("BasePart") then return inst.Position end
    if inst:IsA("Model") then
        local ok, cf = pcall(function() return inst:GetPivot() end)
        if ok then return cf.Position end
    end
    return nil
end

local function addGem(inst)
    if not isGem(inst) or gems[inst] then return end
    gems[inst] = true
    local h = Instance.new("Highlight")
    h.Name = "DiamondScoutHighlight"
    h.Adornee = inst
    h.FillColor = Color3.fromRGB(0, 220, 255)
    h.OutlineColor = Color3.new(1, 1, 1)
    h.FillTransparency = 0.45
    h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    h.Parent = gui
    markers[inst] = h
end

local function removeGem(inst)
    if not gems[inst] then return end
    gems[inst] = nil
    local h = markers[inst]
    if h then h:Destroy() end
    markers[inst] = nil
    collected += 1
end

for _, inst in ipairs(root:GetDescendants()) do
    addGem(inst)
end
root.DescendantAdded:Connect(addGem)
root.DescendantRemoving:Connect(removeGem)

local function getCharacterPosition()
    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    return hrp and hrp.Position
end

local elapsed = 0
RunService.Heartbeat:Connect(function(dt)
    elapsed += dt
    if elapsed < 0.2 then return end
    elapsed = 0

    local playerPos = getCharacterPosition()
    local nearest, nearestDist
    local remaining = 0
    for gem in pairs(gems) do
        local pos = getPosition(gem)
        if pos then
            remaining += 1
            if playerPos then
                local dist = (pos - playerPos).Magnitude
                if not nearestDist or dist < nearestDist then
                    nearest, nearestDist = pos, dist
                end
            end
        end
    end

    countLabel.Text = string.format("Алмазы: %d / 8   |   осталось: %d", math.max(0, 8 - remaining), remaining)
    if nearest and nearestDist then
        nearestLabel.Text = string.format("Ближайший: %.0f studs\nX %.1f   Y %.1f   Z %.1f",
            nearestDist, nearest.X, nearest.Y, nearest.Z)
    elseif remaining > 0 then
        nearestLabel.Text = "Алмазы найдены; персонаж ещё не загружен."
    else
        nearestLabel.Text = "Все видимые алмазы исчезли."
    end

    if remaining == 0 then
        stateLabel.Text = "Алмазы не обнаружены — проверь выход вручную."
        stateLabel.TextColor3 = Color3.fromRGB(255, 205, 95)
    else
        stateLabel.Text = "Маркеры обновляются автоматически."
        stateLabel.TextColor3 = Color3.fromRGB(170, 190, 210)
    end
end)

print("[DiamondScout] Live tracker started for Workspace.CornMazeLocal")
