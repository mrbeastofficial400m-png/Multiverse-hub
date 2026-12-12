-- CarnivalScout.lua | on-screen Carnival object scanner
-- Client-side inspection only. No remotes, collection, or teleporting.

local Players = game:GetService("Players")
local player = Players.LocalPlayer
local guiParent = player:WaitForChild("PlayerGui")

local old = guiParent:FindFirstChild("CarnivalScout")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "CarnivalScout"
gui.ResetOnSpawn = false
gui.Parent = guiParent

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(300, 260)
frame.Position = UDim2.new(0, 12, 0.25, 0)
frame.BackgroundColor3 = Color3.fromRGB(20, 24, 34)
frame.BorderSizePixel = 0
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -48, 0, 32)
title.Position = UDim2.fromOffset(10, 4)
title.BackgroundTransparency = 1
title.Text = "CARNIVAL SCOUT"
title.TextColor3 = Color3.new(1,1,1)
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = frame

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(28, 28)
close.Position = UDim2.new(1, -34, 0, 5)
close.Text = "X"
close.TextColor3 = Color3.new(1,1,1)
close.BackgroundColor3 = Color3.fromRGB(150,55,60)
close.Parent = frame
Instance.new("UICorner", close).CornerRadius = UDim.new(0, 6)

local scan = Instance.new("TextButton")
scan.Size = UDim2.new(1, -20, 0, 34)
scan.Position = UDim2.fromOffset(10, 40)
scan.Text = "SCAN WORLD"
scan.Font = Enum.Font.GothamBold
scan.TextSize = 13
scan.TextColor3 = Color3.new(1,1,1)
scan.BackgroundColor3 = Color3.fromRGB(25,125,190)
scan.Parent = frame
Instance.new("UICorner", scan).CornerRadius = UDim.new(0, 6)

local output = Instance.new("TextBox")
output.Size = UDim2.new(1, -20, 1, -86)
output.Position = UDim2.fromOffset(10, 80)
output.BackgroundColor3 = Color3.fromRGB(9,12,19)
output.TextColor3 = Color3.fromRGB(220,235,245)
output.Font = Enum.Font.Code
output.TextSize = 11
output.TextXAlignment = Enum.TextXAlignment.Left
output.TextYAlignment = Enum.TextYAlignment.Top
output.TextWrapped = false
output.MultiLine = true
output.ClearTextOnFocus = false
output.TextEditable = true
output.Text = "Нажми SCAN WORLD."
output.Parent = frame
Instance.new("UICorner", output).CornerRadius = UDim.new(0, 6)

local function runScan()
    local lines = {}
    local count = 0
    local keywords = {"gem", "carnival", "ticket", "prize", "token"}
    for _, obj in ipairs(workspace:GetDescendants()) do
        local n = string.lower(obj.Name)
        local match = false
        for _, word in ipairs(keywords) do
            if string.find(n, word, 1, true) then match = true break end
        end
        if match then
            count += 1
            if #lines < 55 then
                local pos = ""
                if obj:IsA("BasePart") then
                    pos = string.format(" (%.0f, %.0f, %.0f)", obj.Position.X, obj.Position.Y, obj.Position.Z)
                elseif obj:IsA("Model") then
                    local ok, cf = pcall(function() return obj:GetPivot() end)
                    if ok then pos = string.format(" (%.0f, %.0f, %.0f)", cf.Position.X, cf.Position.Y, cf.Position.Z) end
                end
                table.insert(lines, obj:GetFullName() .. " <" .. obj.ClassName .. ">" .. pos)
            end
        end
    end
    table.insert(lines, 1, "Найдено объектов: " .. count)
    if count > 55 then table.insert(lines, "... показаны первые 55") end
    if count == 0 then table.insert(lines, "Совпадений нет. Возможно, мини-игра ещё не загружена.") end
    output.Text = table.concat(lines, "\n")
end

scan.Activated:Connect(runScan)
close.Activated:Connect(function() gui:Destroy() end)
runScan()
