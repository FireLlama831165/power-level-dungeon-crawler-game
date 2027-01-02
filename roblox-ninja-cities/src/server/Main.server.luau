--!strict
-- Runs the match: seats players in cities, steps the simulation and shows the result in the world.
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config) :: any
local newSim = require(script.Parent.Sim) :: any
local World = require(script.Parent.World) :: any
local Board = require(script.Parent.Board)
local Stall = require(script.Parent.Stall)
local Saves = require(script.Parent.Saves) :: any
local Ranks = require(script.Parent.Ranks) :: any
local Store = require(script.Parent.Store) :: any

local TICK = 0.1
local AUTOSAVE = 120

Players.CharacterAutoLoads = false

local remotes = Instance.new("Folder")
remotes.Name = "Remotes"
local action = Instance.new("RemoteEvent")
action.Name = "Action"
action.Parent = remotes
local notice = Instance.new("RemoteEvent")
notice.Name = "Notice"
notice.Parent = remotes
local shot = Instance.new("UnreliableRemoteEvent")
shot.Name = "Shot"
shot.Parent = remotes
local ranking = Instance.new("StringValue") -- the top players of all servers, as JSON; "off" if it can't be reached
ranking.Name = "Ranking"
ranking.Parent = remotes
remotes.Parent = ReplicatedStorage

local ninjaFolder = Instance.new("Folder")
ninjaFolder.Name = "Ninjas"
ninjaFolder.Parent = workspace

Lighting.ClockTime = 16.6
Lighting.Brightness = 2.4
Lighting.OutdoorAmbient = Color3.fromRGB(140, 125, 140)
local air = Instance.new("Atmosphere")
air.Density = 0.25
air.Color = Color3.fromRGB(255, 214, 190)
air.Haze = 1
air.Parent = Lighting

local seats: { [number]: Player } = {} -- lane -> player, reserved as soon as they join
local canSave: { [Player]: boolean } = {}
local claims: { [Player]: string } = {} -- each player's claim on their save, see Saves
local views: any = nil
local sim: any = nil

local GOOD, BAD = Color3.fromRGB(150, 255, 150), Color3.fromRGB(255, 130, 120)

local function ownerColor(lane: number): Color3
	return Config.CityColors[lane] or Config.NEUTRAL_COLOR
end

local function baseName(base: any): string
	return Config.baseName(base.id)
end

local function ownerName(lane: number): string
	local player = seats[lane]
	return if player then player.DisplayName else "Unclaimed"
end

-- The ten players in the world with the most rebirths: their places, by user ID
local worldPlaces: { [number]: number } = {}

-- The same with their rebirths, for signs.
local function ownerTitle(lane: number): string
	local city = sim.cities[lane]
	local player = seats[lane]
	return ownerName(lane) .. Config.rebornTag(if city then city.rebirths else 0, if player then worldPlaces[player.UserId] else nil)
end

---------------------------------------------------------------- things the simulation tells us about

local hooks = {}

function hooks.towers(base: any)
	if not views then
		return
	end
	local view = views.bases[base.id]
	for _, old in view.towers do
		old.model:Destroy()
	end
	view.towers = {}
	for i, tower in base.towers do
		view.towers[i] = World.tower(view.model, tower, ownerColor(base.owner))
	end
end

function hooks.defenses(base: any)
	if views then
		World.fortify(views.bases[base.id], base, ownerColor(base.owner))
	end
end

function hooks.blast(base: any, unit: any)
	shot:FireAllClients(views.bases[base.id].cannon, Vector3.new(unit.x, 2, unit.z), true)
end

function hooks.owner(base: any, previous: number)
	if not views then
		return
	end
	local color = ownerColor(base.owner)
	for _, p in views.bases[base.id].paint do
		p.Color = color
	end
	World.fly(views.bases[base.id], base.owner, base.owner > 0 and base.owner == sim.crowned, true)
	if base.owner == 0 then
		return
	end
	if base.kind == "main" then
		notice:FireAllClients(ownerName(base.owner) .. " is King of the Main City!", Config.CityColors[base.owner], "king")
		return
	end
	local winner, loser = seats[base.owner], seats[previous]
	if winner then
		notice:FireClient(winner, "You captured the " .. baseName(base) .. "!", GOOD, "capture")
	end
	if loser then
		notice:FireClient(loser, ownerName(base.owner) .. " took the " .. baseName(base) .. " from you!", BAD, "lost")
	end
end

function hooks.bonusStart(base: any)
	views.bases[base.id] = World.bonus(base)
end

-- When the next event is, and how long its Blood Moon lasts if it is one. started: whether one is starting right now.
function hooks.schedule(started: boolean): (number, number)
	local clock = workspace:GetServerTimeNow()
	local _, left = Config.bloodMoon(clock)
	if left and left > 80 and not started then -- a new server that missed the start joins in, once a player is here
		return 20, left - 20
	end
	local wait = Config.eventWait(clock)
	if started and wait < Config.EVENT_EVERY / 2 then
		wait += Config.EVENT_EVERY -- this one started a moment early
	end
	local _, blood = Config.bloodMoon(clock + wait + 1)
	return wait, if blood then blood + 1 else 0
end

function hooks.eventStart(blood: boolean)
	if blood then
		notice:FireAllClients("A Blood Moon rises! Demons hold the Bonus Cities. Take them for Shadow Shards!", BAD, "boom")
		return
	end
	notice:FireAllClients("Bonus Cities are up, and a hooded dealer is at the stall in your city!", GOOD, "march")
end

function hooks.bonusEnd(base: any, winner: number, seconds: number, amount: number, level: number)
	views.bases[base.id].model:Destroy()
	views.bases[base.id] = nil
	local player = seats[winner]
	if player then
		local prize = if base.prize == "coins" then Config.short(amount) .. " gold" elseif base.prize == "shards" then amount .. " Shadow Shards" else amount .. " Lv " .. level .. " ninjas"
		notice:FireClient(player, "You held a Bonus City longest (" .. math.floor(seconds) .. "s) and won " .. prize .. "!", GOOD, "upgrade")
	end
end

-- "4.0K gold, 12 Shadow Shards and a Lv 6 Ronin"
local function prizeText(item: any, coins: number, tokens: number, level: number): string
	local list: { string } = {}
	if item.seconds then
		table.insert(list, Config.short(coins) .. " gold")
	end
	if item.tokens then
		table.insert(list, tokens .. " Shadow Shards")
	end
	if item.kind then
		table.insert(list, "a Lv " .. level .. " " .. Config.Market[item.kind].name)
	end
	local last = table.remove(list) :: string
	return if #list > 0 then table.concat(list, ", ") .. " and " .. last else last
end

function hooks.daily(lane: number, number: number, coins: number, tokens: number, level: number)
	local player = seats[lane]
	if player then
		notice:FireClient(player, "Daily Reward " .. number .. " of " .. #Config.Daily .. ": you got " .. prizeText(Config.Daily[number], coins, tokens, level) .. "!", GOOD, "upgrade")
	end
end

function hooks.streak(lane: number, day: number, coins: number, tokens: number, level: number)
	local player = seats[lane]
	if player then
		local title = if day == #Config.Streak then "Day " .. day .. " Grand Prize" else "Day " .. day .. " Bonus"
		notice:FireClient(player, title .. ": you got " .. prizeText(Config.Streak[day], coins, tokens, level) .. "!", GOOD, if day == #Config.Streak then "king" else "upgrade")
	end
end

function hooks.shot(tower: any, unit: any)
	shot:FireAllClients(Vector3.new(tower.x, 16, tower.z), Vector3.new(unit.x, 3.5, unit.z))
end

sim = newSim(Config, hooks)
do
	local wait, blood = hooks.schedule(false)
	sim.nextEvent = sim.now + wait
	sim.bloodFor = blood
end
views = World.build(sim.bases)
sim.start()

---------------------------------------------------------------- showing the simulation

-- One invisible part per ninja. Each player's own game draws the actual ninja on top of it.
local roots: { [number]: Part } = {}

local function showNinjas()
	for id, root in roots do
		if not sim.units[id] then
			root:Destroy()
			roots[id] = nil
		end
	end
	for id, unit in sim.units do
		local root = roots[id]
		local isNew = root == nil
		if isNew then
			root = Instance.new("Part")
			root.Name = tostring(id)
			root.Size = Vector3.new(4, 6, 4)
			root.Transparency = 1
			root.Anchored = true
			root.CanCollide = false
			root.CanTouch = false
			root:SetAttribute("Owner", unit.owner)
			roots[id] = root
		end
		local position = Vector3.new(unit.x, World.GROUND + 3, unit.z)
		if root.Position ~= position then
			root.Position = position
		end
		-- Setting an attribute to the value it already has sends nothing.
		root:SetAttribute("Level", unit.level)
		root:SetAttribute("Kind", unit.kind)
		root:SetAttribute("InCity", unit.pad ~= nil)
		root:SetAttribute("Fighting", unit.fighting)
		root:SetAttribute("Health", math.ceil(unit.hp / unit.maxHp * 50) / 50)
		if isNew then
			root.Parent = ninjaFolder
		end
	end
end

local function showBases()
	for id, base in sim.bases do
		local view = views.bases[id]
		local model: Model = view.model
		model:SetAttribute("Owner", base.owner)
		model:SetAttribute("Level", base.level)
		for key in Config.Defenses do
			model:SetAttribute("Built_" .. key, base.defenses[key] or 0)
		end
		local text = baseName(base) .. "\n" .. (if base.owner == 0 then "Unclaimed" else ownerTitle(base.owner))
		if base.kind == "bonus" then
			local leader, seconds = sim.leader(base)
			model:SetAttribute("Prize", base.prize)
			model:SetAttribute("Leader", leader)
			text = (if base.prize == "coins" then "Bonus City: Gold" elseif base.prize == "shards" then "Demon City: Shards" else "Bonus City: Ninjas") .. "\n"
			text ..= if leader == 0 then "Unclaimed" else "Longest: " .. ownerTitle(leader) .. " " .. math.floor(seconds) .. "s"
		end
		if view.label.Text ~= text then
			view.label.Text = text
		end
		view.bar.Visible = base.progress > 0
		if base.progress > 0 then
			view.fill.Size = UDim2.fromScale(base.progress, 1)
			view.fill.BackgroundColor3 = ownerColor(base.capturer)
		end
		for i, tower in base.towers do
			local shown = view.towers[i]
			local standing = tower.hp > 0
			local parent = if standing then model else nil
			if shown.model.Parent ~= parent then
				shown.model.Parent = parent
			end
			shown.bar.Visible = standing and tower.hp < tower.maxHp
			shown.fill.Size = UDim2.fromScale(math.clamp(tower.hp / tower.maxHp, 0, 1), 1)
		end
	end
end

-- Moves the crown to the flags of whoever has the strongest ninja, on their city and every base they hold.
local lastCrownNews = 0
local function showCrown()
	local before = sim.crowned
	local now = sim.updateCrown()
	if now == before then
		return
	end
	for lane, view in views.cities do
		if lane == before or lane == now then
			World.fly(view, lane, lane == now, false)
		end
	end
	for id, base in sim.bases do
		if base.owner > 0 and (base.owner == before or base.owner == now) then
			World.fly(views.bases[id], base.owner, base.owner == now, false)
		end
	end
	if seats[now] and sim.now - lastCrownNews >= Config.CROWN_NEWS then
		lastCrownNews = sim.now
		notice:FireAllClients(ownerName(now) .. " has the strongest ninja and wears the crown!", Config.CityColors[now], "capture")
	end
end

-- The Black Market dealer stands at the stall of every city with a player in it, but only while the market is open.
local dealers: { [number]: Model } = {}
local function showDealers()
	for lane, view in views.cities do
		local wanted = sim.eventEnds > 0 and sim.cities[lane] ~= nil
		local dealer = dealers[lane]
		if wanted and not dealer then
			dealers[lane] = Stall.dealer(view)
		elseif dealer and not wanted then
			dealer:Destroy()
			dealers[lane] = nil
		end
	end
end

-- The Daily Rewards board in each city shows how far that city's own player has come today.
local function showBoards()
	for lane, view in views.cities do
		local city = sim.cities[lane]
		Board.show(view.board, if city then math.floor(city.today) else nil, if city then city.streak else 0)
	end
end

local function atStall(lane: number): boolean
	local character = seats[lane] and seats[lane].Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		return false
	end
	-- A little extra, because the server sees a walking player slightly late.
	return (root.Position - views.cities[lane].stall.counter.Position).Magnitude <= Config.STALL_RANGE + 6
end

-- Puts a player's character back in their city. Returns whether there was a living one to move.
local function bringHome(player: Player, lane: number): boolean
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if character and root and humanoid and humanoid.Health > 0 then
		root.AssemblyLinearVelocity = Vector3.zero
		character:PivotTo(views.cities[lane].spawn.CFrame * CFrame.new(0, 4, 0))
		return true
	end
	return false
end

-- Nothing should get past the cliffs, but a glitch might: anyone outside them, under the ground or far above it goes home.
local function catchStrays()
	for lane, player in seats do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if root then
			local at = root.Position
			if math.sqrt(at.X ^ 2 + at.Z ^ 2) > Config.EDGE_DISTANCE + 8 or at.Y < -12 or at.Y > 400 then
				bringHome(player, lane)
			end
		end
	end
end

local homeReady: { [Player]: number } = {} -- when each player can next use the Home button

local function showPlayers()
	local eventOn = sim.eventEnds > 0
	workspace:SetAttribute("EventOn", eventOn)
	workspace:SetAttribute("EventBlood", if eventOn then sim.blood else sim.bloodFor > 0) -- the one that is on, or the next one
	workspace:SetAttribute("Crowned", sim.crowned)
	workspace:SetAttribute("EventSeconds", math.max(0, math.ceil((if eventOn then sim.eventEnds else sim.nextEvent) - sim.now)))
	for lane, city in sim.cities do
		local player = seats[lane]
		if player then
			local multiplier, owned = sim.multiplier(lane)
			player:SetAttribute("Coins", math.floor(city.coins))
			player:SetAttribute("Income", sim.income(lane))
			player:SetAttribute("Multiplier", multiplier)
			player:SetAttribute("Speed", city.speed)
			player:SetAttribute("StartLevel", city.startLevel)
			player:SetAttribute("Field", sim.fieldCount(lane))
			local power = math.floor(sim.power(lane))
			player:SetAttribute("Power", power)
			player:SetAttribute("Record", math.floor(city.record))
			player:SetAttribute("Best", city.best)
			player:SetAttribute("Rebirths", city.rebirths)
			local sign = Config.CityNames[lane] .. " City\n" .. ownerName(lane) -- players' own screens add the badge, see Badge.luau
			if views.cities[lane].label.Text ~= sign then
				views.cities[lane].label.Text = sign
			end
			player:SetAttribute("WorldPlace", worldPlaces[player.UserId])
			player:SetAttribute("Tokens", city.tokens)
			player:SetAttribute("Today", math.floor(city.today))
			player:SetAttribute("Streak", if city.streakDay == sim.today() then city.streak else nil)
			player:SetAttribute("HomeWait", math.max(0, math.ceil((homeReady[player] or 0) - sim.now)))
			for key, item in Config.Market do
				if item.type == "boost" then
					player:SetAttribute("Boost_" .. key, math.ceil(city.boosts[key] or 0))
				else
					player:SetAttribute("Bought_" .. key, city.bought[key] == true)
				end
			end
			for key, item in Config.Store do
				if item.type == "pass" then
					player:SetAttribute("Pass_" .. key, city.passes[key] == true)
				end
			end
			player:SetAttribute("MergerOff", city.mergerOff)
			player:SetAttribute("Shield", math.max(0, math.ceil(city.shieldUntil - sim.now)))
			local stats = player:FindFirstChild("leaderstats") :: any
			if stats then
				stats.Gold.Value = Config.short(city.coins)
				stats.Power.Value = Config.short(power)
				stats.Bases.Value = owned
				stats.Rebirths.Value = city.rebirths
				stats["King Time"].Value = math.floor(city.throneTime)
			end
		end
	end
end

---------------------------------------------------------------- players

local function addStat(parent: Instance, class: string, name: string)
	local stat = Instance.new(class)
	stat.Name = name
	stat.Parent = parent
end

local function onJoin(player: Player)
	local lane: number? = nil
	for i = 1, Config.MAX_PLAYERS do
		if not seats[i] then
			lane = i
			break
		end
	end
	if not lane then
		player:Kick("All 8 cities are taken. Please join another server!")
		return
	end
	seats[lane] = player

	local loaded, data, claim = Saves.load(player.UserId, function()
		return seats[lane] == player
	end)
	if seats[lane] ~= player then -- left while loading
		if loaded then
			Saves.save(player.UserId, claim, function()
				return data or {}
			end, true)
		end
		return
	end
	canSave[player] = loaded
	claims[player] = claim

	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	addStat(stats, "StringValue", "Gold")
	addStat(stats, "StringValue", "Power")
	addStat(stats, "IntValue", "Rebirths")
	addStat(stats, "IntValue", "King Time")
	addStat(stats, "IntValue", "Bases") -- last, as the War Map shows it too if Roblox's list runs out of room
	stats.Parent = player

	sim.join(lane, data)
	player:SetAttribute("Welcome", data ~= nil and (data.streakDay or 0) < sim.today()) -- back for a new day
	player.RespawnLocation = views.cities[lane].spawn
	player:SetAttribute("Lane", lane)
	Store.join(player)
	showPlayers()

	player.CharacterAdded:Connect(function(character)
		local humanoid = character:WaitForChild("Humanoid", 10) :: Humanoid?
		if humanoid then
			humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None -- Badge.luau shows a richer name
			humanoid.Died:Once(function()
				task.wait(Players.RespawnTime)
				if player.Parent then
					player:LoadCharacterAsync()
				end
			end)
		end
	end)
	player:LoadCharacterAsync()
	if not loaded then
		notice:FireClient(player, "Saving is off right now. Progress from this visit won't be kept.", BAD)
	end
end

local function onLeave(player: Player)
	local lane: number? = nil
	for i, seated in seats do
		if seated == player then
			lane = i
		end
	end
	if not lane then
		return
	end
	seats[lane] = nil
	if sim.cities[lane] then
		local data = sim.save(lane)
		sim.leave(lane)
		views.cities[lane].label.Text = Config.CityNames[lane] .. " City"
		if canSave[player] then
			task.spawn(Ranks.submit, player.UserId, data.record)
			task.spawn(Ranks.submitRebirths, player.UserId, data.rebirths, data.rebornAt)
			Saves.save(player.UserId, claims[player], function()
				return data
			end, true)
		end
	end
	canSave[player] = nil
	claims[player] = nil
	homeReady[player] = nil
end

-- Saves a player who is still here. Returns whether it worked.
local function saveNow(lane: number, player: Player, leaving: boolean?): boolean
	return Saves.save(player.UserId, claims[player], function()
		return if seats[lane] == player and sim.cities[lane] then sim.save(lane) else nil
	end, leaving)
end

local function laneOf(player: Player): number?
	for lane, seated in seats do
		if seated == player and sim.cities[lane] and player:GetAttribute("Lane") == lane then
			return lane
		end
	end
	return nil
end

Store.start({
	sim = sim,
	laneOf = laneOf,
	find = function(userId: number): Player?
		for _, player in seats do
			if player.UserId == userId then
				return player
			end
		end
		return nil
	end,
	canSave = function(player: Player): boolean
		return canSave[player] == true
	end,
	save = function(player: Player): boolean
		local lane = laneOf(player)
		return lane ~= nil and saveNow(lane, player)
	end,
	thank = function(player: Player, message: string)
		notice:FireClient(player, message, GOOD, "upgrade")
	end,
})

Players.PlayerAdded:Connect(onJoin)
Players.PlayerRemoving:Connect(onLeave)
for _, player in Players:GetPlayers() do
	task.spawn(onJoin, player)
end

local function saveEveryone(leaving: boolean?)
	local waiting = 0
	for lane, player in seats do
		if canSave[player] and sim.cities[lane] then
			waiting += 1
			task.spawn(function()
				saveNow(lane, player, leaving)
				waiting -= 1
			end)
			waiting += 1
			task.spawn(function()
				Ranks.submit(player.UserId, sim.cities[lane].record)
				waiting -= 1
			end)
		end
	end
	while waiting > 0 do
		task.wait()
	end
end

task.spawn(function()
	while true do
		task.wait(AUTOSAVE)
		saveEveryone()
	end
end)
game:BindToClose(function()
	saveEveryone(true)
	Saves.finish() -- players who are leaving right now
end)

-- The leaderboard of all players: send in new records, then fetch the top again.
task.spawn(function()
	while true do
		local here: { [number]: number } = {} -- the rebirths of everyone on this server
		for lane = 1, Config.MAX_PLAYERS do
			local player = seats[lane]
			if player and canSave[player] and sim.cities[lane] then
				here[player.UserId] = sim.cities[lane].rebirths
				local city = sim.cities[lane]
				Ranks.submit(player.UserId, city.record)
				Ranks.submitRebirths(player.UserId, city.rebirths, city.rebornAt)
			end
		end
		worldPlaces = Ranks.topRebirths() or worldPlaces
		local top = Ranks.top(here)
		if top then
			for _, entry in top do
				entry.worldPlace = worldPlaces[entry.id]
			end
			ranking.Value = HttpService:JSONEncode(top)
		elseif ranking.Value == "" then -- otherwise keep showing the last one that worked
			ranking.Value = "off"
		end
		task.wait(Config.RANK_EVERY)
	end
end)

---------------------------------------------------------------- requests from players

local AMOUNTS = { three = true, half = true, all = true, field = true }
local handlers: { [string]: (number, any, any) -> (boolean?, string?) } = {
	merge = function(lane, from, into)
		if type(from) == "number" and type(into) == "number" then
			sim.merge(lane, from, into)
		end
		return nil, nil
	end,
	mergeAll = function(lane)
		if sim.mergeAll(lane) == 0 then
			return false, "No matching ninjas to merge yet."
		end
		return nil, nil
	end,
	buy = function(lane, key)
		if type(key) == "string" and Config.Upgrades[key] then
			return sim.buy(lane, key)
		end
		return nil, nil
	end,
	market = function(lane, key)
		if type(key) == "string" and Config.Market[key] then
			if sim.eventEnds > 0 and not atStall(lane) then
				return false, "Visit the dealer at the stall in your city to buy that."
			end
			return sim.buyMarket(lane, key)
		end
		return nil, nil
	end,
	send = function(lane, target, amount)
		if type(target) == "string" and type(amount) == "string" and AMOUNTS[amount] then
			return sim.send(lane, target, amount)
		end
		return nil, nil
	end,
	home = function(lane) -- brings the player's own character back to their city
		local player = seats[lane]
		local wait = math.ceil((homeReady[player] or 0) - sim.now)
		if wait > 0 then
			return false, "You can go home again in " .. wait .. "s."
		end
		if bringHome(player, lane) then
			homeReady[player] = sim.now + Config.HOME_COOLDOWN
		end
		return nil, nil
	end,
	defend = function(lane, id, key)
		if type(id) == "string" and type(key) == "string" then
			return sim.buyDefense(lane, id, key)
		end
		return nil, nil
	end,
	store = function(lane, key)
		if type(key) == "string" and Config.Store[key] then
			return Store.prompt(seats[lane], lane, key)
		end
		return nil, nil
	end,
	rebirth = function(lane)
		return sim.rebirth(lane)
	end,
	recall = function(lane)
		return sim.recall(lane)
	end,
}

local SUCCESS_SOUNDS: { [string]: string } = { buy = "upgrade", rebirth = "king", market = "upgrade", defend = "upgrade", send = "march", recall = "march" }
local budget: { [Player]: number } = {} -- stops anyone flooding the server with requests
action.OnServerEvent:Connect(function(player: Player, name: any, a: any, b: any)
	local lane = player:GetAttribute("Lane") :: number?
	local handler = type(name) == "string" and handlers[name]
	local used = budget[player] or 0
	if not lane or not handler or not sim.cities[lane] or seats[lane] ~= player or used >= 20 then
		return
	end
	budget[player] = used + 1
	local ok, message = handler(lane, a, b)
	if message then
		notice:FireClient(player, message, if ok then GOOD else BAD, if ok then SUCCESS_SOUNDS[name] else "denied")
	end
end)

---------------------------------------------------------------- main loop

local pending, second, crownCheck = 0, 0, 0
RunService.Heartbeat:Connect(function(dt)
	pending = math.min(pending + dt, 0.5)
	if pending < TICK then
		return
	end
	while pending >= TICK do
		pending -= TICK
		sim.step(TICK)
		second += TICK
		crownCheck += TICK
	end
	if second >= 1 then
		second = 0
		table.clear(budget)
		catchStrays()
	end
	if crownCheck >= Config.CROWN_CHECK then
		crownCheck = 0
		showCrown()
	end
	showNinjas()
	showBases()
	showDealers()
	showBoards()
	showPlayers()
end)
