local R = game.ReplicatedStorage.Starfall
local root = workspace.Starfall
if root:FindFirstChild("Keepers") then
	root.Keepers:Destroy()
end
local shops = Instance.new("Folder")
shops.Name = "Keepers"
shops.Parent = root
for _, s in { -1, 1 } do
	local m = require(R.Spirit)(s == -1 and 4 or 5)
	m.Name = s == -1 and "Artificer" or "Curator"
	m:PivotTo(CFrame.new(44 * s, 6.8, 13.9) * CFrame.Angles(0, math.pi, 0))
	m.Parent = shops
end
require(R.Lens)(shops, CFrame.new(-44, 8, 17) * CFrame.Angles(0, 0, 0.28), 3)
return #shops:GetDescendants()
