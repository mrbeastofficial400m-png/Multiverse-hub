-- PET MULTIVERSE HUB v0.2
-- Rank Auto foundation: detects visible rank-task UI text.
-- This build is diagnostic only. It does NOT click buttons, fish, collect items,
-- invoke remotes, or claim rewards. Those actions need verified game-specific UI details.

local Players = game:GetService("Players")
local player = Players.LocalPlayer
local coreGui = game:GetService("CoreGui")
local playerGui = player:WaitForChild("PlayerGui")

local oldGui = coreGui:FindFirstChild("PetMultiverseHub")
if oldGui then oldGui:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "PetMultiverseHub"
gui.ResetOnSpawn = false
gui.Parent = coreGui

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(310, 220)
main.Position = UDim2.new(0.5, -155, 0.5, -110)
main.BackgroundColor3 = Color3.fromRGB(25, 28, 40)
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -52, 0, 42)
title.Position = UDim2.fromOffset(12, 0)
title.BackgroundTransparency = 1
title.Text = "PET MULTIVERSE HUB"
title.TextColor3 = Color3.fromRGB(50, 190, 255)
title.TextSize = 17
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = main

local minimize = Instance.new("TextButton")
minimize.Size = UDim2.fromOffset(30, 28)
minimize.Position = UDim2.new(1, -38, 0, 7)
minimize.BackgroundColor3 = Color3.fromRGB(45, 50, 65)
minimize.Text = "-"
minimize.TextColor3 = Color3.new(1, 1, 1)
minimize.TextSize = 18
minimize.Font = Enum.Font.GothamBold
minimize.Parent = main
Instance.new("UICorner", minimize).CornerRadius = UDim.new(0, 7)

local toggle = Instance.new("TextButton")
toggle.Position = UDim2.fromOffset(15, 52)
toggle.Size = UDim2.new(1, -30, 0, 40)
toggle.BackgroundColor3 = Color3.fromRGB(55, 60, 75)
toggle.Text = "RANK AUTO: OFF"
toggle.TextColor3 = Color3.new(1, 1, 1)
toggle.TextSize = 15
toggle.Font = Enum.Font.GothamBold
toggle.Parent = main
Instance.new("UICorner", toggle).CornerRadius = UDim.new(0, 8)

local status = Instance.new("TextLabel")
status.Position = UDim2.fromOffset(12, 100)
status.Size = UDim2.new(1, -24, 0, 28)
status.BackgroundTransparency = 1
status.Text = "Status: waiting"
status.TextColor3 = Color3.fromRGB(190, 195, 210)
status.TextSize = 12
status.Font = Enum.Font.Gotham
status.TextXAlignment = Enum.TextXAlignment.Left
status.Parent = main

local results = Instance.new("TextLabel")
results.Position = UDim2.fromOffset(12, 130)
results.Size = UDim2.new(1, -24, 0, 78)
results.BackgroundTransparency = 1
results.Text = "Detected tasks will appear here."
results.TextColor3 = Color3.fromRGB(220, 225, 235)
results.TextSize = 11
results.Font = Enum.Font.Gotham
results.TextXAlignment = Enum.TextXAlignment.Left
results.TextYAlignment = Enum.TextYAlignment.Top
results.TextWrapped = true
results.Parent = main

local taskWords = {
    "catch", "fish", "lootbag", "loot bag", "minecart",
    "tnt", "chest", "rank", "star", "reward",
    "пойм", "рыб", "меш", "сундук", "награ", "ранг"
}

local function collectVisibleTaskText()
    local found = {}
    local seen = {}

    for _, obj in ipairs(playerGui:GetDescendants()) do
        if obj:IsA("TextLabel") or obj:IsA("TextButton") then
            local value = tostring(obj.Text or ""):gsub("%s+", " ")
            if value ~= "" then
                local lower = string.lower(value)
                for _, word in ipairs(taskWords) do
                    if string.find(lower, word, 1, true) then
                        if not seen[value] then
                            seen[value] = true
                            table.insert(found, value)
                        end
                        break
                    end
                end
            end
        end
    end

    table.sort(found)
    return found
end

local enabled = false
local minimized = false
local lastScan = 0

local function scan()
    local lines = collectVisibleTaskText()
    if #lines == 0 then
        status.Text = "Status: no rank text detected"
        results.Text = "Open the Rank/tasks panel in-game, then wait for a scan."
        return
    end

    status.Text = "Status: found " .. tostring(#lines) .. " text item(s)"
    local shown = {}
    for i = 1, math.min(#lines, 6) do
        table.insert(shown, "- " .. lines[i])
    end
    if #lines > 6 then
        table.insert(shown, "... +" .. tostring(#lines - 6) .. " more")
    end
    results.Text = table.concat(shown, "\n")
    print("[PET MULTIVERSE HUB] Rank UI scan:")
    for _, line in ipairs(lines) do print(line) end
end

toggle.MouseButton1Click:Connect(function()
    enabled = not enabled
    if enabled then
        toggle.Text = "RANK AUTO: ON"
        toggle.BackgroundColor3 = Color3.fromRGB(30, 155, 90)
        status.Text = "Status: scanning visible task UI"
        scan()
    else
        toggle.Text = "RANK AUTO: OFF"
        toggle.BackgroundColor3 = Color3.fromRGB(55, 60, 75)
        status.Text = "Status: paused"
    end
end)

minimize.MouseButton1Click:Connect(function()
    minimized = not minimized
    toggle.Visible = not minimized
    status.Visible = not minimized
    results.Visible = not minimized
    main.Size = minimized and UDim2.fromOffset(310, 45) or UDim2.fromOffset(310, 220)
    minimize.Text = minimized and "+" or "-"
end)

task.spawn(function()
    while gui.Parent do
        if enabled and os.clock() - lastScan >= 2 then
            lastScan = os.clock()
            scan()
        end
        task.wait(0.25)
    end
end)

print("PET MULTIVERSE HUB v0.2 loaded - task UI diagnostic mode")
