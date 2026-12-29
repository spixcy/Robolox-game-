local Rules = {}
Rules.origin = Vector3.new(0, 10, 2)
Rules.rackTime = 0.66
Rules.readyTime = 1.6
Rules.heroes = {
	-- Name, coat, visor, scarf, income per second, tier, silhouette
	{ "Pip", "ff672c", "ffe767", "ffe1b5", 3, "Meadow", "Fox" },
	{ "Mallow", "f7f0ef", "75fbff", "f55c8a", 5, "Meadow", "Hare" },
	{ "Reef", "1bd5d1", "ffef94", "2c65cf", 10, "Canal", "Fin" },
	{ "Frost", "94bbff", "c8ffee", "4752ce", 15, "Canal", "Fox" },
	{ "Thorn", "c56fff", "fbff79", "fa4aa4", 26, "Summit", "Fin" },
	{ "Sol", "ffbc24", "ff74e3", "d13a60", 42, "Summit", "Hare" },
	{ "Rune", "5433ac", "32fbff", "a5f1ff", 70, "Citadel", "Fin" },
	{ "Ember", "eb365d", "fafba1", "ffc734", 110, "Citadel", "Fox" },
}
Rules.gear = { "Scout", "Prism", "Nova" }
Rules.cost = { 60, 250 }
Rules.depth = { 34, 47, 59, 71, 88, 104, 123, 142, 165, 174, 184, 192, 202, 211, 219, 229 }
Rules.ranks = { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Divine", "Secret" }
Rules.colors = { "d9e8ff", "64ffba", "54cfff", "bc99ff", "ffe043", "ff84bb", "92fff5", "ff735a" }
Rules.sizes = { "Normal", "Large", "Huge", "Colossal" }
Rules.pointsPerHit = 20
Rules.pointsPerRank = 200
function Rules.trainingRank(points)
	return 1 + math.floor(points / Rules.pointsPerRank)
end
function Rules.earn(p, id)
	return math.floor(
		Rules.income(id, p.counts[id]) * (1 + 0.2 * ((p.sizes[id] or 1) - 1)) * (1 + 0.25 * (p.levels[id] or 0))
	)
end
function Rules.hero(id)
	return math.ceil(id / 2)
end
function Rules.position(id, t)
	local phase = t * (0.32 + id % 4 * 0.07) + id * 2.4
	local x = math.sin(phase + 0.43 * math.sin(phase * 2)) * (id == 1 and 7 or 19)
	return Vector3.new(x, 3 + 0.23 * math.sin(t * 3 + id), -Rules.depth[id])
end
function Rules.income(id, copies)
	if not copies or copies < 1 then
		return 0
	end
	return Rules.heroes[id][5] + (copies - 1) * math.ceil(Rules.heroes[id][5] * 0.25)
end
function Rules.rate(profile)
	local sum = 0
	for _, id in profile.slots do
		sum += Rules.earn(profile, id)
	end
	return sum
end
function Rules.best(profile)
	local list = {}
	for id, n in profile.counts do
		if n > 0 then
			table.insert(list, id)
		end
	end
	table.sort(list, function(a, b)
		return Rules.earn(profile, a) > Rules.earn(profile, b)
	end)
	while #list > profile.capacity do
		table.remove(list)
	end
	profile.slots = list
end
-- Use the same fixed lens and analytic track for both sides. No client hit IDs.
function Rules.trace(ray, t, respawns, _level)
	if typeof(ray) ~= "Vector3" or not (math.abs(ray.Magnitude - 1) < 0.001 and ray.Z < -0.4) then
		return
	end
	-- Front to back. Intersect the mask, robe and boots at their own depth.
	if ray.Z > -0.72 or math.abs(ray.X) > 0.61 or ray.Y > 0.14 or ray.Y < -0.49 then
		return
	end
	for i, z in Rules.depth do
		if (respawns[i] or 0) <= t then
			local delta = Rules.origin + ray * ((-z - Rules.origin.Z) / ray.Z) - Rules.position(i, t)
			local width = if delta.Y > 1 then 1.78 elseif delta.Y < -1 then 1.22 else 1.93
			if delta.Y >= -2.1 and delta.Y <= 3.16 and math.abs(delta.X) <= width then
				return i
			end
		end
	end
	return nil
end
return Rules
