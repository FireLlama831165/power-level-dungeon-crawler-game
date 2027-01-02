--!strict
-- Trees, flowers, ponds, waterfalls, and the cliffs and mountains around the edge.
local Config = require(game:GetService("ReplicatedStorage").Shared.Config) :: any
local Shapes = require(script.Parent.Shapes)
local Props = require(script.Parent.Props)

local STONE = Shapes.STONE
local DARK_WOOD = Shapes.DARK_WOOD
local GOLD = Shapes.GOLD
local DARK_STONE = Shapes.DARK_STONE
local LIGHT = Shapes.LIGHT
local M = Shapes.M
local random = Shapes.random
local part = Shapes.part
local disc = Shapes.disc
local deco = Shapes.deco
local ball = Shapes.ball
local column = Shapes.column
local beam = Shapes.beam
local shade = Shapes.shade
local laneFrame = Shapes.laneFrame
local lantern = Props.lantern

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

return {
	PINKS = PINKS,
	GREENS = GREENS,
	tree = tree,
	pine = pine,
	rocks = rocks,
	bush = bush,
	flowers = flowers,
	bamboo = bamboo,
	koiPond = koiPond,
	pond = pond,
	valley = valley,
	plantGrass = plantGrass,
}
