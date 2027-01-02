--!strict
-- Builds the whole map out of parts when the server starts.
local Config = require(game:GetService("ReplicatedStorage").Shared.Config) :: any
local Flags = require(script.Parent.Flags) :: any

local World = {}

local STONE = Color3.fromRGB(150, 146, 138)
local DARK_WOOD = Color3.fromRGB(74, 48, 36)
local PAPER = Color3.fromRGB(240, 228, 200)
local GOLD = Color3.fromRGB(255, 200, 60)
local DARK_STONE = Color3.fromRGB(104, 102, 104)
local ROAD = Color3.fromRGB(176, 152, 116)
local LIGHT = Color3.fromRGB(255, 170, 80)
local IRON = Color3.fromRGB(70, 72, 80)
local M = Enum.Material
local random = Random.new(11)
World.GROUND = 0.5 -- height of the paved areas everything stands on

local function part(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material?): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local function disc(parent: Instance, name: string, radius: number, top: number, x: number, z: number, color: Color3, material: Enum.Material?): Part
	local cf = CFrame.new(x, top - 1, z) * CFrame.Angles(0, 0, math.pi / 2)
	local p = part(parent, name, Vector3.new(2, radius * 2, radius * 2), cf, color, material)
	p.Shape = Enum.PartType.Cylinder
	return p
end

-- A part that is only there to look nice: nothing bumps into it and it costs little to draw.
local function deco(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material?): Part
	local p = part(parent, name, size, cf, color, material)
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = false
	return p
end

local function ball(parent: Instance, name: string, size: number, at: Vector3, color: Color3, material: Enum.Material?): Part
	local p = deco(parent, name, Vector3.one * size, CFrame.new(at), color, material)
	p.Shape = Enum.PartType.Ball
	return p
end

-- An upright cylinder standing on `cf`.
local function column(parent: Instance, name: string, width: number, height: number, cf: CFrame, color: Color3, material: Enum.Material?): Part
	local p = deco(parent, name, Vector3.new(height, width, width), cf * CFrame.new(0, height / 2, 0) * CFrame.Angles(0, 0, math.pi / 2), color, material)
	p.Shape = Enum.PartType.Cylinder
	return p
end

-- A thin beam between two points of a frame.
local function beam(parent: Instance, name: string, frame: CFrame, a: Vector3, b: Vector3, width: number, height: number, color: Color3, material: Enum.Material?): Part
	local from, to = frame * a, frame * b
	return deco(parent, name, Vector3.new(width, height, (to - from).Magnitude), CFrame.lookAt((from + to) / 2, to), color, material)
end

local function shade(color: Color3, amount: number): Color3
	return Color3.new(math.clamp(color.R * amount, 0, 1), math.clamp(color.G * amount, 0, 1), math.clamp(color.B * amount, 0, 1))
end

-- A frame of reference out along a lane: -Z points at the Main City, +X is to the right.
local function laneFrame(lane: number, out: number): CFrame
	local x, z = Config.place(lane, out, 0)
	return CFrame.lookAt(Vector3.new(x, 0, z), Vector3.new(0, 0, 0))
end

local function sign(parent: Instance, x: number, y: number, z: number, width: number, maxDistance: number): (TextLabel, Frame, Frame)
	local anchor = part(parent, "Sign", Vector3.new(1, 1, 1), CFrame.new(x, y, z), STONE)
	anchor.Transparency = 1
	anchor.CanCollide = false
	anchor.CanQuery = false
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromScale(width, width * 0.32)
	gui.MaxDistance = maxDistance
	gui.LightInfluence = 0
	gui.Parent = anchor
	local label = Instance.new("TextLabel")
	label.Name = "Label"
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 0.78)
	label.Font = (Enum.Font :: any)[Config.FONT]
	label.TextScaled = true
	label.TextColor3 = Color3.new(1, 1, 1)
	label.Text = ""
	label.Parent = gui
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 2
	stroke.Color = Color3.fromRGB(25, 20, 30)
	stroke.Parent = label
	local sheen = Instance.new("UIGradient") -- pale at the top, gold at the bottom, like gilded brushwork
	sheen.Color = ColorSequence.new(Color3.fromRGB(255, 252, 240), Color3.fromRGB(255, 196, 84))
	sheen.Rotation = 90
	sheen.Parent = label
	local bar = Instance.new("Frame")
	bar.Name = "Bar"
	bar.Position = UDim2.fromScale(0.1, 0.84)
	bar.Size = UDim2.fromScale(0.8, 0.14)
	bar.BackgroundColor3 = Color3.fromRGB(25, 20, 30)
	bar.BorderSizePixel = 0
	bar.Visible = false
	bar.Parent = gui
	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.Size = UDim2.fromScale(0, 1)
	fill.BorderSizePixel = 0
	fill.Parent = bar
	return label, bar, fill
end

local function paperLantern(parent: Instance, at: Vector3, color: Color3)
	deco(parent, "Cord", Vector3.new(0.12, 1.2, 0.12), CFrame.new(at + Vector3.new(0, 1.6, 0)), DARK_WOOD)
	ball(parent, "PaperLantern", 1.9, at, color, M.Neon)
	deco(parent, "LanternCap", Vector3.new(1.1, 0.3, 1.1), CFrame.new(at + Vector3.new(0, 0.95, 0)), DARK_WOOD, M.Wood)
	deco(parent, "LanternTail", Vector3.new(0.25, 0.9, 0.25), CFrame.new(at - Vector3.new(0, 1.3, 0)), GOLD)
end

local function brazier(parent: Instance, x: number, z: number, height: number)
	local at = CFrame.new(x, 0, z)
	column(parent, "BrazierFoot", 2.6, 1, at, DARK_STONE, M.Slate)
	column(parent, "BrazierPost", 1.1, height, at, DARK_STONE, M.Slate)
	column(parent, "BrazierBowl", 3, 1, at * CFrame.new(0, height, 0), IRON, M.Metal)
	ball(parent, "Embers", 2, Vector3.new(x, height + 1, z), Color3.fromRGB(255, 110, 40), M.Neon)
	ball(parent, "Flame", 1.3, Vector3.new(x + 0.2, height + 2, z), Color3.fromRGB(255, 190, 80), M.Neon)
	ball(parent, "FlameTip", 0.7, Vector3.new(x - 0.1, height + 2.9, z), Color3.fromRGB(255, 230, 150), M.Neon)
end

local function torii(parent: Instance, frame: CFrame, width: number, color: Color3)
	for _, side in { -1, 1 } do
		local post = frame * CFrame.new(side * width / 2, 0, 0)
		part(parent, "GatePost", Vector3.new(3, 22, 3), post * CFrame.new(0, 11, 0), color, M.Wood)
		part(parent, "GateFoot", Vector3.new(4.5, 3, 4.5), post * CFrame.new(0, 1.5, 0), DARK_STONE, M.Slate)
		deco(parent, "GateBand", Vector3.new(3.3, 0.6, 3.3), post * CFrame.new(0, 4, 0), GOLD, M.Metal)
		deco(parent, "GateBand", Vector3.new(3.3, 0.6, 3.3), post * CFrame.new(0, 14.5, 0), GOLD, M.Metal)
		deco(parent, "GateWedge", Vector3.new(1.2, 2.6, 3.6), post * CFrame.new(-side * 2, 17, 0), DARK_WOOD, M.Wood)
		paperLantern(parent, (frame * CFrame.new(side * width * 0.27, 13.4, 0)).Position, LIGHT)
		local tip = frame * CFrame.new(side * (width / 2 + 9), 23.6, 0) * CFrame.Angles(0, 0, side * 0.35)
		part(parent, "GateTip", Vector3.new(7, 2.2, 4), tip, DARK_WOOD, M.Wood)
		deco(parent, "GateTipGold", Vector3.new(0.6, 2.5, 4.3), tip * CFrame.new(side * 3.4, 0, 0), GOLD, M.Metal)
	end
	part(parent, "GateBeam", Vector3.new(width + 6, 2, 2), frame * CFrame.new(0, 17, 0), color, M.Wood)
	part(parent, "GateLintel", Vector3.new(width + 11, 1.4, 3), frame * CFrame.new(0, 20.7, 0), color, M.Wood)
	part(parent, "GateTop", Vector3.new(width + 14, 2, 4), frame * CFrame.new(0, 22.4, 0), DARK_WOOD, M.Wood)
	-- Name plaque
	deco(parent, "PlaqueFrame", Vector3.new(6, 3.6, 2.5), frame * CFrame.new(0, 18.8, 0), GOLD, M.Metal)
	deco(parent, "Plaque", Vector3.new(5, 2.7, 2.8), frame * CFrame.new(0, 18.8, 0), DARK_WOOD, M.Wood)
	-- Twisted rope with paper streamers
	local last = Vector3.new(-width / 2, 15.6, -1.4)
	for i = 1, 6 do
		local across = i / 6
		local nextPoint = Vector3.new((across - 0.5) * width, 15.6 - math.sin(across * math.pi) * 2.2, -1.4)
		beam(parent, "Rope", frame, last, nextPoint, 0.6, 0.6, Color3.fromRGB(222, 200, 140), M.Fabric)
		if i < 6 then
			deco(parent, "Streamer", Vector3.new(0.8, 1.7, 0.1), frame * CFrame.new(nextPoint - Vector3.new(0, 1.1, 0)), Color3.new(1, 1, 1))
		end
		last = nextPoint
	end
end

-- A tiled roof that curves up at the corners. `inner` is the width of the walls it sits on.
-- Returns how tall it is.
local function roof(parent: Instance, frame: CFrame, inner: number, reach: number, color: Color3, lanterns: boolean): number
	local outer = inner + reach * 2
	deco(parent, "Rafters", Vector3.new(outer - 1.6, 0.5, outer - 1.6), frame * CFrame.new(0, 0.25, 0), DARK_WOOD, M.WoodPlanks)
	local layers = 5
	local height = reach * 0.75
	for i = 0, layers - 1 do
		local t = i / layers
		local width = outer - reach * 2 * t
		local y = 0.5 + height * t * (0.55 + 0.45 * t)
		local layer = part(parent, "RoofLayer", Vector3.new(width, height / layers + 0.25, width), frame * CFrame.new(0, y + 0.3, 0), if i % 2 == 0 then color else shade(color, 0.88), M.ClayRoofTiles)
		layer.CastShadow = i == 0
	end
	local top = 0.5 + height
	local ridge = shade(color, 0.62)
	for face = 0, 3 do
		local turned = frame * CFrame.Angles(0, face * math.pi / 2, 0)
		-- Rows of tiles running down each side
		local ribs = math.clamp(math.floor(outer / 5), 3, 7)
		for i = 1, ribs do
			local across = (i / (ribs + 1) - 0.5) * outer
			local upper = math.clamp(across, -inner / 2, inner / 2)
			beam(parent, "TileRow", turned, Vector3.new(across, 1.25, -outer / 2 + 0.1), Vector3.new(upper, top + 0.35, -inner / 2), 0.45, 0.45, ridge)
		end
		deco(parent, "Eave", Vector3.new(outer + 0.3, 0.7, 0.5), turned * CFrame.new(0, 0.75, -outer / 2), ridge)
		-- Corner ridge, with its tip kicking up
		local corner = Vector3.new(outer / 2, 1.3, -outer / 2)
		beam(parent, "Hip", turned, corner, Vector3.new(inner / 2, top + 0.6, -inner / 2), 0.9, 0.9, ridge)
		local tip = corner + Vector3.new(1.6, 1.5, -1.6)
		beam(parent, "RoofTip", turned, corner - Vector3.new(0.4, 0.2, -0.4), tip, 0.8, 0.8, ridge)
		ball(parent, "RoofTipGold", 1, turned * tip, GOLD, M.Metal)
		if lanterns then
			paperLantern(parent, turned * Vector3.new(outer / 2 - 1.2, -2.3, -outer / 2 + 1.2), LIGHT)
		end
	end
	return top + 0.4
end

local function pagoda(parent: Instance, frame: CFrame, color: Color3, tiers: number, width: number)
	-- Stone footing with steps up to the door, which faces -Z
	part(parent, "Footing", Vector3.new(width + 10, 1.6, width + 10), frame * CFrame.new(0, 0.8, 0), DARK_STONE, M.Slate)
	part(parent, "Terrace", Vector3.new(width + 7, 1.6, width + 7), frame * CFrame.new(0, 2.3, 0), STONE, M.Brick)
	deco(parent, "TerraceTrim", Vector3.new(width + 7.5, 0.4, width + 7.5), frame * CFrame.new(0, 3, 0), shade(STONE, 1.2), M.Slate)
	for i = 1, 3 do
		part(parent, "Step", Vector3.new(width * 0.34, i * 0.85, 1.6), frame * CFrame.new(0, i * 0.425, -(width / 2 + 9.4 - i * 1.5)), STONE, M.Slate)
	end
	local y = 3.1
	for tier = 1, tiers do
		local w = width * (1 - (tier - 1) * 0.2)
		local h = if tier == 1 then 9 else 7.5
		local floor = frame * CFrame.new(0, y, 0)
		part(parent, "Wall", Vector3.new(w, h, w), floor * CFrame.new(0, h / 2, 0), PAPER, M.Plaster)
		for face = 0, 3 do
			local side = floor * CFrame.Angles(0, face * math.pi / 2, 0)
			local front = -w / 2
			column(parent, "Pillar", 1.6, h, side * CFrame.new(w / 2, 0, front), color, M.Wood)
			deco(parent, "PillarFoot", Vector3.new(2.2, 0.7, 2.2), side * CFrame.new(w / 2, 0.35, front), DARK_STONE, M.Slate)
			deco(parent, "SillBeam", Vector3.new(w, 0.8, 0.5), side * CFrame.new(0, 0.5, front - 0.1), DARK_WOOD, M.Wood)
			deco(parent, "MidBeam", Vector3.new(w, 0.5, 0.45), side * CFrame.new(0, h * 0.76, front - 0.1), DARK_WOOD, M.Wood)
			deco(parent, "TopBeam", Vector3.new(w, 0.9, 0.8), side * CFrame.new(0, h - 0.45, front - 0.2), DARK_WOOD, M.Wood)
			for i = -1, 1 do -- brackets holding up the roof
				deco(parent, "Bracket", Vector3.new(0.8, 1.1, 2), side * CFrame.new(i * w * 0.3, h - 0.9, front - 1), color, M.Wood)
			end
			if tier == 1 and face == 0 then
				deco(parent, "DoorFrame", Vector3.new(w * 0.3 + 1, h * 0.76, 0.6), side * CFrame.new(0, h * 0.38, front - 0.15), DARK_WOOD, M.Wood)
				for _, half in { -1, 1 } do
					local door = side * CFrame.new(half * w * 0.075, h * 0.34, front - 0.4)
					deco(parent, "Door", Vector3.new(w * 0.15 - 0.15, h * 0.66, 0.4), door, shade(color, 0.7), M.WoodPlanks)
					deco(parent, "DoorBand", Vector3.new(w * 0.15 - 0.15, 0.3, 0.5), door * CFrame.new(0, h * 0.18, 0), GOLD, M.Metal)
					deco(parent, "DoorBand", Vector3.new(w * 0.15 - 0.15, 0.3, 0.5), door * CFrame.new(0, -h * 0.18, 0), GOLD, M.Metal)
					ball(parent, "DoorRing", 0.6, door * Vector3.new(-half * w * 0.045, 0, -0.3), GOLD, M.Metal)
				end
			end
			for _, half in { -1, 1 } do -- paper windows with wooden lattice
				local wide = w * 0.2
				local window = side * CFrame.new(half * w * 0.3, h * 0.42, front - 0.1)
				deco(parent, "WindowFrame", Vector3.new(wide + 0.8, h * 0.42 + 0.8, 0.3), window, DARK_WOOD, M.Wood)
				deco(parent, "WindowPaper", Vector3.new(wide, h * 0.42, 0.4), window, Color3.fromRGB(255, 214, 130), M.Neon)
				deco(parent, "Lattice", Vector3.new(0.22, h * 0.42, 0.55), window, DARK_WOOD)
				deco(parent, "Lattice", Vector3.new(wide, 0.22, 0.55), window * CFrame.new(0, h * 0.08, 0), DARK_WOOD)
				deco(parent, "Lattice", Vector3.new(wide, 0.22, 0.55), window * CFrame.new(0, -h * 0.08, 0), DARK_WOOD)
			end
			if tier > 1 then -- balcony
				local out = front - 1.7
				deco(parent, "Rail", Vector3.new(w + 3.6, 0.3, 0.3), side * CFrame.new(0, 2, out), color, M.Wood)
				deco(parent, "Rail", Vector3.new(w + 3.6, 0.2, 0.2), side * CFrame.new(0, 1.2, out), color, M.Wood)
				for i = 0, 3 do
					deco(parent, "RailPost", Vector3.new(0.35, 2.3, 0.35), side * CFrame.new((i / 4 - 0.5) * (w + 3.4), 1.1, out), color, M.Wood)
				end
			end
		end
		if tier > 1 then
			deco(parent, "BalconyFloor", Vector3.new(w + 4, 0.5, w + 4), floor * CFrame.new(0, 0.05, 0), DARK_WOOD, M.WoodPlanks)
		end
		y += h
		local upper = if tier < tiers then width * (1 - tier * 0.2) else w * 0.3
		y += roof(parent, frame * CFrame.new(0, y, 0), upper, (w - upper) / 2 + 4.5, color, tier == 1)
	end
	column(parent, "Spire", 0.7, 9, frame * CFrame.new(0, y - 0.5, 0), GOLD, M.Metal)
	for i = 1, 4 do
		column(parent, "SpireRing", 3.2 - i * 0.5, 0.5, frame * CFrame.new(0, y + i * 1.5 - 1, 0), GOLD, M.Metal)
	end
	ball(parent, "SpireJewel", 1.5, frame * Vector3.new(0, y + 9, 0), LIGHT, M.Neon)
	for _, side in { -1, 1 } do
		local spot = frame * Vector3.new(side * (width * 0.17 + 4), 0, -(width / 2 + 8))
		brazier(parent, spot.X, spot.Z, 4)
	end
end

local function lantern(parent: Instance, x: number, z: number)
	local at = CFrame.new(x, 0, z) * CFrame.Angles(0, math.atan2(-z, x), 0)
	deco(parent, "LanternFoot", Vector3.new(2.6, 0.8, 2.6), at * CFrame.new(0, 0.4, 0), STONE, M.Slate)
	part(parent, "LanternPost", Vector3.new(1.1, 5, 1.1), at * CFrame.new(0, 3.2, 0), STONE, M.Slate)
	deco(parent, "LanternShelf", Vector3.new(2.8, 0.5, 2.8), at * CFrame.new(0, 5.8, 0), STONE, M.Slate)
	deco(parent, "LanternLight", Vector3.new(1.7, 1.8, 1.7), at * CFrame.new(0, 6.9, 0), LIGHT, M.Neon)
	for _, a in { -1, 1 } do
		for _, b in { -1, 1 } do
			deco(parent, "LanternCorner", Vector3.new(0.35, 1.8, 0.35), at * CFrame.new(a * 0.9, 6.9, b * 0.9), DARK_STONE, M.Slate)
		end
	end
	deco(parent, "LanternRoof", Vector3.new(3.6, 0.5, 3.6), at * CFrame.new(0, 8, 0), DARK_STONE, M.Slate)
	deco(parent, "LanternRoof", Vector3.new(2.3, 0.5, 2.3), at * CFrame.new(0, 8.5, 0), DARK_STONE, M.Slate)
	ball(parent, "LanternKnob", 0.9, Vector3.new(x, 9, z), DARK_STONE, M.Slate)
end

---------------------------------------------------------------- props

local function crate(parent: Instance, cf: CFrame, size: number)
	deco(parent, "Crate", Vector3.one * size, cf * CFrame.new(0, size / 2, 0), Color3.fromRGB(150, 108, 66), M.WoodPlanks)
	for _, y in { 0.12, 0.88 } do
		deco(parent, "CrateBand", Vector3.new(size + 0.15, size * 0.14, size + 0.15), cf * CFrame.new(0, size * y, 0), DARK_WOOD, M.Wood)
	end
end

local function barrel(parent: Instance, cf: CFrame)
	column(parent, "Barrel", 2.2, 3, cf, Color3.fromRGB(128, 84, 50), M.WoodPlanks)
	column(parent, "BarrelHoop", 2.35, 0.3, cf * CFrame.new(0, 0.6, 0), IRON, M.Metal)
	column(parent, "BarrelHoop", 2.35, 0.3, cf * CFrame.new(0, 2.1, 0), IRON, M.Metal)
end

local function weaponRack(parent: Instance, cf: CFrame)
	for _, side in { -1, 1 } do
		deco(parent, "RackPost", Vector3.new(0.5, 4, 0.5), cf * CFrame.new(side * 3, 2, 0), DARK_WOOD, M.Wood)
	end
	deco(parent, "RackBar", Vector3.new(6.6, 0.4, 0.5), cf * CFrame.new(0, 3.4, 0), DARK_WOOD, M.Wood)
	deco(parent, "RackBar", Vector3.new(6.6, 0.4, 0.5), cf * CFrame.new(0, 1, 0), DARK_WOOD, M.Wood)
	for i = -2, 2 do
		local blade = cf * CFrame.new(i * 1.1, 2.9, -0.5) * CFrame.Angles(0.12, 0, 0)
		deco(parent, "RackBlade", Vector3.new(0.3, 3.6, 0.12), blade, Color3.fromRGB(214, 222, 232), M.Metal)
		deco(parent, "RackGrip", Vector3.new(0.35, 1.2, 0.3), blade * CFrame.new(0, 2.3, 0), Color3.fromRGB(130, 30, 36), M.Fabric)
	end
end

local function dummy(parent: Instance, cf: CFrame)
	local straw = Color3.fromRGB(222, 190, 120)
	deco(parent, "DummyPost", Vector3.new(0.5, 5, 0.5), cf * CFrame.new(0, 2.5, 0), DARK_WOOD, M.Wood)
	deco(parent, "DummyArms", Vector3.new(4.4, 0.5, 0.5), cf * CFrame.new(0, 3.7, 0), DARK_WOOD, M.Wood)
	column(parent, "DummyBody", 1.8, 2.3, cf * CFrame.new(0, 2, 0), straw, M.Fabric)
	deco(parent, "DummyBelt", Vector3.new(1.9, 0.3, 1.9), cf * CFrame.new(0, 2.7, 0), Color3.fromRGB(150, 40, 40), M.Fabric)
	ball(parent, "DummyHead", 1.5, cf * Vector3.new(0, 5.1, 0), straw, M.Fabric)
end

-- A hanging cloth banner on a wall or pole, facing -Z.
local function banner(parent: Instance, cf: CFrame, width: number, height: number, color: Color3, lane: number)
	deco(parent, "BannerRod", Vector3.new(width + 1, 0.35, 0.35), cf * CFrame.new(0, height / 2, 0), DARK_WOOD, M.Wood)
	deco(parent, "Banner", Vector3.new(width, height, 0.15), cf, color, M.Fabric)
	deco(parent, "BannerTrim", Vector3.new(width, 0.5, 0.2), cf * CFrame.new(0, -height / 2 + 0.6, 0), GOLD, M.Fabric)
	Flags.emblem(parent, cf, lane, width / 8.4, 0.3)
end

local function bonsai(parent: Instance, cf: CFrame, leaves: Color3)
	deco(parent, "Planter", Vector3.new(4, 1.6, 4), cf * CFrame.new(0, 0.8, 0), Color3.fromRGB(70, 92, 110), M.CeramicTiles)
	deco(parent, "PlanterRim", Vector3.new(4.4, 0.4, 4.4), cf * CFrame.new(0, 1.6, 0), Color3.fromRGB(54, 72, 88), M.CeramicTiles)
	beam(parent, "BonsaiTrunk", cf, Vector3.new(0, 1.6, 0), Vector3.new(0.8, 4, 0.2), 0.7, 0.7, DARK_WOOD, M.Wood)
	beam(parent, "BonsaiTrunk", cf, Vector3.new(0.8, 3.8, 0.2), Vector3.new(-0.9, 5.8, 0), 0.5, 0.5, DARK_WOOD, M.Wood)
	ball(parent, "BonsaiLeaves", 3, cf * Vector3.new(1.4, 4.9, 0.2), leaves, M.LeafyGrass)
	ball(parent, "BonsaiLeaves", 3.6, cf * Vector3.new(-1, 6.6, 0), leaves, M.LeafyGrass)
end

local function tent(parent: Instance, cf: CFrame, color: Color3)
	for _, side in { -1, 1 } do
		beam(parent, "TentCloth", cf, Vector3.new(side * 4.2, 0.2, 0), Vector3.new(0, 5.6, 0), 8, 0.25, if side == 1 then color else shade(color, 0.85), M.Fabric)
		beam(parent, "TentPole", cf, Vector3.new(side * 4.3, 0, -4), Vector3.new(-side * 0.5, 6.3, -4), 0.3, 0.3, DARK_WOOD, M.Wood)
		beam(parent, "TentPole", cf, Vector3.new(side * 4.3, 0, 4), Vector3.new(-side * 0.5, 6.3, 4), 0.3, 0.3, DARK_WOOD, M.Wood)
	end
	deco(parent, "TentRidge", Vector3.new(0.3, 0.3, 9), cf * CFrame.new(0, 5.8, 0), DARK_WOOD, M.Wood)
	deco(parent, "Bedroll", Vector3.new(2, 0.5, 5), cf * CFrame.new(0, 0.3, 0), Color3.fromRGB(180, 150, 110), M.Fabric)
end

local function campfire(parent: Instance, x: number, z: number)
	local at = CFrame.new(x, World.GROUND, z)
	for i = 1, 7 do
		ball(parent, "FireStone", 0.9, (at * CFrame.Angles(0, i / 7 * math.pi * 2, 0)) * Vector3.new(0, 0.2, 1.9), DARK_STONE, M.Slate)
	end
	for i = 1, 3 do
		deco(parent, "Log", Vector3.new(0.5, 0.5, 3), at * CFrame.Angles(0, i * math.pi / 3, 0) * CFrame.new(0, 0.4, 0), DARK_WOOD, M.Wood)
	end
	ball(parent, "Flame", 1.6, Vector3.new(x, 1.5, z), Color3.fromRGB(255, 120, 40), M.Neon)
	ball(parent, "Flame", 0.9, Vector3.new(x, 2.6, z), Color3.fromRGB(255, 210, 110), M.Neon)
end

---------------------------------------------------------------- nature

local PINKS = { Color3.fromRGB(255, 176, 204), Color3.fromRGB(246, 146, 184), Color3.fromRGB(255, 200, 218) }
local GREENS = { Color3.fromRGB(74, 124, 66), Color3.fromRGB(92, 142, 74), Color3.fromRGB(58, 106, 62) }

local function pick(list: { Color3 }): Color3
	return list[random:NextInteger(1, #list)]
end

-- A round stick between two points of a frame.
local function limb(parent: Instance, name: string, frame: CFrame, a: Vector3, b: Vector3, width: number, color: Color3): Part
	local from, to = frame * a, frame * b
	local p = deco(parent, name, Vector3.new((to - from).Magnitude + width * 0.35, width, width), CFrame.lookAt((from + to) / 2, to) * CFrame.Angles(0, math.pi / 2, 0), color, M.Wood)
	p.Shape = Enum.PartType.Cylinder
	return p
end

-- Roots that grip the ground around a trunk.
local function roots(parent: Instance, frame: CFrame, scale: number, bark: Color3)
	for i = 1, 4 do
		limb(parent, "Root", frame * CFrame.Angles(0, i * 1.57 + random:NextNumber(-0.4, 0.4), 0), Vector3.new(0, 1.3, 0.3) * scale, Vector3.new(0, -0.2, random:NextNumber(2, 2.9)) * scale, 0.75 * scale, bark)
	end
end

-- Leaves from the shaded underside to the sunlit top
local BLOSSOM = { Color3.fromRGB(224, 120, 164), Color3.fromRGB(246, 156, 192), Color3.fromRGB(255, 184, 210), Color3.fromRGB(255, 212, 228) }
local SUMMER = { Color3.fromRGB(50, 94, 52), Color3.fromRGB(68, 118, 60), Color3.fromRGB(88, 140, 68), Color3.fromRGB(116, 162, 80) }
local MAPLE = { Color3.fromRGB(140, 32, 32), Color3.fromRGB(186, 46, 36), Color3.fromRGB(216, 72, 40), Color3.fromRGB(238, 112, 52) }

-- A garden tree with a winding trunk: cherry in blossom, or else a green one or a red maple.
local function tree(parent: Instance, x: number, z: number, scale: number, blossom: boolean)
	local frame = CFrame.new(x, 0, z) * CFrame.Angles(0, random:NextNumber(0, math.pi * 2), 0)
	local leaves = if blossom then BLOSSOM elseif random:NextNumber(0, 1) < 0.4 then MAPLE else SUMMER
	local bark = if blossom then Color3.fromRGB(84, 58, 52) elseif leaves == MAPLE then Color3.fromRGB(96, 74, 62) else Color3.fromRGB(82, 62, 46)
	local bend = random:NextNumber(0.7, 1.3)
	local joints = { Vector3.new(0, -0.5, 0), Vector3.new(1.1 * bend, 3, 0.2), Vector3.new(0.5, 6, 0.9 * bend), Vector3.new(-0.5 * bend, 9.4, 0.3) }
	for i = 1, 3 do
		limb(parent, "Trunk", frame, joints[i] * scale, joints[i + 1] * scale, (2.5 - i * 0.48) * scale, if i == 2 then shade(bark, 1.1) else bark).CanCollide = i < 3
	end
	roots(parent, frame, scale, bark)
	ball(parent, "Knot", 1.1 * scale, frame * (Vector3.new(0.3 + bend, 3.4, 0.9) * scale), shade(bark, 0.72), M.Wood)

	-- clumps: where, how big, and the branch that carries them
	for i, clump in { { 0, 12.6, 0.3, 8 }, { 5, 9.6, 1.4, 6.2 }, { -4.8, 10.2, -1.6, 6.4 }, { 0.9, 10, 4.9, 5.8 }, { 0.8, 10.6, -4.6, 5.8 } } do
		local middle = Vector3.new(clump[1], clump[2] + random:NextNumber(-0.7, 0.7), clump[3])
		local size = clump[4] * random:NextNumber(0.92, 1.1)
		if i > 1 then
			limb(parent, "Branch", frame, joints[3] * scale, middle * scale, 0.75 * scale, bark)
		end
		-- a core with smaller puffs all over it, darker below and lighter on top, so it reads as one billowing cloud
		ball(parent, "Leaves", size * 0.84 * scale, frame * (middle * scale), leaves[2], M.LeafyGrass).CastShadow = i == 1
		for k = 1, 6 do
			local a = k * 2.1 + i + random:NextNumber(-0.3, 0.3)
			local up = ({ -0.42, -0.1, 0.1, 0.34, 0.5, 0.78 })[k]
			local out = math.sqrt(1 - up * up) * size * 0.34
			local spot = middle + Vector3.new(math.cos(a) * out, up * size * 0.36, math.sin(a) * out)
			ball(parent, "LeafTuft", size * random:NextNumber(0.5, 0.62) * scale, frame * (spot * scale), leaves[if k == 1 then 1 elseif k < 4 then 2 elseif k < 6 then 3 else 4], M.LeafyGrass)
		end
	end
	if leaves ~= SUMMER then -- fallen petals or leaves
		for _ = 1, 4 do
			local spot = frame * Vector3.new(random:NextNumber(-7, 7), 0, random:NextNumber(-7, 7))
			deco(parent, "Petals", Vector3.new(random:NextNumber(0.5, 1.5), 0.1, random:NextNumber(0.5, 1.2)), CFrame.new(spot + Vector3.new(0, 0.3, 0)) * CFrame.Angles(0, random:NextNumber(0, 3), 0), leaves[random:NextInteger(2, 4)])
		end
	end
end

local PINE = { Color3.fromRGB(30, 66, 48), Color3.fromRGB(46, 92, 58), Color3.fromRGB(76, 124, 70) }

-- A pine: either a tall cedar with drooping boughs, or a leaning black pine trimmed into flat green clouds.
local function pine(parent: Instance, x: number, z: number, scale: number, y: number?)
	local at = CFrame.new(x, y or 0, z) * CFrame.Angles(0, random:NextNumber(0, math.pi * 2), 0)
	if random:NextNumber(0, 1) < 0.5 then
		local bark = Color3.fromRGB(92, 58, 42)
		limb(parent, "Trunk", at, Vector3.new(0, -0.4, 0) * scale, Vector3.new(0, 7, 0) * scale, 1.5 * scale, bark).CanCollide = true
		limb(parent, "Trunk", at, Vector3.new(0, 7, 0) * scale, Vector3.new(0, 15.6, 0) * scale, 0.8 * scale, bark)
		roots(parent, at, scale * 0.75, bark)
		for i = 0, 4 do
			local width, high = (9.8 - i * 1.9) * scale, (3.8 + i * 2.55) * scale
			local boughs = 6 - i // 2
			local tier = at * CFrame.new(0, high, 0) * CFrame.Angles(0.04, i, 0)
			column(parent, "Needles", width * 0.78, 2.2 * scale, tier, PINE[2], M.LeafyGrass).CastShadow = i == 0
			column(parent, "NeedleTop", width * 0.5, 0.9 * scale, tier * CFrame.new(0, 2 * scale, 0), PINE[3], M.LeafyGrass)
			for k = 1, boughs do -- boughs reaching out and down
				local bough = tier * CFrame.Angles(0, k / boughs * math.pi * 2, 0) * CFrame.Angles(-0.42, 0, 0)
				deco(parent, "Bough", Vector3.new(width * 0.26, 0.55 * scale, width * 0.34), bough * CFrame.new(0, 0.7 * scale, -width * 0.36), PINE[if k % 2 == 0 then 1 else 2], M.LeafyGrass)
			end
		end
		ball(parent, "NeedleTop", 1.2 * scale, at * Vector3.new(0, 17 * scale, 0), PINE[3], M.LeafyGrass)
		return
	end
	local bark = Color3.fromRGB(78, 62, 54)
	local joints = { Vector3.new(0, -0.4, 0), Vector3.new(1.9, 3.6, 0.2), Vector3.new(0.3, 7.4, 0.8), Vector3.new(1.5, 11.2, 0) }
	for i = 1, 3 do
		limb(parent, "Trunk", at, joints[i] * scale, joints[i + 1] * scale, (2.1 - i * 0.4) * scale, if i == 2 then shade(bark, 1.12) else bark).CanCollide = i < 3
	end
	roots(parent, at, scale * 0.9, bark)
	for _, pad in { { 1.7, 12, 0, 6.6, 4 }, { -3.6, 9.2, 1.6, 5.4, 3 }, { 4.9, 8.2, -1.4, 5.2, 3 }, { -2.8, 5.8, -2.6, 4.6, 2 }, { 4.4, 5.2, 3, 4.2, 2 } } do
		local middle, width = Vector3.new(pad[1], pad[2] + random:NextNumber(-0.4, 0.4), pad[3]), pad[4]
		if pad[5] < 4 then
			limb(parent, "Trunk", at, joints[pad[5]] * scale, (middle - Vector3.new(0, 0.3, 0)) * scale, 0.6 * scale, bark)
		end
		local spot = at * CFrame.new(middle * scale) * CFrame.Angles(random:NextNumber(-0.07, 0.07), 0, random:NextNumber(-0.07, 0.07))
		column(parent, "Needles", width * 0.9 * scale, 0.7 * scale, spot * CFrame.new(0, -0.4 * scale, 0), PINE[1], M.LeafyGrass)
		column(parent, "Needles", width * scale, 0.9 * scale, spot * CFrame.new(0, 0.2 * scale, 0), PINE[2], M.LeafyGrass).CastShadow = pad[5] == 4
		for k = 1, 5 do -- a bumpy, rounded top
			local a = k / 5 * math.pi * 2
			ball(parent, "LeafTuft", width * random:NextNumber(0.34, 0.46) * scale, spot * (Vector3.new(math.cos(a) * width * 0.27, 1, math.sin(a) * width * 0.27) * scale), PINE[if k % 2 == 0 then 3 else 2], M.LeafyGrass)
		end
		column(parent, "NeedleTop", width * 0.55 * scale, 0.9 * scale, spot * CFrame.new(0, 1 * scale, 0), PINE[3], M.LeafyGrass)
	end
end

local function rocks(parent: Instance, x: number, z: number, scale: number)
	for i = 1, random:NextInteger(2, 4) do
		local size = Vector3.new(random:NextNumber(2, 4.5), random:NextNumber(1.5, 3.4), random:NextNumber(2, 4)) * scale / (0.7 + i * 0.3)
		local cf = CFrame.new(x + random:NextNumber(-2.6, 2.6) * scale, size.Y * 0.22, z + random:NextNumber(-2.6, 2.6) * scale)
		deco(parent, "Rock", size, cf * CFrame.Angles(random:NextNumber(-0.4, 0.4), random:NextNumber(0, 3), random:NextNumber(-0.4, 0.4)), shade(STONE, random:NextNumber(0.72, 1)), M.Slate)
	end
	deco(parent, "Moss", Vector3.new(2, 0.5, 1.7) * scale, CFrame.new(x, 1.5 * scale, z) * CFrame.Angles(0.15, 1, 0.1), GREENS[2], M.LeafyGrass)
end

local function bush(parent: Instance, x: number, z: number)
	local green = pick(GREENS)
	for _ = 1, 3 do
		local size = random:NextNumber(2.6, 4.4)
		ball(parent, "Bush", size, Vector3.new(x + random:NextNumber(-1.8, 1.8), size * 0.28, z + random:NextNumber(-1.8, 1.8)), shade(green, random:NextNumber(0.9, 1.15)), M.LeafyGrass)
	end
	local berry = if random:NextNumber(0, 1) < 0.5 then Color3.fromRGB(225, 60, 70) else Color3.fromRGB(255, 240, 245)
	for _ = 1, 3 do
		ball(parent, "Berry", 0.5, Vector3.new(x + random:NextNumber(-2, 2), random:NextNumber(1.7, 2.5), z + random:NextNumber(-2, 2)), berry)
	end
end

local FLOWERS = { Color3.fromRGB(255, 214, 80), Color3.fromRGB(255, 120, 130), Color3.fromRGB(190, 140, 255), Color3.fromRGB(250, 250, 255) }
local function flowers(parent: Instance, x: number, z: number)
	local color = pick(FLOWERS)
	for _ = 1, 5 do
		local fx, fz = x + random:NextNumber(-3, 3), z + random:NextNumber(-3, 3)
		local h = random:NextNumber(0.9, 1.7)
		deco(parent, "Stem", Vector3.new(0.14, h, 0.14), CFrame.new(fx, h / 2, fz), GREENS[1])
		ball(parent, "Bloom", 0.75, Vector3.new(fx, h + 0.15, fz), color)
	end
end

local function bamboo(parent: Instance, x: number, z: number)
	for _ = 1, 6 do
		local h = random:NextNumber(11, 20)
		local at = CFrame.new(x + random:NextNumber(-3.5, 3.5), 0, z + random:NextNumber(-3.5, 3.5)) * CFrame.Angles(random:NextNumber(-0.08, 0.08), 0, random:NextNumber(-0.08, 0.08))
		column(parent, "Bamboo", 0.7, h, at, Color3.fromRGB(126, 168, 78))
		for i = 1, 4 do
			column(parent, "BambooJoint", 0.9, 0.2, at * CFrame.new(0, h * i / 5, 0), Color3.fromRGB(86, 124, 56))
		end
		for i = 1, 3 do -- sprays of narrow leaves that droop from the top
			local spray = at * CFrame.new(0, h * (0.6 + i * 0.11), 0) * CFrame.Angles(0, i * 1.7 + h, 0) * CFrame.Angles(-0.5, 0, 0)
			deco(parent, "LeafTuft", Vector3.new(0.5, 0.12, 2.6), spray * CFrame.new(0.3, 0, -1.3) * CFrame.Angles(0, -0.35, 0), GREENS[i % 2 + 1])
		end
		deco(parent, "BambooLeaves", Vector3.new(3.4, 0.2, 0.9), at * CFrame.new(0, h * 0.95, 0) * CFrame.Angles(0.4, random:NextNumber(0, 3), 0.3), GREENS[2])
		deco(parent, "BambooLeaves", Vector3.new(3, 0.2, 0.8), at * CFrame.new(0, h * 0.8, 0) * CFrame.Angles(-0.3, random:NextNumber(0, 3), -0.3), GREENS[1])
	end
end

local KOI = {
	{ Color3.fromRGB(250, 246, 238), Color3.fromRGB(236, 74, 40) }, -- white with red patches
	{ Color3.fromRGB(255, 128, 40), Color3.fromRGB(255, 236, 214) },
	{ Color3.fromRGB(255, 190, 60), Color3.fromRGB(255, 226, 150) }, -- gold
	{ Color3.fromRGB(46, 46, 56), Color3.fromRGB(240, 110, 40) },
	{ Color3.fromRGB(250, 246, 238), Color3.fromRGB(44, 44, 54) },
}
-- One koi, circling `middle`. It swims on players' own screens, see Koi.luau.
local function koi(parent: Instance, middle: Vector3, reach: number, kind: number)
	local phase = random:NextNumber(0, math.pi * 2)
	local colors = KOI[(kind - 1) % #KOI + 1]
	local model = Instance.new("Model")
	model.Name = "KoiFish"
	model:SetAttribute("Middle", middle)
	model:SetAttribute("Reach", reach)
	model:SetAttribute("Speed", random:NextNumber(0.22, 0.42) * (if kind % 2 == 0 then 1 else -1))
	model:SetAttribute("Phase", phase)
	local at = CFrame.new(middle + Vector3.new(math.cos(phase) * reach, 0, math.sin(phase) * reach * 0.85)) * CFrame.Angles(0, phase, 0) -- nose towards -Z
	deco(model, "KoiBody", Vector3.new(0.72, 0.14, 1.5), at, colors[1])
	column(model, "KoiBody2", 0.72, 0.14, at * CFrame.new(0, -0.07, -0.75), colors[1])
	deco(model, "Koi", Vector3.new(0.56, 0.16, 0.5), at * CFrame.new(0.04, 0.01, -0.35), colors[2])
	deco(model, "Koi", Vector3.new(0.44, 0.16, 0.36), at * CFrame.new(-0.08, 0.01, 0.4), colors[2])
	for _, side in { -1, 1 } do
		deco(model, "Koi", Vector3.new(0.5, 0.06, 0.26), at * CFrame.new(side * 0.5, 0, -0.45) * CFrame.Angles(0, side * -0.6, 0), colors[1])
		deco(model, "KoiTail", Vector3.new(0.24, 0.1, 0.8), at * CFrame.new(side * 0.16, 0, 1.05) * CFrame.Angles(0, side * 0.35, 0), colors[if side == 1 then 2 else 1]):SetAttribute("Tail", true)
	end
	model.Parent = parent
end

local function lilies(parent: Instance, x: number, z: number, y: number, radius: number, count: number)
	for i = 1, count do
		local angle, reach = random:NextNumber(0, 6.28), random:NextNumber(radius * 0.45, radius * 0.85)
		local at = Vector3.new(x + math.cos(angle) * reach, y, z + math.sin(angle) * reach)
		column(parent, "LilyPad", random:NextNumber(1.4, 2.4), 0.1, CFrame.new(at), GREENS[i % 2 + 1])
		if i % 2 == 0 then -- a lotus with open petals
			for petal = 1, 5 do
				deco(parent, "Lotus", Vector3.new(0.45, 0.14, 0.9), CFrame.new(at + Vector3.new(0, 0.3, 0)) * CFrame.Angles(0, petal / 5 * math.pi * 2, 0) * CFrame.Angles(0.55, 0, 0) * CFrame.new(0, 0, -0.45), if petal % 2 == 0 then PINKS[1] else PINKS[3])
			end
			ball(parent, "Lotus", 0.45, at + Vector3.new(0, 0.35, 0), Color3.fromRGB(255, 220, 110))
		end
	end
end

local RED = Color3.fromRGB(196, 48, 38)

-- A red arched bridge along Z of `frame`, reaching `half` studs either way.
local function bridge(parent: Instance, frame: CFrame, half: number, rise: number)
	local function arch(t: number): Vector3 -- t from -1 to 1
		return Vector3.new(0, 0.5 + rise * (1 - t * t), t * half)
	end
	local steps = 10
	for i = 1, steps do
		local a, b = arch((i - 1) / steps * 2 - 1), arch(i / steps * 2 - 1)
		beam(parent, "BridgeDeck", frame, a, b, 4.2, 0.35, if i % 2 == 0 then Color3.fromRGB(150, 62, 44) else Color3.fromRGB(168, 74, 52), M.WoodPlanks).CanCollide = true
		for _, side in { -2.1, 2.1 } do
			local out = Vector3.new(side, 0, 0)
			beam(parent, "BridgeSide", frame, a + out, b + out, 0.35, 0.7, RED, M.Wood)
			beam(parent, "BridgeRail", frame, a + out + Vector3.new(0, 2.1, 0), b + out + Vector3.new(0, 2.1, 0), 0.32, 0.32, RED, M.Wood)
			if i % 2 == 1 then
				deco(parent, "BridgePost", Vector3.new(0.4, 2.5, 0.4), frame * CFrame.new(a + out + Vector3.new(0, 1.1, 0)), RED, M.Wood)
				ball(parent, "BridgeKnob", 0.6, frame * (a + out + Vector3.new(0, 2.6, 0)), GOLD, M.Metal)
			end
		end
	end
	for _, side in { -1, 1 } do
		for _, x in { -2.1, 2.1 } do
			local post = frame * CFrame.new(x, 0, side * half)
			deco(parent, "BridgeEnd", Vector3.new(0.7, 3.4, 0.7), post * CFrame.new(0, 1.7, 0), RED, M.Wood)
			ball(parent, "BridgeKnob", 0.9, post * Vector3.new(0, 3.7, 0), GOLD, M.Metal)
		end
	end
end

-- A little Japanese garden: two pools joined under a red arched bridge, with koi, lilies, a stone lantern, a bamboo
-- spout and a tree leaning over. About 34 studs long, along X of `frame`.
local function koiPond(parent: Instance, frame: CFrame, kind: number)
	local garden = Instance.new("Model")
	garden.Name = "KoiPond"
	local pools = { { x = -5.5, z = 0.6, r = 8.5 }, { x = 7, z = -0.8, r = 6.2 } }
	for i, pool in pools do
		local at = frame * Vector3.new(pool.x, 0, pool.z)
		local lift = i * 0.012 -- so the two don't flicker where they overlap
		workspace.Terrain:FillCylinder(CFrame.new(at.X, -4, at.Z), 8, pool.r + 3, M.Ground) -- no grass through the water
		disc(garden, "PondBank", pool.r + 2.4, 0.16 + lift, at.X, at.Z, Color3.fromRGB(196, 186, 164), M.Pebble)
		disc(garden, "PondBed", pool.r, 0.24 + lift, at.X, at.Z, Color3.fromRGB(26, 74, 92), M.Slate)
		local water = disc(garden, "Water", pool.r, 0.56 + lift, at.X, at.Z, Color3.fromRGB(72, 168, 186), M.Glass)
		water.Transparency = 0.55
		water.Reflectance = 0.12
		water.CanCollide = false
		water.CastShadow = false
		for k = 1, 3 + i % 2 do
			koi(garden, at + Vector3.new(0, 0.66 + k * 0.03, 0), pool.r * (0.3 + k * 0.13), kind + i * 2 + k)
		end
		lilies(garden, at.X, at.Z, 0.58, pool.r, 5 - i)
		local stones = math.floor(pool.r * 2.4)
		for k = 1, stones do
			local angle = k / stones * math.pi * 2
			local spot = Vector3.new(pool.x + math.cos(angle) * (pool.r + 0.5), 0.4, pool.z + math.sin(angle) * (pool.r + 0.5))
			local other = pools[3 - i]
			if (Vector3.new(spot.X - other.x, 0, spot.Z - other.z)).Magnitude > other.r + 0.3 then -- open where they join
				local size = random:NextNumber(1.7, 2.9)
				deco(garden, "PondStone", Vector3.new(size, size * 0.65, size * 0.85), frame * CFrame.new(spot) * CFrame.Angles(0.15, k * 1.3, 0.1), shade(STONE, random:NextNumber(0.72, 1.05)), M.Slate)
			end
		end
	end

	-- The bridge, over the narrows, and the stones that lead to it
	bridge(garden, frame * CFrame.new(2, 0, 0), 8.4, 2.7)
	for _, side in { -1, 1 } do
		for i = 1, 2 do
			column(garden, "GardenStep", 2.6 - i * 0.3, 0.3, frame * CFrame.new(2 + random:NextNumber(-0.5, 0.5), 0, side * (8.6 + i * 2.1)), shade(STONE, 1.1), M.Slate)
		end
	end

	-- A low stone lantern with a wide cap
	local lamp = frame * CFrame.new(-13.4, 0, 8.6)
	column(garden, "LampFoot", 2.4, 0.6, lamp, STONE, M.Slate)
	column(garden, "LampPost", 1, 2.2, lamp * CFrame.new(0, 0.5, 0), STONE, M.Slate)
	column(garden, "LampShelf", 2.4, 0.4, lamp * CFrame.new(0, 2.6, 0), STONE, M.Slate)
	column(garden, "LampLight", 1.5, 1.2, lamp * CFrame.new(0, 3, 0), LIGHT, M.Neon)
	for i = 0, 3 do
		deco(garden, "LanternCorner", Vector3.new(0.3, 1.2, 0.3), lamp * CFrame.Angles(0, i * math.pi / 2, 0) * CFrame.new(0.75, 3.6, 0), DARK_STONE, M.Slate)
	end
	column(garden, "LampCap", 4, 0.4, lamp * CFrame.new(0, 4.2, 0), DARK_STONE, M.Slate)
	column(garden, "LampCap", 2.6, 0.4, lamp * CFrame.new(0, 4.6, 0), DARK_STONE, M.Slate)
	ball(garden, "LampKnob", 0.8, lamp * Vector3.new(0, 5.3, 0), DARK_STONE, M.Slate)

	-- A bamboo spout pouring into the smaller pool
	local BAMBOO = Color3.fromRGB(146, 178, 88)
	local spout = frame * CFrame.new(14.6, 0, -1)
	for _, side in { -0.6, 0.6 } do
		deco(garden, "SpoutPost", Vector3.new(0.35, 3.2, 0.35), spout * CFrame.new(0, 1.6, side), DARK_WOOD, M.Wood)
	end
	beam(garden, "SpoutBar", spout, Vector3.new(0, 2.6, -0.9), Vector3.new(0, 2.6, 0.9), 0.3, 0.3, DARK_WOOD, M.Wood)
	beam(garden, "Spout", spout, Vector3.new(1.6, 3.4, 0), Vector3.new(-2.6, 2.3, 0), 0.6, 0.6, BAMBOO, M.Wood)
	local fall = deco(garden, "SpoutWater", Vector3.new(0.3, 1.9, 0.3), spout * CFrame.new(-2.7, 1.4, 0), Color3.fromRGB(190, 232, 240), M.Glass)
	fall.Transparency = 0.35
	local ripple = column(garden, "Ripple", 2, 0.05, spout * CFrame.new(-2.7, 0.6, 0), Color3.fromRGB(220, 244, 248))
	ripple.Transparency = 0.5

	-- Planting
	local lean = frame * Vector3.new(-13.5, 0, -6.5)
	if kind % 3 == 0 then
		pine(garden, lean.X, lean.Z, 1.05)
	else
		tree(garden, lean.X, lean.Z, 0.95, kind % 3 == 1)
	end
	local sticks = frame * Vector3.new(15, 0, -7)
	if kind % 2 == 0 then
		bamboo(garden, sticks.X, sticks.Z)
	end
	for _, spot in { Vector3.new(11.5, 0, 7.5), Vector3.new(-4, 0, 11.6), Vector3.new(-5, 0, -10.8) } do
		local at = frame * spot
		bush(garden, at.X, at.Z)
	end
	local bloom = frame * Vector3.new(8.5, 0, -9.5)
	flowers(garden, bloom.X, bloom.Z)
	for i = 1, 7 do -- reeds at the water's edge
		local h = random:NextNumber(1.8, 3.4)
		deco(garden, "Reed", Vector3.new(0.16, h, 0.16), frame * CFrame.new(-12.4 + i * 0.35, h / 2 + 0.3, 3.5 + i % 3 * 0.6) * CFrame.Angles(0.06 * (i % 3), 0, 0.05 * (i - 4)), GREENS[2])
	end
	for _ = 1, 5 do -- petals on the water
		deco(garden, "Petals", Vector3.new(0.5, 0.05, 0.4), frame * CFrame.new(-5.5 + random:NextNumber(-5, 5), 0.62, random:NextNumber(-5, 5)) * CFrame.Angles(0, random:NextNumber(0, 3), 0), pick(PINKS))
	end
	garden.Parent = parent
end

local function pond(parent: Instance, x: number, z: number, radius: number)
	workspace.Terrain:FillCylinder(CFrame.new(x, -4, z), 8, radius + 1, M.Ground) -- no grass through the water
	disc(parent, "PondBank", radius + 2, 0.15, x, z, Color3.fromRGB(150, 130, 98), M.Ground)
	local water = disc(parent, "Water", radius, 0.3, x, z, Color3.fromRGB(70, 150, 178), M.Glass)
	water.Reflectance = 0.15
	for i = 1, 16 do
		local angle = i / 16 * math.pi * 2
		local size = random:NextNumber(1.8, 3.4)
		deco(parent, "PondStone", Vector3.new(size, size * 0.7, size), CFrame.new(x + math.cos(angle) * (radius + 0.6), 0.3, z + math.sin(angle) * (radius + 0.6)) * CFrame.Angles(0.2, i, 0.1), shade(STONE, random:NextNumber(0.75, 1)), M.Slate)
	end
	lilies(parent, x, z, 0.32, radius, 6)
	for i = 1, 3 do
		koi(parent, Vector3.new(x, 0.4 + i * 0.03, z), radius * (0.25 + i * 0.14), i)
	end
end

local function mountain(parent: Instance, x: number, z: number, height: number)
	local turn = random:NextNumber(0, 3)
	local stone = shade(Color3.fromRGB(112, 124, 128), random:NextNumber(0.85, 1.1))
	for i = 0, 5 do
		local t = i / 6
		local width = height * 1.5 * (1 - t) ^ 1.15 + 4
		local snowy = t > 0.6
		local cf = CFrame.new(x, height * t + height / 12 - 3, z) * CFrame.Angles(0, turn + i * 0.45, 0)
		local color = if snowy then Color3.fromRGB(238, 244, 250) elseif i == 0 then GREENS[3] else shade(stone, 0.9 + t * 0.25)
		deco(parent, "Mountain", Vector3.new(width, height / 6 + 2, width * 0.86), cf, color, if snowy then M.Snow elseif i == 0 then M.LeafyGrass else M.Rock)
	end
end

---------------------------------------------------------------- waterfalls

local FALL_STEPS = { 30, 74 } -- how high the two rows of cliffs are where a waterfall comes down them
-- Flat bands of color, like water in an old woodblock print
local INDIGO, AZURE, PALE, FOAM = Color3.fromRGB(34, 78, 138), Color3.fromRGB(66, 138, 190), Color3.fromRGB(150, 208, 228), Color3.fromRGB(246, 250, 250)
local BANDS = { AZURE, PALE, INDIGO, AZURE, FOAM, AZURE, INDIGO, PALE }

-- One drop, its middle at `lip`, which looks the way the water falls.
local function cascade(parent: Instance, lip: CFrame, width: number, drop: number)
	local strips = math.max(5, math.floor(width / 1.6))
	local each = width / strips
	for i = 1, strips do
		local x = (i - 0.5) * each - width / 2
		local out = 0.35 * (i % 3)
		local long = drop + 1.4 - (if i == 1 or i == strips then drop * 0.12 else 0)
		deco(parent, "FallWater", Vector3.new(each + 0.05, long, 1 + out), lip * CFrame.new(x, 0.7 - long / 2, -out / 2), BANDS[i % #BANDS + 1])
	end
	local roll = deco(parent, "FallLip", Vector3.new(width, 2.4, 2.4), lip * CFrame.new(0, 0.1, 0.4), PALE) -- where it rolls over the edge
	roll.Shape = Enum.PartType.Cylinder
	for i = 1, math.floor(width / 2.2) + 1 do
		local long = random:NextNumber(2.4, 5)
		local foam = deco(parent, "FallFoam", Vector3.new(random:NextNumber(0.35, 0.8), long, 0.3), lip * CFrame.new(random:NextNumber(-0.45, 0.45) * width, -long / 2, -1.4), FOAM)
		foam:SetAttribute("Drop", drop - long)
		foam:SetAttribute("Speed", random:NextNumber(0.9, 1.25) * 22 / drop)
		foam:SetAttribute("Phase", random:NextNumber(0, 1))
	end
	for i = 0, math.floor(width / 2) do -- where it lands
		local size = random:NextNumber(2, 3.6)
		ball(parent, "FallSplash", size, lip * Vector3.new(i * 2 - width / 2, -drop + size * 0.15, -1.6 - i % 2 * 0.9), if i % 3 == 0 then PALE else FOAM)
	end
	for _, side in { -1, 1 } do -- mossy rocks hold it in
		local tall = drop * 0.8
		deco(parent, "FallRock", Vector3.new(4.6, tall, 5), lip * CFrame.new(side * (width / 2 + 2), -drop + tall / 2 - 0.5, 0.6) * CFrame.Angles(0.05, side * 0.3, side * 0.05), Color3.fromRGB(92, 98, 102), M.Rock)
		deco(parent, "FallRock", Vector3.new(6, drop * 0.4, 6), lip * CFrame.new(side * (width / 2 + 4.6), -drop + drop * 0.2 - 0.5, 0) * CFrame.Angles(0, side * 0.7, side * 0.1), Color3.fromRGB(78, 84, 90), M.Rock)
		deco(parent, "FallMoss", Vector3.new(5, 0.9, 5.4), lip * CFrame.new(side * (width / 2 + 2), -drop + tall - 0.3, 0.5) * CFrame.Angles(0.05, side * 0.3, side * 0.05), GREENS[2], M.LeafyGrass)
	end
end

-- A flat-bottomed cloud of long rounded bars, as painted on folding screens.
local function screenCloud(parent: Instance, at: CFrame, size: number)
	for i, bar in { { 0, 0, 15 }, { 4, 2.3, 9 }, { -3.5, -2.3, 10 }, { -2, 4.4, 4.5 } } do
		local color = if i == 1 then Color3.fromRGB(255, 232, 190) else Color3.fromRGB(252, 246, 238)
		local spot = at * CFrame.new(bar[1] * size, bar[2] * size, i % 2 * 0.5)
		local p = deco(parent, "ScreenCloud", Vector3.new(bar[3], 2.4, 2.4) * size, spot, color)
		p.Shape = Enum.PartType.Cylinder
		for _, side in { -1, 1 } do
			ball(parent, "ScreenCloud", 2.4 * size, spot * Vector3.new(side * bar[3] / 2 * size, 0, 0), color)
		end
	end
end

-- A wave curling over, with foam fingers at its tip. It curls towards +X of `at`.
local function curl(parent: Instance, at: CFrame, size: number)
	for i = 0, 6 do
		local a = math.pi - i * 0.5 -- up one side and over the top
		local thick = (1.5 - i * 0.15) * size
		local spot = at * CFrame.new(math.cos(a) * 2.3 * size, math.sin(a) * 2.8 * size + 0.3, 0) * CFrame.Angles(0, 0, a)
		deco(parent, "Wave", Vector3.new(thick, 1.75 * size, 1.9 * size), spot, if i % 2 == 0 then INDIGO else AZURE)
		deco(parent, "WaveFoam", Vector3.new(0.35, 1.8 * size, 2 * size), spot * CFrame.new(thick / 2, 0, 0), FOAM)
	end
	for i = -1, 1 do
		ball(parent, "WaveFoam", 0.8 * size, at * Vector3.new((2.5 - math.abs(i) * 0.3) * size, 0.9 * size, i * 0.8 * size), FOAM)
		ball(parent, "WaveFoam", 0.5 * size, at * Vector3.new(1.8 * size, (0.5 + i * 0.3) * size, i * 0.6 * size), FOAM)
	end
end

-- Four drops from a snowy peak down to a pool in the field. `frame` stands where the field ends and looks into it.
local function waterfall(nature: Instance, frame: CFrame, kind: number)
	local model = Instance.new("Model")
	model.Name = "Waterfall"
	local low, high = FALL_STEPS[1] + 1.8, FALL_STEPS[2] + 1.8

	-- the peak it springs from
	local stone = Color3.fromRGB(112, 122, 128)
	for i, block in { { 84, 126, 44, 90 }, { 60, 170, 44, 120 }, { 40, 206, 36, 132 }, { 20, 232, 24, 140 } } do
		local at = frame * CFrame.new(if i > 2 then (i - 2) * 3 else 0, block[2] / 2 - 2, block[4] + block[3] / 2)
		deco(model, "Mountain", Vector3.new(block[1], block[2], block[3]), at, shade(stone, 0.86 + i * 0.07), if i == 4 then M.Snow else M.Rock).CastShadow = false
		deco(model, "Mountain", Vector3.new(block[1] + 1.5, if i == 1 then 3 else 7, block[3] + 1.5), at * CFrame.new(0, block[2] / 2 - 1, 0), if i == 1 then GREENS[3] else Color3.fromRGB(240, 246, 250), if i == 1 then M.LeafyGrass else M.Snow)
		for _, side in { -1, 1 } do -- leaning shoulders
			deco(model, "Mountain", Vector3.new(20, block[2] * 0.72, block[3] * 0.7), at * CFrame.new(side * block[1] * 0.46, -block[2] * 0.14, -4) * CFrame.Angles(0, side * 0.4, side * 0.09), shade(stone, 0.8 + i * 0.07), M.Rock)
		end
	end

	for _, drop in { { 117.5, 173, 128, 7 }, { 87.5, 128, high, 10 }, { 46, high, low, 14 }, { 4, low, 0.4, 19 } } do
		cascade(model, frame * CFrame.new(0, drop[2], drop[1]), drop[4], drop[2] - drop[3])
	end
	for _, run in { { 88, 117, 128, 10 }, { 46.5, 87, high, 14 }, { 4.5, 45.5, low, 19 } } do -- the streams between the drops
		local long, middle = run[2] - run[1], (run[1] + run[2]) / 2
		deco(model, "Stream", Vector3.new(run[4], 0.8, long), frame * CFrame.new(0, run[3] + 0.2, middle), AZURE)
		for i = -1, 1 do
			deco(model, "StreamBand", Vector3.new(0.9, 0.2, long * 0.8), frame * CFrame.new(i * run[4] * 0.3, run[3] + 0.65, middle + i * 2), if i == 0 then FOAM else PALE)
		end
	end
	for _, side in { -1, 1 } do -- pines and blossom on the steps
		for _, spot in { { 17, 18, low }, { 20, 62, high }, { 27, 102, 128 } } do
			local at = frame * Vector3.new(side * (spot[1] + random:NextNumber(0, 5)), spot[3] - 0.8, spot[2])
			pine(model, at.X, at.Z, random:NextNumber(1.5, 2.3), at.Y)
		end
		screenCloud(model, frame * CFrame.new(side * 41, 56 + side * 8, 38), 1.5)
		screenCloud(model, frame * CFrame.new(-side * 46, 108 + side * 13, 78), 2)
	end

	-- the pool, with great curling waves where the water lands
	local r = 15
	local pool = frame * CFrame.new(0, 0, -11)
	workspace.Terrain:FillCylinder(CFrame.new(pool.X, -4, pool.Z), 8, r + 3, M.Ground)
	disc(model, "PondBank", r + 2.4, 0.16, pool.X, pool.Z, Color3.fromRGB(196, 186, 164), M.Pebble)
	disc(model, "PondBed", r, 0.24, pool.X, pool.Z, Color3.fromRGB(26, 74, 112), M.Slate)
	local water = disc(model, "Water", r, 0.56, pool.X, pool.Z, Color3.fromRGB(66, 150, 190), M.Glass)
	water.Transparency = 0.5
	water.CanCollide = false
	water.CastShadow = false
	for i = 1, 4 do
		koi(model, Vector3.new(pool.X, 0.66 + i * 0.03, pool.Z), r * (0.3 + i * 0.1), kind + i)
	end
	lilies(model, pool.X, pool.Z, 0.58, r, 5)
	for i = 1, 3 do -- rings spreading over the pool
		for k = -3, 3 do
			local a = k * 0.34
			deco(model, "PoolRing", Vector3.new((3.5 + i * 3.6) * 0.3, 0.08, 0.4), frame * CFrame.new(0, 0.6, 0.5) * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, -3.5 - i * 3.6), if i % 2 == 0 then PALE else FOAM)
		end
	end
	for _, side in { -1, 1 } do
		curl(model, frame * CFrame.new(side * 10.5, 0, -2.5) * CFrame.Angles(0, if side > 0 then math.pi else 0, 0), 1.35)
		curl(model, frame * CFrame.new(side * 6.4, 0, -4.6) * CFrame.Angles(0, if side > 0 then math.pi - 0.3 else 0.3, 0), 0.85)
	end
	for i = 1, 34 do
		local a = i / 34 * math.pi * 2
		local spot = CFrame.new(math.cos(a) * (r + 0.6), 0.4, math.sin(a) * (r + 0.6))
		if spot.Z < 9 and not (math.abs(spot.X) > 11 and math.abs(spot.Z + 5) < 3.4) then -- open at the falls and the bridge
			local size = random:NextNumber(2, 3.6)
			deco(model, "PondStone", Vector3.new(size, size * 0.65, size * 0.85), pool * spot * CFrame.Angles(0.15, i * 1.3, 0.1), shade(STONE, random:NextNumber(0.72, 1.05)), M.Slate)
		end
	end
	bridge(model, pool * CFrame.new(0, 0, -5) * CFrame.Angles(0, math.pi / 2, 0), 16, 4.4)
	for _, side in { -1, 1 } do
		local lamp = pool * Vector3.new(side * 20, 0, -9)
		lantern(model, lamp.X, lamp.Z)
		local blossom = pool * Vector3.new(side * 23, 0, 2)
		tree(model, blossom.X, blossom.Z, 1.5, true)
		local green = pool * Vector3.new(side * 17.5, 0, -14)
		bush(model, green.X, green.Z)
	end
	local stand = pool * Vector3.new(if kind % 2 == 0 then 18.5 else -18.5, 0, 8)
	bamboo(model, stand.X, stand.Z)

	local mist = deco(model, "FallMist", Vector3.new(18, 1, 3), frame * CFrame.new(0, 1.5, -1), FOAM)
	mist.Transparency = 1
	local spray = Instance.new("ParticleEmitter")
	spray.Texture = "rbxasset://textures/particles/smoke_main.dds"
	spray.Color = ColorSequence.new(FOAM)
	spray.Transparency = NumberSequence.new(0.8, 1)
	spray.Size = NumberSequence.new(4, 10)
	spray.Lifetime = NumberRange.new(2, 3.5)
	spray.Speed = NumberRange.new(2, 5)
	spray.SpreadAngle = Vector2.new(30, 30)
	spray.Rate = 7
	spray.Parent = mist
	model.Parent = nature
end

-- The edge of the field: two rows of cliffs all the way around, each piece wider than its share so no gap is left,
-- then two rows of mountains behind them. Players can't get through the cliffs, nor the unseen wall just in front.
local function valley(map: Instance, nature: Instance)
	local edge = Config.EDGE_DISTANCE
	local walls = 48
	for i = 1, walls do
		local thick = 16
		local cf = CFrame.Angles(0, i / walls * math.pi * 2, 0) * CFrame.new(0, 250, -edge - thick / 2)
		local unseen = part(map, "Edge", Vector3.new(2 * (edge + thick) * math.tan(math.pi / walls) + 2, 600, thick), cf, Color3.new(1, 1, 1))
		unseen.Transparency = 1
		unseen.CanQuery = false
		unseen.CastShadow = false
	end
	local count = 60
	local rock = Color3.fromRGB(138, 134, 124)
	for row = 0, 1 do
		for i = 1, count do
			local turn = CFrame.Angles(0, (i + row / 2) / count * math.pi * 2, 0)
			local plain = false -- a flat face of a known height, for a waterfall to come down
			for lane = 1, Config.MAX_PLAYERS do
				local x, z = Config.place(lane + 0.5, 1, 0)
				plain = plain or turn.LookVector:Dot(Vector3.new(x, 0, z)) > math.cos(math.rad(4.7))
			end
			local out = edge + 5 + row * 42 + (if plain then 2 else random:NextNumber(0, 4))
			local height = if plain then FALL_STEPS[row + 1] elseif row == 0 then random:NextNumber(20, 36) else random:NextNumber(50, 84)
			local deep = 66
			local width = 2 * (out + deep) * math.tan(math.pi / count) + 6
			local frame = turn * CFrame.new(0, 0, -out - deep / 2) * CFrame.Angles(0, if plain then 0 else random:NextNumber(-0.05, 0.05), 0)
			local color = shade(rock, random:NextNumber(0.84, 1.08))
			local face = part(nature, "Cliff", Vector3.new(width, height + 6, deep), frame * CFrame.new(0, height / 2 - 3, 0), color, M.Rock)
			face.CastShadow = false
			deco(nature, "CliffTop", Vector3.new(width + 1, 2.4, deep + 2), frame * CFrame.new(0, height + 0.6, 0), shade(GREENS[i % #GREENS + 1], random:NextNumber(0.85, 1)), M.LeafyGrass)
			-- buttresses, leaning boulders and bands of other stone break up the face
			for _ = 1, if plain then 0 elseif row == 0 then 5 else 3 do
				local tall = height * random:NextNumber(0.3, 0.92)
				local size = Vector3.new(random:NextNumber(9, 21), tall + 8, random:NextNumber(7, 9))
				local at = CFrame.new(random:NextNumber(-0.5, 0.5) * width, tall / 2 - 5, deep / 2 - 0.5)
				local lean = CFrame.Angles(random:NextNumber(-0.14, -0.03), random:NextNumber(-0.3, 0.3), random:NextNumber(-0.16, 0.16))
				deco(nature, "CliffLedge", size, frame * at * lean, shade(color, random:NextNumber(0.84, 1.14)), M.Rock)
			end
			for _, up in { 0.34, 0.68 } do
				deco(nature, "CliffBand", Vector3.new(width, height * 0.07, 2), frame * CFrame.new(0, height * up, deep / 2) * CFrame.Angles(0, 0, random:NextNumber(-0.04, 0.04)), shade(color, 0.82), M.Slate)
			end
			if row == 0 and not plain then
				for _ = 1, 2 do -- pines along the top
					local spot = frame * Vector3.new(random:NextNumber(-0.45, 0.45) * width, height + 1, deep / 2 - random:NextNumber(6, 24))
					pine(nature, spot.X, spot.Z, random:NextNumber(1.3, 2.3), spot.Y)
				end
			end
		end
	end
	for lane = 1, Config.MAX_PLAYERS do
		local x, z = Config.place(lane + 0.5, edge, 0)
		waterfall(nature, CFrame.lookAt(Vector3.new(x, 0, z), Vector3.zero), lane)
	end
	-- The foot of a mountain reaches about as far out as it is high
	for i = 1, 40 do
		local angle, height = i / 40 * math.pi * 2, random:NextNumber(110, 200)
		local out = edge + 42 + height
		mountain(nature, math.cos(angle) * out, math.sin(angle) * out, height)
	end
	for i = 1, 26 do
		local angle, height = (i + 0.5) / 26 * math.pi * 2, random:NextNumber(200, 270)
		local out = edge + 130 + height
		mountain(nature, math.cos(angle) * out, math.sin(angle) * out, height)
	end
end

---------------------------------------------------------------- roads

-- One stretch of road along -Z of `frame`, with curbs, worn paving stones and cart tracks.
local function dressRoad(parent: Instance, frame: CFrame, width: number, length: number, top: number)
	for _, side in { -1, 1 } do
		deco(parent, "CartTrack", Vector3.new(1, 0.1, length), frame * CFrame.new(side * width * 0.17, top, 0), shade(ROAD, 0.8), M.Ground)
		local along = -length / 2
		while along < length / 2 - 1 do
			local stone = math.min(random:NextNumber(5, 8.5), length / 2 - along)
			local size = Vector3.new(random:NextNumber(1.1, 1.7), random:NextNumber(0.7, 1.05), stone - 0.3)
			deco(parent, "Curb", size, frame * CFrame.new(side * width / 2, top, along + stone / 2) * CFrame.Angles(0, random:NextNumber(-0.05, 0.05), 0), shade(STONE, random:NextNumber(0.78, 1.05)), M.Slate)
			along += stone
		end
	end
	for _ = 1, math.floor(length / 4) do
		local size = Vector3.new(random:NextNumber(1.8, 3.8), 0.16, random:NextNumber(1.6, 3.2))
		local spot = CFrame.new(random:NextNumber(-0.4, 0.4) * width, top + random:NextNumber(-0.01, 0.06), random:NextNumber(-0.5, 0.5) * (length - 3))
		deco(parent, "PavingStone", size, frame * spot * CFrame.Angles(0, random:NextNumber(-0.5, 0.5), 0), shade(Color3.fromRGB(186, 174, 150), random:NextNumber(0.84, 1.1)), M.Slate)
	end
end

---------------------------------------------------------------- places

local function wall(parent: Instance, frame: CFrame, length: number, color: Color3)
	part(parent, "Wall", Vector3.new(2.4, 7, length), frame * CFrame.new(0, 5.5, 0), PAPER, M.Plaster)
	part(parent, "WallFoot", Vector3.new(3.6, 2.4, length), frame * CFrame.new(0, 1.2, 0), DARK_STONE, M.Brick)
	deco(parent, "WallBeam", Vector3.new(2.8, 0.5, length), frame * CFrame.new(0, 7.6, 0), DARK_WOOD, M.Wood)
	part(parent, "WallRoof", Vector3.new(6, 0.8, length + 1), frame * CFrame.new(0, 9.3, 0), color, M.ClayRoofTiles)
	deco(parent, "WallRoof", Vector3.new(4, 0.8, length + 1), frame * CFrame.new(0, 9.9, 0), shade(color, 0.88), M.ClayRoofTiles)
	deco(parent, "WallRidge", Vector3.new(1.3, 1, length + 1.6), frame * CFrame.new(0, 10.5, 0), shade(color, 0.62), M.ClayRoofTiles)
	local posts = math.max(1, math.floor(length / 12))
	for i = 0, posts do
		local along = (i / posts - 0.5) * (length - 1)
		deco(parent, "WallPost", Vector3.new(3, 8.8, 1), frame * CFrame.new(0, 4.5, along), DARK_WOOD, M.Wood)
	end
	for i = 0, math.floor(length / 4) do
		deco(parent, "WallTile", Vector3.new(6.3, 0.4, 0.5), frame * CFrame.new(0, 9.7, (i / math.floor(length / 4) - 0.5) * length), shade(color, 0.7))
	end
end

-- A pole with an arm for a flag to hang from. Returns where the flag goes, for World.raise.
local function flagPole(parent: Instance, frame: CFrame, height: number, scale: number): any
	column(parent, "FlagStep", 5 * scale, 0.9, frame * CFrame.new(0, World.GROUND, 0), DARK_STONE, M.Slate)
	column(parent, "FlagPole", 0.8 * scale, height, frame, DARK_WOOD, M.Wood)
	ball(parent, "FlagTop", 1.5 * scale, frame * Vector3.new(0, height + 0.4, 0), GOLD, M.Metal)
	deco(parent, "FlagArm", Vector3.new(10, 0.4, 0.4) * scale, frame * CFrame.new(5 * scale, height - 1, 0), DARK_WOOD, M.Wood)
	local top = height - 1.4 - 6 * scale
	return { frame = frame * CFrame.new(5.2 * scale, top, 0), scale = scale, drop = top - 8.5 * scale - 0.6 }
end

-- Takes down whatever a place is flying and puts up this city's flag (0 is unclaimed).
-- `hoist` sends it up the pole; otherwise it is simply swapped.
function World.fly(view: any, lane: number, crowned: boolean, hoist: boolean)
	for _, old in view.flying or {} do
		old:Destroy()
	end
	view.flying = {}
	for i, spot in view.flags do
		view.flying[i] = Flags.build(view.model, spot.frame, lane, spot.scale, if hoist then spot.drop else 0, crowned)
	end
end

local CLOTH = Color3.fromRGB(44, 28, 64)
local CLOAK = Color3.fromRGB(92, 66, 128)
local VIOLET = Color3.fromRGB(112, 52, 168)
local GLOW = Color3.fromRGB(190, 110, 255)

local BONE = Color3.fromRGB(236, 226, 204)
local BLOOD = Color3.fromRGB(150, 34, 40)

-- A sheathed katana lying along X.
local function katana(parent: Instance, cf: CFrame, length: number, sheath: Color3)
	deco(parent, "Sheath", Vector3.new(length, 0.3, 0.2), cf, sheath)
	deco(parent, "KatanaGuard", Vector3.new(0.14, 0.62, 0.5), cf * CFrame.new(length / 2 + 0.05, 0, 0), GOLD, M.Metal)
	deco(parent, "KatanaGrip", Vector3.new(length * 0.34, 0.26, 0.22), cf * CFrame.new(length * 0.67 + 0.1, 0, 0), BLOOD, M.Fabric)
end

-- A mask to hang up, facing -Z: a horned red oni or a white fox.
local function mask(parent: Instance, cf: CFrame, fox: boolean)
	local color = if fox then BONE else BLOOD
	deco(parent, "MaskFace", Vector3.new(1.3, 1.1, 0.35), cf, color)
	deco(parent, "MaskJaw", Vector3.new(if fox then 0.6 else 1, 0.5, 0.5), cf * CFrame.new(0, -0.7, -0.08), color)
	for _, side in { -1, 1 } do
		deco(parent, "MaskHorn", Vector3.new(0.3, 0.75, 0.25), cf * CFrame.new(side * 0.48, 0.8, 0) * CFrame.Angles(0, 0, side * (if fox then 0.15 else -0.4)), if fox then BONE else GOLD)
		deco(parent, "MaskEye", Vector3.new(0.36, 0.15, 0.1), cf * CFrame.new(side * 0.32, 0.12, -0.2) * CFrame.Angles(0, 0, side * 0.35), Color3.fromRGB(20, 14, 20))
		if not fox then
			deco(parent, "MaskTooth", Vector3.new(0.14, 0.36, 0.12), cf * CFrame.new(side * 0.32, -0.55, -0.38), BONE)
		end
	end
	if fox then
		deco(parent, "MaskTooth", Vector3.new(0.24, 0.3, 0.1), cf * CFrame.new(0, 0.4, -0.2) * CFrame.Angles(0, 0, math.pi / 4), BLOOD)
	end
end

-- The Black Market stall. It stands empty until World.dealer puts someone behind the counter. -Z is the front.
local function stall(city: Instance, frame: CFrame): any
	local model = Instance.new("Model")
	model.Name = "Stall"
	local at = frame * CFrame.new(0, World.GROUND, 0)
	deco(model, "Mat", Vector3.new(14, 0.2, 11), at * CFrame.new(0, 0.1, 0), shade(CLOTH, 0.8), M.Fabric)
	deco(model, "MatTrim", Vector3.new(14, 0.24, 0.5), at * CFrame.new(0, 0.1, -5.2), GOLD, M.Fabric)
	for _, side in { -1, 1 } do
		part(model, "StallPost", Vector3.new(0.7, 10, 0.7), at * CFrame.new(side * 6.3, 5, -3.6), DARK_WOOD, M.Wood)
		part(model, "StallPost", Vector3.new(0.7, 11.6, 0.7), at * CFrame.new(side * 6.3, 5.8, 4.4), DARK_WOOD, M.Wood)
		deco(model, "StallSide", Vector3.new(0.25, 7.6, 7.4), at * CFrame.new(side * 6.3, 4.6, 0.4), CLOTH, M.Fabric)
	end
	deco(model, "StallBack", Vector3.new(12.4, 11.2, 0.3), at * CFrame.new(0, 5.8, 4.4), shade(CLOTH, 0.7), M.Fabric)
	deco(model, "BackMoon", Vector3.new(0.3, 4.4, 4.4), at * CFrame.new(0, 7.2, 4.2) * CFrame.Angles(0, math.pi / 2, 0), VIOLET).Shape = Enum.PartType.Cylinder
	for i = 0, 6 do -- striped awning, sloping down to the front
		local stripe = at * CFrame.new(-6.3 + i * 2.1, 10.7, 0) * CFrame.Angles(-0.19, 0, 0)
		local color = if i % 2 == 0 then VIOLET else shade(CLOTH, 0.7)
		deco(model, "Awning", Vector3.new(2.1, 0.3, 11.4), stripe, color, M.Fabric)
		deco(model, "AwningEdge", Vector3.new(2.1, if i % 2 == 0 then 1.5 else 1, 0.2), stripe * CFrame.new(0, -0.5, -5.7) * CFrame.Angles(0.19, 0, 0), color, M.Fabric)
	end

	local counter = part(model, "Counter", Vector3.new(11.6, 3, 2.4), at * CFrame.new(0, 1.5, -2.6), DARK_WOOD, M.WoodPlanks)
	model.PrimaryPart = counter
	deco(model, "CounterTop", Vector3.new(12.4, 0.35, 3), at * CFrame.new(0, 3.15, -2.6), shade(DARK_WOOD, 1.4), M.Wood)
	deco(model, "CounterCloth", Vector3.new(4.6, 2.3, 0.15), at * CFrame.new(0, 2.1, -4.15), VIOLET, M.Fabric)
	deco(model, "CounterMark", Vector3.new(1.2, 1.2, 0.2), at * CFrame.new(0, 2.2, -4.2) * CFrame.Angles(0, 0, math.pi / 4), GOLD, M.Metal)
	local WORN = shade(DARK_WOOD, 1.35)
	-- rug
	for i = -2, 2 do
		deco(model, "RugMark", Vector3.new(0.8, 0.26, 0.8), at * CFrame.new(i * 2.6, 0.1, -4.65) * CFrame.Angles(0, math.pi / 4, 0), VIOLET, M.Fabric)
	end
	-- frame: beams, braces, stone feet and gold caps
	beam(model, "StallBeam", at, Vector3.new(-7, 9.3, -3.6), Vector3.new(7, 9.3, -3.6), 0.6, 0.6, DARK_WOOD, M.Wood)
	for _, side in { -1, 1 } do
		beam(model, "StallBeam", at, Vector3.new(side * 6.3, 9.2, -4.4), Vector3.new(side * 6.3, 10.7, 4.8), 0.5, 0.5, DARK_WOOD, M.Wood)
		beam(model, "StallBrace", at, Vector3.new(side * 6.2, 7.4, -3.6), Vector3.new(side * 4.4, 9.2, -3.6), 0.4, 0.4, WORN, M.Wood)
		deco(model, "PostFoot", Vector3.new(1.3, 0.8, 1.3), at * CFrame.new(side * 6.3, 0.4, -3.6), DARK_STONE, M.Slate)
		deco(model, "PostBand", Vector3.new(0.85, 0.3, 0.85), at * CFrame.new(side * 6.3, 6.9, -3.6), GOLD, M.Metal)
		ball(model, "BeamCap", 0.85, at * Vector3.new(side * 7.1, 9.3, -3.6), GOLD, M.Metal)
	end
	-- awning trim and tassels
	for i = 0, 7 do
		local edge = at * CFrame.new(-7.35 + i * 2.1, 10.7, 0) * CFrame.Angles(-0.19, 0, 0) * CFrame.new(0, -0.5, -5.75)
		column(model, "Tassel", 0.26, 0.9, edge * CFrame.Angles(0.19, 0, 0) * CFrame.new(0, -1.2, 0), GOLD, M.Fabric)
		ball(model, "TasselTop", 0.42, edge * Vector3.new(0, -0.25, 0), GOLD, M.Metal)
	end
	deco(model, "AwningTrim", Vector3.new(14.9, 0.22, 0.28), at * CFrame.new(0, 10.7, 0) * CFrame.Angles(-0.19, 0, 0) * CFrame.new(0, 0.12, -5.7), GOLD, M.Fabric)
	-- a hanging board with a crescent moon and an eye
	local board = at * CFrame.new(0, 10.45, -6.1)
	deco(model, "SignBoard", Vector3.new(5.6, 1.9, 0.3), board, DARK_WOOD, M.Wood)
	for _, side in { -1, 1 } do
		deco(model, "SignRim", Vector3.new(5.9, 0.22, 0.42), board * CFrame.new(0, side * 0.95, 0), GOLD, M.Metal)
		deco(model, "SignRim", Vector3.new(0.22, 1.9, 0.42), board * CFrame.new(side * 2.85, 0, 0), GOLD, M.Metal)
		deco(model, "SignLid", Vector3.new(1.7, 0.26, 0.1), board * CFrame.new(side * 0.6, 0.32, -0.18) * CFrame.Angles(0, 0, side * -0.45), GOLD, M.Metal)
		deco(model, "SignLid", Vector3.new(1.7, 0.26, 0.1), board * CFrame.new(side * 0.6, -0.32, -0.18) * CFrame.Angles(0, 0, side * 0.45), GOLD, M.Metal)
		deco(model, "SignStar", Vector3.new(0.45, 0.45, 0.1), board * CFrame.new(side * 2.1, 0, -0.18) * CFrame.Angles(0, 0, math.pi / 4), GOLD, M.Metal)
	end
	deco(model, "SignEye", Vector3.new(0.14, 0.75, 0.75), board * CFrame.new(0, 0, -0.2) * CFrame.Angles(0, math.pi / 2, 0), VIOLET).Shape = Enum.PartType.Cylinder
	-- counter: planks, iron corners, a fringe on the cloth
	for i = -2, 2 do
		deco(model, "CounterPlank", Vector3.new(0.12, 2.7, 0.1), at * CFrame.new(i * 2.3 + (if i == 0 then 0 else 0.1), 1.5, -3.82), shade(DARK_WOOD, 0.6))
	end
	for _, side in { -1, 1 } do
		deco(model, "CounterIron", Vector3.new(0.5, 3, 2.6), at * CFrame.new(side * 5.65, 1.5, -2.6), IRON, M.Metal)
		for _, y in { 0.5, 2.5 } do
			ball(model, "Rivet", 0.3, at * Vector3.new(side * 5.65, y, -3.92), GOLD, M.Metal)
		end
	end
	deco(model, "CounterFoot", Vector3.new(12, 0.5, 2.8), at * CFrame.new(0, 0.3, -2.6), shade(DARK_WOOD, 0.7), M.Wood)
	for i = -4, 4 do
		deco(model, "Fringe", Vector3.new(0.2, 0.5, 0.1), at * CFrame.new(i * 0.53, 0.75, -4.15), GOLD, M.Fabric)
	end
	-- shelves of odd things either side of where the dealer stands
	local jars = { Color3.fromRGB(90, 150, 90), Color3.fromRGB(150, 80, 60), Color3.fromRGB(70, 110, 160), Color3.fromRGB(160, 130, 60) }
	for _, side in { -1, 1 } do
		for row = 0, 1 do
			local shelf = at * CFrame.new(side * 4.3, 4.6 + row * 2.1, 3.5)
			deco(model, "Shelf", Vector3.new(3.4, 0.22, 1.3), shelf, WORN, M.Wood)
			for i = -1, 1 do
				local spot = shelf * CFrame.new(i * 1.05, 0.11, -0.1)
				if (row + i) % 2 == 0 then
					column(model, "Jar", 0.75, 0.95, spot, jars[(row * 2 + i + side + 8) % 4 + 1], M.Glass)
					column(model, "JarLid", 0.82, 0.2, spot * CFrame.new(0, 0.95, 0), DARK_WOOD, M.Wood)
				else
					deco(model, "Book", Vector3.new(0.3, 1.1, 0.8), spot * CFrame.new(-0.2, 0.55, 0), BLOOD, M.Fabric)
					deco(model, "Book", Vector3.new(0.26, 0.95, 0.8), spot * CFrame.new(0.1, 0.48, 0), jars[3], M.Fabric)
					deco(model, "Book", Vector3.new(0.24, 1.05, 0.8), spot * CFrame.new(0.42, 0.52, 0) * CFrame.Angles(0, 0, 0.2), GOLD, M.Fabric)
				end
			end
		end
		-- paper charms hanging from the front beam
		for i = 0, 1 do
			local charm = at * CFrame.new(side * (1.3 + i * 1.5), 8.3 - i * 0.2, -3.7)
			deco(model, "Charm", Vector3.new(0.6, 1.5, 0.06), charm, PAPER)
			deco(model, "CharmInk", Vector3.new(0.3, 0.3, 0.1), charm * CFrame.new(0, 0.42, 0) * CFrame.Angles(0, 0, math.pi / 4), BLOOD)
			for line = 0, 2 do -- three brush strokes, zigzagging down
				deco(model, "CharmInk", Vector3.new(0.4, 0.11, 0.1), charm * CFrame.new(0, 0.05 - line * 0.24, 0) * CFrame.Angles(0, 0, if line % 2 == 0 then 0.5 else -0.5), BLOOD)
			end
		end
		-- a mask on each front post
		mask(model, at * CFrame.new(side * 6.3, 5.4, -4.15), side == 1)
	end
	-- blades on the outside of the stall, and a rack of rolled carpets
	for i = 0, 1 do
		katana(model, at * CFrame.new(6.55, 4.6 + i * 1.3, 0.2) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(0, 0, 0.12), 3.8, if i == 0 then Color3.fromRGB(30, 26, 40) else VIOLET)
	end
	for i = 0, 2 do
		local carpet = at * CFrame.new(-7.1 - (i % 2) * 0.1, 0, 3.6 - i * 0.85)
		column(model, "Carpet", 0.8, 4.4 - i * 0.5, carpet * CFrame.Angles(0, 0, -0.08), ({ BLOOD, VIOLET, jars[3] })[i + 1], M.Fabric)
	end
	crate(model, at * CFrame.new(-8.4, 0, 0) * CFrame.Angles(0, 0.2, 0), 2.6)
	barrel(model, at * CFrame.new(8.2, 0, 2))

	local top = at * Vector3.new(0, 15, -2)
	sign(model, top.X, top.Y, top.Z, 15, 170).Text = "Black Market"
	model.Parent = city
	return { frame = at, counter = counter }
end

-- The hooded dealer, with their wares and lights. Everything here goes when they do.
function World.dealer(view: any): Model
	local model = Instance.new("Model")
	model.Name = "Dealer"
	local at: CFrame = view.stall.frame
	local body = at * CFrame.new(0, 0.5, 1.2)
	local figure = Instance.new("Model") -- just the person, so they can float without their wares
	figure.Name = "Figure"
	local DEEP = shade(CLOAK, 0.6)
	local robe = column(figure, "Robe", 3.2, 1.7, body, CLOAK, M.Fabric)
	figure.PrimaryPart = robe
	column(figure, "Robe", 2.7, 3.2, body, CLOAK, M.Fabric)
	column(figure, "Robe", 2.3, 4.7, body, CLOAK, M.Fabric)
	for i = 0, 9 do -- heavy folds all round, with a ragged hem
		local fold = body * CFrame.Angles(0, i / 10 * math.pi * 2, 0)
		deco(figure, "Fold", Vector3.new(0.6, 4.4, 0.35), fold * CFrame.new(0, 2.2, -1.38) * CFrame.Angles(0.1, 0, 0), if i % 2 == 0 then DEEP else shade(CLOAK, 1.15), M.Fabric)
		deco(figure, "Tatter", Vector3.new(0.7, 0.8 + i % 3 * 0.3, 0.2), fold * CFrame.new(0.3, 0.1 - i % 3 * 0.1, -1.6) * CFrame.Angles(0, 0, 0.15), DEEP, M.Fabric)
	end

	-- an open mantle over the shoulders, edged in gold
	for _, side in { -1, 1 } do
		deco(figure, "Mantle", Vector3.new(1.9, 0.5, 2.3), body * CFrame.new(side * 1.05, 4.75, 0) * CFrame.Angles(0, 0, side * -0.3), DEEP, M.Fabric)
		deco(figure, "Mantle", Vector3.new(0.4, 1.9, 2.2), body * CFrame.new(side * 1.95, 3.75, 0) * CFrame.Angles(0, 0, side * 0.12), DEEP, M.Fabric)
		deco(figure, "MantleTrim", Vector3.new(0.5, 0.2, 2.3), body * CFrame.new(side * 2.07, 2.8, 0), GOLD, M.Fabric)
		deco(figure, "Lapel", Vector3.new(0.35, 2.2, 0.2), body * CFrame.new(side * 0.55, 3.7, -1.5) * CFrame.Angles(0.06, 0, side * 0.32), GOLD, M.Fabric)
		ball(figure, "Clasp", 0.55, body * Vector3.new(side * 1.2, 4.85, -1.15), GOLD, M.Metal)
		-- sleeves folded towards the counter, with gold cuffs and dark gloves
		beam(figure, "Sleeve", body, Vector3.new(side * 1.7, 4.2, -0.2), Vector3.new(side * 1.1, 3.35, -2), 1.1, 1.1, shade(CLOAK, 1.2), M.Fabric)
		beam(figure, "Cuff", body, Vector3.new(side * 1.13, 3.4, -1.9), Vector3.new(side * 1.05, 3.28, -2.15), 1.2, 1.2, DEEP, M.Fabric)
		beam(figure, "CuffTrim", body, Vector3.new(side * 1.06, 3.29, -2.13), Vector3.new(side * 1.05, 3.27, -2.2), 1.26, 1.26, GOLD, M.Fabric)
		ball(figure, "Glove", 0.95, body * Vector3.new(side * 0.95, 3.2, -2.35), Color3.fromRGB(28, 22, 36))
	end
	beam(figure, "Chain", body, Vector3.new(-1.1, 4.8, -1.3), Vector3.new(0, 4, -1.62), 0.12, 0.12, GOLD, M.Metal)
	beam(figure, "Chain", body, Vector3.new(1.1, 4.8, -1.3), Vector3.new(0, 4, -1.62), 0.12, 0.12, GOLD, M.Metal)
	deco(figure, "AmuletRim", Vector3.new(0.75, 0.75, 0.16), body * CFrame.new(0, 3.9, -1.66) * CFrame.Angles(0, 0, math.pi / 4), GOLD, M.Metal)
	ball(figure, "Amulet", 0.5, body * Vector3.new(0, 3.9, -1.72), GLOW, M.Neon)

	-- scarf, with two long ends trailing behind
	deco(figure, "Scarf", Vector3.new(2.3, 0.6, 2.1), body * CFrame.new(0, 5.1, 0), VIOLET, M.Fabric)
	deco(figure, "Scarf", Vector3.new(2, 0.5, 2.3), body * CFrame.new(0, 5.35, -0.05) * CFrame.Angles(0, 0, 0.08), shade(VIOLET, 1.25), M.Fabric)

	-- a deep layered hood with nothing inside but two eyes
	ball(figure, "Hood", 2.9, body * Vector3.new(0, 6.4, 0.15), CLOAK, M.Fabric)
	deco(figure, "HoodPeak", Vector3.new(1.4, 1.4, 1.6), body * CFrame.new(0, 7.3, 0.5) * CFrame.Angles(0.5, 0, math.pi / 4), CLOAK, M.Fabric)
	deco(figure, "HoodTail", Vector3.new(0.8, 0.8, 1.5), body * CFrame.new(0, 7.2, 1.5) * CFrame.Angles(-0.5, 0, math.pi / 4), DEEP, M.Fabric)
	ball(figure, "Shade", 2.25, body * Vector3.new(0, 6.25, -0.48), Color3.fromRGB(8, 6, 12))
	for i = 0, 10 do -- the rim of the hood, a pointed arch of cloth and gold
		local a = (i / 10 - 0.5) * math.pi * 1.5
		local out = 1.24 + math.max(0, 0.25 - math.abs(a) * 0.4)
		local at2 = body * CFrame.new(math.sin(a) * out, 6.3 + math.cos(a) * out, -0.85) * CFrame.Angles(0, 0, -a)
		deco(figure, "HoodRim", Vector3.new(0.68, 0.36, 0.75), at2, DEEP, M.Fabric)
		deco(figure, "HoodTrim", Vector3.new(0.66, 0.12, 0.14), at2 * CFrame.new(0, -0.1, -0.4), GOLD, M.Metal)
	end
	for _, side in { -1, 1 } do
		deco(figure, "Eye", Vector3.new(0.52, 0.2, 0.2), body * CFrame.new(side * 0.42, 6.38, -1.56) * CFrame.Angles(0, 0, side * 0.3), GLOW, M.Neon)
		ball(figure, "EyeCore", 0.16, body * Vector3.new(side * 0.4, 6.37, -1.66), Color3.new(1, 1, 1), M.Neon)
		katana(figure, body * CFrame.new(side * 0.3, 4.7, 1.55 + side * 0.15) * CFrame.Angles(0, 0, if side == 1 then 0.9 else math.pi - 0.9), 4, Color3.fromRGB(30, 26, 40))
		deco(figure, "ScarfEnd", Vector3.new(0.7, 2.8, 0.15), body * CFrame.new(side * 0.6, 3.8, 1.9) * CFrame.Angles(0.25, 0, side * 0.15), VIOLET, M.Fabric)
	end
	for _, spot in { Vector3.new(-2.7, 5.6, -0.6), Vector3.new(2.8, 6.1, -0.3), Vector3.new(-2.3, 7.4, 0.2), Vector3.new(2.3, 7.8, 0.3) } do
		local charm = body * CFrame.new(spot) * CFrame.Angles(0, spot.X * 0.12, spot.X * 0.06) -- charms drifting around them
		deco(figure, "DriftCharm", Vector3.new(0.45, 1, 0.06), charm, PAPER)
		for line = 0, 2 do
			deco(figure, "DriftRune", Vector3.new(0.3, 0.09, 0.1), charm * CFrame.new(0, 0.22 - line * 0.2, 0) * CFrame.Angles(0, 0, if line % 2 == 0 then 0.5 else -0.5), GLOW, M.Neon)
		end
	end
	figure:SetAttribute("Parts", #figure:GetChildren())
	figure.Parent = model

	-- wares on the counter
	for i, color in { Color3.fromRGB(255, 200, 60), Color3.fromRGB(90, 220, 255), Color3.fromRGB(255, 80, 80) } do
		local spot = at * CFrame.new(-6.1 + i * 1.3, 3.32, -2.8)
		column(model, "Potion", 0.9, 0.9, spot, color, M.Neon)
		column(model, "PotionNeck", 0.4, 1.4, spot, Color3.fromRGB(220, 220, 235))
		column(model, "Cork", 0.45, 0.3, spot * CFrame.new(0, 1.35, 0), DARK_WOOD, M.Wood)
	end
	for i = 0, 2 do
		local scroll = at * CFrame.new(3.6, 3.65 + (i // 2) * 0.6, -3.1 + (i % 2) * 0.7 + (i // 2) * 0.35)
		deco(model, "Scroll", Vector3.new(2.2, 0.6, 0.6), scroll, PAPER).Shape = Enum.PartType.Cylinder
		deco(model, "ScrollBand", Vector3.new(0.35, 0.66, 0.66), scroll, VIOLET).Shape = Enum.PartType.Cylinder
	end
	-- a crystal ball, a candle and a heap of coins
	column(model, "OrbStand", 1, 0.3, at * CFrame.new(1.9, 3.32, -3.2), GOLD, M.Metal)
	ball(model, "Orb", 1.15, at * Vector3.new(1.9, 4.1, -3.2), GLOW, M.Glass)
	ball(model, "OrbCore", 0.5, at * Vector3.new(1.9, 4.1, -3.2), GLOW, M.Neon)
	column(model, "Candle", 0.4, 0.8, at * CFrame.new(5.3, 3.32, -2.2), BONE)
	ball(model, "CandleFlame", 0.34, at * Vector3.new(5.3, 4.35, -2.2), LIGHT, M.Neon)
	for i = 0, 5 do
		column(model, "Coin", 0.5, 0.12 + i % 3 * 0.12, at * CFrame.new(-1.6 + (i % 3) * 0.42, 3.32, -3.5 + (i // 3) * 0.45), GOLD, M.Metal)
	end
	for _, side in { -1, 1 } do
		ball(model, "DealerLantern", 1.5, at * Vector3.new(side * 4.6, 7.4, -4.4), GLOW, M.Neon)
		for _, y in { 8.1, 6.7 } do
			column(model, "LanternRing", 1, 0.2, at * CFrame.new(side * 4.6, y - 0.1, -4.4), GOLD, M.Metal)
		end
		column(model, "LanternTassel", 0.22, 0.8, at * CFrame.new(side * 4.6, 5.8, -4.4), GOLD, M.Fabric)
		deco(model, "DealerCord", Vector3.new(0.12, 1.6, 0.12), at * CFrame.new(side * 4.6, 8.8, -4.4), DARK_WOOD)
	end
	local light = Instance.new("PointLight")
	light.Color = GLOW
	light.Range = 18
	light.Brightness = 2
	light.Parent = robe

	local prompt = Instance.new("ProximityPrompt")
	prompt.ObjectText = "Hooded Dealer"
	prompt.ActionText = "Trade"
	prompt.MaxActivationDistance = 12
	prompt.RequiresLineOfSight = false
	prompt.Parent = robe
	model.Parent = view.model
	return model
end

-- The Daily Rewards board: a roofed notice board with a tile for each reward. -Z is the front.
local TILE_COLORS = { gold = Color3.fromRGB(206, 138, 30), shard = Color3.fromRGB(122, 62, 200), fighter = Color3.fromRGB(190, 56, 48) }
local function rewardBoard(city: Instance, frame: CFrame, color: Color3): any
	local model = Instance.new("Model")
	model.Name = "RewardBoard"
	local at = frame * CFrame.new(0, World.GROUND, 0)
	part(model, "BoardStep", Vector3.new(15, 0.5, 5), at * CFrame.new(0, 0.25, 0), DARK_STONE, M.Slate)
	for _, side in { -1, 1 } do
		part(model, "BoardPost", Vector3.new(0.9, 11.4, 0.9), at * CFrame.new(side * 6.6, 5.7, 0), DARK_WOOD, M.Wood)
		deco(model, "BoardFoot", Vector3.new(1.5, 1, 1.5), at * CFrame.new(side * 6.6, 1, 0), STONE, M.Slate)
		deco(model, "BoardBand", Vector3.new(1.05, 0.35, 1.05), at * CFrame.new(side * 6.6, 9.9, 0), GOLD, M.Metal)
		paperLantern(model, at * Vector3.new(side * 8, 8.3, 0), LIGHT)
		deco(model, "BoardArm", Vector3.new(2, 0.3, 0.3), at * CFrame.new(side * 7.6, 10.4, 0), DARK_WOOD, M.Wood)
		-- two slopes of roof meeting over the middle, with a gold ridge
		deco(model, "BoardRoof", Vector3.new(16.6, 0.45, 3.2), at * CFrame.new(0, 11.9, side * 1.3) * CFrame.Angles(side * 0.5, 0, 0), color, M.Wood)
		deco(model, "BoardEave", Vector3.new(16.8, 0.3, 0.3), at * CFrame.new(0, 11.05, side * 2.75), GOLD, M.Metal)
		beam(model, "BoardRail", at, Vector3.new(-6.6, if side == 1 then 10.2 else 2, 0), Vector3.new(6.6, if side == 1 then 10.2 else 2, 0), 0.6, 0.6, DARK_WOOD, M.Wood)
	end
	deco(model, "BoardRidge", Vector3.new(17.4, 0.5, 0.7), at * CFrame.new(0, 12.75, 0), GOLD, M.Metal)
	local face = part(model, "BoardFace", Vector3.new(12.4, 7.8, 0.4), at * CFrame.new(0, 6.1, 0), PAPER, M.Wood)
	model.PrimaryPart = face

	local gui = Instance.new("SurfaceGui")
	gui.Name = "Rewards"
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 50
	gui.LightInfluence = 0.3
	gui.MaxDistance = 160
	gui.Parent = face
	local brush = (Enum.Font :: any)[Config.FONT]
	local function words(parent: Instance, name: string, y: number, height: number, ink: Color3): TextLabel
		local label = Instance.new("TextLabel")
		label.Name = name
		label.BackgroundTransparency = 1
		label.Position = UDim2.fromScale(0.03, y)
		label.Size = UDim2.fromScale(0.94, height)
		label.Font = brush
		label.TextScaled = true
		label.TextColor3 = ink
		label.Parent = parent
		return label
	end
	local INK = Color3.fromRGB(56, 30, 24)
	local title = words(gui, "Title", 0.02, 0.15, INK)
	local clock = words(gui, "Clock", 0.87, 0.1, INK)
	local tiles: { any } = {}
	for i, item in Config.Daily do
		local tile = Instance.new("Frame")
		tile.Name = "Tile" .. i
		tile.Position = UDim2.fromScale(0.03 + (i - 1) % 4 * 0.24, 0.19 + (i - 1) // 4 * 0.225)
		tile.Size = UDim2.fromScale(0.22, 0.205)
		tile.BorderSizePixel = 0
		tile.Parent = gui
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 10)
		corner.Parent = tile
		words(tile, "Time", 0.08, 0.38, Color3.new(1, 1, 1)).Text = Config.playTime(i * Config.DAILY_EVERY)
		tiles[i] = {
			frame = tile,
			prize = words(tile, "Prize", 0.5, 0.42, Color3.new(1, 1, 1)),
			color = if item.seconds then TILE_COLORS.gold elseif item.tokens then TILE_COLORS.shard else TILE_COLORS.fighter,
			name = if item.seconds then "Gold" elseif item.tokens then "Shards" else Config.Market[item.kind].name,
		}
	end

	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "DailyPrompt"
	prompt.ObjectText = "Daily Rewards"
	prompt.ActionText = "Look"
	prompt.MaxActivationDistance = 12
	prompt.RequiresLineOfSight = false
	prompt.Parent = face
	model.Parent = city
	return { title = title, clock = clock, tiles = tiles }
end

-- `seconds` is how long the city's player has played today, or nil if nobody lives there. `streak` is their day of the
-- 7-Day Bonus, or 0.
function World.showBoard(board: any, seconds: number?, streak: number)
	board.title.Text = if streak > 0 then "Daily Rewards: Day " .. streak else "Daily Rewards"
	local done = (seconds or 0) // Config.DAILY_EVERY
	local text = if not seconds
		then "Play to fill this board"
		elseif done >= #Config.Daily then "All collected. New rewards tomorrow!"
		else "Next reward in " .. Config.clock((done + 1) * Config.DAILY_EVERY - seconds)
	if board.clock.Text == text then
		return
	end
	board.clock.Text = text
	for i, tile in board.tiles do
		tile.frame.BackgroundColor3 = if i <= done then Color3.fromRGB(64, 150, 84) else tile.color
		tile.prize.Text = if i <= done then "Collected" else tile.name
	end
end

local function buildCity(map: Instance, lane: number): any
	local model = Instance.new("Model")
	model.Name = "City" .. lane
	local color = Config.CityColors[lane]
	local frame = laneFrame(lane, Config.CITY_DISTANCE)
	local ground = World.GROUND

	part(model, "Plaza", Vector3.new(90, 2, 96), frame * CFrame.new(0, ground - 1, 4), Color3.fromRGB(168, 160, 148), M.Cobblestone)
	for _, side in { -1, 1 } do
		deco(model, "PlazaTrim", Vector3.new(2.4, 0.3, 90), frame * CFrame.new(side * 34, ground, 4), DARK_STONE, M.Slate)
		deco(model, "PlazaTrim", Vector3.new(70.4, 0.3, 2.4), frame * CFrame.new(0, ground, 4 + side * 44), DARK_STONE, M.Slate)
	end
	for i = 0, 15 do -- stepping stones from the spawn to the gate
		deco(model, "PathStone", Vector3.new(random:NextNumber(6, 7.6), 0.14, 4.6), frame * CFrame.new(random:NextNumber(-0.5, 0.5), ground + 0.02, -38 + i * 5.2) * CFrame.Angles(0, random:NextNumber(-0.06, 0.06), 0), shade(Color3.fromRGB(206, 198, 180), random:NextNumber(0.9, 1.05)), M.Slate)
	end
	for pad = 1, Config.PADS do
		local x, z = Config.padPosition(lane, pad)
		disc(model, "PadRim", 4.6, ground + 0.12, x, z, color, M.Metal)
		disc(model, "Pad", 4, ground + 0.22, x, z, Color3.fromRGB(58, 54, 64), M.Slate)
		local mark = CFrame.new(x, ground + 0.24, z) * frame.Rotation
		deco(model, "PadMark", Vector3.new(4.6, 0.08, 0.4), mark * CFrame.Angles(0, math.pi / 4, 0), shade(color, 0.75))
		deco(model, "PadMark", Vector3.new(4.6, 0.08, 0.4), mark * CFrame.Angles(0, -math.pi / 4, 0), shade(color, 0.75))
	end

	local sideways = CFrame.Angles(0, math.pi / 2, 0)
	for _, side in { -1, 1 } do
		wall(model, frame * CFrame.new(side * 46, 0, 4), 96, color)
		wall(model, frame * CFrame.new(side * 31.5, 0, -44) * sideways, 27, color)
		wall(model, frame * CFrame.new(side * 35, 0, 52) * sideways, 22, color)
		for i = -1, 1 do
			banner(model, frame * CFrame.new(side * 44.2, 5.4, 4 + i * 24) * CFrame.Angles(0, side * math.pi / 2, 0), 4.2, 5.6, color, lane)
		end
		bonsai(model, frame * CFrame.new(side * 39, ground, -37), if side == 1 then PINKS[2] else GREENS[2])
		bonsai(model, frame * CFrame.new(side * 39, ground, 46), if side == 1 then GREENS[2] else PINKS[2])
		local torch = frame * Vector3.new(side * 20, 0, 34)
		brazier(model, torch.X, torch.Z, 4.5)
	end
	weaponRack(model, frame * CFrame.new(-40, ground, 16) * CFrame.Angles(0, -math.pi / 2, 0))
	weaponRack(model, frame * CFrame.new(-40, ground, -8) * CFrame.Angles(0, -math.pi / 2, 0))
	for i = -1, 1 do
		dummy(model, frame * CFrame.new(39, ground, 14 + i * 7) * CFrame.Angles(0, math.pi / 2, 0))
	end
	crate(model, frame * CFrame.new(40, ground, -12), 3.4)
	crate(model, frame * CFrame.new(39.6, ground, -16.4) * CFrame.Angles(0, 0.3, 0), 2.8)
	crate(model, frame * CFrame.new(40, ground + 3.4, -12.6) * CFrame.Angles(0, 0.5, 0), 2.3)
	barrel(model, frame * CFrame.new(38.6, ground, -21))
	barrel(model, frame * CFrame.new(41.2, ground, -22.4))
	torii(model, frame * CFrame.new(0, 0, -44), 30, color)
	local flags: { any } = {}
	for _, side in { -1, 1 } do -- the city's own flag either side of the gate
		flags[#flags + 1] = flagPole(model, frame * CFrame.new(side * 23, 0, -38) * (if side == -1 then CFrame.Angles(0, math.pi, 0) else CFrame.identity), 32, 1.2)
	end
	pagoda(model, frame * CFrame.new(0, 0, 72), color, 3, 30)

	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "Spawn"
	spawn.Anchored = true
	spawn.Size = Vector3.new(12, 0.4, 12)
	spawn.CFrame = frame * CFrame.new(0, ground + 0.1, 36)
	spawn.Color = color
	spawn.Material = M.Slate
	spawn.Duration = 0
	spawn.Neutral = true
	spawn.Parent = model
	for _, side in { -1, 1 } do
		deco(model, "SpawnEdge", Vector3.new(0.6, 0.3, 12.6), spawn.CFrame * CFrame.new(side * 6, 0.2, 0), GOLD, M.Metal)
		deco(model, "SpawnEdge", Vector3.new(12.6, 0.3, 0.6), spawn.CFrame * CFrame.new(0, 0.2, side * 6), GOLD, M.Metal)
	end

	local top = (frame * CFrame.new(0, 34, -44)).Position
	local label = sign(model, top.X, top.Y, top.Z, 44, 900)
	label.Text = Config.CityNames[lane] .. " City"
	local shop = stall(model, frame * CFrame.new(-37.5, 0, 32) * CFrame.Angles(0, -math.pi / 2, 0))
	local board = rewardBoard(model, frame * CFrame.new(38, 0, 30) * CFrame.Angles(0, math.pi / 2, 0), color)
	model.Parent = map
	local view = { model = model, label = label, spawn = spawn, flags = flags, stall = shop, board = board }
	World.fly(view, lane, false, false)
	return view
end

-- Lines and blocks set into the floor of a round base.
-- Bonus Cities are gold all over, and red under a Blood Moon. Other bases are grey stone.
local function floorPattern(model: Instance, base: any, spokes: number)
	local stone, line, metal = STONE, DARK_STONE, M.Slate
	if base.prize == "shards" then
		stone, line = Color3.fromRGB(126, 34, 36), Color3.fromRGB(52, 12, 16)
	elseif base.kind == "bonus" then
		stone, line, metal = Color3.fromRGB(236, 190, 84), GOLD, M.Metal
	end
	local r = base.radius
	for i = 1, spokes do
		local turn = CFrame.new(base.x, World.GROUND, base.z) * CFrame.Angles(0, (i + 0.5) / spokes * math.pi * 2, 0)
		deco(model, "Spoke", Vector3.new(1.2, 0.1, r * 0.55), turn * CFrame.new(0, 0, -r * 0.65), line, metal)
	end
	local around = math.floor(r * 1.1)
	for i = 1, around do
		local turn = CFrame.new(base.x, World.GROUND, base.z) * CFrame.Angles(0, i / around * math.pi * 2, 0)
		deco(model, "EdgeStone", Vector3.new(r * 5.6 / around, 0.35, 2.2), turn * CFrame.new(0, 0, -r + 0.6), shade(stone, random:NextNumber(0.72, 1)), M.Slate)
		if i % 2 == 0 then
			deco(model, "InnerStone", Vector3.new(r * 3.2 / around, 0.12, 1.4), turn * CFrame.new(0, 0, -r * 0.4), shade(stone, 0.75), M.Slate)
		end
	end
end

local MOONFIRE = Color3.fromRGB(215, 24, 30) -- Blood Moon cities

local function buildBase(map: Instance, base: any): any
	local model = Instance.new("Model")
	model.Name = base.id
	local main = base.kind == "main"
	local ring = disc(model, "Ring", base.radius + 2, World.GROUND - 0.1, base.x, base.z, Config.NEUTRAL_COLOR, M.Neon)
	disc(model, "Floor", base.radius, World.GROUND, base.x, base.z, if main then Color3.fromRGB(190, 180, 158) elseif base.prize == "shards" then Color3.fromRGB(88, 50, 50) elseif base.kind == "bonus" then Color3.fromRGB(224, 200, 138) else STONE, M.Cobblestone)
	floorPattern(model, base, if main then 16 else 8)

	local paint: { BasePart } = { ring }
	local flags: { any } = {} -- where this base flies its owner's flag
	if main then
		disc(model, "InnerRing", 15, World.GROUND + 0.12, 0, 0, GOLD, M.Metal)
		table.insert(paint, disc(model, "Heart", 13, World.GROUND + 0.22, 0, 0, Config.NEUTRAL_COLOR, M.Slate))
		for i = 1, 8 do
			deco(model, "HeartRay", Vector3.new(0.7, 0.12, 9), CFrame.new(0, World.GROUND + 0.24, 0) * CFrame.Angles(0, i / 8 * math.pi * 2, 0) * CFrame.new(0, 0, -7.5), GOLD, M.Metal)
		end
		local crown = Instance.new("Model")
		crown.Name = "Crown"
		local band = deco(crown, "Band", Vector3.new(3, 15, 15), CFrame.new(0, 32, 0) * CFrame.Angles(0, 0, math.pi / 2), GOLD, M.Metal)
		band.Shape = Enum.PartType.Cylinder
		for _, y in { 30.6, 33.4 } do
			column(crown, "Rim", 15.8, 0.6, CFrame.new(0, y - 0.3, 0), shade(GOLD, 0.8), M.Metal)
		end
		for i = 1, 8 do
			local turn = CFrame.Angles(0, i / 8 * math.pi * 2, 0)
			deco(crown, "Point", Vector3.new(2.4, 6, 1.4), turn * CFrame.new(0, 36, 6.8), GOLD, M.Metal)
			ball(crown, "Gem", 2.2, turn * Vector3.new(0, 39.6, 6.8), Config.CityColors[i], M.Neon)
			ball(crown, "BandGem", 1.5, turn * CFrame.Angles(0, 0.39, 0) * Vector3.new(0, 32, 7.5), Config.CityColors[i], M.Neon)
		end
		crown.Parent = model
		for i = 0, 3 do -- four great flags, between the roads
			local angle = (i + 0.75) * math.pi / 2
			local spot = Vector3.new(math.cos(angle) * 45, 0, math.sin(angle) * 45)
			table.insert(flags, flagPole(model, CFrame.lookAt(spot, spot * 2), 40, 1.5))
		end
		for i = 0, 7 do -- carved pillars with fire, between the eight roads
			local angle = (i + 0.5) * math.pi / 4
			brazier(model, math.cos(angle) * 54, math.sin(angle) * 54, 9)
		end
		for i = 0, 3 do
			local angle = (i + 0.25) * math.pi / 2
			local spot = Vector3.new(math.cos(angle) * 84, 0, math.sin(angle) * 84)
			pagoda(model, CFrame.lookAt(spot, Vector3.zero), Color3.fromRGB(190, 45, 45), 4, 20)
		end
	else
		local home = CFrame.lookAt(Vector3.new(base.x, 0, base.z), Vector3.zero)
		table.insert(flags, flagPole(model, home, 26, 1))
		if base.kind == "bonus" then
			local blood = base.prize == "shards"
			-- a pillar of light you can see from any city
			local beacon = deco(model, "Beacon", Vector3.new(400, 7, 7), CFrame.new(base.x, 200, base.z) * CFrame.Angles(0, 0, math.pi / 2), if blood then MOONFIRE else GOLD, M.Neon)
			beacon.Shape = Enum.PartType.Cylinder
			beacon.Transparency = 0.6
			pagoda(model, CFrame.lookAt(Vector3.new(base.x, 0, base.z) * 1.13, Vector3.zero), if blood then Color3.fromRGB(92, 16, 22) else GOLD, 2, 14)
			for i = 0, 3 do -- fires around the edge
				local spot = home * CFrame.Angles(0, (i + 0.5) * math.pi / 2, 0) * Vector3.new(0, 0, -base.radius * 0.94)
				brazier(model, spot.X, spot.Z, 7)
			end
			if blood then -- scorched cracks that glow, and a heap of purple shards
				for i = 0, 9 do
					local turn = home * CFrame.Angles(0, i / 10 * math.pi * 2 + (i % 3) * 0.16, 0)
					local long = 7 + i % 3 * 3
					deco(model, "Crack", Vector3.new(0.5, 0.1, long), turn * CFrame.new(0, World.GROUND + 0.16, -7 - long / 2), MOONFIRE, M.Neon)
					deco(model, "Crack", Vector3.new(0.35, 0.1, 4.5), turn * CFrame.new(0, World.GROUND + 0.16, -7 - long) * CFrame.Angles(0, if i % 2 == 0 then 0.7 else -0.7, 0) * CFrame.new(0, 0, -2), MOONFIRE, M.Neon)
				end
				for i = 0, 6 do
					local tall = 2 + i % 3 * 0.9
					local at = home * CFrame.new(-5 + (i % 4) * 1.2, World.GROUND + tall * 0.4, -4 + i // 4 * 1.3) * CFrame.Angles((i % 3 - 1) * 0.3, i, (i % 2 - 0.5) * 0.5)
					deco(model, "Shard", Vector3.new(0.8, tall, 0.8), at, Color3.fromRGB(150, 70, 235), M.Neon)
				end
			else -- a shining sun inlaid in the floor, and a heap of treasure
				for i = 0, 15 do
					local long = if i % 2 == 0 then 8 else 5
					local turn = home * CFrame.Angles(0, i / 16 * math.pi * 2, 0)
					deco(model, "SunRay", Vector3.new(0.7, 0.1, long), turn * CFrame.new(0, World.GROUND + 0.16, -6.5 - long / 2), Color3.fromRGB(255, 205, 70), M.Neon)
				end
				for i = 0, 11 do
					ball(model, "Treasure", 1.4, home * Vector3.new(-6 + i % 5 * 1.1, if i < 7 then 1 else 2, -4 + i % 3 * 1.1), GOLD, M.Metal)
				end
			end
		else
			for _, side in { -1, 1 } do -- sharpened stakes guard the sides, clear of the road
				for i = -5, 5 do
					local turn = home * CFrame.Angles(0, side * math.pi / 2 + i * 0.115, 0)
					column(model, "Stake", 1.1, 5 + (i % 2) * 0.8, turn * CFrame.new(0, 0, -base.radius - 1) * CFrame.Angles(0.16, 0, 0), shade(Color3.fromRGB(122, 84, 54), 0.9 + (i % 3) * 0.08), M.Wood)
				end
				for i = -5, 3, 2 do
					local a = home * CFrame.Angles(0, side * math.pi / 2 + i * 0.115, 0) * Vector3.new(0, 3.2, -base.radius + 0.2)
					local b = home * CFrame.Angles(0, side * math.pi / 2 + (i + 2) * 0.115, 0) * Vector3.new(0, 3.2, -base.radius + 0.2)
					beam(model, "StakeRope", CFrame.identity, a, b, 0.4, 0.4, Color3.fromRGB(200, 176, 120), M.Fabric)
				end
			end
			tent(model, home * CFrame.new(-23, World.GROUND, 5) * CFrame.Angles(0, math.pi / 2, 0), Color3.fromRGB(196, 170, 128))
			weaponRack(model, home * CFrame.new(24, World.GROUND, 5) * CFrame.Angles(0, math.pi / 2, 0))
			crate(model, home * CFrame.new(23, World.GROUND, -4), 2.8)
			barrel(model, home * CFrame.new(23.4, World.GROUND, -8))
			local fire = home * Vector3.new(-16, 0, -3)
			campfire(model, fire.X, fire.Z)
		end
	end
	local label, bar, fill = sign(model, base.x, if main then 54 else 32, base.z, if main then 56 else 34, 900)
	model.Parent = map
	return { model = model, paint = paint, label = label, bar = bar, fill = fill, towers = {}, flags = flags }
end

function World.bonus(base: any): any
	return buildBase(workspace:FindFirstChild("Map") :: Instance, base)
end

-- One watchtower. Returns the model and its health bar.
function World.tower(parent: Instance, tower: any, color: Color3): any
	local model = Instance.new("Model")
	model.Name = "Tower"
	local at = CFrame.new(tower.x, 0, tower.z)
	for face = 0, 3 do
		local side = at * CFrame.Angles(0, face * math.pi / 2, 0)
		beam(model, "Leg", side, Vector3.new(3, 0, -3), Vector3.new(2.2, 13, -2.2), 0.9, 0.9, DARK_WOOD, M.Wood)
		deco(model, "LegStone", Vector3.new(1.8, 1.2, 1.8), side * CFrame.new(3, 0.6, -3), DARK_STONE, M.Slate)
		beam(model, "Brace", side, Vector3.new(-2.8, 2, -2.8), Vector3.new(2.4, 7.5, -2.5), 0.35, 0.35, shade(DARK_WOOD, 1.3), M.Wood)
		beam(model, "Brace", side, Vector3.new(2.5, 7.5, -2.6), Vector3.new(-2.2, 12.6, -2.3), 0.35, 0.35, shade(DARK_WOOD, 1.3), M.Wood)
		deco(model, "Post", Vector3.new(0.5, 5.2, 0.5), side * CFrame.new(3.5, 16.4, -3.5), DARK_WOOD, M.Wood)
		deco(model, "Railing", Vector3.new(7.4, 1.5, 0.35), side * CFrame.new(0, 14.9, -3.7), shade(DARK_WOOD, 1.5), M.WoodPlanks)
		deco(model, "RailCap", Vector3.new(7.8, 0.3, 0.6), side * CFrame.new(0, 15.7, -3.7), DARK_WOOD, M.Wood)
	end
	deco(model, "Platform", Vector3.new(8.4, 0.8, 8.4), at * CFrame.new(0, 13.5, 0), shade(DARK_WOOD, 1.4), M.WoodPlanks).CastShadow = true
	roof(model, at * CFrame.new(0, 18.8, 0), 1.6, 4.4, color, false)
	paperLantern(model, Vector3.new(tower.x + 2.4, 17, tower.z + 2.4), LIGHT)
	for i = 0, 4 do
		deco(model, "Rung", Vector3.new(1.8, 0.3, 0.3), at * CFrame.new(0, 1.2 + i * 2.6, 3.9), DARK_WOOD, M.Wood)
	end
	for _, side in { -0.9, 0.9 } do
		deco(model, "Ladder", Vector3.new(0.25, 13.5, 0.3), at * CFrame.new(side, 6.8, 3.9), DARK_WOOD, M.Wood)
	end
	-- The archer
	local dark = Color3.fromRGB(40, 38, 48)
	deco(model, "Archer", Vector3.new(1.5, 2, 1), at * CFrame.new(0, 15.2, 0), dark, M.Fabric)
	deco(model, "ArcherHead", Vector3.new(1.2, 1.1, 1.1), at * CFrame.new(0, 16.8, 0), dark, M.Fabric)
	deco(model, "ArcherBand", Vector3.new(1.3, 0.3, 1.2), at * CFrame.new(0, 17.1, 0), color, M.Fabric)
	beam(model, "Bow", at, Vector3.new(1.2, 14.4, -0.9), Vector3.new(1.2, 16, -1.5), 0.2, 0.2, Color3.fromRGB(150, 100, 60), M.Wood)
	beam(model, "Bow", at, Vector3.new(1.2, 16, -1.5), Vector3.new(1.2, 17.6, -0.9), 0.2, 0.2, Color3.fromRGB(150, 100, 60), M.Wood)
	local _, bar, fill = sign(model, tower.x, 26, tower.z, 9, 260)
	fill.BackgroundColor3 = Color3.fromRGB(110, 230, 110)
	model.Parent = parent
	return { model = model, bar = bar, fill = fill }
end

-- Draws the defenses an owner has built at a base: walls round the sides, spikes on the roads in, and a cannon.
function World.fortify(view: any, base: any, color: Color3)
	local old = view.works :: Model?
	if old then
		old:Destroy()
		view.works = nil
	end
	local walls, spikes, cannon = base.defenses.walls or 0, base.defenses.spikes or 0, base.defenses.cannon or 0
	if walls + spikes + cannon == 0 then
		return
	end
	local model = Instance.new("Model")
	model.Name = "Defenses"
	local main = base.kind == "main"
	local home = if main then CFrame.identity else CFrame.lookAt(Vector3.new(base.x, 0, base.z), Vector3.zero)
	local roads = if main then Config.MAX_PLAYERS else 2

	if walls > 0 then -- an arc between each pair of roads
		local height = 3 + walls * 1.8
		local reach = base.radius + 4
		local arc = math.pi * 2 / roads - 30 / reach
		local pieces = if main then 4 else 9
		local long = arc * reach / pieces
		for road = 1, roads do
			for i = 1, pieces do
				local turn = home * CFrame.Angles(0, (road - 0.5) / roads * math.pi * 2 + ((i - 0.5) / pieces - 0.5) * arc, 0) * CFrame.new(0, 0, -reach)
				deco(model, "Rampart", Vector3.new(long + 0.5, height, 2.6), turn * CFrame.new(0, height / 2, 0), if i % 2 == 0 then STONE else shade(STONE, 0.92), M.Brick)
				deco(model, "RampartFoot", Vector3.new(long + 0.7, 1.4, 3.6), turn * CFrame.new(0, 0.7, 0), DARK_STONE, M.Slate)
				if walls >= 2 then
					for _, side in { -0.27, 0.27 } do
						deco(model, "Crenel", Vector3.new(long * 0.3, 1.5, 2.6), turn * CFrame.new(side * long, height + 0.75, 0), STONE, M.Brick)
					end
				end
				if walls >= 3 then
					deco(model, "RampartBand", Vector3.new(long + 0.6, 0.6, 2.9), turn * CFrame.new(0, height - 1, 0), color, M.Metal)
				end
			end
			for _, side in { -0.5, 0.5 } do -- a round turret at each end
				local turn = home * CFrame.Angles(0, (road - 0.5) / roads * math.pi * 2 + side * arc, 0) * CFrame.new(0, 0, -reach)
				column(model, "Turret", 4.4, height + 1.6, turn, shade(STONE, 0.86), M.Brick)
				column(model, "TurretCap", 5.2, 0.7, turn * CFrame.new(0, height + 1.6, 0), color, M.ClayRoofTiles)
				if walls >= 3 then
					ball(model, "TurretLamp", 1.5, turn * Vector3.new(0, height + 3, 0), LIGHT, M.Neon)
				end
			end
		end
	end

	for road = 1, if spikes > 0 then roads else 0 do
		for line = 1, spikes do
			local across = home * CFrame.Angles(0, road / roads * math.pi * 2, 0) * CFrame.new(0, World.GROUND, -base.radius + line * 3)
			deco(model, "SpikeBed", Vector3.new(15, 0.3, 1.8), across * CFrame.new(0, 0.1, 0), DARK_WOOD, M.Wood)
			for i = -4, 4 do
				local spot = across * CFrame.new(i * 1.7, 0, if i % 2 == 0 then 0.35 else -0.35) * CFrame.Angles(-0.35, 0, 0)
				deco(model, "Spike", Vector3.new(0.5, 1.5, 0.5), spot * CFrame.new(0, 0.8, 0), IRON, M.Metal)
				deco(model, "SpikeTip", Vector3.new(0.25, 0.9, 0.25), spot * CFrame.new(0, 1.9, 0), Color3.fromRGB(205, 210, 220), M.Metal)
			end
		end
	end

	if cannon > 0 then
		local s = 0.9 + cannon * 0.25
		-- Clear of the towers, tents and flags, and facing the road from the Main City (or out from it)
		local stand = if main then CFrame.Angles(0, math.pi / 8, 0) * CFrame.new(0, World.GROUND, -25) else home * CFrame.new(9, World.GROUND, -6) * CFrame.Angles(0, 0.35, 0)
		column(model, "CannonBase", 8 * s, 0.9, stand, DARK_STONE, M.Slate)
		column(model, "CannonRing", 7 * s, 0.3, stand * CFrame.new(0, 0.9, 0), color, M.Metal)
		local BRONZE = Color3.fromRGB(176, 118, 62)
		for _, side in { -1, 1 } do
			deco(model, "CannonSide", Vector3.new(0.5, 2.4, 4.2) * s, stand * CFrame.new(side * 1.5 * s, 1 + 1.2 * s, 0.4 * s), DARK_WOOD, M.Wood)
			local wheel = deco(model, "CannonWheel", Vector3.new(0.5, 2.8, 2.8) * s, stand * CFrame.new(side * 2 * s, 1 + 1.4 * s, 0.8 * s), shade(DARK_WOOD, 1.4), M.Wood)
			wheel.Shape = Enum.PartType.Cylinder
			ball(model, "CannonHub", 0.9 * s, stand * Vector3.new(side * 2.2 * s, 1 + 1.4 * s, 0.8 * s), GOLD, M.Metal)
		end
		local barrelAt = stand * CFrame.new(0, 1 + 2.5 * s, 0) * CFrame.Angles(0.35, 0, 0) -- muzzle towards -Z, tipped up
		local function tube(name: string, width: number, long: number, along: number, tint: Color3, material: Enum.Material)
			local p = deco(model, name, Vector3.new(long, width, width) * s, barrelAt * CFrame.new(0, 0, along * s) * CFrame.Angles(0, math.pi / 2, 0), tint, material)
			p.Shape = Enum.PartType.Cylinder
		end
		tube("CannonBarrel", 1.9, 5.6, -1, BRONZE, M.Metal)
		tube("CannonMuzzle", 2.5, 0.9, -3.8, shade(BRONZE, 1.25), M.Metal)
		tube("CannonFire", 1.5, 0.3, -4.2, LIGHT, M.Neon)
		tube("CannonBand", 2.2, 0.4, 0.6, GOLD, M.Metal)
		tube("CannonBand", 2.2, 0.4, -1.6, GOLD, M.Metal)
		ball(model, "CannonBack", 2.1 * s, barrelAt * Vector3.new(0, 0, 1.9 * s), BRONZE, M.Metal)
		for i = 1, cannon + 2 do
			ball(model, "CannonBall", 1.1, stand * Vector3.new(3.1 * s + i % 2, 1.4, -1.5 + i * 0.9), IRON, M.Metal)
		end
		if cannon >= 3 then -- dragon horns
			for _, side in { -1, 1 } do
				beam(model, "CannonHorn", barrelAt, Vector3.new(side * 0.8, 0.9, -2.6) * s, Vector3.new(side * 1.5, 2.2, -0.8) * s, 0.35 * s, 0.35 * s, GOLD, M.Metal)
			end
		end
		view.cannon = (barrelAt * CFrame.new(0, 0, -4.4 * s)).Position
	end
	model.Parent = view.model
	view.works = model
end

-- Real terrain grass, which grows blades that sway, with bare earth under everything paved.
local function plantGrass(size: number)
	local terrain = workspace.Terrain
	terrain:SetMaterialColor(M.Grass, Color3.fromRGB(98, 142, 66))
	terrain:SetMaterialColor(M.Ground, Color3.fromRGB(128, 106, 78))
	local tiles = 5
	local tile = size / tiles
	for i = 0, tiles - 1 do
		for j = 0, tiles - 1 do
			terrain:FillBlock(CFrame.new((i + 0.5) * tile - size / 2, -4, (j + 0.5) * tile - size / 2), Vector3.new(tile, 8, tile), M.Grass)
		end
	end
	for lane = 1, Config.MAX_PLAYERS do
		local length = Config.CITY_DISTANCE - 40
		terrain:FillBlock(laneFrame(lane, length / 2) * CFrame.new(0, -4, 0), Vector3.new(22, 8, length), M.Ground)
		terrain:FillBlock(laneFrame(lane, Config.CITY_DISTANCE) * CFrame.new(0, -4, 20), Vector3.new(96, 8, 136), M.Ground)
		for _, out in { Config.OUTER_DISTANCE, Config.INNER_DISTANCE } do
			local x, z = Config.place(lane, out, 0)
			terrain:FillCylinder(CFrame.new(x, -4, z), 8, Config.BASE_RADIUS + 4, M.Ground)
		end
		local x, z = Config.ringPosition(lane * 2)
		terrain:FillCylinder(CFrame.new(x, -4, z), 8, Config.BASE_RADIUS + 4, M.Ground)
	end
	terrain:FillCylinder(CFrame.new(0, -4, 0), 8, Config.MAIN_RADIUS + 6, M.Ground)
	for i = 1, 96 do
		local x, z = Config.place(1 + (i - 1) / 96 * Config.MAX_PLAYERS, Config.RING_DISTANCE, 0)
		terrain:FillCylinder(CFrame.new(x, -4, z), 8, 13, M.Ground)
	end
end

function World.build(bases: { [string]: any }): any
	local map = Instance.new("Folder")
	map.Name = "Map"
	local size = 1280
	-- Sits just under the terrain, in case any gap shows through.
	part(map, "Earth", Vector3.new(2000, 8, 2000), CFrame.new(0, -4.1, 0), Color3.fromRGB(98, 142, 66), M.Grass)
	plantGrass(size)

	local roads = Instance.new("Folder")
	roads.Name = "Roads"
	roads.Parent = map
	local nature = Instance.new("Folder")
	nature.Name = "Nature"
	nature.Parent = map

	local views = { bases = {}, cities = {} }
	for lane = 1, Config.MAX_PLAYERS do
		local length = Config.CITY_DISTANCE - 40
		part(roads, "Road", Vector3.new(18, 2, length), laneFrame(lane, length / 2) * CFrame.new(0, World.GROUND - 1.25, 0), ROAD, M.Ground)
		-- The stretches between the Main City, the bases, the ring road and the gate
		for _, stretch in {
			{ Config.MAIN_RADIUS + 3, Config.INNER_DISTANCE - Config.BASE_RADIUS - 3 },
			{ Config.INNER_DISTANCE + Config.BASE_RADIUS + 3, Config.OUTER_DISTANCE - Config.BASE_RADIUS - 3 },
			{ Config.OUTER_DISTANCE + Config.BASE_RADIUS + 3, Config.RING_DISTANCE - 9 },
		} do
			dressRoad(roads, laneFrame(lane, (stretch[1] + stretch[2]) / 2), 18, stretch[2] - stretch[1], World.GROUND - 0.25)
		end
		for _, out in { 75, 110, 215, 245, 335 } do
			for _, side in { -12, 12 } do
				local x, z = Config.place(lane, out, side)
				lantern(roads, x, z)
			end
		end
		views.cities[lane] = buildCity(map, lane)
	end

	local pieces = 96
	local pieceLength = math.pi * 2 * (Config.RING_DISTANCE + 7) / pieces
	for i = 1, pieces do
		local along = (i - 1) / pieces * Config.MAX_PLAYERS
		local x, z = Config.place(1 + along, Config.RING_DISTANCE, 0)
		local cf = CFrame.lookAt(Vector3.new(x, 0, z), Vector3.zero)
		part(roads, "RingRoad", Vector3.new(pieceLength, 2, 14), cf * CFrame.new(0, -0.8 + (i % 2) * 0.03, 0), ROAD, M.Ground)
		if math.abs(along % 1 - 0.5) < 0.42 then -- leave the crossings open
			dressRoad(roads, cf * CFrame.Angles(0, math.pi / 2, 0), 14, pieceLength - 1, 0.24)
		end
	end
	for id, base in bases do
		views.bases[id] = buildBase(map, base)
	end

	---------------------------------------------------------------- scenery, clear of roads and buildings
	local ponds: { Vector3 } = {}
	for lane = 1, Config.MAX_PLAYERS do
		local x, z = Config.place(lane + 0.5, if lane % 2 == 0 then 235 else 285, 0)
		pond(nature, x, z, 13 + lane % 3 * 2)
		table.insert(ponds, Vector3.new(x, 0, z))
	end
	-- Garden ponds along the outside of the ring road, either side of every city
	local gardens: { CFrame } = {}
	for lane = 1, Config.MAX_PLAYERS do
		for _, side in { -1, 1 } do
			local out = Config.RING_DISTANCE + 31
			local x, z = Config.place(lane + side * 89 / out / (math.pi * 2) * Config.MAX_PLAYERS, out, 0)
			table.insert(gardens, CFrame.lookAt(Vector3.new(x, 0, z), Vector3.zero))
			table.insert(ponds, Vector3.new(x, 0, z))
		end
	end
	for lane = 1, Config.MAX_PLAYERS do -- the pools under the waterfalls, and what stands beside them
		for _, side in { -14, 14 } do
			local x, z = Config.place(lane + 0.5, Config.EDGE_DISTANCE - 11, side)
			table.insert(ponds, Vector3.new(x, 0, z))
		end
	end
	-- A random clear spot at least `margin` studs from any road.
	local function spot(margin: number): (number, number)
		while true do
			local out, angle = math.sqrt(random:NextNumber(0.03, 1)) * 600, random:NextNumber(0, math.pi * 2)
			local x, z = math.cos(angle) * out, math.sin(angle) * out
			local toRoad = math.pi
			for lane = 1, Config.MAX_PLAYERS do
				local gap = math.abs((angle - Config.angle(lane) + math.pi) % (math.pi * 2) - math.pi)
				toRoad = math.min(toRoad, gap)
			end
			local side = math.sin(toRoad) * out
			local clear = side > margin + 12 and math.abs(out - Config.RING_DISTANCE) > margin + 10 and out > 112
			for _, distance in { Config.INNER_DISTANCE, Config.OUTER_DISTANCE } do
				if math.sqrt((math.cos(toRoad) * out - distance) ^ 2 + side ^ 2) < Config.BASE_RADIUS + margin + 4 then
					clear = false
				end
			end
			if out > 380 and side < 54 + margin and out < 535 then
				clear = false -- a city
			end
			if toRoad > math.pi / Config.MAX_PLAYERS * 0.6 and out > 325 and out < 452 then
				clear = false -- where Bonus Cities appear
			end
			for _, water in ponds do
				if (water - Vector3.new(x, 0, z)).Magnitude < 20 + margin then
					clear = false
				end
			end
			if clear then
				return x, z
			end
		end
	end
	local function scatter(count: number, margin: number, place: (number, number) -> ())
		for _ = 1, count do
			local x, z = spot(margin)
			place(x, z)
		end
	end
	scatter(110, 9, function(x, z)
		tree(nature, x, z, random:NextNumber(1, 1.7), true)
	end)
	scatter(50, 9, function(x, z)
		tree(nature, x, z, random:NextNumber(1, 1.6), false)
	end)
	scatter(70, 7, function(x, z)
		pine(nature, x, z, random:NextNumber(1, 1.9))
	end)
	scatter(26, 6, function(x, z)
		bamboo(nature, x, z)
	end)
	scatter(110, 3, function(x, z)
		rocks(nature, x, z, random:NextNumber(0.6, 1.6))
	end)
	scatter(100, 2, function(x, z)
		bush(nature, x, z)
	end)
	scatter(130, 2, function(x, z)
		flowers(nature, x, z)
	end)
	for i, frame in gardens do
		koiPond(nature, frame, i)
	end
	valley(map, nature)
	map.Parent = workspace
	return views
end

return World
