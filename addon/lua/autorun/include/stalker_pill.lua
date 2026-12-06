AddCSLuaFile()

local FORM = "pill_blast_stalker"
local MODEL = "models/blast/Stalker.mdl"
local WOS_MODEL = "models/player/wiltos/anim_extension_stalker.mdl"
local WOS_SEQUENCE = "wos_stalker_playerkill"
local EXECUTION_SOUND = "blast/stalker/tormentor_kill_2.wav"
local CONFIG_FILE = "blastnit/stalker_config.json"
local CONFIG_VERSION = 5
-- Internal developer tool. This is intentionally code-only: never expose it as
-- a convar, net toggle or Q-menu option. Change to true locally when needed.
local CAMERA_DEBUG_ENABLED = false
local LEGACY_RUN_SPEED = 285
local PREVIOUS_RUN_SPEED = 1000
local NET_SYNC = "blast_stalker_config_sync"
local NET_SAVE = "blast_stalker_config_save"
local NET_EXEC = "blast_stalker_execution_sync"
local NET_EXEC_RAGDOLL_POSE = "blast_stalker_execution_ragdoll_pose"
local NET_EXEC_RAGDOLL_APPLY = "blast_stalker_execution_ragdoll_apply"
local NET_DEBUG_CAMERA = "blast_stalker_debug_kill_camera"
local NET_DEBUG_CAMERA_CONTROL = "blast_stalker_debug_kill_camera_control"
local CD_EXEC = "blast_stalker_exec_cooldown"
local CD_PULSE = "blast_stalker_pulse_cooldown"
local PULSE_UNTIL_NW = "blast_stalker_pulse_until"
local PULSE_TARGET_NW = "blast_stalker_pulse_target"
local BUSY_NW = "blast_stalker_busy_until"
local EXEC_ANIM_NW = "blast_stalker_victim_anim"
local EXEC_START_NW = "blast_stalker_victim_anim_start"
local EXEC_DURATION_NW = "blast_stalker_victim_anim_duration"
local EXEC_VIEWER_NW = "blast_stalker_exec_viewer"
local EXEC_UNTIL_NW = "blast_stalker_exec_until"
local EXEC_LOCK_POS_NW = "blast_stalker_exec_lock_pos"
local EXEC_LOCK_ANG_NW = "blast_stalker_exec_lock_ang"
local EXEC_ATTACKER_POS_NW = "blast_stalker_attacker_pos"
local EXEC_ATTACKER_ANG_NW = "blast_stalker_attacker_ang"
local EXEC_ATTACKER_UNTIL_NW = "blast_stalker_attacker_until"
local DEBUG_CAMERA_FRAME_NW = "blast_stalker_debug_camera_frame"
local DEBUG_CAMERA_ACTIVE_NW = "blast_stalker_debug_camera_active"
local DEBUG_CAMERA_POS_NW = "blast_stalker_debug_camera_pos"
local DEBUG_CAMERA_ANG_NW = "blast_stalker_debug_camera_ang"
local KILL_LAST_FRAME = 497
local VICTIM_LAST_FRAME = 340
local ANIM_FPS = 60
local KILL_DURATION = KILL_LAST_FRAME / ANIM_FPS
local VICTIM_DURATION = VICTIM_LAST_FRAME / ANIM_FPS
local UI_COLOR = Color(150, 150, 158)
local UI_DARK = Color(22, 22, 25, 242)

local EXEC_RAGDOLL_BONES = {
    "ValveBiped.Bip01_Pelvis", "ValveBiped.Bip01_Spine2", "ValveBiped.Bip01_Spine4",
    "ValveBiped.Bip01_Head1", "ValveBiped.Bip01_R_UpperArm", "ValveBiped.Bip01_R_Forearm",
    "ValveBiped.Bip01_R_Hand", "ValveBiped.Bip01_L_UpperArm", "ValveBiped.Bip01_L_Forearm",
    "ValveBiped.Bip01_L_Hand", "ValveBiped.Bip01_R_Thigh", "ValveBiped.Bip01_R_Calf",
    "ValveBiped.Bip01_R_Foot", "ValveBiped.Bip01_L_Thigh", "ValveBiped.Bip01_L_Calf",
    "ValveBiped.Bip01_L_Foot",
}

local DEFAULTS = {
    config_version = CONFIG_VERSION,
    health = 2500,
    model_scale = 1,
    walk_speed = 95,
    run_speed = 1250,
    run_anim_rate = 1,
    crouched_speed = 55,
    camera_distance = 220,
    camera_height = 58,
    rotate_to_aim = true,
    execution_range = 155,
    execution_damage = 100000,
    execution_cooldown = 12,
    execution_impact_frame = 340,
    victim_forward_offset = 0,
    victim_yaw_offset = 0,
    execution_ragdoll_z_offset = 4,
    use_camera_bone = true,
    execution_camera_ground_clearance = 24,
    execution_sound = true,
    pulse_duration = 5,
    pulse_cooldown = 18,
    pulse_opacity = 0.62,
    pulse_speed_bonus = 100,
    debug_execution = false,
}

local CFG = table.Copy(DEFAULTS)
local ACTIVE = setmetatable({}, {__mode = "k"})
local stopExecution
local startExecution

local function boolValue(value, fallback)
    if value == nil then return fallback == true end
    return value == true or value == 1 or value == "1"
end

local function clampConfig(input)
    local out = istable(input) and table.Copy(input) or {}
    out.config_version = CONFIG_VERSION
    out.health = math.Clamp(math.Round(tonumber(out.health) or DEFAULTS.health), 1, 100000)
    out.model_scale = math.Clamp(tonumber(out.model_scale) or DEFAULTS.model_scale, 0.1, 5)
    out.walk_speed = math.Clamp(tonumber(out.walk_speed) or DEFAULTS.walk_speed, 1, 1500)
    out.run_speed = math.Clamp(tonumber(out.run_speed) or DEFAULTS.run_speed, 1, 1800)
    -- The authored Run sequence does not reproduce reliably above its native rate.
    out.run_anim_rate = 1
    out.crouched_speed = math.Clamp(tonumber(out.crouched_speed) or DEFAULTS.crouched_speed, 1, 1500)
    out.camera_distance = math.Clamp(tonumber(out.camera_distance) or DEFAULTS.camera_distance, 40, 800)
    out.camera_height = math.Clamp(tonumber(out.camera_height) or DEFAULTS.camera_height, -100, 300)
    out.rotate_to_aim = boolValue(out.rotate_to_aim, DEFAULTS.rotate_to_aim)
    out.execution_range = math.Clamp(tonumber(out.execution_range) or DEFAULTS.execution_range, 32, 600)
    out.execution_damage = math.Clamp(tonumber(out.execution_damage) or DEFAULTS.execution_damage, 1, 1000000)
    out.execution_cooldown = math.Clamp(tonumber(out.execution_cooldown) or DEFAULTS.execution_cooldown, 0, 120)
    out.execution_impact_frame = math.Clamp(math.Round(tonumber(out.execution_impact_frame) or DEFAULTS.execution_impact_frame), 1, KILL_LAST_FRAME - 1)
    out.victim_forward_offset = math.Clamp(tonumber(out.victim_forward_offset) or DEFAULTS.victim_forward_offset, -256, 256)
    out.victim_yaw_offset = math.Clamp(tonumber(out.victim_yaw_offset) or DEFAULTS.victim_yaw_offset, -180, 180)
    out.execution_ragdoll_z_offset = math.Clamp(tonumber(out.execution_ragdoll_z_offset) or DEFAULTS.execution_ragdoll_z_offset, -24, 48)
    out.use_camera_bone = boolValue(out.use_camera_bone, DEFAULTS.use_camera_bone)
    out.execution_camera_ground_clearance = math.Clamp(tonumber(out.execution_camera_ground_clearance) or DEFAULTS.execution_camera_ground_clearance, 8, 96)
    out.execution_sound = boolValue(out.execution_sound, DEFAULTS.execution_sound)
    out.pulse_duration = math.Clamp(tonumber(out.pulse_duration) or DEFAULTS.pulse_duration, 0.5, 30)
    out.pulse_cooldown = math.Clamp(tonumber(out.pulse_cooldown) or DEFAULTS.pulse_cooldown, 0, 120)
    out.pulse_opacity = math.Clamp(tonumber(out.pulse_opacity) or DEFAULTS.pulse_opacity, 0.1, 1)
    out.pulse_speed_bonus = math.Clamp(tonumber(out.pulse_speed_bonus) or DEFAULTS.pulse_speed_bonus, 0, 300)
    out.debug_execution = boolValue(out.debug_execution, DEFAULTS.debug_execution)
    -- These were briefly server settings; first-person presentation is now a
    -- per-client preference stored by archived client convars instead.
    out.first_person_forward = nil
    out.first_person_show_model = nil
    out.first_person_hide_head_neck = nil
    return out
end

local function mapped(ply)
    if not IsValid(ply) then return nil end
    if IsValid(ply.pk_pill_ent) then return ply.pk_pill_ent end
    if pk_pills and pk_pills.getMappedEnt then
        local ent = pk_pills.getMappedEnt(ply)
        if IsValid(ent) then return ent end
    end
end

local function isStalker(ent)
    return IsValid(ent) and ent.GetPillForm and ent:GetPillForm() == FORM
end

local function puppet(ent)
    if not IsValid(ent) or not ent.GetPuppet then return nil end
    local model = ent:GetPuppet()
    return IsValid(model) and model or nil
end

local function targetAlive(target)
    if not IsValid(target) then return false end
    if target:IsPlayer() then return target:Alive() and target:GetObserverMode() == OBS_MODE_NONE end
    if target:IsNPC() or target:IsNextBot() then return target:Health() > 0 end
    return false
end

-- Sherlock HnS: no servidor o alvo precisa passar pela Kill API (rodada live, times, bystander,
-- force field). Fora do gamemode (Sandbox) o comportamento original, inclusive NPCs, continua.
local function hnsCanHit(victim, attacker)
    if not SherlockHNS or not SherlockHNS.CanTarget then return true end
    return IsValid(victim) and victim:IsPlayer() and SherlockHNS.CanTarget(victim, attacker)
end

-- Sherlock HnS: teto de velocidade do servidor (sprint base x "Pills: teto %"), o mesmo que a
-- compatibilizacao de velocidade usa. nil fora do gamemode.
local function hnsSpeedCeiling()
    local SN = SherlockHNS and SherlockHNS.SpeedNorm
    if not (SN and SN.Num) then return nil end
    return math.max(SN.Num("SnBaseRun") * SN.Num("SnRef") / 100, 1)
end

local function crouching(ply)
    return IsValid(ply) and (ply:Crouching() or ply:KeyDown(IN_DUCK))
end

local function impactTime()
    return CFG.execution_impact_frame / ANIM_FPS
end

local function victimCameraAngle(authoredAngles)
    if not isangle(authoredAngles) then return nil end
    return (-authoredAngles:Up()):Angle()
end

local function executionBlocked(ply, ent)
    return not IsValid(ply) or not ply:Alive() or not isStalker(ent) or crouching(ply)
        or ent.stalkerExecution ~= nil or ent:GetNWBool(DEBUG_CAMERA_ACTIVE_NW, false)
        or ent:GetNWFloat(CD_EXEC, 0) > CurTime()
end

local function pulseBlocked(ply, ent)
    return not IsValid(ply) or not ply:Alive() or not isStalker(ent) or crouching(ply)
        or ent.stalkerExecution ~= nil or ent:GetNWBool(DEBUG_CAMERA_ACTIVE_NW, false)
        or ent:GetNWFloat(EXEC_ATTACKER_UNTIL_NW, 0) > CurTime()
        or ent:GetNWFloat(CD_PULSE, 0) > CurTime()
end

local function startTormentPulse(ply, ent)
    if not SERVER or pulseBlocked(ply, ent) then return end
    local now = CurTime()
    ent:SetNWFloat(PULSE_UNTIL_NW, now + CFG.pulse_duration)
    ent:SetNWFloat(CD_PULSE, now + math.max(CFG.pulse_cooldown, CFG.pulse_duration))
    if SERVER and pk_pills.setHNSCooldown then pk_pills.setHNSCooldown(ent, "pulse", math.max(CFG.pulse_cooldown, CFG.pulse_duration)) end
    ent:SetNWEntity(PULSE_TARGET_NW, NULL)
    ent.stalkerPulseAimGrace = nil
    ent.stalkerPulseNextScan = 0
end

local function applyConfig()
    if pk_pills and pk_pills.getPillTable then
        local form = pk_pills.getPillTable(FORM)
        if istable(form) then
            form.health = CFG.health
            form.modelScale = CFG.model_scale
            local ceiling = hnsSpeedCeiling()
            form.moveSpeed.walk = ceiling and math.min(CFG.walk_speed, ceiling) or CFG.walk_speed
            form.moveSpeed.run = ceiling and math.min(CFG.run_speed, ceiling) or CFG.run_speed
            form.moveSpeed.ducked = CFG.crouched_speed
            form.camera.dist = CFG.camera_distance
            form.camera.offset = Vector(0, 0, CFG.camera_height)
        end
    end
    if not SERVER then return end
    for _, ent in ipairs(ents.FindByClass("pill_ent_costume")) do
        if not isStalker(ent) then continue end
        local model = puppet(ent)
        if IsValid(model) then model:SetModelScale(CFG.model_scale, 0) end
        local ply = ent.GetPillUser and ent:GetPillUser() or nil
        if IsValid(ply) then
            if ent.ApplyMoveSpeed and pk_pills and pk_pills.speedNormSupport then
                -- Sherlock HnS: overrides de velocidade e compatibilizacao do servidor
                ent:ApplyMoveSpeed()
            else
                ply:SetWalkSpeed(CFG.walk_speed)
                ply:SetRunSpeed(CFG.run_speed)
                ply:SetCrouchedWalkSpeed(math.Clamp(CFG.crouched_speed / math.max(CFG.walk_speed, 1), 0.05, 1))
            end
            ply:SetViewOffset(Vector(0, 0, CFG.camera_height))
            ply:SetViewOffsetDucked(Vector(0, 0, CFG.camera_height - 28))
            ply:SetMaxHealth(CFG.health)
            if ply:Health() > CFG.health then ply:SetHealth(CFG.health) end
        end
    end
end

sound.Add({
    name = "DS.STALKER.Execution",
    channel = CHAN_BODY,
    volume = 1,
    level = 95,
    pitch = 100,
    sound = EXECUTION_SOUND,
})
util.PrecacheSound(EXECUTION_SOUND)

local function hasLineOfSight(ply, ent, target)
    local tr = util.TraceLine({
        start = ent:WorldSpaceCenter(),
        endpos = target:WorldSpaceCenter(),
        filter = {ply, ent, puppet(ent)},
        mask = MASK_SHOT,
    })
    return not tr.Hit or tr.Entity == target
end

local function findExecutionTarget(ply, ent)
    local range = CFG.execution_range * CFG.model_scale
    local start = ply:GetShootPos()
    local direction = ply:GetAimVector()
    local filter = {ply, ent, puppet(ent)}
    local tr = util.TraceHull({
        start = start,
        endpos = start + direction * range,
        mins = Vector(-20, -20, -20),
        maxs = Vector(20, 20, 20),
        filter = filter,
        mask = MASK_SHOT,
    })
    if targetAlive(tr.Entity) and tr.Entity ~= ply and tr.Entity:GetNWFloat(BUSY_NW, 0) <= CurTime()
        and hnsCanHit(tr.Entity, ply) then return tr.Entity end

    local best, bestScore
    for _, candidate in ipairs(ents.FindInSphere(ent:WorldSpaceCenter(), range)) do
        if candidate == ply or candidate == ent or candidate == puppet(ent) or not targetAlive(candidate)
            or not hnsCanHit(candidate, ply) then continue end
        if candidate:GetNWFloat(BUSY_NW, 0) > CurTime() or not hasLineOfSight(ply, ent, candidate) then continue end
        local delta = candidate:WorldSpaceCenter() - start
        local distance = delta:Length()
        if distance <= 0 then continue end
        local dot = direction:Dot(delta / distance)
        if dot < 0.55 then continue end
        local score = distance - dot * 80
        if not bestScore or score < bestScore then best, bestScore = candidate, score end
    end
    return best
end

local function setVictimAnimation(victim, active)
    if not IsValid(victim) or not victim:IsPlayer() then return end
    victim:SetNW2Bool(EXEC_ANIM_NW, active)
    victim:SetNW2Float(EXEC_START_NW, active and CurTime() or 0)
    victim:SetNW2Float(EXEC_DURATION_NW, active and VICTIM_DURATION or 0)
    if active then
        local sequence = victim:LookupSequence(WOS_SEQUENCE)
        if sequence and sequence >= 0 then
            victim:ResetSequence(sequence)
            victim:SetSequence(sequence)
            victim:SetCycle(0)
            victim:SetPlaybackRate(1)
        end
    else
        victim:SetPlaybackRate(1)
    end
end

local function freezeVictim(victim, freeze, data)
    if not IsValid(victim) then return end
    if victim:IsPlayer() then victim:Freeze(freeze) return end
    if not victim:IsNPC() and not victim:IsNextBot() then return end
    if freeze then
        data.originalVictimMoveType = data.originalVictimMoveType or victim:GetMoveType()
        victim:SetMoveType(MOVETYPE_NONE)
    else
        victim:SetMoveType(data.originalVictimMoveType or MOVETYPE_STEP)
    end
end

local function playKill(ent)
    if not IsValid(ent) then return end
    ent.stalkerAnimToken = (ent.stalkerAnimToken or 0) + 1
    if ent.PillAnim then
        ent:PillAnim("kill", true)
    else
        ent.anim = "kill"
        ent.animStart = true
        ent.animFreeze = true
    end
end

local function alignExecution(ent, data)
    if not IsValid(ent) or not data or not IsValid(data.attacker) then return end
    local ply = data.attacker
    ply:SetPos(data.attackerPos)
    ply:SetLocalVelocity(vector_origin)
    ply:SetEyeAngles(data.attackerAng)
    ent:SetPos(data.attackerPos)
    ent:SetLocalVelocity(vector_origin)
    ent:SetAngles(data.attackerAng)
    local model = puppet(ent)
    if IsValid(model) then
        model:SetPos(data.attackerPos)
        model:SetAngles(data.attackerAng)
    end
    if not targetAlive(data.victim) then return end
    data.victim:SetPos(data.victimPos)
    data.victim:SetLocalVelocity(vector_origin)
    data.victim:SetAngles(data.victimAng)
    if data.victim:IsPlayer() then data.victim:SetEyeAngles(data.victimAng) end
end

local function debugPrint(...)
    if not SERVER then return end
    local convar = GetConVar("blast_stalker_debug_execution")
    if not CFG.debug_execution and (not convar or not convar:GetBool()) then return end
    print("[TormentorExecution]", ...)
end

local function captureExecutionDeathPose(victim, cycle, entityAng)
    if not SERVER or not IsValid(victim) or not victim:IsPlayer() then return nil end
    local sequence = victim:LookupSequence(WOS_SEQUENCE)
    if not sequence or sequence < 0 then return nil end
    victim:SetSequence(sequence)
    victim:SetCycle(math.Clamp(cycle or 0, 0, 0.999))
    victim:SetPlaybackRate(0)
    if victim.SetupBones then victim:SetupBones() end
    local pelvisBone = victim:LookupBone(EXEC_RAGDOLL_BONES[1])
    local matrix = pelvisBone and victim.GetBoneMatrix and victim:GetBoneMatrix(pelvisBone) or nil
    local pelvisPos = matrix and matrix:GetTranslation() or nil
    if not isvector(pelvisPos) and pelvisBone and victim.GetBonePosition then pelvisPos = select(1, victim:GetBonePosition(pelvisBone)) end
    if not isvector(pelvisPos) then pelvisPos = victim:WorldSpaceCenter() end
    victim.stalkerExecutionDeathPose = {pelvisPos = pelvisPos, entityAng = entityAng or victim:GetAngles(), expiresAt = CurTime() + 1.5}
    return victim.stalkerExecutionDeathPose
end

if SERVER then
    CreateConVar("blast_stalker_debug_execution", "0", FCVAR_ARCHIVE, "Print Tormentor execution synchronization and natural ragdoll alignment diagnostics.")
    util.AddNetworkString(NET_SYNC)
    util.AddNetworkString(NET_SAVE)
    util.AddNetworkString(NET_EXEC)
    util.AddNetworkString(NET_EXEC_RAGDOLL_POSE)
    util.AddNetworkString(NET_EXEC_RAGDOLL_APPLY)
    util.AddNetworkString(NET_DEBUG_CAMERA)
    util.AddNetworkString(NET_DEBUG_CAMERA_CONTROL)

    local function cameraDebugAllowed(ply)
        if not IsValid(ply) or not ply:IsSuperAdmin() then return false, "Camera debug requires superadmin access." end
        if not CAMERA_DEBUG_ENABLED then return false, "Camera debug is disabled in stalker_pill.lua." end
        local cheats = GetConVar("sv_cheats")
        if not cheats or not cheats:GetBool() then return false, "Camera debug requires sv_cheats 1." end
        return true
    end

    local function sendCameraDebugState(ply, ent, frame, duration)
        if not IsValid(ply) then return end
        net.Start(NET_DEBUG_CAMERA)
        net.WriteEntity(IsValid(ent) and ent or NULL)
        net.WriteInt(frame, 11)
        net.WriteFloat(duration or 0)
        net.Send(ply)
    end

    local function stopCameraDebug(ent, notifyPlayer)
        if not IsValid(ent) then return end
        local owner = ent.stalkerCameraDebugOwner
        ent.stalkerCameraDebugOwner = nil
        ent.stalkerCameraDebugEndsAt = nil
        ent.stalkerCameraDebugFrame = nil
        ent.stalkerCameraDebugPos = nil
        ent.stalkerCameraDebugAng = nil
        ent:SetNWInt(DEBUG_CAMERA_FRAME_NW, -1)
        ent:SetNWBool(DEBUG_CAMERA_ACTIVE_NW, false)
        ent.anim = nil
        ent.animCycle = nil
        ent.animFreeze = nil
        ent.animStart = true
        ent.tickAnim = nil
        local model = puppet(ent)
        if IsValid(model) then model:SetPlaybackRate(1) end
        if IsValid(owner) then
            if owner.stalkerCameraDebugEnt == ent then owner.stalkerCameraDebugEnt = nil end
            sendCameraDebugState(owner, ent, -2, 0)
            if notifyPlayer then owner:ChatPrint("[Tormentor] Camera debug stopped.") end
        end
    end

    local function pauseCameraDebug(ent, frame)
        if not IsValid(ent) or not IsValid(ent.stalkerCameraDebugOwner) then return end
        frame = math.Clamp(math.Round(tonumber(frame) or 0), 0, KILL_LAST_FRAME)
        ent.stalkerCameraDebugFrame = frame
        ent.stalkerCameraDebugEndsAt = nil
        ent:SetNWInt(DEBUG_CAMERA_FRAME_NW, frame)
        ent:SetNWBool(DEBUG_CAMERA_ACTIVE_NW, true)
        sendCameraDebugState(ent.stalkerCameraDebugOwner, ent, frame, 0)
    end

    local function playCameraDebug(ent, startFrame)
        if not IsValid(ent) or not IsValid(ent.stalkerCameraDebugOwner) then return end
        local model = puppet(ent)
        local sequence = IsValid(model) and model:LookupSequence("Kill") or -1
        if not IsValid(model) or not sequence or sequence < 0 then stopCameraDebug(ent, false) return end
        startFrame = math.Clamp(math.Round(tonumber(startFrame) or 0), 0, KILL_LAST_FRAME)
        local cycle = math.Clamp(startFrame / KILL_LAST_FRAME, 0, 0.999)
        model:ResetSequence(sequence)
        model:SetSequence(sequence)
        model:SetCycle(cycle)
        model:SetPlaybackRate(1)
        ent.anim = "kill"
        ent.animCycle = cycle
        ent.animFreeze = true
        ent.animStart = nil
        ent.stalkerCameraDebugFrame = nil
        ent.stalkerCameraDebugEndsAt = CurTime() + math.max((KILL_LAST_FRAME - startFrame) / ANIM_FPS, 0.05)
        ent:SetNWInt(DEBUG_CAMERA_FRAME_NW, -1)
        ent:SetNWBool(DEBUG_CAMERA_ACTIVE_NW, true)
        sendCameraDebugState(ent.stalkerCameraDebugOwner, ent, -1, math.max((KILL_LAST_FRAME - startFrame) / ANIM_FPS, 0.05))
    end

    concommand.Add("blast_stalker_debug_kill_camera", function(ply, _, args)
        if not IsValid(ply) then
            print("[TormentorCameraDebug] Run this command from a superadmin player's console.")
            return
        end

        local argument = string.lower(tostring(args[1] or ""))
        if argument == "stop" then
            if not ply:IsSuperAdmin() then return end
            local debugEnt = IsValid(ply.stalkerCameraDebugEnt) and ply.stalkerCameraDebugEnt or mapped(ply)
            if IsValid(debugEnt) and debugEnt.stalkerCameraDebugOwner == ply then
                stopCameraDebug(debugEnt, true)
            else
                ply:ChatPrint("[Tormentor] No camera debug is active.")
            end
            return
        end

        local allowed, deniedReason = cameraDebugAllowed(ply)
        if not allowed then ply:ChatPrint("[Tormentor] " .. deniedReason) return end

        local ent = mapped(ply)
        if not isStalker(ent) then
            ply:ChatPrint("[Tormentor] Equip the Tormentor pill before using this command.")
            return
        end
        if ent.stalkerExecution or ent:GetNWFloat(EXEC_ATTACKER_UNTIL_NW, 0) > CurTime() then
            ply:ChatPrint("[Tormentor] Wait for the current execution to finish.")
            return
        end

        local pausedFrame
        if argument ~= "" then
            pausedFrame = tonumber(argument)
            if not pausedFrame then
                ply:ChatPrint("[Tormentor] Usage: blast_stalker_debug_kill_camera [0-497|stop]")
                return
            end
            pausedFrame = math.Clamp(math.Round(pausedFrame), 0, KILL_LAST_FRAME)
        end

        local model = puppet(ent)
        local sequence = IsValid(model) and model:LookupSequence("Kill") or -1
        if not IsValid(model) or not sequence or sequence < 0 then
            ply:ChatPrint("[Tormentor] The pill puppet or Kill sequence is unavailable.")
            return
        end

        if IsValid(ply.stalkerCameraDebugEnt) then stopCameraDebug(ply.stalkerCameraDebugEnt, false) end
        ent.stalkerCameraDebugOwner = ply
        ent.stalkerCameraDebugPos = ent:GetPos()
        ent.stalkerCameraDebugAng = Angle(0, model:GetAngles().y, 0)
        ent:SetNWVector(DEBUG_CAMERA_POS_NW, ent.stalkerCameraDebugPos)
        ent:SetNWAngle(DEBUG_CAMERA_ANG_NW, ent.stalkerCameraDebugAng)
        ent:SetNWBool(DEBUG_CAMERA_ACTIVE_NW, true)
        ply.stalkerCameraDebugEnt = ent
        if pausedFrame then
            pauseCameraDebug(ent, pausedFrame)
            ply:ChatPrint("[Tormentor] Camera debug paused at Kill frame " .. pausedFrame .. ". Use 'blast_stalker_debug_kill_camera stop' to exit.")
        else
            playCameraDebug(ent, 0)
            ply:ChatPrint("[Tormentor] Kill camera debug started with a synchronized visual victim. White is view direction; RGB lines are the bone axes.")
        end
    end)

    concommand.Add("blast_stalker_debug_kill_camera_stop", function(ply)
        if not IsValid(ply) or not ply:IsSuperAdmin() then return end
        local debugEnt = IsValid(ply.stalkerCameraDebugEnt) and ply.stalkerCameraDebugEnt or mapped(ply)
        if IsValid(debugEnt) and debugEnt.stalkerCameraDebugOwner == ply then
            stopCameraDebug(debugEnt, true)
        else
            ply:ChatPrint("[Tormentor] No camera debug is active.")
        end
    end)

    hook.Add("Think", "blast_stalker_debug_kill_camera_pause", function()
        for _, ent in ipairs(ents.FindByClass("pill_ent_costume")) do
            if not isStalker(ent) or not IsValid(ent.stalkerCameraDebugOwner) then continue end
            local owner = ent.stalkerCameraDebugOwner
            if not cameraDebugAllowed(owner) or not owner:Alive() or mapped(owner) ~= ent or ent.stalkerExecution then
                stopCameraDebug(ent, false)
                continue
            end
            if isvector(ent.stalkerCameraDebugPos) then
                owner:SetPos(ent.stalkerCameraDebugPos)
                ent:SetPos(ent.stalkerCameraDebugPos)
            end
            if isangle(ent.stalkerCameraDebugAng) then
                ent:SetAngles(ent.stalkerCameraDebugAng)
                local fixedModel = puppet(ent)
                if IsValid(fixedModel) then fixedModel:SetAngles(ent.stalkerCameraDebugAng) end
            end

            local frame = ent.stalkerCameraDebugFrame
            if not isnumber(frame) then
                if (ent.stalkerCameraDebugEndsAt or 0) <= CurTime() then
                    stopCameraDebug(ent, false)
                end
                continue
            end

            local model = puppet(ent)
            if not IsValid(model) then stopCameraDebug(ent, false) continue end
            local sequence = model:LookupSequence("Kill")
            if not sequence or sequence < 0 then stopCameraDebug(ent, false) continue end
            if model:GetSequence() ~= sequence then model:ResetSequence(sequence) model:SetSequence(sequence) end
            local cycle = math.Clamp(frame / KILL_LAST_FRAME, 0, 0.999)
            model:SetCycle(cycle)
            model:SetPlaybackRate(0)
            ent.anim = "kill"
            ent.animCycle = cycle
            ent.animFreeze = true
            ent.animStart = nil
        end
    end)

    net.Receive(NET_DEBUG_CAMERA_CONTROL, function(_, ply)
        local action = net.ReadUInt(2)
        local frame = net.ReadUInt(9)
        if not cameraDebugAllowed(ply) then return end
        local ent = IsValid(ply.stalkerCameraDebugEnt) and ply.stalkerCameraDebugEnt or nil
        if not isStalker(ent) or ent.stalkerCameraDebugOwner ~= ply
            or not ent:GetNWBool(DEBUG_CAMERA_ACTIVE_NW, false) then return end
        if action == 0 then
            pauseCameraDebug(ent, frame)
        elseif action == 1 then
            playCameraDebug(ent, frame)
        elseif action == 2 then
            stopCameraDebug(ent, false)
        end
    end)

    local function addResourceTree(prefix)
        local files, dirs = file.Find(prefix .. "/*", "GAME")
        for _, name in ipairs(files or {}) do resource.AddFile(prefix .. "/" .. name) end
        for _, name in ipairs(dirs or {}) do addResourceTree(prefix .. "/" .. name) end
    end
    resource.AddFile(MODEL)
    resource.AddFile("models/blast/Stalker.vvd")
    resource.AddFile("models/blast/Stalker.dx80.vtx")
    resource.AddFile("models/blast/Stalker.dx90.vtx")
    resource.AddFile(WOS_MODEL)
    resource.AddFile("sound/" .. EXECUTION_SOUND)
    addResourceTree("materials/models/Blast/Stalker")
    addResourceTree("materials/blast/stalker")
    if file.Exists("materials/blast/captainclark/keycap.png", "GAME") then resource.AddFile("materials/blast/captainclark/keycap.png") end
    if file.Exists("resource/fonts/THEBOLDFONT-FREEVERSION.ttf", "GAME") then resource.AddFile("resource/fonts/THEBOLDFONT-FREEVERSION.ttf") end
    util.PrecacheModel(MODEL)
    util.PrecacheModel(WOS_MODEL)

    local function saveConfig()
        if not file.IsDir("blastnit", "DATA") then file.CreateDir("blastnit") end
        file.Write(CONFIG_FILE, util.TableToJSON(CFG, true))
    end

    local function sendConfig(target)
        net.Start(NET_SYNC)
        net.WriteString(util.TableToJSON(CFG, false) or "{}")
        if IsValid(target) then net.Send(target) else net.Broadcast() end
    end

    if file.Exists(CONFIG_FILE, "DATA") then
        local saved = util.JSONToTable(file.Read(CONFIG_FILE, "DATA") or "") or {}
        local savedVersion = tonumber(saved.config_version) or 0
        if savedVersion < 2 and tonumber(saved.run_speed) == LEGACY_RUN_SPEED then
            saved.run_speed = DEFAULTS.run_speed
        elseif savedVersion < CONFIG_VERSION and tonumber(saved.run_speed) == PREVIOUS_RUN_SPEED then
            saved.run_speed = DEFAULTS.run_speed
        end
        CFG = clampConfig(saved)
        saveConfig()
    else
        CFG = table.Copy(DEFAULTS)
        saveConfig()
    end

    net.Receive(NET_SAVE, function(_, ply)
        local write = net.ReadBool()
        local raw = net.ReadString()
        if not write then sendConfig(ply) return end
        if not IsValid(ply) or not ply:IsAdmin() then return end
        CFG = clampConfig(util.JSONToTable(raw or "") or {})
        saveConfig()
        applyConfig()
        sendConfig()
    end)

    hook.Add("PlayerInitialSpawn", "blast_stalker_config_initial_sync", function(ply)
        timer.Simple(1, function() if IsValid(ply) then sendConfig(ply) end end)
    end)

    net.Receive(NET_EXEC_RAGDOLL_POSE, function(_, sender)
        local ent = net.ReadEntity()
        local victim = net.ReadEntity()
        local bones = {}
        for index = 1, #EXEC_RAGDOLL_BONES do
            if net.ReadBool() then bones[index] = {pos = net.ReadVector(), ang = net.ReadAngle()} end
        end
        if not IsValid(sender) or not isStalker(ent) or not IsValid(victim) or not victim:IsPlayer() or not bones[1] then return end
        local data = ent.stalkerExecution
        if not data or data.impacted or data.attacker ~= sender or data.victim ~= victim then return end
        for _, transform in pairs(bones) do
            if not isvector(transform.pos) or not isangle(transform.ang) or transform.pos:DistToSqr(data.attackerPos) > 900 * 900 then return end
        end
        data.clientPelvisPos = Vector(bones[1].pos.x, bones[1].pos.y, bones[1].pos.z)
        data.clientRagdollPose = bones
        debugPrint("received client death pose", sender:Nick(), victim:Nick(), "bones", table.Count(bones), "pelvis", data.clientPelvisPos)
    end)

    local function ragdollCandidates()
        local out = ents.FindByClass("prop_ragdoll")
        table.Add(out, ents.FindByClass("hl2mp_ragdoll"))
        return out
    end

    local function applyDeathPoseToNaturalRagdoll(rag, pose, source)
        if not IsValid(rag) or not istable(pose) or not isvector(pose.pelvisPos) then return false end
        if rag.stalkerExecutionPoseApplied then return true end
        local positioned = {}
        for index, transform in pairs(pose.bones or {}) do
            local boneName = EXEC_RAGDOLL_BONES[index]
            local bone = boneName and rag:LookupBone(boneName) or nil
            local physBone = bone and rag:TranslateBoneToPhysBone(bone) or -1
            local phys = physBone >= 0 and rag:GetPhysicsObjectNum(physBone) or nil
            if not IsValid(phys) or positioned[physBone] or not isvector(transform.pos) or not isangle(transform.ang) then continue end
            positioned[physBone] = true
            phys:EnableMotion(false)
            phys:SetPos(transform.pos, true)
            phys:SetAngles(transform.ang)
            phys:SetVelocity(vector_origin)
            phys:AddAngleVelocity(-phys:GetAngleVelocity())
        end
        if next(positioned) == nil then
            local pelvisBone = rag:LookupBone(EXEC_RAGDOLL_BONES[1])
            local physBone = pelvisBone and rag:TranslateBoneToPhysBone(pelvisBone) or -1
            local pelvis = physBone >= 0 and rag:GetPhysicsObjectNum(physBone) or nil
            if IsValid(pelvis) then
                local delta = pose.pelvisPos - pelvis:GetPos()
                for index = 0, rag:GetPhysicsObjectCount() - 1 do
                    local phys = rag:GetPhysicsObjectNum(index)
                    if not IsValid(phys) then continue end
                    phys:SetPos(phys:GetPos() + delta, true)
                    phys:SetVelocity(vector_origin)
                    phys:AddAngleVelocity(-phys:GetAngleVelocity())
                    phys:Wake()
                end
            else
                rag:SetPos(pose.pelvisPos - Vector(0, 0, 36))
                if isangle(pose.entityAng) then rag:SetAngles(pose.entityAng) end
            end
        else
            for physBone in pairs(positioned) do
                local phys = rag:GetPhysicsObjectNum(physBone)
                if IsValid(phys) then phys:EnableMotion(true) phys:Wake() end
            end
        end
        rag.stalkerExecutionPoseApplied = true
        if rag.InvalidateBoneCache then rag:InvalidateBoneCache() end
        debugPrint("aligned natural ragdoll", source or "unknown", rag:GetClass(), rag:EntIndex(), "pelvis", pose.pelvisPos, "physics bones", table.Count(positioned))
        return true
    end

    local function scheduleNaturalRagdollAlignment(victim, pose, before)
        if not IsValid(victim) or not victim:IsPlayer() or not istable(pose) then return end
        local victimName = victim:Nick()
        local victimModel = victim:GetModel()
        for _, delay in ipairs({0, 0.03, 0.1, 0.2, 0.4}) do
            timer.Simple(delay, function()
                local rag = IsValid(victim) and victim.GetRagdollEntity and victim:GetRagdollEntity() or nil
                if IsValid(rag) and before and before[rag] then rag = nil end
                if not IsValid(rag) then
                    local bestDistance = math.huge
                    for _, candidate in ipairs(ragdollCandidates()) do
                        if candidate.stalkerExecutionPoseApplied or (before and before[candidate]) or candidate:GetModel() ~= victimModel then continue end
                        local distance = candidate:WorldSpaceCenter():DistToSqr(pose.pelvisPos)
                        if distance < bestDistance and distance <= 600 * 600 then rag, bestDistance = candidate, distance end
                    end
                end
                if IsValid(rag) then
                    debugPrint("natural ragdoll detected", victimName, rag:GetClass(), rag:EntIndex(), "delay", delay)
                    applyDeathPoseToNaturalRagdoll(rag, pose, "PlayerDeath retry")
                else
                    debugPrint("natural ragdoll pending", victimName, "delay", delay)
                end
            end)
        end
    end

    stopExecution = function(ent, interrupted)
        local data = ent and ent.stalkerExecution or nil
        if not data then return end
        timer.Remove(data.timer .. "_sync")
        timer.Remove(data.timer .. "_impact")
        timer.Remove(data.timer .. "_end")
        ACTIVE[ent] = nil
        if IsValid(ent) then
            if interrupted then ent:StopSound("DS.STALKER.Execution") end
            ent:SetNWFloat(EXEC_ATTACKER_UNTIL_NW, 0)
            ent.anim = nil
            ent.animCycle = nil
            ent.animFreeze = nil
            ent.animStart = true
            ent.stalkerExecution = nil
        end
        if IsValid(data.attacker) then
            data.attacker:Freeze(false)
            data.attacker:SetCollisionGroup(data.originalAttackerCollision or COLLISION_GROUP_PLAYER)
        end
        if IsValid(data.victim) then
            data.victim:SetNWFloat(BUSY_NW, 0)
            data.victim:SetNWEntity(EXEC_VIEWER_NW, NULL)
            data.victim:SetNWFloat(EXEC_UNTIL_NW, 0)
            setVictimAnimation(data.victim, false)
            if targetAlive(data.victim) then
                freezeVictim(data.victim, false, data)
                data.victim:SetMoveType(data.originalVictimMoveType or (data.victim:IsPlayer() and MOVETYPE_WALK or MOVETYPE_STEP))
                data.victim:SetCollisionGroup(data.originalVictimCollision or (data.victim:IsPlayer() and COLLISION_GROUP_PLAYER or COLLISION_GROUP_NPC))
                data.victim:SetNotSolid(false)
                if data.victim:IsPlayer() then data.victim:DrawViewModel(true) end
                if interrupted and not data.impacted then
                    data.victim:SetPos(data.originalVictimPos)
                    data.victim:SetAngles(data.originalVictimAng)
                    if data.victim:IsPlayer() then data.victim:SetEyeAngles(data.originalVictimAng) end
                end
                if data.victim:IsPlayer() and IsValid(data.originalWeapon) then data.originalWeapon:SetNoDraw(false) end
            end
        end
        debugPrint("cleanup", interrupted and "interrupted" or "complete")
    end

    startExecution = function(ply, ent, victim)
        if executionBlocked(ply, ent) or not targetAlive(victim) or victim == ply or victim:GetNWFloat(BUSY_NW, 0) > CurTime() or not hnsCanHit(victim, ply) then return false end
        local now = CurTime()
        local yaw = (victim:WorldSpaceCenter() - ent:WorldSpaceCenter()):Angle().y
        local attackerPos = ent:GetPos()
        local attackerAng = Angle(0, yaw, 0)
        local victimPos = attackerPos + attackerAng:Forward() * CFG.victim_forward_offset
        local victimAng = Angle(0, math.NormalizeAngle(yaw + CFG.victim_yaw_offset), 0)
        local data = {
            attacker = ply,
            victim = victim,
            attackerPos = attackerPos,
            attackerAng = attackerAng,
            victimPos = victimPos,
            victimAng = victimAng,
            originalVictimPos = victim:GetPos(),
            originalVictimAng = victim:IsPlayer() and victim:EyeAngles() or victim:GetAngles(),
            originalVictimMoveType = victim:GetMoveType(),
            originalVictimCollision = victim:GetCollisionGroup(),
            originalAttackerCollision = ply:GetCollisionGroup(),
            originalWeapon = victim:IsPlayer() and victim:GetActiveWeapon() or nil,
            startedAt = now,
            impactAt = now + impactTime(),
            endsAt = now + KILL_DURATION + 0.05,
            timer = "blast_stalker_exec_" .. ent:EntIndex(),
        }
        ent.stalkerExecution = data
        ACTIVE[ent] = data
        ent:SetNWFloat(CD_EXEC, now + math.max(CFG.execution_cooldown, KILL_DURATION))
        if pk_pills.setHNSCooldown then pk_pills.setHNSCooldown(ent, "execute", math.max(CFG.execution_cooldown, KILL_DURATION)) end
        ent:SetNWVector(EXEC_ATTACKER_POS_NW, attackerPos)
        ent:SetNWAngle(EXEC_ATTACKER_ANG_NW, attackerAng)
        ent:SetNWFloat(EXEC_ATTACKER_UNTIL_NW, data.endsAt)
        victim:SetNWFloat(BUSY_NW, data.endsAt + 0.5)
        ply:Freeze(true)
        ply:SetCollisionGroup(COLLISION_GROUP_IN_VEHICLE)
        freezeVictim(victim, true, data)
        victim:SetMoveType(MOVETYPE_NONE)
        victim:SetNotSolid(true)
        victim:SetCollisionGroup(COLLISION_GROUP_IN_VEHICLE)
        if victim:IsPlayer() then
            victim:DrawViewModel(false)
            if IsValid(data.originalWeapon) then data.originalWeapon:SetNoDraw(true) end
            victim:SetNWEntity(EXEC_VIEWER_NW, ply)
            victim:SetNWFloat(EXEC_UNTIL_NW, data.endsAt)
            victim:SetNWVector(EXEC_LOCK_POS_NW, victimPos)
            victim:SetNWAngle(EXEC_LOCK_ANG_NW, victimAng)
        end
        alignExecution(ent, data)
        playKill(ent)
        setVictimAnimation(victim, true)
        if CFG.execution_sound then ent:EmitSound("DS.STALKER.Execution") end

        net.Start(NET_EXEC)
        net.WriteEntity(ent)
        net.WriteEntity(victim)
        net.WriteVector(attackerPos)
        net.WriteAngle(attackerAng)
        net.WriteVector(victimPos)
        net.WriteAngle(victimAng)
        net.WriteFloat(now)
        net.WriteFloat(data.impactAt)
        net.WriteFloat(data.endsAt)
        net.Broadcast()
        debugPrint("start", "attacker", attackerPos, attackerAng, "victim", victimPos, victimAng, "impact frame", CFG.execution_impact_frame, "time", impactTime())

        timer.Create(data.timer .. "_sync", 0.02, 0, function()
            if not IsValid(ent) or ent.stalkerExecution ~= data or not IsValid(ply) or not ply:Alive() or mapped(ply) ~= ent then
                if ent and ent.stalkerExecution == data then stopExecution(ent, true) end
                return
            end
            if not data.impacted and not targetAlive(victim) then stopExecution(ent, true) return end
            if not data.impacted then alignExecution(ent, data) end
        end)

        timer.Create(data.timer .. "_impact", impactTime(), 1, function()
            if not IsValid(ent) or ent.stalkerExecution ~= data or not targetAlive(victim) then return end
            data.impacted = true
            local pose
            local ragdollLift = Vector(0, 0, CFG.execution_ragdoll_z_offset)
            if victim:IsPlayer() and isvector(data.clientPelvisPos) and istable(data.clientRagdollPose) then
                local pelvisBone = victim:LookupBone(EXEC_RAGDOLL_BONES[1])
                local currentPelvis = pelvisBone and victim.GetBonePosition and select(1, victim:GetBonePosition(pelvisBone)) or nil
                local originToPelvis = isvector(currentPelvis) and currentPelvis - victim:GetPos() or Vector(0, 0, 36)
                if originToPelvis:LengthSqr() > 96 * 96 then originToPelvis = Vector(0, 0, 36) end
                local shiftedBones = {}
                for index, transform in pairs(data.clientRagdollPose) do
                    shiftedBones[index] = {pos = transform.pos + ragdollLift, ang = transform.ang}
                end
                pose = {
                    pelvisPos = data.clientPelvisPos + ragdollLift,
                    bones = shiftedBones,
                    entityAng = data.victimAng,
                    expiresAt = CurTime() + 1.5,
                }
                victim.stalkerExecutionDeathPose = pose
                victim:SetPos(pose.pelvisPos - originToPelvis)
                victim:SetLocalVelocity(vector_origin)
            elseif victim:IsPlayer() then
                pose = captureExecutionDeathPose(victim, impactTime() / VICTIM_DURATION, data.victimAng)
                if pose then
                    pose.pelvisPos = pose.pelvisPos + ragdollLift
                    victim:SetPos(victim:GetPos() + ragdollLift)
                    victim:SetLocalVelocity(vector_origin)
                end
            end
            data.deathPose = pose
            data.ragdollsBeforeDeath = {}
            for _, existing in ipairs(ragdollCandidates()) do data.ragdollsBeforeDeath[existing] = true end
            if victim:IsPlayer() and pose and istable(pose.bones) then
                net.Start(NET_EXEC_RAGDOLL_APPLY)
                net.WriteEntity(victim)
                net.WriteBool(CFG.debug_execution or GetConVar("blast_stalker_debug_execution"):GetBool())
                for index = 1, #EXEC_RAGDOLL_BONES do
                    local transform = pose.bones[index]
                    net.WriteBool(transform ~= nil)
                    if transform then net.WriteVector(transform.pos) net.WriteAngle(transform.ang) end
                end
                net.Broadcast()
            end
            local impactPos = pose and pose.pelvisPos or victim:WorldSpaceCenter()
            util.ScreenShake(impactPos, 8, 12, 0.65, 550)
            debugPrint("impact", "frame", CFG.execution_impact_frame, "at", CurTime(), "position", impactPos, "ragdoll z offset", CFG.execution_ragdoll_z_offset, "client pose", isvector(data.clientPelvisPos))
            if SherlockHNS and victim:IsPlayer() then
                -- Sherlock HnS: a morte passa pela Kill API (revalida rodada/times/force field,
                -- avisa cooldown, kill feed e estatisticas).
                SherlockHNS.Kill(victim, ply, { reason = "execution", inflictor = ent })
            else
                local damage = DamageInfo()
                damage:SetDamage(math.max(CFG.execution_damage, victim:Health() + 1000))
                damage:SetDamageType(bit.bor(DMG_CRUSH, DMG_SLASH))
                damage:SetAttacker(ply)
                damage:SetInflictor(ent)
                damage:SetDamagePosition(impactPos)
                victim:TakeDamageInfo(damage)
            end
        end)

        timer.Create(data.timer .. "_end", KILL_DURATION + 0.05, 1, function()
            if IsValid(ent) and ent.stalkerExecution == data then stopExecution(ent, false) end
        end)
        return true
    end

    local function setPulseTarget(ent, target)
        target = IsValid(target) and target or NULL
        if ent:GetNWEntity(PULSE_TARGET_NW) ~= target then ent:SetNWEntity(PULSE_TARGET_NW, target) end
    end

    local function findPulseAimTarget(ply)
        local origin = ply:EyePos()
        local aim = ply:GetAimVector():GetNormalized()
        local best, bestScore, bestDistance
        for _, target in ipairs(player.GetAll()) do
            if target == ply or not target:Alive() or target:GetObserverMode() ~= OBS_MODE_NONE
                or target:GetNWFloat(EXEC_UNTIL_NW, 0) > CurTime() or not hnsCanHit(target, ply) then continue end

            local targetPill = mapped(target)
            local visual = IsValid(targetPill) and puppet(targetPill) or target
            if not IsValid(visual) then visual = target end
            local delta = visual:WorldSpaceCenter() - origin
            local distance = delta:Length()
            if distance <= 1 then continue end
            local dot = aim:Dot(delta / distance)
            if dot <= 0 then continue end

            local radius = math.Clamp(visual:BoundingRadius() * 0.65, 18, 160)
            local allowedAngle = math.min(math.rad(18), math.rad(2.25) + math.asin(math.Clamp(radius / distance, 0, 0.45)))
            local requiredDot = math.cos(allowedAngle)
            if dot < requiredDot then continue end
            local score = (1 - dot) / math.max(1 - requiredDot, 0.00001)
            if not best or score < bestScore or (math.abs(score - bestScore) < 0.01 and distance < bestDistance) then
                best, bestScore, bestDistance = target, score, distance
            end
        end
        return best
    end

    local function updatePulseTarget(ent, ply)
        local now = CurTime()
        if not IsValid(ply) or not ply:Alive() or mapped(ply) ~= ent or ent:GetNWFloat(PULSE_UNTIL_NW, 0) <= now
            or ent:GetNWFloat(EXEC_ATTACKER_UNTIL_NW, 0) > now then
            setPulseTarget(ent, nil)
            ent.stalkerPulseAimGrace = nil
            return
        end
        if (ent.stalkerPulseNextScan or 0) > now then return end
        ent.stalkerPulseNextScan = now + 0.05

        local target = findPulseAimTarget(ply)
        if IsValid(target) then
            setPulseTarget(ent, target)
            ent.stalkerPulseAimGrace = now + 0.18
        elseif now >= (ent.stalkerPulseAimGrace or 0) then
            setPulseTarget(ent, nil)
        end
    end

    hook.Add("Think", "blast_stalker_server_think", function()
        for _, ent in ipairs(ents.FindByClass("pill_ent_costume")) do
            if not isStalker(ent) then continue end
            local ply = ent.GetPillUser and ent:GetPillUser() or nil
            updatePulseTarget(ent, ply)
            if IsValid(ply) and CFG.rotate_to_aim and not ent.stalkerExecution
                and not ent:GetNWBool(DEBUG_CAMERA_ACTIVE_NW, false) then
                local ang = Angle(0, ply:EyeAngles().y, 0)
                ent:SetAngles(ang)
                local model = puppet(ent)
                if IsValid(model) then model:SetAngles(ang) end
            end
        end
        for ent, data in pairs(ACTIVE) do
            if not IsValid(ent) or not IsValid(data.attacker) or mapped(data.attacker) ~= ent then stopExecution(ent, true) end
        end
    end)

    hook.Add("PlayerDeath", "blast_stalker_execution_player_death", function(ply)
        for ent, data in pairs(ACTIVE) do
            if data.victim == ply then
                local pose = data.deathPose or ply.stalkerExecutionDeathPose
                debugPrint("victim death", ply:Nick(), "natural ragdoll pose", istable(pose), pose and pose.pelvisPos or "missing")
                scheduleNaturalRagdollAlignment(ply, pose, data.ragdollsBeforeDeath)
            elseif data.attacker == ply then
                stopExecution(ent, true)
            end
        end
    end)

    hook.Add("PlayerSpawn", "blast_stalker_execution_spawn_cleanup", function(ply)
        for ent, data in pairs(ACTIVE) do if data.attacker == ply or data.victim == ply then stopExecution(ent, true) end end
        ply:Freeze(false)
        ply:SetNotSolid(false)
        ply:DrawViewModel(true)
        ply:SetNWFloat(BUSY_NW, 0)
        ply:SetNWEntity(EXEC_VIEWER_NW, NULL)
        ply:SetNWFloat(EXEC_UNTIL_NW, 0)
        ply.stalkerExecutionDeathPose = nil
        setVictimAnimation(ply, false)
    end)

    hook.Add("PlayerDisconnected", "blast_stalker_execution_disconnect", function(ply)
        for ent, data in pairs(ACTIVE) do if data.attacker == ply or data.victim == ply then stopExecution(ent, true) end end
    end)

    hook.Add("EntityRemoved", "blast_stalker_execution_entity_removed", function(removed)
        for ent, data in pairs(ACTIVE) do
            if removed == ent or removed == data.attacker or removed == data.victim then stopExecution(ent, true) end
        end
    end)

    hook.Add("PostCleanupMap", "blast_stalker_execution_map_cleanup", function()
        for ent in pairs(ACTIVE) do stopExecution(ent, true) end
    end)
end

if CLIENT then
    hook.Remove("CreateClientsideRagdoll", "blast_stalker_capture_clientside_ragdoll")
    hook.Remove("NetworkEntityCreated", "blast_stalker_capture_network_ragdoll")
    local EXECUTIONS = setmetatable({}, {__mode = "k"})
    local GHOSTS = setmetatable({}, {__mode = "k"})
    local PENDING_RAGDOLL_POSES = setmetatable({}, {__mode = "k"})
    local RECENT_CLIENT_RAGDOLLS = setmetatable({}, {__mode = "k"})
    local pulseBoostVisual = 0
    local cameraBoneDebug
    local firstPersonShowModel = CreateClientConVar("blast_stalker_fp_show_model", "0", true, false,
        "Show Tormentor's local puppet in first person.")
    local firstPersonForward = CreateClientConVar("blast_stalker_fp_forward", "12", true, false,
        "Tormentor first-person camera forward offset from the Head bone.", -60, 120)
    local firstPersonRight = CreateClientConVar("blast_stalker_fp_right", "0", true, false,
        "Tormentor first-person camera lateral offset from the Head bone.", -80, 80)
    local firstPersonUp = CreateClientConVar("blast_stalker_fp_up", "0", true, false,
        "Tormentor first-person camera vertical offset from the Head bone.", -80, 80)

    local function thirdPersonEnabled()
        local convar = pk_pills and pk_pills.convars and pk_pills.convars.cl_thirdperson
        if not convar then convar = GetConVar("pk_pill_cl_thirdperson") end
        return not convar or convar:GetBool()
    end

    local function firstPersonDebugState()
        local ply = LocalPlayer()
        local ent = mapped(ply)
        local model = puppet(ent)
        local owner = IsValid(ent) and ent.GetPillUser and ent:GetPillUser() or nil
        local thirdPerson = pk_pills and pk_pills.convars and pk_pills.convars.cl_thirdperson
        if not thirdPerson then thirdPerson = GetConVar("pk_pill_cl_thirdperson") end
        return ply, ent, model, owner, thirdPerson
    end

    concommand.Add("blast_stalker_fp_status", function()
        local ply, ent, model, owner, thirdPerson = firstPersonDebugState()
        local thirdPersonValue = thirdPerson and tostring(thirdPerson:GetBool()) or "missing"
        local puppetNoDraw = IsValid(model) and tostring(model:GetNoDraw()) or "invalid"
        print("[Tormentor FP] thirdperson=" .. thirdPersonValue)
        print("[Tormentor FP] viewentity_is_local=" .. tostring(IsValid(ply) and ply:GetViewEntity() == ply))
        print("[Tormentor FP] mapped=" .. tostring(ent) .. " form=" .. tostring(IsValid(ent) and ent:GetPillForm() or "invalid"))
        print("[Tormentor FP] pill_user=" .. tostring(owner) .. " owner_is_local=" .. tostring(IsValid(owner) and owner == ply))
        print("[Tormentor FP] puppet=" .. tostring(model) .. " nodraw=" .. puppetNoDraw)
        print("[Tormentor FP] local_show_model=" .. tostring(firstPersonShowModel:GetBool()))
        print(string.format("[Tormentor FP] local_offsets forward=%.2f right=%.2f up=%.2f",
            firstPersonForward:GetFloat(), firstPersonRight:GetFloat(), firstPersonUp:GetFloat()))
    end)

    concommand.Add("blast_stalker_fp_repro", function(_, _, args)
        local enabled = tonumber(args[1] or "1") ~= 0
        RunConsoleCommand("blast_stalker_fp_show_model", enabled and "1" or "0")
        if enabled then
            RunConsoleCommand("pk_pill_cl_thirdperson", "0")
            print("[Tormentor FP] Local first-person model enabled.")
        else
            print("[Tormentor FP] Local first-person model disabled.")
        end
    end)

    -- Enhanced Parakeet normally owns this visibility in entity Think. Apply it
    -- again immediately before rendering so the Q option is deterministic even
    -- when another clientside addon changes the puppet later in the frame.
    local function applyFirstPersonPuppetVisibility()
        local ply, ent, model = firstPersonDebugState()
        if not IsValid(ply) or not isStalker(ent) or not IsValid(model) then return end
        local debugCameraActive = ent:GetNWBool(DEBUG_CAMERA_ACTIVE_NW, false)
        local thirdPerson = thirdPersonEnabled()
        local showModel = thirdPerson or debugCameraActive
            or firstPersonShowModel:GetBool()
        model:SetNoDraw(not showModel)
    end
    hook.Remove("PreRender", "blast_stalker_fp_reproduction")
    hook.Add("PreRender", "blast_stalker_firstperson_puppet_visibility", applyFirstPersonPuppetVisibility)

    net.Receive(NET_SYNC, function()
        CFG = clampConfig(util.JSONToTable(net.ReadString() or "") or {})
    end)

    net.Receive(NET_DEBUG_CAMERA, function()
        local ent = net.ReadEntity()
        local pausedFrame = net.ReadInt(11)
        local duration = net.ReadFloat()
        if pausedFrame == -2 then
            if cameraBoneDebug and IsValid(cameraBoneDebug.victim) then cameraBoneDebug.victim:Remove() end
            cameraBoneDebug = nil
            return
        end
        if not isStalker(ent) then return end
        local state = cameraBoneDebug
        if not state or state.ent ~= ent then
            if state and IsValid(state.victim) then state.victim:Remove() end
            local eyeAngles = LocalPlayer():EyeAngles()
            state = {ent = ent, lockedPlayerAng = Angle(eyeAngles.p, eyeAngles.y, eyeAngles.r), victimPOV = false}
            cameraBoneDebug = state
        end
        state.pausedFrame = pausedFrame >= 0 and pausedFrame or nil
        state.endsAt = pausedFrame >= 0 and math.huge or CurTime() + math.Clamp(duration, 0.05, KILL_DURATION + 1)
        state.sawKillSequence = nil
    end)

    local function removeCameraDebugVictim(state)
        if state and IsValid(state.victim) then state.victim:Remove() end
        if state then state.victim = nil end
    end

    local function createCameraDebugVictim(state)
        if state and IsValid(state.victim) then return state.victim end
        local owner = LocalPlayer()
        if not IsValid(owner) then return nil end
        local modelName = owner:GetModel()
        if not isstring(modelName) or modelName == "" then modelName = "models/player/kleiner.mdl" end
        local victim = ClientsideModel(modelName, RENDERGROUP_OPAQUE)
        if not IsValid(victim) then return nil end
        victim:SetNoDraw(true)
        victim:SetSkin(owner:GetSkin() or 0)
        victim:SetColor(owner:GetColor())
        victim:SetMaterial(owner:GetMaterial() or "")
        victim:SetModelScale(owner:GetModelScale() or 1, 0)
        victim.stalkerDebugPlayerColor = owner.GetPlayerColor and owner:GetPlayerColor() or Vector(1, 1, 1)
        victim.GetPlayerColor = function(self) return self.stalkerDebugPlayerColor end
        for index = 0, math.max((owner:GetNumBodyGroups() or 0) - 1, 0) do
            victim:SetBodygroup(index, owner:GetBodygroup(index))
        end
        state.victim = victim
        return victim
    end

    local function drawCameraDebugVictim(state, attackerModel)
        local victim = createCameraDebugVictim(state)
        if not IsValid(victim) or not IsValid(attackerModel) then return end

        local attackerSequence = string.lower(attackerModel:GetSequenceName(attackerModel:GetSequence()) or "")
        if attackerSequence ~= "kill" then
            if state.sawKillSequence then return end
        else
            state.sawKillSequence = true
        end
        local attackerCycle = attackerSequence == "kill" and math.Clamp(attackerModel:GetCycle() or 0, 0, 0.999) or 0
        local attackerFrame = attackerCycle * KILL_LAST_FRAME
        if attackerFrame > CFG.execution_impact_frame then return end

        local attackerAng = Angle(0, attackerModel:GetAngles().y, 0)
        victim:SetPos(attackerModel:GetPos() + attackerAng:Forward() * CFG.victim_forward_offset)
        victim:SetAngles(Angle(0, math.NormalizeAngle(attackerAng.y + CFG.victim_yaw_offset), 0))

        local sequence = victim:LookupSequence(WOS_SEQUENCE)
        if not sequence or sequence < 0 then
            state.victimSequenceMissing = true
            return
        end
        state.victimSequenceMissing = nil
        if victim.stalkerDebugSequence ~= sequence then
            victim.stalkerDebugSequence = sequence
            victim:ResetSequence(sequence)
            victim:SetSequence(sequence)
            if victim.ResetSequenceInfo then victim:ResetSequenceInfo() end
        end

        local elapsed = attackerCycle * KILL_DURATION
        local victimCycle = math.Clamp(elapsed / VICTIM_DURATION, 0, 0.999)
        state.victimFrame = math.floor(victimCycle * VICTIM_LAST_FRAME + 0.5)
        victim:SetCycle(victimCycle)
        victim:SetPlaybackRate(0)
        if victim.InvalidateBoneCache then victim:InvalidateBoneCache() end
        if victim.SetupBones then victim:SetupBones() end
        victim:DrawModel()
    end

    local function cameraDebugTransform(model)
        if not IsValid(model) then return nil end
        if model.SetupBones then model:SetupBones() end

        local boneIndex = model:LookupBone("camera")
        local boneMatrix = boneIndex and model:GetBoneMatrix(boneIndex) or nil
        local bonePos = boneMatrix and boneMatrix:GetTranslation() or nil
        local boneAng = boneMatrix and boneMatrix:GetAngles() or nil

        local attachmentIndex = model:LookupAttachment("camera")
        local attachment = attachmentIndex and attachmentIndex > 0 and model:GetAttachment(attachmentIndex) or nil
        local viewPos = attachment and attachment.Pos or bonePos
        local viewAng = attachment and attachment.Ang or boneAng
        if not isvector(viewPos) or not isangle(viewAng) then return nil end

        return {
            boneIndex = boneIndex,
            bonePos = bonePos,
            boneAng = boneAng,
            attachmentIndex = attachmentIndex,
            attachmentPos = attachment and attachment.Pos or nil,
            attachmentAng = attachment and attachment.Ang or nil,
            viewPos = viewPos,
            viewAng = viewAng,
            source = attachment and "camera attachment" or "camera bone",
        }
    end

    local function activeCameraBoneDebug()
        local state = cameraBoneDebug
        if not state or state.endsAt <= CurTime() or not isStalker(state.ent)
            or mapped(LocalPlayer()) ~= state.ent then
            removeCameraDebugVictim(state)
            cameraBoneDebug = nil
            return nil
        end
        local model = puppet(state.ent)
        if not IsValid(model) then cameraBoneDebug = nil return nil end
        local fixedPos = state.ent:GetNWVector(DEBUG_CAMERA_POS_NW, state.ent:GetPos())
        local fixedAng = state.ent:GetNWAngle(DEBUG_CAMERA_ANG_NW, state.ent:GetAngles())
        model:SetPos(fixedPos)
        model:SetAngles(fixedAng)
        model:SetRenderOrigin(fixedPos)
        model:SetRenderAngles(fixedAng)
        if isnumber(state.pausedFrame) then
            local sequence = model:LookupSequence("Kill")
            if sequence and sequence >= 0 then
                if model:GetSequence() ~= sequence then model:ResetSequence(sequence) model:SetSequence(sequence) end
                model:SetCycle(math.Clamp(state.pausedFrame / KILL_LAST_FRAME, 0, 0.999))
                model:SetPlaybackRate(0)
                if model.InvalidateBoneCache then model:InvalidateBoneCache() end
                if model.SetupBones then model:SetupBones() end
            end
        end
        return state, model, cameraDebugTransform(model)
    end

    local function cameraDebugCurrentFrame(state, model)
        if isnumber(state and state.pausedFrame) then return state.pausedFrame end
        if not IsValid(model) then return 0 end
        local sequenceName = string.lower(model:GetSequenceName(model:GetSequence()) or "")
        if sequenceName ~= "kill" then return state and state.lastFrame or 0 end
        local frame = math.Clamp(math.floor((model:GetCycle() or 0) * KILL_LAST_FRAME + 0.5), 0, KILL_LAST_FRAME)
        state.lastFrame = frame
        return frame
    end

    local function sendCameraDebugControl(action, frame)
        local state, model = activeCameraBoneDebug()
        if not state then return end
        frame = math.Clamp(math.Round(tonumber(frame) or cameraDebugCurrentFrame(state, model)), 0, KILL_LAST_FRAME)
        net.Start(NET_DEBUG_CAMERA_CONTROL)
        net.WriteUInt(action, 2)
        net.WriteUInt(frame, 9)
        net.SendToServer()
        if action == 0 then
            state.pausedFrame = frame
            state.endsAt = math.huge
        elseif action == 1 then
            state.pausedFrame = nil
            state.endsAt = CurTime() + math.max((KILL_LAST_FRAME - frame) / ANIM_FPS, 0.05)
        end
    end

    local function repeatedDebugKey(state, key)
        state.keyRepeat = state.keyRepeat or {}
        if not input.IsKeyDown(key) then state.keyRepeat[key] = nil return false end
        local now = RealTime()
        local nextAt = state.keyRepeat[key]
        if not nextAt then state.keyRepeat[key] = now + 0.28 return true end
        if now < nextAt then return false end
        state.keyRepeat[key] = now + 0.045
        return true
    end

    hook.Add("Think", "blast_stalker_debug_camera_player_controls", function()
        local state, model = activeCameraBoneDebug()
        if not state then return end
        if gui.IsGameUIVisible() or gui.IsConsoleVisible() or IsValid(vgui.GetKeyboardFocus()) then return end

        local currentFrame = cameraDebugCurrentFrame(state, model)
        local largeStep = input.IsKeyDown(KEY_LSHIFT) or input.IsKeyDown(KEY_RSHIFT)
        local step = largeStep and 10 or 1
        local backspaceDown = input.IsKeyDown(KEY_BACKSPACE)
        if backspaceDown and not state.backspaceDown then
            state.backspaceDown = true
            RunConsoleCommand("blast_stalker_debug_kill_camera_stop")
            return
        end
        state.backspaceDown = backspaceDown
        local viewToggleDown = input.IsKeyDown(KEY_B)
        if viewToggleDown and not state.viewToggleDown then state.victimPOV = not state.victimPOV end
        state.viewToggleDown = viewToggleDown
        if repeatedDebugKey(state, KEY_LEFT) then
            sendCameraDebugControl(0, currentFrame - step)
        elseif repeatedDebugKey(state, KEY_RIGHT) then
            sendCameraDebugControl(0, currentFrame + step)
        elseif input.WasKeyPressed(KEY_HOME) then
            sendCameraDebugControl(0, 0)
        elseif input.WasKeyPressed(KEY_END) then
            sendCameraDebugControl(0, KILL_LAST_FRAME)
        elseif input.WasKeyPressed(KEY_SPACE) then
            sendCameraDebugControl(isnumber(state.pausedFrame) and 1 or 0, currentFrame)
        end

        if state.victimPOV or not isvector(state.freeCamPos) or not isangle(state.freeCamAng) then return end
        local amount = 320 * FrameTime() * (largeStep and 3 or 1)
        local movement = Vector(0, 0, 0)
        if input.IsKeyDown(KEY_W) then movement = movement + state.freeCamAng:Forward() end
        if input.IsKeyDown(KEY_S) then movement = movement - state.freeCamAng:Forward() end
        if input.IsKeyDown(KEY_D) then movement = movement + state.freeCamAng:Right() end
        if input.IsKeyDown(KEY_A) then movement = movement - state.freeCamAng:Right() end
        if input.IsKeyDown(KEY_E) then movement = movement + vector_up end
        if input.IsKeyDown(KEY_Q) then movement = movement - vector_up end
        if movement:LengthSqr() > 0 then state.freeCamPos = state.freeCamPos + movement:GetNormalized() * amount end
    end)

    hook.Add("InputMouseApply", "blast_stalker_debug_camera_mouse", function(_, mouseX, mouseY)
        local state = cameraBoneDebug
        if not state then return end
        if not state.victimPOV and isangle(state.freeCamAng) then
            local yawScale = GetConVar("m_yaw") and GetConVar("m_yaw"):GetFloat() or 0.022
            local pitchScale = GetConVar("m_pitch") and GetConVar("m_pitch"):GetFloat() or 0.022
            state.freeCamAng.p = math.Clamp(state.freeCamAng.p + mouseY * pitchScale, -89, 89)
            state.freeCamAng.y = math.NormalizeAngle(state.freeCamAng.y - mouseX * yawScale)
            state.freeCamAng.r = 0
        end
        return true
    end)

    hook.Add("CreateMove", "blast_stalker_debug_camera_lock_player_angles", function(command)
        local state = cameraBoneDebug
        if not state then return end
        if not isangle(state.lockedPlayerAng) then
            local current = command:GetViewAngles()
            state.lockedPlayerAng = Angle(current.p, current.y, current.r)
        end
        command:SetViewAngles(state.lockedPlayerAng)
    end)

    hook.Add("SpawnMenuOpen", "blast_stalker_debug_camera_block_spawnmenu", function()
        if cameraBoneDebug then return false end
    end)

    hook.Add("PostDrawTranslucentRenderables", "blast_stalker_debug_camera_bone_draw", function(_, drawingSkybox)
        if drawingSkybox then return end
        local state, model, transform = activeCameraBoneDebug()
        if not state then return end
        drawCameraDebugVictim(state, model)
        if not transform then return end

        local scale = math.max(CFG.model_scale, 0.1)
        local axisLength = 28 * scale
        local directionLength = 220 * scale
        local pos, ang = transform.viewPos, transform.viewAng
        local forward, right, up = ang:Forward(), ang:Right(), ang:Up()
        local tip = pos + forward * directionLength

        cam.IgnoreZ(true)
        if isvector(transform.bonePos) and isangle(transform.boneAng) then
            local boneForward = transform.boneAng:Forward()
            local boneRight = transform.boneAng:Right()
            local boneUp = transform.boneAng:Up()
            render.DrawWireframeSphere(transform.bonePos, 4 * scale, 8, 8, Color(255, 255, 255), true)
            render.DrawLine(transform.bonePos, transform.bonePos + boneForward * axisLength, Color(255, 70, 70), true)
            render.DrawLine(transform.bonePos, transform.bonePos + boneRight * axisLength, Color(70, 255, 90), true)
            render.DrawLine(transform.bonePos, transform.bonePos + boneUp * axisLength, Color(80, 145, 255), true)
        end
        if isvector(transform.attachmentPos) then
            render.DrawWireframeSphere(transform.attachmentPos, 6 * scale, 8, 8, Color(255, 220, 40), true)
            if isvector(transform.bonePos) then
                render.DrawLine(transform.bonePos, transform.attachmentPos, Color(255, 90, 220), true)
            end
        end
        render.DrawLine(pos, tip, color_white, true)
        render.DrawLine(tip, tip - forward * 18 * scale + right * 9 * scale, color_white, true)
        render.DrawLine(tip, tip - forward * 18 * scale - right * 9 * scale, color_white, true)
        render.DrawLine(tip, tip - forward * 18 * scale + up * 9 * scale, color_white, true)
        render.DrawLine(tip, tip - forward * 18 * scale - up * 9 * scale, color_white, true)
        local oppositeBlue = -up
        local oppositeAng = oppositeBlue:Angle()
        local oppositeTip = pos + oppositeBlue * directionLength
        local orange = Color(255, 145, 35)
        render.DrawLine(pos, oppositeTip, orange, true)
        render.DrawLine(oppositeTip, oppositeTip - oppositeBlue * 18 * scale + oppositeAng:Right() * 9 * scale, orange, true)
        render.DrawLine(oppositeTip, oppositeTip - oppositeBlue * 18 * scale - oppositeAng:Right() * 9 * scale, orange, true)
        cam.IgnoreZ(false)
    end)

    hook.Add("HUDPaint", "blast_stalker_debug_camera_bone_info", function()
        local state, model, transform = activeCameraBoneDebug()
        if not state then return end
        local frame = cameraDebugCurrentFrame(state, model)
        local x, y = ScrW() * 0.5, 42
        draw.SimpleText("TORMENTOR CAMERA DEBUG", "DermaDefaultBold", x, y, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        draw.SimpleText("Kill frame " .. frame .. "/" .. KILL_LAST_FRAME .. " | Victim frame " .. math.min(frame, VICTIM_LAST_FRAME) .. "/" .. VICTIM_LAST_FRAME, "DermaDefault", x, y + 18, Color(225, 225, 225), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        if transform then
            local p, a = transform.viewPos, transform.viewAng
            draw.SimpleText(string.format("View: %s | Pos %.1f %.1f %.1f | Ang %.1f %.1f %.1f", transform.source, p.x, p.y, p.z, a.p, a.y, a.r), "DermaDefault", x, y + 34, Color(255, 235, 120), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            draw.SimpleText("White: authored forward  |  Blue: up  |  Orange: proposed POV (-blue)  |  Yellow: attachment", "DermaDefault", x, y + 50, Color(220, 220, 220), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        else
            draw.SimpleText("The camera bone/attachment has no valid transform.", "DermaDefault", x, y + 34, Color(255, 100, 100), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        end
        if state.victimSequenceMissing then
            draw.SimpleText("Victim sequence missing on the selected player model: " .. WOS_SEQUENCE, "DermaDefaultBold", x, y + 66, Color(255, 100, 100), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        end

        local width, height = math.min(680, ScrW() - 40), 104
        local left, top = math.floor((ScrW() - width) * 0.5), ScrH() - height - 24
        draw.RoundedBox(8, left, top, width, height, Color(18, 18, 21, 235))
        surface.SetDrawColor(150, 150, 158, 255)
        surface.DrawOutlinedRect(left, top, width, height, 2)
        local status = isnumber(state.pausedFrame) and "PAUSED" or "PLAYING"
        draw.SimpleText(status, "DermaDefaultBold", left + 16, top + 10, isnumber(state.pausedFrame) and Color(255, 220, 90) or Color(130, 255, 150), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(state.victimPOV and "VICTIM POV (-BLUE)" or "FREE LOOK", "DermaDefaultBold", left + width * 0.5, top + 10, state.victimPOV and Color(255, 155, 55) or Color(170, 210, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        draw.SimpleText(string.format("%03d / %03d", frame, KILL_LAST_FRAME), "DermaDefaultBold", left + width - 16, top + 10, color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)

        local trackLeft, trackRight, trackY = left + 18, left + width - 18, top + 39
        local trackWidth = trackRight - trackLeft
        surface.SetDrawColor(62, 62, 68, 255)
        surface.DrawRect(trackLeft, trackY, trackWidth, 8)
        surface.SetDrawColor(190, 190, 198, 255)
        surface.DrawRect(trackLeft, trackY, math.floor(trackWidth * frame / KILL_LAST_FRAME), 8)
        local impactX = trackLeft + trackWidth * CFG.execution_impact_frame / KILL_LAST_FRAME
        surface.SetDrawColor(255, 90, 90, 255)
        surface.DrawRect(math.floor(impactX) - 1, trackY - 4, 3, 16)
        local cursorX = trackLeft + trackWidth * frame / KILL_LAST_FRAME
        surface.SetDrawColor(255, 255, 255, 255)
        surface.DrawRect(math.floor(cursorX) - 2, trackY - 5, 5, 18)

        draw.SimpleText("SPACE Play/Pause    LEFT/RIGHT +/-1    SHIFT + LEFT/RIGHT +/-10    HOME/END", "DermaDefault", left + width * 0.5, top + 58, Color(230, 230, 234), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        draw.SimpleText("B Free Look/Victim POV    Mouse + WASD    Q/E Down/Up    BACKSPACE Exit", "DermaDefault", left + width * 0.5, top + 76, Color(190, 190, 198), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end)

    hook.Add("InitPostEntity", "blast_stalker_request_config", function()
        net.Start(NET_SAVE)
        net.WriteBool(false)
        net.WriteString("")
        net.SendToServer()
    end)

    local function applyClientNaturalRagdollPose(rag, pose)
        if not IsValid(rag) or not istable(pose) or not istable(pose.bones) then return false end
        if rag.stalkerClientExecutionPoseApplied then return true end
        local positioned = {}
        for index, transform in pairs(pose.bones) do
            local boneName = EXEC_RAGDOLL_BONES[index]
            local bone = boneName and rag:LookupBone(boneName) or nil
            local physBone = bone and rag:TranslateBoneToPhysBone(bone) or -1
            local phys = physBone >= 0 and rag:GetPhysicsObjectNum(physBone) or nil
            if not IsValid(phys) or positioned[physBone] or not isvector(transform.pos) or not isangle(transform.ang) then continue end
            positioned[physBone] = true
            phys:EnableMotion(false)
            phys:SetPos(transform.pos, true)
            phys:SetAngles(transform.ang)
            phys:SetVelocity(vector_origin)
            phys:AddAngleVelocity(-phys:GetAngleVelocity())
        end
        if next(positioned) == nil then return false end
        for physBone in pairs(positioned) do
            local phys = rag:GetPhysicsObjectNum(physBone)
            if IsValid(phys) then phys:EnableMotion(true) phys:Wake() end
        end
        rag.stalkerClientExecutionPoseApplied = true
        if rag.InvalidateBoneCache then rag:InvalidateBoneCache() end
        if pose.debug then print("[TormentorExecution] client natural ragdoll aligned", rag:GetClass(), rag:EntIndex(), "physics bones", table.Count(positioned)) end
        return true
    end

    local function tryPendingNaturalRagdollPose(victim, rag)
        local pose = IsValid(victim) and PENDING_RAGDOLL_POSES[victim] or nil
        if not pose or pose.expiresAt < CurTime() then return false end
        local recent = RECENT_CLIENT_RAGDOLLS[victim]
        if not IsValid(rag) and recent and recent.expiresAt >= CurTime() then rag = recent.rag end
        if not IsValid(rag) and victim.GetRagdollEntity then rag = victim:GetRagdollEntity() end
        if IsValid(rag) and pose.bones[1] then
            local expected = pose.bones[1].pos
            if rag:GetModel() ~= victim:GetModel() or rag:WorldSpaceCenter():DistToSqr(expected) > 600 * 600 then rag = nil end
        end
        if not IsValid(rag) and pose.bones[1] then
            local expected = pose.bones[1].pos
            local bestDistance = math.huge
            for _, className in ipairs({"prop_ragdoll", "hl2mp_ragdoll"}) do
                for _, candidate in ipairs(ents.FindByClass(className)) do
                    if candidate.stalkerClientExecutionPoseApplied or candidate:GetModel() ~= victim:GetModel() then continue end
                    local distance = candidate:WorldSpaceCenter():DistToSqr(expected)
                    if distance < bestDistance and distance <= 600 * 600 then rag, bestDistance = candidate, distance end
                end
            end
        end
        if not applyClientNaturalRagdollPose(rag, pose) then return false end
        PENDING_RAGDOLL_POSES[victim] = nil
        RECENT_CLIENT_RAGDOLLS[victim] = nil
        return true
    end

    net.Receive(NET_EXEC_RAGDOLL_APPLY, function()
        local victim = net.ReadEntity()
        local debugEnabled = net.ReadBool()
        local bones = {}
        for index = 1, #EXEC_RAGDOLL_BONES do
            if net.ReadBool() then bones[index] = {pos = net.ReadVector(), ang = net.ReadAngle()} end
        end
        if not IsValid(victim) or not victim:IsPlayer() or not bones[1] then return end
        PENDING_RAGDOLL_POSES[victim] = {bones = bones, expiresAt = CurTime() + 1.5, debug = debugEnabled}
        for _, delay in ipairs({0, 0.03, 0.1, 0.2, 0.4}) do
            timer.Simple(delay, function() if IsValid(victim) then tryPendingNaturalRagdollPose(victim) end end)
        end
    end)

    hook.Add("CreateClientsideRagdoll", "blast_stalker_align_clientside_execution_ragdoll", function(source, rag)
        if not IsValid(source) or not source:IsPlayer() or not IsValid(rag) then return end
        RECENT_CLIENT_RAGDOLLS[source] = {rag = rag, expiresAt = CurTime() + 1.5}
        if not PENDING_RAGDOLL_POSES[source] then return end
        timer.Simple(0, function() if IsValid(source) then tryPendingNaturalRagdollPose(source, rag) end end)
    end)

    hook.Add("NetworkEntityCreated", "blast_stalker_align_networked_execution_ragdoll", function(entity)
        if not IsValid(entity) or (entity:GetClass() ~= "prop_ragdoll" and entity:GetClass() ~= "hl2mp_ragdoll") then return end
        timer.Simple(0, function()
            if not IsValid(entity) then return end
            for victim in pairs(PENDING_RAGDOLL_POSES) do if IsValid(victim) then tryPendingNaturalRagdollPose(victim, entity) end end
        end)
    end)

    net.Receive(NET_EXEC, function()
        local ent = net.ReadEntity()
        local victim = net.ReadEntity()
        local attackerPos = net.ReadVector()
        local attackerAng = net.ReadAngle()
        local victimPos = net.ReadVector()
        local victimAng = net.ReadAngle()
        local startedAt = net.ReadFloat()
        local impactAt = net.ReadFloat()
        local endsAt = net.ReadFloat()
        if not IsValid(ent) or not IsValid(victim) then return end
        EXECUTIONS[victim] = {
            ent = ent,
            victim = victim,
            attackerPos = attackerPos,
            attackerAng = attackerAng,
            victimPos = victimPos,
            victimAng = victimAng,
            startedAt = startedAt,
            impactAt = impactAt,
            endsAt = endsAt,
        }
    end)

    local function executionFor(victim)
        local state = EXECUTIONS[victim]
        if state and (not IsValid(state.ent) or not IsValid(state.victim) or state.endsAt <= CurTime()) then
            EXECUTIONS[victim] = nil
            state = nil
        end
        if state then return state end
        if not IsValid(victim) or victim:GetNWFloat(EXEC_UNTIL_NW, 0) <= CurTime() then return nil end
        local attacker = victim:GetNWEntity(EXEC_VIEWER_NW)
        local ent = mapped(attacker)
        if not isStalker(ent) then return nil end
        return {
            ent = ent,
            victim = victim,
            attackerPos = ent:GetNWVector(EXEC_ATTACKER_POS_NW, ent:GetPos()),
            attackerAng = ent:GetNWAngle(EXEC_ATTACKER_ANG_NW, ent:GetAngles()),
            victimPos = victim:GetNWVector(EXEC_LOCK_POS_NW, victim:GetPos()),
            victimAng = victim:GetNWAngle(EXEC_LOCK_ANG_NW, victim:GetAngles()),
            startedAt = victim:GetNW2Float(EXEC_START_NW, CurTime()),
            impactAt = victim:GetNW2Float(EXEC_START_NW, CurTime()) + impactTime(),
            endsAt = victim:GetNWFloat(EXEC_UNTIL_NW, 0),
        }
    end

    local function copyAppearance(source, target)
        if not IsValid(source) or not IsValid(target) then return end
        if target:GetModel() ~= source:GetModel() then target:SetModel(source:GetModel()) end
        target:SetSkin(source:GetSkin() or 0)
        target:SetColor(source:GetColor())
        target:SetMaterial(source:GetMaterial() or "")
        target:SetModelScale(source:GetModelScale() or 1, 0)
        for index = 0, math.max((source:GetNumBodyGroups() or 0) - 1, 0) do target:SetBodygroup(index, source:GetBodygroup(index)) end
        if source.GetSubMaterial and target.SetSubMaterial and target.GetNumSubMaterials then
            for index = 0, math.max((target:GetNumSubMaterials() or 0) - 1, 0) do target:SetSubMaterial(index, source:GetSubMaterial(index) or "") end
        end
        target.stalkerPlayerColor = source.GetPlayerColor and source:GetPlayerColor() or Vector(1, 1, 1)
        target.GetPlayerColor = function(self) return self.stalkerPlayerColor or Vector(1, 1, 1) end
    end

    local function removeGhost(victim)
        local ghost = GHOSTS[victim]
        if IsValid(ghost) then ghost:Remove() end
        GHOSTS[victim] = nil
    end

    local function getGhost(victim)
        local ghost = GHOSTS[victim]
        if IsValid(ghost) then return ghost end
        ghost = ClientsideModel(victim:GetModel(), RENDERGROUP_OPAQUE)
        if not IsValid(ghost) then return nil end
        ghost:SetNoDraw(false)
        GHOSTS[victim] = ghost
        return ghost
    end

    local function syncGhost(victim)
        local state = executionFor(victim)
        if victim == LocalPlayer() or not state or not victim:IsPlayer() or CurTime() >= state.impactAt then removeGhost(victim) return nil end
        local ghost = getGhost(victim)
        if not IsValid(ghost) then return nil end
        copyAppearance(victim, ghost)
        ghost:SetPos(state.victimPos)
        ghost:SetAngles(state.victimAng)
        local sequence = ghost:LookupSequence(WOS_SEQUENCE)
        if sequence and sequence >= 0 then
            if ghost.stalkerExecutionSequence ~= sequence then
                ghost.stalkerExecutionSequence = sequence
                ghost:ResetSequence(sequence)
                ghost:SetSequence(sequence)
                if ghost.ResetSequenceInfo then ghost:ResetSequenceInfo() end
            end
            ghost:SetCycle(math.Clamp((CurTime() - state.startedAt) / VICTIM_DURATION, 0, 0.999))
            ghost:SetPlaybackRate(1)
        end
        if ghost.InvalidateBoneCache then ghost:InvalidateBoneCache() end
        if ghost.SetupBones then ghost:SetupBones() end
        local pillUser = state.ent.GetPillUser and state.ent:GetPillUser() or nil
        local localOwnsPill = pillUser == LocalPlayer() or mapped(LocalPlayer()) == state.ent
        local timeToImpact = state.impactAt - CurTime()
        if localOwnsPill and timeToImpact > 0 and timeToImpact <= 0.32 and (state.lastPoseSyncAt or 0) <= CurTime() - 0.05 then
            local transforms, hasPelvis = {}, false
            for index, boneName in ipairs(EXEC_RAGDOLL_BONES) do
                local bone = ghost:LookupBone(boneName)
                local matrix = bone and ghost:GetBoneMatrix(bone) or nil
                if matrix then
                    transforms[index] = {pos = matrix:GetTranslation(), ang = matrix:GetAngles()}
                    if index == 1 then hasPelvis = true end
                end
            end
            if hasPelvis then
                state.lastPoseSyncAt = CurTime()
                net.Start(NET_EXEC_RAGDOLL_POSE)
                net.WriteEntity(state.ent)
                net.WriteEntity(victim)
                for index = 1, #EXEC_RAGDOLL_BONES do
                    local transform = transforms[index]
                    net.WriteBool(transform ~= nil)
                    if transform then net.WriteVector(transform.pos) net.WriteAngle(transform.ang) end
                end
                net.SendToServer()
            end
        end
        return ghost
    end

    hook.Add("CalcMainActivity", "blast_stalker_victim_activity", function(ply)
        if not ply:GetNW2Bool(EXEC_ANIM_NW, false) then return end
        local sequence = ply:LookupSequence(WOS_SEQUENCE)
        if sequence and sequence >= 0 then return -1, sequence end
    end)

    hook.Add("UpdateAnimation", "blast_stalker_victim_animation", function(ply)
        if not ply:GetNW2Bool(EXEC_ANIM_NW, false) then return end
        local sequence = ply:LookupSequence(WOS_SEQUENCE)
        if not sequence or sequence < 0 then return end
        local duration = math.max(ply:GetNW2Float(EXEC_DURATION_NW, VICTIM_DURATION), 0.01)
        ply:SetSequence(sequence)
        ply:SetCycle(math.Clamp((CurTime() - ply:GetNW2Float(EXEC_START_NW, CurTime())) / duration, 0, 0.999))
        ply:SetPlaybackRate(1)
        return true
    end)

    hook.Add("PrePlayerDraw", "blast_stalker_execution_ghost", function(ply)
        local state = executionFor(ply)
        if not state or CurTime() >= state.impactAt then return end
        if ply ~= LocalPlayer() then
            local ghost = syncGhost(ply)
            if IsValid(ghost) then ghost:DrawModel() end
        end
        return true
    end)

    hook.Add("PreDrawViewModel", "blast_stalker_hide_execution_viewmodel", function(_, ply)
        if executionFor(ply) then return true end
    end)

    local function applyAttackerRenderLocks()
        applyFirstPersonPuppetVisibility()
        for _, ent in ipairs(ents.FindByClass("pill_ent_costume")) do
            if not isStalker(ent) then continue end
            local model = puppet(ent)
            if not IsValid(model) then continue end
            if ent:GetNWFloat(EXEC_ATTACKER_UNTIL_NW, 0) > CurTime() then
                model:SetRenderOrigin(ent:GetNWVector(EXEC_ATTACKER_POS_NW, model:GetPos()))
                model:SetRenderAngles(ent:GetNWAngle(EXEC_ATTACKER_ANG_NW, model:GetAngles()))
                if model.InvalidateBoneCache then model:InvalidateBoneCache() end
                if model.SetupBones then model:SetupBones() end
            elseif ent:GetNWBool(DEBUG_CAMERA_ACTIVE_NW, false) then
                model:SetRenderOrigin(ent:GetNWVector(DEBUG_CAMERA_POS_NW, ent:GetPos()))
                model:SetRenderAngles(ent:GetNWAngle(DEBUG_CAMERA_ANG_NW, ent:GetAngles()))
                if model.InvalidateBoneCache then model:InvalidateBoneCache() end
                if model.SetupBones then model:SetupBones() end
            else
                local pillUser = ent.GetPillUser and ent:GetPillUser() or nil
                if IsValid(pillUser) then
                    model:SetRenderOrigin(pillUser:GetPos())
                    model:SetRenderAngles(Angle(0, pillUser:EyeAngles().y, 0))
                else
                    model:SetRenderOrigin(nil)
                    model:SetRenderAngles(nil)
                end
            end
        end
    end
    hook.Add("PreDrawOpaqueRenderables", "blast_stalker_attacker_render_lock", applyAttackerRenderLocks)
    hook.Add("PreDrawTranslucentRenderables", "blast_stalker_attacker_render_lock_translucent", applyAttackerRenderLocks)

    hook.Add("Think", "blast_stalker_client_execution_think", function()
        for _, ply in ipairs(player.GetAll()) do syncGhost(ply) end
        for victim in pairs(GHOSTS) do if not IsValid(victim) then removeGhost(victim) end end
    end)

    local function pulseBoostActive(ply, ent)
        if not IsValid(ply) or not ply:Alive() or not isStalker(ent) or ent:GetNWFloat(PULSE_UNTIL_NW, 0) <= CurTime()
            or ent:GetNWFloat(EXEC_ATTACKER_UNTIL_NW, 0) > CurTime() then return false end
        local target = ent:GetNWEntity(PULSE_TARGET_NW)
        return IsValid(target) and target:IsPlayer() and target:Alive()
    end

    hook.Add("Think", "blast_stalker_pulse_speed_feedback_think", function()
        local ply = LocalPlayer()
        local ent = mapped(ply)
        local desired = 0
        if pulseBoostActive(ply, ent) then
            local velocity = ply:GetVelocity()
            local horizontalSpeed = Vector(velocity.x, velocity.y, 0):Length()
            if horizontalSpeed > 8 then desired = math.Clamp(horizontalSpeed / math.max(CFG.run_speed, 1), 0.22, 1) end
        end
        local response = desired > pulseBoostVisual and 9 or 5
        pulseBoostVisual = Lerp(math.Clamp(FrameTime() * response, 0, 1), pulseBoostVisual, desired)
        if pulseBoostVisual < 0.002 and desired == 0 then pulseBoostVisual = 0 end
    end)

    local function executionCameraState(ply)
        local state = executionFor(ply)
        if state and isStalker(state.ent) then return state end
    end

    local function executionCameraFocus(ent, model)
        if model.SetupBones then model:SetupBones() end
        local chest = model:LookupBone("Chest")
        local head = model:LookupBone("Head")
        local chestMatrix = chest and model:GetBoneMatrix(chest) or nil
        local headMatrix = head and model:GetBoneMatrix(head) or nil
        local chestPos = chestMatrix and chestMatrix:GetTranslation() or nil
        local headPos = headMatrix and headMatrix:GetTranslation() or nil
        local attackerPos = ent:GetNWVector(EXEC_ATTACKER_POS_NW, model:GetPos())
        local maximumDistance = (500 * CFG.model_scale) ^ 2
        local chestValid = isvector(chestPos) and chestPos:DistToSqr(attackerPos) <= maximumDistance
        local headValid = isvector(headPos) and headPos:DistToSqr(attackerPos) <= maximumDistance
        if chestValid and headValid then
            return chestPos + (headPos - chestPos) * 0.82 + Vector(0, 0, 4 * CFG.model_scale)
        end
        if headValid then return headPos + Vector(0, 0, 4 * CFG.model_scale) end
        if chestValid then return chestPos + Vector(0, 0, 28 * CFG.model_scale) end
        return attackerPos + Vector(0, 0, 104 * CFG.model_scale)
    end

    local function safeExecutionCameraPos(ply, ent, model, focus, wanted, groundOnly)
        local filter = {ply, ent, model}
        local pos = Vector(wanted.x, wanted.y, wanted.z)
        if not groundOnly then
            local cameraTrace = util.TraceHull({
                start = focus,
                endpos = wanted,
                mins = Vector(-5, -5, -5),
                maxs = Vector(5, 5, 5),
                filter = filter,
                mask = MASK_SOLID_BRUSHONLY,
            })
            if cameraTrace.Hit then pos = cameraTrace.HitPos + cameraTrace.HitNormal * 6 end
        end
        local clearance = CFG.execution_camera_ground_clearance
        local groundTrace = util.TraceHull({
            start = pos + Vector(0, 0, clearance + 12),
            endpos = pos - Vector(0, 0, clearance + 128),
            mins = Vector(-3, -3, -3),
            maxs = Vector(3, 3, 3),
            filter = filter,
            mask = MASK_SOLID_BRUSHONLY,
        })
        if groundTrace.Hit and groundTrace.HitPos.z <= pos.z + 12 and pos.z < groundTrace.HitPos.z + clearance then
            pos = Vector(pos.x, pos.y, groundTrace.HitPos.z + clearance)
        end
        return pos
    end

    local function cameraBoneView(ply, ent, fov)
        if not CFG.use_camera_bone then return nil end
        local model = puppet(ent)
        if not IsValid(model) then return nil end
        if model.SetupBones then model:SetupBones() end
        local wanted, authoredAngles
        local attachment = model:LookupAttachment("camera")
        if attachment and attachment > 0 then
            local data = model:GetAttachment(attachment)
            if data and isvector(data.Pos) then
                wanted = data.Pos
                if isangle(data.Ang) then authoredAngles = data.Ang end
            end
        end
        if not isvector(wanted) or not isangle(authoredAngles) then
            local bone = model:LookupBone("camera")
            local matrix = bone and model:GetBoneMatrix(bone) or nil
            if matrix then
                if not isvector(wanted) then wanted = matrix:GetTranslation() end
                if not isangle(authoredAngles) then authoredAngles = matrix:GetAngles() end
            end
        end
        if not isvector(wanted) or not isangle(authoredAngles) then return nil end
        local focus = executionCameraFocus(ent, model)
        local pos = safeExecutionCameraPos(ply, ent, model, focus, wanted, true)
        return {origin = pos, angles = victimCameraAngle(authoredAngles), fov = math.min(fov, 82), drawviewer = true}
    end

    local function fallbackExecutionView(ply, ent, fov)
        local model = puppet(ent)
        if not IsValid(model) then return nil end
        local focus = executionCameraFocus(ent, model)
        local wanted = focus - model:GetForward() * 165 * CFG.model_scale + model:GetRight() * 72 * CFG.model_scale + Vector(0, 0, 42 * CFG.model_scale)
        local pos = safeExecutionCameraPos(ply, ent, model, focus, wanted)
        return {origin = pos, angles = (focus - pos):Angle(), fov = math.min(fov, 82), drawviewer = true}
    end

    local function cameraDebugFreeView(ply, origin, angles, fov)
        local state, model = activeCameraBoneDebug()
        if not state or not IsValid(model) then return nil end
        if state.victimPOV then
            local transform = cameraDebugTransform(model)
            if transform then
                local focus = executionCameraFocus(state.ent, model)
                local cameraPos = safeExecutionCameraPos(ply, state.ent, model, focus, transform.viewPos, true)
                return {
                    origin = cameraPos,
                    angles = victimCameraAngle(transform.viewAng),
                    fov = math.min(fov, 82),
                    drawviewer = true,
                }
            end
        end
        if not isvector(state.freeCamPos) or not isangle(state.freeCamAng) then
            local focus = model:WorldSpaceCenter() + Vector(0, 0, 26 * CFG.model_scale)
            state.freeCamPos = focus - angles:Forward() * 280 * CFG.model_scale + Vector(0, 0, 65 * CFG.model_scale)
            state.freeCamAng = (focus - state.freeCamPos):Angle()
        end
        return {origin = state.freeCamPos, angles = state.freeCamAng, fov = fov, drawviewer = true}
    end

    local function firstPersonCameraPosition(ply, ent, origin, angles)
        local model = puppet(ent)
        if not IsValid(model) then return origin end
        if model.SetupBones then model:SetupBones() end
        local head = model:LookupBone("Head")
        local matrix = head and model:GetBoneMatrix(head) or nil
        local headPos = matrix and matrix:GetTranslation() or nil
        local scale = CFG.model_scale
        if not isvector(headPos) or headPos:DistToSqr(ply:GetPos()) > (320 * scale) ^ 2 then
            headPos = origin
        end
        local wanted = headPos
            + angles:Forward() * firstPersonForward:GetFloat() * scale
            + angles:Right() * firstPersonRight:GetFloat() * scale
            + Vector(0, 0, firstPersonUp:GetFloat() * scale)
        local trace = util.TraceHull({
            start = origin,
            endpos = wanted,
            mins = Vector(-2, -2, -2),
            maxs = Vector(2, 2, 2),
            filter = {ply, ent, model},
            mask = MASK_SOLID_BRUSHONLY,
        })
        return trace.Hit and trace.HitPos + trace.HitNormal * 2 or wanted
    end

    local function stalkerCameraView(ply, origin, angles, fov)
        local debugView = cameraDebugFreeView(ply, origin, angles, fov)
        if debugView then return debugView end
        local execution = executionCameraState(ply)
        if execution then
            return cameraBoneView(ply, execution.ent, fov) or fallbackExecutionView(ply, execution.ent, fov)
        end

        local ent = mapped(ply)
        if not isStalker(ent) then return nil end
        local scale = CFG.model_scale
        fov = fov + pulseBoostVisual * 9
        if thirdPersonEnabled() then
            local distance = CFG.camera_distance * scale
            local focus = origin
            local wanted = focus - angles:Forward() * distance + angles:Up() * distance * 0.18
            local tr = util.TraceHull({
                start = focus,
                endpos = wanted,
                mins = Vector(-5, -5, -5),
                maxs = Vector(5, 5, 5),
                filter = {ply, ent, puppet(ent)},
                mask = MASK_VISIBLE,
            })
            local pos = tr.Hit and tr.HitPos + tr.HitNormal * 4 or wanted
            return {origin = pos, angles = angles, fov = fov, drawviewer = true}
        end

        return {
            origin = firstPersonCameraPosition(ply, ent, origin, angles),
            angles = angles,
            fov = fov,
            drawviewer = false,
            znear = 2,
        }
    end

    local function wrapBaseCalcView()
        local current = (hook.GetTable().CalcView or {})["momo_calcview"]
        local previousProxy = _G.__blastStalkerPillCalcViewProxy
        local delegate = _G.__blastStalkerPillCalcViewDelegate
        if current ~= previousProxy and isfunction(current) then delegate = current end
        if not isfunction(delegate) then delegate = _G.__blastStalkerOriginalPillCalcView end
        if not isfunction(delegate) then return end
        local proxy = function(ply, origin, angles, fov, ...)
            local view = stalkerCameraView(ply, origin, angles, fov)
            if view then return view end
            return delegate(ply, origin, angles, fov, ...)
        end
        _G.__blastStalkerPillCalcViewDelegate = delegate
        _G.__blastStalkerPillCalcViewProxy = proxy
        _G.__blastStalkerWrappedPillCalcView = true
        hook.Remove("CalcView", "momo_calcview")
        hook.Add("CalcView", "momo_calcview", proxy)
    end
    wrapBaseCalcView()
    timer.Simple(0, wrapBaseCalcView)
    hook.Add("InitPostEntity", "blast_stalker_wrap_base_calcview", wrapBaseCalcView)
    hook.Remove("CalcView", "blast_stalker_camera")

    surface.CreateFont("BlastStalkerAbilityTitle", {font = "THE BOLD FONT (FREE VERSION)", size = 31, weight = 700, extended = true})
    surface.CreateFont("BlastStalkerAbilityDesc", {font = "THE BOLD FONT (FREE VERSION)", size = 20, weight = 400, extended = true})
    surface.CreateFont("BlastStalkerCooldown", {font = "THE BOLD FONT (FREE VERSION)", size = 22, weight = 700, extended = true})
    local killMaterial = Material("blast/stalker/kill.png", "smooth mips")
    local pulseMaterial = Material("blast/stalker/pulse.png", "smooth mips")
    local sprintMaterial = Material("blast/stalker/acceleration.png", "smooth mips")
    local mouse1Material = Material("blast/stalker/mouse1.png", "smooth mips")
    local keycapMaterial = Material("blast/captainclark/keycap.png", "smooth mips")
    local pulseSilhouetteMaterial = Material("models/debug/debugwhite")
    local hudModelPanel
    local info = {open = false, down = false, progress = 0}
    local infoCards = {
        {title = "Execution", key = "M1", icon = killMaterial, iconScale = 1, description = "Tormentor's attack."},
        {title = "Torment Pulse", key = "R", icon = pulseMaterial, iconScale = 1.08, description = "Reveals every player. Lock a silhouette for a boosted speed."},
        {title = "Sprint", key = "SHIFT", icon = sprintMaterial, iconScale = 1.05, description = "Hold Shift to use Tormentor's extreme natural sprint. It has no cooldown."},
    }

    hook.Add("RenderScreenspaceEffects", "blast_stalker_pulse_speed_motion", function()
        if pulseBoostVisual <= 0.01 then return end
        DrawMotionBlur(0.045, 0.32 * pulseBoostVisual, 0.018)
    end)

    hook.Add("HUDPaint", "blast_stalker_pulse_speed_lines", function()
        local intensity = pulseBoostVisual
        if intensity <= 0.01 then return end
        local width, height = ScrW(), ScrH()
        local centerX, centerY = width * 0.5, height * 0.5
        local minimumRadius = math.min(width, height) * 0.34
        local maximumRadius = math.sqrt(width * width + height * height) * 0.56
        local travel = RealTime() * (0.7 + intensity * 1.35)
        for index = 1, 22 do
            local phase = (travel + index * 0.137) % 1
            local angle = index * 2.399963 + 0.18
            local radius = Lerp(phase, minimumRadius, maximumRadius)
            local length = (16 + 54 * intensity) * (0.55 + phase * 0.65)
            local cosine, sine = math.cos(angle), math.sin(angle)
            local startX, startY = centerX + cosine * radius, centerY + sine * radius
            local endX, endY = centerX + cosine * (radius + length), centerY + sine * (radius + length)
            local alpha = math.floor((20 + phase * 52) * intensity)
            surface.SetDrawColor(235, 235, 242, alpha)
            surface.DrawLine(startX, startY, endX, endY)
            if intensity > 0.62 then
                surface.SetDrawColor(255, 255, 255, math.floor(alpha * 0.42))
                surface.DrawLine(startX + 1, startY, endX + 1, endY)
            end
        end
    end)

    hook.Add("PostDrawTranslucentRenderables", "blast_stalker_torment_pulse", function(_, drawingSkybox)
        if drawingSkybox then return end
        local owner = LocalPlayer()
        local ent = mapped(owner)
        if not IsValid(owner) or not owner:Alive() or not isStalker(ent) or ent:GetNWFloat(PULSE_UNTIL_NW, 0) <= CurTime() then return end

        local targets = {}
        for _, target in ipairs(player.GetAll()) do
            if target == owner or not target:Alive() or target:GetObserverMode() ~= OBS_MODE_NONE
                or target:GetNWFloat(EXEC_UNTIL_NW, 0) > CurTime() then continue end

            local maximum = math.max(target:GetMaxHealth(), 1)
            local healthFraction = math.Clamp(target:Health() / maximum, 0, 1)
            local targetPill = mapped(target)
            local visual = IsValid(targetPill) and puppet(targetPill) or target
            targets[#targets + 1] = {entity = IsValid(visual) and visual or target, alpha = CFG.pulse_opacity * Lerp(healthFraction, 1, 0.82)}
        end
        if not targets[1] then return end

        cam.IgnoreZ(true)
        render.SuppressEngineLighting(true)
        render.MaterialOverride(pulseSilhouetteMaterial)
        render.SetColorModulation(1, 1, 1)
        for _, target in ipairs(targets) do
            render.SetBlend(target.alpha)
            target.entity:DrawModel()
        end
        render.SetBlend(1)
        render.SetColorModulation(1, 1, 1)
        render.MaterialOverride(nil)
        render.SuppressEngineLighting(false)
        cam.IgnoreZ(false)
    end)

    hook.Add("PreDrawHalos", "blast_stalker_torment_target_halo", function()
        local owner = LocalPlayer()
        local ent = mapped(owner)
        if not IsValid(owner) or not owner:Alive() or not isStalker(ent) or ent:GetNWFloat(PULSE_UNTIL_NW, 0) <= CurTime() then return end
        local target = ent:GetNWEntity(PULSE_TARGET_NW)
        if not IsValid(target) or not target:IsPlayer() or not target:Alive() then return end
        local targetPill = mapped(target)
        local visual = IsValid(targetPill) and puppet(targetPill) or target
        if not IsValid(visual) then visual = target end
        halo.Add({visual}, color_white, 7, 7, 4, true, true)
    end)

    local function circle(x, y, radius, color)
        local poly = {}
        for index = 0, 40 do
            local angle = math.rad(index / 40 * -360)
            poly[#poly + 1] = {x = x + math.sin(angle) * radius, y = y + math.cos(angle) * radius}
        end
        draw.NoTexture()
        surface.SetDrawColor(color)
        surface.DrawPoly(poly)
    end

    local function ensureHudModel()
        if IsValid(hudModelPanel) then return hudModelPanel end
        local panel = vgui.Create("DModelPanel")
        panel:SetModel(MODEL)
        panel:SetPaintedManually(true)
        panel:SetMouseInputEnabled(false)
        panel:SetKeyboardInputEnabled(false)
        panel:SetFOV(54)
        panel:SetCamPos(Vector(165, 42, 70))
        panel:SetLookAt(Vector(0, 0, 43))
        panel:SetAmbientLight(Color(105, 105, 110))
        panel:SetDirectionalLight(BOX_FRONT, Color(245, 245, 250))
        panel:SetDirectionalLight(BOX_RIGHT, Color(85, 85, 92))
        function panel:LayoutEntity(model)
            if not IsValid(model) then return end
            if not self.stalkerIdleSet then
                local sequence = model:LookupSequence("Idle")
                if sequence and sequence >= 0 then model:ResetSequence(sequence) model:SetCycle(0) end
                self.stalkerIdleSet = true
            end
            model:SetAngles(Angle(0, 25, 0))
            model:SetPos(Vector(0, 0, -12))
            self:RunAnimation()
        end
        hudModelPanel = panel
        return panel
    end

    local function drawHudModel(x, y, radius)
        local panel = ensureHudModel()
        if not IsValid(panel) or not IsValid(panel:GetEntity()) then return false end
        local diameter = math.ceil(radius * 2)
        panel:SetSize(diameter, diameter)
        panel:SetPos(math.floor(x - radius), math.floor(y - radius))
        render.ClearStencil()
        render.SetStencilEnable(true)
        render.SetStencilWriteMask(255)
        render.SetStencilTestMask(255)
        render.SetStencilReferenceValue(1)
        render.SetStencilCompareFunction(STENCIL_ALWAYS)
        render.SetStencilPassOperation(STENCIL_REPLACE)
        render.SetStencilFailOperation(STENCIL_KEEP)
        render.SetStencilZFailOperation(STENCIL_KEEP)
        circle(x, y, radius, color_white)
        render.SetStencilCompareFunction(STENCIL_EQUAL)
        render.SetStencilPassOperation(STENCIL_KEEP)
        circle(x, y, radius, UI_DARK)
        panel:PaintManual()
        render.SetStencilEnable(false)
        return true
    end

    local function cooldownWedge(x, y, radius, fraction)
        fraction = math.Clamp(fraction or 0, 0, 1)
        if fraction <= 0 then return end
        local segments = math.max(math.ceil(32 * fraction), 1)
        local poly = {{x = x, y = y}}
        for index = 0, segments do
            local angle = math.rad(-90 + index / segments * 360 * fraction)
            poly[#poly + 1] = {x = x + math.cos(angle) * radius, y = y + math.sin(angle) * radius}
        end
        draw.NoTexture()
        surface.SetDrawColor(5, 5, 7, 210)
        surface.DrawPoly(poly)
    end

    local function drawAbility(x, y, radius, ent, ability)
        local remaining = ability.cooldownKey and math.max(ent:GetNWFloat(ability.cooldownKey, 0) - CurTime(), 0) or 0
        local blocked = crouching(LocalPlayer()) or ent:GetNWFloat(EXEC_ATTACKER_UNTIL_NW, 0) > CurTime()
        local ready = remaining <= 0 and not blocked
        local active = ready and isfunction(ability.active) and ability.active() or false
        circle(x, y, radius, active and Color(UI_COLOR.r, UI_COLOR.g, UI_COLOR.b, 205) or Color(20, 20, 23, 245))
        local iconSize = radius * (ability.iconScale or 1.5)
        surface.SetMaterial(ability.material)
        surface.SetDrawColor(255, 255, 255, ready and 255 or 110)
        surface.DrawTexturedRect(x - iconSize * 0.5, y - iconSize * 0.5, iconSize, iconSize)
        if remaining > 0 then
            cooldownWedge(x, y, radius * 0.94, remaining / math.max(ability.cooldown(), 0.01))
            draw.SimpleText(remaining < 10 and string.format("%.1f", remaining) or string.format("%.0f", remaining), "BlastStalkerCooldown", x, y, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        elseif blocked then
            circle(x, y, radius * 0.94, Color(4, 4, 5, 150))
        end
        local border = active and color_white or (ready and UI_COLOR or Color(75, 75, 80))
        for line = 0, active and 4 or 2 do surface.DrawCircle(x, y, radius + line, border) end
    end

    local function wrapBaseHud()
        if _G.__blastStalkerWrappedPillHud then return end
        local original = (hook.GetTable().HUDPaint or {})["pk_pill_hud"]
        if not isfunction(original) then return end
        _G.__blastStalkerWrappedPillHud = true
        _G.__blastStalkerOriginalPillHud = original
        hook.Remove("HUDPaint", "pk_pill_hud")
        hook.Add("HUDPaint", "pk_pill_hud", function(...)
            if isStalker(mapped(LocalPlayer())) then return end
            return _G.__blastStalkerOriginalPillHud(...)
        end)
    end
    timer.Simple(0, wrapBaseHud)
    hook.Add("InitPostEntity", "blast_stalker_wrap_base_hud", wrapBaseHud)

    hook.Add("HUDPaint", "blast_stalker_hud", function()
        local ent = mapped(LocalPlayer())
        if not isStalker(ent) then return end
        local size = math.min(ScrW(), ScrH()) * 0.1
        local x, y = size + 12, ScrH() - size
        circle(x, y, size * 0.86, UI_DARK)
        local drewModel = drawHudModel(x, y, size * 0.82)
        for line = 0, 5 do surface.DrawCircle(x, y, size * (0.86 + line * 0.012), UI_COLOR) end
        if not drewModel then
            local iconSize = size * 1.55
            surface.SetMaterial(killMaterial)
            surface.SetDrawColor(255, 255, 255)
            surface.DrawTexturedRect(x - iconSize * 0.5, y - iconSize * 0.5, iconSize, iconSize)
        end
        local orbit = size * 1.08
        local abilities = {
            {angle = -55, material = killMaterial, cooldownKey = CD_EXEC, cooldown = function() return math.max(CFG.execution_cooldown, KILL_DURATION) end},
            {angle = -18, material = pulseMaterial, iconScale = 1.58, cooldownKey = CD_PULSE, cooldown = function() return math.max(CFG.pulse_cooldown, CFG.pulse_duration) end},
            {angle = 19, material = sprintMaterial, iconScale = 1.42, active = function() return LocalPlayer():KeyDown(IN_SPEED) end},
        }
        for _, ability in ipairs(abilities) do
            local angle = math.rad(ability.angle)
            drawAbility(x + size * 0.18 + math.cos(angle) * orbit, y + math.sin(angle) * orbit, size * 0.25, ent, ability)
        end
    end)

    local function wrapText(text, font, width)
        surface.SetFont(font)
        local lines, current = {}, ""
        for _, word in ipairs(string.Explode(" ", text)) do
            local test = current == "" and word or current .. " " .. word
            if current ~= "" and surface.GetTextSize(test) > width then lines[#lines + 1], current = current, word else current = test end
        end
        if current ~= "" then lines[#lines + 1] = current end
        return lines
    end

    local function ensureInfoPanel()
        if IsValid(info.frame) then return info.frame end
        local frame = vgui.Create("EditablePanel")
        frame:SetSize(ScrW(), ScrH())
        frame:SetVisible(false)
        frame:SetMouseInputEnabled(false)
        frame:SetKeyboardInputEnabled(false)
        function frame:Paint(w, h) draw.RoundedBox(0, 0, 0, w, h, Color(12, 12, 14, 230)) end
        local panel = vgui.Create("EditablePanel", frame)
        panel:SetMouseInputEnabled(false)
        panel:SetKeyboardInputEnabled(false)
        function panel:Paint(w, h)
            local scale = math.Clamp(math.min(ScrW() / 1920, ScrH() / 1080), 0.7, 1.35)
            local alpha = math.min(frame:GetAlpha(), info.progress * 255)
            local spacing = math.min(w * 0.29, 400 * scale)
            local firstX = w * 0.5 - spacing * (#infoCards - 1) * 0.5
            for cardIndex, card in ipairs(infoCards) do
                local x, y = firstX + (cardIndex - 1) * spacing, 105 * scale
                circle(x, y, 92 * scale, Color(48, 48, 54, alpha * 0.55))
                for radius = 92, 98 do surface.DrawCircle(x, y, radius * scale, Color(UI_COLOR.r, UI_COLOR.g, UI_COLOR.b, alpha)) end
                local iconSize = 142 * scale * card.iconScale
                surface.SetMaterial(card.icon)
                surface.SetDrawColor(255, 255, 255, alpha)
                surface.DrawTexturedRect(x - iconSize * 0.5, y - iconSize * 0.5, iconSize, iconSize)
                draw.SimpleText(card.title, "BlastStalkerAbilityTitle", x, 235 * scale, Color(205, 205, 212, alpha), TEXT_ALIGN_CENTER)
                local keyY, keySize = 275 * scale, 78 * scale
                if card.key == "M1" then
                    surface.SetMaterial(mouse1Material)
                    surface.SetDrawColor(255, 255, 255, alpha)
                    surface.DrawTexturedRect(x - keySize * 0.5, keyY, keySize, keySize)
                else
                    surface.SetMaterial(keycapMaterial)
                    surface.SetDrawColor(255, 255, 255, alpha)
                    surface.DrawTexturedRect(x - keySize * 0.5, keyY, keySize, keySize)
                    local keyFont = #card.key > 2 and "BlastStalkerAbilityDesc" or "BlastStalkerAbilityTitle"
                    draw.SimpleText(card.key, keyFont, x, keyY + keySize * 0.48, Color(25, 25, 28, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
                for lineIndex, line in ipairs(wrapText(card.description, "BlastStalkerAbilityDesc", 330 * scale)) do
                    draw.SimpleText(line, "BlastStalkerAbilityDesc", x, 380 * scale + (lineIndex - 1) * 25 * scale, Color(238, 238, 242, alpha), TEXT_ALIGN_CENTER)
                end
            end
        end
        info.frame, info.panel = frame, panel
        return frame
    end

    local function setInfo(open)
        info.open = open
        local frame = ensureInfoPanel()
        if open then
            frame:SetVisible(true)
            frame:Stop()
            frame:SetAlpha(0)
            frame:AlphaTo(255, 0.22)
        else
            frame:Stop()
            frame:AlphaTo(0, 0.18)
            timer.Simple(0.22, function() if IsValid(frame) and not info.open then frame:SetVisible(false) end end)
        end
    end

    hook.Add("Think", "blast_stalker_info_panel", function()
        local ply = LocalPlayer()
        local hasPill = IsValid(ply) and ply:Alive() and isStalker(mapped(ply))
        local pressed = hasPill and not gui.IsGameUIVisible() and not gui.IsConsoleVisible() and input.IsKeyDown(KEY_P)
        if pressed and not info.down then setInfo(not info.open) surface.PlaySound(info.open and "buttons/button15.wav" or "buttons/button19.wav") end
        info.down = pressed
        if not hasPill and info.open then setInfo(false) end
        info.progress = Lerp(math.Clamp(FrameTime() * 9, 0, 1), info.progress, info.open and 1 or 0)
        if IsValid(info.frame) then
            info.frame:SetSize(ScrW(), ScrH())
            local scale = math.Clamp(math.min(ScrW() / 1920, ScrH() / 1080), 0.7, 1.35)
            local width, height = math.floor(ScrW() * 0.72), math.max(math.floor(ScrH() * 0.48), math.Round(480 * scale))
            local x, y = math.floor((ScrW() - width) * 0.5), math.floor(ScrH() * 0.25)
            info.panel:SetSize(width, math.min(height, ScrH() - y))
            info.panel:SetPos(x, y + math.Round((1 - info.progress) * 48))
        end
    end)

    local function styleText(label)
        if not IsValid(label) then return label end
        if label.SetDark then label:SetDark(true) end
        if label.SetTextColor then label:SetTextColor(color_black) end
        return label
    end

    local function configSection(panel, title, description)
        local header = vgui.Create("DLabel")
        header:SetFont("DermaDefaultBold")
        header:SetText(title)
        header:SizeToContents()
        header:DockMargin(0, 10, 0, 2)
        styleText(header)
        panel:AddItem(header)
        if description and description ~= "" then
            local hint = panel:ControlHelp(description)
            hint:DockMargin(32, 4, 32, 8)
            styleText(hint)
        end
    end

    local function configSlider(panel, text, minValue, maxValue, decimals, value)
        local control = vgui.Create("DNumSlider")
        control:SetText(text)
        control:SetMinMax(minValue, maxValue)
        control:SetDecimals(decimals)
        control:SetValue(value)
        control:SetHeight(16)
        styleText(control.Label)
        styleText(control.TextArea)
        panel:AddItem(control)
        return control
    end

    local function configCheck(panel, text, value)
        local control = vgui.Create("DCheckBoxLabel")
        control:SetText(text)
        control:SetValue(value and 1 or 0)
        control:SizeToContents()
        styleText(control)
        panel:AddItem(control)
        return control
    end

    local function sendConfig(values)
        net.Start(NET_SAVE)
        net.WriteBool(true)
        net.WriteString(util.TableToJSON(clampConfig(values), false) or "{}")
        net.SendToServer()
    end

    hook.Add("PopulateToolMenu", "blast_stalker_config_menu", function()
        spawnmenu.AddToolCategory("Utilities", "Blastnit Pills", "Blastnit Pills")
        spawnmenu.AddToolMenuOption("Utilities", "Blastnit Pills", "BlastnitPills_Stalker", "Tormentor", "", "", function(panel)
            panel:ClearControls()
            configSection(panel, "First-Person View", "These settings affect only your view.")
            local localShowModel = configCheck(panel, "Show Tormentor Model in First Person", firstPersonShowModel:GetBool())
            localShowModel:SetConVar("blast_stalker_fp_show_model")
            local localForward = configSlider(panel, "Head Camera Forward", -60, 120, 1, firstPersonForward:GetFloat())
            localForward:SetConVar("blast_stalker_fp_forward")
            local localRight = configSlider(panel, "Head Camera Right", -80, 80, 1, firstPersonRight:GetFloat())
            localRight:SetConVar("blast_stalker_fp_right")
            local localUp = configSlider(panel, "Head Camera Up", -80, 80, 1, firstPersonUp:GetFloat())
            localUp:SetConVar("blast_stalker_fp_up")
            local resetLocal = vgui.Create("DButton")
            resetLocal:SetText("Reset Local First-Person View")
            resetLocal:SetTall(28)
            styleText(resetLocal)
            resetLocal.DoClick = function()
                RunConsoleCommand("blast_stalker_fp_show_model", "0")
                RunConsoleCommand("blast_stalker_fp_forward", "12")
                RunConsoleCommand("blast_stalker_fp_right", "0")
                RunConsoleCommand("blast_stalker_fp_up", "0")
                localShowModel:SetValue(0)
                localForward:SetValue(12)
                localRight:SetValue(0)
                localUp:SetValue(0)
            end
            panel:AddItem(resetLocal)

            local controls, sliders, checks = {}, {}, {}
            local groups = {
                {title = "Core", specs = {{"health", "Health", 1, 100000, 0}, {"model_scale", "Model Scale", 0.1, 5, 2}}},
                {title = "Movement and Camera", specs = {
                    {"walk_speed", "Walk Speed", 1, 1500, 0}, {"run_speed", "Run Speed", 1, 1800, 0},
                    {"crouched_speed", "Crouched Speed", 1, 1500, 0}, {"camera_distance", "Third-person Distance", 40, 800, 0},
                    {"camera_height", "Camera Height", -100, 300, 0},
                }, description = "Shift activates Tormentor's extreme sprint directly. Run speed is server-configurable; the authored animation currently plays at its native rate.", checks = {{"rotate_to_aim", "Rotate Tormentor Toward Aim"}}},
                {title = "M1 / Execution", description = "Kill is 497 frames at 60 FPS. The full-body victim animation is 340 frames; frame 340 is the inferred authored impact.", specs = {
                    {"execution_range", "Target Range", 32, 600, 0}, {"execution_damage", "Lethal Damage", 1, 1000000, 0},
                    {"execution_cooldown", "Cooldown", 0, 120, 2}, {"execution_impact_frame", "Impact Frame", 1, KILL_LAST_FRAME - 1, 0},
                    {"victim_forward_offset", "Victim Forward Offset", -256, 256, 1}, {"victim_yaw_offset", "Victim Yaw Offset", -180, 180, 0},
                    {"execution_ragdoll_z_offset", "Ragdoll Vertical Offset", -24, 48, 1},
                    {"execution_camera_ground_clearance", "Victim Camera Ground Clearance", 8, 96, 1},
                }, checks = {{"use_camera_bone", "Victim: Use Authored Camera Path"}, {"execution_sound", "Use Authored Kill Audio"}}},
                {title = "R / Torment Pulse", description = "Reveals living players through walls. Locking a target applies a strong white halo and movement speed with FOV, edge-line and motion-blur feedback.", specs = {
                    {"pulse_duration", "Reveal Duration", 0.5, 30, 2}, {"pulse_cooldown", "Cooldown", 0, 120, 2},
                    {"pulse_opacity", "Silhouette Opacity", 0.1, 1, 2}, {"pulse_speed_bonus", "Target Lock Speed Bonus (%)", 0, 300, 0},
                }},
                {title = "Additional Abilities", description = "No additional abilities are currently assigned."},
                {title = "Debug", description = "Prints shared transforms, captured pelvis, impact frame and natural ragdoll alignment retries.", checks = {{"debug_execution", "Execution Debug Logging"}}},
            }
            for _, group in ipairs(groups) do
                configSection(panel, group.title, group.description)
                for _, spec in ipairs(group.specs or {}) do
                    sliders[#sliders + 1] = spec
                    controls[spec[1]] = configSlider(panel, spec[2], spec[3], spec[4], spec[5], CFG[spec[1]])
                end
                for _, check in ipairs(group.checks or {}) do
                    checks[#checks + 1] = check
                    controls[check[1]] = configCheck(panel, check[2], CFG[check[1]])
                end
            end
            local function collect(source)
                local values = {}
                for _, spec in ipairs(sliders) do values[spec[1]] = source and source[spec[1]] or controls[spec[1]]:GetValue() end
                for _, check in ipairs(checks) do
                    if source then
                        values[check[1]] = source[check[1]] == true
                    else
                        values[check[1]] = controls[check[1]]:GetChecked()
                    end
                end
                return values
            end
            configSection(panel, "Actions", "Admin only. Save updates active pills immediately and writes data/blastnit/stalker_config.json.")
            local save = vgui.Create("DButton")
            save:SetText("Save Config")
            save:SetTall(28)
            styleText(save)
            save.DoClick = function()
                if not LocalPlayer():IsAdmin() then notification.AddLegacy("Tormentor config requires admin access.", NOTIFY_ERROR, 4) return end
                sendConfig(collect())
            end
            panel:AddItem(save)
            local reset = vgui.Create("DButton")
            reset:SetText("Reset to Default")
            reset:SetTall(28)
            styleText(reset)
            reset.DoClick = function()
                for _, spec in ipairs(sliders) do controls[spec[1]]:SetValue(DEFAULTS[spec[1]]) end
                for _, check in ipairs(checks) do controls[check[1]]:SetValue(DEFAULTS[check[1]] and 1 or 0) end
                if LocalPlayer():IsAdmin() then sendConfig(collect(DEFAULTS)) else notification.AddLegacy("Defaults restored locally. Admin access is required to save.", NOTIFY_HINT, 4) end
            end
            panel:AddItem(reset)
        end)
    end)
end

pk_pills.packStart("Tormentor", "blast_stalker_pack", "blast/stalker/kill.png")

pk_pills.register(FORM, {
    printName = "Tormentor",
    side = "blast_stalker_pack",
    type = "ply",
    model = MODEL,
    health = CFG.health,
    modelScale = CFG.model_scale,
    moveSpeed = {walk = CFG.walk_speed, run = CFG.run_speed, ducked = CFG.crouched_speed},
    jumpPower = 0,
    movePoseMode = "xy",
    zeroMovePoseOnAnim = false,
    camera = {dist = CFG.camera_distance, offset = Vector(0, 0, CFG.camera_height)},
    hull = Vector(29, 29, 82),
    duckBy = 28,
    anims = {default = {
        idle = "Idle",
        walk = "Walk",
        run = "Run",
        crouch = "CIdle",
        crouch_walk = "CWalk",
        kill = "Kill",
    }},
    initialize = function(ply, ent)
        if not SERVER then return end
        ent:SetNWFloat(CD_EXEC, 0)
        ent:SetNWFloat(CD_PULSE, 0)
        ent:SetNWFloat(PULSE_UNTIL_NW, 0)
        ent:SetNWEntity(PULSE_TARGET_NW, NULL)
        ent:SetNWFloat(EXEC_ATTACKER_UNTIL_NW, 0)
        ent:SetNWInt(DEBUG_CAMERA_FRAME_NW, -1)
        ent:SetNWBool(DEBUG_CAMERA_ACTIVE_NW, false)
        ent:CallOnRemove("blast_stalker_execution_cleanup", function(removed)
            if stopExecution then stopExecution(removed, true) end
        end)
        applyConfig()
        ply:SetMaxHealth(CFG.health)
        ply:SetHealth(CFG.health)
    end,
    attack = {mode = "trigger", func = function(ply, ent)
        if not SERVER or executionBlocked(ply, ent) then return end
        local victim = findExecutionTarget(ply, ent)
        if IsValid(victim) and startExecution then startExecution(ply, ent, victim) end
    end},
    reload = function(ply, ent)
        startTormentPulse(ply, ent)
    end,
}, function(form)
    -- Sherlock HnS: teclas, recargas e HUD pela Abilities API; mortes pela Kill API.
    -- Os ramos de dano legado do codigo valem so para Sandbox/NPCs (sem SherlockHNS).
    form.hnsKillAPI = true
    form.hnsAbilities = {
        { id = "execute", name = "Execucao", key = IN_ATTACK, order = 1,
          OnUse = function(ply, ent)
              if executionBlocked(ply, ent) then return false end
              local victim = findExecutionTarget(ply, ent)
              if not (IsValid(victim) and startExecution(ply, ent, victim)) then return false end
          end },
        { id = "pulse", name = "Pulso", key = IN_RELOAD, order = 2,
          OnUse = function(ply, ent)
              if pulseBlocked(ply, ent) then return false end
              startTormentPulse(ply, ent)
          end },
    }
    form.attack, form.reload = nil, nil
end)

local function playerExecutionLocked(ply)
    if not IsValid(ply) then return false end
    if ply:GetNWFloat(EXEC_UNTIL_NW, 0) > CurTime() then return true end
    local ent = mapped(ply)
    return isStalker(ent) and (ent:GetNWFloat(EXEC_ATTACKER_UNTIL_NW, 0) > CurTime()
        or ent:GetNWBool(DEBUG_CAMERA_ACTIVE_NW, false))
end

-- Remove hooks left alive by older hot-reloaded speed implementations.
hook.Remove("SetupMove", "blast_stalker_predator_sprint")
hook.Remove("SetupMove", "blast_stalker_acceleration_movement")
hook.Remove("PlayerButtonDown", "blast_stalker_acceleration_key_down")
hook.Remove("PlayerButtonUp", "blast_stalker_acceleration_key_up")
hook.Remove("PlayerDeath", "blast_stalker_acceleration_death_cleanup")
hook.Remove("Think", "blast_stalker_run_animation_rate")
hook.Remove("Think", "blast_stalker_acceleration_animation_rate")

-- Enhanced Parakeet normally changes from Walk to Run only after the current
-- velocity exceeds the average of both configured speeds.  Tormentor's very
-- high run speed makes that threshold far too high, so Shift must explicitly
-- request the form's existing Run sequence while the player is moving.
hook.Add("SetupMove", "blast_stalker_sprint_animation_select", function(ply, move)
    local ent = mapped(ply)
    if not isStalker(ent) or playerExecutionLocked(ply) or ply:Crouching()
        or not ply:IsOnGround() then return end
    if bit.band(move:GetButtons(), IN_SPEED) == 0 then return end
    if math.abs(move:GetForwardSpeed()) + math.abs(move:GetSideSpeed()) <= 1 then return end

    ent.tickAnim = "run"
end)

hook.Add("SetupMove", "blast_stalker_execution_movement_lock", function(ply, move)
    if not playerExecutionLocked(ply) then return end
    move:SetForwardSpeed(0)
    move:SetSideSpeed(0)
    move:SetUpSpeed(0)
    move:SetButtons(0)
    move:SetVelocity(vector_origin)
    move:SetMaxSpeed(0.1)
    move:SetMaxClientSpeed(0.1)
end)

hook.Add("SetupMove", "blast_stalker_pulse_speed_boost", function(ply, move)
    local ent = mapped(ply)
    if not isStalker(ent) or ent:GetNWFloat(PULSE_UNTIL_NW, 0) <= CurTime()
        or ent:GetNWFloat(EXEC_ATTACKER_UNTIL_NW, 0) > CurTime() then return end
    local target = ent:GetNWEntity(PULSE_TARGET_NW)
    if not IsValid(target) or not target:IsPlayer() or not target:Alive() then return end

    local multiplier = 1 + CFG.pulse_speed_bonus / 100
    if multiplier <= 1 then return end
    -- Sherlock HnS: o bonus do pulso nunca leva a velocidade acima do teto do servidor
    local ceiling = hnsSpeedCeiling()
    local maxSpeed = move:GetMaxSpeed()
    if ceiling and maxSpeed > 0 then multiplier = math.min(multiplier, math.max(ceiling / maxSpeed, 1)) end
    if multiplier <= 1 then return end
    move:SetForwardSpeed(move:GetForwardSpeed() * multiplier)
    move:SetSideSpeed(move:GetSideSpeed() * multiplier)
    move:SetMaxSpeed(move:GetMaxSpeed() * multiplier)
    move:SetMaxClientSpeed(move:GetMaxClientSpeed() * multiplier)
end)

hook.Add("Think", "blast_stalker_sprint_animation_rate", function()
    for _, ent in ipairs(ents.FindByClass("pill_ent_costume")) do
        if not isStalker(ent) then continue end
        local model = puppet(ent)
        if not IsValid(model) then continue end

        local sequenceName = string.lower(model:GetSequenceName(model:GetSequence()) or "")
        if sequenceName == "run" then
            model:SetPlaybackRate(CFG.run_anim_rate)
            ent.stalkerRunRateForced = true
        elseif ent.stalkerRunRateForced then
            model:SetPlaybackRate(1)
            ent.stalkerRunRateForced = nil
        end
    end
end)

hook.Add("StartCommand", "blast_stalker_execution_command_lock", function(ply, command)
    if not playerExecutionLocked(ply) then return end
    command:ClearMovement()
    command:SetButtons(0)
end)

hook.Add("PlayerSwitchWeapon", "blast_stalker_execution_weapon_lock", function(ply)
    if playerExecutionLocked(ply) then return true end
end)

hook.Add("PlayerUse", "blast_stalker_execution_use_lock", function(ply)
    if playerExecutionLocked(ply) then return false end
end)

hook.Add("CanPlayerSuicide", "blast_stalker_execution_suicide_lock", function(ply)
    if playerExecutionLocked(ply) then return false end
end)

hook.Add("PlayerFootstep", "blast_stalker_mute_player_steps", function(ply)
    if isStalker(mapped(ply)) then return true end
end)
