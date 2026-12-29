-- Edit-time migration for the Festival map. Retain the market, range and NPCs.
local world = workspace.Starfall
local gardens = world.Gardens
local V, A = Vector3.new, CFrame.Angles
local rgb = Color3.fromHex
local meadow = world.Meadow
local template = gardens.Lot1.Tag:Clone()
for _, p in world.Districts:GetChildren() do
	if p.Name:match("^Stand%d+_") or p.Name == "Path" then
		p:Destroy()
	end
end
for _, p in world.Details:GetChildren() do
	if p.Name == "Petals" or p.Name == "Leaves" or p.Position.Z >= 37 then
		p:Destroy()
	end
end
local old = { Boundary = true, Training = true, Bullseye = true, Dowel = true, Stand = true }
for _, p in world.LaunchDeck:GetChildren() do
	if old[p.Name] or (p.Position.Z > 30 and math.abs(p.Position.X) > 50) then
		p:Destroy()
	end
end
gardens:ClearAllChildren()
meadow:ClearAllChildren()
local function block(parent, name, x, y, z, w, h, d, color, solid)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = V(w, h, d)
	p.Position = V(x, y, z)
	p.Anchored = true
	p.CanCollide = solid or false
	p.CanQuery = p.CanCollide
	p.CanTouch = false
	p.Color = rgb(color)
	p.Material = Enum.Material.SmoothPlastic
	p.Parent = parent
	return p
end
local function land(...)
	return block(meadow, ...)
end
land("Island", 0, -2, 56, 240, 8, 112, "a75534", true)
for x = -114, 114, 12 do
	for z = 5, 55, 10 do
		land("Turf", x, 2.5, z, 12, 1, 10, (x / 12 + z / 10) % 2 == 1 and "86d956" or "7dd251", true)
	end
end
land("Verge", 0, 2.5, 61, 240, 1, 2, "78c949", true)
land("Verge", 0, 2.5, 107, 240, 1, 10, "78c949", true)
for _, x in { -114, -56, 0, 56, 114 } do
	land("Verge", x, 2.5, 82, math.abs(x) == 114 and 12 or 8, 1, 40, "78c949", true)
end
local rng = Random.new(42)
local function bank(x, z, k, n)
	local y = 9 + k * 10
	land("Earth", x, y / 2 - 3, z, 16, y + 6, 16, k == 0 and "b46943" or "914c33", true)
	land("Grass", x, y + 0.65, z, 16, 1.3, 16, "5eb849", true)
	local s = rng:NextNumber(0.85, 1.55)
	local px, pz = x + rng:NextNumber(-3, 3), z + rng:NextNumber(-3, 3)
	land("Trunk", px, y + 4 * s, pz, 1.65 * s, 6 * s, 1.65 * s, "79432c")
	local pink = n % 5 == 0
	local colors = pink and { "ed709b", "ff95ae", "ffbfd1" } or { "138368", "21b775", "87d64d" }
	for j = 1, 3 do
		local w = (11 - j * 2.1) * s
		land(pink and "Bloom" or "Needles", px, y + (3.2 + 2.35 * j) * s, pz, w, 2.7 * s, w, colors[j]).CFrame *= A(
			0,
			j * 0.22,
			0
		)
	end
end
for k = 0, 1 do
	for i = -8 - k, 8 + k do
		bank(i * 16, 120 + 16 * k, k, i + k)
	end
	for _, s in { -1, 1 } do
		for i = 0, 3 + k do
			bank(s * (72 + i * 16), -8 - k * 16, k, i)
		end
		for i = 0, 6 + k do
			bank(s * (128 + 16 * k), 8 + 16 * i, k, i - k)
		end
	end
end
for _, s in { -1, 1 } do
	land("Boundary", s * 120, 10, 56, 0.4, 34, 112, "ffffff", true).Transparency = 1
	land("Boundary", s * 96, 10, 0, 48, 34, 0.4, "ffffff", true).Transparency = 1
end
land("Boundary", 0, 10, 112, 240, 34, 0.4, "ffffff", true).Transparency = 1
-- Main walk with individual branches aligned with the gate openings.
for j = -12, 12 do
	land("Paver", j * 7.4, 3.025, 32, 7.25, 0.09, 6.6, j % 2 == 0 and "f2d398" or "f8dfab")
end
for i = 1, 4 do
	local x = (i - 2.5) * 56
	local lot = block(gardens, "Lot" .. i, x, 2.5, 82, 48, 1, 40, "63cb52", true)
	local tag = template:Clone()
	tag.StudsOffsetWorldSpace = V(0, 12, 0)
	tag.MaxDistance = 86
	tag.Size = UDim2.fromScale(19, 2.6)
	tag.Title.Text = "OPEN  /  0" .. i
	tag.Parent = lot
	for j = 1, 7 do
		land("Paver", x, 3.025, 33.6 + j * 3.8, 7.8, 0.09, 3.63, j % 2 == 0 and "f2d398" or "f8dfab")
	end
end
return #meadow:GetChildren()
