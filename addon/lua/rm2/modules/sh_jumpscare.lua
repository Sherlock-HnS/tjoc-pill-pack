-- Jumpscare: left-click grabs the nearest visible victim in range, locks both
-- in place for the scare animation, then kills the victim.
--
--     attack = RM2.Jumpscare.Attack({
--         scares = { { anim = "scare", sound = "melee" }, { anim = "scare_alt", sound = "melee_alt" } },
--         deathLines = { "%s was punched by Bonnie." },
--         launch = { forward = 25000, up = 10000 },
--     }),
--
-- Timing, in seconds from the start of the scare:
--     duration  how long the attacker is locked in place
--     killTime  when the victim dies (defaults to duration)
-- Both can be set for the whole attack or per scare, e.g.
--     { anim = "scare", sound = "melee", killTime = 0.9, duration = 1.6 }
--
-- The victim's camera is pulled to the puppet's Jumpscare_jnt bone.
--
-- Hooks:
--     RM2_JumpscareShouldTarget(ply, ent, target)  return false to skip a target
--     RM2_JumpscareKilled(ply, ent, victim)        the moment the victim is killed
--     RM2_JumpscareFinished(ply, ent, victim, killed)  once the kill and lock are both over

RM2.Jumpscare = RM2.Jumpscare or {}
local Jumpscare = RM2.Jumpscare

Jumpscare.Defaults = {
	range = 150,
	duration = 1.2,
	killTime = nil, -- nil kills at the end of duration
	missAnim = "scaremiss",
	scares = { { anim = "scare", sound = "melee" } },
	ignorePillUsers = true,

	deathLines = nil, -- "%s" is replaced by the victim's name
	deathColor = Color(150, 0, 0),

	launch = nil, -- { forward = n, up = n } damage force applied to the ragdoll
	ragdollFallback = false, -- spawn a ragdoll if the death produced none
}

local NET_CAMERA = "RM2.Jumpscare.Camera"
local NET_DEATH_MESSAGE = "RM2.Jumpscare.DeathMessage"
local CAMERA_BONE = "Jumpscare_jnt"

RM2.Config.AddClientOption("rm2_customdeathmessages", 1, "Toggle custom jumpscare death messages (0 or 1)")
if CLIENT then
	CreateClientConVar("rm2_jumpscarecamera", "1", true, false, "Toggle custom jumpscare camera (0 or 1)")
end

RM2.Config.AddMenu("Settings", function(panel)
	panel:Help("Jumpscares")
	panel:CheckBox("Enable Custom Death Messages", "rm2_customdeathmessages")
	panel:CheckBox("Enable Custom Jumpscare Camera", "rm2_jumpscarecamera")
end)

function Jumpscare.Attack(overrides)
	local options = table.Copy(Jumpscare.Defaults)
	if overrides then table.Merge(options, overrides) end

	-- Merge would blend the default scare list into the override; replace it.
	if overrides and overrides.scares then
		options.scares = overrides.scares
	end

	return {
		mode = "trigger",
		func = function(ply, ent)
			return Jumpscare.Perform(ply, ent, options)
		end,
	}
end

if SERVER then
	util.AddNetworkString(NET_CAMERA)
	util.AddNetworkString(NET_DEATH_MESSAGE)

	local function IsTargetable(ply, ent, target, options)
		if target == ply or not IsValid(target) or target.RM2JumpscaredBy then return false end

		if target:IsPlayer() then
			if not target:Alive() then return false end
			if options.ignorePillUsers and IsValid(target.pk_pill_ent) then return false end
		elseif not (target:IsNPC() and target:Health() > 0) then
			return false
		end

		return hook.Run("RM2_JumpscareShouldTarget", ply, ent, target) ~= false
	end

	function Jumpscare.FindTarget(ply, ent, options)
		local origin = ent:WorldSpaceCenter()

		-- Sherlock HnS: o alvo precisa passar por CanTarget (rodada live, times, bystander, force field,
		-- kill pendente). Sem o gamemode (Sandbox) vale a busca original, inclusive NPCs.
		if SherlockHNS and SherlockHNS.FindVictim then
			return SherlockHNS.FindVictim(ply, ply:GetPos(), options.range, {
				filter = function(target)
					if target.RM2JumpscaredBy then return false end
					if hook.Run("RM2_JumpscareShouldTarget", ply, ent, target) == false then return false end
					local trace = util.TraceLine({
						start = origin,
						endpos = target:WorldSpaceCenter(),
						mask = MASK_SOLID_BRUSHONLY,
					})
					return not trace.Hit
				end,
			})
		end

		local closest, closestDistSqr

		for _, target in ipairs(ents.FindInSphere(ply:GetPos(), options.range)) do
			if not IsTargetable(ply, ent, target, options) then continue end

			local targetCenter = target:WorldSpaceCenter()
			local distSqr = origin:DistToSqr(targetCenter)
			if closestDistSqr and distSqr >= closestDistSqr then continue end

			local trace = util.TraceLine({
				start = origin,
				endpos = targetCenter,
				mask = MASK_SOLID_BRUSHONLY,
			})

			if not trace.Hit then
				closest, closestDistSqr = target, distSqr
			end
		end

		return closest
	end

	local function SendCamera(victim, puppet)
		net.Start(NET_CAMERA)
			net.WriteEntity(puppet or NULL)
		net.Send(victim)
	end

	local function LockVictim(victim, duration)
		victim.RM2JumpscaredBy = true
		victim:AddFlags(FL_NOTARGET)

		if victim:IsPlayer() then
			victim:Freeze(true)
		else
			victim:NextThink(CurTime() + duration + 0.1)
		end
	end

	-- Always runs, even if the attacker died or left mid-scare, so the victim
	-- is never left frozen with the camera stuck.
	local function ReleaseVictim(victim)
		if not IsValid(victim) then return end

		victim.RM2JumpscaredBy = nil
		victim:RemoveFlags(FL_NOTARGET)

		if victim:IsPlayer() then
			victim:Freeze(false)
			SendCamera(victim, nil)
		else
			victim:NextThink(CurTime())
		end
	end

	local function BroadcastDeathMessage(victim, options)
		local lines = options.deathLines
		if not lines or #lines == 0 then return end

		local line = lines[math.random(#lines)]
		local startIdx, endIdx = string.find(line, "%s", 1, true)

		net.Start(NET_DEATH_MESSAGE)
			net.WriteString(startIdx and string.sub(line, 1, startIdx - 1) or line)
			net.WriteString(startIdx and victim:Nick() or "")
			net.WriteString(startIdx and string.sub(line, endIdx + 1) or "")
			net.WriteColor(options.deathColor, false)
		net.Broadcast()
	end

	local RAGDOLL_FALLBACK_DELAY = 0.5

	-- Some player models or gamemodes produce no death ragdoll; leave one behind.
	-- Ragdoll mods spawn their own entity instead of the player's built-in
	-- ragdoll, so any ragdoll of the victim's model created after the kill
	-- counts. Matched by model, not distance: Bonnie's punch launches the body.
	local function EnsureRagdoll(victim, attacker)
		local createdSince = {}
		local watchID = "RM2.Jumpscare.RagdollWatch." .. victim:EntIndex()
		hook.Add("OnEntityCreated", watchID, function(ent)
			createdSince[#createdSince + 1] = ent
		end)

		local info = {
			model = victim:GetModel(),
			pos = victim:GetPos(),
			ang = victim:GetAngles(),
			skin = victim:GetSkin(),
			bodygroups = {},
		}
		for i = 0, victim:GetNumBodyGroups() - 1 do
			info.bodygroups[i] = victim:GetBodygroup(i)
		end

		timer.Simple(RAGDOLL_FALLBACK_DELAY, function()
			hook.Remove("OnEntityCreated", watchID)
			if not IsValid(victim) or victim:Alive() or IsValid(victim:GetRagdollEntity()) then return end

			for _, ent in ipairs(createdSince) do
				if IsValid(ent) and ent:IsRagdoll() and string.lower(ent:GetModel() or "") == string.lower(info.model or "") then
					return
				end
			end

			local ragdoll = ents.Create("prop_ragdoll")
			if not IsValid(ragdoll) then return end

			ragdoll:SetModel(info.model)
			ragdoll:SetPos(info.pos)
			ragdoll:SetAngles(info.ang)
			ragdoll:SetSkin(info.skin)
			if IsValid(attacker) then ragdoll:SetCreator(attacker) end
			ragdoll:Spawn()

			for index, value in pairs(info.bodygroups) do
				ragdoll:SetBodygroup(index, value)
			end
		end)
	end

	local DEFAULT_FORCE = 1000

	local function IsAlive(victim)
		if victim:IsPlayer() then return victim:Alive() end
		return victim:Health() > 0
	end

	local function BuildDamage(ply, ent, victim, force)
		local damage = DamageInfo()
		damage:SetDamage(victim:Health() + 1e9)
		damage:SetDamageType(DMG_GENERIC)
		damage:SetAttacker(ply)
		damage:SetInflictor(ent)
		damage:SetDamagePosition(victim:WorldSpaceCenter())
		damage:SetDamageForce(force)
		return damage
	end

	local function KillVictim(ply, ent, victim, options, launchDir)
		-- Sherlock HnS: a morte passa pela Kill API (revalida rodada/times/force field e avisa
		-- cooldown, kill feed e estatisticas). O ramo abaixo vale so para Sandbox e NPCs.
		if SherlockHNS and victim:IsPlayer() then
			if options.ragdollFallback then
				EnsureRagdoll(victim, ply)
			end

			local killed = SherlockHNS.Kill(victim, ply, { reason = "jumpscare", inflictor = ent })
			if killed then
				if Jumpscare.WantsDeathMessage(ply) then
					BroadcastDeathMessage(victim, options)
				end
				hook.Run("RM2_JumpscareKilled", ply, ent, victim)
			end
			return killed
		end

		-- Damage must carry a force: some NPCs (Father Grigori) survive
		-- zero-force damage. Death ragdolls also inherit this force.
		local force = launchDir * DEFAULT_FORCE
		if options.launch then
			force = launchDir * (options.launch.forward or 0) + Vector(0, 0, options.launch.up or 0)
		end
		local damage = BuildDamage(ply, ent, victim, force)

		if victim:IsPlayer() then
			if Jumpscare.WantsDeathMessage(ply) then
				BroadcastDeathMessage(victim, options)
			end
			if options.ragdollFallback then
				EnsureRagdoll(victim, ply)
			end
		end

		victim:TakeDamageInfo(damage)

		-- Safety net for anything that still shrugged it off (damage-scaling
		-- addons, NPC quirks). God mode is respected.
		if IsValid(victim) and IsAlive(victim) and not (victim:IsPlayer() and victim:HasGodMode()) then
			if victim:IsPlayer() then
				victim:Kill()
			else
				victim:SetHealth(1)
				victim:TakeDamageInfo(BuildDamage(ply, ent, victim, force))
			end
		end

		hook.Run("RM2_JumpscareKilled", ply, ent, victim)
		return true
	end

	function Jumpscare.WantsDeathMessage(ply)
		return RM2.Config.GetBool(ply, "rm2_customdeathmessages")
	end

	local freezeSerial = 0

	function Jumpscare.Perform(ply, ent, options)
		local victim = Jumpscare.FindTarget(ply, ent, options)
		if not victim then
			if RM2.Pill.HasAnim(ent, options.missAnim) then ent:PillAnim(options.missAnim, true) end
			return false
		end

		local scare = options.scares[math.random(#options.scares)]
		if RM2.Pill.HasAnim(ent, scare.anim) then ent:PillAnim(scare.anim, true) end
		if scare.sound then ent:PillSound(scare.sound, true) end

		-- Per-scare timing falls back to the attack's, then to each other.
		local duration = scare.duration or options.duration
		local killTime = scare.killTime or options.killTime or duration

		freezeSerial = freezeSerial + 1
		local token = freezeSerial
		ply.RM2JumpscareToken = token
		ply:Freeze(true)
		-- Lets client effects (look-aiming) stand down for the scare animation.
		ply:SetNW2Bool("RM2.Jumpscaring", true)

		LockVictim(victim, killTime)
		if victim:IsPlayer() then
			SendCamera(victim, ent:GetPuppet())
		end

		-- Away from the attacker, so a launched body flies off them, never
		-- back into them.
		local launchDir = victim:GetPos() - ply:GetPos()
		launchDir.z = 0
		if launchDir:LengthSqr() < 1 then
			launchDir = ply:GetForward()
			launchDir.z = 0
		end
		launchDir:Normalize()

		-- RM2_JumpscareFinished fires once both the kill and the lock are over,
		-- so follow-ups (Foxy's return to stalking) never cut the scare short.
		local killed = false
		local stepsLeft = 2
		local function Step()
			stepsLeft = stepsLeft - 1
			if stepsLeft == 0 and IsValid(ply) then
				hook.Run("RM2_JumpscareFinished", ply, ent, victim, killed)
			end
		end

		timer.Simple(killTime, function()
			ReleaseVictim(victim)

			-- Only finish the kill if the attacker is still in the same pill.
			if IsValid(ent) and IsValid(ply) and ply.pk_pill_ent == ent and IsValid(victim) then
				killed = KillVictim(ply, ent, victim, options, launchDir) ~= false
			end
			Step()
		end)

		timer.Simple(duration, function()
			if IsValid(ply) and ply.RM2JumpscareToken == token then
				ply.RM2JumpscareToken = nil
				ply:Freeze(false)
				ply:SetNW2Bool("RM2.Jumpscaring", false)
			end
			Step()
		end)

		return true
	end
end

if CLIENT then
	net.Receive(NET_DEATH_MESSAGE, function()
		local prefix = net.ReadString()
		local victimName = net.ReadString()
		local suffix = net.ReadString()
		local color = net.ReadColor(false)

		chat.AddText(color, prefix, Color(50, 205, 50), victimName, color, suffix)
	end)

	local cameraEntity
	local cameraStart = 0
	local cameraConVar = GetConVar("rm2_jumpscarecamera")

	net.Receive(NET_CAMERA, function()
		local ent = net.ReadEntity()

		if IsValid(ent) and cameraConVar:GetBool() then
			cameraEntity = ent
			cameraStart = CurTime()
		else
			cameraEntity = nil
		end
	end)

	hook.Add("CalcView", "zzzz_RM2.Jumpscare.Camera", function(ply, pos, angles, fov)
		if not IsValid(cameraEntity) then return end

		local boneIndex = cameraEntity:LookupBone(CAMERA_BONE)
		if not boneIndex then return end

		cameraEntity:SetupBones()
		local matrix = cameraEntity:GetBoneMatrix(boneIndex)
		if not matrix then return end

		local bonePos = matrix:GetTranslation()
		local boneAng = matrix:GetAngles()
		boneAng.y = boneAng.y + 90

		local cameraPos = bonePos + boneAng:Forward() * 10
		local blend = math.Clamp((CurTime() - cameraStart) / 0.2, 0, 1)

		return {
			origin = LerpVector(blend, pos, cameraPos),
			angles = LerpAngle(blend, angles, boneAng),
			fov = Lerp(blend, fov, 60),
			drawviewer = false,
		}
	end)
end
