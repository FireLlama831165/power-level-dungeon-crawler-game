--!strict
-- Every city's own flag: its colours, pattern, tails and emblem, all drawn with parts.
-- Shapes are laid out on a 9 wide by 12 tall cloth, with 0, 0 in the middle.
local Config = require(game:GetService("ReplicatedStorage").Shared.Config) :: any

local Flags = {}

type Shape = { round: boolean, x: number, y: number, w: number, h: number, turn: number, color: Color3 }
type Design = { second: Color3, tails: number, pattern: { Shape }, emblem: { Shape } }

local CREAM = Color3.fromRGB(252, 246, 230)
local GOLD = Color3.fromRGB(255, 205, 70)
local NAVY = Color3.fromRGB(24, 44, 92)

local function box(x: number, y: number, w: number, h: number, turn: number, color: Color3): Shape
	return { round = false, x = x, y = y, w = w, h = h, turn = turn, color = color }
end
local function dot(x: number, y: number, size: number, color: Color3): Shape
	return { round = true, x = x, y = y, w = size, h = size, turn = 0, color = color }
end
-- Repeats a shape around the middle, turning it each time.
local function around(count: number, distance: number, w: number, h: number, turn: number, color: Color3): { Shape }
	local shapes = {}
	for i = 0, count - 1 do
		local angle = i / count * 360
		local a = math.rad(angle)
		table.insert(shapes, box(-math.sin(a) * distance, math.cos(a) * distance, w, h, angle + turn, color))
	end
	return shapes
end
local function join(...: { Shape }): { Shape }
	local all = {}
	for _, list in { ... } do
		table.move(list, 1, #list, #all + 1, all)
	end
	return all
end
local function petals(count: number, distance: number, size: number, color: Color3): { Shape }
	local shapes = {}
	for i = 0, count - 1 do
		local a = i / count * math.pi * 2
		table.insert(shapes, dot(math.sin(a) * distance, math.cos(a) * distance, size, color))
	end
	return shapes
end

-- Worn above the emblem by the strongest player's flags.
local CROWN: { Shape } = (function()
	local gold = {
		box(0, -0.75, 4.4, 0.9, 0, GOLD),
		box(-1.8, 0.1, 0.8, 1.5, 8, GOLD),
		box(0, 0.25, 0.95, 1.8, 0, GOLD),
		box(1.8, 0.1, 0.8, 1.5, -8, GOLD),
		dot(-1.95, 0.95, 0.85, GOLD),
		dot(0, 1.3, 1, GOLD),
		dot(1.95, 0.95, 0.85, GOLD),
	}
	local shapes = {}
	for _, shape in gold do -- the same shapes, darker and a little bigger, make an outline
		local edge = table.clone(shape)
		edge.w += 0.4
		edge.h += 0.4
		edge.color = Color3.fromRGB(60, 34, 10)
		table.insert(shapes, edge)
	end
	table.move(gold, 1, #gold, #shapes + 1, shapes)
	table.insert(shapes, dot(-1.35, -0.75, 0.55, Color3.fromRGB(230, 50, 60)))
	table.insert(shapes, dot(0, -0.75, 0.6, Color3.fromRGB(60, 140, 255)))
	table.insert(shapes, dot(1.35, -0.75, 0.55, Color3.fromRGB(230, 50, 60)))
	return shapes
end)()

local function color(lane: number): Color3
	return Config.CityColors[lane]
end

local EMBER_DARK = Color3.fromRGB(110, 22, 22)
local FLAME = Color3.fromRGB(255, 150, 40)
local FROST_DEEP = Color3.fromRGB(34, 92, 168)
local JADE_DARK = Color3.fromRGB(18, 82, 50)
local SHADOW_DARK = Color3.fromRGB(48, 20, 84)
local SUN_DEEP = Color3.fromRGB(226, 96, 24)
local BLOSSOM_DEEP = Color3.fromRGB(186, 44, 112)

local designs: { Design } = {
	{ -- Ember: a flame over dark side bands
		second = EMBER_DARK,
		tails = 2,
		pattern = { box(-4, 0, 1, 12, 0, EMBER_DARK), box(4, 0, 1, 12, 0, EMBER_DARK) },
		emblem = {
			dot(0, -1.1, 4.4, FLAME),
			box(0, 0.45, 3.1, 3.1, 45, FLAME),
			box(0.35, 2, 1.5, 2.6, 18, FLAME),
			box(-1.55, 0.7, 1.1, 2.4, 14, FLAME),
			box(1.6, 0.3, 1.1, 2.2, -14, FLAME),
			dot(0, -1.6, 2.5, GOLD),
			box(0, -0.7, 1.75, 1.75, 45, GOLD),
			dot(0, -2, 1.3, CREAM),
		},
	},
	{ -- Frost: a snowflake between deep blue bands
		second = FROST_DEEP,
		tails = 3,
		pattern = { box(0, 5.2, 9, 1.6, 0, FROST_DEEP), box(0, -5.2, 9, 1.6, 0, FROST_DEEP), dot(0, 0, 7.6, FROST_DEEP) },
		emblem = join(
			{ box(0, 0, 0.55, 6.6, 0, CREAM), box(0, 0, 0.55, 6.6, 60, CREAM), box(0, 0, 0.55, 6.6, 120, CREAM) },
			(function()
				local tips = {}
				for i = 0, 5 do
					local angle = i * 60
					local a = math.rad(angle)
					for _, side in { -1, 1 } do
						local x = -math.sin(a) * 2.35 + math.cos(a) * side * 0.5
						local y = math.cos(a) * 2.35 + math.sin(a) * side * 0.5
						table.insert(tips, box(x, y, 0.4, 1.4, angle - side * 45, CREAM))
					end
				end
				return tips
			end)(),
			{ box(0, 0, 1.2, 1.2, 45, color(2)) }
		),
	},
	{ -- Jade: bamboo on a dark round
		second = JADE_DARK,
		tails = 1,
		pattern = { box(0, 5.5, 9, 1, 0, GOLD), box(0, -5.5, 9, 1, 0, GOLD), dot(0, 0, 7.4, JADE_DARK) },
		emblem = {
			box(-0.5, -2.1, 0.95, 1.9, 0, CREAM),
			box(-0.5, 0, 0.95, 1.9, 0, CREAM),
			box(-0.5, 2.1, 0.95, 1.9, 0, CREAM),
			box(1, -1.9, 0.6, 2, 0, CREAM),
			box(1, 0.2, 0.6, 1.8, 0, CREAM),
			box(-1.75, 1.5, 0.6, 2.4, 55, color(3)),
			box(-1.8, -0.5, 0.6, 2.2, 75, color(3)),
			box(2, 1.7, 0.6, 2.2, -50, color(3)),
			box(1.5, 2.3, 0.6, 2, -20, color(3)),
			box(2.1, -0.5, 0.6, 1.9, -75, color(3)),
		},
	},
	{ -- Storm: a lightning bolt under a cloud
		second = NAVY,
		tails = 2,
		pattern = { box(-2.25, 0, 4.5, 12, 0, NAVY) },
		emblem = {
			box(0.75, 0.2, 1.3, 3, -28, GOLD),
			box(0, -0.9, 2.9, 0.95, 12, GOLD),
			box(-0.65, -2.3, 0.95, 2.9, -28, GOLD),
			dot(-1.7, 2, 2.3, CREAM),
			dot(0, 2.6, 3, CREAM),
			dot(1.8, 2, 2.2, CREAM),
			box(0, 1.45, 3.9, 1.2, 0, CREAM),
		},
	},
	{ -- Shadow: a crescent moon and star
		second = SHADOW_DARK,
		tails = 3,
		pattern = { box(0, 0, 7.4, 10.4, 0, SHADOW_DARK) },
		emblem = {
			dot(-0.3, 0, 5.4, CREAM),
			dot(1, 0.35, 5, SHADOW_DARK),
			box(1.1, 0.5, 1.5, 1.5, 0, color(5)),
			box(1.1, 0.5, 1.5, 1.5, 45, color(5)),
			box(1.1, 0.5, 0.6, 0.6, 45, CREAM),
		},
	},
	{ -- Sun: a blazing sun above stripes
		second = SUN_DEEP,
		tails = 1,
		pattern = { box(0, -4.1, 9, 0.8, 0, SUN_DEEP), box(0, -5.5, 9, 1, 0, SUN_DEEP) },
		emblem = join(
			around(8, 2.6, 0.9, 1.5, 0, SUN_DEEP),
			around(8, 2.5, 0.8, 0.8, 45, CREAM),
			{ dot(0, 0, 4, SUN_DEEP), dot(0, 0, 3, GOLD), dot(-0.6, 0.3, 0.5, SUN_DEEP), dot(0.6, 0.3, 0.5, SUN_DEEP), box(0, -0.55, 1.1, 0.3, 0, SUN_DEEP) }
		),
	},
	{ -- Blossom: a cherry blossom
		second = BLOSSOM_DEEP,
		tails = 3,
		pattern = { box(0, -5, 9, 1.8, 0, BLOSSOM_DEEP), dot(-3, -4.3, 2.9, BLOSSOM_DEEP), dot(0, -4.3, 2.9, BLOSSOM_DEEP), dot(3, -4.3, 2.9, BLOSSOM_DEEP) },
		emblem = join(
			petals(5, 1.75, 2.7, CREAM),
			around(5, 1.35, 0.25, 1.5, 0, BLOSSOM_DEEP),
			petals(5, 2.1, 0.5, BLOSSOM_DEEP),
			{ dot(0, 0, 1.3, GOLD) }
		),
	},
	{ -- Tide: a curling wave
		second = NAVY,
		tails = 2,
		pattern = { box(0, -4.3, 9, 3.4, 0, NAVY) },
		emblem = {
			dot(-0.5, 0.3, 5.4, CREAM),
			dot(0.5, 0, 4.2, color(8)),
			dot(1.5, 1.9, 1.5, CREAM),
			dot(0.95, 1.2, 1, CREAM),
			dot(-3, -2.4, 2.2, CREAM),
			dot(-1, -2.4, 2.2, CREAM),
			dot(1, -2.4, 2.2, CREAM),
			dot(3, -2.4, 2.2, CREAM),
			dot(-3, -2.9, 2.2, NAVY),
			dot(-1, -2.9, 2.2, NAVY),
			dot(1, -2.9, 2.2, NAVY),
			dot(3, -2.9, 2.2, NAVY),
		},
	},
}

local function plain(name: string, size: Vector3, cf: CFrame, c: Color3, material: Enum.Material): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = false
	p.Size = size
	p.CFrame = cf
	p.Color = c
	p.Material = material
	return p
end

-- Later shapes are slightly thicker, so each one shows in front of the last on both sides.
local function draw(parent: Instance, name: string, frame: CFrame, shapes: { Shape }, scale: number, thickness: number)
	for i, shape in shapes do
		local depth = thickness + i * 0.03
		local cf = frame * CFrame.new(shape.x * scale, shape.y * scale, 0) * CFrame.Angles(0, 0, math.rad(shape.turn))
		if shape.round then
			local p = plain(name, Vector3.new(depth, shape.w * scale, shape.w * scale), cf * CFrame.Angles(0, math.pi / 2, 0), shape.color, Enum.Material.SmoothPlastic)
			p.Shape = Enum.PartType.Cylinder
			p.Parent = parent
		else
			plain(name, Vector3.new(shape.w * scale, shape.h * scale, depth), cf, shape.color, Enum.Material.SmoothPlastic).Parent = parent
		end
	end
end

-- Just the emblem, for banners and signs.
function Flags.emblem(parent: Instance, frame: CFrame, lane: number, scale: number, thickness: number)
	draw(parent, "Emblem", frame, designs[lane].emblem, scale, thickness)
end

-- A whole flag centred on `frame`. Lane 0 is the bare grey flag of an unclaimed base.
-- `drop` is how far down the pole it starts when it is being raised.
function Flags.build(parent: Instance, frame: CFrame, lane: number, scale: number, drop: number, crowned: boolean?): Model
	local model = Instance.new("Model")
	model.Name = "Flag"
	local design: Design? = designs[lane]
	local cloth = if design then color(lane) else Config.NEUTRAL_COLOR
	local main = plain("Cloth", Vector3.new(9, 12, 0.25) * scale, frame, cloth, Enum.Material.Fabric)
	main.Parent = model
	model.PrimaryPart = main
	if design then
		local count = design.tails
		local width = 9 / (count * 2 - 1)
		for i = 0, count - 1 do
			local x = if count == 1 then 0 else -4.5 + width / 2 + i * width * 2
			local wide = if count == 1 then 4 else width
			plain("Tail", Vector3.new(wide, 2.2, 0.25) * scale, frame * CFrame.new(x * scale, -7.1 * scale, 0), design.second, Enum.Material.Fabric).Parent = model
		end
		draw(model, "Pattern", frame, design.pattern, scale, 0.3)
		draw(model, "Emblem", frame * CFrame.new(0, (if crowned then -1.2 else 0.3) * scale, 0), design.emblem, scale * (if crowned then 0.82 else 0.95), 0.45)
		if crowned then
			draw(model, "FlagCrown", frame * CFrame.new(0, 3.65 * scale, 0), CROWN, scale, 1)
		end
		for _, y in { 5.9, -5.9 } do
			plain("Trim", Vector3.new(9.3, 0.4, 1.05) * scale, frame * CFrame.new(0, y * scale, 0), GOLD, Enum.Material.Metal).Parent = model
		end
	end
	model:SetAttribute("Drop", drop)
	model:SetAttribute("RaisedAt", workspace:GetServerTimeNow())
	model:SetAttribute("Parts", #model:GetChildren())
	model.Parent = parent
	return model
end

return Flags
