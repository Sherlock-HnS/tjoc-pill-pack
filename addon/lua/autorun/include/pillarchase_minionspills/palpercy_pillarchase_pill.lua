AddCSLuaFile()

local function pc2_tama_base_function(ply, ent)
    if not ent.tama_init then
        ent.tama_init = true
        ent:SetNW2Float("PalPercy_TurboTime_terrors_speedboost", 1)
    end
    if IsValid(ply:GetNW2Entity("palpercyowner_ent")) then
        local ent2 = ply:GetNW2Entity("palpercyowner_ent")
        if ent2:GetNW2Float("PalPercy_TurboTime_overcharge_duration") >= CurTime() then
            ent:SetNW2Float("palpercy_overcharge_stun", CurTime()+0.5)
            ply:SetNWFloat("DisablePlayerMovement_duringjumpscare_pcr", CurTime()+0.5)
        else
        end
        if ent2:GetNW2Float("PalPercy_TurboTime_terrors_overcharge_duration") >= CurTime() then
            ent:SetNW2Float("PalPercy_TurboTime_terrors_speedboost", ent.SpeedBoost_tamaerror or 2.5)
        else
            ent:SetNW2Float("PalPercy_TurboTime_terrors_speedboost", 1)
        end
    end
end

--[[
Tama-Bruti will spawn next to Pal Percy, following him around by default.

Tama-Bruti will target monster-breakable walls to attack, knocking them down. 
When a survivor is indicated by Tama-Opti, they will give chase at 8.5 Speed, swinging their "arm" when they come close and dealing 4 DMG if hit. 
When Overcharged, they move at TBA Speed, their hitbox is slightly larger, and they will target any nearby survivors.

Tama-Bruti is indicated by a yellow highlight to Pal Percy.
]]

pk_pills.register('pill_pillarchaseminion_bruti', {

    printName='Tama Bruti',
    model="models/nick/pillarchaserecode/palpercy/bruti.mdl",
    Health = 900,
    
    modelScale='1',

    gentoi_basepill = true,
    noragdoll = false,
    muteSteps = true,
    type='ply',

    anims={
        default={
            idle="idle",
            run="move",
            walk="move",
            glide="idle",
            attack="attack",
        },
        animrates={
            move= function(ent)
                return GetConVar("Nickpills_pillarchase_walkframes"):GetBool() and ent:GetPillUser():GetVelocity():Length()/470*2 or 2
            end,
        },
        ShouldMoveRotate_lerpspeed={
        },
        ShouldMoveRotate={
            idle= function(ent) 
                if ent:GetPillUser():IsOnGround() then
                    return 'notanything'
                else
                    return 'notshftlock'
                end
            end,
            move= function(ent)
                return 'notshftlock'
            end,
        },

        ShouldAlternate={
            idle= function(ent) 
                if ent:GetNW2Float("palpercy_overcharge_stun") >= CurTime() then return "fall" end
            end,
            move= function(ent)
                if ent:GetNW2Float("palpercy_overcharge_stun") >= CurTime() then return "fall" end
            end,
        },
    },

    gentoi_basepill_camtable = function(ply,ent)
        local basetable =  {
            startoffset = Vector(30,0,0),  -- left-up, front-back, up-down
            dist=70,
            fov = ply:GetInfoNum("gentoipills_basefov", 80),
            id = 0,
            transition = 2,
            bonecenter = "Head",
            cameraentity = ent:GetPuppet()
        }

        return basetable
    end,

    movePoseMode="xy",

    aim={
        xPose="aim_yaw",
        yPose="aim_pitch",
        nocrosshair = true
    },  

    gentoi_basepill_event = function(ply, ent, event)
        if not SERVER then return end
        if event == "Step" then
            local sequence = ent:GetPuppet():GetSequence()
            local animName = ent:GetPuppet():GetSequenceName(sequence)

            Gentoi_AdvancedPillSound(
                {
                    stringe = "pillarchaserecode/palpercy/Step"..math.random(1,2)..".wav",
                    pitchPercent = 200,
                    volume = 0.2,
                    soundLevel = 90
                },
                ent
            )

            Gentoi_AdvancedPillSound(
                {
                    stringe = "pillarchaserecode/agatha/step"..math.random(1,2)..".wav",
                    pitchPercent = 100,
                    volume = 3,
                    soundLevel = 90
                },
                ent
            )
        end
    end,

    gentoi_basepill_settingsinit = function(ply, ent)
        ent.nick_pc2_settingsapplied_state1 = 1
        if SERVER then
            ent.Nickpills_pillarchase_palpercy_tamaerror_bruti_speedboost = GetConVar("Nickpills_pillarchase_palpercy_tamaerror_bruti_speedboost"):GetFloat()
            ent.Nickpills_pillarchase_palpercy_tamaerror_bruti_health = GetConVar("Nickpills_pillarchase_palpercy_tamaerror_bruti_health"):GetFloat()
            ent.Nickpills_pillarchase_palpercy_tamaerror_bruti_walkspeed = GetConVar("Nickpills_pillarchase_palpercy_tamaerror_bruti_walkspeed"):GetFloat()
            ent.Nickpills_pillarchase_palpercy_tamaerror_bruti_runspeed = GetConVar("Nickpills_pillarchase_palpercy_tamaerror_bruti_runspeed"):GetFloat()
            ent.Nickpills_pillarchase_palpercy_tamaerror_bruti_crouchspeed = GetConVar("Nickpills_pillarchase_palpercy_tamaerror_bruti_crouchspeed"):GetFloat()
            ent.Nickpills_pillarchase_palpercy_tamaerror_bruti_jumppower = GetConVar("Nickpills_pillarchase_palpercy_tamaerror_bruti_jumppower"):GetFloat()
            ent.Nickpills_pillarchase_palpercy_tamaerror_bruti_Damage = GetConVar("Nickpills_pillarchase_palpercy_tamaerror_bruti_Damage"):GetFloat()
        end
    end,
    gentoi_basepill_init=function(ply,ent,puppet)
        ent.formTable.gentoi_basepill_settingsinit(ply,ent,puppet)
        if not SERVER then return end

        if SERVER then
            local health = ent.Nickpills_pillarchase_palpercy_tamaerror_bruti_health or 100
            ply:SetMaxHealth(health)
            ply:SetHealth(health)
        end
    end,

    gentoi_basepill_onremove=function(ply,ent,puppet)
        if IsValid(ply) then
            ply:RemoveFlags(FL_NOTARGET)
        end
    end,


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
                    if plye then end
                    return true
                end
            end
        end
        if SERVER then
            local puppet = ent:GetPuppet()
            local speed = {
                ['walk'] = ent.Nickpills_pillarchase_palpercy_tamaerror_bruti_walkspeed * ent:GetNW2Float("PalPercy_TurboTime_terrors_speedboost"),
                ['run'] = ent.Nickpills_pillarchase_palpercy_tamaerror_bruti_runspeed * ent:GetNW2Float("PalPercy_TurboTime_terrors_speedboost"),
                ['ducked'] = ent.Nickpills_pillarchase_palpercy_tamaerror_bruti_crouchspeed * ent:GetNW2Float("PalPercy_TurboTime_terrors_speedboost"),
                ['jumppower'] = ent.Nickpills_pillarchase_palpercy_tamaerror_bruti_jumppower
            }

            ent.SpeedBoost_tamaerror = ent.Nickpills_pillarchase_palpercy_tamaerror_bruti_speedboost


            if ent:GetNW2Bool("InSwing_agatha") then
                if not ent.InSwing_agatha_bool then
                    ent.InSwing_agatha_bool = true
                end
                local nearest
                local nearestDist = math.huge

                local attackPos = ent:GetPuppet():GetPos() + ent:GetPuppet():GetUp()*40 + ent:GetPuppet():GetForward()*35

                for _, ent2 in pairs(ents.FindInSphere(attackPos, 70 )) do
                    if ent2:Health() >= 0.1 then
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

            pc2_tama_base_function(ply, ent)

            if IsValid(ply) and IsValid(ent) then
                ply:SetWalkSpeed(math.Clamp(speed.walk,1,1e9))
                ply:SetRunSpeed(math.Clamp(speed.run,1,1e9))
                ply:SetCrouchedWalkSpeed(math.Clamp(speed.ducked,1,1e9))
                ply:SetJumpPower(math.Clamp(speed.jumppower,0,1e9))
            end
        end
    end,


    GentoiDisablePlayerMovement = function(ply, ent, mv, cmd)
    end,

    Gentoiclientsidemovement = function(ply, ent, cmd)
    end,
    gentoi_basepill_buttondown = function(ply,ent,button)
    end,
    
    gentoi_basepill_buttonup = function(ply,ent,button)
    end,

    attack = {
        mode = 'trigger',
        func = function(ply, ent)
            if ply:GetNWFloat("DisablePlayerMovement_duringjumpscare_pcr") >= CurTime() then return end
            if ent:GetNW2Bool("InSwing_agatha") then return end
            if ent.InSwing_agatha_bool then return end

            local puppet = ent:GetPuppet()

            local dur = puppet:SequenceDuration(puppet:LookupSequence("attack"))
            ply:SetNWFloat("DisablePlayerMovement_duringjumpscare_pcr", CurTime() + dur)
            
            ent:PillAnim("attack")
            ent:SetNW2Bool("InSwing_agatha", true)
            timer.Simple(dur + 0.1,function() if !IsValid(ent) then return end
                ent:SetNW2Bool("InSwing_agatha", false)
            end)


            timer.Simple(0.25, function()
                if !IsValid(ent) then return end

                local nearest = ent:GetNW2Entity("InSwing_agatha_entity")

                if IsValid(nearest) then
                    if SERVER and ply:IsPlayer() then
                        net.Start("ShakeCamera_gentoim1")
                        net.Send(ply)
                    end
                    local typeofdamage = ent.Nickpills_pillarchase_palpercy_tamaerror_bruti_Damage
                    ent:SetNW2Float("MeleeDuration", 0)

                    local shoulddamage = true

                    if nearest:Health() >= 0.1 then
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
                            stringe = "pillarchaserecode/agatha/Audio_hit_"..math.random(1,4)..".wav",
                            pitchPercent = 100,
                            volume = 2,
                            soundLevel = 87
                        },
                        ent
                    )
                else
                end
            end)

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


--[[
Tama-Roachi will spawn next to Pal Percy, following him around by default. Unlike the other Tama-Terrors, they will stick closer to Pal Percy and target survivors near him.

When within 55 Studs of a survivor, Tama-Roachi start to chase them and, once within 4.5 Studs, 
will leap onto their face, dealing 1 DMG, reducing their defense by 35%, and covering the middle of their vision.
 Survivors must use their Interact keybind ~8 times to knock them off. When Overcharged, TBA.

Tama-Roachi is indicated by a blue highlight to Pal Percy.
]]

if CLIENT then

    hook.Add("HUDPaint", "palpercy_roach_minigame_hud", function()
        local ply = LocalPlayer()
        local ent2 = ply:GetNW2Entity("pcr_palpercy_roachi_minigame_owningent")
        if IsValid(ent2) then
            local screenW, screenH = ScrW(), ScrH()

            local buttonSize = 80
            local spacing = 15

            local totalWidth = (buttonSize * 4) + (spacing * 3)
            local startX = (screenW - totalWidth) / 2
            local startY = (screenH - buttonSize) / 2 + screenH * 0.15


            local barWidth = totalWidth * 1.5
            local barHeight = 85
            local barX = startX - totalWidth * 0.25
            local barY = startY + barHeight + buttonSize * 0.135

            local factor = ent2:GetNW2Float("pcr_palpercy_roachi_minigame_health")/15

            draw.RoundedBox(6, barX-barWidth*0.015, barY-barHeight*0.025, barWidth+barWidth*0.015*2, barHeight+barHeight*0.025*2, Color(255, 0, 0, 253))
            draw.RoundedBox(6, barX, barY, barWidth, barHeight, Color(0, 0, 0, 253))
            draw.RoundedBox(6, barX + barWidth * 0.5 * Lerp(factor, 0, 1), barY, barWidth* Lerp(factor, 1, 0), barHeight, Color(85, 9, 9))


        end
    end)
end

gentoi_slowdownfunctions_initialize({
    ["Name"] = "palpercy_Roachi_pill_nick",
    ["SetupMove"] = function(ply, mv, cmd)

        local ent2 = ply:GetNW2Entity("pcr_palpercy_roachi_minigame_owningent")
        if IsValid(ent2) then

            ply:SetNW2Float("SlowDown_palpercy_roachi_pcr",  GetConVar("Nickpills_pillarchase_palpercy_tamaerror_roachi_speedmultiplyer"):GetFloat())

            mv:SetForwardSpeed(mv:GetForwardSpeed() * ply:GetNW2Float("SlowDown_palpercy_roachi_pcr"))
            mv:SetSideSpeed(mv:GetSideSpeed() * ply:GetNW2Float("SlowDown_palpercy_roachi_pcr"))
            mv:SetUpSpeed(mv:GetUpSpeed() * ply:GetNW2Float("SlowDown_palpercy_roachi_pcr"))
        end
    end,
    ["CreateMove"] = function(ply,cmd)
        local ent2 = ply:GetNW2Entity("pcr_palpercy_roachi_minigame_owningent")
        if IsValid(ent2) then
            cmd:SetForwardMove(cmd:GetForwardMove() * ply:GetNW2Float("SlowDown_palpercy_roachi_pcr"))
            cmd:SetSideMove(cmd:GetSideMove() * ply:GetNW2Float("SlowDown_palpercy_roachi_pcr"))
            cmd:SetUpMove(cmd:GetUpMove() * ply:GetNW2Float("SlowDown_palpercy_roachi_pcr"))
        end
    end,
})

gentoi_attackfunctions_initialize({
    Name = "Rochi_defensereduce",
    Function = function(ply, dmg)
        local ent2 = ply:GetNW2Entity("pcr_palpercy_roachi_minigame_owningent")
        if IsValid(ent2) then
            dmg:SetDamage(dmg:GetDamage()*GetConVar("Nickpills_pillarchase_palpercy_tamaerror_roachi_damagemultiplyer"):GetFloat())
        end
    end
})


pk_pills.register('pill_pillarchaseminion_roachi', {

    printName='Tama Roachi',
    model="models/nick/pillarchaserecode/palpercy/roachi.mdl",
    Health = 900,
    
    modelScale='1',

    gentoi_basepill = true,
    noragdoll = false,
    muteSteps = true,
    type='ply',

    anims={
        default={
            idle="idle",
            run="move",
            walk="move",
            glide="idle",
        },
        animrates={
            move= function(ent)
                return GetConVar("Nickpills_pillarchase_walkframes"):GetBool() and ent:GetPillUser():GetVelocity():Length()/470*2 or 2
            end,
        },
        ShouldMoveRotate_lerpspeed={
        },
        ShouldMoveRotate={
            idle= function(ent) 
                if ent:GetPillUser():IsOnGround() then
                    return 'notanything'
                else
                    return 'notshftlock'
                end
            end,
            move= function(ent)
                return 'notshftlock'
            end,
        },

        ShouldAlternate={
            idle= function(ent) 
                if ent:GetNW2Bool("pcr_palpercy_roachi_minigame") then return "hold" end
                if ent:GetNW2Float("palpercy_overcharge_stun") >= CurTime() then return "fall" end
            end,
            move= function(ent) 
                if ent:GetNW2Bool("pcr_palpercy_roachi_minigame") then return "hold" end
                if ent:GetNW2Float("palpercy_overcharge_stun") >= CurTime() then return "fall" end
            end,
        },
    },

    gentoi_basepill_camtable = function(ply,ent)
        local basetable =  {
            startoffset = Vector(30,0,0),  -- left-up, front-back, up-down
            dist=70,
            fov = ply:GetInfoNum("gentoipills_basefov", 80),
            id = 0,
            transition = 2,
            bonecenter = "Head",
            cameraentity = ent:GetPuppet()
        }

        return basetable
    end,

    movePoseMode="xy",

    aim={
        xPose="aim_yaw",
        yPose="aim_pitch",
        nocrosshair = true
    },  

    gentoi_basepill_event = function(ply, ent, event)
        if not SERVER then return end
        if event == "Step" then
            local sequence = ent:GetPuppet():GetSequence()
            local animName = ent:GetPuppet():GetSequenceName(sequence)

            Gentoi_AdvancedPillSound(
                {
                    stringe = "pillarchaserecode/palpercy/Step"..math.random(1,2)..".wav",
                    pitchPercent = 200,
                    volume = 0.2,
                    soundLevel = 90
                },
                ent
            )

            Gentoi_AdvancedPillSound(
                {
                    stringe = "pillarchaserecode/agatha/step"..math.random(1,2)..".wav",
                    pitchPercent = 100,
                    volume = 3,
                    soundLevel = 90
                },
                ent
            )
        end
    end,

    gentoi_basepill_settingsinit = function(ply, ent)
        ent.nick_pc2_settingsapplied_state1 = 1
        if SERVER then
            ent.Nickpills_pillarchase_palpercy_tamaerror_roachi_speedboost = GetConVar("Nickpills_pillarchase_palpercy_tamaerror_roachi_speedboost"):GetFloat()
            ent.Nickpills_pillarchase_palpercy_tamaerror_roachi_health = GetConVar("Nickpills_pillarchase_palpercy_tamaerror_roachi_health"):GetFloat()
            ent.Nickpills_pillarchase_palpercy_tamaerror_roachi_walkspeed = GetConVar("Nickpills_pillarchase_palpercy_tamaerror_roachi_walkspeed"):GetFloat()
            ent.Nickpills_pillarchase_palpercy_tamaerror_roachi_runspeed = GetConVar("Nickpills_pillarchase_palpercy_tamaerror_roachi_runspeed"):GetFloat()
            ent.Nickpills_pillarchase_palpercy_tamaerror_roachi_crouchspeed = GetConVar("Nickpills_pillarchase_palpercy_tamaerror_roachi_crouchspeed"):GetFloat()
            ent.Nickpills_pillarchase_palpercy_tamaerror_roachi_jumppower = GetConVar("Nickpills_pillarchase_palpercy_tamaerror_roachi_jumppower"):GetFloat()
            ent.Nickpills_pillarchase_palpercy_tamaerror_roachi_Damage = GetConVar("Nickpills_pillarchase_palpercy_tamaerror_roachi_Damage"):GetFloat()
            ent.Nickpills_pillarchase_palpercy_tamaerror_roachi_afterdisabled = GetConVar("Nickpills_pillarchase_palpercy_tamaerror_roachi_afterdisabled"):GetFloat()
            ent.Nickpills_pillarchase_palpercy_tamaerror_roachi_pressesneeded = GetConVar("Nickpills_pillarchase_palpercy_tamaerror_roachi_pressesneeded"):GetFloat()
        end
    end,
    gentoi_basepill_init=function(ply,ent,puppet)
        ent.formTable.gentoi_basepill_settingsinit(ply,ent,puppet)
        if not SERVER then return end

        if SERVER then
            local health = ent.Nickpills_pillarchase_palpercy_tamaerror_roachi_health or 100
            ply:SetMaxHealth(health)
            ply:SetHealth(health)
        end
    end,

    gentoi_basepill_onremove=function(ply,ent,puppet)
        if IsValid(ply) then
            ply:RemoveFlags(FL_NOTARGET)
        end
    end,

    gentoi_basepill_think = function(ply, ent)
        if SERVER then
            if not ent.mx_handleminigame_hook then 
                ent.mx_handleminigame_hook = true
                local name = "palpercy_handleminigame_hook_" .. ent:EntIndex()

                hook.Add("Think", name, function()
                    if !IsValid(ent) then
                        hook.Remove("Think", name)
                        return
                    end

                    local ent2 = ent:GetNW2Entity("pcr_palpercy_roachi_minigame_ent")
                    if ent:GetNW2Bool("pcr_palpercy_roachi_minigame") and IsValid(ent2) then
                        -- current key
                        -- GoliathanLeap_hudpaint
                        ply:SetPos(ent2:EyePos()+ent2:GetForward()*15)
                        ply:SetAngles( (ent2:EyePos()-ent:GetPos()):Angle() )
                        ply:SetVelocity(Vector(0,0,0))
                        ply:SetLocalVelocity(Vector(0,0,0))
                        ply:SetCollisionGroup(COLLISION_GROUP_DEBRIS)

                        if ent:GetNW2Float("pcr_palpercy_roachi_minigame_health") <= 0 or ent2:Health() <= 0.1 or bit.band(ent2:GetFlags(), FL_NOTARGET) ~= 0 then
                            ent:SetNW2Bool("pcr_palpercy_roachi_minigame", false)
                            local ent2 = ent:GetNW2Entity("pcr_palpercy_roachi_minigame_ent")

                            if ent2 then
                                ent:SetNW2Float("Tama_opti_disabled", CurTime()+ent.Nickpills_pillarchase_palpercy_tamaerror_roachi_afterdisabled)
                                ent2:SetNW2Entity("pcr_palpercy_roachi_minigame_owningent", NULL)
                                ent:SetNW2Entity("pcr_palpercy_roachi_minigame_ent", NULL)
                            end
                        end
                    

                        if ent2:IsPlayer() then
                            local use_keydown = ent2:KeyDown(IN_USE) and ent:GetNW2Float("GoliathanLeap_minigamehold_lastkey") ~= IN_USE

                            if ent2:KeyDown(IN_USE) then ent:SetNW2Float("GoliathanLeap_minigamehold_lastkey", IN_USE) end

                            if use_keydown then
                                ent:SetNW2Float("pcr_palpercy_roachi_minigame_health", ent:GetNW2Float("pcr_palpercy_roachi_minigame_health") - 1 )
                            end

                            if not ent2:KeyDown(IN_USE) then
                                ent:SetNW2Float("GoliathanLeap_minigamehold_lastkey", 0)
                            end
                        else
                            if not GetConVar("ai_disabled"):GetBool() then
                                if math.random(1,60) == 1 then
                                    ent:SetNW2Float("pcr_palpercy_roachi_minigame_health", ent:GetNW2Float("pcr_palpercy_roachi_minigame_health") - 1 )
                                end
                            end
                        end
                    end
                end)
            end
        end

        if CLIENT then
            if not ent.SetChaseMusicInitilize_agatha_gentoi then
                ent.SetChaseMusicInitilize_agatha_gentoi = true
                ply.Gentoi_Chasemusic_shouldplay_killer = function(plye, currentenemy)
                    if !IsValid(ent) then return end
                    return true
                end
                ply.Gentoi_Chasemusic_shouldplay = function(plye, currentenemy)
                    if !IsValid(ent) then return end
                    if plye then end
                    return true
                end
            end
        end
        if SERVER then
            local puppet = ent:GetPuppet()
            local speed = {
                ['walk'] = ent.Nickpills_pillarchase_palpercy_tamaerror_roachi_walkspeed * ent:GetNW2Float("PalPercy_TurboTime_terrors_speedboost"),
                ['run'] = ent.Nickpills_pillarchase_palpercy_tamaerror_roachi_runspeed * ent:GetNW2Float("PalPercy_TurboTime_terrors_speedboost"),
                ['ducked'] = ent.Nickpills_pillarchase_palpercy_tamaerror_roachi_crouchspeed * ent:GetNW2Float("PalPercy_TurboTime_terrors_speedboost"),
                ['jumppower'] = ent.Nickpills_pillarchase_palpercy_tamaerror_roachi_jumppower
            }

            ent.SpeedBoost_tamaerror = ent.Nickpills_pillarchase_palpercy_tamaerror_roachi_speedmultiplyer

            if ent:GetNW2Bool("pcr_palpercy_roachi_minigame") then
                ply:SetNWFloat("DisablePlayerMovement_duringjumpscare_pcr", CurTime()+0.3)
            end

            if ent:GetNW2Float("Tama_opti_disabled") >= CurTime() then
                ply:SetNWFloat("DisablePlayerMovement_duringjumpscare_pcr", CurTime()+0.5)
            end

            pc2_tama_base_function(ply, ent)

            if IsValid(ply) and IsValid(ent) then
                ply:SetWalkSpeed(math.Clamp(speed.walk,1,1e9))
                ply:SetRunSpeed(math.Clamp(speed.run,1,1e9))
                ply:SetCrouchedWalkSpeed(math.Clamp(speed.ducked,1,1e9))
                ply:SetJumpPower(math.Clamp(speed.jumppower,0,1e9))
            end
        end
    end,


    GentoiDisablePlayerMovement = function(ply, ent, mv, cmd)
    end,

    Gentoiclientsidemovement = function(ply, ent, cmd)
    end,
    gentoi_basepill_buttondown = function(ply,ent,button)
    end,
    
    gentoi_basepill_buttonup = function(ply,ent,button)
    end,

    attack = {
        mode = 'trigger',
        func = function(ply, ent)
            if ent:GetNW2Float("DisablePlayerMovement_duringjumpscare_pcr") >= CurTime() then return end
            if ent:GetNW2Float("Tama_lanki_disabled") >= CurTime() then return end
            if ent:GetNW2Float("Tama_opti_disabled") >= CurTime() then return end

            local nearest
            local nearestDist = math.huge

            local attackPos = ent:GetPuppet():GetPos() + ent:GetPuppet():GetUp()*40 + ent:GetPuppet():GetForward()*35

            for _, ent2 in pairs(ents.FindInSphere(attackPos, 70 )) do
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
                ent:SetNW2Bool("pcr_palpercy_roachi_minigame", true)
                ent:SetNW2Entity("pcr_palpercy_roachi_minigame_ent", nearest)
                nearest:SetNW2Entity("pcr_palpercy_roachi_minigame_owningent", ent)
                ent:SetNW2Float("pcr_palpercy_roachi_minigame_health", ent.Nickpills_pillarchase_palpercy_tamaerror_roachi_pressesneeded)
                
                Gentoi_dynamic_attacking({
                    ply = ply,
                    target = nearest,
                    DamageNumb = ent.Nickpills_pillarchase_palpercy_tamaerror_roachi_Damage,
                    damagetype = DMG_CLUB,
                    CustomDamageSound = nil,
                    damagesound = true,
                    ShouldBlood = true,
                    flingremoveal = true,
                    ShouldBloodEffect = true
                })
            end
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


--[[
Tama-Lanki will spawn next to Pal Percy, following him around by default.

When a survivor's Pal Percy toy reaches low happiness, they will give chase to that survivor at TBA Speed. 
When close enough, they will grab the survivor, forcing them to spam their Left / Right movement keys to escape. 
When Overcharged, they move at TBA Speed, have a slightly larger grab hitbox, and will target any nearby survivors.

Tama-Lanki is indicated by a red highlight to Pal Percy.
]]


if CLIENT then

    hook.Add("HUDPaint", "palpercy_lanki_minigame_hud", function()
        local ply = LocalPlayer()
        local ent2 = ply:GetNW2Entity("pcr_palpercy_tamilanki_minigame_owningent")
        if IsValid(ent2) then
            local screenW, screenH = ScrW(), ScrH()

            local buttonSize = 80
            local spacing = 15

            local totalWidth = (buttonSize * 4) + (spacing * 3)
            local startX = (screenW - totalWidth) / 2
            local startY = (screenH - buttonSize) / 2 + screenH * 0.15


            local barWidth = totalWidth * 1.5
            local barHeight = 85
            local barX = startX - totalWidth * 0.25
            local barY = startY + barHeight + buttonSize * 0.135

            local factor = ent2:GetNW2Float("pcr_palpercy_tamilanki_minigame_health")/100

            draw.RoundedBox(6, barX-barWidth*0.015, barY-barHeight*0.025, barWidth+barWidth*0.015*2, barHeight+barHeight*0.025*2, Color(255, 0, 0, 253))
            draw.RoundedBox(6, barX, barY, barWidth, barHeight, Color(0, 0, 0, 253))
            draw.RoundedBox(6, barX + barWidth * 0.5 * Lerp(factor, 0, 1), barY, barWidth* Lerp(factor, 1, 0), barHeight, Color(85, 9, 9))

            local sideButtonSize = 85
            local sideButtonY = barY + (barHeight - sideButtonSize) / 2
            local sideSpacing = 25

            local leftButtonX = barX - sideButtonSize - sideSpacing
            local rightButtonX = barX + barWidth + sideSpacing

            local bool = ply:GetNW2Bool("Tama_opti_tiking")

            local aFactor = bool and 1 or 0
            local dFactor = bool and 0 or 1

            local aSize = Lerp(aFactor, sideButtonSize, sideButtonSize * 1.25)
            local dSize = Lerp(dFactor, sideButtonSize, sideButtonSize * 1.25)

            local aBrightness = Lerp(aFactor, 100, 255)
            local dBrightness = Lerp(dFactor, 100, 255)

            local aX = leftButtonX + (sideButtonSize - aSize) / 2
            local aY = sideButtonY + (sideButtonSize - aSize) / 2

            local dX = rightButtonX + (sideButtonSize - dSize) / 2
            local dY = sideButtonY + (sideButtonSize - dSize) / 2

            draw.RoundedBox(8, aX, aY, aSize, aSize, Color(aBrightness, 0, 0, 253))
            draw.RoundedBox(6, aX + 4, aY + 4, aSize - 8, aSize - 8, Color(aBrightness * 0.25, 0, 0, 253))
            draw.SimpleText("A", "DermaLarge", aX + aSize / 2, aY + aSize / 2, Color(aBrightness, aBrightness, aBrightness), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

            draw.RoundedBox(8, dX, dY, dSize, dSize, Color(dBrightness, 0, 0, 253))
            draw.RoundedBox(6, dX + 4, dY + 4, dSize - 8, dSize - 8, Color(dBrightness * 0.25, 0, 0, 253))
            draw.SimpleText("D", "DermaLarge", dX + dSize / 2, dY + dSize / 2, Color(dBrightness, dBrightness, dBrightness), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        end
    end)
end

pk_pills.register('pill_pillarchaseminion_lanki', {

    printName='Tama Lanki',
    model="models/nick/pillarchaserecode/palpercy/lanki.mdl",
    Health = 900,
    
    modelScale='1',

    gentoi_basepill = true,
    noragdoll = false,
    muteSteps = true,
    type='ply',

    anims={
        default={
            idle="idle",
            run="move",
            walk="move",
            glide="idle",
        },
        animrates={
            move= function(ent)
                return GetConVar("Nickpills_pillarchase_walkframes"):GetBool() and ent:GetPillUser():GetVelocity():Length()/470*2 or 2
            end,
        },
        ShouldMoveRotate_lerpspeed={
        },
        ShouldMoveRotate={
            idle= function(ent) 
                if ent:GetPillUser():IsOnGround() then
                    return 'notanything'
                else
                    return 'notshftlock'
                end
            end,
            move= function(ent)
                return 'notshftlock'
            end,
        },

        ShouldAlternate={
            idle= function(ent) 
                if ent:GetNW2Float("palpercy_overcharge_stun") >= CurTime() then return "fall" end
                if ent:GetNW2Bool("pcr_palpercy_tamilanki_minigame") then return "hold" end
            end,
            move= function(ent) 
                if ent:GetNW2Float("palpercy_overcharge_stun") >= CurTime() then return "fall" end
                if ent:GetNW2Bool("pcr_palpercy_tamilanki_minigame") then return "hold" end
            end,
        },
    },

    gentoi_basepill_camtable = function(ply,ent)
        local basetable =  {
            startoffset = Vector(30,0,0),  -- left-up, front-back, up-down
            dist=70,
            fov = ply:GetInfoNum("gentoipills_basefov", 80),
            id = 0,
            transition = 2,
            bonecenter = "Head",
            cameraentity = ent:GetPuppet()
        }

        return basetable
    end,

    movePoseMode="xy",

    aim={
        xPose="aim_yaw",
        yPose="aim_pitch",
        nocrosshair = true
    },  

    gentoi_basepill_event = function(ply, ent, event)
        if not SERVER then return end
        if event == "Step" then
            local sequence = ent:GetPuppet():GetSequence()
            local animName = ent:GetPuppet():GetSequenceName(sequence)

            Gentoi_AdvancedPillSound(
                {
                    stringe = "pillarchaserecode/palpercy/Step"..math.random(1,2)..".wav",
                    pitchPercent = 200,
                    volume = 0.2,
                    soundLevel = 90
                },
                ent
            )

            Gentoi_AdvancedPillSound(
                {
                    stringe = "pillarchaserecode/agatha/step"..math.random(1,2)..".wav",
                    pitchPercent = 100,
                    volume = 3,
                    soundLevel = 90
                },
                ent
            )
        end
    end,


    gentoi_basepill_settingsinit = function(ply, ent)
        ent.nick_pc2_settingsapplied_state1 = 1
        if SERVER then
            ent.Nickpills_pillarchase_palpercy_tamaerror_lanki_speedboost = GetConVar("Nickpills_pillarchase_palpercy_tamaerror_lanki_speedboost"):GetFloat()
            ent.Nickpills_pillarchase_palpercy_tamaerror_lanki_health = GetConVar("Nickpills_pillarchase_palpercy_tamaerror_lanki_health"):GetFloat()
            ent.Nickpills_pillarchase_palpercy_tamaerror_lanki_walkspeed = GetConVar("Nickpills_pillarchase_palpercy_tamaerror_lanki_walkspeed"):GetFloat()
            ent.Nickpills_pillarchase_palpercy_tamaerror_lanki_runspeed = GetConVar("Nickpills_pillarchase_palpercy_tamaerror_lanki_runspeed"):GetFloat()
            ent.Nickpills_pillarchase_palpercy_tamaerror_lanki_crouchspeed = GetConVar("Nickpills_pillarchase_palpercy_tamaerror_lanki_crouchspeed"):GetFloat()
            ent.Nickpills_pillarchase_palpercy_tamaerror_lanki_jumppower = GetConVar("Nickpills_pillarchase_palpercy_tamaerror_lanki_jumppower"):GetFloat()
            ent.Nickpills_pillarchase_palpercy_tamaerror_lanki_afterdisabled = GetConVar("Nickpills_pillarchase_palpercy_tamaerror_lanki_afterdisabled"):GetFloat()
            ent.Nickpills_pillarchase_palpercy_tamaerror_lanki_gainmultiplyer = GetConVar("Nickpills_pillarchase_palpercy_tamaerror_lanki_gainmultiplyer"):GetFloat()
            ent.Nickpills_pillarchase_palpercy_tamaerror_lanki_losemultiplyer = GetConVar("Nickpills_pillarchase_palpercy_tamaerror_lanki_losemultiplyer"):GetFloat()
            ent.Nickpills_pillarchase_palpercy_tamaerror_lanki_losepassivemultiplyer = GetConVar("Nickpills_pillarchase_palpercy_tamaerror_lanki_losepassivemultiplyer"):GetFloat()
        end
    end,

    gentoi_basepill_init=function(ply,ent,puppet)
        ent.formTable.gentoi_basepill_settingsinit(ply,ent,puppet)
        if not SERVER then return end

        if SERVER then
            local health = ent.Nickpills_pillarchase_palpercy_tamaerror_lanki_health or 100
            ply:SetMaxHealth(health)
            ply:SetHealth(health)
        end
    end,

    gentoi_basepill_onremove=function(ply,ent,puppet)
        if IsValid(ply) then
            ply:RemoveFlags(FL_NOTARGET)
        end
    end,


    gentoi_basepill_think = function(ply, ent)

        if SERVER then
            if not ent.mx_handleminigame_hook then 
                ent.mx_handleminigame_hook = true
                local name = "palpercy_handleminigame_hook_" .. ent:EntIndex()

                local tik = false

                hook.Add("Think", name, function()
                    if !IsValid(ent) then
                        hook.Remove("Think", name)
                        return
                    end

                    local keys = {
                        [0] = IN_MOVELEFT,
                        [1] = IN_MOVERIGHT
                    }

                    local ent2 = ent:GetNW2Entity("pcr_palpercy_tamilanki_minigame_ent")
                    if ent:GetNW2Bool("pcr_palpercy_tamilanki_minigame") and IsValid(ent2) then
                        if ent.StartPos_tama_lanki then
                            ent2:SetPos(ent.StartPos_tama_lanki)
                        end
                        -- current key
                        -- GoliathanLeap_hudpaint

                        if ent:GetNW2Float("pcr_palpercy_tamilanki_minigame_health") <= 0 or ent2:Health() <= 0.1 or bit.band(ent2:GetFlags(), FL_NOTARGET) ~= 0 then
                            ent:SetNW2Bool("pcr_palpercy_tamilanki_minigame", false)
                            local ent2 = ent:GetNW2Entity("pcr_palpercy_tamilanki_minigame_ent")

                            if ent2 then
                                ent:SetNW2Float("Tama_opti_disabled", CurTime()+ent.Nickpills_pillarchase_palpercy_tamaerror_lanki_afterdisabled)
                                ent2:SetNW2Entity("pcr_palpercy_tamilanki_minigame_owningent", NULL)
                                ent:SetNW2Entity("pcr_palpercy_tamilanki_minigame_ent", NULL)
                            end
                        end
                    

                        ent:SetNW2Float("pcr_palpercy_tamilanki_minigame_health", math.Clamp(ent:GetNW2Float("pcr_palpercy_tamilanki_minigame_health") + 0.26 * ent.Nickpills_pillarchase_palpercy_tamaerror_lanki_losepassivemultiplyer,0,100) )

                        if ent2:IsPlayer() then
                            local varA_keydown = (ent2:KeyDown(IN_MOVELEFT) and tik )
                            local varD_keydown = (ent2:KeyDown(IN_MOVERIGHT) and not tik )

                            ent2:SetNW2Bool("Tama_opti_tiking",tik)

                            if varA_keydown or varD_keydown then
                                ent:SetNW2Float("pcr_palpercy_tamilanki_minigame_health", ent:GetNW2Float("pcr_palpercy_tamilanki_minigame_health") - 2.75 )
                                tik = not tik
                            else
                                if (ent2:KeyDown(IN_MOVELEFT) and ent:GetNW2Float("GoliathanLeap_minigamehold_lastkey") ~= IN_MOVELEFT ) or (ent2:KeyDown(IN_MOVERIGHT) and ent:GetNW2Float("GoliathanLeap_minigamehold_lastkey") ~= IN_MOVERIGHT ) then
                                    ent:SetNW2Float("pcr_palpercy_tamilanki_minigame_health", math.Clamp(ent:GetNW2Float("pcr_palpercy_tamilanki_minigame_health") + 3 * ent.Nickpills_pillarchase_palpercy_tamaerror_lanki_gainmultiplyer,0,100) )
                                end
                            end

                            if ent2:KeyDown(IN_MOVELEFT) then ent:SetNW2Float("GoliathanLeap_minigamehold_lastkey", IN_MOVELEFT) end
                            if ent2:KeyDown(IN_MOVERIGHT) then ent:SetNW2Float("GoliathanLeap_minigamehold_lastkey", IN_MOVERIGHT) end

                            if not (ent2:KeyDown(IN_MOVELEFT) or ent2:KeyDown(IN_MOVERIGHT)) then
                                ent:SetNW2Float("GoliathanLeap_minigamehold_lastkey", 0)
                            end
                        else
                            if not GetConVar("ai_disabled"):GetBool() then
                                if math.random(1,5) == 1 then
                                    ent:SetNW2Float("pcr_palpercy_tamilanki_minigame_health", ent:GetNW2Float("pcr_palpercy_tamilanki_minigame_health") - 2.75 * ent.Nickpills_pillarchase_palpercy_tamaerror_lanki_losemultiplyer )
                                end
                            end
                        end
                    end
                end)
            end
        end

        if CLIENT then
            if not ent.SetChaseMusicInitilize_agatha_gentoi then
                ent.SetChaseMusicInitilize_agatha_gentoi = true
                ply.Gentoi_Chasemusic_shouldplay_killer = function(plye, currentenemy)
                    if !IsValid(ent) then return end
                    return true
                end
                ply.Gentoi_Chasemusic_shouldplay = function(plye, currentenemy)
                    if !IsValid(ent) then return end
                    if plye then end
                    return true
                end
            end
        end
        if SERVER then
            local puppet = ent:GetPuppet()
            local speed = {
                ['walk'] = ent.Nickpills_pillarchase_palpercy_tamaerror_lanki_walkspeed * ent:GetNW2Float("PalPercy_TurboTime_terrors_speedboost"),
                ['run'] = ent.Nickpills_pillarchase_palpercy_tamaerror_lanki_runspeed * ent:GetNW2Float("PalPercy_TurboTime_terrors_speedboost"),
                ['ducked'] = ent.Nickpills_pillarchase_palpercy_tamaerror_lanki_crouchspeed * ent:GetNW2Float("PalPercy_TurboTime_terrors_speedboost"),
                ['jumppower'] = ent.Nickpills_pillarchase_palpercy_tamaerror_lanki_jumppower
            }

            ent.SpeedBoost_tamaerror = ent.Nickpills_pillarchase_palpercy_tamaerror_lanki_speedboost

            if ent:GetNW2Bool("pcr_palpercy_tamilanki_minigame") then
                ply:SetNWFloat("DisablePlayerMovement_duringjumpscare_pcr", CurTime()+0.3)
            end

            if ent:GetNW2Float("Tama_opti_disabled") >= CurTime() then
                ply:SetNWFloat("DisablePlayerMovement_duringjumpscare_pcr", CurTime()+0.5)
            end

            pc2_tama_base_function(ply, ent)

            if IsValid(ply) and IsValid(ent) then
                ply:SetWalkSpeed(math.Clamp(speed.walk,1,1e9))
                ply:SetRunSpeed(math.Clamp(speed.run,1,1e9))
                ply:SetCrouchedWalkSpeed(math.Clamp(speed.ducked,1,1e9))
                ply:SetJumpPower(math.Clamp(speed.jumppower,0,1e9))
            end
        end
    end,


    GentoiDisablePlayerMovement = function(ply, ent, mv, cmd)
    end,

    Gentoiclientsidemovement = function(ply, ent, cmd)
    end,
    gentoi_basepill_buttondown = function(ply,ent,button)
    end,
    
    gentoi_basepill_buttonup = function(ply,ent,button)
    end,

    attack = {
        mode = 'trigger',
        func = function(ply, ent)
            if ent:GetNW2Float("Tama_lanki_disabled") >= CurTime() then return end
            if ent:GetNW2Float("Tama_opti_disabled") >= CurTime() then return end

            local nearest
            local nearestDist = math.huge

            local attackPos = ent:GetPuppet():GetPos() + ent:GetPuppet():GetUp()*40 + ent:GetPuppet():GetForward()*35

            for _, ent2 in pairs(ents.FindInSphere(attackPos, 70 )) do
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
                ent:SetNW2Bool("pcr_palpercy_tamilanki_minigame", true)
                ent:SetNW2Entity("pcr_palpercy_tamilanki_minigame_ent", nearest)
                nearest:SetNW2Entity("pcr_palpercy_tamilanki_minigame_owningent", ent)
                ent:SetNW2Float("pcr_palpercy_tamilanki_minigame_health", 100)

                ent.StartPos_tama_lanki = nearest:GetPos()+Vector(0,0,1)
            end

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

--[[
Tama-Opti will spawn hovering next to Pal Percy, following him around by default. Unlike the others, they move faster, at 11 Speed.

When a survivor is in their vision, Tama-Opti will start to hover in place and rapidly shake their tentacles while beeping, indicating the survivor to Pal Percy with a faint green outline and UI pop-up (with a green border). Survivors can hold E on Tama-Opti for ~3.5s to disable them, preventing them from highlighting survivors for TBAs. When Overcharged, TBA.

When a survivor is highlighted by Tama-Opti, Tama-Bruti and Tama-Lanki will target them.

Tama-Opti is indicated by a green highlight to Pal Percy.
]]

pk_pills.register('pill_pillarchaseminion_Opti', {

    printName='Tama Opti',
    model="models/nick/pillarchaserecode/palpercy/opti.mdl",
    Health = 900,
    
    modelScale='1',

    gentoi_basepill = true,
    noragdoll = false,
    muteSteps = true,
    type='ply',

    anims={
        default={
            idle="idle",
            run="idle",
            walk="idle",
            glide="idle",
        },
        animrates={
            idle= function(ent)
                if ent:GetNW2Float("palpercy_minion_highlight_anim") >= CurTime() then return 2 end
                return 1
            end,
        },
        ShouldMoveRotate_lerpspeed={
            idle= function(ent)
                if ent:GetNW2Float("palpercy_minion_highlight_anim") >= CurTime() then return 14 end
                return 8
            end,
        },
        ShouldMoveRotate={
            idle= function(ent)
                if ent:GetNW2Float("palpercy_minion_highlight_anim") >= CurTime() then return "shiftlock" end
                return 'notshftlock'
            end,
        },

        ShouldAlternate={
            idle= function(ent) 
                if ent:GetNW2Float("palpercy_minion_highlight_anim") >= CurTime() then return "alert" end
                if ent:GetNW2Float("Tama_opti_disabled") >= CurTime() then return "fall" end
                if ent:GetNW2Float("palpercy_overcharge_stun") >= CurTime() then return "fall" end
            end,
        },
    },

    gentoi_basepill_camtable = function(ply,ent)
        local basetable =  {
            startoffset = Vector(30,0,0),  -- left-up, front-back, up-down
            dist=70,
            fov = ply:GetInfoNum("gentoipills_basefov", 80),
            id = 0,
            transition = 2,
            bonecenter = "Head",
            cameraentity = ent:GetPuppet()
        }

        return basetable
    end,

    movePoseMode="xy",

    aim={
        xPose="aim_yaw",
        yPose="aim_pitch",
        nocrosshair = true
    },  

    gentoi_basepill_event = function(ply, ent, event)
        if not SERVER then return end
        if event == "Step" then
            local sequence = ent:GetPuppet():GetSequence()
            local animName = ent:GetPuppet():GetSequenceName(sequence)

            Gentoi_AdvancedPillSound(
                {
                    stringe = "pillarchaserecode/palpercy/Step"..math.random(1,2)..".wav",
                    pitchPercent = 200,
                    volume = 0.2,
                    soundLevel = 90
                },
                ent
            )

            Gentoi_AdvancedPillSound(
                {
                    stringe = "pillarchaserecode/agatha/step"..math.random(1,2)..".wav",
                    pitchPercent = 100,
                    volume = 3,
                    soundLevel = 90
                },
                ent
            )
        end
    end,

    gentoi_basepill_settingsinit = function(ply, ent)
        ent.nick_pc2_settingsapplied_state1 = 1
        if SERVER then
            ent.Nickpills_pillarchase_palpercy_tamaerror_opti_speedboost = GetConVar("Nickpills_pillarchase_palpercy_tamaerror_opti_speedboost"):GetFloat()
            ent.Nickpills_pillarchase_palpercy_tamaerror_opti_health = GetConVar("Nickpills_pillarchase_palpercy_tamaerror_opti_health"):GetFloat()
            ent.Nickpills_pillarchase_palpercy_tamaerror_opti_walkspeed = GetConVar("Nickpills_pillarchase_palpercy_tamaerror_opti_walkspeed"):GetFloat()
            ent.Nickpills_pillarchase_palpercy_tamaerror_opti_runspeed = GetConVar("Nickpills_pillarchase_palpercy_tamaerror_opti_runspeed"):GetFloat()
            ent.Nickpills_pillarchase_palpercy_tamaerror_opti_crouchspeed = GetConVar("Nickpills_pillarchase_palpercy_tamaerror_opti_crouchspeed"):GetFloat()
            ent.Nickpills_pillarchase_palpercy_tamaerror_opti_jumppower = GetConVar("Nickpills_pillarchase_palpercy_tamaerror_opti_jumppower"):GetFloat()
            ent.Nickpills_pillarchase_palpercy_tamaerror_opti_highlight_duration = GetConVar("Nickpills_pillarchase_palpercy_tamaerror_opti_highlight_duration"):GetFloat()
            ent.Nickpills_pillarchase_palpercy_tamaerror_opti_highlight_range_multiplyer = GetConVar("Nickpills_pillarchase_palpercy_tamaerror_opti_highlight_range_multiplyer"):GetFloat()
            ent.Nickpills_pillarchase_palpercy_tamaerror_opti_disableduration = GetConVar("Nickpills_pillarchase_palpercy_tamaerror_opti_disableduration"):GetFloat()
        end
    end,

    gentoi_basepill_init=function(ply,ent,puppet)
        ent.formTable.gentoi_basepill_settingsinit(ply,ent,puppet)
        if not SERVER then return end

        if SERVER then
            local health = ent.Nickpills_pillarchase_palpercy_tamaerror_opti_health or 100
            ply:SetMaxHealth(health)
            ply:SetHealth(health)
        end

        if IsValid(ent) then
            local name = "tama_opti_".. ent:EntIndex()
            hook.Add("PlayerUse", name, function(ply, ent2)
                if IsValid(ent2) and ent2 == ent then
                    if ent2:GetNW2Float("Tama_opti_disabled") >= CurTime() then return end
                    ent2:SetNW2Float("Tama_opti_disabled", CurTime()+ent2.Nickpills_pillarchase_palpercy_tamaerror_opti_disableduration)
                end
            end)
            ent:CallOnRemove("tama_opti_remove", function()
                hook.Remove("PlayerUse", name)
            end)
        end
    end,

    gentoi_basepill_onremove=function(ply,ent,puppet)
        if IsValid(ply) then
            ply:RemoveFlags(FL_NOTARGET)
        end
    end,


    gentoi_basepill_think = function(ply, ent)
        if CLIENT then
            if not ent.SetChaseMusicInitilize_agatha_gentoi then
                ent.SetChaseMusicInitilize_agatha_gentoi = true
                ply.Gentoi_Chasemusic_shouldplay_killer = function(plye, currentenemy)
                    if !IsValid(ent) then return end
                    return true
                end
                ply.Gentoi_Chasemusic_shouldplay = function(plye, currentenemy)
                    if !IsValid(ent) then return end
                    if plye then end
                    return true
                end
            end
        end
        if SERVER then
            local puppet = ent:GetPuppet()
            local speed = {
                ['walk'] = ent.Nickpills_pillarchase_palpercy_tamaerror_opti_walkspeed * ent:GetNW2Float("PalPercy_TurboTime_terrors_speedboost"),
                ['run'] = ent.Nickpills_pillarchase_palpercy_tamaerror_opti_runspeed * ent:GetNW2Float("PalPercy_TurboTime_terrors_speedboost"),
                ['ducked'] = ent.Nickpills_pillarchase_palpercy_tamaerror_opti_crouchspeed * ent:GetNW2Float("PalPercy_TurboTime_terrors_speedboost"),
                ['jumppower'] = ent.Nickpills_pillarchase_palpercy_tamaerror_opti_jumppower
            }

            ent.SpeedBoost_tamaerror = ent.Nickpills_pillarchase_palpercy_tamaerror_opti_speedboost

            pc2_tama_base_function(ply, ent)
            if ent:GetNW2Float("Tama_opti_disabled") >= CurTime() then
                ply:SetNWFloat("DisablePlayerMovement_duringjumpscare_pcr", CurTime()+0.5)
            end

            if IsValid(ply) and IsValid(ent) then
                ply:SetWalkSpeed(math.Clamp(speed.walk,1,1e9))
                ply:SetRunSpeed(math.Clamp(speed.run,1,1e9))
                ply:SetCrouchedWalkSpeed(math.Clamp(speed.ducked,1,1e9))
                ply:SetJumpPower(math.Clamp(speed.jumppower,0,1e9))
            end
        end
    end,


    GentoiDisablePlayerMovement = function(ply, ent, mv, cmd)
    end,

    Gentoiclientsidemovement = function(ply, ent, cmd)
    end,
    gentoi_basepill_buttondown = function(ply,ent,button)
    end,
    
    gentoi_basepill_buttonup = function(ply,ent,button)
    end,

    attack = {
        mode = 'tick',
        func = function(ply, ent)
            if not SERVER then return end
            if ent:GetNW2Float("Tama_opti_disabled") >= CurTime() then return end
            local startpos = ent:GetPos()+Vector(0,0,40) + ent:GetPuppet():GetForward()*20
            local trace = util.TraceLine({
                start = ply:EyePos(),
                endpos = ply:EyePos() + ply:GetAimVector() * 10000,
                filter = function(ent)
                    return not (ent:IsPlayer() or ent:IsNPC() or ent:IsNextBot())
                end
            })

            local endpos = trace.HitPos

            local mins = Vector(-30 * ent.Nickpills_pillarchase_palpercy_tamaerror_opti_highlight_range_multiplyer, -30 * ent.Nickpills_pillarchase_palpercy_tamaerror_opti_highlight_range_multiplyer, -30 * ent.Nickpills_pillarchase_palpercy_tamaerror_opti_highlight_range_multiplyer)
            local maxs = Vector(30 * ent.Nickpills_pillarchase_palpercy_tamaerror_opti_highlight_range_multiplyer, 30 * ent.Nickpills_pillarchase_palpercy_tamaerror_opti_highlight_range_multiplyer, 30 * ent.Nickpills_pillarchase_palpercy_tamaerror_opti_highlight_range_multiplyer)

            local entities = ents.FindInBox(
                startpos + mins,
                endpos + maxs
            )

            for _, ent2 in pairs(entities) do
                if (ent2:IsPlayer() or ent2:IsNextBot() or ent2:IsNPC()) and ent2:Health() >= 0.1 then
                    if ent2 == ply then continue end
                    if ent2:IsPlayer() and ent2:Team() == TEAM_SPECTATOR then continue end
                    if bit.band(ent2:GetFlags(), FL_NOTARGET) ~= 0 then continue end

                    if not ConsideredAsEnemy_basepills(ply, ent, ent2) then continue end

                    if IsValid(ent2) then
                        local dist = ent:GetPos():DistToSqr(ent2:GetPos())

                        ent2:SetNW2Float("palpercy_minion_highlight", CurTime()+1.5* ent.Nickpills_pillarchase_palpercy_tamaerror_opti_highlight_duration)
                    end
                end
            end
            ent:SetNW2Float("palpercy_minion_highlight_anim", CurTime()+0.2)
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