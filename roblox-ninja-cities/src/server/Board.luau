--!strict
-- The Daily Rewards board in each city.
local Config = require(game:GetService("ReplicatedStorage").Shared.Config) :: any
local Shapes = require(script.Parent.Shapes)
local Props = require(script.Parent.Props)

local STONE = Shapes.STONE
local DARK_WOOD = Shapes.DARK_WOOD
local PAPER = Shapes.PAPER
local GOLD = Shapes.GOLD
local DARK_STONE = Shapes.DARK_STONE
local LIGHT = Shapes.LIGHT
local M = Shapes.M
local GROUND = Shapes.GROUND
local part = Shapes.part
local deco = Shapes.deco
local beam = Shapes.beam
local paperLantern = Props.paperLantern

-- The Daily Rewards board: a roofed notice board with a tile for each reward. -Z is the front.
local TILE_COLORS = { gold = Color3.fromRGB(206, 138, 30), shard = Color3.fromRGB(122, 62, 200), fighter = Color3.fromRGB(190, 56, 48) }
local function build(city: Instance, frame: CFrame, color: Color3): any
	local model = Instance.new("Model")
	model.Name = "RewardBoard"
	local at = frame * CFrame.new(0, GROUND, 0)
	part(model, "BoardStep", Vector3.new(15, 0.5, 5), at * CFrame.new(0, 0.25, 0), DARK_STONE, M.Slate)
	for _, side in { -1, 1 } do
		part(model, "BoardPost", Vector3.new(0.9, 11.4, 0.9), at * CFrame.new(side * 6.6, 5.7, 0), DARK_WOOD, M.Wood)
		deco(model, "BoardFoot", Vector3.new(1.5, 1, 1.5), at * CFrame.new(side * 6.6, 1, 0), STONE, M.Slate)
		deco(model, "BoardBand", Vector3.new(1.05, 0.35, 1.05), at * CFrame.new(side * 6.6, 9.9, 0), GOLD, M.Metal)
		paperLantern(model, at * Vector3.new(side * 8, 8.3, 0), LIGHT)
		deco(model, "BoardArm", Vector3.new(2, 0.3, 0.3), at * CFrame.new(side * 7.6, 10.4, 0), DARK_WOOD, M.Wood)
		-- two slopes of roof meeting over the middle, with a gold ridge
		deco(model, "BoardRoof", Vector3.new(16.6, 0.45, 3.2), at * CFrame.new(0, 11.9, side * 1.3) * CFrame.Angles(side * 0.5, 0, 0), color, M.Wood)
		deco(model, "BoardEave", Vector3.new(16.8, 0.3, 0.3), at * CFrame.new(0, 11.05, side * 2.75), GOLD, M.Metal)
		beam(model, "BoardRail", at, Vector3.new(-6.6, if side == 1 then 10.2 else 2, 0), Vector3.new(6.6, if side == 1 then 10.2 else 2, 0), 0.6, 0.6, DARK_WOOD, M.Wood)
	end
	deco(model, "BoardRidge", Vector3.new(17.4, 0.5, 0.7), at * CFrame.new(0, 12.75, 0), GOLD, M.Metal)
	local face = part(model, "BoardFace", Vector3.new(12.4, 7.8, 0.4), at * CFrame.new(0, 6.1, 0), PAPER, M.Wood)
	model.PrimaryPart = face

	local gui = Instance.new("SurfaceGui")
	gui.Name = "Rewards"
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 50
	gui.LightInfluence = 0.3
	gui.MaxDistance = 160
	gui.Parent = face
	local brush = (Enum.Font :: any)[Config.FONT]
	local function words(parent: Instance, name: string, y: number, height: number, ink: Color3): TextLabel
		local label = Instance.new("TextLabel")
		label.Name = name
		label.BackgroundTransparency = 1
		label.Position = UDim2.fromScale(0.03, y)
		label.Size = UDim2.fromScale(0.94, height)
		label.Font = brush
		label.TextScaled = true
		label.TextColor3 = ink
		label.Parent = parent
		return label
	end
	local INK = Color3.fromRGB(56, 30, 24)
	local title = words(gui, "Title", 0.02, 0.15, INK)
	local clock = words(gui, "Clock", 0.87, 0.1, INK)
	local tiles: { any } = {}
	for i, item in Config.Daily do
		local tile = Instance.new("Frame")
		tile.Name = "Tile" .. i
		tile.Position = UDim2.fromScale(0.03 + (i - 1) % 4 * 0.24, 0.19 + (i - 1) // 4 * 0.225)
		tile.Size = UDim2.fromScale(0.22, 0.205)
		tile.BorderSizePixel = 0
		tile.Parent = gui
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 10)
		corner.Parent = tile
		words(tile, "Time", 0.08, 0.38, Color3.new(1, 1, 1)).Text = Config.playTime(i * Config.DAILY_EVERY)
		tiles[i] = {
			frame = tile,
			prize = words(tile, "Prize", 0.5, 0.42, Color3.new(1, 1, 1)),
			color = if item.seconds then TILE_COLORS.gold elseif item.tokens then TILE_COLORS.shard else TILE_COLORS.fighter,
			name = if item.seconds then "Gold" elseif item.tokens then "Shards" else Config.Market[item.kind].name,
		}
	end

	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "DailyPrompt"
	prompt.ObjectText = "Daily Rewards"
	prompt.ActionText = "Look"
	prompt.MaxActivationDistance = 12
	prompt.RequiresLineOfSight = false
	prompt.Parent = face
	model.Parent = city
	return { title = title, clock = clock, tiles = tiles }
end

-- `seconds` is how long the city's player has played today, or nil if nobody lives there. `streak` is their day of the
-- 7-Day Bonus, or 0.
local function show(board: any, seconds: number?, streak: number)
	board.title.Text = if streak > 0 then "Daily Rewards: Day " .. streak else "Daily Rewards"
	local done = (seconds or 0) // Config.DAILY_EVERY
	local text = if not seconds
		then "Play to fill this board"
		elseif done >= #Config.Daily then "All collected. New rewards tomorrow!"
		else "Next reward in " .. Config.clock((done + 1) * Config.DAILY_EVERY - seconds)
	if board.clock.Text == text then
		return
	end
	board.clock.Text = text
	for i, tile in board.tiles do
		tile.frame.BackgroundColor3 = if i <= done then Color3.fromRGB(64, 150, 84) else tile.color
		tile.prize.Text = if i <= done then "Collected" else tile.name
	end
end

return {
	build = build,
	show = show,
}
