
if not DrGBase then return end -- return if DrGBase isn't installed
ENT.Base = 'npc_drg_pc2r_template' -- DO NOT TOUCH (obviously)

ENT.PrintName = 'Valem'
ENT.Category = 'Pillar Chase Recode'
ENT.Models = {""}
ENT.ModelScale = 1
ENT.SpawnHealth = 1000
ENT.CollisionBounds = Vector(10, 10, 70)
ENT.BloodColor = BLOOD_COLOR_RED
ENT.MeleeAttackRange = 300

ENT.UseWalkframes = false

function ENT:IsAIDisabled()
    return self:GetNW2Bool("DrGBaseAIDisabled") or GetConVar("ai_disabled"):GetBool() or self:GetNW2Float("valem_RageExecution_duration") >= CurTime()
end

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
                    endpos = enemy:GetPos(),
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

function ENT:OnMeleeAttack(enemy)
    self:ATTACKFunc()
end
function ENT:CustomHandleAnimEvent(a,b,c,d,e)
    self.formTable.gentoi_basepill_event(self,self,e)
end
function ENT:AddCustomInitialize()
    self.formTable = pk_pills.getPillTable("pill_pillarchaserecode_valem")

    local tablevarable = {["player"] = self, ["entity"] = self, ["puppet"] = self}
    self.formTable.gentoi_basepill_init(self, self, self)

    self:SetModel("models/nick/pillarchaserecode/valem.mdl") 
    if isvector(self.CollisionBounds) then
        self:SetCollisionBounds(
            Vector(self.CollisionBounds.x, self.CollisionBounds.y, self.CollisionBounds.z),
            Vector(-self.CollisionBounds.x, -self.CollisionBounds.y, 0)
        )
    end
end

    function ENT:CanUseControl_WASD(control)
        if self:GetNW2Float("valem_RageExecution_duration") >= CurTime() then return false end
        if control == "w" or control == "a" or control == "s" or control == "d" then
            return true
        end
    end

function ENT:AddCustomThink()
    self.formTable.gentoi_basepill_think(self, self)

    if SERVER then
        if self:GetNW2Float("valem_RageExecution_duration") >= CurTime() then
            self:MoveForward()
            self:SetMaxYawRate(0)
        end



        if not self:IsPossessed() then
            local enemy = self:HasEnemy() and self:GetEnemy() or false
            if self:GetNW2Float("palpercy_shouldturnaround") >= CurTime() then
                self:FaceTowards(enemy)
            end
        end

        if not self:IsPossessed() and (not self:IsAIDisabled()) then

            local enemy = self:HasEnemy() and self:GetEnemy() or false

            if not enemy then
                if self:GetNW2Bool("Valem_demonic_warp_ablity") then
                    self.formTable.gentoi_basepill_buttondown(self, self, 108)
                else
                    if math.random(1,600) == 1 then
                        self.formTable.gentoi_basepill_buttondown(self, self, 108)
                    end
                end
                if self:GetNW2Bool("Valem_TruthBind_bool") then
                    self.formTable.gentoi_basepill_buttondown(self, self, 108)
                end
                --self.formTable.gentoi_basepill_buttondown(self, self, KEY_R)
            else
                if self:GetNW2Bool("Valem_impatientmode") then 

                    if self:IsInRange(enemy, 600) and self:Visible(enemy) and math.random(1,50) == 1 then
                        self.formTable.gentoi_basepill_buttondown(self, self, 108)
                    end

                else
                    if self:GetNW2Bool("Valem_TruthBind_bool") then
                        if not self:IsInRange(enemy, 800) then
                            self.formTable.gentoi_basepill_buttondown(self, self, 108)
                        end
                    else
                        if not self:GetNW2Bool("Valem_demonic_warp_ablity") then
                            if not self:IsInRange(enemy, 400) and math.random(1,60) == 1 then
                                self.formTable.gentoi_basepill_buttondown(self, self, KEY_R)
                            end

                            if not self:IsInRange(enemy, 400) and math.random(1,700) == 1 then
                                self.formTable.gentoi_basepill_buttondown(self, self, 108)
                            end

                            if self:IsInRange(enemy, 400) and math.random(1,50) == 1 then
                                self.formTable.gentoi_basepill_buttondown(self, self, KEY_F)
                            end
                        else
                            if self:IsInRange(enemy, 200) then
                                self.formTable.gentoi_basepill_buttondown(self, self, 108)
                            end
                        end
                    end
                end

                if IsValid(self:GetNW2Entity("closestent_valem_pillarchase")) and self:GetNW2Entity("closestent_valem_pillarchase"):GetPos():Distance(enemy:GetPos()) <= 400 then
                    self.formTable.gentoi_basepill_buttondown(self, self, KEY_F)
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