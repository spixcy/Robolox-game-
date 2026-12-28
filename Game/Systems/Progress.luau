local Rules = require(game.ReplicatedStorage.Starfall.Rules)
local Progress = {}
function Progress.new()
	return {
		schema = 1,
		cash = 0,
		gems = 0,
		level = 1,
		range = 76,
		capacity = 6,
		counts = table.create(8, 0),
		sizes = table.create(8, 1),
		levels = table.create(8, 0),
		attempts = 0,
		muted = false,
		sensitivity = 1,
		slots = {},
		shots = 0,
		auto = true,
	}
end
function Progress.train(p)
	if p.range >= 236 then
		return "Range mastered"
	end
	p.range += 20
	return "Range  +20  •  " .. p.range .. " studs"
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
		return "Remove a spirit to free a stand"
	end
	p.auto = false
	return "Garden updated"
end
function Progress.expand(p)
	if p.capacity >= 8 then
		return "All stands unlocked"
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
	return "Stand unlocked"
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
