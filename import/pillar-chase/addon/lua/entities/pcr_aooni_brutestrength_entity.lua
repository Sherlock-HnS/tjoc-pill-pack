
AddCSLuaFile()
ENT.Type = "anim"
ENT.AutomaticFrameAdvance = true

if SERVER then
    util.AddNetworkString("AoOni_SetPath")
end

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "PlyOwner")
    self:NetworkVar("Entity", 1, "EntOwner")
    self:NetworkVar("Entity", 2, "PuppetOwner")

    self:NetworkVar("Bool",3, "IsEnabled")
    self:NetworkVar("Vector", 4, "AoOniNormals")
    self:NetworkVar("Float", 5, "LifeTime")
end

if SERVER then
    ENT.AoOni_Path = {}
    ENT.AoOni_collectedentites = {}
    ENT.LifeTime = CurTime( ) + 5

    ENT.StartPosition = Vector(0,0,0)

    function ENT:Initialize()
        self:SetModel("models/Combine_Helicopter/helicopter_bomb01.mdl")

        self.AoOni_CurrentPosition = self:GetPos()
        self.AoOni_Path = {}

        self.AoOni_NextDeploy = 0

        self:SetAoOniNormals(Vector(1, 0, 0))

        self.StartPosition = self:GetPos()

        self.LifeTime = CurTime( ) + 5

    end

    function ENT:OnRemove()
    end

    function ENT:DeployPath()
        local AoOniNormals = self:GetAoOniNormals()

        if AoOniNormals:LengthSqr() == 0 then return end

        AoOniNormals:Normalize()

        local StartPosition = self.AoOni_CurrentPosition
        local EndPosition = StartPosition + AoOniNormals * 75

        local WallTrace = util.TraceLine({
            start = StartPosition + Vector(0, 0, 10),
            endpos = EndPosition + Vector(0, 0, 10),
            filter = function(ent)
                return ent ~= self
                    and not ent:IsPlayer()
                    and not ent:IsNPC()
                    and not ent:IsNextBot()
            end
        })

        if WallTrace.Hit then
            self.AoOni_CurrentPosition = WallTrace.HitPos
        else
            self.AoOni_CurrentPosition = EndPosition

            local GroundTrace = util.TraceLine({
                start = self.AoOni_CurrentPosition + Vector(0, 0, 20),
                endpos = self.AoOni_CurrentPosition - Vector(0, 0, 1000),
                filter = self
            })

            if GroundTrace.Hit then
                self.AoOni_CurrentPosition = GroundTrace.HitPos
            end
        end

        table.insert(self.AoOni_Path, self.AoOni_CurrentPosition)

        net.Start("AoOni_SetPath")
            net.WriteEntity(self)
            net.WriteUInt(#self.AoOni_Path, 32)
            net.WriteVector(self.AoOni_CurrentPosition)
        net.Broadcast()

        --[[
        debugoverlay.Line(
            StartPosition,
            self.AoOni_CurrentPosition,
            5,
            Color(255, 0, 0),
            true
        )
        ]]
    end

    ENT.Nickpills_pillarchase_aooni_brutestrength_smash_damage = 1

    function ENT:Think()

        if self.LifeTime <= CurTime() then
            self:Remove()
            return end

        local ent = self:GetEntOwner()
        local ply = self:GetPlyOwner()

        if self:GetIsEnabled() and CurTime() >= self.AoOni_NextDeploy then
            self:DeployPath()

            self.AoOni_NextDeploy = CurTime() + 0.01
        end

        local foundEntities = {}
        local foundPositions = self.AoOni_Path

        for i = 1, #foundPositions do
            local pos = foundPositions[i]
            local nearbyEntities = ents.FindInSphere(pos, 50)

            for j = 1, #nearbyEntities do
                local ent = nearbyEntities[j]

                if ent ~= self and not foundEntities[ent] then
                    if self.AoOni_collectedentites[ent] then continue end
                    self.AoOni_collectedentites[ent] = true

                    foundEntities[ent] = true
                end
            end
        end


        for ent2, _ in pairs(foundEntities) do
            if (ent2:IsPlayer() or ent2:IsNextBot() or ent2:IsNPC()) and ent2:Health() >= 0.1 then
                if ent2 == ply then continue end
                if ent2:IsPlayer() and ent2:Team() == TEAM_SPECTATOR then continue end
                if bit.band(ent2:GetFlags(), FL_NOTARGET) ~= 0 then continue end

                if not ConsideredAsEnemy_basepills(ply, ent, ent2) then continue end

                if IsValid(ent2) and !IsValid(ent2:GetNWEntity("OM_ragdollentity")) then


                    Gentoi_dynamic_attacking({
                        ply = self,
                        target = ent2,
                        DamageNumb = self.Nickpills_pillarchase_aooni_brutestrength_smash_damage,
                        damagetype = DMG_VEHICLE,
                        CustomDamageSound = nil,
                        damagesound = true,
                        ShouldBlood = true,
                        flingremoveal = true,
                        ShouldBloodEffect = true
                    })

                    --[[
                    local last = CurTime() + 1
                    local plyvelocity = Vector(0,0,1)--(self.StartPosition-ent2:GetPos()):GetNormalized() * 400 + Vector(0,0,250)
                    local set = CurTime() + 0.1
                    local enemyragdoll = CreateRagdolLCharacter_pills_gent({
                        target = ent2,
                        host = ent,

                        shouldremove = function(createfakeragdoll)
                            print(1)
                            if not IsValid(createfakeragdoll) then return true end
                            print(2)
                            if not IsValid(ent2) then return true end
                            print(3)

                            if last <= CurTime() then return true end

                            return false
                        end,

                        shoulddocustomfunction = function(createfakeragdoll)
                            if not IsValid(createfakeragdoll) then return end
                            if not IsValid(ent2) then return end
                            if set <= CurTime() then return end

                            for i = 0, createfakeragdoll:GetPhysicsObjectCount() - 1 do
                                local phys = createfakeragdoll:GetPhysicsObjectNum(i)

                                if IsValid(phys) then
                                    phys:SetVelocity(plyvelocity)
                                end
                            end
                        end
                    })
                    ]]




                    local last = CurTime() + 1.5
                    local plyvelocity = (self.StartPosition-ent2:GetPos()):GetNormalized() * 600 + Vector(0,0,125)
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


        self:NextThink(CurTime() + 0.01)

        return true
    end

else

    ENT.AoOni_Path = nil

    net.Receive("AoOni_SetPath", function()
        local ent = net.ReadEntity()
        local count = net.ReadUInt(32)
        local pos = net.ReadVector()

        if not IsValid(ent) then return end

        ent.AoOni_Path = ent.AoOni_Path or {}

        ent.AoOni_Path[count] = pos
    end)



function ENT:Draw()
    if self.AoOni_Path then
        self.AoOni_ParticleSegments = self.AoOni_ParticleSegments or 0

        for i = self.AoOni_ParticleSegments + 1, #self.AoOni_Path - 1 do
            local pos1 = self.AoOni_Path[i]
            local pos2 = self.AoOni_Path[i + 1]

            local SegmentOrigin = (pos1 + pos2) * 0.5
            local SegmentLength = pos1:Distance(pos2)
            local SegmentDirection = (pos2 - pos1):GetNormalized()

            local Right = SegmentDirection:Cross(Vector(0, 0, 1)):GetNormalized()
            local Forward = Right:Cross(SegmentDirection):GetNormalized()

            local emitter = ParticleEmitter(SegmentOrigin)

            for i = 0, 20 do
                local factor = i / 20
                local particlePos = LerpVector(factor, pos1, pos2)

                for i = 1, 5 do
                    local SideOffset = math.Rand(-45, 45)
                    local HeightOffset = math.Rand(-12, 12)

                    local Offset = Right * SideOffset + Forward * HeightOffset

                    local particle = emitter:Add(
                        "effects/fleck_cement1",
                        particlePos + Offset
                    )

                    if particle then
                        particle:SetVelocity(VectorRand() * 5)
                        particle:SetDieTime(5)
                        particle:SetStartAlpha(255)
                        particle:SetEndAlpha(0)
                        particle:SetStartSize(math.Rand(8, 18))
                        particle:SetEndSize(math.Rand(8, 18))
                        particle:SetRoll(math.Rand(0, 360))
                        particle:SetColor(120, 90, 65)
                        particle:SetGravity(Vector(0, 0, -400))
                        particle:SetCollide(true)
                    end
                end
            end

            emitter:Finish()
        end

        self.AoOni_ParticleSegments = math.max(
            self.AoOni_ParticleSegments,
            #self.AoOni_Path - 1
        )
    end
end




end
