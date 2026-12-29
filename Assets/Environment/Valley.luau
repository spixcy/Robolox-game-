-- Edit-time conversion of Gardens + Festival. Keep the lot planes, target tracks and landmark gates.
local world = workspace.Starfall
-- Keep the camera inside the tree line even at the highest garden view.
game:GetService("StarterPlayer").CameraMaxZoomDistance = 64
local V, rgb = Vector3.new, Color3.fromHex
local rng = Random.new(572)
local scenery = Instance.new("Model")
scenery.Name = "Valley"
local studs = Enum.SurfaceType.Studs
local function finish(p, color, walls)
	p.Material = Enum.Material.Plastic
	p.Color = rgb(color)
	p.TopSurface = studs
	if walls then
		p.FrontSurface, p.BackSurface = studs, studs
		p.RightSurface, p.LeftSurface = studs, studs
	end
end
local function part(name, pos, size, color, neon)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.Position = pos
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.Color = rgb(color)
	p.Material = neon and Enum.Material.Neon or Enum.Material.SmoothPlastic
	p.Parent = scenery
	return p
end
local function grass(x, z)
	return (math.floor(x / 12) + math.floor(z / 10)) % 2 == 0 and "53df21" or "46da22"
end
local bulbs = { "ff4265", "58faff", "ffbc28", "cb6aff", "49ff90" }
-- Face is the center of the inner edge of a cliff. Soil is continuous behind the relief.
local function rim(face, axis, inward, width, icy)
	local function trim(name, u, height, depth, w, h, d, color, glow)
		local pos = face + axis * u + V(0, height, 0) + inward * depth
		local size = axis.X == 0 and V(d, h, w) or V(w, h, d)
		return part(name, pos, size, color, glow)
	end
	for i = 0, width / 4 - 1 do
		local x = -width / 2 + 2 + i * 4
		for j = 0, 4 do
			if (i + j) % 2 == 0 then
				local p = trim("Clay", x, 2 + 4 * j, 0.045, 4, 4, 0.09, "aa694b")
				finish(p, "aa694b", true)
			end
		end
		local height = rng:NextInteger(1, 6)
		local fringe = trim(
			"Fringe",
			x,
			(icy and 22 or 23.5) - height / 2,
			0.18,
			4,
			(icy and 4 or 1) + height,
			0.4,
			icy and "b3edff" or "52f639"
		)
		fringe.CastShadow = false
		if icy then
			trim("Frost", x, 24, 0.45, 4, 2.4, 1.2, "e3fbff", true)
			if i % 2 == 0 then
				trim("Drop", x, 22.2, 0.52, 1.5, 1.6, 0.95, "d8faff")
				trim("Jewel", x, 23, 1.1, 1.15, 1.4, 0.58, bulbs[1 + i % 5], true)
			end
		end
	end
end
for _, p in world.Meadow:GetChildren() do
	local x, z = p.Position.X, p.Position.Z
	if p.Name == "Earth" or p.Name == "Grass" then
		local inner = math.abs(x) <= 128 and z >= -8 and z <= 120
		local top = inner and 24 or 32
		if p.Name == "Earth" then
			p.Size = V(16, top + 6, 16)
			p.Position = V(x, top / 2 - 3, z)
			finish(p, inner and "96583f" or "824332", true)
		else
			p.Size = V(16, 2, 16)
			p.Position = V(x, top + 1, z)
			finish(p, inner and z == 120 and "d5f7ff" or "55eb39")
		end
	elseif p.Name == "Turf" or p.Name == "Verge" then
		finish(p, grass(x, z))
	elseif p.Name == "Paver" then
		p:Destroy()
	elseif p.Name == "Island" then
		finish(p, "96583f", true)
	end
end
for _, lot in world.Gardens:GetChildren() do
	if lot.Name:match("^Lot%d+$") then
		finish(lot, "49da27")
		for x = -20, 20, 8 do
			for z = -16, 16, 8 do
				if (x + z + 20) % 16 == 0 then
					local tile = part("Turf", lot.Position + V(x, 0.485, z), V(8, 0.12, 8), "50e32a")
					tile.CastShadow = false
					finish(tile, "50e32a")
				end
			end
		end
		lot.Tag.Title.Font = Enum.Font.FredokaOne
	end
end
rim(V(0, 0, 112), Vector3.xAxis, -Vector3.zAxis, 240, true)
for _, side in { -1, 1 } do
	rim(V(side * 120, 0, 56), Vector3.zAxis, -Vector3.xAxis * side, 112, false)
	rim(V(side * 76, 0, 0), Vector3.xAxis, Vector3.zAxis, 88, false)
	for z = -10, -230, -20 do
		local cliff = part("Ridge", V(side * 48, 9, z), V(32, 30, 20), "96583f")
		finish(cliff, "96583f", true)
		finish(part("Crest", V(side * 48, 25, z), V(32, 2, 20), "55eb39"), "55eb39")
	end
	rim(V(side * 32, 0, -120), Vector3.zAxis, -Vector3.xAxis * side, 240, false)
	-- Recessed, stepped alcoves mark each district, clear of the shot volumes.
	for i = 1, 6 do
		local z = 24 - 40 * i
		local tint = ({ "38edff", "75adff", "f882ff" })[math.ceil(i / 2)]
		for j, w in { 10, 8, 6 } do
			local h = 12 - j
			local y = j == 1 and 0 or 10 + (j - 2)
			local depth = j == 1 and h - 1 or 1
			part("Alcove", V(side * 31.68, y + depth / 2, z), V(0.57, depth, w), "172349")
			for _, s in { -1, 1 } do
				part("Sill", V(side * 31.35, y + depth / 2, z + s * (w + 1) / 2), V(1.2, depth, 1), tint)
			end
		end
		part("Keystone", V(side * 31.35, 12.5, z), V(1.2, 1, 6), tint, true)
	end
end
for i = 0, 10, 2 do
	local arcade = world:FindFirstChild("Arcade" .. i)
	if arcade then
		for _, p in arcade:GetChildren() do
			if p.Name == "Paving" then
				local odd = (math.floor(p.Position.X / 8) + math.floor(p.Position.Z / 10)) % 2 == 0
				local tones = ({ { "95ec59", "9bf567" }, { "62e8af", "73edb2" }, { "96c8ff", "a4dbff" } })[1 + math.floor(
					i / 4
				)]
				finish(p, tones[odd and 1 or 2])
			else
				p:Destroy()
			end
		end
	end
end
world.Districts:ClearAllChildren()
world.Details:ClearAllChildren()
local old = world:FindFirstChild(scenery.Name)
if old then
	old:Destroy()
end
scenery.Parent = world
return #scenery:GetChildren()
