--!strict
-- Builds the whole map out of parts when the server starts.
local Config = require(game:GetService("ReplicatedStorage").Shared.Config) :: any

local World = {}

local STONE = Color3.fromRGB(150, 146, 138)
local DARK_WOOD = Color3.fromRGB(74, 48, 36)
local PAPER = Color3.fromRGB(240, 228, 200)
local GOLD = Color3.fromRGB(255, 200, 60)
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
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = true
	label.TextColor3 = Color3.new(1, 1, 1)
	label.Text = ""
	label.Parent = gui
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 2
	stroke.Color = Color3.fromRGB(25, 20, 30)
	stroke.Parent = label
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

local function torii(parent: Instance, frame: CFrame, width: number, color: Color3)
	for _, side in { -1, 1 } do
		part(parent, "GatePost", Vector3.new(3, 22, 3), frame * CFrame.new(side * width / 2, 11, 0), color, Enum.Material.Wood)
		part(parent, "GateFoot", Vector3.new(4.5, 3, 4.5), frame * CFrame.new(side * width / 2, 1.5, 0), STONE, Enum.Material.Slate)
	end
	part(parent, "GateBeam", Vector3.new(width + 4, 2, 2), frame * CFrame.new(0, 17, 0), color, Enum.Material.Wood)
	part(parent, "GateTop", Vector3.new(width + 14, 2.4, 4), frame * CFrame.new(0, 22.5, 0), DARK_WOOD, Enum.Material.Wood)
	for _, side in { -1, 1 } do
		local tip = frame * CFrame.new(side * (width / 2 + 9), 23.6, 0) * CFrame.Angles(0, 0, side * 0.35)
		part(parent, "GateTip", Vector3.new(7, 2.2, 4), tip, DARK_WOOD, Enum.Material.Wood)
	end
end

local function pagoda(parent: Instance, frame: CFrame, color: Color3, tiers: number, width: number)
	local y = 0
	part(parent, "PagodaBase", Vector3.new(width + 8, 3, width + 8), frame * CFrame.new(0, 1.5, 0), STONE, Enum.Material.Slate)
	y = 3
	for tier = 1, tiers do
		local w = width * (1 - (tier - 1) * 0.2)
		part(parent, "Wall", Vector3.new(w, 9, w), frame * CFrame.new(0, y + 4.5, 0), PAPER)
		for _, side in { -1, 1 } do
			for _, face in { -1, 1 } do
				part(parent, "Pillar", Vector3.new(1.4, 9, 1.4), frame * CFrame.new(side * w / 2, y + 4.5, face * w / 2), DARK_WOOD, Enum.Material.Wood)
			end
			part(parent, "Window", Vector3.new(w * 0.22, 4, 0.4), frame * CFrame.new(side * w * 0.25, y + 5, -w / 2 - 0.1), GOLD, Enum.Material.Neon)
		end
		y += 9
		part(parent, "Roof", Vector3.new(w + 10, 1.4, w + 10), frame * CFrame.new(0, y + 0.7, 0), color)
		part(parent, "RoofMid", Vector3.new(w + 5, 1.4, w + 5), frame * CFrame.new(0, y + 2.1, 0), color)
		part(parent, "RoofTop", Vector3.new(w, 1.4, w), frame * CFrame.new(0, y + 3.5, 0), color)
		y += 4.2
	end
	part(parent, "Spire", Vector3.new(1, 9, 1), frame * CFrame.new(0, y + 4.5, 0), GOLD, Enum.Material.Metal)
end

local function lantern(parent: Instance, x: number, z: number)
	part(parent, "LanternPost", Vector3.new(0.8, 7, 0.8), CFrame.new(x, 3.5, z), DARK_WOOD, Enum.Material.Wood)
	part(parent, "LanternLight", Vector3.new(2, 2.4, 2), CFrame.new(x, 8, z), Color3.fromRGB(255, 170, 80), Enum.Material.Neon)
	part(parent, "LanternRoof", Vector3.new(3, 0.6, 3), CFrame.new(x, 9.5, z), DARK_WOOD, Enum.Material.Wood)
end

local function tree(parent: Instance, x: number, z: number, scale: number, color: Color3)
	part(parent, "Trunk", Vector3.new(1.8, 9, 1.8) * scale, CFrame.new(x, 4.5 * scale, z), DARK_WOOD, Enum.Material.Wood)
	for i, offset in { Vector3.new(0, 12, 0), Vector3.new(3.6, 9.5, 1.5), Vector3.new(-3, 10, -2) } do
		local size = (if i == 1 then 10 else 7.5) * scale
		local leaf = part(parent, "Leaves", Vector3.one * size, CFrame.new(Vector3.new(x, 0, z) + offset * scale), color, Enum.Material.Grass)
		leaf.Shape = Enum.PartType.Ball
		leaf.CanCollide = false
	end
end

local function buildCity(map: Instance, lane: number): any
	local model = Instance.new("Model")
	model.Name = "City" .. lane
	local color = Config.CityColors[lane]
	local frame = laneFrame(lane, Config.CITY_DISTANCE)

	part(model, "Plaza", Vector3.new(90, 2, 96), frame * CFrame.new(0, World.GROUND - 1, 4), Color3.fromRGB(172, 166, 154), Enum.Material.Cobblestone)
	for pad = 1, Config.PADS do
		local x, z = Config.padPosition(lane, pad)
		disc(model, "PadRim", 4.6, World.GROUND + 0.1, x, z, color)
		disc(model, "Pad", 4, World.GROUND + 0.2, x, z, Color3.fromRGB(58, 54, 64), Enum.Material.Slate)
	end
	for _, side in { -1, 1 } do
		part(model, "Wall", Vector3.new(3, 9, 96), frame * CFrame.new(side * 46, 4.5, 4), PAPER)
		part(model, "WallRoof", Vector3.new(6, 1.5, 98), frame * CFrame.new(side * 46, 9.7, 4), color)
		part(model, "FrontWall", Vector3.new(28, 9, 3), frame * CFrame.new(side * 31, 4.5, -44), PAPER)
		part(model, "FrontRoof", Vector3.new(29, 1.5, 6), frame * CFrame.new(side * 31, 9.7, -44), color)
	end
	torii(model, frame * CFrame.new(0, 0, -44), 30, color)
	pagoda(model, frame * CFrame.new(0, 0, 70), color, 3, 30)

	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "Spawn"
	spawn.Anchored = true
	spawn.Size = Vector3.new(12, 0.4, 12)
	spawn.CFrame = frame * CFrame.new(0, World.GROUND + 0.1, 36)
	spawn.Color = color
	spawn.Material = Enum.Material.Neon
	spawn.Duration = 0
	spawn.Neutral = true
	spawn.Parent = model

	local top = (frame * CFrame.new(0, 34, -44)).Position
	local label = sign(model, top.X, top.Y, top.Z, 44, 900)
	label.Text = Config.CityNames[lane] .. " City"
	model.Parent = map
	return { model = model, label = label, spawn = spawn }
end

local function buildBase(map: Instance, base: any): any
	local model = Instance.new("Model")
	model.Name = base.id
	local main = base.kind == "main"
	local ring = disc(model, "Ring", base.radius + 2, World.GROUND - 0.1, base.x, base.z, Config.NEUTRAL_COLOR, Enum.Material.Neon)
	disc(model, "Floor", base.radius, World.GROUND, base.x, base.z, if main then Color3.fromRGB(190, 180, 158) else STONE, Enum.Material.Cobblestone)

	local paint: { BasePart } = { ring }
	if main then
		disc(model, "InnerRing", 15, World.GROUND + 0.1, 0, 0, GOLD, Enum.Material.Metal)
		table.insert(paint, disc(model, "Heart", 13, World.GROUND + 0.2, 0, 0, Config.NEUTRAL_COLOR))
		local crown = Instance.new("Model")
		crown.Name = "Crown"
		local band = part(crown, "Band", Vector3.new(3, 15, 15), CFrame.new(0, 32, 0) * CFrame.Angles(0, 0, math.pi / 2), GOLD, Enum.Material.Metal)
		band.Shape = Enum.PartType.Cylinder
		for i = 1, 8 do
			local turn = CFrame.new(0, 0, 0) * CFrame.Angles(0, i / 8 * math.pi * 2, 0)
			part(crown, "Point", Vector3.new(2.4, 6, 1.4), turn * CFrame.new(0, 36, 6.8), GOLD, Enum.Material.Metal)
			local gem = part(crown, "Gem", Vector3.one * 2.2, turn * CFrame.new(0, 39.6, 6.8), Config.CityColors[i], Enum.Material.Neon)
			gem.Shape = Enum.PartType.Ball
		end
		for _, p in crown:GetChildren() do
			(p :: BasePart).CanCollide = false
		end
		crown.Parent = model
		-- Four pagodas on the diagonals between the eight roads.
		for i = 0, 3 do
			local angle = (i + 0.25) * math.pi / 2
			local spot = Vector3.new(math.cos(angle) * 84, 0, math.sin(angle) * 84)
			pagoda(model, CFrame.lookAt(spot, Vector3.zero), Color3.fromRGB(190, 45, 45), 4, 20)
		end
	else
		part(model, "FlagPole", Vector3.new(0.8, 24, 0.8), CFrame.new(base.x, 12, base.z), DARK_WOOD, Enum.Material.Wood)
		local flagFrame = CFrame.lookAt(Vector3.new(base.x, 0, base.z), Vector3.zero)
		table.insert(paint, part(model, "Flag", Vector3.new(9, 12, 0.4), flagFrame * CFrame.new(5, 17, 0), Config.NEUTRAL_COLOR, Enum.Material.Fabric))
		if base.kind == "bonus" then -- a pillar of light you can see from any city
			local beacon = part(model, "Beacon", Vector3.new(400, 7, 7), CFrame.new(base.x, 200, base.z) * CFrame.Angles(0, 0, math.pi / 2), GOLD, Enum.Material.Neon)
			beacon.Shape = Enum.PartType.Cylinder
			beacon.Transparency = 0.6
			beacon.CastShadow = false
			pagoda(model, CFrame.lookAt(Vector3.new(base.x, 0, base.z) * 1.13, Vector3.zero), GOLD, 2, 14)
		end
		for _, p in model:GetChildren() do
			if p.Name == "Flag" or p.Name == "FlagPole" or p.Name == "Beacon" then
				(p :: BasePart).CanCollide = false
			end
		end
	end
	local label, bar, fill = sign(model, base.x, if main then 54 else 32, base.z, if main then 56 else 34, 900)
	model.Parent = map
	return { model = model, paint = paint, label = label, bar = bar, fill = fill, towers = {} }
end

function World.bonus(base: any): any
	return buildBase(workspace:FindFirstChild("Map") :: Instance, base)
end

-- One watchtower. Returns the model and its health bar.
function World.tower(parent: Instance, tower: any, color: Color3): any
	local model = Instance.new("Model")
	model.Name = "Tower"
	local at = CFrame.new(tower.x, 0, tower.z)
	for _, side in { -1, 1 } do
		for _, face in { -1, 1 } do
			local leg = at * CFrame.new(side * 2.2, 6.5, face * 2.2)
			part(model, "Leg", Vector3.new(0.9, 13, 0.9), leg, DARK_WOOD, Enum.Material.Wood)
			part(model, "Post", Vector3.new(0.6, 5, 0.6), at * CFrame.new(side * 3, 16, face * 3), DARK_WOOD, Enum.Material.Wood)
		end
	end
	part(model, "Platform", Vector3.new(8, 1, 8), at * CFrame.new(0, 13.5, 0), DARK_WOOD, Enum.Material.Wood)
	part(model, "Roof", Vector3.new(10, 1.2, 10), at * CFrame.new(0, 19, 0), color)
	part(model, "RoofTop", Vector3.new(6, 1.2, 6), at * CFrame.new(0, 20.2, 0), color)
	part(model, "Archer", Vector3.new(1.6, 3, 1.2), at * CFrame.new(0, 15.5, 0), Color3.fromRGB(40, 38, 48))
	for _, p in model:GetChildren() do
		(p :: BasePart).CanCollide = false
	end
	local _, bar, fill = sign(model, tower.x, 24, tower.z, 9, 260)
	fill.BackgroundColor3 = Color3.fromRGB(110, 230, 110)
	model.Parent = parent
	return { model = model, bar = bar, fill = fill }
end

function World.build(bases: { [string]: any }): any
	local map = Instance.new("Folder")
	map.Name = "Map"
	local size = (Config.CITY_DISTANCE + 190) * 2
	part(map, "Grass", Vector3.new(size, 8, size), CFrame.new(0, -4, 0), Color3.fromRGB(104, 150, 78), Enum.Material.Grass)

	local views = { bases = {}, cities = {} }
	for lane = 1, Config.MAX_PLAYERS do
		local length = Config.CITY_DISTANCE - 40
		part(map, "Road", Vector3.new(18, 2, length), laneFrame(lane, length / 2) * CFrame.new(0, World.GROUND - 1.25, 0), Color3.fromRGB(196, 176, 138), Enum.Material.Sand)
		for _, out in { 75, 110, 215, 245, 335 } do
			for _, side in { -12, 12 } do
				local x, z = Config.place(lane, out, side)
				lantern(map, x, z)
			end
		end
		views.cities[lane] = buildCity(map, lane)
	end
	local pieces = 96
	local pieceLength = math.pi * 2 * (Config.RING_DISTANCE + 7) / pieces
	for i = 1, pieces do
		local x, z = Config.place(1 + (i - 1) / pieces * Config.MAX_PLAYERS, Config.RING_DISTANCE, 0)
		local cf = CFrame.lookAt(Vector3.new(x, 0, z), Vector3.zero) * CFrame.new(0, -0.8 + (i % 2) * 0.03, 0)
		part(map, "RingRoad", Vector3.new(pieceLength, 2, 14), cf, Color3.fromRGB(196, 176, 138), Enum.Material.Sand)
	end
	for id, base in bases do
		views.bases[id] = buildBase(map, base)
	end

	-- Cherry blossoms and pines in the wedges between the roads, clear of everything else.
	local random = Random.new(11)
	local leaves = { Color3.fromRGB(255, 170, 200), Color3.fromRGB(245, 140, 180), Color3.fromRGB(70, 120, 66), Color3.fromRGB(88, 138, 74) }
	local planted = 0
	while planted < 190 do
		local out, angle = random:NextNumber(120, 590), random:NextNumber(0, math.pi * 2)
		local toRoad = math.pi
		for lane = 1, Config.MAX_PLAYERS do
			local gap = math.abs((angle - Config.angle(lane) + math.pi) % (math.pi * 2) - math.pi)
			toRoad = math.min(toRoad, gap)
		end
		-- Keep the ring road and the spots where Bonus Cities appear clear as well.
		local onRing = math.abs(out - Config.RING_DISTANCE) < 22
		local onBonus = toRoad > math.pi / Config.MAX_PLAYERS * 0.6 and out > 325 and out < 450
		if not onRing and not onBonus and math.sin(toRoad) * out > (if out > 360 then 66 else 42) then
			tree(map, math.cos(angle) * out, math.sin(angle) * out, random:NextNumber(0.9, 1.7), leaves[random:NextInteger(1, #leaves)])
			planted += 1
		end
	end
	map.Parent = workspace
	return views
end

return World
