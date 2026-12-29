-- Studio Edit migration. Run after shaping the banks so roots sit on the finished caps.
local world = workspace.Starfall
local grove = Instance.new("Folder")
grove.Name = "SunleafGrove"
local rng = Random.new(613)
local V = Vector3.new
local quarter = math.pi / 2
local palettes = {
	{ "075340", "08824a", "0aad4e", "22ce46", "58e746", "81f452" },
	{ "064b48", "067854", "099e5c", "0ebf58", "28d85e", "5eeb64" },
	{ "134934", "13723a", "259834", "3fc337", "68dd39", "97ed46" },
}

-- Keep the silhouette chunky but merge each solid run of voxels into a single block.
local function planter(name, base, scale)
	local plant = Instance.new("Model")
	plant.Name = name
	plant.WorldPivot = CFrame.new(base) * CFrame.Angles(0, rng:NextInteger(0, 3) * quarter, 0)
	plant.Parent = grove
	return function(label, x, y, z, w, h, d, color, turn)
		local p = Instance.new("Part")
		p.Name = label
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.CastShadow = w * h * d >= 12
		p.Material = Enum.Material.SmoothPlastic
		p.Color = Color3.fromHex(color)
		p.Size = V(w, h, d) * scale
		p.CFrame = plant.WorldPivot
			* CFrame.Angles(0, (turn or 0) * quarter, 0)
			* CFrame.new(V(x, y + h / 2, z) * scale)
		p.Parent = plant
	end
end

local trees, shrubs = 0, 0
local function oak(base, height, distant)
	trees += 1
	local block = planter("Oak", base, height / 16)
	local leaf = palettes[rng:NextInteger(1, #palettes)]
	block("Bark", 0, 0, 0, 2.4, 8, 2.4, "4d3035")
	if not distant then
		block("Root", -0.45, 0, 1.5, 1.1, 2, 0.6, "724539")
		block("Root", 1.5, 0, -0.4, 0.6, 1.5, 1.4, "633a34")
		block("Fork", -1.8, 5, 0, 1.2, 3, 1.5, "663935")
		block("Fork", 0.2, 6, -1.8, 1.6, 2, 1.2, "392438")
	end
	block("Shade", 0, 8, 0, 10, 1, 10, leaf[1])
	block("Crown", 0, 9, 0, 10, 2.5, 10, leaf[3])
	block("Crown", 0, 11.5, 0, 8, 2, 8, leaf[4])
	block("Crown", -0.5, 13.5, 0, 6, 1.5, 5, leaf[5])
	block("Tip", -1, 15, -0.5, 3, 1, 3, leaf[6])
	for side = 0, 3 do
		local shift = rng:NextInteger(-1, 1)
		local extent = rng:NextInteger(1, 2)
		local drop = rng:NextInteger(0, 2) * 0.5
		block("Bough", shift, 8 - drop, 5 + extent / 2, 6, 2.5 + drop, extent, leaf[2], side)
		block("Frond", -shift, 11.5, 4.5, 5, 1.5, 1, leaf[4], side)
		if not distant then
			block("Sprig", shift - 1.5, 10.5, 5 + extent / 2, 3, 1.5, extent, leaf[3], side)
			block("Sprig", shift + 1.5, 8.5, 5.5 + extent, 2, 2.5, 1, leaf[3], side)
			block("Tip", 2.25, 13.5, 3.25, 1.5, 1, 1.5, leaf[5], side)
		end
	end
end

local function shrub(base)
	shrubs += 1
	local block = planter("Azalea", base, rng:NextNumber(0.75, 1.1))
	local bloom = ({ "ff518e", "ffa837", "6bcfff", "d895ff" })[rng:NextInteger(1, 4)]
	block("Shade", 0, 0, 0, 4, 1.5, 3, "076e52")
	block("Leaves", -0.5, 1.5, 0, 3, 1, 2, "29bb4a")
	block("Leaves", 1.5, 1.5, 0.25, 1, 0.5, 2, "53d648")
	block("Leaves", 0.25, 0.5, 1.75, 2.5, 1.25, 0.5, "199047")
	block("Leaves", -2.5, 0.25, 0.25, 1, 1.5, 1.5, "128440")
	block("Bud", -1, 2.5, 0.25, 0.75, 0.5, 0.75, bloom)
	block("Bud", 0.5, 1.75, 1.3, 0.6, 0.6, 0.6, bloom)
end

local banks = {}
for _, part in world.Meadow:GetChildren() do
	if part.Name == "Grass" and part:IsA("BasePart") then
		table.insert(banks, part)
	end
end
assert(#banks > 0, "Expected Meadow grass banks")
table.sort(banks, function(a, b)
	if a.Position.Z == b.Position.Z then
		return a.Position.X < b.Position.X
	end
	return a.Position.Z < b.Position.Z
end)
for i, bank in banks do
	local top = bank.Position + V(0, bank.Size.Y / 2, 0)
	local backRow = math.abs(top.X) > 136 or top.Z > 128 or top.Z < -16
	oak(top + V(rng:NextInteger(-2, 2), 0, rng:NextInteger(-2, 2)), rng:NextInteger(12, 17), backRow)
	if not backRow and i % 2 == 0 then
		shrub(top + V(-4, 0, 4))
	end
end
for _, side in { -1, 1 } do
	oak(V(side * 56, 26, -8), 13)
	for z = -10, -230, -20 do
		oak(V(side * rng:NextInteger(38, 42), 26, z + rng:NextInteger(-1, 1)), rng:NextInteger(11, 16), true)
	end
	for _, site in { { 67, 10, 15 }, { 102, 11, 14 }, { 114, 44, 11 }, { 114, 91, 11 } } do
		local base = V(side * site[1], 3, site[2])
		oak(base, site[3])
		shrub(base + V(0, 0, 4))
		shrub(base + V(side * 2, 0, -4))
	end
	-- Leave the central target tracks and three cross-range arches clear.
	for _, z in { -31, -59, -103, -134, -179, -211 } do
		oak(V(side * 26, 0, z), rng:NextNumber(8, 9))
		shrub(V(side * 25, 0, z + 5))
		shrub(V(side * 25, 0, z - 5))
	end
end

local old = world:FindFirstChild(grove.Name)
if old then
	old:Destroy()
end
grove.Parent = world
return { trees = trees, shrubs = shrubs, parts = #grove:GetDescendants() - trees - shrubs }
