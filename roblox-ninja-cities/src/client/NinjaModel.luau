--!strict
-- Draws one ninja. Every level from 1 to 40 has its own model: each row of GEAR adds to the one before it.
local Config = require(game:GetService("ReplicatedStorage").Shared.Config) :: any

local Strikes = require(script.Parent.Strikes) :: any

local NinjaModel = { low = false } -- low: shorter name tag range for phones

local SKIN = Color3.fromRGB(240, 198, 160)
local WOOD = Color3.fromRGB(120, 80, 50)
local GOLD = Color3.fromRGB(255, 200, 60)
local DARK = Color3.fromRGB(28, 26, 34)
local BONE = Color3.fromRGB(245, 235, 220)
local WHITE = Color3.new(1, 1, 1)

-- Cloth, metal and aura colours, with a new set every 5 levels.
local STYLES = {
	{ cloth = Color3.fromRGB(74, 76, 90), metal = Color3.fromRGB(140, 146, 156), glow = Color3.fromRGB(200, 215, 235) }, -- novice
	{ cloth = Color3.fromRGB(40, 74, 130), metal = Color3.fromRGB(206, 214, 226), glow = Color3.fromRGB(90, 190, 255) }, -- river
	{ cloth = Color3.fromRGB(34, 98, 70), metal = Color3.fromRGB(206, 160, 96), glow = Color3.fromRGB(90, 255, 150) }, -- jungle
	{ cloth = Color3.fromRGB(84, 42, 122), metal = Color3.fromRGB(196, 190, 224), glow = Color3.fromRGB(200, 110, 255) }, -- shadow
	{ cloth = Color3.fromRGB(58, 30, 28), metal = Color3.fromRGB(104, 92, 92), glow = Color3.fromRGB(255, 110, 40) }, -- ember
	{ cloth = Color3.fromRGB(104, 20, 30), metal = Color3.fromRGB(46, 42, 52), glow = Color3.fromRGB(255, 214, 90) }, -- shogun
	{ cloth = Color3.fromRGB(44, 84, 130), metal = Color3.fromRGB(232, 238, 248), glow = Color3.fromRGB(130, 235, 255) }, -- spirit
	{ cloth = Color3.fromRGB(26, 18, 52), metal = Color3.fromRGB(72, 52, 128), glow = Color3.fromRGB(150, 70, 255) }, -- legend
}

-- What each level adds or swaps. Anything not mentioned carries on from the level below.
local GEAR: { { [string]: any } } = {
	{ main = "stick" },
	{ wraps = true },
	{ main = "short", pouches = true },
	{ ring = 1 },
	{ shoulders = 1, off = "kunai" },
	{ main = "katana", plate = true }, -- 6
	{ back = 1, bracers = true },
	{ off = "short", mask = true },
	{ back = 2, shins = true },
	{ off = "katana", chest = 1, ring = 2 },
	{ head = "horns", scarf = true }, -- 11
	{ shoulders = 2, belt = true },
	{ cape = 1, flames = 4 },
	{ back = 3, tassets = 1 },
	{ ring = 3, flames = 6 },
	{ main = "glow", off = "glow", head = "kabuto" }, -- 16
	{ stars = 2 },
	{ shoulders = 3, chest = 2 },
	{ cape = 2, stars = 3 },
	{ halo = 1, head = "crescent" },
	{ back = 4, claws = true }, -- 21
	{ main = "flame", off = "flame", stars = 4 },
	{ head = "oni", flames = 8 },
	{ tassets = 2, blades = 2 },
	{ shoulders = 4, halo = 2 },
	{ cape = 3, blades = 3 }, -- 26
	{ fan = 4, gem = 1 },
	{ head = "crown", flames = 10 },
	{ main = "great", halo = 3 },
	{ off = "great", blades = 4 },
	{ wings = 1, ring = 4 }, -- 31
	{ head = "antlers", orbs = 3 },
	{ shoulders = 5, hoops = 1 },
	{ fan = 6, orbs = 4 },
	{ main = "heaven", off = "heaven", blades = 5 },
	{ pillars = 4, gem = 2 }, -- 36
	{ wings = 2, orbs = 6 },
	{ head = "god", hoops = 2 },
	{ fan = 8, halo = 4, blades = 6 },
	{ dragon = true, wings = 3, pillars = 6 },
}
local sets: { { [string]: any } } = {}
for i, row in GEAR do
	sets[i] = if i > 1 then table.clone(sets[i - 1]) else {}
	for slot, value in row do
		sets[i][slot] = value
	end
end

-- The aura colour of a level, which its attacks share.
function NinjaModel.glow(level: number): Color3
	return STYLES[(math.clamp(level, 1, #sets) - 1) // 5 + 1].glow
end

local at = CFrame.new
local function turn(x: number, y: number, z: number): CFrame
	return CFrame.Angles(x, y, z)
end

-- `full` draws everything; without it only the pieces that can be made out from far away.
function NinjaModel.build(level: number, owner: number, kind: string?, full: boolean): any
	local rank = math.clamp(level, 1, #sets)
	local gear = sets[rank]
	local tier = (rank - 1) // 5 + 1
	local style = STYLES[tier]
	local metal, glow = style.metal, style.glow
	local scale = 1 + rank * 0.0225
	local cloth = style.cloth:Lerp(WHITE, (rank - 1) % 5 * 0.035) -- a touch lighter with each level of a tier
	local head = gear.head
	local fighter = if kind then Config.Fighters[kind] else nil
	if kind then
		head = nil -- fighters wear their own hat or mask
	end
	if kind == "oni" then
		cloth = Color3.fromRGB(150, 34, 38)
		scale *= 1.15
	elseif kind == "ronin" then
		cloth = Color3.fromRGB(112, 82, 58)
	elseif kind == "master" then
		cloth = Color3.fromRGB(22, 16, 34)
		scale *= 1.05
	elseif kind == "demon" then
		cloth = Color3.fromRGB(104, 14, 20)
		glow = Color3.fromRGB(255, 62, 30)
		scale *= 1.2
	end
	local team = Config.CityColors[owner] or Config.NEUTRAL_COLOR
	local METAL, NEON, FABRIC = Enum.Material.Metal, Enum.Material.Neon, Enum.Material.Fabric

	local model = Instance.new("Model")
	model.Name = "Ninja"
	local root = Instance.new("Part")
	root.Name = "Root"
	root.Size = Vector3.one * 0.2
	root.Transparency = 1
	root.Anchored = true
	root.CanCollide = false
	root.CanQuery = false
	root.CanTouch = false
	root.Parent = model
	model.PrimaryPart = root

	-- Feet are at the root; forward is -Z.
	local function piece(size: Vector3, offset: CFrame, color: Color3, parent: BasePart?, material: Enum.Material?, clear: number?): (Part, Weld)
		local p = Instance.new("Part")
		p.Size = size * scale
		p.Color = color
		p.Material = material or Enum.Material.SmoothPlastic
		p.Transparency = clear or 0
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.Massless = true
		p.CastShadow = false
		local weld = Instance.new("Weld")
		weld.Part0 = parent or root
		weld.Part1 = p
		weld.C0 = CFrame.new(offset.Position * scale) * offset.Rotation
		weld.Parent = p
		p.Parent = model
		return p, weld
	end
	-- Pieces too small to see from far away.
	local function extra(size: Vector3, offset: CFrame, color: Color3, parent: BasePart?, material: Enum.Material?, clear: number?): Part?
		if full then
			return (piece(size, offset, color, parent, material, clear))
		end
		return nil
	end
	local function ball(size: number, position: Vector3, color: Color3, parent: BasePart?, material: Enum.Material?, clear: number?)
		local p = extra(Vector3.one * size, at(position), color, parent, material, clear)
		if p then
			p.Shape = Enum.PartType.Ball
		end
	end
	-- A flat disc whose face points along the Y axis of `offset`.
	local function disc(width: number, thick: number, offset: CFrame, color: Color3, parent: BasePart?, material: Enum.Material?, clear: number?)
		local p = piece(Vector3.new(thick, width, width), offset * turn(0, 0, math.pi / 2), color, parent, material, clear)
		p.Shape = Enum.PartType.Cylinder
	end
	-- A hoop of short bars lying flat in `offset`.
	local function hoop(count: number, radius: number, thick: number, offset: CFrame, color: Color3, parent: BasePart?, clear: number?)
		for i = 1, count do
			extra(Vector3.new(radius * 6.4 / count, thick, thick), offset * turn(0, i / count * math.pi * 2, 0) * at(0, 0, -radius), color, parent, NEON, clear)
		end
	end
	local function star(size: number, offset: CFrame, color: Color3, parent: BasePart?)
		piece(Vector3.new(size, size, 0.1), offset, color, parent, METAL)
		extra(Vector3.new(size, size, 0.12), offset * turn(0, 0, math.pi / 4), color, parent, METAL)
		extra(Vector3.new(size * 0.35, size * 0.35, 0.18), offset, glow, parent, NEON)
	end

	---------------------------------------------------------------- body

	local torso, torsoWeld = piece(Vector3.new(1.7, 1.7, 0.9), at(0, 2.35, 0), cloth, nil, FABRIC)
	torso.CastShadow = true
	piece(Vector3.new(1.76, 0.35, 0.96), at(0, -0.6, 0), team, torso, FABRIC)
	piece(Vector3.new(0.3, 1.9, 0.94), at(0, 0.1, 0) * turn(0, 0, 0.7), team, torso, FABRIC)
	local skull = piece(Vector3.new(1.35, 1.25, 1.25), at(0, 1.5, 0), cloth, torso)
	piece(Vector3.new(1.1, 0.4, 0.1), at(0, 0.08, -0.62), if kind == "demon" then Color3.fromRGB(64, 10, 14) else SKIN, skull)
	for _, side in { -1, 1 } do
		-- eyes begin to glow from level 20
		extra(Vector3.new(0.2, if level >= 20 then 0.16 else 0.24, 0.08), at(side * 0.27, 0.08, -0.67) * turn(0, 0, if level >= 20 then side * 0.25 else 0), if level >= 20 then glow else DARK, skull, if level >= 20 then NEON else nil)
	end
	piece(Vector3.new(1.42, 0.28, 1.32), at(0, 0.4, 0), team, skull, FABRIC)
	extra(Vector3.new(0.3, 1, 0.1), at(0.2, 0.1, 0.85) * turn(0.5, 0, 0.2), team, skull, FABRIC)

	local leftLegPart, leftLeg = piece(Vector3.new(0.72, 1.5, 0.8), at(-0.45, 0.75, 0), cloth, nil, FABRIC)
	local rightLegPart, rightLeg = piece(Vector3.new(0.72, 1.5, 0.8), at(0.45, 0.75, 0), cloth, nil, FABRIC)
	local leftArm, leftWeld = piece(Vector3.new(0.6, 1.5, 0.7), at(-1.17, 0, 0), cloth, torso, FABRIC)
	local rightArm, rightWeld = piece(Vector3.new(0.6, 1.5, 0.7), at(1.17, 0, 0), cloth, torso, FABRIC)
	local arms: { [number]: BasePart } = { [-1] = leftArm, [1] = rightArm }
	local legs: { [number]: BasePart } = { [-1] = leftLegPart, [1] = rightLegPart }

	---------------------------------------------------------------- clothes and armour

	for _, side in { -1, 1 } do
		local arm, leg = arms[side], legs[side]
		if gear.wraps then
			extra(Vector3.new(0.66, 0.16, 0.76), at(0, -0.4, 0), BONE, arm, FABRIC)
			extra(Vector3.new(0.78, 0.16, 0.86), at(0, -0.35, 0), BONE, leg, FABRIC)
		end
		if gear.bracers then
			extra(Vector3.new(0.7, 0.6, 0.8), at(0, -0.3, 0), metal, arm, METAL)
			extra(Vector3.new(0.74, 0.12, 0.84), at(0, 0.02, 0), team, arm)
		end
		if gear.claws then
			for i = -1, 1 do
				extra(Vector3.new(0.1, 0.12, 0.7), at(side * 0.36, -0.55, -0.35 + i * 0.22) * turn(0.5, 0, 0), metal, arm, METAL)
			end
		end
		if gear.shins then
			extra(Vector3.new(0.62, 0.9, 0.16), at(0, -0.25, -0.44), metal, leg, METAL)
			extra(Vector3.new(0.5, 0.34, 0.26), at(0, 0.28, -0.44) * turn(0, 0, math.pi / 4), metal, leg, METAL)
		end
		if gear.pouches then
			extra(Vector3.new(0.4, 0.45, 0.35), at(side * 0.95, -0.72, 0.1), WOOD, torso, FABRIC)
		end
		if gear.belt then -- throwing stars kept at the waist
			extra(Vector3.new(0.36, 0.36, 0.08), at(side * 0.5, -0.62, -0.52) * turn(0, 0, 0.4), metal, torso, METAL)
			extra(Vector3.new(0.36, 0.36, 0.1), at(side * 0.5, -0.62, -0.52) * turn(0, 0, 0.4 + math.pi / 4), metal, torso, METAL)
		end
		if gear.tassets then -- hanging plates around the hips
			for i = 0, gear.tassets do
				extra(Vector3.new(0.62, 0.3, 0.12), at(side * 0.5, -0.95 - i * 0.24, -0.52 - i * 0.05) * turn(-0.15, 0, 0), if i % 2 == 0 then metal else team, torso, METAL)
				extra(Vector3.new(0.12, 0.3, 0.7), at(side * (0.92 + i * 0.05), -0.95 - i * 0.24, 0) * turn(0, 0, side * 0.15), if i % 2 == 0 then metal else team, torso, METAL)
			end
		end

		local pads = gear.shoulders or 0
		if pads >= 1 then
			piece(Vector3.new(0.85, 0.4, 0.95), at(side * 0.06, 0.75, 0), metal, arm, METAL)
		end
		if pads >= 2 then
			extra(Vector3.new(0.95, 0.26, 1.05), at(side * 0.16, 0.45, 0) * turn(0, 0, side * -0.15), team, arm, METAL)
			extra(Vector3.new(0.95, 0.2, 1.1), at(side * 0.2, 0.22, 0) * turn(0, 0, side * -0.2), metal, arm, METAL)
		end
		if pads >= 3 then
			for i = -1, 1 do
				extra(Vector3.new(0.2, 0.7, 0.2), at(side * 0.3, 1.15, i * 0.32) * turn(i * 0.25, 0, side * -0.45), if tier >= 7 then glow else BONE, arm, if tier >= 7 then NEON else nil)
			end
		end
		if pads >= 4 then
			piece(Vector3.new(1.15, 0.35, 1.25), at(side * 0.16, 1, 0) * turn(0, 0, side * 0.3), metal, arm, METAL)
			extra(Vector3.new(1.2, 0.1, 1.3), at(side * 0.18, 0.84, 0) * turn(0, 0, side * 0.3), glow, arm, NEON)
		end
		if pads >= 5 then
			for i = 0, 2 do -- fins sweeping up and back
				extra(Vector3.new(0.14, 1.5 - i * 0.3, 0.4), at(side * (0.5 + i * 0.2), 1.6 - i * 0.25, 0.25) * turn(0.3, 0, side * (-0.4 - i * 0.3)), metal, arm, METAL)
			end
		end
	end

	if gear.chest then
		piece(Vector3.new(1.5, 0.95, 0.2), at(0, 0.3, -0.45), metal, torso, METAL)
		for i = 0, gear.chest do
			extra(Vector3.new(1.4 - i * 0.12, 0.16, 0.26), at(0, 0.05 - i * 0.24, -0.47), if i % 2 == 0 then team else metal, torso, METAL)
		end
		if gear.chest >= 2 then
			extra(Vector3.new(1.5, 1.2, 0.2), at(0, 0.2, 0.45), metal, torso, METAL)
			extra(Vector3.new(1.1, 0.35, 1.05), at(0, 0.8, 0), metal, torso, METAL)
			extra(Vector3.new(0.42, 0.42, 0.1), at(0, 0.45, -0.57) * turn(0, 0, math.pi / 4), GOLD, torso, METAL)
		end
	end
	if tier >= 6 then
		for _, side in { -1, 1 } do
			extra(Vector3.new(0.1, 1, 0.24), at(side * 0.76, 0.3, -0.46), GOLD, torso, METAL)
			extra(Vector3.new(0.9, 0.1, 1), at(side * 0.06, 0.56, 0), GOLD, arms[side], METAL)
			extra(Vector3.new(0.66, 0.1, 0.18), at(0, 0.2, -0.45), GOLD, legs[side], METAL)
			extra(Vector3.new(0.72, 0.1, 0.82), at(0, -0.62, 0), GOLD, arms[side], METAL)
		end
		extra(Vector3.new(1.54, 0.1, 0.24), at(0, 0.8, -0.46), GOLD, torso, METAL)
		extra(Vector3.new(1.8, 0.12, 1), at(0, -0.42, 0), GOLD, torso, METAL)
	end
	if gear.gem then -- a glowing heart in the armour, with light running from it
		ball(0.5 + gear.gem * 0.08, Vector3.new(0, 0.45, -0.58), glow, torso, NEON)
		for _, side in { -1, 1 } do
			for i = 1, gear.gem * 2 do
				extra(Vector3.new(0.6, 0.07, 0.08), at(side * 0.42, 0.7 - i * 0.24, -0.6) * turn(0, 0, side * 0.5), glow, torso, NEON)
			end
		end
	end
	if gear.scarf then
		piece(Vector3.new(1.25, 0.4, 1.2), at(0, 0.95, 0), team, torso, FABRIC)
		for _, side in { -1, 1 } do
			extra(Vector3.new(0.35, 1.7, 0.1), at(side * 0.45, 0.45, 0.95) * turn(-0.5, 0, side * 0.25), team, torso, FABRIC)
		end
	end
	local cape = gear.cape or 0
	if cape >= 1 then
		piece(Vector3.new(1.7 + cape * 0.15, 2.4, 0.1), at(0, -0.4, 0.72) * turn(-0.18, 0, 0), team, torso, FABRIC)
	end
	if cape >= 2 then
		extra(Vector3.new(2.1, 0.14, 0.16), at(0, -1.55, 0.95) * turn(-0.18, 0, 0), metal, torso, METAL)
		for _, side in { -1, 1 } do
			extra(Vector3.new(0.12, 2.4, 0.14), at(side * (0.85 + cape * 0.07), -0.4, 0.73) * turn(-0.18, 0, 0), metal, torso, METAL)
			extra(Vector3.new(0.5, 0.8, 0.1), at(side * 0.55, -1.85, 1.03) * turn(-0.25, 0, side * 0.1), team, torso, FABRIC)
		end
	end
	if cape >= 3 then -- a high collar
		for _, side in { -1, 1 } do
			extra(Vector3.new(0.9, 1.1, 0.14), at(side * 0.62, 1.35, 0.6) * turn(0.25, side * -0.5, side * -0.2), team, torso, FABRIC)
			extra(Vector3.new(0.9, 0.12, 0.2), at(side * 0.72, 1.88, 0.72) * turn(0.25, side * -0.5, side * -0.2), metal, torso, METAL)
		end
	end

	---------------------------------------------------------------- head

	local masked = kind == "oni" or kind == "demon" -- wears its own face and shoulders
	if gear.plate and not masked then
		extra(Vector3.new(0.8, 0.3, 0.1), at(0, 0.4, -0.7), metal, skull, METAL)
		extra(Vector3.new(0.16, 0.16, 0.12), at(0, 0.4, -0.72) * turn(0, 0, math.pi / 4), team, skull)
	end
	if gear.mask and not masked then
		extra(Vector3.new(1.15, 0.45, 0.2), at(0, -0.34, -0.62), metal, skull, METAL)
		for i = -1, 1 do
			extra(Vector3.new(0.08, 0.28, 0.06), at(i * 0.25, -0.34, -0.74), DARK, skull)
		end
	end
	local function horns(height: number, width: number, lean: number, color: Color3)
		for _, side in { -1, 1 } do
			piece(Vector3.new(0.22, height, 0.22), at(side * width, 0.45 + height / 2, -0.35) * turn(0, 0, side * -lean), color, skull, METAL)
			extra(Vector3.new(0.14, height * 0.6, 0.14), at(side * (width + math.sin(lean) * height * 0.62), 0.45 + height * 1.15, -0.35) * turn(0, 0, side * (0.25 - lean)), color, skull, METAL)
		end
	end
	local helmet = head == "kabuto" or head == "crescent" or head == "oni"
	if head == "horns" then
		horns(0.7, 0.45, 0.4, metal)
	elseif helmet then
		piece(Vector3.new(1.5, 0.5, 1.45), at(0, 0.72, 0), metal, skull, METAL)
		extra(Vector3.new(1.1, 0.3, 1.05), at(0, 1.08, 0), metal, skull, METAL)
		extra(Vector3.new(1.6, 0.14, 0.5), at(0, 0.55, -0.85) * turn(-0.3, 0, 0), team, skull, METAL)
		for i = 0, 1 do -- neck guard
			extra(Vector3.new(1.8 + i * 0.25, 0.22, 0.4), at(0, 0.2 - i * 0.25, 0.75 + i * 0.12) * turn(0.5, 0, 0), if i == 0 then team else metal, skull, METAL)
		end
		for _, side in { -1, 1 } do
			extra(Vector3.new(0.2, 0.7, 1), at(side * 0.84, 0.15, 0.25) * turn(0, 0, side * 0.3), metal, skull, METAL)
		end
		horns(if head == "kabuto" then 0.8 else 1, 0.5, 0.5, GOLD)
		if head ~= "kabuto" then -- a crescent moon on the brow
			for i = -3, 3 do
				extra(Vector3.new(0.34, 0.2, 0.12), at(math.sin(i * 0.42) * 0.8, 1.75 - math.cos(i * 0.42) * 0.8, -0.72) * turn(0, 0, i * 0.42), glow, skull, NEON)
			end
		end
		if head == "oni" then
			piece(Vector3.new(1.25, 0.7, 0.25), at(0, -0.28, -0.66), Color3.fromRGB(150, 24, 30), skull)
			for _, side in { -1, 1 } do
				extra(Vector3.new(0.14, 0.5, 0.14), at(side * 0.38, -0.2, -0.84), BONE, skull)
				extra(Vector3.new(0.5, 0.14, 0.14), at(side * 0.32, 0.36, -0.78) * turn(0, 0, side * 0.4), DARK, skull)
			end
			extra(Vector3.new(0.5, 0.1, 0.1), at(0, -0.42, -0.82), DARK, skull)
		end
	elseif head == "crown" or head == "antlers" or head == "god" then
		piece(Vector3.new(1.55, 0.36, 1.5), at(0, 0.62, 0), metal, skull, METAL)
		extra(Vector3.new(1.25, 0.5, 0.25), at(0, -0.32, -0.64), metal, skull, METAL)
		local points = if head == "crown" then 10 elseif head == "antlers" then 12 else 14
		for i = 1, points do
			local tall = if i % 2 == 0 then 0.8 else 0.5
			extra(Vector3.new(0.2, tall, 0.14), turn(0, i / points * math.pi * 2, 0) * at(0, 0.75 + tall / 2, -0.74) * turn(0.12, 0, 0), if i % 2 == 0 then glow else metal, skull, if i % 2 == 0 then NEON else METAL)
		end
		horns(1.1, 0.55, 0.45, GOLD)
		for i = -3, 3 do
			extra(Vector3.new(0.34, 0.2, 0.12), at(math.sin(i * 0.42) * 0.8, 1.85 - math.cos(i * 0.42) * 0.8, -0.85) * turn(0, 0, i * 0.42), glow, skull, NEON)
		end
		if head ~= "crown" then
			for _, side in { -1, 1 } do -- branching spirit antlers
				piece(Vector3.new(0.18, 1.7, 0.18), at(side * 0.95, 1.5, 0.15) * turn(-0.3, 0, side * -0.6), glow, skull, NEON, 0.15)
				for i = 0, 2 do
					extra(Vector3.new(0.13, 0.8, 0.13), at(side * (1 + i * 0.25), 1.55 + i * 0.35, 0.1 - i * 0.1) * turn(0.3, 0, side * (0.3 - i * 0.1)), glow, skull, NEON, 0.15)
				end
			end
		end
		if head == "god" then
			disc(2.4, 0.06, at(0, 1.75, 0.1), glow, skull, NEON, 0.7)
			hoop(12, 1.3, 0.13, at(0, 1.75, 0.1), metal, skull, 0)
			for i = 1, 6 do
				local spot = turn(0, i / 6 * math.pi * 2, 0) * at(0, 2.15, -1.3)
				extra(Vector3.new(0.2, 0.6, 0.2), spot * turn(0, math.pi / 4, 0), glow, skull, NEON)
			end
		end
	end

	---------------------------------------------------------------- weapons in hand

	local function weapon(arm: BasePart, shape: string)
		local grip = at(0, -0.8, 0)
		local function bar(size: Vector3, x: number, y: number, z: number, color: Color3, material: Enum.Material?, tilt: number?)
			piece(size, grip * at(x, y, z) * turn(tilt or 0, 0, 0), color, arm, material)
		end
		local function small(size: Vector3, x: number, y: number, z: number, color: Color3, material: Enum.Material?, tilt: number?)
			extra(size, grip * at(x, y, z) * turn(tilt or 0, 0, 0), color, arm, material)
		end
		if shape == "stick" then
			bar(Vector3.new(0.2, 0.2, 2.8), 0, 0, -0.9, WOOD, Enum.Material.Wood)
			return
		end
		small(Vector3.new(0.2, 0.25, 0.9), 0, 0, -0.2, DARK, FABRIC)
		if shape == "kunai" or shape == "short" then
			local long = if shape == "kunai" then 0.9 else 1.6
			bar(Vector3.new(0.12, 0.3, long), 0, 0, -0.65 - long / 2, metal, METAL)
			small(Vector3.new(0.4, 0.4, 0.12), 0, 0, -0.65, DARK, METAL)
			return
		end
		if shape == "katana" or shape == "glow" or shape == "flame" then
			small(Vector3.new(0.5, 0.5, 0.12), 0, 0, -0.65, GOLD, METAL)
			small(Vector3.new(0.26, 0.3, 0.16), 0, 0, 0.3, GOLD, METAL)
			if shape == "katana" then
				bar(Vector3.new(0.12, 0.3, 2.6), 0, 0, -1.95, metal, METAL)
				small(Vector3.new(0.12, 0.21, 0.4), 0, 0.03, -3.25, metal, METAL, 0.5)
				return
			end
			bar(Vector3.new(0.14, 0.26, 2.8), 0, -0.05, -2.05, glow, NEON)
			small(Vector3.new(0.18, 0.14, 2.7), 0, 0.12, -2, metal, METAL)
			small(Vector3.new(0.14, 0.2, 0.5), 0, 0.02, -3.5, glow, NEON, 0.5)
			if shape == "flame" then
				for i = 0, 4 do -- tongues of fire along the blade
					small(Vector3.new(0.12, 0.6 - i % 2 * 0.15, 0.24), 0, 0.3, -1 - i * 0.5, glow, NEON, 0.7)
				end
			end
			return
		end
		-- great blades
		small(Vector3.new(1, 0.24, 0.2), 0, 0, -0.65, GOLD, METAL)
		small(Vector3.new(0.3, 1, 0.2), 0, 0, -0.65, GOLD, METAL)
		small(Vector3.new(0.3, 0.34, 0.2), 0, 0, 0.35, GOLD, METAL)
		bar(Vector3.new(0.16, 0.6, 3), 0, 0, -2.2, metal, METAL)
		bar(Vector3.new(0.12, 0.16, 3.1), 0, -0.36, -2.25, glow, NEON)
		small(Vector3.new(0.12, 0.16, 3.1), 0, 0.36, -2.25, glow, NEON)
		small(Vector3.new(0.14, 0.46, 0.46), 0, 0, -3.7, glow, NEON, math.pi / 4)
		for i = 0, 3 do -- runes
			small(Vector3.new(0.2, 0.18, 0.18), 0, 0, -1.2 - i * 0.6, glow, NEON, math.pi / 4)
		end
		if shape == "heaven" then
			for _, side in { -1, 1 } do
				for i = 0, 2 do -- winged guard, and shards drifting beside the blade
					extra(Vector3.new(0.12, 0.7 - i * 0.15, 0.16), grip * at(side * (0.5 + i * 0.16), 0.25 + i * 0.1, -0.7 + i * 0.12) * turn(0, 0, side * -0.8), metal, arm, METAL)
					small(Vector3.new(0.12, 0.3, 0.3), side * 0.42, 0, -1.5 - i * 0.75, glow, NEON, math.pi / 4)
				end
			end
		end
	end
	weapon(rightArm, gear.main)
	if gear.off then
		weapon(leftArm, gear.off)
	end

	---------------------------------------------------------------- weapons on the back

	local behind = if cape > 0 then 1 else 0.62
	local back = gear.back or 0
	local function sheathed(lean: number, z: number)
		local cf = at(0, 0.1, z) * turn(0, 0, lean)
		piece(Vector3.new(0.26, 2.8, 0.18), cf, DARK, torso)
		extra(Vector3.new(0.5, 0.12, 0.4), cf * at(0, 1.45, 0), GOLD, torso, METAL)
		extra(Vector3.new(0.2, 0.9, 0.2), cf * at(0, 1.95, 0), team, torso, FABRIC)
	end
	if back >= 1 then
		sheathed(0.7, behind)
	end
	if back >= 2 then
		sheathed(-0.7, behind + 0.18)
	end
	if back >= 3 then
		star(1.7, at(0, 0.3, behind + 0.4), metal, torso)
	end
	if back >= 4 then -- a spear and a war scythe
		for _, side in { -1, 1 } do
			local cf = at(0, 0.5, behind + 0.25) * turn(0, 0, side * 0.42)
			piece(Vector3.new(0.16, 5, 0.16), cf, WOOD, torso, Enum.Material.Wood)
			extra(Vector3.new(0.3, 0.14, 0.3), cf * at(0, 2.3, 0), GOLD, torso, METAL)
			if side == 1 then
				extra(Vector3.new(0.34, 1, 0.1), cf * at(0, 2.9, 0), metal, torso, METAL)
			else
				extra(Vector3.new(1.3, 0.3, 0.1), cf * at(-0.55, 2.5, 0) * turn(0, 0, 0.3), metal, torso, METAL)
			end
		end
	end
	local fan = gear.fan or 0
	for i = 1, fan do -- great swords spread behind like a peacock's tail
		local lean = (i - (fan + 1) / 2) / (fan - 1) * 2.7
		local cf = at(0, 0.5, behind + 0.5) * turn(0, 0, lean) * at(0, 1.7, 0)
		piece(Vector3.new(0.34, 2, 0.1), cf, metal, torso, METAL)
		extra(Vector3.new(0.1, 2.1, 0.14), cf, glow, torso, NEON)
		extra(Vector3.new(0.7, 0.14, 0.18), cf * at(0, -1, 0), GOLD, torso, METAL)
	end

	---------------------------------------------------------------- auras

	-- Two invisible hubs that turn opposite ways and carry whatever circles the ninja.
	local hubs: { Weld } = {}
	local hubParts: { Part } = {}
	if rank >= 13 then
		for i = 1, 2 do
			local p, weld = piece(Vector3.one * 0.1, at(0, 2.4, 0), WHITE, nil, nil, 1)
			hubs[i] = weld
			hubParts[i] = p
		end
	end
	local function circle(hub: number, i: number, count: number, radius: number, y: number): (CFrame, BasePart)
		return turn(0, i / count * math.pi * 2, 0) * at(0, y, -radius), hubParts[hub]
	end

	local ring = gear.ring or 0
	if ring >= 1 then -- light on the ground, in the owner's colour
		disc(2.6 + ring * 0.45, 0.06, at(0, 0.06, 0), team, nil, NEON, 0.72)
		hoop(8 + ring * 2, 1.35 + ring * 0.24, 0.1, at(0, 0.1, 0), if tier >= 3 then glow else team, nil, 0.1)
	end
	if ring >= 3 then
		hoop(8, 1.2, 0.08, at(0, 0.12, 0), team, nil, 0.1)
	end
	if ring >= 4 then
		for i = 1, 8 do
			extra(Vector3.new(0.3, 0.08, 0.3), turn(0, i / 8 * math.pi * 2, 0) * at(0, 0.14, -1.75) * turn(0, math.pi / 4, 0), WHITE, nil, NEON)
		end
	end
	for i = 1, gear.flames or 0 do
		local cf, hub = circle(2, i, gear.flames, 1.55 + ring * 0.14, -1.7)
		local tall = 0.6 + i % 3 * 0.25 + tier * 0.04
		extra(Vector3.new(0.26, tall, 0.26), cf * at(0, tall / 2 - 0.55, 0) * turn(0.25, math.pi / 4, 0), glow, hub, NEON, 0.35)
	end
	local halo = gear.halo or 0
	if halo >= 1 then
		local middle = at(0, 1, behind + 0.75) * turn(math.pi / 2, 0, 0)
		disc(2.6 + halo * 0.3, 0.05, middle, glow, torso, NEON, 0.78)
		hoop(12 + halo * 2, 1.45 + halo * 0.15, 0.13, middle, glow, torso, 0)
		if halo >= 2 then
			for i = 1, 8 do -- rays
				extra(Vector3.new(0.16, 0.1, 0.7 + halo * 0.1), middle * turn(0, i / 8 * math.pi * 2, 0) * at(0, 0, -2.1 - halo * 0.13), metal, torso, METAL)
			end
		end
		if halo >= 3 then
			hoop(14, 1.15, 0.1, middle, metal, torso, 0)
		end
		if halo >= 4 then
			for i = 1, 8 do
				extra(Vector3.new(0.34, 0.14, 0.34), middle * turn(0, (i + 0.5) / 8 * math.pi * 2, 0) * at(0, 0, -2.5) * turn(0, math.pi / 4, 0), glow, torso, NEON)
			end
		end
	end
	for i = 1, gear.stars or 0 do -- throwing stars circling low
		local cf, hub = circle(1, i, gear.stars, 2.1, -0.5)
		if full then
			star(0.75, cf * turn(math.pi / 2, 0, 0), metal, hub)
		end
	end
	for i = 1, gear.blades or 0 do -- spirit swords circling point down
		local cf, hub = circle(1, i + 0.5, gear.blades, 2.45, 0.7)
		extra(Vector3.new(0.3, 1.7, 0.1), cf, glow, hub, NEON, 0.15)
		extra(Vector3.new(0.7, 0.12, 0.18), cf * at(0, 0.9, 0), metal, hub, METAL)
		extra(Vector3.new(0.14, 0.5, 0.14), cf * at(0, 1.2, 0), DARK, hub)
	end
	for i = 1, gear.orbs or 0 do
		local cf, hub = circle(2, i, gear.orbs, 2.3, 1.9 + i % 2 * 0.5)
		ball(0.34, cf.Position, WHITE, hub, NEON)
		ball(0.6, cf.Position, glow, hub, NEON, 0.55)
	end
	for i = 1, gear.hoops or 0 do -- tilted rings like an orrery
		hoop(16, 2.25 + i * 0.2, 0.1, turn(0.5, 0, if i == 1 then 0.5 else -0.6), if i == 1 then glow else GOLD, hubParts[i], 0.1)
	end
	for i = 1, gear.pillars or 0 do
		local cf, hub = circle(2, i + 0.5, gear.pillars, 2.6, 0.2)
		extra(Vector3.new(0.09, 4.6, 0.09), cf, glow, hub, NEON, 0.6)
		extra(Vector3.new(0.26, 0.26, 0.26), cf * at(0, 2.5, 0) * turn(0.6, 0.6, 0), GOLD, hub, NEON, 0)
	end
	for pair = 1, gear.wings or 0 do
		for _, side in { -1, 1 } do
			local hinge = at(side * 0.4, 1 - pair * 0.4, behind + 0.6)
			for i = 0, 4 do -- feathers, longest at the top
				local long = 2.7 - i * 0.3 - pair * 0.2
				local cf = hinge * turn(0, side * -0.25, side * -(0.1 + pair * 0.45 + i * 0.24)) * at(0, long / 2 + 0.2, i * 0.04)
				if i % 2 == 0 then
					piece(Vector3.new(0.36, long, 0.06), cf, glow, torso, NEON, 0.3)
				else
					extra(Vector3.new(0.34, long, 0.06), cf, glow:Lerp(WHITE, 0.55), torso, NEON, 0.35)
				end
			end
		end
	end
	if gear.dragon then -- a spirit dragon coiled around the champion
		local hub = hubParts[1]
		local count = 30
		for i = 0, count do
			local t = i / count
			local a = t * math.pi * 3.4
			local reach = 2.35 - t * 0.35
			local size = 0.3 + math.sin(math.min(1, t * 1.3) * math.pi * 0.5) * 0.45
			local cf = turn(0, a, 0) * at(0, -2 + t * 4.6, -reach)
			ball(size, cf.Position, if i % 2 == 0 then glow else GOLD, hub, NEON, 0.1)
			if i % 3 == 1 then
				extra(Vector3.new(0.1, 0.4, 0.3), cf * at(0, size * 0.6, 0) * turn(0, math.pi / 2, 0.4), GOLD, hub, METAL)
			end
		end
		local face = turn(0, math.pi * 3.4 + 0.3, 0) * at(0, 2.75, -2.05) * turn(0, math.pi / 2, 0) -- looks along the coil
		extra(Vector3.new(0.9, 0.7, 1), face, metal, hub, METAL)
		extra(Vector3.new(0.6, 0.3, 0.8), face * at(0, 0.05, -0.8), metal, hub, METAL)
		extra(Vector3.new(0.55, 0.16, 0.7), face * at(0, -0.3, -0.75) * turn(-0.35, 0, 0), glow, hub, NEON)
		for _, side in { -1, 1 } do
			ball(0.24, (face * at(side * 0.4, 0.2, -0.45)).Position, Color3.fromRGB(255, 60, 60), hub, NEON)
			extra(Vector3.new(0.14, 0.14, 1), face * at(side * 0.3, 0.55, 0.6) * turn(0.5, 0, 0), GOLD, hub, METAL)
			extra(Vector3.new(0.06, 0.06, 1.1), face * at(side * 0.45, 0, -1) * turn(0, side * 0.9, 0), GOLD, hub, METAL)
			extra(Vector3.new(0.12, 0.5, 0.7), face * at(side * 0.5, 0.1, 0.5) * turn(0, side * 0.5, 0), glow, hub, NEON, 0.2)
		end
	end
	if full and rank >= 15 then -- drifting sparks, thicker with each level
		local sparks = Instance.new("ParticleEmitter")
		sparks.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		sparks.Color = ColorSequence.new(glow)
		sparks.LightEmission = 1
		sparks.Rate = 2 + (rank - 15) * 0.5
		sparks.Lifetime = NumberRange.new(0.8, 1.6)
		sparks.Speed = NumberRange.new(1.5, 4)
		sparks.SpreadAngle = Vector2.new(35, 35)
		sparks.Size = NumberSequence.new(0.35 * scale, 0)
		sparks.Parent = torso
	end

	---------------------------------------------------------------- black market fighters

	if kind == "ronin" or kind == "master" then -- a wide straw hat
		local straw = if kind == "master" then Color3.fromRGB(70, 40, 110) else Color3.fromRGB(222, 190, 120)
		for i, width in { 3, 2.1, 1.1 } do
			disc(width, 0.3, at(0, 0.5 + i * 0.26, 0), straw, skull)
		end
	elseif kind == "oni" then -- a demon mask with horns and heavy shoulders
		piece(Vector3.new(1.2, 0.5, 0.2), at(0, -0.32, -0.64), BONE, skull)
		for _, side in { -1, 1 } do
			piece(Vector3.new(0.32, 1.3, 0.32), at(side * 0.5, 1, -0.2) * turn(0, 0, -side * 0.35), BONE, skull)
			piece(Vector3.new(1, 0.9, 1.2), at(side * 1.2, 0.75, 0), cloth, torso)
		end
	end
	if kind == "demon" then -- curved horns, burning eyes, fangs, leathery wings and a barbed tail
		local hide, ember = Color3.fromRGB(58, 8, 14), Color3.fromRGB(255, 170, 40)
		piece(Vector3.new(1.3, 0.5, 0.24), at(0, -0.34, -0.62), hide, skull)
		piece(Vector3.new(1.3, 0.2, 0.3), at(0, 0.38, -0.62), hide, skull) -- heavy brow
		for _, side in { -1, 1 } do
			piece(Vector3.new(0.4, 0.17, 0.12), at(side * 0.3, 0.14, -0.7) * turn(0, 0, side * 0.35), ember, skull, NEON)
			extra(Vector3.new(0.13, 0.42, 0.13), at(side * 0.34, -0.42, -0.78), BONE, skull)
			piece(Vector3.new(0.4, 0.8, 0.4), at(side * 0.62, 0.8, -0.1) * turn(0, 0, -side * 0.75), BONE, skull)
			piece(Vector3.new(0.3, 0.8, 0.3), at(side * 0.98, 1.34, -0.14) * turn(0, 0, -side * 0.1), BONE, skull)
			extra(Vector3.new(0.18, 0.55, 0.18), at(side * 0.9, 1.9, -0.2) * turn(0, 0, side * 0.45), ember, skull, NEON)
			extra(Vector3.new(0.34, 0.9, 0.34), at(side * 1.25, 1.25, 0) * turn(0, 0, -side * 0.5), BONE, torso) -- shoulder spikes
			local hinge = at(side * 0.45, 0.7, 0.75)
			piece(Vector3.new(0.2, 3, 0.2), hinge * turn(0, side * -0.3, -side * 0.9) * at(0, 1.5, 0), hide, torso)
			for i = 0, 3 do -- skin stretched between the wing's fingers
				local long = 2.9 - i * 0.45
				local cf = hinge * turn(0, side * -0.3, -side * (1.05 + i * 0.3)) * at(0, long / 2 + 0.1, 0.03 * i)
				piece(Vector3.new(0.85, long, 0.07), cf, if i % 2 == 0 then cloth else hide, torso, FABRIC)
				extra(Vector3.new(0.1, long + 0.35, 0.12), cf * at(-side * 0.4, 0.1, 0), glow, torso, NEON)
			end
		end
		for i = 0, 4 do -- tail
			extra(Vector3.new(0.3 - i * 0.03, 0.3 - i * 0.03, 0.7), at(0, -1 - math.sin(i * 0.6) * 0.5, 0.8 + i * 0.5) * turn(0.3 - i * 0.2, 0, 0), cloth, torso)
		end
		extra(Vector3.new(0.6, 0.12, 0.6), at(0, -1.25, 3.3) * turn(0, math.pi / 4, 0), glow, torso, NEON)
		disc(3.6, 0.1, at(0, 0.1, 0), glow, nil, NEON, 0.6)
	end
	if kind == "master" then
		disc(4.2, 0.2, at(0, 0.15, 0), (fighter :: any).color, nil, NEON, 0.4)
	end

	---------------------------------------------------------------- name tag

	local gui = Instance.new("BillboardGui")
	gui.Name = "Tag"
	gui.Size = UDim2.fromScale(if kind then 7 else 4, 1.5)
	gui.StudsOffsetWorldSpace = Vector3.new(0, (if rank >= 31 then 7.4 elseif rank >= 16 then 6.6 else 5.6) * scale, 0)
	gui.MaxDistance = if NinjaModel.low then 90 else 160
	gui.LightInfluence = 0
	gui.Adornee = root
	gui.Parent = root
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 0.72)
	label.Font = (Enum.Font :: any)[Config.FONT]
	label.TextScaled = true
	label.TextColor3 = if fighter then fighter.color elseif tier >= 2 then glow:Lerp(WHITE, 0.4) else WHITE
	label.Text = if fighter then (fighter.name or Config.Market[kind :: string].name) .. " " .. level else "Lv " .. level
	label.Parent = gui
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 2
	stroke.Color = DARK
	stroke.Parent = label
	local bar = Instance.new("Frame")
	bar.Position = UDim2.fromScale(0.1, 0.78)
	bar.Size = UDim2.fromScale(0.8, 0.2)
	bar.BackgroundColor3 = DARK
	bar.BorderSizePixel = 0
	bar.Visible = false
	bar.Parent = gui
	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(1, 1)
	fill.BackgroundColor3 = Color3.fromRGB(110, 230, 110)
	fill.BorderSizePixel = 0
	fill.Parent = bar

	---------------------------------------------------------------- moving

	local joints = { leftLeg, rightLeg, leftWeld, rightWeld }
	local rest = {}
	for i, weld in joints do
		rest[i] = weld.C0
	end
	-- Swings a limb from its top end, like a hip or a shoulder.
	local hinge = at(0, 0.7 * scale, 0)
	local function swing(i: number, angle: number)
		joints[i].C0 = rest[i] * hinge * CFrame.Angles(angle, 0, 0) * hinge:Inverse()
	end
	local torsoRest = torsoWeld.C0
	local hips = at(0, -0.85 * scale, 0)
	-- Moves the limbs, and returns how far the whole ninja has jumped, dashed or spun from where they stand.
	local function pose(state: string, clock: number, attack: number): CFrame
		if state == "walk" then
			local s = math.sin(clock * 11) * 0.75
			swing(1, s)
			swing(2, -s)
			swing(3, -s * 0.6)
			swing(4, s * 0.6)
		elseif state == "fight" then
			local now = Strikes.pose(rank, attack, scale)
			swing(1, now.legs[1])
			swing(2, now.legs[2])
			swing(3, now.arms[1])
			swing(4, now.arms[2])
			torsoWeld.C0 = torsoRest * hips * CFrame.Angles(now.lean, now.twist, 0) * hips:Inverse()
			return now.offset
		else
			for i = 1, 4 do
				swing(i, 0)
			end
		end
		torsoWeld.C0 = torsoRest
		return CFrame.identity
	end
	local function spin(clock: number)
		if full and hubs[1] then
			local middle = at(0, (2.4 + math.sin(clock * 1.5) * 0.1) * scale, 0)
			hubs[1].C0 = middle * CFrame.Angles(0, clock * 1.1, 0)
			hubs[2].C0 = middle * CFrame.Angles(0, -clock * 0.7, 0)
		end
	end

	return { model = model, root = root, pose = pose, spin = spin, bar = bar, fill = fill, scale = scale }
end

return NinjaModel
