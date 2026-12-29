-- Reusable fence bays, with a ten-stud entrance facing the plaza.
local gardens = workspace.Starfall.Gardens
local V, C = Vector3.new, CFrame.new
local rgb = Color3.fromHex
local function build(i)
	local lot = gardens["Lot" .. i]
	local fenceName = "Fence" .. i
	if gardens:FindFirstChild(fenceName) then
		gardens[fenceName]:Destroy()
	end
	local fence = Instance.new("Model")
	fence.Name = fenceName
	local function piece(name, x, y, z, w, h, d, color, solid)
		local p = Instance.new("Part")
		p.Name = name
		p.Anchored = true
		p.CanTouch = false
		p.CanCollide = solid or false
		p.CanQuery = p.CanCollide
		p.Size = V(w, h, d)
		p.CFrame = C(lot.Position + V(x, y + 0.5, z))
		p.Color = rgb(color)
		p.Material = Enum.Material.Plastic
		if name == "Rail" or name == "Post" or name == "Cap" then
			p.TopSurface = Enum.SurfaceType.Studs
			p.FrontSurface = Enum.SurfaceType.Studs
			p.BackSurface = Enum.SurfaceType.Studs
			p.LeftSurface = Enum.SurfaceType.Studs
			p.RightSurface = Enum.SurfaceType.Studs
		end
		p.Parent = fence
		return p
	end
	local function post(x, z, gate)
		local h = gate and 5 or 4
		piece("Post", x, h / 2, z, 1.25, h, 1.25, gate and "934828" or "d38a48", true)
		if gate then
			piece("Shoe", x, 0.28, z, 1.45, 0.56, 1.45, "774129")
			piece("Cap", x, h + 0.15, z, 1.56, 0.32, 1.56, "ffbf58")
		end
	end
	local function bay(x, z, length, side)
		for _, y in { 1, 3 } do
			local w, d = length - 1.25, 0.74
			piece(
				"Rail",
				x,
				y,
				z,
				side and d or w,
				1,
				side and w or d,
				y > 2 and "ffc476" or "f3ad5a",
				true
			)
		end
	end
	for x = -24, 24, 8 do
		post(x, 20)
		if x < 24 then
			bay(x + 4, 20, 8, false)
		end
	end
	for _, s in { -1, 1 } do
		for z = -20, 12, 8 do
			post(s * 24, z)
			bay(s * 24, z + 4, 8, true)
		end
		post(s * 15, -20, true)
		post(s * 6, -20, true)
		bay(s * 19.5, -20, 9, false)
		local train = s == 1
		local x = s * 10.5
		piece("Frame", x, 2.36, -20, 8, 4.18, 0.76, "683122", true)
		local panel = piece(train and "Practice" or "Capacity", x, 2.36, -20.44, 7.54, 3.72, 0.17, "ffcb50")
		local face = Instance.new("SurfaceGui")
		face.Name = "Face"
		face.CanvasSize = Vector2.new(600, 296)
		face.LightInfluence = 0.1
		face.Parent = panel
		local function label(name, str, y, h, fontSize)
			local l = Instance.new("TextLabel")
			l.Name = name
			l.Text = str
			l.TextSize = fontSize
			l.Font = Enum.Font.FredokaOne
			l.TextColor3 = rgb("fff9e9")
			l.BackgroundTransparency = 1
			l.Position = UDim2.fromOffset(48, y)
			l.Size = UDim2.fromOffset(504, h)
			local outline = Instance.new("UIStroke")
			outline.Parent = l
			outline.Thickness = 5
			outline.Color = rgb("38213a")
			l.Parent = face
			return l
		end
		label("Header", train and "TRAINING" or "CAPACITY", 6, 68, 51)
		label("Value", train and "STRAW" or "6  >  7", 72, 96, 76).TextColor3 = rgb("fff593")
		local action = label("Action", train and "+20 PTS" or "3 GEMS", 183, 91, 53)
		action.BackgroundColor3 = rgb("42d657")
		action.BackgroundTransparency = 0
		Instance.new("UICorner", action).CornerRadius = UDim.new(0.42, 0)
		local border = Instance.new("UIStroke")
		border.Parent = action
		border.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		border.Thickness = 6
		border.Color = rgb("593221")
		local prompt = Instance.new("ProximityPrompt")
		prompt:SetAttribute("Plot", i)
		prompt.ActionText = train and "Train" or "Upgrade"
		prompt.RequiresLineOfSight = false
		prompt.MaxActivationDistance = 8
		prompt.UIOffset = Vector2.new(0, -96)
		prompt.Parent = panel
	end
	fence.Parent = gardens
end
for i = 1, 4 do
	build(i)
end
return #gardens:GetDescendants()
