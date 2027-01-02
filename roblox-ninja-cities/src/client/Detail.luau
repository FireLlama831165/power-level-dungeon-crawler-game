--!strict
-- Low Detail mode for phones and slow computers. It only changes this player's own view:
-- small decorations are put away, textures and shadows go, and grass stops growing blades.
local Lighting = game:GetService("Lighting")

local Detail = {}

-- Don't list any piece of the dealer's Figure here: the client counts those pieces before it moves them.
local tiny: { [string]: boolean } = {}
for _, name in {
	"PavingStone", "Lattice", "Bloom", "Stem", "Berry", "Root", "BambooJoint", "Petals", "WallTile", "Bracket",
	"StakeRope", "Rung", "LanternCorner", "PadMark", "RailPost", "RackGrip", "InnerStone", "LilyPad", "Koi",
	"RoofTipGold", "PillarFoot", "LegStone", "RailCap", "Brace", "FireStone", "CartTrack", "MidBeam", "SillBeam",
	"RugMark", "PostBand", "TasselTop", "CounterPlank", "Rivet", "Fringe", "JarLid", "CharmInk", "MaskTooth", "Book",
	"SignStar", "BeamCap", "StallBrace", "LanternRing", "LanternTassel", "Coin", "Cork",
	"Cord", "LanternTail", "LanternCap", "Streamer", "Moss", "Branch", "BambooLeaves", "BarrelHoop", "TileRow",
	"Crenel", "RampartBand", "SpikeTip", "CannonHub", "CannonBall", "Ladder", "DoorRing", "DoorBand", "CrateBand", "SpireRing", "Lotus",
	"Reed", "BridgeKnob", "BridgePost", "CliffBand", "LeafTuft", "LeafShade", "NeedleTop", "Bough", "Knot", "FallFoam", "FallMist", "FallMoss", "StreamBand", "PoolRing",
} do
	tiny[name] = true
end

local low = false
local stored: { [BasePart]: Instance } = {} -- part -> where it belongs
local materials: { [BasePart]: Enum.Material } = {}

local function simplify(thing: Instance)
	if not low or not thing:IsA("BasePart") then
		return
	end
	if tiny[thing.Name] then
		if thing.Parent then
			stored[thing] = thing.Parent
			thing.Parent = nil
		end
	elseif thing.Material ~= Enum.Material.Neon and thing.Material ~= Enum.Material.SmoothPlastic then
		materials[thing] = thing.Material
		thing.Material = Enum.Material.SmoothPlastic
	end
end

-- Only ordinary terrain grass has blades, so Low Detail swaps it for leafy grass.
local function swapGrass(from: Enum.Material, to: Enum.Material)
	local half, tile = 640, 320
	for x = -half, half - tile, tile do
		for z = -half, half - tile, tile do
			local region = Region3.new(Vector3.new(x, -8, z), Vector3.new(x + tile, 4, z + tile))
			workspace.Terrain:ReplaceMaterial(region:ExpandToGrid(4), 4, from, to)
		end
	end
end

-- Forgets pieces of towers and Bonus Cities that are gone for good, which would otherwise pile up in memory. Fallen
-- towers come back after a while, so a piece is only let go if it was already gone at the last look.
local goneBefore: { [Instance]: boolean } = {}
local function tidy(map: Instance)
	local gone: { [Instance]: boolean } = {}
	for list, home in { [stored] = true, [materials] = false } :: { [any]: boolean } do
		for part, value in list do
			local owner: Instance = if home then value else part
			if not owner:IsDescendantOf(map) then
				gone[part] = true
				if goneBefore[part] then
					list[part] = nil
				end
			end
		end
	end
	goneBefore = gone
end

function Detail.start(map: Instance)
	task.spawn(function()
		while true do
			task.wait(60)
			tidy(map)
		end
	end)
	map.DescendantAdded:Connect(function(thing)
		task.defer(simplify, thing) -- towers and Bonus Cities are built later
	end)
end

function Detail.set(map: Instance, on: boolean)
	if on == low then
		return
	end
	low = on
	Lighting.GlobalShadows = not on
	if on then
		for _, thing in map:GetDescendants() do
			simplify(thing)
		end
		swapGrass(Enum.Material.Grass, Enum.Material.LeafyGrass)
		return
	end
	for part, parent in stored do
		-- Towers may have been torn down since; one that can't go back mustn't stop the rest.
		pcall(function()
			if parent:IsDescendantOf(map) then
				part.Parent = parent
			end
		end)
	end
	table.clear(stored)
	for part, material in materials do
		pcall(function()
			part.Material = material
		end)
	end
	table.clear(materials)
	swapGrass(Enum.Material.LeafyGrass, Enum.Material.Grass)
end

return Detail
