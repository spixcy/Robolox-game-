-- Run in Studio Edit mode on a copy of the saved Starfall place.
-- All coordinates use positive distance downrange. The model is staged off-tree.
assert(not game:GetService("RunService"):IsRunning(), "Build only in Edit mode")
local world = workspace.Starfall
local config = game.ReplicatedStorage.Starfall.Biomes:Clone()
local zones = require(config)
config:Destroy()
local wall = zones.wallX
local V, CF, rot = Vector3.new, CFrame.new, CFrame.Angles
local function group(parent, name)
	local m = Instance.new("Model")
	m.Name = name
	m.Parent = parent
	return m
end
local root = group(nil, "Biomes")
root:SetAttribute("RangeBuilder", true)
local function block(parent, name, x, y, d, w, h, l, color, finish, angle)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = name == "Pantile" or name == "Foliage" or name == "Powder"
	p.Color = Color3.fromHex(color)
	p.Size = V(w, h, l)
	p.CFrame = CF(x, y, -d) * (angle or CFrame.identity)
	if finish == "tile" or finish == "wall" then
		p.Material = Enum.Material.Plastic
		p.TopSurface = Enum.SurfaceType.Studs
		if finish == "wall" then
			p.LeftSurface, p.RightSurface = p.TopSurface, p.TopSurface
			p.FrontSurface, p.BackSurface = p.TopSurface, p.TopSurface
		end
	else
		p.Material = finish == "lit" and Enum.Material.Neon or Enum.Material.SmoothPlastic
		if finish == "ball" then
			p.Shape = Enum.PartType.Ball
		end
		if finish == "round" then
			p.Shape = Enum.PartType.Cylinder
		end
	end
	p.Parent = parent
	return p
end
local function disc(m, n, x, y, d, r, h, c)
	return block(m, n, x, y, d, h, r * 2, r * 2, c, "round", rot(0, 0, math.pi / 2))
end
local function orb(m, n, x, y, d, r, c)
	return block(m, n, x, y, d, r * 2, r * 2, r * 2, c, "ball")
end
local function tiles(m, a, b, half, colors)
	for d = a, b - 1, 4 do
		for x = -half, half - 1, 4 do
			local width = math.min(4, half - x)
			local len = math.min(4, b - d)
			local index = (math.floor((x + half) / 4) + math.floor((d - a) / 4)) % 2
			local tile = block(
				m,
				"Paving",
				x + width / 2,
				-0.5,
				d + len / 2,
				width,
				1,
				len,
				colors[index + 1],
				"tile"
			)
			-- Compensate for the high exposure on upward faces in the existing lobby lighting.
			tile.Color = tile.Color:Lerp(Color3.new(), 0.19)
			tile.CanCollide = true
			tile.CanQuery = true
		end
	end
end
-- Clay, alternate clay, cap, lip, portal stone, lintel, seam
local palettes = {
	{ "f2c3ce", "e8aabb", "62b6ee", "408adc", "fff1d8", "70f4d6", "64d4ef" },
	{ "60708c", "495878", "344465", "222b48", "28334c", "ffca36", "fb528f" },
	{ "dae8fc", "b6cee9", "f6fcff", "94b9ee", "ffffff", "294fc9", "46d3fc" },
	{ "f9e2bc", "e0c39a", "9ed975", "659450", "844732", "de4d30", "ffae42" },
	{ "acb3ba", "939ba9", "a8bbb0", "758992", "e4dfcb", "ff963b", "e4a958" },
	{ "dbcfb3", "c9ba9f", "91bb58", "678652", "523c35", "5f996e", "93583d" },
	{ "777691", "62647e", "4b4563", "322e4b", "312538", "db2446", "fc1841" },
	{ "f6d39d", "e3bb82", "f6e1b5", "c89b5c", "b56c41", "ffbd3f", "ffc247" },
	{ "aeafbf", "888ba0", "60617b", "38344e", "382d47", "b29165", "ad416a" },
}
local function terraces(m, s, z, c)
	local a, b = z.startDepth, z.endDepth
	-- Four courses on the front wall. Cut actual tunnels instead of painting black rectangles.
	for row = 0, 3 do
		for d = a, b - 1, 4 do
			local edge = d
			local function panel(stop)
				if stop > edge then
					block(
						m,
						"Panel",
						s * (wall + 4),
						row * 4 + 2,
						(edge + stop) / 2,
						8,
						4,
						stop - edge,
						c[1 + (row + (d - a) / 4) % 2],
						"wall"
					)
				end
			end
			if row < 3 then
				for _, lane in z.depths do
					if lane + 3.5 > d and lane - 3.5 < d + 4 then
						panel(lane - 3.5)
						edge = lane + 3.5
					end
				end
			end
			panel(math.min(b, d + 4))
		end
	end
	for level, band in { { wall, 32, 16 }, { 32, 45, 24 }, { 45, 65, 32 } } do
		local near, far, top = unpack(band)
		local span = far - near
		local x = s * (near + span / 2)
		if level > 1 then
			block(m, "Plateau", x, (top - 4) / 2, (a + b) / 2, span, top + 4, b - a, c[1], "wall")
		else
			block(m, "Lintel core", s * (wall + 9), 14, (a + b) / 2, 2, 4, b - a, c[1], "wall")
			block(m, "Backing", s * (wall + 9), 6, (a + b) / 2, 2, 12, b - a, c[2], "wall")
		end
		block(m, "Shelf", x - s * 0.25, top + 0.55, (a + b) / 2, span + 0.5, 1.1, b - a, c[3], "wall")
		block(m, "Lip", s * (near - 0.24), top - 0.2, (a + b) / 2, 0.5, 0.4, b - a, c[4])
		for d = a, b - 1, 4 do
			local i = (d - a) / 4
			local drop = ({ 0, 1.1, 2.1, 0, 0.55, 0, 1.6 })[1 + (i + level * 2 + s) % 7]
			if drop > 0 then
				block(m, "Step", s * (near - 0.18), top - drop / 2, d + 2, 0.7, drop, 4, c[3], "wall")
			end
			if level > 1 then
				local h = 8
				block(
					m,
					"Stratum",
					s * (near - 0.09),
					top - h / 2,
					d + 2,
					0.2,
					h,
					4,
					c[1 + (i + level) % 2],
					"wall"
				)
			end
		end
	end
end
local function portal(m, s, d, c, index)
	local p = group(m, (s < 0 and "Entry " or "Exit ") .. d)
	local function slab(n, x, y, offset, w, h, l, color, finish)
		-- Keep the entire visible portal surround inside the outermost aim ray.
		local relief = math.min(1, 58 / (d + 2))
		if n == "Foot" or n == "Pier" or n == "Guide" then
			x = w / 2 - (w / 2 - x) * relief
		end
		return block(p, n, s * (wall + x), y, d + offset, w, h, l, color, finish)
	end
	local depth = zones.recess + 2
	slab("Interior", depth + 0.15, 5, 0, 0.3, 10, 7, "10132b")
	slab("Vault", 4, 11, 0, 8, 2, 7, c[1], "wall")
	slab("Threshold", depth / 2, -0.2, 0, depth, 0.4, 7, "364568")
	for _, k in { -1, 1 } do
		slab("Reveal", depth / 2, 5, k * 3.55, depth, 10, 0.15, "353355")
		slab("Pier", 0, 4.4, k * 4, 1.1, 8.8, 1, c[5], "wall")
		slab("Foot", -0.12, 0.72, k * 4, 1.44, 1.44, 1.38, c[4])
		slab("Shoulder", 0, 9, k * 3.5, 1.2, 1, 2, c[5], "wall")
		slab("Corbel", 0, 9.92, k * 2.95, 1.15, 0.87, 1.7, c[5], "wall")
		slab("Guide", -0.58, 6.9, k * 4, 0.11, 1.8, 0.32, c[6], "lit")
	end
	slab("Arch", 0, 10.9, 0, 1.12, 1.15, 6.4, c[5], "wall")
	slab("Crown", -0.12, 11.64, 0, 1.36, 0.85, 5, c[6], "tile")
	slab("Key", -0.34, 10.87, 0, 1.25, 1.13, 1.14, c[6])
	if index == 3 then
		slab("Snow", -0.2, 12.34, 0, 1.8, 0.7, 6.2, "ffffff", "tile")
	elseif index == 4 then
		for j = 0, 2 do
			slab(
				"Eave",
				-0.3 - j * 0.42,
				12.5 - j * 0.42,
				0,
				1,
				0.52,
				10 - j * 0.45,
				j == 2 and "ae352a" or "dd5730",
				"tile"
			)
		end
	end
end
local function mesaTree(m, x, y, d, h)
	local tree = group(m, "Pearlwood")
	disc(tree, "Bark", x, y + h / 2, d, 0.26, h, "fff1ce")
	disc(tree, "Root", x, y + 0.35, d, 0.47, 0.7, "ffdaa6")
	local r = 1.1 + 0.13 * h
	orb(tree, "Cobalt", x, y + h, d, r, "2352bc").CastShadow = true
	orb(tree, "Leaf", x + 0.64 * r, y + h + 0.26 * r, d - 0.32 * r, r * 0.57, "337ce6")
end
local function dome(m, x, y, d, r, antenna)
	local s = math.sign(x)
	local house = group(m, "Observatory")
	disc(house, "Base", x, y + 0.4, d, r + 0.45, 0.8, "576396")
	disc(house, "Band", x, y + 1, d, r + 0.2, 0.5, "acefff")
	disc(house, "Habitat", x, y + 1.7, d, r, 1.1, "fff9ed")
	block(house, "Shell", x, y + 2.1, d, r * 2, r * 1.84, r * 2, "fffdf6", "ball").CastShadow = true
	-- Radial, recessed indigo portholes with contrasting bezels.
	for j = -2, 2 do
		local t = j * 0.93
		local function pane(radius, size, col)
			block(
				house,
				"Port",
				x - s * math.cos(t) * radius,
				y + 3.22,
				d + math.sin(t) * radius,
				0.48,
				size,
				size,
				col,
				"round",
				rot(0, -s * t, 0)
			)
		end
		pane(r - 0.2, 1.86, "8093cd")
		pane(r, 1.38, "24356f")
	end
	block(house, "Airlock", x - s * (r - 0.13), y + 2.12, d, 0.75, 3.76, 2.92, "223575")
	block(house, "Hatch", x - s * r, y + 3.8, d, 0.7, 2.92, 2.92, "223575", "round")
	block(house, "Canopy", x - s * r, y + 5, d, 1.9, 0.4, 3.22, "8cefd9")
	if antenna then
		disc(house, "Collar", x, y + 2 + r * 0.9, d, 1.5, 1, "285896")
		disc(house, "Mast", x, y + 4 + r, d, 0.2, 5, "f2fdff")
		orb(house, "Beacon", x, y + 6.5 + r, d, 0.63, "ff8b3c")
	end
	local pivot = CF(x, y, -d)
	house:PivotTo(pivot * rot(0, s * 0.26, 0) * pivot:Inverse() * house:GetPivot())
end
local function waterfall(m, s, d, ice)
	local water = group(m, ice and "Glacier" or "Spring")
	for i, edge in { 45, 32, wall } do
		local h = ({ 33.1, 25.1, 17.1 })[i]
		local bottom = ({ 25.1, 17.1, 0 })[i]
		local width = ({ 5, 5, 3.6 })[i]
		local color = ice and "83c9ff" or "26dbe9"
		local far = ({ 48, 45, 32 })[i]
		block(water, "Rapids", s * (edge + far - 1) / 2, h + 0.21, d, far - edge + 1, 0.42, width, color)
		block(water, "Fall", s * (edge - 0.84), (bottom + h) / 2, d, 1, h - bottom + 0.64, width, color)
		for j = -1, 1 do
			local length = (h - bottom) * (0.65 + j * 0.18)
			block(
				water,
				"Flow",
				s * (edge - 1.37),
				h - length / 2,
				d + j * width * 0.3,
				0.15,
				length,
				j == 0 and 0.58 or 0.35,
				"affbff"
			)
		end
		for j = -2, 2 do
			orb(
				water,
				"Foam",
				s * (edge - 1.1),
				bottom + 0.49,
				d + j * width / 5,
				0.55 + 0.19 * (j % 2),
				"ebffff"
			)
		end
	end
	for _, p in water:GetChildren() do
		if p.Position.X < wall and p.Position.Y < 17 then
			-- Narrow the spill at ground level, leaving the upper cascade full-width.
			local factor = ice and 0.30 or 0.66
			if p.Name == "Foam" then
				p.Size *= factor
				p.Position = V(wall - 0.16, p.Size.Y / 2, p.Position.Z)
			else
				p.Size *= V(factor, 1, 1)
				p.Position = V(wall + (p.Position.X - wall) * factor, p.Position.Y, p.Position.Z)
			end
		end
	end
end
local function mesa(m, z)
	local a = z.startDepth
	for _, s in { -1, 1 } do
		for _, d in { 12, 36 } do
			for j = -1, 1 do
				orb(
					m,
					"Blue shrub",
					s * (22.9 + math.abs(j) * 0.38),
					17.55,
					a + d + j * 1.28,
					j == 0 and 1.18 or 0.8,
					j == 0 and "3569c8" or "4196e5"
				)
			end
		end
	end
	for _, v in { { -18, 6, 1.7 }, { 15, 13, 1.1 }, { -12, 26, 1.3 }, { 17, 42, 1.9 }, { 9, 33, 0.76 } } do
		disc(m, "Sand", v[1], 0.03, a + v[2], v[3], 0.06, "fff1d2")
	end
	dome(m, -27, 17.1, a + 22, 4.38, false)
	dome(m, -38.5, 25.1, a + 30, 5.64, false)
	dome(m, -52, 33.1, a + 10, 6, true)
	dome(m, 53, 33.1, a + 35, 6.72, true)
	waterfall(m, 1, a + 24, false)
	for _, v in
		{
			{ -26, 17.1, 5, 7 },
			{ -29, 17.1, 9, 5 },
			{ -25, 17.1, 33, 5 },
			{ -26, 17.1, 44, 9 },
			{ -36, 25.1, 22, 11 },
			{ -41, 25.1, 19, 7 },
			{ -50, 33.1, 29, 9 },
			{ -56, 33.1, 40, 13 },
			{ 26, 17.1, 8, 6 },
			{ 29, 17.1, 11, 9 },
			{ 25, 17.1, 36, 6 },
			{ 39, 25.1, 5, 11 },
			{ 35, 25.1, 15, 6 },
			{ 40, 25.1, 40, 10 },
			{ 37, 25.1, 44, 6 },
			{ 51, 33.1, 18, 13 },
			{ 56, 33.1, 13, 9 },
		}
	do
		mesaTree(m, v[1], v[2], a + v[3], v[4])
	end
end

-- Flush signs use the actual wall normals. No decals, uploads or asset permissions.
local function board(m, s, x, y, d, width, height, color, copy, ink)
	local plate = block(m, "Sign", x, y, d, 0.32, height, width, color)
	local gui = Instance.new("SurfaceGui")
	gui.Face = s == 1 and Enum.NormalId.Left or Enum.NormalId.Right
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 32
	gui.LightInfluence = 0
	gui.MaxDistance = 260
	gui.Parent = plate
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.TextColor3 = Color3.fromHex(ink)
	label.TextScaled = true
	label.Text = copy
	label.Size = UDim2.fromScale(0.92, 0.92)
	label.Position = UDim2.fromScale(0.04, 0.04)
	label.Parent = gui
end
local function station(m, s, d, accent, i)
	local shop = group(m, "Kiosk")
	block(shop, "Glass", s * (wall - 0.14), 4.7, d, 0.36, 7.5, 3.76, "112139")
	for k = -1, 1 do
		block(
			shop,
			"Books",
			s * (wall - 0.33),
			3 + k * 1.1,
			d,
			0.16,
			0.64,
			3.42,
			k == 0 and "78a9b8" or "47618f"
		)
	end
	block(shop, "Divider", s * (wall - 0.44), 4.5, d, 0.12, 6.6, 0.16, "1a2c50")
	block(shop, "Counter", s * (wall - 0.45), 1.54, d, 0.9, 0.38, 3.9, accent, "lit")
	board(shop, s, s * (wall - 0.51), 7.5, d, 4, 1.65, accent, ({ "SODA", "夜市", "24 H" })[i], "152243")
end
local function tower(m, s, x, y, d, w, h, kind)
	local t = group(m, "Highrise")
	local glass = ({ "293856", "354978", "213050" })[kind]
	local belt = ({ "8592af", "6d89ab", "50648a" })[kind]
	block(t, "Glass", s * x, y + h / 2, d, w, h, w, glass)
	local edge = x - w / 2
	for i = 1, math.floor(h / 4) do
		local level = y + i * 4 - 1
		block(t, "Spandrel", s * x, level, d, w + 0.3, 0.49, w + 0.3, belt)
		local col = ({ "9cdaff", "fff0bb", "76bce7", "fcd38a" })[(i + kind) % 4 + 1]
		local offset = ((i * 7 + kind) % 3 - 1) * w * 0.25
		if i % 4 ~= 0 then
			block(
				t,
				"Office",
				s * (edge - 0.06),
				level - 1.86,
				d + offset,
				0.18,
				2.1,
				w * 0.23,
				col,
				i % 4 == 1 and "lit" or nil
			)
			block(t, "Office", s * (x - offset), level - 1.86, d - w / 2 - 0.06, w * 0.23, 2.1, 0.18, col)
		end
	end
	for k = -1, 1 do
		block(t, "Fin", s * (edge - 0.19), y + h / 2, d + w * 0.25 * k, 0.24, h, 0.37, belt)
		block(t, "Fin", s * (x + w * 0.25 * k), y + h / 2, d - w / 2 - 0.19, 0.37, h, 0.24, belt)
	end
	block(t, "Roof", s * x, y + h, d, w + 0.75, 0.82, w + 0.75, belt, "tile")
	block(t, "Mechanical", s * (x + 1), y + h + 1.77, d, w * 0.62, 3, w * 0.53, glass, "tile")
	if kind == 1 then
		disc(t, "Mast", s * x, y + h + 5, d, 0.18, 9, "687998")
		orb(t, "Light", s * x, y + h + 9.5, d, 0.52, "ffa724")
	end
end
local function city(m, z)
	local a = z.startDepth
	local road = m.Avenue
	for i = -4, 4 do
		block(road, "Crosswalk", i * 4.1, 0.04, a + 26, 2.44, 0.08, 7.5, "d8e1eb", "tile")
	end
	for _, s in { -1, 1 } do
		block(road, "Kerb", s * (wall - 1), 0.025, a + 26, 2, 0.05, 52, "8089a3", "tile")
		for _, d in { 5, 14, 37, 46 } do
			block(road, "Dash", s * 8, 0.04, a + d, 0.42, 0.08, 4.8, "d5dded")
		end
		for i, accent in { "30efd9", "ff699b", "ffe785" } do
			station(m, s, (z.depths[i] + z.depths[i + 1]) / 2, accent, i)
		end
		for i, v in { { 8, 14, 32 }, { 24, 15, 49 }, { 42, 16, 37 } } do
			tower(m, s, 54, 33.1, a + v[1], v[2], v[3] + s * (i == 2 and 4 or -6), i)
		end
		for i, v in { { 9, 19 }, { 25, 23 }, { 45, 14 } } do
			local d = a + v[1] + (s > 0 and i == 2 and 2 or 0)
			tower(m, s, 38.5, 25.1, d, 11, v[2] + i * 2, 4 - i)
			local accent = ({ "eb336b", "1cbac3", "e4952a" })[i]
			local h = v[2] + i * 2 + 21
			block(m, "Tube", s * 32.42, h, d, 0.65, 11.8, 3.5, accent, "lit")
			board(
				m,
				s,
				s * 31.98,
				h,
				d,
				3.25,
				11.5,
				accent,
				({ "ラ\nイ\nト", "星\nの\n駅", "電\n車" })[i],
				"ffffff"
			)
		end
	end
	local rail = group(m, "Skyrail")
	for _, d in { 6, 26, 46 } do
		block(rail, "Pier", -27, 21, a + d, 2.6, 8, 3, "7985a1", "wall")
		block(rail, "Bearing", -27, 24, a + d, 5.9, 1.55, 4.1, "94a2c1")
	end
	block(rail, "Track", -27, 25.6, a + 26, 7.2, 1.54, 52, "a6b4da", "wall")
	block(rail, "Stripe", -23.31, 25.8, a + 26, 0.2, 0.46, 52, "465580")
	for i = 1, 3 do
		local d = a + 5 + i * 12
		block(rail, "Local", -27, 29.2, d, 5.75, 5.7, 11.72, "e3e8f1")
		block(rail, "Roof", -27, 32.1, d, 5.2, 0.48, 11.4, "92acc3")
		block(rail, "Stripe", -27, 28, d, 5.89, 0.54, 11.86, "17bca5")
		for j = -1, 1 do
			block(rail, "Window", -24.1, 29.98, d + j * 3.6, 0.21, 1.94, 2.96, "153250")
		end
		if i == 1 then
			block(rail, "Cab", -27, 30, d - 5.9, 5.35, 2.55, 0.22, "2a375a")
			for _, side in { -1, 1 } do
				orb(rail, "Beam", -27 + side * 1.92, 27.65, d - 5.88, 0.44, "fff69f")
			end
		end
	end
	local sign = group(m, "Signal")
	disc(sign, "Support", 27, 23, a + 35, 1, 12, "435076")
	disc(sign, "Drum", 27, 32, a + 35, 4.7, 11, "172643")
	for _, y in { 26.8, 37.2 } do
		disc(sign, "Band", 27, y, a + 35, 4.86, 0.57, "ff3f93")
	end
	for j = 0, 11 do
		local t = j * math.pi / 6
		local h = 2.5 + 3 * math.sin(j * 4) ^ 2
		block(
			sign,
			"Equalizer",
			27 + math.cos(t) * 4.74,
			32,
			a + 35 + math.sin(t) * 4.74,
			0.3,
			h,
			0.96,
			j % 3 == 0 and "ff5d9a" or "40e6fa",
			"lit",
			rot(0, t, 0)
		)
	end
end

local function roof(m, x, y, d, w, l, color, edge)
	-- Nested hip roof with a dark fascia and raised ridge.
	block(m, "Fascia", x, y, d, w + 1, 0.55, l + 1, edge)
	for i = 0, 3 do
		block(
			m,
			"Pantile",
			x,
			y + 0.62 + i * 0.68,
			d,
			w * (1 - i * 0.215) + 1.4,
			0.78,
			l * (1 - i * 0.18) + 1.4,
			color,
			"tile"
		)
	end
	block(m, "Ridge", x, y + 3.28, d, 1.32, 0.65, l * 0.6 + 0.5, edge)
end
local function house(m, x, y, d, w, h, clay)
	local keep = group(m, clay and "Residence" or "Watchtower")
	if clay and math.abs(x) == 38 then
		local shift = math.sign(x) * math.sin(d) * 0.93
		d += shift
		x += shift * 0.72
	end
	local s = math.sign(x)
	local base = clay and "ffdfad" or "e1e8ff"
	local line = clay and "954c32" or "456398"
	local tile = clay or "2459bd"
	block(keep, "Plaster", x, y + h / 2, d, w, h, w, base, "wall")
	for row = 1, math.floor(h / 5) do
		local yy = y + h - row * 5
		block(keep, "Course", x, yy + 0.42, d, w + 0.42, 0.6, w + 0.42, line)
		for j = -1, 1 do
			local col = (j + row) % 3 == 1 and "ffbd5c" or "233665"
			block(keep, "Window", x - s * w / 2, yy + 2.8, d + j * w * 0.28, 0.32, 2.23, 1.47, col)
			block(keep, "Window", x + j * w * 0.28, yy + 2.8, d - w / 2, 1.47, 2.23, 0.32, col)
		end
	end
	roof(keep, x, y + h, d, w, w, tile, line)
	if clay and w == 10 then
		keep:PivotTo(keep:GetPivot() * rot(0, math.sin(d) * 0.08, 0))
	end
end
local function fir(m, x, y, d, h)
	disc(m, "Trunk", x, y + h * 0.16, d, 0.42, h * 0.32, "674d56")
	for i = 1, 3 do
		local radius = h * (0.29 - 0.048 * i)
		local yy = y + h * (0.12 + i * 0.23)
		disc(m, "Spruce", x, yy, d, radius, h * 0.28, "288797")
		disc(m, "Powder", x, yy + h * 0.13, d, radius + 0.12, h * 0.1, "deefff")
	end
end
local function snow(m, z)
	local a = z.startDepth
	for _, s in { -1, 1 } do
		for _, d in { 13.5, 39.5 } do
			block(m, "Pennant", s * 21.73, 12.52, a + d, 0.42, 5.4, 3.27, "355cb4")
			block(
				m,
				"Ice diamond",
				s * 21.46,
				12.52,
				a + d,
				0.23,
				1.74,
				1.74,
				"a4faff",
				nil,
				rot(0.785, 0, 0)
			)
		end
	end
	for i = -5, 5 do
		block(
			m.Avenue,
			"Inlay",
			i * 4,
			0.035,
			a + 26 + math.floor(math.sin(i * 0.65) * 3),
			4,
			0.07,
			2.22,
			"295acd",
			"tile"
		)
	end
	for _, v in
		{
			{ -16, 7, 1.5 },
			{ -9, 40, 2.3 },
			{ 8, 12, 1.8 },
			{ 17, 38, 1 },
			{ -6, 12, 1.1 },
			{ 12, 44, 1.5 },
		}
	do
		disc(m.Avenue, "Thin ice", v[1], 0.028, a + v[2], v[3], 0.056, "70bced")
	end
	waterfall(m, 1, a + 26.5, true)
	for _, s in { -1, 1 } do
		for _, level in { { 23, 17.1 }, { 33, 25.1 } } do
			for j = 0, 8 do
				local d = a + 2 + j * 6
				if s < 0 or math.abs(d - a - 26.5) > 4 then
					block(m, "Merlon", s * level[1], level[2] + 1.4, d, 2.65, 2.8, 3.5, "c1d7fa", "wall")
					block(m, "Drift", s * level[1], level[2] + 3, d, 3.1, 0.74, 3.96, "eefaff", "tile")
				end
			end
		end
		for _, d in { 13.5, 39.5 } do
			block(m, "Arrow loop", s * (wall - 0.12), 6.5, a + d, 0.32, 4, 0.88, "39508b")
			block(m, "Sill", s * (wall - 0.23), 4.55, a + d, 0.7, 0.48, 1.84, "7395c2")
			block(m, "Sill", s * (wall - 0.23), 8.65, a + d, 0.7, 0.48, 1.84, "ffffff")
		end
		for i = 1, 18 do
			local h = 1 + (i * 7 % 5) * 0.61
			local d = a + i * 2.75
			if s < 0 or math.abs(d - a - 26.5) > 4 then
				block(m, "Icicle", s * (wall - 0.53), 16 - h / 2, d, 0.45, h, 0.68, "a6e2ff")
			end
		end
		for _, d in { 10, 41 } do
			house(m, s * 39, 25.1, a + d, 8.7, 10, false)
			house(m, s * 53, 33.1, a + d + (s < 0 and (d == 41 and 2 or -1) or 0), 13, 15 + s * 5, false)
			fir(m, s * (27 + s), 17.1, a + d - 4 + s * 1.8, 8)
			fir(m, s * (28 - s), 17.1, a + d + 3 + s, 11)
		end
	end
	house(m, -53, 33.1, a + 26, 15, 23, false)
	house(m, -53, 59.7, a + 26, 8, 10, false)
	-- Stepped stone footing fills the space under the upper lookout.
	block(m, "Belfry", -53, 58, a + 26, 8, 4, 8, "dbe6ff", "wall")
	disc(m, "Finial", -53, 74, a + 26, 0.21, 9, "21399e")
	block(m, "Pennant", -53, 77, a + 23, 0.23, 2.6, 6, "3e7fff")
	fir(m, -39, 25.1, a + 22, 13)
	fir(m, -39, 25.1, a + 30, 8)
	fir(m, 55, 33.1, a + 22, 15)
	fir(m, 52, 33.1, a + 30, 10)
end
local function stall(m, s, d, i)
	local shop = group(m, "Noodle bar")
	local x = wall - 0.38
	local fabric = ({ "af2929", "23447a", "377970" })[i]
	block(shop, "Window", s * x, 4.6, d, 0.85, 7.4, 5, "492c2a")
	block(shop, "Paper", s * (x - 0.45), 4.6, d, 0.12, 5, 4.7, "ffbb6a")
	for j = -1, 1 do
		block(shop, "Timber", s * (x - 0.59), 4.5, d + j * 1.97, 0.3, 6, 0.24, "82412e")
		block(shop, "Curtain", s * (x - 0.8), 6.52, d + j * 1.65, 0.25, 1.94, 1.54, fabric)
	end
	block(shop, "Counter", s * (x - 0.72), 3.25, d, 1.7, 0.46, 5, "9c532c", "tile")
	board(
		shop,
		s,
		s * (x - 0.73),
		8.34,
		d,
		5.08,
		1.88,
		fabric,
		({ "ラーメン", "だんご", "お茶" })[i],
		"fff2d2"
	)
	for j = 0, 2 do
		block(shop, "Canopy", s * (x - j * 0.57), 10.2 - j * 0.4, d, 1, 0.53, 5.23, "ce512a", "tile")
	end
	for _, k in { -1, 1 } do
		local u = s * (x - 1.35)
		disc(shop, "Cord", u, 8.86, d + k * 2.32, 0.08, 1.08, "502824")
		disc(shop, "Lantern", u, 7.5, d + k * 2.32, 0.46, 1.8, "ff5124")
		disc(shop, "Collar", u, 6.52, d + k * 2.32, 0.33, 0.24, "452026")
	end
	for _, p in shop:GetChildren() do
		if p.Position.Y < 7 then
			p.Size *= V(0.20, 1, 1)
			p.Position = V(s * wall + (p.Position.X - s * wall) * 0.20, p.Position.Y, p.Position.Z)
		end
	end
end
local function village(m, z)
	local a = z.startDepth
	for j = -2, 2 do
		for i = 0, 3 do
			local d = a + 5.5 + i * 14 + (j % 2) * 3
			block(m.Avenue, "Joint", j * 8, 0.027, d, 0.22, 0.054, 8, "c28c60")
			block(m.Avenue, "Joint", j * 8 - 2, 0.027, d + 4, 4, 0.054, 0.2, "c28c60")
		end
	end
	for _, s in { -1, 1 } do
		block(m.Avenue, "Stone", s * (wall - 1.2), 0.025, a + 28, 2.4, 0.05, 56, "bc8056", "tile")
		for i = 1, 3 do
			stall(m, s, (z.depths[i] + z.depths[i + 1]) / 2, i)
		end
		for i, d in { 7, 21, 35, 49 } do
			house(m, s * 38, 25.1, a + d, 10, 5 + (i % 3) * 5, i % 3 == 0 and "3576ac" or "db5330")
			if (s == 1 and i ~= 3) or (s == -1 and i <= 2) then
				house(
					m,
					s * 53,
					33.1,
					a + d,
					12,
					10 + ((i + s) % 3) * 5,
					i % 2 == 0 and "c94520" or "3675a2"
				)
			end
		end
		for _, d in { 5, 12, 29, 46, 51 } do
			local x = s * (d % 2 == 0 and 29 or 26)
			local h = 4 + d % 3
			disc(m, "Cedar", x, 17.1 + h / 2, a + d, 0.48, h, "835341")
			orb(m, "Foliage", x, 17 + h, a + d, 2.56, "57ad46")
			orb(m, "Foliage", x + s, 18.64 + h, a + d + 0.8, 1.84, "9edc4f")
		end
	end
	local towerModel = group(m, "Council hall")
	for i = 0, 3 do
		local w = 18 - i * 2.6
		local y = 33.1 + i * 9.6
		local x, d = -54, a + 43
		block(towerModel, "Hall", x, y + 4.82, d, w, 9.64, w, "f3bd7c", "wall")
		block(towerModel, "Gallery", x, y + 3, d, w + 0.6, 3.6, w + 0.6, "803423")
		for k = -2, 2 do
			block(
				towerModel,
				"Shutter",
				x + w / 2 + 0.3,
				y + 3,
				d + k * w * 0.18,
				0.24,
				2,
				w * 0.12,
				"ffcf69"
			)
			block(
				towerModel,
				"Shutter",
				x + k * w * 0.18,
				y + 3,
				d - w / 2 - 0.3,
				w * 0.12,
				2,
				0.24,
				"ffcf69"
			)
		end
		roof(towerModel, x, y + 7.8, d, w + 3, w + 3, "d53f24", "802f2d")
	end
	disc(towerModel, "Aerial", -54, 74, a + 43, 0.26, 6, "683c30")
	orb(towerModel, "Tip", -54, 77, a + 43, 0.72, "ffce66")
	local tank = group(m, "Cistern")
	for _, k in { -1, 1 } do
		for _, j in { -1, 1 } do
			block(tank, "Leg", 53 + k * 3, 38.1, a + 35 + j * 3, 0.88, 10, 0.88, "644237")
		end
	end
	disc(tank, "Tank", 53, 49, a + 35, 5.6, 12, "df9264")
	for _, y in { 43, 47, 52, 55 } do
		disc(tank, "Hoop", 53, y, a + 35, 5.87, 0.52, "485171")
	end
	disc(tank, "Lid", 53, 55.58, a + 35, 4.9, 0.7, "a83826")
end

-- Past the village, thin relief keeps the far doors visible from the one fixed deck.
local function roadPaint(m, a, dark)
	for _, side in { -1, 1 } do
		block(m, "Edge", side * 17, 0.035, a + 28, 0.32, 0.07, 56, dark and "e1b25b" or "dfdfda")
		for i = 1, 6 do
			block(m, "Dash", side * 5.6, 0.028, a + i * 8, 0.32, 0.056, 3.7, "c5cbd6")
		end
	end
	for i = -4, 4 do
		block(m, "Zebra", i * 3.68, 0.044, a + (dark and 42 or 14), 2, 0.088, 4.8, "d2d1c7", "tile")
	end
end
local function frontage(m, s, a, night)
	for i = 1, 3 do
		local d = a + i * 14
		local accent = night and ({ "af223b", "e49f3d", "d2234a" })[i] or "fff4d9"
		local copy = night and ({ "レコード", "喫茶", "夜食" })[i]
			or ({ "書店", "花屋", "眼鏡" })[i]
		block(m, "Storefront", s * (wall - 0.05), 4.4, d, 0.11, 7.5, 5.64, night and "30253b" or "657182")
		if night then
			for j = -1, 1 do
				block(
					m,
					"Screen",
					s * (wall - 0.14),
					4.26,
					d + j * 1.65,
					0.09,
					4.4,
					1.28,
					i == 2 and "ff9072" or "ffdd85"
				)
			end
		else
			for j = 1, 5 do
				block(m, "Roller", s * (wall - 0.14), j * 1.21, d, 0.07, 0.19, 5.32, "a2b1bb")
			end
		end
		board(m, s, s * (wall - 0.23), 8.3, d, 5.88, 2.1, accent, copy, night and "ffffff" or "28314a")
	end
end
local function apartments(m, x, y, d, w, h, body, trim)
	local t = group(m, "Tenement")
	block(t, "Stone", x, y + h / 2, d, w, h, w, body, "wall")
	local s = math.sign(x)
	for i = 1, math.floor(h / 5) do
		local yy = y + h - i * 5 + 2.47
		block(t, "Ribbon", x, yy, d, w + 0.22, 2.34, w + 0.22, trim)
		block(t, "Balcony", x, yy - 1.35, d, w + 0.84, 0.45, w + 0.84, body, "tile")
	end
	for j = -1, 1 do
		block(t, "Upright", x - s * w / 2, y + h * 0.5, d + j * w * 0.31, 0.54, h, 0.72, body)
		block(t, "Upright", x + j * w * 0.31, y + h * 0.5, d - w / 2, 0.72, h, 0.54, body)
	end
	block(t, "Roof", x, y + h, d, w + 0.7, 0.72, w + 0.7, body, "tile")
	block(t, "Utility", x + s * 2, y + h + 1.47, d + 1, 4, 2.74, 4, trim, "tile")
end
local function overpass(m, z)
	local a = z.startDepth
	for _, s in { -1, 1 } do
		for _, d in { 10, 43 } do
			local x = 26 * s
			disc(m, "Pole", x, 22.35, a + d, 0.18, 10.5, "445362")
			block(m, "Mast arm", x - s, 27.6, a + d, 2.35, 0.46, 0.47, "445362")
			block(m, "Streetlight", x - s * 2.36, 27.3, a + d, 1.93, 0.4, 1.45, "fff6cf", "lit")
		end
	end
	roadPaint(m.Avenue, a, false)
	for _, s in { -1, 1 } do
		frontage(m, s, a, false)
		for i, depth in { 9, 27, 46 } do
			apartments(
				m,
				s * 54,
				33.1,
				a + depth,
				15,
				({ 25, 35, 20 })[i] + s * 5,
				i == 2 and "c5c8c9" or "b8b9ac",
				"394862"
			)
		end
	end
	for _, d in { 7, 22, 37, 49 } do
		apartments(m, -38.5, 25.1, a + d, 10, d == 22 and 19 or 10, "f5dec1", "425878")
	end
	local viaduct = group(m, "East expressway")
	for i = 0, 3 do
		block(viaduct, "Pylon", 35, 29.1, a + 5 + i * 15, 3.4, 8, 4, "85959e", "wall")
	end
	block(viaduct, "Deck", 35, 33.4, a + 28, 15, 1.4, 56, "667283", "tile")
	for _, x in { 27.6, 42.4 } do
		block(viaduct, "Parapet", x, 34.86, a + 28, 0.6, 1.6, 56, "c3c7bf")
		block(viaduct, "Safety", x - 0.32, 34.96, a + 28, 0.1, 0.46, 56, "f09a35")
	end
	for _, d in { 10, 26, 46 } do
		local x = d == 26 and 32 or 38
		block(viaduct, "Car", x, 35.2, a + d, 4, 2.2, 8, d == 26 and "e06131" or "e8ebed")
		block(viaduct, "Cab", x, 37, a + d, 3.72, 1.63, 4.5, "2f4156")
		block(viaduct, "Roof", x, 37.94, a + d, 3.74, 0.34, 4.57, "e6e9f3")
	end
	for _, d in { 7, 36 } do
		block(m, "Support", 25, 21.5, a + d, 0.6, 9, 0.6, "526271")
		board(m, 1, 24.84, 26, a + d, 8, 4, "24785a", d == 7 and "↖  05" or "中央 ↑", "ffffff")
	end
end
local function cottage(m, s, x, y, d, h, tile)
	local c = group(m, "Half timber")
	block(c, "Plaster", s * x, y + h / 2, d, 9, h, 10, "f9edda", "wall")
	for _, k in { -1, 1 } do
		block(c, "Post", s * x, y + h / 2, d + k * 4.76, 9.45, h, 0.45, "513439")
		block(
			c,
			"Joist",
			s * (x - 4.61),
			y + h * 0.26,
			d + k * 2.36,
			0.35,
			0.38,
			6.76,
			"513439",
			nil,
			rot(k * 0.74, 0, 0)
		)
		block(c, "Window", s * (x - 4.61), y + h * 0.74, d + k * 2, 0.34, 2.3, 1.5, "3c3842")
	end
	block(c, "Girt", s * x, y + h * 0.52, d, 9.55, 0.53, 10.2, "56343a")
	block(c, "Gable", s * x, y + h + 1.14, d, 9, 2.43, 6.6, "5f3937")
	for _, k in { -1, 1 } do
		block(
			c,
			"Tile",
			s * x,
			y + h + 1.53,
			d + k * 2.94,
			10.6,
			0.84,
			7.2,
			tile,
			"tile",
			rot(-k * 0.56, 0, 0)
		).CastShadow =
			true
	end
	block(c, "Ridge", s * x, y + h + 3.54, d, 10.7, 0.59, 0.76, "803036")
end
local function borough(m, z)
	local a = z.startDepth
	block(m.Avenue, "Joint", 0, 0.03, a + 28, 0.51, 0.06, 56, "896952")
	for _, s in { -1, 1 } do
		for i, d in { 7, 21, 35, 49 } do
			cottage(m, s, 38.5, 25.1, a + d, 10 + (i + s) % 3 * 2, i % 2 == 0 and "ad3d32" or "d35e2c")
			block(m, "Hood", s * 21.68, 12.8, a + d, 2, 0.7, 10, "c36535", "tile", rot(0, 0, s * 0.22))
		end
		for i = 1, 3 do
			local d = a + 14 * i
			block(m, "Plaster", s * (wall - 0.05), 5.7, d, 0.15, 11.4, 5.7, "fff0d1", "wall")
			for _, k in { -1, 1 } do
				block(m, "Beam", s * (wall - 0.16), 5.7, d + k * 2.67, 0.2, 11.4, 0.44, "542e2c")
			end
			board(m, s, s * (wall - 0.18), 7.9, d, 3.14, 5.6, "28695f", "◆", "fff6d5")
		end
		block(m, "Rampart", s * 56, 44, a + 28, 13, 22, 56, "c6ba9e", "wall")
		for j = 1, 11 do
			block(m, "Crown", s * 50, 56.5, a + 5 * j - 2, 3, 3, 3, "ddd3b9", "wall")
		end
	end
	local clock = group(m, "Clock tower")
	local d = a + 19
	block(clock, "Belfry", -54, 67, d, 12, 25, 12, "eee2c0", "wall")
	roof(clock, -54, 80, d, 14, 14, "7d2931", "46313d")
	for _, i in { 0, 1 } do
		local x = -54 + 6 * i
		local depth = d - 6 * (1 - i)
		local angle = rot(0, (1 - i) * math.pi / 2, 0)
		block(clock, "Clock", x, 72, depth, 0.84, 9, 9, "473845", "round", angle)
		block(clock, "Face", x + 0.44 * i, 72, depth - 0.44 * (1 - i), 0.44, 8, 8, "fff2c5", "round", angle)
		block(clock, "Minute", x + 0.74 * i, 73.42, depth - 0.74 * (1 - i), 0.32, 3, 0.42, "543f3f")
		block(
			clock,
			"Hour",
			x + 0.74 * i,
			72,
			depth - 0.74 * (1 - i),
			0.32,
			0.48,
			3.1,
			"543f3f",
			nil,
			angle * rot(0.6, 0, 0)
		)
	end
	for _, d0 in { 10, 44 } do
		house(m, 54, 55, a + d0, 11, 9, "843532")
	end
end
local function ward(m, z)
	local a = z.startDepth
	for _, s in { -1, 1 } do
		block(m, "Burgundy frieze", s * 21.87, 14.6, a + 28, 0.42, 1.2, 56, "962645")
		block(m, "Rim light", s * 21.78, 14.97, a + 28, 0.32, 0.18, 56, "eb3965", "lit")
	end
	roadPaint(m.Avenue, a, true)
	for _, s in { -1, 1 } do
		frontage(m, s, a, true)
		for i, d in { 9, 27, 46 } do
			apartments(m, 53 * s, 33.1, a + d, 16, ({ 30, 22, 41 })[i] - s * 5, "584764", "302439")
			local h = ({ 13, 18, 10 })[i]
			local mid = a + d + s * 2
			apartments(m, 38 * s, 25.1, mid, 11, h, "393846", "d69577")
			board(
				m,
				s,
				32 * s,
				25 + h,
				mid,
				10,
				3.51,
				i == 2 and "e12543" or "241e35",
				({ "音楽", "夜 / 07", "ホテル" })[i],
				"ffecd3"
			)
		end
		for i = 1, 5 do
			local d = a + 9 * i
			disc(m, "Lamp", s * 25, 21, d, 0.28, 8, "261f34")
			disc(m, "Tube", s * 25, 25, d, 0.62, 3.2, "ff343c").Material = Enum.Material.Neon
			disc(m, "Shade", s * 25, 26.67, d, 0.95, 0.52, "21192f")
		end
	end
	local beacon = group(m, "Scarlet relay")
	disc(beacon, "Column", -53, 68, a + 27, 4.25, 19, "372c47")
	for j = 1, 3 do
		disc(beacon, "Ring", -53, 67 + j * 3, a + 27, 5.5, 0.53, "fb3a58").Material = Enum.Material.Neon
	end
	disc(beacon, "Spire", -53, 81, a + 27, 0.27, 10, "302838")
	orb(beacon, "Siren", -53, 86, a + 27, 0.68, "f73859")
end

local function bazaar(m, z)
	local a = z.startDepth
	for _, s in { -1, 1 } do
		for _, d in { 12, 28, 44 } do
			block(m, "Mosaic", s * 21.66, 14, a + d, 0.22, 1.86, 1.86, "348591", nil, rot(0.785, 0, 0))
			block(m, "Gold inset", s * 21.52, 14, a + d, 0.14, 0.92, 0.92, "ffcc65", nil, rot(0.785, 0, 0))
		end
		block(m, "Tile band", s * 21.89, 14, a + 28, 0.3, 0.62, 56, "27757e")
		block(m, "Gilt", s * 21.89, 15, a + 28, 0.3, 0.24, 56, "efa944")
	end
	for _, s in { -1, 1 } do
		for i, d in { 8, 25, 44 } do
			local x = s * 38
			local h = ({ 13, 9, 15 })[i]
			block(m, "Sandstone", x, 25 + h * 0.5, a + d, 11, h, 14, "ebcd9f", "wall")
			block(m, "Parapet", x, 25 + h, a + d, 12, 0.9, 15, "fff0c2", "tile")
			for j = -1, 1 do
				block(m, "Shutter", s * 32.45, 23 + h, a + d + j * 3, 0.25, 2.25, 1.6, "553a4c")
				block(m, "Arch", s * 32.45, 24 + h, a + d + j * 3, 0.28, 1.66, 1.66, "553a4c", "round")
			end
			local shop = group(m, "Canopy")
			local mid = a + i * 14
			local tint = ({ "1e7481", "b63e40", "33478b" })[i]
			block(shop, "Rug", s * (wall - 0.05), 5, mid, 0.12, 8.15, 5.76, tint, "wall")
			block(shop, "Border", s * (wall - 0.11), 5, mid, 0.08, 6.73, 4.45, "ffc477")
			block(shop, "Center", s * (wall - 0.16), 5, mid, 0.08, 6, 4, "83354c")
			for k = -2, 2 do
				block(
					shop,
					"Awning",
					s * 21.36,
					9.75,
					mid + k * 1.16,
					2.78,
					0.47,
					1.16,
					k % 2 == 0 and tint or "fff0c0",
					"tile",
					rot(0, 0, s * 0.28)
				)
			end
			disc(shop, "Lamp", s * 20.55, 8.57, mid, 0.52, 1.26, "ffb949").Material = Enum.Material.Neon
			for j = 0, 1 do
				local x0 = s * (26 + j * 3)
				local height = 4.82 + j * 1.45
				disc(m, "Palm", x0, 17.1 + height / 2, a + d, 0.32, height, "a16d3e")
				for k = 1, 3 do
					block(
						m,
						"Frond",
						x0,
						17.1 + height,
						a + d,
						5.6,
						0.66,
						1.6,
						"59904d",
						"tile",
						rot(0, k * math.pi / 3, 0.14)
					)
				end
			end
		end
		for _, d in { 6, 49 } do
			local x = s * 52
			local h = d == 6 and 26 - s * 7 or 23 + s * 5
			disc(m, "Minaret", x, 33 + h * 0.5, a + d, 3, h, "ffddab")
			for i = 0, 2 do
				disc(m, "Gold", x, 33 + h - i * 5, a + d, 3.62, 0.8, "d58836")
			end
			orb(m, "Cupola", x, 33 + h, a + d, 3, "ffc955")
			disc(m, "Needle", x, 37 + h, a + d, 0.21, 3.2, "b8792b")
		end
		block(m, "Palace", s * 54, 41, a + 26, 17, 16, 23, "ebbe86", "wall")
		disc(m, "Drum", s * 54, 50, a + 26, 8.3, 3, "fff1c7")
		orb(m, "Dome", s * 54, 51, a + 26, 7.92, s < 0 and "ffb730" or "29939a")
		disc(m, "Spindle", s * 54, 60, a + 26, 0.34, 5, "e59b2c")
		orb(m, "Jewel", s * 54, 62, a + 26, 0.8, "ffc33d")
		for j = 1, 7 do
			block(
				m.Avenue,
				"Frieze",
				s * 18,
				0.035,
				a + 8 * j - 4,
				2.5,
				0.07,
				2.5,
				"bd7050",
				"tile",
				rot(0, 0.785, 0)
			)
		end
	end
end
local function spire(m, x, y, d, w, h)
	local t = group(m, "Spire")
	local s = math.sign(x)
	local q = y + h
	for _, k in { -1, 1 } do
		local px = x - s * w / 2
		local pd = d + k * w / 2
		block(t, "Buttress", px, y + h / 2, pd, 1.12, h, 1.12, "66627c", "wall")
		block(t, "Capital", px, q - 0.75, pd, 1.62, 1.5, 1.62, "cea46d")
	end
	block(t, "Cornice", x, q + 0.35, d, w + 1.32, 0.44, w + 1.32, "c59d68")
	block(t, "Tower", x, y + h / 2, d, w, h, w, "acadc5", "wall")
	for i = 0, 2 do
		local u = q - i * 7
		block(t, "Belt", x, u, d, w + 0.69, 1, w + 0.69, "59546a", "tile")
		for _, k in { -1, 1 } do
			block(t, "Lancet", x - s * w / 2, u - 3.67, d + k * w * 0.23, 0.3, 4, 1.5, "27223d")
			block(
				t,
				"Lancet",
				x + k * w * 0.23,
				u - 3.67,
				d - w / 2,
				1.5,
				4,
				0.3,
				i == 0 and "ffb061" or "27223d"
			)
		end
	end
	for i = 0, 6 do
		local radius = w * (1 - i / 7) + 1
		block(
			t,
			"Slate",
			x,
			q + 1.4 + i * 2.5,
			d,
			radius,
			2.56,
			radius,
			i % 2 == 0 and "29263f" or "393659",
			"tile"
		)
	end
	disc(t, "Needle", x, q + 20, d, 0.19, 6, "30263f")
	orb(t, "Finial", x, q + 23, d, 0.56, "e7b357")
end
local function castle(m, z)
	local a = z.startDepth
	for _, s in { -1, 1 } do
		local x = s * 47.8
		local d = a + 25
		block(m, "Rose window", x, 46, d, 0.75, 12, 12, "322441", "round")
		for j = 0, 7 do
			local t = j * math.pi / 4
			block(
				m,
				"Petal",
				x - s * 0.45,
				46 + 3.59 * math.cos(t),
				d + 3.59 * math.sin(t),
				0.44,
				2.55,
				2.55,
				j % 2 == 0 and "e47966" or "936fc7",
				"round"
			)
		end
		block(m, "Heart", x - s * 0.43, 46, d, 0.48, 3.5, 3.5, "ffb34e", "round")
	end
	for _, s in { -1, 1 } do
		spire(m, 53 * s, 33.1, a + 10, 13, 31 - s * 6)
		spire(m, 54 * s, 33.1, a + 42, 16, 42 + s * 6)
		spire(m, 38 * s, 25.1, a + 26 + 4 * s, 10, 23)
		block(m, "Curtain wall", s * 53, 45, a + 25, 10, 24, 19, "77748b", "wall")
		for i = 0, 13 do
			local d = a + 2 + i * 4
			block(m, "Ironwork", s * 25, 19.7, d, 0.39, 5.2, 0.41, "332d43")
			block(m, "Crest", s * 25, 22.5, d, 0.72, 1, 0.72, "bc944b", nil, rot(0.785, 0, 0))
		end
		for y = 18, 21, 3 do
			block(m, "Rail", s * 25, y, a + 28, 0.37, 0.52, 56, "41304d")
		end
		for i = 1, 3 do
			local d = a + i * 14
			local tint = s < 0 and "44295b" or "233353"
			block(m, "Standard", s * (wall - 0.05), 8.3, d, 0.15, 10.5, 4.8, tint)
			board(m, s, s * (wall - 0.23), 9, d, 4.65, 6, tint, "✦", "ffcd68")
			block(m, "Crossbar", s * 21.74, 13.75, d, 0.6, 0.56, 5.9, "d49e5b")
			block(m, "Swallowtail", s * 21.88, 3.17, d, 0.18, 3.34, 3.34, tint, nil, rot(0.785, 0, 0))
			for _, k in { -1, 1 } do
				block(m, "Flame", s * 21.44, 10, d + 2.72 * k, 1.13, 1.8, 0.6, "ff8d30", "lit")
			end
		end
		for i = 1, 4 do
			block(
				m.Avenue,
				"Flagstone",
				s * 17,
				0.028,
				a + i * 14 - 7,
				4,
				0.056,
				4,
				"737491",
				"tile",
				rot(0, 0.785, 0)
			)
		end
	end
end
local function passBeyond(m, z)
	-- Long sightline terminates at a layered saddle beyond the final exit.
	local pass = group(m, "Sun pass")
	local b = z.endDepth
	block(pass, "Trail", 0, -0.5, b + 44, 130, 1, 88, "bd8c5c", "tile")
	for i = 1, 15 do
		local width = 18 - i * 0.6
		block(pass, "Step", 0, i * 0.4, b + 3 * i, width, i * 0.8, 3, "d6a578", "tile")
		for _, side in { -1, 1 } do
			block(
				pass,
				"Moss",
				side * (width / 2 + 3.5),
				i * 0.45,
				b + 3 * i,
				7,
				i * 0.9,
				3,
				"767096",
				"tile"
			)
		end
	end
	for _, s in { -1, 1 } do
		for i = 0, 5 do
			local x = 22 + i * 17
			local d = b + 16 + i % 3 * 23
			local h = ({ 22, 46, 62, 43, 73, 83 })[i + 1] + s * 6
			for k = 0, 2 do
				local span = 28 - 6 * k
				block(pass, "Rock", x * s, h * (k + 0.5) / 3, d, span, h / 3, span, "64536a", "wall")
				block(pass, "Grass", x * s, h * (k + 1) / 3, d, span + 1, 2, span + 1, "798389", "wall")
			end
			if i <= 2 then
				local tx = (x - 3) * s
				disc(pass, "Elm", tx, h + 4, d, 0.9, 6, "733837")
				for j = -1, 1 do
					orb(
						pass,
						"Blossom",
						tx + 3 * j,
						h + 9 - math.abs(j) * 2,
						d + j,
						3.8,
						j == 0 and "ae5d68" or "893f56"
					)
				end
			end
		end
	end
	spire(pass, -13, 0, b + 53, 11, 28)
	spire(pass, 12, 0, b + 60, 12, 38)
	for i = -5, 5 do
		local h = 20 + 8 * math.abs(i) + ((i + 5) * 7) % 16
		for k = 0, 3 do
			block(
				pass,
				"Distant peak",
				i * 20 + k * 1.5,
				h * (k + 0.5) / 4,
				b + 78,
				29 - k * 5,
				h / 4,
				19 - k * 2,
				"ab7374",
				"wall"
			)
		end
	end
	block(pass, "Sun", -3, 39, b + 98, 3, 37, 37, "ff613b", "round", rot(0, math.pi / 2, 0)).Material =
		Enum.Material.Neon
end

local scenery = { mesa, city, snow, village, overpass, borough, ward, bazaar, castle }
local floors = {
	{ "bceaff", "d2f2ff" },
	{ "303545", "393e50" },
	{ "dceaf8", "eef6ff" },
	{ "eacd96", "f6dfb1" },
	{ "6b7079", "767984" },
	{ "decdb3", "e7d7bd" },
	{ "393745", "2a2838" },
	{ "efce91", "ffe5ae" },
	{ "b5b4cb", "a5a8bc" },
}
local apron = group(root, "Approach")
tiles(apron, 0, zones[1].startDepth, 32, floors[1])
for _, s in { -1, 1 } do
	block(apron, "Cut bank", 48 * s, 10, 24, 32, 28, 8, "e8aabb", "wall")
	block(apron, "Overhang", 48 * s, 25, 24, 32, 2, 8, "62b6ee", "wall")
	block(apron, "Support", s * 27, 8, 27, 10, 16, 2, "f2c3ce", "wall")
	block(apron, "Cap", s * 27, 16.55, 27, 10, 1.1, 2, "62b6ee", "wall")
	mesaTree(apron, s * 29, 9, 23, 5)
	mesaTree(apron, s * 26, 17.1, 26, 8)
	for step = 1, 2 do
		block(
			apron,
			"Buttress",
			s * (32 - step * 2.5),
			step * 4,
			21 + step * 2,
			step * 5,
			step * 8,
			2,
			step == 2 and "f2c3ce" or "ffcbd7",
			"wall"
		)
		block(
			apron,
			"Rim",
			s * (32 - step * 2.5),
			step * 8 + 0.5,
			21 + step * 2,
			step * 5 + 0.3,
			1,
			2,
			"62b6ee",
			"wall"
		)
	end
end
for _, tree in apron:GetChildren() do
	if tree.Name == "Pearlwood" and tree.Root.Position.Y < 12 then
		tree:PivotTo(tree:GetPivot() + V(math.sign(tree.Root.Position.X) * 0.98, 0, 0.48))
	end
end
for index, build in ipairs(scenery) do
	local z = zones[index]
	local m = group(root, z.name)
	local c = palettes[index]
	local road = group(m, "Avenue")
	tiles(road, z.startDepth, z.endDepth, wall, floors[index])
	block(road, "Seam", 0, 0.036, z.startDepth, wall * 2, 0.072, 0.34, c[7], "lit")
	for _, s in { -1, 1 } do
		local bank = group(m, s < 0 and "West" or "East")
		terraces(bank, s, z, c)
		for _, d in z.depths do
			portal(bank, s, d, c, index)
		end
	end
	build(m, z)
	if index == #zones then
		passBeyond(m, z)
	end
end

-- Archive by original parent, preserving pivots and avoiding any change to the garden banks.
local old = world:FindFirstChild(root.Name)
assert(
	not old or old:GetAttribute("RangeBuilder") or old:GetAttribute("FourBiomeBuilder"),
	"Unowned Biomes model"
)
local storage = game:GetService("ServerStorage")
local archive = storage:FindFirstChild("PreBiomeRange")
if not archive then
	archive = Instance.new("Folder")
	archive.Name = "PreBiomeRange"
	archive:SetAttribute("FourBiomeBuilder", true)
	archive.Parent = storage
end
assert(archive:GetAttribute("FourBiomeBuilder"), "Unowned archive")
local function park(parent, selectPart)
	for _, obj in parent:GetChildren() do
		if selectPart(obj) then
			local folder = archive:FindFirstChild(parent.Name) or group(archive, parent.Name)
			obj.Parent = folder
		end
	end
end
for _, m in world:GetChildren() do
	if m.Name:match("^Arcade%d+$") then
		park(m, function(p)
			return p.Name == "Paving"
		end)
	end
end
park(world.SunleafGrove, function(p)
	local v = p:GetPivot().Position
	return (p.Name == "Oak" or p.Name == "Azalea") and math.abs(v.X) < 64 and v.Z < -20
end)
park(world.Valley, function(p)
	if not p:IsA("BasePart") then
		return false
	end
	if p.Name == "Sill" or p.Name == "Keystone" or p.Name == "Alcove" then
		return true
	end
	return p.Position.Z < -20
		and math.abs(p.Position.X) < 64
		and (p.Name == "Crest" or p.Name == "Ridge" or p.Name == "Clay" or p.Name == "Fringe")
end)
local festival = {
	"Foot",
	"Sun",
	"Tile",
	"Lantern",
	"Seal",
	"Lintel",
	"Wing",
	"Gallery",
	"Gold",
	"Keep",
	"Cord",
	"Pillar",
	"Gate",
}
park(world.Skyline, function(p)
	return p:IsA("BasePart") and p.Position.Z < 0 and table.find(festival, p.Name)
end)
if old then
	old:Destroy()
end
root.Parent = world
local lighting = game:GetService("Lighting")
lighting.Bloom.Intensity = 0.26
lighting.Bloom.Size = 16
lighting.ColorCorrection.Saturation = 0.20
lighting.ColorCorrection.Contrast = 0.075
lighting.Atmosphere.Density = 0.225
lighting.Atmosphere.Haze = 0.88
return { parts = #root:GetDescendants(), parked = #archive:GetDescendants() }
