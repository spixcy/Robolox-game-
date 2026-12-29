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
require(R:WaitForChild("TrainingEffects"))()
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
local training

local modeChanged, beginPlacement, finishPlacement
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
	ui.gems.Text = tostring(data.gems)
	ui.best.Visible = mode ~= "Index"
	ui.best.Text = if mode ~= "Upgrades"
		then "Auto • equip best"
		elseif data.capacity < 8 then "Grow garden   •   " .. (data.capacity - 5) * 3 .. " gems"
		else "Garden at full capacity"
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
	ui.cash.Text = "$" .. data.cash
	ui.rate.Text = "Garden   +" .. Rules.rate(data) .. " coins/s"
	ui.range.Text = tostring(data.range)
	local points = data.trainingPoints or 0
	local rank = Rules.trainingRank(points)
	ui.practiceRange.Text = "RANK " .. rank .. "   /   " .. points .. " PTS"
	ui.practiceHits.Text = data.range .. " STUDS    •    +" .. Rules.pointsPerHit .. " PTS / HIT"
	ui.practiceCharge.Size = UDim2.fromOffset(142 * (points % Rules.pointsPerRank) / Rules.pointsPerRank, 5)
	ui.practiceStatus.Text = (Rules.pointsPerRank - points % Rules.pointsPerRank) .. " TO RANK " .. (rank + 1)
	ui.gear.Text = Rules.gear[data.level] .. "  •  Rank " .. rank
	ui.capacity.Text = #data.slots .. " / " .. data.capacity .. " spirits"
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
		c.slot.Text = unlocked and ((equipped and "Manage" or "Place") .. "  +" .. Rules.earn(data, id) .. "/s")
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
	if mode == "Placement" then
		finishPlacement()
	elseif mode == "Training" and training then
		training.connection:Disconnect()
		cam.CameraType = training.cameraType
		cam.FieldOfView = training.fov
		if not training.ended and nextMode == "Home" then
			R.Action:FireServer("LeaveTraining")
		end
		training = nil
	end
	if mode == "Training" or mode == "Placement" or nextMode == "Training" or nextMode == "Placement" then
		local gardens = workspace.Starfall.Gardens
		local show = nextMode ~= "Training" and nextMode ~= "Placement"
		for i = 1, 4 do
			gardens["Lot" .. i].Tag.Enabled = show
			gardens["Training" .. i].Dummy.Bullseye.Tag.Enabled = show
		end
	end
	mode = nextMode
	ui.practice.Visible = mode == "Training"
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
beginPlacement, finishPlacement = require(R:WaitForChild("Placement"))(ui, setMode, message)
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
		if not data or data.counts[id] == 0 then
			return
		end
		if mode == "Upgrades" then
			R.Action:FireServer("Upgrade", id)
		elseif mode == "Roster" then
			beginPlacement(id, data)
		end
	end)
end
ui.best.Activated:Connect(function()
	R.Action:FireServer(mode == "Upgrades" and "Expand" or "Best")
end)
ui.buy.Activated:Connect(function()
	R.Action:FireServer("Buy")
end)
ui.weapon.Activated:Connect(function()
	setMode("Gear")
end)
ui.Settings.Activated:Connect(function()
	ui.mute.Visible = not ui.mute.Visible
	ui.sensitivity.Visible = ui.mute.Visible
end)
ui.Train.Activated:Connect(function()
	R.Action:FireServer("Train")
end)
local function startTraining(circle, point, index)
	if mode == "Scope" or mode == "Reward" or mode == "Training" then
		return
	end
	local station = workspace.Starfall.Gardens:FindFirstChild("Training" .. index)
	if not station then
		R.Action:FireServer("LeaveTraining")
		return
	end
	setMode("Training")
	local session = {
		cameraType = cam.CameraType,
		fov = cam.FieldOfView,
		station = station,
	}
	training = session
	local target = CFrame.lookAt(circle + Vector3.new(-5.6, 7.4, 10), point - Vector3.yAxis * 0.15)
	local start = cam.CFrame
	-- Travel to the station may put the previous camera far across the map.
	if (start.Position - circle).Magnitude > 25 then
		start = CFrame.lookAt(circle + Vector3.new(-7, 12, 16), point)
	end
	cam.CameraType = Enum.CameraType.Scriptable
	cam.Focus = CFrame.new(point)
	local elapsed = 0
	session.connection = game:GetService("RunService").PreRender:Connect(function(dt)
		if not station.Parent then
			setMode("Home")
			return
		end
		if elapsed < 0.42 then
			elapsed += dt
			local blend = 1 - (1 - math.min(elapsed / 0.42, 1)) ^ 3
			cam.CFrame = start:Lerp(target, blend)
			cam.FieldOfView = session.fov + (56 - session.fov) * blend
		end
		if elapsed >= 0.42 then
			local age = math.max(0, workspace:GetServerTimeNow() - (station:GetAttribute("ShotTime") or 0))
			local kick = if age < 0.36 then math.sin(age * 20) * math.exp(-age * 10) else 0
			cam.CFrame = target * CFrame.Angles(0.018 * kick, 0, 0) * CFrame.new(0, 0, 0.32 * kick)
		end
	end)
end
ui.practiceLeave.Activated:Connect(function()
	if training then
		R.Action:FireServer("LeaveTraining")
	end
end)
R.Menu.OnClientEvent:Connect(function(name, shooter, point, index)
	if name == "Trail" then
		if not shooter then
			return
		end
		local start = shooter.Character and shooter.Character:FindFirstChild("HumanoidRootPart")
		if not start then
			return
		end
		if shooter == pl and training and not muted then
			play("Pulse")
		end
		local weapon = shooter.Character:FindFirstChild("Starcaster")
		local muzzle = weapon and weapon:FindFirstChild("Muzzle")
		if muzzle and (cam.CFrame.Position - muzzle.Position).Magnitude < 85 then
			local flash = Instance.new("Part")
			flash.Name = "MuzzleFlash"
			flash.Shape = Enum.PartType.Ball
			flash.Size = Vector3.one * 0.82
			flash.CFrame = muzzle.CFrame * CFrame.new(0.36, 0, 0)
			flash.Color = Color3.fromHex("fff09a")
			flash.Material = Enum.Material.Neon
			flash.Anchored = true
			flash.CanCollide = false
			flash.CanTouch = false
			flash.CanQuery = false
			flash.Parent = workspace
			game:GetService("TweenService")
				:Create(flash, TweenInfo.new(0.13), { Size = Vector3.one * 0.15, Transparency = 1 })
				:Play()
			game:GetService("Debris"):AddItem(flash, 0.16)
		end
		local a = muzzle and muzzle.Position or start.Position + Vector3.new(1, 1, -2)
		if shooter == pl and mode == "Scope" then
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
	elseif name == "Training" then
		startTraining(shooter, point, index)
	elseif name == "TrainingEnd" then
		if training then
			training.ended = true
			setMode("Home")
		end
	elseif name == "Capacity" and mode == "Home" then
		setMode("Upgrades")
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
		if mode == "Placement" and msg == "Spirit placed" then
			setMode("Home")
		end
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
		cam.CFrame = CFrame.lookAt(root.Position + Vector3.new(0, 7, 15), root.Position + Vector3.new(0, 0, -4))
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
