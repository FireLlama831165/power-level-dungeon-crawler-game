-- How long it takes to reach the top level. Run with: lune run tests/pace.luau
-- One player who merges every five seconds and buys every upgrade at once, so real players will take longer.
Color3 = { fromRGB = function(...) return { ... } end }
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local function loadModule(path)
	return luau.load(fs.readFile(path), { environment = { Color3 = Color3 }, debugName = path })()
end
local Config = loadModule("src/shared/Config.luau")
local newSim = loadModule("src/server/Sim.luau")

local STEP = 5
-- who: hours played per day, bases held, and the store passes they own. Returns the hours at which each level came.
local function play(who)
	local sim = newSim(Config)
	sim.today = function() return 100 + sim.now // (who.hours * 3600) end
	sim.start()
	sim.join(1)
	sim.nextEvent = math.huge
	for id, unit in sim.units do
		if unit.owner == 0 then sim.units[id] = nil end
	end
	for id in sim.bases do
		if id ~= "main" and id ~= "outer1" and id ~= "inner1" then sim.bases[id] = nil end
	end
	local city = sim.cities[1]
	for pass in who.passes or {} do
		city.passes[pass] = true
	end
	local reached, reborn, top, due, won = {}, {}, 1, 0, 0
	while top < Config.MAX_LEVEL and sim.now < 100 * 3600 do
		-- The steps are too long for the game's own spawning, which ticks every 0.1 s.
		city.spawnAt = math.huge
		sim.step(STEP)
		local wait = sim.spawnTime(1)
		due += STEP / (math.ceil(wait * 10 - 1e-6) / 10)
		while due >= 1 do
			due -= 1
			sim.spawnOnPad(1, city.startLevel + 1)
		end
		for i, id in { "outer1", "inner1", "main" } do
			if who.bases >= i and sim.now > ({ 600, 1200, 2400 })[i] then sim.bases[id].owner = 1 end
		end
		if sim.now % Config.EVENT_EVERY < STEP then -- shards go on Double Money, and one Bonus City in four is won
			local boost = Config.Market.money
			while city.tokens >= boost.cost do
				city.tokens -= boost.cost
				city.boosts.money = (city.boosts.money or 0) + boost.seconds
			end
			won += 0.25
			if won >= 1 then
				won -= 1
				city.tokens += Config.bloodShards(city.best) * Config.EVENT_EVERY / Config.BLOOD_EVERY * 4 -- their share of Blood Moons
				city.coins += sim.prize(1, "coins")
				local count, level = sim.prize(1, "ninjas")
				for _ = 1, count do sim.spawnOnPad(1, level) end
			end
		end
		sim.mergeAll(1)
		for _ = 1, 2 do
			local speed, level = Config.upgradeCost("speed", city.speed), Config.upgradeCost("level", city.startLevel)
			if level and (not speed or level <= speed * 3) then sim.buy(1, "level") elseif speed then sim.buy(1, "speed") end
		end
		for level = top + 1, city.best do reached[level] = sim.now / 3600 end
		top = math.max(top, city.best)
		local needed = Config.rebirthLevel(city.rebirths)
		if city.rebirths < (who.rebirths or 0) and city.best >= needed then
			table.insert(reborn, string.format("%.1f", sim.now / 3600))
			sim.rebirth(1)
		end
	end
	return reached, reborn
end

for _, who in {
	{ name = "no bases", hours = 1, bases = 0, typical = true },
	{ name = "two bases", hours = 1, bases = 2, typical = true },
	{ name = "half an hour a day", hours = 0.5, bases = 2, typical = true },
	{ name = "three hours a day", hours = 3, bases = 2, typical = true },
	{ name = "king", hours = 1, bases = 3, typical = true },
	{ name = "Double Gold", hours = 1, bases = 2, passes = { riches = true } },
	{ name = "Swift Spawning", hours = 1, bases = 2, passes = { swift = true } },
	{ name = "1 rebirth", hours = 1, bases = 2, rebirths = 1, typical = true },
	{ name = "2 rebirths", hours = 1, bases = 2, rebirths = 2, typical = true },
	{ name = "3 rebirths", hours = 1, bases = 2, rebirths = 3, typical = true },
	{ name = "5 rebirths", hours = 1, bases = 2, rebirths = 5, typical = true },
	{ name = "10 rebirths", hours = 1, bases = 2, rebirths = 10 },
	{ name = "both passes", hours = 1, bases = 2, passes = { riches = true, swift = true } },
} do
	local reached, reborn = play(who)
	local line = {}
	for _, level in { 10, 20, 25, 30, 35, 40 } do
		table.insert(line, string.format("%d: %.1fh", level, reached[level] or -1))
	end
	print(string.format("%-20s %s", who.name, table.concat(line, "  ")) .. (if #reborn > 0 then "  reborn at " .. table.concat(reborn, " ") else ""))
	local top = reached[Config.MAX_LEVEL]
	assert(top, "never reached the top level")
	assert(not who.typical or (top > 14 and top < 22), "out of the 15 to 20 hour range")
	assert(reached[10] < 0.15, "the start should stay quick")
end
print("pace ok")
