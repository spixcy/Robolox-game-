local world = workspace.Starfall
local plots = world.Gardens
for _, p in plots:GetChildren() do
	if p.Name == "Socket" or p.Name == "Halo" or p.Name == "Base" then
		p:Destroy()
	end
end
if world:FindFirstChild("Districts") then
	world.Districts:Destroy()
end
local root = Instance.new("Model")
root.Name = "Districts"
local function block(name, x, y, z, w, h, d, c, rot, lit)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = Vector3.new(w, h, d)
	p.Anchored = true
	p.CanTouch = false
	p.CanCollide = false
	p.CanQuery = false
	p.Color = Color3.fromHex(c)
	p.Material = lit and Enum.Material.Neon or Enum.Material.SmoothPlastic
	p.CFrame = CFrame.new(x, y, z) * (rot or CFrame.identity)
	p.Parent = root
	return p
end
local dark, gold = "1c2544", "f8b633"
for i = 1, 4 do
	plots["Lot" .. i].Position = Vector3.new(32 * i - 80, 16, 58)
	for j = 1, 8 do
		local x, z = 32 * i - 80 + ((j - 1) % 4 - 1.5) * 6.85, if j <= 4 then 52 else 62
		for k, c in { dark, j > 6 and "9669bc" or "14e2c8", dark } do
			local d = 6.3 - k * 0.45
			block(
				"Stand" .. i .. "_" .. j,
				x,
				3.32 + k * 0.42,
				z,
				0.56,
				d,
				d,
				c,
				CFrame.Angles(0, 0, math.pi / 2),
				k == 2
			).Shape =
				Enum.PartType.Cylinder
		end
	end
end
local colors = { "ff7953", "ed5093", "28dcd9", "60a3ff", "9659ef", "ec559e" }
for i = 1, 6 do
	local z = -40 * i + 20
	local c = colors[i]
	for _, s in { -1, 1 } do
		local x = s * 29
		for n = -1, 1 do
			block("Light post", x, 3, z + n * 12, 0.28, 6, 0.28, dark)
			block("Tile", x, 6.6, z + n * 12, 1.2, 1.2, 1.2, c, CFrame.Angles(0, 0, 0.78), true)
		end
		for k = 1, 5 do
			block("Balcony", s * 32, 14, z - 18 + k * 6, 0.36, 2.9, 0.34, gold)
		end
		block("Handrail", s * 32, 15.4, z, 1, 0.5, 32, dark)
		block("Gallery", s * 34, 13, z, 5, 0.46, 32, c)
		for n = -1, 1 do
			for k = 1, 4 do
				block("Mullion", s * 52, 32, z + n * 9 + k, 1, 15, 0.3, dark)
			end
		end
	end
	if i % 2 == 0 then
		block("Skywalk", 0, 28, z, 68, 1.8, 5, dark)
		block("Edge", 0, 29, z + 2.5, 68, 0.4, 0.4, c, nil, true)
		for k = -6, 6 do
			block("Rail", k * 5, 30, z + 2, 0.45, 2, 0.45, gold)
		end
		block("Balustrade", 0, 31, z + 2, 66, 0.46, 0.5, dark)
	end
end
for _, x in { -48, -16, 16, 48 } do
	for j = 1, 5 do
		block("Path", x, 3.05, 30 + j * 3.3, 6.8, 0.14, 2.9, j % 2 == 0 and "f4cd82" or "ffdf9f")
	end
end
root.Parent = world
world.FiringLine.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
plots.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
return #root:GetChildren()
