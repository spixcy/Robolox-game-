local R = script.Parent
local Biomes = require(R.Biomes)
local Rules = { biomes = Biomes }
Rules.origin = Vector3.new(0, 10, 2)
Rules.maxYaw = 0.6
Rules.zoomFov = { 44, 26, 15, 9, 5.5 }
Rules.maxZoom = #Rules.zoomFov
Rules.rackTime = 0.66
Rules.readyTime = 1.6
Rules.heroes = {
	-- Permanent collection IDs 1–8. Keep old garden occupants intact.
	-- Name, coat, visor, scarf, income per second, tier, silhouette
	{ "Pip", "ff672c", "ffe767", "ffe1b5", 3, "Meadow", "Fox" },
	{ "Mallow", "f7f0ef", "75fbff", "f55c8a", 5, "Meadow", "Hare" },
	{ "Reef", "1bd5d1", "ffef94", "2c65cf", 10, "Canal", "Fin" },
	{ "Frost", "94bbff", "c8ffee", "4752ce", 15, "Canal", "Fox" },
	{ "Thorn", "c56fff", "fbff79", "fa4aa4", 26, "Summit", "Fin" },
	{ "Sol", "ffbc24", "ff74e3", "d13a60", 42, "Summit", "Hare" },
	{ "Rune", "5433ac", "32fbff", "a5f1ff", 70, "Citadel", "Fin" },
	{ "Ember", "eb365d", "fafba1", "ffc734", 110, "Citadel", "Fox" },
	-- Name, outfit, hair, accent, income per second, district, role, rarity.
	{ "Mira", "ff832c", "253150", "75ffdc", 3, Biomes[1].name, "Engineer", 1 },
	{ "Kira", "942c67", "541d3d", "ff544d", 5, Biomes[1].name, "Instructor", 2 },
	{ "Yuna", "0dbbb7", "1f2236", "dcff60", 10, Biomes[2].name, "Courier", 3 },
	{ "Rei", "c93588", "262449", "80e6ff", 15, Biomes[2].name, "Detective", 4 },
	{ "Iona", "2458c8", "b2cde6", "ffcf60", 26, Biomes[3].name, "Knight", 5 },
	{ "Eira", "7244b9", "eff6ff", "56ebff", 42, Biomes[3].name, "Mage", 6 },
	{ "Nami", "cd3933", "703033", "ffd15e", 70, Biomes[4].name, "Scout", 7 },
	{ "Aki", "13896e", "202135", "ffc363", 110, Biomes[4].name, "Captain", 8 },
	{ "Sora", "285ac9", "2b2147", "ffd65c", 120, Biomes[5].name, "Pilot", 5 },
	{ "Tali", "b14428", "483046", "6deafa", 135, Biomes[5].name, "Mechanic", 6 },
	{ "Bria", "1a7658", "392832", "e5edff", 150, Biomes[6].name, "Guard", 6 },
	{ "Vela", "ce862a", "632730", "94be52", 165, Biomes[6].name, "Archer", 7 },
	{ "Rin", "e3374c", "221b35", "29233a", 180, Biomes[7].name, "Duelist", 6 },
	{ "Kaede", "7744ae", "fff1e5", "eb204d", 195, Biomes[7].name, "Oracle", 7 },
	{ "Noor", "fcb735", "3b2731", "264dcd", 210, Biomes[8].name, "Merchant", 7 },
	{ "Leila", "009fa3", "313158", "ffce4e", 225, Biomes[8].name, "Dancer", 8 },
	{ "Selene", "393f92", "acccfb", "f8fcff", 240, Biomes[9].name, "Sentinel", 7 },
	{ "Nyx", "792064", "241735", "ffd863", 260, Biomes[9].name, "Empress", 8 },
}
Rules.gear = { "Scout", "Prism", "Nova" }
Rules.cost = { 60, 250 }
Rules.ranks = { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Divine", "Secret" }
Rules.colors = { "d9e8ff", "64ffba", "54cfff", "bc99ff", "ffe043", "ff84bb", "92fff5", "ff735a" }
for id, hero in Rules.heroes do
	local rarity = hero[8] or id
	Rules.ranks[id] = Rules.ranks[rarity]
	Rules.colors[id] = Rules.colors[rarity]
end
Rules.sizes = { "Normal", "Large", "Huge", "Colossal" }
Rules.pointsPerHit = 20
Rules.pointsPerRank = 200
function Rules.trainingRank(points)
	return 1 + math.floor(points / Rules.pointsPerRank)
end
function Rules.earn(p, id)
	return math.floor(
		Rules.income(id, p.counts[id])
			* (1 + 0.2 * ((p.sizes[id] or 1) - 1))
			* (1 + 0.25 * (p.levels[id] or 0))
	)
end
local endpoint = Biomes.wallX + Biomes.recess
local tracks = {}
Rules.depth = {}
Rules.captured = {}
for district, biome in ipairs(Biomes) do
	local speed = 2 * Biomes.wallX / biome.seconds
	local walk = 2 * endpoint / speed
	local period = walk + 1.2
	for index, depth in ipairs(biome.depths) do
		local lane = #tracks + 1
		Rules.depth[lane] = depth
		tracks[lane] = {
			roster = biome.roster,
			speed = speed,
			walk = walk,
			period = period,
			offset = period * (index - 1) / #biome.depths + (district - 1) * 0.47,
		}
	end
end

-- The server changes its own claim table synchronously. Clients receive the
-- last claimed crossing for each lane, including when joining mid-walk.
if game:GetService("RunService"):IsClient() then
	for lane in Rules.depth do
		local key = "Caught" .. lane
		local function sync()
			Rules.captured[lane] = R:GetAttribute(key)
		end
		R:GetAttributeChangedSignal(key):Connect(sync)
		sync()
	end
end

function Rules.sample(lane, t, captured)
	local track = tracks[lane]
	local elapsed = t + track.offset
	local cycle = math.floor(elapsed / track.period)
	local phase = elapsed - cycle * track.period
	local crossing = cycle * #tracks + lane
	local x = math.min(endpoint, -endpoint + phase * track.speed)
	local visible = phase < track.walk and crossing > (captured[lane] or -math.huge)
	return {
		crossing = crossing,
		hero = track.roster[1 + (cycle + lane - 1) % #track.roster],
		position = Vector3.new(x, 3, -Rules.depth[lane]),
		speed = track.speed,
		visible = visible,
		capturable = visible and math.abs(x) <= Biomes.wallX,
	}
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
local noClaims = {}
function Rules.trace(ray, t, captured, claimedAt)
	if typeof(ray) ~= "Vector3" or not (math.abs(ray.Magnitude - 1) < 0.001 and ray.Z < 0) then
		return
	end
	if math.abs(ray.X) > -ray.Z * math.tan(Rules.maxYaw) + 1e-5 or ray.Y > 0.14 or ray.Y < -0.45 then
		return
	end
	-- Only the exposed part of the rig can be hit. Once a ray exits
	-- either wall or intersects the floor, all further lanes are hidden.
	for lane, depth in Rules.depth do
		local point = Rules.origin + ray * ((-depth - Rules.origin.Z) / ray.Z)
		if math.abs(point.X) > Biomes.wallX + 1e-5 or point.Y < 0 then
			break
		end
		if point.Y <= 6 then
			-- A delayed shot still saw any foreground character removed after
			-- it was fired. Keep that character as an occluder for this ray.
			local wasPresent = claimedAt and claimedAt[lane] and t <= claimedAt[lane]
			local sample = Rules.sample(lane, t, if wasPresent then noClaims else captured)
			local halfWidth = if point.Y > 4 then 1.05 elseif point.Y < 2 then 0.95 else 1.25
			if sample.capturable and math.abs(point.X - sample.position.X) <= halfWidth then
				return lane, sample
			end
		end
	end
	return nil
end

-- Reject stale shots instead of advancing them into another crossing.
function Rules.shotTime(stamp, now, ping)
	local rewind = math.clamp(ping + 0.1, 0.15, 0.5)
	if type(stamp) == "number" and stamp >= now - rewind and stamp <= now + 0.1 then
		return math.min(stamp, now)
	end
	return nil
end

-- No yields between finding and claiming the nearest crossing. Both the
-- client and server use trace, but only Range can award a claimed capture.
function Rules.claim(ray, t, captured, range, claimedAt, now)
	local lane, sample = Rules.trace(ray, t, captured, claimedAt)
	if not lane then
		return nil, "Missed • aim at a character"
	end
	if (captured[lane] or -math.huge) >= sample.crossing then
		return nil, "Already captured"
	end
	if Rules.depth[lane] > range then
		return nil, "Out of range • train to reach " .. Rules.depth[lane]
	end
	captured[lane] = sample.crossing
	if claimedAt then
		claimedAt[lane] = now
	end
	return lane, sample
end
return Rules
