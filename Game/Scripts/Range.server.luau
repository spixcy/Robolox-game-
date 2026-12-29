local Players = game:GetService("Players")
local R = game.ReplicatedStorage.Starfall
local Rules = require(R.Rules)
local Profiles = require(script.Parent.Profiles)
local Progress = require(script.Parent.Progress)
local Platform = require(script.Parent.Platform)
local Garden = require(script.Parent.Garden)
local Training = require(script.Parent.Training)
local lens = require(R.Lens)
local world = workspace.Starfall
local plots = world.Gardens
local profiles, owners, respawns = {}, {}, {}
local function send(player, message, hero, coins, size)
	local p = profiles[player]
	R.State:FireClient(player, p.data, message, hero, coins, size)
end
local function plot(player)
	local p = profiles[player]
	if not p.plot then
		return
	end
	Garden.refresh(player, p)
	local gate = plots["Fence" .. p.plot]
	local cap = p.data.capacity
	gate.Capacity.Face.Value.Text = if cap >= 8 then "8 / 8  MAX" else cap .. "  >  " .. (cap + 1)
	gate.Capacity.Face.Action.Text = if cap >= 8 then "UPGRADES" else ((cap - 5) * 3) .. " GEMS"
end
local function assign(player)
	local p = profiles[player]
	for i = 1, 4 do
		if not owners[i] then
			p.plot = i
			owners[i] = player
			plots["Lot" .. i]:SetAttribute("OwnerId", player.UserId)
			player:SetAttribute("GardenId", i)
			p.display = Instance.new("Folder")
			p.display.Name = "Display" .. i
			p.display.Parent = plots
			plot(player)
			break
		end
	end
end
local tween = game:GetService("TweenService")
local function kick(player)
	local char = player.Character
	local gun = char and char:FindFirstChild("Starcaster")
	local grip = gun and gun:FindFirstChild("Grip")
	if not grip then
		return
	end
	local info = TweenInfo.new(0.11, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, true)
	tween:Create(grip, info, { C1 = CFrame.new(0.24, 0, 0) * CFrame.Angles(0, 0, -0.085) }):Play()
	tween:Create(gun.Bolt.Slide, info, { C1 = CFrame.new(0.31, 0, 0) }):Play()
end

-- Hand targets travel with the weapon. The support hand works the sliding bolt.
local function draw(gun, onLine)
	local grip = gun.Grip
	local aim = grip.C0
	grip.C0 = CFrame.new(0.84, -0.27, -1.35) * CFrame.Angles(0, math.pi / 2, -0.6)
	if not onLine then
		tween:Create(grip, TweenInfo.new(0.24), { C0 = aim }):Play()
		return
	end
	local load = CFrame.new(0.48, 0.46, -1.85) * CFrame.Angles(0, math.pi / 2 + 0.48, -0.09)
	tween:Create(grip, TweenInfo.new(0.34, Enum.EasingStyle.Back), { C0 = load }):Play()
	task.delay(Rules.rackTime - 0.2, function()
		if not gun.Parent then
			return
		end
		tween
			:Create(gun.Bolt.Slide, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				C1 = CFrame.new(0.58, 0, 0),
			})
			:Play()
	end)
	task.delay(Rules.rackTime, function()
		if not gun.Parent then
			return
		end
		tween:Create(gun.Bolt.Slide, TweenInfo.new(0.1), { C1 = CFrame.identity }):Play()
		tween:Create(grip, TweenInfo.new(0.38, Enum.EasingStyle.Back), { C0 = aim }):Play()
	end)
end
local function equip(player)
	local char = player.Character
	if not char then
		return
	end
	local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
	if not torso then
		return
	end
	if char:FindFirstChild("Starcaster") then
		char.Starcaster:Destroy()
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hum then
		return
	end
	for _, side in { "Right", "Left" } do
		local control = hum:FindFirstChild("Grip" .. side)
		if control then
			control:Destroy()
		end
	end
	local hand = char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm")
	if (profiles[player].anchor or profiles[player].training) and hand then
		local gun = lens(
			char,
			torso.CFrame * CFrame.new(0.71, 0.8, -1.9) * CFrame.Angles(0, math.pi / 2, 0),
			profiles[player].data.level,
			torso
		)
		for _, side in { "Right", "Left" } do
			local upper = char:FindFirstChild(side .. "UpperArm")
			if upper then
				local target = Instance.new("Attachment")
				target.Name = "Grip" .. side
				target.Position = if side == "Right" then Vector3.new(-0.68, -0.53, 0) else Vector3.new(0, -0.1, -0.38)
				target.Parent = if side == "Right" then gun.Grip.Part1 else gun.Bolt
				local control = Instance.new("IKControl")
				control.Name = target.Name
				control.Type = Enum.IKControlType.Position
				control.ChainRoot = upper
				control.EndEffector = char[side .. "Hand"]
				control.Target = target
				control.SmoothTime = 0.045
				control.Weight = 0
				control.Parent = hum
				tween:Create(control, TweenInfo.new(0.2), { Weight = 1 }):Play()
			end
		end
		draw(gun, profiles[player].anchor ~= nil)
		return
	end
	lens(char, torso.CFrame * CFrame.new(0, 0, 0.94) * CFrame.Angles(0, 0, 0.8), profiles[player].data.level, torso)
end
local function join(player)
	if profiles[player] then
		return
	end
	local profile = Profiles.open(player)
	if not profile then
		return
	end
	profiles[player] = { profile = profile, data = profile.Data, last = 0, fire = 0, train = 0 }
	assign(player)
	local function loaded(char)
		char:WaitForChild("HumanoidRootPart", 10)
		task.wait(0.25)
		if profiles[player] and player.Character == char then
			equip(player)
		end
	end
	player.CharacterAdded:Connect(loaded)
	if player.Character then
		task.spawn(loaded, player.Character)
	end
end
Players.PlayerAdded:Connect(join)
for _, pl in Players:GetPlayers() do
	task.spawn(join, pl)
end
Players.PlayerRemoving:Connect(function(player)
	local p = profiles[player]
	profiles[player] = nil
	if p then
		p.profile:EndSession()
	end
	if p and p.plot then
		owners[p.plot] = nil
		plots["Lot" .. p.plot]:SetAttribute("OwnerId", nil)
		local board = plots["Fence" .. p.plot].Capacity.Face
		board.Value.Text = "6  >  7"
		board.Action.Text = "3 GEMS"
		p.display:Destroy()
		plots["Lot" .. p.plot].Tag.Title.Text = "OPEN  /  0" .. p.plot
		for other, v in profiles do
			if not v.plot then
				assign(other)
				break
			end
		end
	end
end)
local function active(player)
	local c = player.Character
	local hum = c and c:FindFirstChildOfClass("Humanoid")
	local root = c and c:FindFirstChild("HumanoidRootPart")
	if
		hum
		and hum.Health > 0
		and root
		and math.abs(root.Position.X) <= 121
		and root.Position.Z >= -2
		and root.Position.Z <= 113
		and root.Position.Y > 0
		and root.Position.Y < 42
	then
		return root
	end
	return nil
end
local elapsed = 0
game:GetService("RunService").Heartbeat:Connect(function(dt)
	elapsed += dt
	if elapsed < 0.04 then
		return
	end
	local delta = elapsed
	elapsed = 0
	for player, p in profiles do
		Platform.step(player, p, active(player), equip)
		Garden.step(p, delta)
		local previous = p.training
		if Training.step(player, p, delta, send) then
			kick(player)
			R.Menu:FireAllClients("Trail", player, p.training.target.Position)
		end
		if previous ~= p.training then
			local station = p.training
			if station then
				R.Menu:FireClient(player, "Training", station.circle.Position, station.target.Position, station.id)
			else
				R.Menu:FireClient(player, "TrainingEnd")
			end
			equip(player)
		end
	end
end)
for _, area in { world.LaunchDeck, plots } do
	for _, prompt in area:GetDescendants() do
		if not prompt:IsA("ProximityPrompt") then
			continue
		end
		prompt.Triggered:Connect(function(player)
			local root, p = active(player), profiles[player]
			if not root or not p or p.anchor or (root.Position - prompt.Parent.Position).Magnitude > 13 then
				return
			end
			if area == plots then
				if p.plot ~= prompt:GetAttribute("Plot") then
					send(player, "Use your own garden gate")
					return
				end
				if prompt.Parent.Name == "Capacity" then
					R.Menu:FireClient(player, "Capacity")
				else
					Training.guide(player, p, send)
				end
			else
				R.Menu:FireClient(player, prompt.Parent.Name == "GearPrompt" and "Gear" or "Roster")
			end
		end)
	end
end
R.Action.OnServerEvent:Connect(function(player, action, arg, stamp)
	local p = profiles[player]
	if not p then
		return
	end
	if action == "Exit" and p.anchor then
		Platform.leave(player, p)
		equip(player)
		return
	end
	if action == "LeaveTraining" and p.training then
		Training.leave(player, p, send)
		R.Menu:FireClient(player, "TrainingEnd")
		equip(player)
		return
	end
	if os.clock() < p.last then
		return
	end
	p.last = os.clock() + 0.07
	local data = p.data
	if action == "Sync" then
		p.ready = true
		send(player)
		return
	end
	if p.anchor and action ~= "Fire" then
		return
	end
	if not active(player) then
		return
	end
	if action == "Train" then
		Training.guide(player, p, send)
	elseif action == "Place" then
		send(player, Garden.place(player, p, arg))
	elseif action == "Fire" then
		if
			not p.anchor
			or p.anchor ~= active(player)
			or not p.anchor.Anchored
			or not Platform.inside(p.anchor.Position)
			or os.clock() < p.fire
		then
			return
		end
		p.fire = os.clock() + 0.65
		local now = workspace:GetServerTimeNow()
		if type(stamp) ~= "number" or not (stamp >= now - 0.5 and stamp <= now + 0.1) then
			return
		end
		kick(player)
		local rewind = math.min(0.2, player:GetNetworkPing() + 0.07)
		local id = Rules.trace(arg, math.clamp(stamp, now - rewind, now), respawns, data.level)
		data.attempts = (data.attempts or 0) + 1
		if not id then
			send(player, "Missed • aim at a spirit")
			return
		end
		if Rules.depth[id] > data.range then
			send(player, "Out of range • train to reach " .. Rules.depth[id])
			return
		end
		local required = math.min(3, math.ceil(id / 4))
		if required > data.level then
			send(player, "Upgrade to " .. Rules.gear[required] .. " gear")
			return
		end
		respawns[id] = now + 3 + Rules.hero(id) * 1.45
		R:SetAttribute("Return" .. id, respawns[id])
		R.Menu:FireAllClients("Trail", player, Rules.position(id, now))
		local hero, coins, size = Progress.catch(data, id, math.random())
		plot(player)
		send(player, "Capture", hero, coins, size)
	elseif action == "Buy" then
		local old = data.level
		local result = Progress.buy(data)
		if data.level ~= old then
			equip(player)
		end
		send(player, result)
	elseif action == "Slot" then
		local message = Progress.slot(data, arg)
		plot(player)
		send(player, message)
	elseif action == "Expand" or action == "Upgrade" then
		local msg = if action == "Expand" then Progress.expand(data) else Progress.upgrade(data, arg)
		plot(player)
		send(player, msg)
	elseif action == "Mute" then
		data.muted = not data.muted
		send(player)
	elseif action == "Sensitivity" then
		data.sensitivity = if data.sensitivity == 1 then 1.4 elseif data.sensitivity > 1 then 0.65 else 1
		send(player)
	elseif action == "Setting" and type(arg) == "table" then
		local key, val = arg.key, arg.value
		if (key == "musicVolume" or key == "sfxVolume") and type(val) == "number" then
			data[key] = math.clamp(val, 0, 1)
			if key == "sfxVolume" then
				data.muted = data.sfxVolume <= 0.001
			end
		elseif key == "sensitivity" and type(val) == "number" then
			data.sensitivity = math.clamp(val, 0.5, 1.8)
		elseif
			(
				key == "perfMode"
				or key == "showOthers"
				or key == "showMine"
				or key == "normalSize"
				or key == "trainingAnim"
			) and type(val) == "boolean"
		then
			data[key] = val
		end
		send(player)
	elseif action == "Best" then
		Rules.best(data)
		data.auto = true
		plot(player)
		send(player, "Best spirits auto-equipped")
	end
end)
while task.wait(1) do
	for player, p in profiles do
		local rate = Rules.rate(p.data)
		if rate > 0 and player.Presence == Enum.PlayerPresence.Connected then
			p.data.cash += rate
			send(player)
		end
	end
end
