local __blastStalkerPillWrappedPillHud
local __blastStalkerPillOriginalPillHud
local __blastStalkerPillPillCalcViewProxy
local __blastStalkerPillWrappedPillCalcView
local __blastStalkerPillPillCalcViewDelegate
local __blastStalkerPillOriginalPillCalcView
AddCSLuaFile()

local FORM = "pill_blast_stalkerpill"
local MODEL = "models/blast/StalkerReal.mdl"
local WOS_MODEL = "models/player/wiltos/anim_extension_stalkerpill_unique.mdl"
local WOS_SEQUENCE = "stalkerpill_victim_kill"
local WOS_DEATH_SEQUENCE = "stalkerpill_victim_deathpose"
local DEATH_POSE_NW = "blast_stalkerpill_static_death_pose"
local DEATH_POS_NW = "blast_stalkerpill_static_death_pos"
local DEATH_ANG_NW = "blast_stalkerpill_static_death_ang"
local EXEC_GIB_NW = "blast_stalkerpill_execution_gib"
local EXEC_GIB_MODELS = {
    "models/gibs/hgibs_rib.mdl",
    "models/gibs/hgibs_scapula.mdl",
    "models/gibs/hgibs_spine.mdl",
}
local MUTE_TAPE_MODEL = "models/blast/stalkerpill/mouth_gag.mdl"
local EXECUTION_SOUND = "blast/stalkerpill/kill.wav"
local CONFIG_FILE = "blastnit/stalkerpill_config.json"
local CONFIG_VERSION = 5
-- Preview is opt-in via the admin config, with superadmin + sv_cheats checks.
local CAMERA_DEBUG_ENABLED = true
local NET_SYNC = "blast_stalkerpill_config_sync"
local NET_SAVE = "blast_stalkerpill_config_save"
local NET_CAPTURE_VISIBILITY = "blast_stalkerpill_capture_visibility"
local NET_EXEC = "blast_stalkerpill_execution_sync"
local NET_EXEC_RAGDOLL_APPLY = "blast_stalkerpill_execution_ragdoll_apply"
local NET_DEBUG_CAMERA = "blast_stalkerpill_debug_kill_camera"
local NET_DEBUG_CAMERA_CONTROL = "blast_stalkerpill_debug_kill_camera_control"
local CD_EXEC = "blast_stalkerpill_exec_cooldown"
local BUSY_NW = "blast_stalkerpill_busy_until"
local EXEC_ANIM_NW = "blast_stalkerpill_victim_anim"
local EXEC_START_NW = "blast_stalkerpill_victim_anim_start"
local EXEC_DURATION_NW = "blast_stalkerpill_victim_anim_duration"
local EXEC_VIEWER_NW = "blast_stalkerpill_exec_viewer"
local EXEC_UNTIL_NW = "blast_stalkerpill_exec_until"
local EXEC_LOCK_POS_NW = "blast_stalkerpill_exec_lock_pos"
local EXEC_LOCK_ANG_NW = "blast_stalkerpill_exec_lock_ang"
local EXEC_ATTACKER_POS_NW = "blast_stalkerpill_attacker_pos"
local EXEC_ATTACKER_ANG_NW = "blast_stalkerpill_attacker_ang"
local EXEC_ATTACKER_UNTIL_NW = "blast_stalkerpill_attacker_until"
local DEBUG_CAMERA_FRAME_NW = "blast_stalkerpill_debug_camera_frame"
local DEBUG_CAMERA_ACTIVE_NW = "blast_stalkerpill_debug_camera_active"
local DEBUG_CAMERA_POS_NW = "blast_stalkerpill_debug_camera_pos"
local DEBUG_CAMERA_ANG_NW = "blast_stalkerpill_debug_camera_ang"
local GRAB_UPPER_ANIM_SEQ_NW = "blast_stalkerpill_grab_upper_seq"
local GRAB_UPPER_ANIM_START_NW = "blast_stalkerpill_grab_upper_start"
local GRAB_UPPER_ANIM_DUR_NW = "blast_stalkerpill_grab_upper_dur"
local GRAB_UPPER_ANIM_UNTIL_NW = "blast_stalkerpill_grab_upper_until"
local GRAB_RAGDOLL_MARKER_NW = "blast_stalkerpill_grab_ragdoll"
local GRAB_RAGDOLL_SOURCE_NW = "blast_stalkerpill_grab_ragdoll_src"
local GRAB_RAGDOLL_HOLDER_NW = "blast_stalkerpill_grab_ragdoll_holder"
local GRAB_RAGDOLL_COLOR_NW = "blast_stalkerpill_grab_ragdoll_color"
local GRAB_ANCHOR_BONE = "Middle_02_L"
local KILL_LAST_FRAME = 164
local VICTIM_LAST_FRAME = 118
local ANIM_FPS = 60
local KILL_DURATION = KILL_LAST_FRAME / ANIM_FPS
local VICTIM_DURATION = VICTIM_LAST_FRAME / ANIM_FPS
local UI_COLOR = Color(240, 240, 240)
local UI_DARK = Color(22, 22, 22, 242)

local EXEC_RAGDOLL_BONES = {
    "ValveBiped.Bip01_Pelvis", "ValveBiped.Bip01_Spine2", "ValveBiped.Bip01_Spine4",
    "ValveBiped.Bip01_Head1", "ValveBiped.Bip01_R_UpperArm", "ValveBiped.Bip01_R_Forearm",
    "ValveBiped.Bip01_R_Hand", "ValveBiped.Bip01_L_UpperArm", "ValveBiped.Bip01_L_Forearm",
    "ValveBiped.Bip01_L_Hand", "ValveBiped.Bip01_R_Thigh", "ValveBiped.Bip01_R_Calf",
    "ValveBiped.Bip01_R_Foot", "ValveBiped.Bip01_L_Thigh", "ValveBiped.Bip01_L_Calf",
    "ValveBiped.Bip01_L_Foot",
}

-- Bones of the Stalker model overridden by the Grab upper-body overlay.
-- Only the two arm branches. Spine/head/root remain in the locomotion pose.
local GRAB_UPPER_BODY_BONES = {
    "Clavicle_R", "Upper_Arm_R", "Lower_Arm_R", "Hand_R",
    "Pinky_01_R", "Pinky_02_R", "Pinky_03_R", "Pinky_04_R",
    "Middle_01_R", "Middle_02_R", "Middle_03_R", "Middle_04_R",
    "Index_01_R", "Index_02_R", "Index_03_R", "Index_04_R",
    "Thumb_01_R", "Thumb_02_R", "Thumb_03_R", "Thumb_04_R",
    "Clavicle_L", "Upper_Arm_L", "Lower_Arm_L", "Hand_L",
    "Pinky_01_L", "Pinky_02_L", "Pinky_03_L", "Pinky_04_L",
    "Middle_01_L", "Middle_02_L", "Middle_03_L", "Middle_04_L",
    "Index_01_L", "Index_02_L", "Index_03_L", "Index_04_L",
    "Thumb_01_L", "Thumb_02_L", "Thumb_03_L", "Thumb_04_L",
}

local DEFAULTS = {
    config_version = CONFIG_VERSION,
    health = 2500,
    model_scale = 1,
    walk_speed = 180,
    run_speed = 280,
    walk_anim_speed = 180, run_anim_speed = 640, crouch_anim_speed = 150,
    run_anim_rate = 1,
    breathing_volume = 0.3, breathing_pause = 0.25,
    grab_range = 115, grab_cooldown = 2, carry_speed = 260,
    carry_forward = 0, carry_right = 0, carry_up = 0,
    head_grab_forward_offset = -5, head_grab_right_offset =  7, head_grab_up_offset = -5,
    held_ragdoll_follow_rate = 4,
    mute_on_grab = false, voice_cooldown = 0.3, reveal_cooldown = 0.4,
    mute_tape_scale = 0.85, mute_tape_forward = -2.25, mute_tape_right = 0, mute_tape_up = -3,
    mute_tape_pitch = 0, mute_tape_yaw = 0, mute_tape_roll = 0,
    debug_preview = false,
    crouched_speed = 55,
    camera_distance = 220,
    camera_height = 86,
    rotate_to_aim = true,
    execution_range = 155,
    execution_damage = 100000,
    execution_cooldown = 12,
    execution_impact_frame = VICTIM_LAST_FRAME,
    victim_forward_offset = 0,
    victim_yaw_offset = 0,
    execution_ragdoll_z_offset = 0,
    use_camera_bone = true,
    execution_camera_ground_clearance = 24,
    execution_sound = true,
    execution_split_pose = true,
    execution_gore = true, execution_gib_count = 6, execution_gib_lifetime = 12,
    execution_gore_lead_frames = 8,
    debug_execution = false,
}

local CFG = table.Copy(DEFAULTS)
local ACTIVE = setmetatable({}, {__mode = "k"})
local stopExecution
local startExecution
local grabTarget
local releaseVictim
local toggleVoice
local toggleReveal

for _, path in ipairs({"npc/zombie/foot1.wav", "npc/zombie/foot2.wav", "npc/zombie/claw_strike1.wav", "blast/stalkerpill/breathing.wav"}) do util.PrecacheSound(path) end

local function boolValue(value, fallback)
    if value == nil then return fallback == true end
    return value == true or value == 1 or value == "1"
end

local function clampConfig(input)
    local out = table.Copy(DEFAULTS)
    for key, value in pairs(istable(input) and input or {}) do
        if DEFAULTS[key] ~= nil and (isbool(value) or (isnumber(value) and value == value and math.abs(value) < math.huge)) then out[key] = value end
    end
    -- Old offsets positioned an entire standing player beside the Stalker.
    -- The new offsets are relative to Hand_L; migrate only the old defaults.
    if (tonumber(istable(input) and input.config_version) or 1) < 2
        and out.carry_forward == 9 and out.carry_right == 26 and out.carry_up == 14 then
        out.carry_forward, out.carry_right, out.carry_up = 0, 0, 0
    end
    if (tonumber(istable(input) and input.config_version) or 1) < 5 then
        -- Migrate the previous defaults without discarding custom speeds.
        if out.walk_speed == 95 then out.walk_speed = DEFAULTS.walk_speed end
        if out.run_speed == 360 then out.run_speed = DEFAULTS.run_speed end
    end
    out.config_version = CONFIG_VERSION
    for key, limits in pairs({grab_range={32,240}, grab_cooldown={0.6,30}, carry_speed={1,700}, carry_forward={-80,120}, carry_right={-80,80}, carry_up={-30,120}, head_grab_forward_offset={-60,60}, head_grab_right_offset={-60,60}, head_grab_up_offset={-60,60}, held_ragdoll_follow_rate={0.5,30}, voice_cooldown={0.1,5}, reveal_cooldown={0.1,5}}) do
        local value = tonumber(out[key])
        if not value or value ~= value or math.abs(value) == math.huge then value = DEFAULTS[key] end
        out[key] = math.Clamp(value, limits[1], limits[2])
    end
    out.mute_on_grab = boolValue(out.mute_on_grab, DEFAULTS.mute_on_grab)
    for key, limits in pairs({mute_tape_scale={0.1,3},mute_tape_forward={-20,20},mute_tape_right={-20,20},mute_tape_up={-20,20},mute_tape_pitch={-180,180},mute_tape_yaw={-180,180},mute_tape_roll={-180,180}}) do
        out[key] = math.Clamp(tonumber(out[key]) or DEFAULTS[key], limits[1], limits[2])
    end
    out.debug_preview = boolValue(out.debug_preview, false)
    out.health = math.Clamp(math.Round(tonumber(out.health) or DEFAULTS.health), 1, 100000)
    out.model_scale = math.Clamp(tonumber(out.model_scale) or DEFAULTS.model_scale, 0.1, 5)
    out.walk_speed = math.Clamp(tonumber(out.walk_speed) or DEFAULTS.walk_speed, 1, 1500)
    out.run_speed = math.Clamp(tonumber(out.run_speed) or DEFAULTS.run_speed, 1, 1800)
    for _, key in ipairs({"walk_anim_speed", "run_anim_speed", "crouch_anim_speed"}) do
        out[key] = math.Clamp(tonumber(out[key]) or DEFAULTS[key], 20, 2000)
    end
    -- Legacy config key; locomotion now follows actual movement / stride speed.
    out.run_anim_rate = 1
    out.breathing_volume = math.Clamp(tonumber(out.breathing_volume) or DEFAULTS.breathing_volume, 0, 1)
    out.breathing_pause = math.Clamp(tonumber(out.breathing_pause) or DEFAULTS.breathing_pause, 0, 5)
    out.crouched_speed = math.Clamp(tonumber(out.crouched_speed) or DEFAULTS.crouched_speed, 1, 1500)
    out.camera_distance = math.Clamp(tonumber(out.camera_distance) or DEFAULTS.camera_distance, 40, 800)
    out.camera_height = math.Clamp(tonumber(out.camera_height) or DEFAULTS.camera_height, -100, 300)
    out.rotate_to_aim = boolValue(out.rotate_to_aim, DEFAULTS.rotate_to_aim)
    out.execution_range = math.Clamp(tonumber(out.execution_range) or DEFAULTS.execution_range, 32, 600)
    out.execution_damage = math.Clamp(tonumber(out.execution_damage) or DEFAULTS.execution_damage, 1, 1000000)
    out.execution_cooldown = math.Clamp(tonumber(out.execution_cooldown) or DEFAULTS.execution_cooldown, 0, 120)
    -- Retain the serialized key for older configs, but the victim's final frame
    -- is now authoritative; an old saved slider value must not kill early.
    out.execution_impact_frame = VICTIM_LAST_FRAME
    out.victim_forward_offset = math.Clamp(tonumber(out.victim_forward_offset) or DEFAULTS.victim_forward_offset, -256, 256)
    out.victim_yaw_offset = math.Clamp(tonumber(out.victim_yaw_offset) or DEFAULTS.victim_yaw_offset, -180, 180)
    out.execution_ragdoll_z_offset = math.Clamp(tonumber(out.execution_ragdoll_z_offset) or DEFAULTS.execution_ragdoll_z_offset, -24, 48)
    out.use_camera_bone = boolValue(out.use_camera_bone, DEFAULTS.use_camera_bone)
    out.execution_camera_ground_clearance = math.Clamp(tonumber(out.execution_camera_ground_clearance) or DEFAULTS.execution_camera_ground_clearance, 8, 96)
    out.execution_sound = boolValue(out.execution_sound, DEFAULTS.execution_sound)
    out.execution_split_pose = boolValue(out.execution_split_pose, DEFAULTS.execution_split_pose)
    out.execution_gore = boolValue(out.execution_gore, DEFAULTS.execution_gore)
    out.execution_gib_count = math.Clamp(math.Round(tonumber(out.execution_gib_count) or DEFAULTS.execution_gib_count), 0, 12)
    out.execution_gib_lifetime = math.Clamp(tonumber(out.execution_gib_lifetime) or DEFAULTS.execution_gib_lifetime, 1, 60)
    out.execution_gore_lead_frames = math.Clamp(math.Round(tonumber(out.execution_gore_lead_frames) or DEFAULTS.execution_gore_lead_frames), 0, 60)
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

local function isStalkerPill(ent)
    return IsValid(ent) and ent.GetPillForm and ent:GetPillForm() == FORM
end

local function puppet(ent)
    if not IsValid(ent) or not ent.GetPuppet then return nil end
    local model = ent:GetPuppet()
    return IsValid(model) and model or nil
end

-- Same spectator checks as DREX, including gamemodes that leave Alive() true.
local function isSpectatorLike(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    if TEAM_SPECTATOR and ply:Team() == TEAM_SPECTATOR then return true end
    if ply:GetObserverMode() ~= OBS_MODE_NONE then return true end
    if MOVETYPE_OBSERVER and ply:GetMoveType() == MOVETYPE_OBSERVER then return true end
    if ply.Spectating == true then return true end
    return ply:GetNWBool("spectating", false) or ply:GetNWBool("Spectating", false)
end

local function targetAlive(target)
    if not IsValid(target) then return false end
    if target:IsPlayer() then return target:Alive() and not isSpectatorLike(target) and not target:InVehicle() and not IsValid(mapped(target)) end
    if target:IsNPC() or target:IsNextBot() then return target:Health() > 0 and target:LookupBone("ValveBiped.Bip01_Pelvis") ~= nil end
    return false
end

local function crouching(ply)
    return IsValid(ply) and (ply:Crouching() or ply:KeyDown(IN_DUCK))
end

local function impactTime()
    return VICTIM_DURATION
end

local function victimCameraAngle(authoredAngles)
    if not isangle(authoredAngles) then return nil end
    return (-authoredAngles:Up()):Angle()
end

local function executionBlocked(ply, ent, ignoreCooldown)
    return not IsValid(ply) or not ply:Alive() or isSpectatorLike(ply) or not isStalkerPill(ent) or crouching(ply)
        or IsValid(ply:GetNWEntity("spu_captor")) or ent:GetNWFloat("spu_grab_until") > CurTime() or ent.stalkerpillExecution ~= nil or ent:GetNWBool(DEBUG_CAMERA_ACTIVE_NW, false)
        or (not ignoreCooldown and ent:GetNWFloat(CD_EXEC, 0) > CurTime())
end

local function applyMovementSpeeds(ply, ent)
    local walk = CFG.walk_speed
    ply:SetWalkSpeed(walk)
    ply:SetRunSpeed(CFG.run_speed)
    ply:SetCrouchedWalkSpeed(math.Clamp(CFG.crouched_speed / math.max(walk, 1), 0.05, 1))
end

local function syncLocomotionRate(owner, model)
    if not IsValid(owner) or not IsValid(model) then return end
    local sequence = string.lower(model:GetSequenceName(model:GetSequence()) or "")
    local reference
    if sequence == "walk" or sequence == "carrywalk" then reference = CFG.walk_anim_speed
    elseif sequence == "sprint2legs" or sequence == "carryrun" then reference = CFG.run_anim_speed
    elseif sequence == "fourleggedwalk" then reference = CFG.crouch_anim_speed
    elseif sequence == "idle" or sequence == "fourleggedidle" then model:SetPlaybackRate(1) return
    else return end -- Never alter Grab, Kill, debug or the victim animation.
    -- Same velocity / stride-speed playback used by DREX. These in-place
    -- sequences have no compiled ground motion, so use the calibrated stride.
    -- SMD planted-foot motion at native FPS is about 180/640/150 units/s.
    -- Enhanced's xy pose mode does not calculate a playback rate for these
    -- in-place clips. Match cadence to actual horizontal travel, including
    -- carry limits, acceleration and model scale, on server and all viewers.
    local speed = math.sqrt(owner:GetVelocity():Length2DSqr())
    local scale = math.max(model:GetModelScale(), 0.1)
    model:SetPlaybackRate(math.Clamp(speed / (reference * scale), 0, 3))
end

local function applyConfig()
    if pk_pills and pk_pills.getPillTable then
        local form = pk_pills.getPillTable(FORM)
        if istable(form) then
            form.health = CFG.health
            form.modelScale = CFG.model_scale
            form.moveSpeed.walk = CFG.walk_speed
            form.moveSpeed.run = CFG.run_speed
            form.moveSpeed.ducked = CFG.crouched_speed
            form.camera.dist = CFG.camera_distance
            form.camera.offset = Vector(0, 0, CFG.camera_height)
        end
    end
    if not SERVER then return end
    for _, ent in ipairs(ents.FindByClass("pill_ent_costume")) do
        if not isStalkerPill(ent) then continue end
        ent:SetNWBool("spu_fourlegs", false) -- retire the old stance on active pills too
        local model = puppet(ent)
        if IsValid(model) then model:SetModelScale(CFG.model_scale, 0) end
        local ply = ent.GetPillUser and ent:GetPillUser() or nil
        if IsValid(ply) then
            applyMovementSpeeds(ply, ent)
            ply:SetViewOffset(Vector(0, 0, CFG.camera_height))
            ply:SetViewOffsetDucked(Vector(0, 0, CFG.camera_height - 28))
            ply:SetMaxHealth(CFG.health)
            if ply:Health() > CFG.health then ply:SetHealth(CFG.health) end
        end
    end
end

sound.Add({
    name = "DS.STALKERPILL.Execution",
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
    if targetAlive(tr.Entity) and tr.Entity ~= ply and tr.Entity:GetNWFloat(BUSY_NW, 0) <= CurTime() then return tr.Entity end

    local best, bestScore
    for _, candidate in ipairs(ents.FindInSphere(ent:WorldSpaceCenter(), range)) do
        if candidate == ply or candidate == ent or candidate == puppet(ent) or not targetAlive(candidate) then continue end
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
    if not IsValid(victim) then return end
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
    ent.stalkerpillAnimToken = (ent.stalkerpillAnimToken or 0) + 1
    if ent.PillAnim then
        ent:PillAnim("kill", true)
    else
        ent.anim = "kill"
        ent.animStart = true
        ent.animFreeze = true
    end
end

local function restoreLocomotion(ent)
    local owner = ent.GetPillUser and ent:GetPillUser()
    local moving = IsValid(owner) and owner:GetVelocity():Length2DSqr() > 16
    local running = moving and owner:KeyDown(IN_SPEED)
    local key = running and "run" or (moving and "walk" or "idle")
    if IsValid(owner) and owner:Crouching() then key = moving and "crouch_walk" or "crouch" end
    local sequences = {idle="Idle", walk="Walk", run="Sprint2legs", crouch="FourleggedIdle", crouch_walk="FourLeggedWalk"}
    ent.anim, ent.animCycle, ent.animFreeze, ent.animStart = nil, nil, nil, nil
    ent.tickAnim = key
    ent.plyFrozen = nil -- clear Enhanced's temporary attack-speed state too
    local model = puppet(ent)
    if IsValid(model) then
        local sequence = model:LookupSequence(sequences[key])
        if sequence and sequence >= 0 then model:ResetSequence(sequence) model:SetCycle(0) end
        model:SetPlaybackRate(1)
    end
    if SERVER and IsValid(owner) then applyMovementSpeeds(owner, ent) end
end

local poseProxies = setmetatable({}, {__mode = "k"})

local function getPoseProxy(owner)
    local proxy = poseProxies[owner]
    if IsValid(proxy) then return proxy end
    proxy = CLIENT and ClientsideModel(WOS_MODEL, RENDERGROUP_OTHER) or ents.Create("base_anim")
    if not IsValid(proxy) then return end
    if SERVER then
        proxy:SetModel(WOS_MODEL)
        proxy:Spawn()
        proxy:SetSolid(SOLID_NONE)
        proxy:SetMoveType(MOVETYPE_NONE)
    end
    proxy:SetNoDraw(true)
    poseProxies[owner] = proxy
    owner:CallOnRemove("StalkerPill.PoseProxy", function()
        if IsValid(proxy) then proxy:Remove() end
        poseProxies[owner] = nil
    end)
    return proxy
end

local function preparePoseProxy(owner, pos, ang, sequence, cycle)
    local proxy = getPoseProxy(owner)
    if not IsValid(proxy) then return end
    proxy:SetPos(pos)
    proxy:SetAngles(ang)
    local seq = proxy:LookupSequence(sequence)
    if not seq or seq < 0 then return end
    if proxy:GetSequence() ~= seq then proxy:ResetSequence(seq) end
    proxy:SetSequence(seq)
    proxy:SetCycle(math.Clamp(cycle, 0, 1))
    proxy:SetPlaybackRate(0)
    if proxy.InvalidateBoneCache then proxy:InvalidateBoneCache() end
    if proxy.SetupBones then proxy:SetupBones() else proxy:GetBonePosition(0) end
    return proxy
end

local function samplePose(owner, pos, ang, cycle, lift)
    local proxy = preparePoseProxy(owner, pos, ang, WOS_SEQUENCE, cycle)
    if not IsValid(proxy) then return end
    local pose = {bones = {}, entityAng = ang, expiresAt = CurTime() + 2}
    for index, name in ipairs(EXEC_RAGDOLL_BONES) do
        local bone = proxy:LookupBone(name)
        local matrix = bone and proxy:GetBoneMatrix(bone)
        local p, a
        if matrix then
            p, a = matrix:GetTranslation(), matrix:GetAngles()
        elseif bone then
            p, a = proxy:GetBonePosition(bone)
        end
        if isvector(p) and isangle(a) then
            pose.bones[index] = {pos = p + (lift or vector_origin), ang = a}
        end
    end
    if not pose.bones[1] then return end
    pose.pelvisPos = pose.bones[1].pos
    return pose
end

local function attachPose(visual, sequence, cycle, force)
    if not CLIENT or not IsValid(visual) then return end
    local native = visual:LookupSequence(sequence)
    if not force and native and native >= 0 then return end
    local proxy = preparePoseProxy(visual, visual.spuStaticPoseOrigin or visual:GetPos(),
        visual.spuStaticPoseAngles or visual:GetAngles(), sequence, cycle)
    if not IsValid(proxy) then return end
    visual.spuPoseProxy = proxy
    if visual.spuPoseCallback then return end
    visual.spuPoseCallback = visual:AddCallback("BuildBonePositions", function(ent)
        local skeleton = ent.spuPoseProxy
        if not IsValid(skeleton) then return end
        skeleton:SetupBones()
        -- Player models can have LOD0-only helper/procedural bones (Kleiner's
        -- shoulders, biceps, wrists...) absent from the animation extension.
        -- Snapshot the entire original hierarchy BEFORE writing any matrices,
        -- then carry unmatched bones along with their posed parent. Otherwise
        -- close-up skin vertices stay in the physics pose and stretch apart.
        local original, posed, parents = {}, {}, {}
        for bone = 0, ent:GetBoneCount() - 1 do
            local name = ent:GetBoneName(bone)
            if name and name ~= "__INVALIDBONE__" then
                original[bone] = ent:GetBoneMatrix(bone)
                parents[bone] = ent.GetBoneParent and ent:GetBoneParent(bone) or -1
                local sourceBone = skeleton:LookupBone(name)
                posed[bone] = sourceBone and skeleton:GetBoneMatrix(sourceBone) or nil
            end
        end
        local resolving = {}
        local function resolve(bone)
            if posed[bone] then return posed[bone] end
            local matrix = original[bone]
            if not matrix or resolving[bone] then return nil end
            resolving[bone] = true
            local parent = parents[bone]
            local oldParent = parent and original[parent]
            if oldParent then
                local newParent = resolve(parent)
                local inverse = oldParent:GetInverse()
                if newParent and inverse then matrix = newParent * inverse * matrix end
            end
            resolving[bone] = nil
            posed[bone] = matrix
            return matrix
        end
        for bone = 0, ent:GetBoneCount() - 1 do
            local transform = resolve(bone)
            if transform then ent:SetBoneMatrix(bone, transform) end
        end
    end)
end

local function removePoseProxy(owner)
    if IsValid(poseProxies[owner]) then poseProxies[owner]:Remove() end
    poseProxies[owner] = nil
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
    if not targetAlive(data.victim) then return end
    data.victim:SetPos(data.victimPos)
    data.victim:SetLocalVelocity(vector_origin)
    data.victim:SetAngles(data.victimAng)
    if data.victim:IsPlayer() then data.victim:SetEyeAngles(data.victimAng) end
end

local function executionDebugEnabled()
    local convar = GetConVar("blast_stalkerpill_debug_execution")
    return CFG.debug_execution or (convar ~= nil and convar:GetBool())
end

local function debugPrint(...)
    if not SERVER or not executionDebugEnabled() then return end
    print("[Stalker Execution]", ...)
end

-- Spino's parent-relative bone overlay, shared with the authoritative grab
-- anchor. SetBoneMatrix is client-only in practice: server physics must use
-- the composed matrices directly instead of reading an unmodified puppet hand.
local function composeGrabArms(target, source, weight)
    local matrices = {}
    for _, name in ipairs(GRAB_UPPER_BODY_BONES) do
        local bone, sourceBone = target:LookupBone(name), source:LookupBone(name)
        if not bone or not sourceBone then continue end
        local parent, sourceParent = target:GetBoneParent(bone), source:GetBoneParent(sourceBone)
        if not parent or parent < 0 or not sourceParent or sourceParent < 0 then continue end
        local current, sampled = target:GetBoneMatrix(bone), source:GetBoneMatrix(sourceBone)
        local base = matrices[parent] or target:GetBoneMatrix(parent)
        local sourceBase = source:GetBoneMatrix(sourceParent)
        if not current or not sampled or not base or not sourceBase then continue end
        local pos, ang = WorldToLocal(sampled:GetTranslation(), sampled:GetAngles(), sourceBase:GetTranslation(), sourceBase:GetAngles())
        pos, ang = LocalToWorld(pos, ang, base:GetTranslation(), base:GetAngles())
        local result = Matrix()
        result:SetTranslation(LerpVector(weight, current:GetTranslation(), pos))
        result:SetAngles(LerpAngle(weight, current:GetAngles(), ang))
        result:SetScale(current:GetScale())
        matrices[bone] = result
    end
    return matrices
end

local function removeGrabSampler(ent)
    if not ent then return end
    if IsValid(ent.stalkerGrabSampler) then ent.stalkerGrabSampler:Remove() end
    ent.stalkerGrabSampler = nil
end

local function prepareGrabSampler(ent, model)
    if not IsValid(ent:GetNWEntity("spu_victim")) or ent:GetNWFloat(EXEC_ATTACKER_UNTIL_NW, 0) > CurTime()
        or ent:GetNWBool(DEBUG_CAMERA_ACTIVE_NW, false) then return end
    local sampler = ent.stalkerGrabSampler
    if not IsValid(sampler) then
        sampler = CLIENT and ClientsideModel(model:GetModel(), RENDERGROUP_OTHER) or ents.Create("base_anim")
        if not IsValid(sampler) then return end
        if SERVER then
            sampler:SetModel(model:GetModel())
            sampler:Spawn()
            sampler:SetSolid(SOLID_NONE)
            sampler:SetMoveType(MOVETYPE_NONE)
        end
        sampler:SetNoDraw(true)
        ent.stalkerGrabSampler = sampler
        ent:CallOnRemove("StalkerPill.GrabSampler", function(removed) removeGrabSampler(removed) end)
    end
    local duration = math.max(ent:GetNWFloat(GRAB_UPPER_ANIM_DUR_NW, 32 / 60), 0.001)
    local elapsed = math.max(CurTime() - ent:GetNWFloat(GRAB_UPPER_ANIM_START_NW, CurTime()), 0)
    local holding = elapsed >= duration
    local sequence = sampler:LookupSequence(holding and "GIdle" or "Grab")
    if not sequence or sequence < 0 then return end
    if sampler:GetSequence() ~= sequence then sampler:ResetSequence(sequence) sampler:SetSequence(sequence) end
    local cycle = holding and ((elapsed - duration) / math.max(sampler:SequenceDuration(sequence), 0.001)) % 1
        or math.Clamp(elapsed / duration, 0, 0.999999)
    sampler:SetPos(model:GetPos())
    sampler:SetAngles(model:GetAngles())
    sampler:SetModelScale(model:GetModelScale(), 0)
    sampler:SetCycle(cycle)
    sampler:SetPlaybackRate(0)
    if sampler.InvalidateBoneCache then sampler:InvalidateBoneCache() end
    if sampler.SetupBones then sampler:SetupBones() else sampler:GetBonePosition(0) end
    return sampler, math.Clamp(elapsed / 0.06, 0, 1)
end

local function grabHandOffset(pos, ang, scale, heading)
    local anchor = LocalToWorld(Vector(CFG.carry_forward, CFG.carry_right, CFG.carry_up) * scale, angle_zero, pos, ang)
    -- The visible grip adjustment follows the Stalker's heading and world up,
    -- not the wrist roll, so "lower" stays lower during the running cycle.
    local yaw = Angle(0, heading.y, 0)
    return anchor + yaw:Forward() * CFG.head_grab_forward_offset * scale
        + yaw:Right() * CFG.head_grab_right_offset * scale
        + Vector(0, 0, CFG.head_grab_up_offset * scale), yaw
end

local function cameraDebugAllowed(ply)
    if not IsValid(ply) or (ply.IsPlayer and not ply:IsPlayer()) then return false, "Execution debug camera requires a player." end
    if not CAMERA_DEBUG_ENABLED or not CFG.debug_preview then return false, "Execution preview is disabled in the server config." end
    if not ply.IsSuperAdmin or not ply:IsSuperAdmin() then return false, "Execution preview requires superadmin permissions." end
    local sv_cheats = GetConVar("sv_cheats")
    if not sv_cheats or not sv_cheats:GetBool() then return false, "Execution preview requires sv_cheats 1." end
    return true
end

if SERVER then
    CreateConVar("blast_stalkerpill_debug_execution", "0", FCVAR_ARCHIVE, "Log Stalker execution poses and ragdoll alignment.")
    util.AddNetworkString(NET_SYNC)
    util.AddNetworkString(NET_SAVE)
    util.AddNetworkString(NET_EXEC)
    util.AddNetworkString(NET_EXEC_RAGDOLL_APPLY)
    util.AddNetworkString(NET_DEBUG_CAMERA)
    util.AddNetworkString(NET_DEBUG_CAMERA_CONTROL)

    local HELD = {}
    local RELEASED_MUTED = setmetatable({}, {__mode = "k"})
    local function clearReleasedMute(ply)
        RELEASED_MUTED[ply] = nil
        if IsValid(ply) then ply:SetNWBool("spu_voice_muted", false) end
    end
    util.AddNetworkString(NET_CAPTURE_VISIBILITY)
    local function syncCaptureVisibility(victim, active)
        if not IsValid(victim) then return end
        net.Start(NET_CAPTURE_VISIBILITY)
        net.WriteEntity(victim)
        net.WriteBool(active)
        net.Broadcast()
    end

    local function isHeld(ply)
        return IsValid(ply) and IsValid(ply:GetNWEntity("spu_captor"))
    end

    local function findRagdollPhysBone(ragdoll, names, fallback)
        if not IsValid(ragdoll) then return fallback end
        for _, name in ipairs(names) do
            local bone = ragdoll:LookupBone(name)
            if bone then
                local physBone = ragdoll:TranslateBoneToPhysBone(bone)
                if physBone and physBone >= 0 then return physBone end
            end
        end
        return fallback
    end

    local function copyVictimAppearance(source, target)
        if not IsValid(source) or not IsValid(target) then return end
        target:SetSkin(source:GetSkin() or 0)
        target:SetColor(source:GetColor())
        target:SetMaterial(source:GetMaterial() or "")
        local count = source.GetNumBodyGroups and source:GetNumBodyGroups() or 0
        if count > 0 and source.GetBodygroup and target.SetBodygroup then
            for index = 0, count - 1 do target:SetBodygroup(index, source:GetBodygroup(index)) end
        end
        if source.GetPlayerColor and target.SetPlayerColor then target:SetPlayerColor(source:GetPlayerColor()) end
        if source.GetModelScale and target.SetModelScale then target:SetModelScale(source:GetModelScale() or 1, 0) end
        if source.GetRenderMode and target.SetRenderMode then target:SetRenderMode(source:GetRenderMode()) end
        if source.GetRenderFX and target.SetRenderFX then target:SetRenderFX(source:GetRenderFX()) end
        local subCount = source.GetNumSubMaterials and source:GetNumSubMaterials() or 0
        if subCount > 0 and source.GetSubMaterial and target.SetSubMaterial then
            for index = 0, subCount - 1 do
                target:SetSubMaterial(index, source:GetSubMaterial(index) or "")
            end
        end
    end

    local function createPlayerRagdoll(victim, holder)
        if not SERVER or not IsValid(victim) or not victim:IsPlayer() then return nil end
        if IsValid(victim.stalkerVisualRagdoll) then return victim.stalkerVisualRagdoll end
        local ragdoll = ents.Create("prop_ragdoll")
        if not IsValid(ragdoll) then return nil end
        ragdoll:SetModel(victim:GetModel())
        ragdoll:SetPos(victim:GetPos())
        ragdoll:SetAngles(victim:GetAngles())
        ragdoll:SetNWBool(GRAB_RAGDOLL_MARKER_NW, true)
        ragdoll:SetNWEntity(GRAB_RAGDOLL_SOURCE_NW, victim)
        ragdoll:SetNWEntity(GRAB_RAGDOLL_HOLDER_NW, IsValid(holder) and holder or NULL)
        if victim.GetPlayerColor then ragdoll:SetNWVector(GRAB_RAGDOLL_COLOR_NW, victim:GetPlayerColor()) end
        ragdoll:Spawn()
        ragdoll:Activate()
        ragdoll:SetCollisionGroup(COLLISION_GROUP_WEAPON)
        copyVictimAppearance(victim, ragdoll)
        ragdoll.stalkerVictim = victim
        ragdoll.stalkerHeadPhysBone = findRagdollPhysBone(ragdoll, {"ValveBiped.Bip01_Head1", "Head"})
        local headPhys = ragdoll.stalkerHeadPhysBone and ragdoll:GetPhysicsObjectNum(ragdoll.stalkerHeadPhysBone)
        if not IsValid(headPhys) then ragdoll:Remove() return nil end
        if ragdoll.SetupBones then ragdoll:SetupBones() else ragdoll:GetBonePosition(0) end
        local headBone = ragdoll:LookupBone("ValveBiped.Bip01_Head1") or ragdoll:LookupBone("Head")
        local headMatrix = headBone and ragdoll:GetBoneMatrix(headBone)
        ragdoll.stalkerHeadLocalPos = headMatrix and WorldToLocal(headMatrix:GetTranslation(), headMatrix:GetAngles(), headPhys:GetPos(), headPhys:GetAngles()) or vector_origin
        -- Keep the physical head's upright rest orientation. The hand's animated
        -- pitch/roll must never torque the neck and fold the entire body upward.
        local heading = IsValid(holder) and holder:GetAngles() or victim:GetAngles()
        local _, headRest = WorldToLocal(vector_origin, headPhys:GetAngles(), vector_origin, Angle(0, heading.y, 0))
        ragdoll.stalkerHeadRestAngle = headRest
        for index = 0, ragdoll:GetPhysicsObjectCount() - 1 do
            local phys = ragdoll:GetPhysicsObjectNum(index)
            if IsValid(phys) then
                -- This is a SERVER prop_ragdoll: its impacts use the server's
                -- surface index. Client-only material changes cannot silence
                -- those networked physics sounds. Preserve world collisions.
                phys:SetMaterial("gmod_silent")
                phys:SetVelocity(vector_origin)
                phys:AddAngleVelocity(-phys:GetAngleVelocity())
                phys:Wake()
            end
        end
        victim.stalkerVisualRagdoll = ragdoll
        return ragdoll
    end

    local function getGrabAnchor(ent)
        local model = puppet(ent)
        if not IsValid(model) then return end
        -- Keep the server sampler at the controller's current origin/yaw too.
        local owner = ent:GetPillUser()
        if IsValid(owner) then model:SetPos(owner:GetPos()) end
        if CFG.rotate_to_aim and IsValid(owner) then model:SetAngles(Angle(0, owner:EyeAngles().y, 0)) end
        if model.InvalidateBoneCache then model:InvalidateBoneCache() end
        if model.SetupBones then model:SetupBones() else model:GetBonePosition(0) end
        local bone = model:LookupBone(GRAB_ANCHOR_BONE)
        local sampler, weight = prepareGrabSampler(ent, model)
        if not bone or not IsValid(sampler) then return end
        local matrix = composeGrabArms(model, sampler, weight)[bone]
        if not matrix then return end
        return grabHandOffset(matrix:GetTranslation(), matrix:GetAngles(), model:GetModelScale(), model:GetAngles())
    end

    local function updatePlayerRagdoll(ent, victim, ragdoll)
        if not isStalkerPill(ent) or not IsValid(victim) or not IsValid(ragdoll) then return end
        local pos, ang = getGrabAnchor(ent)
        if not isvector(pos) or not isangle(ang) then return false end
        local pinned = ragdoll.stalkerHeadPhysBone
        local headPhys = pinned and ragdoll:GetPhysicsObjectNum(pinned)
        if not IsValid(headPhys) then return false end
        local _, uprightHead = LocalToWorld(vector_origin, ragdoll.stalkerHeadRestAngle or angle_zero, vector_origin, ang)
        ang = uprightHead
        local physPos = LocalToWorld(-(ragdoll.stalkerHeadLocalPos or vector_origin), angle_zero, pos, ang)
        local justInitialized = false
        if not ragdoll.stalkerGrabInitialized then
            local headPhys = ragdoll:GetPhysicsObjectNum(pinned)
            if IsValid(headPhys) then
                local translation = physPos - headPhys:GetPos()
                for index = 0, ragdoll:GetPhysicsObjectCount() - 1 do
                    local phys = ragdoll:GetPhysicsObjectNum(index)
                    if IsValid(phys) then
                        phys:EnableMotion(false)
                        phys:SetPos(phys:GetPos() + translation)
                        phys:SetVelocity(vector_origin)
                        phys:AddAngleVelocity(-phys:GetAngleVelocity())
                    end
                end
            end
            ragdoll.stalkerGrabInitialized = true
            justInitialized = true
        end

        for index = 0, ragdoll:GetPhysicsObjectCount() - 1 do
            local phys = ragdoll:GetPhysicsObjectNum(index)
            if not IsValid(phys) then continue end
            if index == pinned then
                phys:EnableMotion(false)
                phys:SetPos(physPos, true)
                phys:SetAngles(ang)
                phys:SetVelocity(vector_origin)
                phys:AddAngleVelocity(-phys:GetAngleVelocity())
            elseif not justInitialized and not phys:IsMotionEnabled() then
                phys:EnableMotion(true)
                phys:Wake()
            end
        end
        victim:SetPos(pos)
        victim:SetNWVector("spu_carry_pos", pos)
        victim:SetNWAngle("spu_carry_ang", ang)
        return true
    end

    local function clearPosition(victim, owner, ent, candidate)
        local mins, maxs = victim:OBBMins(), victim:OBBMaxs()
        if victim:IsPlayer() then mins, maxs = victim:GetHull() end
        local tr = util.TraceHull({
            start = candidate,
            endpos = candidate,
            mins = mins,
            maxs = maxs,
            filter = {victim, owner, ent, puppet(ent)},
            mask = MASK_PLAYERSOLID
        })
        return not tr.StartSolid and not tr.AllSolid
    end

    local function releasePosition(victim, data, ent)
        local origin = IsValid(data.owner) and data.owner:GetPos() or data.lastSafe or victim:GetPos()
        local ang = IsValid(data.owner) and Angle(0, data.owner:EyeAngles().y, 0) or angle_zero
        for _, delta in ipairs({ang:Forward() * 65, -ang:Forward() * 65, ang:Right() * 65, -ang:Right() * 65, vector_origin}) do
            local pos = origin + delta + Vector(0, 0, 4)
            local mins, maxs = victim:GetHull()
            local sweep = util.TraceHull({
                start = origin + Vector(0, 0, 4),
                endpos = pos,
                mins = mins,
                maxs = maxs,
                filter = {victim, data.owner, ent, puppet(ent)},
                mask = MASK_PLAYERSOLID
            })
            if not sweep.Hit and clearPosition(victim, data.owner, ent, pos) then return pos end
        end
        return data.lastSafe or data.originalPos or origin
    end

    releaseVictim = function(ent, keepMute)
        if not SERVER then return end
        local data = HELD[ent]
        if not data then return end
        HELD[ent] = nil
        removeGrabSampler(ent)
        local victim = data.victim
        local ragdoll = data.ragdoll
        syncCaptureVisibility(victim, false)
        if IsValid(ragdoll) then
            ragdoll:Remove()
        end
        if IsValid(victim) and victim.stalkerVisualRagdoll == ragdoll then
            victim.stalkerVisualRagdoll = nil
        end
        if IsValid(ent) then
            ent:SetNWEntity("spu_victim", NULL)
            ent:SetNWBool("spu_muted", false)
            ent:SetNWFloat("spu_grab_until", 0)
            ent:SetNWFloat(GRAB_UPPER_ANIM_UNTIL_NW, 0)
            ent:SetNWString(GRAB_UPPER_ANIM_SEQ_NW, "")
            ent:SetNWEntity("spu_grab_ragdoll", NULL)
            ent.anim, ent.animFreeze, ent.tickAnim = nil, nil, nil
        end
        if IsValid(victim) then
            victim:SetNWEntity("spu_captor", NULL)
            local remainsMuted = keepMute == true and victim:Alive() and not isSpectatorLike(victim)
                and victim:GetNWBool("spu_voice_muted", false)
            victim:SetNWBool("spu_voice_muted", remainsMuted)
            RELEASED_MUTED[victim] = remainsMuted and true or nil
            if isSpectatorLike(victim) then
                victim:Freeze(false)
                removePoseProxy(victim)
                return -- Do not move a newly spectating player back into gameplay.
            end
            victim:Freeze(data.frozen or false)
            victim:SetMoveType(data.moveType or MOVETYPE_WALK)
            victim:SetCollisionGroup(data.collision or COLLISION_GROUP_PLAYER)
            victim:SetNotSolid(data.notSolid or false)
            victim:SetNoDraw(data.hidden or false)
            victim:DrawWorldModel(true)
            victim:DrawViewModel(data.viewModelVisible ~= false)
            if IsValid(data.weapon) then data.weapon:SetNoDraw(data.weaponHidden or false) end
            if victim:Alive() then
                victim:SetPos(releasePosition(victim, data, ent))
                victim:SetLocalVelocity(vector_origin)
            end
            removePoseProxy(victim)
        end
    end

    local function playGrabUpperBodyAnimation(ent, sequence, duration)
        if not SERVER or not isStalkerPill(ent) then return end
        local now = CurTime()
        duration = math.max(tonumber(duration) or 0, 0.001)
        ent:SetNWString(GRAB_UPPER_ANIM_SEQ_NW, sequence)
        ent:SetNWFloat(GRAB_UPPER_ANIM_START_NW, now)
        ent:SetNWFloat(GRAB_UPPER_ANIM_DUR_NW, duration)
        ent:SetNWFloat(GRAB_UPPER_ANIM_UNTIL_NW, now + duration)
    end

    grabTarget = function(owner, ent)
        if not SERVER or not IsValid(owner) or not owner:IsPlayer() or not owner:Alive() or not isStalkerPill(ent) then return end
        if HELD[ent] then
            if ent:GetNWFloat("spu_grab_until") <= CurTime() then releaseVictim(ent, true) end
            return
        end
        if executionBlocked(owner, ent, true) or isHeld(owner) or ent:GetNWFloat("spu_grab_cd") > CurTime() then return end
        local tr = util.TraceHull({
            start = owner:GetShootPos(),
            endpos = owner:GetShootPos() + owner:GetAimVector() * CFG.grab_range,
            mins = Vector(-18, -18, -18),
            maxs = Vector(18, 18, 18),
            filter = {owner, ent, puppet(ent)},
            mask = MASK_SHOT
        })
        local victim = tr.Entity
        if not targetAlive(victim) or not victim:IsPlayer() or victim == owner or isHeld(victim) or victim:InVehicle() or victim:IsFrozen()
            or victim:GetObserverMode() ~= OBS_MODE_NONE or IsValid(mapped(victim))
            or victim:GetNWFloat(BUSY_NW, 0) > CurTime() then return end
        local los = util.TraceLine({
            start = owner:GetShootPos(),
            endpos = victim:WorldSpaceCenter(),
            filter = {owner, ent, puppet(ent)},
            mask = MASK_SHOT
        })
        if los.Hit and los.Entity ~= victim then return end
        if victim:GetPos():DistToSqr(owner:GetPos()) > (CFG.grab_range + 32) ^ 2 then return end

        local weapon, vm = victim:GetActiveWeapon(), victim:GetViewModel()

        -- Trigger upper-body animation overlay without freezing the Stalker locomotion
        local grabDuration = 32 / 60
        local puppetModel = puppet(ent)
        if IsValid(puppetModel) then
            local seq = puppetModel:LookupSequence("Grab")
            if seq and seq >= 0 then
                local dur = puppetModel:SequenceDuration(seq)
                if dur and dur > 0 then grabDuration = dur end
            end
        end
        -- Snapshot before creating/hiding anything; creation failure leaves the
        -- living victim and the attack cooldown untouched.
        local data = {
            owner = owner,
            victim = victim,
            originalPos = victim:GetPos(),
            lastSafe = victim:GetPos(),
            moveType = victim:GetMoveType(),
            collision = victim:GetCollisionGroup(),
            notSolid = bit.band(victim:GetSolidFlags(), FSOLID_NOT_SOLID) ~= 0,
            frozen = victim:IsFrozen(),
            hidden = victim:GetNoDraw(),
            weapon = weapon,
            weaponHidden = IsValid(weapon) and weapon:GetNoDraw() or false,
            viewModelVisible = not IsValid(vm) or not vm:GetNoDraw(),
        }
        local ragdoll = createPlayerRagdoll(victim, ent)
        if not IsValid(ragdoll) then
            owner:ChatPrint("[Stalker] This player model has no usable physical head for the grab.")
            return
        end
        data.ragdoll = ragdoll
        HELD[ent] = data
        playGrabUpperBodyAnimation(ent, "Grab", grabDuration)
        victim:SetNWEntity("spu_captor", ent)
        local muted = victim:GetNWBool("spu_voice_muted", false) or CFG.mute_on_grab
        RELEASED_MUTED[victim] = nil
        victim:SetNWBool("spu_voice_muted", muted)
        ent:SetNWEntity("spu_victim", victim)
        ent:SetNWEntity("spu_grab_ragdoll", ragdoll)
        ent:SetNWBool("spu_muted", muted)
        ent:SetNWFloat("spu_grab_until", CurTime() + grabDuration)
        ent:SetNWFloat("spu_grab_cd", CurTime() + CFG.grab_cooldown)

        -- FL_FROZEN also locks the mouse. CaptureCommand/CaptureMovement and
        -- MOVETYPE_NONE already block movement/actions while leaving free look.
        victim:Freeze(false)
        victim:SetMoveType(MOVETYPE_NONE)
        victim:SetCollisionGroup(COLLISION_GROUP_IN_VEHICLE)
        victim:SetNotSolid(true)
        victim:SetNoDraw(true)
        -- Send immediately: legacy NW capture fields can arrive after the ragdoll.
        syncCaptureVisibility(victim, true)
        victim:DrawWorldModel(false)
        victim:DrawViewModel(false)
        if IsValid(weapon) then weapon:SetNoDraw(true) end
    end

    toggleVoice = function(owner, ent)
        if not SERVER or not IsValid(owner) or not owner:IsPlayer() or not owner:Alive() or not isStalkerPill(ent) or not HELD[ent]
            or ent:GetNWFloat("spu_voice_cd") > CurTime() or ent:GetNWFloat("spu_grab_until") > CurTime() then return end
        local victim = HELD[ent].victim
        if not targetAlive(victim) then releaseVictim(ent) return end
        local muted = not ent:GetNWBool("spu_muted")
        ent:SetNWBool("spu_muted", muted)
        victim:SetNWBool("spu_voice_muted", muted)
        ent:SetNWFloat("spu_voice_cd", CurTime() + CFG.voice_cooldown)
    end

    toggleReveal = function(owner, ent)
        if not SERVER or not IsValid(owner) or not owner:IsPlayer() or not owner:Alive() or not isStalkerPill(ent) or HELD[ent] or executionBlocked(owner, ent, true)
            or ent:GetNWFloat("spu_reveal_cd") > CurTime() then return end
        ent:SetNWBool("spu_reveal", not ent:GetNWBool("spu_reveal"))
        ent:SetNWFloat("spu_reveal_cd", CurTime() + CFG.reveal_cooldown)
    end

    local function sendCameraDebugState(ply, ent, frame, duration)
        if not IsValid(ply) then return end
        net.Start(NET_DEBUG_CAMERA)
        net.WriteEntity(IsValid(ent) and ent or NULL)
        net.WriteInt(frame, 11)
        net.WriteFloat(duration or 0)
        net.WriteFloat(IsValid(ent) and ent.stalkerpillCameraDebugStartedAt or 0)
        net.WriteUInt(IsValid(ent) and ent.stalkerpillCameraDebugStartFrame or 0, 9)
        net.Send(ply)
    end

    local function stopCameraDebug(ent, notifyPlayer)
        if not IsValid(ent) then return end
        local owner = ent.stalkerpillCameraDebugOwner
        ent.stalkerpillCameraDebugOwner = nil
        ent.stalkerpillCameraDebugEndsAt = nil
        ent.stalkerpillCameraDebugStartedAt = nil
        ent.stalkerpillCameraDebugStartFrame = nil
        ent.stalkerpillCameraDebugFrame = nil
        ent.stalkerpillCameraDebugPos = nil
        ent.stalkerpillCameraDebugAng = nil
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
            if owner.stalkerpillCameraDebugEnt == ent then owner.stalkerpillCameraDebugEnt = nil end
            sendCameraDebugState(owner, ent, -2, 0)
            if notifyPlayer then owner:ChatPrint("[Stalker] Camera debug stopped.") end
        end
    end

    local function pauseCameraDebug(ent, frame)
        if not IsValid(ent) or not IsValid(ent.stalkerpillCameraDebugOwner) then return end
        frame = math.Clamp(math.Round(tonumber(frame) or 0), 0, KILL_LAST_FRAME)
        ent.stalkerpillCameraDebugFrame = frame
        ent.stalkerpillCameraDebugEndsAt = nil
        ent.stalkerpillCameraDebugStartedAt = nil
        ent.stalkerpillCameraDebugStartFrame = nil
        ent:SetNWInt(DEBUG_CAMERA_FRAME_NW, frame)
        ent:SetNWBool(DEBUG_CAMERA_ACTIVE_NW, true)
        sendCameraDebugState(ent.stalkerpillCameraDebugOwner, ent, frame, 0)
    end

    local function playCameraDebug(ent, startFrame)
        if not IsValid(ent) or not IsValid(ent.stalkerpillCameraDebugOwner) then return end
        local model = puppet(ent)
        local sequence = IsValid(model) and model:LookupSequence("Kill") or -1
        if not IsValid(model) or not sequence or sequence < 0 then stopCameraDebug(ent, false) return end
        startFrame = math.Clamp(math.Round(tonumber(startFrame) or 0), 0, KILL_LAST_FRAME)
        local cycle = math.Clamp(startFrame / KILL_LAST_FRAME, 0, 0.999)
        model:ResetSequence(sequence)
        model:SetSequence(sequence)
        model:SetCycle(cycle)
        model:SetPlaybackRate(0)
        ent.anim = "kill"
        ent.animCycle = cycle
        ent.animFreeze = true
        ent.animStart = nil
        ent.stalkerpillCameraDebugFrame = nil
        ent.stalkerpillCameraDebugStartedAt = CurTime()
        ent.stalkerpillCameraDebugStartFrame = startFrame
        ent.stalkerpillCameraDebugEndsAt = CurTime() + math.max((KILL_LAST_FRAME - startFrame) / ANIM_FPS, 0.05)
        ent:SetNWInt(DEBUG_CAMERA_FRAME_NW, -1)
        ent:SetNWBool(DEBUG_CAMERA_ACTIVE_NW, true)
        sendCameraDebugState(ent.stalkerpillCameraDebugOwner, ent, -1, math.max((KILL_LAST_FRAME - startFrame) / ANIM_FPS, 0.05))
    end

    concommand.Add("blast_stalkerpill_debug_kill_camera", function(ply, _, args)
        if not IsValid(ply) then
            print("[StalkerCameraDebug] Run this command from a superadmin player's console.")
            return
        end

        local argument = string.lower(tostring(args[1] or ""))
        if argument == "stop" then
            if not ply:IsSuperAdmin() then return end
            local debugEnt = IsValid(ply.stalkerpillCameraDebugEnt) and ply.stalkerpillCameraDebugEnt or mapped(ply)
            if IsValid(debugEnt) and debugEnt.stalkerpillCameraDebugOwner == ply then
                stopCameraDebug(debugEnt, true)
            else
                ply:ChatPrint("[Stalker] No camera debug is active.")
            end
            return
        end

        local allowed, deniedReason = cameraDebugAllowed(ply)
        if not allowed then ply:ChatPrint("[Stalker] " .. deniedReason) return end

        local ent = mapped(ply)
        if not isStalkerPill(ent) then
            ply:ChatPrint("[Stalker] Equip the Stalker pill before using this command.")
            return
        end
        if IsValid(ent:GetNWEntity("spu_victim")) or ent.stalkerpillExecution or ent:GetNWFloat(EXEC_ATTACKER_UNTIL_NW, 0) > CurTime() then
            ply:ChatPrint("[Stalker] Wait for the current execution to finish.")
            return
        end

        local pausedFrame
        if argument ~= "" then
            pausedFrame = tonumber(argument)
            if not pausedFrame then
                ply:ChatPrint("[Stalker] Usage: blast_stalkerpill_debug_kill_camera [0-164|stop]")
                return
            end
            pausedFrame = math.Clamp(math.Round(pausedFrame), 0, KILL_LAST_FRAME)
        end

        local model = puppet(ent)
        local sequence = IsValid(model) and model:LookupSequence("Kill") or -1
        if not IsValid(model) or not sequence or sequence < 0 then
            ply:ChatPrint("[Stalker] The pill puppet or Kill sequence is unavailable.")
            return
        end

        if IsValid(ply.stalkerpillCameraDebugEnt) then stopCameraDebug(ply.stalkerpillCameraDebugEnt, false) end
        ent.stalkerpillCameraDebugOwner = ply
        ent.stalkerpillCameraDebugPos = ent:GetPos()
        ent.stalkerpillCameraDebugAng = Angle(0, model:GetAngles().y, 0)
        ent:SetNWVector(DEBUG_CAMERA_POS_NW, ent.stalkerpillCameraDebugPos)
        ent:SetNWAngle(DEBUG_CAMERA_ANG_NW, ent.stalkerpillCameraDebugAng)
        ent:SetNWBool(DEBUG_CAMERA_ACTIVE_NW, true)
        ply.stalkerpillCameraDebugEnt = ent
        if pausedFrame then
            pauseCameraDebug(ent, pausedFrame)
            ply:ChatPrint("[Stalker] Camera debug paused at Kill frame " .. pausedFrame .. ". Use 'blast_stalkerpill_debug_kill_camera stop' to exit.")
        else
            playCameraDebug(ent, 0)
            ply:ChatPrint("[Stalker] Kill camera debug started with a synchronized visual victim. White is view direction; RGB lines are the bone axes.")
        end
    end)

    concommand.Add("blast_stalkerpill_debug_kill_camera_stop", function(ply)
        if not IsValid(ply) or not ply:IsSuperAdmin() then return end
        local debugEnt = IsValid(ply.stalkerpillCameraDebugEnt) and ply.stalkerpillCameraDebugEnt or mapped(ply)
        if IsValid(debugEnt) and debugEnt.stalkerpillCameraDebugOwner == ply then
            stopCameraDebug(debugEnt, true)
        else
            ply:ChatPrint("[Stalker] No camera debug is active.")
        end
    end)

    hook.Add("Think", "blast_stalkerpill_debug_kill_camera_pause", function()
        for _, ent in ipairs(ents.FindByClass("pill_ent_costume")) do
            if not isStalkerPill(ent) or not IsValid(ent.stalkerpillCameraDebugOwner) then continue end
            local owner = ent.stalkerpillCameraDebugOwner
            if not cameraDebugAllowed(owner) or not owner:Alive() or mapped(owner) ~= ent or ent.stalkerpillExecution then
                stopCameraDebug(ent, false)
                continue
            end
            if isvector(ent.stalkerpillCameraDebugPos) then
                owner:SetPos(ent.stalkerpillCameraDebugPos)
                ent:SetPos(ent.stalkerpillCameraDebugPos)
            end
            if isangle(ent.stalkerpillCameraDebugAng) then
                ent:SetAngles(ent.stalkerpillCameraDebugAng)
                local fixedModel = puppet(ent)
                if IsValid(fixedModel) then fixedModel:SetAngles(ent.stalkerpillCameraDebugAng) end
            end

            local frame = ent.stalkerpillCameraDebugFrame
            if not isnumber(frame) then
                frame = math.Clamp((ent.stalkerpillCameraDebugStartFrame or 0)
                    + (CurTime() - (ent.stalkerpillCameraDebugStartedAt or CurTime())) * ANIM_FPS, 0, KILL_LAST_FRAME)
                if frame >= KILL_LAST_FRAME then pauseCameraDebug(ent, KILL_LAST_FRAME) end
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
        local ent = IsValid(ply.stalkerpillCameraDebugEnt) and ply.stalkerpillCameraDebugEnt or nil
        if not isStalkerPill(ent) or ent.stalkerpillCameraDebugOwner ~= ply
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
    resource.AddFile("models/blast/StalkerReal.vvd")
    resource.AddFile("models/blast/StalkerReal.dx80.vtx")
    resource.AddFile("models/blast/StalkerReal.dx90.vtx")
    resource.AddFile(WOS_MODEL)
    resource.AddFile("sound/" .. EXECUTION_SOUND)
    addResourceTree("materials/models/Blast/StalkerReal")
    addResourceTree("materials/blast/stalkerpill")
    addResourceTree("models/blast/stalkerpill")
    addResourceTree("materials/models/stalkerpill_gag")
    resource.AddFile("materials/pills/pill_blast_stalkerpill.png")
    if file.Exists("materials/blast/stalkerpill/keycap.png", "GAME") then resource.AddFile("materials/blast/stalkerpill/keycap.png") end
    addResourceTree("sound/blast/stalkerpill")
    util.PrecacheModel(MODEL)
    util.PrecacheModel(MUTE_TAPE_MODEL)
    util.PrecacheModel(WOS_MODEL)
    for _, path in ipairs(EXEC_GIB_MODELS) do util.PrecacheModel(path) end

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
        CFG = clampConfig(saved)
        saveConfig()
    else
        CFG = table.Copy(DEFAULTS)
        saveConfig()
    end
    timer.Simple(0, function() applyConfig() sendConfig() end)

    net.Receive(NET_SAVE, function(_, ply)
        local write = net.ReadBool()
        local raw = net.ReadString()
        if (ply.spuConfigNext or 0) > CurTime() then return end
        ply.spuConfigNext = CurTime() + 0.25
        if #raw > 12000 then return end
        if not write then sendConfig(ply) return end
        if not IsValid(ply) or not ply:IsAdmin() then return end
        CFG = clampConfig(util.JSONToTable(raw or "") or {})
        saveConfig()
        applyConfig()
        sendConfig()
    end)

    hook.Add("PlayerInitialSpawn", "blast_stalkerpill_config_initial_sync", function(ply)
        timer.Simple(1, function() if IsValid(ply) then sendConfig(ply) end end)
    end)

    local function ragdollCandidates()
        local out = ents.FindByClass("prop_ragdoll")
        table.Add(out, ents.FindByClass("hl2mp_ragdoll"))
        return out
    end

    local staticDeathRagdolls = setmetatable({}, {__mode = "k"})
    local executionGibs = setmetatable({}, {__mode = "k"})
    local gibBudget = {}
    local function clearExecutionGibs(victim)
        for _, gib in ipairs(executionGibs[victim] or {}) do if IsValid(gib) then gib:Remove() end end
        executionGibs[victim] = nil
    end
    local function burstExecutionBody(victim, attacker, ent, pose)
        if not CFG.execution_gore or not pose or not pose.staticOrigin or pose.gorePlayed then return end
        pose.gorePlayed = true
        -- Use the ORIGINAL animated waist at the burst frame. The buried spine
        -- would emit the effect underground, invisible to all viewers.
        local pelvis, chest = pose.bones[1], pose.bones[2]
        if not pelvis or not chest then return end
        local origin = (pelvis.pos + chest.pos) * 0.5 + Vector(0, 0, 6)
        local filter = {victim, attacker, ent, puppet(ent)}
        for index = 1, 8 do
            local direction = VectorRand()
            direction.z = math.abs(direction.z) + 0.35
            direction:Normalize()
            local fx = EffectData()
            fx:SetOrigin(origin + VectorRand() * 5)
            fx:SetNormal(direction)
            fx:SetColor(0)
            fx:SetScale(6)
            fx:SetFlags(3)
            util.Effect(index <= 4 and "bloodspray" or "BloodImpact", fx, true, true)
        end
        for index = 0, 4 do
            local spread = index == 0 and vector_origin or Vector(math.Rand(-28, 28), math.Rand(-28, 28), 0)
            util.Decal("Blood", origin + spread + Vector(0, 0, 24), origin + spread - Vector(0, 0, 128), filter)
        end
        clearExecutionGibs(victim)
        local pieces = {}
        executionGibs[victim], pose.gibs = pieces, pieces
        for index = 1, CFG.execution_gib_count do
            local point = origin + VectorRand() * 4 + Vector(0, 0, 5)
            local trace = util.TraceHull({start = origin, endpos = point, mins = Vector(-3, -3, -3),
                maxs = Vector(3, 3, 3), mask = MASK_SOLID_BRUSHONLY, filter = filter})
            if trace.StartSolid or trace.AllSolid then continue end
            local gib = ents.Create("prop_physics")
            if not IsValid(gib) then continue end
            gib:SetModel(EXEC_GIB_MODELS[(index - 1) % #EXEC_GIB_MODELS + 1])
            gib:SetPos(trace.Hit and trace.HitPos or point)
            gib:SetAngles(AngleRand())
            gib:SetNWBool(EXEC_GIB_NW, true)
            gib:Spawn()
            gib:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
            local phys = gib:GetPhysicsObject()
            if not IsValid(phys) then gib:Remove() continue end
            phys:SetMaterial("gmod_silent")
            phys:AddGameFlag(FVPHYSICS_NO_IMPACT_DMG)
            phys:SetVelocity(VectorRand() * 110 + Vector(0, 0, math.Rand(100, 180)))
            phys:AddAngleVelocity(VectorRand() * 240)
            phys:Wake()
            pieces[#pieces + 1] = gib
            -- Bound simultaneous debris independently of player count.
            gibBudget[#gibBudget + 1] = gib
            if #gibBudget > 48 then
                local oldest = table.remove(gibBudget, 1)
                if IsValid(oldest) then oldest:Remove() end
            end
            local corpse = staticDeathRagdolls[victim]
            if IsValid(corpse) then corpse:DeleteOnRemove(gib) end
            timer.Simple(CFG.execution_gib_lifetime, function() if IsValid(gib) then gib:Remove() end end)
        end
    end
    local function clearStaticDeathPose(victim)
        clearExecutionGibs(victim)
        if IsValid(victim) and victim.stalkerpillExecutionDeathPose then victim.stalkerpillExecutionDeathPose.cancelled = true end
        local rag = staticDeathRagdolls[victim]
        if IsValid(rag) then rag:Remove() end
        staticDeathRagdolls[victim] = nil
        if IsValid(victim) then victim.stalkerpillExecutionDeathPose = nil end
    end
    hook.Add("PlayerSpawn", "blast_stalkerpill_static_corpse_spawn", clearStaticDeathPose)
    hook.Add("PlayerDisconnected", "blast_stalkerpill_static_corpse_disconnect", clearStaticDeathPose)
    hook.Add("PostCleanupMap", "blast_stalkerpill_static_corpse_cleanup", function()
        for victim in pairs(staticDeathRagdolls) do clearStaticDeathPose(victim) end
        for victim in pairs(executionGibs) do clearExecutionGibs(victim) end
        gibBudget = {}
    end)

    local function applyDeathPoseToNaturalRagdoll(rag, pose, source)
        if not IsValid(rag) or not istable(pose) or pose.cancelled or not isvector(pose.pelvisPos) then return false end
        if pose.staticOrigin and IsValid(pose.victim) and pose.victim:IsPlayer() and pose.victim:Alive() then return false end
        if pose.staticOrigin then
            -- PartyGoer's frozen-sequence corpse, on the NATURAL ragdoll. The
            -- client samples every bone, including non-physical waist bones.
            -- NW state also covers observers joining after the impact packet.
            rag:SetNWVector(DEATH_POS_NW, pose.staticOrigin)
            rag:SetNWAngle(DEATH_ANG_NW, pose.entityAng)
            rag:SetNWBool(DEATH_POSE_NW, true)
            if IsValid(pose.victim) then staticDeathRagdolls[pose.victim] = rag end
            for _, gib in ipairs(pose.gibs or {}) do if IsValid(gib) then rag:DeleteOnRemove(gib) end end
        end
        if rag.stalkerpillExecutionPoseApplied then return true end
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
                -- hl2mp_ragdoll simulates on clients, where the pose is applied.
                if pose.staticOrigin then return true end
                return false
            end
        else
            for physBone in pairs(positioned) do
                local phys = rag:GetPhysicsObjectNum(physBone)
                if IsValid(phys) and not pose.staticOrigin then phys:EnableMotion(true) phys:Wake() end
            end
        end
        if pose.staticOrigin then
            for index = 0, rag:GetPhysicsObjectCount() - 1 do
                local phys = rag:GetPhysicsObjectNum(index)
                if IsValid(phys) then phys:EnableMotion(false) end
            end
        end
        rag.stalkerpillExecutionPoseApplied = true
        if rag.InvalidateBoneCache then rag:InvalidateBoneCache() end
        debugPrint("aligned natural ragdoll", source or "unknown", rag:GetClass(), rag:EntIndex(), "pelvis", pose.pelvisPos, "physics bones", table.Count(positioned))
        return true
    end

    hook.Add("CreateEntityRagdoll", "StalkerPill.NaturalCorpse", function(victim, rag)
        local pose = victim.stalkerpillExecutionDeathPose
        if not pose or pose.expiresAt < CurTime() then return end
        rag.spuVictim = victim
        for _, delay in ipairs({0, 0.03, 0.1, 0.3, 0.6}) do
            timer.Simple(delay, function()
                if IsValid(rag) and pose.expiresAt > CurTime() then applyDeathPoseToNaturalRagdoll(rag, pose, "CreateEntityRagdoll") end
            end)
        end
    end)

    local function scheduleNaturalRagdollAlignment(victim, pose, before)
        if not IsValid(victim) or not victim:IsPlayer() or not istable(pose) then return end
        local victimName = victim:Nick()
        local victimModel = victim:GetModel()
        for _, delay in ipairs({0, 0.03, 0.1, 0.2, 0.4, 0.8, 1.2}) do
            timer.Simple(delay, function()
                local rag = IsValid(victim) and victim.GetRagdollEntity and victim:GetRagdollEntity() or nil
                if IsValid(rag) and before and before[rag] then rag = nil end
                if not IsValid(rag) then
                    local bestDistance = math.huge
                    for _, candidate in ipairs(ragdollCandidates()) do
                        if candidate.stalkerpillExecutionPoseApplied or (before and before[candidate]) or candidate:GetModel() ~= victimModel then continue end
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
        local data = ent and (ACTIVE[ent] or ent.stalkerpillExecution) or nil
        if not data then return end
        timer.Remove(data.timer .. "_sync")
        timer.Remove(data.timer .. "_impact")
        timer.Remove(data.timer .. "_gore")
        timer.Remove(data.timer .. "_end")
        if interrupted and not data.impacted then clearExecutionGibs(data.victim) end
        ACTIVE[ent] = nil
        if ent then ent.stalkerpillExecution = nil end
        if IsValid(ent) then
            if interrupted then ent:StopSound("DS.STALKERPILL.Execution") end
            ent:SetNWFloat(EXEC_ATTACKER_UNTIL_NW, 0)
            restoreLocomotion(ent)
        end
        if IsValid(data.attacker) then
            data.attacker:Freeze(data.originalAttackerFrozen or false)
            data.attacker:SetCollisionGroup(data.originalAttackerCollision or COLLISION_GROUP_PLAYER)
        end
        if IsValid(data.victim) then
            data.victim:SetNWFloat(BUSY_NW, 0)
            data.victim:SetNWEntity(EXEC_VIEWER_NW, NULL)
            data.victim:SetNWFloat(EXEC_UNTIL_NW, 0)
            setVictimAnimation(data.victim, false)
            if isSpectatorLike(data.victim) then
                data.victim:Freeze(false)
            else
                freezeVictim(data.victim, data.originalVictimFrozen or false, data)
                data.victim:SetMoveType(data.originalVictimMoveType or (data.victim:IsPlayer() and MOVETYPE_WALK or MOVETYPE_STEP))
                data.victim:SetCollisionGroup(data.originalVictimCollision or (data.victim:IsPlayer() and COLLISION_GROUP_PLAYER or COLLISION_GROUP_NPC))
                data.victim:SetNotSolid(data.originalVictimNotSolid or false)
                if data.victim:IsPlayer() then data.victim:DrawViewModel(data.originalViewModelVisible) end
                if interrupted and not data.impacted and targetAlive(data.victim) then
                    data.victim:SetPos(data.originalVictimPos)
                    data.victim:SetAngles(data.originalVictimAng)
                    if data.victim:IsPlayer() then data.victim:SetEyeAngles(data.originalVictimAng) end
                end
                if data.victim:IsPlayer() and IsValid(data.originalWeapon) then data.originalWeapon:SetNoDraw(data.originalWeaponHidden) end
            end
        end
        if IsValid(data.victim) then removePoseProxy(data.victim) end
        debugPrint("cleanup", interrupted and "interrupted" or "complete")
    end

    startExecution = function(ply, ent, victim)
        if executionBlocked(ply, ent) or not targetAlive(victim) or victim == ply or (IsValid(victim:GetNWEntity("spu_captor")) and victim:GetNWEntity("spu_captor") ~= ent) or victim:GetNWFloat(BUSY_NW, 0) > CurTime() then return false end
        local now = CurTime()
        local yaw = victim:GetNWEntity("spu_captor") == ent and ply:EyeAngles().y or (victim:WorldSpaceCenter() - ent:WorldSpaceCenter()):Angle().y
        local attackerPos = ent:GetPos()
        local attackerAng = Angle(0, yaw, 0)
        local victimPos = attackerPos + attackerAng:Forward() * CFG.victim_forward_offset
        local victimAng = Angle(0, math.NormalizeAngle(yaw + CFG.victim_yaw_offset), 0)
        -- Kill includes an authored 300-unit approach. Reject scenes crossing walls.
        local sceneTrace = util.TraceHull({start=attackerPos+Vector(0,0,38), endpos=attackerPos-attackerAng:Forward()*310*CFG.model_scale+Vector(0,0,38),
            mins=Vector(-18,-18,-32), maxs=Vector(18,18,32), filter={ply,ent,puppet(ent),victim}, mask=MASK_SOLID_BRUSHONLY})
        if sceneTrace.Hit then ply:ChatPrint("[Stalker] Execution needs clear space behind you for the authored approach.") return false end
        releaseVictim(ent)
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
            originalAttackerFrozen = ply:IsFrozen(),
            originalVictimFrozen = victim:IsPlayer() and victim:IsFrozen() or false,
            originalVictimNotSolid = bit.band(victim:GetSolidFlags(), FSOLID_NOT_SOLID) ~= 0,
            originalWeapon = victim:IsPlayer() and victim:GetActiveWeapon() or nil,
            startedAt = now,
            impactAt = now + impactTime(),
            endsAt = now + KILL_DURATION + 0.05,
            timer = "blast_stalkerpill_exec_" .. ent:EntIndex(),
        }
        data.originalWeaponHidden = IsValid(data.originalWeapon) and data.originalWeapon:GetNoDraw() or false
        local viewModel = victim:IsPlayer() and victim:GetViewModel() or nil
        data.originalViewModelVisible = not IsValid(viewModel) or not viewModel:GetNoDraw()
        ent.stalkerpillExecution = data
        ACTIVE[ent] = data
        ent:SetNWFloat(CD_EXEC, now + math.max(CFG.execution_cooldown, KILL_DURATION))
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
        end
        do
            victim:SetNWEntity(EXEC_VIEWER_NW, ply)
            victim:SetNWFloat(EXEC_UNTIL_NW, data.endsAt)
            victim:SetNWVector(EXEC_LOCK_POS_NW, victimPos)
            victim:SetNWAngle(EXEC_LOCK_ANG_NW, victimAng)
        end
        alignExecution(ent, data)
        playKill(ent)
        setVictimAnimation(victim, true)
        if CFG.execution_sound then ent:EmitSound("DS.STALKERPILL.Execution") end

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
            if not IsValid(ent) or ent.stalkerpillExecution ~= data or not IsValid(ply) or not ply:Alive() or mapped(ply) ~= ent then
                if ent and ent.stalkerpillExecution == data then stopExecution(ent, true) end
                return
            end
            if not data.impacted and not targetAlive(victim) then stopExecution(ent, true) return end
            if not data.impacted then alignExecution(ent, data) end
            local visual = puppet(ent)
            if IsValid(visual) then
                visual:SetSequence(visual:LookupSequence("Kill"))
                visual:SetCycle(math.Clamp((CurTime()-data.startedAt)/KILL_DURATION,0,0.999))
                visual:SetPlaybackRate(0)
            end
        end)

        local goreLead = CFG.execution_gore_lead_frames
        if CFG.execution_gore and CFG.execution_split_pose and goreLead > 0 then
            timer.Create(data.timer .. "_gore", (VICTIM_LAST_FRAME - goreLead) / ANIM_FPS, 1, function()
                if not IsValid(ent) or ent.stalkerpillExecution ~= data or data.impacted
                    or (data.gorePose and data.gorePose.gorePlayed)
                    or not IsValid(ply) or not ply:Alive() or mapped(ply) ~= ent or not targetAlive(victim) then return end
                local cycle = math.Clamp((CurTime() - data.startedAt) / VICTIM_DURATION, 0, 1)
                local pose = samplePose(victim, data.victimPos, data.victimAng, cycle, Vector(0, 0, CFG.execution_ragdoll_z_offset))
                if not pose or not CFG.execution_split_pose
                    or not IsValid(preparePoseProxy(victim, data.victimPos, data.victimAng, WOS_DEATH_SEQUENCE, 0)) then return end
                pose.staticOrigin = data.victimPos
                data.gorePose = pose
                burstExecutionBody(victim, ply, ent, pose)
            end)
        end

        timer.Create(data.timer .. "_impact", impactTime(), 1, function()
            if not IsValid(ent) or ent.stalkerpillExecution ~= data or not targetAlive(victim) then return end
            data.impacted = true
            local pose
            local ragdollLift = Vector(0, 0, CFG.execution_ragdoll_z_offset)
            pose = samplePose(victim, data.victimPos, data.victimAng, 1, ragdollLift)
            if pose and CFG.execution_split_pose
                and IsValid(preparePoseProxy(victim, data.victimPos, data.victimAng, WOS_DEATH_SEQUENCE, 0)) then
                pose.staticOrigin = data.victimPos + ragdollLift
                pose.victim = victim
            end
            if not pose then
                -- Pose alignment is cosmetic; failure must never cancel lethal damage.
                debugPrint("impact: victim pose unavailable, retaining natural death pose")
            end
            if pose then
                -- Carry the earlier burst into the death pose so impact never
                -- duplicates it, and the natural corpse owns the same debris.
                if data.gorePose then
                    pose.gorePlayed, pose.gibs = data.gorePose.gorePlayed, data.gorePose.gibs
                end
                victim.stalkerpillExecutionDeathPose = pose
                victim:SetPos(pose.pelvisPos - Vector(0, 0, 36))
                victim:SetLocalVelocity(vector_origin)
            end
            data.deathPose = pose
            data.ragdollsBeforeDeath = {}
            for _, existing in ipairs(ragdollCandidates()) do data.ragdollsBeforeDeath[existing] = true end
            if pose and istable(pose.bones) then
                local debugEnabled = executionDebugEnabled()
                net.Start(NET_EXEC_RAGDOLL_APPLY)
                net.WriteEntity(victim)
                net.WriteBool(debugEnabled)
                net.WriteBool(pose.staticOrigin ~= nil)
                if pose.staticOrigin then net.WriteVector(pose.staticOrigin) net.WriteAngle(pose.entityAng) end
                for index = 1, #EXEC_RAGDOLL_BONES do
                    local transform = pose.bones[index]
                    net.WriteBool(transform ~= nil)
                    if transform then net.WriteVector(transform.pos) net.WriteAngle(transform.ang) end
                end
                net.Broadcast()
            end
            local impactPos = pose and pose.pelvisPos or victim:WorldSpaceCenter()
            util.ScreenShake(impactPos, 8, 12, 0.65, 550)
            debugPrint("impact", "frame", CFG.execution_impact_frame, "at", CurTime(), "position", impactPos, "ragdoll z offset", CFG.execution_ragdoll_z_offset, "server pose bones", pose and table.Count(pose.bones) or 0)
            local damage = DamageInfo()
            damage:SetDamage(math.max(CFG.execution_damage, victim:Health() + 1000))
            damage:SetDamageType(bit.bor(DMG_CRUSH, DMG_SLASH))
            damage:SetAttacker(ply)
            damage:SetInflictor(ent)
            damage:SetDamagePosition(impactPos)
            victim:TakeDamageInfo(damage)
            if IsValid(victim) and victim:IsPlayer() and victim:Alive() and not isSpectatorLike(victim) then
                debugPrint("execution damage blocked; completing player death with natural ragdoll")
                victim:Kill()
            end
            if not IsValid(victim) or (victim:IsPlayer() and not victim:Alive())
                or (not victim:IsPlayer() and victim:Health() <= 0) then
                burstExecutionBody(victim, ply, ent, pose)
            end
        end)

        timer.Create(data.timer .. "_end", KILL_DURATION + 0.05, 1, function()
            if IsValid(ent) and ent.stalkerpillExecution == data then stopExecution(ent, false) end
        end)
        return true
    end

    hook.Add("Think", "blast_stalkerpill_server_think", function()
        for _, ent in ipairs(ents.FindByClass("pill_ent_costume")) do
            if not isStalkerPill(ent) then continue end
            local ply = ent.GetPillUser and ent:GetPillUser() or nil
            if IsValid(ply) and CFG.rotate_to_aim and not ent.stalkerpillExecution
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

    hook.Add("PlayerDeath", "blast_stalkerpill_execution_player_death", function(ply)
        for ent, data in pairs(ACTIVE) do
            if data.victim == ply then
                local pose = data.deathPose or ply.stalkerpillExecutionDeathPose
                debugPrint("victim death", ply:Nick(), "natural ragdoll pose", istable(pose), pose and pose.pelvisPos or "missing")
                scheduleNaturalRagdollAlignment(ply, pose, data.ragdollsBeforeDeath)
            elseif data.attacker == ply then
                stopExecution(ent, true)
            end
        end
    end)

    hook.Add("PlayerSpawn", "blast_stalkerpill_execution_spawn_cleanup", function(ply)
        if not ply:GetNW2Bool(EXEC_ANIM_NW) and not isStalkerPill(mapped(ply)) then return end
        for ent, data in pairs(ACTIVE) do if data.attacker == ply or data.victim == ply then stopExecution(ent, true) end end
        ply:Freeze(false)
        ply:SetNotSolid(false)
        ply:DrawViewModel(true)
        ply:SetNWFloat(BUSY_NW, 0)
        ply:SetNWEntity(EXEC_VIEWER_NW, NULL)
        ply:SetNWFloat(EXEC_UNTIL_NW, 0)
        ply.stalkerpillExecutionDeathPose = nil
        setVictimAnimation(ply, false)
    end)

    hook.Add("PlayerDisconnected", "blast_stalkerpill_execution_disconnect", function(ply)
        for ent, data in pairs(ACTIVE) do if data.attacker == ply or data.victim == ply then stopExecution(ent, true) end end
    end)

    hook.Add("EntityRemoved", "blast_stalkerpill_execution_entity_removed", function(removed)
        for ent, data in pairs(ACTIVE) do
            if removed == ent or removed == data.attacker or removed == data.victim then stopExecution(ent, true) end
        end
    end)

    hook.Add("PlayerDeath", "blast_stalkerpill_capture_player_death", function(ply)
        clearReleasedMute(ply)
        for ent, data in pairs(HELD) do
            if data.owner == ply or data.victim == ply or ent == ply then releaseVictim(ent) end
        end
    end)

    hook.Add("PlayerSpawn", "blast_stalkerpill_capture_spawn_cleanup", function(ply)
        clearReleasedMute(ply)
        for ent, data in pairs(HELD) do
            if data.owner == ply or data.victim == ply or ent == ply then releaseVictim(ent) end
        end
    end)

    hook.Add("PlayerDisconnected", "blast_stalkerpill_capture_disconnect", function(ply)
        clearReleasedMute(ply)
        for ent, data in pairs(HELD) do
            if data.owner == ply or data.victim == ply or ent == ply then releaseVictim(ent) end
        end
    end)

    hook.Add("EntityRemoved", "blast_stalkerpill_capture_entity_removed", function(removed)
        for ent, data in pairs(HELD) do
            if removed == ent or removed == data.owner or removed == data.victim or removed == data.ragdoll then releaseVictim(ent) end
        end
    end)

    hook.Add("PostCleanupMap", "blast_stalkerpill_capture_map_cleanup", function()
        for ent in pairs(HELD) do releaseVictim(ent) end
        for ply in pairs(RELEASED_MUTED) do clearReleasedMute(ply) end
    end)

    hook.Add("PlayerCanHearPlayersVoice", "StalkerPill.CapturedVoice", function(_, talker)
        if IsValid(talker) and talker:GetNWBool("spu_voice_muted") then return false, false end
    end)

    hook.Add("Think", "StalkerPill.CaptureFollow", function()
        for ply in pairs(RELEASED_MUTED) do
            if not IsValid(ply) or not ply:Alive() or isSpectatorLike(ply) then clearReleasedMute(ply) end
        end
        for ent, data in pairs(HELD) do
            local owner, victim = data.owner, data.victim
            if not isStalkerPill(ent) or not IsValid(owner) or not owner:Alive() or not targetAlive(victim) or mapped(owner) ~= ent or IsValid(mapped(victim)) then
                releaseVictim(ent)
            else
                if not IsValid(data.ragdoll) or updatePlayerRagdoll(ent, victim, data.ragdoll) == false then
                    releaseVictim(ent)
                    continue
                end
                if clearPosition(victim, owner, ent, owner:GetPos()) then data.lastSafe = owner:GetPos() end
            end
        end

        for _, ent in ipairs(ents.FindByClass("pill_ent_costume")) do
            if isStalkerPill(ent) then
                local owner = ent:GetPillUser()
                local breathe = IsValid(owner) and owner:Alive() and mapped(owner) == ent
                    and CFG.breathing_volume > 0 and not ent:GetNWBool(DEBUG_CAMERA_ACTIVE_NW)
                if breathe and not ent.spuBreathing then
                    ent.spuBreathing = CreateSound(ent, "blast/stalkerpill/breathing.wav")
                    if ent.spuBreathing then ent.spuBreathing:PlayEx(CFG.breathing_volume, 100) end
                    -- Verified PCM duration; repeat the whole clip, never random.
                    ent.spuBreathEnd = CurTime() + 25.624013605442176
                    ent.spuBreathVolume = CFG.breathing_volume
                    ent:CallOnRemove("StalkerPill.Breathing", function(removed)
                        if removed.spuBreathing then removed.spuBreathing:Stop() end
                    end)
                elseif not breathe and ent.spuBreathing then
                    ent.spuBreathing:Stop()
                    ent.spuBreathing = nil
                    ent.spuBreathEnd, ent.spuBreathVolume = nil, nil
                elseif breathe and ent.spuBreathing then
                    if ent.spuBreathVolume ~= CFG.breathing_volume then
                        ent.spuBreathing:ChangeVolume(CFG.breathing_volume, 0.2)
                        ent.spuBreathVolume = CFG.breathing_volume
                    end
                    if CurTime() >= (ent.spuBreathEnd or 0) + CFG.breathing_pause then
                        ent.spuBreathing:Stop()
                        ent.spuBreathing:PlayEx(CFG.breathing_volume, 100)
                        ent.spuBreathEnd = CurTime() + 25.624013605442176
                    end
                end
            end
            if isStalkerPill(ent) and not ent.stalkerpillExecution and not ent:GetNWBool(DEBUG_CAMERA_ACTIVE_NW) then
                local owner = ent:GetPillUser()
                if IsValid(owner) and owner:Alive() then
                    local visual = puppet(ent)
                    syncLocomotionRate(owner, visual)
                end
            end
        end
    end)

    hook.Add("PostCleanupMap", "blast_stalkerpill_execution_map_cleanup", function()
        for ent in pairs(ACTIVE) do stopExecution(ent, true) end
    end)
end

if CLIENT then
    hook.Remove("CreateClientsideRagdoll", "blast_stalkerpill_capture_clientside_ragdoll")
    hook.Remove("NetworkEntityCreated", "blast_stalkerpill_capture_network_ragdoll")
    local EXECUTIONS = setmetatable({}, {__mode = "k"})
    local GHOSTS = setmetatable({}, {__mode = "k"})
    local PENDING_RAGDOLL_POSES = setmetatable({}, {__mode = "k"})
    local RECENT_CLIENT_RAGDOLLS = setmetatable({}, {__mode = "k"})
    
    local cameraBoneDebug
    local updateHeldRagdollVisuals
    local firstPersonShowModel = CreateClientConVar("blast_stalkerpill_fp_show_model", "0", true, false,
        "Show Stalker's local puppet in first person.")
    local firstPersonForward = CreateClientConVar("blast_stalkerpill_fp_forward", "12", true, false,
        "Stalker first-person camera forward offset from the Head bone.", -60, 120)
    local firstPersonRight = CreateClientConVar("blast_stalkerpill_fp_right", "0", true, false,
        "Stalker first-person camera lateral offset from the Head bone.", -80, 80)
    local firstPersonUp = CreateClientConVar("blast_stalkerpill_fp_up", "0", true, false,
        "Stalker first-person camera vertical offset from the Head bone.", -80, 80)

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

    concommand.Add("blast_stalkerpill_fp_status", function()
        local ply, ent, model, owner, thirdPerson = firstPersonDebugState()
        local thirdPersonValue = thirdPerson and tostring(thirdPerson:GetBool()) or "missing"
        local puppetNoDraw = IsValid(model) and tostring(model:GetNoDraw()) or "invalid"
        print("[Stalker FP] thirdperson=" .. thirdPersonValue)
        print("[Stalker FP] viewentity_is_local=" .. tostring(IsValid(ply) and ply:GetViewEntity() == ply))
        print("[Stalker FP] mapped=" .. tostring(ent) .. " form=" .. tostring(IsValid(ent) and ent:GetPillForm() or "invalid"))
        print("[Stalker FP] pill_user=" .. tostring(owner) .. " owner_is_local=" .. tostring(IsValid(owner) and owner == ply))
        print("[Stalker FP] puppet=" .. tostring(model) .. " nodraw=" .. puppetNoDraw)
        print("[Stalker FP] local_show_model=" .. tostring(firstPersonShowModel:GetBool()))
        print(string.format("[Stalker FP] local_offsets forward=%.2f right=%.2f up=%.2f",
            firstPersonForward:GetFloat(), firstPersonRight:GetFloat(), firstPersonUp:GetFloat()))
    end)

    concommand.Add("blast_stalkerpill_fp_repro", function(_, _, args)
        local enabled = tonumber(args[1] or "1") ~= 0
        RunConsoleCommand("blast_stalkerpill_fp_show_model", enabled and "1" or "0")
        if enabled then
            RunConsoleCommand("pk_pill_cl_thirdperson", "0")
            print("[Stalker FP] Local first-person model enabled.")
        else
            print("[Stalker FP] Local first-person model disabled.")
        end
    end)

    -- Enhanced Parakeet normally owns this visibility in entity Think. Apply it
    -- again immediately before rendering so the Q option is deterministic even
    -- when another clientside addon changes the puppet later in the frame.
    local function applyFirstPersonPuppetVisibility()
        local ply, ent, model = firstPersonDebugState()
        if not IsValid(ply) or not isStalkerPill(ent) or not IsValid(model) then return end
        local debugCameraActive = ent:GetNWBool(DEBUG_CAMERA_ACTIVE_NW, false)
        local thirdPerson = thirdPersonEnabled()
        local showModel = thirdPerson or debugCameraActive or firstPersonShowModel:GetBool()
        model:SetNoDraw(not showModel)
    end
    hook.Remove("PreRender", "blast_stalkerpill_fp_reproduction")
    hook.Add("PreRender", "blast_stalkerpill_firstperson_puppet_visibility", applyFirstPersonPuppetVisibility)

    net.Receive(NET_SYNC, function()
        CFG = clampConfig(util.JSONToTable(net.ReadString() or "") or {})
    end)

    local function clearCameraBoneDebug()
        local state = cameraBoneDebug
        if not state then return end
        if IsValid(state.victim) then state.victim:Remove() end
        local model = puppet(state.ent)
        if IsValid(model) then
            model:SetPlaybackRate(1)
            model:SetRenderOrigin(nil)
            model:SetRenderAngles(nil)
        end
        cameraBoneDebug = nil
    end

    net.Receive(NET_DEBUG_CAMERA, function()
        local ent = net.ReadEntity()
        local pausedFrame = net.ReadInt(11)
        local duration = net.ReadFloat()
        local startedAt = net.ReadFloat()
        local startFrame = net.ReadUInt(9)
        if pausedFrame == -2 then
            clearCameraBoneDebug()
            return
        end
        if not isStalkerPill(ent) then return end
        local state = cameraBoneDebug
        if not state or state.ent ~= ent then
            clearCameraBoneDebug()
            local eyeAngles = LocalPlayer():EyeAngles()
            state = {ent = ent, lockedPlayerAng = Angle(eyeAngles.p, eyeAngles.y, eyeAngles.r), victimPOV = false}
            cameraBoneDebug = state
        end
        state.pausedFrame = pausedFrame >= 0 and pausedFrame or nil
        state.startedAt = startedAt
        state.startFrame = startFrame
        state.endsAt = pausedFrame >= 0 and math.huge or CurTime() + math.Clamp(duration, 0.05, KILL_DURATION + 1)
        state.sawKillSequence = nil
    end)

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
        victim.stalkerpillDebugPlayerColor = owner.GetPlayerColor and owner:GetPlayerColor() or Vector(1, 1, 1)
        victim.GetPlayerColor = function(self) return self.stalkerpillDebugPlayerColor end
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
        local previewElapsed = math.min(attackerCycle * KILL_DURATION, CFG.execution_impact_frame / ANIM_FPS)

        local attackerAng = Angle(0, attackerModel:GetAngles().y, 0)
        victim:SetPos(attackerModel:GetPos() + attackerAng:Forward() * CFG.victim_forward_offset)
        victim:SetAngles(Angle(0, math.NormalizeAngle(attackerAng.y + CFG.victim_yaw_offset), 0))

        local deathPreview = CFG.execution_split_pose and attackerFrame >= VICTIM_LAST_FRAME
        local previewSequence = deathPreview and WOS_DEATH_SEQUENCE or WOS_SEQUENCE
        local previewCycle = deathPreview and 0 or math.Clamp(previewElapsed / VICTIM_DURATION, 0, 0.999)
        attachPose(victim, previewSequence, previewCycle, true)
        state.victimFrame = math.min(math.floor(previewElapsed * ANIM_FPS), VICTIM_LAST_FRAME)
        local sequence = victim:LookupSequence(previewSequence)
        if not sequence or sequence < 0 then
            victim:DrawModel()
            return
        end
        state.victimSequenceMissing = nil
        if victim.stalkerpillDebugSequence ~= sequence then
            victim.stalkerpillDebugSequence = sequence
            victim:ResetSequence(sequence)
            victim:SetSequence(sequence)
            if victim.ResetSequenceInfo then victim:ResetSequenceInfo() end
        end

        local elapsed = previewElapsed
        local victimCycle = previewCycle
        state.victimFrame = deathPreview and VICTIM_LAST_FRAME or math.floor(victimCycle * VICTIM_LAST_FRAME + 0.5)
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

    local function cameraDebugPlaybackFrame(state)
        if isnumber(state.pausedFrame) then return state.pausedFrame end
        return math.Clamp((state.startFrame or 0)
            + (CurTime() - (state.startedAt or CurTime())) * ANIM_FPS, 0, KILL_LAST_FRAME)
    end

    local function activeCameraBoneDebug()
        local state = cameraBoneDebug
        if not state or not isStalkerPill(state.ent)
            or mapped(LocalPlayer()) ~= state.ent then
            clearCameraBoneDebug()
            return nil
        end
        local model = puppet(state.ent)
        if not IsValid(model) then return nil end -- A puppet may arrive after the state packet.
        local fixedPos = state.ent:GetNWVector(DEBUG_CAMERA_POS_NW, state.ent:GetPos())
        local fixedAng = state.ent:GetNWAngle(DEBUG_CAMERA_ANG_NW, state.ent:GetAngles())
        model:SetPos(fixedPos)
        model:SetAngles(fixedAng)
        model:SetRenderOrigin(fixedPos)
        model:SetRenderAngles(fixedAng)
        do
            local frame = cameraDebugPlaybackFrame(state)
            if frame >= KILL_LAST_FRAME then state.pausedFrame = KILL_LAST_FRAME end
            local sequence = model:LookupSequence("Kill")
            if sequence and sequence >= 0 then
                if model:GetSequence() ~= sequence then model:ResetSequence(sequence) model:SetSequence(sequence) end
                local cycle = math.Clamp(frame / KILL_LAST_FRAME, 0, 0.999)
                model:SetCycle(cycle)
                model:SetPlaybackRate(0)
                if model.InvalidateBoneCache then model:InvalidateBoneCache() end
                if model.SetupBones then model:SetupBones() end
            end
        end
        return state, model, cameraDebugTransform(model)
    end

    local function cameraDebugCurrentFrame(state, model)
        return math.Round(cameraDebugPlaybackFrame(state))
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
            state.startedAt = CurTime()
            state.startFrame = frame
            state.endsAt = CurTime() + math.max((KILL_LAST_FRAME - frame) / ANIM_FPS, 0.05)
        end
    end

    -- WasKeyPressed only works in Move hooks. Poll and debounce in Think,
    -- like Caine's P-menu, so a held Space key toggles exactly once.
    local debugPressKeys = {KEY_SPACE, KEY_HOME, KEY_END, KEY_B, KEY_BACKSPACE}
    local function debugKeyPresses(state, blocked)
        state.keysDown = state.keysDown or {}
        local pressed = {}
        for _, key in ipairs(debugPressKeys) do
            local down = input.IsKeyDown(key)
            pressed[key] = not blocked and down and not state.keysDown[key]
            state.keysDown[key] = down
        end
        return pressed
    end

    local function cameraDebugInputBlocked()
        local ply = LocalPlayer()
        if gui.IsGameUIVisible() or gui.IsConsoleVisible() or (IsValid(ply) and ply:IsTyping()) then return true end
        local focus = vgui.GetKeyboardFocus()
        -- Hidden panels and the world panel can retain focus after closing Q.
        return IsValid(focus) and focus:IsVisible() and focus.GetClassName
            and focus:GetClassName() == "TextEntry"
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

    hook.Add("Think", "blast_stalkerpill_debug_camera_player_controls", function()
        local state, model = activeCameraBoneDebug()
        if not state then return end
        local blocked = cameraDebugInputBlocked()
        local pressed = debugKeyPresses(state, blocked)
        if blocked then state.keyRepeat = {} return end

        local currentFrame = cameraDebugCurrentFrame(state, model)
        local largeStep = input.IsKeyDown(KEY_LSHIFT) or input.IsKeyDown(KEY_RSHIFT)
        local step = largeStep and 10 or 1
        if pressed[KEY_BACKSPACE] then
            RunConsoleCommand("blast_stalkerpill_debug_kill_camera_stop")
            return
        end
        if pressed[KEY_B] then state.victimPOV = not state.victimPOV end
        local leftPressed = repeatedDebugKey(state, KEY_LEFT)
        local rightPressed = repeatedDebugKey(state, KEY_RIGHT)
        if leftPressed then
            sendCameraDebugControl(0, currentFrame - step)
        elseif rightPressed then
            sendCameraDebugControl(0, currentFrame + step)
        elseif pressed[KEY_HOME] then
            sendCameraDebugControl(0, 0)
        elseif pressed[KEY_END] then
            sendCameraDebugControl(0, KILL_LAST_FRAME)
        elseif pressed[KEY_SPACE] then
            local resume = isnumber(state.pausedFrame)
            sendCameraDebugControl(resume and 1 or 0, resume and currentFrame >= KILL_LAST_FRAME and 0 or currentFrame)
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

    hook.Add("InputMouseApply", "blast_stalkerpill_debug_camera_mouse", function(_, mouseX, mouseY)
        local state = cameraBoneDebug
        if not state then return end
        if cameraDebugInputBlocked() then return end
        if not state.victimPOV and isangle(state.freeCamAng) then
            local yawScale = GetConVar("m_yaw") and GetConVar("m_yaw"):GetFloat() or 0.022
            local pitchScale = GetConVar("m_pitch") and GetConVar("m_pitch"):GetFloat() or 0.022
            state.freeCamAng.p = math.Clamp(state.freeCamAng.p + mouseY * pitchScale, -89, 89)
            state.freeCamAng.y = math.NormalizeAngle(state.freeCamAng.y - mouseX * yawScale)
            state.freeCamAng.r = 0
        end
        return true
    end)

    hook.Add("CreateMove", "blast_stalkerpill_debug_camera_lock_player_angles", function(command)
        local state = cameraBoneDebug
        if not state then return end
        if not isangle(state.lockedPlayerAng) then
            local current = command:GetViewAngles()
            state.lockedPlayerAng = Angle(current.p, current.y, current.r)
        end
        command:SetViewAngles(state.lockedPlayerAng)
    end)

    hook.Add("SpawnMenuOpen", "blast_stalkerpill_debug_camera_block_spawnmenu", function()
        if cameraBoneDebug then return false end
    end)

    hook.Add("PostDrawTranslucentRenderables", "blast_stalkerpill_debug_camera_bone_draw", function(_, drawingSkybox)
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

    hook.Add("HUDPaint", "blast_stalkerpill_debug_camera_bone_info", function()
        local state, model, transform = activeCameraBoneDebug()
        if not state then return end
        local frame = cameraDebugCurrentFrame(state, model)
        local x, y = ScrW() * 0.5, 42
        draw.SimpleText("STALKERPILL CAMERA DEBUG", "DermaDefaultBold", x, y, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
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

    hook.Add("InitPostEntity", "blast_stalkerpill_request_config", function()
        net.Start(NET_SAVE)
        net.WriteBool(false)
        net.WriteString("")
        net.SendToServer()
    end)

    local staticDeathVisuals = setmetatable({}, {__mode = "k"})
    local function installStaticDeathPose(rag, origin, angles)
        if not IsValid(rag) then return false end
        local proxy = preparePoseProxy(rag, origin, angles, WOS_DEATH_SEQUENCE, 0)
        if not IsValid(proxy) then return false end -- old cached MDL: keep normal corpse
        rag.spuStaticPoseOrigin, rag.spuStaticPoseAngles = origin, angles
        staticDeathVisuals[rag] = true
        rag:SetRenderOrigin(origin)
        rag:SetRenderAngles(angles)
        rag:SetRenderBounds(Vector(-512, -512, -128), Vector(512, 512, 256))
        attachPose(rag, WOS_DEATH_SEQUENCE, 0, true)
        -- A ragdoll's physics skeleton overrides native sequences. Force the
        -- same full-body bone sampler used when wOS is absent, even with wOS.
        rag.RenderOverride = function(self)
            attachPose(self, WOS_DEATH_SEQUENCE, 0, true)
            self:InvalidateBoneCache()
            self:SetupBones()
            self:DrawModel()
        end
        for index = 0, rag:GetPhysicsObjectCount() - 1 do
            local phys = rag:GetPhysicsObjectNum(index)
            if IsValid(phys) then phys:EnableMotion(false) end
        end
        return true
    end
    local nextStaticCorpseScan = 0
    hook.Add("Think", "blast_stalkerpill_static_death_visuals", function()
        if CurTime() < nextStaticCorpseScan then return end
        nextStaticCorpseScan = CurTime() + 0.25
        for _, className in ipairs({"prop_ragdoll", "hl2mp_ragdoll"}) do
            for _, rag in ipairs(ents.FindByClass(className)) do
                if rag:GetNWBool(DEATH_POSE_NW, false) then
                    installStaticDeathPose(rag, rag:GetNWVector(DEATH_POS_NW), rag:GetNWAngle(DEATH_ANG_NW))
                end
            end
        end
    end)
    hook.Add("EntityRemoved", "blast_stalkerpill_static_death_visual_cleanup", function(entity)
        if not staticDeathVisuals[entity] then return end
        staticDeathVisuals[entity] = nil
        removePoseProxy(entity)
    end)

    local function applyClientNaturalRagdollPose(rag, pose)
        if not IsValid(rag) or not istable(pose) or not istable(pose.bones) then return false end
        if rag.stalkerpillClientExecutionPoseApplied then return true end
        local staticPose = pose.staticOrigin and installStaticDeathPose(rag, pose.staticOrigin, pose.entityAng)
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
        if next(positioned) == nil then return staticPose == true end
        for physBone in pairs(positioned) do
            local phys = rag:GetPhysicsObjectNum(physBone)
            if IsValid(phys) and not staticPose then phys:EnableMotion(true) phys:Wake() end
        end
        rag.stalkerpillClientExecutionPoseApplied = true
        if rag.InvalidateBoneCache then rag:InvalidateBoneCache() end
        if pose.debug then print("[StalkerExecution] client natural ragdoll aligned", rag:GetClass(), rag:EntIndex(), "physics bones", table.Count(positioned)) end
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
            if (pose.before and pose.before[rag]) or rag:GetModel() ~= victim:GetModel() or rag:WorldSpaceCenter():DistToSqr(expected) > 600 * 600 then rag = nil end
        end
        if not IsValid(rag) and pose.bones[1] then
            local expected = pose.bones[1].pos
            local bestDistance = math.huge
            for _, className in ipairs({"prop_ragdoll", "hl2mp_ragdoll"}) do
                for _, candidate in ipairs(ents.FindByClass(className)) do
                    if candidate.stalkerpillClientExecutionPoseApplied or (pose.before and pose.before[candidate]) or candidate:GetModel() ~= victim:GetModel() then continue end
                    local owner = candidate:GetOwner()
                    if IsValid(owner) and owner ~= victim then continue end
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
        local staticOrigin, entityAng
        if net.ReadBool() then staticOrigin, entityAng = net.ReadVector(), net.ReadAngle() end
        local bones = {}
        for index = 1, #EXEC_RAGDOLL_BONES do
            if net.ReadBool() then bones[index] = {pos = net.ReadVector(), ang = net.ReadAngle()} end
        end
        if not IsValid(victim) or not bones[1] then return end
        local state = EXECUTIONS[victim]
        PENDING_RAGDOLL_POSES[victim] = {bones = bones, staticOrigin = staticOrigin, entityAng = entityAng,
            expiresAt = CurTime() + 1.5, debug = debugEnabled, before = state and state.ragdollsBefore}
        for _, delay in ipairs({0, 0.03, 0.1, 0.2, 0.4, 0.8, 1.2}) do
            timer.Simple(delay, function() if IsValid(victim) then tryPendingNaturalRagdollPose(victim) end end)
        end
    end)

    hook.Add("CreateClientsideRagdoll", "blast_stalkerpill_align_clientside_execution_ragdoll", function(source, rag)
        if not IsValid(source) or not IsValid(rag) then return end
        if source:GetNWBool(DEATH_POSE_NW, false) then
            installStaticDeathPose(rag, source:GetNWVector(DEATH_POS_NW), source:GetNWAngle(DEATH_ANG_NW))
            source:CallOnRemove("blast_stalkerpill_static_client_corpse", function() if IsValid(rag) then rag:Remove() end end)
        end
        RECENT_CLIENT_RAGDOLLS[source] = {rag = rag, expiresAt = CurTime() + 1.5}
        if not PENDING_RAGDOLL_POSES[source] then return end
        timer.Simple(0, function() if IsValid(source) then tryPendingNaturalRagdollPose(source, rag) end end)
    end)

    hook.Add("NetworkEntityCreated", "blast_stalkerpill_align_networked_execution_ragdoll", function(entity)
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
        local before = {}
        for _, className in ipairs({"prop_ragdoll", "hl2mp_ragdoll"}) do for _, rag in ipairs(ents.FindByClass(className)) do before[rag] = true end end
        EXECUTIONS[victim] = {
            ragdollsBefore = before,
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
        if state and (not IsValid(state.ent) or not IsValid(state.victim) or not targetAlive(victim) or victim:GetNWFloat(EXEC_UNTIL_NW, 0) <= CurTime() or state.endsAt <= CurTime()) then
            if IsValid(victim) and state.override and victim.RenderOverride == state.override then victim.RenderOverride = state.oldRenderOverride end
            EXECUTIONS[victim] = nil
            state = nil
        end
        if state then return state end
        if not IsValid(victim) or victim:GetNWFloat(EXEC_UNTIL_NW, 0) <= CurTime() then return nil end
        local attacker = victim:GetNWEntity(EXEC_VIEWER_NW)
        local ent = mapped(attacker)
        if not isStalkerPill(ent) then return nil end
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
        target.stalkerpillPlayerColor = source.GetPlayerColor and source:GetPlayerColor() or Vector(1, 1, 1)
        target.GetPlayerColor = function(self) return self.stalkerpillPlayerColor or Vector(1, 1, 1) end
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
        ghost:SetNoDraw(true)
        GHOSTS[victim] = ghost
        return ghost
    end

    local function syncGhost(victim)
        local state = executionFor(victim)
        if not state or CurTime() >= state.impactAt then removeGhost(victim) return nil end
        local ghost = getGhost(victim)
        if not IsValid(ghost) then return nil end
        copyAppearance(victim, ghost)
        ghost:SetPos(state.victimPos)
        ghost:SetAngles(state.victimAng)
        attachPose(ghost, WOS_SEQUENCE, math.Clamp((CurTime() - state.startedAt) / VICTIM_DURATION, 0, 0.999))
        local sequence = ghost:LookupSequence(WOS_SEQUENCE)
        if sequence and sequence >= 0 then
            if ghost.stalkerpillExecutionSequence ~= sequence then
                ghost.stalkerpillExecutionSequence = sequence
                ghost:ResetSequence(sequence)
                ghost:SetSequence(sequence)
                if ghost.ResetSequenceInfo then ghost:ResetSequenceInfo() end
            end
            ghost:SetCycle(math.Clamp((CurTime() - state.startedAt) / VICTIM_DURATION, 0, 0.999))
            ghost:SetPlaybackRate(1)
        end
        if ghost.InvalidateBoneCache then ghost:InvalidateBoneCache() end
        if ghost.SetupBones then ghost:SetupBones() end
        return ghost
    end

    hook.Add("CalcMainActivity", "blast_stalkerpill_victim_activity", function(ply)
        if not ply:GetNW2Bool(EXEC_ANIM_NW, false) then return end
        local sequence = ply:LookupSequence(WOS_SEQUENCE)
        if sequence and sequence >= 0 then return -1, sequence end
    end)

    hook.Add("UpdateAnimation", "blast_stalkerpill_victim_animation", function(ply)
        if not ply:GetNW2Bool(EXEC_ANIM_NW, false) then return end
        local sequence = ply:LookupSequence(WOS_SEQUENCE)
        if not sequence or sequence < 0 then return end
        local duration = math.max(ply:GetNW2Float(EXEC_DURATION_NW, VICTIM_DURATION), 0.01)
        ply:SetSequence(sequence)
        ply:SetCycle(math.Clamp((CurTime() - ply:GetNW2Float(EXEC_START_NW, CurTime())) / duration, 0, 0.999))
        ply:SetPlaybackRate(1)
        return true
    end)

    hook.Add("PrePlayerDraw", "blast_stalkerpill_execution_ghost", function(ply)
        local state = executionFor(ply)
        if not state or CurTime() >= state.impactAt then return end
        local ghost = syncGhost(ply)
        if IsValid(ghost) then
            -- The victim sees the same animated body as other viewers.
            ghost:DrawModel()
            return true
        end
        -- If the visual cannot be created, let the real playermodel draw.
    end)

    hook.Add("PreDrawViewModel", "blast_stalkerpill_hide_execution_viewmodel", function(_, ply)
        if executionFor(ply) then return true end
    end)

    local function applyAttackerRenderLocks(_, drawingSkybox)
        if drawingSkybox then return end
        applyFirstPersonPuppetVisibility()
        for _, ent in ipairs(ents.FindByClass("pill_ent_costume")) do
            if not isStalkerPill(ent) then continue end
            local model = puppet(ent)
            if not IsValid(model) then continue end
            if ent:GetNWFloat(EXEC_ATTACKER_UNTIL_NW, 0) > CurTime() then
                model.stalkerExecutionWasPlaying = true
                model:SetRenderOrigin(ent:GetNWVector(EXEC_ATTACKER_POS_NW, model:GetPos()))
                model:SetRenderAngles(ent:GetNWAngle(EXEC_ATTACKER_ANG_NW, model:GetAngles()))
                model:SetSequence(model:LookupSequence("Kill"))
                local began = ent:GetNWFloat(EXEC_ATTACKER_UNTIL_NW) - KILL_DURATION - 0.05
                model:SetCycle(math.Clamp((CurTime()-began)/KILL_DURATION,0,0.999))
                model:SetPlaybackRate(0)
                if model.InvalidateBoneCache then model:InvalidateBoneCache() end
                if model.SetupBones then model:SetupBones() end
            elseif ent:GetNWBool(DEBUG_CAMERA_ACTIVE_NW, false) then
                if cameraBoneDebug and cameraBoneDebug.ent == ent then activeCameraBoneDebug() end
                model:SetRenderOrigin(ent:GetNWVector(DEBUG_CAMERA_POS_NW, ent:GetPos()))
                model:SetRenderAngles(ent:GetNWAngle(DEBUG_CAMERA_ANG_NW, ent:GetAngles()))
                if model.InvalidateBoneCache then model:InvalidateBoneCache() end
                if model.SetupBones then model:SetupBones() end
            else
                if model.stalkerExecutionWasPlaying then
                    model.stalkerExecutionWasPlaying = nil
                    restoreLocomotion(ent)
                end
                local pillUser = ent.GetPillUser and ent:GetPillUser() or nil
                if IsValid(pillUser) then
                    model:SetRenderOrigin(pillUser:GetPos())
                    model:SetRenderAngles(Angle(0, pillUser:EyeAngles().y, 0))
                    syncLocomotionRate(pillUser, model)
                else
                    model:SetRenderOrigin(nil)
                    model:SetRenderAngles(nil)
                end
            end
        end
    end
    local function prepareStalkerRender(...)
        applyAttackerRenderLocks(...)
        if updateHeldRagdollVisuals then updateHeldRagdollVisuals(...) end
    end
    hook.Add("PreDrawOpaqueRenderables", "blast_stalkerpill_attacker_render_lock", prepareStalkerRender)
    hook.Add("PreDrawTranslucentRenderables", "blast_stalkerpill_attacker_render_lock_translucent", prepareStalkerRender)

    hook.Add("Think", "blast_stalkerpill_client_execution_think", function()
        for _, ply in ipairs(player.GetAll()) do syncGhost(ply) end
        for victim, state in pairs(EXECUTIONS) do
            if IsValid(victim) and not victim:IsPlayer() then
                if targetAlive(victim) and CurTime() < state.impactAt and executionFor(victim) then
                    if not state.override then
                        state.oldRenderOverride = victim.RenderOverride
                        state.override = function(entity)
                            local ghost = syncGhost(entity)
                            if IsValid(ghost) then ghost:DrawModel() end
                        end
                        victim.RenderOverride = state.override
                    end
                    syncGhost(victim)
                else
                    if victim.RenderOverride == state.override then victim.RenderOverride = state.oldRenderOverride end
                    removeGhost(victim)
                    EXECUTIONS[victim] = nil
                end
            end
        end
        for victim in pairs(GHOSTS) do if not IsValid(victim) then removeGhost(victim) end end
    end)

    local function executionCameraState(ply)
        local state = executionFor(ply)
        if state and state.victim == ply and isStalkerPill(state.ent) then return state end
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
        -- CalcView runs before the render hooks. Sample this execution frame
        -- now, otherwise the attachment may still contain idle/last-frame bones.
        local untilAt = ent:GetNWFloat(EXEC_ATTACKER_UNTIL_NW, 0)
        if untilAt > CurTime() then
            local sequence = model:LookupSequence("Kill")
            if not sequence or sequence < 0 then return nil end
            model:SetPos(ent:GetNWVector(EXEC_ATTACKER_POS_NW, ent:GetPos()))
            model:SetAngles(ent:GetNWAngle(EXEC_ATTACKER_ANG_NW, ent:GetAngles()))
            model:SetRenderOrigin(model:GetPos())
            model:SetRenderAngles(model:GetAngles())
            if model:GetSequence() ~= sequence then model:ResetSequence(sequence) end
            model:SetSequence(sequence)
            model:SetCycle(math.Clamp((CurTime() - (untilAt - KILL_DURATION - 0.05)) / KILL_DURATION, 0, 0.999))
            model:SetPlaybackRate(0)
            if model.InvalidateBoneCache then model:InvalidateBoneCache() end
        end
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

    local capturedCameraState
    local function capturedCameraView(ply, origin, angles, fov)
        local captor = ply:GetNWEntity("spu_captor")
        if not IsValid(captor) then capturedCameraState = nil return end
        local focus = ply:GetNWVector("spu_carry_pos", ply:GetPos())
        local model = puppet(captor)
        if IsValid(model) then
            model:SetupBones()
            local hand = model:LookupBone(GRAB_ANCHOR_BONE)
            local matrix = hand and model:GetBoneMatrix(hand)
            if matrix then
                local owner = captor:GetPillUser()
                local heading = IsValid(owner) and Angle(0, owner:EyeAngles().y, 0) or model:GetAngles()
                focus = grabHandOffset(matrix:GetTranslation(), matrix:GetAngles(), model:GetModelScale(), heading)
            end
        end
        local frame = FrameNumber()
        if not capturedCameraState or capturedCameraState.captor ~= captor
            or capturedCameraState.focus:DistToSqr(focus) > 512 * 512 then
            capturedCameraState = {captor = captor, focus = focus, frame = frame}
        elseif capturedCameraState.frame ~= frame then
            local blend = 1 - math.exp(-14 * math.max(FrameTime(), 0))
            capturedCameraState.focus = LerpVector(blend, capturedCameraState.focus, focus)
            capturedCameraState.frame = frame
        end
        focus = capturedCameraState.focus
        local wanted = focus - angles:Forward() * 100 + Vector(0, 0, 15)
        local tr = util.TraceHull({
            start = focus,
            endpos = wanted,
            mins = Vector(-4, -4, -4), maxs = Vector(4, 4, 4),
            filter = {ply, captor, puppet(captor), captor:GetNWEntity("spu_grab_ragdoll")},
            mask = MASK_SOLID_BRUSHONLY,
        })
        return {origin = tr.Hit and tr.HitPos + tr.HitNormal * 2 or wanted, angles = angles, fov = fov, drawviewer = true, znear = 2}
    end

    local function stalkerpillCameraView(ply, origin, angles, fov)
        local debugView = cameraDebugFreeView(ply, origin, angles, fov)
        if debugView then return debugView end
        local execution = executionCameraState(ply)
        if execution then
            return cameraBoneView(ply, execution.ent, fov) or fallbackExecutionView(ply, execution.ent, fov)
        end

        local capturedView = capturedCameraView(ply, origin, angles, fov)
        if capturedView then return capturedView end
        local ent = mapped(ply)
        if not isStalkerPill(ent) then return nil end
        local scale = CFG.model_scale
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
        local previousProxy = __blastStalkerPillPillCalcViewProxy
        local delegate = __blastStalkerPillPillCalcViewDelegate
        if current ~= previousProxy and isfunction(current) then delegate = current end
        if not isfunction(delegate) then delegate = __blastStalkerPillOriginalPillCalcView end
        if not isfunction(delegate) then
            -- The victim is not wearing a pill; do not depend on Enhanced's
            -- camera hook already being installed to provide their kill view.
            hook.Add("CalcView", "blast_stalkerpill_camera", stalkerpillCameraView)
            return
        end
        local proxy = function(ply, origin, angles, fov, ...)
            local view = stalkerpillCameraView(ply, origin, angles, fov)
            if view then return view end
            return delegate(ply, origin, angles, fov, ...)
        end
        __blastStalkerPillPillCalcViewDelegate = delegate
        __blastStalkerPillPillCalcViewProxy = proxy
        __blastStalkerPillWrappedPillCalcView = true
        hook.Remove("CalcView", "momo_calcview")
        hook.Add("CalcView", "momo_calcview", proxy)
        hook.Remove("CalcView", "blast_stalkerpill_camera")
    end
    wrapBaseCalcView()
    timer.Simple(0, wrapBaseCalcView)
    hook.Add("InitPostEntity", "blast_stalkerpill_wrap_base_calcview", wrapBaseCalcView)

    surface.CreateFont("BlastStalkerPillAbilityTitle", {font = "Trebuchet MS", size = 31, weight = 700, extended = true})
    surface.CreateFont("BlastStalkerPillAbilityDesc", {font = "Trebuchet MS", size = 20, weight = 400, extended = true})
    surface.CreateFont("BlastStalkerPillCooldown", {font = "Trebuchet MS", size = 22, weight = 700, extended = true})
    local killMaterial = Material("blast/stalkerpill/kill.png", "smooth mips")
    local grabMaterial = Material("blast/stalkerpill/grab.png", "smooth mips")
    local muteMaterial = Material("blast/stalkerpill/mute.png", "smooth mips")
    local revealIconMaterial = Material("blast/stalkerpill/sense.png", "smooth mips")
    local mouse2Material = Material("blast/stalkerpill/mouse2.png", "smooth mips")
    local mouse1Material = Material("blast/stalkerpill/mouse1.png", "smooth mips")
    local keycapMaterial = Material("blast/stalkerpill/keycap.png", "smooth mips")
    local revealMaterial = Material("models/debug/debugwhite")
    -- Tormentor's through-wall silhouettes, active while R's reveal is enabled.
    hook.Add("PostDrawTranslucentRenderables", "blast_stalkerpill_g_reveal", function(drawingDepth, drawingSkybox)
        if drawingDepth or drawingSkybox then return end
        local owner = LocalPlayer()
        local ent = mapped(owner)
        if not IsValid(owner) or not owner:Alive() or isSpectatorLike(owner)
            or not isStalkerPill(ent) or not ent:GetNWBool("spu_reveal", false) then return end

        local targets = {}
        for _, target in ipairs(player.GetAll()) do
            local teammate = GAMEMODE and GAMEMODE.TeamBased and target:Team() == owner:Team()
            if target ~= owner and target:Alive() and not isSpectatorLike(target) and not teammate
                and target:GetNWFloat(EXEC_UNTIL_NW, 0) <= CurTime()
                and not IsValid(target:GetNWEntity("spu_captor")) then
                local targetPill = mapped(target)
                local visual = IsValid(targetPill) and puppet(targetPill) or target
                local healthFraction = math.Clamp(target:Health() / math.max(target:GetMaxHealth(), 1), 0, 1)
                targets[#targets + 1] = {entity = IsValid(visual) and visual or target, alpha = 0.62 * Lerp(healthFraction, 1, 0.82)}
            end
        end
        if not targets[1] then return end

        cam.IgnoreZ(true)
        render.SuppressEngineLighting(true)
        render.MaterialOverride(revealMaterial)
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
    local function drawAbilityIcon(material, x, y, size, color)
        -- The skull's alpha-weighted center is (221.82, 252.90) on its 512px
        -- canvas. Correct its optical center equally in HUD and ability cards.
        if material == killMaterial then x, y = x + size * 0.06675, y + size * 0.00605 end
        -- sense.png is a 500px square, with alpha bounds (45,113)-(457,386).
        -- Fit its width to 75% of the slot and center without stretching.
        if material == revealIconMaterial then
            size = size * 375 / 412
            x, y = x - size / 500, y + size * 0.5 / 500
        end
        surface.SetMaterial(material)
        surface.SetDrawColor(color)
        surface.DrawTexturedRect(x - size * 0.5, y - size * 0.5, size, size)
    end
    local hudModelPanel
    local info = {open = false, down = false, progress = 0}
    local infoCards = {
        {title = "Capture / Release", key = "M1", icon = grabMaterial, iconScale = 1, description = "Grab a player and carry them away. Press again to release."},
        {title = "Execution", key = "M2", icon = killMaterial, iconScale = 1, description = "Execute the captured victim or a nearby target."},
        {title = "Silence", key = "G", icon = muteMaterial, iconScale = 1, description = "Toggle the captured player's voice off or on."},
        {title = "Reveal", key = "R", icon = revealIconMaterial, iconScale = 1, description = "Toggle enemy silhouettes through walls."},
    }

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
            if not self.stalkerpillIdleSet then
                local sequence = model:LookupSequence("Idle")
                if sequence and sequence >= 0 then model:ResetSequence(sequence) model:SetCycle(0) end
                self.stalkerpillIdleSet = true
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
        blocked = blocked or ent:GetNWBool(DEBUG_CAMERA_ACTIVE_NW) or ent:GetNWFloat("spu_grab_until") > CurTime() or (ability.requiresCarry and not IsValid(ent:GetNWEntity("spu_victim")))
        local ready = remaining <= 0 and not blocked
        local active = isfunction(ability.active) and ability.active() or false
        -- Silence changes only its ON/OFF label; the circle and glyph stay unchanged.
        circle(x, y, radius, Color(20, 20, 23, 245))
        local iconSize = radius * (ability.iconScale or 1.5)
        drawAbilityIcon(ability.material, x, y, iconSize, Color(255, 255, 255, ready and 255 or 110))
        if remaining > 0 then
            cooldownWedge(x, y, radius * 0.94, remaining / math.max(ability.cooldown(), 0.01))
            draw.SimpleText(remaining < 10 and string.format("%.1f", remaining) or string.format("%.0f", remaining), "BlastStalkerPillCooldown", x, y, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        elseif blocked then
            circle(x, y, radius * 0.94, Color(4, 4, 5, 150))
        end
        local highlight = active and not ability.toggleLabel
        local border = highlight and color_white or (ready and UI_COLOR or Color(75, 75, 80))
        for line = 0, highlight and 4 or 2 do surface.DrawCircle(x, y, radius + line, border) end
        if ability.toggleLabel and IsValid(ent:GetNWEntity("spu_victim")) then
            local label = active and "ON" or "OFF"
            local labelColor = color_white
            draw.RoundedBox(3, x - radius * 0.7, y + radius * 0.48, radius * 1.4, 16, Color(5, 5, 5, 250))
            draw.SimpleText(label, "DermaDefaultBold", x, y + radius * 0.48 + 8, labelColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    local function wrapBaseHud()
        if __blastStalkerPillWrappedPillHud then return end
        local original = (hook.GetTable().HUDPaint or {})["pk_pill_hud"]
        if not isfunction(original) then return end
        __blastStalkerPillWrappedPillHud = true
        __blastStalkerPillOriginalPillHud = original
        hook.Remove("HUDPaint", "pk_pill_hud")
        hook.Add("HUDPaint", "pk_pill_hud", function(...)
            if isStalkerPill(mapped(LocalPlayer())) then return end
            return __blastStalkerPillOriginalPillHud(...)
        end)
    end
    timer.Simple(0, wrapBaseHud)
    hook.Add("InitPostEntity", "blast_stalkerpill_wrap_base_hud", wrapBaseHud)

    hook.Add("HUDPaint", "blast_stalkerpill_hud", function()
        local ent = mapped(LocalPlayer())
        if not isStalkerPill(ent) then return end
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
        local abilityRadius = size * 0.25
        local orbit = size * 0.92 + abilityRadius + 8
        local abilities = {
            {angle = -95, material = grabMaterial, cooldownKey = "spu_grab_cd", cooldown = function() return CFG.grab_cooldown end},
            {angle = -57, material = killMaterial, cooldownKey = CD_EXEC, cooldown = function() return math.max(CFG.execution_cooldown, KILL_DURATION) end},
            {angle = -19, material = muteMaterial, cooldownKey = "spu_voice_cd", cooldown = function() return CFG.voice_cooldown end, requiresCarry = true, toggleLabel = true, active = function() return ent:GetNWBool("spu_muted") end},
            {angle = 19, material = revealIconMaterial, cooldownKey = "spu_reveal_cd", cooldown = function() return CFG.reveal_cooldown end, active = function() return ent:GetNWBool("spu_reveal") end},
        }
        for _, ability in ipairs(abilities) do
            local angle = math.rad(ability.angle)
            drawAbility(x + math.cos(angle) * orbit, y + math.sin(angle) * orbit, abilityRadius, ent, ability)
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
            local spacing = math.min(w * 0.24, 400 * scale)
            local firstX = w * 0.5 - spacing * (#infoCards - 1) * 0.5
            for cardIndex, card in ipairs(infoCards) do
                local x, y = firstX + (cardIndex - 1) * spacing, 105 * scale
                circle(x, y, 92 * scale, Color(48, 48, 54, alpha * 0.55))
                for radius = 92, 98 do surface.DrawCircle(x, y, radius * scale, Color(UI_COLOR.r, UI_COLOR.g, UI_COLOR.b, alpha)) end
                local iconSize = 142 * scale * card.iconScale
                drawAbilityIcon(card.icon, x, y, iconSize, Color(255, 255, 255, alpha))
                draw.SimpleText(card.title, "BlastStalkerPillAbilityTitle", x, 235 * scale, Color(205, 205, 212, alpha), TEXT_ALIGN_CENTER)
                local keyY, keySize = 275 * scale, 78 * scale
                if card.key == "M1" or card.key == "M2" then
                    surface.SetMaterial(card.key == "M1" and mouse1Material or mouse2Material)
                    surface.SetDrawColor(255, 255, 255, alpha)
                    surface.DrawTexturedRect(x - keySize * 0.5, keyY, keySize, keySize)
                else
                    surface.SetMaterial(keycapMaterial)
                    surface.SetDrawColor(255, 255, 255, alpha)
                    surface.DrawTexturedRect(x - keySize * 0.5, keyY, keySize, keySize)
                    local keyFont = #card.key > 2 and "BlastStalkerPillAbilityDesc" or "BlastStalkerPillAbilityTitle"
                    draw.SimpleText(card.key, keyFont, x, keyY + keySize * 0.48, Color(25, 25, 28, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
                for lineIndex, line in ipairs(wrapText(card.description, "BlastStalkerPillAbilityDesc", math.min(330 * scale, spacing - 20))) do
                    draw.SimpleText(line, "BlastStalkerPillAbilityDesc", x, 380 * scale + (lineIndex - 1) * 25 * scale, Color(238, 238, 242, alpha), TEXT_ALIGN_CENTER)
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

    hook.Add("Think", "blast_stalkerpill_info_panel", function()
        local ply = LocalPlayer()
        local hasPill = IsValid(ply) and ply:Alive() and isStalkerPill(mapped(ply))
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

    hook.Add("PopulateToolMenu", "blast_stalkerpill_config_menu", function()
        spawnmenu.AddToolCategory("Utilities", "Blastnit Pills", "Blastnit Pills")
        spawnmenu.AddToolMenuOption("Utilities", "Blastnit Pills", "BlastnitPills_StalkerPill", "Stalker", "", "", function(panel)
            panel:ClearControls()
            configSection(panel, "First-Person View", "These settings affect only your view.")
            local localShowModel = configCheck(panel, "Show Stalker Model in First Person", firstPersonShowModel:GetBool())
            localShowModel:SetConVar("blast_stalkerpill_fp_show_model")
            local localForward = configSlider(panel, "Head Camera Forward", -60, 120, 1, firstPersonForward:GetFloat())
            localForward:SetConVar("blast_stalkerpill_fp_forward")
            local localRight = configSlider(panel, "Head Camera Right", -80, 80, 1, firstPersonRight:GetFloat())
            localRight:SetConVar("blast_stalkerpill_fp_right")
            local localUp = configSlider(panel, "Head Camera Up", -80, 80, 1, firstPersonUp:GetFloat())
            localUp:SetConVar("blast_stalkerpill_fp_up")
            local resetLocal = vgui.Create("DButton")
            resetLocal:SetText("Reset Local First-Person View")
            resetLocal:SetTall(28)
            styleText(resetLocal)
            resetLocal.DoClick = function()
                RunConsoleCommand("blast_stalkerpill_fp_show_model", "0")
                RunConsoleCommand("blast_stalkerpill_fp_forward", "12")
                RunConsoleCommand("blast_stalkerpill_fp_right", "0")
                RunConsoleCommand("blast_stalkerpill_fp_up", "0")
                localShowModel:SetValue(0)
                localForward:SetValue(12)
                localRight:SetValue(0)
                localUp:SetValue(0)
            end
            panel:AddItem(resetLocal)

            local controls, sliders, checks = {}, {}, {}
            local groups = {
                {title = "Core", specs = {{"health", "Health", 1, 100000, 0}, {"model_scale", "Model Scale", 0.1, 5, 2}}},
                {title = "Breathing", description = "Quiet breathing repeats while Stalker is alive, including during a kill. Volume 0 disables it; pause 0 repeats without an added gap.", specs = {
                    {"breathing_volume", "Breathing volume (0-1)", 0, 1, 2},
                    {"breathing_pause", "Pause between clips (seconds)", 0, 5, 2},
                }},
                {title = "Movement and Camera", specs = {
                    {"walk_speed", "Walk Speed", 1, 1500, 0}, {"run_speed", "Run Speed", 1, 1800, 0},
                    {"crouched_speed", "Crouched Speed", 1, 1500, 0}, {"camera_distance", "Third-person Distance", 40, 800, 0},
                    {"camera_height", "Camera Height", -100, 300, 0},
                }, description = "Walk and Shift sprint use standing animations. R only reveals enemies.", checks = {{"rotate_to_aim", "Rotate Stalker Toward Aim"}}},
                {title = "Movement Animation", description = "Match the leg animation to movement. Higher values slow the legs; lower values speed them up.", specs = {
                    {"walk_anim_speed", "Walk animation calibration", 20, 2000, 0},
                    {"run_anim_speed", "Run animation calibration", 20, 2000, 0},
                    {"crouch_anim_speed", "Crouch animation calibration", 20, 2000, 0},
                }},
                {title = "M1 / Capture", description = "Adjust how close and how high the victim hangs from the hand.", specs = {
                    {"grab_range", "Grab range", 32,240,0}, {"grab_cooldown", "Grab cooldown",0.6,30,1}, {"carry_speed", "Carry speed",1,700,0},
                    {"head_grab_forward_offset", "Held victim: forward / back",-60,60,1},
                    {"head_grab_right_offset", "Held victim: left / right",-60,60,1},
                    {"head_grab_up_offset", "Held victim: height",-60,60,1},
                    {"held_ragdoll_follow_rate", "Body follow rate (lower = heavier)",0.5,30,2},
                    {"carry_forward", "Hand grip: forward / back",-80,120,1}, {"carry_right", "Hand grip: left / right",-80,80,1}, {"carry_up", "Hand grip: height",-30,120,1}}},
                {title = "M2 / Execution", description = "Adjust the execution, blood effects and the victim's view. The victim dies at the end of their animation.", specs = {
                    {"execution_range", "Target Range", 32, 600, 0}, {"execution_damage", "Lethal Damage", 1, 1000000, 0},
                    {"execution_cooldown", "Cooldown", 0, 120, 2},
                    {"victim_forward_offset", "Victim: forward / back", -256, 256, 1}, {"victim_yaw_offset", "Victim: facing direction", -180, 180, 0},
                    {"execution_ragdoll_z_offset", "Body: height", -24, 48, 1},
                    {"execution_gib_count", "Body fragments: amount", 0, 12, 0},
                    {"execution_gib_lifetime", "Body fragments: lifetime (seconds)", 1, 60, 1},
                    {"execution_gore_lead_frames", "Blood burst advance (frames; 60 = 1 second)", 0, 60, 0},
                    {"execution_camera_ground_clearance", "Victim view: minimum height above ground", 8, 96, 1},
                }, checks = {{"use_camera_bone", "Use cinematic view for the victim"}, {"execution_sound", "Play execution sound"},
                    {"execution_split_pose", "Keep the torn body pose after death"},
                    {"execution_gore", "Blood burst and body fragments"}}},
                {title = "G / Silence", description = "Muted victims wear a mouth gag. Adjust its fit for different characters.", specs = {
                    {"voice_cooldown", "Toggle cooldown", 0.1, 5, 1},
                    {"mute_tape_scale", "Gag size", 0.1, 3, 2},
                    {"mute_tape_forward", "Gag: forward / back", -20, 20, 2},
                    {"mute_tape_right", "Gag: left / right", -20, 20, 2},
                    {"mute_tape_up", "Gag: height", -20, 20, 2},
                    {"mute_tape_pitch", "Gag: tilt up / down", -180, 180, 1},
                    {"mute_tape_yaw", "Gag: turn left / right", -180, 180, 1},
                    {"mute_tape_roll", "Gag: sideways tilt", -180, 180, 1},
                }, checks = {{"mute_on_grab", "Mute on capture"}}},
                {title = "R / Reveal", description = "Toggle living enemy silhouettes through walls without changing movement or speed.", specs = {{"reveal_cooldown", "Reveal toggle cooldown", 0.1, 5, 1}}},
                {title = "Debug", description = "Optional tools for testing the execution. Preview requires a superadmin and cheats enabled.", checks = {{"debug_execution", "Execution Debug Logging"}, {"debug_preview", "Enable execution preview"}}},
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
                local values = {config_version = CONFIG_VERSION}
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
            configSection(panel, "Actions", "Admins can save settings for everyone. Changes apply immediately and are kept for the next session.")
            local save = vgui.Create("DButton")
            save:SetText("Save Config")
            save:SetTall(28)
            styleText(save)
            save.DoClick = function()
                if not LocalPlayer():IsAdmin() then notification.AddLegacy("Stalker config requires admin access.", NOTIFY_ERROR, 4) return end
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
            local preview = panel:Button("Execution preview: play / pause / seek", "blast_stalkerpill_debug_kill_camera", "0")
        end)
    end)

    local captureVisibility = setmetatable({}, {__mode = "k"})
    net.Receive(NET_CAPTURE_VISIBILITY, function()
        local victim, active = net.ReadEntity(), net.ReadBool()
        if IsValid(victim) then captureVisibility[victim] = active end
        if victim == LocalPlayer() then capturedCameraState = nil end
    end)
    local function isHeld(ply)
        if not IsValid(ply) then return false end
        -- Explicit release overrides stale NW fields until they catch up.
        if captureVisibility[ply] ~= nil then return captureVisibility[ply] end
        if IsValid(ply:GetNWEntity("spu_captor")) then return true end
        for _, holder in ipairs(ents.FindByClass("pill_ent_costume")) do
            if isStalkerPill(holder) and holder:GetNWEntity("spu_victim") == ply then return true end
        end
        return false
    end

    local upperBodyLayers = {}

    hook.Add("DrawPhysgunBeam", "blast_stalkerpill_hide_captured_physgun", function(ply)
        -- This hook suppresses both the beam and the idle glow sprite.
        if isHeld(ply) then return false end
        if not IsValid(ply) then return end
        local state = EXECUTIONS[ply]
        if (state and state.endsAt > CurTime()) or ply:GetNWFloat(EXEC_UNTIL_NW, 0) > CurTime() then return false end
        local ent = mapped(ply)
        if isStalkerPill(ent) and ent:GetNWFloat(EXEC_ATTACKER_UNTIL_NW, 0) > CurTime() then return false end
    end)

    local function removeUpperBodyLayer(model, state)
        state = state or upperBodyLayers[model]
        if not state then return end
        if IsValid(model) and state.callback then
            model:RemoveCallback("BuildBonePositions", state.callback)
            model.stalkerUpperBodyCallback = nil
            model.stalkerUpperBodySampler = nil
            model:InvalidateBoneCache()
        end
        removeGrabSampler(state.ent)
        upperBodyLayers[model] = nil
    end

    -- Retire callbacks left by AutoRefresh before installing the new layer.
    for _, ent in ipairs(ents.FindByClass("pill_ent_costume")) do
        if not isStalkerPill(ent) then continue end
        local model = puppet(ent)
        if IsValid(model) then
            if model.stalkerUpperBodyCallback then model:RemoveCallback("BuildBonePositions", model.stalkerUpperBodyCallback) end
            if IsValid(model.stalkerUpperBodySampler) then model.stalkerUpperBodySampler:Remove() end
            model.stalkerUpperBodyCallback, model.stalkerUpperBodySampler = nil, nil
        end
        removeGrabSampler(ent)
    end

    local function updateUpperBodyLayers()
        local seen = {}
        for _, ent in ipairs(ents.FindByClass("pill_ent_costume")) do
            if not isStalkerPill(ent) then continue end
            local model = puppet(ent)
            if not IsValid(model) then continue end
            local sampler, weight = prepareGrabSampler(ent, model)
            if not IsValid(sampler) then removeUpperBodyLayer(model) continue end
            seen[model] = true
            local state = upperBodyLayers[model]
            if not state then
                state = {ent = ent}
                upperBodyLayers[model] = state
                state.callback = model:AddCallback("BuildBonePositions", function(target)
                    if not IsValid(state.ent) or not IsValid(state.sampler)
                        or not IsValid(state.ent:GetNWEntity("spu_victim"))
                        or state.ent:GetNWFloat(EXEC_ATTACKER_UNTIL_NW, 0) > CurTime() then return end
                    for bone, matrix in pairs(composeGrabArms(target, state.sampler, state.weight)) do
                        target:SetBoneMatrix(bone, matrix)
                    end
                end)
                model.stalkerUpperBodyCallback = state.callback
            end
            state.sampler, state.weight = sampler, weight
            model.stalkerUpperBodySampler = sampler
            model:InvalidateBoneCache()
        end
        for model, state in pairs(upperBodyLayers) do
            if not IsValid(model) or not seen[model] then removeUpperBodyLayer(model, state) end
        end
    end
    hook.Add("Think", "blast_stalkerpill_upper_body_animation_layers", updateUpperBodyLayers)
    hook.Remove("PreDrawOpaqueRenderables", "blast_stalkerpill_upper_body_before_draw")

    -- DREX's separate visual model: copy the untouched server ragdoll pose
    -- relative to its head, then anchor it to the current rendered hand. Smooth
    -- only the body-relative motion; never interpolate the grip point itself.
    local heldRagdolls = setmetatable({}, {__mode = "k"})
    local releasedTapePlayers = setmetatable({}, {__mode = "k"})
    local muteTapeMaterial = Material("models/debug/debugwhite")
    local function removeMuteTape(rag)
        if IsValid(rag.stalkerMuteTape) then rag.stalkerMuteTape:Remove() end
        rag.stalkerMuteTape = nil
    end
    local function muteTapeFrame(visual)
        local eyes = visual:LookupAttachment("eyes")
        local attachment = eyes and eyes > 0 and visual:GetAttachment(eyes)
        if attachment and isvector(attachment.Pos) and isangle(attachment.Ang) then return attachment.Pos, attachment.Ang end
        local head = visual:LookupBone("ValveBiped.Bip01_Head1") or visual:LookupBone("Head")
        local matrix = head and visual:GetBoneMatrix(head)
        if not matrix then return end
        local ang = matrix:GetAngles()
        -- ValveBiped head local X runs up the skull; convert to face axes.
        ang:RotateAroundAxis(ang:Up(), -90)
        ang:RotateAroundAxis(ang:Forward(), 90)
        return matrix:GetTranslation() + ang:Up() * 3, ang
    end
    local function drawMuteTape(rag, visual)
        local eyesPos, eyesAng = muteTapeFrame(visual)
        if not eyesPos then removeMuteTape(rag) return end
        local scale = visual:GetModelScale()
        local pos, ang = LocalToWorld(Vector(CFG.mute_tape_forward, CFG.mute_tape_right, CFG.mute_tape_up) * scale,
            Angle(CFG.mute_tape_pitch, CFG.mute_tape_yaw, CFG.mute_tape_roll), eyesPos, eyesAng)
        if file.Exists(MUTE_TAPE_MODEL, "GAME") then
            local tape = rag.stalkerMuteTape
            if not IsValid(tape) then
                tape = ClientsideModel(MUTE_TAPE_MODEL, RENDERGROUP_OPAQUE)
                if not IsValid(tape) then return end
                tape:SetNoDraw(true)
                rag.stalkerMuteTape = tape
            end
            tape:SetPos(pos)
            tape:SetAngles(ang)
            tape:SetModelScale(CFG.mute_tape_scale * scale, 0)
            tape:SetupBones()
            tape:DrawModel()
        else
            -- Visual fallback if the client's local gag files are missing.
            -- Four explicit corners retain head roll instead of facing the camera.
            removeMuteTape(rag)
            local center = pos + eyesAng:Forward() * 3 * scale
            local side = eyesAng:Right() * 4 * CFG.mute_tape_scale * scale
            local up = eyesAng:Up() * 1.3 * CFG.mute_tape_scale * scale
            render.SetMaterial(muteTapeMaterial)
            local a,b,c,d = center-side+up, center+side+up, center+side-up, center-side-up
            render.DrawQuad(a,b,c,d,Color(65,65,65))
            render.DrawQuad(d,c,b,a,Color(65,65,65))
        end
    end
    local function showReleasedTape(ply)
        return IsValid(ply) and ply:Alive() and ply:GetNWBool("spu_voice_muted", false)
            and not isHeld(ply) and not isSpectatorLike(ply)
            and ply:GetNWFloat(EXEC_UNTIL_NW, 0) <= CurTime()
    end
    hook.Add("PostPlayerDraw", "blast_stalkerpill_released_mouth_tape", function(ply)
        if not showReleasedTape(ply) then return end
        releasedTapePlayers[ply] = true
        drawMuteTape(ply, ply)
    end)
    hook.Add("Think", "blast_stalkerpill_released_tape_cleanup", function()
        for ply in pairs(releasedTapePlayers) do
            if not showReleasedTape(ply) then
                removeMuteTape(ply)
                releasedTapePlayers[ply] = nil
            end
        end
    end)
    hook.Add("EntityRemoved", "blast_stalkerpill_released_tape_removed", function(ply)
        if releasedTapePlayers[ply] then removeMuteTape(ply) releasedTapePlayers[ply] = nil end
    end)
    hook.Add("PostDrawOpaqueRenderables", "blast_stalkerpill_muted_mouth_tape", function(depth, skybox)
        if depth or skybox then return end
        for rag in pairs(heldRagdolls) do
            if not IsValid(rag) then removeMuteTape(rag) continue end
            local victim = rag:GetNWEntity(GRAB_RAGDOLL_SOURCE_NW)
            local holder = rag:GetNWEntity(GRAB_RAGDOLL_HOLDER_NW)
            local visual = rag.stalkerHeldVisual
            if IsValid(victim) and victim:Alive() and victim:GetNWBool("spu_voice_muted", false)
                and isStalkerPill(holder) and holder:GetNWEntity("spu_victim") == victim
                and IsValid(visual) and holder:GetNWFloat(EXEC_ATTACKER_UNTIL_NW, 0) <= CurTime() then
                drawMuteTape(rag, visual)
            else
                removeMuteTape(rag)
            end
        end
    end)
    local silentPhysics = setmetatable({}, {__mode = "k"})
    local function silenceHeldRagdoll(rag)
        -- Cover any client physics objects as well as the server material set
        -- at creation. Keep collision/physical behavior intact in both realms.
        for index = 0, rag:GetPhysicsObjectCount() - 1 do
            local phys = rag:GetPhysicsObjectNum(index)
            if IsValid(phys) and not silentPhysics[phys] then
                phys:SetMaterial("gmod_silent")
                silentPhysics[phys] = true
            end
        end
    end
    local function removeHeldVisual(rag)
        if not rag then return end
        removeMuteTape(rag)
        if IsValid(rag.stalkerHeldVisual) then rag.stalkerHeldVisual:Remove() end
        rag.stalkerHeldVisual = nil
        if IsValid(rag) then rag:SetNoDraw(false) end
    end

    local function prepareHeldRagdoll(rag)
        if not IsValid(rag) or not rag:GetNWBool(GRAB_RAGDOLL_MARKER_NW, false) or heldRagdolls[rag] then return end
        heldRagdolls[rag] = true
        silenceHeldRagdoll(rag)
        -- Retire the previous in-place correction, including after AutoRefresh.
        if rag.stalkerGrabRenderCallback then
            rag:RemoveCallback("BuildBonePositions", rag.stalkerGrabRenderCallback)
            rag.stalkerGrabRenderCallback = nil
            rag:InvalidateBoneCache()
        end
        removeHeldVisual(rag)
        rag.GetPlayerColor = function(self) return self:GetNWVector(GRAB_RAGDOLL_COLOR_NW, Vector(1, 1, 1)) end
    end

    local function getHeldVisual(rag)
        if IsValid(rag.stalkerHeldVisual) then return rag.stalkerHeldVisual end
        local visual = ClientsideModel(rag:GetModel(), RENDERGROUP_OPAQUE)
        if not IsValid(visual) then return end
        visual:SetNoDraw(false)
        visual:DrawShadow(true)
        visual:SetLOD(0)
        copyAppearance(rag, visual)
        visual:SetRenderBounds(rag:OBBMins() - Vector(80, 80, 120), rag:OBBMaxs() + Vector(80, 80, 80))
        visual:AddCallback("BuildBonePositions", function(target, count)
            local source, anchor, sourceHead = target.stalkerSourceRagdoll, target.stalkerHeadAnchor, target.stalkerSourceHead
            if not IsValid(source) or not isvector(anchor) or not isvector(sourceHead) then return end
            target.stalkerSmoothedBones = target.stalkerSmoothedBones or {}
            local frame = FrameNumber()
            local advance = target.stalkerSmoothFrame ~= frame
            target.stalkerSmoothFrame = frame
            local blend = 1 - math.exp(-CFG.held_ragdoll_follow_rate * math.max(FrameTime(), 0.001))
            for bone = 0, math.min(count or target:GetBoneCount(), source:GetBoneCount()) - 1 do
                local matrix = source:GetBoneMatrix(bone)
                if not matrix or target:GetBoneName(bone) == "__INVALIDBONE__" then continue end
                local relative = matrix:GetTranslation() - sourceHead
                local ang = matrix:GetAngles()
                local state = target.stalkerSmoothedBones[bone]
                if not state then
                    state = {relative = relative, ang = ang}
                    target.stalkerSmoothedBones[bone] = state
                elseif advance then
                    state.relative = LerpVector(blend, state.relative, relative)
                    state.ang = LerpAngle(blend, state.ang, ang)
                end
                local result = Matrix()
                result:SetTranslation(anchor + state.relative)
                result:SetAngles(state.ang)
                result:SetScale(matrix:GetScale())
                target:SetBoneMatrix(bone, result)
            end
        end)
        rag.stalkerHeldVisual = visual
        return visual
    end

    updateHeldRagdollVisuals = function(_, drawingSkybox)
        if drawingSkybox then return end
        -- Called after attacker render locks, in one ordered render hook.
        updateUpperBodyLayers()
        for _, holder in ipairs(ents.FindByClass("pill_ent_costume")) do
            if isStalkerPill(holder) then prepareHeldRagdoll(holder:GetNWEntity("spu_grab_ragdoll")) end
        end
        for rag in pairs(heldRagdolls) do
            if not IsValid(rag) then removeHeldVisual(rag) heldRagdolls[rag] = nil continue end
            silenceHeldRagdoll(rag) -- also handles physics objects arriving late
            local holder = rag:GetNWEntity(GRAB_RAGDOLL_HOLDER_NW)
            local source = rag:GetNWEntity(GRAB_RAGDOLL_SOURCE_NW)
            local model = isStalkerPill(holder) and puppet(holder)
            if not IsValid(model) or not IsValid(source) or holder:GetNWEntity("spu_victim") ~= source
                or holder:GetNWFloat(EXEC_ATTACKER_UNTIL_NW, 0) > CurTime() then removeHeldVisual(rag) continue end
            model:SetupBones()
            local hand = model:LookupBone(GRAB_ANCHOR_BONE)
            local handMatrix = hand and model:GetBoneMatrix(hand)
            rag:InvalidateBoneCache()
            rag:SetupBones()
            local head = rag:LookupBone("ValveBiped.Bip01_Head1") or rag:LookupBone("Head")
            local headMatrix = head and rag:GetBoneMatrix(head)
            if not handMatrix or not headMatrix then removeHeldVisual(rag) continue end
            local visual = getHeldVisual(rag)
            if not IsValid(visual) then rag:SetNoDraw(false) continue end
            local controller = holder.GetPillUser and holder:GetPillUser() or nil
            local heading = IsValid(controller) and Angle(0, controller:EyeAngles().y, 0) or model:GetAngles()
            local anchor = grabHandOffset(handMatrix:GetTranslation(), handMatrix:GetAngles(), model:GetModelScale(), heading)
            visual.stalkerSourceRagdoll = rag
            visual.stalkerHeadAnchor = anchor
            visual.stalkerSourceHead = headMatrix:GetTranslation()
            visual:SetPos(anchor)
            visual:InvalidateBoneCache()
            visual:SetupBones()
            rag:SetNoDraw(true)
        end
    end
    hook.Add("NetworkEntityCreated", "blast_stalkerpill_grab_ragdoll_visual", function(rag)
        timer.Simple(0, function() prepareHeldRagdoll(rag) end)
    end)
    local nextRagdollScan = 0
    hook.Add("Think", "blast_stalkerpill_grab_ragdoll_scan", function()
        if CurTime() < nextRagdollScan then return end
        nextRagdollScan = CurTime() + 0.25
        for _, rag in ipairs(ents.FindByClass("prop_ragdoll")) do prepareHeldRagdoll(rag) end
    end)
    hook.Add("EntityRemoved", "blast_stalkerpill_grab_visual_cleanup", function(removed)
        for model, state in pairs(upperBodyLayers) do
            if removed == model or removed == state.ent then removeUpperBodyLayer(model, state) end
        end
        if heldRagdolls[removed] then removeHeldVisual(removed) heldRagdolls[removed] = nil end
        for rag in pairs(heldRagdolls) do
            if IsValid(rag) and (rag:GetNWEntity(GRAB_RAGDOLL_HOLDER_NW) == removed or rag:GetNWEntity(GRAB_RAGDOLL_SOURCE_NW) == removed) then
                removeHeldVisual(rag)
            end
        end
    end)
    hook.Add("PrePlayerDraw", "blast_stalkerpill_hide_captured_player", function(ply)
        if isHeld(ply) then return true end
    end)

    hook.Add("CalcView", "StalkerPill.CapturedCalcView", capturedCameraView)

    hook.Add("HUDPaint", "StalkerPill.CarryStatus", function()
        local ply = LocalPlayer()
        if not IsValid(ply) or not ply:Alive() or not ply:GetNWBool("spu_voice_muted") then return end
        local radius = math.Clamp(ScrH() * 0.033, 22, 38)
        local x, y = ScrW() * 0.5, ScrH() - radius - 24
        circle(x, y, radius, Color(20, 20, 23, 245))
        for line = 0, 2 do surface.DrawCircle(x, y, radius + line, color_white) end
        local iconSize = radius * 1.5
        surface.SetMaterial(muteMaterial)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.DrawTexturedRect(x - iconSize * 0.5, y - iconSize * 0.5, iconSize, iconSize)
    end)
end

pk_pills.packStart("Stalker", "blast_stalkerpill_pack", "pills/pill_blast_stalkerpill.png")

pk_pills.register(FORM, {
    printName = "Stalker",
    side = "blast_stalkerpill_pack",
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
        run = "Sprint2legs",
        grab = "Grab", carry = "GIdle", carry_walk = "CarryWalk", carry_run = "CarryRun",
        crouch = "FourleggedIdle",
        crouch_walk = "FourLeggedWalk",
        kill = "Kill",
    }},
    initialize = function(ply, ent)
        if not SERVER then return end
        ent:SetNWFloat(CD_EXEC, 0)
        ent:SetNWFloat(EXEC_ATTACKER_UNTIL_NW, 0)
        ent:SetNWInt(DEBUG_CAMERA_FRAME_NW, -1)
        ent:SetNWBool(DEBUG_CAMERA_ACTIVE_NW, false)
        ent:CallOnRemove("blast_stalkerpill_execution_cleanup", function(removed)
            if stopExecution then stopExecution(removed, true) end
        end)
        applyConfig()
        ply:SetMaxHealth(CFG.health)
        ply:SetHealth(CFG.health)
    end,
    attack = {mode = "trigger", func = function(ply, ent) if SERVER then grabTarget(ply, ent) end end},
    attack2 = {mode = "trigger", func = function(ply, ent)
        if not SERVER or executionBlocked(ply, ent) then return end
        local victim = ent:GetNWEntity("spu_victim")
        if not IsValid(victim) then victim = findExecutionTarget(ply, ent) end
        if IsValid(victim) and startExecution then startExecution(ply, ent, victim) end
    end},
    reload = function(ply, ent)
        if SERVER then toggleReveal(ply, ent) end
    end,
})

local function playerExecutionLocked(ply)
    if not IsValid(ply) then return false end
    if ply:GetNWFloat(EXEC_UNTIL_NW, 0) > CurTime() then return true end
    local ent = mapped(ply)
    return isStalkerPill(ent) and (ent:GetNWFloat(EXEC_ATTACKER_UNTIL_NW, 0) > CurTime()
        or ent:GetNWBool(DEBUG_CAMERA_ACTIVE_NW, false))
end

-- Remove hooks left alive by older hot-reloaded speed implementations.
hook.Remove("SetupMove", "blast_stalkerpill_predator_sprint")
hook.Remove("SetupMove", "blast_stalkerpill_acceleration_movement")
hook.Remove("PlayerButtonDown", "blast_stalkerpill_acceleration_key_down")
hook.Remove("PlayerButtonUp", "blast_stalkerpill_acceleration_key_up")
hook.Remove("PlayerDeath", "blast_stalkerpill_acceleration_death_cleanup")
hook.Remove("Think", "blast_stalkerpill_run_animation_rate")
hook.Remove("Think", "blast_stalkerpill_acceleration_animation_rate")

-- Enhanced Parakeet normally changes from Walk to Run only after the current
-- velocity exceeds the average of both configured speeds.  StalkerPill's very
-- high run speed makes that threshold far too high, so Shift must explicitly
-- request the form's existing Run sequence while the player is moving.
hook.Add("SetupMove", "blast_stalkerpill_sprint_animation_select", function(ply, move)
    local ent = mapped(ply)
    if not isStalkerPill(ent) or playerExecutionLocked(ply) or ply:Crouching()
        or not ply:IsOnGround() then return end
    if bit.band(move:GetButtons(), IN_SPEED) == 0 then return end
    if math.abs(move:GetForwardSpeed()) + math.abs(move:GetSideSpeed()) <= 1 then return end

    ent.tickAnim = "run"
end)

hook.Add("SetupMove", "blast_stalkerpill_execution_movement_lock", function(ply, move)
    if not playerExecutionLocked(ply) then return end
    move:SetForwardSpeed(0)
    move:SetSideSpeed(0)
    move:SetUpSpeed(0)
    move:SetButtons(0)
    move:SetVelocity(vector_origin)
    move:SetMaxSpeed(0.1)
    move:SetMaxClientSpeed(0.1)
end)

hook.Add("StartCommand", "blast_stalkerpill_execution_command_lock", function(ply, command)
    if not playerExecutionLocked(ply) then return end
    command:ClearMovement()
    command:SetButtons(0)
end)

hook.Add("PlayerSwitchWeapon", "blast_stalkerpill_execution_weapon_lock", function(ply)
    if playerExecutionLocked(ply) then return true end
end)

hook.Add("PlayerUse", "blast_stalkerpill_execution_use_lock", function(ply)
    if playerExecutionLocked(ply) then return false end
end)

hook.Add("CanPlayerSuicide", "blast_stalkerpill_execution_suicide_lock", function(ply)
    if playerExecutionLocked(ply) then return false end
end)

hook.Add("PlayerFootstep", "blast_stalkerpill_mute_player_steps", function(ply)
    if isStalkerPill(mapped(ply)) then return true end
end)

if SERVER then
    hook.Add("CalcMainActivity", "StalkerPill.ServerVictimActivity", function(ply)
        if not ply:GetNW2Bool(EXEC_ANIM_NW) then return end
        local sequence = ply:LookupSequence(WOS_SEQUENCE)
        if sequence and sequence >= 0 then return -1, sequence end
    end)
end

hook.Remove("PlayerButtonDown", "StalkerPill.Gait") -- AutoRefresh cleanup
hook.Remove("PlayerButtonDown", "blast_stalkerpill_reveal_toggle") -- old G binding
hook.Add("PlayerButtonDown", "blast_stalkerpill_voice_toggle", function(ply, key)
    if key == KEY_G and SERVER then
        local ent = mapped(ply)
        if isStalkerPill(ent) and toggleVoice then toggleVoice(ply, ent) end
    end
end)

local function isPlayerHeld(ply)
    return IsValid(ply) and IsValid(ply:GetNWEntity("spu_captor"))
end

hook.Add("EntityEmitSound", "blast_stalkerpill_silent_held_ragdoll", function(data)
    local name = string.lower(data.OriginalSoundName or data.SoundName or "")
    if name == "ds.stalkerpill.walkstep" or name == "ds.stalkerpill.runstep"
        or name == "stalkerpill.grabplaceholder" then return false end
    local ent = data.Entity
    if IsValid(ent) and (ent:GetNWBool(GRAB_RAGDOLL_MARKER_NW, false) or ent:GetNWBool(EXEC_GIB_NW, false)) then return false end
end)

hook.Add("StartCommand", "StalkerPill.CaptureCommand", function(ply, cmd)
    if isPlayerHeld(ply) then
        cmd:ClearMovement()
        cmd:ClearButtons()
        return
    end
    local ent = mapped(ply)
    if not isStalkerPill(ent) then return end
    if IsValid(ent:GetNWEntity("spu_victim")) then
        cmd:RemoveKey(IN_DUCK)
        cmd:RemoveKey(IN_JUMP)
        cmd:RemoveKey(IN_USE)
    end
end)

hook.Add("SetupMove", "StalkerPill.CaptureMovement", function(ply, move)
    if isPlayerHeld(ply) then
        move:SetOrigin(ply:GetNWVector("spu_carry_pos", ply:GetPos()))
        move:SetVelocity(vector_origin)
        move:SetMaxSpeed(0)
        move:SetMaxClientSpeed(0)
        move:SetForwardSpeed(0)
        move:SetSideSpeed(0)
        move:SetUpSpeed(0)
        move:SetButtons(0)
        return
    end
    local ent = mapped(ply)
    if not isStalkerPill(ent) or playerExecutionLocked(ply) then return end
    if IsValid(ent:GetNWEntity("spu_victim")) then
        move:SetMaxSpeed(CFG.carry_speed)
        move:SetMaxClientSpeed(CFG.carry_speed)
    end
end)

for event, result in pairs({PlayerSwitchWeapon=true, PlayerUse=false, CanPlayerSuicide=false, CanTool=false, CanProperty=false, PlayerSpawnProp=false, PlayerSpawnSENT=false, PlayerSpawnNPC=false, PlayerSpawnVehicle=false}) do
    hook.Add(event, "StalkerPill.CapturedActions", function(ply) if isPlayerHeld(ply) then return result end end)
end

for event, result in pairs({CanTool=false, CanProperty=false, PlayerSpawnProp=false, PlayerSpawnSENT=false, PlayerSpawnNPC=false, PlayerSpawnVehicle=false}) do
    hook.Add(event, "StalkerPill.ExecutionActions", function(ply) if playerExecutionLocked(ply) then return result end end)
end
