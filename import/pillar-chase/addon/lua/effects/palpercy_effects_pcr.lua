local EFFECT = {}
EFFECT.Mat = Material("cable/xbeam")
EFFECT.Glow = Material("sprites/light_glow02_add")

function EFFECT:Init(data)
    self.Entity = data:GetEntity()
    self.StartTime = CurTime()
    self.EndTime = CurTime() + data:GetScale()

    self.NextUpdate = 0
    self.Bolts = {}
    self.Power = 0

    if not IsValid(self.Entity) then return end

    self:SetRenderBounds(Vector(-100, -100, -100), Vector(100, 100, 100))
end

function EFFECT:Think()
    if not IsValid(self.Entity) then
        return false
    end

    if CurTime() >= self.EndTime then
        return false
    end

    local fadeIn = math.Clamp((CurTime() - self.StartTime) / 0.35, 0, 1)
    local fadeOut = math.Clamp((self.EndTime - CurTime()) / 0.45, 0, 1)

    self.Power = math.min(fadeIn, fadeOut)

    self.Entity:SetupBones()

    local bone = self.Entity:LookupBone("LeftHand")

    if bone then
        local matrix = self.Entity:GetBoneMatrix(bone)

        if matrix then
            self.HandPos = matrix:GetTranslation()
        end
    end

    if not self.HandPos then return true end

    if CurTime() >= self.NextUpdate then
        self.NextUpdate = CurTime() + 0.025
        self.Bolts = {}

        for i = 1, math.floor(20 * self.Power) do
            local startPos = self.HandPos + VectorRand() * math.Rand(0, 4)
            local direction = VectorRand():GetNormalized()
            local previousPos = startPos
            local points = {}

            for j = 1, math.random(4, 8) do
                local nextPos = previousPos + direction * math.Rand(2, 6) + VectorRand() * 6

                table.insert(points, {
                    Start = previousPos,
                    End = nextPos
                })

                if math.random(1, 2) == 1 then
                    table.insert(points, {
                        Start = nextPos,
                        End = nextPos + VectorRand() * math.Rand(4, 10)
                    })
                end

                previousPos = nextPos
            end

            table.insert(self.Bolts, points)
        end
    end

    return true
end

function EFFECT:Render()
    if not IsValid(self.Entity) then return end

    self.Entity:SetupBones()

    local bone = self.Entity:LookupBone("LeftHand")
    if not bone then return end

    local matrix = self.Entity:GetBoneMatrix(bone)
    if not matrix then return end

    local pos = matrix:GetTranslation()
    local power = self.Power or 0

    render.SetMaterial(self.Mat)

    for _, bolt in ipairs(self.Bolts) do
        for _, segment in ipairs(bolt) do
            render.DrawBeam(
                segment.Start,
                segment.End,
                2.5 * power,
                0,
                1,
                Color(255, 190, 0, 200 * power)
            )

            render.DrawBeam(
                segment.Start,
                segment.End,
                1 * power,
                0,
                1,
                Color(255, 255, 0, 255 * power)
            )
        end
    end

    render.SetMaterial(self.Glow)

    render.DrawSprite(
        pos,
        20 * power,
        20 * power,
        Color(255, 170, 0, 150 * power)
    )

    render.DrawSprite(
        pos,
        10 * power,
        10 * power,
        Color(255, 255, 0, 255 * power)
    )

    for i = 1, 8 do
        local sparkPos = pos + VectorRand() * math.Rand(2, 10)

        render.DrawSprite(
            sparkPos,
            3 * power,
            3 * power,
            Color(255, 240, 0, 255 * power)
        )
    end

    render.SetMaterial(self.Glow)

    render.DrawSprite(
        pos,
        18 * power,
        18 * power,
        Color(255, 170, 0, 120 * power)
    )

    render.DrawSprite(
        pos,
        9 * power,
        9 * power,
        Color(255, 255, 0, 255 * power)
    )

    render.DrawSprite(
        pos,
        4 * power,
        4 * power,
        Color(255, 255, 210, 255 * power)
    )

end

effects.Register(EFFECT, "palpercy_terbotime_pc2")





local EFFECT = {}

function EFFECT:Init(data)
    self.Pos = data:GetOrigin()
    self.StartTime = CurTime()
    self.EndTime = CurTime() + 1

    self.Radius = 0
    self.MaxRadius = 200

    self:SetRenderBounds(
        Vector(-250, -250, -250),
        Vector(250, 250, 250)
    )
end

function EFFECT:Think()
    if CurTime() >= self.EndTime then return false end

    local progress = math.Clamp(
        (CurTime() - self.StartTime) / 1,
        0,
        1
    )

    self.Radius = self.MaxRadius * progress
    self.Alpha = 255 * (1 - progress)

    return true
end

function EFFECT:Render()
    local radius = self.Radius
    local alpha = self.Alpha

    render.SetColorMaterial()

    local segments = 64
    local thickness = 4

    for i = 1, segments do
        local angle1 = math.rad((i - 1) * (360 / segments))
        local angle2 = math.rad(i * (360 / segments))

        local pos1 = self.Pos + Vector(
            math.cos(angle1) * radius,
            math.sin(angle1) * radius,
            0
        )

        local pos2 = self.Pos + Vector(
            math.cos(angle2) * radius,
            math.sin(angle2) * radius,
            0
        )

        render.DrawBeam(
            pos1,
            pos2,
            thickness,
            0,
            1,
            Color(255, 255, 255, alpha)
        )
    end
end

effects.Register(EFFECT, "palpercy_shockwave_pc2")



















local EFFECT = {}

function EFFECT:Init(data)
    self.StartPos = data:GetOrigin()
    self.EndPos = data:GetStart()
    self.Entity = data:GetEntity()

    self.MoveTime = 0.2
    self.StayTime = 0.7
    self.ReturnTime = 0.5

    self.StartTime = CurTime()
    self.DieTime = self.StartTime + self.MoveTime + self.StayTime + self.ReturnTime

    self.Wires = {}

    for i = 1, 8 do
        local offset = Vector(
            math.Rand(-6, 6),
            math.Rand(-6, 6),
            math.Rand(-6, 6)
        )

        self.Wires[i] = {
            Offset = offset,
            Width = math.Rand(1, 2.5),

            Curve = Vector(
                math.Rand(-50, 50),
                math.Rand(-50, 50),
                math.Rand(-50, 50)
            ),

            Wobble = math.Rand(0, math.pi * 2),
            Speed = math.Rand(2, 4),
            WobbleAmount = math.Rand(4, 10),

            Twist = math.Rand(0, math.pi * 2),
            TwistSpeed = math.Rand(1, 3)
        }
    end

    self:SetRenderBounds(
        Vector(-4000, -4000, -4000),
        Vector(4000, 4000, 4000)
    )
end

function EFFECT:Think()
    if CurTime() > self.DieTime then return false end
    if not IsValid(self.Entity) then return false end

    local boneID = self.Entity:LookupBone("UpperTorso")

    if boneID then
        local matrix = self.Entity:GetBoneMatrix(boneID)

        if matrix then
            local pos = matrix:GetTranslation()
            local ang = matrix:GetAngles()

            self.StartPos = pos + ang:Up() * -3 + ang:Right() * -5
        end
    end

    self.EndPos = self.Entity:GetNW2Vector("palpercy_wire_position")

    return true
end

function EFFECT:Render()
    local elapsed = CurTime() - self.StartTime

    local progress = 0
    local retract = 0

    if elapsed < self.MoveTime then
        local t = math.Clamp(elapsed / self.MoveTime, 0, 1)
        progress = t * t * (3 - 2 * t)

    elseif elapsed < self.MoveTime + self.StayTime then
        progress = 1

    else
        local t = math.Clamp(
            (elapsed - self.MoveTime - self.StayTime) / self.ReturnTime,
            0,
            1
        )

        retract = t * t * (3 - 2 * t)
        progress = 1 - retract
    end

    render.SetMaterial(Material("cable/cable2"))

    for _, wire in ipairs(self.Wires) do
        local startPos = self.StartPos + wire.Offset * (1 - retract)
        local targetPos = self.EndPos + wire.Offset

        local direction = targetPos - startPos

        local normal = direction:GetNormalized()
        local right = normal:Cross(Vector(0, 0, 1)):GetNormalized()

        if right:LengthSqr() < 0.001 then
            right = normal:Cross(Vector(0, 1, 0)):GetNormalized()
        end

        local up = normal:Cross(right):GetNormalized()

        local wobble = math.sin(CurTime() * wire.Speed + wire.Wobble)
        local twist = CurTime() * wire.TwistSpeed + wire.Twist

        local segments = 32
        local lastPos = startPos

        for i = 1, segments do
            local t = i / segments

            local reach = progress * t

            local envelope = math.sin(t * math.pi)

            local wave1 = math.sin(t * 5 + twist) * wire.WobbleAmount
            local wave2 = math.cos(t * 7 + wire.Wobble) * wire.WobbleAmount

            local sideOffset =
                right * wave1 +
                up * wave2

                local curveStrength = (1 - progress) * (1 - retract)

                local wobbleStrength = 1 - retract

                local curveOffset =
                    wire.Curve * envelope * curveStrength

                local organicOffset =
                    sideOffset * envelope * curveStrength * (1 + wobble * 0.2)

                local curl =
                    (right * math.sin(t * math.pi * 2 + twist) +
                    up * math.cos(t * math.pi * 2 + twist))
                    * envelope * curveStrength * 12

                local curvePos =
                    LerpVector(reach, startPos, targetPos) +
                    curveOffset +
                    organicOffset +
                    curl

            local width = wire.Width * (1 - t * 0.65)

            render.DrawBeam(
                lastPos,
                curvePos,
                width,
                0,
                1,
                Color(5, 5, 5, 255)
            )

            lastPos = curvePos
        end
    end
end

effects.Register(EFFECT, "palpercy_wire_stretch")