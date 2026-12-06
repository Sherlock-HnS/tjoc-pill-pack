if not DrGBase then return end -- return if DrGBase isn't installed
ENT.Base = 'npc_drg_pc2r_template' -- DO NOT TOUCH (obviously)

ENT.PrintName = 'Fogborn'
ENT.Category = 'Pillar Chase Recode'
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
            if IsValid(enemy) and self.fogborn_case_aiming then
                local direction = ((enemy:GetPos()+Vector(0,0,10)) - startPos):GetNormalized()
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
    self.formTable = pk_pills.getPillTable("pill_pillarchaserecode_fogborn")

    local tablevarable = {["player"] = self, ["entity"] = self, ["puppet"] = self}
    self.formTable.gentoi_basepill_init(self, self, self)

    self:SetModel("models/nick/pillarchaserecode/fogborn.mdl") 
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
        local enemy = self:HasEnemy() and self:GetEnemy() or false
        if not self:IsAIDisabled() and not self:IsPossessed() then
            if enemy then
                if math.random(1,85) == 1 then
                    if self:Visible(enemy) then
                        self.fogborn_case_aiming = true
                    else
                        self.fogborn_case_aiming = false
                    end
                    self.formTable.gentoi_basepill_buttondown(self, self, KEY_R)
                end

                if self:GetNW2Bool("fogborn_staticbiososgbool_ability") then
                    self.formTable.gentoi_basepill_buttondown(self, self, 108)
                else
                    if self:Visible(enemy) and self:IsInRange(enemy, 850) and math.random(1,25) == 1 then
                        self.formTable.gentoi_basepill_buttondown(self, self, 108)
                    end
                end

                if (self:IsInRange(enemy, 500) or not self:Visible(enemy)) and math.random(1,135) == 1 and not self:GetNW2Bool("fogborn_stalkingbool_ability") then
                    self.formTable.gentoi_basepill_buttondown(self, self, KEY_SPACE)
                elseif self:GetNW2Bool("fogborn_stalkingbool_ability") and not self:IsInRange(enemy, 750) and math.random(1,275) == 1 then
                    self.formTable.gentoi_basepill_buttondown(self, self, KEY_SPACE)
                end
            else
                if self:GetNW2Bool("fogborn_staticbiososgbool_ability") then
                    self.formTable.gentoi_basepill_buttondown(self, self, 108)
                end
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