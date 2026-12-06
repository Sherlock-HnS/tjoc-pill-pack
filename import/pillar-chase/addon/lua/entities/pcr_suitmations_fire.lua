AddCSLuaFile()

ENT.Base = "base_anim"
ENT.Type = "anim"

ENT.PrintName = "Suitmations Fire"
ENT.Spawnable = false
ENT.AdminOnly = false


ENT.Nickpills_pillarchase_suitmations_Persecution_radiation_apply = 1
ENT.Nickpills_pillarchase_suitmations_Persecution_radiation_duration = 1
ENT.Nickpills_pillarchase_suitmations_Persecution_radiation_damagepertick = 1
ENT.Nickpills_pillarchase_suitmations_Persecution_radiation_tickspeed = 1
ENT.Nickpills_pillarchase_suitmations_Persecution_radiation_basedamage = 1

ENT.Nickpills_pillarchase_suitmations_DivineFlare_radiation_apply = 1
ENT.Nickpills_pillarchase_suitmations_DivineFlare_radiation_duration = 1
ENT.Nickpills_pillarchase_suitmations_DivineFlare_radiation_damagepertick = 1
ENT.Nickpills_pillarchase_suitmations_DivineFlare_radiation_tickspeed = 1
ENT.Nickpills_pillarchase_suitmations_DivineFlare_radiation_basedamage = 1



if SERVER then
    function ENT:Initialize()
        if SERVER then
            self:SetNotSolid(true)
            self:DrawShadow(false)
            self:SetMoveType(MOVETYPE_NONE)
            self:SetSolid(SOLID_NONE)
            self:SetCollisionGroup(COLLISION_GROUP_IN_VEHICLE)
        end
    end

    ENT.FireTable_trail = {}

    function ENT:Insert_FirePos_trail(firedata)

        pos = pos or Vector(0,0,0)

        local last = self.FireTable_trail[#self.FireTable_trail]

        if last and last.pos:DistToSqr(pos) <= 1000 then
            return
        end

        table.insert(self.FireTable_trail,{
            pos = firedata.pos,
            lifetime = CurTime() + (firedata.lifetime or 5)
        })
    end

    ENT.FireTable_flare = {}

    function ENT:Insert_FirePos_flare(firedata)

        pos = pos or Vector(0,0,0)

        table.insert(self.FireTable_flare,{
            pos = firedata.pos,
            lifetime_ground = CurTime() + (firedata.lifetime_ground or 5),
            lifetime_air = CurTime() + (firedata.lifetime_air or 5),
            normals = firedata.normals or Vector(0,0,1),
            speed = firedata.speed or 1,
            amounted = false,
            hitdata = nil
        })
    end

    function ENT:Think()
        local ply = self.pcr_suitmations_fire_plyowner
        local ent = self.pcr_suitmations_fire_entowner

        for i = #self.FireTable_trail, 1, -1 do
            local v = self.FireTable_trail[i]

            if v.lifetime <= CurTime() then
                table.remove(self.FireTable_trail, i)
            end
        end

        local count = 0

        for i, v in ipairs(self.FireTable_trail) do count = count + 1
            --self:SetNW2Float("Suitmations_trail_fire_pcr_lifetime" .. i, v.lifetime)
            self:SetNW2Vector("Suitmations_trail_fire_pcr_pos" .. i, v.pos)
        end

        self:SetNW2Float("Suitmations_trail_fire_pcr_firecount", count)

        self.EntitiesNearFire = {}

        for i = 1, count - 1 do
            local startPos = self.FireTable_trail[i].pos
            local endPos = self.FireTable_trail[i + 1].pos

            local center = (startPos + endPos) * 0.5
            local radius = startPos:Distance(endPos) * 0.5 + 90

            for _, ent in ipairs(ents.FindInSphere(center, radius)) do
                if IsValid(ent) and ent ~= self then
                    self.EntitiesNearFire[ent] = true
                end
            end
        end

        for ent2, _ in pairs(self.EntitiesNearFire) do
            if (ent2:IsPlayer() or ent2:IsNextBot() or ent2:IsNPC()) and ent2:Health() >= 0.1 then
                if ent2 == ply then continue end
                if ent2:IsPlayer() and ent2:Team() == TEAM_SPECTATOR then continue end
                if bit.band(ent2:GetFlags(), FL_NOTARGET) ~= 0 then continue end

                if not ConsideredAsEnemy_basepills(ply, ent, ent2) then continue end

                if IsValid(ent2) then
                    local cdname = "Suitmations_trail_fire_hit_cd_pcr".. ent2:EntIndex()
                    if not ent2[cdname] or ent2[cdname] < CurTime() then
                        ent2[cdname] = CurTime()+ 0.6
                        Gentoi_dynamic_attacking({
                            ply = self,
                            target = ent2,
                            DamageNumb = self.Nickpills_pillarchase_suitmations_Persecution_radiation_basedamage,
                            damagetype = DMG_BURN,
                            CustomDamageSound = nil,
                            damagesound = true,
                            ShouldBlood = true,
                            flingremoveal = true,
                            ShouldBloodEffect = true
                        })

                        if self.Nickpills_pillarchase_suitmations_Persecution_radiation_apply then
                            suitmations_radiation_affect({
                                target = ent2,
                                duration = self.Nickpills_pillarchase_suitmations_Persecution_radiation_duration,
                                damagepersec = self.Nickpills_pillarchase_suitmations_Persecution_radiation_damagepertick,
                                tickspeed = self.Nickpills_pillarchase_suitmations_Persecution_radiation_tickspeed
                            })
                        end
                    end
                end
            end
        end

        -- flare handling

        local count = 0
        for i = #self.FireTable_flare, 1, -1 do 
            local v = self.FireTable_flare[i]

            if (v.amounted and v.lifetime_ground <= CurTime()) or (not v.amounted and v.lifetime_air <= CurTime()) then
                table.remove(self.FireTable_flare, i)
            else
                count = count + 1
                if not v.amounted then
                    local tr = util.TraceLine({
                        start = v.pos,
                        endpos = v.pos + v.normals * (v.speed + 1),
                        mask = MASK_SOLID_BRUSHONLY
                    }) 

                    if not tr.Hit then
                        v.pos = v.pos + v.normals * v.speed
                    else
                        v.amounted = true
                        v.pos = tr.HitPos + tr.HitNormal * 2
                        v.hitdata = tr
                    end
                    self:SetNW2Vector("Suitmations_trail_flare_pcr_normals" .. count, v.normals)
                else
                    if v.hitdata then
                        self:SetNW2Vector("Suitmations_trail_flare_pcr_normals" .. count, v.hitdata.HitNormal)
                    end
                end
                self:SetNW2Vector("Suitmations_trail_flare_pcr_pos" .. count, v.pos)
            end
        end

        self:SetNW2Float("Suitmations_trail_flare_pcr_firecount", count)


        self.EntitiesNearFire2 = {}

        for i = 1, count - 1 do
            for _, ent in ipairs(ents.FindInSphere(self.FireTable_flare[i].pos, 140)) do
                if IsValid(ent) and ent ~= self then
                    self.EntitiesNearFire2[ent] = true
                end
            end
        end

        for ent2, _ in pairs(self.EntitiesNearFire2) do
            if (ent2:IsPlayer() or ent2:IsNextBot() or ent2:IsNPC()) and ent2:Health() >= 0.1 then
                if ent2 == ply then continue end
                if ent2:IsPlayer() and ent2:Team() == TEAM_SPECTATOR then continue end
                if bit.band(ent2:GetFlags(), FL_NOTARGET) ~= 0 then continue end

                if not ConsideredAsEnemy_basepills(ply, ent, ent2) then continue end

                if IsValid(ent2) then
                    local cdname = "Suitmations_trail_flare_hit_cd_pcr".. ent2:EntIndex()
                    if not ent2[cdname] or ent2[cdname] < CurTime() then
                        ent2[cdname] = CurTime()+ 0.6

                        Gentoi_dynamic_attacking({
                            ply = self,
                            target = ent2,
                            DamageNumb = self.Nickpills_pillarchase_suitmations_DivineFlare_radiation_basedamage,
                            damagetype = DMG_BURN,
                            CustomDamageSound = nil,
                            damagesound = true,
                            ShouldBlood = true,
                            flingremoveal = true,
                            ShouldBloodEffect = true
                        })

                        if self.Nickpills_pillarchase_suitmations_DivineFlare_radiation_apply then
                            suitmations_radiation_affect({
                                target = ent2,
                                duration = self.Nickpills_pillarchase_suitmations_DivineFlare_radiation_duration,
                                damagepersec = self.Nickpills_pillarchase_suitmations_DivineFlare_radiation_damagepertick,
                                tickspeed = self.Nickpills_pillarchase_suitmations_DivineFlare_radiation_tickspeed
                            })
                        end
                    end
                end
            end
        end


        self:NextThink(CurTime())
        return true
    end
end


if CLIENT then


    function ENT:Draw(flags)

        local firecount = self:GetNW2Float("Suitmations_trail_fire_pcr_firecount", 0)
        local firecount_flare = self:GetNW2Float("Suitmations_trail_flare_pcr_firecount", 0)


        if not self.FireEmitter then
            self.FireEmitter = ParticleEmitter(self:GetPos())
        end

        if not self.FireEmitter then return end

        self.NextFireParticle = self.NextFireParticle or 0

        if CurTime() >= self.NextFireParticle then
            if firecount > 2 then
                for i = 1, firecount - 1 do

                    local pos = self:GetNW2Vector("Suitmations_trail_fire_pcr_pos" .. i)
                    local particle = self.FireEmitter:Add("sprites/light_glow02_add", pos)

                    if particle then

                        local direction = VectorRand()
                        direction.z = math.Rand(0.1, 0.8)
                        direction:Normalize()

                        particle:SetVelocity(direction * math.Rand(20, 65) + Vector(0, 0, 35))
                        particle:SetDieTime(math.Rand(0.5, 1.2))
                        particle:SetStartAlpha(255)
                        particle:SetEndAlpha(0)
                        particle:SetStartSize(math.Rand(8, 18))
                        particle:SetEndSize(math.Rand(20, 35))
                        particle:SetRoll(math.Rand(0, 360))
                        particle:SetRollDelta(math.Rand(-2, 2))
                        particle:SetColor(255, 255, 255)
                        particle:SetAirResistance(50)
                        particle:SetGravity(Vector(0, 0, 15))
                        particle:SetCollide(false)

                    end
                end
            end


            if firecount_flare > 1 then
                for i = 1, firecount_flare - 1 do
                    local pos = self:GetNW2Vector("Suitmations_trail_flare_pcr_pos" .. i)


                    local particle = self.FireEmitter:Add(
                        "sprites/light_glow02_add",
                        pos
                    )

                    if particle then

                        local direction = VectorRand()
                        direction.z = math.Rand(0.1, 0.8)
                        direction:Normalize()

                        particle:SetVelocity(direction * math.Rand(55, 110) + Vector(0, 0, 55))
                        particle:SetDieTime(math.Rand(0.7, 1.4))
                        particle:SetStartAlpha(255)
                        particle:SetEndAlpha(0)
                        particle:SetStartSize(math.Rand(12, 24))
                        particle:SetEndSize(math.Rand(25, 45))
                        particle:SetRoll(math.Rand(0, 360))
                        particle:SetRollDelta(math.Rand(-2, 2))
                        particle:SetColor(255, 255, 255)
                        particle:SetAirResistance(35)
                        particle:SetGravity(Vector(0, 0, 15))
                        particle:SetCollide(false)

                    end

                    local particle = self.FireEmitter:Add(
                        "particle/particle_smokegrenade",
                        pos
                    )

                    if particle then

                        local direction = VectorRand()
                        direction.z = math.Rand(0.2, 0.8)
                        direction:Normalize()

                        particle:SetVelocity(direction * math.Rand(35, 75) + Vector(0, 0, 45))
                        particle:SetDieTime(math.Rand(1.5, 2.8))
                        particle:SetStartAlpha(170)
                        particle:SetEndAlpha(0)
                        particle:SetStartSize(math.Rand(16, 25))
                        particle:SetEndSize(math.Rand(45, 70))
                        particle:SetRoll(math.Rand(0, 360))
                        particle:SetRollDelta(math.Rand(-1, 1))
                        particle:SetColor(255, 255, 255)
                        particle:SetAirResistance(60)
                        particle:SetGravity(Vector(0, 0, 10))
                        particle:SetCollide(false)

                    end


                end
            end


            self.NextFireParticle = CurTime() + 0.14
        end
    end

    function ENT:OnRemove()
        if self.FireEmitter then
            self.FireEmitter:Finish()
        end
    end

    function ENT:Think()
        self:SetRenderBounds(Vector(-4000, -4000, -4000), Vector(4000, 4000, 4000))
        self:NextThink(CurTime())
        return true
    end
end









--[[


function ENT:Draw(flags)

    local firecount = self:GetNW2Float("Suitmations_trail_fire_pcr_firecount", 0)

    if firecount < 2 then return end

    render.SetColorMaterial()
    render.CullMode(MATERIAL_CULLMODE_NONE)

    local vertices = {}

    for i = 1, firecount do
        local pos = self:GetNW2Vector("Suitmations_trail_fire_pcr_pos" .. i)

        local previous = self:GetNW2Vector("Suitmations_trail_fire_pcr_pos" .. math.max(i - 1, 1))
        local nextPos = self:GetNW2Vector("Suitmations_trail_fire_pcr_pos" .. math.min(i + 1, firecount))

        local direction = (nextPos - previous):GetNormalized()
        local right = direction:Cross(Vector(0, 0, 1)):GetNormalized() * 20

        vertices[i] = {
            left = pos - right,
            right = pos + right
        }
    end

    mesh.Begin(MATERIAL_TRIANGLES, (firecount - 1) * 2)

        for i = 1, firecount - 1 do

            local a = vertices[i]
            local b = vertices[i + 1]

            mesh.Position(a.left)
            mesh.Color(255, 255, 255, 255)
            mesh.AdvanceVertex()

            mesh.Position(a.right)
            mesh.Color(255, 255, 255, 255)
            mesh.AdvanceVertex()

            mesh.Position(b.right)
            mesh.Color(255, 255, 255, 255)
            mesh.AdvanceVertex()

            mesh.Position(a.left)
            mesh.Color(255, 255, 255, 255)
            mesh.AdvanceVertex()

            mesh.Position(b.right)
            mesh.Color(255, 255, 255, 255)
            mesh.AdvanceVertex()

            mesh.Position(b.left)
            mesh.Color(255, 255, 255, 255)
            mesh.AdvanceVertex()

        end

    mesh.End()

    render.CullMode(MATERIAL_CULLMODE_CCW)

end
]]