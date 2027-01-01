--!strict
-- The little 3D scenes on the shop cards. They are built from parts, so there is nothing to upload,
-- and the fighters are the very ninjas you would get.
local RunService = game:GetService("RunService")
local NinjaModel = require(script.Parent.NinjaModel) :: any

local Pictures = { low = false } -- low: the scenes stand still, for phones

local at = CFrame.new
local function turn(x: number, y: number, z: number): CFrame
	return CFrame.Angles(x, y, z)
end

local GOLD = Color3.fromRGB(255, 196, 48)
local BRIGHT = Color3.fromRGB(255, 228, 120)
local DEEP = Color3.fromRGB(196, 124, 20)
local HOLE = Color3.fromRGB(110, 66, 10)
local WOOD = Color3.fromRGB(126, 74, 40)
local IRON = Color3.fromRGB(74, 70, 84)
local RED = Color3.fromRGB(196, 44, 40)
local PAPER = Color3.fromRGB(244, 228, 190)
local M = Enum.Material

type Scene = { parts: Model, distance: number, height: number, side: number } -- where the camera sits, looking at (0, height, 0)

local function piece(model: Instance, size: Vector3, cf: CFrame, color: Color3, shape: Enum.PartType?, material: Enum.Material?, clear: number?): Part
	local p = Instance.new("Part")
	p.Shape = shape or Enum.PartType.Block
	p.Size = size
	p.Color = color
	p.Material = material or M.SmoothPlastic
	p.Transparency = clear or 0
	p.Anchored = true
	p.CFrame = cf
	p.Parent = model
	return p
end

-- A coin whose face points along the Y axis of `cf`.
local function coin(model: Instance, cf: CFrame, size: number)
	local flat = cf * turn(0, 0, math.pi / 2)
	local disc = Enum.PartType.Cylinder
	piece(model, Vector3.new(0.2, 2, 2) * size, flat, DEEP, disc)
	piece(model, Vector3.new(0.26, 1.72, 1.72) * size, flat, GOLD, disc)
	piece(model, Vector3.new(0.6, 0.3, 0.6) * size, cf, BRIGHT)
	piece(model, Vector3.new(0.4, 0.34, 0.4) * size, cf, HOLE)
end

local function coinStack(model: Instance, x: number, z: number, count: number)
	for i = 1, count do
		coin(model, at(x + math.sin(i * 2.3) * 0.07, 0.12 + (i - 1) * 0.25, z + math.cos(i * 1.7) * 0.07) * turn(0, i, 0), 0.8)
	end
end

-- A six-sided crystal with a point. Three boxes crossed at 60 degrees make the sides, and a cube standing on its
-- corner fits them exactly, so every edge is a clean straight line.
local CORNER_UP = turn(-math.atan(math.sqrt(2)), 0, 0) * turn(0, -math.pi / 4, 0)
local function crystal(model: Instance, cf: CFrame, size: number)
	local radius, tall = 0.5 * size, 1.9 * size
	local cube = radius / math.sqrt(2 / 3)
	for i, color in { Color3.fromRGB(150, 74, 240), Color3.fromRGB(190, 116, 255), Color3.fromRGB(122, 50, 212) } do
		piece(model, Vector3.new(radius * math.sqrt(3), tall, radius), cf * at(0, tall / 2, 0) * turn(0, i * math.pi / 3, 0), color)
	end
	piece(model, Vector3.one * cube, cf * at(0, tall + cube * 0.289, 0) * CORNER_UP, Color3.fromRGB(206, 146, 255))
end

-- An open treasure chest, 3.4 wide, for something to be heaped in.
local function chest(model: Instance, wood: Color3, metal: Color3)
	piece(model, Vector3.new(3.4, 1.4, 2.2), at(0, 0.7, 0), wood, nil, M.Wood)
	piece(model, Vector3.new(3, 0.1, 1.8), at(0, 1.42, 0), Color3.fromRGB(40, 24, 18))
	for _, x in { -1.45, 0, 1.45 } do
		piece(model, Vector3.new(0.34, 1.5, 2.32), at(x, 0.72, 0), metal, nil, M.Metal)
	end
	piece(model, Vector3.new(3.5, 0.2, 2.3), at(0, 1.34, 0), metal, nil, M.Metal)
	piece(model, Vector3.new(0.6, 0.7, 0.2), at(0, 1.05, -1.2), BRIGHT, nil, M.Metal)
	piece(model, Vector3.new(0.18, 0.3, 0.24), at(0, 1, -1.22), HOLE)
	local lid = at(0, 1.5, 1.1) * turn(-0.35, 0, 0)
	piece(model, Vector3.new(3.4, 1.7, 0.4), lid * at(0, 0.85, 0.2), wood, nil, M.Wood)
	piece(model, Vector3.new(2.9, 1.3, 0.1), lid * at(0, 0.8, -0.03), Color3.fromRGB(64, 34, 24))
	for _, x in { -1.45, 0, 1.45 } do
		piece(model, Vector3.new(0.34, 1.8, 0.5), lid * at(x, 0.86, 0.2), metal, nil, M.Metal)
	end
end

local function pouch(model: Instance, cloth: Color3, tie: Color3)
	local ball, tube = Enum.PartType.Ball, Enum.PartType.Cylinder
	piece(model, Vector3.one * 2.5, at(0, 1.1, 0), cloth, ball, M.Fabric)
	piece(model, Vector3.one * 2, at(-0.5, 0.85, 0), cloth, ball, M.Fabric)
	piece(model, Vector3.one * 2, at(0.5, 0.85, 0), cloth, ball, M.Fabric)
	piece(model, Vector3.new(0.5, 1.3, 1.3), at(0, 2.3, 0) * turn(0, 0, math.pi / 2), tie, tube)
	piece(model, Vector3.new(0.5, 1.9, 1.9), at(0, 2.65, 0) * turn(0, 0, math.pi / 2), cloth, tube, M.Fabric)
	piece(model, Vector3.new(0.1, 1.6, 1.6), at(0, 2.9, 0) * turn(0, 0, math.pi / 2), Color3.fromRGB(40, 24, 18), tube)
	for _, side in { -1, 1 } do
		piece(model, Vector3.new(0.14, 0.9, 0.14), at(side * 0.2, 1.9, -0.95) * turn(0.15, 0, side * 0.3), tie)
	end
end

-- Puts a ninja in the scene. Joints do nothing inside a picture, so every piece is placed by hand.
local function ninja(model: Instance, level: number, owner: number, kind: string?, place: CFrame, size: number, state: string, clock: number)
	local built = NinjaModel.build(level, owner, kind, true)
	built.pose(state, clock, 0)
	built.spin(0.6)
	local function find(p: BasePart): CFrame
		local weld = p:FindFirstChildOfClass("Weld")
		return if weld then find(weld.Part0 :: BasePart) * weld.C0 else CFrame.identity
	end
	local shrink = size / built.scale
	for _, p in built.model:GetChildren() do
		if p:IsA("BasePart") and p ~= built.root then
			local cf = find(p)
			piece(model, p.Size * shrink, place * at(cf.Position * shrink) * cf.Rotation, p.Color, (p :: Part).Shape, p.Material, p.Transparency)
		end
	end
	built.model:Destroy()
end

local function glowDisc(model: Instance, cf: CFrame, width: number, color: Color3)
	piece(model, Vector3.new(0.1, width, width), cf * turn(0, 0, math.pi / 2), color, Enum.PartType.Cylinder, M.Neon, 0.35)
end

-- Every scene faces -Z, where the camera is.
local SCENES: { [string]: (Model, number, number) -> (number, number, number) } = {
	-- Each returns the camera's distance, the height it looks at, and how far round to the side it starts.
	riches = function(model) -- two great coins over a heap
		coin(model, at(-0.75, 2.2, 0.5) * turn(math.pi / 2, 0, 0.1) * turn(0, 0.2, 0), 1.25)
		coin(model, at(0.85, 1.75, -0.45) * turn(math.pi / 2, 0, -0.1) * turn(0, -0.15, 0), 1.25)
		for i = 1, 11 do
			coin(model, at(math.sin(i * 2.4) * (0.5 + i * 0.13), 0.15 + i % 3 * 0.12, math.cos(i * 2.4) * 0.9 - 0.3) * turn(math.sin(i) * 0.35, i, math.cos(i * 2) * 0.35), 0.62)
		end
		return 9.2, 1.7, 0.15
	end,
	swift = function(model, _, owner) -- a ninja at a dead run, trailing wind
		ninja(model, 9, owner, nil, at(0.5, 0, 0) * turn(0, 0.9, 0) * turn(-0.25, 0, 0), 1, "walk", 0.14)
		for i = 1, 7 do
			local y = 0.6 + i * 0.55
			piece(model, Vector3.new(0.12, 0.12, 2.2 + i % 3), at(0.5, 0, 0) * turn(0, 0.9, 0) * at(math.sin(i * 2) * 0.9, y, 2.6 + i % 2 * 0.7), Color3.fromRGB(150, 225, 255), nil, M.Neon, 0.25)
		end
		glowDisc(model, at(0.5, 0.05, 0), 3, Color3.fromRGB(110, 200, 255))
		return 12.5, 2.3, 0
	end,
	merger = function(model, _, owner) -- two small ones become a big one
		ninja(model, 18, owner, nil, at(0, 0, 1.2) * turn(0, 0.1, 0), 1.15, "idle", 0)
		ninja(model, 4, owner, nil, at(-2.1, 0, -1.2) * turn(0, -0.35, 0), 0.62, "idle", 0)
		ninja(model, 4, owner, nil, at(2.1, 0, -1.2) * turn(0, 0.35, 0), 0.62, "idle", 0)
		glowDisc(model, at(0, 0.04, 0), 5.6, Color3.fromRGB(196, 120, 255))
		return 16.5, 2.55, 0
	end,
	coins_small = function(model)
		pouch(model, Color3.fromRGB(150, 84, 46), Color3.fromRGB(255, 214, 110))
		coin(model, at(0.1, 3.1, -0.1) * turn(1.1, 0.3, 0.2), 0.62)
		coin(model, at(-0.5, 2.95, 0.1) * turn(0.8, 0, 0.6), 0.55)
		for i = 1, 6 do
			coin(model, at(-1.9 + i * 0.62, 0.12 + i % 2 * 0.12, -1.35 - i % 3 * 0.25) * turn(i % 2 * 0.25, i, 0.1), 0.5)
		end
		return 9.6, 1.5, 0.1
	end,
	coins_large = function(model)
		chest(model, WOOD, GOLD)
		for i = 1, 20 do
			local reach = 1.25 * math.sqrt(i / 20)
			coin(model, at(math.sin(i * 2.4) * reach, 2.15 - reach * 0.55, math.cos(i * 2.4) * reach * 0.6) * turn(math.sin(i * 1.3) * 0.6, i, math.cos(i * 2.1) * 0.6), 0.5)
		end
		coin(model, at(0, 2.75, -0.1) * turn(math.pi / 2 - 0.15, 0, 0), 0.72)
		coinStack(model, -1.75, -1.75, 4)
		coinStack(model, 1.75, -1.75, 2)
		return 10.6, 1.6, 0.15
	end,
	tokens_small = function(model)
		crystal(model, at(0, 0, 0), 1.35)
		crystal(model, at(-0.75, 0, -0.35) * turn(0.1, 0.4, 0.4), 0.95)
		crystal(model, at(0.8, 0, -0.3) * turn(0.1, 0.9, -0.42), 0.85)
		crystal(model, at(0.15, 0, -0.95) * turn(-0.45, 0.2, 0), 0.6)
		glowDisc(model, at(0, 0.03, 0), 3.4, Color3.fromRGB(150, 70, 240))
		return 9, 1.55, 0.1
	end,
	tokens_large = function(model)
		chest(model, Color3.fromRGB(70, 40, 104), Color3.fromRGB(206, 170, 255))
		for i = 1, 9 do
			local x = (i - 5) * 0.31
			crystal(model, at(x, 1.1, math.cos(i * 2.2) * 0.45) * turn(math.sin(i * 1.9) * 0.25, i, -x * 0.35), 0.72 + math.cos(x) * 0.35)
		end
		crystal(model, at(-1.9, 0, -1.5) * turn(0, 0.3, 0.2), 0.55)
		crystal(model, at(1.8, 0, -1.6) * turn(0, 0.8, -0.25), 0.7)
		return 10.8, 1.75, 0.15
	end,
	money = function(model) -- gold pouring into a stack
		coinStack(model, -1, 0, 6)
		coinStack(model, 1, 0.1, 9)
		coinStack(model, 0, -1.1, 3)
		for i, spot in { Vector3.new(-1, 2.3, 0), Vector3.new(-0.7, 3.1, 0.2), Vector3.new(0.1, 1.7, -1), Vector3.new(0.3, 2.9, -0.6) } do
			coin(model, at(spot) * turn(i * 0.7 + 0.5, i, 0.4), 0.62)
		end
		return 9.2, 1.6, 0.1
	end,
	spawn = function(model, _, owner) -- two ninjas rising from summoning circles
		for _, side in { -1, 1 } do
			glowDisc(model, at(side * 1.35, 0.04, 0), 2.7, Color3.fromRGB(120, 230, 160))
			glowDisc(model, at(side * 1.35, 0.1, 0), 2, Color3.fromRGB(190, 255, 210))
			ninja(model, 7, owner, nil, at(side * 1.35, 0.15, 0) * turn(0, side * 0.2, 0), 0.85, "idle", 0)
			for i = 1, 5 do
				local a = i / 5 * math.pi * 2
				piece(model, Vector3.new(0.12, 1.6 + i % 3 * 0.7, 0.12), at(side * 1.35 + math.cos(a) * 1.2, 1, math.sin(a) * 1.2), Color3.fromRGB(150, 255, 190), nil, M.Neon, 0.35)
			end
		end
		return 12, 1.9, 0
	end,
	war = function(model) -- a taiko drum with its sticks
		local tube = Enum.PartType.Cylinder
		local facing = at(0, 2, 0) * turn(0, math.pi / 2, 0) -- skins face front and back
		piece(model, Vector3.new(2.2, 3.1, 3.1), facing, RED, tube, M.Wood)
		piece(model, Vector3.new(1.5, 3.4, 3.4), facing, Color3.fromRGB(222, 60, 50), tube, M.Wood)
		piece(model, Vector3.new(2.4, 2.8, 2.8), facing, PAPER, tube)
		piece(model, Vector3.new(2.44, 1.1, 1.1), facing, Color3.fromRGB(44, 34, 40), tube)
		piece(model, Vector3.new(2.48, 0.7, 0.7), facing, PAPER, tube)
		for i = 1, 16 do
			local a = i / 16 * math.pi * 2
			piece(model, Vector3.one * 0.24, at(math.cos(a) * 1.5, 2 + math.sin(a) * 1.5, -1.05), GOLD, Enum.PartType.Ball, M.Metal)
		end
		for _, side in { -1, 1 } do
			piece(model, Vector3.new(0.35, 2, 0.5), at(side * 1.35, 0.75, 0) * turn(0, 0, side * 0.45), IRON)
			local stick = at(side * 0.75, 2.5, -1.9) * turn(0.2, 0, side * 0.75)
			piece(model, Vector3.new(0.22, 2.6, 0.22), stick, Color3.fromRGB(226, 178, 110), nil, M.Wood)
			piece(model, Vector3.one * 0.42, stick * at(0, 1.3, 0), Color3.fromRGB(240, 200, 130), Enum.PartType.Ball)
		end
		piece(model, Vector3.new(3.6, 0.3, 1.6), at(0, 0.12, 0), IRON)
		return 10.2, 1.85, 0.3
	end,
}
for _, kind in { "ronin", "oni", "master" } do
	SCENES[kind] = function(model, level, owner)
		ninja(model, level, owner, kind, CFrame.identity, 1, "idle", 0)
		return 14.5 + level * 0.1, 2.7, 0.25
	end
end

type Picture = { frame: ViewportFrame, camera: Camera, key: string, level: number, distance: number, height: number, side: number, model: Model? }
local pictures: { Picture } = {}

local function aim(picture: Picture, clock: number)
	local round = picture.side + math.sin(clock * 0.9 + picture.distance) * 0.3
	local target = Vector3.new(0, picture.height, 0)
	local eye = target + Vector3.new(math.sin(round), 0.24, -math.cos(round)) * picture.distance
	picture.camera.CFrame = CFrame.lookAt(eye, target)
end

-- Adds a picture to a card. Nothing is built until it is first shown with Pictures.draw.
function Pictures.add(parent: Instance, key: string): any
	local frame = Instance.new("ViewportFrame")
	frame.Name = "Picture"
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundTransparency = 1
	frame.Ambient = Color3.fromRGB(170, 165, 185)
	frame.LightColor = Color3.fromRGB(255, 244, 226)
	frame.LightDirection = Vector3.new(0.5, -1, 0.9)
	local camera = Instance.new("Camera")
	camera.FieldOfView = 26
	camera.Parent = frame
	frame.CurrentCamera = camera
	frame.Parent = parent
	local picture: Picture = { frame = frame, camera = camera, key = key, level = 0, distance = 10, height = 2, side = 0, model = nil }
	table.insert(pictures, picture)
	return picture
end

-- Builds the scene, again only if the level it shows has changed.
function Pictures.draw(picture: Picture, level: number, owner: number)
	if picture.model and picture.level == level then
		return
	end
	if picture.model then
		picture.model:Destroy()
	end
	local model = Instance.new("Model")
	picture.distance, picture.height, picture.side = SCENES[picture.key](model, level, owner)
	picture.level = level
	picture.model = model
	model.Parent = picture.frame
	aim(picture, 0)
end

-- The scenes of an open window sway gently.
local open: GuiObject? = nil
function Pictures.watch(window: GuiObject)
	open = window
end
RunService.RenderStepped:Connect(function()
	local window = open
	if Pictures.low or not window or not window.Visible then
		return
	end
	for _, picture in pictures do
		if picture.model and picture.frame:IsDescendantOf(window) then
			aim(picture, os.clock())
		end
	end
end)

return Pictures
