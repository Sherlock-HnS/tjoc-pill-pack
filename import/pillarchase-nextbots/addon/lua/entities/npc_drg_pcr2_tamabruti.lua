if not DrGBase then return end -- return if DrGBase isn't installed
ENT.Base = 'npc_drg_pcr2_tama_base' -- DO NOT TOUCH (obviously)

ENT.PrintName = 'Tama Brti'
ENT.Category = 'Pillar Chase Minions'
ENT.Models = {""}
ENT.ModelScale = 1
ENT.SpawnHealth = 1000
ENT.CollisionBounds = Vector(10, 10, 70)
ENT.BloodColor = BLOOD_COLOR_RED
ENT.MeleeAttackRange = 130

ENT.UseWalkframes = false

function ENT:RemoveSounds()

    local tablevarable = {["player"] = self, ["entity"] = self, ["puppet"] = self}
    self.formTable.gentoi_basepill_onremove(tablevarable,tablevarable,tablevarable)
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

function ENT:OnMeleeAttack(enemy)
    self:ATTACKFunc()
end
function ENT:CustomHandleAnimEvent(a,b,c,d,e)
    self.formTable.gentoi_basepill_event(self,self,e)
end
function ENT:AddCustomInitialize()
    self.formTable = pk_pills.getPillTable("pill_pillarchaseminion_bruti")

    local tablevarable = {["player"] = self, ["entity"] = self, ["puppet"] = self}
    self.formTable.gentoi_basepill_init(self, self, self)

    self:SetModel("models/nick/pillarchaserecode/palpercy/bruti.mdl") 
    if isvector(self.CollisionBounds) then
        self:SetCollisionBounds(
            Vector(self.CollisionBounds.x, self.CollisionBounds.y, self.CollisionBounds.z),
            Vector(-self.CollisionBounds.x, -self.CollisionBounds.y, 0)
        )
    end
end

function ENT:AddCustomThink()
    self.formTable.gentoi_basepill_think(self, self)
    self:TamaBase_follow()
end

function ENT:ATTACKFunc()
    self.formTable.attack.func(self, self, self.formTable.attack)

end

function ENT:TamaBase_follow_custom()
    local nearest
    local nearestDist = math.huge

    local attackPos = self:GetPos()

    for _, ent2 in pairs(ents.FindInSphere(attackPos, 1000 )) do
        if not (ent2:IsPlayer() or ent2:IsNextBot() or ent2:IsNPC()) and ent2:Health() >= 0.1 then
            if ent2 == ply then continue end
            if ent2:IsPlayer() and ent2:Team() == TEAM_SPECTATOR then continue end
            if bit.band(ent2:GetFlags(), FL_NOTARGET) ~= 0 then continue end

            if IsValid(ent2) then
                local dist = self:GetPos():DistToSqr(ent2:GetPos())
                if ent2:GetCollisionGroup() == COLLISION_GROUP_NONE then else continue end
                if self:Visible(ent2) then else continue end

                if dist < nearestDist then
                    nearestDist = dist
                    nearest = ent2
                end
            end
        end
    end

    if nearest then
        if not self.tama_pal_toggle then self.tama_pal_toggle = true
            if self:HasPatrol() then
                self:ClearPatrols()
            end
        end
        if nearestDist <= 1750 then
            self.formTable.attack.func(self, self, self.formTable.attack)
        end
        if nearestDist <= 1000 then
            self:ClearPatrols()
        else
            self:AddPatrolPos(nearest:GetPos())
        end
        return true
    else
        if self.tama_pal_toggle then self.tama_pal_toggle = false
        end
    end
end


if SERVER then

else

end

-- DO NOT TOUCH --
AddCSLuaFile()
DrGBase.AddNextbot(ENT)