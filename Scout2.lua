-- PET MULTIVERSE HUB - SCOUT v2.0
-- Read-only reconnaissance for building the Rank Auto detector.
-- Reads visible UI, objective-related world instance names, and ProximityPrompt metadata.
-- Never fires remotes, activates prompts, clicks game controls, changes stats, or farms.

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local Workspace = game:GetService("Workspace")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local old
pcall(function()
    old = CoreGui:FindFirstChild("PetMultiverseScout")
    if old then old:Destroy() end
end)

local gui = Instance.new("ScreenGui")
gui.Name = "PetMultiverseScout"
gui.ResetOnSpawn = false
pcall(function() gui.Parent = (gethui and gethui()) or CoreGui end)
if not gui.Parent then gui.Parent = playerGui end

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0.94, 0, 0.78, 0)
frame.Position = UDim2.new(0.03, 0, 0.11, 0)
frame.BackgroundColor3 = Color3.fromRGB(19, 22, 32)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -16, 0, 30)
title.Position = UDim2.fromOffset(8, 3)
title.BackgroundTransparency = 1
title.Text = "PET MULTIVERSE - SCOUT v2.0"
title.TextColor3 = Color3.fromRGB(75, 200, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.Parent = frame

local scanButton = Instance.new("TextButton")
scanButton.Size = UDim2.new(0.56, -10, 0, 36)
scanButton.Position = UDim2.new(0, 8, 0, 38)
scanButton.BackgroundColor3 = Color3.fromRGB(35, 115, 175)
scanButton.Text = "FULL SCAN"
scanButton.TextColor3 = Color3.new(1, 1, 1)
scanButton.Font = Enum.Font.GothamBold
scanButton.TextSize = 13
scanButton.Parent = frame
Instance.new("UICorner", scanButton).CornerRadius = UDim.new(0, 7)

local copyButton = Instance.new("TextButton")
copyButton.Size = UDim2.new(0.40, -8, 0, 36)
copyButton.Position = UDim2.new(0.60, 0, 0, 38)
copyButton.BackgroundColor3 = Color3.fromRGB(45, 135, 85)
copyButton.Text = "COPY REPORT"
copyButton.TextColor3 = Color3.new(1, 1, 1)
copyButton.Font = Enum.Font.GothamBold
copyButton.TextSize = 12
copyButton.Parent = frame
Instance.new("UICorner", copyButton).CornerRadius = UDim.new(0, 7)

local output = Instance.new("TextBox")
output.Position = UDim2.fromOffset(8, 82)
output.Size = UDim2.new(1, -16, 1, -90)
output.BackgroundColor3 = Color3.fromRGB(10, 13, 21)
output.TextColor3 = Color3.fromRGB(225, 232, 242)
output.PlaceholderText = "Open Rank Rewards / objective area, then tap FULL SCAN."
output.Text = "1) Open Rank Rewards. 2) Open the area or minigame for the current task. 3) Tap FULL SCAN. 4) COPY REPORT and send it here."
output.ClearTextOnFocus = false
output.MultiLine = true
output.TextWrapped = false
output.TextXAlignment = Enum.TextXAlignment.Left
output.TextYAlignment = Enum.TextYAlignment.Top
output.Font = Enum.Font.Code
output.TextSize = 10
output.Parent = frame
Instance.new("UICorner", output).CornerRadius = UDim.new(0, 7)

local lastReport = output.Text
local function clean(v)
    return tostring(v or ""):gsub("[\r\n]+", " "):gsub("%s+", " ")
end
local function pathOf(obj)
    local parts, node = {}, obj
    for _ = 1, 12 do
        if not node then break end
        table.insert(parts, 1, node.Name .. "<" .. node.ClassName .. ">")
        node = node.Parent
    end
    return table.concat(parts, "/")
end
local function add(lines, s)
    if #lines < 360 then table.insert(lines, s) end
end

local function scan()
    local lines = {
        "PET MULTIVERSE SCOUT v2.0 - READ ONLY",
        "No remotes fired; no prompts activated; no game controls clicked.",
        "Time: " .. os.date("%Y-%m-%d %H:%M:%S"),
        ""
    }

    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local origin = root and root.Position
    add(lines, "PLAYER position=" .. (origin and tostring(origin) or "unavailable"))
    add(lines, "")

    -- Rank/task GUI: visible text and actionable-looking UI metadata.
    add(lines, "=== VISIBLE UI TEXT / BUTTONS ===")
    local uiCount = 0
    local roots, seen = {}, {}
    local function addRoot(obj)
        if obj and not seen[obj] then seen[obj] = true; table.insert(roots, obj) end
    end
    addRoot(playerGui)
    addRoot(CoreGui)
    pcall(function() if gethui then addRoot(gethui()) end end)

    for _, rootGui in ipairs(roots) do
        local ok, descendants = pcall(function() return rootGui:GetDescendants() end)
        if ok then
            for _, obj in ipairs(descendants) do
                if obj:IsA("GuiObject") then
                    local visible = true
                    local n = obj
                    while n do
                        if n:IsA("GuiObject") and not n.Visible then visible = false; break end
                        n = n.Parent
                    end
                    if visible then
                        local text = ""
                        if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
                            text = clean(obj.Text)
                        end
                        local relevant = text ~= "" or obj:IsA("TextButton") or obj:IsA("ImageButton")
                        if relevant and uiCount < 190 then
                            uiCount = uiCount + 1
                            local p, s = obj.AbsolutePosition, obj.AbsoluteSize
                            add(lines, "UI " .. obj.ClassName .. " name=" .. obj.Name .. " text=[" .. string.sub(text, 1, 120) .. "]")
                            add(lines, "  path=" .. pathOf(obj))
                            add(lines, "  pos=" .. math.floor(p.X) .. "," .. math.floor(p.Y) .. " size=" .. math.floor(s.X) .. "x" .. math.floor(s.Y) .. " Z=" .. tostring(obj.ZIndex) .. " active=" .. tostring(obj.Active))
                        end
                    end
                end
            end
        end
    end
    add(lines, "UI records=" .. uiCount)
    add(lines, "")

    -- Nearby ProximityPrompts: metadata only, never trigger them.
    add(lines, "=== NEARBY PROMPT METADATA (NOT ACTIVATED) ===")
    local promptCount = 0
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("ProximityPrompt") then
            local parent = obj.Parent
            local part = obj:FindFirstAncestorWhichIsA("BasePart")
            local pos = part and part.Position
            local dist = (origin and pos) and (pos - origin).Magnitude or nil
            if not dist or dist <= 220 then
                promptCount = promptCount + 1
                if promptCount <= 70 then
                    add(lines, "PROMPT action=[" .. clean(obj.ActionText) .. "] object=[" .. clean(obj.ObjectText) .. "] key=" .. tostring(obj.KeyboardKeyCode) .. " hold=" .. tostring(obj.HoldDuration) .. " enabled=" .. tostring(obj.Enabled) .. " distance=" .. (dist and math.floor(dist) or "?"))
                    add(lines, "  path=" .. pathOf(obj))
                end
            end
        end
    end
    add(lines, "Prompt records=" .. promptCount)
    add(lines, "")

    -- Names of nearby objects that may correspond to visible Rank objectives.
    add(lines, "=== NEARBY OBJECT NAME MATCHES ===")
    local terms = {"lootbag", "loot bag", "minecart", "cart", "breakable", "diamond", "tnt", "chest", "fishing", "fish", "potion", "knockdown", "alley", "ore", "coin"}
    local objectCount = 0
    for _, obj in ipairs(Workspace:GetDescendants()) do
        local name = string.lower(obj.Name)
        local match = false
        for _, term in ipairs(terms) do
            if string.find(name, term, 1, true) then match = true; break end
        end
        if match then
            local part = obj:IsA("BasePart") and obj or obj:FindFirstAncestorWhichIsA("BasePart")
            local pos = part and part.Position
            local dist = (origin and pos) and (pos - origin).Magnitude or nil
            if not dist or dist <= 220 then
                objectCount = objectCount + 1
                if objectCount <= 100 then
                    add(lines, "OBJECT class=" .. obj.ClassName .. " name=" .. obj.Name .. " distance=" .. (dist and math.floor(dist) or "?"))
                    add(lines, "  path=" .. pathOf(obj))
                end
            end
        end
    end
    add(lines, "Object matches=" .. objectCount)
    add(lines, "")
    add(lines, "=== HOW TO SEND USEFUL REPORTS ===")
    add(lines, "Send one report with Rank Rewards open, then another inside the current objective area/minigame.")
    add(lines, "For progress comparison: scan, complete ONE normal in-game action, then scan again.")
    add(lines, "If report is long, send it in multiple messages. Do not send passwords, cookies, or account tokens.")

    lastReport = table.concat(lines, "\n")
    output.Text = lastReport
end

scanButton.MouseButton1Click:Connect(function()
    scanButton.Text = "SCANNING..."
    task.wait()
    local ok, err = pcall(scan)
    scanButton.Text = "FULL SCAN"
    if not ok then
        lastReport = "SCAN ERROR: " .. tostring(err)
        output.Text = lastReport
    end
end)

copyButton.MouseButton1Click:Connect(function()
    local ok = false
    pcall(function()
        if setclipboard then setclipboard(lastReport); ok = true end
    end)
    copyButton.Text = ok and "COPIED!" or "SELECT TEXT TO COPY"
    task.delay(2, function()
        if copyButton and copyButton.Parent then copyButton.Text = "COPY REPORT" end
    end)
end)

print("PET MULTIVERSE SCOUT v2.0 loaded. Open Rank Rewards / task area and tap FULL SCAN.")
