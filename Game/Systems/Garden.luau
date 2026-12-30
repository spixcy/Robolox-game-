local R = game.ReplicatedStorage.Starfall
local Rules = require(R.Rules)
local spirit = require(R.Spirit)
local plots = workspace.Starfall.Gardens
local Garden = {}
local random = Random.new()
local edge, separation = 4.5, 7
local up = Vector3.yAxis
local obstacles = OverlapParams.new()
obstacles.FilterType = Enum.RaycastFilterType.Include
obstacles.FilterDescendantsInstances = { workspace.Starfall }
obstacles.RespectCanCollide = true
obstacles.MaxParts = 1

local function ownedLot(player, p)
	local lot = p.plot and plots:FindFirstChild("Lot" .. p.plot)
	if lot and lot:GetAttribute("OwnerId") == player.UserId then
		return lot
	end
	return nil
end

local function clear(p, id, point)
	for other, unit in p.units do
		if other ~= id and (point - unit.point).Magnitude < separation then
			return false
		end
	end
	return true
end

-- A single swept box checks a complete straight walk against the static scenery.
local function ground(p, id, point, start)
	local lot = p.lot
	local offset = point - lot.Position
	if
		not (
			math.abs(offset.X) <= lot.Size.X / 2 - edge
			and math.abs(offset.Z) <= lot.Size.Z / 2 - edge
			and math.abs(offset.Y - lot.Size.Y / 2) < 0.35
		)
	then
		return
	end
	local hit = workspace:Raycast(point + up * 3, -up * 6, p.floorRay)
	if not hit or hit.Instance ~= lot or not clear(p, id, hit.Position) then
		return
	end
	local finish = hit.Position
	local length = start and (finish - start).Magnitude or 0
	local path = if length > 0.01 then CFrame.lookAt((finish + start) / 2, finish) else CFrame.new(finish)
	local box = Vector3.new(separation, 6.5, separation + length)
	if #workspace:GetPartBoundsInBox(path + up * 3.42, box, obstacles) == 0 then
		return finish
	end
	return nil
end

local function pose(unit, bounce)
	unit.model.PrimaryPart.CFrame = CFrame.new(unit.point + up * (unit.lift + bounce)) * CFrame.Angles(0, unit.yaw, 0)
end

local function spawnUnit(p, id, point, yaw)
	local model = spirit(id)
	local size = p.data.sizes[id]
	model:ScaleTo(0.72 + 0.045 * (size - 1))
	model:SetAttribute("SpiritId", id)
	local center, bounds = model:GetBoundingBox()
	local unit = {
		model = model,
		point = point,
		yaw = yaw,
		size = size,
		lift = model.PrimaryPart.Position.Y - center.Y + bounds.Y / 2,
		pause = random:NextNumber(2, 5),
	}
	-- Move only the anchored root. All robe details follow as one assembly.
	for _, part in model:GetChildren() do
		if part:IsA("BasePart") and part ~= model.PrimaryPart then
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = model.PrimaryPart
			weld.Part1 = part
			weld.Parent = part
			part.Anchored = false
		end
	end
	local label = p.lot.Tag:Clone()
	label.Adornee = model.PrimaryPart
	label.MaxDistance = 36
	label.Size = UDim2.fromOffset(140, 24)
	label.StudsOffset = up * (bounds.Y - unit.lift + 0.8)
	label.StudsOffsetWorldSpace = Vector3.zero
	label.Title.TextColor3 = Color3.fromHex(Rules.colors[id])
	label.Parent = model.PrimaryPart
	unit.title = label.Title
	model:PivotTo(CFrame.new(point + up * unit.lift) * CFrame.Angles(0, yaw, 0))
	model.Parent = p.display
	p.units[id] = unit
	local relative = point - p.lot.Position
	p.data.positions[tostring(id)] = { x = relative.X, z = relative.Z, yaw = yaw }
	return unit
end

local function restore(p, id)
	local lot = p.lot
	local center = lot.Position + up * lot.Size.Y / 2
	local saved = p.data.positions[tostring(id)]
	if saved then
		local point = ground(p, id, center + Vector3.new(saved.x, 0, saved.z))
		if point then
			return spawnUnit(p, id, point, saved.yaw)
		end
	end
	-- Auto-equip chooses free ground continuously, including on legacy saves.
	for _ = 1, 64 do
		local x = random:NextNumber(-1, 1) * (lot.Size.X / 2 - edge)
		local z = random:NextNumber(-1, 1) * (lot.Size.Z / 2 - edge)
		local point = ground(p, id, center + Vector3.new(x, 0, z))
		if point then
			return spawnUnit(p, id, point, random:NextNumber(-0.65, 0.65))
		end
	end
	return nil
end

function Garden.refresh(player, p)
	local lot = ownedLot(player, p)
	if not lot then
		return
	end
	if p.lot ~= lot then
		p.lot = lot
		p.units = {}
		p.floorRay = RaycastParams.new()
		p.floorRay.FilterType = Enum.RaycastFilterType.Include
		p.floorRay.FilterDescendantsInstances = { lot }
		p.data.positions = p.data.positions or {}
	end
	lot.Tag.Title.Text = player.DisplayName .. "   •   +" .. Rules.rate(p.data) .. "/s"
	for id, unit in p.units do
		if not table.find(p.data.slots, id) or unit.size ~= p.data.sizes[id] then
			unit.model:Destroy()
			p.units[id] = nil
		end
	end
	for _, id in p.data.slots do
		local unit = p.units[id] or restore(p, id)
		if unit then
			unit.title.Text = Rules.heroes[id][1] .. "  +" .. Rules.earn(p.data, id) .. "/s"
		end
	end
end

function Garden.place(player, p, arg)
	if not ownedLot(player, p) or not p.units then
		return "Wait for your garden"
	end
	if
		type(arg) ~= "table"
		or typeof(arg.position) ~= "Vector3"
		or type(arg.id) ~= "number"
		or type(arg.yaw) ~= "number"
		or not (math.abs(arg.yaw) <= 10000)
	then
		return "Choose a point in your garden"
	end
	local data, id = p.data, arg.id
	if not data.counts[id] or data.counts[id] < 1 then
		return "Catch this character first"
	end
	local equipped = table.find(data.slots, id)
	if not equipped and #data.slots >= data.capacity then
		return "Remove a character or expand your garden"
	end
	local point = ground(p, id, arg.position)
	if not point then
		return "Choose open ground inside your garden"
	end
	if not equipped then
		table.insert(data.slots, id)
	end
	data.auto = false
	if p.units[id] then
		p.units[id].model:Destroy()
	end
	spawnUnit(p, id, point, arg.yaw)
	Garden.refresh(player, p)
	return "Spirit placed"
end

function Garden.step(p, dt)
	if not p.units then
		return
	end
	for id, unit in p.units do
		if unit.pause > 0 then
			unit.pause -= dt
			continue
		end
		if not unit.goal then
			local angle = random:NextNumber(-math.pi, math.pi)
			local offset = Vector3.new(math.sin(angle), 0, math.cos(angle)) * random:NextNumber(3, 10)
			unit.goal = ground(p, id, unit.point + offset, unit.point)
			if not unit.goal then
				unit.pause = random:NextNumber(0.3, 1.1)
				continue
			end
			unit.travel = 0
			unit.speed = random:NextNumber(2.4, 4)
		end
		local delta = unit.goal - unit.point
		local distance = math.min(dt * unit.speed, delta.Magnitude, 0.35)
		local nextPoint = unit.point + delta.Unit * distance
		if delta.Magnitude < 0.05 or not clear(p, id, nextPoint) then
			unit.goal = nil
			unit.pause = random:NextNumber(1.4, 4.2)
			pose(unit, 0)
			continue
		end
		local turn = math.atan2(-delta.X, -delta.Z) - unit.yaw
		unit.yaw += math.atan2(math.sin(turn), math.cos(turn)) * math.min(1, dt * 9)
		unit.point = nextPoint
		unit.travel += distance
		pose(unit, math.abs(math.sin(unit.travel * 2.6)) * 0.15)
	end
end

return Garden
