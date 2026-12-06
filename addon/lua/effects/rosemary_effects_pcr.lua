local EFFECT = {}

local GlowMaterial = Material("sprites/light_glow02_add")

function EFFECT:Init(data)

    self.Entity = data:GetEntity()

    self:SetRenderBounds(
        Vector(-1500, -1500, -1500),
        Vector(1500, 1500, 1500)
    )

    self.Emitter = ParticleEmitter(self:GetPos())

    self.NextParticle = 0

end

function EFFECT:Think()

    if not IsValid(self.Entity) then
        if self.Emitter then
            self.Emitter:Finish()
        end

        return false
    end

    local pos = self.Entity:GetPos()

    self:SetPos(pos)

    if self.Emitter then

        self.Emitter:SetPos(pos)

        if CurTime() >= self.NextParticle then

            self.NextParticle = CurTime() + 0.0025


            for i = 1, 5 do

                local particle = self.Emitter:Add(
                    "sprites/light_glow02_add",
                    pos + VectorRand() * math.Rand(0, 6)
                )

                if particle then

                    particle:SetVelocity(VectorRand() * math.Rand(15, 75))
                    particle:SetDieTime(math.Rand(0.35, 0.8)*0.25)

                    particle:SetStartAlpha(255)
                    particle:SetEndAlpha(0)

                    particle:SetStartSize(math.Rand(35, 55))
                    particle:SetEndSize(0)

                    particle:SetColor(255, 0, 0)

                    particle:SetAirResistance(100)
                    particle:SetGravity(Vector(0, 0, 0))

                end

            end

            for i = 1, 4 do

                local particle = self.Emitter:Add(
                    "sprites/light_glow02_add",
                    pos + VectorRand() * math.Rand(0, 5)
                )

                if particle then

                    particle:SetVelocity(VectorRand() * math.Rand(10, 45))
                    particle:SetDieTime(math.Rand(0.25, 0.6)*0.25)

                    particle:SetStartAlpha(255)
                    particle:SetEndAlpha(0)

                    particle:SetStartSize(math.Rand(22, 35))
                    particle:SetEndSize(0)

                    particle:SetColor(255, 35, 170)

                    particle:SetAirResistance(120)
                    particle:SetGravity(Vector(0, 0, 0))

                end

            end

            local particle = self.Emitter:Add(
                "sprites/light_glow02_add",
                pos
            )

            if particle then

                particle:SetVelocity(VectorRand() * 8)
                particle:SetDieTime(0.2*0.25)

                particle:SetStartAlpha(255)
                particle:SetEndAlpha(255)

                particle:SetStartSize(20)
                particle:SetEndSize(12)

                particle:SetColor(255, 255, 255)

                particle:SetAirResistance(100)
                particle:SetGravity(Vector(0, 0, 0))

            end


        end

    end

    return true

end

function EFFECT:Render()

end

function EFFECT:OnRemove()

    if self.Emitter then
        self.Emitter:Finish()
    end

end

effects.Register(EFFECT, "rosemary_outofbody_orb_effect")







local EFFECT = {}

function EFFECT:Init(data)

    self.Entity = data:GetEntity()

    self:SetRenderBounds(
        Vector(-1500, -1500, -1500),
        Vector(1500, 1500, 1500)
    )

    self.Emitters = {}

    self.NextParticle = CurTime()
    self.NextSmallParticle = CurTime()
    self.NextDarkParticle = CurTime()

end

function EFFECT:Think()

    if not IsValid(self.Entity) then
        return false
    end

    if self.Entity:GetNW2Bool("rosemary_essence_ability_staminadrain") then else return false end

    self:SetPos(self.Entity:GetPos())

    return true

end

function EFFECT:Render()

    if not IsValid(self.Entity) then return end

    local ent = self.Entity

    local boneCount = ent:GetBoneCount()

    if not boneCount or boneCount <= 0 then return end

    if not self.Emitter then
        self.Emitter = ParticleEmitter(ent:GetPos())
    end

    if not self.Emitter then return end

    local now = CurTime()

    if now >= self.NextParticle then

        self.NextParticle = now + 0.00025

        for i = 0, boneCount - 1 do

            local startMatrix = ent:GetBoneMatrix(i)

            if not startMatrix then continue end

            local startPos = startMatrix:GetTranslation()

            for child = 0, boneCount - 1 do

                if ent:GetBoneParent(child) ~= i then continue end

                local endMatrix = ent:GetBoneMatrix(child)

                if not endMatrix then continue end

                local endPos = endMatrix:GetTranslation()

                local distance = startPos:Distance(endPos)

                local particleCount = math.max(1, math.floor(distance / 8))

                for j = 0, particleCount do

                    local fraction = j / particleCount
                    local pos = LerpVector(fraction, startPos, endPos)

                    local particle = self.Emitter:Add(
                        "particle/smokesprites_000" .. math.random(1, 9),
                        pos
                    )

                    if particle then

                        particle:SetVelocity(VectorRand() * 8 + Vector(0, 0, 5))
                        particle:SetDieTime(math.Rand(0.5, 1.5) * 0.15)
                        particle:SetStartAlpha(math.Rand(80, 130))
                        particle:SetEndAlpha(0)
                        particle:SetStartSize(math.Rand(3, 7))
                        particle:SetEndSize(math.Rand(12, 22))
                        particle:SetRoll(math.Rand(0, 360))
                        particle:SetRollDelta(math.Rand(-0.5, 0.5))

                        local colorVariation = math.random(0, 25)

                        particle:SetColor(
                            85 + colorVariation,
                            48 + colorVariation * 0.65,
                            25 + colorVariation * 0.35
                        )

                        particle:SetAirResistance(80)
                        particle:SetGravity(Vector(0, 0, 5))

                    end

                end

            end

        end

    end

    if now >= self.NextSmallParticle then

        self.NextSmallParticle = now + 0.00025

        for i = 0, boneCount - 1 do

            local startMatrix = ent:GetBoneMatrix(i)

            if not startMatrix then continue end

            local startPos = startMatrix:GetTranslation()

            for child = 0, boneCount - 1 do

                if ent:GetBoneParent(child) ~= i then continue end

                local endMatrix = ent:GetBoneMatrix(child)

                if not endMatrix then continue end

                local endPos = endMatrix:GetTranslation()

                local fraction = math.Rand(0, 1)
                local pos = LerpVector(fraction, startPos, endPos)

                pos = pos + VectorRand() * 4

                local particle = self.Emitter:Add(
                    "particle/smokesprites_000" .. math.random(1, 9),
                    pos
                )

                if particle then

                    particle:SetVelocity(VectorRand() * 14 + Vector(0, 0, 8))
                    particle:SetDieTime(math.Rand(0.3, 0.8))
                    particle:SetStartAlpha(math.Rand(100, 160))
                    particle:SetEndAlpha(0)
                    particle:SetStartSize(math.Rand(1, 3))
                    particle:SetEndSize(math.Rand(4, 9))
                    particle:SetRoll(math.Rand(0, 360))
                    particle:SetRollDelta(math.Rand(-1, 1))

                    local darkness = math.random(0, 100) / 100

                    particle:SetColor(
                        85 * (1 - darkness),
                        48 * (1 - darkness),
                        25 * (1 - darkness)
                    )

                    particle:SetAirResistance(60)
                    particle:SetGravity(Vector(0, 0, 10))

                end

            end

        end

    end

    if now >= self.NextDarkParticle then

        self.NextDarkParticle = now + 0.01

        for i = 0, boneCount - 1 do

            local boneMatrix = ent:GetBoneMatrix(i)

            if not boneMatrix then continue end

            local bonePos = boneMatrix:GetTranslation()

            local direction = VectorRand()
            direction.z = math.Rand(-0.5, 1)
            direction:Normalize()

            local spawnDistance = math.Rand(12, 35)

            local pos = bonePos + direction * spawnDistance

            local particle = self.Emitter:Add(
                "particle/smokesprites_000" .. math.random(1, 9),
                pos
            )

            if particle then

                particle:SetVelocity(
                    direction * math.Rand(15, 35) +
                    VectorRand() * 10 +
                    Vector(0, 0, math.Rand(5, 15))
                )

                particle:SetDieTime(math.Rand(0.6, 1.4))
                particle:SetStartAlpha(math.Rand(100, 170)*0.2)
                particle:SetEndAlpha(0)
                particle:SetStartSize(math.Rand(5, 12))
                particle:SetEndSize(math.Rand(18, 35))
                particle:SetRoll(math.Rand(0, 360))
                particle:SetRollDelta(math.Rand(-0.8, 0.8))

                local darkness = math.Rand(0.65, 1)

                particle:SetColor(
                    85 * (1 - darkness),
                    48 * (1 - darkness),
                    25 * (1 - darkness)
                )

                particle:SetAirResistance(45)
                particle:SetGravity(Vector(0, 0, 3))

            end

        end

    end

end

function EFFECT:Finish()

    if self.Emitter then
        self.Emitter:Finish()
        self.Emitter = nil
    end

end

effects.Register(EFFECT, "rosemary_demonicessence_effect")






local EFFECT = {}

local SmokeMaterials = {
    "particle/smokesprites_0001",
    "particle/smokesprites_0002",
    "particle/smokesprites_0003",
    "particle/smokesprites_0004",
    "particle/smokesprites_0005",
    "particle/smokesprites_0006",
    "particle/smokesprites_0007",
    "particle/smokesprites_0008",
    "particle/smokesprites_0009"
}

local GravitySmall = Vector(0, 0, 10)
local GravityNormal = Vector(0, 0, 5)
local GravityDark = Vector(0, 0, 3)

function EFFECT:Init(data)

    self.Entity = data:GetEntity()
    self.Position = data:GetOrigin()

    if IsValid(self.Entity) then
        self.Position = self.Entity:WorldSpaceCenter()
    end

    self:SetPos(self.Position)

    self:SetRenderBounds(
        Vector(-600, -600, -600),
        Vector(600, 600, 600)
    )

    self.Emitter = ParticleEmitter(self.Position)

    self.NextParticle = CurTime()
    self.NextSmallParticle = CurTime()
    self.NextDarkParticle = CurTime()

end

function EFFECT:Think()

    if not IsValid(self.Entity) then
        self:Finish()
        return false
    end

    local now = CurTime()

    local endTime = self.Entity:GetNW2Float("rosemary_wilting_vfx", 0)

    if endTime <= now then
        self:Finish()
        return false
    end

    self.Position = self.Entity:WorldSpaceCenter()

    self:SetPos(self.Position)

    if self.Emitter then
        self.Emitter:SetPos(self.Position)
    end

    local pos = self.Position

    if not self.Emitter then return true end

    if now >= self.NextParticle then

        self.NextParticle = now + 0.025

        for i = 1, 3 do

            local particle = self.Emitter:Add(
                SmokeMaterials[math.random(1, 9)],
                pos + VectorRand() * math.Rand(0, 8)
            )

            if particle then

                particle:SetVelocity(
                    VectorRand() * 8 + Vector(0, 0, 5)
                )

                particle:SetDieTime(math.Rand(0.5, 1.5) * 0.15)

                particle:SetStartAlpha(math.Rand(80, 130) * 0.5)
                particle:SetEndAlpha(0)

                particle:SetStartSize(math.Rand(3, 7))
                particle:SetEndSize(math.Rand(12, 22))

                particle:SetRoll(math.Rand(0, 360))
                particle:SetRollDelta(math.Rand(-0.5, 0.5))

                local colorVariation = math.random(0, 25)

                particle:SetColor(
                    85 + colorVariation,
                    48 + colorVariation * 0.65,
                    25 + colorVariation * 0.35
                )

                particle:SetAirResistance(80)
                particle:SetGravity(GravityNormal)

            end

        end

    end

    if now >= self.NextSmallParticle then

        self.NextSmallParticle = now + 0.035

        for i = 1, 2 do

            local particle = self.Emitter:Add(
                SmokeMaterials[math.random(1, 9)],
                pos + VectorRand() * 5
            )

            if particle then

                particle:SetVelocity(
                    VectorRand() * 14 + Vector(0, 0, 8)
                )

                particle:SetDieTime(math.Rand(0.3, 0.8))

                particle:SetStartAlpha(math.Rand(100, 160) * 0.5)
                particle:SetEndAlpha(0)

                particle:SetStartSize(math.Rand(1, 3))
                particle:SetEndSize(math.Rand(4, 9))

                particle:SetRoll(math.Rand(0, 360))
                particle:SetRollDelta(math.Rand(-1, 1))

                local darkness = math.Rand(0, 1)

                particle:SetColor(
                    85 * (1 - darkness),
                    48 * (1 - darkness),
                    25 * (1 - darkness)
                )

                particle:SetAirResistance(60)
                particle:SetGravity(GravitySmall)

            end

        end

    end

    if now >= self.NextDarkParticle then

        self.NextDarkParticle = now + 0.045

        for i = 1, 2 do

            local direction = VectorRand()
            direction.z = math.Rand(-0.5, 1)
            direction:Normalize()

            local spawnDistance = math.Rand(12, 35)

            local particle = self.Emitter:Add(
                SmokeMaterials[math.random(1, 9)],
                pos + direction * spawnDistance
            )

            if particle then

                particle:SetVelocity(
                    direction * math.Rand(15, 35) +
                    VectorRand() * 10 +
                    Vector(0, 0, math.Rand(5, 15))
                )

                particle:SetDieTime(math.Rand(0.6, 1.4))

                particle:SetStartAlpha(math.Rand(100, 170) * 0.2 * 0.5)
                particle:SetEndAlpha(0)

                particle:SetStartSize(math.Rand(5, 12))
                particle:SetEndSize(math.Rand(18, 35))

                particle:SetRoll(math.Rand(0, 360))
                particle:SetRollDelta(math.Rand(-0.8, 0.8))

                local darkness = math.Rand(0.65, 1)

                particle:SetColor(
                    85 * (1 - darkness),
                    48 * (1 - darkness),
                    25 * (1 - darkness)
                )

                particle:SetAirResistance(45)
                particle:SetGravity(GravityDark)

            end

        end

    end

    return true

end

function EFFECT:Render()
end

function EFFECT:Finish()

    if self.Emitter then
        self.Emitter:Finish()
        self.Emitter = nil
    end

end

function EFFECT:OnRemove()
    self:Finish()
end

effects.Register(EFFECT, "rosemary_demonicessence_effect2")








local EFFECT = {}

local MistMaterial = Material("particle/particle_smokegrenade")
local GlowMaterial = Material("sprites/light_glow02_add")

local WhiteGold = Color(255, 205, 35)
local ArrowGold = Color(255, 225, 65)
local ArrowLight = Color(255, 245, 150)

local ZeroVector = Vector(0, 0, 0)
local GravityVector = Vector(0, 0, 15)

function EFFECT:Init(data)

    self.Entity = data:GetEntity()
    self.Position = data:GetOrigin()

    if IsValid(self.Entity) then
        self.Position = self.Entity:GetPos()
    end

    self:SetPos(self.Position)

    self:SetRenderBounds(
        Vector(-600, -600, -600),
        Vector(600, 600, 600)
    )

    self.Particles = {}
    self.Arrows = {}

    self.StartTime = CurTime()
    self.DieTime = self.StartTime + 1.5

    self.NextMist = self.StartTime
    self.NextArrow = self.StartTime

    self.Emitter = ParticleEmitter(self.Position)

    for i = 1, 45 do

        local direction = VectorRand()

        local velocity = Vector(
            direction.x * math.Rand(100, 260),
            direction.y * math.Rand(100, 260),
            math.Rand(100, 300)
        )

        local particle = self.Emitter:Add(
            "particle/particle_smokegrenade",
            self.Position + Vector(0, 0, math.Rand(0, 15))
        )

        if particle then

            particle:SetVelocity(velocity)
            particle:SetDieTime(math.Rand(1.5, 2.8))

            particle:SetStartAlpha(math.Rand(120, 180))
            particle:SetEndAlpha(0)

            particle:SetStartSize(math.Rand(15, 30))
            particle:SetEndSize(math.Rand(100, 160))

            particle:SetColor(
                math.Rand(230, 255),
                math.Rand(175, 210),
                math.Rand(20, 55)
            )

            particle:SetAirResistance(100)
            particle:SetGravity(GravityVector)

            particle:SetRoll(math.Rand(0, 360))
            particle:SetRollDelta(math.Rand(-1, 1))

        end

    end

    for i = 1, 18 do

        local angle = math.Rand(0, math.pi * 2)
        local radius = math.Rand(5, 45)

        local offset = Vector(
            math.cos(angle) * radius,
            math.sin(angle) * radius,
            math.Rand(0, 25)
        )

        self.Arrows[#self.Arrows + 1] = {
            pos = self.Position + offset,
            velocity = math.Rand(180, 380),
            size = math.Rand(12, 24),
            life = self.StartTime + math.Rand(0.9, 1.8),
            maxLife = 1.8,
            drift = Vector(
                math.Rand(-65, 65),
                math.Rand(-65, 65),
                0
            ),
            alpha = 255
        }

    end

    -- Initial glowing particles
    for i = 1, 35 do

        self.Particles[#self.Particles + 1] = {
            pos = self.Position,
            velocity = VectorRand() * math.Rand(100, 350),
            size = math.Rand(2, 6),
            life = self.StartTime + math.Rand(0.35, 0.9),
            alpha = 255
        }

    end

end

function EFFECT:Think()

    local currentTime = CurTime()

    if currentTime >= self.DieTime then
        self:Finish()
        return false
    end

    if IsValid(self.Entity) then
        self.Position = self.Entity:GetPos()
    end

    local pos = self.Position
    local delta = FrameTime()

    if currentTime >= self.NextMist then

        self.NextMist = currentTime + 0.045

        if self.Emitter then

            local direction = VectorRand()

            local particle = self.Emitter:Add(
                "particle/particle_smokegrenade",
                pos + Vector(0, 0, math.Rand(0, 20))
            )

            if particle then

                particle:SetVelocity(Vector(
                    direction.x * math.Rand(100, 220),
                    direction.y * math.Rand(100, 220),
                    math.Rand(80, 230)
                ))

                particle:SetDieTime(math.Rand(1, 2))

                particle:SetStartAlpha(math.Rand(80, 130))
                particle:SetEndAlpha(0)

                particle:SetStartSize(math.Rand(15, 30))
                particle:SetEndSize(math.Rand(80, 130))

                particle:SetColor(255, 195, 35)

                particle:SetAirResistance(110)
                particle:SetGravity(Vector(0, 0, 10))

                particle:SetRoll(math.Rand(0, 360))
                particle:SetRollDelta(math.Rand(-1, 1))

            end

        end

    end

    if currentTime >= self.NextArrow then

        self.NextArrow = currentTime + math.Rand(0.08, 0.16)

        local angle = math.Rand(0, math.pi * 2)
        local radius = math.Rand(15, 65)

        self.Arrows[#self.Arrows + 1] = {
            pos = pos + Vector(
                math.cos(angle) * radius,
                math.sin(angle) * radius,
                math.Rand(0, 20)
            ),
            velocity = math.Rand(180, 320),
            size = math.Rand(10, 19),
            life = currentTime + math.Rand(0.7, 1.2),
            maxLife = 1.2,
            drift = Vector(
                math.Rand(-45, 45),
                math.Rand(-45, 45),
                0
            ),
            alpha = 255
        }

    end

    for k = #self.Arrows, 1, -1 do

        local v = self.Arrows[k]

        local drift = v.drift

        v.pos.x = v.pos.x + drift.x * delta
        v.pos.y = v.pos.y + drift.y * delta
        v.pos.z = v.pos.z + v.velocity * delta

        v.velocity = math.Approach(v.velocity, 35, delta * 110)

        local remaining = v.life - currentTime

        v.alpha = math.Clamp(
            (remaining / v.maxLife) * 255,
            0,
            255
        )

        if remaining <= 0 then
            table.remove(self.Arrows, k)
        end

    end

    for k = #self.Particles, 1, -1 do

        local v = self.Particles[k]

        local velocity = v.velocity

        v.pos.x = v.pos.x + velocity.x * delta
        v.pos.y = v.pos.y + velocity.y * delta
        v.pos.z = v.pos.z + velocity.z * delta

        local damping = 1 - delta * 1.5

        velocity.x = velocity.x * damping
        velocity.y = velocity.y * damping
        velocity.z = velocity.z * damping

        local remaining = v.life - currentTime

        v.alpha = math.Clamp(remaining * 350, 0, 255)

        if remaining <= 0 then
            table.remove(self.Particles, k)
        end

    end

    return true

end

function EFFECT:Render()

    render.SetMaterial(GlowMaterial)

    for _, v in ipairs(self.Particles) do

        WhiteGold.a = v.alpha

        render.DrawSprite(
            v.pos,
            v.size * 2,
            v.size * 2,
            WhiteGold
        )

    end

    local eyeRight = EyeAngles():Right()
    local direction = Vector(0, 0, 1)

    for _, v in ipairs(self.Arrows) do

        local alpha = v.alpha
        local size = v.size
        local tip = v.pos + direction * size

        WhiteGold.a = alpha * 0.35
        ArrowGold.a = alpha
        ArrowLight.a = alpha

        render.DrawSprite(
            v.pos,
            size * 1.5,
            size * 2,
            WhiteGold
        )

        render.DrawBeam(
            v.pos - direction * size,
            tip,
            3,
            0,
            1,
            ArrowGold
        )

        render.DrawBeam(
            v.pos - eyeRight * size * 0.55 + direction * size * 0.25,
            tip,
            3,
            0,
            1,
            ArrowLight
        )

        render.DrawBeam(
            v.pos + eyeRight * size * 0.55 + direction * size * 0.25,
            tip,
            3,
            0,
            1,
            ArrowLight
        )

    end

end

function EFFECT:Finish()

    if self.Emitter then
        self.Emitter:Finish()
        self.Emitter = nil
    end

end

function EFFECT:OnRemove()
    self:Finish()
end

effects.Register(EFFECT, "rosemary_speedboost_effect")







local EFFECT = {}

local GlowMaterial = Material("sprites/light_glow02_add")

function EFFECT:Init(data)

    self.Entity = data:GetEntity()

    if not IsValid(self.Entity) then
        return
    end

    self:SetPos(self.Entity:GetPos())

    self:SetRenderBounds(
        Vector(-1500, -1500, -1500),
        Vector(1500, 1500, 1500)
    )

    local pos = self.Entity:WorldSpaceCenter()

    self:SetPos(pos)

    self.Emitter = ParticleEmitter(pos)

    self.NextParticle = 0
    self.NextMistParticle = 0

    self.StartTime = CurTime()

end

function EFFECT:Think()

    if not IsValid(self.Entity) then
        if self.Emitter then
            self.Emitter:Finish()
            self.Emitter = nil
        end

        return false
    end

    local endTime = self.Entity:GetNW2Float("rosemary_SoulShiver_vfx", 0)

    if endTime <= CurTime() then

        if self.Emitter then
            self.Emitter:Finish()
            self.Emitter = nil
        end

        return false
    end

    local pos = self.Entity:WorldSpaceCenter()

    self:SetPos(pos)

    if self.Emitter then

        self.Emitter:SetPos(pos)

        if CurTime() >= self.NextParticle then

            self.NextParticle = CurTime() + 0.0025

            for i = 1, 5 do

                local particle = self.Emitter:Add(
                    "sprites/light_glow02_add",
                    pos + VectorRand() * math.Rand(0, 6)
                )

                if particle then

                    particle:SetVelocity(VectorRand() * math.Rand(15, 75))
                    particle:SetDieTime(math.Rand(0.35, 0.8)*0.25)

                    particle:SetStartAlpha(255)
                    particle:SetEndAlpha(0)

                    particle:SetStartSize(math.Rand(35, 55))
                    particle:SetEndSize(0)

                    particle:SetColor(255, 0, 0)

                    particle:SetAirResistance(100)
                    particle:SetGravity(Vector(0, 0, 0))

                end

            end

            for i = 1, 4 do

                local particle = self.Emitter:Add(
                    "sprites/light_glow02_add",
                    pos + VectorRand() * math.Rand(0, 5)
                )

                if particle then

                    particle:SetVelocity(VectorRand() * math.Rand(10, 45))
                    particle:SetDieTime(math.Rand(0.25, 0.6)*0.25)

                    particle:SetStartAlpha(255)
                    particle:SetEndAlpha(0)

                    particle:SetStartSize(math.Rand(22, 35))
                    particle:SetEndSize(0)

                    particle:SetColor(255, 35, 170)

                    particle:SetAirResistance(120)
                    particle:SetGravity(Vector(0, 0, 0))

                end

            end

            local particle = self.Emitter:Add(
                "sprites/light_glow02_add",
                pos
            )

            if particle then

                particle:SetVelocity(VectorRand() * 8)
                particle:SetDieTime(0.2*0.25)

                particle:SetStartAlpha(255)
                particle:SetEndAlpha(255)

                particle:SetStartSize(20)
                particle:SetEndSize(12)

                particle:SetColor(255, 255, 255)

                particle:SetAirResistance(100)
                particle:SetGravity(Vector(0, 0, 0))

            end

        end

        -- Soft surrounding glow / mist
        if CurTime() >= self.NextMistParticle then

            self.NextMistParticle = CurTime() + 0.025

            for i = 1, 2 do

                local direction = VectorRand()
                direction:Normalize()

                local particle = self.Emitter:Add(
                    "sprites/light_glow02_add",
                    pos + direction * math.Rand(3, 14)
                )

                if particle then

                    particle:SetVelocity(
                        direction * math.Rand(2, 12) +
                        VectorRand() * 4
                    )

                    particle:SetDieTime(math.Rand(0.7, 1.4))

                    particle:SetStartAlpha(math.Rand(8, 18))
                    particle:SetEndAlpha(0)

                    particle:SetStartSize(math.Rand(45, 75))
                    particle:SetEndSize(math.Rand(65, 100))

                    particle:SetColor(
                        255,
                        math.random(15, 55),
                        math.random(35, 100)
                    )

                    particle:SetAirResistance(80)
                    particle:SetGravity(Vector(0, 0, 0))

                end

            end

        end

    end

    return true

end

function EFFECT:Render()

end

function EFFECT:OnRemove()

    if self.Emitter then
        self.Emitter:Finish()
        self.Emitter = nil
    end

end

effects.Register(EFFECT, "rosemary_SoulShiver_effect2")