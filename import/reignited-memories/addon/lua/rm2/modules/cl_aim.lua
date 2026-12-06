-- Head/torso aim: offset bones turn toward where the player is looking,
-- compensating for the 8-way root lean so the head stays on target.
--
--     rm2 = { aim = { bones = {
--         ["Offset_Head"] = {
--             weight = 0.8, crouchWeight = 0.6,
--             aimYawAxis = "yaw", aimPitchAxis = "roll",
--             crouchAimYawAxis = "pitch", crouchAimPitchAxis = "roll",
--             compensateLean = 0.3, axis = "yaw",
--             crouchCompensateAxis = "pitch", crouchCompensateWeight = 0.6,
--             lockYaw = false, invertPitch = false, skipCrouchLean = false,
--         },
--     } } }

local enabledConVar = CreateClientConVar("rm2_lookaim", "1", true, false, "Toggle the pill head/torso aim tracking (0 or 1)")

RM2.Config.AddMenu("Settings", function(panel)
	panel:CheckBox("Enable Aim Script", "rm2_lookaim")
end)

local MAX_YAW = 70
local LIMIT_LOOK_UP = 60
local LIMIT_LOOK_DOWN = 30
local LERP_SPEED = 6.5

local function AddToAxis(angle, axis, value)
	if axis == "pitch" then
		angle.p = angle.p + value
	elseif axis == "roll" then
		angle.r = angle.r + value
	else
		angle.y = angle.y + value
	end
end

local function ResetBones(puppet, bones)
	for boneName in pairs(bones) do
		local boneIndex = RM2.Render.GetBoneIndex(puppet, boneName)
		if boneIndex then
			puppet:ManipulateBoneAngles(boneIndex, angle_zero)
		end
	end
	puppet.rm2AimAngles = nil
end

-- Looking further round than this, the head eases back to neutral, reaching
-- it at BEHIND_NEUTRAL. A hard switch to "mirror" mode used to swing the
-- head across to the other shoulder, through a badly twisted pose.
local BEHIND_FADE_START = 90
local BEHIND_NEUTRAL = 150

local function LookAngles(ply, puppet)
	local look = ply:GetAimVector()
	local x = look:Dot(puppet:GetForward())
	local y = look:Dot(puppet:GetRight())
	local z = look:Dot(puppet:GetUp())

	local yaw = math.deg(math.atan2(-y, x))
	local pitch = math.deg(math.atan2(-z, math.sqrt(x * x + y * y)))

	local fade = 1 - math.Clamp((math.abs(yaw) - BEHIND_FADE_START) / (BEHIND_NEUTRAL - BEHIND_FADE_START), 0, 1)

	return math.Clamp(yaw, -MAX_YAW, MAX_YAW) * fade,
		math.Clamp(pitch, -LIMIT_LOOK_UP, LIMIT_LOOK_DOWN) * fade
end

local function BoneTarget(bone, yaw, pitch, crouching, lean)
	local target = Angle(0, 0, 0)
	local weight = (crouching and bone.crouchWeight) or bone.weight

	local yawAxis = (crouching and bone.crouchAimYawAxis) or bone.aimYawAxis or "yaw"
	local pitchAxis = (crouching and bone.crouchAimPitchAxis) or bone.aimPitchAxis or "roll"

	AddToAxis(target, yawAxis, bone.lockYaw and 0 or yaw * weight)
	AddToAxis(target, pitchAxis, pitch * weight * (bone.invertPitch and -1 or 1))

	if bone.compensateLean and not (crouching and bone.skipCrouchLean) then
		local compensation = (crouching and bone.crouchCompensateWeight) or bone.compensateLean
		local axis = (crouching and bone.crouchCompensateAxis) or bone.axis or "yaw"
		AddToAxis(target, axis, -lean * compensation)
	end

	return target
end

local wasEnabled = true

RM2.Render.AddStage("aim", 20, function(entries)
	local enabled = enabledConVar:GetBool()

	if not enabled then
		if wasEnabled then
			for _, entry in ipairs(entries) do
				if entry.config.aim then ResetBones(entry.puppet, entry.config.aim.bones) end
			end
			wasEnabled = false
		end
		return
	end
	wasEnabled = true

	local blend = FrameTime() * LERP_SPEED

	for _, entry in ipairs(entries) do
		local aim = entry.config.aim
		if not aim then continue end

		local ply, puppet = entry.ply, entry.puppet
		local crouching = ply:Crouching()
		local lean = puppet.rm2LeanAngle or 0
		local yaw, pitch = LookAngles(ply, puppet)
		local jumpscaring = ply:GetNW2Bool("RM2.Jumpscaring", false)

		local current = puppet.rm2AimAngles or {}
		puppet.rm2AimAngles = current

		for boneName, bone in pairs(aim.bones) do
			local boneIndex = RM2.Render.GetBoneIndex(puppet, boneName)
			if not boneIndex then continue end

			-- Jumpscare animations play as authored: ease every bone to neutral.
			local target = jumpscaring and angle_zero or BoneTarget(bone, yaw, pitch, crouching, lean)
			current[boneIndex] = LerpAngle(blend, current[boneIndex] or Angle(0, 0, 0), target)
			puppet:ManipulateBoneAngles(boneIndex, current[boneIndex])
		end
	end
end)
