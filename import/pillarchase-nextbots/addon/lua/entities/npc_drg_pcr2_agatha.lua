if not DrGBase then return end -- return if DrGBase isn't installed
ENT.Base = 'npc_drg_pc2r_template' -- DO NOT TOUCH (obviously)

ENT.PrintName = 'Agatha'
ENT.Category = 'Pillar Chase Recode'
ENT.Models = {""}
ENT.ModelScale = 1
ENT.SpawnHealth = 1000
ENT.CollisionBounds = Vector(10, 10, 70)
ENT.BloodColor = BLOOD_COLOR_RED
ENT.MeleeAttackRange = 130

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
                tr = util.TraceLine({
                    start = startPos,
                    endpos = enemy:EyePos()+ Vector(0,0,-50),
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
            tr = util.TraceLine({
                start = startPos,
                endpos = startPos + self:GetForward() * 10000,
                filter = self
            })
        end

        return tr
    end
end


function ENT:AddCustomThink()
    self.formTable.gentoi_basepill_think(self, self)

    if SERVER then
        if self:GetNW2Float("TagYourItDuration_Agatha") > CurTime() then
            self:Approach(self:GetPos()+self:GetAngles():Forward())
        end

        if self:GetNW2Bool("Rage_Agatha_bool") then 
            self.MeleeAttackRange = 90
        else
            self.MeleeAttackRange = 165
        end
    end

end
function ENT:OnMeleeAttack(enemy)
    self:OnChaseEnemy(enemy)
    if self:GetNW2Bool("closestent_agatha_pillarchase_telecinesis") then 
        self.formTable.gentoi_basepill_buttondown(self, self, 108)
        return
    end
    self:ATTACKFunc()
end
function ENT:CustomHandleAnimEvent(a,b,c,d,e)
    self.formTable.gentoi_basepill_event(self,self,e)
end
function ENT:AddCustomInitialize()
    self.formTable = pk_pills.getPillTable("pill_pillarchaserecode_agatha")

    local tablevarable = {["player"] = self, ["entity"] = self, ["puppet"] = self}
    self.formTable.gentoi_basepill_init(self, self, self)

    self:SetModel("models/nick/pillarchaserecode/agatha.mdl") 
    if isvector(self.CollisionBounds) then
        self:SetCollisionBounds(
            Vector(self.CollisionBounds.x, self.CollisionBounds.y, self.CollisionBounds.z),
            Vector(-self.CollisionBounds.x, -self.CollisionBounds.y, 0)
        )
    end
end

function ENT:OnChaseEnemy(enemy)
    if math.random(1,70) == 1 and (self:IsInRange(enemy, 400) or not self:IsInRange(enemy, 1000)) then
        self.formTable.gentoi_basepill_buttondown(self, self, KEY_F)
    end
        
    if self:GetNW2Bool("closestent_agatha_pillarchase_telecinesis") then 
        if math.random(1,46) == 1 then
            if self:IsInRange(enemy, 600) then
                self.formTable.gentoi_basepill_buttondown(self, self, 107)
            else
                self.formTable.gentoi_basepill_buttondown(self, self, 108)
            end
        end

    else
        if IsValid(self:GetNW2Entity("closestent_agatha_pillarchase")) then
            self.formTable.gentoi_basepill_buttondown(self, self, KEY_F)
        end

        if math.random(1,46) == 1 and self:IsInRange(enemy, not self:GetNW2Bool("Rage_Agatha_bool") and 600 or 400) then
            self.formTable.gentoi_basepill_buttondown(self, self, 108)
        end

        if not self:GetNW2Bool("PeekABoo_bool") then
            if math.random(1,46) == 1 and (self:IsInRange(enemy, not self:GetNW2Bool("Rage_Agatha_bool") and 800 or 500) or not self:IsInRange(enemy, 700)) then
                self.formTable.gentoi_basepill_buttondown(self, self, KEY_R)
            end
        else
            if self:IsInRange(enemy, 160) then
                self.formTable.gentoi_basepill_buttondown(self, self, 108)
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