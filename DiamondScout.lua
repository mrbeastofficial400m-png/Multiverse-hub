-- DiamondScout.lua | Corn Maze live tracker
-- Tracks locally replicated Gem instances and highlights remaining gems.
-- Visual/navigation helper only: no remotes, teleporting, or automated collection.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local old = playerGui:FindFirstChild("DiamondScout")
if old then old:Destroy() end

local root = Workspace:FindFirstChild("CornMazeLocal") or Workspace:WaitForChild("CornMazeLocal", 30)
if not root then warn("[DiamondScout] CornMazeLocal not found"); return end

local gui = Instance.new("ScreenGui")
gui.Name = "DiamondScout"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local panel = Instance.new("Frame")
panel.Size = UDim2.fromOffset(300, 158)
panel.Position = UDim2.new(0, 12, 0.22, 0)
panel.BackgroundColor3 = Color3.fromRGB(18, 23, 34)
panel.BorderSizePixel = 0
panel.Parent = gui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 12)
local stroke = Instance.new("UIStroke", panel)
stroke.Color = Color3.fromRGB(45, 170, 225)
stroke.Thickness = 1.5

local function makeLabel(y, h, size, color, bold)
    local l = Instance.new("TextLabel")
    l.Position = UDim2.fromOffset(12, y)
    l.Size = UDim2.new(1, -24, 0, h)
    l.BackgroundTransparency = 1
    l.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham
    l.TextSize = size
    l.TextColor3 = color
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.TextYAlignment = Enum.TextYAlignment.Center
    l.TextWrapped = true
    l.Parent = panel
    return l
end

local title = makeLabel(7, 24, 15, Color3.new(1,1,1), true)
title.Text = "CORN MAZE // AUTO TRACK"
local progress = makeLabel(36, 25, 16, Color3.fromRGB(90, 225, 160), true)
local nearestText = makeLabel(64, 42, 12, Color3.fromRGB(225, 235, 245), false)
local status = makeLabel(112, 34, 11, Color3.fromRGB(170, 190, 210), false)

local live = {}
local highlights = {}
local collected = 0
local total = 0
local initialized = false
local roundComplete = false

local function isGem(inst)
    return inst.Name == "Gem" and (inst:IsA("BasePart") or inst:IsA("Model"))
end

local function getPos(inst)
    if not inst or not inst.Parent then return nil end
    if inst:IsA("BasePart") then return inst.Position end
    if inst:IsA("Model") then
        local ok, cf = pcall(function() return inst:GetPivot() end)
        if ok then return cf.Position end
    end
    return nil
end

local function addGem(inst, initial)
    if not isGem(inst) or live[inst] then return end

    -- A fresh full set appearing after a completed round is treated as a new round.
    if initialized and roundComplete then
        collected = 0
        total = 0
        roundComplete = false
    end

    live[inst] = true
    total += 1
    local h = Instance.new("Highlight")
    h.Name = "DiamondScoutGemMarker"
    h.Adornee = inst
    h.FillColor = Color3.fromRGB(0, 220, 255)
    h.OutlineColor = Color3.new(1, 1, 1)
    h.FillTransparency = 0.4
    h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    h.Parent = gui
    highlights[inst] = h
end

local function removeGem(inst)
    if not live[inst] then return end
    live[inst] = nil
    local h = highlights[inst]
    if h then h:Destroy() end
    highlights[inst] = nil
    collected += 1
    if total > 0 and collected >= total then
        roundComplete = true
    end
end

-- Build the initial round baseline before subscribing to changes.
for _, inst in ipairs(root:GetDescendants()) do
    if isGem(inst) then
        live[inst] = true
        total += 1
        local h = Instance.new("Highlight")
        h.Name = "DiamondScoutGemMarker"
        h.Adornee = inst
        h.FillColor = Color3.fromRGB(0, 220, 255)
        h.OutlineColor = Color3.new(1, 1, 1)
        h.FillTransparency = 0.4
        h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        h.Parent = gui
        highlights[inst] = h
    end
end
initialized = true

root.DescendantAdded:Connect(function(inst)
    if isGem(inst) then
        addGem(inst, false)
    end
end)
root.DescendantRemoving:Connect(removeGem)

local function playerPosition()
    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    return hrp and hrp.Position
end

local tickAccum = 0
local connection
connection = RunService.Heartbeat:Connect(function(dt)
    if not gui.Parent then
        connection:Disconnect()
        return
    end
    tickAccum += dt
    if tickAccum < 0.2 then return end
    tickAccum = 0

    local remaining = 0
    local nearestPos, nearestDist
    local ppos = playerPosition()

    for gem in pairs(live) do
        local pos = getPos(gem)
        if pos then
            remaining += 1
            if ppos then
                local dist = (pos - ppos).Magnitude
                if not nearestDist or dist < nearestDist then
                    nearestPos, nearestDist = pos, dist
                end
            end
        end
    end

    progress.Text = string.format("Собрано: %d / %d", collected, total)
    if nearestPos then
        nearestText.Text = string.format("Ближайший: %.0f studs\nX %.1f  Y %.1f  Z %.1f",
            nearestDist, nearestPos.X, nearestPos.Y, nearestPos.Z)
    elseif remaining == 0 and total > 0 then
        nearestText.Text = "Все алмазы раунда исчезли."
    else
        nearestText.Text = "Ожидание персонажа / алмазов..."
    end

    if roundComplete then
        status.Text = "Раунд по алмазам завершён. Ищи выход вручную."
        status.TextColor3 = Color3.fromRGB(255, 205, 95)
    else
        status.Text = string.format("Осталось: %d • маркеры обновляются сами", remaining)
        status.TextColor3 = Color3.fromRGB(170, 190, 210)
    end
end)

print(string.format("[DiamondScout] Started. Initial gems: %d", total))
