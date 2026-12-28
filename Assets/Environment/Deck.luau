local world = workspace.Starfall
if world:FindFirstChild("FiringLine") then
	world.FiringLine:Destroy()
end
local deck = Instance.new("Model")
deck.Name = "FiringLine"
local function add(name, x, y, z, w, h, d, color, angle, glow)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.Size = Vector3.new(w, h, d)
	p.CFrame = CFrame.new(x, y, z) * CFrame.Angles(0, angle or 0, 0)
	p.Color = Color3.fromHex(color)
	p.Material = glow and Enum.Material.Neon or Enum.Material.Metal
	p.Parent = deck
	return p
end
local navy, gold, ivory = "172448", "ffac19", "fff0ab"
for _, z in { 1, 5.7 } do
	add("Rail", 0, 3.3, z, 64, 0.15, 1.2, navy)
	for x = -30, 30, 2 do
		add("Hazard", x, 3.4, z, 1, 0.09, 1.15, gold, 0.42)
	end
	add("Threshold", 0, 3.47, z + 0.56, 62, 0.12, 0.18, ivory, 0, true)
end
for i = -3, 3 do
	for _, s in { -1, 1 } do
		for j = 1, 3 do
			add("Guide", i * 8 + s * 0.64, 3.4, 1.4 + j, 0.42, 0.11, 1.8, ivory, -s * 0.89, true)
		end
	end
end
for _, s in { -1, 1 } do
	local x = s * 30
	add("Pylon", x, 8, 4, 2.5, 10, 3, navy)
	for i = 1, 6 do
		add("Beacon", x, 3 + i * 1.5, 5.53, 1.7, 1.35, 0.21, i % 2 == 0 and "f43944" or "ffecd0")
	end
	add("Light", x, 13.4, 4, 2, 1.12, 2, gold, 0, true)
	local emitter = Instance.new("ParticleEmitter")
	emitter.Rate = 5
	emitter.Lifetime = NumberRange.new(1, 2)
	emitter.Speed = NumberRange.new(2, 4)
	emitter.Size = NumberSequence.new(0.34, 0)
	emitter.Color = ColorSequence.new(Color3.fromHex(gold))
	emitter.Parent = deck:GetChildren()[#deck:GetChildren()]
end
local anchor = add("RangeSign", 0, 14, 2, 1, 1, 1, navy)
anchor.Transparency = 1
local tag = world.LaunchDeck.Training.Tag:Clone()
tag.Parent = anchor
tag.Size = UDim2.fromOffset(255, 58)
tag.Title.Text = "SHOOTING RANGE"
tag.Title.TextColor3 = Color3.fromHex("ffda49")
tag.MaxDistance = 45
tag.StudsOffset = Vector3.new(0, 0, 0)
tag.Title.Size = UDim2.fromOffset(255, 32)
local sub = tag.Title:Clone()
sub.Size = UDim2.fromOffset(194, 21)
sub.Text = "CROSS THE LINE TO SCOPE"
sub.TextColor3 = Color3.new(1, 1, 1)
sub.Position = UDim2.fromOffset(30, 33)
sub.Parent = tag
deck.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
deck.Parent = world
return #deck:GetChildren()
