-- CarnivalReport.lua
-- Client-side Carnival explorer. Outputs a text report to the executor console.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer

local function safeFullName(obj)
    local ok, value = pcall(function() return obj:GetFullName() end)
    return ok and value or obj.Name
end

local function positionOf(obj)
    local ok, value = pcall(function()
        if obj:IsA("BasePart") then
            local p = obj.Position
            return string.format("(%.1f, %.1f, %.1f)", p.X, p.Y, p.Z)
        elseif obj:IsA("Model") then
            local p = obj:GetPivot().Position
            return string.format("(%.1f, %.1f, %.1f)", p.X, p.Y, p.Z)
        end
        return nil
    end)
    return ok and value or nil
end

local keywords = {
    "carnival", "gem", "diamond", "ticket", "token", "prize",
    "coin", "orb", "collect", "reward", "booth", "game",
    "spawn", "finish", "exit", "balloon", "duck", "ring"
}

local function matches(text)
    text = string.lower(text)
    for _, word in ipairs(keywords) do
        if string.find(text, word, 1, true) then return true end
    end
    return false
end

local function report(...)
    print("[CARNIVAL REPORT]", ...)
end

report("========== START ==========")
report("Game:", game.Name, "| PlaceId:", game.PlaceId)
report("Player:", player and player.Name or "unknown")

local roots = {
    {name = "Workspace", object = workspace},
    {name = "ReplicatedStorage", object = ReplicatedStorage}
}

for _, root in ipairs(roots) do
    report("--- ROOT:", root.name, "---")
    local children = root.object:GetChildren()
    report("Direct children:", #children)
    for i = 1, math.min(#children, 45) do
        local obj = children[i]
        report("CHILD", obj.Name, "|", obj.ClassName)
    end
end

local found = {}
local total = 0

for _, root in ipairs(roots) do
    local ok, descendants = pcall(function() return root.object:GetDescendants() end)
    if ok then
        for _, obj in ipairs(descendants) do
            local full = safeFullName(obj)
            if matches(obj.Name) or matches(full) then
                total = total + 1
                if #found < 140 then
                    local pos = positionOf(obj)
                    table.insert(found, string.format(
                        "%03d | %s | %s%s",
                        total, obj.ClassName, full, pos and (" | " .. pos) or ""
                    ))
                end
            end
        end
    else
        report("Could not scan", root.name, tostring(descendants))
    end
end

report("========== MATCHES:", total, "==========")
for _, line in ipairs(found) do
    report(line)
end
if total > #found then
    report("Output capped. Additional matches:", total - #found)
end

local templates = ReplicatedStorage:FindFirstChild("CarnivalTemplates")
if templates then
    report("CarnivalTemplates exists. Children:")
    for _, obj in ipairs(templates:GetChildren()) do
        report("TEMPLATE", obj.Name, "|", obj.ClassName)
    end
else
    report("CarnivalTemplates: NOT FOUND")
end

report("========== END REPORT ==========")
