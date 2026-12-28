local Players = game:GetService("Players")
local pl = Players.LocalPlayer
local R = game.ReplicatedStorage:WaitForChild("Starfall")
local Rules = require(R:WaitForChild("Rules"))
local cam = workspace.CurrentCamera
local gui = Instance.new("ScreenGui")
gui.Name = "StarfallHUD"
gui.DisplayOrder = 2
gui.ResetOnSpawn = false
gui.Parent = pl:WaitForChild("PlayerGui")
local ui = require(R:WaitForChild("Interface")).build(gui, Rules, require(R.Spirit))
require(R.Parade)()
local burst = require(R.Burst)
local play = require(R.Effects)(gui)
local limit = Instance.new("Part")
limit.Name = "RangeLimit"
limit.Anchored = true
limit.CanCollide = false
limit.CanTouch = false
limit.CanQuery = false
limit.Size = Vector3.new(53, 0.16, 0.7)
limit.Color = Color3.fromHex("ff5067")
limit.Material = Enum.Material.Neon
limit.Transparency = 0.15
limit.Parent = workspace
local boundary = Instance.new("BillboardGui")
boundary.Size = UDim2.fromOffset(112, 21)
boundary.StudsOffsetWorldSpace = Vector3.new(-14, 1, 0)
boundary.Enabled = false
boundary.Parent = limit
local caption = Instance.new("TextLabel")
caption.Size = UDim2.fromScale(1, 1)
caption.BackgroundColor3 = Color3.fromHex("ad234b")
caption.TextColor3 = Color3.new(1, 1, 1)
caption.Font = Enum.Font.GothamBold
caption.TextSize = 12
caption.Text = "MAX RANGE"
caption.Parent = boundary
local muted = false
local mode = "Home"
local modeChanged
local data
local serial = 0
local function message(str)
	serial += 1
	local ticket = serial
	ui.message.Text = str
	ui.toast.Visible = true
	task.delay(1.55, function()
		if serial == ticket then
			ui.toast.Visible = false
		end
	end)
end
local function refresh()
	if not data then
		return
	end
	muted = data.muted
	ui.mute.Text = muted and "SFX   OFF" or "SFX   ON"
	ui.sensitivity.Text = "Speed  " .. math.round(data.sensitivity * 100) .. "%"
	ui.gems.Text = "◆   "
		.. data.gems
		.. " gems     •     "
		.. #data.slots
		.. "/"
		.. data.capacity
		.. " stands"
	ui.best.Visible = mode ~= "Index"
	ui.best.Text = if mode ~= "Upgrades"
		then "Auto • equip best"
		elseif data.capacity < 8 then "Unlock stand   •   " .. (data.capacity - 5) * 3 .. " gems"
		else "All stands unlocked"
	ui.summary.Visible = mode == "Index"
	local found = 0
	for _, n in data.counts do
		if n > 0 then
			found += 1
		end
	end
	ui.summary.Text = found
		.. " / 8 discovered     •     "
		.. data.shots
		.. " catches     •     "
		.. data.attempts
		.. " shots"
	limit.Position = Vector3.new(0, 0.18, -data.range)
	ui.cash.Text = "◆   " .. data.cash
	ui.rate.Text = "Garden   +" .. Rules.rate(data) .. " coins/s"
	ui.range.Text = "◎   " .. data.range .. " studs"
	ui.gear.Text = Rules.gear[data.level] .. "   /   Tier " .. data.level
	ui.status.Text = string.upper(Rules.gear[data.level]) .. "   /   " .. data.range .. " STUDS"
	ui.buy.Text = Rules.cost[data.level] and "Upgrade  •  " .. Rules.cost[data.level] .. " coins"
		or "All gear unlocked"
	for id, c in ui.cards do
		local count = data.counts[id]
		local unlocked = count > 0
		c.port.ImageColor3 = Color3.fromHex(unlocked and "ffffff" or "131732")
		c.name.Text = unlocked and Rules.heroes[id][1] .. "   ×" .. count or "???"
		local equipped = table.find(data.slots, id)
		c.slot.BackgroundColor3 = Color3.fromHex(equipped and "ffcc44" or "28e0cc")
		c.slot.Text = unlocked
				and ((equipped and "Remove" or "Place") .. "  +" .. Rules.earn(data, id) .. "/s")
			or Rules.heroes[id][6]
		c.slot.Active = mode ~= "Index" and unlocked
		if mode == "Index" then
			c.slot.BackgroundColor3 = Color3.fromHex(Rules.colors[id])
			c.slot.Text = Rules.ranks[id]
		elseif mode == "Upgrades" and unlocked then
			c.name.Text = Rules.heroes[id][1] .. "   Lv " .. (data.levels[id] + 1)
			c.slot.Text = "Level up   " .. (data.levels[id] + 1) * 40
		end
	end
end
local function setMode(nextMode)
	mode = nextMode
	ui.toast.Visible = false
	ui.home.Visible = mode == "Home"
	boundary.Enabled = mode == "Scope"
	game:GetService("ProximityPromptService").Enabled = mode == "Home"
	ui.mask.Enabled = mode == "Scope"
	ui.scope.Visible = mode == "Scope"
	ui.shade.Visible = mode == "Roster" or mode == "Gear" or mode == "Index" or mode == "Upgrades"
	ui.shop.Visible = mode == "Gear"
	ui.roster.Visible = mode ~= "Gear"
	ui.heading.Text = ({
		Gear = "STARCASTER   /   GEAR",
		Roster = "INVENTORY",
		Index = "SPIRIT INDEX",
		Upgrades = "GARDEN UPGRADES",
	})[mode] or ""
	refresh()
	ui.reward.Visible = mode == "Reward"
	ui.halo.Visible = ui.reward.Visible
	if ui.reward.Visible then
		ui.halo.Rotation = 0
		game:GetService("TweenService"):Create(ui.halo, TweenInfo.new(1.3), { Rotation = 36 }):Play()
	end
	modeChanged(mode)
end
modeChanged = require(R.Scope)(
	ui,
	pl,
	function()
		return mode
	end,
	setMode,
	function(n)
		if not muted then
			play(n)
		end
	end,
	function()
		return data and data.sensitivity or 1
	end
)
ui.mute.Activated:Connect(function()
	R.Action:FireServer("Mute")
end)
ui.sensitivity.Activated:Connect(function()
	R.Action:FireServer("Sensitivity")
end)
for _, name in { "Gear", "Roster", "Index", "Upgrades" } do
	ui[name].Activated:Connect(function()
		setMode(name)
	end)
end
for id, c in ui.cards do
	c.slot.Activated:Connect(function()
		if mode ~= "Index" then
			R.Action:FireServer(mode == "Upgrades" and "Upgrade" or "Slot", id)
		end
	end)
end
ui.best.Activated:Connect(function()
	R.Action:FireServer(mode == "Upgrades" and "Expand" or "Best")
end)
ui.buy.Activated:Connect(function()
	R.Action:FireServer("Buy")
end)
ui.Train.Activated:Connect(function()
	R.Action:FireServer("Train")
end)
R.Menu.OnClientEvent:Connect(function(name, shooter, point)
	if name == "Trail" then
		if not shooter then
			return
		end
		local start = shooter.Character and shooter.Character:FindFirstChild("HumanoidRootPart")
		if not start then
			return
		end
		local a = start.Position + Vector3.new(1, 1, -2)
		if shooter == pl then
			a = Rules.origin + cam.CFrame.RightVector * 1.5 - Vector3.yAxis
			ui.hit.Visible = true
			task.delay(0.22, function()
				ui.hit.Visible = false
			end)
		end
		local p = Instance.new("Part")
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.Material = Enum.Material.Neon
		p.Color = Color3.fromHex("ffe78a")
		p.Size = Vector3.new(0.11, 0.11, (point - a).Magnitude)
		p.CFrame = CFrame.lookAt((a + point) / 2, point)
		p.Parent = workspace
		game:GetService("Debris"):AddItem(p, 0.17)
	elseif name == "Exit" then
		setMode("Home")
	elseif name == "Scope" or mode == "Home" then
		setMode(name)
	end
end)
R.State.OnClientEvent:Connect(function(snapshot, msg, id, amount, size)
	data = snapshot
	refresh()
	if id then
		if not muted then
			play("Chime")
		end
		if mode ~= "Scope" then
			message(Rules.heroes[id][1] .. "   +" .. amount .. " coins")
			return
		end
		task.wait(0.19)
		if mode ~= "Scope" then
			return
		end
		setMode("Reward")
		local port = ui.portrait(id)
		ui.rank.Text = string.upper(Rules.ranks[id])
			.. "   /   "
			.. (data.counts[id] == 1 and "DISCOVERED" or "DUPLICATE")
		ui.rank.TextColor3 = Color3.fromHex(Rules.colors[id])
		ui.variant.Text = string.upper(Rules.sizes[size]) .. "    +1 GEM"
		ui.winner.Text = Rules.heroes[id][1] .. "   ×" .. data.counts[id]
		ui.prize.Text = "+" .. amount .. " coins   •   +" .. Rules.earn(data, id) .. "/s on display"
		port.Rotation = -12
		local camera = port.CurrentCamera
		local finish = camera.CFrame
		camera.CFrame = CFrame.Angles(0, -1.35, 0) * finish
		game:GetService("TweenService")
			:Create(camera, TweenInfo.new(0.6, Enum.EasingStyle.Quart), { CFrame = finish })
			:Play()
		game:GetService("TweenService")
			:Create(port, TweenInfo.new(0.42, Enum.EasingStyle.Back), { Rotation = 0 })
			:Play()
		burst(ui.reward)
		if id > 4 then
			burst(ui.reward)
		end
	elseif msg then
		message(msg)
	end
end)
task.spawn(function()
	local deck = workspace:WaitForChild("Starfall"):WaitForChild("FiringLine")
	local sign = deck:WaitForChild("RangeSign")
	local arrows = {}
	for _, p in deck:GetChildren() do
		if p.Name == "Guide" then
			table.insert(arrows, p)
		end
	end
	while task.wait(0.08) do
		local root = pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
		local near = root and root.Position.Z < 21 and math.abs(root.Position.X) < 32
		ui.prompt.Visible = near == true
		for _, tag in sign:GetChildren() do
			tag.Enabled = mode == "Home" and not near
		end
		for _, p in arrows do
			p.Transparency = 0.34 + (near and 0.33 or 0.18) * math.sin(os.clock() * 6 + p.Position.Z)
		end
	end
end)
local function orient(char)
	local root = char:WaitForChild("HumanoidRootPart")
	if mode == "Home" then
		cam.CFrame =
			CFrame.lookAt(root.Position + Vector3.new(0, 7, 15), root.Position + Vector3.new(0, 0, -4))
	end
end
pl.CharacterAdded:Connect(orient)
if pl.Character then
	task.spawn(orient, pl.Character)
end
repeat
	R.Action:FireServer("Sync")
	task.wait(1)
until data
