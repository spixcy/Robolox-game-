local Rules = require(script.Parent.Rules)
local C, A = CFrame.new, CFrame.Angles
return function(id)
	local name, coat, lens, scarf, _, _, typeName = table.unpack(Rules.heroes[id])
	local m = Instance.new("Model")
	m.Name = name
	local function block(label, x, y, z, w, h, d, c, tilt, lit)
		local p = Instance.new("Part")
		p.Name = label
		p.Size = Vector3.new(w, h, d)
		p.CFrame = C(x, y, z) * A(0, 0, tilt or 0)
		p.Anchored = true
		p.CanQuery = false
		p.CanTouch = false
		p.CanCollide = false
		p.Material = lit and Enum.Material.Neon or Enum.Material.SmoothPlastic
		p.Color = Color3.fromHex(c)
		p.Parent = m
		return p
	end
	local ink = "171931"
	local gilt = "ffb545"
	m.PrimaryPart = block("Robe", 0, 0, 0, 2.25, 2.1, 1.65, coat)
	block("Sash", 0, -0.48, 0, 2.4, 0.42, 1.8, ink)
	block("Clasp", 0, -0.47, -0.93, 0.54, 0.54, 0.25, gilt, 0.78)
	block("Hood", 0, 1.87, 0, 3.35, 2.44, 2.43, coat)
	block("Mask", 0, 1.77, -1.13, 2.93, 1.52, 0.43, ink)
	block("Gem", 0, 2.73, -1.31, 0.59, 0.59, 0.2, scarf, 0.78)
	block("Cowl", 0, 0.75, -0.1, 2.79, 0.49, 2.32, scarf, -0.08)
	block("Ribbon", 1.5, 0.1, 0.99, 2.65, 0.58, 0.3, scarf, -0.45)
	for _, s in { -1, 1 } do
		block("Boot", 0.66 * s, -1.48, 0, 0.97, 1.05, 1.34, ink, 0.11 * s)
		block("Sock", 0.66 * s, -1.21, 0, 0.99, 0.27, 1.39, scarf, 0.11 * s)
		block("Sleeve", 1.45 * s, -0.09, 0, 0.86, 1.55, 1.52, coat, 0.24 * s)
		block("Cuff", 1.57 * s, -0.61, -0.04, 0.95, 0.33, 1.56, gilt, 0.24 * s)
		block("Glove", 1.68 * s, -0.98, 0, 0.73, 0.62, 1.08, ink, 0.24 * s)
		block("Eye", 0.68 * s, 1.85, -1.38, 0.37, 0.67, 0.12, lens, -0.08 * s, true)
		block("Cheek", 1.1 * s, 1.34, -1.38, 0.35, 0.13, 0.14, scarf)
		if id == 1 then
			block("Whisker", 1.69 * s, 1.35, -0.98, 0.68, 0.12, 0.2, gilt, 0.3 * s)
		elseif id == 2 then
			block("Bow", 0.41 * s, 0.7, -1.25, 0.68, 0.6, 0.22, "fe668c", s * 0.5)
		elseif id == 3 then
			block("Bubble", 1.7 * s, 1.42, -0.65, 0.48, 0.48, 0.56, lens, 0.6, true)
		elseif id == 4 then
			block("Ice", 1.65 * s, 0.35, -0.14, 0.8, 1.22, 1.35, "d7fbff", 0.64 * s)
		elseif id == 5 or id == 7 then
			for k = 1, 3 do
				block(
					"Pinion",
					s * (1.65 + k * 0.35),
					1.85 - 0.7 * k,
					1.14,
					0.66,
					2.8,
					0.36,
					k == 1 and gilt or scarf,
					-0.65 * s
				)
			end
		else
			block("Gorget", 1.35 * s, 0.37, -0.32, 1.36, 0.62, 1.52, gilt, 0.26 * s)
			block("Horn", 1.55 * s, 2.75, -0.9, 0.37, 1.44, 0.44, scarf, -s * 0.62)
		end
		if typeName == "Fin" then
			for k = 0, 2 do
				block("Scale", s * (1.9 - 0.18 * k), 1.7 + 0.53 * k, 0, 1, 0.62, 1, scarf, 0.45 * s)
			end
		else
			local h = typeName == "Hare" and 2.25 or 1.27
			block("Ear", s * 1.14, 2.8 + h * 0.36, 0, 0.86, h, 1, coat, -s * 0.28)
			block("Lining", s * 1.14, 2.8 + h * 0.36, -0.53, 0.43, h * 0.71, 0.12, scarf, -s * 0.28)
		end
	end
	if id >= 5 then
		block("Crown", 0, 3.02, -0.85, 2.6, 0.38, 0.92, gilt)
		for i = -1, 1 do
			block("Point", i * 0.84, 3.32, -0.85, 0.58, 0.58, 0.53, i == 0 and lens or gilt, 0.78, i == 0)
		end
	end
	return m
end
