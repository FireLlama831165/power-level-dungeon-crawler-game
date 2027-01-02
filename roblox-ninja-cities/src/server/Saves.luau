--!strict
-- Loads and saves each player. If a load fails, that player is not saved either, so a
-- Roblox outage can never overwrite good progress with an empty start.
local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")

local Saves = {}

local store: any = nil
pcall(function()
	store = DataStoreService:GetDataStore("NinjaCities_v1")
end)

-- Each visit claims the save, so the server a player has just left can't write over the one they are on now.
-- A claim is given up when they leave. If that server crashed, it is taken over after CLAIM_WAIT seconds.
local CLAIM_WAIT = 20
local CLAIM_LIFE = 300 -- an older claim than this is dead: a working server renews it with every autosave

-- Roblox lists which player a save belongs to, which helps with requests to delete their data.
-- Studio's pretend players have IDs below zero, which it doesn't accept.
local function tag(userId: number): { number }?
	return if userId > 0 then { userId } else nil
end

-- Returns whether it worked, their save (nil for a new player), and the claim to save with.
function Saves.load(userId: number, isHere: () -> boolean): (boolean, any?, string)
	local claim = HttpService:GenerateGUID(false)
	local deadline = os.clock() + CLAIM_WAIT
	local failures = 0
	while store and isHere() do
		local found: any = nil
		local busy = false
		local ok, problem = pcall(function()
			store:UpdateAsync("player_" .. userId, function(old: any)
				found = old
				local other = old and old.session
				busy = other ~= nil and os.time() - other.at < CLAIM_LIFE and os.clock() < deadline
				if busy then
					return nil -- leaves it as it is
				end
				local new = if old then table.clone(old) else {}
				new.session = { id = claim, at = os.time() }
				return new, tag(userId)
			end)
		end)
		if not ok then
			failures += 1
			warn("Could not load player " .. userId .. ": " .. tostring(problem))
			if failures >= 3 then
				break
			end
			task.wait(failures)
		elseif busy then
			task.wait(2)
		else
			return true, if found and found.coins then found else nil, claim
		end
	end
	return false, nil, claim
end

-- How often a player has been reborn, from their save, or nil if it can't be read. Only reads, so it is safe for anyone.
function Saves.rebirths(userId: number): number?
	local ok, data = pcall(function()
		return store:GetAsync("player_" .. userId)
	end)
	return if ok then data and data.rebirths or 0 else nil
end

-- Saves of one player are written strictly in turn, so an older one can never land on top of a newer one.
local lines: { [number]: { last: number, turn: number } } = {}
local writing = 0

-- `getData` is called when it is this save's turn; if it returns nil there is nothing to save any more.
-- `leaving` gives up the claim. Returns whether the save was written.
function Saves.save(userId: number, claim: string, getData: () -> any?, leaving: boolean?): boolean
	local line = lines[userId] or { last = 0, turn = 1 }
	lines[userId] = line
	line.last += 1
	local ticket = line.last
	writing += 1
	while line.turn ~= ticket do
		task.wait()
	end
	local done = false
	for attempt = 1, 3 do
		local data = getData()
		if data == nil then
			break
		end
		local lost = false -- another server has this player now, and its save is the newer one
		local ok, problem = pcall(function()
			store:UpdateAsync("player_" .. userId, function(old: any)
				local other = old and old.session
				lost = other ~= nil and other.id ~= claim
				if lost then
					return nil
				end
				data.session = if leaving then nil else { id = claim, at = os.time() }
				return data, tag(userId)
			end)
		end)
		if ok then
			done = not lost
			break
		end
		warn("Could not save player " .. userId .. ": " .. tostring(problem))
		task.wait(attempt)
	end
	line.turn += 1
	writing -= 1
	if line.turn > line.last then
		lines[userId] = nil
	end
	return done
end

-- Waits until every save has been written.
function Saves.finish()
	while writing > 0 do
		task.wait()
	end
end

return Saves
