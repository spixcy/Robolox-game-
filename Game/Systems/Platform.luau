local R = game.ReplicatedStorage.Starfall
local Rules = require(R.Rules)
local Platform = {}
function Platform.inside(pos)
	return math.abs(pos.X) <= 29 and pos.Z <= 6 and pos.Z >= -1 and pos.Y >= 3 and pos.Y < 17
end
function Platform.leave(player, p)
	local root = p.anchor
	if not root then
		return
	end
	p.anchor = nil
	p.armed = false
	p.unlock = os.clock() + 0.6
	if root.Parent then
		root.CFrame = CFrame.new(root.Position.X, 6.7, 12)
		root.AssemblyLinearVelocity = Vector3.zero
		root.Anchored = false
	end
	if p.humanoid and p.humanoid.Parent then
		p.humanoid.AutoRotate = p.rotate
		p.humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, p.jump)
	end
	R.Menu:FireClient(player, "Exit")
end
function Platform.step(player, p, root, equip)
	if p.anchor then
		if root ~= p.anchor or not Platform.inside(root.Position) then
			Platform.leave(player, p)
		end
		return
	end
	if not root or not p.ready then
		return
	end
	local pos = root.Position
	if pos.Z > 7 and os.clock() > (p.unlock or 0) then
		p.armed = true
	end
	if not p.armed or not Platform.inside(pos) then
		return
	end
	local hum = root.Parent:FindFirstChildOfClass("Humanoid")
	if not hum then
		return
	end
	p.anchor = root
	p.humanoid = hum
	p.rotate = hum.AutoRotate
	p.jump = hum:GetStateEnabled(Enum.HumanoidStateType.Jumping)
	hum.AutoRotate = false
	hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
	root.AssemblyLinearVelocity = Vector3.zero
	root.Anchored = true
	root.CFrame = CFrame.new(pos.X, 6.55, 3.7)
	p.fire = os.clock() + Rules.readyTime
	equip(player)
	R.Menu:FireClient(player, "Scope")
end
return Platform
