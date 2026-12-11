-- PET MULTIVERSE - MINECART SCOUT v1.0
-- Read-only reconnaissance for the Minecart minigame.
-- Does NOT click Jump, move the cart, fire remotes, activate prompts, or collect rewards.

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local Workspace = game:GetService("Workspace")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

pcall(function()
    local old = (gethui and gethui() or CoreGui):FindFirstChild("MinecartScout")
    if old then old:Destroy() end
end)

local gui = Instance.new("ScreenGui")
gui.Name = "MinecartScout"
gui.ResetOnSpawn = false
pcall(function() gui.Parent = (gethui and gethui()) or CoreGui end)
if not gui.Parent then gui.Parent = playerGui end

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0.94, 0, 0.72, 0)
frame.Position = UDim2.new(0.03, 0, 0.14, 0)
frame.BackgroundColor3 = Color3.fromRGB(18, 22, 32)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -12, 0, 30)
title.Position = UDim2.fromOffset(6, 2)
title.BackgroundTransparency = 1
title.Text = "MINECART SCOUT v1.0 - READ ONLY"
title.TextColor3 = Color3.fromRGB(90, 205, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 13
title.Parent = frame

local scanButton = Instance.new("TextButton")
scanButton.Size = UDim2.new(0.48, -8, 0, 36)
scanButton.Position = UDim2.new(0, 6, 0, 36)
scanButton.BackgroundColor3 = Color3.fromRGB(35, 115, 175)
scanButton.Text = "SCAN"
scanButton.TextColor3 = Color3.new(1, 1, 1)
scanButton.Font = Enum.Font.GothamBold
scanButton.TextSize = 13
scanButton.Parent = frame
Instance.new("UICorner", scanButton).CornerRadius = UDim.new(0, 7)

local copyButton = Instance.new("TextButton")
copyButton.Size = UDim2.new(0.48, -8, 0, 36)
copyButton.Position = UDim2.new(0.52, 2, 0, 36)
copyButton.BackgroundColor3 = Color3.fromRGB(45, 135, 85)
copyButton.Text = "COPY REPORT"
copyButton.TextColor3 = Color3.new(1, 1, 1)
copyButton.Font = Enum.Font.GothamBold
copyButton.TextSize = 12
copyButton.Parent = frame
Instance.new("UICorner", copyButton).CornerRadius = UDim.new(0, 7)

local output = Instance.new("TextBox")
output.Position = UDim2.fromOffset(6, 78)
output.Size = UDim2.new(1, -12, 1, -84)
output.BackgroundColor3 = Color3.fromRGB(9, 12, 19)
output.TextColor3 = Color3.fromRGB(225, 232, 242)
output.PlaceholderText = "Enter the Minecart ride, then tap SCAN."
output.Text = "1) Enter the Minecart minigame and wait until the cart is on the track.\n2) Tap SCAN once near the start.\n3) Tap COPY REPORT and send the copied text here.\n4) Repeat scans near a gap, rock, and airborne reward if possible.\n\nThis tool only reads visible UI and nearby object metadata."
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
local function add(lines, s)
    if #lines < 300 then table.insert(lines, s) end
end
local function pathOf(obj)
    local parts, node = {}, obj
    for _ = 1, 8 do
        if not node then break end
        table.insert(parts, 1, node.Name)
        node = node.Parent
    end
    return table.concat(parts, "/")
end

local function scan()
    local lines = {
        "MINECART SCOUT v1.0 - READ ONLY",
        "No buttons clicked; no remotes fired; no prompts activated.",
        "Time: " .. os.date("%Y-%m-%d %H:%M:%S"),
        ""
    }

    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local origin = root and root.Position
    local camera = Workspace.CurrentCamera
    add(lines, "PLAYER position=" .. (origin and tostring(origin) or "not available"))
    add(lines, "CAMERA position=" .. (camera and tostring(camera.CFrame.Position) or "not available"))
    add(lines, "VIEWPORT=" .. (camera and tostring(camera.ViewportSize) or "not available"))
    add(lines, "")

    add(lines, "=== VISIBLE UI (Jump button and labels) ===")
    local roots, seen = {}, {}
    local function addRoot(obj)
        if obj and not seen[obj] then seen[obj] = true; table.insert(roots, obj) end
    end
    addRoot(playerGui)
    addRoot(CoreGui)
    pcall(function() if gethui then addRoot(gethui()) end end)

    local uiCount = 0
    for _, uiRoot in ipairs(roots) do
        local ok, descendants = pcall(function() return uiRoot:GetDescendants() end)
        if ok then
            for _, obj in ipairs(descendants) do
                if obj:IsA("GuiObject") and obj.Visible then
                    local txt = ""
                    if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
                        txt = clean(obj.Text)
                    end
                    local lower = string.lower(txt .. " " .. obj.Name)
                    local relevant = obj:IsA("TextButton") or obj:IsA("ImageButton")
                        or string.find(lower, "jump", 1, true)
                        or string.find(lower, "loot", 1, true)
                        or string.find(lower, "bag", 1, true)
                        or string.find(lower, "cart", 1, true)
                    if relevant and uiCount < 100 then
                        uiCount = uiCount + 1
                        local p, s = obj.AbsolutePosition, obj.AbsoluteSize
                        add(lines, "UI " .. obj.ClassName .. " name=" .. obj.Name .. " text=[" .. string.sub(txt, 1, 90) .. "]")
                        add(lines, "  pos=" .. math.floor(p.X) .. "," .. math.floor(p.Y)
                            .. " size=" .. math.floor(s.X) .. "x" .. math.floor(s.Y)
                            .. " path=" .. pathOf(obj))
                    end
                end
            end
        end
    end
    add(lines, "UI matches=" .. uiCount)
    add(lines, "")

    add(lines, "=== NEARBY TRACK / OBSTACLE / REWARD OBJECTS ===")
    local terms = {"minecart", "cart", "track", "rail", "jump", "gap", "hole", "pit",
        "rock", "stone", "boulder", "obstacle", "loot", "bag", "reward", "sack", "coin"}
    local found, seenParts = 0, {}
    local ok, descendants = pcall(function() return Workspace:GetDescendants() end)
    if ok then
        for _, obj in ipairs(descendants) do
            local name = string.lower(obj.Name)
            local matched = false
            for _, term in ipairs(terms) do
                if string.find(name, term, 1, true) then matched = true; break end
            end
            if matched then
                local part = obj:IsA("BasePart") and obj or obj:FindFirstAncestorWhichIsA("BasePart")
                if part and not seenParts[part] then
                    seenParts[part] = true
                    local dist = origin and (part.Position - origin).Magnitude or nil
                    if not dist or dist <= 180 then
                        found = found + 1
                        if found <= 130 then
                            add(lines, "OBJ class=" .. obj.ClassName .. " name=" .. obj.Name
                                .. " part=" .. part.Name
                                .. " pos=" .. tostring(part.Position)
                                .. " size=" .. tostring(part.Size)
                                .. " distance=" .. (dist and math.floor(dist) or "?"))
                            add(lines, "  path=" .. pathOf(obj))
                        end
                    end
                end
            end
        end
    end
    add(lines, "Object matches=" .. found)
    add(lines, "")
    add(lines, "=== NEXT SCANS TO SEND ===")
    add(lines, "A: near the start of the cart ride.")
    add(lines, "B: while a small gap is approaching.")
    add(lines, "C: while a large gap or rock is approaching.")
    add(lines, "D: near an airborne loot bag.")
    add(lines, "Send reports A-D. Do not send passwords, cookies, or account tokens.")

    lastReport = table.concat(lines, "\n")
    output.Text = lastReport
end

scanButton.MouseButton1Click:Connect(function()
    scanButton.Text = "SCANNING..."
    task.wait()
    local ok, err = pcall(scan)
    scanButton.Text = "SCAN"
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

print("MINECART SCOUT v1.0 loaded. Enter the Minecart minigame and tap SCAN.")
