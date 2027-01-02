--!strict
-- Everything on the screen: money, upgrades, the merge button and the war map.
local Config = require(game:GetService("ReplicatedStorage").Shared.Config) :: any

local Badge = require(script.Parent.Badge) :: any
local Pictures = require(script.Parent.Pictures) :: any

local Hud = {}

local BRUSH = (Enum.Font :: any)[Config.FONT]

local INK = Color3.fromRGB(30, 26, 38)
local PANEL = Color3.fromRGB(46, 40, 58)
local WHITE = Color3.new(1, 1, 1)
local SOFT = Color3.fromRGB(200, 192, 214)
local GOLD = Color3.fromRGB(255, 208, 80)
local GREEN = Color3.fromRGB(70, 190, 100)
local RED = Color3.fromRGB(205, 66, 62)
local OFF = Color3.fromRGB(88, 80, 102)
local VIOLET = Color3.fromRGB(205, 150, 255)
local STALL = Color3.fromRGB(120, 56, 180)

local BOOST_TEXT: { [string]: string } = {
	money = "x" .. Config.MONEY_BOOST .. " gold",
	spawn = "Ninjas appear x" .. Config.SPAWN_BOOST .. " as fast",
	war = "x" .. Config.WAR_BOOST .. " damage",
}
local FIGHTER_TEXT: { [string]: string } = {
	ronin = "x" .. Config.Fighters.ronin.damage .. " damage",
	oni = "x" .. Config.Fighters.oni.hp .. " health",
	master = "x" .. Config.Fighters.master.damage .. " damage, x" .. Config.Fighters.master.hp .. " health",
}

local AMOUNTS = { { "three", "Best 3" }, { "half", "Half" }, { "all", "All" }, { "field", "Field" } }

local function make(class: string, parent: Instance?, props: { [string]: any }): any
	local thing = Instance.new(class) :: any
	for key, value in props do
		thing[key] = value
	end
	thing.Parent = parent
	return thing
end

local function round(thing: Instance, radius: number)
	make("UICorner", thing, { CornerRadius = if radius < 0 then UDim.new(0.5, 0) else UDim.new(0, radius) })
end

local function text(parent: Instance, name: string, position: UDim2, size: UDim2, fontSize: number, color: Color3, bold: boolean?): TextLabel
	return make("TextLabel", parent, {
		Name = name,
		BackgroundTransparency = 1,
		Position = position,
		Size = size,
		Font = if bold then BRUSH else Enum.Font.GothamBold,
		TextSize = fontSize,
		TextColor3 = color,
		TextWrapped = true,
		Text = "",
	})
end

local buttons: { GuiButton } = {}
local function button(parent: Instance, name: string, position: UDim2, size: UDim2, color: Color3, label: string, fontSize: number): TextButton
	local b = make("TextButton", parent, {
		Name = name,
		Position = position,
		Size = size,
		BackgroundColor3 = color,
		BorderSizePixel = 0,
		Font = BRUSH,
		TextSize = fontSize,
		TextColor3 = WHITE,
		Text = label,
	})
	round(b, 10)
	table.insert(buttons, b)
	return b
end

---------------------------------------------------------------- currency icons, drawn from plain frames so there is nothing to upload

local function block(parent: Instance, x: number, y: number, width: number, height: number, color: Color3): Frame
	return make("Frame", parent, {
		Name = "Bit",
		Position = UDim2.fromScale(x, y),
		Size = UDim2.fromScale(width, height),
		BackgroundColor3 = color,
		BorderSizePixel = 0,
	})
end

-- An old gold coin with a square hole.
local function drawCoin(icon: Frame)
	for _, ring in {
		{ 0, Color3.fromRGB(122, 74, 10) },
		{ 0.06, Color3.fromRGB(255, 226, 110) },
		{ 0.14, Color3.fromRGB(214, 142, 24) },
		{ 0.2, Color3.fromRGB(255, 196, 48) },
	} do
		local inset = ring[1] :: number
		round(block(icon, inset, inset, 1 - inset * 2, 1 - inset * 2, ring[2] :: Color3), -1)
	end
	block(icon, 0.34, 0.34, 0.32, 0.32, Color3.fromRGB(255, 232, 130))
	block(icon, 0.39, 0.39, 0.22, 0.22, Color3.fromRGB(110, 66, 10))
end

-- A purple crystal: a long body with a point at each end. Each point is two squares cut corner to corner by a
-- gradient that turns see-through, which gives smooth straight edges at any size.
local function facet(parent: Instance, x: number, y: number, size: number, toward: number, color: Color3)
	make("UIGradient", block(parent, x, y, size, size, color), {
		Rotation = toward,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.49, 0),
			NumberSequenceKeypoint.new(0.53, 1),
			NumberSequenceKeypoint.new(1, 1),
		}),
	})
end
local function drawCrystal(parent: Instance, half: number, body: number, colors: { Color3 })
	local top, bottom = 0.5 - body / 2, 0.5 + body / 2
	facet(parent, 0.5 - half, top - half, half, 225, colors[1])
	facet(parent, 0.5, top - half, half, 315, colors[2])
	block(parent, 0.5 - half, top - 0.01, half, body + 0.02, colors[3])
	block(parent, 0.5, top - 0.01, half, body + 0.02, colors[4])
	facet(parent, 0.5 - half, bottom, half, 135, colors[5])
	facet(parent, 0.5, bottom, half, 45, colors[6])
end
local function drawShard(icon: Frame)
	local tilted = block(icon, 0, 0, 1, 1, WHITE)
	tilted.BackgroundTransparency = 1
	tilted.Rotation = 18
	local EDGE = Color3.fromRGB(52, 18, 96)
	drawCrystal(tilted, 0.31, 0.38, { EDGE, EDGE, EDGE, EDGE, EDGE, EDGE })
	drawCrystal(tilted, 0.24, 0.38, {
		Color3.fromRGB(246, 218, 255),
		Color3.fromRGB(206, 142, 255),
		Color3.fromRGB(216, 158, 255),
		Color3.fromRGB(150, 72, 240),
		Color3.fromRGB(168, 92, 248),
		Color3.fromRGB(112, 42, 200),
	})
end

local BLOOD = Color3.fromRGB(255, 84, 76) -- Blood Moon

local function drawIcon(parent: Instance, kind: string, position: UDim2, size: number): Frame
	local icon = make("Frame", parent, {
		Name = "Icon",
		Position = position,
		Size = UDim2.fromOffset(size, size),
		BackgroundTransparency = 1,
	})
	if kind == "gold" then
		drawCoin(icon)
	else
		drawShard(icon)
	end
	return icon
end

type Amount = { label: TextLabel, icon: Frame }

-- Centred text with a currency icon in front of it.
local function amountText(parent: Instance, name: string, kind: string, position: UDim2, size: UDim2, fontSize: number, color: Color3): Amount
	local holder = make("Frame", parent, { Name = name, Position = position, Size = size, BackgroundTransparency = 1 })
	make("UIListLayout", holder, {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 5),
	})
	local icon = drawIcon(holder, kind, UDim2.new(), math.floor(fontSize * 1.15))
	icon.LayoutOrder = 1
	local label = text(holder, "Label", UDim2.new(), UDim2.fromScale(0, 1), fontSize, color, true)
	label.TextWrapped = false
	label.AutomaticSize = Enum.AutomaticSize.X
	label.LayoutOrder = 2
	return { label = label, icon = icon }
end

-- Shows a price, or plain words such as "MAX" without the icon.
local function setAmount(amount: Amount, price: number?, otherwise: string)
	amount.label.Text = if price then Config.short(price) else otherwise
	amount.icon.Visible = price ~= nil
end

-- The picture panel of a shop card, with a bold tag such as "x2" in its corner.
type Card = { picture: any, tag: TextLabel, stroke: UIStroke }
local function pictureCard(card: GuiObject, key: string, height: number, top: Color3, bottom: Color3): Card
	card.BackgroundColor3 = INK
	local stroke = make("UIStroke", card, { Color = OFF, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
	local window = make("Frame", card, {
		Name = "Window",
		Position = UDim2.fromOffset(5, 32),
		Size = UDim2.new(1, -10, 0, height),
		BackgroundColor3 = WHITE,
		BorderSizePixel = 0,
	})
	round(window, 8)
	make("UIGradient", window, { Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, top), ColorSequenceKeypoint.new(1, bottom) }), Rotation = 90 })
	local picture = Pictures.add(window, key)
	local tag = text(window, "Tag", UDim2.new(0, 4, 1, -27), UDim2.new(1, -10, 0, 25), 21, WHITE, true)
	tag.TextXAlignment = Enum.TextXAlignment.Right
	tag.ZIndex = 2
	make("UIStroke", tag, { Color = INK, Thickness = 2.5 })
	return { picture = picture, tag = tag, stroke = stroke }
end

local SCENE_GOLD = { Color3.fromRGB(255, 190, 70), Color3.fromRGB(150, 64, 24) }
local SCENE_SHARD = { Color3.fromRGB(150, 96, 226), Color3.fromRGB(44, 20, 84) }
local SCENE_NINJA = { Color3.fromRGB(98, 170, 236), Color3.fromRGB(30, 46, 104) }
local SCENE_WAR = { Color3.fromRGB(240, 110, 76), Color3.fromRGB(92, 20, 32) }
local SCENE_FOR: { [string]: { Color3 } } = {
	riches = SCENE_GOLD, coins_small = SCENE_GOLD, coins_large = SCENE_GOLD, money = SCENE_GOLD,
	tokens_small = SCENE_SHARD, tokens_large = SCENE_SHARD, merger = SCENE_SHARD, master = SCENE_SHARD,
	swift = SCENE_NINJA, spawn = SCENE_NINJA, ronin = SCENE_NINJA,
	war = SCENE_WAR, oni = SCENE_WAR,
}

-- onAction(name, ...) is called whenever the player presses something.
function Hud.build(lane: number, touch: boolean, onAction: (...any) -> (), onMusic: (boolean) -> (), onEffects: (boolean) -> (), onLowDetail: (boolean) -> ()): any
	local gui = make("ScreenGui", nil, {
		Name = "NinjaHud",
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling, -- so what is inside a raised panel stays on top of it
	})
	local scales: { UIScale } = {}
	local panels: { Frame } = {}
	local function panel(name: string, anchor: Vector2, position: UDim2, width: number, height: number): Frame
		local frame = make("Frame", gui, {
			Name = name,
			AnchorPoint = anchor,
			Position = position,
			Size = UDim2.fromOffset(width, height),
			BackgroundColor3 = PANEL,
			BackgroundTransparency = 0.08,
			BorderSizePixel = 0,
		})
		round(frame, 14)
		make("UIStroke", frame, { Color = INK, Thickness = 3 })
		table.insert(scales, make("UIScale", frame, {}))
		table.insert(panels, frame)
		return frame
	end

	-- Controller button pictures, shown only while a controller is in use.
	local padOn = false
	local glyphs: { { picture: ImageLabel, key: string } } = {}
	local function glyph(parent: Instance, key: string, position: UDim2, size: number): ImageLabel
		local picture = make("ImageLabel", parent, {
			Name = "Glyph" .. key,
			Position = position,
			Size = UDim2.fromOffset(size, size),
			BackgroundTransparency = 1,
			Visible = false,
			ZIndex = 4,
		})
		table.insert(glyphs, { picture = picture, key = key })
		return picture
	end
	local CORNER = UDim2.fromOffset(-10, -10)

	-- Money and the current goal
	local top = panel("Money", Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 8), 400, 118)
	local coins = amountText(top, "Gold", "gold", UDim2.fromOffset(6, 6), UDim2.new(0.56, 0, 0, 38), 28, GOLD)
	local income = text(top, "Income", UDim2.new(0.56, 6, 0, 6), UDim2.new(0.44, -12, 0, 38), 18, WHITE)
	local goal = text(top, "Goal", UDim2.fromOffset(10, 46), UDim2.new(1, -20, 0, 40), 16, SOFT)

	local event = text(top, "Event", UDim2.fromOffset(10, 88), UDim2.new(1, -20, 0, 24), 16, GOLD, true)

	-- Back to your own city from anywhere. Sits just left of the money; hud.resize places it.
	local homeHolder = panel("Home", Vector2.new(1, 0), UDim2.new(0.5, -208, 0, 8), 116, 62)
	local home = button(homeHolder, "GoHome", UDim2.fromOffset(7, 7), UDim2.new(1, -14, 1, -14), Color3.fromRGB(64, 132, 220), "HOME", 21)
	glyph(homeHolder, "DPadDown", CORNER, 32)
	home.Activated:Connect(function()
		onAction("home")
	end)

	-- The windows that open in the middle of the screen, one at a time
	local windows: { Frame } = {}
	local function openOnly(window: Frame, open: boolean)
		for _, other in windows do
			other.Visible = open and other == window
		end
	end

	-- The leaderboards, opened from a button just right of the money
	local ranksHolder = panel("Ranks", Vector2.new(0, 0), UDim2.new(0.5, 208, 0, 8), 116, 62)
	local openRanks = button(ranksHolder, "OpenRanks", UDim2.fromOffset(7, 7), UDim2.new(1, -14, 1, -14), Color3.fromRGB(214, 150, 40), "RANKS", 21)
	glyph(ranksHolder, "DPadUp", CORNER, 32)
	local board = panel("Leaderboard", Vector2.new(0.5, 0.5), UDim2.new(0.5, 0, 0.5, 20), 500, 476)
	table.insert(windows, board)
	board.Visible = false
	board.ZIndex = 6
	text(board, "Title", UDim2.fromOffset(0, 10), UDim2.new(1, 0, 0, 28), 23, GOLD, true).Text = "Most Powerful Ninjas"
	local boardTabs: { [string]: TextButton } = {
		server = button(board, "ThisServer", UDim2.fromOffset(14, 50), UDim2.fromOffset(232, 36), OFF, "This Server", 17),
		global = button(board, "AllPlayers", UDim2.fromOffset(254, 50), UDim2.fromOffset(232, 36), OFF, "All Players", 17),
	}
	local boardHint = text(board, "Hint", UDim2.fromOffset(10, 90), UDim2.new(1, -20, 0, 20), 13, SOFT)
	local boardRows = make("ScrollingFrame", board, {
		Name = "Rows",
		Position = UDim2.fromOffset(14, 114),
		Size = UDim2.new(1, -28, 0, 312),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 8,
		ScrollBarImageColor3 = SOFT,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		CanvasSize = UDim2.new(),
	})
	local boardEmpty = text(board, "Empty", UDim2.fromOffset(40, 200), UDim2.new(1, -80, 0, 80), 17, SOFT)
	local boardMine = text(board, "Mine", UDim2.fromOffset(10, 434), UDim2.new(1, -20, 0, 30), 18, GOLD, true)
	local closeBoard = button(board, "Close", UDim2.new(1, -46, 0, 8), UDim2.fromOffset(36, 36), RED, "X", 18)
	closeBoard.Activated:Connect(function()
		board.Visible = false
	end)
	local boardTab = "server"
	local ranksState: any = nil
	local drawBoard: () -> ()
	for key, tab in boardTabs do
		tab.Activated:Connect(function()
			boardTab = key
			boardRows.CanvasPosition = Vector2.zero
			drawBoard()
		end)
	end

	type Row = { frame: Frame, place: TextLabel, name: TextLabel, reborn: Frame, worldPlace: Frame, power: TextLabel, city: Frame }
	local rows: { Row } = {}
	local function rowFor(i: number): Row
		if not rows[i] then
			local frame = make("Frame", boardRows, {
				Name = "Row" .. i,
				Position = UDim2.fromOffset(0, (i - 1) * 39),
				Size = UDim2.new(1, -12, 0, 35),
				BorderSizePixel = 0,
			})
			round(frame, 8)
			local city = make("Frame", frame, { Name = "City", Position = UDim2.fromOffset(56, 7), Size = UDim2.fromOffset(8, 21), BorderSizePixel = 0 })
			local name = text(frame, "Name", UDim2.fromOffset(74, 0), UDim2.new(1, -184, 1, 0), 16, WHITE)
			name.TextXAlignment = Enum.TextXAlignment.Left
			name.TextWrapped = false
			name.TextTruncate = Enum.TextTruncate.AtEnd
			rows[i] = {
				frame = frame,
				reborn = Badge.holder(frame, "Reborn", UDim2.new(1, -161, 0.5, 0), UDim2.fromOffset(108, 22)),
				worldPlace = Badge.holder(frame, "WorldPlace", UDim2.new(1, -161, 0, 9), UDim2.fromOffset(84, 15), 2),
				city = city,
				name = name,
				place = text(frame, "Place", UDim2.fromOffset(4, 0), UDim2.new(0, 48, 1, 0), 19, WHITE, true),
				power = text(frame, "Power", UDim2.new(1, -108, 0, 0), UDim2.new(0, 100, 1, 0), 18, GOLD, true),
			}
		end
		return rows[i]
	end

	local MEDALS = { GOLD, Color3.fromRGB(214, 220, 232), Color3.fromRGB(222, 150, 96) }
	function drawBoard()
		local state = ranksState
		if not state then
			return
		end
		local isServer = boardTab == "server"
		for key, tab in boardTabs do
			tab.BackgroundColor3 = if key == boardTab then GREEN else OFF
		end
		local list = if isServer then state.server else state.global or {}
		local mine: number? = nil
		for i, entry in list do
			local r = rowFor(i)
			local isMe = entry.id == state.me
			if isMe then
				mine = i
			end
			r.frame.Visible = true
			r.frame.BackgroundColor3 = if isMe then STALL else INK
			r.place.Text = "#" .. i
			r.place.TextColor3 = MEDALS[i] or WHITE
			r.name.Text = entry.name
			local reborn = entry.rebirths or 0
			Badge.show(r.reborn, reborn)
			Badge.showPlace(r.worldPlace, entry.worldPlace)
			-- Both fit when the badge makes room
			r.reborn.Position = UDim2.new(1, -161, if entry.worldPlace then 0 else 0.5, if entry.worldPlace then 25 else 0)
			r.reborn.Size = UDim2.fromOffset(if entry.worldPlace then 88 else 108, if entry.worldPlace then 16 else 22)
			r.name.Size = UDim2.new(1, if reborn > 0 then -298 else -184, 1, 0)
			r.power.Text = Config.short(entry.power)
			r.city.Visible = entry.lane ~= nil
			r.city.BackgroundColor3 = Config.CityColors[entry.lane] or Config.NEUTRAL_COLOR
		end
		for i = #list + 1, #rows do
			rows[i].frame.Visible = false
		end
		boardRows.CanvasSize = UDim2.fromOffset(0, #list * 39)
		boardHint.Text = if isServer
			then "Each player's strongest ninja right now. First place wears the crown."
			else "The strongest ninja each player has ever had, on any server"
		boardEmpty.Visible = #list == 0
		boardEmpty.Text = if state.off then "The rankings can't be reached right now." else "Loading the rankings..."
		if state.global and #state.global == 0 then
			boardEmpty.Text = "Nobody is ranked yet. Be the first!"
		end
		if isServer then
			boardMine.Text = if mine then "You are #" .. mine .. " of " .. #list else ""
		elseif mine then
			boardMine.Text = "You are #" .. mine .. " of all players"
		else
			boardMine.Text = "Your best: " .. Config.short(state.record) .. (if #list >= Config.RANK_SIZE then ". Not in the top " .. Config.RANK_SIZE .. " yet" else "")
		end
	end

	-- state: me (user id), record, server and global (strongest first; global is nil until it arrives), off
	local setRanks = function(state: any)
		ranksState = state
		if board.Visible then
			drawBoard()
		end
	end

	-- Upgrades
	local shop = panel("Upgrades", Vector2.new(0, 0.5), UDim2.new(0, 10, 0.5, 0), 236, 304)
	text(shop, "Title", UDim2.fromOffset(0, 8), UDim2.new(1, 0, 0, 24), 19, WHITE, true).Text = "Upgrades"
	glyph(shop, "ButtonL1", UDim2.fromOffset(8, 4), 30)
	local buys: { [string]: TextButton } = {}
	local costs: { [string]: Amount } = {}
	local details: { [string]: TextLabel } = {}
	for i, key in { "speed", "level" } do
		local y = 40 + (i - 1) * 76
		local b = button(shop, key, UDim2.fromOffset(10, y), UDim2.new(1, -20, 0, 68), GREEN, "", 18)
		local title = text(b, "Name", UDim2.fromOffset(0, 5), UDim2.new(1, 0, 0, 20), 17, WHITE, true)
		title.Text = Config.Upgrades[key].name
		details[key] = text(b, "Detail", UDim2.fromOffset(0, 25), UDim2.new(1, 0, 0, 18), 14, WHITE)
		buys[key] = b
		costs[key] = amountText(b, "Cost", "gold", UDim2.fromOffset(0, 43), UDim2.new(1, 0, 0, 20), 17, GOLD)
		b.Activated:Connect(function()
			onAction("buy", key)
		end)
	end

	-- Black Market: when the dealer is in town, and the shop that opens when you talk to them at your stall
	local stall = panel("Stall", Vector2.new(0, 0), UDim2.new(0, 10, 0, 10), 236, 116)
	local tokens = amountText(stall, "Shards", "shard", UDim2.fromOffset(0, 6), UDim2.new(1, 0, 0, 22), 17, VIOLET)
	local dealer = text(stall, "Dealer", UDim2.fromOffset(10, 32), UDim2.new(1, -20, 0, 42), 15, WHITE, true)
	dealer.BackgroundTransparency = 0
	dealer.BackgroundColor3 = OFF
	round(dealer, 10)
	local active = text(stall, "Boosts", UDim2.fromOffset(6, 76), UDim2.new(1, -12, 0, 36), 13, WHITE)

	local market = panel("Market", Vector2.new(0.5, 0.5), UDim2.new(0.5, 0, 0.5, 20), 500, 490)
	table.insert(windows, market)
	market.Visible = false
	market.ZIndex = 5
	text(market, "Title", UDim2.fromOffset(0, 10), UDim2.new(1, 0, 0, 26), 22, VIOLET, true).Text = "Black Market"
	local marketHint = text(market, "Hint", UDim2.fromOffset(0, 36), UDim2.new(1, 0, 0, 20), 14, SOFT)
	local close = button(market, "Close", UDim2.new(1, -46, 0, 10), UDim2.fromOffset(36, 36), RED, "X", 18)
	close.Activated:Connect(function()
		market.Visible = false
	end)
	local goods: { [string]: TextButton } = {}
	local goodsCosts: { [string]: Amount } = {}
	local goodsCards: { [string]: Card } = {}
	for key, item in Config.Market do
		local column = (item.order - 1) % 3
		local row = (item.order - 1) // 3
		local b = button(market, key, UDim2.fromOffset(14 + column * 160, 64 + row * 208), UDim2.fromOffset(152, 200), OFF, "", 16)
		text(b, "Name", UDim2.fromOffset(4, 8), UDim2.new(1, -8, 0, 22), 16, WHITE, true).Text = item.name
		text(b, "Detail", UDim2.fromOffset(6, 138), UDim2.new(1, -12, 0, 32), 13, WHITE)
		goodsCards[key] = pictureCard(b, key, 104, SCENE_FOR[key][1], SCENE_FOR[key][2])
		goodsCosts[key] = amountText(b, "Cost", "shard", UDim2.fromOffset(0, 172), UDim2.new(1, 0, 0, 22), 18, GOLD)
		b.Activated:Connect(function()
			onAction("market", key)
		end)
		goods[key] = b
	end

	-- Daily Rewards, opened from a button under Home or at the board in your city: one tab for today's play time, one for
	-- the 7-Day Bonus. Everything is handed over by itself.
	local dailyHolder = panel("DailyButton", Vector2.new(1, 0), UDim2.new(0.5, -208, 0, 76), 116, 62)
	local openDaily = button(dailyHolder, "OpenDaily", UDim2.fromOffset(6, 6), UDim2.new(1, -12, 1, -12), Color3.fromRGB(214, 92, 52), "", 20)
	text(openDaily, "Title", UDim2.fromOffset(0, 4), UDim2.new(1, 0, 0, 24), 20, WHITE, true).Text = "DAILY"
	glyph(dailyHolder, "DPadLeft", CORNER, 32)
	local dailyNext = text(openDaily, "Next", UDim2.fromOffset(0, 28), UDim2.new(1, 0, 0, 16), 13, WHITE)
	local daily = panel("Daily", Vector2.new(0.5, 0.5), UDim2.new(0.5, 0, 0.5, 26), 500, 532)
	table.insert(windows, daily)
	daily.Visible = false
	daily.ZIndex = 6
	text(daily, "Title", UDim2.fromOffset(0, 8), UDim2.new(1, 0, 0, 28), 23, GOLD, true).Text = "Daily Rewards"
	local dailyHint = text(daily, "Hint", UDim2.fromOffset(10, 76), UDim2.new(1, -20, 0, 18), 13, SOFT)
	local closeDaily = button(daily, "Close", UDim2.new(1, -46, 0, 6), UDim2.fromOffset(34, 34), RED, "X", 18)
	closeDaily.Activated:Connect(function()
		daily.Visible = false
	end)
	local dailyTabs: { [string]: TextButton } = {
		play = button(daily, "PlayTab", UDim2.fromOffset(14, 42), UDim2.fromOffset(232, 32), OFF, "Play Time", 17),
		streak = button(daily, "StreakTab", UDim2.fromOffset(254, 42), UDim2.fromOffset(232, 32), OFF, "7-Day Bonus", 17),
	}
	local dailyTab = "play"
	local function page(name: string): Frame
		return make("Frame", daily, { Name = name, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0 })
	end
	local pages: { [string]: Frame } = { play = page("PlayPage"), streak = page("StreakPage") }

	type Reward = { card: Card, detail: TextLabel }
	local function rewardCard(parent: Instance, name: string, x: number, y: number, width: number, title: string, scene: string): Reward
		local frame = make("Frame", parent, {
			Name = name,
			Position = UDim2.fromOffset(x, y),
			Size = UDim2.fromOffset(width, 129),
			BorderSizePixel = 0,
		})
		round(frame, 10)
		text(frame, "Time", UDim2.fromOffset(4, 5), UDim2.new(1, -8, 0, 24), 16, WHITE, true).Text = title
		return {
			card = pictureCard(frame, scene, 73, SCENE_FOR[scene][1], SCENE_FOR[scene][2]),
			detail = text(frame, "Detail", UDim2.fromOffset(2, 107), UDim2.new(1, -4, 0, 20), 13, WHITE),
		}
	end
	-- Packs smaller than these amounts are drawn as a pouch or a few crystals instead of a chest.
	local function sceneFor(item: any, seconds: number, shards: number): string
		if item.seconds then
			return if item.seconds < seconds then "coins_small" else "coins_large"
		elseif item.tokens then
			return if item.tokens < shards then "tokens_small" else "tokens_large"
		end
		return item.kind
	end

	local playPage = pages.play
	local dailyBar = make("Frame", playPage, { Name = "Bar", Position = UDim2.fromOffset(14, 98), Size = UDim2.new(1, -28, 0, 20), BackgroundColor3 = INK, BorderSizePixel = 0 })
	round(dailyBar, 8)
	local dailyFill = make("Frame", dailyBar, { Name = "Fill", Size = UDim2.fromScale(0, 1), BackgroundColor3 = GREEN, BorderSizePixel = 0 })
	round(dailyFill, 8)
	local dailyPlayed = text(dailyBar, "Played", UDim2.new(), UDim2.fromScale(1, 1), 13, WHITE)
	dailyPlayed.ZIndex = 2
	local rewards: { Reward } = {}
	for i, item in Config.Daily do
		rewards[i] = rewardCard(playPage, "Reward" .. i, 14 + (i - 1) % 4 * 119, 125 + (i - 1) // 4 * 134, 113, Config.playTime(i * Config.DAILY_EVERY), sceneFor(item, 600, 15))
	end

	local streakPage = pages.streak
	local LAST = #Config.Streak
	local streakCards: { Reward } = {}
	for i = 1, LAST - 1 do
		streakCards[i] = rewardCard(streakPage, "Day" .. i, 14 + (i - 1) % 3 * 160, 102 + (i - 1) // 3 * 135, 152, "Day " .. i, sceneFor(Config.Streak[i], 1000, 50))
	end
	-- Day 7 is a wide card with a picture of each thing in it.
	local grand = make("Frame", streakPage, { Name = "Day" .. LAST, Position = UDim2.fromOffset(14, 372), Size = UDim2.fromOffset(472, 148), BackgroundColor3 = INK, BorderSizePixel = 0 })
	round(grand, 10)
	local grandStroke = make("UIStroke", grand, { Color = GOLD, Thickness = 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
	local grandPrize = Config.Streak[LAST]
	local grandItems: { { item: any, card: Card } } = {}
	for i, item in { { seconds = grandPrize.seconds }, { kind = grandPrize.kind, above = grandPrize.above }, { tokens = grandPrize.tokens } } :: { any } do
		local frame = make("Frame", grand, { Name = "Part" .. i, Position = UDim2.fromOffset(2 + (i - 1) * 156, 0), Size = UDim2.fromOffset(156, 126), BorderSizePixel = 0 })
		round(frame, 10)
		local scene = sceneFor(item, 0, 0)
		local card = pictureCard(frame, scene, 90, SCENE_FOR[scene][1], SCENE_FOR[scene][2])
		card.stroke.Enabled = false
		grandItems[i] = { item = item, card = card }
	end
	local grandTitle = text(grand, "Time", UDim2.fromOffset(4, 4), UDim2.new(1, -8, 0, 26), 20, GOLD, true)
	grandTitle.Text = "Day " .. LAST .. " Grand Prize"
	grandTitle.ZIndex = 2
	local grandDetail = text(grand, "Detail", UDim2.fromOffset(4, 125), UDim2.new(1, -8, 0, 20), 14, WHITE)
	grandDetail.ZIndex = 2

	local dailyState: any = nil
	-- Brings one picture up to date. What a player already has is dimmed and stays as it was.
	local function showReward(card: Card, item: any, collected: boolean, dim: boolean)
		local level = if item.kind then Config.dailyLevel(item, dailyState.best, dailyState.startLevel) else 1
		if not collected or not card.picture.model then
			Pictures.draw(card.picture, level, lane)
		end
		card.picture.frame.ImageTransparency = if dim then 0.55 else 0
		card.tag.Text = if collected
			then ""
			elseif item.seconds then "+" .. Config.short(Config.packCoins(dailyState.best, item.seconds))
			elseif item.tokens then "+" .. item.tokens
			else "Lv " .. level
	end
	local function nameFor(item: any): string
		return if item.seconds then "Gold" elseif item.tokens then "Shadow Shards" else Config.Market[item.kind].name
	end

	local function drawPlay(state: any)
		local done = state.today // Config.DAILY_EVERY
		dailyHint.Text = "They arrive as you play and keep getting better. Resets in " .. Config.clock(state.untilReset)
		dailyFill.Size = UDim2.fromScale(state.today / (Config.DAILY_EVERY * #Config.Daily), 1)
		dailyPlayed.Text = "Played today: " .. Config.clock(state.today) .. " of " .. Config.playTime(Config.DAILY_EVERY * #Config.Daily)
		for i, reward in rewards do
			local collected, isNext = i <= done, i == done + 1
			showReward(reward.card, Config.Daily[i], collected, collected)
			local color = if collected then GREEN elseif isNext then GOLD else nil
			reward.card.stroke.Color = color or OFF
			reward.detail.TextColor3 = color or WHITE
			reward.detail.Text = if collected
				then "Collected"
				elseif isNext then "In " .. Config.clock(i * Config.DAILY_EVERY - state.today)
				else nameFor(Config.Daily[i])
		end
	end

	local function drawStreak(state: any)
		local streak = state.streak
		dailyHint.Text = if streak >= LAST
			then "You did it! A new week starts in " .. Config.clock(state.untilReset)
			else "Come back every day. Missing one day is fine, but two in a row starts over."
		for i, reward in streakCards do
			local collected, isNext = i <= streak, i == streak + 1
			showReward(reward.card, Config.Streak[i], collected, i < streak)
			local color = if i == streak then GREEN elseif isNext then GOLD else nil
			reward.card.stroke.Color = color or OFF
			reward.detail.TextColor3 = if collected then GREEN else color or WHITE
			reward.detail.Text = if i == streak
				then "You got this today!"
				elseif collected then "Collected"
				elseif isNext then "In " .. Config.clock(state.untilReset)
				else nameFor(Config.Streak[i])
		end
		local won = streak >= LAST
		for _, thing in grandItems do
			showReward(thing.card, thing.item, won, false)
		end
		grandStroke.Color = if won then GREEN else GOLD
		grandDetail.TextColor3 = if won then GREEN else WHITE
		grandDetail.Text = if won
			then "You got all of this today!"
			elseif streak == LAST - 1 then "All three, in " .. Config.clock(state.untilReset) .. "!"
			else "All three at once: gold, a " .. Config.Market[grandPrize.kind].name .. " and Shadow Shards"
	end

	local function drawDaily()
		if not dailyState then
			return
		end
		for key, tab in dailyTabs do
			tab.BackgroundColor3 = if key == dailyTab then GREEN else OFF
			pages[key].Visible = key == dailyTab
		end
		if dailyTab == "play" then
			drawPlay(dailyState)
		else
			drawStreak(dailyState)
		end
	end
	for key, tab in dailyTabs do
		tab.Activated:Connect(function()
			dailyTab = key
			drawDaily()
		end)
	end
	local function showDaily(open: boolean)
		openOnly(daily, open)
		if open then
			drawDaily()
			Pictures.watch(daily)
		end
	end
	local welcomed = false
	-- state: today (seconds played), streak (day of the 7-Day Bonus), welcome (back for a new day), best, startLevel,
	-- untilReset (seconds)
	local setDaily = function(state: any)
		dailyState = state
		local done = state.today // Config.DAILY_EVERY
		dailyNext.Text = if done >= #Config.Daily then "All done" else "next " .. Config.clock((done + 1) * Config.DAILY_EVERY - state.today)
		if state.welcome and state.streak > 0 and not welcomed then -- show a returning player what they just got
			welcomed = true
			dailyTab = "streak"
			showDaily(true)
		elseif daily.Visible then
			drawDaily()
		end
	end
	local function toggleDaily()
		showDaily(not daily.Visible)
	end
	openDaily.Activated:Connect(toggleDaily)

	-- The Robux store, opened from a button under Ranks. It stays hidden while nothing is on sale.
	local storeHolder = panel("StoreButton", Vector2.new(0, 0), UDim2.new(0.5, 208, 0, 76), 116, 50)
	local openStore = button(storeHolder, "OpenStore", UDim2.fromOffset(6, 6), UDim2.new(1, -12, 1, -12), Color3.fromRGB(40, 170, 110), "STORE", 20)
	glyph(storeHolder, "DPadRight", CORNER, 32)
	storeHolder.Visible = false
	local store = panel("Store", Vector2.new(0.5, 0.5), UDim2.new(0.5, 0, 0.5, 20), 500, 504)
	table.insert(windows, store)
	store.Visible = false
	store.ZIndex = 6
	text(store, "Title", UDim2.fromOffset(0, 10), UDim2.new(1, 0, 0, 28), 23, GOLD, true).Text = "Robux Store"
	local closeStore = button(store, "Close", UDim2.new(1, -46, 0, 8), UDim2.fromOffset(36, 36), RED, "X", 18)
	closeStore.Activated:Connect(function()
		store.Visible = false
	end)
	text(store, "KeepTitle", UDim2.fromOffset(0, 46), UDim2.new(1, 0, 0, 20), 15, SOFT).Text = "Yours for good"
	text(store, "PackTitle", UDim2.fromOffset(0, 272), UDim2.new(1, 0, 0, 20), 15, SOFT).Text = "Buy as often as you like. Gold packs grow with your level"
	local wares: { [string]: TextButton } = {}
	local wareCards: { [string]: Card } = {}
	for key, item in Config.Store do
		local isPass = item.type == "pass"
		local b = button(
			store,
			key,
			if isPass then UDim2.fromOffset(14 + (item.order - 1) * 160, 72) else UDim2.fromOffset(14 + (item.order - 4) * 119, 298),
			UDim2.fromOffset(if isPass then 152 else 113, if isPass then 192 else 192),
			OFF,
			"",
			16
		)
		text(b, "Name", UDim2.fromOffset(4, 8), UDim2.new(1, -8, 0, 24), if isPass then 17 else 16, WHITE, true).Text = item.name
		wareCards[key] = pictureCard(b, key, 92, SCENE_FOR[key][1], SCENE_FOR[key][2])
		text(b, "Detail", UDim2.fromOffset(6, 126), UDim2.new(1, -12, 0, 34), 13, WHITE)
		text(b, "Cost", UDim2.new(0, 2, 1, -31), UDim2.new(1, -4, 0, 26), 17, GOLD, true)
		b.Activated:Connect(function()
			onAction("store", key)
		end)
		wares[key] = b
	end
	local function toggleStore()
		openOnly(store, not store.Visible)
		for key, card in wareCards do
			Pictures.draw(card.picture, 1, lane)
		end
		Pictures.watch(store)
	end
	openStore.Activated:Connect(toggleStore)
	-- state: testing, prices (from Roblox, by item), owned (by item), best (their level), mergerOff
	local setStore = function(state: any)
		local anything = false
		for key, b in wares do
			local item = Config.Store[key]
			local owned = state.owned[key]
			local detail = b:FindFirstChild("Detail") :: TextLabel
			local cost = b:FindFirstChild("Cost") :: TextLabel
			b.Visible = item.storeId > 0 or state.testing
			anything = anything or b.Visible
			if key == "riches" then
				detail.Text = "All gold income doubled, always"
			elseif key == "swift" then
				detail.Text = "Ninjas appear faster, always"
			elseif key == "merger" then
				detail.Text = "Merges for you every " .. Config.PASS_MERGE_EVERY .. " seconds"
			elseif item.seconds then
				detail.Text = "Gold for a level " .. state.best .. " player"
			else
				detail.Text = "Shards for the Black Market"
			end
			if owned then
				cost.Text = if key ~= "merger" then "Owned" elseif state.mergerOff then "Off. Press: on" else "On. Press: off"
			elseif item.storeId <= 0 then
				cost.Text = item.price .. " Robux" -- only seen in Studio
			else
				cost.Text = if state.prices[key] then state.prices[key] .. " Robux" else "..."
			end
			local card = wareCards[key]
			card.stroke.Color = if owned then VIOLET elseif item.storeId > 0 then GREEN else OFF
			card.tag.Text = if key == "riches"
				then "x" .. Config.PASS_MONEY
				elseif key == "swift" then "x" .. Config.PASS_SPAWN
				elseif key == "merger" then "AUTO"
				elseif item.seconds then "+" .. Config.short(Config.packCoins(state.best, item.seconds))
				else "+" .. item.tokens
		end
		storeHolder.Visible = anything
	end

	-- Defenses for the bases you own
	local openForts = button(shop, "OpenDefenses", UDim2.fromOffset(10, 196), UDim2.new(1, -20, 0, 46), Color3.fromRGB(64, 132, 220), "Base Defenses", 18)
	local forts = panel("Defenses", Vector2.new(0.5, 0.5), UDim2.new(0.5, 0, 0.5, 20), 500, 476)
	table.insert(windows, forts)
	forts.Visible = false
	forts.ZIndex = 6
	text(forts, "Title", UDim2.fromOffset(0, 10), UDim2.new(1, 0, 0, 28), 23, GOLD, true).Text = "Base Defenses"
	local closeForts = button(forts, "Close", UDim2.new(1, -46, 0, 8), UDim2.fromOffset(36, 36), RED, "X", 18)
	closeForts.Activated:Connect(function()
		forts.Visible = false
	end)
	local fortBack = button(forts, "Back", UDim2.fromOffset(14, 50), UDim2.fromOffset(50, 40), STALL, "<", 22)
	local fortNext = button(forts, "Next", UDim2.new(1, -64, 0, 50), UDim2.fromOffset(50, 40), STALL, ">", 22)
	local fortName = text(forts, "Base", UDim2.fromOffset(70, 48), UDim2.new(1, -140, 0, 24), 19, WHITE, true)
	local fortInfo = text(forts, "Info", UDim2.fromOffset(70, 72), UDim2.new(1, -140, 0, 20), 13, SOFT)
	local fortEmpty = text(forts, "Empty", UDim2.fromOffset(40, 200), UDim2.new(1, -80, 0, 80), 18, SOFT)
	fortEmpty.Text = "You don't own a base yet. Send ninjas to one on the War Map, then come back to fortify it."
	local fortNote = text(forts, "Note", UDim2.fromOffset(10, 444), UDim2.new(1, -20, 0, 22), 13, SOFT)
	fortNote.Text = "Defenses are destroyed if you lose the base."
	local fortId: string? = nil
	local fortState: any = nil
	type Fort = { frame: Frame, detail: TextLabel, steps: TextLabel, buy: TextButton, cost: Amount }
	local fortRows: { [string]: Fort } = {}
	for key, item in Config.Defenses do
		local frame = make("Frame", forts, {
			Name = key,
			Position = UDim2.fromOffset(14, 102 + (item.order - 1) * 68),
			Size = UDim2.new(1, -28, 0, 62),
			BackgroundColor3 = INK,
			BorderSizePixel = 0,
		})
		round(frame, 8)
		local name = text(frame, "Title", UDim2.fromOffset(12, 6), UDim2.fromOffset(170, 22), 17, WHITE, true)
		name.Text = item.name
		name.TextXAlignment = Enum.TextXAlignment.Left
		local steps = text(frame, "Steps", UDim2.fromOffset(186, 6), UDim2.fromOffset(130, 22), 16, GOLD, true)
		steps.TextXAlignment = Enum.TextXAlignment.Right
		local detail = text(frame, "Detail", UDim2.fromOffset(12, 28), UDim2.fromOffset(306, 30), 13, SOFT)
		detail.TextXAlignment = Enum.TextXAlignment.Left
		local buy = button(frame, "Buy", UDim2.new(1, -140, 0, 9), UDim2.fromOffset(130, 44), OFF, "", 16)
		buy.Activated:Connect(function()
			if fortId then
				onAction("defend", fortId, key)
			end
		end)
		fortRows[key] = { frame = frame, detail = detail, steps = steps, buy = buy, cost = amountText(buy, "Cost", "gold", UDim2.new(), UDim2.fromScale(1, 1), 16, WHITE) }
	end

	local function fortIndex(): number
		for i, base in fortState.bases do
			if base.id == fortId then
				return i
			end
		end
		return 1
	end
	local function drawForts()
		if not fortState then
			return
		end
		local count = #fortState.bases
		local index = fortIndex()
		local base = fortState.bases[index]
		fortId = if base then base.id else nil
		fortEmpty.Visible = base == nil
		fortBack.Visible = count > 1
		fortNext.Visible = count > 1
		fortNote.Visible = base ~= nil
		fortName.Text = if base then Config.baseName(base.id) else ""
		fortInfo.Text = if base then "Level " .. base.level .. " base, " .. index .. " of " .. count .. " you own" else ""
		for key, r in fortRows do
			r.frame.Visible = base ~= nil
			if base then
				local built = base.built[key]
				local cost = Config.defenseCost(base.id, key, built, base.level, fortState.best)
				setAmount(r.cost, cost, if key == "strength" then "Up to date" else "MAX")
				r.buy.BackgroundColor3 = if cost and fortState.coins >= cost then GREEN else OFF
				if key == "strength" then
					local goal = math.max(base.level, Config.strengthLevel(base.id, fortState.best))
					r.steps.Text = "Lv " .. base.level .. (if goal > base.level then " > " .. goal else "")
				else
					r.steps.Text = built .. " / " .. Config.Defenses[key].max
				end
			end
		end
	end
	local FORT_TEXT: { [string]: string } = {
		strength = "Brings towers, spikes and cannon up to the strength of your ninjas",
		walls = "Each: towers +" .. Config.WALL_HP * 100 .. "% health, capturing takes " .. Config.WALL_CAPTURE .. "s longer",
		towers = "Each: one more archer tower that must be destroyed",
		spikes = "Each: hurts every enemy inside the base all the time",
		cannon = "Hits groups every " .. Config.CANNON_EVERY .. "s, harder each time. Silent once all towers fall",
	}
	for key, r in fortRows do
		r.detail.Text = FORT_TEXT[key]
	end
	local function turnFort(by: number)
		if fortState and #fortState.bases > 0 then
			fortId = fortState.bases[(fortIndex() - 1 + by) % #fortState.bases + 1].id
			drawForts()
		end
	end
	fortBack.Activated:Connect(function()
		turnFort(-1)
	end)
	fortNext.Activated:Connect(function()
		turnFort(1)
	end)
	openForts.Activated:Connect(function()
		openOnly(forts, not forts.Visible)
		drawForts()
	end)
	-- state: bases you own (id, level, built: steps of each defense), coins, best
	local setDefenses = function(state: any)
		fortState = state
		if forts.Visible then
			drawForts()
		end
	end

	-- Rebirth: what you give up, what you keep and what you gain, with a button that must be pressed twice
	local openRebirth = button(shop, "OpenRebirth", UDim2.fromOffset(10, 248), UDim2.new(1, -20, 0, 46), OFF, "Rebirth", 18)
	local rebirth = panel("Rebirth", Vector2.new(0.5, 0.5), UDim2.new(0.5, 0, 0.5, 20), 500, 430)
	table.insert(windows, rebirth)
	rebirth.Visible = false
	rebirth.ZIndex = 6
	text(rebirth, "Title", UDim2.fromOffset(0, 10), UDim2.new(1, 0, 0, 28), 23, GOLD, true).Text = "Rebirth"
	local closeRebirth = button(rebirth, "Close", UDim2.new(1, -46, 0, 8), UDim2.fromOffset(36, 36), RED, "X", 18)
	closeRebirth.Activated:Connect(function()
		rebirth.Visible = false
	end)
	local rebirthCount = text(rebirth, "Count", UDim2.fromOffset(10, 42), UDim2.new(1, -20, 0, 26), 15, SOFT)
	local badgeNow = Badge.holder(rebirth, "BadgeNow", UDim2.new(0.5, -100, 0, 55), UDim2.fromOffset(130, 26))
	local badgeNext = Badge.holder(rebirth, "BadgeNext", UDim2.new(0.5, 100, 0, 55), UDim2.fromOffset(130, 26))
	local function rebirthRow(name: string, y: number, height: number, title: string, color: Color3): TextLabel
		local row = make("Frame", rebirth, { Name = name, Position = UDim2.fromOffset(14, y), Size = UDim2.new(1, -28, 0, height), BackgroundColor3 = INK, BorderSizePixel = 0 })
		round(row, 10)
		text(row, "Title", UDim2.fromOffset(8, 0), UDim2.new(0, 112, 1, 0), 18, color, true).Text = title
		return text(row, "Detail", UDim2.fromOffset(126, 4), UDim2.new(1, -138, 1, -8), 15, WHITE)
	end
	rebirthRow("Lose", 74, 62, "You reset", Color3.fromRGB(255, 130, 120)).Text = "All your ninjas (bought ones too), gold, Spawn Speed and Starting Level."
	rebirthRow("Keep", 144, 62, "You keep", Color3.fromRGB(120, 200, 255)).Text = "Shadow Shards, boosts, bases, passes, daily rewards and your All Players rank."
	local rebirthGain = rebirthRow("Gain", 214, 92, "You gain", Color3.fromRGB(130, 240, 150))
	local doRebirth = button(rebirth, "DoRebirth", UDim2.fromOffset(60, 322), UDim2.new(1, -120, 0, 56), OFF, "", 22)
	local rebirthNote = text(rebirth, "Note", UDim2.fromOffset(10, 388), UDim2.new(1, -20, 0, 32), 13, SOFT)
	rebirthNote.Text = "No limit, and a finer badge as you go. The world's top 10 get a special plate. Your road is shielded for 3 minutes."
	local rebirths, bestLevel = 0, 1
	local sure = 0 -- until when a second press counts
	local function drawRebirth()
		local needed = Config.rebirthLevel(rebirths)
		local ready = bestLevel >= needed
		openRebirth.BackgroundColor3 = if ready then STALL else OFF
		openRebirth.Text = if ready then "Rebirth ready!" else "Rebirth: Lv " .. needed
		rebirthCount.Text = if rebirths > 0 then "next" else "" -- between the two badges
		Badge.show(badgeNow, rebirths)
		Badge.show(badgeNext, rebirths + 1)
		badgeNext.Position = UDim2.new(0.5, if rebirths > 0 then 100 else 0, 0, 55)
		local gold, faster = Config.rebirthBonus(rebirths)
		local nextGold, nextFaster = Config.rebirthBonus(rebirths + 1)
		rebirthGain.Text = string.format("x%.1f gold, and ninjas appear x%.1f as fast, for good.\nNow: x%.1f gold, x%.1f as fast.", nextGold, nextFaster, gold, faster)
		doRebirth.BackgroundColor3 = if not ready then OFF elseif os.clock() < sure then RED else STALL
		doRebirth.Text = if not ready
			then "Needs a level " .. needed .. " ninja"
			elseif os.clock() < sure then "Press again to reset"
			else "Rebirth"
	end
	openRebirth.Activated:Connect(function()
		sure = 0
		openOnly(rebirth, not rebirth.Visible)
		drawRebirth()
	end)
	doRebirth.Activated:Connect(function()
		local needed = Config.rebirthLevel(rebirths)
		if bestLevel >= needed and os.clock() >= sure then
			sure = os.clock() + 4
			drawRebirth()
			return
		end
		local confirmed = os.clock() < sure
		sure = 0
		onAction("rebirth") -- the server says why if it isn't possible yet
		if confirmed then
			rebirth.Visible = false
		end
	end)
	local setRebirth = function(count: number, best: number)
		rebirths, bestLevel = count, best
		drawRebirth()
	end

	local function toggleRanks()
		openOnly(board, not board.Visible)
		drawBoard()
	end
	openRanks.Activated:Connect(toggleRanks)

	-- Merge
	local mergeHolder = panel("Merge", Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -12), 250, 64)
	local merge = button(mergeHolder, "MergeAll", UDim2.fromOffset(7, 7), UDim2.new(1, -14, 1, -14), Color3.fromRGB(150, 84, 220), "MERGE ALL", 24)
	glyph(mergeHolder, "ButtonY", CORNER, 34)
	merge.Activated:Connect(function()
		onAction("mergeAll")
	end)

	-- Sound switches
	local sound = panel("Sound", Vector2.new(0, 1), UDim2.new(0, 10, 1, -12), 292, 46)
	local function switch(label: string, x: number, on: boolean, changed: (boolean) -> ())
		local b = button(sound, label, UDim2.fromOffset(x, 6), UDim2.fromOffset(if label == "Low Detail" then 96 else 86, 34), if on then GREEN else OFF, label, 15)
		b.Activated:Connect(function()
			on = not on
			b.BackgroundColor3 = if on then GREEN else OFF
			changed(on)
		end)
	end
	switch("Music", 6, true, onMusic)
	switch("Sounds", 98, true, onEffects)
	switch("Low Detail", 190, touch, onLowDetail)
	if touch then -- the thumbstick lives in the bottom corner
		sound.AnchorPoint = Vector2.zero
		sound.Position = UDim2.new(0, 10, 0, 130)
	end

	-- War map, turned so your own city is always at the bottom
	local war = panel("WarMap", Vector2.new(1, 1), UDim2.new(1, -10, 1, -12), 312, 436)
	text(war, "Title", UDim2.fromOffset(0, 8), UDim2.new(1, 0, 0, 22), 19, WHITE, true).Text = "War Map"
	glyph(war, "ButtonR1", UDim2.fromOffset(8, 4), 30)
	text(war, "Hint", UDim2.fromOffset(0, 30), UDim2.new(1, 0, 0, 18), 13, SOFT).Text = "Pick a base to send ninjas there"
	local map = make("Frame", war, {
		Name = "Map",
		Position = UDim2.fromOffset(16, 52),
		Size = UDim2.fromOffset(280, 280),
		BackgroundColor3 = Color3.fromRGB(84, 124, 72),
		BorderSizePixel = 0,
	})
	round(map, -1)
	local function spot(onLane: number, out: number): (number, number)
		local angle = Config.angle(onLane) - Config.angle(lane) + math.pi / 2
		local reach = out / Config.CITY_DISTANCE * 120
		return 140 + math.cos(angle) * reach, 140 + math.sin(angle) * reach
	end
	for i = 1, Config.MAX_PLAYERS do
		local x, y = spot(i, Config.CITY_DISTANCE / 2)
		make("Frame", map, {
			Name = "Road",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(x, y),
			Size = UDim2.fromOffset(120, 5),
			Rotation = math.deg(Config.angle(i) - Config.angle(lane)) + 90,
			BackgroundColor3 = Color3.fromRGB(206, 188, 150),
			BorderSizePixel = 0,
		})
	end
	local dots: { [string]: TextButton } = {}
	local amount = "half"
	local function dot(id: string, x: number, y: number, size: number, fontSize: number)
		local b = button(map, id, UDim2.fromOffset(x, y), UDim2.fromOffset(size, size), Config.NEUTRAL_COLOR, "", fontSize)
		b.AnchorPoint = Vector2.new(0.5, 0.5)
		b.ZIndex = 2
		local corner = b:FindFirstChildOfClass("UICorner") :: UICorner
		corner.CornerRadius = UDim.new(0.5, 0)
		make("UIStroke", b, { Color = INK, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
		dots[id] = b
		return b
	end
	for i = 1, Config.MAX_PLAYERS do
		for kind, out in { outer = Config.OUTER_DISTANCE, inner = Config.INNER_DISTANCE } :: { [string]: number } do
			local x, y = spot(i, out)
			dot(kind .. i, x, y, 27, 13)
		end
		local x, y = spot(i, Config.CITY_DISTANCE)
		local city = dot("city" .. i, x, y, 26, 14)
		city.BackgroundColor3 = Config.CityColors[i]
		local corner = city:FindFirstChildOfClass("UICorner") :: UICorner
		corner.CornerRadius = UDim.new(0, 5)
		if i == lane then
			city.Text = "You"
			city.TextSize = 12
			city.Size = UDim2.fromOffset(34, 26)
		end
		city.Active = false
		city.Selectable = false
		city.AutoButtonColor = false
	end
	dot("main", 140, 140, 46, 18)
	local bonusCoins: { Frame } = {}
	local bonusShards: { Frame } = {}
	local bonusRims: { UIStroke } = {}
	for gap = 1, Config.MAX_PLAYERS do -- hidden until a Bonus City pops up there
		local x, y = spot(gap + 0.5, Config.RING_DISTANCE)
		local bonus = dot("bonus" .. gap, x, y, 30, 15)
		bonus.Visible = false
		bonusCoins[gap] = drawIcon(bonus, "gold", UDim2.fromOffset(4, 4), 22)
		bonusShards[gap] = drawIcon(bonus, "shard", UDim2.fromOffset(4, 4), 22)
		local stroke = bonus:FindFirstChildOfClass("UIStroke") :: UIStroke
		stroke.Color = GOLD
		stroke.Thickness = 3
		bonusRims[gap] = stroke
	end
	for id, b in dots do
		if string.sub(id, 1, 4) ~= "city" then
			b.Activated:Connect(function()
				onAction("send", id, amount)
			end)
		end
	end

	local amountButtons: { [string]: TextButton } = {}
	local function pick(key: string)
		amount = key
		for other, b in amountButtons do
			b.BackgroundColor3 = if other == key then GREEN else OFF
		end
	end
	for i, option in ipairs(AMOUNTS) do
		local key = option[1]
		local b = button(war, key, UDim2.fromOffset(12 + (i - 1) * 73, 342), UDim2.fromOffset(69, 36), OFF, option[2], 15)
		amountButtons[key] = b
		b.Activated:Connect(function()
			pick(key)
		end)
	end
	pick("half")
	local recall = button(war, "Recall", UDim2.fromOffset(12, 386), UDim2.new(1, -24, 0, 40), RED, "Call everyone home", 17)
	recall.Activated:Connect(function()
		onAction("recall")
	end)

	-- On phones the two big panels start closed and open from buttons on the left.
	if touch then
		shop.Visible = false
		war.Visible = false
		war.AnchorPoint = Vector2.new(1, 0.5)
		war.Position = UDim2.new(1, -10, 0.5, 0)
		shop.Position = UDim2.new(0, 172, 0.5, 0)
		local menu = panel("Menu", Vector2.new(0, 0.5), UDim2.new(0, 10, 0.62, 0), 124, 120)
		local openShop = button(menu, "OpenUpgrades", UDim2.fromOffset(8, 8), UDim2.new(1, -16, 0, 48), GREEN, "Upgrades", 18)
		glyph(menu, "ButtonL1", UDim2.fromOffset(104, 0), 30)
		openShop.Activated:Connect(function()
			shop.Visible = not shop.Visible
		end)
		local openMap = button(menu, "OpenMap", UDim2.fromOffset(8, 64), UDim2.new(1, -16, 0, 48), RED, "War Map", 18)
		glyph(menu, "ButtonR1", UDim2.fromOffset(104, 56), 30)
		openMap.Activated:Connect(function()
			war.Visible = not war.Visible
		end)
	end

	local toast = make("TextLabel", gui, {
		Name = "Toast",
		ZIndex = 10, -- above any open window
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 134),
		Size = UDim2.fromOffset(460, 40),
		BackgroundColor3 = INK,
		BackgroundTransparency = 0.15,
		BorderSizePixel = 0,
		Font = Enum.Font.GothamBold,
		TextSize = 18,
		TextWrapped = true,
		TextColor3 = WHITE,
		Visible = false,
		Text = "",
	})
	round(toast, 10)
	table.insert(scales, make("UIScale", toast, {}))

	-- Hints along the bottom for what the controller's buttons do right now
	local hints = panel("PadHints", Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -96), 420, 42)
	hints.ZIndex = 9
	hints.Visible = false
	make("UIListLayout", hints, {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 7),
	})
	local hintLabels: { [string]: TextLabel } = {}
	for i, key in { "ButtonR2", "ButtonA", "ButtonB", "ButtonL1", "ButtonR1", "Thumbstick2" } do
		glyph(hints, key, UDim2.new(), 30).LayoutOrder = i * 2
		local label = text(hints, "Hint" .. key, UDim2.new(), UDim2.fromScale(0, 1), 17, WHITE)
		label.TextWrapped = false
		label.AutomaticSize = Enum.AutomaticSize.X
		label.LayoutOrder = i * 2 + 1
		hintLabels[key] = label
	end
	local hintGlyphs: { [string]: ImageLabel } = {}
	for _, g in glyphs do
		if g.picture.Parent == hints then
			hintGlyphs[g.key] = g.picture
		end
	end

	---------------------------------------------------------------- what a controller can reach

	-- roots: where its buttons are. first: the button to start on. turn: what L1 and R1 do. scroller: moved by the right stick.
	type Menu = { name: string, roots: { Instance }, first: () -> GuiObject, turn: ((number) -> ())?, turnText: string?, scroller: ScrollingFrame? }
	local function firstOf(items: { [string]: GuiObject }, order: { [string]: any }, otherwise: GuiObject): GuiObject
		local best: string? = nil
		for key, b in items do
			if b.Visible and (not best or order[key].order < order[best].order) then
				best = key
			end
		end
		return if best then items[best] else otherwise
	end
	local function turnDaily()
		dailyTab = if dailyTab == "play" then "streak" else "play"
		drawDaily()
	end
	local function turnBoard()
		boardTab = if boardTab == "server" then "global" else "server"
		boardRows.CanvasPosition = Vector2.zero
		drawBoard()
	end
	local menus: { [Frame]: Menu } = {
		[board] = { name = "ranks", roots = { board }, first = function() return boardTabs[boardTab] end, turn = turnBoard, turnText = "Switch", scroller = boardRows },
		[market] = { name = "market", roots = { market }, first = function() return firstOf(goods :: any, Config.Market, close) end },
		[daily] = { name = "daily", roots = { daily }, first = function() return dailyTabs[dailyTab] end, turn = turnDaily, turnText = "Switch" },
		[store] = { name = "store", roots = { store }, first = function() return firstOf(wares :: any, Config.Store, closeStore) end },
		[forts] = {
			name = "forts",
			roots = { forts },
			first = function() return if fortEmpty.Visible then closeForts else fortRows.strength.buy end,
			turn = turnFort,
			turnText = "Other base",
		},
	}
	menus[rebirth] = { name = "rebirth", roots = { rebirth }, first = function() return doRebirth end }
	local panes: { [string]: Menu } = {}
	local pane: string? = nil
	panes.shop = { name = "shop", roots = { shop, sound }, first = function() return buys.speed end }
	panes.war = {
		name = "war",
		roots = { war },
		first = function() return dots["outer" .. lane] end,
		turn = function(by: number)
			for i, option in ipairs(AMOUNTS) do
				if option[1] == amount then
					pick(AMOUNTS[(i - 1 + by) % #AMOUNTS + 1][1])
					return
				end
			end
		end,
		turnText = "How many",
	}
	local function openPane(name: string?)
		pane = name
		openOnly(board, false)
		if touch then
			shop.Visible = name == "shop"
			war.Visible = name == "war"
		end
		for key, frame in { shop = shop, war = war } :: { [string]: Frame } do
			local stroke = frame:FindFirstChildOfClass("UIStroke") :: UIStroke
			stroke.Color = if key == name then GOLD else INK
		end
	end
	panes.shop.turn = function(by: number) -- R1 goes on to the War Map, L1 closes
		openPane(if by > 0 then "war" else nil)
	end

	-- A gold frame around whatever a controller has highlighted
	local marker = make("Frame", nil, { Name = "Marker", Size = UDim2.new(1, 10, 1, 10), Position = UDim2.fromOffset(-5, -5), BackgroundTransparency = 1 })
	round(marker, 12)
	make("UIStroke", marker, { Color = GOLD, Thickness = 5 })

	local hud = { gui = gui, marker = marker, buttons = buttons, openPane = openPane, toggleRanks = toggleRanks, toggleDaily = toggleDaily, setRanks = setRanks, setDefenses = setDefenses, setStore = setStore, setDaily = setDaily, setRebirth = setRebirth }

	local function windowOpen(): Frame?
		for _, window in windows do
			if window.Visible then
				return window
			end
		end
		return nil
	end

	local homes: { [Frame]: UDim2 } = {}
	for _, frame in panels do
		homes[frame] = frame.Position
	end
	-- tv: seen from across the room, so everything is larger and stays clear of the edges, which some TVs cut off.
	-- inset: the height of Roblox's own bar at the top, which is above our screen.
	function hud.resize(viewport: Vector2, tv: boolean, inset: number)
		local margin = if tv then viewport.Y * 0.035 else 0
		local height = viewport.Y - inset
		local scale = if tv
			then math.max(math.min((viewport.X - margin * 2) / 1180, (height - margin * 2) / 700), 0.5)
			else math.clamp(math.min(viewport.X / 1180, viewport.Y / 760), 0.5, 1.25)
		for _, item in scales do
			item.Scale = scale
		end
		for frame, home in homes do
			local x = if home.X.Scale == 0 then margin elseif home.X.Scale == 1 then -margin else 0
			local y = if home.Y.Scale == 0 then margin elseif home.Y.Scale == 1 then -margin else 0
			frame.Position = home + UDim2.fromOffset(x, y)
		end
		if tv then -- windows fill the space above the button hints
			local room = height - margin * 2 - 42 * scale - 24
			for _, window in windows do
				local size = window:FindFirstChildOfClass("UIScale") :: UIScale
				size.Scale = room / 540
				window.Position = UDim2.new(0.5, 0, 0, margin + room / 2)
			end
		end
		toast.Position = UDim2.new(0.5, 0, 0, margin + 16 + 118 * scale)
		homeHolder.Position = UDim2.new(0.5, -200 * scale - 8, 0, margin + 8)
		ranksHolder.Position = UDim2.new(0.5, 200 * scale + 8, 0, margin + 8)
		storeHolder.Position = UDim2.new(0.5, 200 * scale + 8, 0, margin + 8 + 68 * scale)
		dailyHolder.Position = UDim2.new(0.5, -200 * scale - 8, 0, margin + 8 + 68 * scale)
		hints.Position = UDim2.new(0.5, 0, 1, -margin - 12 - (if windowOpen() then 0 else 64 * scale + 16))
	end

	---------------------------------------------------------------- controllers (see Pad)

	function hud.menu(): Menu?
		local window = windowOpen()
		return if window then menus[window] elseif pane then panes[pane] else nil
	end

	function hud.closeMenu()
		if windowOpen() then
			openOnly(board, false)
		else
			openPane(nil)
		end
	end

	function hud.toggleStore()
		if storeHolder.Visible then
			toggleStore()
		end
	end
	function hud.mergeAll()
		onAction("mergeAll")
	end
	function hud.goHome()
		onAction("home")
	end

	-- picture: gives the image of a controller button
	function hud.setPad(on: boolean, picture: (string) -> string)
		padOn = on
		for _, g in glyphs do
			g.picture.Image = if on then picture(g.key) else ""
			g.picture.Visible = on
		end
		if not on then
			openPane(nil)
		end
	end

	-- grab and drop: what R2 and B would do to the ninjas right now, if anything
	function hud.setHints(grab: string?, drop: string?)
		local menu = if padOn then hud.menu() else nil
		local say: { [string]: string? } = {}
		if menu then
			say = {
				ButtonA = "Choose",
				ButtonB = "Back",
				ButtonL1 = if menu.turn and menu.name ~= "shop" then "" else nil,
				ButtonR1 = if menu.name == "shop" then "War Map" else menu.turnText,
				Thumbstick2 = if menu.scroller then "Scroll" else nil,
			}
		elseif padOn then
			say = { ButtonR2 = grab, ButtonB = drop }
		end
		for key, label in hintLabels do
			label.Text = say[key] or ""
			label.Visible = say[key] ~= nil and say[key] ~= ""
			hintGlyphs[key].Visible = say[key] ~= nil
		end
		hints.Visible = next(say) ~= nil
		mergeHolder.Visible = not (padOn and windowOpen() ~= nil) -- the hints take its place
	end

	function hud.setHome(wait: number)
		home.Text = if wait > 0 then wait .. "s" else "HOME"
		home.BackgroundColor3 = if wait > 0 then OFF else Color3.fromRGB(64, 132, 220)
	end

	local toastCount = 0
	function hud.notice(message: string, color: Color3)
		toastCount += 1
		local mine = toastCount
		toast.Text = message
		toast.TextColor3 = color
		toast.Visible = true
		task.delay(3.5, function()
			if toastCount == mine then
				toast.Visible = false
			end
		end)
	end

	-- state: coins, income, multiplier, speed, startLevel, rebirths
	function hud.setMoney(state: any)
		coins.label.Text = Config.short(state.coins) .. " gold"
		income.Text = string.format("+%s/s  (x%.1f)", Config.short(state.income), state.multiplier)
		local now: { [string]: number } = { speed = state.speed, level = state.startLevel }
		local _, faster = Config.rebirthBonus(state.rebirths)
		for key, b in buys do
			local owned = now[key]
			local cost = Config.upgradeCost(key, owned)
			setAmount(costs[key], cost, "MAX")
			b.BackgroundColor3 = if cost and state.coins >= cost then GREEN else OFF
			if key == "speed" then
				local current = string.format("%.1fs", Config.spawnTime(owned) / faster)
				details[key].Text = if cost then string.format("%s > %.1fs per ninja", current, Config.spawnTime(owned + 1) / faster) else current .. " per ninja"
			else
				local current = "Lv " .. owned + 1
				details[key].Text = if cost then current .. " > Lv " .. owned + 2 else current
			end
		end
	end

	local function clockText(seconds: number): string
		return string.format("%d:%02d", seconds // 60, seconds % 60)
	end

	local goodsLevel: { [string]: number } = {}
	local function drawGoods()
		for key, card in goodsCards do
			Pictures.draw(card.picture, goodsLevel[key] or 1, lane)
		end
	end

	function hud.openDaily()
		showDaily(true)
	end

	function hud.openMarket()
		openOnly(market, true)
		drawGoods()
		Pictures.watch(market)
	end

	-- state: open, near, seconds, tokens, best, startLevel, boosts, bought
	function hud.setMarket(state: any)
		tokens.label.Text = state.tokens .. (if state.tokens == 1 then " Shadow Shard" else " Shadow Shards")
		dealer.Text = if state.open then "Dealer at your stall! " .. clockText(state.seconds) else "Dealer arrives in " .. clockText(state.seconds)
		dealer.BackgroundColor3 = if state.open then STALL else OFF
		if not state.open or not state.near then -- the dealer has gone, or you walked off
			market.Visible = false
		end
		marketHint.Text = "The dealer leaves in " .. clockText(state.seconds) .. ". You have " .. state.tokens .. " shards."
		local running: { string } = {}
		for key, b in goods do
			local item = Config.Market[key]
			local detail = b:FindFirstChild("Detail") :: TextLabel
			if item.type == "boost" then
				local left = state.boosts[key]
				if left > 0 then
					table.insert(running, item.name .. " " .. clockText(left))
				end
				goodsCards[key].tag.Text = "x" .. (if key == "money" then Config.MONEY_BOOST elseif key == "spawn" then Config.SPAWN_BOOST else Config.WAR_BOOST)
				detail.Text = BOOST_TEXT[key] .. " for " .. item.seconds // 60 .. " minutes"
			else
				local level = Config.fighterLevel(key, state.best, state.startLevel)
				goodsLevel[key] = level
				goodsCards[key].tag.Text = "Lv " .. level
				detail.Text = FIGHTER_TEXT[key]
			end
			setAmount(goodsCosts[key], if state.bought[key] then nil else item.cost, "Sold out")
			goodsCards[key].stroke.Color = if not state.bought[key] and state.tokens >= item.cost then VIOLET else OFF
		end
		if market.Visible then
			drawGoods()
		end
		table.sort(running)
		active.Text = if #running > 0 then table.concat(running, "  ") else "1 shard for each minute you play"
	end

	-- blood: whether this event, or the next one if none is on, is a Blood Moon
	-- prizes and leaders: Bonus City id -> "coins", "ninjas" or "shards", and the lane that has held it longest
	function hud.setEvent(on: boolean, blood: boolean, seconds: number, prizes: { [string]: string }, leaders: { [string]: number })
		local winning = 0
		for gap = 1, Config.MAX_PLAYERS do
			local id = "bonus" .. gap
			dots[id].Visible = prizes[id] ~= nil
			dots[id].Text = if prizes[id] ~= "ninjas" then "" else "+" .. Config.PRIZE_NINJAS
			bonusCoins[gap].Visible = prizes[id] == "coins"
			bonusShards[gap].Visible = prizes[id] == "shards"
			bonusRims[gap].Color = if blood then BLOOD else GOLD
			if leaders[id] == lane then
				winning += 1
			end
		end
		local clock = string.format("%d:%02d", seconds // 60, seconds % 60)
		event.TextColor3 = if blood then BLOOD else GOLD
		local name = if blood then "Blood Moon: " else "Bonus Cities: "
		if not on then
			event.Text = (if blood then "Blood Moon in " else "Next Bonus Cities in ") .. clock
		elseif winning > 0 then
			event.Text = name .. clock .. " left. You lead " .. winning .. "!"
		else
			event.Text = name .. clock .. (if blood then " left. Pick a red dot!" else " left. Pick a gold dot!")
		end
	end

	-- owners and levels: base id -> value
	function hud.setBases(owners: { [string]: number }, levels: { [string]: number }, shield: number)
		for id, owner in owners do
			local b = dots[id]
			if b then
				b.BackgroundColor3 = Config.CityColors[owner] or Config.NEUTRAL_COLOR
				if string.sub(id, 1, 5) ~= "bonus" then
					b.Text = if id == "main" then "KING" else tostring(levels[id])
				end
				if id == "main" then
					b.TextSize = 13
				end
			end
		end
		if owners["outer" .. lane] ~= lane then
			goal.Text = "Merge matching ninjas, then send them to the base nearest your city on the War Map."
		elseif owners["inner" .. lane] ~= lane then
			goal.Text = "Next: take your Inner Base. Every base you own adds x0.5 money."
		elseif owners.main ~= lane then
			goal.Text = "Take the Main City and become King for x2 more money!"
		else
			goal.Text = "You are King! Defend the Main City and raid the other roads."
		end
		if shield > 0 then
			goal.Text ..= " (Shield " .. shield .. "s)"
		end
	end

	return hud
end

return Hud
