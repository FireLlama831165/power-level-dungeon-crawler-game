--!strict
-- The Robux store. Roblox takes the payment; this hands over what was bought.
-- A purchase is only confirmed to Roblox once it is safely in the player's save. Until then Roblox keeps asking,
-- and each receipt's ID is saved with the player, so nobody can lose a purchase or be given it twice.
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config) :: any

local Store = {}

local PASS_CHECK = 90 -- seconds

type Hooks = {
	sim: any,
	laneOf: (Player) -> number?, -- their city, once they are loaded in
	find: (number) -> Player?, -- by user ID
	save: (Player) -> boolean, -- writes their save now, and says whether it worked
	canSave: (Player) -> boolean,
	thank: (Player, string) -> (),
}
local hooks: Hooks

local products: { [number]: string } = {}
local passes: { [number]: string } = {}
for key, item in Config.Store do
	if item.storeId > 0 then
		(if item.type == "pass" then passes else products)[item.storeId] = key
	end
end

local function onReceipt(receipt: { [string]: any }): Enum.ProductPurchaseDecision
	local later = Enum.ProductPurchaseDecision.NotProcessedYet
	local key = products[receipt.ProductId]
	local player = hooks.find(receipt.PlayerId)
	if not key or not player then
		return later
	end
	-- An unfinished purchase can arrive as soon as they join, before their save has loaded.
	local deadline = os.clock() + 30
	while not hooks.laneOf(player) and player.Parent and os.clock() < deadline do
		task.wait(0.2)
	end
	local lane = hooks.laneOf(player)
	if not lane or not hooks.canSave(player) then
		return later
	end
	local text = hooks.sim.grant(lane, key, tostring(receipt.PurchaseId))
	if text then
		hooks.thank(player, text)
	end
	return if hooks.save(player) then Enum.ProductPurchaseDecision.PurchaseGranted else later
end

local function givePass(player: Player, id: number)
	local lane = hooks.laneOf(player)
	local key = passes[id]
	if lane and key then
		hooks.sim.cities[lane].passes[key] = true
	end
end

-- Asks Roblox whether a player has a pass, and if so hands it over. A cheater's game can claim to have bought one, so
-- only Roblox's own answer counts. Free trials, if you turn them on, count as having it, and last for one visit.
local function checkPass(player: Player, id: number): boolean
	for attempt = 1, 4 do
		local lane = hooks.laneOf(player)
		if not lane then
			return false
		elseif hooks.sim.cities[lane].passes[passes[id]] then
			return true
		end
		local ok, owns = pcall(function()
			return MarketplaceService:UserOwnsGamePassAsync(player.UserId, id)
		end)
		if ok then
			if owns then
				givePass(player, id)
			end
			return owns
		end
		task.wait(attempt * 2)
	end
	return false
end

function Store.start(given: Hooks)
	hooks = given
	MarketplaceService.ProcessReceipt = onReceipt
	MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player: Player, id: number, bought: boolean)
		if bought and passes[id] and checkPass(player, id) then
			hooks.thank(player, Config.Store[passes[id]].name .. " is active. Thank you!")
		end
	end)
	task.spawn(function() -- passes can also be bought on the game's page while playing
		while true do
			task.wait(PASS_CHECK)
			for _, player in Players:GetPlayers() do
				Store.join(player)
			end
		end
	end)
end

-- Gives a player the passes they own.
function Store.join(player: Player)
	for id in passes do
		task.spawn(checkPass, player, id)
	end
end

-- Opens Roblox's own purchase window.
function Store.prompt(player: Player, lane: number, key: string): (boolean?, string?)
	local item = Config.Store[key]
	local city = hooks.sim.cities[lane]
	if item.type == "pass" and city.passes[key] then
		if key == "merger" then
			city.mergerOff = not city.mergerOff
			return true, if city.mergerOff then "Auto Merge is off." else "Auto Merge is on."
		end
		return nil, nil
	end
	if item.storeId <= 0 then
		return false, item.name .. " isn't on sale yet."
	end
	if item.type == "pass" then
		MarketplaceService:PromptGamePassPurchase(player, item.storeId)
		return nil, nil
	end
	if not hooks.canSave(player) then
		return false, "Saving is off right now, so this can't be bought. Please try again later."
	end
	MarketplaceService:PromptProductPurchase(player, item.storeId)
	return nil, nil
end

return Store
