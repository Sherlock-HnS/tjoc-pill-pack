AddCSLuaFile()
ENT.Type = "anim"
ENT.AutomaticFrameAdvance = true
ENT.Nickpills_pillarchase_stricken_rock_damage = 45
ENT.Nickpills_pillarchase_stricken_canRubbleToss_speedmultiplyer = 1
function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "PlyOwner")
    self:NetworkVar("Entity", 1, "EntOwner")
    self:NetworkVar("Entity", 2, "PuppetOwner")

    self:NetworkVar("Vector", 3, "ThrowPosition")
end

function ENT:Initialize()
    if SERVER then
        self:SetModel("models/nick/pillarchaserecode/Stricken/Rock.mdl")

        self.StartPosition = self:GetPos()
        self.StartTime = CurTime()
        self.ThrowDuration = math.Clamp(self.StartPosition:Distance(self:GetThrowPosition()) / 1499, 0.3, 2) * (1/self.Nickpills_pillarchase_stricken_canRubbleToss_speedmultiplyer)
        self.ThrowHeight = 350
    end
end

function ENT:OnRemove()
end

function ENT:Think()
    if SERVER then

        local angleProgress = CurTime() - self.StartTime

        self:SetAngles(self:GetAngles() + Angle(
            360 * FrameTime(),
            360 * FrameTime(),
            360 * FrameTime()
        ))

        local throwPos = self:GetThrowPosition()
        local progress = math.Clamp((CurTime() - self.StartTime) / self.ThrowDuration, 0, 1)

        local currentPos = LerpVector(progress, self.StartPosition, throwPos)
        local distanceScale = math.Clamp(self.StartPosition:Distance(throwPos) / 1000, 0, 1)
        local verticalOffset = math.sin(progress * math.pi) * self.ThrowHeight * distanceScale

        currentPos.z = currentPos.z + verticalOffset

        self:SetPos(currentPos)


        local shouldremove = false

        local ply = self:GetPlyOwner()
        local ent = self:GetEntOwner()

        if progress >= 1 then
            if not self.progressbo then self.progressbo = true
                local ed = EffectData()

                ed:SetOrigin(self:GetPos())

                util.Effect("stricken_rubble_burst", ed)

                self:EmitSound("pillarchaserecode/stricken/rockbreak.wav", 85, math.random(90, 110), 1)
            end

            for _, ent2 in pairs(ents.FindInSphere(self:GetPos(), 150 )) do
                if (ent2:IsPlayer() or ent2:IsNextBot() or ent2:IsNPC()) and ent2:Health() >= 0.1 then
                    if ent2 == ply then continue end
                    if ent2:IsPlayer() and ent2:Team() == TEAM_SPECTATOR then continue end
                    if bit.band(ent2:GetFlags(), FL_NOTARGET) ~= 0 then continue end

                    if not ConsideredAsEnemy_basepills(ply, ent, ent2) then continue end

                    if IsValid(ent2) then
                        shouldremove = true

                        Gentoi_dynamic_attacking({
                            ply = ply,
                            target = ent2,
                            DamageNumb = self.Nickpills_pillarchase_stricken_rock_damage,
                            damagetype = DMG_FALL,
                            CustomDamageSound = nil,
                            damagesound = true,
                            ShouldBlood = true,
                            flingremoveal = true,
                            ShouldBloodEffect = true
                        })

                        local last = CurTime()+2.4

                        local plyvelocity = (ent2:GetPos()-self:GetPos()):GetNormalized() * 400
                        local set = CurTime() + 0.1
                        local enemyragdoll = CreateRagdolLCharacter_pills_gent({
                            target = ent2,
                            host = ent,

                            shouldremove = function(createfakeragdoll)
                                if not IsValid(createfakeragdoll) then return true end
                                if not IsValid(ent2) then return true end
                                if not IsValid(ent) then return true end

                                if last <= CurTime() then return true end
                                return false
                            end,

                            shoulddocustomfunction = function(createfakeragdoll)
                                if not IsValid(createfakeragdoll) then return end
                                if not IsValid(ent) then return end
                                if not IsValid(ent2) then return end
                                if not IsValid(ent:GetPuppet()) then return end
                                if set <= CurTime() then return end

                                for i = 0, createfakeragdoll:GetPhysicsObjectCount() - 1 do
                                    local phys = createfakeragdoll:GetPhysicsObjectNum(i)

                                    if IsValid(phys) then
                                        phys:SetVelocity(plyvelocity)
                                    end
                                end
                            end
                        })

                    end
                end
            end

            self.RemoveTime = self.RemoveTime or CurTime() + 0.1

            if CurTime() >= self.RemoveTime then
                self:Remove()
                return
            end
        end

        local hit = false
        for _, ent2 in pairs(ents.FindInSphere(self:GetPos(), 75 )) do
            if (ent2:IsPlayer() or ent2:IsNextBot() or ent2:IsNPC()) and ent2:Health() >= 0.1 then
                if ent2 == ply then continue end
                if ent2:IsPlayer() and ent2:Team() == TEAM_SPECTATOR then continue end
                if bit.band(ent2:GetFlags(), FL_NOTARGET) ~= 0 then continue end

                if not ConsideredAsEnemy_basepills(ply, ent, ent2) then continue end
                hit = ent2
            end
        end

        if hit then
            for _, ent2 in pairs(ents.FindInSphere(self:GetPos(), 150 )) do
                if (ent2:IsPlayer() or ent2:IsNextBot() or ent2:IsNPC()) and ent2:Health() >= 0.1 then
                    if ent2 == ply then continue end
                    if ent2:IsPlayer() and ent2:Team() == TEAM_SPECTATOR then continue end
                    if bit.band(ent2:GetFlags(), FL_NOTARGET) ~= 0 then continue end

                    if not ConsideredAsEnemy_basepills(ply, ent, ent2) then continue end

                    if IsValid(ent2) then
                        shouldremove = true
                        Gentoi_dynamic_attacking({
                            ply = ply,
                            target = ent2,
                            DamageNumb = self.Nickpills_pillarchase_stricken_rock_damage,
                            damagetype = DMG_FALL,
                            CustomDamageSound = nil,
                            damagesound = true,
                            ShouldBlood = true,
                            flingremoveal = true,
                            ShouldBloodEffect = true
                        })

                        local last = CurTime()+2.4

                        local plyvelocity = (ent2:GetPos()-self:GetPos()):GetNormalized() * 1600
                        local set = CurTime() + 0.1
                        local enemyragdoll = CreateRagdolLCharacter_pills_gent({
                            target = ent2,
                            host = ent,

                            shouldremove = function(createfakeragdoll)
                                if not IsValid(createfakeragdoll) then return true end
                                if not IsValid(ent2) then return true end
                                if not IsValid(ent) then return true end

                                if last <= CurTime() then return true end
                                return false
                            end,

                            shoulddocustomfunction = function(createfakeragdoll)
                                if not IsValid(createfakeragdoll) then return end
                                if not IsValid(ent) then return end
                                if not IsValid(ent2) then return end
                                if not IsValid(ent:GetPuppet()) then return end
                                if set <= CurTime() then return end

                                for i = 0, createfakeragdoll:GetPhysicsObjectCount() - 1 do
                                    local phys = createfakeragdoll:GetPhysicsObjectNum(i)

                                    if IsValid(phys) then
                                        phys:SetVelocity(plyvelocity)
                                    end
                                end
                            end
                        })

                    end
                end
            end
        end

        if shouldremove then 
            self:Remove()
        end

    end

    self:NextThink(CurTime())
    return true
end