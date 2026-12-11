-- PET MULTIVERSE HUB - UI SCOUT v1.0
-- Read-only diagnostic: inspects visible UI instances only.
-- Does NOT fire remotes, click game buttons, change stats, or automate gameplay.

local Players = game:GetService("Players")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local coreGui = game:GetService("CoreGui")

local old
pcall(function()
    old = coreGui:FindFirstChild("PetMultiverseScout")
    if old then old:Destroy() end
end)

local gui = Instance.new("ScreenGui")
gui.Name = "PetMultiverseScout"
gui.ResetOnSpawn = false
pcall(function() gui.Parent = (gethui and gethui()) or coreGui end)
if not gui.Parent then gui.Parent = playerGui end

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0.92, 0, 0.72, 0)
frame.Position = UDim2.new(0.04, 0, 0.14, 0)
frame.BackgroundColor3 = Color3.fromRGB(20, 23, 33)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -12, 0, 32)
title.Position = UDim2.fromOffset(8, 2)
title.BackgroundTransparency = 1
title.Text = "PET MULTIVERSE - UI SCOUT v1.0"
title.TextColor3 = Color3.fromRGB(80, 200, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.Parent = frame

local scanButton = Instance.new("TextButton")
scanButton.Size = UDim2.new(0.48, -8, 0, 34)
scanButton.Position = UDim2.new(0, 8, 0, 38)
scanButton.BackgroundColor3 = Color3.fromRGB(35, 115, 175)
scanButton.Text = "SCAN VISIBLE UI"
scanButton.TextColor3 = Color3.new(1,1,1)
scanButton.Font = Enum.Font.GothamBold
scanButton.TextSize = 12
scanButton.Parent = frame
Instance.new("UICorner", scanButton).CornerRadius = UDim.new(0, 7)

local copyButton = Instance.new("TextButton")
copyButton.Size = UDim2.new(0.48, -8, 0, 34)
copyButton.Position = UDim2.new(0.52, 0, 0, 38)
copyButton.BackgroundColor3 = Color3.fromRGB(45, 135, 85)
copyButton.Text = "COPY REPORT"
copyButton.TextColor3 = Color3.new(1,1,1)
copyButton.Font = Enum.Font.GothamBold
copyButton.TextSize = 12
copyButton.Parent = frame
Instance.new("UICorner", copyButton).CornerRadius = UDim.new(0, 7)

local output = Instance.new("TextBox")
output.Position = UDim2.fromOffset(8, 80)
output.Size = UDim2.new(1, -16, 1, -88)
output.BackgroundColor3 = Color3.fromRGB(12, 14, 22)
output.TextColor3 = Color3.fromRGB(225, 230, 240)
output.PlaceholderText = "Нажми SCAN VISIBLE UI при открытом Rank Rewards"
output.Text = "Открой Rank Rewards и нажми SCAN VISIBLE UI."
output.ClearTextOnFocus = false
output.MultiLine = true
output.TextWrapped = false
output.TextXAlignment = Enum.TextXAlignment.Left
output.TextYAlignment = Enum.TextYAlignment.Top
output.Font = Enum.Font.Code
output.TextSize = 11
output.Parent = frame
Instance.new("UICorner", output).CornerRadius = UDim.new(0, 7)

local lastReport = output.Text

local function isActuallyVisible(obj)
    local node = obj
    while node do
        if node:IsA("GuiObject") and not node.Visible then return false end
        node = node.Parent
    end
    return true
end

local function pathOf(obj)
    local parts = {}
    local node = obj
    for _ = 1, 9 do
        if not node then break end
        table.insert(parts, 1, node.Name .. "<" .. node.ClassName .. ">")
        node = node.Parent
    end
    return table.concat(parts, "/")
end

local function scan()
    local roots, seenRoots = {}, {}
    local function add(root, label)
        if root and not seenRoots[root] then
            seenRoots[root] = true
            table.insert(roots, {obj = root, label = label})
        end
    end
    add(playerGui, "PlayerGui")
    add(coreGui, "CoreGui")
    pcall(function() if gethui then add(gethui(), "gethui") end end)

    local lines = {
        "PET MULTIVERSE UI SCOUT v1.0",
        "Read-only scan; no remotes/actions invoked.",
        "Time: " .. os.date("%Y-%m-%d %H:%M:%S"),
        ""
    }
    local total, visibleCount, textCount = 0, 0, 0
    local maxItems = 220

    for _, entry in ipairs(roots) do
        local ok, descendants = pcall(function() return entry.obj:GetDescendants() end)
        local rootTotal, rootVisible = 0, 0
        if ok then
            for _, obj in ipairs(descendants) do
                total = total + 1
                rootTotal = rootTotal + 1
                if obj:IsA("GuiObject") and isActuallyVisible(obj) then
                    visibleCount = visibleCount + 1
                    rootVisible = rootVisible + 1
                    if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
                        local txt = tostring(obj.Text or ""):gsub("%s+", " ")
                        if txt ~= "" then
                            textCount = textCount + 1
                            if #lines < maxItems then
                                local p = obj.AbsolutePosition
                                local z = obj.ZIndex
                                table.insert(lines, "[" .. entry.label .. "] TEXT=" .. string.sub(txt, 1, 150))
                                table.insert(lines, "  PATH=" .. pathOf(obj))
                                table.insert(lines, "  POS=" .. math.floor(p.X) .. "," .. math.floor(p.Y) .. " Z=" .. tostring(z))
                            end
                        end
                    elseif obj:IsA("ImageButton") or obj:IsA("ImageLabel") then
                        if #lines < maxItems then
                            table.insert(lines, "[" .. entry.label .. "] " .. obj.ClassName .. " " .. pathOf(obj))
                        end
                    end
                end
            end
        end
        table.insert(lines, 5, entry.label .. ": descendants=" .. rootTotal .. ", visible GuiObjects=" .. rootVisible)
    end

    table.insert(lines, "")
    table.insert(lines, "TOTAL descendants=" .. total .. " visible=" .. visibleCount .. " text objects=" .. textCount)
    table.insert(lines, "If Rank text is absent, scan while Rank Rewards is open.")
    lastReport = table.concat(lines, "\n")
    output.Text = lastReport
end

scanButton.MouseButton1Click:Connect(function()
    scanButton.Text = "SCANNING..."
    task.wait()
    local ok, err = pcall(scan)
    scanButton.Text = "SCAN VISIBLE UI"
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

print("PET MULTIVERSE UI SCOUT v1.0 loaded. Open Rank Rewards and tap SCAN VISIBLE UI.")
