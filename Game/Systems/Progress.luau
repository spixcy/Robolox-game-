local Rules = require(game.ReplicatedStorage.Starfall.Rules)
local Progress = {}
function Progress.new()
	return {
		schema = 1,
		cash = 0,
		gems = 0,
		level = 1,
		range = 76,
		trainingPoints = 0,
		capacity = 6,
		counts = table.create(8, 0),
		sizes = table.create(8, 1),
		levels = table.create(8, 0),
		attempts = 0,
		muted = false,
		sensitivity = 1,
		musicVolume = 1,
		sfxVolume = 1,
		perfMode = false,
		showOthers = true,
		showMine = true,
		normalSize = false,
		trainingAnim = true,
		slots = {},
		shots = 0,
		auto = true,
	}
end
function Progress.train(p)
	local before = Rules.trainingRank(p.trainingPoints)
	p.trainingPoints += Rules.pointsPerHit
	p.range = math.min(236, p.range + 20)
	local rank = Rules.trainingRank(p.trainingPoints)
	if rank > before then
		return "RANK UP  •  " .. rank
	end
	return nil
end
function Progress.buy(p)
	local cost = Rules.cost[p.level]
	if not cost then
		return "Gear mastered"
	end
	if p.cash < cost then
		return "Earn " .. (cost - p.cash) .. " more coins"
	end
	p.cash -= cost
	p.level += 1
	return Rules.gear[p.level] .. " equipped!"
end
function Progress.slot(p, id)
	if type(id) ~= "number" or not p.counts[id] or p.counts[id] == 0 then
		return "Catch this spirit first"
	end
	local i = table.find(p.slots, id)
	if i then
		table.remove(p.slots, i)
	elseif #p.slots < p.capacity then
		table.insert(p.slots, id)
	else
		return "Remove a spirit to make room"
	end
	p.auto = false
	return "Garden updated"
end
function Progress.expand(p)
	if p.capacity >= 8 then
		return "Garden at maximum capacity"
	end
	local price = (p.capacity - 5) * 3
	if p.gems < price then
		return "Collect " .. price .. " gems first"
	end
	p.gems -= price
	p.capacity += 1
	if p.auto then
		Rules.best(p)
	end
	return "Garden capacity increased"
end
function Progress.upgrade(p, id)
	if type(id) ~= "number" or not p.counts[id] or p.counts[id] == 0 then
		return "Catch this spirit first"
	end
	local price = 40 * (p.levels[id] + 1)
	if p.cash < price then
		return "Need " .. price .. " coins"
	end
	p.cash -= price
	p.levels[id] += 1
	if p.auto then
		Rules.best(p)
	end
	return "Spirit upgraded"
end
function Progress.catch(p, id, roll)
	local hero = Rules.hero(id)
	local reward = math.floor(Rules.depth[id] / 3) * p.level
	local size = if not roll or roll > 0.24 then 1 elseif roll > 0.06 then 2 elseif roll > 0.01 then 3 else 4
	p.sizes[hero] = math.max(p.sizes[hero], size)
	p.gems += 1
	p.cash += reward
	p.counts[hero] += 1
	p.shots += 1
	if p.auto then
		Rules.best(p)
	end
	return hero, reward, size
end
return Progress
