AddCSLuaFile()

ENT.Base = "base_anim"
ENT.Type = "anim"

ENT.PrintName = "Screech"
ENT.Spawnable = false
ENT.AdminOnly = false

ENT.Category = "Pillar Chase Recode"

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "PlyOwner")
    self:NetworkVar("Entity", 1, "EntOwner")
    self:NetworkVar("Entity", 2, "PuppetOwner")
end

ENT.Nickpills_pillarchase_rosemaryy_screechdamage = 5

ENT.Nickpills_pillarchase_rosemaryy_DemonicShriek_shouldgrantspeedboost = true
ENT.Nickpills_pillarchase_rosemaryy_DemonicShriek_shockwave_decay_multiplyer = 1
ENT.Nickpills_pillarchase_rosemaryy_DemonicShriek_shockwave_sizeincrease_multiplyer = 1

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
        self.Alpha = self.Alpha - 1.4 * self.Nickpills_pillarchase_rosemaryy_DemonicShriek_shockwave_decay_multiplyer * Lerp( self:GetNW2Float("rosemary_demonicshriek_meter_ability")/100, 5, 1)
        self:SetColor(Color(255, 255, 255, self.Alpha*0.8))

        if self.Alpha <= 0 then
            self:Remove()
        end

        self:SetPos(self:GetPos()+self:GetForward()*16)
        self:SetModelScale(self:GetModelScale() + 0.1 * self.Nickpills_pillarchase_rosemaryy_DemonicShriek_shockwave_sizeincrease_multiplyer, 0)

        local ply = self:GetPlyOwner()
        local ent = self:GetEntOwner()

        local radius = 30 * self:GetModelScale()

        for _, ent2 in pairs(ents.FindInSphere(self:GetPos(), radius)) do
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
                        DamageNumb = self.Nickpills_pillarchase_rosemaryy_screechdamage,
                        damagetype = DMG_SHOCK,
                        CustomDamageSound = nil,
                        damagesound = true,
                        ShouldBlood = true,
                        flingremoveal = true,
                        ShouldBloodEffect = true
                    })
                    ent2:SetNW2Float("stricken_screech_vfx", CurTime() + 3)
                    ent2:SetNW2Float("rosemary_screech_vfx", CurTime() + 3)

                    if self.Nickpills_pillarchase_rosemaryy_DemonicShriek_shouldgrantspeedboost then
                        timer.Simple(1,function()
                            if !IsValid(ent) then return end
                            ent:Rosemary_speedboost_function()
                        end)
                    end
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
