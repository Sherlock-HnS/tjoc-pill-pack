local EFFECT = {}

function EFFECT:Init(data)
    self.Position = data:GetOrigin()
    self.StartTime = CurTime()
    self.LifeTime = 0.5
    self.Particles = {}

    for i = 1, 50 do
        local particle = {}

        particle.Pos = self.Position + VectorRand() * math.Rand(0, 20)
        particle.Velocity = VectorRand() * math.Rand(100, 300)*0.3 + Vector(0, 0, math.Rand(80, 200)*0.3)
        particle.Size = math.Rand(30, 80)
        particle.Alpha = math.Rand(180, 255)
        particle.LifeTime = math.Rand(0.2, 0.5)
        particle.StartTime = CurTime()

        table.insert(self.Particles, particle)
    end

    local emitter = ParticleEmitter(self.Position)

    for i = 1, 35 do
        local spark = emitter:Add("sprites/light_glow02_add", self.Position + VectorRand() * 8)

        if spark then
            spark:SetVelocity(VectorRand() * math.Rand(150, 350) + Vector(0, 0, math.Rand(50, 150)))
            spark:SetDieTime(math.Rand(0.15, 0.3))
            spark:SetStartAlpha(255)
            spark:SetEndAlpha(0)
            spark:SetStartSize(math.Rand(6, 12))
            spark:SetEndSize(0)
            spark:SetColor(255, 40, 200)
            spark:SetAirResistance(80)
            spark:SetGravity(Vector(0, 0, -200))
            spark:SetCollide(false)
        end
    end

    emitter:Finish()
end

function EFFECT:Think()
    local Cur = CurTime()

    for i = #self.Particles, 1, -1 do
        local particle = self.Particles[i]
        local elapsed = Cur - particle.StartTime

        if elapsed >= particle.LifeTime then
            table.remove(self.Particles, i)
        else
            particle.Pos = particle.Pos + particle.Velocity * FrameTime()
            particle.Velocity = particle.Velocity * 0.96 + Vector(0, 0, 15) * FrameTime()
            particle.Size = particle.Size + 100 * FrameTime()
            particle.Alpha = 255 * (1 - elapsed / particle.LifeTime)
        end
    end

    return #self.Particles > 0
end

function EFFECT:Render()
    render.SetMaterial(Material("particle/particle_smokegrenade"))

    for _, particle in ipairs(self.Particles) do
        render.DrawSprite(
            particle.Pos,
            particle.Size,
            particle.Size,
            Color(255, 255, 255, particle.Alpha)
        )
    end
end

effects.Register(EFFECT, "agatha_effects_pcr_poof")