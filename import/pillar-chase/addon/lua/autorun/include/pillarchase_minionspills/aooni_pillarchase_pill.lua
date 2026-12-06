AddCSLuaFile()

local preservedmats = {
    ["ShapeshiftAbilityIcon"] = Material("icons/pillarchase/ShapeshiftAbilityIcon.png"),
    ["OniVision_png"] = Material("icons/pillarchase/OniVision_png.png"),
}

pk_pills.register('pill_pillarchaserecode_aooni_mini', {

    printName='Mini-Oni',
    pc2_recode_pill = true,
    model="models/nick/pillarchaserecode/aooni/clone.mdl",
    Health = 900,
    
    modelScale='1',

    gentoi_basepill = true,
    noragdoll = false,
    muteSteps = true,
    type='ply',

    anims={
        default={
            KillAnim = "KillAnim",
            idle="ref",
            run= "ref",
            walk="ref",
            glide= "ref"
        },
        newdefualt={
            KillAnim = "KillAnim",
            idle = function(e, ent)
                if not ent:GetNW2Bool("AoOni_transofmration_ability") then return 'idle' end
                local puppet = ent:GetPuppet()

                if not IsValid(puppet) then return end

                for i = 0, puppet:GetSequenceCount() - 1 do
                    local sequence = puppet:GetSequenceName(i)

                    if sequence and string.find(string.lower(sequence), "idle", 1, true) then
                        return sequence
                    end
                end
            end,

            run = function(e, ent)
                if not ent:GetNW2Bool("AoOni_transofmration_ability") then return 'walk' end
                local puppet = ent:GetPuppet()

                if not IsValid(puppet) then return end

                local puppet = ent:GetPuppet()

                if not IsValid(puppet) then return end

                local fallbackSequence = nil

                for i = 0, puppet:GetSequenceCount() - 1 do
                    local sequence = puppet:GetSequenceName(i)
                    local lowerSequence = sequence and string.lower(sequence)

                    if lowerSequence == "run_all" then
                        return sequence
                    end

                    if lowerSequence and string.find(lowerSequence, "run", 1, true) then
                        if not fallbackSequence or #sequence < #fallbackSequence then
                            fallbackSequence = sequence
                        end
                    end
                end

                if fallbackSequence then
                    return fallbackSequence
                end

                for i = 0, puppet:GetSequenceCount() - 1 do
                    local sequence = puppet:GetSequenceName(i)

                    if sequence and string.find(string.lower(sequence), "walk", 1, true) then
                        return sequence
                    end
                end
                for i = 0, puppet:GetSequenceCount() - 1 do
                    local sequence = puppet:GetSequenceName(i)

                    if sequence and string.find(string.lower(sequence), "idle", 1, true) then
                        return sequence
                    end
                end
            end,

            walk = function(e, ent)
                if not ent:GetNW2Bool("AoOni_transofmration_ability") then return 'walk' end

                local puppet = ent:GetPuppet()

                if not IsValid(puppet) then return end

                for i = 0, puppet:GetSequenceCount() - 1 do
                    local sequence = puppet:GetSequenceName(i)

                    if sequence and string.find(string.lower(sequence), "walk", 1, true) then
                        return sequence
                    end
                end
                for i = 0, puppet:GetSequenceCount() - 1 do
                    local sequence = puppet:GetSequenceName(i)

                    if sequence and string.find(string.lower(sequence), "idle", 1, true) then
                        return sequence
                    end
                end
            end,

            glide = function(e, ent)
                if not ent:GetNW2Bool("AoOni_transofmration_ability") then return 'idle' end

                local puppet = ent:GetPuppet()

                if not IsValid(puppet) then return end

                for i = 0, puppet:GetSequenceCount() - 1 do
                    local sequence = puppet:GetSequenceName(i)

                    if sequence and string.find(string.lower(sequence), "jump", 1, true) then
                        return sequence
                    end
                    if sequence and string.find(string.lower(sequence), "fall", 1, true) then
                        return sequence
                    end
                    if sequence and string.find(string.lower(sequence), "glide", 1, true) then
                        return sequence
                    end
                end
            end,
        },
        ShouldAlternate={
            ref= function(ent) 
                if ent:GetPillUser():GetVelocity():Length() > 0.1 and ent:GetPillUser():IsOnGround() then
                    return 'walk'
                end
                return 'idle'
            end,
        },
    },

    gentoi_animrates_pills = function(ply,ent)
        if ent:GetPillUser():GetVelocity():Length() then
            if ent:GetNW2Bool("AoOni_transofmration_ability") then
                return GetConVar("Nickpills_pillarchase_walkframes"):GetBool() and ent:GetPillUser():GetVelocity():Length()/300 or 1
            else
                return GetConVar("Nickpills_pillarchase_walkframes"):GetBool() and ent:GetPillUser():GetVelocity():Length()/100 or 1
            end
        end
        return 1
    end,

    gentoi_angle_pills = function(ply,ent)
        
        local SetAngleto
        local curAng

        local puppet = ent:GetPuppet()

        if SERVER then curAng = puppet:GetAngles() else curAng = puppet:GetRenderAngles() or Angle(0,0,0) end
        SetAngleto = curAng

        local vel = ply:GetVelocity()
        vel.z = 0

        local lerpfactor = math.min(FrameTime() * 7, 1)

        if ent:GetNW2Bool("AoOni_transofmration_ability") then
            local angs = ply:EyeAngles()
            angs.p = 0
            SetAngleto = LerpAngle(lerpfactor, curAng, angs)
        else

            if vel:Length2DSqr() > 1 then
                local targetAng = vel:Angle()
                targetAng.p = 0
                targetAng.r = 0

                SetAngleto = LerpAngle(lerpfactor, curAng, targetAng)
            end
        end

        return SetAngleto
        --[[]
        if ent:GetPillUser():GetVelocity():Length() > 0.1 and ent:GetPillUser():IsOnGround() then
            return 'notshftlock'
        end
        if ent:GetPillUser():IsOnGround() then
            return 'notanything'
        else
            return 'notshftlock'
        end]]
    end,

    gentoi_basepill_camtable = function(ply,ent)
        local basetable =  {
            startoffset = Vector(30,0,0),  -- left-up, front-back, up-down
            dist=110,
            fov = ply:GetInfoNum("gentoipills_basefov", 80),
            id = 0,
            transition = 0.85,
            bonecenter = "Head",
            cameraentity = ent:GetPuppet(),
            targetviewentity = nil
        }

        if ent:GetNW2Bool("AoOni_transofmration_ability") then
            basetable =  {
                startoffset = Vector(10,0,35),  -- left-up, front-back, up-down
                dist=125,
                fov = ply:GetInfoNum("gentoipills_basefov", 80),
                id = 1,
                transition = 0.85,
                targetviewentity = nil
            }
        end

        return basetable
    end,

    movePoseMode="xy",

    aim={
        xPose="aim_yaw",
        yPose="aim_pitch",
        nocrosshair = true
    },  
    
    nick_pcr_basepill_ui_abilityicons = {
        [1] = {
            shouldappear = function(e,uselessvar,ply,ent)
                return true
            end,
            icons = function(uselessvar,ply,ent)
                return preservedmats["ShapeshiftAbilityIcon"]
            end,
            keybind = function(uselessvar,ply,ent)
                local input2 = ply:GetInfoNum("Nickpills_pillarchase_aooni_minion_keybind_shapeshift", 108)
                local name = input.GetKeyName(input2)
                return string.upper(name)
            end,
            cooldown = function(uselessvar,ply,ent)
                return ent:GetNW2Float("aooni_shapeshift_cd")
            end,
            maximumcooldown = function(uselessvar,ply,ent)
                return ent:GetNW2Float("aooni_shapeshift_cd_duration")
            end,
            Name = "Shapeshift",
            survivor = false,
            font = "CreditsText",
        },
        [2] = {
            shouldappear = function(e,uselessvar,ply,ent)
                return true
            end,
            icons = function(uselessvar,ply,ent)
                return preservedmats["OniVision_png"]
            end,
            keybind = function(uselessvar,ply,ent)
                local input2 = ply:GetInfoNum("Nickpills_pillarchase_aooni_minion_keybind_OniVision", KEY_F)
                local name = input.GetKeyName(input2)
                return string.upper(name)
            end,
            cooldown = function(uselessvar,ply,ent)
                return ent:GetNW2Float("aooni_onivision_cd")
            end,
            maximumcooldown = function(uselessvar,ply,ent)
                return ent:GetNW2Float("aooni_onivision_cd_duration")
            end,
            Name = "Oni Vision",
        },
    },

    gentoi_basepill_event = function(ply, ent, event)
        local puppet = ent:GetPuppet()
        if event == "KillBodygroup" then
            puppet:SetBodygroup(0,1)
            puppet:SetBodygroup(1,1)
            puppet:SetBodygroup(3,1)
        end
        if event == "NormalBodygroup" then
            puppet:SetBodygroup(0,0)
            puppet:SetBodygroup(1,0)
            puppet:SetBodygroup(3,0)
        end

        if event == "Step" then

            local sequence = ent:GetPuppet():GetSequence()
            local animName = ent:GetPuppet():GetSequenceName(sequence)

            Gentoi_AdvancedPillSound(
                {
                    stringe = "pillarchaserecode/aooni/step.wav",
                    pitchPercent = 100,
                    volume = 0.75,
                    soundLevel = 90
                },
                ent
            )

        end
    end,

    gentoi_basepill_settingsinit = function(ply, ent)
        ent.nick_pc2_settingsapplied_state1 = 1
        if SERVER then


            ent.Nickpills_pillarchase_minioni_health_minioni = GetConVar("Nickpills_pillarchase_minioni_health_minioni"):GetFloat()

            ent.Nickpills_pillarchase_minioni_walk_normal = GetConVar("Nickpills_pillarchase_minioni_walk_normal"):GetFloat()
            ent.Nickpills_pillarchase_minioni_run_normal = GetConVar("Nickpills_pillarchase_minioni_run_normal"):GetFloat()
            ent.Nickpills_pillarchase_minioni_crawl_normal = GetConVar("Nickpills_pillarchase_minioni_crawl_normal"):GetFloat()
            ent.Nickpills_pillarchase_minioni_jumppower_normal = GetConVar("Nickpills_pillarchase_minioni_jumppower_normal"):GetFloat()

            -- shapeshift stats
            ent.Nickpills_pillarchase_minioni_walk_shapeshift = GetConVar("Nickpills_pillarchase_minioni_walk_shapeshift"):GetFloat()
            ent.Nickpills_pillarchase_minioni_run_shapeshift = GetConVar("Nickpills_pillarchase_minioni_run_shapeshift"):GetFloat()
            ent.Nickpills_pillarchase_minioni_crawl_shapeshift = GetConVar("Nickpills_pillarchase_minioni_crawl_shapeshift"):GetFloat()
            ent.Nickpills_pillarchase_minioni_jumppower_shapeshift = GetConVar("Nickpills_pillarchase_minioni_jumppower_shapeshift"):GetFloat()

            -- Oni Vision
            ent.Nickpills_pillarchase_minioni_OniVision_should = GetConVar("Nickpills_pillarchase_minioni_OniVision_should"):GetBool()
            ent.Nickpills_pillarchase_minioni_OniVision_cd = GetConVar("Nickpills_pillarchase_minioni_OniVision_cd"):GetFloat()
            ent.Nickpills_pillarchase_minioni_OniVision_staminadrain_multiplyer = GetConVar("Nickpills_pillarchase_minioni_OniVision_staminadrain_multiplyer"):GetFloat()
            ent.Nickpills_pillarchase_minioni_OniVision_staminaincrease_multiplyer = GetConVar("Nickpills_pillarchase_minioni_OniVision_staminaincrease_multiplyer"):GetFloat()

            -- Shape Shift
            ent.Nickpills_pillarchase_minioni_ShapeShift_should = GetConVar("Nickpills_pillarchase_minioni_ShapeShift_should"):GetBool()
            ent.Nickpills_pillarchase_minioni_ShapeShif_cd = GetConVar("Nickpills_pillarchase_minioni_ShapeShif_cd"):GetFloat()

            -- m1 stats
            ent.Nickpills_pillarchase_minioni_m1_damage = GetConVar("Nickpills_pillarchase_minioni_m1_damage"):GetFloat()


        end

    end,

    gentoi_basepill_init=function(ply,ent,puppet)
        ent.formTable.gentoi_basepill_settingsinit(ply,ent,puppet)

        if SERVER then
            local health = ent.Nickpills_pillarchase_minioni_health_minioni or 100
            ply:SetMaxHealth(health)
            ply:SetHealth(health)

            ent:SetNW2Bool("aooni_pcr_bool", true)

            if ply:IsPlayer() then
                ent.StartModel = ply:GetModel()
            else
                ent.StartModel = "models/Barney.mdl"
            end
            Gentoi_AdvancedPillSound(
                {
                    stringe = "pillarchaserecode/aooni/reveal.wav",
                    pitchPercent = 100,
                    volume = 1,
                    soundLevel = 87
                },
                ent
            )
        end

        if SERVER then


        else
            if ply == LocalPlayer() then
                --CinemaBarEnable_gentoi(100)
            end
        end
    end,

    gentoi_basepill_onremove=function(ply,ent,puppet)
        if IsValid(ply) then
            ply:RemoveFlags(FL_NOTARGET)
            if SERVER then
                if ply.SetViewEntity then ply:SetViewEntity(nil) end
            end
        end
    end,

    nick_pcr_basepill_ui_alternativesicons = {
        ["onivsion"] = {
            ["Active"] = function(e,ply,ent)
                return ent:GetNW2Bool("aooni_onivision_press")
            end,
            ["Left Click"] = {
                shouldappear = function(e,uselessvar,ply,ent) return true end,
                Name = "Cancel",
            }
        },
    },

    gentoi_basepill_think = function(ply, ent)
        if not ent.nick_pc2_settingsapplied_state1 then return end
        if CLIENT then
            if not ent.SetChaseMusicInitilize_agatha_gentoi then
                ent.SetChaseMusicInitilize_agatha_gentoi = true
                ply.Gentoi_Chasemusic_shouldplay_killer = function(plye, currentenemy)
                    if !IsValid(ent) then return end
                    return true
                end
                ply.Gentoi_Chasemusic_shouldplay = function(plye, currentenemy)
                    if !IsValid(ent) then return end
                    return true
                end
            end
        end
        if SERVER then
            if ply.SetViewOffset then ply:SetViewOffset(Vector(0,0,90)) end
            local puppet = ent:GetPuppet()
            local speed = {
                ['walk'] = ent.Nickpills_pillarchase_minioni_walk_normal,
                ['run'] = ent.Nickpills_pillarchase_minioni_run_normal,
                ['ducked'] = ent.Nickpills_pillarchase_minioni_crawl_normal,
                ['jumppower'] = ent.Nickpills_pillarchase_minioni_jumppower_normal
            }

            local meterenergy = 3 * ent.Nickpills_pillarchase_minioni_OniVision_staminaincrease_multiplyer
            local cd = ent.Nickpills_pillarchase_minioni_OniVision_cd

            if ent:GetNW2Bool("aooni_onivision_press") then

                if not ent.aooni_onivision_press then
                    ent.aooni_onivision_press = true
                end
                meterenergy = -11 * ent.Nickpills_pillarchase_minioni_OniVision_staminadrain_multiplyer
                if ent:GetNW2Float("OniVision_energy_aooni") <= 0 then
                    ent:SetNW2Bool("aooni_onivision_press", false)


                    ent:SetNW2Float("aooni_onivision_cd", cd + CurTime() )
                    ent:SetNWFloat("aooni_onivision_cd_duration", cd)
                end
            else
                if ent.aooni_onivision_press then
                    ent.aooni_onivision_press = false
                    ent:SetNW2Float("aooni_onivision_cd", cd + CurTime() )
                    ent:SetNWFloat("aooni_onivision_cd_duration", cd)
                end
            end

            if not ent:GetNW2Bool("AoOni_transofmration_ability") then
                if ent.AoOni_transofmration_ability then
                    ent.AoOni_transofmration_ability = false


                    local oldMins, oldMaxs = ply:GetCollisionBounds()

                    ent:GetPuppet():SetModel("models/nick/pillarchaserecode/aooni/clone.mdl")

                    ply:SetCollisionBounds(oldMins, oldMaxs)
                end
            else
                speed["walk"] = ent.Nickpills_pillarchase_minioni_walk_shapeshift
                speed["run"] = ent.Nickpills_pillarchase_minioni_run_shapeshift
                speed["ducked"] = ent.Nickpills_pillarchase_minioni_crawl_shapeshift
                speed["jumppower"] = ent.Nickpills_pillarchase_minioni_jumppower_shapeshift
                if not ent.AoOni_transofmration_ability then
                    ent.AoOni_transofmration_ability = true

                    local oldMins, oldMaxs = ply:GetCollisionBounds()

                    ent:GetPuppet():SetModel(ent.StartModel)

                    ply:SetCollisionBounds(oldMins, oldMaxs)
                end
            end
            --

            ent:SetNW2Float("OniVision_energy_aooni", math.Clamp(ent:GetNW2Float("OniVision_energy_aooni") + (meterenergy * FrameTime()), 0, 100))


            if ent:GetNW2Bool("InSwing_agatha") then
                if not ent.InSwing_agatha_bool then
                    ent.InSwing_agatha_bool = true
                end
                local nearest
                local nearestDist = math.huge

                local attackPos = ent:GetPuppet():GetPos() + ent:GetPuppet():GetUp()*40 + ent:GetPuppet():GetForward()*40

                local range = 125

                for _, ent2 in pairs(ents.FindInSphere(attackPos, range )) do
                    if (ent2:IsPlayer() or ent2:IsNextBot() or ent2:IsNPC()) and ent2:Health() >= 0.1 then
                        if ent2 == ply then continue end
                        if ent2:IsPlayer() and ent2:Team() == TEAM_SPECTATOR then continue end
                        if bit.band(ent2:GetFlags(), FL_NOTARGET) ~= 0 then continue end

                        if not ConsideredAsEnemy_basepills(ply, ent, ent2) then continue end

                        if IsValid(ent2) then
                            local dist = ent:GetPos():DistToSqr(ent2:GetPos())

                            if dist < nearestDist then
                                nearestDist = dist
                                nearest = ent2
                            end
                        end
                    end
                end

                if IsValid(nearest) then
                    ent:SetNW2Entity("InSwing_agatha_entity", nearest)
                else
                    ent:SetNW2Entity("InSwing_agatha_entity", NULL)
                end
            else
                if ent.InSwing_agatha_bool then
                    ent.InSwing_agatha_bool = false
                end
                ent:SetNW2Entity("InSwing_agatha_entity", NULL)
            end

            if IsValid(ply) and IsValid(ent) then
                ply:SetWalkSpeed(math.Clamp(speed.walk,1,1e9))
                ply:SetRunSpeed(math.Clamp(speed.run,1,1e9))
                ply:SetCrouchedWalkSpeed(math.Clamp(speed.ducked,1,1e9))
                ply:SetJumpPower(math.Clamp(speed.jumppower,0,1e9))
            end
        end

        local puppet = ent:GetPuppet()

        local localvel = ply:WorldToLocal(ply:GetPos() + ply:GetVelocity())
        local maxdim = math.Max(math.abs(localvel.x), math.abs(localvel.y))
        local clampedvel = maxdim == 0 and Vector(0, 0, 0) or localvel / maxdim
        local move_dir = puppet:WorldToLocalAngles(ply:GetVelocity():Angle())
        puppet:SetPoseParameter("move_x", clampedvel.x)
        puppet:SetPoseParameter("move_y", -clampedvel.y)
        puppet:SetPoseParameter("move_yaw", move_dir.y)
        puppet:SetPoseParameter("move_scale", 1)
        seq_vel = puppet:GetSequenceGroundSpeed(puppet:GetSequence())

        if seq_vel ~= 0 then
            puppet:SetPoseParameter("move_x", math.Clamp(localvel.x / seq_vel, -.99, .99))
            puppet:SetPoseParameter("move_y", math.Clamp(-localvel.y / seq_vel, -.99, .99))
            puppet:SetPoseParameter("move_scale", math.Clamp(localvel:Length() / seq_vel, -.99, .99))
        end


    end,


    gentoi_basepill_uifunction_drawfunction=function(ply,ent,puppet)

        -- had to ask someone for this part of the code :,)
        local EntityTable = {}

        for i, v in ipairs(entityTable_pillarchase_recode()) do
            local endtime = v:GetNW2Float("aooni_infestion_debuff_pcr")

            if endtime > CurTime() then
                local rag = v:GetNWEntity("OM_ragdollentity")
                local ball = v:GetNW2Entity("GlowingBallThingy_OM")

                if IsValid(rag) then
                    v = rag
                end

                if v.pk_pill_ent then
                    if v.pk_pill_ent.GetPuppet then
                        v = v.pk_pill_ent:GetPuppet()
                    else
                        v = v.pk_pill_ent
                    end
                end

                table.insert(EntityTable, {
                    Entity = v,
                    EndTime = endtime
                })
            end
        end

        for i, v in ipairs(EntityTable) do
            local ent2 = v.Entity

            if IsValid(ent2) then
                local remaining = math.Clamp(v.EndTime - CurTime(), 0, ent2:GetNW2Float("aooni_infestion_debuff_pcr_duration") )
                local fraction = remaining / ent2:GetNW2Float("aooni_infestion_debuff_pcr_duration")

                local pos = ent2:WorldSpaceCenter():ToScreen()

                local radius = 50
                local thickness = 10
                local segments = 64

                draw.NoTexture()

                for j = 0, segments - 1 do
                    local startang = 90 - (j / segments) * 360
                    local endang = 90 - ((j + 1) / segments) * 360

                    for k = -thickness / 2, thickness / 2 do
                        local x1 = pos.x + math.cos(math.rad(startang)) * (radius + k)
                        local y1 = pos.y + math.sin(math.rad(startang)) * (radius + k)

                        local x2 = pos.x + math.cos(math.rad(endang)) * (radius + k)
                        local y2 = pos.y + math.sin(math.rad(endang)) * (radius + k)

                        surface.SetDrawColor(35, 35, 35, 200)
                        surface.DrawLine(x1, y1, x2, y2)
                    end
                end

                for j = 0, math.floor(segments * fraction) - 1 do
                    local startang = -90 - (j / segments) * 360 * fraction
                    local endang = -90 - ((j + 1) / segments) * 360 * fraction

                    for k = -thickness / 2, thickness / 2 do
                        local x1 = pos.x + math.cos(math.rad(startang)) * (radius + k)
                        local y1 = pos.y + math.sin(math.rad(startang)) * (radius + k)

                        local x2 = pos.x + math.cos(math.rad(endang)) * (radius + k)
                        local y2 = pos.y + math.sin(math.rad(endang)) * (radius + k)

                        surface.SetDrawColor(200, 200, 215, 255)
                        surface.DrawLine(x1, y1, x2, y2)
                    end
                end
            end
        end

    end,

    GentoiDisablePlayerMovement = function(ply, ent, mv, cmd)
    end,

    Gentoiclientsidemovement = function(ply, ent, cmd)
    end,

    nick_pcr_basepill_horizontalbar = {
        ["RageMetr"] = {
            ["Active"] = function(e,ply,ent) return true end,
            ["Name"] = "Oni Enery",
            ["NormalBar"] = {
                ["Color"] = function(e,ply,ent) return Color(129, 80, 204, 255) end,
                ["Factor"] = function(e,ply,ent) 

                    return ent:GetNW2Float("OniVision_energy_aooni") / 100
                end,
            },
        },
    },



    gentoi_basepill_buttondown = function(ply,ent,button)
        local puppet = ent:GetPuppet()

        if button == ply:GetInfoNum("Nickpills_pillarchase_keybind_changecolor", KEY_0) then
            if SERVER then
                if ply:IsPlayer() then
                    net.Start("aooni_modify_entity")
                    net.WriteEntity(ent:GetPuppet())
                    net.Send(ply)
                else
                    if ply:IsPossessed() then
                        net.Start("aooni_modify_entity")
                        net.WriteEntity(ent:GetPuppet())
                        net.Send(ply:GetPossessor())
                    end
                end
            end
            return
        end
        if button == 107 then
            if ent:GetNW2Bool("aooni_onivision_press") then
                ent:SetNW2Bool("aooni_onivision_press", false)
                return
            end
        end
        if button == 108 then
            if ent:GetNW2Bool("AoOni_transofmration_ability") then
                ent:SetNW2Bool("AoOni_transofmration_ability", false)
                ent:SetNW2Float("EndLag_aooni", CurTime()+0.1)

                Gentoi_AdvancedPillSound(
                    {
                        stringe = "pillarchaserecode/aooni/reveal.wav",
                        pitchPercent = 100,
                        volume = 1,
                        soundLevel = 87
                    },
                    ent
                )
                local effectData = EffectData()
                effectData:SetOrigin(ent:GetPos()+Vector(0,0,30))
                effectData:SetScale(0.5)
                util.Effect("effect_pcr_aooni_explode", effectData)

                local cd = ent.Nickpills_pillarchase_minioni_ShapeShif_cd
                ent:SetNW2Float("aooni_shapeshift_cd", cd + CurTime() )
                ent:SetNW2Float("aooni_shapeshift_cd_duration", cd)
                return
            end
        end
        
        if button == ply:GetInfoNum("Nickpills_pillarchase_aooni_minion_keybind_shapeshift", 108) then
            if not ent.Nickpills_pillarchase_minioni_ShapeShift_should then return end
            if ent:GetNW2Float("aooni_shapeshift_cd") >= CurTime() then return end

            if ent:GetNW2Bool("aooni_onivision_press") then return end
            if ent:GetNW2Bool("AoOni_transofmration_ability") then return end
            ent:SetNW2Bool("AoOni_transofmration_ability", true)

            Gentoi_AdvancedPillSound(
                {
                    stringe = "pillarchaserecode/aooni/transform.wav",
                    pitchPercent = 100,
                    volume = 1,
                    soundLevel = 87
                },
                ent
            )


            local effectData = EffectData()
            effectData:SetOrigin(ent:GetPos()+Vector(0,0,30))
            effectData:SetScale(0.5)
            util.Effect("effect_pcr_aooni_explode", effectData)
            
        end

        if button == ply:GetInfoNum("Nickpills_pillarchase_aooni_minion_keybind_OniVision", KEY_F) then
            if not ent.Nickpills_pillarchase_minioni_OniVision_should then return end
            if ent:GetNW2Float("aooni_onivision_cd") >= CurTime() then return end

            if ent:GetNW2Bool("aooni_onivision_press") then return end
            if ent:GetNW2Bool("aooni_burrow_press") then return end
            if ply:GetNWFloat("DisablePlayerMovement_duringjumpscare_pcr") >= CurTime() then return end
            if ent:GetNW2Bool("aooni_BruteStrength_press") then return end
            if ent:GetNW2Bool("AoOni_transofmration_ability") then return end
            ent:SetNW2Bool("aooni_onivision_press", true)
        end
    end,
    
    gentoi_basepill_buttonup = function(ply,ent,button)
    end,

    attack = {
        mode = 'trigger',
        func = function(ply, ent)
            if ent:GetNW2Float("EndLag_aooni") >= CurTime() then return end
            if ent:GetNW2Bool("AoOni_transofmration_ability") then return end
            if ent:GetNW2Bool("aooni_onivision_press") then return end
            if ent:GetNW2Bool("aooni_burrow_press") then return end
            if ply:GetNWFloat("DisablePlayerMovement_duringjumpscare_pcr") >= CurTime() then return end

            if ent:GetNW2Bool("InSwing_agatha") then return end
            if ent.InSwing_agatha_bool then return end

            local puppet = ent:GetPuppet()
            local chosen = ACT_RANGE_ATTACK1
            local layeredAnim = puppet:AddGesture(chosen, false)

            local current = 0
            local playbackRate = 1
            local fadeInTime = 0.25
            local fadeOutTime = 0.35

            function m1function(time)
                timer.Simple(time * (1/playbackRate), function()
                    if !IsValid(ent) then return end

                    local nearest = ent:GetNW2Entity("InSwing_agatha_entity")

                    if IsValid(nearest) then
                        if SERVER and ply:IsPlayer() then
                            net.Start("ShakeCamera_gentoim1")
                            net.Send(ply)
                        end
                        local typeofdamage = ent.Nickpills_pillarchase_minioni_m1_damage
                        ent:SetNW2Float("MeleeDuration", 0)

                        local shoulddamage = true

                        if (nearest:IsPlayer() or nearest:IsNextBot() or nearest:IsNPC()) and nearest:Health() >= 0.1 then
                            if nearest == ply then shoulddamage = false end
                            if nearest:IsPlayer() and nearest:Team() == TEAM_SPECTATOR then shoulddamage = false end
                            if bit.band(nearest:GetFlags(), FL_NOTARGET) ~= 0 then shoulddamage = false end

                            if not ConsideredAsEnemy_basepills(ply, ent, nearest) then shoulddamage = false end
                        
                            if shoulddamage then
                                Gentoi_dynamic_attacking({
                                    ply = ply,
                                    target = nearest,
                                    DamageNumb = typeofdamage,
                                    damagetype = DMG_CLUB,
                                    CustomDamageSound = nil,
                                    damagesound = true,
                                    ShouldBlood = true,
                                    flingremoveal = true,
                                    ShouldBloodEffect = true
                                })


                            end
                        end


                        local blood = EffectData()
                        blood:SetOrigin(nearest:LocalToWorld(Vector(0, 0, 50)))
                        blood:SetNormal(Vector(0, 0, 1))
                        blood:SetScale(10)
                        blood:SetFlags(3)
                        util.Effect("BloodImpact", blood, true, true)

                        Gentoi_AdvancedPillSound(
                            {
                                stringe = "physics/body/body_medium_impact_hard2.wav",
                                pitchPercent = 100,
                                volume = 2,
                                soundLevel = 87
                            },
                            ent
                        )
                    end
                end)
            end

            m1function(0.25)
            m1function(0.5)


            Gentoi_AdvancedPillSound(
                {
                    stringe = "pillarchaserecode/aooni/aooniattack.wav",
                    pitchPercent = 100,
                    volume = 1,
                    soundLevel = 87
                },
                ent
            )

            local deploy = false
            timer.Simple(0.3,function()
                if !IsValid(ent) or deploy then return end
                Gentoi_AdvancedPillSound(
                    {
                        stringe = "pillarchaserecode/aooni/aooniattack.wav",
                        pitchPercent = 100,
                        volume = 1,
                        soundLevel = 87
                    },
                    ent
                )
            end)

            puppet:SetLayerWeight(layeredAnim, current)
            puppet:SetLayerPriority(layeredAnim, 10)
            puppet:SetLayerPlaybackRate(layeredAnim, playbackRate)

            ent.FogbornCancel_m1animation = function()
                deploy = true
                ent:SetNW2Bool("InSwing_agatha", false)
                if IsValid(puppet) then
                    local layer = puppet:FindGestureLayer(chosen)
                    if layer >= 0 then
                        puppet:RemoveLayer(layer)
                    end
                end
                ent:StopSound("pillarchaserecode/aooni/aooniattack.wav")
            end

            local duration = puppet:SequenceDuration(puppet:SelectWeightedSequence(chosen))
            local startTime = CurTime()

            local fadeIn = "OM_GestureFadeIn_" .. layeredAnim.. " ".. ent:EntIndex()
            local fadeOut = "OM_GestureFadeOut_" .. layeredAnim.. " ".. ent:EntIndex()

            timer.Create(fadeIn, 0.01, 0, function()
                if !IsValid(ent) or !IsValid(puppet) or deploy then
                    timer.Remove(fadeIn)
                    timer.Remove(fadeOut)
                    return
                end

                local progress = math.Clamp((CurTime() - startTime) / fadeInTime, 0, 1)
                puppet:SetLayerWeight(layeredAnim, progress)

                if progress >= 1 then
                    timer.Remove(fadeIn)
                end
            end)

            timer.Simple(duration / playbackRate - fadeOutTime, function()
                if !IsValid(ent) or !IsValid(puppet) or deploy then return end

                local fadeOutStart = CurTime()
                local startWeight = 1

                timer.Create(fadeOut, 0.01, 0, function()
                    if !IsValid(ent) or !IsValid(puppet) or deploy then
                        timer.Remove(fadeOut)
                        return
                    end

                    local progress = math.Clamp((CurTime() - fadeOutStart) / fadeOutTime, 0, 1)
                    puppet:SetLayerWeight(layeredAnim, startWeight * (1 - progress))

                    if progress >= 1 then
                        timer.Remove(fadeOut)

                        if IsValid(puppet) then
                            local layer = puppet:FindGestureLayer(chosen)
                            if layer >= 0 then
                                puppet:RemoveLayer(layer)
                            end
                        end
                        timer.Simple(0.1,function() if !IsValid(ent) then return end
                            ent:SetNW2Bool("InSwing_agatha", false)
                        end)
                    end
                end)
            end)

            ent:SetNW2Bool("InSwing_agatha", true)


        end
    },

    attack2 = {
        mode = "trigger",
        func = function(ply, ent)
        end,
    },

    reload=function(ply,ent) end,
    flashlight = function(ply, ent) end,
    jump = function(ply, ent) end
})