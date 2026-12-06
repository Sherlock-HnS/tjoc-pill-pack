local EFFECT = {}

function EFFECT:Init(data)

    self.StartPos = data:GetStart()
    self.EndPos = data:GetOrigin()

    self.StartTime = CurTime()
    self.Duration = 0.15

    self.Position = self.StartPos

    self.Emitter = ParticleEmitter(self.StartPos)

    self:SetRenderBounds(
        Vector(-1500, -1500, -1500),
        Vector(1500, 1500, 1500)
    )

end

function EFFECT:Think()

    local elapsed = CurTime() - self.StartTime
    local fraction = math.Clamp(elapsed / self.Duration, 0, 1)

    self.Position = LerpVector(fraction, self.StartPos, self.EndPos)

    if not self.Emitter then return false end

    for i = 1, 5 do

        local offset = VectorRand() * math.Rand(5, 25)

        local particle = self.Emitter:Add(
            "particle/particle_smokegrenade",
            self.Position + offset
        )

        if particle then

            particle:SetVelocity(
                VectorRand() * math.Rand(25, 90) + Vector(0, 0, 20)
            )

            particle:SetLifeTime(0)
            particle:SetDieTime(math.Rand(0.35, 0.8))

            particle:SetStartAlpha(math.Rand(65, 115))
            particle:SetEndAlpha(0)

            particle:SetStartSize(math.Rand(18, 35))
            particle:SetEndSize(math.Rand(45, 80))

            particle:SetRoll(math.Rand(0, 360))
            particle:SetRollDelta(math.Rand(-2, 2))

            particle:SetColor(195, 200, 210)
            particle:SetAirResistance(100)
            particle:SetGravity(Vector(0, 0, math.Rand(5, 25)))

            particle:SetLighting(false)

        end

    end

    for i = 1, 3 do

        local particle = self.Emitter:Add(
            "sprites/light_glow02_add",
            self.Position + VectorRand() * 15
        )

        if particle then

            particle:SetVelocity(VectorRand() * 25)

            particle:SetLifeTime(0)
            particle:SetDieTime(math.Rand(0.1, 0.2))

            particle:SetStartAlpha(math.Rand(90, 140))
            particle:SetEndAlpha(0)

            particle:SetStartSize(math.Rand(20, 40))
            particle:SetEndSize(math.Rand(5, 15))

            particle:SetColor(220, 220, 225)
            particle:SetLighting(false)

        end

    end

    for i = 1, 3 do

        local particle = self.Emitter:Add(
            "particle/particle_smokegrenade",
            self.Position + VectorRand() * 20
        )

        if particle then

            particle:SetVelocity(VectorRand() * math.Rand(60, 130))

            particle:SetLifeTime(0)
            particle:SetDieTime(math.Rand(0.15, 0.35))

            particle:SetStartAlpha(90)
            particle:SetEndAlpha(0)

            particle:SetStartSize(math.Rand(4, 9))
            particle:SetEndSize(0)

            particle:SetColor(205, 205, 215)
            particle:SetAirResistance(80)
            particle:SetLighting(false)

        end

    end

    if fraction >= 1 then
        return false
    end

    return true

end

function EFFECT:Render()

    local fraction = math.Clamp(
        (CurTime() - self.StartTime) / self.Duration,
        0,
        1
    )

    local fade = 1 - fraction

    render.SetMaterial(Material("sprites/light_glow02_add"))

    render.DrawSprite(
        self.Position,
        85 * fade,
        85 * fade,
        Color(190, 195, 210, 90 * fade)
    )

    render.DrawSprite(
        self.Position,
        50 * fade,
        50 * fade,
        Color(225, 225, 230, 125 * fade)
    )

    render.DrawSprite(
        self.Position,
        22 * fade,
        22 * fade,
        Color(245, 245, 245, 150 * fade)
    )

end

function EFFECT:OnRemove()

    if self.Emitter then
        self.Emitter:Finish()
        self.Emitter = nil
    end

end

effects.Register(EFFECT, "valem_pillarchase_recode_shootout")

local EFFECT = {}

function EFFECT:Init(data)

    self.StartPos = data:GetStart()
    self.EndPos = data:GetOrigin()

    self.StartTime = CurTime()
    self.Duration = 0.15

    self.Position = self.StartPos

    self.Emitter = ParticleEmitter(self.StartPos)

    self:SetRenderBounds(
        Vector(-1500, -1500, -1500),
        Vector(1500, 1500, 1500)
    )

end

function EFFECT:Think()

    local elapsed = CurTime() - self.StartTime
    local fraction = math.Clamp(elapsed / self.Duration, 0, 1)

    self.Position = LerpVector(fraction, self.StartPos, self.EndPos)

    if not self.Emitter then return false end

    for i = 1, 5 do

        local offset = VectorRand() * math.Rand(5, 25)

        local particle = self.Emitter:Add(
            "particle/particle_smokegrenade",
            self.Position + offset
        )

        if particle then

            particle:SetVelocity(
                VectorRand() * math.Rand(25, 90) + Vector(0, 0, 20)
            )

            particle:SetLifeTime(0)
            particle:SetDieTime(math.Rand(0.35, 0.8))

            particle:SetStartAlpha(math.Rand(100, 165))
            particle:SetEndAlpha(0)

            particle:SetStartSize(math.Rand(18, 35))
            particle:SetEndSize(math.Rand(45, 80))

            particle:SetRoll(math.Rand(0, 360))
            particle:SetRollDelta(math.Rand(-2, 2))

            particle:SetColor(160, 5, 15)
            particle:SetAirResistance(100)
            particle:SetGravity(Vector(0, 0, math.Rand(5, 25)))

            particle:SetLighting(false)

        end

    end

    for i = 1, 3 do

        local particle = self.Emitter:Add(
            "sprites/light_glow02_add",
            self.Position + VectorRand() * 15
        )

        if particle then

            particle:SetVelocity(VectorRand() * 25)

            particle:SetLifeTime(0)
            particle:SetDieTime(math.Rand(0.1, 0.2))

            particle:SetStartAlpha(math.Rand(130, 190))
            particle:SetEndAlpha(0)

            particle:SetStartSize(math.Rand(20, 40))
            particle:SetEndSize(math.Rand(5, 15))

            particle:SetColor(255, 0, 15)
            particle:SetLighting(false)

        end

    end

    for i = 1, 3 do

        local particle = self.Emitter:Add(
            "particle/particle_smokegrenade",
            self.Position + VectorRand() * 20
        )

        if particle then

            particle:SetVelocity(VectorRand() * math.Rand(60, 130))

            particle:SetLifeTime(0)
            particle:SetDieTime(math.Rand(0.15, 0.35))

            particle:SetStartAlpha(120)
            particle:SetEndAlpha(0)

            particle:SetStartSize(math.Rand(4, 9))
            particle:SetEndSize(0)

            particle:SetColor(200, 0, 10)
            particle:SetAirResistance(80)
            particle:SetLighting(false)

        end

    end

    if fraction >= 1 then
        return false
    end

    return true

end

function EFFECT:Render()

    local fraction = math.Clamp(
        (CurTime() - self.StartTime) / self.Duration,
        0,
        1
    )

    local fade = 1 - fraction

    render.SetMaterial(Material("sprites/light_glow02_add"))

    render.DrawSprite(
        self.Position,
        85 * fade,
        85 * fade,
        Color(180, 0, 5, 110 * fade)
    )

    render.DrawSprite(
        self.Position,
        50 * fade,
        50 * fade,
        Color(230, 0, 10, 150 * fade)
    )

    render.DrawSprite(
        self.Position,
        22 * fade,
        22 * fade,
        Color(255, 15, 20, 190 * fade)
    )

end

function EFFECT:OnRemove()

    if self.Emitter then
        self.Emitter:Finish()
        self.Emitter = nil
    end

end

effects.Register(EFFECT, "valem_pillarchase_recode_shootout_red")







local EFFECT = {}

function EFFECT:Init(data)

    self.Entity1 = data:GetEntity()
    self.Entity2 = Entity(data:GetMagnitude() + 1)

    self.Material = Material("icons/pillarchase/valem_truthbind_trail")
    self.Material2 = Material("icons/pillarchase/valem_truthbind_trail2")
    self.SmokeMaterial = Material("particle/smokesprites_0001")

    self.StartTime = CurTime()
    self.FadeInDuration = 0.8

    self.Ending = false
    self.EndTime = 0
    self.FadeDuration = 0.9

    self.Alpha = 0
    self.BeamSize = 0

    self.Transition = 0
    self.Pulse = 0

    self:SetRenderBounds(
        Vector(-5000, -5000, -5000),
        Vector(5000, 5000, 5000)
    )

    self.LifeTime_wait = CurTime() + 0.4

end

function EFFECT:Think()

    if not self.Ending then

        if not IsValid(self.Entity1) or not IsValid(self.Entity2) then
            self.Ending = true
            self.EndTime = CurTime() + self.FadeDuration

        elseif not self.Entity1:GetNW2Bool("Valem_TruthBind_bool") then
            self.Ending = true
            self.EndTime = CurTime() + self.FadeDuration

        elseif self.Entity2:GetNW2Float("valem_impatience_beamshowup".. self.Entity1:EntIndex()) < CurTime() and self.LifeTime_wait <= CurTime() then
            self.Ending = true
            self.EndTime = CurTime() + self.FadeDuration

        end

    end

    if self.Ending then

        local progress = math.Clamp(
            (self.EndTime - CurTime()) / self.FadeDuration,
            0,
            1
        )

        local curve = math.sin(progress * math.pi * 0.5)

        curve = curve * (1 + math.sin(CurTime() * 19) * 0.06 * progress)

        self.Alpha = math.Clamp(curve * 255, 0, 255)
        self.Transition = math.Clamp(curve, 0, 1)

        self.BeamSize = 28 * self.Transition

        if CurTime() >= self.EndTime then
            return false
        end

    else

        local progress = math.Clamp(
            (CurTime() - self.StartTime) / self.FadeInDuration,
            0,
            1
        )

        local curve = 1 - math.pow(1 - progress, 3)

        local overshoot = math.sin(progress * math.pi) * 0.18

        curve = curve + overshoot

        self.Alpha = math.Clamp(curve * 255, 0, 255)
        self.Transition = math.Clamp(curve, 0, 1)

        self.BeamSize = 28 * self.Transition

    end

    self.Pulse = math.sin(CurTime() * 7) * 1.5 +
                 math.sin(CurTime() * 13) * 0.8

    if IsValid(self.Entity1) and IsValid(self.Entity2) then

        local startPos = self.Entity2:GetPos() + self.Entity2:GetUp() * 50
        local endPos = self.Entity1:GetPos() + self.Entity1:GetUp() * 50

        local middlePos = (startPos + endPos) * 0.5

        self:SetPos(middlePos)

        local distance = startPos:Distance(endPos)
        local bounds = distance * 0.5 + 150

        self:SetRenderBounds(
            Vector(-bounds, -bounds, -bounds),
            Vector(bounds, bounds, bounds)
        )

    end

    return true

end

function EFFECT:Render()

    if not IsValid(self.Entity1) or not IsValid(self.Entity2) then return end

    local startPos = self.Entity2:GetPos() + self.Entity2:GetUp() * 50
    local endPos = self.Entity1:GetPos() + self.Entity1:GetUp() * 50

    local direction = endPos - startPos
    local distance = direction:Length()

    if distance <= 0 then return end

    direction:Normalize()

    local time = CurTime()

    local alpha = self.Alpha or 255
    local transition = self.Transition or 1

    local pulse = self.Pulse or 0

    local beamSize = math.max(0, self.BeamSize + pulse * transition)

    local smokeScale = transition * (1 + math.sin(time * 5) * 0.08)

    local smokePos = startPos

    render.SetMaterial(self.SmokeMaterial)

    render.DrawSprite(
        smokePos + Vector(0, 0, math.sin(time * 2) * 5),
        100 * smokeScale,
        100 * smokeScale,
        Color(20, 20, 20, 150 * alpha / 255)
    )

    render.DrawSprite(
        smokePos + Vector(math.sin(time * 3) * 12, math.cos(time * 2) * 10, 8),
        75 * smokeScale,
        85 * smokeScale,
        Color(15, 15, 15, 170 * alpha / 255)
    )

    render.DrawSprite(
        smokePos + Vector(math.cos(time * 2) * 15, math.sin(time * 3) * 12, -5),
        85 * smokeScale,
        95 * smokeScale,
        Color(25, 25, 25, 130 * alpha / 255)
    )
    render.DrawSprite(
        smokePos + Vector(0, 0, math.sin(time * 2) * 5),
        100 * smokeScale*0.5,
        100 * smokeScale*0.5,
        Color(20, 20, 20, 150 * alpha*3 / 255)
    )

    --

    local smokePos = endPos

    render.SetMaterial(self.SmokeMaterial)

    render.DrawSprite(
        smokePos + Vector(0, 0, math.sin(time * 2) * 5),
        100 * smokeScale,
        100 * smokeScale,
        Color(20, 20, 20, 150 * alpha / 255)
    )

    render.DrawSprite(
        smokePos + Vector(math.sin(time * 3) * 12, math.cos(time * 2) * 10, 8),
        75 * smokeScale,
        85 * smokeScale,
        Color(15, 15, 15, 170 * alpha / 255)
    )

    render.DrawSprite(
        smokePos + Vector(math.cos(time * 2) * 15, math.sin(time * 3) * 12, -5),
        85 * smokeScale,
        95 * smokeScale,
        Color(25, 25, 25, 130 * alpha / 255)
    )
    render.DrawSprite(
        smokePos + Vector(0, 0, math.sin(time * 2) * 5),
        100 * smokeScale*0.5,
        100 * smokeScale*0.5,
        Color(20, 20, 20, 150 * alpha*3 / 255)
    )


    render.SetMaterial(self.Material)

    render.DrawBeam(
        endPos,
        startPos,
        beamSize*3,
        time * 2,
        time * 2 + 1,
        Color(0, 0, 0, alpha)
    )

    render.SetMaterial(self.Material2)

    render.DrawBeam(
        endPos,
        startPos,
        beamSize*3,
        time * 2,
        time * 2 + 1,
        Color(5, 5, 5, alpha*0.65)
    )
end

effects.Register(EFFECT, "valem_pillarchase_recode_beam")






local EFFECT = {}

function EFFECT:Init(data)

    self.StartPos = data:GetOrigin()
    self.StartTime = CurTime()
    self.Duration = 0.45

    self.Emitter = ParticleEmitter(self.StartPos)

    for i = 1, 65 do

        local particle = self.Emitter:Add("particle/particle_smokegrenade", self.StartPos + VectorRand() * 20)

        if particle then

            particle:SetVelocity(VectorRand() * math.Rand(40, 150) + Vector(0, 0, math.Rand(20, 100)))
            particle:SetLifeTime(0)
            particle:SetDieTime(math.Rand(0.8, 1.6))
            particle:SetStartAlpha(math.Rand(180, 255))
            particle:SetEndAlpha(0)
            particle:SetStartSize(math.Rand(35, 65))
            particle:SetEndSize(math.Rand(110, 180))
            particle:SetRoll(math.Rand(0, 360))
            particle:SetRollDelta(math.Rand(-1, 1))
            particle:SetColor(0, 0, 0)
            particle:SetAirResistance(100)
            particle:SetGravity(Vector(0, 0, math.Rand(20, 60)))

        end

    end

    for i = 1, 30 do

        local particle = self.Emitter:Add("particle/particle_smokegrenade", self.StartPos + VectorRand() * 35)

        if particle then

            particle:SetVelocity(VectorRand() * math.Rand(20, 90) + Vector(0, 0, math.Rand(10, 60)))
            particle:SetLifeTime(0)
            particle:SetDieTime(math.Rand(0.5, 1.1))
            particle:SetStartAlpha(math.Rand(100, 200))
            particle:SetEndAlpha(0)
            particle:SetStartSize(math.Rand(20, 40))
            particle:SetEndSize(math.Rand(65, 110))
            particle:SetRoll(math.Rand(0, 360))
            particle:SetRollDelta(math.Rand(-1, 1))
            particle:SetColor(0, 0, 0)
            particle:SetAirResistance(120)
            particle:SetGravity(Vector(0, 0, math.Rand(10, 40)))

        end

    end

    self.Emitter:Finish()

    self:SetRenderBounds(
        Vector(-300, -300, -300),
        Vector(300, 300, 300)
    )

end

function EFFECT:Think()

    return CurTime() - self.StartTime < self.Duration

end

function EFFECT:Render()
end

effects.Register(EFFECT, "valem_pillarchase_recode_black_smokeburst")










local EFFECT = {}

function EFFECT:Init(data)

    self.StartTime = CurTime()
    self.Lifetime = data:GetRadius()
    self.Radius = data:GetScale()

    self.FadeInDuration = 0.6
    self.FadeOutDuration = 1

    self.FollowEntity = data:GetEntity()
    self.Bone = data:GetMagnitude()

    self.Origin = data:GetOrigin()

    self.SharpMaterial = Material("icons/pillarchase/white_arc_transparent.png", "smooth")
    self.GlowMaterial = Material("icons/pillarchase/soft_glow_arc.png", "smooth")

    self.Arcs = {}

    self.ArcCount = 6

    for i = 1, self.ArcCount do

        self.Arcs[i] = {
            StartTime = CurTime() - math.Rand(0, 2),
            Lifetime = math.Rand(2, 4),

            Rotation = math.Rand(0, 360),
            RotationSpeed = math.Rand(140, 280) * (math.random(1, 2) == 1 and -1 or 1),

            GlowRotation = math.Rand(0, 360),
            GlowRotationSpeed = math.Rand(100, 200) * (math.random(1, 2) == 1 and -1 or 1),

            Size = math.Rand(130, 230) * self.Radius,
            GlowSize = math.Rand(170, 280) * self.Radius
        }

    end

    self:SetRenderBounds(
        Vector(-350, -350, -350),
        Vector(350, 350, 350)
    )

end

function EFFECT:Think()

    local elapsed = CurTime() - self.StartTime

    if elapsed >= self.Lifetime + self.FadeOutDuration then
        return false
    end

    if not IsValid(self.FollowEntity) then
        return false
    end

    local boneMatrix = self.FollowEntity:GetBoneMatrix(self.Bone)

    if boneMatrix then
        self.Origin = boneMatrix:GetTranslation()
    else
        self.Origin = self.FollowEntity:GetPos()
    end

    self:SetPos(self.FollowEntity:GetPos())

    return true

end

function EFFECT:Render()

    local time = CurTime()
    local pos = self.Origin

    local camAngle = EyeAngles()

    local effectElapsed = time - self.StartTime

    -- Global fade in
    local fadeIn = math.Clamp(effectElapsed / self.FadeInDuration, 0, 1)
    fadeIn = fadeIn * fadeIn * (3 - 2 * fadeIn)

    -- Global fade out
    local effectFade = 1

    if effectElapsed >= self.Lifetime then

        local fadeProgress = math.Clamp(
            (effectElapsed - self.Lifetime) / self.FadeOutDuration,
            0,
            1
        )

        fadeProgress = fadeProgress * fadeProgress * (3 - 2 * fadeProgress)

        effectFade = 1 - fadeProgress

    end

    local globalAlpha = fadeIn * effectFade

    for i, v in ipairs(self.Arcs) do

        local elapsed = time - v.StartTime

        if elapsed >= v.Lifetime and effectFade > 0 then

            v.StartTime = time
            v.Lifetime = math.Rand(2, 4)

            v.Rotation = math.Rand(0, 360)
            v.RotationSpeed = math.Rand(140, 280) * (math.random(1, 2) == 1 and -1 or 1)

            v.GlowRotation = math.Rand(0, 360)
            v.GlowRotationSpeed = math.Rand(100, 200) * (math.random(1, 2) == 1 and -1 or 1)

            v.Size = math.Rand(130, 230) * self.Radius
            v.GlowSize = math.Rand(170, 280) * self.Radius

            elapsed = 0

        end

        local arcFadeIn = math.Clamp(elapsed / 0.6, 0, 1)
        local arcFadeOut = math.Clamp((v.Lifetime - elapsed) / 0.8, 0, 1)

        arcFadeIn = arcFadeIn * arcFadeIn * (3 - 2 * arcFadeIn)
        arcFadeOut = arcFadeOut * arcFadeOut * (3 - 2 * arcFadeOut)

        local alpha = math.min(arcFadeIn, arcFadeOut) * globalAlpha

        local pulse = math.sin(time * 3 + i) * 8

        local sharpRotation = v.Rotation + elapsed * v.RotationSpeed
        local glowRotation = v.GlowRotation + elapsed * v.GlowRotationSpeed

        render.SetMaterial(self.GlowMaterial)

        render.DrawQuadEasy(
            pos,
            camAngle:Forward() * -1,
            v.GlowSize + pulse,
            v.GlowSize + pulse,
            Color(255*0.85, 105*0.5, 105*0.5, 220 * alpha),
            glowRotation
        )

        render.SetMaterial(self.SharpMaterial)

        render.DrawQuadEasy(
            pos,
            camAngle:Forward() * -1,
            v.Size + pulse,
            v.Size + pulse,
            Color(255, 105, 105, 255 * alpha),
            sharpRotation
        )

    end

end

effects.Register(EFFECT, "valem_telekenesis_pcr")
