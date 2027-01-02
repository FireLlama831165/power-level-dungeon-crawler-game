--!strict
-- Makes the koi swim round their ponds. Only on this player's screen, and only in ponds near enough to see.
local Koi = {}

local NEAR = 170

type Piece = { part: BasePart, offset: CFrame, tail: boolean }
type Fish = { pieces: { Piece }, middle: Vector3, reach: number, speed: number, phase: number }
local fish: { Fish } = {}

function Koi.start(nature: Instance)
	for _, model in nature:GetDescendants() do
		if model.Name == "KoiFish" and model:IsA("Model") then
			local pieces: { Piece } = {}
			local body = model:FindFirstChild("KoiBody") :: BasePart?
			if body then
				for _, part in model:GetChildren() do
					if part:IsA("BasePart") then
						table.insert(pieces, { part = part, offset = body.CFrame:ToObjectSpace(part.CFrame), tail = part:GetAttribute("Tail") == true })
					end
				end
				table.insert(fish, {
					pieces = pieces,
					middle = model:GetAttribute("Middle") :: Vector3,
					reach = model:GetAttribute("Reach") :: number,
					speed = model:GetAttribute("Speed") :: number,
					phase = model:GetAttribute("Phase") :: number,
				})
			end
		end
	end
end

-- Adds every piece that should move, and where to, to the two lists.
function Koi.swim(now: number, eye: Vector3, parts: { BasePart }, frames: { CFrame })
	for _, f in fish do
		if (f.middle - eye).Magnitude < NEAR then
			local turn = now * f.speed + f.phase
			local function at(angle: number): Vector3 -- a lazy oval that drifts in and out
				local reach = f.reach * (0.82 + 0.18 * math.sin(angle * 1.7 + f.phase))
				return f.middle + Vector3.new(math.cos(angle) * reach, 0, math.sin(angle) * reach * 0.85)
			end
			local here = at(turn)
			local wag = math.sin(now * 5 + f.phase * 3)
			local frame = CFrame.lookAt(here, at(turn + (if f.speed > 0 then 0.05 else -0.05))) * CFrame.Angles(0, wag * 0.1, 0)
			for _, piece in f.pieces do
				if piece.part.Parent then
					table.insert(parts, piece.part)
					table.insert(frames, frame * (if piece.tail then CFrame.new(0, 0, 0.7) * CFrame.Angles(0, -wag * 0.45, 0) * CFrame.new(0, 0, -0.7) * piece.offset else piece.offset))
				end
			end
		end
	end
end

return Koi
