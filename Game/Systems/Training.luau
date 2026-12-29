local Players = game:GetService("Players")
local Progress = require(script.Parent.Progress)
local gardens = workspace.Starfall.Gardens
local Training = {}
local variants = {
	Straw = { level = 1, interval = 0.60, range = 16, reward = Progress.train },
}
local stations = {}

local function updateTitle(station)
	local model = station.model
	if model:GetAttribute("Active") then
		station.title.Text = "HITS   " .. model:GetAttribute("Hits")
	else
		station.title.Text = station.idle
	end
end

local function reset(station)
	station.model:SetAttribute("Hits", 0)
	updateTitle(station)
end

for _, model in gardens:GetChildren() do
	local id = tonumber(model.Name:match("^Training(%d+)$") or "")
	if not id then
		continue
	end
	local lot = gardens["Lot" .. id]
	local dummy = model.Dummy
	local target = dummy.Bullseye
	local title = target.Tag.Title
	local config = variants[model:GetAttribute("Variant")]
	local station = {
		id = id,
		model = model,
		lot = lot,
		circle = model.Circle,
		target = target,
		title = title,
		idle = title.Text,
		config = config,
		faces = { [dummy.Rim] = true, [dummy.Target] = true, [dummy.Ring] = true, [target] = true },
	}
	stations[id] = station
	model:SetAttribute("Interval", config.interval)
	local function ownerChanged()
		model:SetAttribute("Active", false)
		model:SetAttribute("ShotTime", 0)
		reset(station)
	end
	ownerChanged()
	lot:GetAttributeChangedSignal("OwnerId"):Connect(ownerChanged)
end

local function resolve(player, p)
	local station = stations[p.plot]
	if not station or station.lot:GetAttribute("OwnerId") ~= player.UserId then
		return
	end
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if p.anchor or not root or root.Anchored or not hum or hum.Health <= 0 or hum.Sit then
		return
	end
	return station, root
end

local function inside(station, root)
	local delta = root.Position - station.circle.Position
	local radius = station.circle.Size.Y * 0.5
	return delta.Y > 0 and delta.Y <= 5 and delta.X ^ 2 + delta.Z ^ 2 <= radius ^ 2
end

function Training.guide(player, p, send)
	local station, root = resolve(player, p)
	if not station then
		send(player, "Training needs an assigned garden and a standing avatar")
		return
	end
	if os.clock() < (p.nextTravel or 0) then
		return
	end
	p.nextTravel = os.clock() + 1
	local pos = station.circle.Position + Vector3.new(0, 3.4, 0)
	root.AssemblyLinearVelocity = Vector3.zero
	root.CFrame = CFrame.lookAt(pos, pos - Vector3.zAxis)
end

local function stop(player, p)
	local station = p.training
	p.training = nil
	if station.lot:GetAttribute("OwnerId") == player.UserId then
		station.model:SetAttribute("Active", false)
		updateTitle(station)
	end
end

function Training.leave(player, p, _send)
	if not p.training then
		return
	end
	local station, root = resolve(player, p)
	if station == p.training and inside(station, root) then
		local radius = station.circle.Size.Y * 0.5
		root.AssemblyLinearVelocity = Vector3.zero
		root.CFrame = CFrame.new(station.circle.Position + Vector3.new(0, 3.4, radius + 2))
	end
	stop(player, p)
end

function Training.step(player, p, _dt, send)
	local station, root = resolve(player, p)
	if station and not inside(station, root) then
		station = nil
	end
	if station == p.training then
		if station and workspace:GetServerTimeNow() >= (p.nextTrainingShot or 0) then
			local head = root.Parent:FindFirstChild("Head")
			if head then
				local target = station.target.Position
				local pos = root.Position
				if
					root.AssemblyLinearVelocity.Magnitude < 1
					and root.CFrame.LookVector:Dot((Vector3.new(target.X, pos.Y, target.Z) - pos).Unit) < 0.998
				then
					root.CFrame = CFrame.lookAt(pos, Vector3.new(target.X, pos.Y, target.Z))
				end
				return Training.shoot(player, p, (target - head.Position).Unit, send)
			end
		end
		return
	end
	if p.training then
		stop(player, p)
	end
	if not station then
		p.trainingLocked = nil
		return
	end
	if p.data.level < station.config.level then
		if not p.trainingLocked then
			send(player, "Requires gear tier " .. station.config.level)
		end
		p.trainingLocked = true
		return
	end
	p.training = station
	p.nextTrainingShot = workspace:GetServerTimeNow() + station.config.interval
	station.model:SetAttribute("Active", true)
	updateTitle(station)
end

local function hitsFace(station, origin, ray)
	-- Other visitors cannot obstruct a private lesson. Solid scenery still blocks a shot.
	local avatars = {}
	for _, visitor in Players:GetPlayers() do
		if visitor.Character then
			table.insert(avatars, visitor.Character)
		end
	end
	local params = RaycastParams.new()
	params.ExcludeInstances = avatars
	local hit = workspace:Raycast(origin, ray * station.config.range, params)
	return hit and station.faces[hit.Instance]
end

function Training.shoot(player, p, ray, send)
	local station, root = resolve(player, p)
	if not station or station ~= p.training or not inside(station, root) then
		return false
	end
	if typeof(ray) ~= "Vector3" or not (math.abs(ray.Magnitude - 1) < 0.001) then
		return false
	end
	local head = root.Parent:FindFirstChild("Head")
	if not head or (head.Position - root.Position).Magnitude > 5 then
		return false
	end
	local model, config = station.model, station.config
	local now = workspace:GetServerTimeNow()
	if p.data.level < config.level or now < (p.nextTrainingShot or 0) then
		return false
	end
	p.nextTrainingShot = now + config.interval
	if not hitsFace(station, head.Position, ray) then
		send(player, "Miss • aim for the target")
		return false
	end
	local hits = model:GetAttribute("Hits") + 1
	model:SetAttribute("Hits", hits)
	model:SetAttribute("ShotTime", now)
	station.target.Impact:Emit(13)
	updateTitle(station)
	send(player, config.reward(p.data))
	return true
end
return Training
