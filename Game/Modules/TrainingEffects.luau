-- Client cosmetics for the hinged straw target. The server owns the hit clock.
local RunService = game:GetService("RunService")
local headParts = { Head = true, Stitch = true, Brim = true, Crown = true, Band = true }
local ready = Color3.fromHex("ff0814")
local active = Color3.fromHex("ff1024")
local flash = Color3.fromHex("fff5c6")

local started = false

local function bind(station, index)
	local dummy = station:WaitForChild("Dummy")
	local circle = station:WaitForChild("Circle")
	local post = dummy:WaitForChild("Post")
	local bull = dummy:WaitForChild("Bullseye")
	local hinge = CFrame.new(dummy:WaitForChild("Trim").Position) * CFrame.Angles(0, math.pi, 0)
	local neck = CFrame.new(dummy:WaitForChild("Scarf").Position - hinge.Position)
	local parts, rest, head, frames, dashes = {}, {}, {}, {}, {}
	local center = CFrame.new(circle.Position)
	local original = bull.Color
	-- Leave the server's collider exactly where it is, even during knockdown.
	local wood = post:Clone()
	wood.Name = "SwingPost"
	wood.CanCollide = false
	wood.CanQuery = false
	wood.Parent = dummy
	post.LocalTransparencyModifier = 1
	for _, part in dummy:GetChildren() do
		if part:IsA("BasePart") and part ~= post and part.Name ~= "Foot" and part.Name ~= "Trim" then
			table.insert(parts, part)
			head[#parts] = headParts[part.Name]
			rest[#parts] = (if head[#parts] then hinge * neck else hinge):ToObjectSpace(part.CFrame)
		end
	end
	-- The server still checks the fixed radius. Only the decorative dashes rotate.
	local bodyCount = #parts
	for _, part in station:GetChildren() do
		if part.Name == "Dash" then
			table.insert(parts, part)
			rest[#parts] = center:ToObjectSpace(part.CFrame)
			dashes[#parts] = part.Size
		end
	end
	local blend, elapsed = 0, 0
	return function(now, dt, camera)
		if not dummy:IsDescendantOf(workspace) or not circle.Parent then
			return false
		end
		local distance = (camera - circle.Position).Magnitude
		elapsed += dt
		if distance > 180 or elapsed < (if distance > 55 then 1 / 24 else 1 / 60) then
			return true
		end
		local target = if station:GetAttribute("Active") then 1 else 0
		blend += (target - blend) * (1 - math.exp(-elapsed * 9))
		elapsed = 0
		local t = now + index * 0.65
		local pulse = 0.5 + 0.5 * math.sin(t * 3.8)
		local wave = 4 * blend * (1 - blend)
		local tint = ready:Lerp(active, blend):Lerp(flash, wave * 0.46)
		circle.Color = tint
		circle.Transparency = 1 - blend * 0.055 - wave * 0.16
		-- Reduce epoch seconds before CFrame converts the angle to single precision.
		local orbit = center * CFrame.Angles(0, (t * 0.64) % (2 * math.pi), 0)
		for i, size in dashes do
			local dash = parts[i]
			frames[i] = orbit * rest[i]
			dash.Color = tint
			dash.Size = size * (0.91 + 0.045 * pulse + blend * 0.06 + wave * 0.12)
		end

		-- Sample each animation from its rest pose so hits cannot stack or drift.
		local age = math.max(0, now - (station:GetAttribute("ShotTime") or 0))
		local kick = if age < 0.65 then math.sin(age * 19) * math.exp(-age * 7) else 0
		local pitch = kick * 0.30 + math.sin(t * 2.1) * 0.012
		local sway = math.sin(t * 1.6) * 0.022 + kick * 0.08
		local body = hinge * CFrame.Angles(pitch, 0, sway)
		local hat = body * neck * CFrame.Angles(kick * 0.13, math.sin(t * 1.3) * 0.065, -sway * 0.6)
		for i = 1, bodyCount do
			frames[i] = (if head[i] then hat else body) * rest[i]
		end
		workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
		bull.Color = original:Lerp(flash, math.max(0, 1 - age / 0.28))
		return true
	end
end

return function()
	if started then
		return
	end
	started = true
	local gardens = workspace:WaitForChild("Starfall"):WaitForChild("Gardens")
	local updates = {}
	local function register(model)
		local index = tonumber(model.Name:match("^Training(%d+)$") or "")
		if index and not updates[model] then
			updates[model] = bind(model, index)
		end
	end
	gardens.ChildAdded:Connect(register)
	for _, model in gardens:GetChildren() do
		task.spawn(register, model)
	end
	RunService.Heartbeat:Connect(function(dt)
		local now = workspace:GetServerTimeNow()
		local camera = workspace.CurrentCamera
		if not camera then
			return
		end
		for model, update in updates do
			if not update(now, dt, camera.CFrame.Position) then
				updates[model] = nil
			end
		end
	end)
end
