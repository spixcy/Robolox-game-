local Rules = require(script.Parent.Rules)
local C, A = CFrame.new, CFrame.Angles
local sides = { -1, 1 }
local complexions = {
	Engineer = "c88257",
	Knight = "a6634c",
	Captain = "df9665",
	Courier = "e6aa84",
	Mechanic = "b96942",
	Archer = "d18a63",
	Oracle = "f0b385",
	Merchant = "ae6740",
	Dancer = "8e4f37",
	Sentinel = "c98562",
	Empress = "f5c6b8",
}

-- Adult cast. The primary part sits at the garden preview's 2.05 stud pivot.
-- Dimensions below are measured from the soles. Joint is used only by Parade.
local function heroine(model, block, role, coat, hair, trim)
	model:SetAttribute("StandIn", true)
	local ink, ivory, brass = "1b1b38", "fff6e5", "ffbd47"
	local skin = complexions[role] or "ffceb0"
	local metal = (role == "Knight" or role == "Guard" or role == "Sentinel") and "a8d6ff" or brass
	local long = role == "Mage" or role == "Captain" or role == "Oracle" or role == "Dancer" or role == "Empress"
	local jacket = role == "Detective" or role == "Knight" or role == "Guard" or role == "Pilot" or role == "Sentinel"
	local function part(joint, name, x, y, z, w, h, d, color, tilt)
		local p = block(name, x, y - 2.05, z, w, h, d, color, tilt)
		if joint then
			p:SetAttribute("Joint", joint)
		end
		return p
	end

	model.PrimaryPart = part(nil, "Hem", 0, 2.05, 0, 1.64, 0.55, 1.08, coat)
	part(nil, "Tunic", 0, 3.16, 0, 1.52, 1.4, 0.96, coat)
	part(nil, "Collar", 0, 3.89, 0, 1.59, 0.28, 1.02, trim)
	part(nil, "Belt", 0, 2.48, 0, 1.65, 0.35, 1.1, ink)
	part(nil, "Buckle", 0, 2.48, -0.59, 0.34, 0.34, 0.11, metal, 0.785)
	part(nil, "Neck", 0, 4.08, 0, 0.68, 0.44, 0.67, skin)
	part("Head", "Face", 0, 4.96, -0.08, 1.72, 1.53, 1.38, skin)
	part("Head", "Smile", 0, 4.49, -0.783, 0.23, 0.045, 0.05, "963c48", 0.08)
	part("Head", "Hair", 0, 5.74, 0, 1.99, 0.48, 1.73, hair)
	part("Head", "Bob", 0, long and 4.47 or 5.05, 0.57, 1.92, long and 2.78 or 1.59, 0.69, hair)
	part("Head", "Fringe", -0.22, 5.56, -0.825, 0.53, 0.66, 0.17, hair, -0.55)
	for _, s in sides do
		local x = 0.39 * s
		local arm = "Arm" .. s
		part("Thigh" .. s, "Trouser", x, 1.91, 0, 0.72, 1.18, 0.78, jacket and coat or ink)
		part("Shin" .. s, "Boot", x, 0.93, 0, 0.7, 1.12, 0.77, ink)
		part("Shin" .. s, "Fold", x, 1.28, 0, 0.74, 0.19, 0.81, trim)
		part("Foot" .. s, "Sole", x, 0.23, -0.13, 0.73, 0.46, 1.04, ink)
		part(arm, "Sleeve", 1.06 * s, 3.24, 0, 0.62, 1.15, 0.86, coat, 0.09 * s)
		part(arm, "Cuff", 1.13 * s, 2.68, 0, 0.68, 0.27, 0.89, trim, 0.09 * s)
		part(arm, "Glove", 1.16 * s, 2.29, -0.06, 0.52, 0.57, 0.64, jacket and ink or skin)

		part("Head", "Side lock", 0.89 * s, 4.98, -0.48, 0.27, long and 2.03 or 1.33, 0.64, hair, 0.064 * s)
		part("Head", "Bangs", 0.58 * s, 5.55, -0.8, 0.63, 0.4, 0.21, hair, -0.29 * s)
		part("Head", "Eye", x, 4.88, -0.79, 0.3, 0.38, 0.059, ink)
		part("Head", "Lashes", x + 0.031 * s, 5.06, -0.82, 0.43, 0.09, 0.055, ink, 0.13 * s)
		part("Head", "Iris", x, 4.8, -0.83, 0.18, 0.14, 0.04, trim)
		part("Head", "Glint", x - 0.047, 4.98, -0.85, 0.093, 0.094, 0.04, ivory)
		if role == "Engineer" or role == "Mechanic" then
			part("Head", "Goggles", x, 5.83, -0.89, 0.69, 0.49, 0.23, ink)
			part("Head", "Glass", x, 5.83, -1.02, 0.52, 0.3, 0.09, "5ce7ff")
			part(nil, "Overall strap", x, 3.29, -0.52, 0.24, 1.22, 0.12, trim)
		elseif role == "Instructor" or role == "Scout" or role == "Duelist" then
			part(nil, "Overlap", 0.29 * s, 3.35, -0.52, 0.23, 1.13, 0.14, trim, -0.58 * s)
			if role == "Instructor" then
				part("Head", "Topknot", 0.82 * s, 5.95, 0.25, 0.86, 0.86, 0.86, hair).Shape = Enum.PartType.Ball
				part("Head", "Tie", 0.82 * s, 5.7, 0.24, 0.77, 0.16, 0.77, trim)
			else
				part(nil, "Scarf tails", 0.33 * s, 3.68 + s * 0.18, 1.33, 0.44, 0.24, 1.92, trim).CFrame *= A(
					0.2,
					0.12 * s,
					0
				)
			end
		elseif role == "Archer" or role == "Merchant" then
			part(nil, "Mantle", 0.45 * s, 3.68, -0.54, 0.91, 0.54, 0.24, trim, 0.39 * s)
			part("Head", "Earring", 1.02 * s, 4.37, -0.38, 0.19, 0.43, 0.19, brass)
		elseif role == "Courier" then
			part("Head", "Headset", 1.04 * s, 5.02, 0, 0.35, 0.79, 0.75, ink)
			part("Head", "Speaker", 1.24 * s, 5.02, 0, 0.11, 0.53, 0.53, coat, 0.2)
		elseif jacket then
			part(nil, "Lapel", 0.29 * s, 3.4, -0.51, 0.3, 1.08, 0.14, trim, -0.49 * s)
			part(arm, "Epaulet", 1.04 * s, 3.77, 0, 0.81, 0.34, 1.02, metal, -0.15 * s)
		elseif long then
			part(nil, "Coat tails", 0.76 * s, 1.86, 0.33, 0.51, 1.46, 0.94, coat, 0.26 * s)
			part(nil, "Edging", 0.52 * s, 2.03, -0.56, 0.19, 0.55, 0.09, trim)
		end
	end
	if role == "Engineer" then
		part(nil, "Toolkit", 0, 3.08, 0.7, 1.33, 1.51, 0.68, trim)
		part(nil, "Work pocket", 0, 2.98, -0.58, 0.99, 0.56, 0.11, trim)
	elseif role == "Courier" then
		part(nil, "Satchel", 0, 2.98, 0.9, 1.6, 1.53, 0.94, trim)
		part(nil, "Reflector", 0, 2.85, 0.91, 1.62, 0.24, 0.99, ivory)
		part(nil, "Shoulder strap", 0, 3.21, -0.53, 0.26, 1.83, 0.11, ink, -0.77)
	elseif role == "Detective" then
		part("Head", "Brim", 0, 5.67, -0.06, 2.72, 0.14, 2.31, trim, -0.07)
		part("Head", "Trilby", 0.04, 5.97, 0, 1.99, 0.53, 1.76, ink, -0.07)
		part(nil, "Tie", 0, 3.45, -0.6, 0.21, 0.74, 0.08, ivory)
	elseif role == "Knight" then
		part(nil, "Plate", 0, 3.22, -0.59, 1.46, 0.84, 0.14, metal)
		part(nil, "Crest", 0, 3.27, -0.71, 0.48, 0.48, 0.13, coat, 0.785)
		part("Head", "Circlet", 0, 5.63, -0.92, 1.92, 0.19, 0.12, metal)
		part("Head", "Crystal", 0, 5.64, -1.01, 0.37, 0.37, 0.13, coat, 0.785)
	elseif role == "Mage" then
		part("Head", "Wide brim", 0, 5.76, 0, 0.16, 3.14, 3.14, coat, 1.51).Shape = Enum.PartType.Cylinder
		part("Head", "Hat", 0, 5.98, 0, 0.39, 2.08, 2.08, trim, 1.51).Shape = Enum.PartType.Cylinder
		part("Head", "Crown", 0.09, 6.28, 0, 0.37, 1.64, 1.64, coat, 1.41).Shape = Enum.PartType.Cylinder
		part(nil, "Star", 0, 3.52, -0.57, 0.49, 0.49, 0.15, brass, 0.785)
	elseif role == "Scout" then
		part("Head", "Headband", 0, 5.56, -0.89, 1.94, 0.26, 0.15, trim)
		part("Head", "Ponytail", 0, 5.14, 1.03, 0.75, 1.88, 0.73, hair).CFrame *= A(-0.37, 0, 0)
	elseif role == "Captain" then
		part("Head", "Cap", 0, 5.92, 0, 0.51, 2.26, 2.26, coat, 1.62).Shape = Enum.PartType.Cylinder
		part("Head", "Peak", 0, 5.57, -0.84, 2.09, 0.13, 0.97, ink)
		part("Head", "Badge", 0, 5.9, -1.14, 0.33, 0.33, 0.12, brass, 0.785)
		part(nil, "Cord", 0, 3.29, -0.53, 0.14, 1.76, 0.11, brass, 0.74)
	elseif role == "Pilot" then
		part("Head", "Flight cap", 0, 5.95, 0, 0.51, 2.16, 2.16, coat, 1.48).Shape = Enum.PartType.Cylinder
		part("Head", "Visor", 0, 5.63, -0.86, 2.1, 0.15, 1.06, ink)
		part("Head", "Wings", 0, 5.97, -1.08, 1.03, 0.14, 0.11, brass)
		part("Head", "Insignia", 0, 5.98, -1.14, 0.31, 0.31, 0.13, ivory, 0.785)
		part(nil, "Flight pack", 0, 3, 0.74, 1.42, 1.36, 0.75, ink)
	elseif role == "Mechanic" then
		part("Head", "Bun", 0, 5.67, 1.05, 1.25, 1.25, 1.25, hair).Shape = Enum.PartType.Ball
		part(nil, "Coveralls", 0, 2.93, -0.58, 1.14, 0.79, 0.11, ink)
		for _, side in sides do
			part(nil, "Pocket", side * 0.76, 2.42, -0.54, 0.42, 0.62, 0.36, trim)
		end
	elseif role == "Guard" or role == "Sentinel" then
		local guard = role == "Guard"
		part("Head", "Helm", 0, 5.8, 0, 2.16, 0.69, 1.94, metal)
		part("Head", "Crest", 0, 6.15, 0.15, 0.41, 0.68, 1.82, guard and coat or trim)
		part(nil, "Breastplate", 0, 3.25, -0.57, 1.42, 1.06, 0.22, metal)
		part(nil, "Emblem", 0, 3.29, -0.71, 0.55, 0.55, 0.12, coat, 0.785)
		if guard then
			part("Arm-1", "Buckler", -1.44, 2.91, 0, 0.28, 1.69, 1.69, coat).Shape = Enum.PartType.Cylinder
			part("Arm-1", "Boss", -1.63, 2.91, 0, 0.11, 0.78, 0.78, metal).Shape = Enum.PartType.Cylinder
		else
			part(nil, "Cape", 0, 2.65, 0.82, 1.97, 2.64, 0.27, coat).CFrame *= A(-0.23, 0, 0)
			for _, side in sides do
				part("Head", "Wing", side * 1.14, 5.89, 0, 0.36, 1.32, 0.42, trim, side * -0.53)
			end
		end
	elseif role == "Archer" then
		part("Head", "Beret", 0, 5.94, 0, 0.48, 2.26, 2.26, trim, 1.38).Shape = Enum.PartType.Cylinder
		part("Head", "Feather", 0.85, 6.13, -0.24, 0.33, 1.18, 0.28, ivory, -0.51)
		part(nil, "Quiver", 0.09, 3.26, 0.88, 0.82, 2.59, 0.58, "784c39", -0.44)
		for i = 0, 2 do
			part(nil, "Fletching", 0.64 + i * 0.21, 4.79, 0.9, 0.16, 1.04, 0.17, trim, -0.44)
		end
	elseif role == "Duelist" then
		part("Head", "Hair knot", 0, 5.9, 0.77, 1.08, 1.08, 1.08, hair).Shape = Enum.PartType.Ball
		part("Head", "Hairpin", 0, 5.9, 0.77, 2.28, 0.14, 0.15, brass, 0.23)
		part(nil, "Scabbard", 0, 3.36, 0.78, 0.27, 3.65, 0.28, ink, -0.61)
		part(nil, "Guard", 0.75, 4.42, 0.78, 0.91, 0.18, 0.39, brass, -0.61)
	elseif role == "Oracle" or role == "Empress" then
		local royal = role == "Empress"
		local color = royal and brass or trim
		part("Head", "Circlet", 0, 5.65, -0.92, 2.12, 0.18, 0.16, color)
		part("Head", "Jewel", 0, 5.59, -1.05, 0.27, 0.27, 0.09, ivory, 0.785)
		for i = -1, 1 do
			local h = (royal and 0.93 or 0.43) - math.abs(i) * 0.19
			part("Head", "Diadem", i * 0.83, 5.7 + h / 2, -0.88, 0.22, h, 0.24, color, -i * 0.24)
		end
		if not royal then
			part("Head", "Veil", 0, 4.59, -0.84, 1.64, 0.43, 0.12, coat)
		end
		part(nil, "Pendant", 0, 3.56, -0.53, 0.49, 0.49, 0.18, color, 0.785)
	elseif role == "Merchant" then
		part("Head", "Wrap", 0, 5.81, 0, 0.72, 2.36, 2.36, ivory, 1.53).Shape = Enum.PartType.Cylinder
		part("Head", "Turban", 0, 5.98, 0, 0.52, 2.14, 2.14, trim, 1.73).Shape = Enum.PartType.Cylinder
		part("Head", "Jewel", 0, 5.78, -1.19, 0.38, 0.38, 0.18, brass, 0.785)
		part(nil, "Satchel", -0.7, 2.36, -0.5, 0.87, 0.79, 0.51, "78442e")
		part(nil, "Strap", 0, 3.19, -0.63, 0.2, 1.86, 0.14, "78442e", -0.73)
	elseif role == "Dancer" then
		for _, side in sides do
			part("Head", "Ribbon", side * 0.89, 5.64, 0.62, 0.78, 0.95, 0.45, trim, -side * 0.51)
			part(nil, "Sash", side * 0.26, 3.34, -0.53, 0.28, 1.12, 0.14, trim, -side * 0.52)
			part("Arm" .. side, "Bangle", side * 1.16, 2.5, -0.04, 0.59, 0.15, 0.71, brass)
		end
		part("Head", "Bun", 0, 5.88, 0.56, 1.21, 1.21, 1.21, hair).Shape = Enum.PartType.Ball
	end
end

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
	if id > 8 then
		-- Optional replacements use the same flat, part-only rig and Joint names.
		local templates = script.Parent:FindFirstChild("HeroModels")
		local template = templates and templates:FindFirstChild(name)
		if template and template:IsA("Model") and template.PrimaryPart then
			local copy = template:Clone()
			copy:PivotTo(CFrame.identity)
			for _, p in copy:GetChildren() do
				if p:IsA("BasePart") then
					p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
				end
			end
			return copy
		end
		heroine(m, block, typeName, coat, lens, scarf)
		return m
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
