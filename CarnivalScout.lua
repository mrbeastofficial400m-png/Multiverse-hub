-- CarnivalScout.lua | small client-side Carnival scanner
-- Finds locally visible objects whose names contain "gem" or "carnival".
-- Inspection only: does not collect, teleport, or call remotes.

local found = 0
for _, obj in ipairs(workspace:GetDescendants()) do
    local name = string.lower(obj.Name)
    if string.find(name, "gem", 1, true) or string.find(name, "carnival", 1, true) then
        local pos = ""
        if obj:IsA("BasePart") then
            pos = string.format(" | %.1f, %.1f, %.1f", obj.Position.X, obj.Position.Y, obj.Position.Z)
        elseif obj:IsA("Model") then
            local ok, cf = pcall(function() return obj:GetPivot() end)
            if ok then pos = string.format(" | %.1f, %.1f, %.1f", cf.Position.X, cf.Position.Y, cf.Position.Z) end
        end
        print("[CarnivalScout]", obj:GetFullName(), obj.ClassName .. pos)
        found += 1
    end
end
print("[CarnivalScout] Done. Matches:", found)
