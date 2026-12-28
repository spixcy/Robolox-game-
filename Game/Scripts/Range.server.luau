local Players = game:GetService("Players")
local R = game.ReplicatedStorage.Starfall
local Rules = require(R.Rules)
local Profiles = require(script.Parent.Profiles)
local Progress = require(script.Parent.Progress)
local Platform = require(script.Parent.Platform)
local spirit = require(R.Spirit)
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
	local i = p.plot
	if not i then
		return
	end
	local sign = plots["Lot" .. i].Tag.Title
	sign.Text = player.DisplayName .. "   •   +" .. Rules.rate(p.data) .. "/s"
	p.display:ClearAllChildren()
	for j, id in p.data.slots do
		local m = spirit(id)
		local scale = 0.94 + 0.09 * (p.data.sizes[id] - 1)
		m:ScaleTo(scale)
		local x, z = Rules.stand(i, j)
		m:PivotTo(CFrame.new(x, 4.85 + 2 * scale, z))
		m.Parent = p.display
		local label = plots["Lot" .. i].Tag:Clone()
		label.MaxDistance = 36
		label.Size = UDim2.fromOffset(110, 22)
		label.StudsOffset = Vector3.new(0, 4.9, 0)
		label.Title.Text = Rules.heroes[id][1] .. "  +" .. Rules.earn(p.data, id) .. "/s"
		label.Title.TextColor3 = Color3.fromHex(Rules.colors[id])
		label.Parent = m.PrimaryPart
	end
end
local function assign(player)
	local p = profiles[player]
	for i = 1, 4 do
		if not owners[i] then
			p.plot = i
			owners[i] = player
			p.display = Instance.new("Folder")
			p.display.Name = "Display" .. i
			p.display.Parent = plots
			plot(player)
			break
		end
	end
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
		local target = torso:FindFirstChild("Grip" .. side)
		if control then
			control:Destroy()
		end
		if target then
			target:Destroy()
		end
	end
	local hand = char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm")
	if profiles[player].anchor and hand then
		for _, side in { "Right", "Left" } do
			local upper = char:FindFirstChild(side .. "UpperArm")
			if upper then
				local target = Instance.new("Attachment")
				target.Name = "Grip" .. side
				target.Position = if side == "Right"
					then Vector3.new(0.78, 0.32, -1.15)
					else Vector3.new(0.26, 0.43, -2.1)
				target.Parent = torso
				local control = Instance.new("IKControl")
				control.Name = target.Name
				control.Type = Enum.IKControlType.Position
				control.ChainRoot = upper
				control.EndEffector = char[side .. "Hand"]
				control.Target = target
				control.SmoothTime = 0.12
				control.Parent = hum
			end
		end
		lens(
			char,
			torso.CFrame * CFrame.new(0.71, 0.8, -1.9) * CFrame.Angles(0, math.pi / 2, 0),
			profiles[player].data.level,
			torso
		)
		return
	end
	lens(
		char,
		torso.CFrame * CFrame.new(0, 0, 0.94) * CFrame.Angles(0, 0, 0.8),
		profiles[player].data.level,
		torso
	)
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
	if hum and hum.Health > 0 and root and (root.Position - Vector3.new(0, 4, 32)).Magnitude < 95 then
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
	elapsed = 0
	for player, p in profiles do
		Platform.step(player, p, active(player), equip)
	end
end)
local function train(player)
	local p = profiles[player]
	if not p or p.anchor or os.clock() < p.train or not active(player) then
		return
	end
	p.train = os.clock() + 0.55
	send(player, Progress.train(p.data))
end
for _, prompt in world.LaunchDeck:GetDescendants() do
	if prompt:IsA("ProximityPrompt") then
		prompt.Triggered:Connect(function(player)
			local root = active(player)
			if not root or (root.Position - prompt.Parent.Position).Magnitude > 13 then
				return
			end
			if prompt.Name == "Practice" then
				train(player)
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
		train(player)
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
