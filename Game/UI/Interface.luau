local HUD = {}
local ink, cloud, aqua, gold, pink = "121937", "ffffff", "27eed1", "ffcd44", "ff658a"
local rgb = Color3.fromHex
local U = UDim2.new
local function new(kind, parent, props)
	local obj = Instance.new(kind)
	for key, value in props do
		obj[key] = value
	end
	obj.Parent = parent
	return obj
end
local function frame(p, name, x, y, color, alpha)
	return new("Frame", p, {
		Name = name,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = x,
		Size = y,
		BorderSizePixel = 0,
		BackgroundColor3 = rgb(color or ink),
		BackgroundTransparency = alpha or 0,
	})
end
local function rounded(o, r, color, t)
	new("UICorner", o, { CornerRadius = UDim.new(0, r) })
	if color then
		new("UIStroke", o, { Color = rgb(color), Thickness = t or 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
	end
	return o
end
local function text(p, name, str, x, y, w, h, size, color)
	return new("TextLabel", p, {
		Name = name,
		Text = str,
		TextColor3 = rgb(color or cloud),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		TextSize = size,
		Size = U(0, w, 0, h),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = U(0.5, x, 0.5, y),
	})
end
local function box(p, name, x, y, w, h, color)
	return rounded(frame(p, name, U(0.5, x, 0.5, y), U(0, w, 0, h), color or ink), 14, "343f68")
end
local function button(p, name, str, x, y, w, h, color)
	local b = new("TextButton", p, {
		Name = name,
		Text = str,
		Font = Enum.Font.GothamBlack,
		TextSize = 17,
		TextColor3 = rgb(ink),
		Size = U(0, w, 0, h),
		Position = U(0.5, x, 0.5, y),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = rgb(color),
		AutoButtonColor = true,
	})
	rounded(b, 13, ink, 3)
	local scale = new("UIScale", b, {})
	local function animate(n)
		game:GetService("TweenService"):Create(scale, TweenInfo.new(0.12), { Scale = n }):Play()
	end
	b.MouseEnter:Connect(function()
		animate(1.045)
	end)
	b.MouseLeave:Connect(function()
		animate(1)
	end)
	b.Activated:Connect(function()
		scale.Scale = 0.93
		animate(1)
	end)
	new("UIGradient", b, { Rotation = 90, Color = ColorSequence.new(rgb("ffffff"), rgb("e4d8fb")) })
	return b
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
	hero.Parent = v
	return v
end
function HUD.build(gui, Rules, spirit)
	local ui = { cards = {} }
	local screen = frame(gui, "Screen", U(0.5, 0, 0.5, 0), U(1, 0, 1, 0), nil, 1)
	local scaler = new("UIScale", screen, {})
	local function resize()
		local size = gui.AbsoluteSize
		local scale = math.clamp(math.min(size.X / 900, size.Y / 555), 0.32, 1.28)
		scaler.Scale = scale
		screen.Size = U(1 / scale, 0, 1 / scale, 0)
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
	resize()
	local home = frame(screen, "Home", U(0.5, 0, 0.5, 0), U(1, 0, 1, 0), nil, 1)
	ui.home = home
	local sprite = require(script.Parent.Sprites)
	local touch = game.UserInputService.TouchEnabled
	local function label(parent, name, value, x, y, w, h, size, color)
		local o = text(parent, name, value, x, y, w, h, size, color)
		o.Font = Enum.Font.FredokaOne
		new("UIStroke", o, { Thickness = math.max(2, size * 0.13), Color = rgb("130f1b") })
		return o
	end
	local wallet = frame(home, "Wallet", U(0, touch and 238 or 92, 1, -75), U(0, 164, 0, 134), nil, 1)
	local function stat(key, name, y, color)
		sprite(wallet, key, key, U(0.5, -59, 0.5, y), 38, 38, true)
		local o = label(wallet, name, "", 40, y, 154, 36, 27, color)
		o.TextXAlignment = Enum.TextXAlignment.Left
		return o
	end
	ui.gems = stat("Gem", "Gems", -39, "78dfff")
	ui.range = stat("Range", "Range", 0, "ff5942")
	ui.cash = stat("Cash", "Coins", 39, cloud)
	ui.gear = label(home, "Gear", "", 0, 0, 160, 20, 15, cloud)
	ui.gear.Position = U(0.5, 0, 1, -91)
	ui.weapon = sprite(home, "Weapon", "Weapon", U(0.5, 0, 1, -45), 72, 72)
	ui.rate = label(home, "Rate", "", 0, 0, 175, 20, 16, "9bff75")
	ui.rate.Position = U(0, touch and 231 or 85, 1, -14)
	ui.prompt = box(home, "Boundary", 0, 0, 294, 42)
	ui.prompt.Position = U(0.5, 0, 0, 38)
	text(ui.prompt, "Step", "CROSS THE LINE TO SCOPE", 0, 0, 290, 40, 16, gold)
	ui.prompt.Visible = false
	ui.Gear = sprite(home, "Shop", "Gear", U(0, 62, 0.5, -64), 97, 102)
	ui.Index = sprite(home, "Index", "Index", U(0, 62, 0.5, 42), 97, 102)
	ui.Settings = sprite(home, "Cog", "Settings", U(0, 35, 0, 32), 48, 48)
	ui.Roster = button(home, "Roster", "Inventory", 0, 0, 146, 44, aqua)
	ui.Roster.Position = U(1, -90, 0.5, -22)
	local portrait = preview(ui.Roster, spirit(1), 0, -65, 100, 99)
	portrait.ZIndex = 2
	ui.capacity = label(home, "Capacity", "", 0, 0, 156, 28, 18, cloud)
	ui.capacity.Position = U(1, -90, 0.5, 20)
	ui.Upgrades = button(home, "Upgrades", "Upgrades", 0, 0, 146, 40, gold)
	ui.Upgrades.Position = U(1, -90, 0.5, 64)
	ui.Train = button(home, "Train", "Find training", 0, 0, 146, 40, pink)
	ui.Train.Position = U(1, -90, 0.5, 116)
	ui.mute = button(home, "Mute", "SFX ON", 0, 0, 100, 32, cloud)
	ui.mute.Position = U(0, 123, 0, 32)
	ui.sensitivity = button(home, "Sensitivity", "Speed", 0, 0, 125, 32, aqua)
	ui.sensitivity.Position = U(0, 250, 0, 32)
	ui.mute.Visible = false
	ui.sensitivity.Visible = false

	ui.placement = frame(screen, "Placement", U(0.5, 0, 0.5, 0), U(1, 0, 1, 0), nil, 1)
	ui.placement.Visible = false
	local tools = box(ui.placement, "Tools", 0, 0, 404, 62)
	tools.Position = U(0.5, 0, 1, -42)
	ui.cancel = button(tools, "Cancel", "Back", -128, 0, 108, 40, cloud)
	ui.rotate = button(tools, "Rotate", "Rotate", 0, 0, 118, 40, gold)
	ui.confirm = button(tools, "Confirm", "Place", 128, 0, 110, 40, aqua)
	local hint = box(ui.placement, "Instructions", 0, 0, 362, 42)
	hint.Position = U(0.5, 0, 0, 32)
	ui.hint = text(hint, "Hint", "", 0, 0, 354, 40, 17)
	ui.remove = button(ui.placement, "Remove", "Remove", 0, 0, 122, 40, pink)
	ui.remove.Position = U(1, -82, 0, 32)

	local practice = frame(screen, "Training", U(0.5, 0, 0.5, 0), U(1, 0, 1, 0), nil, 1)
	ui.practice = practice
	practice.Visible = false
	local trainingPanel = box(practice, "Score", 0, 0, 326, 72)
	trainingPanel.Position = U(0.5, 0, 0, 48)
	ui.practiceRange = text(trainingPanel, "Range", "", 0, -14, 308, 32, 19, gold)
	ui.practiceHits = text(trainingPanel, "Hits", "", 0, 15, 308, 24, 15, aqua)
	ui.practiceLeave = button(practice, "Leave", "Leave", 0, 0, 130, 44, pink)
	ui.practiceLeave.Position = U(0, 88, 0, 48)
	local instruction = box(practice, "Instruction", 0, 0, 328, 40)
	instruction.Position = U(0.5, 0, 1, -34)
	text(instruction, "Guide", "Auto fire   •   Walk out to stop", 0, 0, 310, 30, 16)
	local load = box(practice, "RankProgress", 0, 0, 158, 43)
	load.Position = U(1, -103, 0, 48)
	ui.practiceStatus = text(load, "Status", "", 0, -4, 152, 27, 16, cloud)
	ui.practiceCharge = rounded(frame(load, "Charge", U(0, 8, 1, -8), U(0, 142, 0, 5), aqua), 3)
	ui.practiceCharge.AnchorPoint = Vector2.new(0, 0.5)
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
	rounded(frame(glass, "Rim", U(0.5, 0, 0.5, 0), U(0.995, 0, 0.995, 0), nil, 1), 5000, aqua, 4)
	for _, s in { -1, 1 } do
		frame(glass, "Hair", U(0.5 + s * 0.3, 0, 0.5, 0), U(0.4, 0, 0, 2))
		frame(glass, "Hair", U(0.5, 0, 0.5 + s * 0.3, 0), U(0, 2, 0.4, 0))
		for i = 1, 7 do
			frame(glass, "Tick", U(0.5 + s * (0.1 + 0.04 * i), 0, 0.5, 0), U(0, 2, 0, i % 2 == 0 and 14 or 8))
		end
	end
	rounded(frame(glass, "Reticle", U(0.5, 0, 0.5, 0), U(0, 24, 0, 24), nil, 1), 50, ink, 2)
	rounded(frame(glass, "Dot", U(0.5, 0, 0.5, 0), U(0, 6, 0, 6), pink), 50, cloud, 1)
	ui.tap = new("TextButton", mask, { Name = "Sight", BackgroundTransparency = 1, Text = "", Size = U(1, 0, 1, 0) })
	ui.quit = sprite(scope, "Leave", "Exit", U(0, 95, 1, -50), 143, 55)
	ui.fire = sprite(scope, "Fire", "Fire", U(1, -110, 0.5, 60), 170, 170)
	ui.zoom = button(scope, "Zoom", "Zoom 1×", 0, 0, 95, 36, aqua)
	ui.zoom.Position = U(0, 75, 0.5, 0)
	ui.readout = box(scope, "Readout", 0, 0, 312, 49)
	ui.readout.Position = U(0.5, 0, 0, 32)
	ui.status = text(ui.readout, "Info", "", 0, -9, 310, 20, 16, aqua)
	text(ui.readout, "Help", "Click to fire   •   Shift to steady", 0, 11, 310, 20, 12)
	ui.feedback = box(scope, "Telemetry", 0, 0, 270, 38)
	ui.feedback.Position = U(0.5, 0, 1, -40)
	ui.telemetry = text(ui.feedback, "Readout", "", 0, 0, 265, 34, 15, aqua)
	ui.hit = text(glass, "Hit", "×", 0, 0, 52, 52, 42, gold)
	ui.hit.Visible = false
	local shade = frame(screen, "Overlay", U(0.5, 0, 0.5, 0), U(1, 0, 1, 0), ink, 0.38)
	shade.Visible = false
	shade.Active = true
	ui.shade = shade
	local panel = box(shade, "Window", 0, 0, 674, 464)
	ui.heading = text(panel, "Header", "", 0, -194, 480, 38, 24, gold)
	ui.close = button(panel, "Close", "×", 297, -194, 44, 40, pink)
	ui.roster = frame(panel, "Collection", U(0.5, 0, 0.5, 0), U(1, 0, 1, 0), nil, 1)
	for id, h in Rules.heroes do
		local card =
			box(ui.roster, h[1], (id - 1) % 4 * 161 - 241.5, math.floor((id - 1) / 4) * 159 - 81, 153, 146, "28345b")
		local port = preview(card, spirit(id), 0, -31, 90, 80)
		local name = text(card, "Hero", h[1], 0, 16, 150, 22, 14)
		local slot = button(card, "Equip", "", 0, 46, 134, 31, aqua)
		slot.TextSize = 13
		ui.cards[id] = { name = name, port = port, slot = slot }
	end
	ui.best = button(ui.roster, "Best", "Auto • equip best", 0, 191, 280, 46, gold)
	ui.summary = text(ui.roster, "Summary", "", 0, 188, 640, 34, 16, aqua)
	ui.shop = frame(panel, "Equipment", U(0.5, 0, 0.5, 0), U(1, 0, 1, 0), nil, 1)
	for i, name in Rules.gear do
		local row = box(ui.shop, "Tier" .. i, 0, -114 + (i - 1) * 99, 528, 84, "28345b")
		text(row, "Name", "0" .. i .. "    " .. name, -158, -6, 185, 36, 22, ({ aqua, pink, gold })[i])
		text(
			row,
			"Area",
			({ "Meadow   /   34–71", "Canal   /   88–142", "Summit   /   165–229" })[i],
			88,
			-12,
			278,
			26,
			17
		)
		text(
			row,
			"Perk",
			i .. "× catch coins    •    " .. (Rules.cost[i - 1] or 0) .. " coins",
			88,
			13,
			278,
			25,
			14,
			aqua
		)
	end
	text(ui.shop, "Hint", "Train range and upgrade gear to reach new spirits.", 0, 144, 550, 28, 16)
	ui.buy = button(ui.shop, "Upgrade", "", 0, 191, 325, 49, gold)
	local halo = frame(screen, "Radiance", U(0.5, 0, 0.5, 0), U(0, 10, 0, 10), nil, 1)
	ui.halo = halo
	halo.Visible = false
	for i = 1, 18 do
		local ray = frame(halo, "Ray", U(0.5, 0, 0.5, 0), U(0, 5, 0, 490 + i % 3 * 35), gold, 0.38)
		ray.Rotation = i * 10
	end
	local reward = box(screen, "Reward", 0, 0, 318, 354)
	reward.Visible = false
	ui.reward = reward
	ui.rank = text(reward, "Label", "◆   SPIRIT CAUGHT   ◆", 0, -145, 300, 30, 19, gold)
	ui.winner = text(reward, "Result", "", 0, 81, 300, 39, 24)
	ui.prize = text(reward, "Value", "", 0, 119, 300, 28, 16, aqua)
	text(reward, "Hint", "Tap to continue", 0, 149, 300, 24, 13)
	ui.variant = text(reward, "Variant", "", 0, 52, 296, 24, 14, gold)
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
		return preview(reward, spirit(id), 0, -40, 190, 158)
	end
	ui.toast = box(screen, "Tip", 0, 0, 354, 44)
	ui.toast.Position = U(0.5, 0, 0.79, 0)
	ui.message = text(ui.toast, "Message", "", 0, 0, 350, 42, 16, gold)
	ui.message.TextWrapped = true
	ui.toast.Visible = false
	return ui
end
return HUD
