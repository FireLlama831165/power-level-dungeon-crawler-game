-- Run with: lune run tests/sim.luau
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
local function fresh(...)
	local sim = newSim(Config)
	sim.start()
	for _, lane in { ... } do
		sim.join(lane)
		sim.cities[lane].spawnAt = math.huge
	end
	return sim
end
local function padCount(sim, lane)
	local n = 0
	for _ in sim.cities[lane].pads do
		n += 1
	end
	return n
end
local function give(sim, lane, count, level)
	for _ = 1, count do
		sim.spawnOnPad(lane, level)
	end
end

-- merging
local sim = fresh(1, 2)
local a, b, c = sim.spawnOnPad(1, 1), sim.spawnOnPad(1, 1), sim.spawnOnPad(1, 3)
local enemy = sim.spawnOnPad(2, 1)
check("different levels do not merge", not sim.merge(1, a.id, c.id))
check("cannot merge with itself", not sim.merge(1, a.id, a.id))
check("cannot merge another player's ninja", not sim.merge(1, a.id, enemy.id))
check("two level 1s make a level 2", sim.merge(1, a.id, b.id) and b.level == 2 and padCount(sim, 1) == 2)
sim = fresh(1)
give(sim, 1, 16, 1)
check("merge all turns 16 level 1s into one level 5", sim.mergeAll(1) == 15 and padCount(sim, 1) == 1 and sim.cities[1].best == 5)

-- spawning and upgrades
sim = fresh(1)
sim.cities[1].spawnAt = 0
run(sim, 300)
check("spawning stops when the city is full", padCount(sim, 1) == Config.PADS)
sim.cities[1].coins = 0
check("cannot buy without coins", not sim.buy(1, "level"))
sim.cities[1].coins = 1e9
check("starting level lifts weaker ninjas", sim.buy(1, "level") and sim.cities[1].pads[1].level == 2)
check("spawn speed buys", sim.buy(1, "speed") and sim.cities[1].speed == 1)
sim.cities[1].speed = Config.Upgrades.speed.max
check("maxed upgrades refuse", not sim.buy(1, "speed"))

-- routes
local function route(...)
	return table.concat(sim.buildRoute(...), ",")
end
check("road to the Main City passes both bases", route(1, 3, 0, 0) == "outer1,inner1,main")
check("other roads go through the Main City", route(1, 3, 4, 2) == "outer1,inner1,main,inner4,outer4")
check("road home", route(4, 2, 1, 3) == "inner4,main,inner1,outer1,home1")
check("recall from own base", route(1, 1, 1, 3) == "outer1,home1")

-- capture, money, king of the hill
sim = fresh(1, 2)
give(sim, 1, 1, 1)
sim.send(1, "outer1", "all")
run(sim, 60)
check("one weak ninja cannot take a base", sim.bases.outer1.owner == 0 and sim.fieldCount(1) == 0)
give(sim, 1, 10, 12)
check("full multiplier starts at 1", sim.multiplier(1) == 1)
sim.send(1, "main", "all")
run(sim, 90)
check("army takes everything on the way", sim.bases.outer1.owner == 1 and sim.bases.inner1.owner == 1 and sim.bases.main.owner == 1)
check("multiplier counts both bases and the Main City", sim.multiplier(1) == 4)
check("king time counts", sim.cities[1].throneTime > 0)
check("new player shield", not sim.send(1, "outer2", "field"))
give(sim, 2, 20, 15)
sim.send(2, "main", "all")
run(sim, 120)
check("only one king at a time", sim.bases.main.owner == 2 and sim.multiplier(1) == 2)
run(sim, 60)
check("shield runs out", sim.send(2, "outer1", "field"))
run(sim, 90)
check("other players' bases can be taken", sim.bases.outer1.owner == 2)
sim.recall(2)
run(sim, 120)
check("recalled ninjas get home", sim.fieldCount(2) == 0 and padCount(sim, 2) > 0)

-- joining, leaving, saving
local save = sim.save(2)
sim.leave(2)
check("leaving frees every base", sim.bases.main.owner == 0 and sim.bases.outer1.owner == 0)
sim.join(2, save)
check("save and load keeps ninjas", padCount(sim, 2) == #save.ninjas and #save.ninjas > 0)

print(passed .. " checks passed")
