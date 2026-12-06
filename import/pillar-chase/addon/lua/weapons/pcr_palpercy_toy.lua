SWEP.Base = "weapon_base"

SWEP.PrintName = "Pal Percy"
SWEP.Author = "Noodles"
SWEP.Instructions = ""

SWEP.Category = "Pillar Chase Recode"

SWEP.Spawnable = true
SWEP.AdminOnly = false

SWEP.UseHands = false
SWEP.ViewModel = "models/Nick/PillarChaseRecode/palpercy/toy.mdl"
SWEP.WorldModel = "models/Nick/PillarChaseRecode/palpercy/toy.mdl"

SWEP.ViewModelFOV = 60
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true

SWEP.Location_palpercy_ball = 2
SWEP.Location_palpercy_ball_giveleft = 2

function SWEP:Initialize()
    local ply = self:GetOwner()
    if IsValid(ply) then
        local viewmodel = ply:GetViewModel()

        if not IsValid(viewmodel) then return end

        local bodygroup = math.random(0, 2)

        viewmodel:SetBodygroup(1, bodygroup)
        ply:SetBodygroup(1, bodygroup)
        self:SetHoldType("pistol")
    end
end

function SWEP:Think()

    local ply = self:GetOwner()

    if not IsValid(ply) then return end

    local viewmodel = ply:GetViewModel()

    if not IsValid(viewmodel) then return end

    if ply:KeyDown(IN_MOVELEFT) then
        if not self.IN_MOVELEFT then
            self.IN_MOVELEFT = true
            self.Location_palpercy_ball = math.Clamp(self.Location_palpercy_ball - 1, 1, 3)
        end
    else
        if self.IN_MOVELEFT then self.IN_MOVELEFT = false end
    end

    if ply:KeyDown(IN_MOVERIGHT) then
        if not self.IN_MOVERIGHT then
            self.IN_MOVERIGHT = true
            self.Location_palpercy_ball = math.Clamp(self.Location_palpercy_ball + 1, 1, 3)
        end
    else
        if self.IN_MOVERIGHT then self.IN_MOVERIGHT = false end
    end

    if ply:KeyDown(IN_JUMP) then
        if not self.IN_JUMP then
            self.IN_JUMP = true

            if viewmodel:GetBodygroup(1) == viewmodel:GetBodygroup(2) then
                local oldBodygroup = viewmodel:GetBodygroup(1)
                local newBodygroup = oldBodygroup

                while newBodygroup == oldBodygroup do
                    newBodygroup = math.random(0, 2)
                end

                viewmodel:SetBodygroup(1, newBodygroup)
                ply:SetBodygroup(1, newBodygroup)

                if self.Location_palpercy_ball_giveleft <= 0 then
                    if SERVER then
                        ply:SetNW2Float("PalPercy_Toy_count", math.Clamp( ply:GetNW2Float("PalPercy_Toy_count") + 1*GetConVar("Nickpills_pillarchase_palpercy_palpercy_increasemultiplyer"):GetFloat(), 0, 10) )
                        ply:SetNW2Float("PalPercy_Toy_count_Show", CurTime() + 1 )
                    end
                    self.Location_palpercy_ball_giveleft = 2
                    ply:EmitSound("pillarchaserecode/palpercy/toy/LevelUp.wav")
                else
                    ply:EmitSound("pillarchaserecode/palpercy/toy/Toss.wav")
                    self.Location_palpercy_ball_giveleft = self.Location_palpercy_ball_giveleft - 1
                end
            end
        end
    else
        if self.IN_JUMP then self.IN_JUMP = false end
    end

    viewmodel:SetBodygroup(2, self.Location_palpercy_ball - 1)
    ply:SetBodygroup(2, self.Location_palpercy_ball - 1)
end

function SWEP:Deploy()

    local ply = self:GetOwner()

    if not IsValid(ply) then return end
    ply:EmitSound("pillarchaserecode/palpercy/toy/Eqip.wav")
    return true
end

function SWEP:Holster()

    local ply = self:GetOwner()

    if not IsValid(ply) then return end
    ply:EmitSound("pillarchaserecode/palpercy/toy/unequip.wav")
    return true
end

function SWEP:PrimaryAttack()
end

function SWEP:SecondaryAttack()
end

SWEP.ViewModelPos = Vector(20, 0, -5)
SWEP.ViewModelAng = Angle(-30, 0, 0)

function SWEP:GetViewModelPosition(pos, ang)
    pos = pos + ang:Forward() * self.ViewModelPos.x
    pos = pos + ang:Right() * self.ViewModelPos.y
    pos = pos + ang:Up() * self.ViewModelPos.z

    ang:RotateAroundAxis(ang:Right(), self.ViewModelAng.p)
    ang:RotateAroundAxis(ang:Up(), self.ViewModelAng.y)
    ang:RotateAroundAxis(ang:Forward(), self.ViewModelAng.r)

    return pos, ang
end

if SERVER then
    hook.Add("Think", "palpercy_toy_global_think", function()
        for _, ply in ipairs(player.GetAll()) do
            if not ply:HasWeapon("pcr_palpercy_toy") then 
                if ply.pcr_palpercy_toy_got then
                    ply.pcr_palpercy_toy_got = false
                    ply:SetNW2Float("PalPercy_Toy_count", 10 )
                end
                if not ply.pcr_palpercy_toy_init then
                    ply.pcr_palpercy_toy_init = true
                    ply:SetNW2Float("PalPercy_Toy_count", 10 )
                end
                continue
            else

                if not ply.pcr_palpercy_toy_got then
                    ply.pcr_palpercy_toy_got = true
                    ply:SetNW2Float("PalPercy_Toy_count", 10 )
                end
            end

            if ply:GetNW2Float("PalPercy_Toy_count_Show") <= CurTime() then
                ply:SetNW2Float("PalPercy_Toy_count", math.Clamp( ply:GetNW2Float("PalPercy_Toy_count") - 0.002*GetConVar("Nickpills_pillarchase_palpercy_palpercy_drainmultiplyer"):GetFloat(), 0, 10) )
            end

            if ply:GetNW2Float("PalPercy_Toy_count") <= GetConVar("Nickpills_pillarchase_palpercy_palpercy_maximumhighlight"):GetFloat() then
                ply:SetNW2Float("PalPercy_Toy_count_indcator", CurTime()+0.2)
            end

        end
    end)
end

if CLIENT then
    local palpercyicon = Material("icons/pillarchase/palpercyicon.png")
    local pillarchase_squareicon = Material("icons/pillarchase/pillarchase_squareicon.png")
    hook.Add("HUDPaint", "palpercy_toy_hud", function()
        local ply = LocalPlayer()

        if not IsValid(ply) then return end


        local barW = ScreenScale(150)
        local barH = ScreenScale(10)
        local x = ScrW() / 2 - barW / 2
        local y = ScrH() * 0.35

        local squarew = ScreenScale(100)
        local squareh = ScreenScale(100)
        local sx = ScrW() / 2 - squarew / 2
        local sy = ScrH() * 0.1

        local wep = ply:GetActiveWeapon()

        if IsValid(wep) then
            if wep:GetClass() == "pcr_palpercy_toy" then
                local keyW = ScreenScale(30)
                local keyH = ScreenScale(20)
                local gap = ScreenScale(8)

                local totalW = keyW * 3 + gap * 2
                local startX = ScrW() / 2 - totalW / 2
                local y = ScrH() - keyH *1.5

                -- A / LEFT
                draw.RoundedBox(4, startX, y, keyW, keyH, Color(30, 30, 30, 255))
                draw.SimpleText("A", "DermaLarge", startX + keyW / 2, y + keyH / 2, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                draw.SimpleText("LEFT", "DermaDefaultBold", startX + keyW / 2, y + keyH - 7, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

                -- SPACE / TOSS
                local spaceX = startX + keyW + gap
                draw.RoundedBox(4, spaceX, y, keyW, keyH, Color(30, 30, 30, 255))
                draw.SimpleText("SPACE", "DermaDefaultBold", spaceX + keyW / 2, y + keyH / 2, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                draw.SimpleText("TOSS", "DermaDefaultBold", spaceX + keyW / 2, y + keyH - 7, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

                -- D / RIGHT
                local rightX = startX + (keyW + gap) * 2
                draw.RoundedBox(4, rightX, y, keyW, keyH, Color(30, 30, 30, 255))
                draw.SimpleText("D", "DermaLarge", rightX + keyW / 2, y + keyH / 2, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                draw.SimpleText("RIGHT", "DermaDefaultBold", rightX + keyW / 2, y + keyH - 7, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

            end
        end
        ply.PalPercy_Toy_count_Show_lerp = ply.PalPercy_Toy_count_Show_lerp and Lerp(FrameTime()*10, ply.PalPercy_Toy_count_Show_lerp, ply:GetNW2Float("PalPercy_Toy_count_Show") >= CurTime() and 1 or 0) or 0
        ply.PalPercy_Toy_count_fact0r_lerp = ply.PalPercy_Toy_count_fact0r_lerp and Lerp(FrameTime()*5, ply.PalPercy_Toy_count_fact0r_lerp, ply:GetNW2Float("PalPercy_Toy_count")/10) or 0
        local factor = ply.PalPercy_Toy_count_fact0r_lerp
        if ply.PalPercy_Toy_count_Show_lerp >= 0.05 then
            

            local Color2 = Color(
                Lerp(factor, 255, 85),
                Lerp(factor, 85, 255),
                85,
                255 * ply.PalPercy_Toy_count_Show_lerp
            )

            draw.RoundedBox(4, x, y, barW, barH, Color(Color2.r*0.25, Color2.g*0.25, Color2.b*0.25, Color2.a))
            draw.RoundedBox(4, x, y, barW * factor, barH, Color2)


            surface.SetDrawColor(Color2.r, Color2.g, Color2.b, Color2.a)
            surface.SetMaterial(palpercyicon)
            surface.DrawTexturedRect(sx, sy, squarew, squareh)

        end

        ply.PalPercy_Toy_count_lowlerp = ply.PalPercy_Toy_count_lowlerp and Lerp(FrameTime()*3, ply.PalPercy_Toy_count_lowlerp, ply:GetNW2Float("PalPercy_Toy_count") <= 3 and 1 or 0) or 0
        
        if ply.PalPercy_Toy_count_lowlerp >= 0.05 then
            local squarew = ScreenScale(50)
            local squareh = ScreenScale(50)
            local sx = ScrW() - squarew
            local sy = ScrH() * 0.1

            surface.SetDrawColor(255,255,255,255 * ply.PalPercy_Toy_count_lowlerp)
            surface.SetMaterial(pillarchase_squareicon)
            surface.DrawTexturedRect(sx, sy, squarew, squareh)

            local pulse = (math.sin(CurTime() * 4) + 1) / 2

            surface.SetDrawColor(
                100 + 155 * pulse,
                0,
                0,
                255 * ply.PalPercy_Toy_count_lowlerp
            )

            surface.SetMaterial(palpercyicon)
            surface.DrawTexturedRect(sx + squarew * 0.125, sy + squarew * 0.125, squarew * 0.75, squareh * 0.75)

            draw.SimpleText(
                "Low happiness",
                "DermaDefaultBold",
                sx + squarew / 2,
                sy + squareh - ScreenScale(12),
                Color(255, 255, 255, 255 * ply.PalPercy_Toy_count_lowlerp),
                TEXT_ALIGN_CENTER,
                TEXT_ALIGN_TOP
            )
        end

    end)
end