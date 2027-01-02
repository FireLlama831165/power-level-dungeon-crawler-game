--!strict
-- The building blocks of the screen: colors, text, buttons, currency icons, prices and picture cards.
local Config = require(game:GetService("ReplicatedStorage").Shared.Config) :: any
local Pictures = require(script.Parent.Pictures) :: any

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

export type Amount = { label: TextLabel, icon: Frame }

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
export type Card = { picture: any, tag: TextLabel, stroke: UIStroke }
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

return {
	INK = INK,
	PANEL = PANEL,
	WHITE = WHITE,
	SOFT = SOFT,
	GOLD = GOLD,
	GREEN = GREEN,
	RED = RED,
	OFF = OFF,
	VIOLET = VIOLET,
	STALL = STALL,
	make = make,
	round = round,
	text = text,
	buttons = buttons,
	button = button,
	BLOOD = BLOOD,
	drawIcon = drawIcon,
	amountText = amountText,
	setAmount = setAmount,
	pictureCard = pictureCard,
	SCENE_FOR = SCENE_FOR,
}
