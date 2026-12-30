-- Solo Studio server fixture, while the actual player is away from training.
local g = workspace.Starfall.Gardens
local s = game.ServerScriptService.Starfall
local training = require(s.Training)
local progress = require(s.Progress)
local fixtures = {}
local function send() end
assert(game:GetService("RunService"):IsStudio() and #game.Players:GetPlayers() <= 1, "Solo Studio only")
local sample = progress.new()
for _ = 1, 100 do
	progress.train(sample)
end
assert(sample.trainingPoints == 2000 and sample.range == 516, "Points must continue beyond range cap")
local ok, err = pcall(function()
	for i = 1, 4 do
		local lot = g["Lot" .. i]
		local m = g["Training" .. i]
		assert(not m:GetAttribute("Active"), "Exit training first")
		local char = Instance.new("Model")
		local hum = Instance.new("Humanoid")
		hum.Parent = char
		local player = { UserId = -100 - i, Character = char }
		local p = { plot = i, data = progress.new() }
		table.insert(fixtures, { player = player, p = p, owner = lot:GetAttribute("OwnerId"), lot = lot, m = m })
		lot:SetAttribute("OwnerId", player.UserId)
		for _, name in { "HumanoidRootPart", "Head" } do
			local part = Instance.new("Part")
			part.Name = name
			part.Position = m.Circle.Position + Vector3.yAxis * (if name == "Head" then 4.5 else 3)
			part.Parent = char
		end
	end
	task.wait()
	for _, f in fixtures do
		training.step(f.player, f.p, 0.05, send)
		assert(f.m:GetAttribute("Active"), "Ring inactive")
		f.ray = (f.m.Dummy.Bullseye.Position - f.player.Character.Head.Position).Unit
	end
	task.wait(0.7)
	for i, f in fixtures do
		assert(not training.shoot(fixtures[i % 4 + 1].player, f.p, f.ray, send), "Foreign owner accepted")
		assert(training.step(f.player, f.p, 0.05, send), "Expected hit")
		assert(not training.shoot(f.player, f.p, f.ray, send), "Duplicate hit")
		assert(f.p.data.range == 96, "Incorrect progression")
	end
	task.wait(0.7)
	local first = fixtures[1]
	assert(training.step(first.player, first.p, 0.05, send), "Second valid shot failed")
	for i, f in fixtures do
		assert(f.m:GetAttribute("Hits") == (if i == 1 then 2 else 1), "Shared hit count")
		f.player.Character.HumanoidRootPart.Position += Vector3.xAxis * 12
		training.step(f.player, f.p, 0.05, send)
		assert(not f.m:GetAttribute("Active"), "Training did not stop")
	end
end)
for _, f in fixtures do
	f.player.Character:Destroy()
	f.lot:SetAttribute("OwnerId", f.owner)
end
assert(ok, err)
return "Four simultaneous station fixtures passed"
