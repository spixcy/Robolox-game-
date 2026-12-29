-- Bake after Valley. Art only. Existing shop prompts, keeper models and firing trigger stay intact.
local world = workspace.Starfall
local market = Instance.new("Model")
market.Name = "MarketLights"
local V, rgb, M = Vector3.new, Color3.fromHex, Enum.Material
local function box(name, x, y, z, w, h, d, color, lit)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
	p.Position = V(x, y, z)
	p.Size = V(w, h, d)
	p.Color = rgb(color)
	p.Material = lit and M.Neon or M.SmoothPlastic
	p.CastShadow = not lit
	p.Parent = market
	return p
end
local function stud(p, color)
	p.Material = M.Plastic
	p.TopSurface = Enum.SurfaceType.Studs
	p.FrontSurface = Enum.SurfaceType.Studs
	p.BackSurface = Enum.SurfaceType.Studs
	p.LeftSurface = Enum.SurfaceType.Studs
	p.RightSurface = Enum.SurfaceType.Studs
	p.Color = rgb(color)
end
local function glow(part, color, diameter, offset)
	local center = Instance.new("Attachment")
	center.Name = "Halo"
	center.Position = offset or Vector3.zero
	center.Parent = part
	local p = Instance.new("ParticleEmitter")
	p.Texture = "rbxasset://textures/glow.png"
	p.LightInfluence = 0
	p.LightEmission = 1
	p.Color = ColorSequence.new(rgb(color))
	p.Size = NumberSequence.new(diameter)
	p.Transparency = NumberSequence.new(0.82)
	p.Speed = NumberRange.new(0)
	p.Rate = 2
	p.Lifetime = NumberRange.new(1.5)
	p.ZOffset = 1.2
	p:AddTag("StarfallDust")
	p.Parent = center
end
local function lamp(x, z)
	local ink = "19394a"
	box("Foot", x, 3.35, z, 2.1, 0.7, 2.1, ink)
	box("LampPost", x, 7.3, z, 0.86, 8, 0.86, "265746")
	for _, y in { 5.1, 7.15, 9.2 } do
		box("Band", x, y, z, 1.06, 0.47, 1.06, "ff2344", true)
	end
	for _, y in { 10.3, 12.95 } do
		box("Lip", x, y, z, 2.8, 0.44, 2.8, ink)
	end
	box("Glaze", x, 13.3, z, 2.3, 0.3, 2.3, "d9f9ff", true)
	local core = box("Lantern", x, 11.64, z, 2.18, 2.23, 2.18, "fff499", true)
	glow(core, "ffdb65", 9)
	local light = Instance.new("PointLight")
	light.Range = 13
	light.Brightness = 1.15
	light.Color = rgb("ffcd76")
	light.Parent = core
end
for _, s in { -1, 1 } do
	for _, site in { { 14, 20 }, { 36, 34 }, { 72, 24 }, { 92, 53 }, { 55, 63 }, { 55, 100 } } do
		lamp(s * site[1], site[2])
	end
	local x = s * 44
	local theme = s < 0 and "19ece8" or "ff60bf"
	for _, dx in { -6, 6 } do
		box("Bracket", x + dx, 3.36, 16, 1.5, 0.7, 2.6, "9b5229")
		box("Band", x + dx, 6, 16, 1.5, 0.52, 2.6, theme, true)
	end
	for j = -2, 2 do
		box("Ticket", x + 2.2 * j, 5, 17.05, 1.65, 1.7, 0.18, "b06437")
		box("Star", x + 2.2 * j, 5, 17.2, 0.95, 0.95, 0.22, j == 0 and theme or "ffd553", j == 0).CFrame *= CFrame.Angles(
			0,
			0,
			math.pi / 4
		)
	end
	for _, z in { 10, 18 } do
		box("Strip", x, 11.2, z, 14.3, 0.28, 0.4, theme, true)
	end
	local trim = box("CounterGlow", x, 6.6, 17.27, 14.2, 0.32, 0.32, theme, true)
	for j = -1, 1 do
		glow(trim, theme, 6, V(j * 4, 0, 0))
	end
end
for _, p in world.LaunchDeck:GetChildren() do
	local name = p.Name
	local theme = p.Position.X < 0 and "15ecfd" or "ff61bf"
	local halo = p:FindFirstChild("Halo")
	if halo then
		halo:Destroy()
	end
	if name == "Awning" or name == "Valance" then
		local stripe = math.round((math.abs(p.Position.X) - 44) / 2) % 2 == 0
		p.Material = M.Plastic
		p.Color = rgb(stripe and theme or "f3fcff")
		if stripe and name == "Valance" then
			glow(p, theme, 7)
		end
	elseif name == "Frame" or name == "Board" or name == "Counter" then
		stud(p, name == "Board" and "ab6235" or "ea9a4e")
	elseif name == "Lamp" then
		p.Color = rgb("fff6ac")
		glow(p, "ffde76", 7)
	elseif name == "Gear" or name == "Roster" then
		p.Position = V(p.Position.X, 15, 18)
		p.Tag.Title.Text = name == "Gear" and "GEAR SHOP" or "SPIRITS"
		p.Tag.Title.Font = Enum.Font.FredokaOne
		p.Tag.Title.TextColor3 = rgb(theme)
		p.Tag.Title.Ink.Thickness = 3
		p.Tag.MaxDistance = 72
	elseif name == "Post" or name == "Rail" or name == "Cap" then
		stud(p, name == "Rail" and "ffbe69" or name == "Cap" and "ffde84" or "bb6b35")
	elseif name == "Launch" then
		stud(p, "ff9e28")
	elseif name == "Chevron" then
		p.Material = M.Plastic
		p.Color = rgb("ffda24")
		p.Size = V(0.63, 0.16, 2.9)
	elseif name == "Pad" then
		p.Transparency = 1
	end
end
for _, p in world.FiringLine:GetChildren() do
	if p.Name == "Hazard" then
		p.CFrame = CFrame.new(p.Position)
		p.Size = V(1.32, 0.09, 0.4)
		p.Material = M.Neon
		p.Color = rgb("ff1b46")
	elseif p.Name == "Rail" then
		p.Transparency = 1
	elseif p.Name == "Guide" then
		p.Material = M.Plastic
		p.Color = rgb("ffe776")
	elseif p.Name == "Threshold" then
		p.Color = rgb("ffbd47")
	elseif p.Name == "RangeSign" then
		p.Tag.MaxDistance = 18
	end
end
-- Small, slow drifting stars, with no particle sheet in front of the reticle.
local function dust(x, y, z, w, h, d, rate, size)
	local volume = box("Starfield", x, y, z, w, h, d, "ffffff")
	volume.Transparency = 1
	volume.CastShadow = false
	local p = Instance.new("ParticleEmitter")
	p.Texture = "rbxasset://textures/sparkle.png"
	p.LightInfluence = 0
	p.LightEmission = 1
	p.Brightness = 2.6
	p.Speed = NumberRange.new(0.7, 2.2)
	p.EmissionDirection = Enum.NormalId.Bottom
	p.Acceleration = V(0.18, 0, 0)
	p.Rotation = NumberRange.new(0, 80)
	p.RotSpeed = NumberRange.new(-20, 20)
	p.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.33, size, size * 0.65),
		NumberSequenceKeypoint.new(0.65, size * 0.35),
		NumberSequenceKeypoint.new(1, 0),
	})
	p.Rate = rate
	p.Lifetime = NumberRange.new(5, 9)
	p:AddTag("StarfallDust")
	p.Parent = volume
end
dust(0, 18, 56, 232, 23, 112, 62, 0.54)
dust(0, 47, 50, 250, 42, 140, 105, 1.14)
dust(0, 37, -105, 80, 38, 220, 46, 1.04)
-- Broad, stepped clouds carry the same silhouette as the trees.
local rng = Random.new(90)
for i = 1, 21 do
	local theta = i * math.pi * 2 / 21
	local cf = CFrame.new(0, rng:NextInteger(51, 91), -32)
		* CFrame.Angles(0, theta, 0)
		* CFrame.new(0, 0, -rng:NextInteger(180, 250))
	for k = -2, 2 do
		local height = rng:NextInteger(3, 8) + (2 - math.abs(k)) * 3
		local p = box("Cloud", 0, 0, 0, 11, height, 17, "d3edff")
		p.CastShadow = false
		p.CFrame = cf * CFrame.new(k * 11, height / 2, 0)
	end
end
local previous = world:FindFirstChild(market.Name)
if previous then
	previous:Destroy()
end
market.Parent = world
return #market:GetDescendants()
