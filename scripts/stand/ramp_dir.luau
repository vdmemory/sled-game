--!nolint
-- Направление трамплинов: у каждой детали «Ramp» (клин Props.ramp, плита гребня #75, трамплины островков,
-- лестницы) «вперёд» по правилу SledController (TRACK_PARTS.Ramp = −1 → −LookVector) должно смотреть вниз
-- по трассе (по LookVector своего куска). Иначе на трамплине сани разворачивает и отбрасывает назад
-- (баг владельца 2026-12-04: плита гребня без разворота на 180°).
--   python3 scripts/stand/run.py scripts/stand/ramp_dir.luau     (уровни 1–STAND_LEVELS, по умолчанию 15)

local RS = game:GetService("ReplicatedStorage")
RS.FindFirstChild = function(self, n) return rawget(self, n) end
Config = require(SHARED.Config)
local Track = require(SHARED.Track)

local LEVELS = STAND_LEVELS or 15
local ramps, bad = 0, 0
for level = 1, LEVELS do
	local t = Track.new(0, level, 0, CFrame.new(Config.TRACKS_ORIGIN))
	for i, seg in t.segments do
		local idx = i - 1
		if not t.built[idx] then
			t:buildSegment(idx)
		end
		local m = t.built[idx]
		if m then
			local f = seg.cf.LookVector
			local fwd = Vector3.new(f.X, 0, f.Z)
			for _, d in m:GetDescendants() do
				if d:IsA("BasePart") and d.Name == "Ramp" then
					ramps += 1
					local l = -d.CFrame.LookVector
					local rd = Vector3.new(l.X, 0, l.Z)
					local dot = rd.X * fwd.X + rd.Z * fwd.Z
					local norm = math.sqrt((rd.X * rd.X + rd.Z * rd.Z) * (fwd.X * fwd.X + fwd.Z * fwd.Z))
					if norm < 1e-6 or dot / norm < 0.5 then
						bad += 1
						print(string.format("ПЛОХО: уровень %d, кусок %d (%s): «вперёд» трамплина против трассы (cos %.2f)", level, idx, seg.kind, if norm > 0 then dot / norm else 0))
					end
				end
			end
			m:Destroy()
			t.built[idx] = nil
		end
	end
	t:destroy()
end
assert(ramps > 0, "не найдено ни одного трамплина — стенд ничего не проверил")
assert(bad == 0, bad .. " трамплинов смотрят против трассы")
print(string.format("ramp_dir: уровни 1–%d, трамплинов %d, все смотрят вниз по трассе", LEVELS, ramps))
