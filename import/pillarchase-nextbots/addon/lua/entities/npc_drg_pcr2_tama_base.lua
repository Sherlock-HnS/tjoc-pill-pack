if not DrGBase then return end -- return if DrGBase isn't installed
ENT.Base = 'npc_drg_pc2r_template' -- DO NOT TOUCH (obviously)

ENT.Models = {""}
ENT.ModelScale = 1
ENT.SpawnHealth = 1000
ENT.CollisionBounds = Vector(10, 10, 70)
ENT.BloodColor = BLOOD_COLOR_RED
ENT.MeleeAttackRange = 130

ENT.UseWalkframes = false

function ENT:UpdateTransmitState()
    return TRANSMIT_ALWAYS
end

if SERVER then
    function ENT:ShouldRun() return true end

    function ENT:IsAIDisabled()
        return self:GetNW2Bool("DrGBaseAIDisabled") or GetConVar("ai_disabled"):GetBool() or self:GetNW2Float("palpercy_overcharge_stun") >= CurTime() or self:GetNWFloat("DisablePlayerMovement_duringjumpscare_pcr") >= CurTime()
    end

    function ENT:UpdateTransmitState()
        return TRANSMIT_ALWAYS
    end
                
    -- Coroutine --
    local ComputeDelay = 0.7

    local function ShouldCompute(self, path, pos)
        if not IsValid(path) then return true end
        local segments = #path:GetAllSegments()
        if path:GetAge() >= ComputeDelay*segments then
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
                path:Update(self)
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

end

function ENT:OnReachedPatrol()
end
function ENT:OnPatrolUnreachable()
end
function ENT:OnPatrolling(...)
end
function ENT:OnIdle()
end

ENT.CloseUp_PC2 = 0

function ENT:TamaBase_follow()
    if not SERVER then return end

    if self:GetNWFloat("DisablePlayerMovement_duringjumpscare_pcr") >= CurTime() then
        self:SetWalkSpeed(0.1)
        self:SetRunSpeed(0.1)
        self:SetCrouchedWalkSpeed(0.1)
    end

    if not self:IsPossessed() then
        if self:IsAIDisabled() then return end
        if not self:HasEnemy() then
            local spawnentity = self:GetNW2Entity("palpercyowner")
            if IsValid(spawnentity) then

                if self.CloseUp_PC2 == 0 then
                    self.CloseUp_PC2 = math.random(40,120)
                end

                if self.TamaBase_follow_custom then
                    if self:TamaBase_follow_custom() then return end
                end

                if self:IsInRange(spawnentity, self.CloseUp_PC2) then
                else
                    self:AddPatrolPos(spawnentity:GetPos())
                    self.CloseUp_PC2 = math.random(40,120)
                    
                end
            else

                if self.TamaBase_follow_custom then
                    if self:TamaBase_follow_custom() then return end
                end

                self:AddPatrolPos(self:RandomPos(500))

            end
        end
    end
end
AddCSLuaFile()