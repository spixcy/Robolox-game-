return function(t)
	local R = require(game.ReplicatedStorage.Starfall.Rules)
	local B = R.biomes
	local e = t.expect
	local function aim(lane, time)
		return (R.sample(lane, time, {}).position - R.origin).Unit
	end

	t.test("rosters are exclusive and doors stay inside their districts", function()
		local seen = {}
		local lane = 0
		for i, biome in ipairs(B) do
			if i > 1 then
				e.equal(B[i - 1].endDepth, biome.startDepth)
			end
			for _, hero in biome.roster do
				e.falsy(seen[hero])
				e.truthy(hero > 8)
				e.equal(R.heroes[hero][6], biome.name)
				e.truthy(R.ranks[hero] and R.colors[hero])
				seen[hero] = true
			end
			for _, depth in ipairs(biome.depths) do
				lane += 1
				e.equal(R.depth[lane], depth)
				e.truthy(depth > biome.startDepth and depth < biome.endDepth)
				e.truthy(lane == 1 or depth > R.depth[lane - 1])
			end
		end
		e.equal(#B, 9)
		e.equal(lane, 36)
		e.equal(R.depth[lane], 509)
		e.equal(B.maxRange, 516)
	end)

	t.test("every lane walks at constant speed, waits offscreen and rotates its own cast", function()
		local lane = 0
		for _, biome in ipairs(B) do
			for _, depth in ipairs(biome.depths) do
				lane += 1
				local previous = R.sample(lane, 0, {})
				local resets, seen = 0, {}
				for tickIndex = 1, 640 do
					local s = R.sample(lane, tickIndex / 20, {})
					e.equal(s.position.Y, 3)
					e.equal(s.position.Z, -depth)
					e.truthy(table.find(biome.roster, s.hero))
					if s.capturable then
						e.truthy(s.visible and math.abs(s.position.X) <= B.wallX)
						seen[s.hero] = true
					end
					if previous.crossing ~= s.crossing then
						e.falsy(previous.visible)
						e.truthy(previous.position.X > B.wallX)
						e.truthy(s.visible and s.position.X < -B.wallX and not s.capturable)
						resets += 1
					elseif s.visible then
						e.equal(s.hero, previous.hero)
						e.near(s.position.X - previous.position.X, 2 * B.wallX / biome.seconds / 20, 1e-5)
					end
					previous = s
				end
				e.truthy(resets >= 2)
				for _, hero in biome.roster do
					e.truthy(seen[hero])
				end
			end
		end
	end)

	t.test("nearest lane fits the scope and shots cannot enter either recess", function()
		local speed = R.sample(1, 0, {}).speed
		for _, side in { -1, 1 } do
			local edge = (B.wallX + B.recess + side * (B.wallX - 0.01)) / speed
			local ray = aim(1, edge)
			e.truthy(math.atan2(math.abs(ray.X), -ray.Z) < R.maxYaw)
			e.equal(R.trace(ray, edge, {}), 1)
			local inside = edge + side * 0.1
			e.falsy(R.sample(1, inside, {}).capturable)
			e.falsy(R.trace(aim(1, inside), inside, {}))
		end
	end)

	t.test("a shared claim prevents duplicates until the next departure", function()
		local claims = {}
		local ray = aim(1, 3)
		local lane, first = R.claim(ray, 3, claims, B.startRange)
		e.equal(lane, 1)
		e.equal(first.hero, R.sample(1, 3, {}).hero)
		e.equal(claims[1], first.crossing)
		e.falsy(R.claim(ray, 3, claims, B.startRange))
		for i = 30, 100 do
			e.falsy(R.sample(1, i / 10, claims).visible)
		end
		local nextWalk = R.sample(1, 11, claims)
		e.truthy(nextWalk.capturable and nextWalk.position.X < 0)
		e.truthy(nextWalk.hero ~= first.hero)
		e.equal(R.claim(aim(1, 11), 11, claims, B.startRange), 1)
		e.falsy(R.sample(1, 3, claims).capturable)
	end)

	t.test("a foreground crossing occludes an aligned distant one", function()
		local time = 7.65
		local ray = aim(6, time)
		e.equal(R.trace(ray, time, {}), 3)
		local caught = { [3] = R.sample(3, time, {}).crossing }
		e.equal(R.trace(ray, time, caught), 6)
	end)

	t.test("simultaneous and delayed shots cannot pass through a contested capture", function()
		local claims, claimedAt = {}, {}
		local ray = aim(6, 7.65)
		e.equal(R.claim(ray, 7.65, claims, B.maxRange, claimedAt, 7.70), 3)
		for _, stamp in { 7.64, 7.65, 7.68 } do
			local lane, reason = R.claim(ray, stamp, claims, B.maxRange, claimedAt, 7.74)
			e.falsy(lane)
			e.equal(reason, "Already captured")
		end
		e.equal(claims[6], nil)
		e.equal(R.claim(ray, 7.72, claims, B.maxRange, claimedAt, 7.80), 6)
	end)

	t.test("every lane becomes hittable at its training threshold with all nearer lanes active", function()
		local unlocks = { 76, 96, 136, 196, 256, 316, 356, 416, 476 }
		for lane, depth in ipairs(R.depth) do
			local range = B.startRange
			while range < depth do
				range += B.rangeStep
			end
			if (lane - 1) % 4 == 0 then
				e.equal(range, unlocks[math.ceil(lane / 4)])
			end
			e.truthy(range <= B.maxRange)
			local claims, times = {}, {}
			for step = 0, 320 do
				local time = 1800000000 + step * 0.05
				local ray = aim(lane, time)
				if R.trace(ray, time, claims) == lane then
					if range > B.startRange then
						e.falsy(R.claim(ray, time, claims, range - B.rangeStep, times, time))
						e.equal(claims[lane], nil)
					end
					e.equal(R.claim(ray, time, claims, range, times, time), lane)
					e.falsy(R.claim(ray, time, claims, range, times, time))
					break
				end
			end
			e.truthy(claims[lane])
		end
	end)

	t.test("maximum zoom keeps a six-stud target legible at the castle", function()
		e.equal(R.maxZoom, 5)
		local halfAngle = math.rad(R.zoomFov[R.maxZoom]) / 2
		local viewHeight = 2 * (R.depth[#R.depth] + R.origin.Z) * math.tan(halfAngle)
		e.truthy(6 / viewHeight > 0.1)
	end)

	t.test("rewind preserves valid shot time and rejects stale or invalid stamps", function()
		e.equal(R.shotTime(10.24, 10.36, 0.08), 10.24)
		e.falsy(R.shotTime(8, 11, 1))
		e.falsy(R.shotTime(11.5, 11, 0.05))
		e.falsy(R.shotTime(0 / 0, 11, 0.05))
		e.falsy(R.shotTime("11", 11, 0.05))
		-- The prior crossing was already in its offscreen gap at firing time.
		e.falsy(R.trace(aim(1, 11), 10.24, {}))
	end)
end
