--!strict
-- Every number you are likely to want to tweak lives here.
local Config = {}

Config.FONT = "PermanentMarker" -- brush lettering for titles, levels and signs; any name from Enum.Font works

Config.MAX_PLAYERS = 8 -- one city each, evenly spaced around the ring

-- Map (studs, measured from the Main City in the middle)
Config.CITY_DISTANCE = 430
Config.OUTER_DISTANCE = 290
Config.INNER_DISTANCE = 165
Config.BASE_RADIUS = 30
Config.MAIN_RADIUS = 52

-- Seconds each of sunrise, day, sunset and night lasts, so the whole cycle is four times this
Config.SKY_PHASE = 300

Config.EDGE_DISTANCE = 612 -- where the cliffs around the field begin
Config.RING_DISTANCE = 372 -- the ring road, just outside every city gate

-- Merging
Config.PAD_COLUMNS = 5
Config.PAD_ROWS = 4
Config.PADS = Config.PAD_COLUMNS * Config.PAD_ROWS
Config.PAD_SPACING = 11
Config.MAX_LEVEL = 40 -- each level has its own look, see GEAR in NinjaModel
Config.MAX_FIELD_NINJAS = 40 -- per player, outside their city

-- Ninja strength. Above 2 means one merged ninja beats the two it was made from.
Config.BASE_HP = 60
Config.BASE_DAMAGE = 8 -- per second
Config.POWER_GROWTH = 2.2
Config.MARCH_SPEED = 24

-- The crown on the flags of the player with the strongest single ninja
Config.CROWN_CHECK = 5 -- seconds between checks
Config.CROWN_NEWS = 60 -- least seconds between announcements about it

-- The leaderboards. Power is a player's strongest single ninja, the same as for the crown.
Config.RANK_SIZE = 50 -- places on the board of all players, 100 at most
Config.REBORN_TOP = 10 -- players in the world with the most rebirths, who get a plate by their name
Config.RANK_EVERY = 60 -- seconds between updates of it

-- Money
Config.START_COINS = 50
Config.CITY_INCOME = 5 -- per second, before multipliers
Config.NINJA_INCOME = 1 -- per second for a level 1 ninja
Config.NINJA_INCOME_GROWTH = 2.1
Config.BASE_MULTIPLIER = 0.5 -- added for each base you own
Config.MAIN_MULTIPLIER = 2 -- added for holding the Main City

-- Upgrades. The price of Starting Level sets the pace of the whole game: level 40 takes 15 to 20 hours of play.
-- Check it with tests/pace.luau after changing anything about gold, spawning, prizes or fighters.
Config.SPAWN_TIME = 5
Config.SPAWN_TIME_FACTOR = 0.93
Config.SPAWN_TIME_MIN = 0.8
Config.Upgrades = {
	speed = { name = "Spawn Speed", baseCost = 60, growth = 1.9, max = 25 },
	level = { name = "Starting Level", baseCost = 300, growth = 4.8, max = 29, softenAfter = 16, softGrowth = 2.8 }, -- gentler once 16 are bought
}

-- Rebirth: start again from level 1, and grow back faster for good. The first needs a level REBIRTH_LEVEL ninja, and
-- each one after that REBIRTH_LEVEL_STEP levels more, up to level 40. There is no limit to them. tests/pace.luau checks that it doesn't make level 40 too quick.
Config.REBIRTH_LEVEL = 22
Config.REBIRTH_LEVEL_STEP = 2
Config.REBIRTH_MONEY = 0.5 -- extra gold for each rebirth, so two of them double it
Config.REBIRTH_SPAWN = 0.1 -- extra spawning speed for each rebirth

-- Defenders waiting in unclaimed bases
Config.Garrison = {
	outer = { count = 3, level = 2, towers = 2 },
	inner = { count = 4, level = 5, towers = 2 },
	main = { count = 6, level = 8, towers = 4 },
	bonus = { count = 3, level = 1, towers = 2 }, -- level follows the weakest player, see below
}
Config.TOWER_HP = 3 -- times a ninja of the same level
Config.TOWER_DAMAGE = 1
Config.TOWER_RANGE = 46
Config.TOWER_REBUILD_TIME = 25 -- seconds without fighting
Config.REGEN = 0.05 -- of max health per second, after REGEN_DELAY without damage
Config.REGEN_DELAY = 8
Config.CAPTURE_TIME = 5
Config.NEW_PLAYER_SHIELD = 180 -- seconds nobody else can attack a new player's two bases

-- Defenses players can build at any base they own, each up to `max` times. They fall when the base is lost.
-- `cost` is in seconds of the gold one ninja of the base's level makes, and STEP_COST raises it each time.
Config.Defenses = {
	strength = { order = 1, name = "Strengthen", cost = 90, max = math.huge }, -- raises the whole base's level
	walls = { order = 2, name = "Stone Walls", cost = 40, max = 3 },
	towers = { order = 3, name = "Archer Towers", cost = 60, max = 3 },
	spikes = { order = 4, name = "Spike Traps", cost = 50, max = 3 },
	cannon = { order = 5, name = "Fire Cannon", cost = 80, max = 3 },
}
Config.DEFENSE_STEP_COST = { 1, 2.5, 6 }
Config.STRENGTH_BELOW = 1 -- Strengthen brings a base to this far below its owner's best ninja...
Config.STRENGTH_BELOW_MAIN = 3 -- ...or this far in the Main City, so a king can still be beaten
Config.WALL_HP = 0.25 -- extra tower health for each step of walls
Config.WALL_CAPTURE = 2 -- extra seconds to capture, for each step of walls
Config.SPIKE_DAMAGE = 0.05 -- of a ninja's damage per second, for each step, to every enemy in the base
Config.CANNON_DAMAGE = 0.4 -- seconds of a ninja's damage, for each step, to every enemy near where it lands
Config.CANNON_EVERY = 4 -- seconds
Config.CANNON_RANGE = 52
Config.CANNON_BLAST = 9

-- Bonus Cities: they pop up on the ring road, and whoever holds one longest wins its prize
Config.EVENT_EVERY = 600 -- seconds from one event to the next
Config.EVENT_LENGTH = 150
Config.EVENT_CITIES = 4 -- every other gap in the ring, so each player has one equally close
Config.EVENT_GUARD_BELOW = 2 -- defenders are this far below the weakest player's best ninja
Config.PRIZE_INCOME_SECONDS = 90 -- a gold prize is worth this much of the winner's income...
Config.PRIZE_BEST_NINJA_SECONDS = 300 -- ...or this much of their best ninja's income, if that is more
Config.PRIZE_NINJAS = 3
Config.PRIZE_NINJAS_BELOW = 5 -- levels below the winner's best ninja

-- Blood Moon: about once an hour a whole night turns red. Demons hold that night's Bonus Cities, which pay in Shadow
-- Shards. Bonus Cities are timed to start with it, so keep four SKY_PHASEs a multiple of EVENT_EVERY.
Config.BLOOD_EVERY = 3600
Config.BLOOD_DEMONS = 5 -- in each city
Config.BLOOD_GUARD_BELOW = 2 -- demons and their towers are this far below the best ninja of the strongest player on the server
Config.BLOOD_SHARDS = 10 -- for holding a city longest, plus one more for every...
Config.BLOOD_SHARD_LEVELS = 4 -- ...this many levels of the winner's best ninja

Config.HOME_COOLDOWN = 15 -- seconds between uses of the Home button

-- Players see these currencies as Gold and Shadow Shards. The code and saves call them coins and tokens.
-- Shadow Shards: earned just by playing, spent at the Black Market
Config.TOKEN_TIME = 60 -- seconds of play for each shard

-- Daily Rewards: one for every DAILY_EVERY seconds of play, for the first three hours of play each day. A day starts
-- at midnight UTC. Each row below is an hour. Gold is worth `seconds` of Config.packCoins, and a fighter arrives
-- at the level of the player's best ninja plus `above`, so every reward grows with the player.
-- Each reward is worth more than the one before. Counted in shards: 30 seconds of gold is about 1, and a fighter is its
-- Black Market price, doubled for each level it arrives above the one sold there. That makes them worth
-- 10, 12, 14, 20, then 24, 28, 32, 40, then 45, 50, 60 and 100.
Config.DAILY_EVERY = 900
Config.Daily = {
	{ seconds = 300 }, { tokens = 12 }, { seconds = 420 }, { kind = "ronin", above = -3 },
	{ seconds = 720 }, { tokens = 28 }, { seconds = 960 }, { kind = "oni", above = -2 },
	{ seconds = 1350 }, { tokens = 50 }, { seconds = 1800 }, { kind = "master", above = -1 },
} :: { any }

-- The 7-Day Bonus: one for the first visit of each day. After day 7 it starts again at day 1. Missing STREAK_GRACE
-- days in a row is forgiven (days turn over at midnight UTC, so someone who plays every evening can skip one without
-- knowing it); missing more starts over. Counted in shards as above, the days are worth
-- 20, 30, 40, 50, 60 and 80, and day 7 is worth 420: more than the other six together.
Config.STREAK_GRACE = 1
Config.Streak = {
	{ seconds = 600 },
	{ tokens = 30 },
	{ kind = "ronin", above = -2 },
	{ seconds = 1500 },
	{ tokens = 60 },
	{ kind = "oni", above = -1 },
	{ seconds = 3600, tokens = 100, kind = "master", above = 0 },
} :: { any }

-- The Black Market is a stall in every player's home city. Its dealer comes and goes with the Bonus Cities,
-- and players can only buy while standing at their own stall.
Config.STALL_RANGE = 16 -- how close they must be
-- Boosts last `seconds` (buying again adds more time). Each fighter can be bought once per opening.
Config.Market = {
	money = { order = 1, type = "boost", name = "Double Money", cost = 6, seconds = 300 },
	spawn = { order = 2, type = "boost", name = "Double Spawning", cost = 6, seconds = 300 },
	war = { order = 3, type = "boost", name = "War Drums", cost = 8, seconds = 180 },
	ronin = { order = 4, type = "fighter", name = "Ronin", cost = 20 },
	oni = { order = 5, type = "fighter", name = "Oni", cost = 20 },
	master = { order = 6, type = "fighter", name = "Shadow Master", cost = 50 },
}
Config.MONEY_BOOST = 2
Config.SPAWN_BOOST = 2
Config.WAR_BOOST = 1.5 -- damage

-- The Robux store. Make each item on the Creator Dashboard (create.roblox.com), set its price there, and paste
-- its ID here as storeId. An item whose ID is 0 is not on sale, and players don't see it.
-- `price` is the Robux price to set there: about 10 for each minute of play the item saved in a simulated game (see tests/pace.luau), at most
-- 500. (Auto Merge saves time only for players who forget to merge.) Roblox charges the price on the dashboard, and
-- the store shows that one.
-- A "pass" is kept for good. A "product" can be bought again and again.
Config.Store = {
	riches = { order = 1, type = "pass", name = "Double Gold", storeId = 2136449625, price = 499 },
	swift = { order = 2, type = "pass", name = "Swift Spawning", storeId = 2136771460, price = 399 },
	merger = { order = 3, type = "pass", name = "Auto Merge", storeId = 2136775314, price = 99 },
	coins_small = { order = 4, type = "product", name = "Gold Pouch", storeId = 3758915271, price = 49, seconds = 900 }, -- see packCoins
	coins_large = { order = 5, type = "product", name = "Gold Chest", storeId = 3758915514, price = 249, seconds = 7200 },
	tokens_small = { order = 6, type = "product", name = "Shard Pouch", storeId = 3758915665, price = 35, tokens = 15 },
	tokens_large = { order = 7, type = "product", name = "Shard Chest", storeId = 3758915840, price = 125, tokens = 60 },
}
Config.PACK_NINJAS = 4 -- gold packs are worth `seconds` of what this many of the buyer's best ninja would make
Config.PASS_MONEY = 2
Config.PASS_SPAWN = 1.5
Config.PASS_MERGE_EVERY = 3 -- seconds

-- Black market fighters. `below` is how many levels under the buyer's best ninja they arrive.
-- They keep their powers when merged with an ordinary ninja.
Config.Fighters = {
	ronin = { hp = 1, damage = 2, below = 3, color = Color3.fromRGB(255, 170, 90) },
	oni = { hp = 2.5, damage = 1, below = 3, color = Color3.fromRGB(255, 95, 85) },
	master = { hp = 2, damage = 2, below = 2, color = Color3.fromRGB(205, 130, 255) },
	demon = { hp = 1.5, damage = 1.25, below = 0, color = Color3.fromRGB(255, 70, 50), name = "Demon" }, -- Blood Moon defenders, never for sale
}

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

-- Sound. These come from Roblox's free library (the Creator Store). To change one, find another
-- there and paste in its ID. 0 means silent. The sounds/ folder has alternatives you can upload.
Config.Sounds = {
	music_calm = { id = 1846503297, volume = 0.35 }, -- Japanese Stone Garden
	music_battle = { id = 9046674561, volume = 0.4 }, -- Taiko Thunderstorm
	merge = { id = 9116394876, volume = 0.5 }, -- magic chimes
	upgrade = { id = 9113728049, volume = 0.5 }, -- cash register
	march = { id = 9046417006, volume = 0.7 }, -- short taiko hit
	-- attacks, one for each group of five levels
	attack1 = { id = 9125573849, volume = 0.4 }, -- wooden knock
	attack2 = { id = 9119747138, volume = 0.45 }, -- sword impact
	attack3 = { id = 9125620110, volume = 0.5 }, -- thick blade swoosh
	attack4 = { id = 9114314786, volume = 0.45 }, -- whiplash of energy
	attack5 = { id = 9114446277, volume = 0.6 }, -- burst of fire
	attack6 = { id = 9116673944, volume = 0.65 }, -- heavy ringing metal
	attack7 = { id = 9114856304, volume = 0.7 }, -- shattering ice
	attack8 = { id = 9126082657, volume = 0.8 }, -- crack of thunder
	whoosh = { id = 9126229255, volume = 0.5 }, -- joins the bigger attacks
	boom = { id = 9125484367, volume = 0.7 }, -- joins the biggest blows
	roar = { id = 9116302323, volume = 0.8 }, -- the level 40 dragon
	arrow = { id = 9113166218, volume = 0.4 }, -- arrow passing by
	capture = { id = 9046415691, volume = 0.7 }, -- "Shori" (victory) on taiko
	lost = { id = 1837830656, volume = 0.7 }, -- deep boom
	king = { id = 9125585534, volume = 0.8 }, -- gong
	waterfall = { id = 9116496581, volume = 0.6 }, -- rushing water, heard near the waterfalls
}

function Config.hp(level: number): number
	return Config.BASE_HP * Config.POWER_GROWTH ^ (level - 1)
end

function Config.damage(level: number): number
	return Config.BASE_DAMAGE * Config.POWER_GROWTH ^ (level - 1)
end

function Config.ninjaIncome(level: number): number
	return Config.NINJA_INCOME * Config.NINJA_INCOME_GROWTH ^ (level - 1)
end

-- How far into a Blood Moon the clock is and how long until it ends, in seconds; nil when there is none.
function Config.bloodMoon(clock: number): (number?, number?)
	local cycle = Config.SKY_PHASE * 4
	local every = math.max(1, math.floor(Config.BLOOD_EVERY / cycle + 0.5)) -- one night in this many
	local into = clock % (cycle * every) - (cycle * every - Config.SKY_PHASE) -- it is the last night of them
	if into < 0 then
		return nil, nil
	end
	return into, Config.SKY_PHASE - into
end

-- Seconds until the next Bonus Cities. Every server keeps the same times, so that they start with the Blood Moon.
function Config.eventWait(clock: number): number
	return Config.EVENT_EVERY - (clock + Config.SKY_PHASE) % Config.EVENT_EVERY
end

-- Shadow Shards for holding a Blood Moon city longest, for a player with this best ninja.
function Config.bloodShards(best: number): number
	return Config.BLOOD_SHARDS + best // Config.BLOOD_SHARD_LEVELS
end

-- The level a black market fighter arrives at, for a player with this best ninja and upgrade.
function Config.fighterLevel(kind: string, best: number, startLevel: number): number
	return math.min(Config.MAX_LEVEL, math.max(best - (Config.Fighters :: any)[kind].below, startLevel + 1))
end

-- How many times as much gold, and how many times as fast spawning, a player with this many rebirths gets.
function Config.rebirthBonus(rebirths: number): (number, number)
	return 1 + rebirths * Config.REBIRTH_MONEY, 1 + rebirths * Config.REBIRTH_SPAWN
end

-- The best ninja a player needs for their next rebirth.
function Config.rebirthLevel(rebirths: number): number
	return math.min(Config.REBIRTH_LEVEL + rebirths * Config.REBIRTH_LEVEL_STEP, Config.MAX_LEVEL)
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
	local steep = math.min(owned, upgrade.softenAfter or owned)
	return math.floor(upgrade.baseCost * upgrade.growth ^ steep * (upgrade.softGrowth or 1) ^ (owned - steep))
end

local SUFFIXES = { "", "K", "M", "B", "T", "Qa", "Qi", "Sx" }
-- "main", "inner3", "outer3" or "bonus3" in words
function Config.baseName(id: string): string
	local kind = string.sub(id, 1, 5)
	if id == "main" then
		return "Main City"
	elseif kind == "bonus" then
		return "Bonus City"
	end
	return Config.CityNames[tonumber(string.sub(id, 6)) :: number] .. (if kind == "outer" then " Outer Base" else " Inner Base")
end

-- Gold in a store pack for a player whose best ninja ever is this level. That level only falls with a rebirth.
function Config.packCoins(level: number, seconds: number): number
	return math.floor((Config.CITY_INCOME + Config.ninjaIncome(level) * Config.PACK_NINJAS) * seconds)
end

-- The level of a fighter from the Daily Rewards or the 7-Day Bonus.
function Config.dailyLevel(item: any, best: number, startLevel: number): number
	return math.min(Config.MAX_LEVEL, math.max(best + item.above, startLevel + 1))
end

-- The level Strengthen brings a base to.
function Config.strengthLevel(id: string, best: number): number
	return math.max(1, best - (if id == "main" then Config.STRENGTH_BELOW_MAIN else Config.STRENGTH_BELOW))
end

-- What the next step of a defense costs at a base, or nil if there is nothing more to build.
function Config.defenseCost(id: string, key: string, built: number, level: number, best: number): number?
	local item = (Config.Defenses :: any)[key]
	if key == "strength" then
		local goal = Config.strengthLevel(id, best)
		return if goal > level then math.floor(item.cost * Config.ninjaIncome(goal)) else nil
	end
	return if built < item.max then math.floor(item.cost * (Config.DEFENSE_STEP_COST[built + 1] or 1) * Config.ninjaIncome(level)) else nil
end

-- 75 seconds is "1:15", and two hours "2:00:00".
function Config.clock(seconds: number): string
	if seconds >= 3600 then
		return string.format("%d:%02d:%02d", seconds // 3600, seconds // 60 % 60, seconds % 60)
	end
	return string.format("%d:%02d", seconds // 60, seconds % 60)
end

-- Round times in words: "45 min", "1 hr", "1 hr 15".
function Config.playTime(seconds: number): string
	local hours, minutes = seconds // 3600, seconds // 60 % 60
	if hours == 0 then
		return minutes .. " min"
	end
	return hours .. " hr" .. (if minutes > 0 then " " .. minutes else "")
end

function Config.playerName(display: string, username: string): string
	return if display == username then username else display .. " (@" .. username .. ")"
end

-- What goes after a player's name once they have been reborn, or nothing.
-- place: where they are in the world's top ten for rebirths, if they are.
function Config.rebornTag(rebirths: number, place: number?): string
	return if rebirths > 0 then " (" .. (if place then "World #" .. place .. ", " else "") .. "Reborn " .. rebirths .. ")" else ""
end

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

-- The ring road has 16 points: odd ones are city gates, even ones the gaps between cities.
function Config.ringPosition(point: number): (number, number)
	return Config.place((point + 1) / 2, Config.RING_DISTANCE, 0)
end

function Config.padPosition(lane: number, pad: number): (number, number)
	local column = (pad - 1) % Config.PAD_COLUMNS
	local row = (pad - 1) // Config.PAD_COLUMNS
	local side = (column - (Config.PAD_COLUMNS - 1) / 2) * Config.PAD_SPACING
	local out = Config.CITY_DISTANCE + (row - (Config.PAD_ROWS - 1) / 2) * Config.PAD_SPACING
	return Config.place(lane, out, side)
end

return Config
