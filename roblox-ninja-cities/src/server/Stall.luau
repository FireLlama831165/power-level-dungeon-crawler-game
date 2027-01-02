--!strict
-- The Black Market stall in each city, and its dealer.
local Shapes = require(script.Parent.Shapes)
local Props = require(script.Parent.Props)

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
local sign = Shapes.sign
local crate = Props.crate
local barrel = Props.barrel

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

-- The Black Market stall. It stands empty until `dealer` puts someone behind the counter. -Z is the front.
local function build(city: Instance, frame: CFrame): any
	local model = Instance.new("Model")
	model.Name = "Stall"
	local at = frame * CFrame.new(0, GROUND, 0)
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
local function dealer(view: any): Model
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

return {
	build = build,
	dealer = dealer,
}
