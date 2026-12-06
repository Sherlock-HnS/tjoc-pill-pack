-- Ground-adaptive limb IK. Runs last in the render pipeline so it solves
-- against this frame's lean and aim offsets: a planted hand stays on the
-- ground even while look-aiming twists the spine above it.
--
-- Any number of two-joint limbs (hip/knee/ankle or shoulder/elbow/wrist):
--
--     rm2 = { footIK = {
--         stepUpHeight = 40,
--         limbs = {
--             leftLeg  = { upper = "L_UpperLeg_jnt", knee = "L_Knee_jnt", ankle = "L_Ankle_jnt" },
--             rightLeg = { upper = "R_UpperLeg_jnt", knee = "R_Knee_jnt", ankle = "R_Ankle_jnt" },
--             leftArm  = { upper = "L_Shoulder_jnt", knee = "L_Elbow_jnt", ankle = "L_Wrist_jnt",
--                          footHeight = 3, crouchOnly = true },
--         },
--     } }
--
-- Per limb, footHeight and stepUpHeight override the shared values, and
-- crouchOnly limits the limb to crouch poses (e.g. a crawl). The old
-- `left = {...}, right = {...}` form still works. The remaining tuning is
-- global, through the rm2_footik_* convars.

local enabled = CreateClientConVar("rm2_footik", "1", true, false, "Enable visual ground-adaptive foot IK for pills (0 or 1)")
local debugEnabled = CreateClientConVar("rm2_footik_debug", "0", false, false, "Draw foot IK traces, targets and surface normals (0 or 1)")
local footHeightConVar = CreateClientConVar("rm2_footik_footheight", "5", true, false, "Foot IK ankle height above the contact surface", 0, 30)
local contactDistanceConVar = CreateClientConVar("rm2_footik_contactdistance", "9", true, false, "Maximum ankle-to-ground distance for foot IK", 1, 50)
local hullHalfWidthConVar = CreateClientConVar("rm2_footik_hullhalfwidth", "9", true, false, "Foot IK trace hull half-width", 1, 40)
local hullHeightConVar = CreateClientConVar("rm2_footik_hullheight", "8", true, false, "Foot IK trace hull height", 1, 40)
local traceUpConVar = CreateClientConVar("rm2_footik_traceup", "18", true, false, "Foot IK trace distance above the ankle", 1, 100)
local traceDownConVar = CreateClientConVar("rm2_footik_tracedown", "54", true, false, "Foot IK trace distance below the ankle", 1, 150)
local stepDownHeightConVar = CreateClientConVar("rm2_footik_stepdownheight", "40", true, false, "Maximum height foot IK can step down", 1, 150)
local blendSpeedConVar = CreateClientConVar("rm2_footik_blendspeed", "13", true, false, "Foot IK rotational blend speed", 1, 50)

RM2.Config.AddMenu("Settings", function(panel)
	panel:Help("Experimental IK")
	panel:CheckBox("Enable Experimental IK", "rm2_footik")
	panel:NumSlider("Foot Height", "rm2_footik_footheight", 0, 30, 1)
	panel:NumSlider("Ground Contact Distance", "rm2_footik_contactdistance", 1, 50, 1)
	panel:NumSlider("Hull Half-Width", "rm2_footik_hullhalfwidth", 1, 40, 1)
	panel:NumSlider("Hull Height", "rm2_footik_hullheight", 1, 40, 1)
	panel:NumSlider("Trace Distance Up", "rm2_footik_traceup", 1, 100, 1)
	panel:NumSlider("Trace Distance Down", "rm2_footik_tracedown", 1, 150, 1)
	panel:NumSlider("Step Down Height", "rm2_footik_stepdownheight", 1, 150, 1)
	panel:NumSlider("Rotation Blend Speed", "rm2_footik_blendspeed", 1, 50, 1)
end)

local stateByPuppet = setmetatable({}, { __mode = "k" })
local debugLegs = setmetatable({}, { __mode = "k" })

local function GetLegIndices(puppet, leg)
	local upper = RM2.Render.GetBoneIndex(puppet, leg.upper)
	local knee = RM2.Render.GetBoneIndex(puppet, leg.knee)
	local ankle = RM2.Render.GetBoneIndex(puppet, leg.ankle)
	if not upper or not knee or not ankle then return nil end

	return { upper = upper, knee = knee, ankle = ankle }
end

local function ResetLeg(puppet, indices)
	puppet:ManipulateBoneAngles(indices.upper, angle_zero)
	puppet:ManipulateBoneAngles(indices.knee, angle_zero)
	puppet:ManipulateBoneAngles(indices.ankle, angle_zero)
end

local function RebuildPuppetBones(puppet)
	puppet:InvalidateBoneCache()
	puppet:SetupBones()
end

local function HullBounds()
	local halfWidth = hullHalfWidthConVar:GetFloat()
	return Vector(-halfWidth, -halfWidth, 0), Vector(halfWidth, halfWidth, hullHeightConVar:GetFloat())
end

local function GroundTarget(ply, puppet, anklePosition, config)
	local mins, maxs = HullBounds()
	local trace = util.TraceHull({
		start = anklePosition + Vector(0, 0, traceUpConVar:GetFloat()),
		endpos = anklePosition - Vector(0, 0, traceDownConVar:GetFloat()),
		mins = mins,
		maxs = maxs,
		mask = MASK_SOLID,
		filter = { ply, puppet, ply.pk_pill_ent },
	})

	if not trace.Hit then return nil end
	return trace.HitPos + trace.HitNormal * (config.footHeight or footHeightConVar:GetFloat()), trace.HitNormal, trace
end

local function GetContactTarget(ankle, rawTarget, rawNormal, trace, config, legState)
	if not rawTarget then return nil end

	local contactDistance = contactDistanceConVar:GetFloat()
	local stepUpHeight = config.stepUpHeight or 0
	local stepDownHeight = stepDownHeightConVar:GetFloat()
	local targetIsAboveAnkle = rawTarget.z > ankle.z

	if targetIsAboveAnkle and rawTarget.z - ankle.z > stepUpHeight then
		return nil
	end

	if not targetIsAboveAnkle then
		if ankle.z - rawTarget.z > stepDownHeight then
			return nil
		end

		local previousAnkleZ = legState.previousAnkleZ
		local frameTime = math.max(FrameTime(), 0.001)
		local ankleIsRising = previousAnkleZ and (ankle.z - previousAnkleZ) / frameTime > 12
		if ankle.z - rawTarget.z > contactDistance and ankleIsRising then
			return nil
		end

		if ankle.z - rawTarget.z <= contactDistance
			and ankle:DistToSqr(rawTarget) > contactDistance * contactDistance then
			return nil
		end
	end

	return rawTarget, rawNormal, trace
end

local function SignedAngleAroundAxis(from, to, axis)
	from:Normalize()
	to:Normalize()
	return math.deg(math.atan2(axis:Dot(from:Cross(to)), math.Clamp(from:Dot(to), -1, 1)))
end

local function RotateVector(vector, axis, degrees)
	local radians = math.rad(degrees)
	local cosine = math.cos(radians)
	local sine = math.sin(radians)
	return vector * cosine + axis:Cross(vector) * sine + axis * (axis:Dot(vector) * (1 - cosine))
end

local function AddLocalAxisRotation(rotation, worldAxis, boneAngles, degrees)
	local localAxis = WorldToLocal(worldAxis, angle_zero, vector_origin, boneAngles)
	if localAxis:LengthSqr() < 0.001 then return end
	localAxis:Normalize()
	rotation:RotateAroundAxis(localAxis, degrees)
end

local function LocalAxisRotation(worldAxis, boneAngles, degrees)
	local rotation = Angle(0, 0, 0)
	AddLocalAxisRotation(rotation, worldAxis, boneAngles, degrees)
	return rotation
end

local function AddDebugLeg(puppet, data)
	if not debugEnabled:GetBool() then return end

	local legs = debugLegs[puppet] or {}
	debugLegs[puppet] = legs
	legs[#legs + 1] = data
end

local function SolveLeg(ply, puppet, indices, config, legState)
	local upperMatrix = puppet:GetBoneMatrix(indices.upper)
	local kneeMatrix = puppet:GetBoneMatrix(indices.knee)
	local ankleMatrix = puppet:GetBoneMatrix(indices.ankle)
	if not upperMatrix or not kneeMatrix or not ankleMatrix then return end

	local hip = upperMatrix:GetTranslation()
	local knee = kneeMatrix:GetTranslation()
	local ankle = ankleMatrix:GetTranslation()
	local rawTarget, rawNormal, rawTrace = GroundTarget(ply, puppet, ankle, config)
	local target, groundNormal, trace = GetContactTarget(ankle, rawTarget, rawNormal, rawTrace, config, legState)
	legState.previousAnkleZ = ankle.z

	local hullMins, hullMaxs = HullBounds()
	local debugData = {
		hip = hip,
		knee = knee,
		ankle = ankle,
		traceStart = ankle + Vector(0, 0, traceUpConVar:GetFloat()),
		traceEnd = ankle - Vector(0, 0, traceDownConVar:GetFloat()),
		hullMins = hullMins,
		hullMaxs = hullMaxs,
		hitPosition = rawTrace and rawTrace.HitPos,
		active = target ~= nil,
	}

	if not target then
		AddDebugLeg(puppet, debugData)
		legState.upper, legState.knee, legState.ankle = 0, 0, 0
		return
	end

	local upperVector = knee - hip
	local lowerVector = ankle - knee
	local upperLength = upperVector:Length()
	local lowerLength = lowerVector:Length()
	local hipToTarget = target - hip
	local distance = hipToTarget:Length()
	if upperLength < 0.1 or lowerLength < 0.1 or distance < 0.1 then return end

	local bendAxis = upperVector:Cross(lowerVector)
	if bendAxis:LengthSqr() < 0.001 then
		bendAxis = puppet:GetRight()
	else
		bendAxis:Normalize()
	end

	local direction = hipToTarget / distance
	distance = math.Clamp(distance, math.abs(upperLength - lowerLength) + 0.001, upperLength + lowerLength)

	local along = (upperLength * upperLength - lowerLength * lowerLength + distance * distance) / (2 * distance)
	local height = math.sqrt(math.max(0, upperLength * upperLength - along * along))
	local kneeDirection = bendAxis:Cross(direction)
	if kneeDirection:Dot(upperVector) < 0 then kneeDirection = -kneeDirection end
	kneeDirection:Normalize()

	local desiredKnee = hip + direction * along + kneeDirection * height
	local desiredUpperVector = desiredKnee - hip
	local desiredLowerVector = target - desiredKnee

	local wantedUpper = SignedAngleAroundAxis(upperVector, desiredUpperVector, bendAxis)
	local lowerAfterUpper = RotateVector(lowerVector, bendAxis, wantedUpper)
	local wantedKnee = SignedAngleAroundAxis(lowerAfterUpper, desiredLowerVector, bendAxis)
	local wantedAnkle = -(wantedUpper + wantedKnee)

	local alpha = math.Clamp(FrameTime() * blendSpeedConVar:GetFloat(), 0, 1)
	legState.upper = Lerp(alpha, legState.upper or 0, wantedUpper)
	legState.knee = Lerp(alpha, legState.knee or 0, wantedKnee)
	legState.ankle = Lerp(alpha, legState.ankle or 0, wantedAnkle)

	puppet:ManipulateBoneAngles(indices.upper, LocalAxisRotation(bendAxis, upperMatrix:GetAngles(), legState.upper))
	puppet:ManipulateBoneAngles(indices.knee, LocalAxisRotation(bendAxis, kneeMatrix:GetAngles(), legState.knee))

	local ankleRotation = LocalAxisRotation(bendAxis, ankleMatrix:GetAngles(), legState.ankle)
	local worldUp = Vector(0, 0, 1)
	local slopeAxis = worldUp:Cross(groundNormal)
	if slopeAxis:LengthSqr() > 0.0001 then
		local slopeDegrees = math.deg(math.acos(math.Clamp(worldUp:Dot(groundNormal), -1, 1)))
		AddLocalAxisRotation(ankleRotation, slopeAxis, ankleMatrix:GetAngles(), slopeDegrees)
	end
	puppet:ManipulateBoneAngles(indices.ankle, ankleRotation)

	debugData.target = target
	debugData.normal = groundNormal
	debugData.hitPosition = trace.HitPos
	AddDebugLeg(puppet, debugData)
end

local function GetLimbs(config)
	return config.limbs or { left = config.left, right = config.right }
end

-- The values SolveLeg reads, with this limb's overrides applied. Cached on
-- the limb so it is not rebuilt every frame.
local function LimbSettings(config, limb)
	if not limb.rm2Settings then
		limb.rm2Settings = {
			footHeight = limb.footHeight,
			stepUpHeight = limb.stepUpHeight or config.stepUpHeight,
		}
	end
	return limb.rm2Settings
end

RM2.Render.AddStage("footik", 30, function(entries)
	for _, entry in ipairs(entries) do
		local config = entry.config.footIK
		if not config then continue end

		local ply, puppet = entry.ply, entry.puppet
		local ikState = stateByPuppet[puppet]
		if not ikState then
			ikState = { limbs = {} }
			stateByPuppet[puppet] = ikState
		end

		-- Resolve every limb first; skip the puppet entirely if any is missing
		-- rather than solving a lopsided subset.
		local resolved = {}
		local missing
		for name, limb in pairs(GetLimbs(config)) do
			local indices = GetLegIndices(puppet, limb)
			if not indices then
				missing = name
				break
			end
			resolved[name] = indices
		end

		if missing then
			if not ikState.warned then
				print("[RM2 foot IK] Bones for limb '" .. tostring(missing) .. "' were not found on " .. tostring(puppet:GetModel()))
				ikState.warned = true
			end
			continue
		end

		for _, indices in pairs(resolved) do
			ResetLeg(puppet, indices)
		end
		RebuildPuppetBones(puppet)
		debugLegs[puppet] = nil

		if not enabled:GetBool() or ply:GetMoveType() == MOVETYPE_NOCLIP then
			ikState.limbs = {}
			continue
		end

		local crouching = ply:Crouching()
		for name, limb in pairs(GetLimbs(config)) do
			-- Already reset above; leave it to the animation this frame.
			if limb.crouchOnly and not crouching then
				ikState.limbs[name] = nil
				continue
			end

			local limbState = ikState.limbs[name] or {}
			ikState.limbs[name] = limbState
			SolveLeg(ply, puppet, resolved[name], LimbSettings(config, limb), limbState)
		end
		RebuildPuppetBones(puppet)
	end
end)

hook.Add("PostDrawTranslucentRenderables", "RM2.FootIK.Debug", function()
	if not debugEnabled:GetBool() then return end

	for puppet, legs in pairs(debugLegs) do
		if not IsValid(puppet) then continue end

		for _, leg in ipairs(legs) do
			local legColour = leg.active and Color(70, 180, 255) or Color(255, 90, 90)
			render.DrawLine(leg.hip, leg.knee, legColour, true)
			render.DrawLine(leg.knee, leg.ankle, legColour, true)

			render.DrawWireframeBox(leg.traceStart, angle_zero, leg.hullMins, leg.hullMaxs, Color(255, 160, 30), true)
			render.DrawLine(leg.traceStart, leg.traceEnd, Color(255, 160, 30), true)
			if leg.hitPosition then
				render.DrawWireframeBox(leg.hitPosition, angle_zero, leg.hullMins, leg.hullMaxs, Color(80, 255, 100), true)
			end

			if leg.target then
				render.DrawLine(leg.ankle, leg.target, Color(255, 210, 50), true)
				render.DrawLine(leg.target, leg.target + leg.normal * 20, Color(80, 255, 100), true)
				render.DrawWireframeBox(leg.target, angle_zero, Vector(-2, -2, -2), Vector(2, 2, 2), Color(255, 210, 50), true)
			end
		end
	end
end)

concommand.Add("rm2_footik_bones", function()
	local form, costume = RM2.Pill.GetForm(LocalPlayer())
	local puppet = form and costume:GetPuppet()
	local config = form and form.rm2.footIK
	if not IsValid(puppet) or not config then
		print("[RM2 foot IK] Enter an RM2 pill with foot IK before running this command.")
		return
	end

	print("[RM2 foot IK] Bone diagnostics for " .. tostring(puppet:GetModel()))
	for side, leg in pairs(GetLimbs(config)) do
		print(string.format("  %s: upper=%s (%s), knee=%s (%s), ankle=%s (%s)", side,
			leg.upper, tostring(RM2.Render.GetBoneIndex(puppet, leg.upper)),
			leg.knee, tostring(RM2.Render.GetBoneIndex(puppet, leg.knee)),
			leg.ankle, tostring(RM2.Render.GetBoneIndex(puppet, leg.ankle))))
	end
end)
