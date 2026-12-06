AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Brutum Wall"
--ENT.Category = "Pillar Chase Recode"
ENT.Spawnable = true
ENT.AdminOnly = false

--[[

function ENT:PhysgunPickup(ply)
    return false
end

function ENT:GravGunPickupAllowed(ply)
    return false
end

]]

if SERVER then
    function ENT:StartTouch(ent)
        if not IsValid(ent) then return end
        if not (ent:IsPlayer() or ent:IsNPC() or ent:IsNextBot()) then return end
        if ent:Health() <= 0 then return end

        local direction = (ent:GetPos() - self:GetPos()):GetNormalized()

        direction.z = 0.15
        direction:Normalize()

        ent:SetVelocity(direction * 180 + Vector(0,0,45))
    end


    function ENT:Initialize()
        --[[
        local prop = ents.Create("prop_dynamic")

        if IsValid(prop) then
            prop:SetModel("models/nick/pillarchaserecode/MX/brickwall_particalbounds.mdl")
            prop:SetPos(self:GetPos())
            prop:SetAngles(self:GetAngles())
            prop:Spawn()
            prop:Activate()

            prop:SetColor(Color(255,255,255,0))
            prop:SetRenderMode(RENDERMODE_TRANSCOLOR)

            ParticleEffectAttach(
                "mx_wall_pcr_dirt",
                PATTACH_ABSORIGIN_FOLLOW,
                prop,
                0
            )
            ParticleEffectAttach(
                "mx_wall_pcr_dirt",
                PATTACH_ABSORIGIN_FOLLOW,
                prop,
                0
            )
            ParticleEffectAttach(
                "mx_wall_pcr_dirt",
                PATTACH_ABSORIGIN_FOLLOW,
                prop,
                0
            )
            ParticleEffectAttach(
                "mx_wall_pcr_dirt",
                PATTACH_ABSORIGIN_FOLLOW,
                prop,
                0
            )
            ParticleEffectAttach(
                "mx_wall_pcr_dirt",
                PATTACH_ABSORIGIN_FOLLOW,
                prop,
                0
            )
            ParticleEffectAttach(
                "mx_wall_pcr_dirt",
                PATTACH_ABSORIGIN_FOLLOW,
                prop,
                0
            )
            timer.Simple(0.65,function()
                if IsValid(prop) then
                    prop:Remove()
                end
            end)
        end
        ]]

        self.SpawnPosition = self:GetPos() - Vector(0,0,52)
        self.SpawnStartAngle = self:GetAngles()

        self:SetModel("models/nick/pillarchaserecode/MX/brickwall.mdl")

        self:SetMoveType(MOVETYPE_VPHYSICS)
        self:SetSolid(SOLID_VPHYSICS)
        self:PhysicsInit(SOLID_VPHYSICS)

        local phys = self:GetPhysicsObject()

        if IsValid(phys) then
            phys:EnableMotion(true)
            phys:EnableCollisions(true)
        end
        self:SetCollisionGroup(COLLISION_GROUP_NONE)
        self:ManipulateBonePosition(0, Vector(0,0,-150))

        self:DrawShadow(true)

        self.SpawnStartTime = CurTime()
        self.SpawnDuration = 0.35

        self.LifeDuration = self.Nickpills_pillarchase_mx_CrumblingRoute_walllifetime or 15
        self.DespawnDuration = 2
        self.Despawning = false

        self.WallBones = {}

        for i = 0, self:GetBoneCount() - 1 do
            self.WallBones[i] = self:GetBonePosition(i)
        end

        self.WallBoneOffset = Vector(0, 0, -150)

        if self.Spawning_PLY and self.Spawning_ENT then
            local ply, ent = self.Spawning_PLY, self.Spawning_ENT
            
            local mins, maxs = self:GetModelBounds()

            local entities = ents.FindInBox(
                self:LocalToWorld(mins * 2),
                self:LocalToWorld(maxs * 2)
            )

            for _, ent2 in ipairs(entities) do
                if (ent2:IsPlayer() or ent2:IsNextBot() or ent2:IsNPC()) and ent2:Health() >= 0.1 then
                    if ent2 == ply then continue end
                    if ent2:IsPlayer() and ent2:Team() == TEAM_SPECTATOR then continue end
                    if bit.band(ent2:GetFlags(), FL_NOTARGET) ~= 0 then continue end

                    if not ConsideredAsEnemy_basepills(ply, ent, ent2) then continue end

                    Gentoi_dynamic_attacking({
                        ply = ply,
                        target = ent2,
                        DamageNumb = self.Nickpills_pillarchase_mx_Damage_wall or 1,
                        damagetype = DMG_BLAST,
                        CustomDamageSound = nil,
                        damagesound = true,
                        ShouldBlood = true,
                        flingremoveal = true,
                        ShouldBloodEffect = true
                    })

                    local last = CurTime()+2.4
                    local plyvelocity = (ent2:GetPos()-self:GetPos()):GetNormalized() * 300
                    local set = false
                    local enemyragdoll = CreateRagdolLCharacter_pills_gent({
                        target = ent2,
                        host = self,

                        shouldremove = function(createfakeragdoll)
                            if not IsValid(createfakeragdoll) then return true end
                            if not IsValid(ent2) then return true end
                            if not IsValid(self) then return true end

                            if last <= CurTime() then return true end
                            return false
                        end,

                        shoulddocustomfunction = function(createfakeragdoll)
                            if not IsValid(createfakeragdoll) then return end
                            if not IsValid(self) then return end
                            if not IsValid(ent2) then return end
                            if not IsValid(ent:GetPuppet()) then return end
                            if not set then else return end
                            set = true


                            for i = 0, createfakeragdoll:GetPhysicsObjectCount() - 1 do
                                local physobj = createfakeragdoll:GetPhysicsObjectNum(i)

                                if IsValid(physobj) then
                                    physobj:EnableMotion(true)
                                    physobj:Wake()
                                    physobj:SetVelocity(plyvelocity)
                                end
                            end

                        end
                    })

                end
            end
        end

    end

    function ENT:Think()
        if SERVER then
            if self.SpawnPosition and self.SpawnStartAngle then
                self:SetPos(self.SpawnPosition)
                self:SetAngles(self.SpawnStartAngle)

                local phys = self:GetPhysicsObject()

                if IsValid(phys) then
                    phys:EnableMotion(false)
                    phys:SetVelocity(Vector(0,0,0))
                    phys:SetAngleVelocity(Vector(0,0,0))
                    phys:SetPos(self.SpawnPosition)
                    phys:SetAngles(self.SpawnStartAngle)
                    phys:Wake()
                end
            end

            self:SetCollisionGroup(COLLISION_GROUP_NONE)
            
            if self.SpawnStartTime then
                local progress = math.Clamp((CurTime() - self.SpawnStartTime) / self.SpawnDuration, 0, 1)
                local easedProgress = progress * progress * (3 - 2 * progress)

                local offset = LerpVector(easedProgress, Vector(0, 0, -150), Vector(0, 0, 0))

                for i = 0, self:GetBoneCount() - 1 do
                    self:ManipulateBonePosition(i, offset)
                end

                if progress >= 1 then
                    self.SpawnStartTime = nil
                    self.LifeStartTime = CurTime()
                end

            elseif self.LifeStartTime then
                if not self.Despawning and CurTime() - self.LifeStartTime >= self.LifeDuration then
                    self.Despawning = true
                    self.DespawnStartTime = CurTime()

                    local prop = ents.Create("prop_dynamic")

                    if IsValid(prop) then
                        prop:SetModel("models/nick/pillarchaserecode/MX/brickwall_particalbounds.mdl")
                        prop:SetPos(self:GetPos())
                        prop:SetAngles(self:GetAngles())
                        prop:Spawn()
                        prop:Activate()

                        prop:SetColor(Color(255,255,255,0))
                        prop:SetRenderMode(RENDERMODE_TRANSCOLOR)

                        for i = 1, 6 do
                            ParticleEffectAttach(
                                "mx_wall_pcr_dirt",
                                PATTACH_ABSORIGIN_FOLLOW,
                                prop,
                                0
                            )
                        end

                        timer.Simple(0.65,function()
                            if IsValid(prop) then
                                prop:Remove()
                            end
                        end)
                    end
                end

                if self.Despawning then
                    local progress = math.Clamp((CurTime() - self.DespawnStartTime) / self.DespawnDuration, 0, 1)
                    local easedProgress = progress * progress * (3 - 2 * progress)

                    local offset = LerpVector(easedProgress, Vector(0, 0, 50), Vector(0, 0, -150))

                    for i = 0, self:GetBoneCount() - 1 do
                        self:ManipulateBonePosition(i, offset)
                    end

                    if progress >= 1 then
                        self:Remove()
                        return
                    end
                end
            end
        end

        self:NextThink(CurTime())
        return true
    end
end