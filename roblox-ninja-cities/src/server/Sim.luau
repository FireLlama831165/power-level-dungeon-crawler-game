--!strict
-- The rules of the game, with no Roblox objects in sight: merging, money, marching, fighting
-- and capturing. Main.server turns this into things you can see; tests/ runs it on its own.
export type Unit = {
	id: number,
	owner: number, -- lane number, 0 for unclaimed defenders
	level: number,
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
	step: number, -- 0 Main City, 1 inner, 2 outer
	x: number,
	z: number,
	radius: number,
	owner: number,
	level: number,
	towers: { Tower },
	progress: number,
	capturer: number,
	lastFight: number,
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
	}
	local nextId = 0

	local function emit(name: string, ...: any)
		if on[name] then
			on[name](...)
		end
	end

	local function distance(ax: number, az: number, bx: number, bz: number): number
		return math.sqrt((ax - bx) ^ 2 + (az - bz) ^ 2)
	end

	local function newUnit(owner: number, level: number, x: number, z: number): Unit
		nextId += 1
		local hp = Config.hp(level)
		local unit: Unit = {
			id = nextId,
			owner = owner,
			level = level,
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

	local function setTowers(base: Base, level: number)
		base.level = level
		local count = Config.Garrison[base.kind].towers
		base.towers = {}
		for i = 1, count do
			local angle = Config.angle(math.max(base.lane, 1)) + math.pi / count + (i - 1) / count * math.pi * 2
			local hp = Config.hp(level) * Config.TOWER_HP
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
		setTowers(base, garrison.level)
		for _ = 1, garrison.count do
			local unit = newUnit(0, garrison.level, base.x, base.z)
			unit.baseId = base.id
			unit.x, unit.z = restSpot(unit, base)
		end
		emit("owner", base, 0)
	end

	local function addBase(id: string, kind: string, lane: number, step: number, out: number, radius: number)
		local x, z = 0, 0
		if lane > 0 then
			x, z = Config.place(lane, out, 0)
		end
		Sim.bases[id] = {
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
		}
	end

	addBase("main", "main", 0, 0, 0, Config.MAIN_RADIUS)
	for lane = 1, Config.MAX_PLAYERS do
		addBase("outer" .. lane, "outer", lane, 2, Config.OUTER_DISTANCE, Config.BASE_RADIUS)
		addBase("inner" .. lane, "inner", lane, 1, Config.INNER_DISTANCE, Config.BASE_RADIUS)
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

	local function nodePosition(id: string): (number, number)
		local base = Sim.bases[id]
		if base then
			return base.x, base.z
		end
		return Config.place(tonumber(string.sub(id, 5)) :: number, Config.CITY_DISTANCE, 0)
	end

	-- The stop a ninja is at, or is walking towards.
	local function currentNode(unit: Unit): (number, number)
		local id = unit.route[1] or unit.baseId
		local base = id and Sim.bases[id]
		if unit.pad or not base then
			return unit.owner, 3
		end
		return base.lane, base.step
	end

	function Sim.sendHome(unit: Unit)
		local lane, step = currentNode(unit)
		unit.route = buildRoute(lane, step, unit.owner, 3)
		if #unit.route == 0 then
			unit.route = { "home" .. unit.owner }
		end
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
		unit.maxHp = Config.hp(level)
		unit.hp = unit.maxHp
		local city = Sim.cities[unit.owner]
		city.best = math.max(city.best, level)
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

	function Sim.spawnOnPad(lane: number, level: number): Unit?
		local city = Sim.cities[lane]
		local pad = freePad(city)
		if not pad then
			return nil
		end
		local unit = newUnit(lane, level, 0, 0)
		putOnPad(city, unit, pad)
		city.best = math.max(city.best, level)
		return unit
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
		}
		Sim.cities[lane] = city
		for _, level in data.ninjas or {} do
			Sim.spawnOnPad(lane, level)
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
			if base.owner == lane then
				Sim.resetBase(base)
			end
		end
	end

	-- What gets written to the DataStore. The strongest ninjas are kept, wherever they were.
	function Sim.save(lane: number): any
		local city = Sim.cities[lane]
		local ninjas: { number } = {}
		for _, unit in Sim.units do
			if unit.owner == lane then
				table.insert(ninjas, unit.level)
			end
		end
		table.sort(ninjas, function(a: number, b: number)
			return a > b
		end)
		for i = #ninjas, Config.PADS + 1, -1 do
			ninjas[i] = nil
		end
		return {
			coins = math.floor(city.coins),
			speed = city.speed,
			startLevel = city.startLevel,
			throneTime = math.floor(city.throneTime),
			best = city.best,
			ninjas = ninjas,
		}
	end

	function Sim.multiplier(lane: number): (number, number)
		local total, owned = 1, 0
		for _, base in Sim.bases do
			if base.owner == lane then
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
		return total * (Sim.multiplier(lane))
	end

	function Sim.merge(lane: number, fromId: number, intoId: number): boolean
		local from, into = Sim.units[fromId], Sim.units[intoId]
		if not from or not into or from == into or from.owner ~= lane or into.owner ~= lane then
			return false
		end
		if not from.pad or not into.pad or from.level ~= into.level or into.level >= Config.MAX_LEVEL then
			return false
		end
		removeUnit(from)
		setLevel(into, into.level + 1)
		emit("merged", into)
		return true
	end

	-- Merges pairs, weakest first, until nothing in the city matches.
	function Sim.mergeAll(lane: number): number
		local city = Sim.cities[lane]
		local merges = 0
		for level = 1, Config.MAX_LEVEL - 1 do
			local waiting: Unit? = nil
			for pad = 1, Config.PADS do
				local unit = city.pads[pad]
				if unit and unit.level == level then
					if waiting then
						Sim.merge(lane, unit.id, waiting.id)
						merges += 1
						waiting = nil
					else
						waiting = unit
					end
				end
			end
		end
		return merges
	end

	function Sim.buy(lane: number, key: string): (boolean, string)
		local city = Sim.cities[lane]
		local owned = if key == "speed" then city.speed else city.startLevel
		local cost = Config.upgradeCost(key, owned)
		if not cost then
			return false, "That upgrade is maxed out!"
		end
		if city.coins < cost then
			return false, "You need " .. Config.short(cost - city.coins) .. " more coins."
		end
		city.coins -= cost
		if key == "speed" then
			city.speed += 1
			city.spawnAt = math.min(city.spawnAt, Sim.now + Config.spawnTime(city.speed))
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
			local fromLane, fromStep = currentNode(unit)
			local heading = unit.route[1]
			unit.route = buildRoute(fromLane, fromStep, target.lane, target.step)
			if heading and Sim.bases[heading] then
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
			if other.level == unit.level and other.level < Config.MAX_LEVEL then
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
				damage[enemy] = (damage[enemy] or 0) + Config.damage(unit.level) * dt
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
					damage[nearest] = (damage[nearest] or 0) + Config.damage(unit.level) * dt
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
		if base then
			-- March in a loose column instead of one on top of another.
			local lane = if base.lane > 0 then base.lane else 1
			local nextLane = Config.angle(lane)
			local side = (unit.id % 5 - 2) * 3
			goalX -= math.sin(nextLane) * side
			goalZ += math.cos(nextLane) * side
		end
		if walk(unit, goalX, goalZ, dt) then
			if base then
				unit.baseId = heading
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
		base.progress += dt / Config.CAPTURE_TIME
		if base.progress >= 1 then
			local previous = base.owner
			base.owner = capturer
			base.progress = 0
			base.capturer = 0
			-- Smaller bases get towers as strong as their new owner. The Main City's never grow, and
		-- nobody heals there, so a king can always be worn down.
		local level = Config.Garrison[base.kind].level
		setTowers(base, if base.kind == "main" then level else math.max(strongest, level))
			emit("owner", base, previous)
		end
	end

	local function regen(thing: any, dt: number)
		if thing.hp > 0 and thing.hp < thing.maxHp and Sim.now - thing.lastHurt > Config.REGEN_DELAY then
			thing.hp = math.min(thing.maxHp, thing.hp + thing.maxHp * Config.REGEN * dt)
		end
	end

	function Sim.step(dt: number)
		Sim.now += dt

		for lane, city in Sim.cities do
			city.coins += Sim.income(lane) * dt
			if Sim.bases.main.owner == lane then
				city.throneTime += dt
			end
			if Sim.now >= city.spawnAt then
				Sim.spawnOnPad(lane, city.startLevel + 1)
				city.spawnAt = Sim.now + Config.spawnTime(city.speed)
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
