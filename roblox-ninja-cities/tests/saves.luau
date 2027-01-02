-- Saving, with two servers sharing one pretend DataStore. Run with: lune run tests/saves.luau
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local task = require("@lune/task")

local function copy(value: any): any
	if type(value) ~= "table" then
		return value
	end
	local new = {}
	for key, inner in value do
		new[key] = copy(inner)
	end
	return new
end

local disk: { [string]: any } = {}
local owners: { [string]: any } = {}
local down = false
local slow = 0
local clock = 0 -- seconds; waiting is 40 times faster than in the game
local nextId = 0
local store = {}
function store:UpdateAsync(key: string, change: (any) -> (any, any))
	task.wait(slow)
	if down then
		error("store down")
	end
	local new, users = change(copy(disk[key]))
	if new ~= nil then
		disk[key], owners[key] = copy(new), users
	end
end

local function server(): any
	local services: { [string]: any } = {
		DataStoreService = { GetDataStore = function() return store end },
		HttpService = { GenerateGUID = function()
			nextId += 1
			return "claim" .. nextId
		end },
	}
	return luau.load(fs.readFile("src/server/Saves.luau"), {
		debugName = "Saves",
		environment = {
			game = { GetService = function(_, name) return services[name] end },
			os = { time = function() return 1000000 + math.floor(clock) end, clock = function() return clock end },
			task = { wait = function(seconds)
				clock += seconds or 0
				task.wait((seconds or 0) / 40)
			end },
			warn = function() end,
		},
	})()
end

local passed = 0
local function check(name: string, ok: any)
	assert(ok, "FAILED: " .. name)
	passed += 1
	print("ok   " .. name)
end
local function here() return true end
local function give(data: any) return function() return copy(data) end end

local a, b = server(), server()
local ok, data, claimA = a.load(7, here)
check("a new player has no save", ok and data == nil)
check("a save belongs to its player", owners.player_7[1] == 7)
check("saving works", a.save(7, claimA, give({ coins = 10 })) and disk.player_7.coins == 10)
check("leaving gives up the claim", a.save(7, claimA, give({ coins = 20 }), true) and disk.player_7.session == nil)

local before = clock
local _, next, claimB = b.load(7, here)
check("the next server gets it at once", next.coins == 20 and clock == before)
check("a late save from the last server is refused", not a.save(7, claimA, give({ coins = 5 }), true) and disk.player_7.coins == 20)
check("the new server still saves", b.save(7, claimB, give({ coins = 30 })) and disk.player_7.coins == 30)

-- Back to server A before server B has finished saving
local got: any = nil
task.spawn(function()
	local _, found = a.load(7, here)
	got = found
end)
task.wait(0.05)
check("joining waits for the last server", got == nil)
b.save(7, claimB, give({ coins = 40 }), true)
task.wait(0.1)
check("and then gets the newest save", got and got.coins == 40)

before = clock
local _, after, claimC = b.load(7, here) -- server A never lets go
check("a crashed server is waited for, but not for long", after.coins == 40 and clock - before >= 20 and clock - before < 30)
check("its claim is taken over", b.save(7, claimC, give({ coins = 50 })) and disk.player_7.coins == 50)
clock += 301
before = clock
local _, old, claimD = a.load(7, here)
check("an old claim isn't waited for", old.coins == 50 and clock == before)

down = true
check("no save while the store is down", not a.save(7, claimD, give({ coins = 60 })))
check("a failed load says so", a.load(7, here) == false)
down = false
check("nothing was lost", disk.player_7.coins == 50)
check("nothing is loaded for a player who has left", a.load(8, function() return false end) == false and disk.player_8 == nil)
a.load(-1, here)
check("Studio's pretend players aren't tagged", disk["player_-1"] and owners["player_-1"] == nil)
print(passed .. " save checks passed")
