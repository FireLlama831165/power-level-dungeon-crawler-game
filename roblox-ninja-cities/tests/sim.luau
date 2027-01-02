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
		sim.cities[lane].streakDay = math.huge -- no 7-Day Bonus, so gold is easy to check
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

-- Bonus Cities
sim = fresh(1, 2, 5)
run(sim, Config.EVENT_EVERY - 1)
local function bonusCount()
	local n = 0
	for _, base in sim.bases do
		n += if base.kind == "bonus" then 1 else 0
	end
	return n
end
check("no Bonus Cities before ten minutes", bonusCount() == 0)
run(sim, 2)
check("four Bonus Cities at ten minutes", bonusCount() == 4 and sim.eventEnds > 0)
local near = { [1] = 0, [2] = 0, [5] = 0 }
for lane in near do
	for _, base in sim.bases do
		local x, z = Config.place(lane, Config.CITY_DISTANCE, 0)
		if base.kind == "bonus" and math.sqrt((base.x - x) ^ 2 + (base.z - z) ^ 2) < 180 then
			near[lane] += 1
		end
	end
end
check("every player has exactly one close by", near[1] == 1 and near[2] == 1 and near[5] == 1)
local contested
for id, base in sim.bases do
	if base.kind == "bonus" and (contested == nil or base.prize == "coins") then contested = id end
end
give(sim, 1, 6, 6)
give(sim, 5, 10, 10)
local income = sim.multiplier(1)
check("army sent along the ring road", sim.send(1, contested, "all"))
run(sim, 70)
check("Bonus City captured without touching other bases", sim.bases[contested].owner == 1 and sim.bases.outer1.owner == 0 and sim.bases.main.owner == 0)
check("it does not change the multiplier", sim.multiplier(1) == income)
sim.send(5, contested, "all")
run(sim, 70)
check("rivals can take it", sim.bases[contested].owner == 5 and sim.leader(sim.bases[contested]) > 0)
local held = sim.bases[contested].held
local winner = if (held[1] or 0) > (held[5] or 0) then 1 else 5
local before = sim.cities[winner].coins
local prize = sim.prize(winner, "coins")
run(sim, 12)
check("the longest holder is paid", sim.cities[winner].coins >= before + prize * 0.8)
check("Bonus Cities go away", bonusCount() == 0 and sim.eventEnds == 0)
run(sim, 60)
check("everyone walks home afterwards", sim.fieldCount(5) == 0 and padCount(sim, 5) > 0)
for _, unit in sim.units do
	assert(not (unit.owner == 0 and string.find(unit.baseId, "bonus")), "leftover defender")
end
sim.cities[1].best = 8
local _, lowLevel = sim.prize(1, "ninjas")
local lowCoins = sim.prize(1, "coins")
sim.cities[1].best = 15
local _, highLevel = sim.prize(1, "ninjas")
check("prizes grow with the player", lowLevel == 8 - Config.PRIZE_NINJAS_BELOW and highLevel == 15 - Config.PRIZE_NINJAS_BELOW and sim.prize(1, "coins") > lowCoins * 50)

-- Blood Moon
do
	local sim = fresh(1, 2)
	sim.cities[1].best, sim.cities[2].best = 20, 8
	sim.bloodFor = 300
	sim.nextEvent = sim.now + 1
	run(sim, 2)
	local cities, demons, others = {}, 0, 0
	for id, base in sim.bases do
		if base.kind == "bonus" then table.insert(cities, id) end
	end
	for _, unit in sim.units do
		if unit.owner == 0 and string.sub(unit.baseId or "", 1, 5) == "bonus" then
			if unit.kind == "demon" and unit.level == 20 - Config.BLOOD_GUARD_BELOW then demons += 1 else others += 1 end
		end
	end
	check("a Blood Moon fills four cities with demons", sim.blood and #cities == 4 and demons == 4 * Config.BLOOD_DEMONS and others == 0)
	check("they are as strong as the best player here calls for", sim.bases[cities[1]].guard == 18 and sim.bases[cities[1]].level == 18)
	check("every Blood Moon city pays in shards", sim.bases[cities[1]].prize == "shards" and sim.bases[cities[4]].prize == "shards")
	run(sim, Config.EVENT_LENGTH + 20)
	check("a Blood Moon lasts longer than other events", sim.eventEnds > 0)
	sim.bases[cities[1]].held = { [1] = 50, [2] = 20 }
	sim.bases[cities[2]].held = { [2] = 20 }
	local one, two = sim.cities[1].tokens, sim.cities[2].tokens
	sim.endEvent()
	local demonsLeft = 0
	for _, unit in sim.units do demonsLeft += if unit.kind == "demon" then 1 else 0 end
	check("the longest holders get shards, more at higher levels", sim.cities[1].tokens == one + 15 and sim.cities[2].tokens == two + 12)
	check("the demons leave with the moon", demonsLeft == 0 and not sim.blood)
	sim.startEvent()
	local ordinary = nil
	for _, base in sim.bases do if base.kind == "bonus" then ordinary = base end end
	check("ordinary events still follow the weakest player", ordinary.guard == 8 - Config.EVENT_GUARD_BELOW)
	check("the next event is an ordinary one", not sim.blood and sim.bases[cities[1]] == nil or sim.bases[cities[1]].prize ~= "shards")

	local starts, last = 0, nil
	for clock = 0, 86399 do
		local into, left = Config.bloodMoon(clock)
		if into and not last then
			starts += 1
			assert(into == 0 and left == 300 and Config.eventWait(clock) == Config.EVENT_EVERY and Config.eventWait(clock - 1) == 1, "off the clock")
		end
		last = into
	end
	check("a Blood Moon every hour, starting along with the Bonus Cities", starts == 24)
end

-- bonus ninjas with a full city, and moving between every kind of stop
sim = fresh(3)
give(sim, 3, Config.PADS, 4)
sim.startEvent()
local ninjaCity
for _, base in sim.bases do
	if base.prize == "ninjas" then ninjaCity = base end
end
ninjaCity.held[3] = 50
sim.endEvent()
check("bonus ninjas wait outside a full city", sim.fieldCount(3) == 3)
run(sim, 5)
sim.mergeAll(3)
run(sim, 5)
check("and come in once there is room", sim.fieldCount(3) == 0)
sim = fresh(3)
give(sim, 3, 8, 20)
sim.startEvent()
local stops = {}
for id in sim.bases do
	table.insert(stops, id)
end
table.sort(stops)
sim.eventEnds = math.huge
sim.nextEvent = math.huge
sim.send(3, "main", "all")
math.randomseed(3)
for _ = 1, 60 do
	local stop = stops[math.random(#stops)]
	sim.send(3, stop, "field")
	run(sim, math.random(3, 12)) -- often changes its mind half way
end
sim.send(3, "bonus1", "field")
sim.send(3, if sim.bases.bonus1 then "bonus1" else "bonus2", "field")
run(sim, 150)
local together = true
for _, unit in sim.units do
	if unit.owner == 3 then together = together and string.sub(unit.baseId or "", 1, 5) == "bonus" and #unit.route == 0 end
end
check("armies can be redirected anywhere at any time", together and sim.fieldCount(3) > 0)
sim.recall(3)
run(sim, 60)
check("and still find their way home", sim.fieldCount(3) == 0)

-- Shadow Tokens and the Black Market
sim = fresh(1)
local city = sim.cities[1]
run(sim, 599)
check("a token for every minute played", city.tokens == 9)
city.tokens = 100
check("the market is closed between events", not sim.buyMarket(1, "money") and city.tokens == 100)
run(sim, 2)
local plainIncome = sim.income(1)
check("the market opens with the Bonus Cities", sim.eventEnds > 0 and sim.buyMarket(1, "money") and city.tokens == 95)
check("double money", math.abs(sim.income(1) - plainIncome * 2) < 0.01)
sim.buyMarket(1, "money")
check("boosts stack in time, not strength", city.boosts.money > 590 and math.abs(sim.income(1) - plainIncome * 2) < 0.01)
city.best = 11
city.tokens += 100
check("fighters match the buyer's level", sim.buyMarket(1, "ronin") and city.pads[1].kind == "ronin" and city.pads[1].level == 8)
check("one of each fighter per market", not sim.buyMarket(1, "ronin") and sim.buyMarket(1, "oni") and sim.buyMarket(1, "master"))
local oni, master
for _, unit in city.pads do
	if unit.kind == "oni" then oni = unit elseif unit.kind == "master" then master = unit end
end
check("fighter powers", oni.maxHp == Config.hp(8) * 2.5 and master.level == 9)
check("merge all keeps different fighters apart", sim.mergeAll(1) == 0)
local twinA, twinB = sim.spawnOnPad(1, 3, "oni"), sim.spawnOnPad(1, 3, "oni")
check("but joins two of the same kind", sim.mergeAll(1) == 1 and (sim.units[twinA.id] == nil) ~= (sim.units[twinB.id] == nil))
for _, twin in { twinA, twinB } do
	local left = sim.units[twin.id]
	if left then
		check("which keeps its powers", left.kind == "oni" and left.level == 4)
		sim.units[left.id] = nil
		city.pads[left.pad] = nil
	end
end
local helper = sim.spawnOnPad(1, 8)
check("a fighter keeps its powers when merged", sim.merge(1, oni.id, helper.id) and helper.kind == "oni" and helper.level == 9 and helper.maxHp == Config.hp(9) * 2.5)
city.tokens = 3
check("no tokens, no sale", not sim.buyMarket(1, "war") and city.tokens == 3)
save = sim.save(1)
sim.leave(1)
sim.join(1, save)
local kinds = 0
for _, unit in sim.cities[1].pads do
	kinds += if unit.kind then 1 else 0
end
check("tokens, boosts and fighters are saved", sim.cities[1].tokens == 3 and sim.cities[1].boosts.money > 500 and kinds == 3)
run(sim, 620)
check("boosts run out", sim.cities[1].boosts.money == nil)
run(sim, 10)
sim.cities[1].tokens = 50
check("fighters are back in stock next time", sim.eventEnds > 0 and sim.buyMarket(1, "ronin"))
sim.cities[1].spawnAt = sim.now
sim.buyMarket(1, "spawn")
sim.mergeAll(1)
local spawned = padCount(sim, 1)
run(sim, 21)
check("double spawning", padCount(sim, 1) - spawned >= 8)

-- a Ronin should beat an ordinary ninja of the same level, and War Drums an equal one
local function duel(kind, boost)
	local s = fresh(1, 2)
	s.spawnOnPad(1, 5, kind)
	s.spawnOnPad(2, 5)
	if boost then s.cities[1].boosts.war = 1e6 end
	s.cities[1].shieldUntil, s.cities[2].shieldUntil = 0, 0
	for _, unit in s.units do
		if unit.owner > 0 then
			s.cities[unit.owner].pads[unit.pad] = nil
			unit.pad = nil
			unit.x, unit.z = 1000 + unit.owner * 4, 1000
		end
	end
	run(s, 30)
	return s.fieldCount(1) == 1 and s.fieldCount(2) == 0
end
check("fighters win even fights", duel("ronin") and duel("oni") and duel("master"))
check("War Drums win even fights", duel(nil, true) and not duel(nil, false))

-- The crown
sim = fresh(1, 2)
check("nobody is crowned without ninjas", sim.updateCrown() == 0)
give(sim, 1, 1, 4)
give(sim, 2, 6, 3)
check("one strong ninja beats many weaker ones", sim.power(2) < sim.power(1) and sim.updateCrown() == 1)
give(sim, 2, 1, 4)
check("a tie does not move the crown", sim.updateCrown() == 1)
give(sim, 2, 1, 5)
check("a stronger ninja takes it", sim.updateCrown() == 2)
sim.send(2, "outer2", "all")
run(sim, 1)
check("a ninja in the field still counts", sim.updateCrown() == 2)
local plainFive = sim.power(2)
local ronin = sim.spawnOnPad(1, 5)
ronin.kind = "ronin"
check("a fighter beats an ordinary ninja of its level", sim.power(1) > plainFive and sim.updateCrown() == 1)
sim.leave(1)
check("it moves on when the holder leaves", sim.updateCrown() == 2)

-- The record behind the leaderboard of all players
sim = fresh(1)
give(sim, 1, 2, 6)
run(sim, 1)
local six = sim.power(1)
check("a record is set by the strongest ninja", sim.cities[1].record == six and sim.save(1).record == six)
for id in sim.units do
	sim.units[id] = nil
end
sim.cities[1].pads = {}
give(sim, 1, 1, 2)
check("losing that ninja keeps the record", sim.power(1) < six and sim.cities[1].record == six)
local a, b = sim.spawnOnPad(1, 6), sim.spawnOnPad(1, 6, "oni")
sim.merge(1, b.id, a.id)
check("merging a fighter counts its powers", sim.cities[1].record == sim.power(1) and sim.power(1) > six * 2.2)
local kept = sim.save(1)
sim.leave(1)
sim.join(1, kept)
check("the record comes back with the save", sim.cities[1].record == kept.record)
sim.leave(1)
sim.join(1, { best = 6 })
check("an older save gets a record from its best level", sim.cities[1].record == six)

-- Defenses
sim = fresh(1, 2)
sim.cities[1].shieldUntil, sim.cities[2].shieldUntil = 0, 0
sim.cities[1].coins = 1e15
check("only bases you own can be fortified", not sim.buyDefense(1, "outer1", "walls") and not sim.buyDefense(1, "outer2", "walls") and not sim.buyDefense(1, "nowhere", "walls"))
local function own(s, lane, id, level)
	local base = s.bases[id]
	for uid, unit in s.units do
		if unit.baseId == id then s.units[uid] = nil end
	end
	for _, tower in base.towers do tower.hp = 0 end
	local helper = s.spawnOnPad(lane, level)
	s.cities[lane].pads[helper.pad] = nil
	helper.pad, helper.baseId, helper.x, helper.z = nil, id, base.x, base.z
	run(s, 6)
	assert(base.owner == lane, "helper took the base")
	return base, helper
end
local base, holder = own(sim, 1, "outer1", 6)
local plainHp, before = base.towers[1].maxHp, sim.cities[1].coins
local cost = Config.defenseCost("outer1", "walls", 0, base.level, 6)
base.towers[1].hp = plainHp / 2
check("walls cost coins and strengthen towers without repairing them", sim.buyDefense(1, "outer1", "walls") and math.abs(before - sim.cities[1].coins - cost) < 1 and base.towers[1].maxHp == plainHp * 1.25 and base.towers[1].hp == plainHp * 0.625)
for _ = 1, 3 do sim.buyDefense(1, "outer1", "towers") end
check("up to three extra towers", #base.towers == 5 and not sim.buyDefense(1, "outer1", "towers") and base.defenses.towers == 3)
local apart = math.huge
for i, a in base.towers do
	for j, b in base.towers do
		if i < j then apart = math.min(apart, math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2)) end
	end
end
check("towers don't overlap", apart > 12)
check("Strengthen needs a better ninja", base.level == 6 and not sim.buyDefense(1, "outer1", "strength"))
give(sim, 1, 1, 12)
check("Strengthen follows your best ninja", sim.buyDefense(1, "outer1", "strength") and base.level == 11 and base.towers[1].maxHp == Config.hp(11) * 3 * 1.25)
sim.cities[1].coins = 0
check("defenses need coins", not sim.buyDefense(1, "outer1", "spikes") and not base.defenses.spikes)
sim.cities[1].coins = 1e15
sim.buyDefense(1, "outer1", "spikes")
sim.buyDefense(1, "outer1", "cannon")
local function visit(s, lane, level, x, z)
	local foe = s.spawnOnPad(lane, level)
	s.cities[lane].pads[foe.pad] = nil
	foe.pad, foe.baseId, foe.x, foe.z = nil, "outer1", x, z
	return foe
end
for _, tower in base.towers do tower.hp = 0 end
sim.units[holder.id] = nil
base.lastFight = sim.now
local foe = visit(sim, 2, 12, base.x, base.z)
local friend = visit(sim, 1, 12, base.x + 25, base.z)
friend.baseId = "outer1"
sim.step(0.1)
check("spikes hurt enemies only, and the cannon is silent without towers", math.abs(foe.maxHp - foe.hp - Config.damage(11) * Config.SPIKE_DAMAGE * 0.1) < 0.01 and friend.hp == friend.maxHp)
check("no building during an attack", not sim.buyDefense(1, "outer1", "walls") and base.defenses.walls == 1)
base.towers[1].hp = base.towers[1].maxHp
local pal = visit(sim, 2, 12, foe.x + 3, foe.z)
local hp1, hp2 = foe.hp, pal.hp
base.towers[1].nextShot = math.huge
sim.units[friend.id] = nil
sim.step(0.1)
check("the cannon hits a whole group", hp1 - foe.hp > Config.damage(11) * Config.CANNON_DAMAGE and hp2 - pal.hp > Config.damage(11) * Config.CANNON_DAMAGE)
foe.hp, pal.hp = foe.maxHp, pal.maxHp
foe.level, pal.level = 30, 30
foe.hp, pal.hp = 1e15, 1e15
for _, tower in base.towers do tower.hp = 0 end
run(sim, 6)
check("walls slow down a capture", base.owner == 1)
run(sim, 2)
check("losing the base destroys its defenses", base.owner == 2 and next(base.defenses) == nil and #base.towers == 2)

-- Does it help? The same attack on a plain and on a fortified base.
local function siege(attackers, fortified)
	local s = fresh(1, 2)
	s.cities[1].shieldUntil, s.cities[2].shieldUntil = 0, 0
	local b = own(s, 1, "inner1", 8)
	s.cities[1].coins = 1e15
	if fortified then
		for key in Config.Defenses do
			for _ = 1, 3 do s.buyDefense(1, "inner1", key) end
		end
	end
	for _ = 1, attackers do
		local u = s.spawnOnPad(2, 9)
		s.cities[2].pads[u.pad] = nil
		u.pad, u.baseId, u.x, u.z, u.route = nil, "main", b.x * 0.6, b.z * 0.6, { "inner1" }
	end
	for t = 1, 60 do
		run(s, 1)
		if b.owner == 2 then return t end
	end
	return nil
end
for _, n in { 3, 12 } do
	print("     " .. n .. " attackers a level higher: plain falls in", siege(n, false), "fortified in", siege(n, true))
end
check("a plain base falls to a small raid", siege(3, false) ~= nil)
check("a fortified base holds against it", siege(3, true) == nil)
check("a dozen stronger ninjas can still take a fortified base", siege(12, true) ~= nil)

-- The Robux store
sim = fresh(1)
give(sim, 1, 1, 5)
local plain = sim.income(1)
sim.cities[1].passes.riches = true
check("the Double Coins pass doubles income", sim.income(1) == plain * 2)
sim.cities[1].passes.riches = nil
local purse = sim.cities[1].coins
local seconds = Config.Store.coins_small.seconds
local pouch = Config.packCoins(5, seconds)
check("a coin pack pays by the player's level", sim.grant(1, "coins_small", "r1") ~= nil and sim.cities[1].coins == purse + pouch)
local fair = true
for _, item in Config.Store do
	fair = fair and item.price >= 1 and item.price <= 500
end
check("nothing costs more than 500 Robux", fair)
check("the same receipt never pays twice", sim.grant(1, "coins_small", "r1") == nil and sim.cities[1].coins == purse + pouch)
for id in sim.units do
	sim.units[id] = nil
end
sim.cities[1].pads = {}
sim.grant(1, "coins_small", "r2")
check("losing ninjas doesn't shrink a pack", sim.cities[1].coins == purse + pouch * 2)
local grows = true
for level = 2, Config.MAX_LEVEL do
	grows = grows and Config.packCoins(level, seconds) > Config.packCoins(level - 1, seconds) * 1.3
end
check("packs grow with every level", grows)
local tokens = sim.cities[1].tokens
sim.grant(1, "tokens_small", "r3")
check("token packs", sim.cities[1].tokens == tokens + Config.Store.tokens_small.tokens)
local paid = sim.save(1)
sim.leave(1)
sim.join(1, paid)
check("receipts are kept with the save", sim.grant(1, "tokens_small", "r3") == nil and sim.grant(1, "coins_small", "r1") == nil)
for i = 1, 150 do
	sim.grant(1, "tokens_small", "many" .. i)
end
check("only recent receipts are kept", #sim.cities[1].receipts == 100)
sim = fresh(1, 2)
give(sim, 1, 4, 1)
give(sim, 2, 4, 1)
sim.cities[1].passes.merger = true
run(sim, 4)
check("Auto Merge merges for its owner only", padCount(sim, 1) == 1 and padCount(sim, 2) == 4)
sim.cities[1].mergerOff = true
give(sim, 1, 2, 1)
run(sim, 4)
check("Auto Merge can be switched off", padCount(sim, 1) == 3)
sim = fresh(1, 2)
sim.cities[1].passes.swift = true
sim.cities[1].spawnAt, sim.cities[2].spawnAt = 0, 0
run(sim, 31)
check("Swift Spawning is faster", padCount(sim, 1) > padCount(sim, 2) * 1.3)

-- Daily Rewards
local day = 100
local function daily()
	local s = fresh(1)
	s.today = function() return day end
	return s
end
sim = daily()
local got = {}
local hooked = newSim(Config, { daily = function(lane, number, coins, tokens, level) table.insert(got, { number, coins + tokens, level }) end })
hooked.start()
hooked.today = function() return day end
hooked.join(1)
hooked.cities[1].best = 12
hooked.cities[1].streakDay = math.huge
hooked.cities[1].spawnAt = math.huge
local EVERY, ALL = Config.DAILY_EVERY, Config.DAILY_EVERY * #Config.Daily
check("the daily rewards cover three hours", ALL == 3 * 3600)
hooked.step(1) -- starts the day
hooked.cities[1].today = EVERY - 1
local before = hooked.cities[1].coins
hooked.step(0.5)
check("no reward early", #got == 0)
hooked.step(0.5)
check("gold after 15 minutes, by level", #got == 1 and got[1][2] == Config.packCoins(12, 300) and hooked.cities[1].coins >= before + got[1][2])
for n = 2, #Config.Daily do
	hooked.cities[1].today = EVERY * n - 0.5
	hooked.step(1)
end
local inOrder = #got == #Config.Daily
for n, entry in got do
	inOrder = inOrder and entry[1] == n
end
check("every reward once, in order", inOrder)
local kinds = {}
for _, unit in hooked.units do
	if unit.owner == 1 and unit.kind then
		kinds[unit.kind] = unit.level
	end
end
check("each fighter is closer to the best ninja", kinds.ronin == 9 and kinds.oni == 10 and kinds.master == 11)
local function worthOf(item)
	local worth = (item.seconds or 0) / 30 + (item.tokens or 0)
	return if item.kind then worth + Config.Market[item.kind].cost * 2 ^ (Config.Fighters[item.kind].below + item.above) else worth
end
local rising, last = true, 0
for _, item in Config.Daily do
	local worth = worthOf(item)
	rising = rising and worth > last
	last = worth
end
check("every daily reward is worth more than the one before", rising)
for _ = 1, 100 do
	hooked.step(20)
end
check("nothing more after three hours", #got == #Config.Daily and hooked.cities[1].today == ALL)
local kept = hooked.save(1)
hooked.leave(1)
kept.streakDay = math.huge
hooked.join(1, kept)
hooked.step(1)
check("rejoining gives nothing twice", #got == #Config.Daily)
day += 1
hooked.step(1)
hooked.cities[1].today = EVERY - 0.5
hooked.step(1)
check("a new day starts over", #got == #Config.Daily + 1 and got[#got][1] == 1)
sim.join(1, { best = 40, streakDay = math.huge })
sim.step(1)
sim.cities[1].today = ALL - 0.5
for pad = 1, Config.PADS do
	sim.spawnOnPad(1, 3)
end
sim.step(1)
local master = nil
for _, unit in sim.units do
	if unit.kind == "master" then
		master = unit
	end
end
check("a full city still gets its fighter", master ~= nil and master.level == Config.MAX_LEVEL - 1)
check("a prize fighter never passes the top level or falls below the starting one", Config.dailyLevel({ above = 3 }, Config.MAX_LEVEL, 0) == Config.MAX_LEVEL and Config.dailyLevel({ above = -3 }, 5, 4) == 5)

-- 7-Day Bonus
local bonus = {}
sim = newSim(Config, { streak = function(lane, number, coins, tokens, level) table.insert(bonus, { number, coins, tokens, level }) end })
sim.start()
day = 500
sim.today = function() return day end
local function visit() -- one short visit, saved and loaded again
	local saved = sim.cities[1] and sim.save(1)
	if saved then
		sim.leave(1)
	end
	sim.join(1, saved)
	sim.cities[1].spawnAt = math.huge
	sim.step(0.1)
	sim.step(0.1)
end
visit()
check("the first visit gets day 1", #bonus == 1 and bonus[1][1] == 1 and bonus[1][2] == Config.packCoins(1, Config.Streak[1].seconds))
visit()
check("one bonus a day", #bonus == 1)
for _ = 2, 6 do
	day += 1
	visit()
end
sim.cities[1].best = 10
local purse7, tokens7 = sim.cities[1].coins, sim.cities[1].tokens
day += 1
sim.step(0.1)
local prize = Config.Streak[7]
check("day 7 gives gold, shards and a fighter together", #bonus == 7 and bonus[7][1] == 7 and sim.cities[1].coins >= purse7 + Config.packCoins(10, prize.seconds) and sim.cities[1].tokens == tokens7 + prize.tokens and bonus[7][4] == 10)
day += 1
visit()
check("then a new week starts", bonus[8][1] == 1)
day += 2
visit()
check("missing one day is forgiven", bonus[9][1] == 2)
day += 3
visit()
check("missing two starts over", bonus[10][1] == 1)
day -= 1
visit()
check("a clock that goes back gives nothing", #bonus == 10)
local climbing, total, before7 = true, 0, 0
for i = 1, 6 do
	local worth = worthOf(Config.Streak[i])
	climbing = climbing and worth > before7
	before7 = worth
	total += worth
end
check("each day is worth more than the last", climbing)
check("day 7 is worth more than the other six together", worthOf(prize) > total)

-- Rebirth
do
	local sim = fresh(1, 2)
	local city = sim.cities[1]
	city.coins, city.speed, city.startLevel, city.tokens, city.best = 5000, 7, 9, 33, Config.REBIRTH_LEVEL - 1
	check("no rebirth before the level", not sim.rebirth(1) and city.coins == 5000)
	sim.spawnOnPad(1, Config.REBIRTH_LEVEL)
	sim.spawnOnPad(1, 5)
	sim.spawnOnPad(2, 5)
	sim.send(1, "outer1", "three")
	sim.bases.inner1.owner = 1
	city.passes.riches = true
	local record = city.record
	check("rebirth works at the level", sim.rebirth(1))
	local mine, theirs = 0, 0
	for _, unit in sim.units do
		if unit.owner == 1 then mine += 1 elseif unit.owner == 2 then theirs += 1 end
	end
	check("it clears your ninjas everywhere, and nobody else's", mine == 0 and next(city.pads) == nil and theirs == 1)
	check("it resets gold and upgrades", city.coins == Config.START_COINS and city.speed == 0 and city.startLevel == 0 and city.best == 1)
	check("it keeps shards, passes, bases and the record", city.tokens == 33 and city.passes.riches and sim.bases.inner1.owner == 1 and city.record == record)
	city.passes.riches = nil
	sim.bases.inner1.owner = 0
	check("gold comes faster", math.abs(sim.income(1) - Config.CITY_INCOME * 1.5) < 1e-6)
	check("ninjas come faster", math.abs(sim.spawnTime(1) - Config.SPAWN_TIME / 1.1) < 1e-6)
	city.spawnAt = sim.now
	run(sim, 20)
	check("new ninjas start at level 1", city.best == 1 and #sim.save(1).ninjas >= 4)
	check("your road is shielded", not sim.send(2, "outer1", "all"))
	check("the next one needs a higher level", Config.rebirthLevel(1) == Config.REBIRTH_LEVEL + Config.REBIRTH_LEVEL_STEP)
	local data = sim.save(1)
	sim.leave(1)
	check("rebirths are saved", sim.join(1, data).rebirths == 1)
	city = sim.cities[1]
	check("so is when the last one was", math.abs(city.rebornAt - os.time()) < 60)
	city.rebirths, city.best = 200, Config.MAX_LEVEL - 1
	check("later ones always need the top level", not sim.rebirth(1))
	city.best = Config.MAX_LEVEL
	check("there is no limit", sim.rebirth(1) and city.rebirths == 201 and sim.income(1) > 100 * Config.CITY_INCOME)
end

print(passed .. " checks passed")
