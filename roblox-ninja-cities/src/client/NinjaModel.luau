--!strict
-- Draws one ninja. Higher levels are bigger, change outfit and pick up more gear.
local Config = require(game:GetService("ReplicatedStorage").Shared.Config) :: any

local NinjaModel = { low = false } -- low: leave out the smallest pieces

local OUTFITS = { -- a new one every 3 levels
	Color3.fromRGB(62, 64, 78),
	Color3.fromRGB(44, 78, 128),
	Color3.fromRGB(44, 112, 82),
	Color3.fromRGB(112, 54, 134),
	Color3.fromRGB(150, 44, 50),
	Color3.fromRGB(196, 110, 34),
	Color3.fromRGB(26, 26, 34),
	Color3.fromRGB(226, 228, 240),
	Color3.fromRGB(40, 190, 200),
	Color3.fromRGB(250, 196, 60),
}
local SKIN = Color3.fromRGB(240, 198, 160)
local STEEL = Color3.fromRGB(214, 222, 232)
local GOLD = Color3.fromRGB(255, 200, 60)
local DARK = Color3.fromRGB(28, 26, 34)

function NinjaModel.build(level: number, owner: number, kind: string?): any
	local scale = 1 + math.min(level, 30) * 0.03
	local outfit = OUTFITS[math.min((level - 1) // 3 + 1, #OUTFITS)]
	local fighter = if kind then Config.Fighters[kind] else nil
	if kind == "oni" then
		outfit = Color3.fromRGB(150, 34, 38)
		scale *= 1.25
	elseif kind == "ronin" then
		outfit = Color3.fromRGB(112, 82, 58)
	elseif kind == "master" then
		outfit = Color3.fromRGB(22, 16, 34)
		scale *= 1.1
	end
	local team = Config.CityColors[owner] or Config.NEUTRAL_COLOR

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
	local function piece(size: Vector3, offset: CFrame, color: Color3, parent: BasePart?, material: Enum.Material?): (Part, Weld)
		local p = Instance.new("Part")
		p.Size = size * scale
		p.Color = color
		p.Material = material or Enum.Material.SmoothPlastic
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
	local at = CFrame.new
	local function extra(...: any)
		if not NinjaModel.low then
			piece(...)
		end
	end

	local torso = piece(Vector3.new(1.7, 1.7, 0.9), at(0, 2.35, 0), outfit)
	torso.CastShadow = true
	extra(Vector3.new(1.76, 0.35, 0.96), at(0, -0.6, 0), team, torso)
	extra(Vector3.new(0.3, 1.9, 0.94), at(0, 0.1, 0) * CFrame.Angles(0, 0, 0.7), team, torso)
	local head = piece(Vector3.new(1.35, 1.25, 1.25), at(0, 1.5, 0), outfit, torso)
	piece(Vector3.new(1.1, 0.4, 0.1), at(0, 0.08, -0.62), SKIN, head)
	for _, side in { -1, 1 } do
		extra(Vector3.new(0.18, 0.24, 0.08), at(side * 0.27, 0.08, -0.67), DARK, head)
	end
	piece(Vector3.new(1.42, 0.28, 1.32), at(0, 0.4, 0), team, head)
	extra(Vector3.new(0.3, 1, 0.1), at(0.2, 0.1, 0.85) * CFrame.Angles(0.5, 0, 0.2), team, head)

	local _, leftLeg = piece(Vector3.new(0.72, 1.5, 0.8), at(-0.45, 0.75, 0), outfit)
	local _, rightLeg = piece(Vector3.new(0.72, 1.5, 0.8), at(0.45, 0.75, 0), outfit)
	local leftArm, leftWeld = piece(Vector3.new(0.6, 1.5, 0.7), at(-1.17, 0, 0), outfit, torso)
	local rightArm, rightWeld = piece(Vector3.new(0.6, 1.5, 0.7), at(1.17, 0, 0), outfit, torso)

	local glowing = level >= 16
	local function sword(arm: BasePart)
		extra(Vector3.new(0.2, 0.25, 0.9), at(0, -0.8, -0.2), DARK, arm)
		extra(Vector3.new(0.5, 0.5, 0.12), at(0, -0.8, -0.65), GOLD, arm)
		piece(Vector3.new(0.12, 0.3, 2.6), at(0, -0.8, -1.95), if glowing then team else STEEL, arm, if glowing then Enum.Material.Neon else Enum.Material.Metal)
	end
	sword(rightArm)
	if level >= 4 then
		for _, arm in { leftArm, rightArm } do
			piece(Vector3.new(0.85, 0.4, 0.95), at(0, 0.75, 0), if level >= 10 then GOLD else STEEL, arm, Enum.Material.Metal)
		end
	end
	if level >= 7 then
		sword(leftArm)
	end
	if level >= 10 then
		for _, side in { -1, 1 } do
			piece(Vector3.new(0.22, 1, 0.22), at(side * 0.5, 0.95, -0.4) * CFrame.Angles(0, 0, -side * 0.5), GOLD, head, Enum.Material.Metal)
		end
	end
	if level >= 13 then
		piece(Vector3.new(1.8, 2.5, 0.12), at(0, -0.4, 0.68) * CFrame.Angles(-0.18, 0, 0), team, torso, Enum.Material.Fabric)
	end
	if level >= 19 then
		local halo = piece(Vector3.new(0.15, 3.4, 3.4), at(0, 0.6, 0.9) * CFrame.Angles(0, math.pi / 2, 0), team, torso, Enum.Material.Neon)
		halo.Shape = Enum.PartType.Cylinder
		halo.Transparency = 0.45
	end

	if kind == "ronin" or kind == "master" then -- a wide straw hat
		local straw = if kind == "master" then Color3.fromRGB(70, 40, 110) else Color3.fromRGB(222, 190, 120)
		for i, width in { 3, 2.1, 1.1 } do
			local brim = piece(Vector3.new(0.3, width, width), at(0, 0.5 + i * 0.26, 0) * CFrame.Angles(0, 0, math.pi / 2), straw, head)
			brim.Shape = Enum.PartType.Cylinder
		end
	elseif kind == "oni" then -- a demon mask with horns and a club's worth of shoulders
		piece(Vector3.new(1.2, 0.5, 0.2), at(0, -0.32, -0.64), Color3.fromRGB(245, 235, 220), head)
		for _, side in { -1, 1 } do
			piece(Vector3.new(0.32, 1.3, 0.32), at(side * 0.5, 1, -0.2) * CFrame.Angles(0, 0, -side * 0.35), Color3.fromRGB(245, 235, 220), head)
			piece(Vector3.new(1, 0.9, 1.2), at(side * 1.2, 0.75, 0), outfit, torso)
		end
	end
	if kind == "master" then
		local aura = piece(Vector3.new(0.2, 4.2, 4.2), at(0, 0.15, 0) * CFrame.Angles(0, 0, math.pi / 2), (fighter :: any).color, nil, Enum.Material.Neon)
		aura.Shape = Enum.PartType.Cylinder
		aura.Transparency = 0.4
	end

	local gui = Instance.new("BillboardGui")
	gui.Name = "Tag"
	gui.Size = UDim2.fromScale(if kind then 7 else 4, 1.5)
	gui.StudsOffsetWorldSpace = Vector3.new(0, 5.6 * scale, 0)
	gui.MaxDistance = if NinjaModel.low then 90 else 160
	gui.LightInfluence = 0
	gui.Adornee = root
	gui.Parent = root
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 0.72)
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = true
	label.TextColor3 = if fighter then fighter.color else Color3.new(1, 1, 1)
	label.Text = if kind then Config.Market[kind].name .. " " .. level else "Lv " .. level
	label.Parent = gui
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 1.5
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
	local function pose(state: string, clock: number)
		if state == "walk" then
			local s = math.sin(clock * 11) * 0.75
			swing(1, s)
			swing(2, -s)
			swing(3, -s * 0.6)
			swing(4, s * 0.6)
		elseif state == "fight" then
			local s = math.abs(math.sin(clock * 7))
			swing(1, 0.3)
			swing(2, -0.3)
			swing(3, 0.3 + (1 - s) * 1.6)
			swing(4, 0.3 + s * 1.6)
		else
			for i = 1, 4 do
				swing(i, 0)
			end
		end
	end

	return { model = model, root = root, pose = pose, bar = bar, fill = fill, scale = scale }
end

return NinjaModel
