-- PET MULTIVERSE HUB v0.8
-- Rank task detector + cautious Rank Rewards auto-claim.
-- Objective completion is not automated until the game's actual UI controls are verified.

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
main.Size = UDim2.fromOffset(350, 285)
main.Position = UDim2.new(0.5, -175, 0.5, -142)
main.BackgroundColor3 = Color3.fromRGB(25, 28, 40)
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -55, 0, 40)
title.Position = UDim2.fromOffset(12, 0)
title.BackgroundTransparency = 1
title.Text = "PET MULTIVERSE HUB  v0.8"
title.TextColor3 = Color3.fromRGB(50, 190, 255)
title.TextSize = 16
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = main

local minimize = Instance.new("TextButton")
minimize.Size = UDim2.fromOffset(30, 28)
minimize.Position = UDim2.new(1, -38, 0, 6)
minimize.BackgroundColor3 = Color3.fromRGB(45, 50, 65)
minimize.Text = "-"
minimize.TextColor3 = Color3.new(1, 1, 1)
minimize.TextSize = 18
minimize.Font = Enum.Font.GothamBold
minimize.Parent = main
Instance.new("UICorner", minimize).CornerRadius = UDim.new(0, 7)

local toggle = Instance.new("TextButton")
toggle.Position = UDim2.fromOffset(14, 47)
toggle.Size = UDim2.new(1, -28, 0, 38)
toggle.BackgroundColor3 = Color3.fromRGB(55, 60, 75)
toggle.Text = "RANK AUTO: DETECT OFF"
toggle.TextColor3 = Color3.new(1, 1, 1)
toggle.TextSize = 14
toggle.Font = Enum.Font.GothamBold
toggle.Parent = main
Instance.new("UICorner", toggle).CornerRadius = UDim.new(0, 8)

local status = Instance.new("TextLabel")
status.Position = UDim2.fromOffset(13, 91)
status.Size = UDim2.new(1, -26, 0, 24)
status.BackgroundTransparency = 1
status.Text = "Status: waiting for Rank panel"
status.TextColor3 = Color3.fromRGB(190, 195, 210)
status.TextSize = 12
status.Font = Enum.Font.Gotham
status.TextXAlignment = Enum.TextXAlignment.Left
status.Parent = main

local results = Instance.new("TextLabel")
results.Position = UDim2.fromOffset(13, 119)
results.Size = UDim2.new(1, -26, 0, 151)
results.BackgroundColor3 = Color3.fromRGB(18, 21, 31)
results.BackgroundTransparency = 0.12
results.Text = "Turn detection on and open Rank Rewards.\nDetected task categories will appear here."
results.TextColor3 = Color3.fromRGB(225, 230, 240)
results.TextSize = 12
results.Font = Enum.Font.Gotham
results.TextXAlignment = Enum.TextXAlignment.Left
results.TextYAlignment = Enum.TextYAlignment.Top
results.TextWrapped = true
results.Parent = main
Instance.new("UICorner", results).CornerRadius = UDim.new(0, 8)

local footer = Instance.new("TextLabel")
footer.Position = UDim2.fromOffset(13, 271)
footer.Size = UDim2.new(1, -26, 0, 12)
footer.BackgroundTransparency = 1
footer.Text = "Task scan + Rank reward auto-claim"
footer.TextColor3 = Color3.fromRGB(135, 145, 165)
footer.TextSize = 9
footer.Font = Enum.Font.Gotham
footer.TextXAlignment = Enum.TextXAlignment.Left
footer.Parent = main

local categories = {
    {name = "Mine / ores", keys = {"ore", "mine site", "mine ", "mining", "добы", "руда"}},
    {name = "Minecart / lootbags", keys = {"minecart", "lootbag", "loot bag", "вагон", "мешок"}},
    {name = "Pets / combine", keys = {"inverted pet", "combine", "fusion", "объедин", "питом"}},
    {name = "Knockdown Alley", keys = {"knockdown", "alley", "game win"}},
    {name = "Breakables", keys = {"breakable", "diamond breakable", "разруш", "слом"}},
    {name = "Big chests", keys = {"big chest", "chest", "сундук"}},
    {name = "Potions", keys = {"potion", "tier 4", "зель"}},
    {name = "Fishing", keys = {"fish", "fishing", "catch", "рыб", "пойм"}},
    {name = "TNT", keys = {"tnt", "crate", "динамит"}},
}

local function classify(line)
    local lower = string.lower(line)
    for _, category in ipairs(categories) do
        for _, key in ipairs(category.keys) do
            if string.find(lower, key, 1, true) then
                return category.name
            end
        end
    end
    return "Other Rank text"
end

local function normalizeText(value)
    value = tostring(value or "")
    value = value:gsub("<[^>]->", ""):gsub("&nbsp;", " ")
    value = value:gsub("%s+", " ")
    return value:match("^%s*(.-)%s*$") or ""
end

local function isRankTaskText(value)
    local lower = string.lower(normalizeText(value))
    -- Rank objectives are short imperative lines beginning with a verb and containing a target count.
    local patterns = {
        "^grab%s+%d+%s+.+",
        "^break%s+%d+%s+.+",
        "^win%s+%d+%s+.+",
        "^catch%s+%d+%s+.+",
        "^use%s+%d+%s+.+",
        "^mine%s+%d+%s+.+",
        "^make%s+%d+%s+.+",
        "^open%s+%d+%s+.+",
        "^collect%s+%d+%s+.+",
        "^complete%s+%d+%s+.+",
        "^defeat%s+%d+%s+.+",
        "^hatch%s+%d+%s+.+",
        "^equip%s+%d+%s+.+",
        "^fish%s+%d+%s+.+"
    }
    for _, pattern in ipairs(patterns) do
        if string.match(lower, pattern) then return true end
    end
    return false
end

local function classify(line)
    local lower = string.lower(line)
    if string.find(lower, "minecart", 1, true) or string.find(lower, "lootbag", 1, true) or string.find(lower, "loot bag", 1, true) then
        return "Minecart / lootbags"
    elseif string.find(lower, "diamond breakable", 1, true) then
        return "Diamond Breakables"
    elseif string.find(lower, "breakable", 1, true) then
        return "Breakables"
    elseif string.find(lower, "big chest", 1, true) or string.find(lower, "chests", 1, true) then
        return "Big chests"
    elseif string.find(lower, "knockdown", 1, true) or string.find(lower, "alley", 1, true) then
        return "Knockdown Alley"
    elseif string.find(lower, "potion", 1, true) then
        return "Potions"
    elseif string.find(lower, "fish", 1, true) then
        return "Fishing"
    elseif string.find(lower, "tnt", 1, true) then
        return "TNT"
    elseif string.find(lower, "ore", 1, true) or string.find(lower, "mine site", 1, true) then
        return "Mine / ores"
    elseif string.find(lower, "inverted pet", 1, true) or string.find(lower, "combine", 1, true) then
        return "Pets / combine"
    end
    return "Rank task"
end

local function scan()
    local found, seen = {}, {}
    local diagnostics = {}
    local totalText = 0

    -- The Scout report confirmed the live Rank UI hierarchy:
    -- PlayerGui.Main.HUD.Quests.RankQuest1..4.Quest
    local rankGui = playerGui:FindFirstChild("Main")
    local hud = rankGui and rankGui:FindFirstChild("HUD")
    local quests = hud and hud:FindFirstChild("Quests")
    local rankLabel = quests and quests:FindFirstChild("Spacer1")
        and quests.Spacer1:FindFirstChild("Rank")
    local rankText = rankLabel and normalizeText(rankLabel.Text) or ""

    if quests then
        for i = 1, 4 do
            local questFrame = quests:FindFirstChild("RankQuest" .. tostring(i))
            local questLabel = questFrame and questFrame:FindFirstChild("Quest")
            local value = questLabel and normalizeText(questLabel.Text) or ""
            local stateLabel = questFrame and questFrame:FindFirstChild("NotStarted")
            local stateText = stateLabel and normalizeText(stateLabel.Text) or ""

            if value ~= "" then
                totalText = totalText + 1
                if not seen[value] then
                    seen[value] = true
                    table.insert(found, {
                        text = value,
                        category = classify(value),
                        state = stateText,
                        source = "RankQuest" .. tostring(i)
                    })
                end
                table.insert(diagnostics,
                    "RankQuest" .. tostring(i) .. ": " .. value
                    .. (stateText ~= "" and (" (" .. stateText .. ")") or ""))
            end
        end
    else
        table.insert(diagnostics, "Rank UI path not found: Main/HUD/Quests")
    end

    -- Fallback: if the Rank panel hierarchy changes, search readable text
    -- objects for objective lines without replacing the exact-path results.
    if #found == 0 then
        local roots = {}
        local function addRoot(root, label)
            if root then
                for _, item in ipairs(roots) do
                    if item.object == root then return end
                end
                table.insert(roots, {object = root, label = label})
            end
        end

        addRoot(playerGui, "PlayerGui")
        addRoot(coreGui, "CoreGui")
        pcall(function()
            if gethui then addRoot(gethui(), "gethui") end
        end)

        for _, rootInfo in ipairs(roots) do
            local ok, descendants = pcall(function()
                return rootInfo.object:GetDescendants()
            end)
            if ok then
                for _, obj in ipairs(descendants) do
                    if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
                        local value = normalizeText(obj.Text)
                        if value ~= "" then
                            totalText = totalText + 1
                            if #value <= 180 and isRankTaskText(value) and not seen[value] then
                                seen[value] = true
                                table.insert(found, {
                                    text = value,
                                    category = classify(value),
                                    state = "",
                                    source = rootInfo.label
                                })
                            end
                        end
                    end
                end
            end
        end
        table.insert(diagnostics, "Using fallback text scan.")
    end

    table.sort(found, function(a, b)
        return a.source < b.source
    end)
    return found, totalText, diagnostics, rankText
end

local enabled = false
local minimized = false
local lastScan = 0
local claimedButtons = setmetatable({}, {__mode = "k"})

local function hasRankRewardContext(button)
    local node = button
    for _ = 1, 8 do
        if not node then break end
        local name = string.lower(tostring(node.Name or ""))
        local text = ""
        if node:IsA("TextLabel") or node:IsA("TextButton") then
            text = string.lower(tostring(node.Text or ""))
        end
        if string.find(name, "rank", 1, true)
            or string.find(name, "reward", 1, true)
            or string.find(text, "rank", 1, true)
            or string.find(text, "reward", 1, true) then
            return true
        end
        node = node.Parent
    end
    return false
end

local function autoClaimRankRewards()
    local clicked = 0
    for _, obj in ipairs(playerGui:GetDescendants()) do
        if obj:IsA("TextButton") and obj.Visible and obj.Active and not claimedButtons[obj] then
            local label = string.lower(tostring(obj.Text or "")):gsub("%s+", " ")
            local isClaim = label == "claim" or label == "claim reward"
                or label == "collect" or label == "collect reward"
            local alreadyClaimed = string.find(label, "claimed", 1, true)
                or string.find(label, "collected", 1, true)
            if isClaim and not alreadyClaimed and hasRankRewardContext(obj) then
                claimedButtons[obj] = true
                local ok = pcall(function() obj:Activate() end)
                if ok then clicked = clicked + 1 end
            end
        end
    end
    return clicked
end

local function updateScan()
    local claimed = autoClaimRankRewards()
    local tasks, totalText, diagnostics, rankText = scan()
    if #tasks == 0 then
        status.Text = "Status: 0 tasks / " .. tostring(totalText) .. " text objects"
        if #diagnostics == 0 then
            results.Text = "No readable text labels found in PlayerGui / CoreGui / gethui."
        else
            results.Text = table.concat(diagnostics, "\n")
        end
        return
    end

    status.Text = "Status: " .. (rankText ~= "" and (rankText .. " • ") or "") .. tostring(#tasks) .. " task(s)" .. (claimed > 0 and (" • claimed " .. tostring(claimed)) or "")
    local lines = {}
    local limit = math.min(#tasks, 7)
    for i = 1, limit do
        table.insert(lines, "[" .. tasks[i].category .. "] " .. tasks[i].text .. (tasks[i].state ~= "" and (" • " .. tasks[i].state) or ""))
    end
    if #tasks > limit then
        table.insert(lines, "... and " .. tostring(#tasks - limit) .. " more")
    end
    results.Text = table.concat(lines, "\n")

    print("[PET MULTIVERSE HUB v0.8] Rank task scan:")
    for _, item in ipairs(tasks) do
        print("[" .. item.category .. "] " .. item.text)
    end
end

toggle.MouseButton1Click:Connect(function()
    enabled = not enabled
    if enabled then
        toggle.Text = "RANK AUTO: DETECT ON"
        toggle.BackgroundColor3 = Color3.fromRGB(30, 145, 85)
        updateScan()
    else
        toggle.Text = "RANK AUTO: DETECT OFF"
        toggle.BackgroundColor3 = Color3.fromRGB(55, 60, 75)
        status.Text = "Status: paused"
    end
end)

minimize.MouseButton1Click:Connect(function()
    minimized = not minimized
    toggle.Visible = not minimized
    status.Visible = not minimized
    results.Visible = not minimized
    footer.Visible = not minimized
    main.Size = minimized and UDim2.fromOffset(350, 42) or UDim2.fromOffset(350, 285)
    minimize.Text = minimized and "+" or "-"
end)

task.spawn(function()
    while gui.Parent do
        if enabled and os.clock() - lastScan >= 2 then
            lastScan = os.clock()
            updateScan()
        end
        task.wait(0.25)
    end
end)

print("PET MULTIVERSE HUB v0.8 loaded - RankQuest hierarchy scan")
