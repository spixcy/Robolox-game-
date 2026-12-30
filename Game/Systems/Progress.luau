local Rules = require(game.ReplicatedStorage.Starfall.Rules)
-- Older servers must not load a garden containing IDs beyond their own roster.
local Progress = { schema = 3 }
function Progress.new()
	return {
		schema = Progress.schema,
		cash = 0,
		gems = 0,
		level = 1,
		range = Rules.biomes.startRange,
		trainingPoints = 0,
		capacity = 6,
		counts = table.create(#Rules.heroes, 0),
		sizes = table.create(#Rules.heroes, 1),
		levels = table.create(#Rules.heroes, 0),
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

-- ProfileStore reconciles string keys only. Extend the numeric arrays in place,
-- preserving the IDs referenced by existing slots and saved garden positions.
function Progress.migrate(p)
	for id in ipairs(Rules.heroes) do
		p.counts[id] = p.counts[id] or 0
		p.sizes[id] = p.sizes[id] or 1
		p.levels[id] = p.levels[id] or 0
	end
	p.schema = Progress.schema
end

function Progress.train(p)
	local before = Rules.trainingRank(p.trainingPoints)
	p.trainingPoints += Rules.pointsPerHit
	p.range = math.min(Rules.biomes.maxRange, p.range + Rules.biomes.rangeStep)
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
		return "Catch this character first"
	end
	local i = table.find(p.slots, id)
	if i then
		table.remove(p.slots, i)
	elseif #p.slots < p.capacity then
		table.insert(p.slots, id)
	else
		return "Remove a character to make room"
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
		return "Catch this character first"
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
	return Rules.heroes[id][1] .. " upgraded"
end
function Progress.catch(p, lane, roll, hero)
	local reward = math.floor(Rules.depth[lane] / 3) * p.level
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
