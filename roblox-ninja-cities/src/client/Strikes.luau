--!strict
-- How ninjas attack. Each group of five levels has its own style, and each is grander than the last:
-- 1 stick, 2 twin slash, 3 lunge, 4 shadow spin, 5 fire slam, 6 shogun's cleave, 7 ice storm, 8 thunder and dragon.
-- This is only for show: damage is worked out by the server.
local Strikes = { low = false } -- low: fewer effects, for phones

local WHITE = Color3.new(1, 1, 1)
local GOLD = Color3.fromRGB(255, 205, 80)
local NEON = Enum.Material.Neon
local at = CFrame.new
local function turn(x: number, y: number, z: number): CFrame
	return CFrame.Angles(x, y, z)
end

---------------------------------------------------------------- body movement

-- Each track is time, value, time, value... with time running from 0 to 1 over one attack.
type Track = { number }
type Style = {
	period: number, -- seconds for one attack
	hits: { number }, -- when blows land
	sounds: { { string } }, -- what is heard at each blow
	right: Track, -- arms, legs and body lean, in radians
	left: Track,
	legs: Track?,
	lean: Track?,
	twist: Track?,
	spin: Track?, -- turns the whole ninja
	rise: Track?, -- studs, before scaling
	dash: Track?,
}

local TURN = math.pi * 2
local STYLES: { Style } = {
	{ -- a plain chop with the stick
		period = 1,
		hits = { 0.5 },
		sounds = { { "attack1" } },
		right = { 0, 0.3, 0.3, 2.2, 0.5, 0.2, 1, 0.3 },
		left = { 0, 0.3, 1, 0.3 },
		lean = { 0, 0, 0.3, 0.12, 0.5, -0.2, 1, 0 },
	},
	{ -- one blade, then the other
		period = 1.05,
		hits = { 0.35, 0.75 },
		sounds = { { "attack2" }, { "attack2" } },
		right = { 0, 0.4, 0.2, 2.4, 0.35, 0.1, 0.6, 0.3, 1, 0.4 },
		left = { 0, 0.4, 0.4, 0.4, 0.6, 2.4, 0.75, 0.1, 1, 0.4 },
		twist = { 0, 0, 0.2, -0.5, 0.35, 0.5, 0.6, 0.5, 0.75, -0.5, 1, 0 },
		lean = { 0, 0, 0.35, -0.2, 0.55, 0, 0.75, -0.2, 1, 0 },
	},
	{ -- crouch, then leap forward with both blades
		period = 1.1,
		hits = { 0.42, 0.62 },
		sounds = { { "attack3" }, { "attack2" } },
		right = { 0, 0.2, 0.25, -0.7, 0.42, 0.4, 0.55, 2.2, 0.62, 0.1, 1, 0.2 },
		left = { 0, 0.2, 0.25, -0.7, 0.42, 0.4, 1, 0.2 },
		legs = { 0, 0, 0.25, 0.3, 0.42, 1, 0.65, 0.8, 1, 0 },
		lean = { 0, 0, 0.25, -0.35, 0.42, -0.5, 1, 0 },
		dash = { 0, 0, 0.25, 0.9, 0.42, -1.8, 0.65, -1.5, 1, 0 },
	},
	{ -- a whirling double spin
		period = 1.15,
		hits = { 0.4, 0.7 },
		sounds = { { "whoosh", "attack4" }, { "attack4" } },
		right = { 0, 0.3, 0.2, 1.1, 0.75, 1.1, 1, 0.3 },
		left = { 0, 0.3, 0.2, 1.1, 0.75, 1.1, 1, 0.3 },
		legs = { 0, 0, 0.3, 0.5, 0.75, 0.5, 1, 0 },
		spin = { 0, 0, 0.2, -0.5, 0.8, TURN * 2, 1, TURN * 2 },
		rise = { 0, 0, 0.2, 0, 0.45, 0.8, 0.8, 0, 1, 0 },
	},
	{ -- jump and slam, throwing fire along the ground
		period = 1.25,
		hits = { 0.55 },
		sounds = { { "attack5", "attack2" } },
		right = { 0, 0.3, 0.35, 2.9, 0.45, 2.9, 0.55, 0.1, 0.75, 0.1, 1, 0.3 },
		left = { 0, 0.3, 0.35, 2.9, 0.45, 2.9, 0.55, 0.1, 0.75, 0.1, 1, 0.3 },
		legs = { 0, 0, 0.35, 0.8, 0.55, 0.4, 1, 0 },
		lean = { 0, 0, 0.35, 0.3, 0.55, -0.55, 0.75, -0.45, 1, 0 },
		rise = { 0, 0, 0.12, -0.15, 0.38, 2.2, 0.55, 0, 1, 0 },
	},
	{ -- a sweeping cut that flies off the blade, then a leaping cleave
		period = 1.4,
		hits = { 0.3, 0.72 },
		sounds = { { "whoosh", "attack6" }, { "attack6", "boom" } },
		right = { 0, 0.3, 0.18, 1.8, 0.3, 0.5, 0.42, 0.5, 0.58, 3, 0.72, 0, 0.88, 0, 1, 0.3 },
		left = { 0, 0.3, 0.42, 0.5, 0.58, 3, 0.72, 0, 0.88, 0, 1, 0.3 },
		legs = { 0, 0, 0.3, 0.5, 0.58, 0.9, 0.72, 0.5, 1, 0 },
		twist = { 0, 0, 0.18, -0.9, 0.3, 0.9, 0.45, 0, 1, 0 },
		lean = { 0, 0, 0.45, 0, 0.58, 0.35, 0.72, -0.6, 0.88, -0.45, 1, 0 },
		rise = { 0, 0, 0.4, 0, 0.6, 3.2, 0.72, 0, 1, 0 },
	},
	{ -- float up and call down blades of ice
		period = 1.55,
		hits = { 0.4, 0.55, 0.78 },
		sounds = { { "attack7" }, { "attack7" }, { "attack7", "boom" } },
		right = { 0, 0.3, 0.3, 2.8, 0.62, 2.6, 0.78, 0.2, 1, 0.3 },
		left = { 0, 0.3, 0.3, 2.8, 0.62, 2.6, 0.78, 0.2, 1, 0.3 },
		legs = { 0, 0, 0.3, 0.25, 0.7, 0.25, 1, 0 },
		lean = { 0, 0, 0.3, 0.25, 0.62, 0.3, 0.78, -0.5, 1, 0 },
		rise = { 0, 0, 0.3, 2.4, 0.64, 2.8, 0.78, 0, 1, 0 },
	},
	{ -- rise spinning, bring down lightning, then dive
		period = 1.75,
		hits = { 0.32, 0.55, 0.8 },
		sounds = { { "whoosh", "attack4" }, { "attack8" }, { "attack8", "boom" } },
		right = { 0, 0.3, 0.25, 1.4, 0.4, 2.9, 0.66, 2.9, 0.8, 0, 0.92, 0, 1, 0.3 },
		left = { 0, 0.3, 0.25, 1.4, 0.4, 2.9, 0.66, 2.9, 0.8, 0, 0.92, 0, 1, 0.3 },
		legs = { 0, 0, 0.3, 0.3, 0.66, 0.6, 0.8, 0.9, 1, 0 },
		lean = { 0, 0, 0.4, 0.3, 0.66, 0.35, 0.8, -0.7, 0.92, -0.5, 1, 0 },
		spin = { 0, 0, 0.45, TURN, 1, TURN },
		rise = { 0, 0, 0.4, 3.4, 0.66, 3.8, 0.8, 0, 1, 0 },
		dash = { 0, 0, 0.66, 0, 0.8, -1.5, 1, 0 },
	},
}

local function group(level: number): number
	return math.clamp((level - 1) // 5 + 1, 1, #STYLES)
end

function Strikes.style(level: number): any
	return STYLES[group(level)]
end

local function read(track: Track?, t: number): number
	if not track then
		return 0
	end
	for i = 3, #track, 2 do
		if t <= track[i] then
			local from, to = track[i - 2], track[i]
			local part = (t - from) / math.max(to - from, 0.001)
			part = part * part * (3 - 2 * part)
			return track[i - 1] + (track[i + 1] - track[i - 1]) * part
		end
	end
	return track[#track]
end

-- Where the limbs and body are `t` of the way through an attack.
function Strikes.pose(level: number, t: number, scale: number): any
	local style = STYLES[group(level)]
	local stride = read(style.legs, t)
	return {
		legs = { 0.3 + stride * 0.7, -0.3 - stride * 0.5 },
		arms = { read(style.left, t), read(style.right, t) },
		lean = read(style.lean, t),
		twist = read(style.twist, t),
		offset = at(0, read(style.rise, t) * scale, read(style.dash, t) * scale) * turn(0, read(style.spin, t), 0),
	}
end

---------------------------------------------------------------- effects

-- Every effect is a part gliding from one place and size to another while it fades.
type Effect = { part: Part, age: number, life: number, from: CFrame, to: CFrame, small: Vector3, big: Vector3, clear: number, light: PointLight? }
local active: { Effect } = {}
local spare: { [string]: { Part } } = { Block = {}, Ball = {}, Cylinder = {} }
local MOST, MOST_LOW = 360, 110
local AWAY = at(0, 3000, 0)
local folder = Instance.new("Folder")
folder.Name = "Strikes"
folder.Parent = workspace

local function show(shape: string, color: Color3, life: number, from: CFrame, to: CFrame, small: Vector3, big: Vector3, clear: number?, delay: number?): Part?
	if #active >= (if Strikes.low then MOST_LOW else MOST) then
		return nil
	end
	local p = table.remove(spare[shape])
	if not p then
		local new = Instance.new("Part")
		new.Shape = (Enum.PartType :: any)[shape]
		new.Material = NEON
		new.Anchored = true
		new.CanCollide = false
		new.CanQuery = false
		new.CanTouch = false
		new.CastShadow = false
		new.Parent = folder
		p = new
	end
	local part = p :: Part
	part.Color = color
	part.Size = small
	part.Transparency = 1
	part.CFrame = from
	table.insert(active, { part = part, age = -(delay or 0), life = life, from = from, to = to, small = small, big = big, clear = clear or 0 })
	return part
end

local function glowLight(color: Color3, range: number)
	local last = active[#active]
	if last and not Strikes.low then
		local light = Instance.new("PointLight")
		light.Color = color
		light.Range = range
		light.Brightness = 0
		light.Parent = last.part
		last.light = light
	end
end

-- Call every frame.
function Strikes.update(dt: number)
	local parts: { BasePart } = {}
	local frames: { CFrame } = {}
	for i = #active, 1, -1 do
		local e = active[i]
		e.age += dt
		local t = e.age / e.life
		if t >= 1 then
			e.part.Transparency = 1
			if e.light then
				e.light:Destroy()
			end
			table.insert(parts, e.part)
			table.insert(frames, AWAY)
			table.insert(spare[e.part.Shape.Name], e.part)
			active[i] = active[#active]
			active[#active] = nil
		elseif t >= 0 then
			local out = 1 - (1 - t) ^ 2
			e.part.Size = e.small:Lerp(e.big, out)
			e.part.Transparency = e.clear + (1 - e.clear) * t * t
			if e.light then
				e.light.Brightness = 4 * (1 - t)
			end
			table.insert(parts, e.part)
			table.insert(frames, e.from:Lerp(e.to, out))
		end
	end
	if #parts > 0 then
		workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

function Strikes.count(): number
	return #active
end

local function some(n: number): number
	return if Strikes.low then math.max(2, n // 2) else n
end

-- A curved cut in front of `frame`, flying `travel` studs forward.
local function crescent(frame: CFrame, radius: number, width: number, pieces: number, color: Color3, life: number, travel: number, clear: number?, delay: number?)
	pieces = some(pieces)
	for i = 1, pieces do
		local a = ((i - 0.5) / pieces - 0.5) * 2.4
		local thick = width * (0.25 + math.cos(a * 1.1) * 0.75)
		local spot = frame * turn(0, a, 0) * at(0, 0, -radius)
		local far = frame * at(0, 0, -travel) * turn(0, a, 0) * at(0, 0, -radius * 1.25)
		local long = radius * 2.6 / pieces
		show("Block", color, life, spot, far, Vector3.new(long, 0.14, thick), Vector3.new(long * 1.3, 0.05, thick * 1.1), clear, (delay or 0) + i * 0.008)
	end
end

-- A ring spreading out flat from `frame`.
local function ring(frame: CFrame, from: number, to: number, pieces: number, thick: number, color: Color3, life: number, delay: number?)
	pieces = some(pieces)
	for i = 1, pieces do
		local way = frame * turn(0, i / pieces * TURN, 0)
		show("Block", color, life, way * at(0, 0, -from), way * at(0, 0, -to), Vector3.new(from * 6.6 / pieces, thick, thick), Vector3.new(to * 6.6 / pieces, thick * 0.4, thick * 0.5), 0.1, delay)
	end
end

local function flash(position: Vector3, size: number, color: Color3, life: number, clear: number?, delay: number?): Part?
	return show("Ball", color, life, at(position), at(position), Vector3.one * size * 0.25, Vector3.one * size, clear or 0.2, delay)
end

-- Bits thrown out of a point.
local function shards(position: Vector3, count: number, reach: number, size: Vector3, color: Color3, life: number, delay: number?)
	for i = 1, some(count) do
		local way = turn(0, i * 2.4 + position.X, 0) * turn(0.3 + i % 3 * 0.35, 0, 0)
		show("Block", color, life, at(position) * way, at(position) * way * at(0, 0, -reach) * turn(2, 1, 0), size, size * 0.3, 0, delay)
	end
end

-- Blades or flames bursting up out of the ground at `frame`.
local function spike(frame: CFrame, height: number, width: number, color: Color3, life: number, clear: number?, delay: number?)
	show("Block", color, life, frame * at(0, -height * 0.4, 0), frame * at(0, height * 0.45, 0), Vector3.new(width, height * 0.3, width), Vector3.new(width * 0.5, height, width * 0.5), clear, delay)
end

-- Jagged lightning from the sky to `position`.
local function bolt(position: Vector3, height: number, width: number, color: Color3, seed: number, delay: number?)
	local joints = some(9)
	local last = position
	for i = 1, joints do
		local sway = if i == joints then 0 else 1.1
		local next = position + Vector3.new(math.sin(seed + i * 2.3) * sway * 1.3, height * i / joints, math.cos(seed * 1.7 + i * 3.1) * sway * 1.3)
		local middle = CFrame.lookAt((last + next) / 2, next, Vector3.xAxis) -- points along the bolt
		local long = (next - last).Magnitude
		show("Block", WHITE, 0.3, middle, middle, Vector3.new(width * 0.45, width * 0.45, long), Vector3.new(width * 0.1, width * 0.1, long), 0, delay)
		show("Block", color, 0.42, middle, middle, Vector3.new(width, width, long * 1.03), Vector3.new(width * 0.4, width * 0.4, long), 0.35, delay)
		last = next
	end
end

-- A spirit dragon that pours out of the ninja, over the target and away.
local function dragon(frame: CFrame, s: number, glow: Color3, delay: number)
	local function path(x: number): CFrame
		return frame * at(math.sin(x * 0.55) * 1.6 * s, (3 + math.sin(x * 0.4) * 1.3) * s, -x * s)
	end
	local length = some(20)
	for i = 1, length do
		local back = (i - 1) * (20 / length) * 0.62
		local size = (1.7 - i / length * 1.2) * s
		show("Ball", if i % 2 == 0 then glow else GOLD, 0.95, path(3 - back), path(17 - back), Vector3.one * size, Vector3.one * size * 0.85, 0, delay)
	end
	local a, b = path(4), path(18)
	show("Block", glow, 0.95, a, b, Vector3.new(1.9, 1.3, 2.2) * s, Vector3.new(1.6, 1.1, 1.9) * s, 0, delay)
	show("Block", glow, 0.95, a * at(0, 0.1 * s, -1.7 * s), b * at(0, 0.1 * s, -1.6 * s), Vector3.new(1.2, 0.5, 1.6) * s, Vector3.new(1, 0.4, 1.4) * s, 0, delay)
	show("Block", GOLD, 0.95, a * at(0, -0.7 * s, -1.4 * s) * turn(-0.4, 0, 0), b * at(0, -0.6 * s, -1.3 * s) * turn(-0.5, 0, 0), Vector3.new(1, 0.3, 1.5) * s, Vector3.new(0.9, 0.25, 1.3) * s, 0, delay)
	for _, side in { -1, 1 } do
		show("Block", GOLD, 0.95, a * at(side * 0.6 * s, 1 * s, 1.1 * s) * turn(0.5, 0, 0), b * at(side * 0.6 * s, 0.9 * s, 1.1 * s) * turn(0.5, 0, 0), Vector3.new(0.25, 0.25, 2) * s, Vector3.new(0.2, 0.2, 1.7) * s, 0, delay)
		show("Ball", WHITE, 0.95, a * at(side * 0.75 * s, 0.35 * s, -0.9 * s), b * at(side * 0.65 * s, 0.3 * s, -0.8 * s), Vector3.one * 0.5 * s, Vector3.one * 0.4 * s, 0, delay)
	end
end

-- Draws one blow. `frame` is the ninja's feet, facing the target; `hit` counts the blows of this attack.
function Strikes.cast(level: number, hit: number, frame: CFrame, target: Vector3, scale: number, glow: Color3)
	local style = group(level)
	local more = math.clamp((level - 1) % 5, 0, 4) -- every level within a group adds a little
	local s = scale * (1 + more * 0.05)
	local pale = glow:Lerp(WHITE, 0.6)
	local chest = frame * at(0, 2.4 * scale, 0)
	local aim = target + Vector3.new(0, 2.4, 0)
	local floor = at(target + Vector3.new(0, 0.25, 0)) * frame.Rotation

	if style == 1 then
		crescent(chest * turn(0, 0, 1.2), 2.7 * s, 0.3 + more * 0.06, 4 + more // 2, glow, 0.22, 0.4, 0.35)
		if more >= 2 then
			flash(aim, 1 + more * 0.25, WHITE, 0.18, 0.4)
		end
	elseif style == 2 then
		local tilt = if hit == 1 then 0.7 else -0.7
		crescent(chest * turn(0, 0, tilt), 3.1 * s, 0.7 + more * 0.08, 7 + more // 2, glow, 0.28, 1, 0.15)
		crescent(chest * turn(0, 0, tilt), 2.8 * s, 0.25, 6, WHITE, 0.2, 1, 0)
		shards(aim, 3 + more // 2, 2.5, Vector3.new(0.15, 0.15, 0.6), pale, 0.3)
	elseif style == 3 then
		if hit == 1 then
			for i = 1, some(4 + more) do -- streaks of wind along the lunge
				local lane = chest * at(math.sin(i * 2.1) * 1.3 * s, math.cos(i * 1.7) * 1.1 * s, 0)
				show("Block", if i % 2 == 0 then pale else glow, 0.3, lane * at(0, 0, 1), lane * at(0, 0, -5 * s), Vector3.new(0.14, 0.14, 1.5), Vector3.new(0.05, 0.05, 6 * s), 0.1, i * 0.015)
			end
			flash(aim, 2.6 * s, glow, 0.25, 0.4)
		else
			crescent(chest * turn(0, 0, 1.1), 3.5 * s, 0.9, 8, glow, 0.32, 2, 0.1)
			crescent(chest * turn(0, 0, 1.1), 3.1 * s, 0.3, 7, WHITE, 0.24, 2, 0)
		end
		ring(frame * at(0, 0.3, 0), 0.8, 3.6 * s, 10, 0.2, glow, 0.35)
		shards(aim, 7 + more, 3.8, Vector3.new(0.4, 0.06, 0.7), glow, 0.5) -- leaves
	elseif style == 4 then
		ring(chest * at(0, (hit - 1.5) * 1.2, 0), 1.2 * s, 4.6 * s, 14, 0.3, glow, 0.38)
		ring(chest * at(0, (hit - 1.5) * 1.2, 0), 1 * s, 3.8 * s, 12, 0.14, WHITE, 0.28)
		for i = 1, 2 do -- shadows left behind
			local ghost = frame * turn(0, i * 2.1 + hit, 0) * at(0, 2.3 * scale, -1.2 * s)
			show("Block", Color3.fromRGB(70, 30, 110), 0.45, ghost, ghost * at(0, 0, -1.8 * s), Vector3.new(1.6, 4, 0.8) * scale, Vector3.new(1.2, 4.2, 0.3) * scale, 0.5)
		end
		if hit == 2 then
			crescent(chest * turn(0, 0, 0.9), 3.8 * s, 1, 8, glow, 0.35, 4, 0.1)
			flash(aim, (2.6 + more * 0.3) * s, glow, 0.3, 0.45)
		end
		shards(aim, 4 + more, 3.5, Vector3.new(0.2, 0.2, 0.9), pale, 0.4)
	elseif style == 5 then
		for i = 1, some(6 + more) do -- a line of fire racing forward
			local spot = frame * at(math.sin(i * 2.7) * 0.5 * s, 0, -(1.4 + i * 1.15) * s) * turn(0, i, 0.1)
			spike(spot, (2.2 + i % 3 * 0.9) * s, 1.1 * s, if i % 2 == 0 then GOLD else glow, 0.5, 0.1, i * 0.03)
			spike(spot * at(0.5 * s, 0, 0.3), 1.4 * s, 0.6 * s, Color3.fromRGB(255, 60, 30), 0.45, 0.2, i * 0.03 + 0.02)
		end
		crescent(chest * turn(0, 0, math.pi / 2), 3.9 * s, 1.1, 9, glow, 0.35, 2, 0.1)
		ring(frame * at(0, 0.3, 0), 1 * s, 5.5 * s, 14, 0.4, glow, 0.45)
		ring(frame * at(0, 0.4, 0), 0.8 * s, 3.8 * s, 12, 0.3, GOLD, 0.4, 0.06)
		crescent(chest * turn(0, 0, math.pi / 2), 3.4 * s, 0.4, 8, pale, 0.28, 2, 0)
		for i = 1, some(10 + more) do
			local way = at(target) * turn(0, i / (10 + more) * TURN, 0) * at(0, 0, -2.6 * s) * turn(-0.3, 0, 0)
			spike(way, (2.4 + i % 3 * 0.8) * s, 0.8 * s, if i % 3 == 0 then GOLD else glow, 0.5, 0.15, 0.08 + i * 0.008)
		end
		shards(aim, 7 + more, 5, Vector3.new(0.3, 0.3, 0.3), GOLD, 0.6)
		flash(aim, (3.6 + more * 0.3) * s, glow, 0.35, 0.35)
		glowLight(glow, 22)
	elseif style == 6 then
		if hit == 1 then
			crescent(chest, 3.6 * s, 1.4, 11, glow, 0.5, 8, 0.05)
			crescent(chest, 3.2 * s, 0.4, 9, WHITE, 0.4, 8, 0)
			shards(aim, 6, 4, Vector3.new(0.2, 0.2, 1), pale, 0.4)
		else
			crescent(chest * turn(0, 0, math.pi / 2), 4.4 * s, 1.5, 11, glow, 0.45, 3, 0.05)
			crescent(chest * turn(0, 0, math.pi / 2), 3.9 * s, 0.4, 9, WHITE, 0.35, 3, 0)
			ring(floor, 1, 6 * s, 16, 0.5, glow, 0.5)
			ring(floor, 1, 4 * s, 12, 0.3, WHITE, 0.45, 0.08)
			for i = 1, some(7) do -- cracks of light in the ground
				local way = floor * turn(0, i / 7 * TURN + 0.3, 0)
				show("Block", GOLD, 0.7, way * at(0, -0.05, -1), way * at(0, -0.05, -2.8 * s), Vector3.new(0.4, 0.1, 1), Vector3.new(0.12, 0.1, 4.6 * s), 0, 0.03)
			end
			for i = 1, some(5 + more) do -- golden swords bursting from the earth
				local way = floor * turn(0, i / (5 + more) * TURN, 0) * at(0, 0, -2.6 * s) * turn(-0.3, 0, 0)
				spike(way, 5 * s, 0.6 * s, if i % 2 == 0 then pale else glow, 0.6, 0.05, 0.05 + i * 0.015)
			end
			flash(aim, (4.6 + more * 0.3) * s, glow, 0.4, 0.4)
			glowLight(glow, 30)
		end
	elseif style == 7 then
		local last = hit == 3
		for i = 1, some((if last then 7 else 4) + more) do -- ice swords dropping out of the sky
			local way = at(target) * turn(0, i * 2.4 + hit, 0) * at(0, 0, -(0.4 + i % 3 * 1) * s) * turn(0.15, 0, 0)
			local wait = i * 0.02
			show("Block", glow, 0.42, way * at(0, 15, 0), way * at(0, 1.4 * s, 0), Vector3.new(0.55, 3.4, 0.16) * s, Vector3.new(0.5, 3.4, 0.14) * s, 0.1, wait)
			show("Block", WHITE, 0.42, way * at(0, 15, 0), way * at(0, 1.4 * s, 0), Vector3.new(0.14, 3.6, 0.2) * s, Vector3.new(0.12, 3.6, 0.18) * s, 0, wait)
		end
		ring(floor, 0.8, (if last then 7 else 4) * s, if last then 18 else 12, 0.35, glow, 0.5, 0.15)
		shards(aim, 7 + more, 5, Vector3.new(0.25, 0.5, 0.7), pale, 0.6, 0.18)
		if last then
			for i = 1, some(10) do -- a crown of ice
				local way = floor * turn(0, i / 10 * TURN, 0) * at(0, 0, -3.1 * s) * turn(-0.45, 0, 0)
				spike(way, (3.6 + i % 2 * 1.8) * s, 1 * s, if i % 2 == 0 then pale else glow, 0.8, 0.15, 0.12)
			end
			ring(floor, 0.8, 5 * s, 14, 0.25, WHITE, 0.55, 0.25)
			flash(aim, (6 + more * 0.3) * s, glow, 0.5, 0.5, 0.12)
			glowLight(glow, 34)
		end
	else
		if hit == 1 then -- power gathering
			for i = 1, some(12) do
				local way = chest * turn(i * 1.9, i * 2.4, 0)
				show("Ball", if i % 3 == 0 then GOLD else glow, 0.4, way * at(0, 0, -6 * s), way * at(0, 0, -0.6), Vector3.one * 0.7 * s, Vector3.one * 0.2, 0, i * 0.01)
			end
			ring(frame * at(0, 0.3, 0), 5 * s, 1.2 * s, 16, 0.3, glow, 0.45)
			ring(chest, 1 * s, 5 * s, 16, 0.3, pale, 0.45, 0.15)
		elseif hit == 2 then
			for i = 1, 2 + more // 2 do
				local a = i * 2.4
				local spot = target + Vector3.new(math.cos(a), 0, math.sin(a)) * (if i == 1 then 0 else 3.2)
				bolt(spot, 30, 0.42 * s, glow, i * 1.3 + target.X, i * 0.05)
				flash(spot + Vector3.new(0, 1, 0), 3 * s, pale, 0.3, 0.3, i * 0.05)
			end
			glowLight(glow, 36)
			ring(floor, 1, 6 * s, 16, 0.45, glow, 0.5)
			shards(aim, 8, 6, Vector3.new(0.2, 0.2, 1.2), pale, 0.45)
		else
			if level >= 40 then -- first, so it always shows
				dragon(frame, s, glow, 0)
			end
			crescent(chest * turn(0, 0, math.pi / 2), 5 * s, 1.9, 13, glow, 0.5, 4, 0.05)
			crescent(chest * turn(0, 0, math.pi / 2), 4.4 * s, 0.5, 10, WHITE, 0.4, 4, 0)
			crescent(chest * turn(0, 0, 0.15), 4.6 * s, 1.3, 11, GOLD, 0.5, 7, 0.1, 0.06)
			for i = 1, 3 + more // 2 do
				local a = i / (3 + more // 2) * TURN
				bolt(target + Vector3.new(math.cos(a), 0, math.sin(a)) * 5, 32, 0.48 * s, glow, i * 2.9 + target.Z, i * 0.04)
			end
			for i = 1, 3 do
				ring(floor * at(0, i * 0.3, 0), 1, (4 + i * 1.8) * s, 18, 0.55, if i == 2 then GOLD else glow, 0.6, i * 0.07)
			end
			for i = 1, some(9) do
				local way = floor * turn(0, i / 9 * TURN, 0) * at(0, 0, -3.4 * s) * turn(-0.25, 0, 0)
				spike(way, (5 + i % 3 * 1.4) * s, 0.8 * s, if i % 3 == 0 then GOLD else glow, 0.7, 0.1, 0.05 + i * 0.01)
			end
			flash(aim, (8 + more * 0.4) * s, glow, 0.55, 0.6)
			glowLight(glow, 45)
			flash(aim, 4 * s, WHITE, 0.3, 0.35)
		end
	end
end

return Strikes
