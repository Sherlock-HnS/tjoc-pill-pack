AddCSLuaFile()

ENT.Base = "base_anim"
ENT.Type = "anim"

ENT.PrintName = "Screech"
ENT.Spawnable = false
ENT.AdminOnly = false

ENT.Category = "Pillar Chase Recode"

ENT.Nickpills_pillarchase_stricken_screech_minimum_damage = 10
ENT.Nickpills_pillarchase_stricken_screech_maximum_damage = 20


ENT.Nickpills_pillarchase_stricken_screech_speedmultiplyer = 1
ENT.Nickpills_pillarchase_stricken_screech_scalemultiplyer = 1
ENT.Nickpills_pillarchase_stricken_screech_screecheffectduration = 6.5
ENT.Nickpills_pillarchase_stricken_screech_screechdecay_multiplyer = 1
ENT.Nickpills_pillarchase_stricken_screech_canburst_custards = 1
ENT.Nickpills_pillarchase_stricken_screech_custard_infectiongive = 10
ENT.Nickpills_pillarchase_stricken_screech_shouldspeedboost = 1
ENT.Nickpills_pillarchase_stricken_screech_speedboostduration = 3.5

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "PlyOwner")
    self:NetworkVar("Entity", 1, "EntOwner")
    self:NetworkVar("Entity", 2, "PuppetOwner")
end

if SERVER then
    ENT.Alpha = 255
    ENT.PCRSCREECHENTITY_HIT = {}

    function ENT:Initialize()
        if SERVER then
            self:SetModel("models/hunter/blocks/cube05x05x05.mdl")
        end
        self:SetModelScale(0.05, 0)
    end
    function ENT:OnRemove()
    end

    function ENT:Think()
        self.Alpha = self.Alpha - 1.4 * self.Nickpills_pillarchase_stricken_screech_screechdecay_multiplyer
        self:SetColor(Color(255, 255, 255, self.Alpha*0.8))

        if self.Alpha <= 0 then
            self:Remove()
        end

        self:SetPos(self:GetPos()+self:GetForward()*16*self.Nickpills_pillarchase_stricken_screech_speedmultiplyer)
        self:SetModelScale(self:GetModelScale() + 0.1*self.Nickpills_pillarchase_stricken_screech_scalemultiplyer, 0)

        local ply = self:GetPlyOwner()
        local ent = self:GetEntOwner()

        local radius = 30 * self:GetModelScale()

        for _, ent2 in pairs(ents.FindInSphere(self:GetPos(), radius)) do
            if ent2:GetClass() == "pcr_custard_stricken" then
                if self.Nickpills_pillarchase_stricken_screech_canburst_custards then
                    ent2:Explode()

                    ent:SetNW2Float("stricken_pillarchase_bar", math.Clamp(ent:GetNW2Float("stricken_pillarchase_bar") + self.Nickpills_pillarchase_stricken_screech_custard_infectiongive, 0, 100) )
                end

                continue
            end

            if (ent2:IsPlayer() or ent2:IsNextBot() or ent2:IsNPC()) and ent2:Health() >= 0.1 then
                if ent2 == ply then continue end
                if ent2:IsPlayer() and ent2:Team() == TEAM_SPECTATOR then continue end
                if bit.band(ent2:GetFlags(), FL_NOTARGET) ~= 0 then continue end

                if not ConsideredAsEnemy_basepills(ply, ent, ent2) then continue end

                if self.PCRSCREECHENTITY_HIT[ent2] then continue end

                if IsValid(ent2) then
                    self.PCRSCREECHENTITY_HIT[ent2] = true
                    Gentoi_dynamic_attacking({
                        ply = ply,
                        target = ent2,
                        DamageNumb = Lerp( math.Clamp(ent:GetNW2Float("stricken_pillarchase_bar")/90, 0, 1) , self.Nickpills_pillarchase_stricken_screech_minimum_damage, self.Nickpills_pillarchase_stricken_screech_maximum_damage),
                        damagetype = DMG_SHOCK,
                        CustomDamageSound = nil,
                        damagesound = true,
                        ShouldBlood = true,
                        flingremoveal = true,
                        ShouldBloodEffect = true
                    })
                    if self.Nickpills_pillarchase_stricken_screech_shouldspeedboost then
                        ent:SetNW2Float("StrickenSpeedBoost", CurTime() + self.Nickpills_pillarchase_stricken_screech_speedboostduration)
                    end
                    ent2:SetNW2Float("stricken_screech_vfx", CurTime() + self.Nickpills_pillarchase_stricken_screech_screecheffectduration)
                end
            end
        end

        self:NextThink(CurTime())
        return true
    end
else
    function ENT:Draw(flags)
        render.CullMode(MATERIAL_CULLMODE_NONE)

        self.ShockwavePositions = self.ShockwavePositions or {}

        local pos = self:GetPos()
        local normals = self:GetForward()

        if not self.LastShockwavePos or self.LastShockwavePos:Distance(pos) >= 50 then
            table.insert(self.ShockwavePositions, {
                pos = pos,
                normal = normals,
                start = CurTime(),
                size = 30 * self:GetModelScale()
            })

            self.LastShockwavePos = pos
        end

        render.SetMaterial(Material("icons/pillarchase/stricken_shockwave"))

        for i = #self.ShockwavePositions, 1, -1 do
            local wave = self.ShockwavePositions[i]
            local progress = (CurTime() - wave.start) / 0.6

            if progress >= 1 then
                table.remove(self.ShockwavePositions, i)
            else
                local size = Lerp(progress, wave.size, 0)
                local alpha = self:GetColor().a

                render.DrawQuadEasy(
                    wave.pos,
                    wave.normal,
                    size,
                    size,
                    Color(255, 255, 255, alpha),
                    0
                )
            end

        end
        render.CullMode(MATERIAL_CULLMODE_CCW)

    end

    function ENT:OnRemove()
    end

    function ENT:Think()
        self:SetRenderBounds(Vector(-4000, -4000, -4000), Vector(4000, 4000, 4000))
        self:NextThink(CurTime())
        return true
    end
end


if CLIENT then

    local blur_amount = 0
    local target_blur = 0
    local toggle1 = false

    hook.Add("RenderScreenspaceEffects", "psr_stricken_screech_ScreenBlur", function()
        local ply = LocalPlayer()

        blur_amount = Lerp(FrameTime() * 5, blur_amount, target_blur)
        if target_blur >= 0.1 then

            DrawMotionBlur(0.1, 0.8, 0.01)

            local blur = Material("pp/blurscreen")

            for i = 1, 6 do
                blur:SetFloat("$blur", blur_amount * (i / 6))
                blur:Recompute()

                render.UpdateScreenEffectTexture()

                render.SetMaterial(blur)
                render.DrawScreenQuad()
            end
        end

    end)

    local initi = false

    hook.Add("Think", "psr_stricken_screech_SoundMuffle", function()
        local ply = LocalPlayer()

        if not initi then
            initi = true
            ply:SetDSP(0)
        end

        target_blur = ply:GetNW2Float("stricken_screech_vfx") >= CurTime() and 1 or 0

        if target_blur > 0.1 then
            if not toggle1 then
                toggle1 = true
                ply:SetDSP(31)
            end
        else
            if toggle1 then
                toggle1 = false
                ply:SetDSP(0)
            end
        end

    end)
end
