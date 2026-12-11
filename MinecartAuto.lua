-- MinecartAuto.lua | Pet Multiverse
-- Visible client-side helper: detects nearby collidable obstacles and activates Jump!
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
frame.Size = UDim2.fromOffset(190, 62)
frame.Position = UDim2.new(0, 18, 0.55, -31)
frame.BackgroundColor3 = Color3.fromRGB(28,31,40)
frame.BorderSizePixel = 0
frame.Active = true
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0,10)

local button = Instance.new("TextButton")
button.Size = UDim2.new(1,-12,0,34)
button.Position = UDim2.fromOffset(6,6)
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
status.Position = UDim2.fromOffset(6,42)
status.BackgroundTransparency = 1
status.TextColor3 = Color3.fromRGB(215,220,230)
status.Font = Enum.Font.Gotham
status.TextSize = 10
status.TextXAlignment = Enum.TextXAlignment.Left
status.Text = "Waiting for Minecart..."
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

local active, lastJump, lastScan = false, 0, 0
local COOLDOWN, INTERVAL = 1.25, 0.08
local cachedButton

local function getJumpButton()
    if cachedButton and cachedButton.Parent then return cachedButton end
    cachedButton = nil
    for _, root in ipairs({player:FindFirstChildOfClass("PlayerGui"), CoreGui}) do
        if root then
            for _, obj in ipairs(root:GetDescendants()) do
                if obj:IsA("TextButton") or obj:IsA("ImageButton") then
                    local txt = ""
                    pcall(function() txt = tostring(obj.Text) end)
                    if string.find(string.lower(txt), "jump", 1, true) then
                        cachedButton = obj
                        return obj
                    end
                end
            end
        end
    end
end

local function jump()
    if os.clock()-lastJump < COOLDOWN then return end
    local b = getJumpButton()
    if b then
        local ok = pcall(function() b:Activate() end)
        if ok then lastJump=os.clock(); status.Text="Jump activated"; return end
    end
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health > 0 then hum.Jump=true; lastJump=os.clock(); status.Text="Jump input sent"
    else status.Text="Jump button not found" end
end

local function obstacleAhead(char, root, hum)
    local vel = root.AssemblyLinearVelocity
    local dir = Vector3.new(vel.X,0,vel.Z)
    if dir.Magnitude < 1.5 then
        dir = Vector3.new(hum.MoveDirection.X,0,hum.MoveDirection.Z)
    end
    if dir.Magnitude < 0.1 then
        dir = Vector3.new(root.CFrame.LookVector.X,0,root.CFrame.LookVector.Z)
    end
    if dir.Magnitude < 0.1 then return false end
    dir = dir.Unit
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {char}
    params.IgnoreWater = true
    for _, h in ipairs({0.7,1.5,2.3}) do
        local hit = workspace:Raycast(root.Position+Vector3.new(0,h,0),dir*8,params)
        if hit and hit.Distance > 2.5 and hit.Instance.CanCollide then
            local n = string.lower(hit.Instance.Name)
            if not (string.find(n,"rail",1,true) or string.find(n,"track",1,true) or string.find(n,"ground",1,true)) then
                return true, hit.Distance
            end
        end
    end
    return false
end

button.Activated:Connect(function()
    active = not active
    button.Text = active and "AUTO MINECART: ON" or "AUTO MINECART: OFF"
    button.BackgroundColor3 = active and Color3.fromRGB(45,145,85) or Color3.fromRGB(170,55,55)
    status.Text = active and "Scanning for obstacles..." or "Paused"
end)

RunService.Heartbeat:Connect(function()
    if not active or os.clock()-lastScan < INTERVAL then return end
    lastScan=os.clock()
    local char=player.Character
    local hum=char and char:FindFirstChildOfClass("Humanoid")
    local root=char and char:FindFirstChild("HumanoidRootPart")
    if not hum or not root or hum.Health<=0 then status.Text="Waiting for character..."; return end
    local found, dist=obstacleAhead(char,root,hum)
    if found then status.Text=string.format("Obstacle %.1f studs ahead",dist); jump()
    else status.Text="Scanning ahead..." end
end)

print("[MinecartAuto] Loaded. Toggle AUTO MINECART to start.")
