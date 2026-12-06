local EFFECT = {}

function EFFECT:Init(data)

    self.Origin = data:GetOrigin()

    self.Emitter = ParticleEmitter(self.Origin)

    self:SetRenderBounds(
        Vector(-1500, -1500, -1500),
        Vector(1500, 1500, 1500)
    )

    for i = 1, 150 do

        local dir = VectorRand():GetNormalized()

        local particle = self.Emitter:Add(
            "sprites/light_glow02_add",
            self.Origin
        )

        if particle then
            particle:SetVelocity(dir * math.Rand(400, 1400))
            particle:SetDieTime(math.Rand(0.5, 1.5))

            particle:SetStartAlpha(255)
            particle:SetEndAlpha(0)

            particle:SetStartSize(math.Rand(30, 75))
            particle:SetEndSize(0)

            particle:SetColor(
                math.random(100, 190),
                math.random(0, 60),
                255
            )

            particle:SetAirResistance(150)
            particle:SetGravity(Vector(0, 0, 0))
            particle:SetCollide(false)
        end
    end

    for i = 1, 100 do

        local dir = VectorRand():GetNormalized()

        local particle = self.Emitter:Add(
            "effects/spark",
            self.Origin
        )

        if particle then
            particle:SetVelocity(dir * math.Rand(700, 1800))
            particle:SetDieTime(math.Rand(0.3, 0.9))

            particle:SetStartAlpha(255)
            particle:SetEndAlpha(0)

            particle:SetStartSize(math.Rand(8, 22))
            particle:SetEndSize(0)

            particle:SetColor(180, 70, 255)

            particle:SetAirResistance(80)
            particle:SetGravity(Vector(0, 0, 0))
            particle:SetCollide(false)
        end
    end

    for i = 1, 35 do

        local particle = self.Emitter:Add(
            "sprites/light_glow02_add",
            self.Origin
        )

        if particle then
            particle:SetVelocity(VectorRand() * math.Rand(50, 300))
            particle:SetDieTime(math.Rand(0.15, 0.4))

            particle:SetStartAlpha(255)
            particle:SetEndAlpha(0)

            particle:SetStartSize(math.Rand(80, 160))
            particle:SetEndSize(0)

            particle:SetColor(220, 170, 255)

            particle:SetAirResistance(100)
            particle:SetGravity(Vector(0, 0, 0))
        end
    end

    for i = 1, 100 do

        local dir = VectorRand():GetNormalized()

        local particle = self.Emitter:Add(
            "particle/particle_smokegrenade",
            self.Origin
        )

        if particle then
            particle:SetVelocity(dir * math.Rand(500, 1200) + Vector(0, 0, math.Rand(100, 500)))
            particle:SetDieTime(math.Rand(0.8, 2))

            particle:SetStartAlpha(255)
            particle:SetEndAlpha(0)

            particle:SetStartSize(math.Rand(12, 35))
            particle:SetEndSize(math.Rand(5, 15))

            particle:SetColor(
                math.random(90, 150),
                0,
                math.random(180, 255)
            )

            particle:SetAirResistance(60)
            particle:SetGravity(Vector(0, 0, -600))
            particle:SetCollide(true)
            particle:SetBounce(0.3)
        end
    end

    for i = 1, 180 do

        local dir = VectorRand():GetNormalized()

        local particle = self.Emitter:Add(
            "effects/splashwake1",
            self.Origin
        )

        if particle then
            particle:SetVelocity(dir * math.Rand(700, 1600) + Vector(0, 0, math.Rand(100, 400)))
            particle:SetDieTime(math.Rand(0.4, 1.2))

            particle:SetStartAlpha(255)
            particle:SetEndAlpha(0)

            particle:SetStartSize(math.Rand(5, 18))
            particle:SetEndSize(0)

            particle:SetColor(150, 20, 255)

            particle:SetAirResistance(80)
            particle:SetGravity(Vector(0, 0, -700))
            particle:SetCollide(true)
            particle:SetBounce(0.4)
        end
    end

    for i = 1, 45 do

        local dir = VectorRand():GetNormalized()

        local particle = self.Emitter:Add(
            "particle/particle_smokegrenade",
            self.Origin
        )

        if particle then
            particle:SetVelocity(dir * math.Rand(250, 700))
            particle:SetDieTime(math.Rand(1, 2))

            particle:SetStartAlpha(255)
            particle:SetEndAlpha(0)

            particle:SetStartSize(math.Rand(35, 65))
            particle:SetEndSize(0)

            particle:SetColor(110, 0, 200)

            particle:SetAirResistance(120)
            particle:SetGravity(Vector(0, 0, -450))
            particle:SetCollide(true)
            particle:SetBounce(0.2)
        end
    end

    if self.Emitter then
        self.Emitter:Finish()
    end

end

function EFFECT:Think()
    return false
end

function EFFECT:Render()
end

function EFFECT:OnRemove()
end

effects.Register(EFFECT, "stricken_custard_explode_pcr")





local EFFECT = {}

function EFFECT:Init(data)

    self.Origin = data:GetOrigin()

    self.Emitter = ParticleEmitter(self.Origin)

    self:SetRenderBounds(
        Vector(-3000, -3000, -3000),
        Vector(3000, 3000, 3000)
    )

    for i = 1, 300 do

        local dir = VectorRand():GetNormalized()

        local particle = self.Emitter:Add(
            "sprites/light_glow02_add",
            self.Origin
        )

        if particle then
            particle:SetVelocity(dir * math.Rand(800, 2800))
            particle:SetDieTime(math.Rand(0.7, 2))

            particle:SetStartAlpha(255)
            particle:SetEndAlpha(0)

            particle:SetStartSize(math.Rand(70, 180))
            particle:SetEndSize(0)

            particle:SetColor(
                math.random(100, 190),
                math.random(0, 60),
                255
            )

            particle:SetAirResistance(150)
            particle:SetGravity(Vector(0, 0, 0))
            particle:SetCollide(false)
        end
    end

    for i = 1, 200 do

        local dir = VectorRand():GetNormalized()

        local particle = self.Emitter:Add(
            "effects/spark",
            self.Origin
        )

        if particle then
            particle:SetVelocity(dir * math.Rand(1200, 3500))
            particle:SetDieTime(math.Rand(0.5, 1.4))

            particle:SetStartAlpha(255)
            particle:SetEndAlpha(0)

            particle:SetStartSize(math.Rand(18, 45))
            particle:SetEndSize(0)

            particle:SetColor(180, 70, 255)

            particle:SetAirResistance(80)
            particle:SetGravity(Vector(0, 0, 0))
            particle:SetCollide(false)
        end
    end

    for i = 1, 70 do

        local particle = self.Emitter:Add(
            "sprites/light_glow02_add",
            self.Origin
        )

        if particle then
            particle:SetVelocity(VectorRand() * math.Rand(100, 600))
            particle:SetDieTime(math.Rand(0.25, 0.7))

            particle:SetStartAlpha(255)
            particle:SetEndAlpha(0)

            particle:SetStartSize(math.Rand(180, 350))
            particle:SetEndSize(0)

            particle:SetColor(220, 170, 255)

            particle:SetAirResistance(100)
            particle:SetGravity(Vector(0, 0, 0))
        end
    end

    for i = 1, 200 do

        local dir = VectorRand():GetNormalized()

        local particle = self.Emitter:Add(
            "particle/particle_smokegrenade",
            self.Origin
        )

        if particle then
            particle:SetVelocity(dir * math.Rand(900, 2200) + Vector(0, 0, math.Rand(200, 900)))
            particle:SetDieTime(math.Rand(1.2, 3))

            particle:SetStartAlpha(255)
            particle:SetEndAlpha(0)

            particle:SetStartSize(math.Rand(30, 90))
            particle:SetEndSize(math.Rand(15, 40))

            particle:SetColor(
                math.random(90, 150),
                0,
                math.random(180, 255)
            )

            particle:SetAirResistance(60)
            particle:SetGravity(Vector(0, 0, -600))
            particle:SetCollide(true)
            particle:SetBounce(0.3)
        end
    end

    for i = 1, 360 do

        local dir = VectorRand():GetNormalized()

        local particle = self.Emitter:Add(
            "effects/splashwake1",
            self.Origin
        )

        if particle then
            particle:SetVelocity(dir * math.Rand(1200, 3200) + Vector(0, 0, math.Rand(200, 800)))
            particle:SetDieTime(math.Rand(0.6, 1.8))

            particle:SetStartAlpha(255)
            particle:SetEndAlpha(0)

            particle:SetStartSize(math.Rand(12, 40))
            particle:SetEndSize(0)

            particle:SetColor(150, 20, 255)

            particle:SetAirResistance(80)
            particle:SetGravity(Vector(0, 0, -700))
            particle:SetCollide(true)
            particle:SetBounce(0.4)
        end
    end

    for i = 1, 90 do

        local dir = VectorRand():GetNormalized()

        local particle = self.Emitter:Add(
            "particle/particle_smokegrenade",
            self.Origin
        )

        if particle then
            particle:SetVelocity(dir * math.Rand(500, 1200))
            particle:SetDieTime(math.Rand(1.5, 3))

            particle:SetStartAlpha(255)
            particle:SetEndAlpha(0)

            particle:SetStartSize(math.Rand(70, 150))
            particle:SetEndSize(0)

            particle:SetColor(110, 0, 200)

            particle:SetAirResistance(120)
            particle:SetGravity(Vector(0, 0, -450))
            particle:SetCollide(true)
            particle:SetBounce(0.2)
        end
    end

    if self.Emitter then
        self.Emitter:Finish()
    end

end

function EFFECT:Think()
    return false
end

function EFFECT:Render()
end

function EFFECT:OnRemove()
end

effects.Register(EFFECT, "stricken_custard_busrt_pcr")





local EFFECT = {}

function EFFECT:Init(data)

    self.Entity = data:GetEntity()

    if not IsValid(self.Entity) then return end

    self.HeadBone = self.Entity:LookupBone("Head")

    if not self.HeadBone then return end

    self.Duration = 1.4
    self.StartTime = CurTime()
    self.NextWave = 0

    self.WaveInterval = 0.12
    self.WaveSpeed = 180
    self.WaveLifetime = 0.7

    self.WaveSize = 2

    self.Waves = {}
    self.FinishedSpawning = false

    self:SetRenderBounds(
        Vector(-300, -300, -300),
        Vector(300, 300, 300)
    )

end

function EFFECT:Think()

    if not IsValid(self.Entity) then return false end

    if CurTime() - self.StartTime >= self.Duration then
        self.FinishedSpawning = true
    end

    if not self.FinishedSpawning then

        local headPos, headAng = self.Entity:GetBonePosition(self.HeadBone)

        if headPos and headAng then

            self.HeadPos = headPos
            self.HeadAng = headAng

            if CurTime() >= self.NextWave then

                self.NextWave = CurTime() + self.WaveInterval

                table.insert(self.Waves, {
                    Pos = headPos,
                    Ang = headAng,
                    StartTime = CurTime(),
                    Alpha = 255
                })

            end

        end

    end

    for i = #self.Waves, 1, -1 do

        local wave = self.Waves[i]

        local progress = (CurTime() - wave.StartTime) / self.WaveLifetime

        if progress >= 1 then
            table.remove(self.Waves, i)
        else
            wave.Alpha = 255 * (1 - progress)
            wave.Pos = wave.Pos + wave.Ang:Up() * self.WaveSpeed * FrameTime()
        end

    end

    if self.FinishedSpawning and #self.Waves <= 0 then
        return false
    end

    return true

end

function EFFECT:Render()

    render.CullMode(MATERIAL_CULLMODE_NONE)

    render.SetMaterial(Material("icons/pillarchase/stricken_shockwave"))

    for _, wave in ipairs(self.Waves) do

        local progress = (CurTime() - wave.StartTime) / self.WaveLifetime

        local size = self.WaveSize * (1 + progress * 100)

        render.DrawQuadEasy(
            wave.Pos,
            wave.Ang:Up(),
            size,
            size,
            Color(255, 255, 255, wave.Alpha*0.75),
            0
        )

    end

    render.CullMode(MATERIAL_CULLMODE_CCW)

end

function EFFECT:OnRemove()
end

effects.Register(EFFECT, "stricken_kill_shockwave")





















local EFFECT = {}

function EFFECT:Init(data)

    self.Origin = data:GetOrigin()

    self.StartTime = CurTime()

    self.Rocks = {}
    self.Dust = {}
    self.Debris = {}
    self.Dirt = {}
    self.Smoke = {}
    self.Fragments = {}

    self:SetRenderBounds(
        Vector(-700, -700, -700),
        Vector(700, 700, 700)
    )

    for i = 1, 35 do

        local direction = VectorRand()
        direction.z = math.Rand(0.2, 1)
        direction:Normalize()

        table.insert(self.Rocks, {
            Pos = self.Origin + VectorRand() * 12,
            Velocity = direction * math.Rand(300, 750),
            Angle = AngleRand(),
            AngularVelocity = AngleRand() * math.Rand(2, 6),
            Size = math.Rand(5, 16),
            StartTime = CurTime(),
            Lifetime = math.Rand(1.2, 2.5),
            Alpha = 255
        })

    end

    for i = 1, 65 do

        local direction = VectorRand()
        direction.z = math.Rand(0.2, 1)
        direction:Normalize()

        table.insert(self.Fragments, {
            Pos = self.Origin + VectorRand() * 15,
            Velocity = direction * math.Rand(200, 600),
            Angle = AngleRand(),
            AngularVelocity = AngleRand() * math.Rand(3, 8),
            Size = math.Rand(2, 7),
            StartTime = CurTime(),
            Lifetime = math.Rand(0.7, 1.8),
            Alpha = 255
        })

    end

    for i = 1, 55 do

        local direction = VectorRand()
        direction.z = math.Rand(0.1, 0.6)
        direction:Normalize()

        table.insert(self.Dust, {
            Pos = self.Origin + VectorRand() * 20,
            Velocity = direction * math.Rand(60, 250),
            Size = math.Rand(30, 70),
            MaxSize = math.Rand(120, 240),
            StartTime = CurTime(),
            Lifetime = math.Rand(1.2, 2.5),
            Alpha = math.Rand(100, 180)
        })

    end

    for i = 1, 65 do

        local direction = VectorRand()
        direction.z = math.Rand(0.4, 1)
        direction:Normalize()

        table.insert(self.Dirt, {
            Pos = self.Origin + VectorRand() * 8,
            Velocity = direction * math.Rand(150, 500),
            Angle = AngleRand(),
            AngularVelocity = AngleRand() * math.Rand(3, 9),
            Size = math.Rand(2, 8),
            StartTime = CurTime(),
            Lifetime = math.Rand(0.8, 1.8),
            Alpha = 255
        })

    end

    for i = 1, 100 do

        local direction = VectorRand()
        direction.z = math.Rand(0.2, 1)
        direction:Normalize()

        table.insert(self.Debris, {
            Pos = self.Origin + VectorRand() * 10,
            Velocity = direction * math.Rand(200, 650),
            Size = math.Rand(1, 3),
            StartTime = CurTime(),
            Lifetime = math.Rand(0.5, 1.3),
            Alpha = 255
        })

    end

    for i = 1, 25 do

        local direction = VectorRand()
        direction.z = math.Rand(0.5, 1)
        direction:Normalize()

        table.insert(self.Smoke, {
            Pos = self.Origin + VectorRand() * 15,
            Velocity = direction * math.Rand(20, 100),
            Size = math.Rand(40, 80),
            MaxSize = math.Rand(150, 280),
            StartTime = CurTime(),
            Lifetime = math.Rand(1.5, 3),
            Alpha = math.Rand(60, 120)
        })

    end

    util.ScreenShake(
        self.Origin,
        12,
        8,
        0.8,
        700
    )

end

function EFFECT:Think()

    local currentTime = CurTime()
    local frametime = FrameTime()

    for i = #self.Rocks, 1, -1 do

        local rock = self.Rocks[i]
        local progress = (currentTime - rock.StartTime) / rock.Lifetime

        if progress >= 1 then
            table.remove(self.Rocks, i)
        else

            rock.Velocity.z = rock.Velocity.z - 600 * frametime
            rock.Pos = rock.Pos + rock.Velocity * frametime
            rock.Angle = rock.Angle + rock.AngularVelocity * frametime

            rock.Alpha = 255 * (1 - math.max(0, (progress - 0.75) / 0.25))

        end

    end

    for i = #self.Fragments, 1, -1 do

        local fragment = self.Fragments[i]
        local progress = (currentTime - fragment.StartTime) / fragment.Lifetime

        if progress >= 1 then
            table.remove(self.Fragments, i)
        else

            fragment.Velocity.z = fragment.Velocity.z - 700 * frametime
            fragment.Pos = fragment.Pos + fragment.Velocity * frametime
            fragment.Angle = fragment.Angle + fragment.AngularVelocity * frametime

            fragment.Alpha = 255 * (1 - progress)

        end

    end

    for i = #self.Dust, 1, -1 do

        local dust = self.Dust[i]
        local progress = (currentTime - dust.StartTime) / dust.Lifetime

        if progress >= 1 then
            table.remove(self.Dust, i)
        else

            dust.Pos = dust.Pos + dust.Velocity * frametime
            dust.Velocity = dust.Velocity * 0.97

            dust.Size = Lerp(frametime * 2, dust.Size, dust.MaxSize)
            dust.Alpha = (1 - progress) * 160

        end

    end

    for i = #self.Dirt, 1, -1 do

        local dirt = self.Dirt[i]
        local progress = (currentTime - dirt.StartTime) / dirt.Lifetime

        if progress >= 1 then
            table.remove(self.Dirt, i)
        else

            dirt.Velocity.z = dirt.Velocity.z - 650 * frametime
            dirt.Pos = dirt.Pos + dirt.Velocity * frametime
            dirt.Angle = dirt.Angle + dirt.AngularVelocity * frametime

            dirt.Alpha = 255 * (1 - progress)

        end

    end

    for i = #self.Debris, 1, -1 do

        local debris = self.Debris[i]
        local progress = (currentTime - debris.StartTime) / debris.Lifetime

        if progress >= 1 then
            table.remove(self.Debris, i)
        else

            debris.Velocity.z = debris.Velocity.z - 800 * frametime
            debris.Pos = debris.Pos + debris.Velocity * frametime

            debris.Alpha = 255 * (1 - progress)

        end

    end

    for i = #self.Smoke, 1, -1 do

        local smoke = self.Smoke[i]
        local progress = (currentTime - smoke.StartTime) / smoke.Lifetime

        if progress >= 1 then
            table.remove(self.Smoke, i)
        else

            smoke.Pos = smoke.Pos + smoke.Velocity * frametime
            smoke.Velocity = smoke.Velocity * 0.985

            smoke.Size = Lerp(frametime * 1.5, smoke.Size, smoke.MaxSize)
            smoke.Alpha = (1 - progress) * 100

        end

    end

    return #self.Rocks > 0
        or #self.Fragments > 0
        or #self.Dust > 0
        or #self.Dirt > 0
        or #self.Debris > 0
        or #self.Smoke > 0

end

function EFFECT:Render()

    render.SetMaterial(Material("particle/particle_smokegrenade"))

    for _, smoke in ipairs(self.Smoke) do

        render.DrawSprite(
            smoke.Pos,
            smoke.Size,
            smoke.Size,
            Color(75, 70, 65, smoke.Alpha)
        )

    end

    render.SetMaterial(Material("particle/particle_smokegrenade"))

    for _, dust in ipairs(self.Dust) do

        render.DrawSprite(
            dust.Pos,
            dust.Size,
            dust.Size,
            Color(145, 130, 110, dust.Alpha)
        )

    end

    render.SetColorMaterial()

    for _, rock in ipairs(self.Rocks) do

        local size = rock.Size

        render.DrawBox(
            rock.Pos,
            rock.Angle,
            Vector(-size, -size, -size),
            Vector(size, size, size),
            Color(100, 95, 85, rock.Alpha)
        )

    end

    for _, fragment in ipairs(self.Fragments) do

        local size = fragment.Size

        render.DrawBox(
            fragment.Pos,
            fragment.Angle,
            Vector(-size, -size, -size),
            Vector(size, size, size),
            Color(115, 105, 90, fragment.Alpha)
        )

    end

    for _, dirt in ipairs(self.Dirt) do

        local size = dirt.Size

        render.DrawBox(
            dirt.Pos,
            dirt.Angle,
            Vector(-size, -size, -size),
            Vector(size, size, size),
            Color(75, 55, 35, dirt.Alpha)
        )

    end

    for _, debris in ipairs(self.Debris) do

        local size = debris.Size

        render.DrawBox(
            debris.Pos,
            Angle(0, 0, 0),
            Vector(-size, -size, -size),
            Vector(size, size, size),
            Color(85, 75, 60, debris.Alpha)
        )

    end

end

function EFFECT:OnRemove()
end

effects.Register(EFFECT, "stricken_rubble_burst")


local EFFECT = {}

function EFFECT:Init(data)

    self.Origin = data:GetOrigin()

    self.StartTime = CurTime()

    self.Rocks = {}
    self.Dust = {}
    self.Debris = {}
    self.Rings = {}

    self:SetRenderBounds(
        Vector(-800, -800, -400),
        Vector(800, 800, 800)
    )

    util.ScreenShake(self.Origin, 18, 12, 1, 900)

    self:EmitSound("physics/concrete/break_concrete_01.wav", 90, math.random(85, 105), 1)
    self:EmitSound("physics/concrete/break_concrete_02.wav", 85, math.random(90, 110), 0.9)

    -- Ground shockwaves
    for i = 1, 4 do

        table.insert(self.Rings, {
            Size = 20,
            MaxSize = 250 + i * 100,
            StartTime = CurTime() + (i - 1) * 0.08,
            Lifetime = 0.65,
            Alpha = 255
        })

    end

    -- Large rubble
    for i = 1, 35 do

        local direction = VectorRand()
        direction.z = math.Rand(0.25, 0.8)
        direction:Normalize()

        table.insert(self.Rocks, {
            Pos = self.Origin + Vector(0, 0, 5) + VectorRand() * 15,
            Velocity = direction * math.Rand(250, 750),
            Angle = AngleRand(),
            AngularVelocity = AngleRand() * math.Rand(2, 7),
            Size = math.Rand(5, 16),
            StartTime = CurTime(),
            Lifetime = math.Rand(1, 2.5),
            Alpha = 255
        })

    end

    -- Dirt and smaller debris
    for i = 1, 100 do

        local direction = VectorRand()
        direction.z = math.Rand(0.1, 0.9)
        direction:Normalize()

        table.insert(self.Debris, {
            Pos = self.Origin + Vector(0, 0, 5) + VectorRand() * 10,
            Velocity = direction * math.Rand(150, 550),
            Angle = AngleRand(),
            AngularVelocity = AngleRand() * math.Rand(2, 8),
            Size = math.Rand(1, 5),
            StartTime = CurTime(),
            Lifetime = math.Rand(0.6, 1.5),
            Alpha = 255,
            Color = math.random(1, 3)
        })

    end

    -- Ground dust blast
    for i = 1, 65 do

        local direction = VectorRand()
        direction.z = math.Rand(0, 0.35)
        direction:Normalize()

        table.insert(self.Dust, {
            Pos = self.Origin + Vector(0, 0, math.Rand(0, 15)),
            Velocity = direction * math.Rand(100, 350),
            Size = math.Rand(35, 65),
            MaxSize = math.Rand(120, 250),
            StartTime = CurTime(),
            Lifetime = math.Rand(1, 2),
            Alpha = math.Rand(100, 180)
        })

    end

end

function EFFECT:Think()

    local currentTime = CurTime()
    local frametime = FrameTime()

    -- Shockwave rings
    for i = #self.Rings, 1, -1 do

        local ring = self.Rings[i]

        local progress = (currentTime - ring.StartTime) / ring.Lifetime

        if progress >= 1 then
            table.remove(self.Rings, i)
        else

            ring.Size = Lerp(progress, 20, ring.MaxSize)
            ring.Alpha = 255 * (1 - progress)

        end

    end

    -- Large rocks
    for i = #self.Rocks, 1, -1 do

        local rock = self.Rocks[i]
        local progress = (currentTime - rock.StartTime) / rock.Lifetime

        if progress >= 1 then
            table.remove(self.Rocks, i)
        else

            rock.Velocity.z = rock.Velocity.z - 650 * frametime
            rock.Pos = rock.Pos + rock.Velocity * frametime
            rock.Angle = rock.Angle + rock.AngularVelocity * frametime

            rock.Alpha = 255 * (1 - math.max(0, (progress - 0.75) / 0.25))

        end

    end

    -- Small debris
    for i = #self.Debris, 1, -1 do

        local debris = self.Debris[i]
        local progress = (currentTime - debris.StartTime) / debris.Lifetime

        if progress >= 1 then
            table.remove(self.Debris, i)
        else

            debris.Velocity.z = debris.Velocity.z - 700 * frametime
            debris.Pos = debris.Pos + debris.Velocity * frametime
            debris.Angle = debris.Angle + debris.AngularVelocity * frametime

            debris.Alpha = 255 * (1 - progress)

        end

    end

    -- Dust
    for i = #self.Dust, 1, -1 do

        local dust = self.Dust[i]
        local progress = (currentTime - dust.StartTime) / dust.Lifetime

        if progress >= 1 then
            table.remove(self.Dust, i)
        else

            dust.Pos = dust.Pos + dust.Velocity * frametime
            dust.Velocity = dust.Velocity * 0.96

            dust.Size = Lerp(frametime * 2, dust.Size, dust.MaxSize)
            dust.Alpha = (1 - progress) * 150

        end

    end

    return #self.Rings > 0
        or #self.Rocks > 0
        or #self.Debris > 0
        or #self.Dust > 0

end

function EFFECT:Render()

    -- Ground shockwave rings
    render.SetMaterial(Material("effects/select_ring"))

    for _, ring in ipairs(self.Rings) do

        render.DrawQuadEasy(
            self.Origin + Vector(0, 0, 3),
            Vector(0, 0, 1),
            ring.Size,
            ring.Size,
            Color(255, 255, 255, ring.Alpha),
            0
        )

    end

    -- Dust clouds
    render.SetMaterial(Material("particle/particle_smokegrenade"))

    for _, dust in ipairs(self.Dust) do

        render.DrawSprite(
            dust.Pos,
            dust.Size,
            dust.Size,
            Color(145, 130, 110, dust.Alpha)
        )

    end

    -- Rocks and debris
    render.SetColorMaterial()

    for _, rock in ipairs(self.Rocks) do

        local size = rock.Size

        render.DrawBox(
            rock.Pos,
            rock.Angle,
            Vector(-size, -size, -size),
            Vector(size, size, size),
            Color(100, 95, 85, rock.Alpha)
        )

    end

    for _, debris in ipairs(self.Debris) do

        local size = debris.Size

        local color = Color(85, 65, 45, debris.Alpha)

        if debris.Color == 2 then
            color = Color(110, 100, 85, debris.Alpha)
        elseif debris.Color == 3 then
            color = Color(65, 60, 55, debris.Alpha)
        end

        render.DrawBox(
            debris.Pos,
            debris.Angle,
            Vector(-size, -size, -size),
            Vector(size, size, size),
            color
        )

    end

end

function EFFECT:OnRemove()
end

effects.Register(EFFECT, "stricken_ground_pound")