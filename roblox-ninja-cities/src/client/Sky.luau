--!strict
-- The day and night cycle: sunrise, day, sunset and night, each Config.SKY_PHASE seconds long. It follows Roblox's own
-- clock, so everyone sees the same sky at the same moment, on every server.
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config")) :: any

local Sky = { low = false }

local rgb = Color3.fromRGB

-- from, to: the hours the sun (or moon) moves through. Sunrise and sunset cross only about two hours each, so they
-- last as long as the day and the night. lamps: how brightly the lanterns shine.
type Look = {
	name: string, from: number, to: number,
	outdoor: Color3, brightness: number, tint: Color3,
	air: Color3, decay: Color3, haze: number, density: number, glare: number, cloud: Color3, lamps: number,
}
local LOOKS: { Look } = {
	{ name = "Sunrise", from = 5.2, to = 7.4, outdoor = rgb(152, 130, 134), brightness = 2.1, tint = rgb(255, 243, 228), air = rgb(255, 208, 160), decay = rgb(240, 150, 96), haze = 1.6, density = 0.29, glare = 0.3, cloud = rgb(255, 218, 176), lamps = 0.35 },
	{ name = "Day", from = 7.4, to = 16.6, outdoor = rgb(150, 150, 158), brightness = 2.6, tint = rgb(255, 255, 255), air = rgb(214, 230, 250), decay = rgb(160, 186, 220), haze = 0.7, density = 0.22, glare = 0, cloud = rgb(255, 255, 255), lamps = 0 },
	{ name = "Sunset", from = 16.6, to = 18.8, outdoor = rgb(150, 116, 142), brightness = 2.1, tint = rgb(255, 232, 212), air = rgb(255, 158, 92), decay = rgb(126, 62, 140), haze = 2, density = 0.31, glare = 0.5, cloud = rgb(255, 152, 90), lamps = 0.5 },
	{ name = "Night", from = 18.8, to = 29.2, outdoor = rgb(98, 106, 158), brightness = 1.7, tint = rgb(218, 226, 255), air = rgb(72, 86, 146), decay = rgb(26, 30, 70), haze = 0.8, density = 0.24, glare = 0, cloud = rgb(64, 70, 112), lamps = 1 },
}
local BLEND = 0.2 -- the share of each part, at its start and end, spent fading from and to its neighbors

-- What the sky is at `now` seconds: the hour, the two looks it lies between, how far along, and the part's name.
function Sky.at(now: number): (number, Look, Look, number, string)
	local along = now / Config.SKY_PHASE % #LOOKS
	local i = math.floor(along) + 1
	local part = along % 1
	local look = LOOKS[i]
	local hour = (look.from + (look.to - look.from) * part) % 24
	local before, after = LOOKS[(i - 2) % #LOOKS + 1], LOOKS[i % #LOOKS + 1]
	local function ease(t: number): number
		return t * t * (3 - 2 * t)
	end
	if part < BLEND then
		return hour, before, look, ease(0.5 + part / BLEND / 2), look.name
	elseif part > 1 - BLEND then
		return hour, look, after, ease((part - 1 + BLEND) / BLEND / 2), look.name
	end
	return hour, look, look, 0, look.name
end

local air: Atmosphere
local clouds: Clouds
local grade: ColorCorrectionEffect
local lamps: { PointLight } = {}

function Sky.start(map: Instance)
	local function add(class: string, parent: Instance): any
		local thing = Instance.new(class)
		thing.Name = "Cycle" .. class
		thing.Parent = parent
		return thing
	end
	air = (Lighting:FindFirstChildOfClass("Atmosphere") or add("Atmosphere", Lighting)) :: Atmosphere
	local sky = add("Sky", Lighting) :: any -- Roblox's own sky, with more stars and a bigger moon
	sky.StarCount = 5000
	sky.MoonAngularSize = 18
	sky.SunAngularSize = 18
	grade = add("ColorCorrectionEffect", Lighting)
	clouds = add("Clouds", workspace.Terrain)
	clouds.Cover = 0.52
	clouds.Density = 0.3
	for _, thing in map:GetDescendants() do
		if thing:IsA("BasePart") and (thing.Name == "LanternLight" or thing.Name == "LampLight" or thing.Name == "Embers") then
			local light = Instance.new("PointLight")
			light.Color = thing.Color
			light.Range = if thing.Name == "Embers" then 26 else 20
			light.Shadows = false
			light.Enabled = false
			light.Parent = thing
			table.insert(lamps, light)
		end
	end
end

local last = -1
local lampsAt = -1
function Sky.update(now: number)
	if now - last < 0.05 and now >= last then
		return -- twenty times a second looks smooth, as the sun moves so slowly
	end
	last = now
	local hour, a, b, t = Sky.at(now)
	local function mix(from: number, to: number): number
		return from + (to - from) * t
	end
	Lighting.ClockTime = hour
	Lighting.Brightness = mix(a.brightness, b.brightness)
	Lighting.OutdoorAmbient = a.outdoor:Lerp(b.outdoor, t)
	grade.TintColor = a.tint:Lerp(b.tint, t)
	air.Color = a.air:Lerp(b.air, t)
	air.Decay = a.decay:Lerp(b.decay, t)
	air.Haze = mix(a.haze, b.haze)
	air.Density = mix(a.density, b.density)
	air.Glare = mix(a.glare, b.glare)
	clouds.Color = a.cloud:Lerp(b.cloud, t)
	clouds.Enabled = not Sky.low

	-- Lamps change in small steps, and stay off in Low Detail
	local glow = if Sky.low then 0 else math.floor(mix(a.lamps, b.lamps) * 20 + 0.5) / 20
	if glow ~= lampsAt then
		lampsAt = glow
		for _, light in lamps do
			light.Brightness = glow * 1.6
			light.Enabled = glow > 0
		end
	end
end

return Sky
