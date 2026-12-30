return function(t)
	local P = require(game.ServerScriptService.Starfall.Progress)
	local R = require(game.ReplicatedStorage.Starfall.Rules)
	local e = t.expect
	local platform = require(game.ServerScriptService.Starfall.Platform)
	t.test("eligibility excludes lobby and edges", function()
		e.truthy(platform.inside(Vector3.new(15, 9, 5)))
		e.falsy(platform.inside(Vector3.new(31, 6, 4)))
		e.falsy(platform.inside(Vector3.new(0, 6, 12)))
		e.falsy(platform.inside(Vector3.new(0, 6, -2)))
	end)
	t.test("clear sky misses without assist", function()
		e.falsy(R.trace(Vector3.zAxis * -1, 2, {}))
	end)
	t.test("new profiles share no slots or currency", function()
		local a, b = P.new(), P.new()
		P.catch(a, 1, 0.9, 9)
		e.equal(b.cash, 0)
		e.equal(#b.slots, 0)
		e.equal(b.counts[9], 0)
		e.equal(#b.counts, #R.heroes)
		e.equal(#b.counts, 26)
	end)
	t.test("migrating a legacy garden preserves identity, position and earnings", function()
		local a = {
			schema = 1,
			counts = { 2, 0, 0, 0, 0, 0, 0, 1 },
			sizes = { 1, 1, 1, 1, 1, 1, 1, 2 },
			levels = { 1, 0, 0, 0, 0, 0, 0, 0 },
			slots = { 1, 8 },
			positions = { ["8"] = { x = 5, z = 7, yaw = 0.4 } },
			cash = 750,
			auto = false,
		}
		local oldRate = R.rate(a)
		P.migrate(a)
		e.equal(a.schema, P.schema)
		e.equal(R.heroes[1][1], "Pip")
		e.equal(R.heroes[8][1], "Ember")
		e.equal(oldRate, 137)
		e.equal(R.rate(a), oldRate)
		e.deepEqual(a.slots, { 1, 8 })
		e.deepEqual(a.positions["8"], { x = 5, z = 7, yaw = 0.4 })
		e.equal(a.cash, 750)
		e.falsy(a.auto)
		for id = 9, #R.heroes do
			e.equal(a.counts[id], 0)
			e.equal(a.sizes[id], 1)
			e.equal(a.levels[id], 0)
		end
		a.counts[9] = 2
		P.migrate(a)
		e.equal(a.counts[9], 2)
		e.equal(R.rate(a), oldRate)
	end)
	t.test("four-district saves retain trained range and can continue to Overpass City", function()
		local a = P.new()
		a.schema = 2
		a.range = 236
		a.trainingPoints = 460
		a.counts = table.create(16, 0)
		a.sizes = table.create(16, 1)
		a.levels = table.create(16, 0)
		a.counts[1], a.counts[16] = 2, 4
		a.sizes[16], a.levels[16] = 3, 2
		a.slots = { 16, 1 }
		local oldRate = R.rate(a)
		P.migrate(a)
		e.equal(a.schema, 3)
		e.equal(a.range, 236)
		e.equal(a.trainingPoints, 460)
		e.deepEqual(a.slots, { 16, 1 })
		e.equal(R.rate(a), oldRate)
		for id = 17, 26 do
			e.equal(a.counts[id], 0)
			e.equal(a.sizes[id], 1)
			e.equal(a.levels[id], 0)
		end
		P.train(a)
		e.equal(a.range, 256)
		P.catch(a, 17, 0.9, 17)
		e.equal(a.counts[17], 1)
		e.equal(a.counts[16], 4)
	end)
	t.test("awards use the sampled hero and the lane's depth", function()
		local a = P.new()
		a.level = 3
		local id, reward = P.catch(a, 16, 0.9, 15)
		e.equal(id, 15)
		e.equal(reward, 228)
		e.equal(a.cash, reward)
		e.equal(a.counts[15], 1)
		e.equal(a.counts[8], 0)
		e.equal(a.counts[16], 0)
		e.equal(a.slots[1], 15)
	end)
	t.test("all nine rosters fit one collection and the best eight can earn together", function()
		local a = P.new()
		local lane, expected = 0, 0
		for _, biome in ipairs(R.biomes) do
			for i, depth in ipairs(biome.depths) do
				lane += 1
				local hero = biome.roster[1 + (i - 1) % #biome.roster]
				local id, coins = P.catch(a, lane, 0.9, hero)
				e.equal(id, hero)
				e.equal(coins, math.floor(depth / 3))
				expected += coins
			end
		end
		e.equal(lane, 36)
		e.equal(a.cash, expected)
		e.equal(a.shots, lane)
		e.equal(a.gems, lane)
		for i = 1, 26 do
			e.equal(a.counts[i], if i <= 8 then 0 else 2)
		end
		P.expand(a)
		P.expand(a)
		e.equal(#a.slots, 8)
		e.truthy(table.find(a.slots, 26))
		e.truthy(R.rate(a) > 0)
	end)
	t.test("duplicate increases rate but uses one stand", function()
		local a = P.new()
		P.catch(a, 1, 0.9, 9)
		P.catch(a, 2, 0.9, 9)
		e.equal(#a.slots, 1)
		e.equal(R.rate(a), 4)
	end)
	t.test("auto selects top six and cannot place a locked character", function()
		local a = P.new()
		for i = 1, 13, 2 do
			P.catch(a, i, 0.9, 8 + math.ceil(i / 2))
		end
		e.equal(R.rate(a), 168)
		P.slot(a, 10)
		P.slot(a, 16)
		e.equal(#a.slots, 5)
	end)
	t.test("purchase exact balance, no overdraft and no fourth tier", function()
		local a = P.new()
		a.cash = 59
		P.buy(a)
		e.equal(a.cash, 59)
		e.equal(a.level, 1)
		a.cash = 310
		P.buy(a)
		P.buy(a)
		P.buy(a)
		e.equal(a.level, 3)
		e.equal(a.cash, 0)
	end)
	t.test("spend gems and upgrade only owned characters", function()
		local a = P.new()
		P.expand(a)
		e.equal(a.capacity, 6)
		for _ = 1, 4 do
			P.catch(a, 1, 0.9, 9)
		end
		P.expand(a)
		e.equal(a.gems, 1)
		e.equal(a.capacity, 7)
		P.upgrade(a, 10)
		e.equal(a.cash, 44)
		P.upgrade(a, 9)
		e.equal(a.cash, 4)
		e.equal(a.levels[9], 1)
	end)
	t.test("size records retain the best capture", function()
		local a = P.new()
		P.catch(a, 1, 0.005, 9)
		P.catch(a, 1, 0.9, 9)
		e.equal(a.sizes[9], 4)
		e.equal(R.rate(a), 6)
	end)
	t.test("training reaches all nine districts on starter gear and caps at 516", function()
		local a = P.new()
		local reached = {}
		for expected = 76, 516, 20 do
			e.equal(a.range, expected)
			for i, biome in ipairs(R.biomes) do
				if not reached[i] and a.range >= biome.depths[1] then
					reached[i] = a.range
				end
			end
			P.train(a)
		end
		e.deepEqual(reached, { 76, 96, 136, 196, 256, 316, 356, 416, 476 })
		for _ = 1, 20 do
			P.train(a)
		end
		e.equal(a.range, 516)
		e.equal(a.level, 1)
		e.equal(a.cash, 0)
	end)
	t.test("invalid and backwards rays are rejected", function()
		for _, r in { true, {}, Vector3.zero, Vector3.zAxis, Vector3.new(0 / 0, 0, -1) } do
			e.falsy(R.trace(r, 0, {}))
		end
	end)
	t.test("center rays hit a visible surface", function()
		for i in R.depth do
			for time = 1, 10 do
				local sample = R.sample(i, time, {})
				if sample.capturable then
					local dir = (sample.position - R.origin).Unit
					local hit = R.trace(dir, time, {})
					e.truthy(hit and hit <= i)
				end
			end
		end
	end)
	t.test("only the current crossing suppresses a center hit", function()
		local sample = R.sample(1, 3, {})
		local dir = (sample.position - R.origin).Unit
		e.truthy(R.trace(dir, 3, { sample.crossing }) ~= 1)
		e.equal(R.trace(dir, 3, { sample.crossing - #R.depth }), 1)
	end)
end
