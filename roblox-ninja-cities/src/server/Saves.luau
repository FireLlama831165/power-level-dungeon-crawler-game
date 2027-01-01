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

function Saves.save(userId: number, data: any)
	for attempt = 1, 3 do
		local ok, problem = pcall(function()
			store:SetAsync("player_" .. userId, data)
		end)
		if ok then
			return
		end
		warn("Could not save player " .. userId .. ": " .. tostring(problem))
		task.wait(attempt)
	end
end

return Saves
