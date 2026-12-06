if not DrGBase then return end -- return if DrGBase isn't installed
ENT.Base = 'npc_drg_pc2r_template' -- DO NOT TOUCH (obviously)

ENT.PrintName = 'Pal Percy'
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
    self.formTable = pk_pills.getPillTable("pill_pillarchaserecode_palpercy")

    local tablevarable = {["player"] = self, ["entity"] = self, ["puppet"] = self}
    self.formTable.gentoi_basepill_init(self, self, self)

    self:SetModel("models/nick/pillarchaserecode/palpercy.mdl") 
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
                if ent2:GetNW2Float("palpercy_minion_highlight") > CurTime() or ent2:GetNW2Float("PalPercy_Toy_count_indcator") >= CurTime() or ent2:GetNWFloat("PalPercy_trap_slowdown") >= CurTime() then  
                    if not self:HasSpotted(ent2) then
                        self:SpotEntity(ent2)
                    end
                end
            end

            local shouldmain = true

            if self:GetNW2Bool("PalPercy_turbotime_selection_bool") then
                if self.PalPercy_usagereason == 1 then
                    self.formTable.gentoi_basepill_buttondown(self, self, 107)
                elseif self.PalPercy_usagereason == 2 then
                    self.formTable.gentoi_basepill_buttondown(self, self, 108)
                end
                self.PalPercy_usagereason = 0
                shouldmain = false
            end

            if self:GetNW2Bool("PalPercy_wireterror_bool") then
                if self.PalPercy_trapusage == 1 then
                    self.formTable.gentoi_basepill_buttondown(self, self, 107)
                end
                shouldmain = false
            end

            if shouldmain then
                if self:HasEnemy() then
                    local enemy = self:GetEnemy()
                    if self:Visible(enemy) then
                        if self:IsInRange(enemy, self.Nickpills_pillarchase_palpercy_TogetherForever_grabdistance) and not self:IsInRange(enemy, self.Nickpills_pillarchase_palpercy_TogetherForever_grabdistance*0.125) then
                            if enemy:GetPos().z < self:GetPos().z+70 and enemy:GetPos().z > self:GetPos().z-70 then
                                if math.random(1,150) == 1 then
                                    self.formTable.gentoi_basepill_buttondown(self, self, 108)
                                end
                            end
                        end
                    end

                    if not self:IsInRange(enemy, 300) then
                        if math.random(1,500) == 1 then
                            self.PalPercy_usagereason = 1
                            self.formTable.gentoi_basepill_buttondown(self, self, KEY_R)
                        end
                    end
                    
                    if not self:IsInRange(enemy, 1350) and IsValid(self:GetNW2Entity("npc_drg_pcr2_tamabruti")) or IsValid(self:GetNW2Entity("npc_drg_pcr2_tamaroachi")) or IsValid(self:GetNW2Entity("npc_drg_pcr2_tamalanki")) or IsValid(self:GetNW2Entity("npc_drg_pcr2_tamaOpti")) then
                        if math.random(1,750) == 1 then
                            self.PalPercy_usagereason = 2
                            self.formTable.gentoi_basepill_buttondown(self, self, KEY_R)
                        end
                    end

                    if self:GetNW2Float("palpercy_shouldturnaround") >= CurTime() then
                        self:FaceTowards(enemy)
                    end

                    if IsValid(self:GetNW2Entity("closestent_palpercy_pillarchase")) and enemy:GetPos():Distance(self:GetNW2Entity("closestent_palpercy_pillarchase"):GetPos()) < 250 then
                        self.formTable.gentoi_basepill_buttondown(self, self, KEY_T)
                    end

                    if not self:IsInRange(enemy, 1750) then
                        if math.random(1,750) == 1 then
                            self.PalPercy_trapusage = 1
                            self.formTable.gentoi_basepill_buttondown(self, self, KEY_F)
                        end
                    end
                else
                    if math.random(1,25) == 1 then
                        self.PalPercy_trapusage = 1
                        self.formTable.gentoi_basepill_buttondown(self, self, KEY_F)
                    end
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