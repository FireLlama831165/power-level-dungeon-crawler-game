-- Run with: lune run tests/match.luau 7   (the number is the random seed)
Color3 = { fromRGB = function(...) return { ... } end }
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local function loadModule(path)
	return luau.load(fs.readFile(path), { environment = { Color3 = Color3 }, debugName = path })()
end
local Config = loadModule("src/shared/Config.luau")
local newSim = loadModule("src/server/Sim.luau")

local passed = 0
local function check(name, ok)
	assert(ok, "FAILED: " .. name)
	passed += 1
	print("ok   " .. name)
end
local function run(sim, seconds)
	for _ = 1, seconds * 10 do
		sim.step(0.1)
	end
end
-- a whole match: eight bots for 45 minutes
local seed = tonumber(require("@lune/process").args[1]) or 7
math.randomseed(seed)
local deaths = 0
local built = 0
local thrones, captures, first = 0, 0, {}
sim = newSim(Config, {
	bonusEnd = function(base, winner, seconds, amount, level)
		print(string.format("  bonus %-6s winner %d held %3ds  prize %s %s (income %s/s)", base.prize, winner, seconds, Config.short(amount), if level > 0 then "x Lv " .. level else base.prize, if winner > 0 then Config.short(sim.income(winner)) else "-"))
	end,
	died = function() deaths += 1 end,
	owner = function(base, _)
		if base.owner > 0 then
			captures += 1
			first[base.kind] = first[base.kind] or sim.now
			if base.kind == "main" then thrones += 1 end
		end
	end,
})
sim.start()
for lane = 1, 8 do
	sim.join(lane)
end
local started = os.clock()
for second = 1, 45 * 60 do
	run(sim, 1)
	for lane, city in sim.cities do
		if (second + lane) % 5 == 0 then
			sim.mergeAll(lane)
			sim.buy(lane, if math.random() < 0.5 then "speed" else "level")
		end
		if (second + lane) % 20 == 0 then -- fortify something they own
			local keys = { "strength", "walls", "towers", "spikes", "cannon" }
			for id, base in sim.bases do
				if base.owner == lane and base.kind ~= "bonus" and math.random() < 0.4 and sim.buyDefense(lane, id, keys[math.random(5)]) then
					built += 1
				end
			end
		end
		if sim.eventEnds > 0 and second % 10 == lane then
			local keys = { "money", "spawn", "war", "ronin", "oni", "master" }
			sim.buyMarket(lane, keys[math.random(6)])
		end
		if (second + lane * 9) % 90 == 0 then
			local goal = "main"
			if sim.bases["outer" .. lane].owner ~= lane then goal = "outer" .. lane
			elseif sim.bases["inner" .. lane].owner ~= lane then goal = "inner" .. lane
			elseif sim.bases.main.owner == lane then goal = "inner" .. math.random(8) end
			if sim.eventEnds > 0 then
				for id, base in sim.bases do
					if base.kind == "bonus" and math.random() < 0.4 then goal = id end
				end
			end
			sim.send(lane, goal, "half")
		end
		assert(city.coins == city.coins and city.coins >= 0, "bad coins")
	end
	if second % 300 == 0 then
		local c1 = sim.cities[1]
		print(string.format("  %2d min  best Lv %d  start Lv %d  speed %d  income %s/s  king %d  captures %d", second / 60, c1.best, c1.startLevel + 1, c1.speed, Config.short(sim.income(1)), sim.bases.main.owner, captures))
	end
end
local cpu = (os.clock() - started) / (45 * 60 * 10) * 1000
print(string.format("  first outer %ds, inner %ds, main %ds; king changed %d times; %d deaths; %.2f ms per tick", first.outer or -1, first.inner or -1, first.main or -1, thrones, deaths, cpu))
check("match reaches the Main City", thrones > 0)
check("throne changes hands", thrones > 2)
check("bots build defenses", built > 0)
print("  defenses built", built, "throne changes", thrones)
print(passed .. " checks passed")
