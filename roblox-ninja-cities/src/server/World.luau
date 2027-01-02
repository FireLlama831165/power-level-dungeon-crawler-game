--!strict
-- Builds the whole map out of parts when the server starts, and keeps its flags, towers and defenses up to date.
local Config = require(game:GetService("ReplicatedStorage").Shared.Config) :: any
local Board = require(script.Parent.Board)
local Flags = require(script.Parent.Flags) :: any
local Nature = require(script.Parent.Nature)
local Props = require(script.Parent.Props)
local Shapes = require(script.Parent.Shapes)
local Stall = require(script.Parent.Stall)

local STONE = Shapes.STONE
local DARK_WOOD = Shapes.DARK_WOOD
local PAPER = Shapes.PAPER
local GOLD = Shapes.GOLD
local DARK_STONE = Shapes.DARK_STONE
local ROAD = Shapes.ROAD
local LIGHT = Shapes.LIGHT
local IRON = Shapes.IRON
local M = Shapes.M
local random = Shapes.random
local GROUND = Shapes.GROUND
local part = Shapes.part
local disc = Shapes.disc
local deco = Shapes.deco
local ball = Shapes.ball
local column = Shapes.column
local beam = Shapes.beam
local shade = Shapes.shade
local laneFrame = Shapes.laneFrame
local sign = Shapes.sign
local paperLantern = Props.paperLantern
local brazier = Props.brazier
local torii = Props.torii
local roof = Props.roof
local pagoda = Props.pagoda
local lantern = Props.lantern
local crate = Props.crate
local barrel = Props.barrel
local weaponRack = Props.weaponRack
local dummy = Props.dummy
local banner = Props.banner
local bonsai = Props.bonsai
local tent = Props.tent
local campfire = Props.campfire
local PINKS = Nature.PINKS
local GREENS = Nature.GREENS
local tree = Nature.tree
local pine = Nature.pine
local rocks = Nature.rocks
local bush = Nature.bush
local flowers = Nature.flowers
local bamboo = Nature.bamboo
local koiPond = Nature.koiPond
local pond = Nature.pond
local valley = Nature.valley
local plantGrass = Nature.plantGrass

local World = {}
World.GROUND = GROUND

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

-- A pole with an arm for a flag to hang from. Returns where the flag goes, for World.fly.
local function flagPole(parent: Instance, frame: CFrame, height: number, scale: number): any
	column(parent, "FlagStep", 5 * scale, 0.9, frame * CFrame.new(0, GROUND, 0), DARK_STONE, M.Slate)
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

local function buildCity(map: Instance, lane: number): any
	local model = Instance.new("Model")
	model.Name = "City" .. lane
	local color = Config.CityColors[lane]
	local frame = laneFrame(lane, Config.CITY_DISTANCE)
	local ground = GROUND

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
	local shop = Stall.build(model, frame * CFrame.new(-37.5, 0, 32) * CFrame.Angles(0, -math.pi / 2, 0))
	local board = Board.build(model, frame * CFrame.new(38, 0, 30) * CFrame.Angles(0, math.pi / 2, 0), color)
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
		local turn = CFrame.new(base.x, GROUND, base.z) * CFrame.Angles(0, (i + 0.5) / spokes * math.pi * 2, 0)
		deco(model, "Spoke", Vector3.new(1.2, 0.1, r * 0.55), turn * CFrame.new(0, 0, -r * 0.65), line, metal)
	end
	local around = math.floor(r * 1.1)
	for i = 1, around do
		local turn = CFrame.new(base.x, GROUND, base.z) * CFrame.Angles(0, i / around * math.pi * 2, 0)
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
	local ring = disc(model, "Ring", base.radius + 2, GROUND - 0.1, base.x, base.z, Config.NEUTRAL_COLOR, M.Neon)
	disc(model, "Floor", base.radius, GROUND, base.x, base.z, if main then Color3.fromRGB(190, 180, 158) elseif base.prize == "shards" then Color3.fromRGB(88, 50, 50) elseif base.kind == "bonus" then Color3.fromRGB(224, 200, 138) else STONE, M.Cobblestone)
	floorPattern(model, base, if main then 16 else 8)

	local paint: { BasePart } = { ring }
	local flags: { any } = {} -- where this base flies its owner's flag
	if main then
		disc(model, "InnerRing", 15, GROUND + 0.12, 0, 0, GOLD, M.Metal)
		table.insert(paint, disc(model, "Heart", 13, GROUND + 0.22, 0, 0, Config.NEUTRAL_COLOR, M.Slate))
		for i = 1, 8 do
			deco(model, "HeartRay", Vector3.new(0.7, 0.12, 9), CFrame.new(0, GROUND + 0.24, 0) * CFrame.Angles(0, i / 8 * math.pi * 2, 0) * CFrame.new(0, 0, -7.5), GOLD, M.Metal)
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
					deco(model, "Crack", Vector3.new(0.5, 0.1, long), turn * CFrame.new(0, GROUND + 0.16, -7 - long / 2), MOONFIRE, M.Neon)
					deco(model, "Crack", Vector3.new(0.35, 0.1, 4.5), turn * CFrame.new(0, GROUND + 0.16, -7 - long) * CFrame.Angles(0, if i % 2 == 0 then 0.7 else -0.7, 0) * CFrame.new(0, 0, -2), MOONFIRE, M.Neon)
				end
				for i = 0, 6 do
					local tall = 2 + i % 3 * 0.9
					local at = home * CFrame.new(-5 + (i % 4) * 1.2, GROUND + tall * 0.4, -4 + i // 4 * 1.3) * CFrame.Angles((i % 3 - 1) * 0.3, i, (i % 2 - 0.5) * 0.5)
					deco(model, "Shard", Vector3.new(0.8, tall, 0.8), at, Color3.fromRGB(150, 70, 235), M.Neon)
				end
			else -- a shining sun inlaid in the floor, and a heap of treasure
				for i = 0, 15 do
					local long = if i % 2 == 0 then 8 else 5
					local turn = home * CFrame.Angles(0, i / 16 * math.pi * 2, 0)
					deco(model, "SunRay", Vector3.new(0.7, 0.1, long), turn * CFrame.new(0, GROUND + 0.16, -6.5 - long / 2), Color3.fromRGB(255, 205, 70), M.Neon)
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
			tent(model, home * CFrame.new(-23, GROUND, 5) * CFrame.Angles(0, math.pi / 2, 0), Color3.fromRGB(196, 170, 128))
			weaponRack(model, home * CFrame.new(24, GROUND, 5) * CFrame.Angles(0, math.pi / 2, 0))
			crate(model, home * CFrame.new(23, GROUND, -4), 2.8)
			barrel(model, home * CFrame.new(23.4, GROUND, -8))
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
			local across = home * CFrame.Angles(0, road / roads * math.pi * 2, 0) * CFrame.new(0, GROUND, -base.radius + line * 3)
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
		local stand = if main then CFrame.Angles(0, math.pi / 8, 0) * CFrame.new(0, GROUND, -25) else home * CFrame.new(9, GROUND, -6) * CFrame.Angles(0, 0.35, 0)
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
		part(roads, "Road", Vector3.new(18, 2, length), laneFrame(lane, length / 2) * CFrame.new(0, GROUND - 1.25, 0), ROAD, M.Ground)
		-- The stretches between the Main City, the bases, the ring road and the gate
		for _, stretch in {
			{ Config.MAIN_RADIUS + 3, Config.INNER_DISTANCE - Config.BASE_RADIUS - 3 },
			{ Config.INNER_DISTANCE + Config.BASE_RADIUS + 3, Config.OUTER_DISTANCE - Config.BASE_RADIUS - 3 },
			{ Config.OUTER_DISTANCE + Config.BASE_RADIUS + 3, Config.RING_DISTANCE - 9 },
		} do
			dressRoad(roads, laneFrame(lane, (stretch[1] + stretch[2]) / 2), 18, stretch[2] - stretch[1], GROUND - 0.25)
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
