--if true then return end
if not DrGBase then return end -- return if DrGBase isn't installed
ENT.Base = 'npc_drg_pc2r_template' -- DO NOT TOUCH (obviously)

ENT.PrintName = 'Suitmations'
ENT.Category = 'Pillar Chase Recode'
ENT.Models = {""}
ENT.ModelScale = 1
ENT.SpawnHealth = 1000
ENT.CollisionBounds = Vector(10, 10, 70)
ENT.BloodColor = BLOOD_COLOR_RED
ENT.MeleeAttackRange = 130

ENT.UseWalkframes = false

function ENT:IsAIDisabled()
    return self:GetNW2Bool("DrGBaseAIDisabled") or GetConVar("ai_disabled"):GetBool() or self:GetNWFloat("DisablePlayerMovement_duringjumpscare_pcr") >= CurTime()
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
    self.formTable = pk_pills.getPillTable("pill_pillarchaserecode_Suitmations")

    local tablevarable = {["player"] = self, ["entity"] = self, ["puppet"] = self}
    self.formTable.gentoi_basepill_init(self, self, self)

    self:SetModel("models/nick/pillarchaserecode/suitmations.mdl") 
    if isvector(self.CollisionBounds) then
        self:SetCollisionBounds(
            Vector(self.CollisionBounds.x, self.CollisionBounds.y, self.CollisionBounds.z),
            Vector(-self.CollisionBounds.x, -self.CollisionBounds.y, 0)
        )
    end
end


if SERVER then
--[[
local ComputeDelay = CreateConVar("drgbase_compute_delay", "0.1", {FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED})
local AvoidObstacles = CreateConVar("drgbase_avoid_obstacles", "1", {FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED})
local MultSpeed = CreateConVar("drgbase_multiplier_speed", "1", {FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED})

    local function ShouldCompute(self, path, pos)
        if not IsValid(path) then return true end
        local segments = #path:GetAllSegments()
        if path:GetAge() >= ComputeDelay:GetFloat()*segments then
            return path:GetEnd():DistToSqr(pos) > path:GetGoalTolerance()^2
        else return false end
    end
    function ENT:FollowPath(pos, tolerance, generator)
        if isentity(pos) then
            if not IsValid(pos) then return "unreachable" end
            if pos:GetClass() == "npc_barnacle" then
                pos = util.DrG_TraceLine({
                    start = pos:GetPos(), endpos = pos:GetPos()-Vector(0, 0, 999999),
                    collisiongroup = COLLISION_GROUP_DEBRIS
                }).HitPos
            else pos = pos:GetPos() end
        end
        tolerance = isnumber(tolerance) and tolerance or 20
        if navmesh.IsLoaded() and self:GetGroundEntity():IsWorld() then
            local path = self:GetPath()
            path:SetGoalTolerance(tolerance)
            local area = navmesh.GetNearestNavArea(pos)
            if IsValid(area) then pos = area:GetClosestPointOnArea(pos) or pos end
            if not IsValid(path) and
            self:GetRangeSquaredTo(pos) <= path:GetGoalTolerance()^2 then return "reached" end
            if ShouldCompute(self, path, pos) then path:Compute(self, pos, generator) end
            if not IsValid(path) then return "unreachable" end
            local current = path:GetCurrentGoal()
            local ledge = self:FindLedge(current.type ~= 2)
            --print(current.type)
            if isvector(ledge) then
                self:ClimbLedge(ledge)
                path:Invalidate()
                return "ledge", ledge
            elseif current.type == 2 and
            self:GetRangeTo(current.pos) <= path:GetGoalTolerance() then
                if not self:AvoidObstacles(true) then
                    self:MoveTowards(path:NextSegment().pos)
                    if self.loco:IsStuck() then
                        self:HandleStuck()
                        return "stuck"
                    else return "moving" end
                else return "obstacle" end
            elseif current.type == 4 then
                local ladder = current.ladder
                if not self.ClimbLaddersUp then return "unreachable" end
                if self:GetHullRangeSquaredTo(ladder:GetBottom()) < self.LaddersUpDistance^2 then
                    self:ClimbLadderUp(ladder)
                    path:Invalidate()
                    return "ladder_up", ladder
                elseif not self:AvoidObstacles(true) then
                    self:MoveTowards(current.pos)
                    return "moving", ladder
                else return "obstacle" end
            elseif current.type == 5 then
                local ladder = current.ladder
                if not self.ClimbLaddersDown then
                    local drop = ladder:GetTop().z - ladder:GetBottom().z
                    if drop <= self.loco:GetDeathDropHeight() then
                        if not self:AvoidObstacles(true) then
                            self:MoveTowards(self:GetPos() + current.forward)
                            if self.loco:IsStuck() then
                                self:HandleStuck()
                                return "stuck", ladder
                            else return "moving", ladder end
                        else return "obstacle" end
                    else return "unreachable" end
                elseif self:GetHullRangeSquaredTo(ladder:GetTop()) < self.LaddersDownDistance^2 then
                    self:ClimbLadderDown(ladder)
                    path:Invalidate()
                    return "ladder_down", ladder
                elseif not self:AvoidObstacles(true) then
                    self:MoveTowards(current.pos)
                    if self.loco:IsStuck() then
                        self:HandleStuck()
                        return "stuck", ladder
                    else return "moving", ladder end
                else return "obstacle" end
            elseif not self:LastComputeSuccess() and
            path:GetCurrentGoal().distanceFromStart == path:LastSegment().distanceFromStart then
                return "unreachable"
            elseif not self:AvoidObstacles(true) then
                --if not (self:GetNW2Bool("suitmations_Persecution_mode") or self:GetNW2Float("suitmations_Persecution_speedup") > 0) then
                    path:Update(self)
                --end
                if not IsValid(path) then return "reached"
                elseif self.loco:IsStuck() then
                    self:HandleStuck()
                    return "stuck"
                else return "moving" end
            else return "obstacle" end
        else
            local ledge = self:FindLedge()
            if isvector(ledge) then
                self:ClimbLedge(ledge)
                self:InvalidatePath()
                return "ledge", ledge
            elseif not self:AvoidObstacles(true) then
                if self:GetRangeSquaredTo(pos) > tolerance^2 then
                    self:MoveTowards(pos)
                    if self.loco:IsStuck() then
                        self:HandleStuck()
                        return "stuck"
                    else return "moving" end
                else return "reached" end
            else return "obstacle" end
        end
    end
]]


end

function ENT:AddCustomThink()
    self.formTable.gentoi_basepill_think(self, self)

    if SERVER then
        local outofbody_entity = self:GetNW2Entity("Rosemary_outofbody_entity") --Rosemary_outofbody_entityRosemary_outofbody_entity


        if self:GetNWFloat("DisablePlayerMovement_duringjumpscare_pcr") >= CurTime() or IsValid(outofbody_entity) then
            self:SetWalkSpeed(0.01)
            self:SetRunSpeed(0.01)
        end

        if self:GetNW2Bool("suitmations_Persecution_mode") or self:GetNW2Float("suitmations_Persecution_speedup") > 0 then
            self:MoveForward()
        end
        --

        if not self:IsPossessed() and (not self:IsAIDisabled() or self:GetNW2Bool("suitmations_slumber_mode")) then

            local enemy = self:HasEnemy() and self:GetEnemy() or false

            if self:GetNW2Float("DivineFlareAnim_duration") > CurTime() then
                if enemy then
                    self:FaceTowards(enemy, nil, true)
                end
            end

            if not self:GetNW2Bool("suitmations_slumber_mode") then
                if enemy then

                    if not self:GetNW2Bool("suitmations_Persecution_mode") and self:GetNW2Float("suitmations_Persecution_speedup") <= 0 then
                        if math.random(1,40) == 1 and self:IsInRange(enemy, 600) and self:Visible(enemy) and self:GetNW2Float("suitmations_radiationbar") >= 25 then
                            self.formTable.gentoi_basepill_buttondown(self, self, 108)
                        end

                        if (self:IsInRange(enemy, 1100) and math.random(1,100) == 1) or (not self:IsInRange(enemy, 2200) and self:GetNW2Float("suitmations_radiationbar") >= 50) then
                            self.formTable.gentoi_basepill_buttondown(self, self, KEY_R)
                        end
                    else
                        if self:GetNW2Float("suitmations_radiationbar") >= 50 and self:IsInRange(enemy, 300) and math.random(1,70) == 1 then
                            self.formTable.gentoi_basepill_buttondown(self, self, 107)
                        end
                    end
                end
            end

            if not self:GetNW2Bool("suitmations_Persecution_mode") and self:GetNW2Float("suitmations_Persecution_speedup") <= 0 then
                if self:GetNW2Float("suitmations_radiationbar") <= 99 then
                    if not self:GetNW2Bool("suitmations_slumber_mode") then
                        if (enemy and not self:IsInRange(enemy,650)) or not enemy then
                            self.formTable.gentoi_basepill_buttondown(self, self, KEY_F)
                        end
                    else
                        if enemy and (self:IsInRange(enemy, 300) and self:Visible(enemy)) and self:GetNW2Float("suitmations_radiationbar") >= 60 then
                            self.formTable.gentoi_basepill_buttondown(self, self, KEY_F)
                        end
                    end
                else
                    if self:GetNW2Bool("suitmations_slumber_mode") then
                        if not enemy then
                            self.formTable.gentoi_basepill_buttondown(self, self, 108)
                        else
                            if IsValid(enemy) and self:IsInRange(enemy, 300) then
                                self.formTable.gentoi_basepill_buttondown(self, self, 107)
                            else
                                self.formTable.gentoi_basepill_buttondown(self, self, 108)
                            end
                        end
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