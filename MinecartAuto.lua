-- MinecartAuto.lua | Pet Multiverse
-- Client-side visible obstacle detection. No remotes or server-side reward manipulation.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local UIS = game:GetService("UserInputService")
local player = Players.LocalPlayer
if not player then return end

local GUI_NAME = "MinecartAutoGui"
pcall(function() CoreGui[GUI_NAME]:Destroy() end)
pcall(function() player.PlayerGui[GUI_NAME]:Destroy() end)

local gui = Instance.new("ScreenGui")
gui.Name = GUI_NAME
gui.ResetOnSpawn = false
pcall(function() gui.Parent = CoreGui end)
if not gui.Parent then gui.Parent = player:WaitForChild("PlayerGui") end

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(205, 66)
frame.Position = UDim2.new(0, 18, 0.55, -33)
frame.BackgroundColor3 = Color3.fromRGB(28,31,40)
frame.BorderSizePixel = 0
frame.Active = true
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0,10)

local button = Instance.new("TextButton")
button.Size = UDim2.new(1,-12,0,36)
button.Position = UDim2.fromOffset(6,5)
button.BackgroundColor3 = Color3.fromRGB(170,55,55)
button.TextColor3 = Color3.new(1,1,1)
button.Font = Enum.Font.GothamBold
button.TextSize = 14
button.Text = "AUTO MINECART: OFF"
button.BorderSizePixel = 0
button.Parent = frame
Instance.new("UICorner", button).CornerRadius = UDim.new(0,8)

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1,-12,0,16)
status.Position = UDim2.fromOffset(6,44)
status.BackgroundTransparency = 1
status.TextColor3 = Color3.fromRGB(215,220,230)
status.Font = Enum.Font.Gotham
status.TextSize = 10
status.TextXAlignment = Enum.TextXAlignment.Left
status.Text = "Tap AUTO to start"
status.Parent = frame

local dragging, dragStart, startPos = false
frame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging, dragStart, startPos = true, input.Position, frame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
UIS.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local d = input.Position - dragStart
        frame.Position = UDim2.new(startPos.X.Scale,startPos.X.Offset+d.X,startPos.Y.Scale,startPos.Y.Offset+d.Y)
    end
end)

local active = false
local lastJump = 0
local lastScan = 0
local armed = true
local cachedButton
local COOLDOWN = 0.75
local SCAN_INTERVAL = 0.04

local function getJumpButton()
    if cachedButton and cachedButton.Parent and cachedButton.Visible then return cachedButton end
    cachedButton = nil
    local roots = {player:FindFirstChildOfClass("PlayerGui"), CoreGui}
    for _, root in ipairs(roots) do
        if root then
            for _, obj in ipairs(root:GetDescendants()) do
                if (obj:IsA("TextButton") or obj:IsA("ImageButton")) and obj.Visible and obj.Active then
                    local txt = ""
                    pcall(function() txt = tostring(obj.Text) end)
                    local label = string.lower(txt .. " " .. obj.Name)
                    if string.find(label, "jump", 1, true) then
                        cachedButton = obj
                        return obj
                    end
                end
            end
        end
    end
end

local function doJump()
    if os.clock() - lastJump < COOLDOWN then return false end
    local b = getJumpButton()
    local fired = false
    if b then
        fired = pcall(function() b:Activate() end)
    end
    if not fired then
        local char = player.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum and hum.Health > 0 then
            fired = pcall(function()
                hum:ChangeState(Enum.HumanoidStateType.Jumping)
                hum.Jump = true
            end)
        end
    end
    if fired then
        lastJump = os.clock()
        status.Text = "Jump sent"
        return true
    end
    status.Text = "Can't activate Jump"
    return false
end

local function isTrackOrFloor(part)
    local n = string.lower(part.Name)
    return string.find(n,"rail",1,true)
        or string.find(n,"track",1,true)
        or string.find(n,"ground",1,true)
        or string.find(n,"floor",1,true)
end

local function obstacleAhead(char, root, hum)
    local velocity = root.AssemblyLinearVelocity
    local dir = Vector3.new(velocity.X, 0, velocity.Z)
    local speed = dir.Magnitude
    if speed < 2 then
        local look = root.CFrame.LookVector
        dir = Vector3.new(look.X, 0, look.Z)
        speed = dir.Magnitude
    end
    if dir.Magnitude < 0.05 then return false end
    dir = dir.Unit

    -- Look farther ahead and trigger based on travel time, not a fixed 8-stud ray.
    local lookAhead = math.clamp(speed * 0.9 + 12, 18, 42)
    local triggerDistance = math.clamp(speed * 0.42 + 3.5, 7, 17)

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {char}
    params.IgnoreWater = true

    local nearest
    for _, height in ipairs({0.8, 1.6, 2.4}) do
        local origin = root.Position + Vector3.new(0, height, 0)
        local hit = workspace:Raycast(origin, dir * lookAhead, params)
        if hit and hit.Instance and hit.Instance:IsA("BasePart")
            and hit.Instance.CanCollide and not isTrackOrFloor(hit.Instance) then
            if not nearest or hit.Distance < nearest then nearest = hit.Distance end
        end
    end
    if nearest then return true, nearest, triggerDistance end
    return false
end

button.Activated:Connect(function()
    active = not active
    button.Text = active and "AUTO MINECART: ON" or "AUTO MINECART: OFF"
    button.BackgroundColor3 = active and Color3.fromRGB(45,145,85) or Color3.fromRGB(170,55,55)
    status.Text = active and "Watching track..." or "Paused"
    armed = true
end)

RunService.Heartbeat:Connect(function()
    if not active or os.clock() - lastScan < SCAN_INTERVAL then return end
    lastScan = os.clock()
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not hum or not root or hum.Health <= 0 then
        status.Text = "Waiting for cart/character"
        return
    end

    local found, distance, trigger = obstacleAhead(char, root, hum)
    if not found then
        armed = true
        status.Text = "Track clear"
        return
    end

    if distance > trigger + 5 then
        armed = true
        status.Text = string.format("Obstacle %.0f studs", distance)
    elseif distance <= trigger and armed then
        if doJump() then armed = false end
    else
        status.Text = string.format("Obstacle close: %.1f", distance)
    end
end)

print("[MinecartAuto] Loaded. Toggle AUTO MINECART to start.")
