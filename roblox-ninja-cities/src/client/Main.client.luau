--!strict
-- Draws the ninjas smoothly, handles picking and merging them, and keeps the screen up to date.
local HttpService = game:GetService("HttpService")
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config")) :: any
local Audio = require(script.Parent.Audio) :: any
local Badge = require(script.Parent.Badge) :: any
local Detail = require(script.Parent.Detail) :: any
local Hud = require(script.Parent.Hud) :: any
local Falls = require(script.Parent.Falls) :: any
local Koi = require(script.Parent.Koi) :: any
local NinjaModel = require(script.Parent.NinjaModel) :: any
local Pad = require(script.Parent.Pad) :: any
local Pictures = require(script.Parent.Pictures) :: any
local Sky = require(script.Parent.Sky) :: any
local Strikes = require(script.Parent.Strikes) :: any

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local action = remotes:WaitForChild("Action") :: RemoteEvent
local notice = remotes:WaitForChild("Notice") :: RemoteEvent
local shot = remotes:WaitForChild("Shot") :: UnreliableRemoteEvent
local ninjas = workspace:WaitForChild("Ninjas")
local map = workspace:WaitForChild("Map")

while not player:GetAttribute("Lane") do
	player:GetAttributeChangedSignal("Lane"):Wait()
end
local lane = player:GetAttribute("Lane") :: number

local onPhone = UserInputService.TouchEnabled and not UserInputService.MouseEnabled

Falls.start(map:WaitForChild("Nature"))
Koi.start(map:WaitForChild("Nature")) -- before Low Detail puts any pieces away
Sky.start(map)
Detail.start(map)
Detail.set(map, onPhone) -- phones start in Low Detail
NinjaModel.low = onPhone
Strikes.low = onPhone
Sky.low = onPhone
Pictures.low = onPhone

local effects = Instance.new("Folder")
effects.Name = "Effects"
effects.Parent = workspace

---------------------------------------------------------------- effects

local function effectPart(size: Vector3, cf: CFrame, color: Color3): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Material = Enum.Material.Neon
	p.Color = color
	p.Size = size
	p.CFrame = cf
	p.Parent = effects
	return p
end

local function fade(p: Part, seconds: number, goal: { [string]: any })
	local tween = TweenService:Create(p, TweenInfo.new(seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), goal)
	tween.Completed:Once(function()
		p:Destroy()
	end)
	tween:Play()
end

local function burst(position: Vector3, color: Color3, size: number)
	local p = effectPart(Vector3.one, CFrame.new(position), color)
	p.Shape = Enum.PartType.Ball
	p.Transparency = 0.2
	fade(p, 0.4, { Size = Vector3.one * size, Transparency = 1 })
end

local FIRE = Color3.fromRGB(255, 130, 40)
shot.OnClientEvent:Connect(function(from: Vector3, to: Vector3, cannon: boolean?)
	if cannon then -- a fireball in two halves of a low arc, then a blast where it lands
		local top = (from + to) / 2 + Vector3.new(0, 9, 0)
		local ball = effectPart(Vector3.one * 2.4, CFrame.new(from), FIRE)
		ball.Shape = Enum.PartType.Ball
		burst(from, FIRE, 5)
		Audio.at("attack5", from, 0.7)
		local rise = TweenService:Create(ball, TweenInfo.new(0.22, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { CFrame = CFrame.new(top) })
		rise.Completed:Once(function()
			local fall = TweenService:Create(ball, TweenInfo.new(0.22, Enum.EasingStyle.Sine, Enum.EasingDirection.In), { CFrame = CFrame.new(to) })
			fall.Completed:Once(function()
				ball:Destroy()
				burst(to, FIRE, Config.CANNON_BLAST * 2)
				burst(to, Color3.fromRGB(255, 225, 130), Config.CANNON_BLAST)
				Audio.at("boom", to, 1.2)
				local camera = workspace.CurrentCamera
				if camera and (camera.CFrame.Position - to).Magnitude < 60 then
					Pad.buzz("GameplayExplosion")
				end
			end)
			fall:Play()
		end)
		rise:Play()
		return
	end
	local p = effectPart(Vector3.new(0.25, 0.25, 3), CFrame.lookAt(from, to), Color3.fromRGB(255, 230, 150))
	Audio.at("arrow", from)
	fade(p, 0.18, { CFrame = CFrame.lookAt(to, to + (to - from)) })
end)

---------------------------------------------------------------- raising flags

local RAISE_TIME = 3
type Raising = { model: Model, top: CFrame, drop: number, start: number }
local raising: { Raising } = {}

local function onFlag(thing: Instance)
	if thing.Name ~= "Flag" or not thing:IsA("Model") then
		return
	end
	local drop = (thing:GetAttribute("Drop") or 0) :: number
	local start = (thing:GetAttribute("RaisedAt") or 0) :: number
	if drop <= 0 or workspace:GetServerTimeNow() - start > RAISE_TIME then
		return -- went up before we got here
	end
	-- Wait for every piece to arrive, so none gets left at the top.
	local count = (thing:GetAttribute("Parts") or 0) :: number
	while #thing:GetChildren() < count and thing.Parent do
		task.wait()
	end
	if thing.Parent then
		table.insert(raising, { model = thing, top = thing:GetPivot(), drop = drop, start = start })
	end
end

local function raiseFlags()
	local now = workspace:GetServerTimeNow()
	for i = #raising, 1, -1 do
		local flag = raising[i]
		local t = math.clamp((now - flag.start) / RAISE_TIME, 0, 1)
		local left = (1 - t) ^ 2
		flag.model:PivotTo(CFrame.new(0, -flag.drop * left, 0) * flag.top)
		if t >= 1 or not flag.model.Parent then
			table.remove(raising, i)
		end
	end
end

map.DescendantAdded:Connect(onFlag)
for _, thing in map:GetDescendants() do
	task.spawn(onFlag, thing)
end

---------------------------------------------------------------- drawing ninjas

type View = { root: BasePart, drawn: any, position: Vector3, facing: CFrame, level: number, state: string, full: boolean,
	attack: number, -- how far through the current attack, 0 to 1
	blow: number, -- the next blow of it to land
	aim: Vector3?, -- what they are attacking
	offset: CFrame, -- jumps, dashes and spins
}
local views: { [BasePart]: View } = {}

-- Ninjas are only drawn in full detail close to the camera; further away they use far fewer parts.
local function isNear(position: Vector3, already: boolean): boolean
	local camera = workspace.CurrentCamera
	local reach = if NinjaModel.low then 45 else 140
	if already then
		reach *= 1.25 -- so nobody flickers back and forth at the edge
	end
	return camera ~= nil and (camera.CFrame.Position - position).Magnitude < reach
end

local function draw(root: BasePart, full: boolean): any
	local drawn = NinjaModel.build(root:GetAttribute("Level"), root:GetAttribute("Owner"), root:GetAttribute("Kind"), full)
	drawn.model.Parent = effects
	return drawn
end

local function onAdded(child: Instance)
	local root = child :: BasePart
	local position = root.Position - Vector3.new(0, 3, 0)
	local home = Vector3.new(0, position.Y, 0)
	local facing = if position.Magnitude > 5 then CFrame.lookAt(position, home).Rotation else CFrame.identity
	local full = isNear(position, false)
	views[root] = {
		root = root,
		full = full,
		drawn = draw(root, full),
		position = position,
		facing = facing,
		level = root:GetAttribute("Level") :: number,
		state = "",
		attack = 0,
		blow = 1,
		aim = nil,
		offset = CFrame.identity,
	}
end

local function redraw(root: BasePart, view: View)
	view.drawn.model:Destroy()
	view.drawn = draw(root, view.full)
	view.state = ""
end

ninjas.ChildAdded:Connect(onAdded)
for _, child in ninjas:GetChildren() do
	onAdded(child)
end

---------------------------------------------------------------- attacking

local REACH = 14 -- a little over the distance ninjas fight at

-- The nearest enemy ninja, or failing that the nearest enemy tower.
local function findTarget(root: BasePart, view: View): Vector3?
	local owner = root:GetAttribute("Owner")
	local best: Vector3? = nil
	local nearest = REACH
	for other, seen in views do
		if not other:GetAttribute("InCity") and other:GetAttribute("Owner") ~= owner then
			local d = (seen.position - view.position).Magnitude
			if d < nearest then
				nearest, best = d, seen.position
			end
		end
	end
	if best then
		return best
	end
	for _, base in map:GetChildren() do
		if base:GetAttribute("Owner") and base:GetAttribute("Owner") ~= owner then
			for _, tower in base:GetChildren() do
				local platform = tower.Name == "Tower" and tower:FindFirstChild("Platform") :: BasePart?
				if platform then
					local spot = Vector3.new(platform.Position.X, view.position.Y, platform.Position.Z)
					local d = (spot - view.position).Magnitude
					if d < nearest then
						nearest, best = d, spot
					end
				end
			end
		end
	end
	return best
end

local function strike(view: View, level: number, style: any, eye: Vector3)
	local ahead = view.facing * Vector3.new(0, 0, -4)
	local target = view.aim or view.position + ahead
	for _, sound in style.sounds[view.blow] do
		Audio.at(sound, view.position, 1.08 - (level - 1) % 5 * 0.04) -- deeper with each level of a group
	end
	if level >= 40 and view.blow == #style.hits then
		Audio.at("roar", view.position, 0.8)
	end
	if (eye - view.position).Magnitude < (if Strikes.low then 80 else 170) then
		Strikes.cast(level, view.blow, CFrame.new(view.position) * view.facing, target, view.drawn.scale, NinjaModel.glow(level))
	end
end

---------------------------------------------------------------- merging

local selected: BasePart? = nil
local highlights: { Highlight } = {}
for i = 1, 8 do
	local h = Instance.new("Highlight")
	h.FillTransparency = 0.6
	h.OutlineColor = Color3.new(1, 1, 1)
	h.FillColor = if i == 1 then Color3.fromRGB(255, 220, 90) else Color3.fromRGB(110, 255, 140)
	h.Enabled = false
	h.Parent = effects
	highlights[i] = h
end

local pointed: BasePart? = nil -- the ninja a controller would pick or merge with
local pointer = Instance.new("Highlight")
pointer.FillTransparency = 0.45
pointer.FillColor = Color3.fromRGB(120, 210, 255)
pointer.OutlineColor = Color3.fromRGB(255, 220, 90)
pointer.Enabled = false
pointer.Parent = effects

-- Lights up the chosen ninja in gold and the ones it can merge with in green.
local function showSelection()
	local used = 0
	local function light(root: BasePart)
		local view = views[root]
		if view and root ~= pointed and used < #highlights then
			used += 1
			highlights[used].Adornee = view.drawn.model
			highlights[used].Enabled = true
		end
	end
	local chosen = selected
	if chosen then
		light(chosen)
		for root, view in views do
			if root ~= chosen and view.level == chosen:GetAttribute("Level") and root:GetAttribute("Owner") == lane and root:GetAttribute("InCity") then
				light(root)
			end
		end
	end
	local aimed = pointed and views[pointed]
	pointer.Enabled = aimed ~= nil
	if aimed then
		pointer.Adornee = aimed.drawn.model
	end
	for i = used + 1, #highlights do
		highlights[i].Enabled = false
		highlights[i].Adornee = nil
	end
end

local picking = RaycastParams.new()
picking.FilterType = Enum.RaycastFilterType.Include
picking.FilterDescendantsInstances = { ninjas }

local function ninjaAt(x: number, y: number): BasePart?
	local camera = workspace.CurrentCamera
	if not camera then
		return nil
	end
	local ray = camera:ScreenPointToRay(x, y)
	local hit = workspace:Raycast(ray.Origin, ray.Direction * 600, picking)
	local root = hit and hit.Instance
	if root and root:GetAttribute("Owner") == lane and root:GetAttribute("InCity") then
		return root
	end
	return nil
end

local function tryMerge(from: BasePart, into: BasePart): boolean
	if from == into or from:GetAttribute("Level") ~= into:GetAttribute("Level") then
		return false
	end
	action:FireServer("merge", tonumber(from.Name), tonumber(into.Name))
	selected = nil
	showSelection()
	return true
end

local function isPress(input: InputObject): boolean
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

-- Tap one ninja then another, or drag one onto the other.
UserInputService.InputBegan:Connect(function(input, used)
	if used or not isPress(input) then
		return
	end
	local root = ninjaAt(input.Position.X, input.Position.Y)
	if root and selected and selected.Parent and tryMerge(selected, root) then
		return
	end
	selected = if root == selected then nil else root
	showSelection()
end)
UserInputService.InputEnded:Connect(function(input)
	local chosen = selected
	if not isPress(input) or not chosen then
		return
	end
	local root = ninjaAt(input.Position.X, input.Position.Y)
	if root and chosen.Parent then
		tryMerge(chosen, root)
	end
end)

-- With a controller, the ninja nearest to you is the one you pick; after that, the nearest one that matches it.
local PICK_RANGE = 22
local function findPointed(): BasePart?
	local body = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not body then
		return nil
	end
	local here = (body.CFrame * CFrame.new(0, 0, -2)).Position -- a step ahead, so turning to one chooses it
	local level = if selected then selected:GetAttribute("Level") else nil
	local best: BasePart? = nil
	local nearest = if selected then math.huge else PICK_RANGE
	for root, view in views do
		if root ~= selected and root:GetAttribute("Owner") == lane and root:GetAttribute("InCity") and (not level or root:GetAttribute("Level") == level) then
			local away = view.position - here
			local d = Vector2.new(away.X, away.Z).Magnitude - (if root == pointed then 1.5 else 0) -- so it doesn't flicker between two
			if d < nearest then
				nearest, best = d, root
			end
		end
	end
	return best
end

local function point(root: BasePart?)
	if root ~= pointed then
		pointed = root
		showSelection()
	end
end

local function grab()
	local chosen, target = selected, pointed
	if chosen and chosen.Parent and target then
		pointed = nil
		tryMerge(chosen, target)
		Pad.buzz("GameplayCollision")
	elseif target then
		selected = target
		pointed = nil
		showSelection()
		Pad.buzz("UIClick")
	elseif chosen then -- nothing to merge it with
		selected = nil
		showSelection()
	end
end

local function drop(): boolean
	if not selected then
		return false
	end
	selected = nil
	showSelection()
	return true
end

ninjas.ChildRemoved:Connect(function(child)
	local root = child :: BasePart
	local view = views[root]
	if not view then
		return
	end
	if not root:GetAttribute("InCity") then
		burst(view.position + Vector3.new(0, 2.5, 0), Color3.fromRGB(210, 210, 220), 6)
	end
	view.drawn.model:Destroy()
	views[root] = nil
	if selected == root then
		selected = nil
	end
	if pointed == root then
		pointed = nil
	end
	showSelection()
end)

---------------------------------------------------------------- every frame

local crown = map:WaitForChild("main"):WaitForChild("Crown") :: Model
local clock = 0
RunService.RenderStepped:Connect(function(dt)
	clock += dt
	crown:PivotTo(crown:GetPivot() * CFrame.Angles(0, dt * 0.6, 0))
	Badge.update(clock)
	Sky.update(workspace:GetServerTimeNow())

	local camera = workspace.CurrentCamera
	local eye = if camera then camera.CFrame.Position else Vector3.zero
	local parts: { BasePart } = {}
	local frames: { CFrame } = {}
	Koi.swim(clock, eye, parts, frames)
	Falls.flow(clock, eye, parts, frames)
	local battling = false
	local redraws = 4 -- at most this many a frame, to keep things smooth
	for root, view in views do
		local level = root:GetAttribute("Level") :: number
		if level ~= view.level then
			view.level = level
			redraw(root, view)
			burst(view.position + Vector3.new(0, 2.5, 0), Color3.fromRGB(255, 220, 90), 11)
			if root:GetAttribute("Owner") == lane then
				Audio.play("merge", 0.9 + math.min(level, 20) * 0.03) -- higher levels ring higher
			end
			showSelection()
		end

		local near = isNear(view.position, view.full)
		if near ~= view.full and redraws > 0 then
			redraws -= 1
			view.full = near
			redraw(root, view)
			if selected then
				showSelection()
			end
		end
		view.drawn.spin(clock + level)

		-- The server moves ninjas ten times a second; glide between those positions.
		local goal = root.Position - Vector3.new(0, 3, 0)
		local gap = goal - view.position
		if gap.Magnitude > 20 then
			view.position = goal
		else
			view.position += gap * math.min(1, dt * 9)
		end
		local fighting = root:GetAttribute("Fighting") == true
		local toward = if fighting and view.aim then view.aim - view.position else gap
		if Vector3.new(toward.X, 0, toward.Z).Magnitude > 0.4 then
			view.facing = view.facing:Lerp(CFrame.lookAt(Vector3.zero, Vector3.new(toward.X, 0, toward.Z)).Rotation, math.min(1, dt * 10))
		end
		table.insert(parts, view.drawn.root)

		local state = if fighting then "fight" elseif gap.Magnitude > 0.4 then "walk" else "idle"
		if state == "fight" then
			battling = battling or root:GetAttribute("Owner") == lane
			local style = Strikes.style(level)
			if view.state ~= "fight" then -- start at different moments, so a crowd doesn't move as one
				view.attack = math.random() * 0.25
				view.blow = 1
				view.aim = findTarget(root, view)
			end
			view.attack += math.min(dt, 0.1) / style.period
			while style.hits[view.blow] and view.attack >= style.hits[view.blow] do
				strike(view, level, style, eye)
				view.blow += 1
			end
			if view.attack >= 1 then
				view.attack -= 1
				view.blow = 1
				view.aim = findTarget(root, view)
			end
		end
		if (eye - view.position).Magnitude < 220 and (state ~= "idle" or view.state ~= "idle") then
			view.offset = view.drawn.pose(state, clock + level, view.attack)
			view.state = state
		else
			view.offset = CFrame.identity
			if state ~= "fight" then
				view.state = "idle"
			end
		end
		table.insert(frames, CFrame.new(view.position) * view.facing * view.offset)
		local health = (root:GetAttribute("Health") or 1) :: number
		view.drawn.bar.Visible = health < 1
		view.drawn.fill.Size = UDim2.fromScale(math.clamp(health, 0, 1), 1)
	end
	Audio.update(dt, battling)
	raiseFlags()
	Strikes.update(dt)
	workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
end)

---------------------------------------------------------------- screen

local hud = Hud.build(lane, onPhone, function(...)
	action:FireServer(...)
end, Audio.setMusic, Audio.setEffects, function(low: boolean)
	Detail.set(map, low)
	NinjaModel.low = low
	Strikes.low = low
	Sky.low = low
	Pictures.low = low
	for root, view in views do
		view.full = isNear(view.position, false)
		redraw(root, view)
	end
	showSelection()
end)
hud.gui.Parent = player:WaitForChild("PlayerGui")

---------------------------------------------------------------- controllers

local playerGui = player:WaitForChild("PlayerGui") :: PlayerGui
playerGui.SelectionImageObject = hud.marker
Pad.start(hud, {
	grab = grab,
	drop = drop,
	moved = function()
		Audio.play("arrow", 1.6, 0.25)
	end,
})
RunService.RenderStepped:Connect(function(dt)
	Pad.update(dt)
	local busy = not Pad.on or hud.menu() ~= nil
	point(if busy then nil else findPointed())
	local picked = selected ~= nil
	hud.setHints(
		if picked then (if pointed then "Merge" else "No match, let go") elseif pointed then "Pick up ninja" else nil,
		if picked and pointed then "Let go" else nil
	)
end)

---------------------------------------------------------------- the Black Market dealer

local myCity = map:WaitForChild("City" .. lane)
local counter = myCity:WaitForChild("Stall"):WaitForChild("Counter") :: BasePart
local SMOKE = Color3.fromRGB(150, 80, 220)
local dealer: Model? = nil
local dealerHome = CFrame.identity

local function onDealer(thing: Instance)
	if thing:IsA("ProximityPrompt") then
		if thing:IsDescendantOf(myCity) then
			thing.Triggered:Connect(if thing.Name == "DailyPrompt" then hud.openDaily else hud.openMarket)
		else
			thing.Enabled = false -- you can only use the stall and the board in your own city
		end
	elseif thing.Name == "Dealer" and thing:IsA("Model") and thing.Parent == myCity then
		burst(counter.Position + Vector3.new(0, 3, 0), SMOKE, 14)
	elseif thing.Name == "Figure" and thing:IsA("Model") and thing:IsDescendantOf(myCity) then
		-- Wait for every piece to arrive, so none gets left behind when they start to float.
		local count = (thing:GetAttribute("Parts") or 0) :: number
		while #thing:GetChildren() < count and thing.Parent do
			task.wait()
		end
		if thing.Parent then
			dealerHome = thing:GetPivot()
			dealer = thing
		end
	end
end
map.DescendantAdded:Connect(onDealer)
for _, thing in map:GetDescendants() do
	task.spawn(onDealer, thing)
end
myCity.ChildRemoved:Connect(function(thing)
	if thing.Name == "Dealer" then
		dealer = nil
		burst(counter.Position + Vector3.new(0, 3, 0), SMOKE, 14)
	end
end)
RunService.RenderStepped:Connect(function()
	if dealer and dealer.Parent then -- they never quite touch the ground
		local t = os.clock()
		dealer:PivotTo(dealerHome * CFrame.new(0, math.sin(t * 1.6) * 0.25, 0) * CFrame.Angles(0, math.sin(t * 0.7) * 0.15, 0))
	end
end)

local function atStall(): boolean
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	return root ~= nil and (root.Position - counter.Position).Magnitude <= Config.STALL_RANGE
end

notice.OnClientEvent:Connect(function(message: string, color: Color3, sound: string?)
	hud.notice(message, color)
	if sound == "denied" then
		Audio.play("lost", 1.8, 0.35)
		Pad.buzz("UINotification")
	elseif sound then
		Audio.play(sound)
	end
end)

-- Everyone on this server, strongest ninja first. On a tie the crown's owner leads.
local function serverRanks(): { any }
	local list: { any } = {}
	local crowned = workspace:GetAttribute("Crowned")
	for _, other in Players:GetPlayers() do
		local seat = other:GetAttribute("Lane") :: number?
		if seat then
			table.insert(list, {
				id = other.UserId,
				name = Config.playerName(other.DisplayName, other.Name),
				lane = seat,
				rebirths = other:GetAttribute("Rebirths") or 0,
				worldPlace = other:GetAttribute("WorldPlace"),
				power = other:GetAttribute("Power") or 0,
			})
		end
	end
	table.sort(list, function(a: any, b: any)
		if a.power ~= b.power then
			return a.power > b.power
		elseif (a.lane == crowned) ~= (b.lane == crowned) then
			return a.lane == crowned
		end
		return a.lane < b.lane
	end)
	return list
end

-- Prices come from Roblox, so the store always shows what will really be charged.
local prices: { [string]: number } = {}
for key, item in Config.Store do
	if item.storeId > 0 then
		task.spawn(function()
			local kind = if item.type == "pass" then Enum.InfoType.GamePass else Enum.InfoType.Product
			for attempt = 1, 5 do
				local ok, info: any = pcall(function()
					return MarketplaceService:GetProductInfoAsync(item.storeId, kind)
				end)
				local price: number? = if ok then info.PriceInRobux else nil
				if price then
					prices[key] = price
					return
				end
				task.wait(attempt * 3)
			end
		end)
	end
end

local ranking = remotes:WaitForChild("Ranking") :: StringValue
local globalRanks: { any }? = nil
local globalText = ""

while true do
	if ranking.Value ~= globalText then
		globalText = ranking.Value
		if globalText ~= "off" then
			globalRanks = HttpService:JSONDecode(globalText)
		end
	end
	hud.setRanks({
		me = player.UserId,
		record = player:GetAttribute("Record") or 0,
		server = serverRanks(),
		global = globalRanks,
		off = globalText == "off",
	})
	local camera = workspace.CurrentCamera
	if camera then
		hud.resize(camera.ViewportSize, GuiService.ViewportDisplaySize == Enum.DisplaySize.Large, GuiService:GetGuiInset().Y)
	end
	hud.setMoney({
		coins = player:GetAttribute("Coins") or 0,
		income = player:GetAttribute("Income") or 0,
		multiplier = player:GetAttribute("Multiplier") or 1,
		speed = player:GetAttribute("Speed") or 0,
		startLevel = player:GetAttribute("StartLevel") or 0,
		rebirths = player:GetAttribute("Rebirths") or 0,
	})
	hud.setRebirth(player:GetAttribute("Rebirths") or 0, player:GetAttribute("Best") or 1)
	hud.setHome(player:GetAttribute("HomeWait") or 0)
	local owners, levels = {}, {}
	local prizes, leaders = {}, {}
	local mine: { any } = {}
	for _, model in map:GetChildren() do
		local owner = model:GetAttribute("Owner")
		if owner then
			owners[model.Name] = owner
			levels[model.Name] = model:GetAttribute("Level")
			prizes[model.Name] = model:GetAttribute("Prize")
			leaders[model.Name] = model:GetAttribute("Leader")
			if owner == lane and string.sub(model.Name, 1, 5) ~= "bonus" then
				local built = {}
				for key in Config.Defenses do
					built[key] = model:GetAttribute("Built_" .. key) or 0
				end
				table.insert(mine, { id = model.Name, level = model:GetAttribute("Level") or 1, built = built })
			end
		end
	end
	local boosts, bought = {}, {}
	for key, item in Config.Market do
		boosts[key] = player:GetAttribute("Boost_" .. key) or 0
		bought[key] = player:GetAttribute("Bought_" .. key) or false
	end
	hud.setMarket({
		open = workspace:GetAttribute("EventOn") or false,
		near = atStall(),
		seconds = workspace:GetAttribute("EventSeconds") or 0,
		tokens = player:GetAttribute("Tokens") or 0,
		best = player:GetAttribute("Best") or 1,
		startLevel = player:GetAttribute("StartLevel") or 0,
		boosts = boosts,
		bought = bought,
	})
	hud.setDaily({
		today = player:GetAttribute("Today") or 0,
		best = player:GetAttribute("Best") or 1,
		startLevel = player:GetAttribute("StartLevel") or 0,
		streak = player:GetAttribute("Streak") or 0,
		welcome = player:GetAttribute("Welcome") or false,
		untilReset = 86400 - math.floor(workspace:GetServerTimeNow()) % 86400,
	})
	hud.setEvent(workspace:GetAttribute("EventOn") or false, workspace:GetAttribute("EventBlood") or false, workspace:GetAttribute("EventSeconds") or 0, prizes, leaders)
	table.sort(mine, function(a: any, b: any)
		return a.id < b.id
	end)
	hud.setDefenses({ bases = mine, coins = player:GetAttribute("Coins") or 0, best = player:GetAttribute("Best") or 1 })
	local owned = {}
	for key in Config.Store do
		owned[key] = player:GetAttribute("Pass_" .. key) or false
	end
	hud.setStore({
		testing = RunService:IsStudio(),
		prices = prices,
		owned = owned,
		best = player:GetAttribute("Best") or 1,
		mergerOff = player:GetAttribute("MergerOff") or false,
	})
	hud.setBases(owners, levels, player:GetAttribute("Shield") or 0)
	Badge.tag(map)
	task.wait(0.2)
end
