local EFFECT = {}

function EFFECT:Init(data)

    self.Position = data:GetOrigin()
    self.Scale = data:GetScale() or 1

    local emitter = ParticleEmitter(self.Position)

    if not emitter then return end

    local DirtMaterials = {
        "particle/particle_smokegrenade",
        "effects/fleck_cement1",
        "effects/fleck_cement2",
        "effects/fleck_wood1",
    }

    for i = 1, 35 do

        local direction = VectorRand()
        direction.z = math.Rand(0.15, 0.85)
        direction:Normalize()

        local particle = emitter:Add(
            DirtMaterials[math.random(#DirtMaterials)],
            self.Position + VectorRand() * 8
        )

        if particle then
            particle:SetVelocity(direction * math.Rand(100, 350) * self.Scale)
            particle:SetAirResistance(120)
            particle:SetGravity(Vector(0, 0, -600))
            particle:SetDieTime(math.Rand(0.5, 1.5))
            particle:SetStartAlpha(255)
            particle:SetEndAlpha(0)
            particle:SetStartSize(math.Rand(5, 13) * self.Scale)
            particle:SetEndSize(math.Rand(2, 5) * self.Scale)
            particle:SetColor(95, 65, 40)
            particle:SetRoll(math.Rand(0, 360))
            particle:SetRollDelta(math.Rand(-5, 5))
            particle:SetCollide(true)
            particle:SetBounce(0.2)
        end
    end

    for i = 1, 20 do

        local particle = emitter:Add(
            "particle/particle_smokegrenade",
            self.Position + VectorRand() * 12
        )

        if particle then
            local direction = VectorRand()
            direction.z = math.Rand(0.1, 0.8)
            direction:Normalize()

            particle:SetVelocity(direction * math.Rand(30, 100) * self.Scale)
            particle:SetAirResistance(80)
            particle:SetGravity(Vector(0, 0, 20))
            particle:SetDieTime(math.Rand(0.8, 2))
            particle:SetStartAlpha(100)
            particle:SetEndAlpha(0)
            particle:SetStartSize(math.Rand(15, 30) * self.Scale)
            particle:SetEndSize(math.Rand(40, 75) * self.Scale)
            particle:SetColor(110, 90, 70)
        end
    end

    emitter:Finish()
end

function EFFECT:Think()
    return false
end

function EFFECT:Render()
end

effects.Register(EFFECT, "aooni_pcr_digging_dirt_effect")


local EFFECT = {}

function EFFECT:Init(data)

    self.Position = data:GetOrigin()
    self.Scale = data:GetScale() or 1

    local emitter = ParticleEmitter(self.Position)

    if not emitter then return end

    local DirtMaterials = {
        "effects/fleck_cement1",
        "effects/fleck_cement2",
        "effects/fleck_wood1",
    }

    for i = 1, 65 do

        local direction = VectorRand()
        direction.z = math.Rand(0.15, 0.7)
        direction:Normalize()

        local particle = emitter:Add(
            DirtMaterials[math.random(#DirtMaterials)],
            self.Position + Vector(0, 0, math.Rand(0, 12) * self.Scale)
        )

        if particle then
            particle:SetVelocity(direction * math.Rand(250, 650) * self.Scale)
            particle:SetAirResistance(100)
            particle:SetGravity(Vector(0, 0, -800))
            particle:SetDieTime(math.Rand(0.6, 1.4))
            particle:SetStartAlpha(255)
            particle:SetEndAlpha(0)
            particle:SetStartSize(math.Rand(6, 15) * self.Scale)
            particle:SetEndSize(math.Rand(1, 4) * self.Scale)
            particle:SetColor(95, 65, 40)
            particle:SetRoll(math.Rand(0, 360))
            particle:SetRollDelta(math.Rand(-8, 8))
            particle:SetCollide(true)
            particle:SetBounce(0.25)
        end
    end

    for i = 1, 30 do

        local direction = VectorRand()
        direction.z = math.Rand(-0.05, 0.25)
        direction:Normalize()

        local particle = emitter:Add(
            "particle/particle_smokegrenade",
            self.Position + VectorRand() * 8
        )

        if particle then
            particle:SetVelocity(direction * math.Rand(150, 350) * self.Scale + Vector(0, 0, math.Rand(20, 100)))
            particle:SetAirResistance(120)
            particle:SetGravity(Vector(0, 0, -40))
            particle:SetDieTime(math.Rand(0.6, 1.3))
            particle:SetStartAlpha(150)
            particle:SetEndAlpha(0)
            particle:SetStartSize(math.Rand(12, 25) * self.Scale)
            particle:SetEndSize(math.Rand(55, 100) * self.Scale)
            particle:SetColor(110, 90, 70)
        end
    end

    for i = 1, 20 do

        local direction = VectorRand()
        direction.z = math.Rand(0.7, 1)
        direction:Normalize()

        local particle = emitter:Add(
            DirtMaterials[math.random(#DirtMaterials)],
            self.Position
        )

        if particle then
            particle:SetVelocity(direction * math.Rand(300, 550) * self.Scale)
            particle:SetAirResistance(90)
            particle:SetGravity(Vector(0, 0, -900))
            particle:SetDieTime(math.Rand(0.7, 1.5))
            particle:SetStartAlpha(255)
            particle:SetEndAlpha(0)
            particle:SetStartSize(math.Rand(5, 11) * self.Scale)
            particle:SetEndSize(2)
            particle:SetColor(85, 55, 35)
            particle:SetRoll(math.Rand(0, 360))
            particle:SetRollDelta(math.Rand(-6, 6))
            particle:SetCollide(true)
            particle:SetBounce(0.2)
        end
    end

    emitter:Finish()
end

function EFFECT:Think()
    return false
end

function EFFECT:Render()
end

effects.Register(EFFECT, "aooni_pcr_digging_burst")




local EFFECT = {}

function EFFECT:Init(data)
    local pos = data:GetOrigin()
    local scale = data:GetScale()

    local emitter = ParticleEmitter(pos, false)
    if not emitter then return end

    for i = 1, 110 do
        local particle = emitter:Add(
            math.random(1, 3) == 1 and "effects/splash4" or "effects/energyball",
            pos + VectorRand() * math.Rand(0, 8) * scale
        )

        if particle then
            local dir = VectorRand()
            dir.z = math.Rand(0.15, 1.2)
            dir:Normalize()

            particle:SetVelocity(dir * math.Rand(250, 750) * scale)
            particle:SetDieTime(math.Rand(0.7, 1.5))
            particle:SetStartAlpha(math.Rand(100, 220))
            particle:SetEndAlpha(0)

            local startSize = math.Rand(20, 55) * scale
            particle:SetStartSize(startSize)
            particle:SetEndSize(startSize * math.Rand(1.8, 3.5))

            local colorType = math.random(1, 5)

            if colorType == 1 then
                particle:SetColor(35, 0, 55)
            elseif colorType == 2 then
                particle:SetColor(80, 0, 130)
            elseif colorType == 3 then
                particle:SetColor(145, 0, 210)
            elseif colorType == 4 then
                particle:SetColor(190, 20, 255)
            else
                particle:SetColor(15, 0, 20)
            end

            particle:SetRoll(math.Rand(-180, 180))
            particle:SetRollDelta(math.Rand(-6, 6))
            particle:SetAirResistance(math.Rand(30, 100))
            particle:SetGravity(Vector(0, 0, -math.Rand(400, 900)) * scale)
            particle:SetCollide(true)
            particle:SetBounce(math.Rand(0.05, 0.3))
            particle:SetLighting(false)
        end
    end

    for i = 1, 75 do
        local particle = emitter:Add("effects/spark", pos + VectorRand() * 10 * scale)

        if particle then
            local dir = VectorRand()
            dir.z = math.Rand(0.1, 1.5)
            dir:Normalize()

            particle:SetVelocity(dir * math.Rand(500, 1100) * scale)
            particle:SetDieTime(math.Rand(0.25, 0.75))
            particle:SetStartAlpha(math.Rand(180, 255))
            particle:SetEndAlpha(0)

            local size = math.Rand(3, 10) * scale
            particle:SetStartSize(size)
            particle:SetEndSize(0)

            if math.random(1, 3) == 1 then
                particle:SetColor(220, 60, 255)
            else
                particle:SetColor(120, 0, 190)
            end

            particle:SetRoll(math.Rand(-180, 180))
            particle:SetRollDelta(math.Rand(-15, 15))
            particle:SetAirResistance(25)
            particle:SetGravity(Vector(0, 0, -500) * scale)
            particle:SetCollide(true)
            particle:SetBounce(0.2)
            particle:SetLighting(false)
        end
    end

    for i = 1, 35 do
        local particle = emitter:Add("effects/splash4", pos + VectorRand() * 15 * scale)

        if particle then
            local dir = VectorRand()
            dir.z = math.Rand(0.2, 1)
            dir:Normalize()

            particle:SetVelocity(dir * math.Rand(60, 220) * scale)
            particle:SetDieTime(math.Rand(1.2, 2.5))
            particle:SetStartAlpha(math.Rand(35, 90))
            particle:SetEndAlpha(0)

            local size = math.Rand(60, 110) * scale
            particle:SetStartSize(size)
            particle:SetEndSize(size * math.Rand(1.5, 2.8))

            particle:SetColor(
                math.Rand(20, 80),
                0,
                math.Rand(70, 160)
            )

            particle:SetRoll(math.Rand(-180, 180))
            particle:SetRollDelta(math.Rand(-2, 2))
            particle:SetAirResistance(150)
            particle:SetGravity(Vector(0, 0, -80) * scale)
            particle:SetLighting(false)
        end
    end

    for i = 1, 50 do
        local angle = math.Rand(0, math.pi * 2)

        local dir = Vector(
            math.cos(angle),
            math.sin(angle),
            math.Rand(-0.05, 0.15)
        )

        dir:Normalize()

        local particle = emitter:Add(
            "effects/splash4",
            pos + Vector(0, 0, math.Rand(0, 10) * scale)
        )

        if particle then
            particle:SetVelocity(dir * math.Rand(300, 650) * scale)
            particle:SetDieTime(math.Rand(0.5, 1.1))
            particle:SetStartAlpha(math.Rand(70, 180))
            particle:SetEndAlpha(0)

            local size = math.Rand(15, 40) * scale
            particle:SetStartSize(size)
            particle:SetEndSize(size * math.Rand(2, 4))

            particle:SetColor(
                math.Rand(50, 150),
                0,
                math.Rand(100, 230)
            )

            particle:SetRoll(math.Rand(-180, 180))
            particle:SetRollDelta(math.Rand(-8, 8))
            particle:SetAirResistance(80)
            particle:SetGravity(Vector(0, 0, -250) * scale)
            particle:SetCollide(true)
            particle:SetBounce(0.1)
            particle:SetLighting(false)
        end
    end

    for i = 1, 8 do
        local particle = emitter:Add("effects/energyball", pos + VectorRand() * 5 * scale)

        if particle then
            particle:SetVelocity(VectorRand() * math.Rand(20, 100) * scale)
            particle:SetDieTime(math.Rand(0.15, 0.35))
            particle:SetStartAlpha(math.Rand(180, 255))
            particle:SetEndAlpha(0)

            particle:SetStartSize(math.Rand(40, 70) * scale)
            particle:SetEndSize(math.Rand(120, 200) * scale)

            particle:SetColor(210, 40, 255)
            particle:SetRoll(math.Rand(-180, 180))
            particle:SetRollDelta(math.Rand(-5, 5))
            particle:SetLighting(false)
        end
    end

    emitter:Finish()
end

function EFFECT:Think()
    return false
end

function EFFECT:Render()
end

effects.Register(EFFECT, "effect_pcr_aooni_explode")



