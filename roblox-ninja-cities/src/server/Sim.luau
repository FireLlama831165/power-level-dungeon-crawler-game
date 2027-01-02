--!strict
-- The rules of the game, with no Roblox objects in sight: merging, money, marching, fighting
-- and capturing. Main.server turns this into things you can see; tests/ runs it on its own.
export type Unit = {
	id: number,
	owner: number, -- lane number, 0 for unclaimed defenders
	level: number,
	kind: string?, -- a black market fighter, see Config.Fighters
	hp: number,
	maxHp: number,
	x: number,
	z: number,
	pad: number?, -- set while standing in the city
	baseId: string?, -- base it is standing at, or the last one it reached
	route: { string },
	recalled: boolean,
	lastHurt: number,
	fighting: boolean,
}
export type Tower = { x: number, z: number, hp: number, maxHp: number, lastHurt: number, nextShot: number }
export type Base = {
	id: string,
	kind: string,
	lane: number,
	step: number, -- 0 Main City, 1 inner, 2 outer, -1 Bonus City
	x: number,
	z: number,
	radius: number,
	owner: number,
	level: number,
	towers: { Tower },
	progress: number,
	capturer: number,
	lastFight: number,
	guard: number, -- level of its original defenders
	prize: string?, -- Bonus Cities only: "coins", "ninjas" or, under a Blood Moon, "shards"
	defenses: { [string]: number }, -- steps built of each of Config.Defenses
	nextBlast: number, -- when its cannon can fire again
	held: { [number]: number }, -- Bonus Cities only: seconds held by each lane
}
export type City = {
	lane: number,
	coins: number,
	speed: number,
	startLevel: number, -- upgrades bought, so ninjas spawn at startLevel + 1
	pads: { [number]: Unit },
	spawnAt: number,
	shieldUntil: number,
	throneTime: number,
	best: number,
	rebirths: number,
	rebornAt: number, -- when the last one was, in seconds since 1970. Of two players with as many, the first to get there leads
	record: number, -- power of the strongest ninja they have ever had
	tokens: number,
	played: number, -- seconds towards the next token
	day: number, -- the day `today` belongs to
	today: number, -- seconds played that day, up to the last daily reward
	streak: number, -- the last day of the 7-Day Bonus they got, 0 if none yet
	streakDay: number, -- the day they got it
	boosts: { [string]: number }, -- seconds left
	passes: { [string]: boolean }, -- owned from the Robux store
	mergerOff: boolean, -- Auto Merge switched off by its owner
	receipts: { string }, -- the latest Robux purchases handed over, so none is given twice
	bought: { [string]: boolean }, -- fighters already bought at this market
}

local MELEE = 5
local AGGRO = 16

return function(Config: any, hooks: { [string]: (...any) -> () }?)
	local on = hooks or {}
	local Sim = {
		now = 0,
		units = {} :: { [number]: Unit },
		bases = {} :: { [string]: Base },
		cities = {} :: { [number]: City },
		nextEvent = Config.EVENT_EVERY,
		eventEnds = 0, -- 0 when no event is on
		bloodFor = 0, -- seconds of Blood Moon at the next event, 0 for an ordinary one
		blood = false, -- whether the event that is on is a Blood Moon
		today = function(): number -- which day it is, in UTC
			return os.time() // 86400
		end,
		crowned = 0, -- lane of the player with the strongest ninja, see Sim.updateCrown
	}
	local eventCount = 0
	local nextId = 0

	local function emit(name: string, ...: any)
		if on[name] then
			on[name](...)
		end
	end

	local function distance(ax: number, az: number, bx: number, bz: number): number
		return math.sqrt((ax - bx) ^ 2 + (az - bz) ^ 2)
	end

	local function maxHealth(level: number, kind: string?): number
		return Config.hp(level) * (if kind then Config.Fighters[kind].hp else 1)
	end

	local function boosted(lane: number, boost: string): boolean
		local city = Sim.cities[lane]
		return city ~= nil and (city.boosts[boost] or 0) > 0
	end

	-- Damage per second, with fighter powers and War Drums.
	local function strength(unit: Unit): number
		local damage = Config.damage(unit.level)
		if unit.kind then
			damage *= Config.Fighters[unit.kind].damage
		end
		return if boosted(unit.owner, "war") then damage * Config.WAR_BOOST else damage
	end

	-- How strong one ninja is, for the crown and the leaderboards. A level 1 ninja is 10.
	local function ninjaPower(level: number, kind: string?): number
		local fighter = if kind then Config.Fighters[kind] else nil
		return 10 * Config.POWER_GROWTH ^ (level - 1) * (if fighter then math.sqrt(fighter.hp * fighter.damage) else 1)
	end

	-- Remembers the strongest ninja a player has ever had.
	local function noteRecord(unit: Unit)
		local city = Sim.cities[unit.owner]
		if city then
			city.record = math.max(city.record, ninjaPower(unit.level, unit.kind))
		end
	end

	local function newUnit(owner: number, level: number, x: number, z: number, kind: string?): Unit
		nextId += 1
		local hp = maxHealth(level, kind)
		local unit: Unit = {
			id = nextId,
			owner = owner,
			level = level,
			kind = kind,
			hp = hp,
			maxHp = hp,
			x = x,
			z = z,
			pad = nil,
			baseId = nil,
			route = {},
			recalled = false,
			lastHurt = -100,
			fighting = false,
		}
		Sim.units[unit.id] = unit
		noteRecord(unit)
		return unit
	end

	local function removeUnit(unit: Unit)
		Sim.units[unit.id] = nil
		if unit.pad then
			Sim.cities[unit.owner].pads[unit.pad] = nil
		end
	end

	-- Where unit stands when it has nothing to do at a base: one of three rings around the middle.
	local function restSpot(unit: Unit, base: Base): (number, number)
		local slot = unit.id % 24
		local angle = slot * 2.39996
		local reach = base.radius * (0.35 + 0.15 * (slot % 3))
		return base.x + math.cos(angle) * reach, base.z + math.sin(angle) * reach
	end

	---------------------------------------------------------------- bases

	local function towerHealth(base: Base): number
		return Config.hp(base.level) * Config.TOWER_HP * (1 + Config.WALL_HP * (base.defenses.walls or 0))
	end

	-- After the base gets stronger: towers keep the share of health they had, so this is no instant repair.
	local function refitTowers(base: Base)
		local maxHp = towerHealth(base)
		for _, tower in base.towers do
			tower.hp = tower.hp / tower.maxHp * maxHp
			tower.maxHp = maxHp
		end
	end

	-- An extra tower bought by the owner. These stand clear of the roads and the first towers.
	local function addTower(base: Base, number: number)
		local angle = if base.kind == "main" then (number - 0.75) * math.pi / 2 else Config.angle(base.lane) + ({ 0.25, 1.25, 0.75 })[number] * math.pi
		local hp = towerHealth(base)
		table.insert(base.towers, {
			x = base.x + math.cos(angle) * base.radius * 0.8,
			z = base.z + math.sin(angle) * base.radius * 0.8,
			hp = hp,
			maxHp = hp,
			lastHurt = -100,
			nextShot = 0,
		})
	end

	-- Gives a base its starting towers, and clears away anything its last owner built.
	local function setTowers(base: Base, level: number)
		base.level = level
		base.defenses = {}
		emit("defenses", base)
		local count = Config.Garrison[base.kind].towers
		base.towers = {}
		for i = 1, count do
			local angle = Config.angle(math.max(base.lane, 1)) + math.pi / count + (i - 1) / count * math.pi * 2
			local hp = towerHealth(base)
			base.towers[i] = {
				x = base.x + math.cos(angle) * base.radius * 0.8,
				z = base.z + math.sin(angle) * base.radius * 0.8,
				hp = hp,
				maxHp = hp,
				lastHurt = -100,
				nextShot = 0,
			}
		end
		emit("towers", base)
	end

	-- Hands a base back to its original defenders. Any ninjas still there walk home.
	function Sim.resetBase(base: Base)
		base.owner = 0
		base.progress = 0
		base.capturer = 0
		for _, unit in Sim.units do
			if not unit.pad and unit.owner > 0 and (unit.baseId == base.id or table.find(unit.route, base.id)) then
				Sim.sendHome(unit)
			elseif unit.owner == 0 and unit.baseId == base.id then
				Sim.units[unit.id] = nil
			end
		end
		local garrison = Config.Garrison[base.kind]
		setTowers(base, base.guard)
		local demons = base.prize == "shards"
		for _ = 1, if demons then Config.BLOOD_DEMONS else garrison.count do
			local unit = newUnit(0, base.guard, base.x, base.z, if demons then "demon" else nil)
			unit.baseId = base.id
			unit.x, unit.z = restSpot(unit, base)
		end
		emit("owner", base, 0)
	end

	local function addBase(id: string, kind: string, lane: number, step: number, x: number, z: number, radius: number): Base
		local base: Base = {
			id = id,
			kind = kind,
			lane = lane,
			step = step,
			x = x,
			z = z,
			radius = radius,
			owner = 0,
			level = 1,
			towers = {},
			progress = 0,
			capturer = 0,
			lastFight = -100,
			guard = Config.Garrison[kind].level,
			prize = nil,
			defenses = {},
			nextBlast = 0,
			held = {},
		}
		Sim.bases[id] = base
		return base
	end

	addBase("main", "main", 0, 0, 0, 0, Config.MAIN_RADIUS)
	for lane = 1, Config.MAX_PLAYERS do
		local x, z = Config.place(lane, Config.OUTER_DISTANCE, 0)
		addBase("outer" .. lane, "outer", lane, 2, x, z, Config.BASE_RADIUS)
		x, z = Config.place(lane, Config.INNER_DISTANCE, 0)
		addBase("inner" .. lane, "inner", lane, 1, x, z, Config.BASE_RADIUS)
	end

	function Sim.start()
		for _, base in Sim.bases do
			Sim.resetBase(base)
		end
	end

	---------------------------------------------------------------- routes

	local STEP_KIND = { "inner", "outer", "home" }
	local function nodeId(lane: number, step: number): string
		return if step == 0 then "main" else STEP_KIND[step] .. lane
	end

	-- Every stop after `from` up to and including `to`. All roads between lanes cross the Main City.
	local function buildRoute(fromLane: number, fromStep: number, toLane: number, toStep: number): { string }
		local route = {}
		if fromLane ~= toLane and fromStep > 0 and toStep > 0 then
			for step = fromStep - 1, 0, -1 do
				table.insert(route, nodeId(fromLane, step))
			end
			fromStep = 0
		end
		local lane = if toStep > 0 then toLane else fromLane
		local direction = if toStep > fromStep then 1 else -1
		if toStep ~= fromStep then
			for step = fromStep + direction, toStep, direction do
				table.insert(route, nodeId(lane, step))
			end
		end
		return route
	end
	Sim.buildRoute = buildRoute

	local RING_POINTS = Config.MAX_PLAYERS * 2

	-- Which point of the ring road a stop is on, or nil if it isn't on it.
	local function ringPoint(id: string): number?
		if string.sub(id, 1, 4) == "ring" then
			return tonumber(string.sub(id, 5))
		elseif string.sub(id, 1, 5) == "bonus" then
			return (tonumber(string.sub(id, 6)) :: number) * 2
		end
		return nil
	end

	local function nodePosition(id: string): (number, number)
		local base = Sim.bases[id]
		if base then
			return base.x, base.z
		end
		local point = ringPoint(id)
		if point then
			return Config.ringPosition(point)
		end
		return Config.place(tonumber(string.sub(id, 5)) :: number, Config.CITY_DISTANCE, 0)
	end

	-- Adds the stops after `from` up to `to`, going the shorter way round.
	local function addRing(route: { string }, from: number, to: number)
		local ahead = (to - from) % RING_POINTS
		local direction = if ahead <= RING_POINTS / 2 then 1 else -1
		while from ~= to do
			from = (from - 1 + direction) % RING_POINTS + 1
			table.insert(route, "ring" .. from)
		end
	end

	-- The full route from wherever a ninja is to a base, a Bonus City or "home".
	local function plan(unit: Unit, targetId: string): { string }
		local here = unit.route[1] or unit.baseId or ""
		local base = Sim.bases[here]
		local point = ringPoint(here)
		local gate = unit.owner * 2 - 1
		local goal = ringPoint(targetId)
		local lane, step = unit.owner, 3
		if not unit.pad and base and not point then
			lane, step = base.lane, base.step
		end

		local route: { string } = {}
		if goal then
			if point then
				addRing(route, point, goal)
			else
				if step < 3 then -- back along its own road to the ring
					route = buildRoute(lane, step, unit.owner, 2)
				end
				table.insert(route, "ring" .. gate)
				addRing(route, gate, goal)
			end
			if point == goal then
				table.insert(route, targetId)
			else
				route[#route] = targetId
			end
			return route
		end
		if point then
			addRing(route, point, gate)
		end
		local target = Sim.bases[targetId]
		local rest = if target then buildRoute(lane, step, target.lane, target.step) else buildRoute(lane, step, unit.owner, 3)
		table.move(rest, 1, #rest, #route + 1, route)
		if not target and route[#route] ~= "home" .. unit.owner then
			table.insert(route, "home" .. unit.owner)
		end
		return route
	end

	function Sim.sendHome(unit: Unit)
		unit.route = plan(unit, "home")
		unit.recalled = true
	end

	---------------------------------------------------------------- cities

	local function freePad(city: City): number?
		for pad = 1, Config.PADS do
			if not city.pads[pad] then
				return pad
			end
		end
		return nil
	end

	local function setLevel(unit: Unit, level: number)
		unit.level = level
		unit.maxHp = maxHealth(level, unit.kind)
		unit.hp = unit.maxHp
		local city = Sim.cities[unit.owner]
		city.best = math.max(city.best, level)
		noteRecord(unit)
	end

	local function putOnPad(city: City, unit: Unit, pad: number)
		unit.pad = pad
		unit.baseId = nil
		unit.route = {}
		unit.recalled = false
		unit.fighting = false
		unit.hp = unit.maxHp
		unit.x, unit.z = Config.padPosition(city.lane, pad)
		city.pads[pad] = unit
	end

	function Sim.spawnOnPad(lane: number, level: number, kind: string?): Unit?
		local city = Sim.cities[lane]
		local pad = freePad(city)
		if not pad then
			return nil
		end
		local unit = newUnit(lane, level, 0, 0, kind)
		putOnPad(city, unit, pad)
		city.best = math.max(city.best, level)
		return unit
	end

	-- Gives a player a ninja. If the city is full it waits at the gate for a free pad.
	local function award(lane: number, level: number, kind: string?)
		if not Sim.spawnOnPad(lane, level, kind) then
			local x, z = Config.ringPosition(lane * 2 - 1)
			Sim.sendHome(newUnit(lane, level, x, z, kind))
		end
	end

	function Sim.join(lane: number, save: any?): City
		local data = save or {}
		local city: City = {
			lane = lane,
			coins = data.coins or Config.START_COINS,
			speed = data.speed or 0,
			startLevel = data.startLevel or 0,
			pads = {} :: { [number]: Unit },
			spawnAt = Sim.now + 1,
			shieldUntil = Sim.now + Config.NEW_PLAYER_SHIELD,
			throneTime = data.throneTime or 0,
			best = data.best or 1,
			rebirths = data.rebirths or 0,
			rebornAt = data.rebornAt or os.time(),
			record = data.record or ninjaPower(data.best or 1), -- older saves only have the level
			tokens = data.tokens or 0,
			played = data.played or 0,
			day = data.day or 0,
			today = data.today or 0,
			streak = data.streak or 0,
			streakDay = data.streakDay or 0,
			boosts = data.boosts or {},
			passes = {},
			mergerOff = data.mergerOff == true,
			receipts = data.receipts or {},
			bought = {},
		}
		Sim.cities[lane] = city
		for _, saved in data.ninjas or {} do
			if type(saved) == "table" then
				Sim.spawnOnPad(lane, saved.level, if Config.Fighters[saved.kind] then saved.kind else nil)
			else
				Sim.spawnOnPad(lane, saved)
			end
		end
		-- A fresh start on your own road, even if someone took it while the city was empty.
		Sim.resetBase(Sim.bases["outer" .. lane])
		Sim.resetBase(Sim.bases["inner" .. lane])
		return city
	end

	function Sim.leave(lane: number)
		for id, unit in Sim.units do
			if unit.owner == lane then
				Sim.units[id] = nil
			end
		end
		Sim.cities[lane] = nil
		for _, base in Sim.bases do
			base.held[lane] = nil
			if base.owner == lane then
				Sim.resetBase(base)
			end
		end
	end

	-- What gets written to the DataStore. The strongest ninjas are kept, wherever they were.
	function Sim.save(lane: number): any
		local city = Sim.cities[lane]
		local mine: { Unit } = {}
		for _, unit in Sim.units do
			if unit.owner == lane then
				table.insert(mine, unit)
			end
		end
		table.sort(mine, function(a: Unit, b: Unit)
			if a.level ~= b.level then
				return a.level > b.level
			end
			return a.kind ~= nil and b.kind == nil
		end)
		-- An ordinary ninja is saved as just its level, a fighter as its level and kind.
		local ninjas: { any } = {}
		for i, unit in mine do
			ninjas[i] = if unit.kind then { level = unit.level, kind = unit.kind } else unit.level
		end
		for i = #ninjas, Config.PADS + 1, -1 do
			ninjas[i] = nil
		end
		return {
			coins = math.floor(city.coins),
			speed = city.speed,
			startLevel = city.startLevel,
			throneTime = math.floor(city.throneTime),
			best = city.best,
			rebirths = city.rebirths,
			rebornAt = city.rebornAt,
			record = city.record,
			tokens = city.tokens,
			played = math.floor(city.played),
			day = city.day,
			today = math.floor(city.today),
			streak = city.streak,
			streakDay = city.streakDay,
			boosts = table.clone(city.boosts),
			mergerOff = city.mergerOff,
			receipts = table.clone(city.receipts),
			ninjas = ninjas,
		}
	end

	function Sim.multiplier(lane: number): (number, number)
		local total, owned = 1, 0
		for _, base in Sim.bases do
			if base.owner == lane and base.kind ~= "bonus" then
				owned += 1
				total += if base.kind == "main" then Config.MAIN_MULTIPLIER else Config.BASE_MULTIPLIER
			end
		end
		return total, owned
	end

	function Sim.income(lane: number): number
		local total = Config.CITY_INCOME
		for _, unit in Sim.units do
			if unit.owner == lane then
				total += Config.ninjaIncome(unit.level)
			end
		end
		total *= (Sim.multiplier(lane)) * (Config.rebirthBonus(Sim.cities[lane].rebirths))
		if Sim.cities[lane].passes.riches then
			total *= Config.PASS_MONEY
		end
		return if boosted(lane, "money") then total * Config.MONEY_BOOST else total
	end

	-- Hands over something bought with Robux. Returns what to tell the player, or nil if they already have it.
	function Sim.grant(lane: number, key: string, receipt: string): string?
		local city, item = Sim.cities[lane], Config.Store[key]
		if table.find(city.receipts, receipt) then
			return nil
		end
		table.insert(city.receipts, receipt)
		if #city.receipts > 100 then
			table.remove(city.receipts, 1)
		end
		if item.seconds then
			local amount = Config.packCoins(city.best, item.seconds)
			city.coins += amount
			return "You got " .. Config.short(amount) .. " gold. Thank you!"
		end
		city.tokens += item.tokens
		return "You got " .. item.tokens .. " Shadow Shards. Thank you!"
	end

	-- The strength of a player's single strongest ninja, at home or in the field.
	function Sim.power(lane: number): number
		local best = 0
		for _, unit in Sim.units do
			if unit.owner == lane then
				best = math.max(best, ninjaPower(unit.level, unit.kind))
			end
		end
		return best
	end

	-- Works out who wears the crown. Returns their lane, or 0 while nobody has any ninjas.
	-- On a tie the crown stays where it is: a rival needs a stronger ninja to take it.
	function Sim.updateCrown(): number
		local holder = Sim.crowned
		local best = if Sim.cities[holder] then Sim.power(holder) else 0
		if best == 0 then
			holder = 0
		end
		for lane in Sim.cities do
			local power = Sim.power(lane)
			if power > best then
				holder, best = lane, power
			end
		end
		Sim.crowned = holder
		return holder
	end

	function Sim.merge(lane: number, fromId: number, intoId: number): boolean
		local from, into = Sim.units[fromId], Sim.units[intoId]
		if not from or not into or from == into or from.owner ~= lane or into.owner ~= lane then
			return false
		end
		if not from.pad or not into.pad or from.level ~= into.level or into.level >= Config.MAX_LEVEL then
			return false
		end
		into.kind = into.kind or from.kind
		removeUnit(from)
		setLevel(into, into.level + 1)
		emit("merged", into)
		return true
	end

	-- Merges pairs, weakest first, until nothing in the city matches. Two fighters are only paired up if they
	-- are the same kind, because otherwise one would lose its powers; players can still choose to do that by hand.
	function Sim.mergeAll(lane: number): number
		local city = Sim.cities[lane]
		local merges = 0
		for level = 1, Config.MAX_LEVEL - 1 do
			local plain: { Unit }, fighters: { Unit } = {}, {}
			for pad = 1, Config.PADS do
				local unit = city.pads[pad]
				if unit and unit.level == level then
					table.insert(if unit.kind then fighters else plain, unit)
				end
			end
			while #plain > 0 and #plain + #fighters > 1 do
				local from = table.remove(plain) :: Unit
				local into = (table.remove(fighters) or table.remove(plain)) :: Unit
				Sim.merge(lane, from.id, into.id)
				merges += 1
			end
			local waiting: { [string]: Unit } = {}
			for _, unit in fighters do
				local kind = unit.kind :: string
				local twin = waiting[kind]
				if unit.level == level and Sim.units[unit.id] then
					if twin then
						Sim.merge(lane, unit.id, twin.id)
						merges += 1
						waiting[kind] = nil :: any
					else
						waiting[kind] = unit
					end
				end
			end
		end
		return merges
	end

	function Sim.buyMarket(lane: number, key: string): (boolean, string)
		local city = Sim.cities[lane]
		local item = Config.Market[key]
		if Sim.eventEnds == 0 then
			return false, "The Black Market is closed."
		elseif city.bought[key] then
			return false, "Sold out until the next Black Market."
		elseif city.tokens < item.cost then
			return false, "You need " .. item.cost - city.tokens .. " more Shadow Shards."
		end
		city.tokens -= item.cost
		if item.type == "boost" then
			city.boosts[key] = (city.boosts[key] or 0) + item.seconds
			if key == "spawn" then
				city.spawnAt = math.min(city.spawnAt, Sim.now + Sim.spawnTime(lane))
			end
			return true, item.name .. " is active!"
		end
		city.bought[key] = true
		local level = Config.fighterLevel(key, city.best, city.startLevel)
		award(lane, level, key)
		return true, "A Lv " .. level .. " " .. item.name .. " has joined your city!"
	end

	function Sim.buy(lane: number, key: string): (boolean, string)
		local city = Sim.cities[lane]
		local owned = if key == "speed" then city.speed else city.startLevel
		local cost = Config.upgradeCost(key, owned)
		if not cost then
			return false, "That upgrade is maxed out!"
		end
		if city.coins < cost then
			return false, "You need " .. Config.short(cost - city.coins) .. " more gold."
		end
		city.coins -= cost
		if key == "speed" then
			city.speed += 1
			city.spawnAt = math.min(city.spawnAt, Sim.now + Sim.spawnTime(lane))
		else
			city.startLevel += 1
			-- Lift weaker ninjas too, so they can still merge with the new ones.
			for _, unit in city.pads do
				if unit.level <= city.startLevel then
					setLevel(unit, city.startLevel + 1)
				end
			end
		end
		return true, Config.Upgrades[key].name .. " upgraded!"
	end

	-- Seconds between new ninjas, with everything that speeds it up.
	function Sim.spawnTime(lane: number): number
		local city = Sim.cities[lane]
		local _, faster = Config.rebirthBonus(city.rebirths)
		return Config.spawnTime(city.speed) / faster / (if boosted(lane, "spawn") then Config.SPAWN_BOOST else 1) / (if city.passes.swift then Config.PASS_SPAWN else 1)
	end

	-- Starts a player again with no ninjas, gold or upgrades, but faster growth for good. Shadow Shards, boosts, passes,
	-- bases, daily rewards and their best-ever record stay. They are shielded while they get going again.
	function Sim.rebirth(lane: number): (boolean, string)
		local city = Sim.cities[lane]
		local needed = Config.rebirthLevel(city.rebirths)
		if city.best < needed then
			return false, "You need a level " .. needed .. " ninja to be reborn."
		end
		for _, unit in Sim.units do
			if unit.owner == lane then
				removeUnit(unit)
			end
		end
		city.rebirths += 1
		city.rebornAt = os.time()
		city.coins = Config.START_COINS
		city.speed = 0
		city.startLevel = 0
		city.best = 1
		city.spawnAt = Sim.now + 1
		city.shieldUntil = Sim.now + Config.NEW_PLAYER_SHIELD
		local gold, faster = Config.rebirthBonus(city.rebirths)
		return true, string.format("Reborn! You now earn x%.1f gold and ninjas appear x%.1f as fast, for good.", gold, faster)
	end

	---------------------------------------------------------------- armies

	function Sim.fieldCount(lane: number): number
		local count = 0
		for _, unit in Sim.units do
			if unit.owner == lane and not unit.pad then
				count += 1
			end
		end
		return count
	end

	-- amount: "three", "half" or "all" pick from the city, strongest first. "field" moves everyone already out.
	function Sim.send(lane: number, targetId: string, amount: string): (boolean, string)
		local target = Sim.bases[targetId]
		if not target then
			return false, "You can't attack that."
		end
		local laneOwner = Sim.cities[target.lane]
		if target.lane ~= lane and target.owner ~= lane and laneOwner and Sim.now < laneOwner.shieldUntil then
			local left = math.ceil(laneOwner.shieldUntil - Sim.now)
			return false, "New player shield: " .. left .. "s left on that base."
		end

		local army: { Unit } = {}
		for _, unit in Sim.units do
			if unit.owner == lane and (unit.pad ~= nil) ~= (amount == "field") then
				table.insert(army, unit)
			end
		end
		if #army == 0 then
			return false, if amount == "field" then "You have no ninjas in the field." else "Your city has no ninjas yet."
		end
		table.sort(army, function(a: Unit, b: Unit)
			return if a.level == b.level then a.id < b.id else a.level > b.level
		end)

		local count = #army
		if amount == "three" then
			count = math.min(3, count)
		elseif amount == "half" then
			count = math.ceil(count / 2)
		end
		if amount ~= "field" then
			count = math.min(count, Config.MAX_FIELD_NINJAS - Sim.fieldCount(lane))
			if count <= 0 then
				return false, "Your army is full. Recall some ninjas first."
			end
		end

		for i = 1, count do
			local unit = army[i]
			local heading = unit.route[1]
			unit.route = plan(unit, targetId)
			if heading and string.sub(heading, 1, 4) ~= "home" and unit.route[1] ~= heading then
				table.insert(unit.route, 1, heading) -- finish the stretch of road it is on
			end
			unit.recalled = false
			if unit.pad then
				Sim.cities[lane].pads[unit.pad] = nil
				unit.pad = nil
			end
		end
		return true, count .. (if count == 1 then " ninja is" else " ninjas are") .. " on the way!"
	end

	function Sim.recall(lane: number): (boolean, string)
		local count = 0
		for _, unit in Sim.units do
			if unit.owner == lane and not unit.pad then
				if not unit.recalled then
					Sim.sendHome(unit)
				end
				count += 1
			end
		end
		if count == 0 then
			return false, "You have no ninjas in the field."
		end
		return true, count .. (if count == 1 then " ninja is" else " ninjas are") .. " coming home."
	end

	---------------------------------------------------------------- each tick

	local function walk(unit: Unit, x: number, z: number, dt: number): boolean
		local d = distance(unit.x, unit.z, x, z)
		local step = Config.MARCH_SPEED * dt
		if d <= step then
			unit.x, unit.z = x, z
			return true
		end
		unit.x += (x - unit.x) / d * step
		unit.z += (z - unit.z) / d * step
		return false
	end

	local function arriveHome(unit: Unit)
		local city = Sim.cities[unit.owner]
		local pad = freePad(city)
		if pad then
			putOnPad(city, unit, pad)
			return
		end
		for _, other in city.pads do
			if other.level == unit.level and other.level < Config.MAX_LEVEL and not (other.kind and unit.kind) then
				other.kind = other.kind or unit.kind
				Sim.units[unit.id] = nil
				setLevel(other, other.level + 1)
				emit("merged", other)
				return
			end
		end
		-- City is full: wait at the gate until a pad opens up.
	end

	local function stepUnit(unit: Unit, field: { Unit }, dt: number, damage: { [any]: number })
		local heading = unit.route[1]
		local base = Sim.bases[heading or unit.baseId or ""]
		local hostile = base ~= nil and base.owner ~= unit.owner and not unit.recalled and unit.owner > 0
		local atBase = base ~= nil and distance(unit.x, unit.z, base.x, base.z) <= base.radius

		unit.fighting = false
		local enemy: Unit? = nil
		if not unit.recalled then
			-- Inside a base, both sides can see right across it.
			local sight = if base and atBase then base.radius * 1.6 else AGGRO
			for _, other in field do
				if other.owner ~= unit.owner then
					local d = distance(unit.x, unit.z, other.x, other.z)
					-- Unclaimed defenders never chase anyone out of their base.
					local leash = unit.owner > 0 or (base and distance(other.x, other.z, base.x, base.z) <= base.radius)
					if d < sight and leash then
						sight = d
						enemy = other
					end
				end
			end
		end
		if enemy then
			if distance(unit.x, unit.z, enemy.x, enemy.z) > MELEE then
				walk(unit, enemy.x, enemy.z, dt)
			else
				unit.fighting = true
				damage[enemy] = (damage[enemy] or 0) + strength(unit) * dt
			end
			return
		end

		if hostile and atBase and base then
			local nearest: Tower? = nil
			local best = math.huge
			for _, tower in base.towers do
				local d = distance(unit.x, unit.z, tower.x, tower.z)
				if tower.hp > 0 and d < best then
					best = d
					nearest = tower
				end
			end
			if nearest then
				if best > MELEE then
					walk(unit, nearest.x, nearest.z, dt)
				else
					unit.fighting = true
					damage[nearest] = (damage[nearest] or 0) + strength(unit) * dt
				end
			else
				local x, z = restSpot(unit, base)
				walk(unit, x, z, dt)
			end
			return
		end

		if not heading then
			if base then
				local x, z = restSpot(unit, base)
				walk(unit, x, z, dt)
			end
			return
		end

		local goalX, goalZ = nodePosition(heading)
		local onRing = ringPoint(heading) ~= nil
		if base or onRing then
			-- March in a loose column instead of one on top of another.
			local side = (unit.id % 5 - 2) * (if onRing then 2 else 3)
			local d = math.max(1, distance(unit.x, unit.z, goalX, goalZ))
			local sideX, sideZ = (goalZ - unit.z) / d, (unit.x - goalX) / d
			if d > 15 then
				goalX += sideX * side
				goalZ += sideZ * side
			end
		end
		if walk(unit, goalX, goalZ, dt) then
			if base or onRing then
				unit.baseId = if base then heading else nil
				table.remove(unit.route, 1)
			else
				arriveHome(unit)
			end
		end
	end

	local function stepTowers(base: Base, field: { Unit }, damage: { [any]: number })
		for _, tower in base.towers do
			if tower.hp > 0 and Sim.now >= tower.nextShot then
				local target: Unit? = nil
				local range = Config.TOWER_RANGE
				for _, unit in field do
					local d = distance(unit.x, unit.z, tower.x, tower.z)
					if unit.owner ~= base.owner and d < range then
						range = d
						target = unit
					end
				end
				if target then
					tower.nextShot = Sim.now + 1
					damage[target] = (damage[target] or 0) + Config.damage(base.level) * Config.TOWER_DAMAGE
					emit("shot", tower, target)
				end
			end
		end
	end

	-- Spikes hurt every enemy in the base. The cannon bursts among them, until every tower has fallen.
	local function stepDefenses(base: Base, field: { Unit }, dt: number, damage: { [any]: number })
		local spikes, cannon = base.defenses.spikes or 0, base.defenses.cannon or 0
		if base.owner == 0 or spikes + cannon == 0 then
			return
		end
		if spikes > 0 then
			for _, unit in field do
				if unit.owner ~= base.owner and distance(unit.x, unit.z, base.x, base.z) <= base.radius then
					damage[unit] = (damage[unit] or 0) + Config.damage(base.level) * Config.SPIKE_DAMAGE * spikes * dt
				end
			end
		end
		if cannon == 0 or Sim.now < base.nextBlast then
			return
		end
		local standing = false
		for _, tower in base.towers do
			standing = standing or tower.hp > 0
		end
		local target: Unit? = nil
		local range = Config.CANNON_RANGE
		for _, unit in field do
			local d = distance(unit.x, unit.z, base.x, base.z)
			if unit.owner ~= base.owner and d < range then
				range = d
				target = unit
			end
		end
		if standing and target then
			base.nextBlast = Sim.now + Config.CANNON_EVERY
			for _, unit in field do
				if unit.owner ~= base.owner and distance(unit.x, unit.z, target.x, target.z) <= Config.CANNON_BLAST then
					damage[unit] = (damage[unit] or 0) + Config.damage(base.level) * Config.CANNON_DAMAGE * cannon
				end
			end
			emit("blast", base, target)
		end
	end

	-- Builds the next step of a defense at a base the player owns.
	function Sim.buyDefense(lane: number, id: string, key: string): (boolean, string)
		local base, city = Sim.bases[id], Sim.cities[lane]
		local item = Config.Defenses[key]
		if not base or not item or base.owner ~= lane or base.kind == "bonus" then
			return false, "You can only build defenses at bases you own."
		end
		local built = base.defenses[key] or 0
		local cost = Config.defenseCost(id, key, built, base.level, city.best)
		if not cost then
			return false, if key == "strength" then "Get a stronger ninja to strengthen this base further." else item.name .. " can't go any higher here."
		end
		for _, unit in Sim.units do
			if not unit.pad and unit.owner > 0 and unit.owner ~= lane and distance(unit.x, unit.z, base.x, base.z) <= base.radius + 10 then
				return false, "You can't build there while it is under attack!"
			end
		end
		if city.coins < cost then
			return false, "You need " .. Config.short(cost) .. " gold for that."
		end
		city.coins -= cost
		if key == "strength" then
			base.level = Config.strengthLevel(id, city.best)
			refitTowers(base)
			return true, Config.baseName(id) .. " is now level " .. base.level .. "!"
		end
		base.defenses[key] = built + 1
		if key == "walls" then
			refitTowers(base)
		elseif key == "towers" then
			addTower(base, built + 1)
			emit("towers", base)
		end
		emit("defenses", base)
		return true, item.name .. " built at the " .. Config.baseName(id) .. "!"
	end

	local function stepCapture(base: Base, field: { Unit }, dt: number)
		local capturer, contested, defended, strongest = 0, false, false, 1
		for _, unit in field do
			if not unit.recalled and distance(unit.x, unit.z, base.x, base.z) <= base.radius then
				if unit.owner == base.owner then
					defended = true
				elseif unit.owner > 0 and (unit.route[1] == base.id or unit.baseId == base.id) then
					if capturer ~= 0 and capturer ~= unit.owner then
						contested = true
					end
					capturer = unit.owner
					strongest = math.max(strongest, unit.level)
				end
			end
		end
		for _, tower in base.towers do
			if tower.hp > 0 then
				defended = true
			end
		end
		if capturer == 0 or contested or defended then
			base.progress = math.max(0, base.progress - dt / Config.CAPTURE_TIME)
			return
		end
		if base.capturer ~= capturer then
			base.capturer = capturer
			base.progress = 0
		end
		base.progress += dt / (Config.CAPTURE_TIME + Config.WALL_CAPTURE * (base.defenses.walls or 0))
		if base.progress >= 1 then
			local previous = base.owner
			base.owner = capturer
			base.progress = 0
			base.capturer = 0
			-- Smaller bases get towers as strong as their new owner. Those of the Main City and Bonus
			-- Cities never grow, and nobody heals in the Main City, so a king can always be worn down.
			local grows = base.kind == "inner" or base.kind == "outer"
			setTowers(base, if grows then math.max(strongest, base.guard) else base.guard)
			emit("owner", base, previous)
		end
	end

	local function regen(thing: any, dt: number)
		if thing.hp > 0 and thing.hp < thing.maxHp and Sim.now - thing.lastHurt > Config.REGEN_DELAY then
			thing.hp = math.min(thing.maxHp, thing.hp + thing.maxHp * Config.REGEN * dt)
		end
	end

	---------------------------------------------------------------- Bonus Cities

	-- Who has held a Bonus City longest so far, and for how many seconds.
	function Sim.leader(base: Base): (number, number)
		local leader, longest = 0, 0
		for lane, seconds in base.held do
			if seconds > longest then
				leader, longest = lane, seconds
			end
		end
		return leader, longest
	end

	-- Prizes depend on the winner, so they stay worth having at every level.
	function Sim.prize(lane: number, kind: string): (number, number)
		local city = Sim.cities[lane]
		if kind == "ninjas" then
			local level = math.max(city.best - Config.PRIZE_NINJAS_BELOW, city.startLevel + 1)
			return Config.PRIZE_NINJAS, math.min(level, Config.MAX_LEVEL)
		end
		if kind == "shards" then
			return Config.bloodShards(city.best), 0
		end
		local byIncome = Sim.income(lane) * Config.PRIZE_INCOME_SECONDS
		local byBest = Config.ninjaIncome(city.best) * Config.PRIZE_BEST_NINJA_SECONDS
		return math.floor(math.max(byIncome, byBest)), 0
	end

	-- bloodFor: how many seconds of Blood Moon there are, if it is one.
	function Sim.startEvent(bloodFor: number?)
		Sim.blood = (bloodFor or 0) > 0
		local weakest, strongest = Config.MAX_LEVEL, 1
		for _, city in Sim.cities do
			weakest = math.min(weakest, city.best)
			strongest = math.max(strongest, city.best)
			table.clear(city.bought)
		end
		eventCount += 1
		Sim.eventEnds = Sim.now + (if Sim.blood then bloodFor :: number else Config.EVENT_LENGTH)
		local spacing = Config.MAX_PLAYERS // Config.EVENT_CITIES
		for i = 1, Config.EVENT_CITIES do
			local gap = (i - 1) * spacing + eventCount % spacing + 1
			local x, z = Config.ringPosition(gap * 2)
			local base = addBase("bonus" .. gap, "bonus", 0, -1, x, z, Config.BASE_RADIUS)
			base.guard = math.max(1, if Sim.blood then strongest - Config.BLOOD_GUARD_BELOW else weakest - Config.EVENT_GUARD_BELOW)
			base.prize = if Sim.blood then "shards" elseif (i + eventCount // spacing) % 2 == 0 then "coins" else "ninjas"
			emit("bonusStart", base)
			Sim.resetBase(base)
		end
		emit("eventStart", Sim.blood)
	end

	function Sim.endEvent()
		Sim.eventEnds = 0
		Sim.blood = false
		local ending: { Base } = {}
		for _, base in Sim.bases do
			if base.kind == "bonus" then
				table.insert(ending, base)
			end
		end
		for _, base in ending do
			for id, unit in Sim.units do
				if unit.owner == 0 and unit.baseId == base.id then
					Sim.units[id] = nil
				elseif not unit.pad and (unit.baseId == base.id or table.find(unit.route, base.id)) then
					Sim.sendHome(unit)
				end
			end
			Sim.bases[base.id] = nil
			local winner, seconds = Sim.leader(base)
			local amount, level = 0, 0
			if winner > 0 then
				local prize = base.prize :: string
				amount, level = Sim.prize(winner, prize)
				if prize == "coins" then
					Sim.cities[winner].coins += amount
				elseif prize == "shards" then
					Sim.cities[winner].tokens += amount
				else
					for _ = 1, amount do
						award(winner, level)
					end
				end
			end
			emit("bonusEnd", base, winner, seconds, amount, level)
		end
	end

	local function stepEvent(dt: number)
		if Sim.eventEnds > 0 then
			for _, base in Sim.bases do
				if base.kind == "bonus" and base.owner > 0 then
					base.held[base.owner] = (base.held[base.owner] or 0) + dt
				end
			end
			if Sim.now >= Sim.eventEnds then
				Sim.endEvent()
			end
		end
		if Sim.now >= Sim.nextEvent then
			local bloodFor = Sim.bloodFor
			local starting = Sim.eventEnds == 0 and next(Sim.cities) ~= nil
			if on.schedule then -- the real game goes by the clock, see Main
				local wait: number, blood: number = (on.schedule :: any)(starting)
				Sim.bloodFor = blood
				Sim.nextEvent = Sim.now + wait
			else
				Sim.nextEvent += Config.EVENT_EVERY
			end
			if starting then
				Sim.startEvent(bloodFor)
			end
		end
	end

	---------------------------------------------------------------- Daily Rewards

	-- Hands over everything in a reward. Returns the gold, the shards and the level of the fighter, 0 for what isn't in it.
	local function handOver(lane: number, item: any): (number, number, number)
		local city = Sim.cities[lane]
		local coins = if item.seconds then Config.packCoins(city.best, item.seconds) else 0
		local tokens = item.tokens or 0
		local level = 0
		city.coins += coins
		city.tokens += tokens
		if item.kind then
			level = Config.dailyLevel(item, city.best, city.startLevel)
			award(lane, level, item.kind)
		end
		return coins, tokens, level
	end

	-- The 7-Day Bonus, for the first moment of play each day.
	local function stepStreak(lane: number, city: City)
		local day = Sim.today()
		if day <= city.streakDay then
			return
		end
		local missed = day - city.streakDay - 1
		city.streak = if missed <= Config.STREAK_GRACE then city.streak % #Config.Streak + 1 else 1
		city.streakDay = day
		emit("streak", lane, city.streak, handOver(lane, Config.Streak[city.streak]))
	end

	local function stepDaily(lane: number, city: City, dt: number)
		local day = Sim.today()
		if city.day ~= day then
			city.day = day
			city.today = 0
		end
		local before = city.today // Config.DAILY_EVERY
		city.today = math.min(city.today + dt, Config.DAILY_EVERY * #Config.Daily)
		for number = before + 1, city.today // Config.DAILY_EVERY do
			emit("daily", lane, number, handOver(lane, Config.Daily[number]))
		end
	end

	local nextMerge = 0
	function Sim.step(dt: number)
		Sim.now += dt
		stepEvent(dt)
		if Sim.now >= nextMerge then
			nextMerge = Sim.now + Config.PASS_MERGE_EVERY
			for lane, city in Sim.cities do
				if city.passes.merger and not city.mergerOff then
					Sim.mergeAll(lane)
				end
			end
		end

		for lane, city in Sim.cities do
			city.coins += Sim.income(lane) * dt
			if Sim.bases.main.owner == lane then
				city.throneTime += dt
			end
			city.played += dt
			if city.played >= Config.TOKEN_TIME then
				city.played -= Config.TOKEN_TIME
				city.tokens += 1
			end
			stepStreak(lane, city)
			stepDaily(lane, city, dt)
			if Sim.now >= city.spawnAt then
				Sim.spawnOnPad(lane, city.startLevel + 1)
				city.spawnAt = Sim.now + Sim.spawnTime(lane)
			end
		end

		for _, city in Sim.cities do
			for boost, left in city.boosts do
				city.boosts[boost] = if left > dt then left - dt else nil
			end
		end

		local field: { Unit } = {}
		for _, unit in Sim.units do
			if not unit.pad then
				table.insert(field, unit)
			end
		end
		-- Damage is added up first and dealt together, so moving first is no advantage.
		local damage: { [any]: number } = {}
		for _, unit in field do
			stepUnit(unit, field, dt, damage)
		end
		for _, base in Sim.bases do
			stepTowers(base, field, damage)
			stepDefenses(base, field, dt, damage)
		end
		for thing, amount in damage do
			thing.hp -= amount
			thing.lastHurt = Sim.now
		end

		local alive: { Unit } = {}
		for _, unit in field do
			if unit.hp <= 0 then
				Sim.units[unit.id] = nil
				emit("died", unit)
			elseif Sim.units[unit.id] and not unit.pad then
				if unit.owner == 0 or unit.baseId ~= "main" or #unit.route > 0 then
					regen(unit, dt)
				end
				table.insert(alive, unit)
			end
		end
		for _, base in Sim.bases do
			for _, tower in base.towers do
				if tower.lastHurt == Sim.now then
					base.lastFight = Sim.now
				end
			end
			stepCapture(base, alive, dt)
			for _, tower in base.towers do
				regen(tower, dt)
				if tower.hp <= 0 and base.progress == 0 and Sim.now - base.lastFight > Config.TOWER_REBUILD_TIME then
					tower.hp = tower.maxHp
				end
			end
		end
	end

	return Sim
end
