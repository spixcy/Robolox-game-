-- Run in Edit on the starter Baseplate. Rebuilds only our named scenery.
local W = workspace
local V, C, A = Vector3.new, CFrame.new, CFrame.Angles
local rgb = Color3.fromHex
local pi = math.pi
local rng = Random.new(541)
local prev = W:FindFirstChild("Starfall")
if prev then
	prev:Destroy()
end
local function group(parent, name, kind)
	local m = Instance.new(kind or "Model")
	m.Name = name
	m.Parent = parent
	return m
end
local root = group(W, "Starfall", "Folder")
local zone
local function begin(name)
	if zone then
		zone.Parent = root
		task.wait()
	end
	zone = group(nil, name)
end
local navy, slate, cream, amber, red, jade, wood =
	"192342", "344568", "fff1cc", "ffb42a", "ee4141", "03dfb8", "934533"
local function part(name, x, y, z, w, h, d, color, kind, rot)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Size = V(w, h, d)
	p.CFrame = C(x, y, z) * (rot or C())
	p.Color = rgb(color)
	p.Material = kind == "glow" and Enum.Material.Neon or Enum.Material.SmoothPlastic
	if kind == "stud" then
		p.TopSurface = Enum.SurfaceType.Studs
	end
	if kind == "orb" then
		p.Shape = Enum.PartType.Ball
	end
	if kind == "disc" then
		p.Shape = Enum.PartType.Cylinder
		p.CFrame *= A(0, 0, pi / 2)
	end
	p.CanCollide = kind == "solid" or kind == "stud"
	p.CanTouch = false
	p.CanQuery = p.CanCollide
	p.Parent = zone
	return p
end
local function sign(name, x, y, z, title, color, dist, width)
	local p = part(name, x, y, z, 0.2, 0.2, 0.2, navy)
	p.Transparency = 1
	local g = group(p, "Tag", "BillboardGui")
	g.Size = UDim2.fromScale(width or 13, 2.8)
	g.MaxDistance = dist or 90
	g.LightInfluence = 0
	local label = group(g, "Title", "TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.TextScaled = true
	label.Font = Enum.Font.GothamBlack
	label.TextColor3 = rgb(color)
	label.Text = title
	local line = group(label, "Ink", "UIStroke")
	line.Color = rgb("10162f")
	line.Thickness = 2
	return p
end
local function tree(x, y, z, s, pink)
	part("Trunk", x, y + 2 * s, z, 1.4 * s, 4.6 * s, 1.4 * s, wood)
	if pink then
		for k = -1, 1 do
			part(
				"Bough",
				x + k * 1.15 * s,
				y + 4 * s,
				z,
				0.8 * s,
				4 * s,
				0.8 * s,
				wood,
				nil,
				A(0, 0, -0.65 * k)
			)
			part(
				"Bloom",
				x + k * 2.6 * s,
				y + (6 - math.abs(k)) * s,
				z + k * s,
				4.3 * s,
				3.7 * s,
				4.5 * s,
				k == 1 and "ff83ae" or "ff99c5",
				"stud",
				A(0, k * 0.34, 0)
			)
		end
		part("Bloom", x, y + 8 * s, z, 4.6 * s, 2 * s, 4 * s, "ffbfd8", "stud")
	else
		for k = 1, 3 do
			local w = (8 - 1.7 * k) * s
			part(
				"Needles",
				x,
				y + (1.4 + 2 * k) * s,
				z,
				w,
				2.5 * s,
				w,
				({ "01976f", "18be69", "8ce442" })[k],
				"stud",
				A(0, 0.2 * k, 0)
			)
		end
	end
end
begin("Meadow")
if W:FindFirstChild("Baseplate") then
	W.Baseplate.Parent = game.ServerStorage
end
local spawn = W.SpawnLocation
spawn.Size = V(5, 0.4, 5)
spawn.CFrame = C(0, 3, 32)
spawn.Transparency = 1
spawn.Duration = 0
spawn.CanCollide = false
for _, i in spawn:GetChildren() do
	if i:IsA("Decal") then
		i.Transparency = 1
	end
end
part("Island", 0, -3, 34, 144, 10, 76, "a54f32", "solid")
for i = -9, 8 do
	for j = 0, 8 do
		part("Turf", i * 8 + 4, 2.5, j * 8 + 4, 8, 1, 8, (i + j) % 2 == 0 and "87df39" or "9ce53a", "stud")
	end
end
for k = 0, 2 do
	for i = -5, 5 do
		local y = 8 + k * 9
		local x = i * 16
		local function bank(a, b)
			part("Earth", a, y / 2 - 3, b, 16, y + 6, 16, k % 2 == 0 and "aa5134" or wood, "stud")
			part("Grass", a, y + 0.7, b, 16, 1.4, 16, "63ce39", "stud")
			for v = -1, 1 do
				part("Lip", a + v * 4.6, y, b - 7.9, 2, rng:NextNumber(2, 5), 0.4, "63ce39")
			end
			tree(a + rng:NextInteger(-4, 4), y + 1.4, b, rng:NextNumber(0.65, 1.65), i % 4 == 0)
		end
		bank(x, 80 + k * 16)
		if i < 0 then
			for _, s in { -1, 1 } do
				bank(s * (80 + k * 16), i * 16 + 88)
			end
		end
	end
end
begin("LaunchDeck")
part("Launch", 0, 3.1, 3, 66, 0.3, 6, amber, "stud")
part("Line", 0, 3.3, 0.45, 66, 0.12, 0.45, cream, "glow")
part("Safety", 0, 6, 0, 144, 20, 0.35, navy, "solid").Transparency = 1
part("Boundary", 0, 5, 72, 144, 24, 0.35, navy, "solid").Transparency = 1
for _, s in { -1, 1 } do
	part("Boundary", 72 * s, 6, 36, 0.35, 24, 72, navy, "solid").Transparency = 1
	for i = 1, 5 do
		part("Chevron", s * 1.25, 3.12, 7 + i * 4, 0.85, 0.25, 3.7, cream, "glow", A(0, -s * 0.85, 0))
	end
	for i = 1, 4 do
		part("Post", s * (22 + i * 10), 5, 1, 1.6, 5, 1.6, red, "stud")
		part("Cap", s * (22 + i * 10), 7.6, 1, 2, 0.5, 2, navy)
		if i < 4 then
			part("Rail", s * (27 + i * 10), 5, 1, 10, 0.75, 0.85, wood)
		end
	end
	tree(s * 64, 3, 7, 1.9, true)
	tree(s * 66, 3, 40, 1.8, true)
end
for i = 1, 3 do
	part(
		"Pad",
		0,
		3.02 + i * 0.08,
		32,
		0.13,
		12 - i * 1.6,
		12 - i * 1.6,
		({ navy, jade, slate })[i],
		"disc"
	)
end
local function booth(x, color, title, code)
	for _, s in { -1, 1 } do
		part("Frame", x + s * 6, 7, 14, 0.9, 8, 0.9, wood, "solid")
		part("Lamp", x + s * 6, 9, 16, 1.5, 2, 1.5, amber, "glow")
	end
	part("Counter", x, 4.7, 16, 13, 3.4, 2, wood, "stud")
	part("Trim", x, 6.5, 16, 14, 0.45, 2.5, cream)
	part("Board", x, 7, 10, 13, 8, 1, navy, "solid")
	for i = -3, 3 do
		part("Awning", x + i * 2, 11.8, 14, 2, 1, 9, i % 2 == 0 and color or cream, "stud", A(0.19, 0, 0))
		part("Valance", x + i * 2, 10.55, 18, 2, 1.2, 0.5, i % 2 == 0 and color or cream)
	end
	sign(code, x, 14, 15, title, color)
	local a = part(code .. "Prompt", x, 6.7, 18, 1, 1, 1, cream)
	a.Transparency = 1
	local p = group(a, "Interact", "ProximityPrompt")
	p.ActionText = title
	p.ObjectText = "Festival market"
	p.RequiresLineOfSight = false
	p.MaxActivationDistance = 10
end
booth(-44, jade, "GEAR", "Gear")
booth(44, "ff8ce2", "ROSTER", "Roster")
for _, s in { -1, 1 } do
	local x = s * 19
	part("Stand", x, 3.35, 21, 0.7, 6, 6, navy, "disc")
	part("Stand", x, 3.8, 21, 0.3, 5, 5, amber, "disc")
	local pole = part("Dowel", x, 6, 21, 1.1, 5, 1.1, wood, "stud")
	for i, c in { navy, cream, red, cream, red } do
		local d = 6 - i * 0.98
		part("Bullseye", x, 8, 21 + i * 0.2, 0.4, d, d, c, "disc", A(pi / 2, 0, 0))
	end
	sign("Training", x, 12.4, 21, "TRAIN   +20", amber, 60, 12)
	local p = group(pole, "Practice", "ProximityPrompt")
	p.ActionText = "Train range"
	p.RequiresLineOfSight = false
	p.MaxActivationDistance = 10
end
begin("Gardens")
for i, x in { -48, -16, 16, 48 } do
	for _, s in { -1, 1 } do
		part("Fence", x + s * 15, 5, 56, 1, 1.4, 25, wood, "solid")
		part("Fence", x + s * 10, 5, 44, 10, 1.4, 0.9, wood, "solid")
	end
	part("Fence", x, 5, 68, 30, 1.4, 1, wood, "solid")
	for _, dx in { -15, -5, 5, 15 } do
		for _, z in { 44, 68 } do
			part("Post", x + dx, 5, z, 1.7, 4, 1.7, wood, "stud")
			part("Cap", x + dx, 7, z, 2, 0.6, 2, amber)
		end
	end
	sign("Lot" .. i, x, 13, 62, "OPEN  /  0" .. i, cream, 78, 22)
	for j = -1, 1 do
		local xx = x + 9 * j
		part("Base", xx, 3.6, 56, 1.2, 7.5, 7.5, slate, "disc")
		part("Halo", xx, 4.3, 56, 0.3, 6.8, 6.8, jade, "disc")
		part("Socket", xx, 4.6, 56, 0.4, 6, 6, navy, "disc")
	end
end
local styles = {
	{ "ff6655", "fff1c6", "295591", "f6bf85", "ffc991" },
	{ "35cfce", "c1edff", "365cb6", "85cbef", "97dbff" },
	{ "ac6aed", "ffe3fc", "6238ab", "e9ade6", "f9c6ef" },
}
for i = 0, 11 do
	if i % 2 == 0 then
		begin("Arcade" .. i)
	end
	local z = -10 - i * 20
	local pal = styles[1 + math.floor(i / 4)]
	for k = -4, 3 do
		for j = 0, 1 do
			part("Paving", k * 8 + 4, -0.5, z - 5 + j * 10, 8, 1, 10, pal[4 + (j + k) % 2], "stud")
		end
	end
	for _, s in { -1, 1 } do
		local x = 44 * s
		local tint = i % 2 == 0 and pal[1] or pal[3]
		part("Stream", s * 30, 0, z, 4, 0.25, 20, "1ccfe4")
		part("Border", s * 27.5, 0.1, z, 1, 0.4, 20, cream)
		part("Lane", s * 17, 0.035, z, 1, 0.06, 7, cream)
		part("Porch", x - 3 * s, 0.5, z, 18, 1, 20, slate, "stud")
		local height = 21 + rng:NextInteger(0, 3) * 4
		part("Shop", x, height / 2, z, 17, height, 19.9, pal[2], "stud")
		part("Shadow", x - 8.6 * s, 5, z, 0.3, 9, 16, navy)
		for _, v in { -1, 1 } do
			part("Beam", x - 10 * s, 6, z + v * 9, 1.2, 12, 1.2, red)
			part("Paper", x - 8.9 * s, 5, z + v * 5, 0.4, 7, 4, amber, "glow")
			for a = 1, 3 do
				part("Lattice", x - 9.2 * s, 1.5 + a * 1.7, z + v * 5, 0.3, 0.35, 4, wood)
			end
			part("String", x - 12 * s, 8, z + v * 7, 0.16, 3, 0.16, navy)
			part("Light", x - 12 * s, 6.5, z + v * 7, 1.65, 2.4, 1.65, "ff7b33", "glow")
			part("Tassel", x - 12 * s, 5, z + v * 7, 0.5, 0.8, 0.5, red)
		end
		for k = -2, 2 do
			part("Curtain", x - 11 * s, 8.4, z + k * 2, 1, 2.4, 1.9, k % 2 == 0 and tint or cream)
			part("Window", x - 8.6 * s, 16, z + k * 3, 0.4, 5, 2.4, slate)
			part("Glint", x - 8.9 * s, 16.8, z + k * 3, 0.3, 1.6, 2.4, "81e6ff")
		end
		for _, y in { 11, height } do
			part("Eaves", x - 1 * s, y, z, 23, 1.4, 20, navy, "stud")
			part("Gilt", x - 1 * s, y - 0.8, z, 23, 0.3, 20, amber)
			part("Roof", x - 1 * s, y + 1.4, z, 20, 1.8, 19.8, pal[3], "stud")
		end
		if i % 2 == 0 then
			tree(31 * s, 1, z - 9, 1.45, true)
			part("Pennant", 29 * s, 16, z, 5, 9, 0.6, tint)
			part("Badge", 29 * s, 16, z + 0.36, 2.6, 2.6, 0.25, cream, "glow", A(0, 0, 0.78))
			part("Bar", 30 * s, 21, z, 9, 0.5, 0.6, amber)
		end
		local h = rng:NextInteger(35, 71)
		part("Tower", s * 61, h / 2, z, 17, h, 19, slate, "stud")
		for y = 27, h, 5 do
			part("Windows", s * 61, y, z, 17.2, 2, 19.2, pal[2])
		end
		part("Crown", s * 61, h + 1, z, 18, 2, 20, tint)
	end
end
begin("Skyline")
for k, z in { -78, -158, -235 } do
	local c = styles[k][1]
	for _, s in { -1, 1 } do
		part("Pillar", s * 25, 14, z, 2, 28, 2, red, "stud")
		part("Foot", s * 25, 3, z, 2.5, 6, 2.5, navy)
		part("Wing", s * 30, 29, z, 9, 2.2, 5, navy, nil, A(0, 0, s * 0.23))
	end
	part("Lintel", 0, 22, z, 59, 1.6, 2, red)
	part("Gold", 0, 26, z, 61, 1, 3, amber)
	part("Gate", 0, 27.5, z, 62, 2, 5, navy)
	part("Seal", 0, 24, z + 2, 5, 5, 1, c, "glow", A(0, 0, pi / 4))
	for a = -5, 5 do
		local y = 17 + 0.13 * a * a
		part("Cord", a * 4.5, y, z, 4.8, 0.18, 0.18, navy, nil, A(0, 0, 0.058 * a))
		part("Lantern", a * 4.5, y - 1.3, z, 1.6, 2.1, 1.6, a % 2 == 0 and amber or red, "glow")
	end
end
for n = 0, 4 do
	local w = 50 - 7 * n
	part("Keep", 0, 7 + n * 12, -263, w, 14, w, red, "stud")
	part("Gallery", 0, 9 + n * 12, -263, w + 0.1, 5, w + 0.1, amber, "glow")
	for j = 0, 3 do
		part("Tile", 0, 13 + n * 12 + j, -263, w + 10 - j * 3, 1.4, w + 10 - j * 3, navy, "stud")
	end
end
part("Sun", 0, 56, -315, 67, 67, 12, "ffbd63", "orb")
for i = -7, 7 do
	tree(i * 11, 0, -247, 2.4, i % 2 == 0)
end
zone.Parent = root
local L = game.Lighting
L.ClockTime = 13.4
L.Brightness = 2.3
L.Ambient = rgb("9987b4")
L.OutdoorAmbient = rgb("afa8cb")
L.Atmosphere.Density = 0.24
L.Atmosphere.Offset = 0.12
L.Atmosphere.Color = rgb("c9e4ff")
L.Atmosphere.Haze = 1.3
L.Bloom.Intensity = 0.24
L.Bloom.Size = 18
L.Bloom.Threshold = 1.35
L.SunRays.Intensity = 0.028
L.DepthOfField.Enabled = false
W.CurrentCamera.CFrame = CFrame.lookAt(V(38, 48, 78), V(0, 3, 6))
return #root:GetDescendants()
