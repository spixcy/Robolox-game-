local HUD = {}
local ink, cloud, aqua, gold, pink = "0d1018", "ffffff", "27eed1", "ffcd44", "ff5f8d"
local panelBg, rowBg = "1d1e2b", "2c3043"
local rgb = Color3.fromHex
local U = UDim2.new
local Tween = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local drawSprite = require(script.Parent:WaitForChild("Sprites"))
local buildLens = require(script.Parent:WaitForChild("Lens"))

local function new(kind, parent, props)
	local obj = Instance.new(kind)
	for key, value in props do
		obj[key] = value
	end
	obj.Parent = parent
	return obj
end

local function frame(p, name, pos, size, color, alpha): Frame
	return new("Frame", p, {
		Name = name,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = pos,
		Size = size,
		BorderSizePixel = 0,
		BackgroundColor3 = rgb(color or ink),
		BackgroundTransparency = alpha or 0,
	}) :: Frame
end

local function rounded(o, r, color, t)
	new("UICorner", o, { CornerRadius = UDim.new(0, r) })
	if color then
		new("UIStroke", o, { Color = rgb(color), Thickness = t or 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
	end
	return o
end

local function outlined(o, color, thickness)
	o.Font = Enum.Font.FredokaOne
	new("UIStroke", o, {
		Color = rgb(color or "0a0c12"),
		Thickness = thickness or math.max(2, o.TextSize * 0.13),
		LineJoinMode = Enum.LineJoinMode.Round,
	})
	return o
end

local function text(p, name, str, x, y, w, h, size, color, useFredoka)
	local lbl = new("TextLabel", p, {
		Name = name,
		Text = str,
		TextColor3 = rgb(color or cloud),
		BackgroundTransparency = 1,
		Font = useFredoka and Enum.Font.FredokaOne or Enum.Font.GothamBold,
		TextSize = size,
		Size = U(0, w, 0, h),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = U(0.5, x, 0.5, y),
	})
	if useFredoka then
		outlined(lbl, "0b0d14", math.max(1.8, size * 0.12))
	end
	return lbl :: TextLabel
end

local function box(p, name, x, y, w, h, color, border, thickness)
	return rounded(
		frame(p, name, U(0.5, x, 0.5, y), U(0, w, 0, h), color or panelBg),
		16,
		border or ink,
		thickness or 3
	)
end

local function addStudGrid(parent, cols, rows, alpha)
	local grid = new("Frame", parent, {
		Name = "Studs",
		Size = U(1, -8, 1, -8),
		Position = U(0.5, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = parent.ZIndex,
	})
	new("UIGridLayout", grid, {
		CellSize = U(1 / cols, -4, 1 / rows, -4),
		CellPadding = U(0, 4, 0, 4),
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
	})
	for i = 1, cols * rows do
		local dot = new("Frame", grid, {
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = alpha or 0.94,
			BorderSizePixel = 0,
			LayoutOrder = i,
			ZIndex = parent.ZIndex,
		})
		new("UICorner", dot, { CornerRadius = UDim.new(0, 3) })
	end
	return grid
end

local function pop(target, distance)
	if GuiService.ReducedMotionEnabled then
		return
	end
	local scale = target:FindFirstChildOfClass("UIScale") or new("UIScale", target, {})
	scale.Scale = distance
	Tween:Create(scale, TweenInfo.new(0.32, Enum.EasingStyle.Back), { Scale = 1 }):Play()
end

local function popOnShow(target, source)
	local trigger = source or target
	trigger:GetPropertyChangedSignal("Visible"):Connect(function()
		if trigger.Visible then
			pop(target, 0.77)
		end
	end)
end

-- TweenService supersedes the previous tween on each property. Fast rollover,
-- touch release and repeated clicks all settle on the same resting pose.
local function bounce(b, tilt)
	local scale = new("UIScale", b, {})
	local hovering, selected, pressed = false, false, false
	local function animate()
		local focus = (hovering or selected) and b.Active
		local reduced = GuiService.ReducedMotionEnabled
		local size = if pressed then 0.91 elseif focus then (tilt and 1.09 or 1.04) else 1
		local angle = if pressed then -(tilt or 0) elseif focus then tilt or 0 else 0
		local info = if pressed or reduced then TweenInfo.new(0.07) else TweenInfo.new(0.29, Enum.EasingStyle.Back)
		Tween:Create(scale, info, { Scale = reduced and 1 or size }):Play()
		if tilt then
			Tween:Create(b, info, { Rotation = reduced and 0 or angle }):Play()
		end
	end
	b.MouseEnter:Connect(function()
		hovering = true
		animate()
	end)
	b.MouseLeave:Connect(function()
		hovering, pressed = false, false
		animate()
	end)
	b.SelectionGained:Connect(function()
		selected = true
		animate()
	end)
	b.SelectionLost:Connect(function()
		selected, pressed = false, false
		animate()
	end)
	b.InputBegan:Connect(function(input)
		if
			b.Active
			and (
				input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch
				or input.KeyCode == Enum.KeyCode.ButtonA
			)
		then
			pressed = true
			animate()
		end
	end)
	b.InputEnded:Connect(function(input)
		if
			pressed
			and (
				input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch
				or input.KeyCode == Enum.KeyCode.ButtonA
			)
		then
			pressed = false
			animate()
		end
	end)
	b.Activated:Connect(function()
		pressed, hovering = false, false
		if not GuiService.ReducedMotionEnabled then
			scale.Scale = 0.9
		end
		animate()
	end)
	return b
end

local function sprite(parent, key, name, pos, w, h, decor)
	local b = drawSprite(parent, key, name, pos, w, h, decor)
	if not decor then
		b.AutoButtonColor = false
		bounce(b, if key == "Shop" then -7 elseif key == "Cog" then 24 else 6)
	end
	return b
end

local function button(p, name, str, x, y, w, h, color, topColor, botColor, textColor)
	local b = new("TextButton", p, {
		Name = name,
		Text = str,
		Font = Enum.Font.FredokaOne,
		TextSize = math.clamp(math.floor(h * 0.44), 13, 21),
		TextColor3 = rgb(textColor or cloud),
		Size = U(0, w, 0, h),
		Position = U(0.5, x, 0.5, y),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = rgb(color),
		AutoButtonColor = false,
		BorderSizePixel = 0,
	})
	rounded(b, math.min(14, math.floor(h * 0.34)), ink, 3)
	if not textColor or textColor == cloud then
		outlined(b, "0a0c12", math.max(1.8, b.TextSize * 0.12))
	end
	new("UIGradient", b, {
		Rotation = 90,
		Color = ColorSequence.new(
			rgb(topColor or cloud):Lerp(rgb(cloud), 0.83),
			rgb(botColor or "dcdcdc"):Lerp(rgb(cloud), 0.61)
		),
	})
	-- Subtle glossy top highlight strip
	local gloss = new("Frame", b, {
		Name = "Gloss",
		Size = U(1, -10, 0.18, 0),
		Position = U(0.5, 0, 0.17, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.78,
		BorderSizePixel = 0,
		Active = false,
	})
	new("UICorner", gloss, { CornerRadius = UDim.new(0, 8) })
	return bounce(b)
end

local function preview(parent, hero, x, y, w, h)
	local v = new("ViewportFrame", parent, {
		Name = "Portrait",
		BackgroundTransparency = 1,
		Position = U(0.5, x, 0.5, y),
		Size = U(0, w, 0, h),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Ambient = rgb("faf4ff"),
		LightColor = rgb("ffeecc"),
		LightDirection = Vector3.new(1, -2, 1),
	})
	local cam =
		new("Camera", v, { CFrame = CFrame.lookAt(Vector3.new(2, 2, -12), Vector3.new(0, 0.85, 0)), FieldOfView = 34 })
	v.CurrentCamera = cam
	if hero then
		hero.Parent = v
	end
	return v
end

-- Interactive horizontal slider matching the Settings reference sheet
local function makeSlider(row, labelText, initial, barHex, onChanged)
	local lbl = text(row, "Label", labelText, 0, 0, 210, 34, 18, cloud, true)
	lbl.AnchorPoint = Vector2.new(0, 0.5)
	lbl.Position = U(0, 18, 0.5, 0)
	lbl.TextXAlignment = Enum.TextXAlignment.Left

	local pct = text(row, "Percent", math.round(initial * 100) .. "%", 0, 0, 62, 30, 16, cloud, true)
	pct.AnchorPoint = Vector2.new(1, 0.5)
	pct.Position = U(1, -242, 0.5, 0)
	pct.TextXAlignment = Enum.TextXAlignment.Right

	local track = rounded(frame(row, "Track", U(1, -124, 0.5, 0), U(0, 212, 0, 26), "11141c"), 13, ink, 2.5)
	track.Active = true

	local fill = rounded(frame(track, "Fill", U(0, 2, 0.5, 0), U(initial, -4, 1, -4), barHex or "66ec36"), 11)
	fill.AnchorPoint = Vector2.new(0, 0.5)
	new("UIGradient", fill, {
		Rotation = 90,
		Color = ColorSequence.new(rgb("ffffff"), rgb("d7f5c8")),
	})

	local thumb = rounded(frame(track, "Thumb", U(initial, 0, 0.5, 0), U(0, 20, 0, 34), cloud), 9, ink, 3)
	thumb.ZIndex = 4

	local hit = new("TextButton", track, {
		Name = "Drag",
		BackgroundTransparency = 1,
		Text = "",
		Size = U(1, 20, 1, 14),
		Position = U(0.5, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		ZIndex = 5,
	})

	local value = initial
	local dragging = false
	local function set(v, fire, fromInput)
		if dragging and not fromInput then
			return
		end
		value = math.clamp(v, 0, 1)
		pct.Text = math.round(value * 100) .. "%"
		fill.Size = U(math.max(0.04, value), -4, 1, -4)
		thumb.Position = U(value, 0, 0.5, 0)
		if fire and onChanged then
			onChanged(value)
		end
	end
	local function updateFromInput(input, fire)
		local absPos = track.AbsolutePosition.X
		local absSize = math.max(1, track.AbsoluteSize.X)
		set((input.Position.X - absPos) / absSize, fire, true)
	end
	hit.InputBegan:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			dragging = true
			updateFromInput(input, false)
		end
	end)
	UIS.InputChanged:Connect(function(input)
		if
			dragging
			and (
				input.UserInputType == Enum.UserInputType.MouseMovement
				or input.UserInputType == Enum.UserInputType.Touch
			)
		then
			updateFromInput(input, false)
		end
	end)
	UIS.InputEnded:Connect(function(input)
		if
			dragging
			and (
				input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch
			)
		then
			dragging = false
			updateFromInput(input, true)
		end
	end)
	return {
		set = set,
		get = function()
			return value
		end,
	}
end

-- Glossy ON/OFF toggle using embedded HudSprites with crisp fallback
local function makeToggle(row, labelText, initial, onToggle)
	local lbl = text(row, "Label", labelText, 0, 0, 320, 34, 18, cloud, true)
	lbl.AnchorPoint = Vector2.new(0, 0.5)
	lbl.Position = U(0, 18, 0.5, 0)
	lbl.TextXAlignment = Enum.TextXAlignment.Left

	local holder = frame(row, "Toggle", U(1, -64, 0.5, 0), U(0, 96, 0, 40), nil, 1)
	local onBtn = sprite(holder, "On", "On", U(0.5, 0, 0.5, 0), 92, 42)
	local offBtn = sprite(holder, "Off", "Off", U(0.5, 0, 0.5, 0), 92, 42)
	local state = initial == true
	local function set(v)
		state = v == true
		onBtn.Visible = state
		offBtn.Visible = not state
	end
	set(state)
	local function flip()
		set(not state)
		if onToggle then
			onToggle(state)
		end
	end
	onBtn.Activated:Connect(flip)
	offBtn.Activated:Connect(flip)
	return {
		set = set,
		get = function()
			return state
		end,
	}
end

function HUD.build(gui, Rules, spirit)
	local ui = { cards = {}, settingsControls = {} }
	local screen = frame(gui, "Screen", U(0.5, 0, 0.5, 0), U(1, 0, 1, 0), nil, 1)
	local scaler = new("UIScale", screen, {})
	local function resize()
		local size = gui.AbsoluteSize
		local scale = math.clamp(math.min(size.X / 780, size.Y / 600), 0.3, 1.55)
		scaler.Scale = scale
		screen.Size = U(1 / scale, 0, 1 / scale, 0)
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
	resize()

	local home = frame(screen, "Home", U(0.5, 0, 0.5, 0), U(1, 0, 1, 0), nil, 1)
	ui.home = home

	local function label(parent, name, value, x, y, w, h, size, color)
		local o = text(parent, name, value, x, y, w, h, size, color, true)
		return o
	end

	local wallet = frame(home, "Wallet", U(0, 114, 1, -86), U(0, 212, 0, 142), nil, 1)
	local function stat(key, name, y, color)
		local icon = sprite(wallet, key, key, U(0, 24, 0.5, y), 40, 40, true)
		local value = label(wallet, name, "0", 0, y, 148, 36, 30, color)
		value.AnchorPoint = Vector2.new(0, 0.5)
		value.Position = U(0, 51, 0.5, y)
		value.TextXAlignment = Enum.TextXAlignment.Left
		value:GetPropertyChangedSignal("Text"):Connect(function()
			if home.Visible then
				pop(icon, 1.23)
			end
		end)
		return value
	end
	ui.gems = stat("Gem", "Gems", -42, "78dfff")
	ui.range = stat("Range", "Range", -2, "ff5942")
	ui.cash = stat("Cash", "Coins", 38, "b7ff40")
	ui.Settings = sprite(wallet, "Cog", "Settings", U(0, 176, 0.5, -2), 44, 44)
	ui.rate = label(wallet, "Rate", "+0/s", 0, 72, 210, 24, 17, "8bff5e")
	ui.rate.TextXAlignment = Enum.TextXAlignment.Left

	ui.gear = label(home, "EquippedGear", "Scout • Rank 1", 0, 0, 200, 22, 16, gold)
	ui.gear.Position = U(0.5, 0, 1, -96)
	local slotFrame = rounded(frame(home, "WeaponSlot", U(0.5, 0, 1, -48), U(0, 74, 0, 74), ink, 0.38), 14, ink, 3)
	ui.weapon = sprite(slotFrame, "Weapon", "Weapon", U(0.5, 0, 0.5, 0), 74, 74)

	local goal = frame(home, "Goal", U(0.5, 0, 0, 49), U(0, 520, 0, 78), nil, 1)
	local title = label(goal, "Title", "CATCH A HEROINE!", 0, -15, 510, 46, 40, cloud)
	local step = label(goal, "Step", "Cross the firing line", 0, 20, 510, 30, 22, gold)
	title:GetPropertyChangedSignal("Text"):Connect(function()
		pop(goal, 0.84)
	end)
	ui.prompt = frame(home, "Boundary", U(0.5, 0, 0, 49), U(0, 520, 0, 78), nil, 1)
	label(ui.prompt, "Title", "READY, AIM...", 0, -15, 510, 46, 40, cloud)
	label(ui.prompt, "Step", "Cross the line to scope", 0, 20, 510, 30, 22, gold)
	ui.prompt.Visible = false
	ui.prompt:GetPropertyChangedSignal("Visible"):Connect(function()
		goal.Visible = not ui.prompt.Visible
	end)
	popOnShow(ui.prompt)

	ui.Gear = sprite(home, "Shop", "Gear", U(0, 62, 0.5, -59), 100, 108)
	ui.Index = sprite(home, "Index", "Index", U(0, 62, 0.5, 60), 102, 106)
	local gloss = rounded(frame(ui.Gear, "Shine", U(0.5, 0, 0.54, 0), U(0.91, 0, 0.83, 0), cloud), 16)
	local shine = new("UIGradient", gloss, {
		Rotation = 24,
		Offset = Vector2.new(-1, 0),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.42, 1),
			NumberSequenceKeypoint.new(0.5, 0.36),
			NumberSequenceKeypoint.new(0.58, 1),
			NumberSequenceKeypoint.new(1, 1),
		}),
	})
	local sweep = Tween:Create(
		shine,
		TweenInfo.new(0.8, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1, false, 2.5),
		{ Offset = Vector2.new(1, 0) }
	)
	local badge = rounded(frame(ui.Gear, "Ready", U(1, -8, 0, 11), U(0, 34, 0, 34), "ff4a52"), 17, ink, 2) :: Frame
	label(badge, "Mark", "!", 0, 0, 30, 32, 27, cloud)
	badge.Visible = false

	-- Highlight an affordable upgrade while the home screen is visible.
	local wobble = Tween:Create(
		badge,
		TweenInfo.new(0.37, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
		{ Rotation = 13 }
	)
	local function alert()
		sweep:Cancel()
		gloss.Visible = home.Visible and not GuiService.ReducedMotionEnabled
		if gloss.Visible then
			shine.Offset = Vector2.new(-1, 0)
			sweep:Play()
		end
		wobble:Cancel()
		badge.Rotation = 0
		if home.Visible and badge.Visible and not GuiService.ReducedMotionEnabled then
			badge.Rotation = -13
			wobble:Play()
		end
	end
	badge:GetPropertyChangedSignal("Visible"):Connect(alert)
	home:GetPropertyChangedSignal("Visible"):Connect(alert)
	local motionChanged = GuiService:GetPropertyChangedSignal("ReducedMotionEnabled"):Connect(alert)
	gui.Destroying:Connect(function()
		motionChanged:Disconnect()
		wobble:Cancel()
		sweep:Cancel()
	end)
	alert()

	local function shortcut(name, caption, y)
		local b = new("TextButton", home, {
			Name = name,
			Text = "",
			Size = U(0, 92, 0, 92),
			Position = U(1, -62, 0.5, y),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = rgb(ink),
			BackgroundTransparency = 0.47,
			AutoButtonColor = false,
		})
		rounded(b, 19, ink, 3)
		rounded(frame(b, "Rim", U(0.5, 0, 0.5, 0), U(1, -6, 1, -6), nil, 1), 16, "9fa3b0", 2)
		local captionLabel = label(b, "Label", caption, 0, 31, 104, 30, 21, cloud)
		captionLabel.ZIndex = 3
		return bounce(b, 6)
	end
	ui.Roster = shortcut("Roster", "Roster", -61)
	preview(ui.Roster, spirit(Rules.biomes[1].roster[1]), 0, -17, 92, 89)
	ui.capacity = label(ui.Roster, "Capacity", "0 / 6 on display", 0, 59, 154, 23, 16, "a6ff64")
	ui.Upgrades = shortcut("Upgrades", "Upgrades", 65)
	sprite(ui.Upgrades, "Gem", "Crystal", U(0.5, 0, 0.5, -17), 74, 74, true)
	ui.Train = button(home, "Train", "Train", 0, 0, 104, 40, pink, "ff8cad", "e03667")
	ui.rankBadgeText = label(home, "RankLabel", "RANK 1 • 0 PTS", 0, 0, 202, 32, 18, cloud)
	ui.rankBadgeText.TextXAlignment = Enum.TextXAlignment.Right
	-- Touch controls can appear after the HUD loads, including when switching simulator profiles.
	local function reserveThumbSpace()
		local touch = UIS.TouchEnabled
		wallet.Position = U(0, touch and 263 or 114, 1, -86)
		ui.rankBadgeText.Position = U(1, touch and -258 or -111, 1, -23)
		ui.Train.Position = U(1, -64, 0.5, touch and -151 or 151)
	end
	reserveThumbSpace()
	local inputChanged = UIS:GetPropertyChangedSignal("TouchEnabled"):Connect(reserveThumbSpace)
	gui.Destroying:Connect(function()
		inputChanged:Disconnect()
	end)

	-- Legacy quick-access stubs kept hidden so older code references never error
	ui.mute = button(home, "Mute", "SFX ON", 0, 0, 100, 32, cloud)
	ui.sensitivity = button(home, "Sensitivity", "Speed", 0, 0, 125, 32, aqua)
	ui.mute.Visible = false
	ui.sensitivity.Visible = false

	-- === PLACEMENT OVERLAY ===
	ui.placement = frame(screen, "Placement", U(0.5, 0, 0.5, 0), U(1, 0, 1, 0), nil, 1)
	ui.placement.Visible = false
	local tools = box(ui.placement, "Tools", 0, 0, 412, 64, panelBg, ink, 3)
	tools.Position = U(0.5, 0, 1, -44)
	ui.cancel = button(tools, "Cancel", "Back", -132, 0, 110, 42, "dfe5f0", "ffffff", "b4bece", ink)
	ui.rotate = button(tools, "Rotate", "Rotate", 0, 0, 118, 42, gold, "ffe875", "f09f18")
	ui.confirm = button(tools, "Confirm", "Place", 132, 0, 110, 42, aqua, "6cfcf0", "17b7c4")
	local hint = box(ui.placement, "Instructions", 0, 0, 390, 44, panelBg, ink, 3)
	hint.Position = U(0.5, 0, 0, 34)
	ui.hint = text(hint, "Hint", "", 0, 0, 376, 38, 17, cloud, true)
	ui.remove = button(ui.placement, "Remove", "Remove", 0, 0, 126, 42, pink, "ff8cad", "e03667")
	ui.remove.Position = U(1, -84, 0, 34)

	-- === TRAINING HUD ===
	local practice = frame(screen, "Training", U(0.5, 0, 0.5, 0), U(1, 0, 1, 0), nil, 1)
	ui.practice = practice
	practice.Visible = false
	local trainingPanel = box(practice, "Score", 0, 0, 342, 74, panelBg, ink, 3)
	trainingPanel.Position = U(0.5, 0, 0, 48)
	ui.practiceRange = text(trainingPanel, "Range", "", 0, -14, 324, 32, 21, gold, true)
	ui.practiceHits = text(trainingPanel, "Hits", "", 0, 16, 324, 24, 15, aqua, true)
	ui.practiceLeave = button(practice, "Leave", "Leave", 0, 0, 132, 44, pink, "ff8cad", "e03667")
	ui.practiceLeave.Position = U(0, 88, 0, 48)
	local instruction = box(practice, "Instruction", 0, 0, 336, 42, panelBg, ink, 3)
	instruction.Position = U(0.5, 0, 1, -34)
	text(instruction, "Guide", "Auto fire   •   Walk out to stop", 0, 0, 318, 30, 16, cloud, true)
	local load = box(practice, "RankProgress", 0, 0, 174, 48, panelBg, ink, 3)
	load.Position = U(1, -108, 0, 48)
	ui.practiceStatus = text(load, "Status", "", 0, -6, 164, 26, 15, cloud, true)
	local chargeBg = rounded(frame(load, "ChargeBg", U(0.5, 0, 1, -10), U(0, 154, 0, 8), "10141c"), 4)
	ui.practiceCharge = rounded(frame(chargeBg, "Charge", U(0, 0, 0.5, 0), U(0, 0, 1, 0), "66ec36"), 4)
	ui.practiceCharge.AnchorPoint = Vector2.new(0, 0.5)

	-- === SCOPE UI (matching newui/Gemini_Generated_Image_76db0be6ff10903a.png) ===
	local scope = frame(screen, "Scope", U(0.5, 0, 0.5, 0), U(1, 0, 1, 0), nil, 1)
	ui.scope = scope
	scope.Visible = false
	local mask = new("ScreenGui", gui.Parent, {
		Name = "LensMask",
		ResetOnSpawn = false,
		ScreenInsets = Enum.ScreenInsets.None,
		DisplayOrder = 1,
		Enabled = false,
	})
	ui.mask = mask
	local glass = frame(mask, "Glass", U(0.5, 0, 0.5, 0), U(1, 0, 1, 0), nil, 1)
	new("UIAspectRatioConstraint", glass, { AspectRatio = 1 })
	for _, s in { -1, 1 } do
		frame(glass, "Shade", U(0.5 + s * 2, 0, 0.5, 0), U(3, 0, 1, 0), ink, 0)
		frame(glass, "Shade", U(0.5, 0, 0.5 + s * 2, 0), U(4, 0, 3, 0), ink, 0)
		for i = 0, 159 do
			local y = (i + 0.5) / 160
			local r = math.sqrt(y * (1 - y))
			frame(glass, "Edge", U(0.5 + s * (0.25 + r / 2), 0, y, 0), U(0.5 - r, 1, 1 / 160, 1), ink, 0)
		end
	end
	rounded(frame(glass, "Rim", U(0.5, 0, 0.5, 0), U(0.994, 0, 0.994, 0), nil, 1), 5000, "7a1c26", 6)
	rounded(frame(glass, "RimInner", U(0.5, 0, 0.5, 0), U(0.976, 0, 0.976, 0), nil, 1), 5000, "a0a6b5", 3)
	for _, s in { -1, 1 } do
		-- Outer thick crosshair bars tapering to fine inner crosshairs
		frame(glass, "HairOuter", U(0.5 + s * 0.36, 0, 0.5, 0), U(0.24, 0, 0, 3), ink)
		frame(glass, "HairOuter", U(0.5, 0, 0.5 + s * 0.36, 0), U(0, 3, 0.24, 0), ink)
		frame(glass, "Hair", U(0.5 + s * 0.14, 0, 0.5, 0), U(0.22, 0, 0, 1.5), ink)
		frame(glass, "Hair", U(0.5, 0, 0.5 + s * 0.14, 0), U(0, 1.5, 0.22, 0), ink)
		for i = 1, 5 do
			frame(glass, "Tick", U(0.5 + s * (0.08 + 0.045 * i), 0, 0.5, 0), U(0, 2, 0, i % 2 == 0 and 12 or 7), ink)
		end
	end
	rounded(frame(glass, "Reticle", U(0.5, 0, 0.5, 0), U(0, 24, 0, 24), nil, 1), 50, ink, 2)
	rounded(frame(glass, "Dot", U(0.5, 0, 0.5, 0), U(0, 6, 0, 6), pink), 50, cloud, 1)
	ui.tap = new("TextButton", mask, { Name = "Sight", BackgroundTransparency = 1, Text = "", Size = U(1, 0, 1, 0) })

	-- Top bold header + compact readout
	local shootBanner = text(scope, "ShootTitle", "CATCH A HEROINE!", 0, 0, 420, 38, 30, cloud, true)
	shootBanner.Position = U(0.5, 0, 0, 28)
	ui.readout = box(scope, "Readout", 0, 0, 344, 44, panelBg, ink, 3)
	ui.readout.Position = U(0.5, 0, 0, 70)
	ui.status = text(ui.readout, "Info", "", 0, -9, 336, 20, 15, aqua, true)
	text(ui.readout, "Help", "LMB Fire   •   Wheel Zoom   •   Q Leave", 0, 10, 336, 18, 12, cloud, false)

	-- Left vertical zoom slider (Up arrow / red track + Marker thumb / Down arrow)
	local zoomBar = frame(scope, "ZoomSlider", U(0, 56, 0.5, 0), U(0, 74, 0, 270), nil, 1)
	ui.zoomBar = zoomBar
	ui.zoomUp = sprite(zoomBar, "Up", "ZoomUp", U(0.5, 0, 0, 28), 54, 54)
	local track = rounded(frame(zoomBar, "Track", U(0.5, 0, 0.5, 0), U(0, 16, 0, 148), "e63946"), 8, ink, 3)
	new("UIGradient", track, { Rotation = 90, Color = ColorSequence.new(rgb("ff6b5a"), rgb("c92030")) })
	for stepIndex = 1, Rules.maxZoom - 2 do
		frame(track, "Stop", U(0.5, 0, stepIndex / (Rules.maxZoom - 1), 0), U(0, 10, 0, 3), cloud, 0.2)
	end
	ui.zoomThumb = sprite(track, "Marker", "ZoomThumb", U(0.5, 0, 1, 0), 34, 34, true)
	-- The full width catches a thumb drag without changing the visual slider.
	ui.zoomTarget = new("TextButton", zoomBar, {
		Name = "ZoomTarget",
		BackgroundTransparency = 1,
		Text = "",
		Active = true,
		Selectable = false,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = track.Position,
		Size = U(0, 68, 0, track.Size.Y.Offset),
	})
	ui.zoomDown = sprite(zoomBar, "Down", "ZoomDown", U(0.5, 0, 1, -28), 54, 54)
	ui.zoom = button(scope, "Zoom", "Zoom 1×", 0, 0, 96, 32, aqua, "6cfcf0", "17b7c4")
	ui.zoom.Position = U(0, 56, 0.5, 160)

	ui.quit = sprite(scope, "Leave", "Exit", U(0, 92, 1, -44), 144, 56)
	ui.fire = sprite(scope, "Fire", "Fire", U(1, -108, 0.5, 42), 162, 162)

	ui.feedback = box(scope, "Telemetry", 0, 0, 320, 40, panelBg, ink, 3)
	ui.feedback.Position = U(0.5, 0, 1, -36)
	ui.telemetry = text(ui.feedback, "Readout", "", 0, 0, 312, 34, 16, aqua, true)
	ui.hit = text(glass, "Hit", "×", 0, 0, 56, 56, 46, gold, true)
	ui.hit.Visible = false

	-- === SHARED MODAL SHELL (matching newui/Gemini_Generated_Image_2b21027784bfb742.png) ===
	local shade = frame(screen, "Overlay", U(0.5, 0, 0.5, 0), U(1, 0, 1, 0), "07090f", 1)
	shade.Visible = false
	shade.Active = true
	ui.shade = shade

	local panel = box(shade, "Window", 0, 0, 690, 496, panelBg, ink, 4)
	panel.ClipsDescendants = false
	ui.panel = panel
	popOnShow(panel, shade)
	local blur = new("BlurEffect", workspace.CurrentCamera, { Name = "StarfallMenu", Size = 0 })
	gui.Destroying:Connect(function()
		blur:Destroy()
	end)
	shade:GetPropertyChangedSignal("Visible"):Connect(function()
		Tween:Create(blur, TweenInfo.new(0.17), { Size = shade.Visible and 13 or 0 }):Play()
	end)

	-- Colored header bar inside top of modal
	local header = frame(panel, "HeaderBar", U(0.5, 0, 0, 32), U(1, -8, 0, 56), cloud)
	rounded(header, 13, ink, 2.5)
	ui.headerBar = header
	ui.headerGrad = new("UIGradient", header, {
		Rotation = 90,
		Color = ColorSequence.new(rgb("e466ff"), rgb("9026d8")),
	})
	local stripes = frame(header, "Stripes", U(0.5, 0, 0.5, 0), U(1, -28, 1, -1), nil, 1)
	stripes.ClipsDescendants = true
	for i = 1, 6 do
		local stripe = frame(stripes, "Shine", U(0.48, i * 39, 0.5, 0), U(0, 19, 0, 108), cloud, 0.86)
		stripe.Rotation = 27
	end
	ui.heading = text(header, "Header", "SETTINGS", 0, 0, 520, 44, 32, cloud, true)
	ui.heading.AnchorPoint = Vector2.new(0, 0.5)
	ui.heading.Position = U(0, 22, 0.5, 0)
	ui.heading.TextXAlignment = Enum.TextXAlignment.Left

	-- Chunky orange close button from HudSprites
	ui.close = sprite(header, "Close", "Close", U(1, -34, 0.5, 0), 56, 53)

	-- === SETTINGS BODY (live controls) ===
	local settingsBody = new("ScrollingFrame", panel, {
		Name = "SettingsBody",
		Position = U(0.5, 0, 0.5, 28),
		Size = U(1, -28, 1, -76),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 5,
		ScrollBarImageColor3 = rgb("a855f7"),
		CanvasSize = U(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.None,
	})
	settingsBody.Visible = false
	ui.settingsBody = settingsBody
	new("UIListLayout", settingsBody, {
		Padding = UDim.new(0, 10),
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
	})

	local function settingsRow(order)
		local r = rounded(
			new("Frame", settingsBody, {
				Name = "Row" .. order,
				Size = U(1, -8, 0, 60),
				BackgroundColor3 = rgb(rowBg),
				BorderSizePixel = 0,
				LayoutOrder = order,
			}),
			12,
			"32394a",
			2
		)
		addStudGrid(r, 14, 2, 0.95)
		return r
	end

	local callbacks = {}
	ui.onSettingChanged = function(fn)
		table.insert(callbacks, fn)
	end
	local function emitSetting(key, value)
		for _, fn in callbacks do
			fn(key, value)
		end
	end

	ui.settingsControls.sfxVolume = makeSlider(settingsRow(2), "SFX", 1, "62eb34", function(v)
		emitSetting("sfxVolume", v)
	end)
	ui.settingsControls.sensitivity = makeSlider(settingsRow(3), "Aim Speed", 0.38, "2be5d2", function(v)
		emitSetting("sensitivity", 0.5 + v * 1.3)
	end)
	ui.settingsControls.perfMode = makeToggle(settingsRow(4), "Performance Mode", false, function(v)
		emitSetting("perfMode", v)
	end)
	ui.settingsControls.showOthers = makeToggle(settingsRow(5), "Show other garden displays", true, function(v)
		emitSetting("showOthers", v)
	end)
	ui.settingsControls.showMine = makeToggle(settingsRow(6), "Show my garden display", true, function(v)
		emitSetting("showMine", v)
	end)
	ui.settingsControls.trainingAnim = makeToggle(settingsRow(8), "Training hit effects", true, function(v)
		emitSetting("trainingAnim", v)
	end)

	-- === ROSTER / INVENTORY / INDEX / UPGRADES BODY ===
	ui.roster = frame(panel, "Collection", U(0.5, 0, 0.5, 28), U(1, -24, 1, -72), nil, 1)
	local function collectible(parent, name, x, y, w, h, color)
		local card = box(parent, name, x, y, w, h, cloud, ink, 3)
		new("UIGradient", card, {
			Rotation = 90,
			Color = ColorSequence.new(rgb(color):Lerp(rgb(cloud), 0.38), rgb(color):Lerp(rgb("312669"), 0.23)),
		})
		rounded(frame(card, "Rim", U(0.5, 0, 0.5, 0), U(1, -4, 1, -4), nil, 1), 14, cloud, 1.8)
		return card
	end
	local grid = new("ScrollingFrame", ui.roster, {
		Name = "Characters",
		Position = U(0.5, 0, 0.5, -30),
		Size = U(1, 0, 0, 336),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 5,
		ScrollBarImageColor3 = rgb(aqua),
		ScrollingDirection = Enum.ScrollingDirection.Y,
		CanvasSize = UDim2.fromOffset(0, 0),
	}) :: ScrollingFrame
	new("UIPadding", grid, { PaddingTop = UDim.new(0, 7) })
	new("UIGridLayout", grid, {
		CellSize = UDim2.fromOffset(152, 154),
		CellPadding = UDim2.fromOffset(10, 12),
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		FillDirectionMaxCells = 4,
	})
	-- Only build 3D previews as their rows scroll into view. The collection
	-- shares the same portrait instances across inventory, index and upgrades.
	local function loadPortraits()
		if not shade.Visible or not ui.roster.Visible then
			return
		end
		local top = grid.AbsolutePosition.Y
		local bottom = top + grid.AbsoluteSize.Y
		for id, c in ui.cards do
			if c.card.Visible and not c.loaded then
				local y = c.card.AbsolutePosition.Y
				if y <= bottom and y + c.card.AbsoluteSize.Y >= top then
					spirit(id).Parent = c.port
					c.loaded = true
				end
			end
		end
	end
	grid:GetPropertyChangedSignal("CanvasPosition"):Connect(loadPortraits)
	function ui.updateCollection(visible)
		grid.CanvasSize = UDim2.fromOffset(0, math.ceil(visible / 4) * 166 + 4)
		if shade.Visible and ui.roster.Visible then
			task.defer(loadPortraits)
		end
	end
	local order = {}
	local sequence = 0
	for _, biome in ipairs(Rules.biomes) do
		for _, id in ipairs(biome.roster) do
			sequence += 1
			order[id] = sequence
		end
	end
	for id, h in ipairs(Rules.heroes) do
		local card = collectible(grid, h[1], 0, 0, 152, 154, Rules.colors[id])
		card.LayoutOrder = order[id] or sequence + id
		card.Visible = order[id] ~= nil
		local port = preview(card, nil, 0, -34, 92, 82)
		local name = text(card, "Hero", h[1], 0, 16, 144, 24, 18, cloud, true)
		local slot = button(card, "Equip", "", 0, 48, 134, 34, aqua, "6cfcf0", "17b7c4")
		slot.TextSize = 14
		ui.cards[id] = { name = name, port = port, slot = slot, card = card, active = order[id] ~= nil }
	end
	ui.best = button(ui.roster, "Best", "Auto • equip best", 0, 174, 290, 46, gold, "ffe875", "f09f18")
	ui.summary = text(ui.roster, "Summary", "", 0, 174, 630, 36, 21, cloud, true)

	-- === GEAR SHOP BODY ===
	ui.shop = frame(panel, "Equipment", U(0.5, 0, 0.5, 28), U(1, -24, 1, -72), nil, 1)
	local tiers = {}
	local walletPill = box(header, "Balance", 0, 0, 148, 37, panelBg, ink, 2)
	walletPill.Position = U(1, -148, 0.5, 0)
	sprite(walletPill, "Cash", "Cash", U(0, 22, 0.5, 0), 36, 36, true)
	local balance = label(walletPill, "Balance", "$0", 16, 0, 106, 32, 21, "baff4d")
	ui.shop:GetPropertyChangedSignal("Visible"):Connect(function()
		walletPill.Visible = ui.shop.Visible
	end)
	for i, name in Rules.gear do
		local card = collectible(ui.shop, "Tier" .. i, (i - 2) * 218, -41, 204, 276, ({ aqua, pink, gold })[i])
		local state = box(card, "Status", 0, -129, 148, 33, rowBg, ink, 2)
		local status = label(state, "Text", "", 0, 0, 140, 32, 18, cloud)
		label(card, "Name", name, 0, -89, 180, 37, 31, cloud)
		local lens = buildLens(nil, CFrame.Angles(0, math.rad(-15), math.rad(17)), i)
		local port = preview(card, lens, 0, -19, 190, 103)
		port.CurrentCamera.CFrame = CFrame.lookAt(Vector3.new(0.3, 0.45, 5.45), Vector3.new(0.3, 0, 0))
		label(card, "Area", "All biomes", 0, 41, 192, 25, 20, cloud)
		label(card, "Range", "Train to extend range", 0, 66, 192, 24, 17, gold)
		local perk = rounded(frame(card, "Perk", U(0.5, 0, 0.5, 104), U(0, 178, 0, 42), ink, 0.36), 11)
		sprite(perk, "Cash", "Cash", U(0, 22, 0.5, 0), 33, 33, true)
		label(perk, "Bonus", i .. "× catch coins", 18, 0, 134, 28, 18, cloud)
		tiers[i] = status
	end
	local hintText = label(ui.shop, "Hint", "", 0, 125, 620, 26, 19, cloud)
	ui.buy = button(ui.shop, "Upgrade", "", 0, 174, 354, 50, "97fa40", "bdff75", "5cca18")
	ui.buy.TextSize = 23

	function ui.updateProgress(data)
		blur.Enabled = not data.perfMode
		local level = data.level
		local cost = Rules.cost[level]
		local ready = cost ~= nil and data.cash >= cost
		badge.Visible = ready
		balance.Text = ui.cash.Text
		for i, status in tiers do
			status.Text = if i == level then "Equipped" elseif i < level then "Owned" else "$" .. Rules.cost[i - 1]
			status.Parent.BackgroundColor3 =
				rgb(if i == level then "77e01d" elseif i == level + 1 then "fa9333" else rowBg)
		end
		ui.buy.Active = cost ~= nil
		ui.buy.BackgroundColor3 = rgb(if ready then "97fa40" elseif cost then gold else "969cb5")
		if cost then
			hintText.Text = if ready
				then "Ready to equip " .. Rules.gear[level + 1] .. "!"
				else "Earn $" .. (cost - data.cash) .. " more to unlock " .. Rules.gear[level + 1]
		else
			hintText.Text = "Nova equipped   •   Triple coins on every catch"
		end
		local nextBiome
		local reachable = 0
		for i, biome in ipairs(Rules.biomes) do
			if data.range < biome.depths[1] then
				nextBiome = biome
				break
			end
			reachable = i
		end
		ui.status.Text = string.format(
			"%s   /   %d STUDS   /   %d OF %d BIOMES",
			string.upper(Rules.gear[level]),
			data.range,
			reachable,
			#Rules.biomes
		)
		title.TextSize = if nextBiome and data.shots > 0 then 32 else 40
		if data.shots == 0 then
			title.Text, step.Text = "CATCH A HEROINE!", "Cross the firing line"
		elseif nextBiome then
			local hits = math.ceil((nextBiome.depths[1] - data.range) / Rules.biomes.rangeStep)
			title.Text = "REACH " .. string.upper(nextBiome.name)
			local range = math.min(Rules.biomes.maxRange, data.range + hits * Rules.biomes.rangeStep)
			step.Text = "Train for " .. hits .. (hits == 1 and " hit" or " hits") .. " to reach " .. range .. " studs"
		elseif data.range < Rules.depth[#Rules.depth] then
			title.Text = "BOOST YOUR RANGE!"
			step.Text = "Train to reach the final lane at " .. Rules.depth[#Rules.depth] .. " studs"
		elseif ready then
			title.Text = "UPGRADE YOUR GEAR!"
			step.Text = "Open Shop to equip " .. Rules.gear[level + 1]
		elseif cost then
			title.Text = "UNLOCK " .. string.upper(Rules.gear[level + 1]) .. "!"
			step.Text = "Catch heroines to earn $" .. (cost - data.cash) .. " more"
		else
			goal.Visible = false
			title.Text, step.Text = "", ""
		end
	end

	-- === REWARD BURST ===
	local halo = frame(screen, "Radiance", U(0.5, 0, 0.5, 0), U(0, 10, 0, 10), nil, 1)
	ui.halo = halo
	halo.Visible = false
	for i = 1, 18 do
		local ray = frame(halo, "Ray", U(0.5, 0, 0.5, 0), U(0, 6, 0, 510 + i % 3 * 36), gold, 0.36)
		ray.Rotation = i * 10
	end
	local reward = box(screen, "Reward", 0, 0, 336, 372, panelBg, gold, 4)
	reward.Visible = false
	ui.reward = reward
	popOnShow(reward)
	ui.rank = text(reward, "Label", "◆   HEROINE CAUGHT   ◆", 0, -150, 314, 30, 19, gold, true)
	ui.winner = text(reward, "Result", "", 0, 82, 314, 39, 25, cloud, true)
	ui.prize = text(reward, "Value", "", 0, 120, 314, 28, 16, aqua, true)
	text(reward, "Hint", "Tap to continue", 0, 154, 310, 24, 14, "cfd8ea", false)
	ui.variant = text(reward, "Variant", "", 0, 50, 310, 24, 15, gold, true)
	ui.dismiss = new(
		"TextButton",
		reward,
		{ Name = "Dismiss", BackgroundTransparency = 1, Text = "", Size = U(1, 0, 1, 0), ZIndex = 4 }
	)
	function ui.portrait(id)
		local old = reward:FindFirstChild("Portrait")
		if old then
			old:Destroy()
		end
		return preview(reward, spirit(id), 0, -40, 196, 164)
	end

	-- === TOAST NOTIFICATION ===
	ui.toast = box(screen, "Tip", 0, 0, 380, 46, panelBg, aqua, 3)
	ui.toast.Position = U(0.5, 0, 0.72, 0)
	ui.message = text(ui.toast, "Message", "", 0, 0, 364, 40, 17, gold, true)
	ui.message.TextWrapped = true
	ui.toast.Visible = false
	popOnShow(ui.toast)

	return ui
end
return HUD
