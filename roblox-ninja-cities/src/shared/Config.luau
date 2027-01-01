--!strict
-- Every number you are likely to want to tweak lives here.
local Config = {}

Config.MAX_PLAYERS = 8 -- one city each, evenly spaced around the ring

-- Map (studs, measured from the Main City in the middle)
Config.CITY_DISTANCE = 430
Config.OUTER_DISTANCE = 290
Config.INNER_DISTANCE = 165
Config.BASE_RADIUS = 30
Config.MAIN_RADIUS = 52

-- Merging
Config.PAD_COLUMNS = 5
Config.PAD_ROWS = 4
Config.PADS = Config.PAD_COLUMNS * Config.PAD_ROWS
Config.PAD_SPACING = 11
Config.MAX_LEVEL = 30
Config.MAX_FIELD_NINJAS = 40 -- per player, outside their city

-- Ninja strength. Above 2 means one merged ninja beats the two it was made from.
Config.BASE_HP = 60
Config.BASE_DAMAGE = 8 -- per second
Config.POWER_GROWTH = 2.2
Config.MARCH_SPEED = 24

-- Money
Config.START_COINS = 50
Config.CITY_INCOME = 5 -- per second, before multipliers
Config.NINJA_INCOME = 1 -- per second for a level 1 ninja
Config.NINJA_INCOME_GROWTH = 2.1
Config.BASE_MULTIPLIER = 0.5 -- added for each base you own
Config.MAIN_MULTIPLIER = 2 -- added for holding the Main City

-- Upgrades
Config.SPAWN_TIME = 5
Config.SPAWN_TIME_FACTOR = 0.93
Config.SPAWN_TIME_MIN = 0.8
Config.Upgrades = {
	speed = { name = "Spawn Speed", baseCost = 60, growth = 1.9, max = 25 },
	level = { name = "Starting Level", baseCost = 300, growth = 4, max = 19 },
}

-- Defenders waiting in unclaimed bases
Config.Garrison = {
	outer = { count = 3, level = 2, towers = 2 },
	inner = { count = 4, level = 5, towers = 2 },
	main = { count = 6, level = 8, towers = 4 },
}
Config.TOWER_HP = 3 -- times a ninja of the same level
Config.TOWER_DAMAGE = 1
Config.TOWER_RANGE = 46
Config.TOWER_REBUILD_TIME = 25 -- seconds without fighting
Config.REGEN = 0.05 -- of max health per second, after REGEN_DELAY without damage
Config.REGEN_DELAY = 8
Config.CAPTURE_TIME = 5
Config.NEW_PLAYER_SHIELD = 180 -- seconds nobody else can attack a new player's two bases

Config.CityNames = { "Ember", "Frost", "Jade", "Storm", "Shadow", "Sun", "Blossom", "Tide" }
Config.CityColors = {
	Color3.fromRGB(235, 74, 62),
	Color3.fromRGB(120, 205, 255),
	Color3.fromRGB(62, 190, 105),
	Color3.fromRGB(70, 105, 240),
	Color3.fromRGB(150, 75, 215),
	Color3.fromRGB(255, 190, 45),
	Color3.fromRGB(255, 125, 190),
	Color3.fromRGB(30, 180, 175),
}
Config.NEUTRAL_COLOR = Color3.fromRGB(120, 116, 110)

function Config.hp(level: number): number
	return Config.BASE_HP * Config.POWER_GROWTH ^ (level - 1)
end

function Config.damage(level: number): number
	return Config.BASE_DAMAGE * Config.POWER_GROWTH ^ (level - 1)
end

function Config.ninjaIncome(level: number): number
	return Config.NINJA_INCOME * Config.NINJA_INCOME_GROWTH ^ (level - 1)
end

function Config.spawnTime(upgrade: number): number
	return math.max(Config.SPAWN_TIME_MIN, Config.SPAWN_TIME * Config.SPAWN_TIME_FACTOR ^ upgrade)
end

-- Price of the next upgrade, or nil when it is maxed out.
function Config.upgradeCost(key: string, owned: number): number?
	local upgrade = (Config.Upgrades :: any)[key]
	if owned >= upgrade.max then
		return nil
	end
	return math.floor(upgrade.baseCost * upgrade.growth ^ owned)
end

local SUFFIXES = { "", "K", "M", "B", "T", "Qa", "Qi", "Sx" }
function Config.short(n: number): string
	local tier = 1
	while n >= 1000 and tier < #SUFFIXES do
		n /= 1000
		tier += 1
	end
	if tier == 1 then
		return tostring(math.floor(n))
	end
	return string.format(if n < 100 then "%.1f%s" else "%.0f%s", n, SUFFIXES[tier])
end

-- City `lane` sits at this angle around the ring.
function Config.angle(lane: number): number
	return (lane - 1) / Config.MAX_PLAYERS * math.pi * 2
end

-- Turns "out along the lane" and "sideways" into world X and Z.
function Config.place(lane: number, out: number, side: number): (number, number)
	local a = Config.angle(lane)
	local c, s = math.cos(a), math.sin(a)
	return c * out - s * side, s * out + c * side
end

function Config.padPosition(lane: number, pad: number): (number, number)
	local column = (pad - 1) % Config.PAD_COLUMNS
	local row = (pad - 1) // Config.PAD_COLUMNS
	local side = (column - (Config.PAD_COLUMNS - 1) / 2) * Config.PAD_SPACING
	local out = Config.CITY_DISTANCE + (row - (Config.PAD_ROWS - 1) / 2) * Config.PAD_SPACING
	return Config.place(lane, out, side)
end

return Config
