--!strict
-- Plays the music and sound effects listed in Config.Sounds.
local SoundService = game:GetService("SoundService")
local Config = require(game:GetService("ReplicatedStorage").Shared.Config) :: any

local Audio = {}

local HEARING = 180 -- studs; fights further away than this are silent
local BATTLE_HOLD = 6 -- seconds battle music keeps going after the last blow
local FADE_TIME = 1.5

-- Shortest gap between two plays of the same sound, so a big battle isn't a wall of noise.
local GAPS = {
	arrow = 0.12,
	merge = 0.07,
	attack1 = 0.1,
	attack2 = 0.1,
	attack3 = 0.13,
	attack4 = 0.18,
	attack5 = 0.2,
	attack6 = 0.22,
	attack7 = 0.25,
	attack8 = 0.45,
	whoosh = 0.2,
	boom = 0.5,
	roar = 1.5,
}

local musicGroup = Instance.new("SoundGroup")
musicGroup.Name = "Music"
musicGroup.Volume = 1
musicGroup.Parent = SoundService
local effectGroup = Instance.new("SoundGroup")
effectGroup.Name = "Effects"
effectGroup.Volume = 1
effectGroup.Parent = SoundService

local lastPlayed: { [string]: number } = {}

local function source(name: string): string?
	local entry = Config.Sounds[name]
	return if entry.id ~= 0 then "rbxassetid://" .. entry.id else nil
end

local function ready(name: string): boolean
	local now = os.clock()
	if now - (lastPlayed[name] or -1) < ((GAPS :: any)[name] or 0) then
		return false
	end
	lastPlayed[name] = now
	return true
end

local function start(name: string, parent: Instance, speed: number, volume: number): boolean
	local id = source(name)
	if not id then
		return false
	end
	local sound = Instance.new("Sound")
	sound.Name = name
	sound.SoundId = id
	sound.Volume = Config.Sounds[name].volume * volume
	sound.PlaybackSpeed = speed
	sound.RollOffMode = Enum.RollOffMode.InverseTapered
	sound.RollOffMinDistance = 25
	sound.RollOffMaxDistance = HEARING
	sound.SoundGroup = effectGroup
	sound.Parent = parent
	sound:Play()
	-- Timed rather than using Ended, which never fires if a sound fails to load.
	task.delay(9, function()
		sound:Destroy()
	end)
	return true
end

-- A sound heard the same wherever you are.
function Audio.play(name: string, speed: number?, volume: number?)
	if effectGroup.Volume > 0 and ready(name) then
		start(name, SoundService, speed or 1, volume or 1)
	end
end

-- A sound coming from a place in the world.
function Audio.at(name: string, position: Vector3, speed: number?)
	local camera = workspace.CurrentCamera
	if effectGroup.Volume == 0 or not camera or (camera.CFrame.Position - position).Magnitude > HEARING or not ready(name) then
		return
	end
	local spot = Instance.new("Attachment")
	spot.Name = "SoundSpot"
	spot.Position = position -- Terrain sits at the origin, so this is a world position
	spot.Parent = workspace.Terrain
	start(name, spot, (speed or 1) * (0.92 + math.random() * 0.16), 1)
	task.delay(9, function()
		spot:Destroy()
	end)
end

-- A sound that never stops, coming from `part`. It is silent `reach` studs away and grows louder as you walk up.
function Audio.loop(name: string, part: BasePart, reach: number, speed: number)
	local id = source(name)
	if not id then
		return
	end
	local sound = Instance.new("Sound")
	sound.Name = name
	sound.SoundId = id
	sound.Looped = true
	sound.Volume = Config.Sounds[name].volume
	sound.PlaybackSpeed = speed
	sound.RollOffMode = Enum.RollOffMode.InverseTapered
	sound.RollOffMinDistance = 18
	sound.RollOffMaxDistance = reach
	sound.SoundGroup = effectGroup
	sound.Parent = part
	sound:Play()
end

local function track(name: string): Sound?
	local id = source(name)
	if not id then
		return nil
	end
	local sound = Instance.new("Sound")
	sound.Name = name
	sound.SoundId = id
	sound.Looped = true
	sound.Volume = 0
	sound.SoundGroup = musicGroup
	sound.Parent = SoundService
	sound:Play()
	return sound
end

local calm = track("music_calm")
local battle = track("music_battle")
local blend = 0 -- 0 calm, 1 battle
local battleLeft = 0

-- Call every frame. Fades between calm and battle music depending on whether your ninjas are fighting.
function Audio.update(dt: number, battling: boolean)
	battleLeft = if battling then BATTLE_HOLD else math.max(0, battleLeft - dt)
	local goal = if battleLeft > 0 and battle then 1 else 0
	blend += math.clamp(goal - blend, -dt / FADE_TIME, dt / FADE_TIME)
	if calm then
		calm.Volume = Config.Sounds.music_calm.volume * (1 - blend)
	end
	if battle then
		battle.Volume = Config.Sounds.music_battle.volume * blend
	end
end

function Audio.setMusic(on: boolean)
	musicGroup.Volume = if on then 1 else 0
end

function Audio.setEffects(on: boolean)
	effectGroup.Volume = if on then 1 else 0
end

return Audio
