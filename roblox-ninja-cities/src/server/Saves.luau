--!strict
-- Loads and saves each player. If a load fails, that player is not saved either, so a
-- Roblox outage can never overwrite good progress with an empty start.
local DataStoreService = game:GetService("DataStoreService")

local Saves = {}

local store: any = nil
pcall(function()
	store = DataStoreService:GetDataStore("NinjaCities_v1")
end)

function Saves.load(userId: number): (boolean, any?)
	if not store then
		return false, nil
	end
	for attempt = 1, 3 do
		local ok, data = pcall(function()
			return store:GetAsync("player_" .. userId)
		end)
		if ok then
			return true, data
		end
		task.wait(attempt)
	end
	return false, nil
end

-- Saves of one player are written strictly in turn, so an older one can never land on top of a newer one.
local lines: { [number]: { last: number, turn: number } } = {}
local writing = 0

-- `getData` is called when it is this save's turn; if it returns nil there is nothing to save any more.
-- Returns whether the save was written.
function Saves.save(userId: number, getData: () -> any?): boolean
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
		local ok, problem = pcall(function()
			store:SetAsync("player_" .. userId, data)
		end)
		if ok then
			done = true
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
