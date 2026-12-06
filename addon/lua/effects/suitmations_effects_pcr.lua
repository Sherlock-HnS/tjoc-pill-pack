local EFFECT = {}

function EFFECT:Init(data)

    self.Entity = data:GetEntity()

    self.Duration = data:GetScale()
    self.StartTime = CurTime()

    self.NextParticle = 0

    self:SetRenderBounds(Vector(-200, -200, -200), Vector(200, 200, 200))

    self.FireEmitter = ParticleEmitter(self:GetPos())

end

function EFFECT:Think()

    if not IsValid(self.Entity) then return false end

    return CurTime() < self.StartTime + self.Duration

end

function EFFECT:Render()

    if not IsValid(self.Entity) then return end
    if CurTime() >= self.StartTime + self.Duration then return end

    local ent = self.Entity

    local headBone = ent:LookupBone("Head")
    local jawBone = ent:LookupBone("Jaw")

    local headPos = headBone and ent:GetBonePosition(headBone)
    local jawPos = jawBone and ent:GetBonePosition(jawBone)

    if not headPos or not jawPos then return end

    local firePos = (headPos + jawPos) * 0.5

    local cameraAttachment = ent:LookupAttachment("camera")
    local cameraPos

    if cameraAttachment and cameraAttachment > 0 then

        local attachment = ent:GetAttachment(cameraAttachment)

        if attachment then
            cameraPos = attachment.Pos
        end

    end

    if not cameraPos then return end

    local direction = (cameraPos - firePos):GetNormalized()

    if self.NextParticle <= CurTime() then

        self.NextParticle = CurTime() + 0.008

        for i = 1, 3 do

            local particle = self.FireEmitter:Add(
                "sprites/light_glow02_add",
                firePos + VectorRand() * 8*0.5
            )

            if particle then

                local particleDirection = (
                    direction * math.Rand(1, 1.5) +
                    VectorRand() * 0.45
                ):GetNormalized()

                particle:SetVelocity(particleDirection * math.Rand(130, 220))
                particle:SetDieTime(math.Rand(1, 2))
                particle:SetStartAlpha(255)
                particle:SetEndAlpha(0)
                particle:SetStartSize(math.Rand(20, 38))
                particle:SetEndSize(math.Rand(35, 65))
                particle:SetRoll(math.Rand(0, 360))
                particle:SetRollDelta(math.Rand(-4, 4))
                particle:SetColor(255, 255, 255)
                particle:SetAirResistance(15)
                particle:SetGravity(Vector(0, 0, 15))
                particle:SetCollide(false)

            end

        end

        for i = 1, 2 do

            local particle = self.FireEmitter:Add(
                "particle/particle_smokegrenade",
                firePos + VectorRand() * 10
            )

            if particle then

                local particleDirection = (
                    direction * math.Rand(1, 1.5) +
                    VectorRand() * 0.55*0.5
                ):GetNormalized()

                particle:SetVelocity(particleDirection * math.Rand(100, 180))
                particle:SetDieTime(math.Rand(2, 3.5))
                particle:SetStartAlpha(math.Rand(180, 220))
                particle:SetEndAlpha(0)
                particle:SetStartSize(math.Rand(25, 40))
                particle:SetEndSize(math.Rand(80, 130))
                particle:SetRoll(math.Rand(0, 360))
                particle:SetRollDelta(math.Rand(-3, 3))
                particle:SetColor(255, 255, 255)
                particle:SetAirResistance(30)
                particle:SetGravity(Vector(0, 0, 8))
                particle:SetCollide(false)

            end

        end

        for i = 1, 5 do

            local particle = self.FireEmitter:Add(
                "sprites/light_glow02_add",
                firePos + VectorRand() * 12*0.5
            )

            if particle then

                local particleDirection = (
                    direction * math.Rand(1, 2) +
                    VectorRand() * 0.65
                ):GetNormalized()

                particle:SetVelocity(particleDirection * math.Rand(180, 320))
                particle:SetDieTime(math.Rand(0.5, 1))
                particle:SetStartAlpha(255)
                particle:SetEndAlpha(0)
                particle:SetStartSize(math.Rand(5, 10))
                particle:SetEndSize(0)
                particle:SetRoll(math.Rand(0, 360))
                particle:SetRollDelta(math.Rand(-8, 8))
                particle:SetColor(255, 255, 255)
                particle:SetAirResistance(10)
                particle:SetGravity(Vector(0, 0, 15))
                particle:SetCollide(false)

            end

        end

    end

end

function EFFECT:OnRemove()

    if self.FireEmitter then
        self.FireEmitter:Finish()
    end

end

effects.Register(EFFECT, "suitmations_killanim_effect")


















local EFFECT = {}

function EFFECT:Init(data)

    self.Entity = data:GetEntity()

    self.BoneNames = {
        "UpperNeck1",
        "UpperTorso",
        "MiddleTorso",
        "LowerTorso",
        "Tail1"
    }

    self.BoneNormals = {
        ["UpperNeck1"] = "down",
        ["UpperTorso"] = "down",
        ["MiddleTorso"] = "down",
        ["LowerTorso"] = "down",
        ["Tail1"] = "up"
    }

    self.ParticleSpacing = 8

    self.NextParticle = 0

    self.ActiveParticles = {}

    self.EffectActive = true
    self.HasBeenActive = false

    self.FireEmitter = ParticleEmitter(self:GetPos())

    self:SetRenderBounds(
        Vector(-20000, -20000, -20000),
        Vector(20000, 20000, 20000)
    )

end

function EFFECT:Think()

    if not IsValid(self.Entity) then return false end

    local ent = self.Entity

    local active = ent:GetNW2Float("suitmations_radiation_effect") > CurTime()

    if active then
        self.HasBeenActive = true
    else
        if self.HasBeenActive then
            self.EffectActive = false
        end
    end

    if not self.EffectActive and #self.ActiveParticles <= 0 then
        return false
    end

    return true

end

function EFFECT:AddRadiationParticle(material, pos, normal, speed, lifetime, startAlpha, startSize, endSize, airResistance)

    if not self.EffectActive then return end

    local particle = self.FireEmitter:Add(
        material,
        pos
    )

    if particle then

        local velocity = normal * speed

        particle:SetVelocity(Vector(0, 0, 0))
        particle:SetDieTime(lifetime)
        particle:SetStartAlpha(startAlpha)
        particle:SetEndAlpha(0)
        particle:SetStartSize(startSize)
        particle:SetEndSize(endSize)
        particle:SetColor(255, 255, 255)
        particle:SetAirResistance(airResistance)
        particle:SetGravity(Vector(0, 0, 0))

        self.ActiveParticles[#self.ActiveParticles + 1] = {
            particle = particle,
            localPos = self.Entity:WorldToLocal(pos),
            startPos = pos,
            velocity = velocity,
            startTime = CurTime(),
            lifetime = lifetime
        }

    end

end

function EFFECT:Render()

    if not IsValid(self.Entity) then return end

    local ent = self.Entity

    for i = #self.ActiveParticles, 1, -1 do

        local v = self.ActiveParticles[i]

        local elapsed = CurTime() - v.startTime
        local fraction = math.Clamp(elapsed / v.lifetime, 0, 1)

        if fraction >= 1 then

            table.remove(self.ActiveParticles, i)

        else

            local followPosition = ent:LocalToWorld(v.localPos)

            local freePosition = v.startPos + v.velocity * elapsed
                + Vector(0, 0, 2.5 * elapsed * elapsed)

            local followFactor = math.Clamp((fraction - 0.7) / 0.3, 0, 1)

            local position = LerpVector(
                followFactor,
                followPosition,
                freePosition
            )

            v.particle:SetPos(position)

        end

    end

    if not self.EffectActive then return end

    if self.NextParticle > CurTime() then return end
    self.NextParticle = CurTime() + 0.008

    local BonePositions = {}

    for i = 1, #self.BoneNames do

        local boneName = self.BoneNames[i]
        local bone = ent:LookupBone(boneName)

        if bone and self.BoneNormals[boneName] ~= "disable" then

            local boneMatrix = ent:GetBoneMatrix(bone)

            if boneMatrix then

                local bonePos = boneMatrix:GetTranslation()
                local boneAngle = boneMatrix:GetAngles()

                local normal = boneAngle:Up()

                if self.BoneNormals[boneName] == "right" then
                    normal = boneAngle:Right()
                elseif self.BoneNormals[boneName] == "left" then
                    normal = -boneAngle:Right()
                elseif self.BoneNormals[boneName] == "forward" then
                    normal = boneAngle:Forward()
                elseif self.BoneNormals[boneName] == "backwards" then
                    normal = -boneAngle:Forward()
                elseif self.BoneNormals[boneName] == "down" then
                    normal = -boneAngle:Up()
                end

                normal:Normalize()

                BonePositions[#BonePositions + 1] = {
                    pos = bonePos,
                    normal = normal
                }

            end

        end

    end

    for i = 1, #BonePositions - 1 do

        local current = BonePositions[i]
        local nextBone = BonePositions[i + 1]

        local distance = current.pos:Distance(nextBone.pos)
        local steps = math.max(1, math.ceil(distance / self.ParticleSpacing))

        for j = 0, steps - 1 do

            local fraction = j / steps

            local bonePos = LerpVector(
                fraction,
                current.pos,
                nextBone.pos
            )

            local normal = LerpVector(
                fraction,
                current.normal,
                nextBone.normal
            )

            normal:Normalize()

            self:AddRadiationParticle(
                "sprites/light_glow02_add",
                bonePos + VectorRand() * 5,
                normal,
                math.Rand(30, 80),
                math.Rand(0.5, 1.2),
                255,
                math.Rand(1, 3),
                math.Rand(2, 5),
                12
            )

            self:AddRadiationParticle(
                "particle/particle_smokegrenade",
                bonePos + VectorRand() * 5,
                normal,
                math.Rand(20, 60),
                math.Rand(0.8, 1.8),
                100,
                math.Rand(1, 3),
                math.Rand(3, 7),
                25
            )

        end

    end

    if #BonePositions > 0 then

        local bonePos = BonePositions[#BonePositions].pos
        local normal = BonePositions[#BonePositions].normal

        self:AddRadiationParticle(
            "sprites/light_glow02_add",
            bonePos + VectorRand() * 5,
            normal,
            math.Rand(30, 80),
            math.Rand(0.5, 1.2),
            255,
            math.Rand(1, 3),
            math.Rand(2, 5),
            12
        )

        self:AddRadiationParticle(
            "particle/particle_smokegrenade",
            bonePos + VectorRand() * 5,
            normal,
            math.Rand(20, 60),
            math.Rand(0.8, 1.8),
            100,
            math.Rand(1, 3),
            math.Rand(3, 7),
            25
        )

    end

end

function EFFECT:OnRemove()

    if self.FireEmitter then
        self.FireEmitter:Finish()
    end

    self.ActiveParticles = {}

end

effects.Register(EFFECT, "suitmations_radiation_effect")








local EFFECT = {}

local Shockwave_in = Material("icons/pillarchase/suitation_shockwave_in.png")
local Radiation_Glow = Material("sprites/light_glow02_add")
local Radiation_Core = Material("sprites/glow04_noz")

function EFFECT:Init(data)

    self:SetRenderBounds(
        Vector(-20000, -20000, -20000),
        Vector(20000, 20000, 20000)
    )

    self.Entity = data:GetEntity()
    self.Position = data:GetOrigin()

    self.Duration = 1.8
    self.FadeDuration = 1.2
    self.StartTime = CurTime()
    self.EndTime = self.StartTime + self.Duration

    self.ShrinkScale = 1

    self.SpawnRate = 0.35
    self.NextSpawn = CurTime()

    self.Shockwaves = {}

    self.BoneNames = {
        "UpperNeck1",
        "UpperTorso",
        "MiddleTorso",
        "LowerTorso",
        "Tail1"
    }

    self.BoneNormals = {
        ["UpperNeck1"] = "down",
        ["UpperTorso"] = "down",
        ["MiddleTorso"] = "down",
        ["LowerTorso"] = "down",
        ["Tail1"] = "up"
    }

    self.ParticleSpacing = 6
    self.NextParticle = 0

    self.ActiveParticles = {}

    self.FireEmitter = ParticleEmitter(self:GetPos())

    self.ShineSize = 0

end

function EFFECT:Think()

    if not IsValid(self.Entity) then return false end

    local ent = self.Entity

    self.Position = ent:LocalToWorld(ent:OBBCenter()) + Vector(0, 0, 80)

    if CurTime() >= self.EndTime + self.FadeDuration then
        return false
    end

    self.FadeProgress = math.Clamp(
        (CurTime() - self.EndTime) / self.FadeDuration,
        0,
        1
    )

    self.ShrinkScale = 1 - self.FadeProgress

    if CurTime() < self.EndTime and CurTime() >= self.NextSpawn then

        table.insert(self.Shockwaves, {
            StartTime = CurTime(),
            Duration = 0.8,
            Size = math.Rand(700, 1000)
        })

        self.NextSpawn = CurTime() + self.SpawnRate

    end

    return true

end

function EFFECT:AddRadiationParticle(material, pos, normal, speed, lifetime, startAlpha, startSize, endSize, airResistance)

    local particle = self.FireEmitter:Add(material, pos)

    if particle then

        local elapsed = CurTime() - self.StartTime
        local intensity = math.Clamp(elapsed / self.Duration, 0, 1)

        speed = speed * Lerp(intensity, 1, 8)
        startSize = startSize * Lerp(intensity, 1, 5)
        endSize = endSize * Lerp(intensity, 1, 6)

        local velocity = normal * speed
        velocity = velocity + VectorRand() * (intensity * 250)

        particle:SetVelocity(Vector(0, 0, 0))
        particle:SetDieTime(lifetime)
        particle:SetStartAlpha(startAlpha)
        particle:SetEndAlpha(0)
        particle:SetStartSize(startSize)
        particle:SetEndSize(endSize)
        particle:SetColor(255, 255, 255)
        particle:SetAirResistance(airResistance)
        particle:SetGravity(Vector(0, 0, 0))

        self.ActiveParticles[#self.ActiveParticles + 1] = {
            particle = particle,
            localPos = self.Entity:WorldToLocal(pos),
            startPos = pos,
            velocity = velocity,
            startTime = CurTime(),
            lifetime = lifetime
        }

    end

end

function EFFECT:Render()

    if not IsValid(self.Entity) then return end

    local ent = self.Entity

    local elapsed = CurTime() - self.StartTime
    local intensity = math.Clamp(elapsed / self.Duration, 0, 1)

    local shrink = self.ShrinkScale or 1

    self.Position = ent:LocalToWorld(ent:OBBCenter()) + Vector(0, 0, 80)

    for i = #self.ActiveParticles, 1, -1 do

        local v = self.ActiveParticles[i]

        local particleElapsed = CurTime() - v.startTime
        local fraction = math.Clamp(particleElapsed / v.lifetime, 0, 1)

        if fraction >= 1 then

            table.remove(self.ActiveParticles, i)

        else

            local followPosition = ent:LocalToWorld(v.localPos)

            local freePosition = v.startPos + v.velocity * particleElapsed
                + Vector(0, 0, 2.5 * particleElapsed * particleElapsed)

            local followFactor = math.Clamp((fraction - 0.7) / 0.3, 0, 1)

            local position = LerpVector(
                followFactor,
                followPosition,
                freePosition
            )

            position = self.Position + (position - self.Position) * shrink

            v.particle:SetPos(position)

        end

    end

    if CurTime() < self.EndTime and CurTime() >= self.NextParticle then

        self.NextParticle = CurTime() + 0.008

        local BonePositions = {}

        for i = 1, #self.BoneNames do

            local boneName = self.BoneNames[i]
            local bone = ent:LookupBone(boneName)

            if bone and self.BoneNormals[boneName] ~= "disable" then

                local boneMatrix = ent:GetBoneMatrix(bone)

                if boneMatrix then

                    local bonePos = boneMatrix:GetTranslation()
                    local boneAngle = boneMatrix:GetAngles()

                    local normal = boneAngle:Up()

                    if self.BoneNormals[boneName] == "right" then
                        normal = boneAngle:Right()
                    elseif self.BoneNormals[boneName] == "left" then
                        normal = -boneAngle:Right()
                    elseif self.BoneNormals[boneName] == "forward" then
                        normal = boneAngle:Forward()
                    elseif self.BoneNormals[boneName] == "backwards" then
                        normal = -boneAngle:Forward()
                    elseif self.BoneNormals[boneName] == "down" then
                        normal = -boneAngle:Up()
                    end

                    normal:Normalize()

                    BonePositions[#BonePositions + 1] = {
                        pos = bonePos,
                        normal = normal
                    }

                end

            end

        end

        for i = 1, #BonePositions - 1 do

            local current = BonePositions[i]
            local nextBone = BonePositions[i + 1]

            local distance = current.pos:Distance(nextBone.pos)
            local steps = math.max(1, math.ceil(distance / self.ParticleSpacing))

            for j = 0, steps - 1 do

                local fraction = j / steps

                local bonePos = LerpVector(fraction, current.pos, nextBone.pos)

                local normal = LerpVector(fraction, current.normal, nextBone.normal)
                normal:Normalize()

                self:AddRadiationParticle(
                    "sprites/light_glow02_add",
                    bonePos + VectorRand() * 5,
                    normal,
                    math.Rand(50, 120),
                    math.Rand(0.6, 1.2),
                    255,
                    math.Rand(2, 5),
                    math.Rand(5, 12),
                    5
                )

                self:AddRadiationParticle(
                    "particle/particle_smokegrenade",
                    bonePos + VectorRand() * 5,
                    normal,
                    math.Rand(40, 100),
                    math.Rand(0.8, 1.5),
                    180,
                    math.Rand(2, 5),
                    math.Rand(6, 14),
                    10
                )

            end

        end

        if #BonePositions > 0 then

            local bonePos = BonePositions[#BonePositions].pos
            local normal = BonePositions[#BonePositions].normal

            self:AddRadiationParticle(
                "sprites/light_glow02_add",
                bonePos + VectorRand() * 5,
                normal,
                math.Rand(50, 120),
                math.Rand(0.6, 1.2),
                255,
                math.Rand(2, 5),
                math.Rand(5, 12),
                5
            )

        end

    end

    for i = #self.Shockwaves, 1, -1 do

        local shockwave = self.Shockwaves[i]

        local progress = math.Clamp(
            (CurTime() - shockwave.StartTime) / shockwave.Duration,
            0,
            1
        )

        if progress >= 1 then
            table.remove(self.Shockwaves, i)
        else

            local size = Lerp(progress, shockwave.Size, 0) * shrink
            local alpha = 255 * (1 - progress)

            render.SetMaterial(Shockwave_in)

            render.DrawSprite(
                self.Position,
                size,
                size,
                Color(255, 255, 255, alpha)
            )

        end

    end

    local shinePulse = 0.8 + math.sin(CurTime() * 12) * 0.2

    self.ShineSize = Lerp(
        FrameTime() * 8,
        self.ShineSize,
        Lerp(intensity, 100, 450) * shinePulse
    )

    local finalShineSize = self.ShineSize * shrink

    render.SetMaterial(Radiation_Glow)

    render.DrawSprite(
        self.Position,
        finalShineSize * 2,
        finalShineSize * 2,
        Color(255, 255, 255, 180)
    )

    render.SetMaterial(Radiation_Core)

    render.DrawSprite(
        self.Position,
        finalShineSize,
        finalShineSize,
        Color(255, 255, 255, 255)
    )

end

function EFFECT:OnRemove()

    if self.FireEmitter then
        self.FireEmitter:Finish()
    end

    self.ActiveParticles = {}
    self.Shockwaves = {}

end

effects.Register(EFFECT, "suitmations_radiation_burst_charge")














local EFFECT = {}

local Electricity_Glow = Material("sprites/light_glow02_add")

function EFFECT:Init(data)

    self:SetRenderBounds(
        Vector(-20000, -20000, -20000),
        Vector(20000, 20000, 20000)
    )

    self.Entity = data:GetEntity()
    self.Position = data:GetOrigin()

    self.StartTime = CurTime()
    self.Duration = 1.6

    self.FadeInDuration = 0.15
    self.FadeOutDuration = 1.6

    self.EndTime = self.StartTime + self.Duration

    self.Electricity = {}
    self.NextElectricity = 0

    self.Shockwaves = {}
    self.NextShockwave = 0
    self.ShockwaveCount = 0

end

function EFFECT:Think()

    if not IsValid(self.Entity) then return false end

    self.Position = self.Entity:LocalToWorld(self.Entity:OBBCenter()) + Vector(0, 0, 80)

    if CurTime() >= self.EndTime then
        return false
    end

    if CurTime() >= self.NextElectricity then

        self.NextElectricity = CurTime() + math.Rand(0.008, 0.035)

        self:AddElectricity()

    end

    if CurTime() >= self.NextShockwave and self.ShockwaveCount < 8 then

        self.NextShockwave = CurTime() + math.Rand(0.08, 0.24)

        self:AddShockwave()

    end

    return true

end

function EFFECT:AddElectricity()

    local positions = {}
    local branches = {}

    local directions = {}

    local amount = math.random(16, 28)

    for i = 1, amount do

        local direction = VectorRand()
        direction:Normalize()

        directions[#directions + 1] = direction

    end

    for i = 1, #directions do

        local direction = directions[i]

        local distance = math.Rand(250, 1400)

        local segments = math.random(7, 20)

        local previousPos = self.Position

        for j = 1, segments do

            local progress = j / segments

            local nextPos = self.Position + direction * (distance * progress)

            nextPos = nextPos + VectorRand() * math.Rand(35, 160)

            if j == segments then
                nextPos = self.Position + direction * distance + VectorRand() * 30
            end

            table.insert(positions, {
                startPos = previousPos,
                endPos = nextPos,
                startLocalPos = self.Entity:WorldToLocal(previousPos),
                endLocalPos = self.Entity:WorldToLocal(nextPos),
                width = math.Rand(0.6, 3.5)
            })

            if j > 1 and j < segments and math.random(1, 2) == 1 then

                local branchDirection = VectorRand()
                branchDirection:Normalize()

                local branchDistance = math.Rand(40, 300)

                local branchMiddle = nextPos + branchDirection * branchDistance * 0.5
                branchMiddle = branchMiddle + VectorRand() * 60

                local branchEnd = nextPos + branchDirection * branchDistance

                table.insert(branches, {
                    startPos = nextPos,
                    middlePos = branchMiddle,
                    endPos = branchEnd,

                    startLocalPos = self.Entity:WorldToLocal(nextPos),
                    middleLocalPos = self.Entity:WorldToLocal(branchMiddle),
                    endLocalPos = self.Entity:WorldToLocal(branchEnd),

                    width = math.Rand(0.4, 2)
                })

                if math.random(1, 3) == 1 then

                    local extraDirection = VectorRand()
                    extraDirection:Normalize()

                    local extraEnd = branchEnd + extraDirection * math.Rand(40, 180)

                    table.insert(branches, {
                        startPos = branchEnd,
                        endPos = extraEnd,

                        startLocalPos = self.Entity:WorldToLocal(branchEnd),
                        endLocalPos = self.Entity:WorldToLocal(extraEnd),

                        width = math.Rand(0.3, 1.2)
                    })

                end

            end

            previousPos = nextPos

        end

    end

    for i = 1, #positions do

        if math.random(1, 2) == 1 then

            local bolt = positions[i]

            if not bolt or not isvector(bolt.endPos) then continue end

            local nearest = nil
            local nearestDistance = math.Rand(100, 300)

            for j = 1, #positions do

                if i == j then continue end

                local other = positions[j]

                if not other or not isvector(other.endPos) then continue end

                local distance = bolt.endPos:Distance(other.endPos)

                if distance < nearestDistance then

                    nearestDistance = distance
                    nearest = other

                end

            end

            if nearest then

                local middlePos = bolt.endPos + VectorRand() * math.Rand(20, 100)

                table.insert(branches, {
                    startPos = bolt.endPos,
                    middlePos = middlePos,
                    endPos = nearest.endPos,

                    startLocalPos = self.Entity:WorldToLocal(bolt.endPos),
                    middleLocalPos = self.Entity:WorldToLocal(middlePos),
                    endLocalPos = self.Entity:WorldToLocal(nearest.endPos),

                    width = math.Rand(0.4, 1.8)
                })

            end

        end

    end

    table.insert(self.Electricity, {
        positions = positions,
        branches = branches,
        startTime = CurTime(),
        lifetime = math.Rand(0.035, 0.14),
        width = math.Rand(1, 3)
    })

end

function EFFECT:AddShockwave()

    local particles = {}

    local amount = math.random(70, 140)

    for i = 1, amount do

        local direction = VectorRand()
        direction:Normalize()

        local velocity = direction * math.Rand(250, 1500)

        local particlePosition = self.Position + VectorRand() * math.Rand(0, 30)

        table.insert(particles, {
            position = particlePosition,
            localPos = self.Entity:WorldToLocal(particlePosition),
            velocity = velocity,
            acceleration = VectorRand() * math.Rand(100, 500),
            size = math.Rand(2, 15),
            startTime = CurTime(),
            lifetime = math.Rand(0.2, 0.9),
            wobble = math.Rand(15, 100),
            wobbleSpeed = math.Rand(5, 20),
            seed = math.Rand(0, 100)
        })

    end

    table.insert(self.Shockwaves, {
        particles = particles,
        startTime = CurTime()
    })

    self.ShockwaveCount = self.ShockwaveCount + 1

end

function EFFECT:Render()

    if not IsValid(self.Entity) then return end

    local ent = self.Entity

    self.Position = ent:LocalToWorld(ent:OBBCenter()) + Vector(0, 0, 80)

    local elapsed = CurTime() - self.StartTime
    local remaining = self.EndTime - CurTime()

    local fadeIn = math.Clamp(elapsed / self.FadeInDuration, 0, 1)
    local fadeOut = math.Clamp(remaining / self.FadeOutDuration, 0, 1)

    local fade = math.min(fadeIn, fadeOut)
    local shrink = Lerp(1 - fadeOut, 1, 0.05)

    local shrinkProgress = 1 - shrink

    render.SetMaterial(Electricity_Glow)

    local shineFlicker = math.Rand(0.85, 1.15)
    local shineSize = 900 * shrink * shineFlicker
    local shineAlpha = 255 * fade

    render.DrawSprite(
        self.Position,
        shineSize,
        shineSize,
        Color(255, 255, 255, shineAlpha * 0.45)
    )

    render.DrawSprite(
        self.Position,
        shineSize * 0.55,
        shineSize * 0.55,
        Color(255, 255, 255, shineAlpha)
    )

    for i = 1, 32 do

        local angle = math.rad((i / 32) * 360 + math.Rand(-4, 4))

        local direction = Vector(
            math.cos(angle),
            math.sin(angle),
            math.Rand(-0.15, 0.15)
        )

        local rayLength = math.Rand(350, 1100) * shrink
        local rayWidth = math.Rand(3, 12) * shrink

        local startPos = self.Position + direction * math.Rand(10, 60) * shrink
        local endPos = self.Position + direction * rayLength

        render.DrawBeam(
            startPos,
            endPos,
            rayWidth * 3,
            0,
            1,
            Color(255, 255, 255, shineAlpha * 0.2)
        )

        render.DrawBeam(
            startPos,
            endPos,
            rayWidth,
            0,
            1,
            Color(255, 255, 255, shineAlpha * 0.7)
        )

    end

    for i = #self.Shockwaves, 1, -1 do

        local burst = self.Shockwaves[i]
        local alive = false

        for j = #burst.particles, 1, -1 do

            local particle = burst.particles[j]

            local progress = (CurTime() - particle.startTime) / particle.lifetime

            if progress >= 1 then

                table.remove(burst.particles, j)

            else

                alive = true

                local time = CurTime() - particle.startTime

                local wobble = Vector(
                    math.sin(time * particle.wobbleSpeed + particle.seed),
                    math.cos(time * particle.wobbleSpeed * 1.3 + particle.seed),
                    math.sin(time * particle.wobbleSpeed * 0.8 + particle.seed * 2)
                ) * particle.wobble

                local followPosition = ent:LocalToWorld(particle.localPos)

                local freePosition = particle.position
                    + particle.velocity * time
                    + particle.acceleration * (time * time * 0.5)
                    + wobble * progress

                local position = LerpVector(
                    shrinkProgress,
                    freePosition,
                    followPosition
                )

                local alpha = 255 * (1 - progress) * fade
                local size = particle.size * (1 - progress) * shrink

                local flicker = math.Rand(0.5, 1.5)

                render.DrawSprite(
                    position,
                    size * 4 * flicker,
                    size * 4 * flicker,
                    Color(255, 255, 255, alpha * 0.2)
                )

                render.DrawSprite(
                    position,
                    size * flicker,
                    size * flicker,
                    Color(255, 255, 255, alpha)
                )

            end

        end

        if not alive then
            table.remove(self.Shockwaves, i)
        end

    end

    for i = #self.Electricity, 1, -1 do

        local bolt = self.Electricity[i]

        local progress = (CurTime() - bolt.startTime) / bolt.lifetime

        if progress >= 1 then

            table.remove(self.Electricity, i)

        else

            local alpha = 255 * (1 - progress) * fade
            local flicker = math.Rand(0.35, 1.5)

            for j = 1, #bolt.positions do

                local segment = bolt.positions[j]

                local followStart = ent:LocalToWorld(segment.startLocalPos)
                local followEnd = ent:LocalToWorld(segment.endLocalPos)

                local startPos = LerpVector(
                    shrinkProgress,
                    segment.startPos,
                    followStart
                )

                local endPos = LerpVector(
                    shrinkProgress,
                    segment.endPos,
                    followEnd
                )

                local width = (segment.width or bolt.width) * shrink

                render.DrawBeam(
                    startPos,
                    endPos,
                    width * 5,
                    0,
                    1,
                    Color(255, 255, 255, alpha * 0.2 * flicker)
                )

                render.DrawBeam(
                    startPos,
                    endPos,
                    width,
                    0,
                    1,
                    Color(255, 255, 255, alpha * flicker)
                )

            end

            for j = 1, #bolt.branches do

                local branch = bolt.branches[j]

                local followStart = ent:LocalToWorld(branch.startLocalPos)
                local followEnd = ent:LocalToWorld(branch.endLocalPos)

                local startPos = LerpVector(
                    shrinkProgress,
                    branch.startPos,
                    followStart
                )

                local endPos = LerpVector(
                    shrinkProgress,
                    branch.endPos,
                    followEnd
                )

                local width = branch.width * shrink

                if branch.middlePos then

                    local followMiddle = ent:LocalToWorld(branch.middleLocalPos)

                    local middlePos = LerpVector(
                        shrinkProgress,
                        branch.middlePos,
                        followMiddle
                    )

                    render.DrawBeam(
                        startPos,
                        middlePos,
                        width * 4,
                        0,
                        1,
                        Color(255, 255, 255, alpha * 0.2 * flicker)
                    )

                    render.DrawBeam(
                        middlePos,
                        endPos,
                        width * 4,
                        0,
                        1,
                        Color(255, 255, 255, alpha * 0.2 * flicker)
                    )

                    render.DrawBeam(
                        startPos,
                        middlePos,
                        width,
                        0,
                        1,
                        Color(255, 255, 255, alpha * flicker)
                    )

                    render.DrawBeam(
                        middlePos,
                        endPos,
                        width,
                        0,
                        1,
                        Color(255, 255, 255, alpha * flicker)
                    )

                else

                    render.DrawBeam(
                        startPos,
                        endPos,
                        width * 4,
                        0,
                        1,
                        Color(255, 255, 255, alpha * 0.2 * flicker)
                    )

                    render.DrawBeam(
                        startPos,
                        endPos,
                        width,
                        0,
                        1,
                        Color(255, 255, 255, alpha * flicker)
                    )

                end

            end

            local flashSize = math.Rand(130, 280) * fade * flicker * shrink

            render.DrawSprite(
                self.Position,
                flashSize,
                flashSize,
                Color(255, 255, 255, alpha)
            )

        end

    end

end

function EFFECT:OnRemove()

    self.Electricity = {}
    self.Shockwaves = {}

end

effects.Register(EFFECT, "suitmations_radiation_burst_release")