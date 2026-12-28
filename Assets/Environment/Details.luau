-- Finishing pass after Festival. Rebuilds the plaza details.
local world = workspace.Starfall
if world:FindFirstChild("Details") then
	world.Details:Destroy()
end
local folder = Instance.new("Model")
folder.Name = "Details"
local function block(name, pos, size, col, rot, lit)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanTouch = false
	p.CanCollide = false
	p.CanQuery = false
	p.Size = size
	p.CFrame = CFrame.new(pos) * (rot or CFrame.identity)
	p.Color = Color3.fromHex(col)
	p.Material = lit and Enum.Material.Neon or Enum.Material.SmoothPlastic
	p.Parent = folder
	return p
end
local V, A = Vector3.new, CFrame.Angles
local gold, ink = "ffb336", "202647"
for _, s in { -1, 1 } do
	local x = s * 44
	block("Timber", V(x, 12, 0.4), V(14, 16, 1), "d44b43")
	for k = -1, 1 do
		block("Screen", V(x + k * 4, 12, 1), V(3.5, 14, 0.35), ink)
		for j = 1, 6 do
			block("Paper", V(x + k * 4, 5 + j * 2, 1.2), V(2.7, 1.5, 0.25), "ffd477")
		end
	end
	for k = 0, 2 do
		block("Canopy", V(x, 20 + k, 0.1), V(20 - k * 3, 1.35, 4 - k), "284681")
	end
	block("Lintel", V(x, 19.35, 1), V(19, 0.4, 3), gold)
	block("SiIk", V(x, 14, 2), V(5, 10, 0.4), s == -1 and "13d9b8" or "fa5892")
	block("Emblem", V(x, 14, 2.4), V(3, 3, 0.38), "fff8c2", A(0, 0, 0.78))
	for _, z in { 9, 38, 64 } do
		local a = 28 * s
		block("柱", V(a, 6, z), V(0.68, 6, 0.68), ink)
		block("Lamp", V(a, 10, z), V(1.6, 2.4, 1.6), "ffc576", nil, true)
		for _, y in { 8.8, 11.25 } do
			block("Trim", V(a, y, z), V(2.1, 0.42, 2.1), ink)
		end
		block("Finial", V(a, 11.8, z), V(0.86, 0.86, 0.86), gold, A(0, 0, 0.78))
	end
	local rng = Random.new(630 + s)
	for i = 1, 68 do
		local xx = rng:NextNumber(8, 66) * s
		local z = rng:NextNumber(7, 42)
		if math.abs(xx) > 32 or math.abs(z - 21) > 6 then
			local c = ({ "fff4ad", "ffe1e6", "fff7f3", "ff8ca0" })[i % 4 + 1]
			block("Leaves", V(xx, 3.25, z), V(1.4, 0.45, 0.4), "49aa48", A(0, i, 0.25))
			block("Petals", V(xx, 3.62, z), V(0.62, 0.59, 0.62), c, A(0, i, 0.2))
		end
	end
end
for _, p in world:GetDescendants() do
	if p:IsA("BasePart") and (p.Name == "Gallery" or p.Name == "Paper") then
		p.Material = Enum.Material.SmoothPlastic
		p.Color = Color3.fromHex("ffbd5b")
	elseif p.Name == "Light" and p:IsA("BasePart") then
		p.Color = Color3.fromHex("ff6c42")
	elseif p.Name == "Training" then
		p.Tag.Size = UDim2.fromScale(9, 2.1)
	end
end
folder.Parent = world
game.Lighting.ExposureCompensation = -0.23
return #folder:GetChildren()
