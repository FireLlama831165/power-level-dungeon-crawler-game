--!strict
-- Makes white foam slide down the waterfalls, and the water roar. Only for this player, and the foam only on waterfalls
-- near enough to see.
local Audio = require(script.Parent.Audio) :: any

local Falls = {}

local NEAR = 480
local HEARD = 170 -- studs from the pool; cities and the ring road are further away than this

type Foam = { part: BasePart, top: CFrame, drop: number, speed: number, phase: number }
local foams: { Foam } = {}

function Falls.start(nature: Instance)
	for i, model in nature:GetChildren() do
		local pool = if model.Name == "Waterfall" then model:FindFirstChild("PondBed") else nil
		if pool and pool:IsA("BasePart") then
			Audio.loop("waterfall", pool, HEARD, 0.94 + i % 4 * 0.04) -- slightly different, so they aren't all alike
		end
	end
	for _, part in nature:GetDescendants() do
		if part.Name == "FallFoam" and part:IsA("BasePart") then
			table.insert(foams, {
				part = part,
				top = part.CFrame,
				drop = part:GetAttribute("Drop") :: number,
				speed = part:GetAttribute("Speed") :: number,
				phase = part:GetAttribute("Phase") :: number,
			})
		end
	end
end

-- Adds every piece that should move, and where to, to the two lists.
function Falls.flow(now: number, eye: Vector3, parts: { BasePart }, frames: { CFrame })
	for _, foam in foams do
		if foam.part.Parent and (foam.top.Position - eye).Magnitude < NEAR then
			local along = (now * foam.speed + foam.phase) % 1
			table.insert(parts, foam.part)
			table.insert(frames, foam.top * CFrame.new(0, -foam.drop * (0.55 * along + 0.45 * along * along), 0)) -- it speeds up on the way
		end
	end
end

return Falls
