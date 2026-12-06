
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "PalPercy Trap"
ENT.Category = "Pillar Chase Recode"
ENT.Spawnable = false
ENT.AdminOnly = false
ENT.AutomaticFrameAdvance = true

--[[
Pal Percy shifts and lifts both of his arms up before slamming them onto the ground in front of him, stabbing the ground and causing wires to sprout out of the ground below him. These wires will linger for TBAs before disappearing.

Survivors nearby the pile of wires will be indicated to Pal Percy via a UI pop-up. When a survivor comes into contact with the wires, they will take 5 DMG and become unable to sprint for 1s.

Pal Percy can manually activate a pile of wires by pressing C / their alternate keybind. Upon interaction, the pile will start to rapidly shift for TBAs before wires stick straight upwards out of the pile, creating a Wire-Spire. Survivors nearby when it is created will be pulled into it and become immobilized until TBAs have passed, or if they are hit by a M1 attack. These Wire-Spires cannot be passed through.

]]

ENT.OWNER_player_palpercy = nil
ENT.OWNER_entity_palpercy = nil
ENT.pc2LifeTime = 0

ENT.DespawnAnimationStart = nil
ENT.DespawnAnimationDuration = 1
ENT.DespawnAnimationRotation = 1440

ENT.SpawnAnimationStart = CurTime()
ENT.SpawnAnimationDuration = 1.5
ENT.SpawnAnimationRotation = 1440
ENT.palpercy_Grabbed = false
ENT.Nickpills_pillarchase_palpercy_Damage_wirrorterror_damage = 1 
                        
ENT.Nickpills_pillarchase_palpercy_WireTerror_lifetime_onground = 130
ENT.Nickpills_pillarchase_palpercy_WireTerror_lifetime_triggered = 15
ENT.Nickpills_pillarchase_palpercy_WireTerror_lifetime_captured = 3

function ENT:PhysgunPickup(ply)
    return false
end

function ENT:GravGunPickupAllowed(ply)
    return false
end

function ENT:Initialize()
    if SERVER then
        self:SetModel("models/nick/pillarchaserecode/palpercy/trap.mdl")
    end

    self:SetBodygroup(1,1)
    self:SetModelScale(0.1)

    self.SpawnAnimationStart = CurTime()

    self.pc2LifeTime = CurTime() + self.Nickpills_pillarchase_palpercy_WireTerror_lifetime_onground

    self:SetAngles(Angle(0,0,0))
end


function ENT:Activatepc2()
    if SERVER then
        if self.Activated_pc2 then return end
        local prop = ents.Create("prop_dynamic")
        self.Activated_pc2 = true

        if IsValid(prop) then
            prop:SetModel("models/nick/pillarchaserecode/palpercy/trap.mdl")
            prop:SetPos(self:GetPos())
            prop:SetAngles(self:GetAngles())
            prop:Spawn()
            prop:Activate()

            prop:SetBodygroup(0,1)
            prop:SetModelScale(0.1)

            self:DeleteOnRemove(prop)
            self:SetParent(prop)
            self:SetNW2Entity("palpercy_trap_entitty", prop)

            self.ActivatedProp = prop
            self.ActivatedPropStart = CurTime()
            self.ActivatedPropDuration = 1
            self.ActivatedPropRotation = 1440
            self.ActivatedPropAngles = prop:GetAngles()
            
            self.pc2LifeTime = CurTime() + self.Nickpills_pillarchase_palpercy_WireTerror_lifetime_triggered
        end
    end
end

function ENT:Think()
    if self.pc2LifeTime <= CurTime() and not self.DespawnAnimationStart then
        self.DespawnAnimationStart = CurTime()

        self.DespawnAnimationStartScale = self:GetModelScale()
        self.DespawnAnimationStartAngles = self:GetAngles()

        if IsValid(self.ActivatedProp) then
            self.DespawnAnimationStartScale_activatedprop = self:GetModelScale()
            self.DespawnAnimationStartAngles_activatedprop = self:GetAngles()
        end
    elseif not self.DespawnAnimationStart then
        local duration = self.SpawnAnimationDuration
        local progress = math.Clamp((CurTime() - self.SpawnAnimationStart) / duration, 0, 1)

        -- make it so that if self.pc2LifeTime is less than curtime, they play a despawn anim and then removes itself



        if progress >= 1 then
            if not self.palpercy_finished then
                self.palpercy_finished = true
                self:SetAngles(Angle(0,0,0))
                self:SetModelScale(3.5)
            end

            local ply = self.OWNER_player_palpercy
            local ent = self.OWNER_entity_palpercy

            if ply and ent and IsValid(ply) and IsValid(ent) and not self.palpercy_Grabbed then
                if not self.Activated_pc2 then
                    for _, ent2 in pairs(ents.FindInSphere(self:GetPos() + self:GetUp()*20, 100 )) do
                        if (ent2:IsPlayer() or ent2:IsNextBot() or ent2:IsNPC()) and ent2:Health() >= 0.1 then
                            if ent2 == ply then continue end
                            if ent2:IsPlayer() and ent2:Team() == TEAM_SPECTATOR then continue end
                            if bit.band(ent2:GetFlags(), FL_NOTARGET) ~= 0 then continue end

                            if not ConsideredAsEnemy_basepills(ply, ent, ent2) then continue end

                            if ent2:GetNW2Float("PalPercy_trap_slowdown") >= CurTime() then continue end
                            if IsValid(ent2) then
                                ent2:SetNW2Float("PalPercy_trap_slowdown", CurTime() + 1)

                                Gentoi_dynamic_attacking({
                                    ply = ply,
                                    target = ent2,
                                    DamageNumb = ent.Nickpills_pillarchase_palpercy_Damage_wirrorterror_damage,
                                    damagetype = DMG_PARALYZE,
                                    CustomDamageSound = nil,
                                    damagesound = true,
                                    ShouldBlood = true,
                                    flingremoveal = true,
                                    ShouldBloodEffect = true
                                })
                            end
                        end
                    end
                else

                    local nearest
                    local nearestDist = math.huge

                    for _, ent2 in pairs(ents.FindInSphere(self:GetPos() + self:GetUp()*20, 130 )) do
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

                    if nearest then
                        self.palpercy_Grabbed = true
                        self.pc2LifeTime = CurTime() + self.Nickpills_pillarchase_palpercy_WireTerror_lifetime_captured

                        local last = CurTime()+3.5
                        local ragdollpos, ragdollang = self:GetPos() + Vector(0,0,90), self:GetAngles()

                        local enemyragdoll = CreateRagdolLCharacter_pills_gent({
                            target = nearest,
                            host = ent,

                            shouldremove = function(createfakeragdoll)
                                if not IsValid(createfakeragdoll) then return true end
                                if not IsValid(nearest) then return true end
                                if not IsValid(ent) then return true end

                                if last <= CurTime() then return true end
                                return false
                            end,

                            shoulddocustomfunction = function(createfakeragdoll)
                                if not IsValid(createfakeragdoll) then return end
                                if not IsValid(ent) then return end

                                local puppet = ent:GetPuppet()
                                if not IsValid(puppet) then return end

                                local headPhys
                                for i = 0, createfakeragdoll:GetPhysicsObjectCount() - 1 do
                                    local phys = createfakeragdoll:GetPhysicsObjectNum(i)
                                    if IsValid(phys) then
                                        local boneIndex = createfakeragdoll:TranslatePhysBoneToBone(i)
                                        local boneName = createfakeragdoll:GetBoneName(boneIndex) or ""

                                        if string.find(string.lower(boneName), "head", 1, true) then
                                            headPhys = phys
                                            break
                                        end
                                    end
                                end

                                if not IsValid(headPhys) then headPhys = createfakeragdoll:GetPhysicsObject() end
                                if not IsValid(headPhys) then return end
                                headPhys:SetPos(ragdollpos)
                                headPhys:SetAngles(ragdollang)
                                headPhys:SetVelocityInstantaneous(vector_origin)
                                headPhys:Wake()
                            end
                        })
                    end

                end
            end

        else
            local easedProgress = math.ease.OutCubic(progress)

            local rotation = self.SpawnAnimationRotation * easedProgress
            local scale = Lerp(easedProgress, 0.1, 3.5)

            self:SetAngles(Angle(0, rotation, 0))
            self:SetModelScale(scale)
        end

        if IsValid(self.ActivatedProp) then
            local prop = self.ActivatedProp

            local activationProgress = math.Clamp(
                (CurTime() - self.ActivatedPropStart) / self.ActivatedPropDuration,
                0,
                1
            )

            local rotation = self.ActivatedPropRotation * math.ease.OutCubic(activationProgress)
            local easedProgress = math.ease.OutBounce(activationProgress)

            local scale = Lerp(easedProgress, 0.1, 4)

            prop:SetAngles(Angle(
                self.ActivatedPropAngles.p,
                self.ActivatedPropAngles.y + rotation,
                self.ActivatedPropAngles.r
            ))

            prop:SetModelScale(scale)
        end
    end

    if self.DespawnAnimationStart then
        local progress = math.Clamp(
            (CurTime() - self.DespawnAnimationStart) / self.DespawnAnimationDuration,
            0,
            1
        )

        local easedProgress = math.ease.InCubic(progress)

        self:SetModelScale(Lerp(easedProgress, self.DespawnAnimationStartScale, 0))

        self:SetAngles(Angle(
            self.DespawnAnimationStartAngles.p,
            self.DespawnAnimationStartAngles.y + self.DespawnAnimationRotation * easedProgress,
            self.DespawnAnimationStartAngles.r
        ))

        if IsValid(self.ActivatedProp) then
            self.ActivatedProp:SetModelScale(Lerp(easedProgress, self.DespawnAnimationStartScale_activatedprop, 0))

            self.ActivatedProp:SetAngles(Angle(
                self.DespawnAnimationStartAngles_activatedprop.p,
                self.DespawnAnimationStartAngles_activatedprop.y + self.ActivatedPropRotation * easedProgress,
                self.DespawnAnimationStartAngles_activatedprop.r
            ))
        end

        if progress >= 1 and SERVER then
            self:Remove()
        end
    end


    self:NextThink(CurTime())
    return true
end