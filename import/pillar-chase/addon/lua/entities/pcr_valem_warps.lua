AddCSLuaFile()

ENT.Base = "base_anim"
ENT.Type = "anim"

ENT.PrintName = "Valem Warps"
ENT.Spawnable = false
ENT.AdminOnly = false

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "PlyOwner")
    self:NetworkVar("Entity", 1, "EntOwner")
    self:NetworkVar("Entity", 2, "PuppetOwner")

    self:NetworkVar("Bool", 3, "IsEnabled")
    self:NetworkVar("Float", 4, "LifeTime")
    self:NetworkVar("Float", 5, "DurationTime")
    self:NetworkVar("Bool", 6, "BeingSnapped")
end

if SERVER then
    function ENT:Initialize()
        self:SetNotSolid(true)
        self:DrawShadow(false)
        self:SetMoveType(MOVETYPE_NONE)
        self:SetSolid(SOLID_NONE)
        self:SetCollisionGroup(COLLISION_GROUP_IN_VEHICLE)
    end

    ENT.Nickpills_pillarchase_valem_warprange_damage = 5
    ENT.Nickpills_pillarchase_valem_DemonicWarp_demonicblindness_duration = 13
    ENT.Nickpills_pillarchase_valem_DemonicWarp_detect_rangemultiplyer = 1
    ENT.Nickpills_pillarchase_valem_DemonicWarp_teleportdetect_rangemultiplyer = 1

    function ENT:Think()
        local active = self:GetIsEnabled()
        local LifeTime = self:GetLifeTime()
        local ply = self:GetPlyOwner()
        local ent = self:GetEntOwner()

        if active then

            local attackPos = self:GetPos()

            for _, ent2 in pairs(ents.FindInSphere(attackPos, 90 * self.Nickpills_pillarchase_valem_DemonicWarp_detect_rangemultiplyer )) do
                if (ent2:IsPlayer() or ent2:IsNextBot() or ent2:IsNPC()) and ent2:Health() >= 0.1 then
                    if ent2 == ply then continue end
                    if ent2:IsPlayer() and ent2:Team() == TEAM_SPECTATOR then continue end
                    if bit.band(ent2:GetFlags(), FL_NOTARGET) ~= 0 then continue end

                    if not ConsideredAsEnemy_basepills(ply, ent, ent2) then continue end

                    if IsValid(ent2) then
                        local dist = ent:GetPos():DistToSqr(ent2:GetPos())

                        if ent2:GetNW2Float("valem_DemonicBlindness_darken_vfx") <= CurTime() then
                            Gentoi_dynamic_attacking({
                                ply = ply,
                                target = ent2,
                                DamageNumb = self.Nickpills_pillarchase_valem_warprange_damage,
                                damagetype = DMG_PLASMA,
                                CustomDamageSound = nil,
                                damagesound = true,
                                ShouldBlood = true,
                                flingremoveal = true,
                                ShouldBloodEffect = true
                            })
                        end

                        if !IsValid(ent2) then continue end
                        ent2:SetNW2Float("valem_DemonicBlindness_darken_vfx", CurTime()+self.Nickpills_pillarchase_valem_DemonicWarp_demonicblindness_duration)

                    end
                end
            end

            if not self:GetBeingSnapped() then
                if LifeTime >= CurTime() then
                else 
                    self:Remove()
                end
            end
        end

        self:NextThink(CurTime())
        return true
    end

    ENT.Nickpills_pillarchase_valem_warpexplode_damage = 5

    function ENT:ValemExplode()
        local ply = self:GetPlyOwner()
        local ent = self:GetEntOwner()


        local attackPos = self:GetPos()

        for _, ent2 in pairs(ents.FindInSphere(attackPos, 500 * ent.Nickpills_pillarchase_valem_DemonicWarp_teleportdetect_rangemultiplyer )) do
            if (ent2:IsPlayer() or ent2:IsNextBot() or ent2:IsNPC()) and ent2:Health() >= 0.1 then
                if ent2 == ply then continue end
                if ent2:IsPlayer() and ent2:Team() == TEAM_SPECTATOR then continue end
                if bit.band(ent2:GetFlags(), FL_NOTARGET) ~= 0 then continue end

                if not ConsideredAsEnemy_basepills(ply, ent, ent2) then continue end

                if IsValid(ent2) then
                    local dist = ent:GetPos():DistToSqr(ent2:GetPos())


                    ent2:SetNW2Float("valem_DemonicBlindness_darken_vfx", CurTime()+self.Nickpills_pillarchase_valem_DemonicWarp_demonicblindness_duration)

                    Gentoi_dynamic_attacking({
                        ply = ply,
                        target = ent2,
                        DamageNumb = self.Nickpills_pillarchase_valem_warpexplode_damage,
                        damagetype = DMG_PLASMA,
                        CustomDamageSound = nil,
                        damagesound = true,
                        ShouldBlood = true,
                        flingremoveal = true,
                        ShouldBloodEffect = true
                    })

                end
            end
        end
        self:Remove()
    end
end

if CLIENT then
    function ENT:Initialize()
        self.NextSmoke = 0
        self.Emitter = ParticleEmitter(self:GetPos())
    end

    function ENT:Draw(flags)
    end

    function ENT:Think()
        if not IsValid(self.Emitter) then
            self.Emitter = ParticleEmitter(self:GetPos())
        end 

        if CurTime() >= (self.NextSmoke or 0) then
            self.NextSmoke = CurTime() + 0.008

            for i = 1, 3 do
                local particle = self.Emitter:Add(
                    "particle/particle_smokegrenade",
                    self:GetPos() + VectorRand() * 8
                )

                if particle then
                    particle:SetVelocity(VectorRand() * 25 + Vector(0, 0, 35))
                    particle:SetLifeTime(0)
                    particle:SetDieTime(math.Rand(2, 3.5)*0.2)
                    particle:SetStartAlpha(math.Rand(180, 230))
                    particle:SetEndAlpha(0)
                    particle:SetStartSize(math.Rand(20, 35))
                    particle:SetEndSize(math.Rand(70, 110))
                    particle:SetRoll(math.Rand(0, 360))
                    particle:SetRollDelta(math.Rand(-0.4, 0.4))
                    particle:SetColor(4, 4, 4)
                    particle:SetAirResistance(100)
                    particle:SetGravity(Vector(0, 0, 18))
                end
            end

            local particle = self.Emitter:Add(
                "particle/particle_smokegrenade",
                self:GetPos()
            )

            if particle then
                particle:SetVelocity(Vector(0, 0, 8))
                particle:SetLifeTime(0)
                particle:SetDieTime(0.25)
                particle:SetStartAlpha(240)
                particle:SetEndAlpha(0)
                particle:SetStartSize(14)
                particle:SetEndSize(24)
                particle:SetRoll(math.Rand(0, 360))
                particle:SetRollDelta(math.Rand(-0.2, 0.2))
                particle:SetColor(255, 0, 0)
                particle:SetAirResistance(40)
                particle:SetGravity(Vector(0, 0, 5))
            end
        end

        return true
    end

    function ENT:OnRemove()
        if IsValid(self.Emitter) then
            self.Emitter:Finish()
        end
    end
end