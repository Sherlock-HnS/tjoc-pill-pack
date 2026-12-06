-- Pseudo 8-way movement: the models only have a forward walk cycle, so the
-- root bone is turned toward the movement direction in 45 degree steps.
--
--     rm2 = { lean = { rootBone = "Root", axis = "pitch" } }
--
-- Going backwards is handled by the pill base, which plays the cycle in
-- reverse (reverseOnBackpedal). This stage reads that decision from the
-- puppet's networked playback rate instead of recomputing it, so the lean
-- can never disagree with the animation the server chose.
--
-- Exposes puppet.rm2LeanAngle for the aim stage to compensate against.

local enabledConVar = CreateClientConVar("rm2_8waysmovement", "1", true, false, "Toggle the pseudo 8-way movement lean (0 or 1)")

RM2.Config.AddMenu("Settings", function(panel)
	panel:Help("Animation")
	panel:CheckBox("Enable 8-Way Movement Cycle", "rm2_8waysmovement")
end)

local MOVE_SPEED_THRESHOLD = 10 -- matches the pill base's backpedal check
local TURN_SPEED = 250 -- degrees per second
local SNAP_HYSTERESIS = 8 -- degrees past a boundary before changing step

local function SetRootAngle(puppet, config, rootIndex, value)
	local angle = Angle(0, 0, 0)
	local axis = config.axis or "yaw"
	if axis == "pitch" then
		angle.p = value
	elseif axis == "roll" then
		angle.r = value
	else
		angle.y = value
	end
	puppet:ManipulateBoneAngles(rootIndex, angle)
end

-- Holds the previous 45 degree step until the angle is clearly past the
-- halfway point, so diagonal input does not flicker between two steps.
local function Snap(angle, previous)
	if previous and math.abs(math.AngleDifference(angle, previous)) <= 22.5 + SNAP_HYSTERESIS then
		return previous
	end
	return math.NormalizeAngle(math.Round(angle / 45) * 45)
end

local function TargetLean(ply, puppet, state)
	local velocity = ply:GetVelocity()
	velocity.z = 0

	-- Airborne glides and standing still play unturned.
	if not ply:IsOnGround() or velocity:Length() <= MOVE_SPEED_THRESHOLD then
		state.snapped = nil
		return 0
	end

	local relative = math.NormalizeAngle(velocity:Angle().y - puppet:GetAngles().y)
	local backward = puppet:GetPlaybackRate() < 0

	if backward ~= state.backward then
		state.backward = backward
		state.snapped = nil
	end

	if backward then
		-- Reversed cycle already walks backwards; only turn for back-diagonals.
		state.snapped = Snap(math.NormalizeAngle(relative - 180), state.snapped)
		return math.Clamp(state.snapped, -45, 45)
	end

	state.snapped = Snap(relative, state.snapped)
	return math.Clamp(state.snapped, -90, 90)
end

RM2.Render.AddStage("lean", 10, function(entries)
	local enabled = enabledConVar:GetBool()
	local step = FrameTime() * TURN_SPEED

	for _, entry in ipairs(entries) do
		local config = entry.config.lean
		if not config then continue end

		local puppet = entry.puppet
		local rootIndex = RM2.Render.GetBoneIndex(puppet, config.rootBone)
		if not rootIndex then
			if not puppet.rm2LeanWarned then
				print("[RM2 lean] Bone '" .. tostring(config.rootBone) .. "' not found on " .. tostring(puppet:GetModel()))
				puppet.rm2LeanWarned = true
			end
			continue
		end

		if not enabled then
			if puppet.rm2LeanAngle ~= 0 then
				SetRootAngle(puppet, config, rootIndex, 0)
				puppet.rm2LeanAngle = 0
				puppet.rm2LeanState = nil
			end
			continue
		end

		local state = puppet.rm2LeanState or {}
		puppet.rm2LeanState = state

		local target = TargetLean(entry.ply, puppet, state)
		puppet.rm2LeanAngle = math.ApproachAngle(puppet.rm2LeanAngle or 0, target, step)
		SetRootAngle(puppet, config, rootIndex, puppet.rm2LeanAngle)
	end
end)
