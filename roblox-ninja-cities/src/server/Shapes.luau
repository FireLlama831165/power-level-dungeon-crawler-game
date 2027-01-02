--!strict
-- The building blocks the map is made from: colors, parts, balls, columns, beams and signs.
local Config = require(game:GetService("ReplicatedStorage").Shared.Config) :: any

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
local GROUND = 0.5 -- height of the paved areas everything stands on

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

return {
	STONE = STONE,
	DARK_WOOD = DARK_WOOD,
	PAPER = PAPER,
	GOLD = GOLD,
	DARK_STONE = DARK_STONE,
	ROAD = ROAD,
	LIGHT = LIGHT,
	IRON = IRON,
	M = M,
	random = random,
	GROUND = GROUND,
	part = part,
	disc = disc,
	deco = deco,
	ball = ball,
	column = column,
	beam = beam,
	shade = shade,
	laneFrame = laneFrame,
	sign = sign,
}
