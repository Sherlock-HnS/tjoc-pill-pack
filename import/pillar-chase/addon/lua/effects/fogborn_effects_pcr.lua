local EFFECT = {}

local ElectricityMaterial = Material("cable/blue_elec")
local SparkMaterial = Material("sprites/light_glow02_add")

function EFFECT:Init(data)

    self.Entity = data:GetEntity()

    self.Sparks = {}
    self.NextSpark = CurTime()

    self.FadeOut = false
    self.FadeStart = 0
    self.FadeDuration = 0.8
    self.FadePower = 1

    self:SetPos(self.Entity:GetPos())

    self:SetRenderBounds(
        Vector(-1500, -1500, -1500),
        Vector(1500, 1500, 1500)
    )

end

function EFFECT:Think()

    if not IsValid(self.Entity) then return false end

    self:SetPos(self.Entity:GetPos())

    if self.Entity:GetNW2Float("fogborn_eletricuted_pc2_status_vfx") < CurTime() and not self.FadeOut then
        self.FadeOut = true
        self.FadeStart = CurTime()
    end

    if self.FadeOut then

        self.FadePower = math.Clamp(
            1 - ((CurTime() - self.FadeStart) / self.FadeDuration),
            0,
            1
        )

        if self.FadePower <= 0 then
            return false
        end

    else

        self.FadePower = 1

    end

    local ent = self.Entity
    local boneCount = ent:GetBoneCount()

    if CurTime() >= self.NextSpark then

        self.NextSpark = CurTime() + math.Rand(0.025, 0.075)

        if boneCount > 0 and self.FadePower > 0.15 then

            local bone = math.random(0, boneCount - 1)
            local pos = ent:GetBonePosition(bone)

            if pos then

                table.insert(self.Sparks, {
                    Pos = pos,
                    StartPos = pos,
                    Velocity = VectorRand() * math.Rand(35, 100) * self.FadePower,
                    Size = math.Rand(2, 5),
                    DieTime = CurTime() + math.Rand(0.1, 0.25)
                })

            end

        end

    end

    for k = #self.Sparks, 1, -1 do

        local spark = self.Sparks[k]

        spark.Pos = spark.Pos + spark.Velocity * FrameTime()
        spark.Velocity = spark.Velocity * 0.92

        if CurTime() >= spark.DieTime then
            table.remove(self.Sparks, k)
        end

    end

    return true

end

function EFFECT:Render()

    local ent = self.Entity

    if not IsValid(ent) then return end

    local fade = self.FadePower or 1

    if fade <= 0 then return end

    local bonePositions = {}

    for i = 0, ent:GetBoneCount() - 1 do

        local pos = ent:GetBonePosition(i)

        if pos and pos ~= ent:GetPos() then
            table.insert(bonePositions, pos)
        end

    end

    if #bonePositions < 2 then return end

    local pulse = math.abs(math.sin(CurTime() * 14))
    local flicker = math.Rand(0.7, 1.2)

    render.SetMaterial(ElectricityMaterial)

    for i = 1, 12 do

        local startPos = bonePositions[math.random(#bonePositions)]
        local endPos = bonePositions[math.random(#bonePositions)]

        if startPos:Distance(endPos) > 5 then

            local segments = math.random(5, 9)
            local previousPos = startPos

            for j = 1, segments do

                local progress = j / segments

                local nextPos = LerpVector(progress, startPos, endPos)

                if j < segments then
                    nextPos = nextPos + VectorRand() * math.Rand(4, 16)
                end

                render.DrawBeam(
                    previousPos,
                    nextPos,
                    math.Rand(2, 4) * fade,
                    0,
                    1,
                    Color(20, 105, 255, 180 * fade)
                )

                render.DrawBeam(
                    previousPos,
                    nextPos,
                    math.Rand(0.5, 1.5) * fade,
                    0,
                    1,
                    Color(180, 225, 255, 255 * fade)
                )

                if math.random(1, 4) == 1 then

                    local branchEnd = nextPos + VectorRand() * math.Rand(8, 25)

                    render.DrawBeam(
                        nextPos,
                        branchEnd,
                        math.Rand(0.5, 1.5) * fade,
                        0,
                        1,
                        Color(80, 165, 255, 220 * fade)
                    )

                end

                previousPos = nextPos

            end

        end

    end

    render.SetMaterial(SparkMaterial)

    for i = 1, #bonePositions do

        local pos = bonePositions[i]

        if math.random(1, 3) == 1 then

            local size = math.Rand(5, 11) * flicker * fade

            render.DrawSprite(
                pos,
                size,
                size,
                Color(35, 125, 255, 100 * fade)
            )

            render.DrawSprite(
                pos,
                size * 0.45,
                size * 0.45,
                Color(190, 230, 255, 220 * fade)
            )

        end

    end

    render.SetMaterial(ElectricityMaterial)

    for _, spark in pairs(self.Sparks) do

        local fraction = math.Clamp(
            (spark.DieTime - CurTime()) / 0.25,
            0,
            1
        )

        local endPos = spark.Pos

        render.DrawBeam(
            spark.StartPos,
            endPos,
            spark.Size * fraction * fade,
            0,
            1,
            Color(45, 135, 255, 220 * fraction * fade)
        )

        render.DrawBeam(
            spark.StartPos,
            endPos,
            spark.Size * 0.35 * fraction * fade,
            0,
            1,
            Color(210, 240, 255, 255 * fraction * fade)
        )

    end

    render.SetMaterial(SparkMaterial)

    for _, spark in pairs(self.Sparks) do

        local fraction = math.Clamp(
            (spark.DieTime - CurTime()) / 0.25,
            0,
            1
        )

        local size = spark.Size * 2 * fraction * fade

        render.DrawSprite(
            spark.Pos,
            size,
            size,
            Color(60, 155, 255, 180 * fraction * fade)
        )

    end

end

function EFFECT:OnRemove()

    self.Sparks = {}

end

effects.Register(EFFECT, "fogborn_Staticbiosis_loop_target")









local EFFECT = {}

local ElectricityMaterial = Material("cable/redlaser")
local SparkMaterial = Material("sprites/light_glow02_add")

function EFFECT:Init(data)

    self.Entity = data:GetEntity()

    self.Sparks = {}
    self.Lightning = {}

    self.NextSpark = CurTime()
    self.NextLightning = CurTime()

    self.FadeOut = false
    self.FadeStart = 0
    self.FadeDuration = 0.8
    self.FadePower = 1

    self.Rotation = math.Rand(0, 360)
    self.Rotation2 = math.Rand(0, 360)

    self.Pulse = 0
    self.Burst = 0

    self:SetPos(self.Entity:GetPos())

    self:SetRenderBounds(
        Vector(-1500, -1500, -1500),
        Vector(1500, 1500, 1500)
    )

end

function EFFECT:GetHeadPosition()

    local ent = self.Entity

    if not IsValid(ent) then return self:GetPos() end

    local bone = ent:LookupBone("ValveBiped.Bip01_Head1")

    local pos = ent:WorldSpaceCenter()

    if bone then

        local bonePos = ent:GetBonePosition(bone)

        if bonePos then
            pos = bonePos
        end

    end

    return pos

end

function EFFECT:Think()

    if not IsValid(self.Entity) then return false end

    self:SetPos(self.Entity:GetPos())

    if self.Entity:GetNW2Float("fogborn_staring_pc2_status_vfx_stunned") <= CurTime() and not self.FadeOut then
        self.FadeOut = true
        self.FadeStart = CurTime()
    end

    if self.FadeOut then

        self.FadePower = math.Clamp(
            1 - ((CurTime() - self.FadeStart) / self.FadeDuration),
            0,
            1
        )

        if self.FadePower <= 0 then
            return false
        end

    else

        self.FadePower = 1

    end

    local ft = FrameTime()

    self.Rotation = self.Rotation + ft * 220
    self.Rotation2 = self.Rotation2 - ft * 370

    self.Pulse = math.abs(math.sin(CurTime() * 8))
    self.Burst = math.max(0, self.Burst - ft * 2)

    local headPos = self:GetHeadPosition()


    if CurTime() >= self.NextSpark then

        self.NextSpark = CurTime() + math.Rand(0.012, 0.035)

        if self.FadePower > 0.15 then

            for i = 1, math.random(1, 3) do

                local direction = VectorRand()

                table.insert(self.Sparks, {
                    Pos = headPos + direction * math.Rand(5, 25),
                    Velocity = direction * math.Rand(35, 110) + Vector(0, 0, math.Rand(10, 45)),
                    Size = math.Rand(2, 6),
                    DieTime = CurTime() + math.Rand(0.2, 0.65)
                })

            end

        end

    end


    if CurTime() >= self.NextLightning then

        self.NextLightning = CurTime() + math.Rand(0.025, 0.075)

        if self.FadePower > 0.15 then

            local startAngle = math.Rand(0, 360)
            local endAngle = startAngle + math.Rand(60, 180)

            local startRadius = math.Rand(10, 35)
            local endRadius = math.Rand(30, 65)

            local startPos = headPos + Vector(
                math.cos(math.rad(startAngle)) * startRadius,
                math.sin(math.rad(startAngle)) * startRadius,
                math.Rand(-5, 20)
            )

            local endPos = headPos + Vector(
                math.cos(math.rad(endAngle)) * endRadius,
                math.sin(math.rad(endAngle)) * endRadius,
                math.Rand(-20, 35)
            )

            local points = {}

            local segments = math.random(4, 7)

            for i = 0, segments do

                local fraction = i / segments

                local pos = LerpVector(fraction, startPos, endPos)

                if i ~= 0 and i ~= segments then
                    pos = pos + VectorRand() * math.Rand(3, 13)
                end

                table.insert(points, pos)

            end

            table.insert(self.Lightning, {
                Points = points,
                DieTime = CurTime() + math.Rand(0.045, 0.12),
                Width = math.Rand(2, 5)
            })

            if math.random(1, 5) == 1 then
                self.Burst = 1
            end

        end

    end


    for k = #self.Sparks, 1, -1 do

        local spark = self.Sparks[k]

        spark.Pos = spark.Pos + spark.Velocity * ft
        spark.Velocity = spark.Velocity * 0.96
        spark.Velocity = spark.Velocity - Vector(0, 0, 25) * ft

        if CurTime() >= spark.DieTime then
            table.remove(self.Sparks, k)
        end

    end


    for k = #self.Lightning, 1, -1 do

        if CurTime() >= self.Lightning[k].DieTime then
            table.remove(self.Lightning, k)
        end

    end

    return true

end

function EFFECT:Render()

    local ent = self.Entity

    if not IsValid(ent) then return end

    local fade = self.FadePower or 1

    if fade <= 0 then return end

    local headPos = self:GetHeadPosition() - Vector(0, 0, 15)

    local rotation = self.Rotation or 0
    local rotation2 = self.Rotation2 or 0

    local pulse = math.abs(math.sin(CurTime() * 8))
    local pulse2 = math.abs(math.sin(CurTime() * 13))

    local flicker = math.Rand(0.85, 1.15)


    render.SetMaterial(SparkMaterial)

    local auraSize = (65 + pulse * 25) * fade

    render.DrawSprite(
        headPos,
        auraSize * 1.8,
        auraSize * 1.8,
        Color(255, 10, 0, 35 * fade)
    )

    render.DrawSprite(
        headPos,
        auraSize,
        auraSize,
        Color(255, 35, 5, 65 * fade)
    )

    render.DrawSprite(
        headPos,
        auraSize * 0.45,
        auraSize * 0.45,
        Color(255, 130, 35, 100 * fade)
    )


    render.SetMaterial(ElectricityMaterial)

    for ring = 1, 5 do

        local radius = 18 + ring * 7 + pulse * 4
        local height = -12 + ring * 8

        local ringRotation = ring % 2 == 0 and rotation2 or rotation

        local segments = 64
        local previousPos

        for i = 0, segments do

            local angle = math.rad((i / segments) * 360 + ringRotation)

            local distortion =
                math.sin(angle * 3 + CurTime() * 5 + ring) * 5 +
                math.sin(angle * 7 - CurTime() * 8) * 2

            local x = math.cos(angle) * (radius + distortion)
            local y = math.sin(angle) * (radius + distortion)

            local pos = headPos + Vector(
                x,
                y,
                height + math.sin(angle * 3 + CurTime() * 4 + ring) * 6
            )

            if previousPos then

                local thickness = (ring == 3 and 4 or 2.5) * fade

                render.DrawBeam(
                    previousPos,
                    pos,
                    thickness,
                    0,
                    1,
                    Color(190, 15, 5, 190 * fade)
                )

                render.DrawBeam(
                    previousPos,
                    pos,
                    thickness * 0.5,
                    0,
                    1,
                    Color(255, 55, 15, 255 * fade)
                )

                if ring == 3 then

                    render.DrawBeam(
                        previousPos,
                        pos,
                        thickness * 0.2,
                        0,
                        1,
                        Color(255, 210, 125, 255 * fade)
                    )

                end

            end

            previousPos = pos

        end

    end


    for i = 1, 12 do

        local angle = math.rad(
            rotation * (i % 2 == 0 and 1 or -1) +
            i * 30
        )

        local radius = 30 + math.sin(CurTime() * 7 + i) * 8

        local startPos = headPos + Vector(
            math.cos(angle) * radius,
            math.sin(angle) * radius,
            math.sin(CurTime() * 8 + i) * 22
        )

        local endPos = headPos + Vector(
            math.cos(angle + 0.45) * (radius + 12),
            math.sin(angle + 0.45) * (radius + 12),
            math.sin(CurTime() * 8 + i + 1) * 22
        )

        render.DrawBeam(
            startPos,
            endPos,
            5 * fade,
            0,
            1,
            Color(255, 20, 5, 210 * fade)
        )

        render.DrawBeam(
            startPos,
            endPos,
            1.5 * fade,
            0,
            1,
            Color(255, 190, 100, 255 * fade)
        )

    end


    for _, lightning in ipairs(self.Lightning) do

        local points = lightning.Points

        for i = 1, #points - 1 do

            render.DrawBeam(
                points[i],
                points[i + 1],
                lightning.Width * fade,
                0,
                1,
                Color(255, 35, 5, 230 * fade)
            )

            render.DrawBeam(
                points[i],
                points[i + 1],
                lightning.Width * 0.3 * fade,
                0,
                1,
                Color(255, 210, 140, 255 * fade)
            )

        end

    end


    render.SetMaterial(SparkMaterial)

    for i = 1, 18 do

        local angle = math.rad(rotation * 1.3 + i * 20)

        local radius = 28 + math.sin(CurTime() * 6 + i) * 9

        local pos = headPos + Vector(
            math.cos(angle) * radius,
            math.sin(angle) * radius,
            math.sin(CurTime() * 7 + i) * 20
        )

        local size = math.Rand(5, 9) * flicker * fade

        render.DrawSprite(
            pos,
            size * 2.5,
            size * 2.5,
            Color(255, 20, 5, 90 * fade)
        )

        render.DrawSprite(
            pos,
            size,
            size,
            Color(255, 65, 15, 200 * fade)
        )

        render.DrawSprite(
            pos,
            size * 0.35,
            size * 0.35,
            Color(255, 225, 160, 255 * fade)
        )

    end


    if self.Burst and self.Burst > 0 then

        local burstSize = (100 + self.Burst * 100) * fade

        render.DrawSprite(
            headPos,
            burstSize,
            burstSize,
            Color(255, 35, 5, 100 * self.Burst * fade)
        )

        render.DrawSprite(
            headPos,
            burstSize * 0.45,
            burstSize * 0.45,
            Color(255, 190, 90, 150 * self.Burst * fade)
        )

    end


    for _, spark in ipairs(self.Sparks) do

        local fraction = math.Clamp(
            (spark.DieTime - CurTime()) / 0.65,
            0,
            1
        )

        local size = spark.Size * fraction * fade

        render.DrawSprite(
            spark.Pos,
            size * 3,
            size * 3,
            Color(255, 30, 5, 100 * fraction * fade)
        )

        render.DrawSprite(
            spark.Pos,
            size,
            size,
            Color(255, 85, 20, 230 * fraction * fade)
        )

        render.DrawSprite(
            spark.Pos,
            size * 0.35,
            size * 0.35,
            Color(255, 235, 180, 255 * fraction * fade)
        )

    end

end

function EFFECT:OnRemove()

    self.Sparks = {}
    self.Lightning = {}

end

effects.Register(EFFECT, "fogborn_stun_loop_target")









local EFFECT = {}

local ElectricityMaterial = Material("cable/blue_elec")
local GlowMaterial = Material("sprites/light_glow02_add")

function EFFECT:Init(data)

    self.Entity = data:GetEntity()

    self.StartTime = CurTime()
    self.Duration = 0.65

    self.Bolt = {}
    self.Branches = {}
    self.Sparks = {}

    self.Flicker = 1

    self.Origin = data:GetOrigin()

    if IsValid(self.Entity) then
        self.Origin = self.Entity:WorldSpaceCenter()
    end

    local origin = self.Origin

    local groundTrace = util.TraceLine({
        start = origin + Vector(0, 0, 40),
        endpos = origin - Vector(0, 0, 300),
        filter = self.Entity,
        mask = MASK_SOLID
    })

    self.GroundPos = groundTrace.Hit and groundTrace.HitPos or origin

    util.ScreenShake(
        self.GroundPos,
        12,
        35,
        0.5,
        650
    )

    local segments = 22

    local startPos = origin + Vector(0, 0, 260)
    local endPos = self.GroundPos

    for i = 0, segments do

        local progress = i / segments

        local pos = LerpVector(progress, startPos, endPos)

        if i > 0 and i < segments then

            local strength = math.Remap(progress, 0, 1, 15, 55)

            pos = pos + Vector(
                math.Rand(-strength, strength),
                math.Rand(-strength, strength),
                0
            )

        end

        table.insert(self.Bolt, pos)

    end

    for i = 1, 24 do

        local index = math.random(2, segments - 1)

        local branchStart = self.Bolt[index]

        local branchDirection = VectorRand()

        local branchLength = math.Rand(30, 100)

        local branchEnd = branchStart + branchDirection * branchLength

        local branchMiddle = LerpVector(
            0.5,
            branchStart,
            branchEnd
        ) + VectorRand() * 35

        table.insert(self.Branches, {
            Start = branchStart,
            Middle = branchMiddle,
            End = branchEnd,
            Width = math.Rand(3, 9)
        })

    end

    for i = 1, 45 do

        local direction = VectorRand()
        direction.z = math.Rand(0.2, 1.5)
        direction:Normalize()

        local velocity = direction * math.Rand(100, 350)

        table.insert(self.Sparks, {
            Pos = self.GroundPos + Vector(
                math.Rand(-8, 8),
                math.Rand(-8, 8),
                3
            ),
            Velocity = velocity,
            Size = math.Rand(3, 8),
            DieTime = CurTime() + math.Rand(0.25, 0.65)
        })

    end

    self:SetPos(origin)

    self:SetRenderBounds(
        Vector(-600, -600, -600),
        Vector(600, 600, 600)
    )

    local progress = math.Clamp((CurTime() - self.StartTime) / self.Duration, 0, 1)
    local light = DynamicLight(IsValid(self.Entity) and self.Entity:EntIndex() or 0)

    if light then
        light.pos = self.GroundPos
        light.r = 255
        light.g = 255
        light.b = 255
        light.brightness = 8 * (1 - progress)
        light.Size = 1200 * (1 - progress)
        light.Decay = 3000
        light.DieTime = CurTime() + 0.1
    end
end

function EFFECT:Think()

    if CurTime() >= self.StartTime + self.Duration then
        return false
    end

    self.Flicker = math.Rand(0.65, 1.3)

    for k = #self.Sparks, 1, -1 do

        local spark = self.Sparks[k]

        spark.Pos = spark.Pos + spark.Velocity * FrameTime()

        spark.Velocity = spark.Velocity * 0.94
        spark.Velocity.z = spark.Velocity.z - 350 * FrameTime()

        if CurTime() >= spark.DieTime then
            table.remove(self.Sparks, k)
        end

    end

    return true

end

function EFFECT:Render()

    local progress = math.Clamp(
        (CurTime() - self.StartTime) / self.Duration,
        0,
        1
    )

    local fade = 1 - progress

    if fade <= 0 then return end

    local flicker = self.Flicker or 1

    local power = fade * flicker

    render.SetMaterial(ElectricityMaterial)

    for i = 1, #self.Bolt - 1 do

        local startPos = self.Bolt[i]
        local endPos = self.Bolt[i + 1]

        render.DrawBeam(
            startPos,
            endPos,
            36 * power,
            0,
            1,
            Color(5, 55, 255, 210 * fade)
        )

        render.DrawBeam(
            startPos,
            endPos,
            21 * power,
            0,
            1,
            Color(35, 130, 255, 255 * fade)
        )

        render.DrawBeam(
            startPos,
            endPos,
            10 * power,
            0,
            1,
            Color(150, 220, 255, 255 * fade)
        )

        render.DrawBeam(
            startPos,
            endPos,
            4 * power,
            0,
            1,
            Color(255, 255, 255, 255 * fade)
        )

    end

    for _, branch in ipairs(self.Branches) do

        local width = branch.Width * power

        render.DrawBeam(
            branch.Start,
            branch.Middle,
            width * 3,
            0,
            1,
            Color(5, 65, 255, 210 * fade)
        )

        render.DrawBeam(
            branch.Middle,
            branch.End,
            width * 3,
            0,
            1,
            Color(5, 65, 255, 210 * fade)
        )

        render.DrawBeam(
            branch.Start,
            branch.Middle,
            width * 1.5,
            0,
            1,
            Color(100, 190, 255, 255 * fade)
        )

        render.DrawBeam(
            branch.Middle,
            branch.End,
            width * 1.5,
            0,
            1,
            Color(100, 190, 255, 255 * fade)
        )

        render.DrawBeam(
            branch.Start,
            branch.Middle,
            width * 0.4,
            0,
            1,
            Color(255, 255, 255, 255 * fade)
        )

        render.DrawBeam(
            branch.Middle,
            branch.End,
            width * 0.4,
            0,
            1,
            Color(255, 255, 255, 255 * fade)
        )

    end

    render.SetMaterial(GlowMaterial)

    for i = 1, #self.Bolt do

        local pos = self.Bolt[i]

        local size = math.Rand(18, 30) * power

        render.DrawSprite(
            pos,
            size * 3,
            size * 3,
            Color(15, 75, 255, 160 * fade)
        )

        render.DrawSprite(
            pos,
            size,
            size,
            Color(130, 210, 255, 255 * fade)
        )

        render.DrawSprite(
            pos,
            size * 0.35,
            size * 0.35,
            Color(255, 255, 255, 255 * fade)
        )

    end

    local flashSize = 100 * power

    render.DrawSprite(
        self.GroundPos + Vector(0, 0, 5),
        flashSize * 3,
        flashSize * 3,
        Color(15, 75, 255, 170 * fade)
    )

    render.DrawSprite(
        self.GroundPos + Vector(0, 0, 5),
        flashSize,
        flashSize,
        Color(170, 225, 255, 255 * fade)
    )

    render.SetMaterial(ElectricityMaterial)

    for _, spark in ipairs(self.Sparks) do

        local fraction = math.Clamp(
            (spark.DieTime - CurTime()) / 0.65,
            0,
            1
        )

        local size = spark.Size * fraction * fade

        render.DrawBeam(
            spark.Pos - spark.Velocity * 0.035,
            spark.Pos,
            size * 1.5,
            0,
            1,
            Color(20, 100, 255, 220 * fraction * fade)
        )

        render.DrawBeam(
            spark.Pos - spark.Velocity * 0.035,
            spark.Pos,
            size * 0.5,
            0,
            1,
            Color(210, 240, 255, 255 * fraction * fade)
        )

    end

    render.SetMaterial(GlowMaterial)

    for _, spark in ipairs(self.Sparks) do

        local fraction = math.Clamp(
            (spark.DieTime - CurTime()) / 0.65,
            0,
            1
        )

        local size = spark.Size * 2 * fraction * fade

        render.DrawSprite(
            spark.Pos,
            size * 2,
            size * 2,
            Color(30, 110, 255, 180 * fraction * fade)
        )

        render.DrawSprite(
            spark.Pos,
            size * 0.5,
            size * 0.5,
            Color(255, 255, 255, 255 * fraction * fade)
        )

    end

end

function EFFECT:OnRemove()

    self.Bolt = {}
    self.Branches = {}
    self.Sparks = {}

end

effects.Register(EFFECT, "fogborn_pcr_thunderbolt")

local EFFECT = {}

function EFFECT:Init(data)

    self.Entity = data:GetEntity()
    self.Origin = data:GetOrigin()

    if IsValid(self.Entity) then
        self.Origin = self.Entity:WorldSpaceCenter()
    end

    self.StartTime = CurTime()
    self.Duration = 1.8

    self.BeamPoints = {}
    self.ArcPoints = {}
    self.Sparks = {}

    self.NextUpdate = 0

    self.BeamMaterial = Material("sprites/physbeam")
    self.GlowMaterial = Material("sprites/light_glow02_add")

    self.GroundPos = self.Origin

    self:UpdatePosition()

    util.ScreenShake(self.Origin, 5, 25, 0.3, 350)

end

function EFFECT:UpdatePosition()

    if IsValid(self.Entity) then
        self.Origin = self.Entity:WorldSpaceCenter()
    end

    local trace = util.TraceLine({
        start = self.Origin + Vector(0, 0, 40),
        endpos = self.Origin - Vector(0, 0, 300),
        filter = self.Entity,
        mask = MASK_SOLID
    })

    if trace.Hit then
        self.GroundPos = trace.HitPos + trace.HitNormal * 3
    else
        self.GroundPos = self.Origin
    end

    self.BeamPoints = {}
    self.ArcPoints = {}

    local startPos = self.GroundPos + Vector(0, 0, 420)
    local endPos = self.GroundPos + Vector(0, 0, 10)

    for i = 0, 24 do
        local progress = i / 24

        local pos = LerpVector(progress, startPos, endPos)

        if i > 0 and i < 24 then
            pos = pos + Vector(
                math.Rand(-9, 9),
                math.Rand(-9, 9),
                math.Rand(-3, 3)
            )
        end

        table.insert(self.BeamPoints, pos)
    end

    for i = 1, 5 do

        local points = {}

        local angle = math.rad(math.Rand(0, 360))
        local radius = math.Rand(35, 75)

        local previousPos = self.GroundPos + Vector(
            math.cos(angle) * radius,
            math.sin(angle) * radius,
            math.Rand(30, 100)
        )

        table.insert(points, previousPos)

        for j = 1, 9 do

            local progress = j / 9
            local nextAngle = angle + progress * math.Rand(1.5, 3.5)

            local nextPos = self.GroundPos + Vector(
                math.cos(nextAngle) * radius,
                math.sin(nextAngle) * radius,
                30 + progress * 180
            )

            nextPos = nextPos + VectorRand() * 12

            table.insert(points, nextPos)

        end

        table.insert(self.ArcPoints, points)

    end

end

function EFFECT:Think()

    local elapsed = CurTime() - self.StartTime

    if elapsed >= self.Duration then
        return false
    end

    if CurTime() >= self.NextUpdate then

        self.NextUpdate = CurTime() + 0.035

        self:UpdatePosition()

        for i = 1, 12 do

            local angle = math.Rand(0, math.pi * 2)
            local radius = math.Rand(15, 90)

            local pos = self.GroundPos + Vector(
                math.cos(angle) * radius,
                math.sin(angle) * radius,
                math.Rand(5, 35)
            )

            table.insert(self.Sparks, {
                Pos = pos,
                Velocity = Vector(
                    math.cos(angle) * math.Rand(40, 180),
                    math.sin(angle) * math.Rand(40, 180),
                    math.Rand(80, 260)
                ),
                DieTime = CurTime() + math.Rand(0.15, 0.45)
            })

        end

    end

    for k, spark in ipairs(self.Sparks) do

        spark.Pos = spark.Pos + spark.Velocity * FrameTime()
        spark.Velocity = spark.Velocity * 0.94
        spark.Velocity.z = spark.Velocity.z - 350 * FrameTime()

        if CurTime() >= spark.DieTime then
            table.remove(self.Sparks, k)
        end

    end

    if IsValid(self.Entity) then
        self:SetPos(self.Entity:GetPos())
    end

    return true

end

function EFFECT:Render()

    local elapsed = CurTime() - self.StartTime
    local progress = math.Clamp(elapsed / self.Duration, 0, 1)

    local fade = 1

    if progress > 0.75 then
        fade = 1 - ((progress - 0.75) / 0.25)
    end

    local flicker = math.Rand(0.8, 1.2) * fade

    render.SetMaterial(self.BeamMaterial)

    for i = 1, #self.BeamPoints - 1 do

        local startPos = self.BeamPoints[i]
        local endPos = self.BeamPoints[i + 1]

        render.DrawBeam(startPos, endPos, 32 * flicker, 0, 1, Color(100, 240, 255, 100 * fade))
        render.DrawBeam(startPos, endPos, 19 * flicker, 0, 1, Color(180, 255, 255, 200 * fade))
        render.DrawBeam(startPos, endPos, 8 * flicker, 0, 1, Color(255, 255, 255, 255 * fade))

    end

    for _, points in ipairs(self.ArcPoints) do

        for i = 1, #points - 1 do

            local startPos = points[i]
            local endPos = points[i + 1]

            render.DrawBeam(startPos, endPos, 17 * flicker, 0, 1, Color(80, 220, 255, 100 * fade))
            render.DrawBeam(startPos, endPos, 9 * flicker, 0, 1, Color(190, 255, 255, 220 * fade))
            render.DrawBeam(startPos, endPos, 4 * flicker, 0, 1, Color(255, 255, 255, 255 * fade))

        end

    end

    render.SetMaterial(self.GlowMaterial)

    render.DrawSprite(
        self.GroundPos + Vector(0, 0, 12),
        240 * flicker,
        240 * flicker,
        Color(100, 240, 255, 160 * fade)
    )

    render.DrawSprite(
        self.GroundPos + Vector(0, 0, 15),
        150 * flicker,
        150 * flicker,
        Color(220, 255, 255, 220 * fade)
    )

    render.DrawSprite(
        self.GroundPos + Vector(0, 0, 18),
        75 * flicker,
        75 * flicker,
        Color(255, 255, 255, 255 * fade)
    )
    render.SetMaterial(self.BeamMaterial)

    for _, spark in ipairs(self.Sparks) do

        local endPos = spark.Pos + spark.Velocity * 0.015

        render.DrawBeam(
            spark.Pos,
            endPos,
            5 * fade,
            0,
            1,
            Color(120, 240, 255, 220 * fade)
        )

        render.DrawBeam(
            spark.Pos,
            endPos,
            2 * fade,
            0,
            1,
            Color(255, 255, 255, 255 * fade)
        )

    end

end

function EFFECT:OnRemove()
    self.BeamPoints = nil
    self.ArcPoints = nil
    self.Sparks = nil
end

effects.Register(EFFECT, "fogborn_pcr_thunderbolt_loop")