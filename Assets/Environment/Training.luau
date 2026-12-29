-- Edit-time builder. Re-run after rebuilding the garden floors.
local gardens = workspace.Starfall.Gardens
local red, cream, navy = "ff243b", "fff2ca", "28233d"
local wood, straw, gold = "995233", "f4b548", "ffdb6b"
local tilt = CFrame.Angles
local upright = tilt(0, 0, math.pi / 2)
local forward = tilt(0, math.pi / 2, 0)

local function build(lot, index)
	local station = Instance.new("Model")
	station.Name = "Training" .. index
	station:SetAttribute("Variant", "Straw")
	station:SetAttribute("Active", false)
	station:SetAttribute("ShotTime", 0)
	station:SetAttribute("Hits", 0)
	local center = lot.Position + Vector3.new(18, lot.Size.Y / 2, -lot.Size.Z / 2 - 13)
	local function part(parent, name, localFrame, size, color, material, round)
		local p = Instance.new("Part")
		p.Name = name
		p.Anchored = true
		p.CanTouch = false
		p.CanCollide = false
		p.CanQuery = false
		p.CastShadow = parent ~= station
		p.Shape = if round then Enum.PartType.Cylinder else Enum.PartType.Block
		p.Size = size
		p.CFrame = CFrame.new(center) * tilt(0, math.pi, 0) * localFrame
		p.Color = Color3.fromHex(color)
		p.Material = material or Enum.Material.SmoothPlastic
		p.Parent = parent
		return p
	end

	local radius = 5
	local circle = part(
		station,
		"Circle",
		CFrame.new(0, 0.065, 0) * upright,
		Vector3.new(0.06, radius * 2, radius * 2),
		red,
		Enum.Material.Neon,
		true
	)
	circle.Transparency = 0.89
	for n = 1, 16 do
		local frame = tilt(0, n * math.pi / 8, 0) * CFrame.new(0, 0.13, radius)
		part(station, "Dash", frame, Vector3.new(1.42, 0.12, 0.46), red, Enum.Material.Neon)
	end

	local dummy = Instance.new("Model")
	dummy.Name = "Dummy"
	dummy.Parent = station
	local function block(name, x, y, z, w, h, d, color, rot, material)
		return part(
			dummy,
			name,
			CFrame.new(x, y, 7.5 + z) * (rot or CFrame.identity),
			Vector3.new(w, h, d),
			color,
			material
		)
	end
	local function disc(name, y, z, depth, width, color, axis)
		return part(dummy, name, CFrame.new(0, y, 7.5 + z) * axis, Vector3.new(depth, width, width), color, nil, true)
	end
	disc("Foot", 0.21, 0, 0.42, 3.4, navy, upright)
	disc("Trim", 0.52, 0, 0.24, 3.1, gold, upright)
	local post = block("Post", 0, 2.4, 0, 1.15, 4.8, 1.15, wood, nil, Enum.Material.Wood)
	post.CanCollide = true
	block("Crossbar", 0, 3.95, 0, 5.7, 0.65, 0.65, wood, nil, Enum.Material.Wood)
	for _, s in { -1, 1 } do
		block("Bundle", s * 2.1, 3.95, 0, 1.55, 1.05, 1.06, straw)
		block("Tie", s * 2.42, 3.95, 0, 0.25, 1.12, 1.12, wood)
		block("Tuft", s * 2.91, 3.94, 0, 0.35, 1.35, 1.2, gold, tilt(0, 0, -s * 0.12))
	end
	block("Coat", 0, 3.45, 0, 2.7, 2.7, 1.52, straw)
	block("Sash", 0, 2.32, 0, 2.8, 0.36, 1.62, wood)
	block("Head", 0, 5.9, 0, 2.3, 2.08, 1.8, gold)
	block("Scarf", 0, 4.92, 0, 2.54, 0.46, 1.99, red)
	block("Tail", 1.46, 4.59, 0.17, 0.54, 1.48, 0.32, red, tilt(0, 0, 0.62))
	for _, s in { -1, 1 } do
		for _, a in { -1, 1 } do
			block("Stitch", s * 0.48, 5.96, -0.92, 0.14, 0.59, 0.09, navy, tilt(0, 0, a * 0.78))
		end
	end
	disc("Brim", 6.86, 0, 0.21, 3.7, straw, upright)
	disc("Crown", 7.21, 0, 0.61, 2.35, gold, upright)
	disc("Band", 7.05, 0, 0.22, 2.41, navy, upright)
	disc("Rim", 3.52, -0.83, 0.16, 2.68, navy, forward).CanQuery = true
	disc("Target", 3.52, -0.96, 0.15, 2.46, red, forward).CanQuery = true
	disc("Ring", 3.52, -1.06, 0.1, 1.74, cream, forward).CanQuery = true
	local bull = disc("Bullseye", 3.52, -1.17, 0.16, 0.98, red, forward)
	bull.CanQuery = true
	local sparks = Instance.new("ParticleEmitter")
	sparks.Name = "Impact"
	sparks.Rate = 0
	sparks.Color = ColorSequence.new(Color3.fromHex(cream), Color3.fromHex(straw))
	sparks.LightEmission = 1
	sparks.SpreadAngle = Vector2.new(75, 75)
	sparks.EmissionDirection = Enum.NormalId.Right
	sparks.Lifetime = NumberRange.new(0.18, 0.36)
	sparks.Speed = NumberRange.new(5, 11)
	sparks.Size = NumberSequence.new(0.7, 0)
	sparks.Parent = bull

	local tag = Instance.new("BillboardGui")
	tag.Name = "Tag"
	tag.MaxDistance = 34
	tag.Size = UDim2.fromOffset(180, 28)
	tag.StudsOffsetWorldSpace = Vector3.new(0, 5.2, 0)
	tag.Parent = bull
	local title = Instance.new("TextLabel")
	title.Name = "Title"
	title.BackgroundTransparency = 1
	title.Size = UDim2.fromScale(1, 1)
	title.Font = Enum.Font.GothamBlack
	title.TextSize = 16
	title.TextColor3 = Color3.fromHex(cream)
	title.TextStrokeTransparency = 0
	title.TextStrokeColor3 = Color3.fromHex(navy)
	title.Text = "TRAIN  •  0" .. index
	title.Parent = tag
	local old = gardens:FindFirstChild(station.Name)
	if old then
		old:Destroy()
	end
	station.Parent = gardens
end
for _, lot in gardens:GetChildren() do
	local index = lot.Name:match("^Lot(%d+)$")
	if index then
		build(lot, index)
	end
end
