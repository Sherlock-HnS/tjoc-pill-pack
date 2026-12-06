if not DrGBase then return end -- return if DrGBase isn't installed
ENT.Base = 'npc_drg_pc2r_template' -- DO NOT TOUCH (obviously)

ENT.PrintName = 'Mini-Oni'
ENT.Category = 'Pillar Chase Minions'
ENT.Models = {""}
ENT.ModelScale = 1
ENT.SpawnHealth = 1000
ENT.CollisionBounds = Vector(10, 10, 70)
ENT.BloodColor = BLOOD_COLOR_RED
ENT.MeleeAttackRange = 140

ENT.UseWalkframes = false

function ENT:RemoveSounds()

    self.formTable.gentoi_basepill_onremove(self,self,self)
end
function ENT:OnSpawn()
    --self:EmitSound("noodles/pillarchase2/fuwatti/Intro.wav", 75, 100, 1, CHAN_AUTO, 0, 0, 75)
end

function ENT:GetEyeTrace()
    if self:IsPossessed() then
        return self:PossessorTrace()
    else
        local startPos = self:EyePos()
        local tr

        if self:HasEnemy() then
            local enemy = self:GetEnemy()
            if IsValid(enemy) then
                local direction = ((enemy:GetPos()) - startPos):GetNormalized()
                tr = util.TraceLine({
                    start = startPos,
                    endpos = startPos + direction * 10000,
                    filter = self
                })
            else
                tr = util.TraceLine({
                    start = startPos,
                    endpos = startPos + self:GetForward() * 10000,
                    filter = self
                })
            end
        else
            if self.PalPercy_trapusage then
                self.PalPercy_trapusage = 0

                local randomAngle = math.Rand(0, 360)
                local randomDistance = math.Rand(0, 1000)

                local direction = Angle(0, randomAngle, 0):Forward()
                local startPos = self:GetPos() + direction * randomDistance

                local tr = util.TraceLine({
                    start = startPos + Vector(0, 0, 5000),
                    endpos = startPos - Vector(0, 0, 5000),
                    filter = self,
                    mask = MASK_SOLID_BRUSHONLY
                })
            else
                tr = util.TraceLine({
                    start = startPos,
                    endpos = startPos + self:GetForward() * 10000,
                    filter = self
                })
            end
        end

        return tr
    end
end

function ENT:OnMeleeAttack(enemy)
    self:ATTACKFunc()
end
function ENT:CustomHandleAnimEvent(a,b,c,d,e)
    self.formTable.gentoi_basepill_event(self,self,e)
end
function ENT:AddCustomInitialize()
    self.formTable = pk_pills.getPillTable("pill_pillarchaserecode_aooni_mini")

    local tablevarable = {["player"] = self, ["entity"] = self, ["puppet"] = self}
    self.formTable.gentoi_basepill_init(self, self, self)

    self:SetModel("models/nick/pillarchaserecode/aooni/clone.mdl") 
    if isvector(self.CollisionBounds) then
        self:SetCollisionBounds(
            Vector(self.CollisionBounds.x, self.CollisionBounds.y, self.CollisionBounds.z),
            Vector(-self.CollisionBounds.x, -self.CollisionBounds.y, 0)
        )
    end
end

function ENT:AddCustomThink()
    self.formTable.gentoi_basepill_think(self, self)

    if SERVER then
        
        if not self:IsPossessed() and not self:IsAIDisabled() then
            for i,ent2 in ipairs(entityTable_pillarchase_recode()) do
                if self:GetNW2Bool("aooni_onivision_press") or ent2:GetNW2Float("aooni_infestion_debuff_pcr") >= CurTime() then  
                    if not self:HasSpotted(ent2) then
                        self:SpotEntity(ent2)
                    end
                end
            end

            local enemy = self:HasEnemy() and self:GetEnemy() or false

            if not self:GetNW2Bool("AoOni_transofmration_ability") and not self:IsInRange(enemy, 200) then
                self.formTable.gentoi_basepill_buttondown(self, self, 108)
            end

            if self:GetNW2Bool("AoOni_transofmration_ability") and self:IsInRange(enemy, 140) then
                self.formTable.gentoi_basepill_buttondown(self, self, 108)
            end
        else
            if math.random(1,175) == 1 then
                self.formTable.gentoi_basepill_buttondown(self, self, KEY_F)
            end
        end
    end
end

function ENT:ATTACKFunc()
    self.formTable.attack.func(self, self, self.formTable.attack)

end
if SERVER then

else

end

-- DO NOT TOUCH --
AddCSLuaFile()
DrGBase.AddNextbot(ENT)