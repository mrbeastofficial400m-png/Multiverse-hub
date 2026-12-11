-- PET MULTIVERSE HUB v0.1
-- UI prototype for Delta. Rank Auto toggle is visual only; task automation is not implemented yet.

local Players = game:GetService("Players")
local player = Players.LocalPlayer

local coreGui = game:GetService("CoreGui")
local old = coreGui:FindFirstChild("PetMultiverseHub")
if old then
    old:Destroy()
end

local gui = Instance.new("ScreenGui")
gui.Name = "PetMultiverseHub"
gui.ResetOnSpawn = false
gui.Parent = coreGui

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(280, 190)
main.Position = UDim2.new(0.5, -140, 0.5, -95)
main.BackgroundColor3 = Color3.fromRGB(25, 28, 40)
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = main

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -45, 0, 42)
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
toggle.Position = UDim2.fromOffset(15, 65)
toggle.Size = UDim2.new(1, -30, 0, 45)
toggle.BackgroundColor3 = Color3.fromRGB(55, 60, 75)
toggle.Text = "RANK AUTO: OFF"
toggle.TextColor3 = Color3.new(1, 1, 1)
toggle.TextSize = 15
toggle.Font = Enum.Font.GothamBold
toggle.Parent = main
Instance.new("UICorner", toggle).CornerRadius = UDim.new(0, 8)

local status = Instance.new("TextLabel")
status.Position = UDim2.fromOffset(10, 125)
status.Size = UDim2.new(1, -20, 0, 35)
status.BackgroundTransparency = 1
status.Text = "Status: UI prototype"
status.TextColor3 = Color3.fromRGB(190, 195, 210)
status.TextSize = 12
status.Font = Enum.Font.Gotham
status.Parent = main

local enabled = false
toggle.MouseButton1Click:Connect(function()
    enabled = not enabled
    if enabled then
        toggle.Text = "RANK AUTO: ON"
        toggle.BackgroundColor3 = Color3.fromRGB(30, 155, 90)
        status.Text = "Status: UI only (not automated)"
    else
        toggle.Text = "RANK AUTO: OFF"
        toggle.BackgroundColor3 = Color3.fromRGB(55, 60, 75)
        status.Text = "Status: UI prototype"
    end
end)

local minimized = false
minimize.MouseButton1Click:Connect(function()
    minimized = not minimized
    toggle.Visible = not minimized
    status.Visible = not minimized
    main.Size = minimized and UDim2.fromOffset(280, 45) or UDim2.fromOffset(280, 190)
    minimize.Text = minimized and "+" or "-"
end)

print("PET MULTIVERSE HUB loaded!")
