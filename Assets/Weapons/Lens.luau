-- One articulated grip carries the whole blaster. Shop previews stay anchored.
return function(parent, base, level, joint)
	local model = Instance.new("Model")
	model.Name = "Starcaster"
	local accent = ({ "16fadd", "ff67bc", "ffd632" })[level]
	local handle
	local function add(x, y, w, h, d, color, tilt, sliding)
		local p = Instance.new("Part")
		p.Name = "Casing"
		p.Color = Color3.fromHex(color)
		p.Material = color == accent and Enum.Material.Neon or Enum.Material.SmoothPlastic
		p.Size = Vector3.new(w, h, d)
		p.CFrame = base * CFrame.new(x, y, 0) * CFrame.Angles(0, 0, tilt or 0)
		p.Massless = true
		p.CanCollide = false
		p.CanTouch = false
		p.CanQuery = false
		p.Anchored = joint == nil
		p.Parent = model
		if joint then
			local weld
			if not handle then
				handle = p
				weld = Instance.new("Weld")
				weld.Name = "Grip"
				weld.C0 = joint.CFrame:ToObjectSpace(base)
				weld.Part0 = joint
			elseif sliding then
				weld = Instance.new("Weld")
				weld.Name = "Slide"
				weld.C0 = base:ToObjectSpace(p.CFrame)
				weld.Part0 = handle
			else
				weld = Instance.new("WeldConstraint")
				weld.Part0 = handle
			end
			weld.Part1 = p
			weld.Parent = if p == handle then model else p
		end
		return p
	end
	local dark = "182244"
	add(0, 0, 3, 0.55, 0.52, dark)
	add(0.1, 0.07, 1.84, 0.55, 0.58, "f5f9ff")
	add(-1.65, 0, 0.76, 0.72, 0.55, dark)
	add(-1.87, 0, 0.18, 0.73, 0.57, accent)
	add(1.8, 0.04, 1.7, 0.25, 0.26, dark)
	add(2.57, 0.04, 0.5, 0.49, 0.5, accent).Name = "Muzzle"
	add(-0.68, -0.53, 0.4, 0.93, 0.4, dark, -0.24)
	add(0.22, -0.28, 1.05, 0.35, 0.49, dark)
	add(0.31, -0.35, 0.49, 0.24, 0.54, "ffb02c", 0, true).Name = "Bolt"
	add(1.37, 0.04, 0.15, 0.42, 0.41, "ffb02c")
	add(0, 0.48, 0.32, 0.35, 0.4, dark)
	add(0, 0.7, 1.27, 0.37, 0.36, dark)
	add(0.59, 0.7, 0.22, 0.51, 0.5, accent)
	for i = 1, level do
		add(i * 0.27 - 0.35, 0, 0.15, 0.4, 0.61, accent, 0.25)
	end
	model.Parent = parent
	return model
end
