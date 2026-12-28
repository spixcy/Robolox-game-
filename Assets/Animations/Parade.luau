local R = game.ReplicatedStorage.Starfall
local Rules = require(R.Rules)
local spirit = require(R.Spirit)
return function()
	local models = {}
	local limbs = {}
	local folder = Instance.new("Folder")
	folder.Name = "Parade"
	folder.Parent = workspace
	for id in Rules.depth do
		local model = spirit(Rules.hero(id))
		models[id] = model
		limbs[id] = {}
		for _, p in model:GetChildren() do
			if p.Name == "Boot" or p.Name == "Sock" or p.Name == "Ribbon" then
				limbs[id][p] = p.CFrame
			end
		end
	end
	game:GetService("RunService").RenderStepped:Connect(function()
		local now = workspace:GetServerTimeNow()
		for id, m in models do
			if (R:GetAttribute("Return" .. id) or 0) > now then
				m.Parent = nil
			else
				local pos = Rules.position(id, now)
				local speed = math.clamp((Rules.position(id, now + 0.08).X - pos.X) * 2, -1, 1)
				local cf = CFrame.new(pos)
					* CFrame.Angles(0, math.pi + speed * 0.52, 0.05 * math.sin(now * 4 + id))
				m:PivotTo(cf)
				for limb, rest in limbs[id] do
					local step = math.sin(now * 8 + id) * math.sign(rest.X)
					limb.CFrame = cf * rest * CFrame.Angles(step * (0.09 + 0.5 * math.abs(speed)), 0, 0)
				end
				if not m.Parent then
					m.Parent = folder
				end
			end
		end
	end)
	return models
end
