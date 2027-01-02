--!strict
-- The badge that shows how often a player has been reborn, which grows richer with each rebirth, and the plate for
-- the ten players in the world with the most: gold, silver and bronze for the first three, crimson for the rest. Also the name tags over players' heads.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config")) :: any

local Badge = {}

local BRUSH = (Enum.Font :: any)[Config.FONT]
local INK = Color3.fromRGB(30, 26, 38)

-- at: rebirths needed. top, bottom: the plate. edge: its rim and feathers. ink: the words. feathers: on each side.
-- gems: at each end. shine: a light that sweeps across. glow: a halo that breathes.
type Style = { at: number, top: Color3, bottom: Color3, edge: Color3, ink: Color3, feathers: number, gems: number, shine: boolean, glow: boolean }
local function style(at: number, top: string, bottom: string, edge: string, ink: string, feathers: number, gems: number, shine: boolean, glow: boolean): Style
	return { at = at, top = Color3.fromHex(top), bottom = Color3.fromHex(bottom), edge = Color3.fromHex(edge), ink = Color3.fromHex(ink), feathers = feathers, gems = gems, shine = shine, glow = glow }
end
local STYLES: { Style } = {
	style(1, "6b5140", "463327", "a5805f", "ffe9d2", 0, 0, false, false), -- leather
	style(2, "7d8798", "4b5363", "c9d3e2", "ffffff", 0, 1, false, false), -- steel
	style(3, "2f9e63", "176040", "7df0a8", "eafff2", 0, 1, true, false), -- jade
	style(4, "2f7fe0", "1a4596", "8cc8ff", "eef7ff", 1, 1, true, false), -- sapphire
	style(5, "7a3ad6", "45198f", "c79bff", "f4eaff", 1, 1, true, true), -- amethyst
	style(6, "f0672a", "a32313", "ffb45c", "fff3dc", 2, 1, true, true), -- flame
	style(7, "3a2c20", "15100c", "ffc83d", "ffdf7a", 2, 1, true, true), -- shogun
	style(8, "d9f6ff", "63bfe8", "ffffff", "123a5c", 3, 1, true, true), -- ice
	style(9, "5a1fc4", "1c0b4a", "a66bff", "e9dcff", 3, 1, true, true), -- shadow
	style(10, "7d35ff", "2a0d6e", "ffd34d", "fff0b8", 4, 1, true, true), -- legend
	style(15, "ffe27a", "d98a14", "fff6cf", "4a2400", 4, 2, true, true), -- golden legend
	style(25, "ff9a3c", "6a1fe0", "ffe9a8", "ffffff", 5, 2, true, true), -- eternal
}

local function styleOf(rebirths: number): Style
	local found = STYLES[1]
	for _, s in STYLES do
		if rebirths >= s.at then
			found = s
		end
	end
	return found
end

-- What moves on every badge that is showing
type Moving = { root: Frame, shine: UIGradient?, glow: Frame? }
local moving: { Moving } = {}

-- Empties a holder before it is drawn again.
local function clear(holder: Frame)
	for i = #moving, 1, -1 do
		if moving[i].root == holder then
			table.remove(moving, i)
		end
	end
	holder:ClearAllChildren()
end

local function make(class: string, parent: Instance, props: { [string]: any }): any
	local thing = Instance.new(class) :: any
	for key, value in props do
		thing[key] = value
	end
	thing.Parent = parent
	return thing
end

-- A rounded shape, placed and sized by fractions so a badge can be any size.
local function shape(parent: Instance, name: string, x: number, y: number, width: number, height: number, color: Color3, z: number): Frame
	local frame = make("Frame", parent, {
		Name = name,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(x, y),
		Size = UDim2.fromScale(width, height),
		BackgroundColor3 = color,
		BorderSizePixel = 0,
		ZIndex = z,
	})
	make("UICorner", frame, { CornerRadius = UDim.new(0.5, 0) })
	return frame
end

local function words(parent: Instance, name: string, value: string, color: Color3, z: number): TextLabel
	return make("TextLabel", parent, {
		Name = name,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.72, 0.84),
		BackgroundTransparency = 1,
		Font = BRUSH,
		TextScaled = true,
		TextColor3 = color,
		Text = value,
		ZIndex = z,
	})
end

local function gem(parent: Instance, x: number, size: number, color: Color3, rim: Color3)
	for i, each in { rim, color } do
		make("Frame", parent, {
			Name = "Gem",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(x, 0.5),
			Size = UDim2.fromScale(size * (if i == 1 then 1 else 0.6), size * (if i == 1 then 1 else 0.6)),
			SizeConstraint = Enum.SizeConstraint.RelativeYY,
			Rotation = 45,
			BackgroundColor3 = each,
			BorderSizePixel = 0,
			ZIndex = 4 + i,
		})
	end
end

-- Fills `holder`, an empty frame about five times as wide as it is high.
local function build(holder: Frame, rebirths: number)
	clear(holder)
	if rebirths <= 0 then
		return
	end
	local s = styleOf(rebirths)
	local move: Moving = { root = holder }
	if s.glow then
		local glow = shape(holder, "Glow", 0.5, 0.5, 0.84, 1.16, s.edge, 1)
		glow.BackgroundTransparency = 0.75
		move.glow = glow
	end
	for i = 1, s.feathers do -- fanned out from behind each end, like a war helmet's crest
		local lean = (i - (s.feathers + 1) / 2) * 24
		for _, side in { -1, 1 } do
			local feather = shape(holder, "Feather", 0.5 + side * 0.41, 0.5 + lean / 150, 0.2, 0.17, if i % 2 == 1 then s.edge else s.top, 2)
			feather.Rotation = side * lean
		end
	end
	local plate = shape(holder, "Plate", 0.5, 0.5, 0.78, 0.88, Color3.new(1, 1, 1), 3)
	make("UIGradient", plate, { Color = ColorSequence.new(s.top, s.bottom), Rotation = 90 })
	make("UIStroke", plate, { Color = s.edge, Thickness = if s.at >= 4 then 2 else 1 })
	if s.shine then
		local light = shape(holder, "Light", 0.5, 0.5, 0.78, 0.88, Color3.new(1, 1, 1), 4)
		move.shine = make("UIGradient", light, {
			Rotation = 20,
			Offset = Vector2.new(-1, 0),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.4, 1),
				NumberSequenceKeypoint.new(0.5, 0.45),
				NumberSequenceKeypoint.new(0.6, 1),
				NumberSequenceKeypoint.new(1, 1),
			}),
		})
	end
	if s.gems > 0 then
		for _, side in { -1, 1 } do
			gem(holder, 0.5 + side * 0.39, if s.at >= 7 then 0.62 else 0.42, s.edge, INK)
			if s.gems > 1 then
				gem(holder, 0.5 + side * 0.46, 0.4, s.top, INK)
			end
		end
	end
	words(plate, "Words", "Reborn " .. rebirths, s.ink, 7)
	if move.glow or move.shine then
		table.insert(moving, move)
	end
end

-- Shows this many rebirths in `holder`. Cheap to call again with the same number.
function Badge.show(holder: Frame, rebirths: number)
	holder.Visible = rebirths > 0
	if holder:GetAttribute("Rebirths") ~= rebirths then
		holder:SetAttribute("Rebirths", rebirths)
		build(holder, rebirths)
	end
end

-- The metals of the world's top ten
type Metal = { light: Color3, mid: Color3, dark: Color3, rim: Color3, ink: Color3, gem: Color3, name: Color3 }
local function metal(light: string, mid: string, dark: string, rim: string, ink: string, gemColor: string, name: string): Metal
	return { light = Color3.fromHex(light), mid = Color3.fromHex(mid), dark = Color3.fromHex(dark), rim = Color3.fromHex(rim), ink = Color3.fromHex(ink), gem = Color3.fromHex(gemColor), name = Color3.fromHex(name) }
end
local PODIUM: { Metal } = {
	metal("fff6b8", "ffcf3a", "d98a10", "6b3c04", "4a2600", "ffe884", "ffdc6e"), -- gold
	metal("ffffff", "c3ccd8", "7f8a9c", "3a4250", "232a36", "eef4fb", "dfe7f1"), -- silver
	metal("ffd9b0", "de9152", "a65c2c", "44200a", "2c1002", "f0a468", "eda26a"), -- bronze
}
local CRIMSON = metal("f0483e", "b81a22", "6e0c16", "ffcf5a", "fff1cf", "ffcf5a", "ff5640") -- lacquer with gold trim

local function metalOf(place: number): Metal
	return PODIUM[place] or CRIMSON
end

-- The plate for a place in the world's top ten for rebirths, or nothing if place is nil.
function Badge.showPlace(holder: Frame, place: number?)
	holder.Visible = place ~= nil
	if place and holder:GetAttribute("Place") ~= place then
		holder:SetAttribute("Place", place)
		clear(holder)
		local look = metalOf(place)
		local glow = shape(holder, "Glow", 0.5, 0.5, 0.9, 1.2, look.mid, 1)
		glow.BackgroundTransparency = 0.7
		local plate = shape(holder, "Plate", 0.5, 0.5, 0.84, 0.92, Color3.new(1, 1, 1), 3)
		make("UIGradient", plate, { Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, look.light),
			ColorSequenceKeypoint.new(0.45, look.mid),
			ColorSequenceKeypoint.new(1, look.dark),
		}), Rotation = 90 })
		make("UIStroke", plate, { Color = look.rim, Thickness = 2 })
		local light = shape(holder, "Light", 0.5, 0.5, 0.84, 0.92, Color3.new(1, 1, 1), 4)
		local shine = make("UIGradient", light, {
			Rotation = 20,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.4, 1),
				NumberSequenceKeypoint.new(0.5, 0.2),
				NumberSequenceKeypoint.new(0.6, 1),
				NumberSequenceKeypoint.new(1, 1),
			}),
		})
		for _, side in { -1, 1 } do
			gem(holder, 0.5 + side * 0.42, 0.6, look.gem, if place <= 3 then look.rim else look.dark)
		end
		words(plate, "Words", "World #" .. place, look.ink, 7)
		local move: Moving = { root = holder, shine = shine, glow = glow }
		table.insert(moving, move)
	end
end

function Badge.holder(parent: Instance, name: string, position: UDim2, size: UDim2, z: number?): Frame
	return make("Frame", parent, {
		Name = name,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = position,
		Size = size,
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = z or 1,
	})
end

-- Moves the lights and halos. Call every frame.
function Badge.update(now: number)
	for i = #moving, 1, -1 do
		local m = moving[i]
		local part: Instance? = m.glow or m.shine
		if not part or not part:IsDescendantOf(game) then -- rebuilt, or its player has left
			table.remove(moving, i)
		elseif m.root.Visible then
			if m.shine then
				m.shine.Offset = Vector2.new(math.min(now % 2.6, 1) * 2 - 1, 0)
			end
			if m.glow then
				m.glow.BackgroundTransparency = 0.72 + math.sin(now * 2.5) * 0.12
			end
		end
	end
end

-- Keeps every player's name tag, and the badges on their city's sign, up to date. Call a few times a second.
local signs: { [number]: { badge: Frame, place: Frame } } = {}
function Badge.tag(map: Instance)
	local seated: { [number]: Player } = {}
	for _, player in Players:GetPlayers() do
		local lane = player:GetAttribute("Lane") :: number?
		local head = player.Character and player.Character:FindFirstChild("Head")
		if lane then
			seated[lane] = player
		end
		if lane and head then
			local gui = head:FindFirstChild("NameTag") :: any
			if not gui then
				gui = make("BillboardGui", head, {
					Name = "NameTag",
					Size = UDim2.fromScale(8, 4),
					StudsOffsetWorldSpace = Vector3.new(0, 3.2, 0),
					MaxDistance = 130,
					LightInfluence = 0,
				})
				local name = words(gui, "PlayerName", player.DisplayName, Color3.new(1, 1, 1), 2)
				name.Size = UDim2.fromScale(1, 0.34)
				make("UIStroke", name, { Color = INK, Thickness = 2 })
				Badge.holder(gui, "Place", UDim2.fromScale(0.5, 0.5), UDim2.fromScale(0.62, 0.27))
				Badge.holder(gui, "Reborn", UDim2.fromScale(0.5, 0.83), UDim2.fromScale(0.78, 0.29))
			end
			local rebirths = (player:GetAttribute("Rebirths") or 0) :: number
			local place = player:GetAttribute("WorldPlace") :: number?
			Badge.show(gui.Reborn, rebirths)
			Badge.showPlace(gui.Place, place)
			-- The name sits just above whatever is showing below it.
			gui.PlayerName.Position = UDim2.fromScale(0.5, if place then 0.17 elseif rebirths > 0 then 0.48 else 0.83)
			gui.PlayerName.TextColor3 = if place then metalOf(place).name else Color3.new(1, 1, 1)
		end
	end
	for lane = 1, Config.MAX_PLAYERS do
		local city = map:FindFirstChild("City" .. lane)
		local label = city and city:FindFirstChild("Label", true)
		local sign = signs[lane]
		if not sign and label then
			local gui = label.Parent :: Instance
			sign = {
				badge = Badge.holder(gui, "Reborn", UDim2.fromScale(0.5, 0.9), UDim2.fromScale(0.36, 0.22)),
				place = Badge.holder(gui, "Place", UDim2.fromScale(0.3, 0.9), UDim2.fromScale(0.34, 0.22)),
			}
			signs[lane] = sign
		end
		if sign then
			local player = seated[lane]
			local place: number? = if player then player:GetAttribute("WorldPlace") :: number? else nil
			Badge.show(sign.badge, if player then (player:GetAttribute("Rebirths") or 0) :: number else 0)
			Badge.showPlace(sign.place, place)
			sign.badge.Position = UDim2.fromScale(if place then 0.7 else 0.5, 0.9)
		end
	end
end

return Badge
