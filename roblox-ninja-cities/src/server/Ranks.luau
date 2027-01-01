--!strict
-- The leaderboard of every player on every server: the strongest single ninja each has ever had.
local DataStoreService = game:GetService("DataStoreService")
local UserService = game:GetService("UserService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config) :: any

local Ranks = {}

local store: any = nil
pcall(function()
	store = DataStoreService:GetOrderedDataStore("NinjaCities_Power_v1")
end)

local sent: { [number]: number } = {} -- what this server last saved for each player
local names: { [number]: string } = {}

-- Saves a player's record, if it is new. A saved record can only go up.
function Ranks.submit(userId: number, record: number)
	local power = math.floor(record)
	if not store or userId <= 0 or power <= (sent[userId] or 0) then
		return
	end
	local ok, problem = pcall(function()
		store:UpdateAsync("player_" .. userId, function(old: number?): number?
			return if old and old >= power then nil else power -- nil leaves it as it is
		end)
	end)
	if ok then
		sent[userId] = power
	else
		warn("Could not save the ranking of player " .. userId .. ": " .. tostring(problem))
	end
end

local function learnNames(ids: { number })
	local unknown: { number } = {}
	for _, id in ids do
		if not names[id] then
			table.insert(unknown, id)
		end
	end
	if #unknown == 0 then
		return
	end
	pcall(function()
		for _, info in UserService:GetUserInfosByUserIdsAsync(unknown) do
			names[info.Id] = Config.playerName(info.DisplayName, info.Username)
		end
	end)
end

-- The best players of all, strongest first, or nil if Roblox could not be reached.
function Ranks.top(): { any }?
	local ok, page = pcall(function()
		return store:GetSortedAsync(false, Config.RANK_SIZE):GetCurrentPage()
	end)
	if not ok then
		return nil
	end
	local ids: { number } = {}
	local list: { any } = {}
	for _, entry in page do
		local id = tonumber(string.match(entry.key, "%d+"))
		if id then
			table.insert(ids, id)
			table.insert(list, { id = id, power = entry.value })
		end
	end
	learnNames(ids)
	for _, row in list do
		row.name = names[row.id] or "Unknown ninja"
	end
	return list
end

return Ranks
