-- Install once in Studio Edit. Grow only on the raised banks and outside the plaza paths.
local world = workspace.Starfall
local trees = Instance.new("Model")
trees.Name = "SunleafGrove"
trees.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
local count = 0
local function plant(base, height, pink)
	count += 1
	local model = Instance.new("Model")
	model.Name = if pink then "Blush" else "Sunleaf"
	model:SetAttribute("Height", height)
	model.WorldPivot = CFrame.new(base) * CFrame.Angles(0, count * 2.4, 0)
	local function part(name, pos, size, color, ball)
		local p = Instance.new("Part")
		p.Name = name
		p.Anchored = true
		p.CanCollide = false
		p.CanTouch = false
		p.CanQuery = false
		if ball then
			p.Shape = Enum.PartType.Ball
		end
		p.Material = ball and Enum.Material.Grass or Enum.Material.Wood
		p.Color = Color3.fromHex(color)
		p.Size = size * height
		p.CFrame = model.WorldPivot * CFrame.new(pos * height)
		p.Parent = model
	end
	local v = Vector3.new
	part("Bark", v(0, 0.3, 0), v(0.11, 0.6, 0.11), "955133", false)
	for i = 1, 4 do
		local t = i * math.pi / 2
		part(
			"Crown",
			v(0.215 * math.sin(t), 0.55 + 0.035 * (i % 2), 0.215 * math.cos(t)),
			v(0.43, 0.36, 0.44),
			if pink then (i % 2 == 0 and "f579a4" or "e65685") else (i % 2 == 0 and "309951" or "47ae54"),
			true
		)
	end
	part("Canopy", v(-0.04, 0.76, 0), v(0.62, 0.48, 0.56), pink and "ffb0cc" or "83c747", true)
	model.Parent = trees
end
-- No trees on the arcade sidewalks or beyond the final shooting target.
local banks = {}
for _, part in world.Meadow:GetChildren() do
	if part.Name == "Grass" then
		table.insert(banks, part)
	end
end
assert(#banks > 0, "Build Gardens before Sunleaf")
table.sort(banks, function(a, b)
	if a.Position.Z == b.Position.Z then
		return a.Position.X < b.Position.X
	end
	return a.Position.Z < b.Position.Z
end)
local rng = Random.new(42)
for _, bank in banks do
	local base = bank.Position + Vector3.new(rng:NextNumber(-2, 2), bank.Size.Y / 2, rng:NextNumber(-2, 2))
	local pink = math.floor((bank.Position.X + bank.Position.Z * 2) / 16) % 5 < 2
	plant(base, rng:NextNumber(11, 16) * (pink and 0.90 or 1), pink)
end
for _, side in { -1, 1 } do
	plant(Vector3.new(side * 67, 3, 10), 15, side < 0)
	plant(Vector3.new(side * 102, 3, 11), 14, side > 0)
	plant(Vector3.new(side * 114, 3, 44), 10, side < 0)
	plant(Vector3.new(side * 114, 3, 91), 10, side > 0)
end
for _, zone in world:GetChildren() do
	if
		zone.Name == "Meadow"
		or zone.Name == "Skyline"
		or zone.Name == "LaunchDeck"
		or zone.Name:match("^Arcade%d+$")
	then
		for _, p in zone:GetChildren() do
			if p.Name == "Trunk" or p.Name == "Bloom" or p.Name == "Needles" or p.Name == "Bough" then
				p:Destroy()
			end
		end
	end
end
if world:FindFirstChild(trees.Name) then
	world[trees.Name]:Destroy()
end
trees.Parent = world
return count
