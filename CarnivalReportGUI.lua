-- CarnivalReportGUI.lua
-- Client-side Carnival explorer with an on-screen report window.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CoreGui = game:GetService("CoreGui")
local player = Players.LocalPlayer

local function makeGui()
    local old
    pcall(function()
        local parent = (gethui and gethui()) or CoreGui
        old = parent:FindFirstChild("CarnivalReportGUI")
        if old then old:Destroy() end
    end)

    local gui = Instance.new("ScreenGui")
    gui.Name = "CarnivalReportGUI"
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 999999
    gui.IgnoreGuiInset = true

    local parented = false
    pcall(function()
        local hui = gethui and gethui()
        if hui then
            gui.Parent = hui
            parented = true
        end
    end)
    if not parented then
        local ok = pcall(function()
            gui.Parent = CoreGui
            parented = true
        end)
        if not ok then
            gui.Parent = player:WaitForChild("PlayerGui")
            parented = true
        end
    end

    local frame = Instance.new("Frame")
    frame.Name = "Main"
    frame.Size = UDim2.new(0, 540, 0, 390)
    frame.Position = UDim2.new(0.5, -270, 0.5, -195)
    frame.BackgroundColor3 = Color3.fromRGB(24, 27, 35)
    frame.BorderSizePixel = 0
    frame.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = frame

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -52, 0, 38)
    title.Position = UDim2.new(0, 12, 0, 4)
    title.BackgroundTransparency = 1
    title.Text = "CARNIVAL REPORT"
    title.TextColor3 = Color3.fromRGB(255, 205, 75)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 18
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = frame

    local close = Instance.new("TextButton")
    close.Size = UDim2.new(0, 34, 0, 30)
    close.Position = UDim2.new(1, -42, 0, 8)
    close.BackgroundColor3 = Color3.fromRGB(170, 55, 60)
    close.Text = "X"
    close.TextColor3 = Color3.new(1, 1, 1)
    close.Font = Enum.Font.GothamBold
    close.TextSize = 16
    close.Parent = frame
    close.MouseButton1Click:Connect(function() gui:Destroy() end)

    local scan = Instance.new("TextButton")
    scan.Size = UDim2.new(0, 130, 0, 32)
    scan.Position = UDim2.new(0, 12, 0, 46)
    scan.BackgroundColor3 = Color3.fromRGB(45, 125, 85)
    scan.Text = "SCAN WORLD"
    scan.TextColor3 = Color3.new(1, 1, 1)
    scan.Font = Enum.Font.GothamBold
    scan.TextSize = 13
    scan.Parent = frame

    local copy = Instance.new("TextButton")
    copy.Size = UDim2.new(0, 110, 0, 32)
    copy.Position = UDim2.new(0, 150, 0, 46)
    copy.BackgroundColor3 = Color3.fromRGB(65, 90, 145)
    copy.Text = "COPY TEXT"
    copy.TextColor3 = Color3.new(1, 1, 1)
    copy.Font = Enum.Font.GothamBold
    copy.TextSize = 13
    copy.Parent = frame

    local status = Instance.new("TextLabel")
    status.Size = UDim2.new(1, -285, 0, 32)
    status.Position = UDim2.new(0, 270, 0, 46)
    status.BackgroundTransparency = 1
    status.Text = "Ready"
    status.TextColor3 = Color3.fromRGB(205, 210, 220)
    status.Font = Enum.Font.Gotham
    status.TextSize = 12
    status.TextXAlignment = Enum.TextXAlignment.Left
    status.Parent = frame

    local output = Instance.new("TextBox")
    output.Name = "Report"
    output.Size = UDim2.new(1, -24, 1, -94)
    output.Position = UDim2.new(0, 12, 0, 84)
    output.BackgroundColor3 = Color3.fromRGB(14, 16, 22)
    output.TextColor3 = Color3.fromRGB(225, 230, 238)
    output.PlaceholderColor3 = Color3.fromRGB(150, 155, 165)
    output.Text = "GUI loaded successfully. Press SCAN WORLD."
    output.PlaceholderText = ""
    output.ClearTextOnFocus = false
    output.MultiLine = true
    output.TextEditable = true
    output.TextWrapped = false
    output.TextXAlignment = Enum.TextXAlignment.Left
    output.TextYAlignment = Enum.TextYAlignment.Top
    output.Font = Enum.Font.Code
    output.TextSize = 13
    output.Parent = frame

    local outCorner = Instance.new("UICorner")
    outCorner.CornerRadius = UDim.new(0, 6)
    outCorner.Parent = output

    return gui, scan, copy, output, status
end

local ok, gui, scanButton, copyButton, outputBox, statusLabel = pcall(makeGui)
if not ok then
    warn("[CarnivalReportGUI] GUI creation failed:", tostring(gui))
    return
end

local keywords = {
    "carnival", "gem", "diamond", "ticket", "token", "prize",
    "coin", "orb", "collect", "reward", "booth", "game",
    "spawn", "finish", "exit", "balloon", "duck", "ring"
}

local function matches(value)
    value = string.lower(value)
    for _, word in ipairs(keywords) do
        if string.find(value, word, 1, true) then return true end
    end
    return false
end

local function getPosition(obj)
    local okPos, result = pcall(function()
        local p
        if obj:IsA("BasePart") then
            p = obj.Position
        elseif obj:IsA("Model") then
            p = obj:GetPivot().Position
        end
        if p then return string.format(" | (%.1f, %.1f, %.1f)", p.X, p.Y, p.Z) end
        return ""
    end)
    return okPos and result or ""
end

local lastReport = "Carnival GUI loaded."
local function scanWorld()
    statusLabel.Text = "Scanning..."
    local lines = {}
    local function add(s)
        if #lines < 180 then table.insert(lines, s) end
    end

    add("CARNIVAL WORLD REPORT")
    add("Game: " .. tostring(game.Name) .. " | PlaceId: " .. tostring(game.PlaceId))
    add("Player: " .. tostring(player and player.Name or "unknown"))
    add("")

    for _, root in ipairs({workspace, ReplicatedStorage}) do
        add("== " .. root.Name .. " direct children ==")
        local children = root:GetChildren()
        add("Count: " .. tostring(#children))
        for i = 1, math.min(#children, 35) do
            local obj = children[i]
            add("  " .. obj.Name .. " [" .. obj.ClassName .. "]")
        end
        add("")
    end

    local total = 0
    local roots = {workspace, ReplicatedStorage}
    for _, root in ipairs(roots) do
        local okDesc, descendants = pcall(function() return root:GetDescendants() end)
        if okDesc then
            for _, obj in ipairs(descendants) do
                local full = obj:GetFullName()
                if matches(obj.Name) or matches(full) then
                    total = total + 1
                    if total <= 100 then
                        add(string.format("%03d | %s | %s%s", total, obj.ClassName, full, getPosition(obj)))
                    end
                end
            end
        else
            add("Scan error at " .. root.Name .. ": " .. tostring(descendants))
        end
    end

    add("")
    add("Matched objects: " .. tostring(total))
    local templates = ReplicatedStorage:FindFirstChild("CarnivalTemplates")
    if templates then
        add("CarnivalTemplates found:")
        for _, obj in ipairs(templates:GetChildren()) do
            add("  " .. obj.Name .. " [" .. obj.ClassName .. "]")
        end
    else
        add("CarnivalTemplates not found in ReplicatedStorage")
    end

    lastReport = table.concat(lines, "\n")
    outputBox.Text = lastReport
    statusLabel.Text = "Done | " .. tostring(total) .. " matches"
end

scanButton.MouseButton1Click:Connect(function()
    local success, err = pcall(scanWorld)
    if not success then
        statusLabel.Text = "Scan error"
        outputBox.Text = "Scan failed: " .. tostring(err)
    end
end)

copyButton.MouseButton1Click:Connect(function()
    local copied = false
    pcall(function()
        if setclipboard then
            setclipboard(lastReport)
            copied = true
        end
    end)
    statusLabel.Text = copied and "Copied!" or "Select text and copy manually"
end)

outputBox.Text = "GUI loaded successfully. Press SCAN WORLD."
statusLabel.Text = "GUI ready"
print("[CarnivalReportGUI] Loaded. The on-screen window should be visible.")
