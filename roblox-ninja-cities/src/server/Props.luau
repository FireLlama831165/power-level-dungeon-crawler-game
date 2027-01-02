--!strict
-- Lanterns, roofs, pagodas and the smaller things that stand around the cities.
local Flags = require(script.Parent.Flags) :: any
local Shapes = require(script.Parent.Shapes)

local STONE = Shapes.STONE
local DARK_WOOD = Shapes.DARK_WOOD
local PAPER = Shapes.PAPER
local GOLD = Shapes.GOLD
local DARK_STONE = Shapes.DARK_STONE
local LIGHT = Shapes.LIGHT
local IRON = Shapes.IRON
local M = Shapes.M
local GROUND = Shapes.GROUND
local part = Shapes.part
local deco = Shapes.deco
local ball = Shapes.ball
local column = Shapes.column
local beam = Shapes.beam
local shade = Shapes.shade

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
	local at = CFrame.new(x, GROUND, z)
	for i = 1, 7 do
		ball(parent, "FireStone", 0.9, (at * CFrame.Angles(0, i / 7 * math.pi * 2, 0)) * Vector3.new(0, 0.2, 1.9), DARK_STONE, M.Slate)
	end
	for i = 1, 3 do
		deco(parent, "Log", Vector3.new(0.5, 0.5, 3), at * CFrame.Angles(0, i * math.pi / 3, 0) * CFrame.new(0, 0.4, 0), DARK_WOOD, M.Wood)
	end
	ball(parent, "Flame", 1.6, Vector3.new(x, 1.5, z), Color3.fromRGB(255, 120, 40), M.Neon)
	ball(parent, "Flame", 0.9, Vector3.new(x, 2.6, z), Color3.fromRGB(255, 210, 110), M.Neon)
end

return {
	paperLantern = paperLantern,
	brazier = brazier,
	torii = torii,
	roof = roof,
	pagoda = pagoda,
	lantern = lantern,
	crate = crate,
	barrel = barrel,
	weaponRack = weaponRack,
	dummy = dummy,
	banner = banner,
	bonsai = bonsai,
	tent = tent,
	campfire = campfire,
}
