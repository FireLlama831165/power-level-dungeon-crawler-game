--!strict
-- The leaderboard of every player on every server: the strongest single ninja each has ever had.
local DataStoreService = game:GetService("DataStoreService")
local UserService = game:GetService("UserService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config) :: any
local Saves = require(script.Parent.Saves) :: any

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

-- Rebirths of players on other servers, read from their saves a few at a time and then again every ten minutes.
local READS = 25 -- each time the board is fetched; Roblox allows at least 60 a minute
local READ_EVERY = 600
local rebirths: { [number]: number } = {}
local readAt: { [number]: number } = {}

local function learnRebirths(ids: { number }, here: { [number]: number })
	local left = READS
	for _, id in ids do
		if here[id] then
			rebirths[id] = here[id]
		elseif left > 0 and os.clock() >= (readAt[id] or 0) then
			left -= 1
			readAt[id] = os.clock() + READ_EVERY
			rebirths[id] = Saves.rebirths(id) or rebirths[id]
		end
	end
end

-- The best players of all, strongest first, or nil if Roblox could not be reached.
-- here: the rebirths of the players on this server, by user ID.
function Ranks.top(here: { [number]: number }): { any }?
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
	learnRebirths(ids, here)
	for _, row in list do
		row.name = names[row.id] or "Unknown ninja"
		row.rebirths = rebirths[row.id] or 0
	end
	return list
end

return Ranks
