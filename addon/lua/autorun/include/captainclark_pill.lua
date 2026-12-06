AddCSLuaFile()

local FORM_CAPTAIN_CLARK = "pill_blast_captainclark"
local CAPTAIN_MODEL = "models/blast/captainclark/CaptainClark.mdl"
local CAPTAIN_CONFIG_DATA = "blastnit/captainclark_config.json"
local CAPTAIN_NET_SYNC = "blast_captainclark_sync_config"
local CAPTAIN_NET_SAVE = "blast_captainclark_save_config"
local CAPTAIN_BUSY_NW = "blast_captainclark_busy_until"
local CAPTAIN_COOLDOWN_NW = "blast_captainclark_attack_cooldown"
local CAPTAIN_COOLDOWN_START_NW = "blast_captainclark_attack_cooldown_start"
local CAPTAIN_HIGHLIGHT_START_NW = "blast_captainclark_highlight_start"
local CAPTAIN_HIGHLIGHT_UNTIL_NW = "blast_captainclark_highlight_until"
local CAPTAIN_HIGHLIGHT_COOLDOWN_NW = "blast_captainclark_highlight_cooldown"
local CAPTAIN_EXEC_TARGET_NW = "blast_captainclark_execution_target"
local CAPTAIN_EXEC_UNTIL_NW = "blast_captainclark_execution_until"
local CAPTAIN_RAGDOLL_COLOR_NW = "blast_captainclark_ragdoll_playercolor"
local CAPTAIN_RAGDOLL_MARKER_NW = "blast_captainclark_execution_ragdoll"
local CAPTAIN_RAGDOLL_SOURCE_NW = "blast_captainclark_ragdoll_source"
local CAPTAIN_EXEC_DURATION = 347 / 60
local CAPTAIN_SYNC_INTERVAL = 0.02
local CAPTAIN_CAMERA_BASE_HEIGHT = 28
local CAPTAIN_HIGHLIGHT_PULSE_TIME = 1.35

local CAPTAIN_DEFAULT_CONFIG = {
    health = 2600,
    model_scale = 1,
    walk_speed = 92,
    run_speed = 285,
    ducked_speed = 68,
    attack_range = 125,
    ragdoll_grab_range = 180,
    attack_cooldown = 6.25,
    execution_damage = 10000,
    highlight_radius = 9000,
    highlight_duration = 8,
    highlight_cooldown = 14,
    highlight_hat_enabled = true,
    execution_impact_time = 3.45,
    victim_forward_offset = 58,
    ragdoll_trigger_frame = 45,
    head_grab_forward_offset = 0,
    head_grab_right_offset = 0,
    head_grab_up_offset = 0,
    camera_distance = 200,
}

local BlastCaptainClarkConfig = table.Copy(CAPTAIN_DEFAULT_CONFIG)
local captainStopExecution
local captainStartExecution

local function captainSoundVariants(stem)
    return {
        "blast/captainclark/" .. stem .. ".wav",
        "blast/captainclark/" .. stem .. "_p2.wav",
        "blast/captainclark/" .. stem .. "_p4.wav",
        "blast/captainclark/" .. stem .. "_m2.wav",
        "blast/captainclark/" .. stem .. "_m4.wav",
    }
end

sound.Add({
    name = "DS.CAPTAINCLARK.ShoeStep",
    channel = CHAN_BODY,
    volume = 0.38,
    level = 78,
    pitch = 100,
    sound = captainSoundVariants("peg_step"),
})

sound.Add({
    name = "DS.CAPTAINCLARK.PegStep",
    channel = CHAN_BODY,
    volume = 0.44,
    level = 80,
    pitch = 100,
    sound = captainSoundVariants("shoe_step"),
})

local crawlSounds = captainSoundVariants("crawl_step1")
table.Add(crawlSounds, captainSoundVariants("crawl_step2"))
sound.Add({
    name = "DS.CAPTAINCLARK.CrawlStep",
    channel = CHAN_BODY,
    volume = 0.78,
    level = 76,
    pitch = 100,
    sound = crawlSounds,
})

sound.Add({
    name = "DS.CAPTAINCLARK.Kill",
    channel = CHAN_VOICE,
    volume = 1,
    level = 88,
    pitch = 100,
    sound = "blast/captainclark/kill.wav",
})

local function captainClampConfig(cfg)
    cfg = istable(cfg) and table.Copy(cfg) or {}
    cfg.health = math.Clamp(math.Round(tonumber(cfg.health) or CAPTAIN_DEFAULT_CONFIG.health), 1, 100000)
    cfg.model_scale = math.Clamp(tonumber(cfg.model_scale) or CAPTAIN_DEFAULT_CONFIG.model_scale, 0.1, 5)
    cfg.walk_speed = math.Clamp(tonumber(cfg.walk_speed) or CAPTAIN_DEFAULT_CONFIG.walk_speed, 1, 1500)
    cfg.run_speed = math.Clamp(tonumber(cfg.run_speed) or CAPTAIN_DEFAULT_CONFIG.run_speed, 1, 1800)
    cfg.ducked_speed = math.Clamp(tonumber(cfg.ducked_speed) or CAPTAIN_DEFAULT_CONFIG.ducked_speed, 1, 1500)
    cfg.attack_range = math.Clamp(tonumber(cfg.attack_range) or CAPTAIN_DEFAULT_CONFIG.attack_range, 32, 500)
    cfg.ragdoll_grab_range = CAPTAIN_DEFAULT_CONFIG.ragdoll_grab_range
    cfg.attack_cooldown = math.Clamp(tonumber(cfg.attack_cooldown) or CAPTAIN_DEFAULT_CONFIG.attack_cooldown, 0, 60)
    cfg.execution_damage = math.Clamp(tonumber(cfg.execution_damage) or CAPTAIN_DEFAULT_CONFIG.execution_damage, 1, 1000000)
    cfg.highlight_radius = math.Clamp(tonumber(cfg.highlight_radius) or CAPTAIN_DEFAULT_CONFIG.highlight_radius, 100, 30000)
    cfg.highlight_duration = math.Clamp(tonumber(cfg.highlight_duration) or CAPTAIN_DEFAULT_CONFIG.highlight_duration, 0.5, 30)
    cfg.highlight_cooldown = math.Clamp(tonumber(cfg.highlight_cooldown) or CAPTAIN_DEFAULT_CONFIG.highlight_cooldown, 0, 60)
    if cfg.highlight_hat_enabled == nil then
        cfg.highlight_hat_enabled = CAPTAIN_DEFAULT_CONFIG.highlight_hat_enabled
    else
        cfg.highlight_hat_enabled = tobool(cfg.highlight_hat_enabled)
    end
    cfg.execution_impact_time = CAPTAIN_DEFAULT_CONFIG.execution_impact_time
    cfg.victim_forward_offset = CAPTAIN_DEFAULT_CONFIG.victim_forward_offset
    cfg.ragdoll_trigger_frame = CAPTAIN_DEFAULT_CONFIG.ragdoll_trigger_frame
    cfg.head_grab_forward_offset = CAPTAIN_DEFAULT_CONFIG.head_grab_forward_offset
    cfg.head_grab_right_offset = CAPTAIN_DEFAULT_CONFIG.head_grab_right_offset
    cfg.head_grab_up_offset = CAPTAIN_DEFAULT_CONFIG.head_grab_up_offset
    local cameraDistance = tonumber(cfg.camera_distance) or CAPTAIN_DEFAULT_CONFIG.camera_distance
    local legacyCameraExtra = tonumber(cfg.camera_extra_distance)
    if legacyCameraExtra then cameraDistance = cameraDistance + legacyCameraExtra end
    cfg.camera_distance = math.Clamp(cameraDistance, 50, 700)
    cfg.camera_extra_distance = nil
    return cfg
end

local function captainGetConfig()
    return BlastCaptainClarkConfig or CAPTAIN_DEFAULT_CONFIG
end

local function captainGetMapped(ply)
    if not IsValid(ply) then return nil end
    if IsValid(ply.pk_pill_ent) then return ply.pk_pill_ent end
    if pk_pills and pk_pills.getMappedEnt then
        local mapped = pk_pills.getMappedEnt(ply)
        if IsValid(mapped) then return mapped end
    end
    return nil
end

local function captainIsPill(ent)
    return IsValid(ent) and ent.GetPillForm and ent:GetPillForm() == FORM_CAPTAIN_CLARK
end

local function captainGetPuppet(ent)
    if not IsValid(ent) or not ent.GetPuppet then return nil end
    local puppet = ent:GetPuppet()
    return IsValid(puppet) and puppet or nil
end

local function captainGetAnimDuration(ent, animKey)
    if not IsValid(ent) or not istable(ent.formTable) then return nil end
    local anims = ent.formTable.anims and ent.formTable.anims.default or nil
    if not istable(anims) then return nil end

    local sequenceName = anims[animKey]
    local puppet = captainGetPuppet(ent)
    if not isstring(sequenceName) or not IsValid(puppet) then return nil end

    local sequence = puppet:LookupSequence(sequenceName)
    if not sequence or sequence < 0 then return nil end
    local duration = puppet:SequenceDuration(sequence) or 0
    local rate = tonumber(anims[animKey .. "_rate"]) or 1
    if duration <= 0 then return nil end
    return duration / math.max(rate, 0.001)
end

local function captainPlayPillAnim(ent, animKey, freeze)
    if not IsValid(ent) then return end
    if ent.PillAnim then
        ent:PillAnim(animKey, freeze == true)
        if freeze == false then ent.animFreeze = false end
    else
        ent.anim = animKey
        ent.animStart = true
        ent.animFreeze = freeze == true or nil
    end
end

local function captainResumeLocomotion(ent)
    if not IsValid(ent) then return end
    ent.anim = nil
    ent.animCycle = nil
    ent.animFreeze = nil
    ent.animStart = true
    local owner = ent.GetPillUser and ent:GetPillUser() or nil
    if IsValid(owner) then
        local cfg = captainGetConfig()
        if ent.ApplyMoveSpeed and pk_pills and pk_pills.speedNormSupport then
            -- Sherlock HnS: overrides de velocidade e compatibilizacao do servidor
            ent:ApplyMoveSpeed()
        else
            owner:SetWalkSpeed(cfg.walk_speed)
            owner:SetRunSpeed(cfg.run_speed)
        end
        ent.plyFrozen = nil
    end

    local puppet = captainGetPuppet(ent)
    if IsValid(puppet) then
        puppet:SetPlaybackRate(1)
    end
end

local function captainGetModelScale(ent)
    if not IsValid(ent) then return 1 end
    local puppet = captainGetPuppet(ent)
    local scale = IsValid(puppet) and puppet:GetModelScale() or nil
    if not isnumber(scale) or scale <= 0 then
        scale = istable(ent.formTable) and tonumber(ent.formTable.modelScale) or 1
    end
    return math.max(scale or 1, 0.01)
end

local function captainApplyScaledCamera(ent)
    if not IsValid(ent) or not istable(ent.formTable) then return end
    local scale = captainGetModelScale(ent)
    local cfg = captainGetConfig()
    ent.formTable.camera = ent.formTable.camera or {}
    ent.formTable.camera.dist = cfg.camera_distance * scale
    ent.formTable.camera.offset = Vector(0, 0, CAPTAIN_CAMERA_BASE_HEIGHT * scale)

    if SERVER then
        local owner = ent.GetPillUser and ent:GetPillUser() or nil
        if IsValid(owner) then
            local viewOffset = ent.formTable.camera.offset
            owner:SetViewOffset(viewOffset)
            owner:SetViewOffsetDucked(viewOffset - Vector(0, 0, (ent.formTable.duckBy or 28) * scale))
        end
    end
    ent.captainClarkCameraScale = scale
end

local function captainApplyConfigToActivePills()
    local cfg = captainGetConfig()
    if pk_pills and pk_pills.getPillTable then
        local form = pk_pills.getPillTable(FORM_CAPTAIN_CLARK)
        if istable(form) then
            form.health = cfg.health
            form.modelScale = cfg.model_scale
            form.moveSpeed = form.moveSpeed or {}
            form.moveSpeed.walk = cfg.walk_speed
            form.moveSpeed.run = cfg.run_speed
            form.moveSpeed.ducked = cfg.ducked_speed
            form.camera = form.camera or {}
            form.camera.dist = cfg.camera_distance
            form.camera.offset = Vector(0, 0, CAPTAIN_CAMERA_BASE_HEIGHT)
        end
    end

    for _, ent in ipairs(ents.FindByClass("pill_ent_costume")) do
        if not captainIsPill(ent) or not istable(ent.formTable) then continue end
        ent.formTable.health = cfg.health
        ent.formTable.modelScale = cfg.model_scale
        ent.formTable.moveSpeed = ent.formTable.moveSpeed or {}
        ent.formTable.moveSpeed.walk = cfg.walk_speed
        ent.formTable.moveSpeed.run = cfg.run_speed
        ent.formTable.moveSpeed.ducked = cfg.ducked_speed

        local puppet = captainGetPuppet(ent)
        if IsValid(puppet) then puppet:SetModelScale(cfg.model_scale, 0) end

        local owner = ent.GetPillUser and ent:GetPillUser() or nil
        if IsValid(owner) then
            owner:SetModelScale(cfg.model_scale, 0)
            if ent.ApplyMoveSpeed and pk_pills and pk_pills.speedNormSupport then
                ent:ApplyMoveSpeed()
            else
                owner:SetWalkSpeed(cfg.walk_speed)
                owner:SetRunSpeed(cfg.run_speed)
                owner:SetCrouchedWalkSpeed(math.Clamp(cfg.ducked_speed / math.max(cfg.walk_speed, 1), 0.05, 1))
            end
            owner:SetMaxHealth(cfg.health)
            if owner:Health() > cfg.health then owner:SetHealth(cfg.health) end
        end
        captainApplyScaledCamera(ent)
    end
end

local function captainIsSpectatorLike(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    if TEAM_SPECTATOR and ply:Team() == TEAM_SPECTATOR then return true end
    local observerMode = ply.GetObserverMode and ply:GetObserverMode() or OBS_MODE_NONE
    return observerMode ~= OBS_MODE_NONE
end

local function captainTargetIsAlive(target)
    if not IsValid(target) then return false end
    if target:IsPlayer() then
        return target:Alive() and not captainIsSpectatorLike(target)
    end
    if target:IsNPC() or target:IsNextBot() then return target:Health() > 0 end
    return false
end

-- Sherlock HnS: no servidor o alvo precisa passar pela Kill API (rodada live, times, bystander,
-- force field). Fora do gamemode (Sandbox) o comportamento original, inclusive NPCs, continua.
local function hnsCanHit(victim, attacker)
    if not SherlockHNS or not SherlockHNS.CanTarget then return true end
    return IsValid(victim) and victim:IsPlayer() and SherlockHNS.CanTarget(victim, attacker)
end

local function captainTargetIsBusy(target)
    return not captainTargetIsAlive(target) or target:GetNWFloat(CAPTAIN_BUSY_NW, 0) > CurTime()
end

local function captainHasLineOfSight(ply, ent, target)
    local puppet = captainGetPuppet(ent)
    local tr = util.TraceLine({
        start = ent:WorldSpaceCenter(),
        endpos = target:WorldSpaceCenter(),
        filter = {ply, ent, puppet},
        mask = MASK_SHOT,
    })
    return not tr.Hit or tr.Entity == target
end

local function captainFindTarget(ply, ent, range)
    local origin = ent:WorldSpaceCenter()
    local forward = Angle(0, ply:EyeAngles().y, 0):Forward()
    local best, bestScore

    local tr = util.TraceHull({
        start = origin,
        endpos = origin + forward * range,
        mins = Vector(-20, -20, -24),
        maxs = Vector(20, 20, 24),
        filter = {ply, ent, captainGetPuppet(ent)},
        mask = MASK_SHOT,
    })
    if captainTargetIsAlive(tr.Entity) and not captainTargetIsBusy(tr.Entity) and hnsCanHit(tr.Entity, ply) then
        return tr.Entity
    end

    for _, target in ipairs(ents.FindInCone(origin, forward, range, 0.62)) do
        if target == ply or target == ent or captainTargetIsBusy(target) then continue end
        if not hnsCanHit(target, ply) or not captainHasLineOfSight(ply, ent, target) then continue end
        local score = origin:DistToSqr(target:WorldSpaceCenter())
        if not bestScore or score < bestScore then
            best = target
            bestScore = score
        end
    end

    return best
end

local function captainSetExecutionCamera(viewer, attacker, untilAt)
    if not IsValid(viewer) or not viewer:IsPlayer() then return end
    viewer:SetNWEntity(CAPTAIN_EXEC_TARGET_NW, IsValid(attacker) and attacker or NULL)
    viewer:SetNWFloat(CAPTAIN_EXEC_UNTIL_NW, untilAt or 0)
end

local function captainClearExecutionCamera(viewer)
    if not IsValid(viewer) or not viewer:IsPlayer() then return end
    viewer:SetNWEntity(CAPTAIN_EXEC_TARGET_NW, NULL)
    viewer:SetNWFloat(CAPTAIN_EXEC_UNTIL_NW, 0)
end

local function captainCopyBodygroups(source, target)
    if not IsValid(source) or not IsValid(target) then return end
    local count = source.GetNumBodyGroups and source:GetNumBodyGroups() or 0
    for index = 0, math.max(count - 1, 0) do
        target:SetBodygroup(index, source:GetBodygroup(index))
    end
end

local function captainCopyVictimAppearance(source, target)
    if not IsValid(source) or not IsValid(target) then return end

    target:SetSkin(source:GetSkin() or 0)
    target:SetColor(source:GetColor())
    target:SetMaterial(source:GetMaterial() or "")
    captainCopyBodygroups(source, target)

    if source.GetPlayerColor and target.SetPlayerColor then
        target:SetPlayerColor(source:GetPlayerColor())
    end
    if source.GetModelScale and target.SetModelScale then
        target:SetModelScale(source:GetModelScale() or 1, 0)
    end
    if source.GetRenderMode and target.SetRenderMode then
        target:SetRenderMode(source:GetRenderMode())
    end
    if source.GetRenderFX and target.SetRenderFX then
        target:SetRenderFX(source:GetRenderFX())
    end
    if source.GetSubMaterial and target.SetSubMaterial and target.GetNumSubMaterials then
        for index = 0, math.max((target:GetNumSubMaterials() or 0) - 1, 0) do
            target:SetSubMaterial(index, source:GetSubMaterial(index) or "")
        end
    end
end

local function captainFindHeadPhysBone(rag)
    if not IsValid(rag) then return nil, nil end
    local names = {
        "ValveBiped.Bip01_Head1",
        "ValveBiped.Bip01_Neck1",
        "Head",
        "head",
        "Neck",
        "neck",
    }
    for _, name in ipairs(names) do
        local bone = rag:LookupBone(name)
        if bone and bone >= 0 then
            local physBone = rag:TranslateBoneToPhysBone(bone)
            if physBone and physBone >= 0 then return bone, physBone end
        end
    end
    return nil, 0
end

local function captainCreateVictimRagdoll(victim)
    if not SERVER or not IsValid(victim) then return nil end
    local model = victim:GetModel()
    if not isstring(model) or model == "" then return nil end

    local rag = ents.Create("prop_ragdoll")
    if not IsValid(rag) then return nil end
    rag:SetModel(model)
    rag:SetPos(victim:GetPos())
    rag:SetAngles(victim:GetAngles())
    rag:SetNWBool(CAPTAIN_RAGDOLL_MARKER_NW, true)
    rag:SetNWEntity(CAPTAIN_RAGDOLL_SOURCE_NW, victim)
    if victim.GetPlayerColor then
        rag:SetNWVector(CAPTAIN_RAGDOLL_COLOR_NW, victim:GetPlayerColor())
    end
    rag:Spawn()
    rag:Activate()
    rag:SetCollisionGroup(COLLISION_GROUP_WEAPON)
    captainCopyVictimAppearance(victim, rag)
    rag.captainClarkExecutionCorpse = true

    rag.captainHeadBone, rag.captainHeadPhysBone = captainFindHeadPhysBone(rag)
    for index = 0, rag:GetPhysicsObjectCount() - 1 do
        local phys = rag:GetPhysicsObjectNum(index)
        if IsValid(phys) then
            phys:EnableMotion(true)
            phys:SetVelocity(vector_origin)
            phys:AddAngleVelocity(-phys:GetAngleVelocity())
            phys:Wake()
        end
    end
    return rag
end

local function captainSpawnRagdollHeadBlood(rag)
    if not SERVER or not IsValid(rag) then return end

    local origin = rag:WorldSpaceCenter()
    local headPhys
    if isnumber(rag.captainHeadPhysBone) and rag.captainHeadPhysBone >= 0 then
        headPhys = rag:GetPhysicsObjectNum(rag.captainHeadPhysBone)
    end
    if IsValid(headPhys) then
        origin = headPhys:GetPos()
    elseif rag.captainHeadBone and rag.GetBonePosition then
        local bonePos = rag:GetBonePosition(rag.captainHeadBone)
        if isvector(bonePos) and bonePos ~= vector_origin then origin = bonePos end
    end

    rag:SetBloodColor(BLOOD_COLOR_RED)
    for _ = 1, 12 do
        local normal = VectorRand():GetNormalized()
        local fx = EffectData()
        fx:SetOrigin(origin + VectorRand() * 5)
        fx:SetNormal(normal)
        fx:SetEntity(rag)
        fx:SetScale(1.2)
        fx:SetMagnitude(1.5)
        util.Effect("BloodImpact", fx, true, true)
    end

    for _ = 1, 4 do
        local direction = VectorRand():GetNormalized()
        util.Decal("Blood", origin + direction * 12, origin - direction * 12)
    end
end

local function captainRemoveDefaultVictimRagdoll(victim, executionRagdoll)
    if not IsValid(victim) or not victim:IsPlayer() then return end

    local function removeDefault()
        if not IsValid(victim) then return end
        local defaultRagdoll = victim:GetRagdollEntity()
        if IsValid(defaultRagdoll) and defaultRagdoll ~= executionRagdoll then
            defaultRagdoll:Remove()
        end
    end

    timer.Simple(0, removeDefault)
    timer.Simple(0.05, removeDefault)
    timer.Simple(0.2, removeDefault)
end

local function captainSetVictimHidden(victim, hidden, data)
    if not IsValid(victim) then return end
    if hidden and istable(data) and data.originalNoDraw == nil then
        data.originalNoDraw = victim:GetNoDraw()
        data.originalSolid = victim:GetSolid()
        data.originalCollisionGroup = victim:GetCollisionGroup()
        if victim:IsPlayer() then
            data.originalWeapon = victim:GetActiveWeapon()
        end
    end

    victim:SetNoDraw(hidden == true)
    victim:DrawShadow(hidden ~= true)
    victim:SetNotSolid(hidden == true)
    if hidden then
        victim:SetCollisionGroup(COLLISION_GROUP_IN_VEHICLE)
    elseif istable(data) then
        victim:SetNoDraw(data.originalNoDraw == true)
        victim:SetNotSolid(false)
        if data.originalSolid ~= nil then victim:SetSolid(data.originalSolid) end
        victim:SetCollisionGroup(data.originalCollisionGroup or (victim:IsPlayer() and COLLISION_GROUP_PLAYER or COLLISION_GROUP_NPC))
    end

    if victim:IsPlayer() then
        victim:DrawWorldModel(hidden ~= true)
        victim:DrawViewModel(hidden ~= true)
        local weapon = istable(data) and data.originalWeapon or victim:GetActiveWeapon()
        if IsValid(weapon) then weapon:SetNoDraw(hidden == true) end
    end
end

local function captainGetHeadGrabTransform(ent)
    local puppet = captainGetPuppet(ent)
    if not IsValid(puppet) then return nil, nil end
    if puppet.InvalidateBoneCache then puppet:InvalidateBoneCache() end
    if puppet.SetupBones then puppet:SetupBones() end

    local rightBone = puppet:LookupBone("Hand_R") or puppet:LookupBone("ValveBiped.Bip01_R_Hand")
    local leftBone = puppet:LookupBone("Hand_L") or puppet:LookupBone("ValveBiped.Bip01_L_Hand")
    local rightPos = rightBone and select(1, puppet:GetBonePosition(rightBone)) or nil
    local leftPos = leftBone and select(1, puppet:GetBonePosition(leftBone)) or nil
    local midpoint
    if isvector(rightPos) and rightPos ~= vector_origin and isvector(leftPos) and leftPos ~= vector_origin then
        midpoint = (rightPos + leftPos) * 0.5
    else
        midpoint = puppet:WorldSpaceCenter()
    end

    local cfg = captainGetConfig()
    local pos = midpoint
        + puppet:GetForward() * cfg.head_grab_forward_offset
        + puppet:GetRight() * cfg.head_grab_right_offset
        + puppet:GetUp() * cfg.head_grab_up_offset
    return pos, Angle(0, ent:GetAngles().y + 90, 0)
end

local function captainUpdateHeldRagdoll(ent, data)
    local rag = istable(data) and data.ragdoll or nil
    if not IsValid(rag) or data.ragdollReleased then return end
    local pos, ang = captainGetHeadGrabTransform(ent)
    if not isvector(pos) or not isangle(ang) then return end

    local grabPhysBone = rag.captainHeadPhysBone or 0
    local justInitialized = false
    if not data.ragdollGrabInitialized then
        local headPhys = rag:GetPhysicsObjectNum(grabPhysBone)
        if IsValid(headPhys) then
            local translation = pos - headPhys:GetPos()
            for index = 0, rag:GetPhysicsObjectCount() - 1 do
                local phys = rag:GetPhysicsObjectNum(index)
                if not IsValid(phys) then continue end
                phys:EnableMotion(false)
                phys:SetPos(phys:GetPos() + translation)
                phys:SetVelocity(vector_origin)
                phys:AddAngleVelocity(-phys:GetAngleVelocity())
            end
        end
        data.ragdollGrabInitialized = true
        justInitialized = true
    end

    for index = 0, rag:GetPhysicsObjectCount() - 1 do
        local phys = rag:GetPhysicsObjectNum(index)
        if not IsValid(phys) then continue end
        if index == grabPhysBone then
            phys:EnableMotion(false)
            phys:SetPos(pos)
            phys:SetVelocity(vector_origin)
            phys:AddAngleVelocity(-phys:GetAngleVelocity())
        elseif not justInitialized and not phys:IsMotionEnabled() then
            phys:EnableMotion(true)
            phys:Wake()
        end
    end
end

local function captainDropRagdollPhysics(rag)
    if not IsValid(rag) then return end
    for index = 0, rag:GetPhysicsObjectCount() - 1 do
        local phys = rag:GetPhysicsObjectNum(index)
        if IsValid(phys) then
            phys:SetVelocity(vector_origin)
            phys:AddAngleVelocity(-phys:GetAngleVelocity())
            phys:EnableMotion(true)
            phys:Wake()
        end
    end

    timer.Simple(0, function()
        if not IsValid(rag) then return end
        for index = 0, rag:GetPhysicsObjectCount() - 1 do
            local phys = rag:GetPhysicsObjectNum(index)
            if IsValid(phys) then
                phys:SetVelocity(vector_origin)
                phys:AddAngleVelocity(-phys:GetAngleVelocity())
            end
        end
    end)
end

local function captainReleaseRagdoll(ent, data)
    local rag = istable(data) and data.ragdoll or nil
    if not IsValid(rag) or data.ragdollReleased then return end
    data.ragdollReleased = true

    captainDropRagdollPhysics(rag)
    rag:Fire("FadeAndRemove", "", 30)
end

local function captainFindCarryRagdoll(ply, ent, range)
    if not IsValid(ply) or not IsValid(ent) then return nil end
    local puppet = captainGetPuppet(ent)
    local filter = {ply, ent, puppet}
    local startPos = ply:EyePos()
    local forward = ply:GetAimVector()
    local tr = util.TraceHull({
        start = startPos,
        endpos = startPos + forward * range,
        mins = Vector(-12, -12, -12),
        maxs = Vector(12, 12, 12),
        filter = filter,
        mask = MASK_SHOT,
    })

    if IsValid(tr.Entity)
        and tr.Entity:GetClass() == "prop_ragdoll"
        and (not IsValid(tr.Entity.captainClarkHeldBy) or tr.Entity.captainClarkHeldBy == ent)
    then
        return tr.Entity
    end

    local best, bestDistance
    for _, rag in ipairs(ents.FindInCone(startPos, forward, range, 0.72)) do
        if rag:GetClass() ~= "prop_ragdoll" then continue end
        if IsValid(rag.captainClarkHeldBy) and rag.captainClarkHeldBy ~= ent then continue end
        if not captainHasLineOfSight(ply, ent, rag) then continue end
        local distance = startPos:DistToSqr(rag:WorldSpaceCenter())
        if not bestDistance or distance < bestDistance then
            best = rag
            bestDistance = distance
        end
    end
    return best
end

local function captainDropHeldRagdoll(ent)
    local data = ent and ent.captainHeldRagdollData or nil
    if not istable(data) then return end
    local rag = data.ragdoll
    if IsValid(rag) then
        rag.captainClarkHeldBy = nil
        rag:SetCollisionGroup(data.originalCollisionGroup or COLLISION_GROUP_WEAPON)
        captainDropRagdollPhysics(rag)
    end
    ent.captainHeldRagdollData = nil
end

local function captainToggleCarryRagdoll(ply, ent)
    if not IsValid(ply) or not IsValid(ent) or ent.captainExecutionData then return end
    if istable(ent.captainHeldRagdollData) then
        captainDropHeldRagdoll(ent)
        return
    end

    local rag = captainFindCarryRagdoll(ply, ent, captainGetConfig().ragdoll_grab_range)
    if not IsValid(rag) then return end
    rag.captainHeadBone, rag.captainHeadPhysBone = captainFindHeadPhysBone(rag)
    local data = {
        ragdoll = rag,
        originalCollisionGroup = rag:GetCollisionGroup(),
    }
    ent.captainHeldRagdollData = data
    rag.captainClarkHeldBy = ent
    rag:SetCollisionGroup(COLLISION_GROUP_WEAPON)
    captainUpdateHeldRagdoll(ent, data)
end

local function captainFreezeTarget(target, frozen, data)
    if not IsValid(target) then return end
    if target:IsPlayer() then
        target:Freeze(frozen)
        return
    end
    if not target:IsNPC() and not target:IsNextBot() then return end

    if frozen then
        if data and data.victimMoveType == nil then
            data.victimMoveType = target:GetMoveType()
        end
        target:SetMoveType(MOVETYPE_NONE)
        target:SetVelocity(-target:GetVelocity())
    else
        target:SetMoveType(data and data.victimMoveType or MOVETYPE_STEP)
    end
end

local function captainSafeVictimPos(ply, ent, victim, yaw, distance)
    local attackerPos = ent:GetPos()
    local currentPos = victim:GetPos()
    local wanted = attackerPos + Angle(0, yaw, 0):Forward() * distance
    wanted.z = attackerPos.z

    local mins = victim:OBBMins()
    local maxs = victim:OBBMaxs()
    local tr = util.TraceHull({
        start = currentPos + Vector(0, 0, 4),
        endpos = wanted + Vector(0, 0, 4),
        mins = mins,
        maxs = maxs,
        filter = {ply, ent, captainGetPuppet(ent), victim},
        mask = MASK_PLAYERSOLID,
    })

    if tr.StartSolid then
        local wantedTest = util.TraceHull({
            start = wanted + Vector(0, 0, 16),
            endpos = wanted + Vector(0, 0, 4),
            mins = mins,
            maxs = maxs,
            filter = {ply, ent, captainGetPuppet(ent), victim},
            mask = MASK_PLAYERSOLID,
        })
        if not wantedTest.StartSolid then return wanted end
        return currentPos
    end

    local result = tr.Hit and tr.HitPos or wanted
    result.z = wanted.z
    return result
end

local function captainAlignExecution(ent, data)
    if not IsValid(ent) or not istable(data) then return end
    local attacker = data.attacker
    local victim = data.victim
    if not IsValid(attacker) then return end

    local ang = Angle(0, data.yaw, 0)
    attacker:SetPos(data.attackerPos)
    attacker:SetEyeAngles(ang)
    ent:SetPos(data.attackerPos)
    ent:SetAngles(ang)

    local puppet = captainGetPuppet(ent)
    if IsValid(puppet) then
        puppet:SetPos(data.attackerPos)
        puppet:SetAngles(ang)
    end

    if not IsValid(victim) or not captainTargetIsAlive(victim) then return end
    local victimPos = captainSafeVictimPos(attacker, ent, victim, data.yaw, data.victimDistance)
    victim:SetPos(victimPos)
    victim:SetAngles(Angle(0, data.yaw + 180, 0))
    if victim:IsPlayer() then
        victim:SetEyeAngles(Angle(0, data.yaw + 180, 0))
    end
    captainFreezeTarget(victim, true, data)
end

if SERVER then
    util.AddNetworkString(CAPTAIN_NET_SYNC)
    util.AddNetworkString(CAPTAIN_NET_SAVE)

    local function captainAddResourceTree(prefix)
        local files, dirs = file.Find(prefix .. "/*", "GAME")
        for _, name in ipairs(files or {}) do
            resource.AddFile(prefix .. "/" .. name)
        end
        for _, name in ipairs(dirs or {}) do
            captainAddResourceTree(prefix .. "/" .. name)
        end
    end

    captainAddResourceTree("models/blast/captainclark")
    captainAddResourceTree("materials/blast")
    captainAddResourceTree("materials/models/Blast/CaptainClark")
    captainAddResourceTree("resource/fonts")
    captainAddResourceTree("sound/blast/captainclark")

    local function captainSaveConfig()
        if not file.IsDir("blastnit", "DATA") then file.CreateDir("blastnit") end
        file.Write(CAPTAIN_CONFIG_DATA, util.TableToJSON(captainGetConfig(), true))
    end

    local function captainBroadcastConfig(target)
        net.Start(CAPTAIN_NET_SYNC)
        net.WriteString(util.TableToJSON(captainGetConfig(), false) or "{}")
        if IsValid(target) then net.Send(target) else net.Broadcast() end
    end

    local function captainLoadConfig()
        if file.Exists(CAPTAIN_CONFIG_DATA, "DATA") then
            local decoded = util.JSONToTable(file.Read(CAPTAIN_CONFIG_DATA, "DATA") or "")
            BlastCaptainClarkConfig = captainClampConfig(decoded)
        else
            BlastCaptainClarkConfig = table.Copy(CAPTAIN_DEFAULT_CONFIG)
            captainSaveConfig()
        end
    end

    captainStopExecution = function(ent)
        if not IsValid(ent) or not ent.captainExecutionData then return end
        local data = ent.captainExecutionData
        local attacker = data.attacker
        local victim = data.victim
        local timerPrefix = "blast_captainclark_exec_" .. ent:EntIndex()
        timer.Remove(timerPrefix .. "_sync")
        timer.Remove(timerPrefix .. "_ragdoll")
        timer.Remove(timerPrefix .. "_impact")
        timer.Remove(timerPrefix .. "_end")

        if IsValid(attacker) then
            attacker:Freeze(false)
        end

        if IsValid(victim) then
            victim:SetNWFloat(CAPTAIN_BUSY_NW, 0)
            captainClearExecutionCamera(victim)
            if captainTargetIsAlive(victim) then
                captainFreezeTarget(victim, false, data)
                if data.victimHidden then captainSetVictimHidden(victim, false, data) end
                if data.originalVictimPos then victim:SetPos(data.originalVictimPos) end
                if data.originalVictimAngles then
                    victim:SetAngles(data.originalVictimAngles)
                    if victim:IsPlayer() then victim:SetEyeAngles(data.originalVictimAngles) end
                end
            end
        end

        if IsValid(data.ragdoll) then
            if not data.impacted or captainTargetIsAlive(victim) then
                data.ragdoll:Remove()
            elseif not data.ragdollReleased then
                captainReleaseRagdoll(ent, data)
            end
        end

        ent.captainExecutionData = nil
        captainResumeLocomotion(ent)
    end

    captainStartExecution = function(ply, ent, victim)
        if not captainTargetIsAlive(victim) or captainTargetIsBusy(victim) or not hnsCanHit(victim, ply) then return false end

        captainDropHeldRagdoll(ent)
        local cfg = captainGetConfig()
        local duration = captainGetAnimDuration(ent, "attack") or CAPTAIN_EXEC_DURATION
        local impactTime = math.Clamp(cfg.execution_impact_time, 0.05, math.max(duration - 0.05, 0.05))
        local cooldown = math.max(cfg.attack_cooldown, duration + 0.1)
        local yaw = (victim:GetPos() - ent:GetPos()):Angle().y
        local now = CurTime()
        local data = {
            attacker = ply,
            victim = victim,
            attackerPos = ent:GetPos(),
            originalVictimPos = victim:GetPos(),
            originalVictimAngles = victim:IsPlayer() and victim:EyeAngles() or victim:GetAngles(),
            victimDistance = cfg.victim_forward_offset,
            yaw = yaw,
            endsAt = now + duration,
        }

        ent.captainExecutionData = data
        ent:SetNWFloat(CAPTAIN_COOLDOWN_START_NW, now)
        ent:SetNWFloat(CAPTAIN_COOLDOWN_NW, now + cooldown)
        if pk_pills.setHNSCooldown then pk_pills.setHNSCooldown(ent, "execute", cooldown) end
        victim:SetNWFloat(CAPTAIN_BUSY_NW, now + duration + 0.5)
        ply:Freeze(true)
        captainFreezeTarget(victim, true, data)
        if victim:IsPlayer() then captainSetExecutionCamera(victim, ply, data.endsAt) end
        captainAlignExecution(ent, data)
        captainPlayPillAnim(ent, "attack", true)

        local timerPrefix = "blast_captainclark_exec_" .. ent:EntIndex()
        timer.Create(timerPrefix .. "_sync", CAPTAIN_SYNC_INTERVAL, 0, function()
            if not IsValid(ent) then
                timer.Remove(timerPrefix .. "_sync")
                timer.Remove(timerPrefix .. "_ragdoll")
                timer.Remove(timerPrefix .. "_impact")
                timer.Remove(timerPrefix .. "_end")
                if IsValid(ply) then
                    ply:Freeze(false)
                end
                if IsValid(victim) then
                    victim:SetNWFloat(CAPTAIN_BUSY_NW, 0)
                    captainClearExecutionCamera(victim)
                    if captainTargetIsAlive(victim) then
                        captainFreezeTarget(victim, false, data)
                        if data.victimHidden then captainSetVictimHidden(victim, false, data) end
                        victim:SetPos(data.originalVictimPos)
                        victim:SetAngles(data.originalVictimAngles)
                        if victim:IsPlayer() then victim:SetEyeAngles(data.originalVictimAngles) end
                    end
                end
                if IsValid(data.ragdoll) then
                    if data.impacted then
                        captainReleaseRagdoll(ent, data)
                    else
                        data.ragdoll:Remove()
                    end
                end
                return
            end
            if ent.captainExecutionData ~= data then return end
            if not IsValid(ply) or not ply:Alive() then
                captainStopExecution(ent)
                return
            end
            if not IsValid(victim) or not captainTargetIsAlive(victim) then
                if not data.impacted then captainStopExecution(ent) end
                return
            end
            captainAlignExecution(ent, data)
            captainUpdateHeldRagdoll(ent, data)
        end)

        local ragdollDelay = math.min(
            math.Clamp(cfg.ragdoll_trigger_frame / 60, 0, math.max(duration - 0.01, 0)),
            math.max(impactTime - 0.01, 0)
        )
        timer.Create(timerPrefix .. "_ragdoll", ragdollDelay, 1, function()
            if not IsValid(ent) or ent.captainExecutionData ~= data then return end
            if not captainTargetIsAlive(victim) then return end
            data.ragdoll = captainCreateVictimRagdoll(victim)
            if not IsValid(data.ragdoll) then return end
            captainSetVictimHidden(victim, true, data)
            data.victimHidden = true
            captainUpdateHeldRagdoll(ent, data)
        end)

        timer.Create(timerPrefix .. "_impact", impactTime, 1, function()
            if not IsValid(ent) or ent.captainExecutionData ~= data then return end
            if not captainTargetIsAlive(victim) then return end
            data.impacted = true
            captainSpawnRagdollHeadBlood(data.ragdoll)
            captainReleaseRagdoll(ent, data)
            captainFreezeTarget(victim, false, data)
            if IsValid(data.ragdoll) then
                victim.captainClarkSuppressRagdollUntil = CurTime() + 2
                victim.captainClarkExecutionRagdoll = data.ragdoll
            end

            if SherlockHNS and victim:IsPlayer() then
                -- Sherlock HnS: a morte passa pela Kill API (revalida rodada/times/force field,
                -- avisa cooldown, kill feed e estatisticas).
                SherlockHNS.Kill(victim, IsValid(ply) and ply or nil, { reason = "execution", inflictor = ent })
            else
                local damage = DamageInfo()
                damage:SetDamage(math.max(captainGetConfig().execution_damage, math.max(victim:Health(), 0) + 1000))
                damage:SetDamageType(bit.bor(DMG_SLASH, DMG_CRUSH))
                damage:SetAttacker(IsValid(ply) and ply or game.GetWorld())
                damage:SetInflictor(IsValid(ent) and ent or game.GetWorld())
                damage:SetDamagePosition(victim:WorldSpaceCenter())
                damage:SetDamageForce(vector_origin)
                victim:TakeDamageInfo(damage)
            end
            captainRemoveDefaultVictimRagdoll(victim, data.ragdoll)
        end)

        timer.Create(timerPrefix .. "_end", duration + 0.05, 1, function()
            if IsValid(ent) then captainStopExecution(ent) end
        end)
        return true
    end

    captainLoadConfig()
    captainApplyConfigToActivePills()

    local nextCarryThink = 0
    hook.Add("Think", "blast_captainclark_update_carried_ragdoll", function()
        if nextCarryThink > CurTime() then return end
        nextCarryThink = CurTime() + CAPTAIN_SYNC_INTERVAL
        for _, ent in ipairs(ents.FindByClass("pill_ent_costume")) do
            if captainIsPill(ent) then
                local scale = captainGetModelScale(ent)
                if math.abs((ent.captainClarkCameraScale or 0) - scale) > 0.001 then
                    captainApplyScaledCamera(ent)
                end
            end
            local data = ent.captainHeldRagdollData
            if not istable(data) then continue end
            if not IsValid(data.ragdoll) or not captainIsPill(ent) then
                captainDropHeldRagdoll(ent)
            else
                captainUpdateHeldRagdoll(ent, data)
            end
        end
    end)

    hook.Add("EntityRemoved", "blast_captainclark_drop_ragdoll_on_remove", function(ent)
        if istable(ent.captainHeldRagdollData) then
            captainDropHeldRagdoll(ent)
        end
    end)

    hook.Add("PlayerInitialSpawn", "blast_captainclark_sync_join", function(ply)
        timer.Simple(1, function()
            if IsValid(ply) then captainBroadcastConfig(ply) end
        end)
    end)

    hook.Add("PlayerDisconnected", "blast_captainclark_execution_disconnect", function(ply)
        for _, ent in ipairs(ents.FindByClass("pill_ent_costume")) do
            local data = ent.captainExecutionData
            if data and (data.attacker == ply or data.victim == ply) then
                captainStopExecution(ent)
            end
            if ent.GetPillUser and ent:GetPillUser() == ply then
                captainDropHeldRagdoll(ent)
            end
        end
    end)

    hook.Add("PlayerDeath", "blast_captainclark_execution_death", function(ply)
        for _, ent in ipairs(ents.FindByClass("pill_ent_costume")) do
            if ent.GetPillUser and ent:GetPillUser() == ply then
                captainDropHeldRagdoll(ent)
            end
            local data = ent.captainExecutionData
            if not data then continue end
            if data.victim == ply and data.impacted then
                ply.captainClarkSuppressRagdollUntil = CurTime() + 2
                ply.captainClarkExecutionRagdoll = data.ragdoll
                captainRemoveDefaultVictimRagdoll(ply, data.ragdoll)
            elseif data.attacker == ply then
                captainStopExecution(ent)
            end
        end
    end)

    hook.Add("CreateEntityRagdoll", "blast_captainclark_suppress_duplicate_ragdoll", function(victim, ragdoll)
        if not IsValid(victim) or not IsValid(ragdoll) or (victim.captainClarkSuppressRagdollUntil or 0) <= CurTime() then return end
        if ragdoll == victim.captainClarkExecutionRagdoll or ragdoll.captainClarkExecutionCorpse then return end
        timer.Simple(0, function()
            if IsValid(ragdoll) then ragdoll:Remove() end
        end)
    end)

    hook.Add("PlayerSpawn", "blast_captainclark_restore_victim_visual", function(ply)
        local executionRagdoll = ply.captainClarkExecutionRagdoll
        for _, ent in ipairs(ents.FindByClass("pill_ent_costume")) do
            local data = ent.captainExecutionData
            if not data or data.victim ~= ply then continue end
            if data.impacted and IsValid(data.ragdoll) then
                local holder = data.ragdoll.captainClarkHeldBy
                if IsValid(holder) then captainDropHeldRagdoll(holder) end
                data.ragdoll:Remove()
                data.ragdoll = nil
            end
            data.originalVictimPos = ply:GetPos()
            data.originalVictimAngles = ply:EyeAngles()
            data.victimHidden = false
            captainStopExecution(ent)
        end

        if IsValid(executionRagdoll) then
            local holder = executionRagdoll.captainClarkHeldBy
            if IsValid(holder) then captainDropHeldRagdoll(holder) end
            executionRagdoll:Remove()
        end
        ply.captainClarkSuppressRagdollUntil = nil
        ply.captainClarkExecutionRagdoll = nil
        ply:SetNoDraw(false)
        ply:DrawShadow(true)
        ply:SetNotSolid(false)
        ply:SetCollisionGroup(COLLISION_GROUP_PLAYER)
        ply:DrawWorldModel(true)
        ply:DrawViewModel(true)
        captainClearExecutionCamera(ply)
    end)

    net.Receive(CAPTAIN_NET_SAVE, function(_, ply)
        if not IsValid(ply) or not ply:IsAdmin() then return end
        local cfg = util.JSONToTable(net.ReadString() or "")
        BlastCaptainClarkConfig = captainClampConfig(cfg)
        captainSaveConfig()
        captainApplyConfigToActivePills()
        captainBroadcastConfig()
    end)
end

if CLIENT then
    hook.Remove("PostDrawTranslucentRenderables", "blast_captainclark_camera_debug_axes")
    hook.Remove("HUDPaint", "blast_captainclark_camera_debug_text")

    local captainDefaultPlayerColor = Vector(1, 1, 1)
    local captainLocalVictimRagdolls = {}

    local function captainApplyRagdollPlayerColor(rag)
        if not IsValid(rag) or not rag:GetNWBool(CAPTAIN_RAGDOLL_MARKER_NW, false) then return end
        local source = rag:GetNWEntity(CAPTAIN_RAGDOLL_SOURCE_NW)
        if IsValid(source) and source.GetPlayerColor then
            local sourceColor = source:GetPlayerColor()
            rag.captainClarkPlayerColor = Vector(sourceColor.x, sourceColor.y, sourceColor.z)
            rag:SetColor(source:GetColor())
            rag:SetSkin(source:GetSkin() or 0)
            rag:SetMaterial(source:GetMaterial() or "")
            captainCopyBodygroups(source, rag)
            if source.GetSubMaterial and rag.SetSubMaterial and rag.GetNumSubMaterials then
                for index = 0, math.max((rag:GetNumSubMaterials() or 0) - 1, 0) do
                    rag:SetSubMaterial(index, source:GetSubMaterial(index) or "")
                end
            end
        end
        if source == LocalPlayer() then
            captainLocalVictimRagdolls[rag] = true
        end
        if IsValid(source) and rag.SnatchModelInstance and not rag.captainClarkSnatchedModelInstance then
            rag:SnatchModelInstance(source)
            rag.captainClarkSnatchedModelInstance = true
        end
        rag.GetPlayerColor = function(self)
            return self.captainClarkPlayerColor
                or self:GetNWVector(CAPTAIN_RAGDOLL_COLOR_NW, captainDefaultPlayerColor)
        end
    end

    hook.Add("NetworkEntityCreated", "blast_captainclark_ragdoll_playercolor", function(ent)
        timer.Simple(0, function()
            captainApplyRagdollPlayerColor(ent)
        end)
        timer.Simple(0.1, function()
            captainApplyRagdollPlayerColor(ent)
        end)
    end)

    local function captainLocalPlayerInExecutionCamera()
        local ply = LocalPlayer()
        return IsValid(ply) and ply:GetNWFloat(CAPTAIN_EXEC_UNTIL_NW, 0) > CurTime()
    end

    hook.Add("PrePlayerDraw", "blast_captainclark_hide_local_execution_victim", function(ply)
        if ply == LocalPlayer() and captainLocalPlayerInExecutionCamera() then return true end
    end)

    hook.Add("PreDrawViewModel", "blast_captainclark_hide_local_execution_viewmodel", function(_, ply)
        if ply == LocalPlayer() and captainLocalPlayerInExecutionCamera() then return true end
    end)

    hook.Add("Think", "blast_captainclark_hide_local_execution_ragdoll", function()
        local shouldHide = captainLocalPlayerInExecutionCamera()
        for rag in pairs(captainLocalVictimRagdolls) do
            if not IsValid(rag) then
                captainLocalVictimRagdolls[rag] = nil
                continue
            end
            rag:SetNoDraw(shouldHide)
            if not shouldHide then
                captainLocalVictimRagdolls[rag] = nil
            end
        end
    end)

    local captainInfoScale = math.Clamp(math.min(ScrW() / 1920, ScrH() / 1080), 0.7, 1.35)

    local function captainRefreshInfoFonts()
        captainInfoScale = math.Clamp(math.min(ScrW() / 1920, ScrH() / 1080), 0.7, 1.35)
        surface.CreateFont("BlastCaptainClarkInfoAbilityTitle", {
            font = "THE BOLD FONT (FREE VERSION)",
            size = math.Round(31 * captainInfoScale),
            weight = 700,
            antialias = true,
            extended = true,
        })
        surface.CreateFont("BlastCaptainClarkInfoAbilityDesc", {
            font = "THE BOLD FONT (FREE VERSION)",
            size = math.Round(20 * captainInfoScale),
            weight = 400,
            antialias = true,
            extended = true,
        })
    end
    captainRefreshInfoFonts()
    hook.Add("OnScreenSizeChanged", "blast_captainclark_refresh_info_fonts", captainRefreshInfoFonts)

    local captainHudBgMat = Material("blast/captainclark/bg_ball.png", "smooth mips")
    local captainKillHudMat = Material("blast/captainclark/kill.png", "smooth mips")
    local captainMouse1Mat = Material("blast/mouse1.png", "smooth mips")
    local captainHighlightHudMat = Material("blast/captainclark/highlight.png", "smooth mips")
    local captainKeycapMat = Material("blast/captainclark/keycap.png", "smooth mips")
    local captainPirateHatMarkerMat = Material("blast/captainclark/pirate_hat_marker.png", "smooth mips")
    local captainHighlightBeamMat = CreateMaterial("BlastCaptainClarkHighlightBeam", "UnlitGeneric", {
        ["$basetexture"] = "vgui/white",
        ["$translucent"] = 1,
        ["$vertexcolor"] = 1,
        ["$vertexalpha"] = 1,
        ["$additive"] = 1,
        ["$nocull"] = 1,
    })

    local CAPTAIN_HIGHLIGHT_COLOR = Color(91, 150, 112)
    local CAPTAIN_HIGHLIGHT_BRIGHT = Color(137, 200, 151)
    local CAPTAIN_HIGHLIGHT_KILL = Color(180, 225, 190)
    local CAPTAIN_WORLD_FORWARD = Vector(1, 0, 0)
    local CAPTAIN_WORLD_RIGHT = Vector(0, 1, 0)
    local CAPTAIN_WORLD_UP = Vector(0, 0, 1)
    local captainHighlightState = {
        lastStart = 0,
        origin = vector_origin,
        marked = {},
    }

    local function captainGetLocalHighlightEnt()
        local ply = LocalPlayer()
        if not IsValid(ply) or not ply:Alive() then return nil end
        local ent = captainGetMapped(ply)
        return captainIsPill(ent) and ent or nil
    end

    local function captainGetHighlightVisual(source)
        if not IsValid(source) then return nil end
        if source:IsPlayer() then
            local mapped = captainGetMapped(source)
            if IsValid(mapped) then
                local puppet = captainGetPuppet(mapped)
                if IsValid(puppet) then return puppet end
                return mapped
            end
        end
        return source
    end

    local function captainCanHighlightTarget(source)
        return IsValid(source)
            and source ~= LocalPlayer()
            and captainTargetIsAlive(source)
    end

    local function captainGetHighlightTargetPos(source)
        local visual = captainGetHighlightVisual(source)
        if not IsValid(visual) then return nil, nil end
        local _, maxs = visual:WorldSpaceAABB()
        local center = visual:WorldSpaceCenter()
        return Vector(center.x, center.y, maxs.z + 7), visual
    end

    local function captainGetHighlightGroundTransform(source, visual)
        if not IsValid(source) then return nil, nil, nil end
        local startPos = source:GetPos() + Vector(0, 0, 32)
        local tr = util.TraceLine({
            start = startPos,
            endpos = startPos - Vector(0, 0, 256),
            filter = {source, visual},
            mask = MASK_SOLID_BRUSHONLY,
        })
        local normal = tr.Hit and tr.HitNormal or CAPTAIN_WORLD_UP
        local groundPos = (tr.Hit and tr.HitPos or source:GetPos()) + normal * 2.5
        local axisA = normal:Cross(CAPTAIN_WORLD_FORWARD)
        if axisA:LengthSqr() < 0.001 then
            axisA = normal:Cross(CAPTAIN_WORLD_RIGHT)
        end
        axisA:Normalize()
        local axisB = normal:Cross(axisA)
        axisB:Normalize()
        return groundPos, axisA, axisB
    end

    local function captainDrawHighlightRing(center, axisA, axisB, radius, rotation, color, width, segments)
        segments = segments or 28
        local previous
        for index = 0, segments do
            local theta = math.rad((index / segments) * 360 + rotation)
            local point = center + axisA * math.cos(theta) * radius + axisB * math.sin(theta) * radius
            if previous then render.DrawBeam(previous, point, width, 0, 1, color) end
            previous = point
        end
    end

    hook.Add("Think", "blast_captainclark_highlight_scan", function()
        local ent = captainGetLocalHighlightEnt()
        if not IsValid(ent) then
            captainHighlightState.lastStart = 0
            table.Empty(captainHighlightState.marked)
            return
        end

        local startAt = ent:GetNWFloat(CAPTAIN_HIGHLIGHT_START_NW, 0)
        local untilAt = ent:GetNWFloat(CAPTAIN_HIGHLIGHT_UNTIL_NW, 0)
        if startAt > 0 and startAt ~= captainHighlightState.lastStart then
            captainHighlightState.lastStart = startAt
            captainHighlightState.origin = ent:GetPos()
            table.Empty(captainHighlightState.marked)
        end
        if startAt <= 0 or untilAt <= CurTime() then return end

        local pulseFrac = math.Clamp((CurTime() - startAt) / CAPTAIN_HIGHLIGHT_PULSE_TIME, 0, 1)
        if pulseFrac < 1 then
            local easedPulse = 1 - ((1 - pulseFrac) ^ 3)
            local scanRadius = captainGetConfig().highlight_radius * easedPulse
            for _, target in ipairs(ents.FindInSphere(captainHighlightState.origin, scanRadius)) do
                if captainCanHighlightTarget(target) then
                    captainHighlightState.marked[target] = true
                end
            end
        end

        for target in pairs(captainHighlightState.marked) do
            if not captainCanHighlightTarget(target) then
                captainHighlightState.marked[target] = nil
            end
        end
    end)

    hook.Add("PreDrawHalos", "blast_captainclark_highlight_halos", function()
        local ent = captainGetLocalHighlightEnt()
        if not IsValid(ent) or ent:GetNWFloat(CAPTAIN_HIGHLIGHT_UNTIL_NW, 0) <= CurTime() then return end

        local distant, executable = {}, {}
        local killRangeSqr = captainGetConfig().attack_range ^ 2
        for source in pairs(captainHighlightState.marked) do
            local visual = captainGetHighlightVisual(source)
            if not IsValid(visual) then continue end
            local list = ent:GetPos():DistToSqr(source:GetPos()) <= killRangeSqr and executable or distant
            list[#list + 1] = visual
        end

        if #distant > 0 then
            halo.Add(distant, CAPTAIN_HIGHLIGHT_COLOR, 2, 2, 1, true, true)
        end
        if #executable > 0 then
            local pulse = 1.5 + math.sin(CurTime() * 9) * 0.8
            halo.Add(executable, CAPTAIN_HIGHLIGHT_KILL, pulse, pulse, 2, true, true)
        end
    end)

    hook.Add("PostDrawTranslucentRenderables", "blast_captainclark_highlight_world_fx", function(_, skybox)
        if skybox then return end
        local ent = captainGetLocalHighlightEnt()
        if not IsValid(ent) then return end

        local startAt = ent:GetNWFloat(CAPTAIN_HIGHLIGHT_START_NW, 0)
        local untilAt = ent:GetNWFloat(CAPTAIN_HIGHLIGHT_UNTIL_NW, 0)
        if startAt <= 0 or untilAt <= CurTime() then return end

        local now = CurTime()
        local pulseFrac = math.Clamp((now - startAt) / CAPTAIN_HIGHLIGHT_PULSE_TIME, 0, 1)
        local pulseFade = 1 - pulseFrac
        local easedPulse = 1 - ((1 - pulseFrac) ^ 3)
        local radius = captainGetConfig().highlight_radius * easedPulse
        local origin = captainHighlightState.origin + Vector(0, 0, 5)

        render.SetMaterial(captainHighlightBeamMat)
        if pulseFrac < 1 then
            local ringColor = Color(
                CAPTAIN_HIGHLIGHT_BRIGHT.r,
                CAPTAIN_HIGHLIGHT_BRIGHT.g,
                CAPTAIN_HIGHLIGHT_BRIGHT.b,
                230 * pulseFade
            )
            captainDrawHighlightRing(origin, CAPTAIN_WORLD_FORWARD, CAPTAIN_WORLD_RIGHT, radius, 0, ringColor, 12 + pulseFade * 10, 72)
            captainDrawHighlightRing(origin + Vector(0, 0, 3), CAPTAIN_WORLD_FORWARD, CAPTAIN_WORLD_RIGHT, math.max(radius - 28, 1), 0, Color(91, 150, 112, 175 * pulseFade), 6, 72)

            for index = 0, 7 do
                local theta = math.rad(index * 45)
                local direction = Vector(math.cos(theta), math.sin(theta), 0)
                render.DrawBeam(
                    origin + direction * math.max(radius - 30, 0),
                    origin + direction * (radius + 24),
                    3,
                    0,
                    1,
                    Color(137, 200, 151, 180 * pulseFade)
                )
            end
        end

        local remainingFrac = math.Clamp((untilAt - now) / math.max(untilAt - startAt, 0.01), 0, 1)
        local fadeIn = math.Clamp((now - startAt) / 0.25, 0, 1)
        local alphaMul = math.min(fadeIn, math.Clamp(remainingFrac * 4, 0, 1))
        local killRangeSqr = captainGetConfig().attack_range ^ 2
        cam.IgnoreZ(true)
        for source in pairs(captainHighlightState.marked) do
            local markerPos, visual = captainGetHighlightTargetPos(source)
            if not markerPos or not IsValid(visual) then continue end

            local executable = ent:GetPos():DistToSqr(source:GetPos()) <= killRangeSqr
            local baseColor = executable and CAPTAIN_HIGHLIGHT_KILL or CAPTAIN_HIGHLIGHT_COLOR
            local pulse = executable and (1 + math.sin(now * 10) * 0.12) or (1 + math.sin(now * 3) * 0.05)
            local color = Color(baseColor.r, baseColor.g, baseColor.b, 220 * alphaMul)
            render.SetMaterial(captainHighlightBeamMat)
            if source:IsPlayer() then
                local groundPos, groundAxisA, groundAxisB = captainGetHighlightGroundTransform(source, visual)
                if groundPos then
                    local groundRadius = 37 * pulse
                    captainDrawHighlightRing(groundPos, groundAxisA, groundAxisB, groundRadius, 0, color, 3, 48)
                end
            end

            if captainGetConfig().highlight_hat_enabled
                and source:IsPlayer()
                and captainPirateHatMarkerMat
                and not captainPirateHatMarkerMat:IsError()
            then
                render.SetMaterial(captainPirateHatMarkerMat)
                render.DrawSprite(
                    markerPos + Vector(0, 0, 8),
                    54 * pulse,
                    54 * pulse,
                    Color(baseColor.r, baseColor.g, baseColor.b, 245 * alphaMul)
                )
            end
        end
        cam.IgnoreZ(false)
    end)

    local captainInfoState = {
        frame = nil,
        rightNative = nil,
        toggleDown = false,
        open = false,
        nativeProgress = 0,
        nativeTarget = 0,
    }

    local captainInfoCards = {
        {
            title = "Kill",
            key = "M1",
            icon = captainKillHudMat,
            desc = "Close-range execution attack with Captain Clark.",
        },
        {
            title = "Highlight",
            key = "R",
            icon = captainHighlightHudMat,
            desc = "Send a curse pulse that marks nearby living targets.",
        },
    }

    local function captainWrapInfoText(text, font, maxWidth)
        surface.SetFont(font)
        local words = string.Explode(" ", tostring(text or ""))
        local lines = {}
        local current = ""
        for _, word in ipairs(words) do
            local test = current == "" and word or (current .. " " .. word)
            local width = surface.GetTextSize(test)
            if current ~= "" and width > maxWidth then
                lines[#lines + 1] = current
                current = word
            else
                current = test
            end
        end
        if current ~= "" then lines[#lines + 1] = current end
        return lines
    end

    local function captainDrawFilledCircle(x, y, radius, color, segments)
        local poly = {}
        segments = segments or 32
        for index = 0, segments do
            local angle = math.rad((index / segments) * -360)
            poly[#poly + 1] = {
                x = x + math.sin(angle) * radius,
                y = y + math.cos(angle) * radius,
            }
        end
        draw.NoTexture()
        surface.SetDrawColor(color)
        surface.DrawPoly(poly)
    end

    captainInfoState.getPanelBounds = function()
        local screenW, screenH = ScrW(), ScrH()
        local panelW = math.floor(screenW * 0.86)
        local preferredY = math.floor(screenH * 0.27)
        local minimumHeight = math.Round(460 * captainInfoScale)
        local panelY = math.min(preferredY, math.max(screenH - minimumHeight, 0))
        local panelH = math.min(screenH - panelY, math.max(math.floor(screenH * 0.46), minimumHeight))
        return math.floor(screenW * 0.07), panelY, panelW, panelH
    end

    local function captainEnsureInfoPanel()
        if IsValid(captainInfoState.frame) then return captainInfoState.frame end

        local frame = vgui.Create("EditablePanel")
        frame:SetSize(ScrW(), ScrH())
        frame:SetPos(0, 0)
        frame:SetVisible(false)
        frame:SetAlpha(0)
        frame:SetMouseInputEnabled(false)
        frame:SetKeyboardInputEnabled(false)
        function frame:Paint(w, h)
            draw.RoundedBox(0, 0, 0, w, h, Color(8, 14, 10, 222))
        end

        local rightNative = vgui.Create("EditablePanel", frame)
        local panelX, panelY, panelW, panelH = captainInfoState.getPanelBounds()
        rightNative:SetSize(panelW, panelH)
        rightNative:SetPos(panelX, panelY)
        rightNative:SetMouseInputEnabled(false)
        rightNative:SetKeyboardInputEnabled(false)
        function rightNative:Paint(w, h)
            local scale = captainInfoScale
            local abilityW = math.max(w * 0.22, 180 * scale)
            local frameAlpha = frame:IsVisible() and (frame:GetAlpha() or 255) or 0
            local alpha = math.min(frameAlpha, (captainInfoState.nativeProgress or 0) * 255)
            local descFont = "BlastCaptainClarkInfoAbilityDesc"
            local descLineH = draw.GetFontHeight(descFont)
            local descMaxW = math.max(abilityW - 12 * scale, 80 * scale)
            local abilityCenterY = 98 * scale
            local cardSpacing = math.min(abilityW * 1.08, 360 * scale)
            local firstCenterX = w * 0.5 - cardSpacing * (#captainInfoCards - 1) * 0.5

            for cardIndex, card in ipairs(captainInfoCards) do
                local centerX = firstCenterX + (cardIndex - 1) * cardSpacing
                captainDrawFilledCircle(centerX, abilityCenterY, 88 * scale, Color(18, 36, 25, alpha * 0.30), 40)
                for borderRadius = 88 * scale, 94 * scale do
                    surface.DrawCircle(centerX, abilityCenterY, borderRadius, Color(91, 150, 112, alpha))
                end
                if card.icon and not card.icon:IsError() then
                    local iconSize = card.key == "M1" and 202 * scale or 152 * scale
                    surface.SetMaterial(card.icon)
                    surface.SetDrawColor(255, 255, 255, alpha)
                    surface.DrawTexturedRect(centerX - iconSize * 0.5, abilityCenterY - iconSize * 0.5, iconSize, iconSize)
                end

                draw.SimpleText(card.title, "BlastCaptainClarkInfoAbilityTitle", centerX, 224 * scale, Color(180, 199, 116, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

                local keySize = 76 * scale
                local keyY = 264 * scale
                if card.key == "M1" and captainMouse1Mat and not captainMouse1Mat:IsError() then
                    surface.SetMaterial(captainMouse1Mat)
                    surface.SetDrawColor(255, 255, 255, alpha)
                    surface.DrawTexturedRect(centerX - keySize * 0.5, keyY, keySize, keySize)
                elseif card.key == "R" and captainKeycapMat and not captainKeycapMat:IsError() then
                    surface.SetMaterial(captainKeycapMat)
                    surface.SetDrawColor(255, 255, 255, alpha)
                    surface.DrawTexturedRect(centerX - keySize * 0.5, keyY, keySize, keySize)
                    draw.SimpleText("R", "BlastCaptainClarkInfoAbilityTitle", centerX, keyY + keySize * 0.48, Color(25, 32, 27, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end

                local wrapped = captainWrapInfoText(card.desc, descFont, descMaxW)
                for lineIndex, line in ipairs(wrapped) do
                    draw.SimpleText(line, descFont, centerX, 350 * scale + (lineIndex - 1) * descLineH, Color(242, 240, 232, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
                end
            end
        end

        captainInfoState.frame = frame
        captainInfoState.rightNative = rightNative
        return frame
    end

    local function captainSetInfoPanelOpen(open)
        captainInfoState.open = open == true
        local frame = captainEnsureInfoPanel()
        if not IsValid(frame) then return end
        if captainInfoState.open then
            captainInfoState.nativeTarget = 1
            captainInfoState.nativeProgress = 0
            frame:SetVisible(true)
            frame:Stop()
            frame:SetAlpha(0)
            frame:AlphaTo(255, 0.22, 0)
        else
            captainInfoState.nativeTarget = 0
            frame:Stop()
            frame:AlphaTo(0, 0.18, 0)
            timer.Simple(0.22, function()
                if IsValid(frame) and not captainInfoState.open then frame:SetVisible(false) end
            end)
        end
    end

    local function captainTryWrapBasePillHud()
        if _G.__blastCaptainClarkWrappedPillHud then return end
        local hudHooks = hook.GetTable().HUDPaint or {}
        local original = hudHooks["pk_pill_hud"]
        if not isfunction(original) then return end

        _G.__blastCaptainClarkWrappedPillHud = true
        _G.__blastCaptainClarkOriginalPillHud = original
        hook.Remove("HUDPaint", "pk_pill_hud")
        hook.Add("HUDPaint", "pk_pill_hud", function(...)
            local ply = LocalPlayer()
            if IsValid(ply) and captainIsPill(captainGetMapped(ply)) then return end
            return _G.__blastCaptainClarkOriginalPillHud(...)
        end)
    end

    timer.Simple(0, captainTryWrapBasePillHud)
    hook.Add("InitPostEntity", "blast_captainclark_wrap_base_hud", captainTryWrapBasePillHud)

    hook.Add("Think", "blast_captainclark_info_panel", function()
        local ply = LocalPlayer()
        local mapped = IsValid(ply) and captainGetMapped(ply) or nil
        if captainIsPill(mapped) then
            local scale = captainGetModelScale(mapped)
            if math.abs((mapped.captainClarkCameraScale or 0) - scale) > 0.001 then
                captainApplyScaledCamera(mapped)
            end
        end
        local hasPill = IsValid(ply) and ply:Alive() and captainIsPill(mapped)
        local canOpen = hasPill
            and not gui.IsGameUIVisible()
            and not gui.IsConsoleVisible()
            and input.IsKeyDown(KEY_P)

        if canOpen and not captainInfoState.toggleDown then
            captainInfoState.open = not captainInfoState.open
            captainSetInfoPanelOpen(captainInfoState.open)
            surface.PlaySound(captainInfoState.open and "buttons/button15.wav" or "buttons/button19.wav")
        end
        captainInfoState.toggleDown = canOpen and true or false

        if not hasPill and captainInfoState.open then captainSetInfoPanelOpen(false) end
        local nativeTarget = captainInfoState.nativeTarget or 0
        local nativeProgress = captainInfoState.nativeProgress or 0
        local nativeSpeed = nativeTarget > nativeProgress and 8 or 10
        nativeProgress = Lerp(math.Clamp(FrameTime() * nativeSpeed, 0, 1), nativeProgress, nativeTarget)
        if math.abs(nativeProgress - nativeTarget) <= 0.001 then nativeProgress = nativeTarget end
        captainInfoState.nativeProgress = nativeProgress

        if IsValid(captainInfoState.frame) then
            captainInfoState.frame:SetSize(ScrW(), ScrH())
            captainInfoState.frame:SetPos(0, 0)
            if IsValid(captainInfoState.rightNative) then
                local panelX, panelY, panelW, panelH = captainInfoState.getPanelBounds()
                captainInfoState.rightNative:SetSize(panelW, panelH)
                captainInfoState.rightNative:SetPos(panelX, panelY + math.Round((1 - nativeProgress) * 48))
            end
        end
    end)

    net.Receive(CAPTAIN_NET_SYNC, function()
        BlastCaptainClarkConfig = captainClampConfig(util.JSONToTable(net.ReadString() or ""))
        local mapped = captainGetMapped(LocalPlayer())
        if captainIsPill(mapped) then
            mapped.captainClarkCameraScale = nil
            captainApplyScaledCamera(mapped)
        end
    end)

    hook.Add("CalcView", "blast_captainclark_execution_camera", function(ply, origin, angles, fov)
        if not IsValid(ply) or ply:GetNWFloat(CAPTAIN_EXEC_UNTIL_NW, 0) <= CurTime() then return end
        local attacker = ply:GetNWEntity(CAPTAIN_EXEC_TARGET_NW)
        if not IsValid(attacker) then return end

        local pill = captainGetMapped(attacker)
        if not captainIsPill(pill) then return end
        local puppet = captainGetPuppet(pill)
        if not IsValid(puppet) then return end

        local focus = (puppet:WorldSpaceCenter() + ply:WorldSpaceCenter()) * 0.5 + Vector(0, 0, 12)
        local function executionView(cameraPos)
            local direction = focus - cameraPos
            local cameraAngles = direction:LengthSqr() > 0.001 and direction:Angle() or puppet:GetAngles()
            cameraAngles.r = 0
            return {
                origin = cameraPos,
                angles = cameraAngles,
                fov = math.min(fov, 80),
                drawviewer = false,
            }
        end

        local attachment = puppet:LookupAttachment("camera")
        if attachment and attachment > 0 then
            local cameraAttachment = puppet:GetAttachment(attachment)
            if cameraAttachment and isvector(cameraAttachment.Pos) then
                local offsetAngles = Angle(90, 0, -90)
                local _, cameraAngles = LocalToWorld(
                    vector_origin,
                    offsetAngles,
                    vector_origin,
                    cameraAttachment.Ang
                )

                return {
                    origin = cameraAttachment.Pos,
                    angles = cameraAngles,
                    fov = math.min(fov, 80),
                    drawviewer = false,
                }
            end
        end

        local bone = puppet:LookupBone("camera")
        if bone and bone >= 0 then
            local pos = select(1, puppet:GetBonePosition(bone))
            if pos and pos ~= vector_origin then
                return executionView(pos)
            end
        end

        local focus = puppet:WorldSpaceCenter()
        local wanted = focus - puppet:GetForward() * 120 + puppet:GetRight() * 45 + Vector(0, 0, 38)
        local tr = util.TraceHull({
            start = focus,
            endpos = wanted,
            mins = Vector(-4, -4, -4),
            maxs = Vector(4, 4, 4),
            filter = {ply, attacker, pill, puppet},
            mask = MASK_SOLID_BRUSHONLY,
        })
        local camPos = tr.Hit and tr.HitPos + tr.HitNormal * 5 or wanted
        return {
            origin = camPos,
            angles = (focus - camPos):Angle(),
            fov = fov,
            drawviewer = false,
        }
    end)

    hook.Add("HUDPaint", "blast_captainclark_hud", function()
        local ent = captainGetMapped(LocalPlayer())
        if not captainIsPill(ent) then return end

        local size = math.min(ScrW(), ScrH()) * 0.1
        local x = size + 12
        local y = ScrH() - size
        local bgRadius = size * 0.62

        if captainHudBgMat and not captainHudBgMat:IsError() then
            local bgSize = size * 1.8
            surface.SetMaterial(captainHudBgMat)
            surface.SetDrawColor(255, 255, 255, 235)
            surface.DrawTexturedRect(x - bgSize * 0.5, y - bgSize * 0.5, bgSize, bgSize)
        end

        if captainKillHudMat and not captainKillHudMat:IsError() then
            local iconSize = bgRadius * 2.9
            surface.SetMaterial(captainKillHudMat)
            surface.SetDrawColor(255, 255, 255, 255)
            surface.DrawTexturedRect(
                x - iconSize * 0.5,
                y - iconSize * 0.5,
                iconSize,
                iconSize
            )
        end
    end)

    local function captainStyleSlider(slider)
        if IsValid(slider.Label) then
            slider.Label:SetTextColor(color_black)
            if slider.Label.SetDark then slider.Label:SetDark(true) end
        end
        if IsValid(slider.TextArea) and slider.TextArea.SetTextColor then
            slider.TextArea:SetTextColor(color_black)
        end
        slider:SetHeight(16)
        return slider
    end

    local function captainAddSlider(panel, label, key, minValue, maxValue, decimals, controls)
        local slider = vgui.Create("DNumSlider")
        slider:SetText(label)
        slider:SetMinMax(minValue, maxValue)
        slider:SetDecimals(decimals)
        slider:SetValue(captainGetConfig()[key])
        captainStyleSlider(slider)
        panel:AddItem(slider)
        controls[key] = slider
        return slider
    end

    local function captainAddCheckbox(panel, label, key, controls)
        local checkbox = vgui.Create("DCheckBoxLabel")
        checkbox:SetText(label)
        checkbox:SetTextColor(color_black)
        checkbox:SetValue(captainGetConfig()[key] and 1 or 0)
        checkbox:SizeToContents()
        panel:AddItem(checkbox)
        controls[key] = checkbox
        return checkbox
    end

    local function captainReadControls(controls)
        local cfg = table.Copy(captainGetConfig())
        for key, control in pairs(controls) do
            if control.GetChecked then
                cfg[key] = control:GetChecked()
            else
                cfg[key] = control:GetValue()
            end
        end
        return captainClampConfig(cfg)
    end

    local function captainSendConfig(cfg)
        net.Start(CAPTAIN_NET_SAVE)
        net.WriteString(util.TableToJSON(captainClampConfig(cfg), false) or "{}")
        net.SendToServer()
    end

    hook.Add("PopulateToolMenu", "blast_captainclark_populate_menu", function()
        spawnmenu.AddToolCategory("Utilities", "Blastnit Pills", "Blastnit Pills")
        spawnmenu.AddToolMenuOption("Utilities", "Blastnit Pills", "BlastnitPills_CaptainClark", "Captain Clark", "", "", function(panel)
            panel:ClearControls()
            panel:Help("Captain Clark Pill")
            panel:ControlHelp("Settings are server-side and require admin access to save.")

            local controls = {}
            panel:Help("Pill")
            captainAddSlider(panel, "Health", "health", 1, 100000, 0, controls)
            captainAddSlider(panel, "Model scale", "model_scale", 0.1, 5, 2, controls)
            captainAddSlider(panel, "Walk speed", "walk_speed", 1, 1500, 0, controls)
            captainAddSlider(panel, "Run speed", "run_speed", 1, 1800, 0, controls)
            captainAddSlider(panel, "Crawl speed", "ducked_speed", 1, 1500, 0, controls)
            captainAddSlider(panel, "Third-person distance", "camera_distance", 50, 700, 0, controls)
            panel:ControlHelp("Camera distance scales automatically with the model scale.")

            panel:Help("Execution (M1)")
            captainAddSlider(panel, "Kill distance", "attack_range", 32, 500, 0, controls)
            captainAddSlider(panel, "Cooldown", "attack_cooldown", 0, 60, 2, controls)
            captainAddSlider(panel, "Damage", "execution_damage", 1, 1000000, 0, controls)
            panel:ControlHelp("M1 can execute players, NPCs and NextBots inside this distance.")

            panel:Help("Captain's Curse (R)")
            captainAddSlider(panel, "Highlight radius", "highlight_radius", 100, 30000, 0, controls)
            captainAddSlider(panel, "Highlight duration", "highlight_duration", 0.5, 30, 1, controls)
            captainAddSlider(panel, "Highlight cooldown", "highlight_cooldown", 0, 60, 1, controls)
            captainAddCheckbox(panel, "Show pirate hat marker", "highlight_hat_enabled", controls)
            panel:ControlHelp("The expanding pulse marks living targets as it reaches them.")

            local save = vgui.Create("DButton")
            save:SetText("Save Config")
            save:SetTall(30)
            save.DoClick = function()
                if not LocalPlayer():IsAdmin() then
                    notification.AddLegacy("Captain Clark config requires admin access.", NOTIFY_ERROR, 4)
                    return
                end
                captainSendConfig(captainReadControls(controls))
            end
            panel:AddItem(save)

            local reset = vgui.Create("DButton")
            reset:SetText("Reset to Default")
            reset:SetTall(30)
            reset.DoClick = function()
                local defaults = table.Copy(CAPTAIN_DEFAULT_CONFIG)
                for key, control in pairs(controls) do
                    if control.SetChecked and isbool(defaults[key]) then
                        control:SetChecked(defaults[key])
                    else
                        control:SetValue(defaults[key])
                    end
                end
                if LocalPlayer():IsAdmin() then
                    captainSendConfig(defaults)
                else
                    notification.AddLegacy("Defaults restored locally. Admin access is required to save.", NOTIFY_HINT, 4)
                end
            end
            panel:AddItem(reset)
        end)
    end)
end

pk_pills.packStart("Captain Clark", "blast_captainclark_pack", "blast/captainclark/kill.png")

pk_pills.register(FORM_CAPTAIN_CLARK, {
    printName = "Captain Clark",
    side = "blast_captainclark_pack",
    type = "ply",
    model = CAPTAIN_MODEL,
    health = captainGetConfig().health,
    modelScale = captainGetConfig().model_scale,
    moveSpeed = {
        walk = captainGetConfig().walk_speed,
        run = captainGetConfig().run_speed,
        ducked = captainGetConfig().ducked_speed,
    },
    jumpPower = 0,
    movePoseMode = "xy",
    zeroMovePoseOnAnim = false,
    camera = {
        dist = captainGetConfig().camera_distance,
        offset = Vector(0, 0, CAPTAIN_CAMERA_BASE_HEIGHT),
    },
    hull = Vector(21, 21, 80),
    duckBy = 28,
    anims = {
        default = {
            idle = "Idle",
            walk = "Walk",
            run = "Run",
            crouch = "CIdle",
            crouch_walk = "CWalk",
            attack = "Kill",
            attack_rate = 1,
        },
    },
    initialize = function(ply, ent)
        if not SERVER or not IsValid(ply) or not IsValid(ent) then return end
        ent:SetNWFloat(CAPTAIN_COOLDOWN_NW, 0)
        ent:SetNWFloat(CAPTAIN_COOLDOWN_START_NW, 0)
        ent:SetNWFloat(CAPTAIN_HIGHLIGHT_START_NW, 0)
        ent:SetNWFloat(CAPTAIN_HIGHLIGHT_UNTIL_NW, 0)
        ent:SetNWFloat(CAPTAIN_HIGHLIGHT_COOLDOWN_NW, 0)
        captainApplyConfigToActivePills()
        ply:SetMaxHealth(captainGetConfig().health)
        ply:SetHealth(captainGetConfig().health)
    end,
    attack = {
        mode = "trigger",
        func = function(ply, ent)
            if not SERVER or not IsValid(ply) or not IsValid(ent) then return end
            if ent.captainExecutionData then return end
            if ent:GetNWFloat(CAPTAIN_COOLDOWN_NW, 0) > CurTime() then return end

            local target = captainFindTarget(ply, ent, captainGetConfig().attack_range)
            if IsValid(target) then captainStartExecution(ply, ent, target) end
        end,
    },
    attack2 = {
        mode = "trigger",
        func = function(ply, ent)
            if not SERVER or not IsValid(ply) or not IsValid(ent) then return end
            captainDropHeldRagdoll(ent)
        end,
    },
    reload = function(ply, ent)
        if not SERVER or not IsValid(ply) or not IsValid(ent) then return end
        if ent.captainExecutionData then return end
        if ent:GetNWFloat(CAPTAIN_HIGHLIGHT_COOLDOWN_NW, 0) > CurTime() then return end

        local now = CurTime()
        local cfg = captainGetConfig()
        ent:SetNWFloat(CAPTAIN_HIGHLIGHT_START_NW, now)
        ent:SetNWFloat(CAPTAIN_HIGHLIGHT_UNTIL_NW, now + cfg.highlight_duration)
        ent:SetNWFloat(CAPTAIN_HIGHLIGHT_COOLDOWN_NW, now + cfg.highlight_cooldown)
        if pk_pills.setHNSCooldown then pk_pills.setHNSCooldown(ent, "highlight", cfg.highlight_cooldown) end
    end,
}, function(form)
    -- Sherlock HnS: teclas, recargas e HUD pela Abilities API; mortes pela Kill API.
    -- Os ramos de dano legado do codigo valem so para Sandbox/NPCs (sem SherlockHNS).
    form.hnsKillAPI = true
    form.hnsAbilities = {
        { id = "execute", name = "Execucao", key = IN_ATTACK, order = 1, OnUse = form.attack.func },
        { id = "drop", name = "Soltar", key = IN_ATTACK2, order = 2, OnUse = form.attack2.func },
        { id = "highlight", name = "Destacar", key = IN_RELOAD, order = 3, OnUse = form.reload },
    }
    form.attack, form.attack2, form.reload = nil, nil, nil
end)

hook.Add("PlayerFootstep", "blast_captainclark_mute_player_steps", function(ply)
    if captainIsPill(captainGetMapped(ply)) then return true end
end)
