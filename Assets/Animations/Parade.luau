local RunService = game:GetService("RunService")
local R = script.Parent
local Rules = require(R.Rules)
local spirit = require(R.Spirit)
local C, A = CFrame.new, CFrame.Angles
local faceRight = A(0, -math.pi / 2, 0)
local sides = { -1, 1 }
local pivotHeight = 2.05

-- Keep the silhouette and contrasting outfit at any scale. Below about
-- 40 pixels the facial details and trims occupy less than two pixels each.
local silhouette = {
	Hem = true,
	Belt = true,
	Tunic = true,
	Collar = true,
	Neck = true,
	Hair = true,
	Bob = true,
	Face = true,
	Eye = true,
	Sleeve = true,
	Glove = true,
	Trouser = true,
	Boot = true,
	Sole = true,
	Helm = true,
	Cap = true,
	Topknot = true,
	Beret = true,
	Wrap = true,
	["Wide brim"] = true,
	["Flight cap"] = true,
	Trilby = true,
	Bun = true,
	Cape = true,
	Satchel = true,
	Ponytail = true,
}

local function register(groups, joint, part, rest)
	groups[joint] = groups[joint] or {}
	groups[joint][part] = rest
end

-- Each group keeps its rest transform relative to its own joint. The same
-- flat parts can be used as a static portrait or welded garden assembly.
local function makeRig(id)
	local m = spirit(id)
	local groups, compact = {}, {}
	local detail = Instance.new("Folder")
	detail.Name = "Detail"
	local standIn = m:GetAttribute("StandIn")
	for _, part in m:GetChildren() do
		if part:IsA("BasePart") then
			local key = part:GetAttribute("Joint") or "Body"
			local rest = C(0, pivotHeight, 0) * part.CFrame
			register(groups, key, part, rest)
			if not standIn or silhouette[part.Name] then
				register(compact, key, part, rest)
			else
				part.CastShadow = false
				part.Parent = detail
			end
		end
	end
	return { model = m, groups = groups, compact = compact, detail = detail }
end

local function sparkle(parent, position, hero)
	local anchor = Instance.new("Part")
	anchor.Name = "CatchSparkle"
	anchor.Anchored = true
	anchor.CanCollide, anchor.CanTouch, anchor.CanQuery = false, false, false
	anchor.Size = Vector3.new(0.4, 1.8, 0.4)
	anchor.Position = position
	anchor.Transparency = 1
	local stars = Instance.new("ParticleEmitter")
	stars.Rate = 0
	stars.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	stars.Color = ColorSequence.new(Color3.fromHex("fff1ad"), Color3.fromHex(Rules.heroes[hero][4]))
	stars.Size = NumberSequence.new(1.15, 0)
	stars.LightEmission = 0.9
	stars.Lifetime = NumberRange.new(0.22, 0.45)
	stars.Speed = NumberRange.new(4, 10)
	stars.SpreadAngle = Vector2.new(180, 180)
	stars.Parent = anchor
	anchor.Parent = parent
	stars:Emit(24)
	game:GetService("Debris"):AddItem(anchor, 0.5)
end

local function append(parts, frames, group, transform)
	if group then
		for part, rest in group do
			local index = #parts + 1
			parts[index] = part
			frames[index] = transform * rest
		end
	end
end

local function walk(parts, frames, groups, position)
	-- Phase follows distance so the planted foot stays still at every speed.
	local stride = 4.2
	local phase = (position.X / stride) % 1
	local swing = math.cos(2 * math.pi * phase)
	local dip = 0.19 * swing * swing
	local floor = C(position - Vector3.yAxis * 3) * faceRight
	local body = floor * C(0, -dip, 0) * A(0, -0.43 + 0.055 * swing, 0)
	append(parts, frames, groups.Body, body)
	append(parts, frames, groups.Head, body * A(0, -0.44, 0))
	for _, side in sides do
		local cycle = (phase + (side == 1 and 0 or 0.5)) % 1
		local travel = 1 - 4 * cycle
		local lift = 0
		if cycle > 0.5 then
			travel = math.cos(2 * math.pi * cycle)
			lift = -0.32 * math.sin(2 * math.pi * cycle)
		end
		local advance = travel * stride / 4
		local vertical = 2.05 - dip - lift
		-- Solve two equal 1.07 stud segments, with knees bending forward.
		local bend = math.acos(math.min(1, math.sqrt(advance * advance + vertical * vertical) / 2.14))
		local reach = math.atan2(advance, vertical)
		local x = side * 0.39
		local hip = floor * C(x, 2.45 - dip, 0)
		local ankle = floor * C(x, 0.4 + lift, -advance)
		local shoulder = side * 1.06
		local arm = body * C(shoulder, 3.77, 0) * A(-0.47 * travel, 0, 0) * C(-shoulder, -3.77, 0)
		append(parts, frames, groups["Arm" .. side], arm)
		append(parts, frames, groups["Thigh" .. side], hip * A(reach + bend, 0, 0) * C(-x, -2.45, 0))
		append(parts, frames, groups["Shin" .. side], ankle * A(reach - bend, 0, 0) * C(-x, -0.4, 0))
		append(parts, frames, groups["Foot" .. side], ankle * C(-x, -0.4, 0))
	end
end

return function()
	local folder = Instance.new("Folder")
	folder.Name = "Parade"
	folder.Parent = workspace
	local rigs, active, models = {}, {}, {}
	for lane in Rules.depth do
		rigs[lane] = {}
	end
	local parts, frames = {}, {}
	local update = RunService.PreRender:Connect(function()
		local camera = workspace.CurrentCamera
		if not camera then
			return
		end
		local size = camera.ViewportSize
		local focal = size.Y / (2 * math.tan(math.rad(camera.FieldOfView) / 2))
		local now = workspace:GetServerTimeNow()
		table.clear(parts)
		table.clear(frames)
		for lane, pool in rigs do
			local sample = Rules.sample(lane, now, Rules.captured)
			-- Include a four-stud margin for hats, capes and partly visible rigs.
			local point = camera:WorldToViewportPoint(sample.position)
			local scale = focal / math.max(0.1, point.Z)
			local margin = 4 * scale
			local shown = sample.visible
				and point.Z > 0
				and point.X >= -margin
				and point.X <= size.X + margin
				and point.Y >= -margin
				and point.Y <= size.Y + margin
			local previous = active[lane]
			if previous and (not shown or previous.crossing ~= sample.crossing) then
				if Rules.captured[lane] == previous.crossing then
					sparkle(folder, previous.position, previous.hero)
				end
				models[lane].Parent = nil
				models[lane], active[lane] = nil, nil
			end
			if shown then
				local id = sample.hero
				local rig = pool[id]
				if not rig then
					rig = makeRig(id)
					pool[id] = rig
				end
				-- Hysteresis avoids swapping groups on every frame near a threshold.
				local detailed = 6 * scale >= (rig.detail.Parent and 36 or 42)
				local owner = if detailed then rig.model else nil
				if rig.detail.Parent ~= owner then
					rig.detail.Parent = owner
				end
				if not active[lane] then
					rig.model:SetAttribute("Lane", lane)
					rig.model:SetAttribute("Crossing", sample.crossing)
					rig.model:SetAttribute("HeroId", id)
					rig.model.Parent = folder
					models[lane] = rig.model
				end
				walk(parts, frames, detailed and rig.groups or rig.compact, sample.position)
				active[lane] = sample
			end
		end
		if #parts > 0 then
			workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
		end
	end)
	folder.Destroying:Once(function()
		update:Disconnect()
		for _, pool in rigs do
			for _, rig in pool do
				if not rig.detail.Parent then
					rig.detail:Destroy()
				end
				if not rig.model.Parent then
					rig.model:Destroy()
				end
			end
		end
	end)
	return models
end
