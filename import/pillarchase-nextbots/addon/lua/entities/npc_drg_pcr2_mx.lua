if not DrGBase then return end -- return if DrGBase isn't installed
ENT.Base = 'npc_drg_pc2r_template' -- DO NOT TOUCH (obviously)

ENT.PrintName = 'MX'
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
                    endpos = (self:GetNW2Bool("CrumblingRoute_modde_brutumdeply") and (enemy:GetPos() + enemy:GetVelocity()*0.2) or enemy:EyePos())+ (self:GetNW2Bool("CrumblingRoute_modde_brutumdeply") and Vector(0,0,0) or Vector(0,0,-50)),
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
    self.formTable = pk_pills.getPillTable("pill_pillarchaserecode_mx")

    local tablevarable = {["player"] = self, ["entity"] = self, ["puppet"] = self}
    self.formTable.gentoi_basepill_init(self, self, self)

    self:SetModel("models/nick/pillarchaserecode/mx.mdl") 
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
        if self:GetNW2Bool("Demise_modde_brutum") then
            self:Approach(self:GetPos()+self:GetAngles():Forward())
        end
    end
    if SERVER then
        for i,v in pairs(self._DrGBaseSpotted) do
            if not v then
                self._DrGBaseSpotted[i] = nil
            end
        end

        if not self:IsPossessed() then

            if self:GetNW2Bool("CrumblingRoute_modde_brutum") then
                if not self:HasEnemy() then
                    self.formTable.gentoi_basepill_buttondown(self, self, 108)
                end
            end

            if self:GetNW2Bool("GoliathanLeap_grabplayer") then
                if not self:HasEnemy() then
                    self.formTable.gentoi_basepill_buttondown(self, self, 108)
                end
            end

            if self:GetNW2Bool("Demise_modde_brutum") and IsValid(self:GetNW2Entity("MX_demise_target")) then
                local nearest = self:GetPos() + self:GetForward()*60
                local nearestDistance = 800^2

                for i,v in pairs(self._DrGBaseSpotted) do
                    if IsValid(i) then else continue end
                    if (i:IsPlayer() or i:IsNextBot() or i:IsNPC()) and i:Health() >= 0.1 then
                        if i == ply then continue end
                        if i:IsPlayer() and i:Team() == TEAM_SPECTATOR then continue end
                        if bit.band(i:GetFlags(), FL_NOTARGET) ~= 0 then continue end

                        if not ConsideredAsEnemy_basepills(ply, ent, i) then continue end
                        
                        if v and IsValid(i) then
                            local distance = self:GetPos():DistToSqr(i:GetPos())

                            if distance < nearestDistance then
                                nearestDistance = distance
                                nearest = i
                            end
                        end
                    end
                end

                if not IsValid(nearest) then

                    local nearestWall
                    local nearestWallDistance = math.huge

                    for i = 0, 360, 15 do
                        local direction = Angle(0, i, 0):Forward()

                        local tr = util.TraceLine({
                            start = self:GetPos() + Vector(0,0,30),
                            endpos = self:GetPos() + Vector(0,0,30) + direction * 800,
                            filter = {self, self:GetPossessor()},
                            mask = MASK_SOLID_BRUSHONLY
                        })

                        if tr.Hit then
                            --debugoverlay.Line(self:GetPos(), tr.HitPos, 10, Color(255, 255, 0), false)
                        end

                        if tr.Hit and math.abs(tr.HitNormal.z) < 0.3 then
                            local distance = self:GetPos():DistToSqr(tr.HitPos)

                            if distance < nearestWallDistance then
                                nearestWallDistance = distance
                                nearestWall = tr.HitPos
                            end
                        end
                    end

                    if nearestWall then
                        nearest = nearestWall

                        --debugoverlay.Cross(nearestWall, 20, 10, Color(0, 255, 0), false)
                    end
                end

                if self:FollowPath(nearest) == "unreachable" then
                    self:OnEnemyUnreachable(nearest)
                end
            end
        end
    end
end


function ENT:OnChaseEnemy(enemy)
    local shoulddefualtchase = true

    --[[
    if self:GetNW2Bool("CrumblingRoute_modde_brutum") then
        self.formTable.gentoi_basepill_buttondown(self, self, 107)
    end

    if not self:GetNW2Bool("CrumblingRoute_modde_brutum") then
        if math.random(1,220) == 1 then self.formTable.gentoi_basepill_buttondown(self, self, KEY_F) end
    end
    ]]

    if not self:GetNW2Bool("Demise_modde_brutum") then
        if self:IsInRange(enemy, 1400) then
            if math.random(1,80) == 1 then self.formTable.gentoi_basepill_buttondown(self, self, KEY_SPACE) end
        end
    end

    if not self:GetNW2Bool("GoliathanLeap_grabplayer") then
        if not self:GetNW2Bool("Demise_modde_brutum") then
            if math.random(1,35) == 1 then self.formTable.gentoi_basepill_buttondown(self, self, 108) end
        end
    end


    if self:GetNW2Bool("Demise_modde_brutum") and IsValid(self:GetNW2Entity("MX_demise_target")) then
        local nearest = self:GetPos() + self:GetForward()*60
        local nearestDistance = 800^2

        for i,v in pairs(self._DrGBaseSpotted) do
            if IsValid(i) then else continue end
            if (i:IsPlayer() or i:IsNextBot() or i:IsNPC()) and i:Health() >= 0.1 then
                if i == ply then continue end
                if i:IsPlayer() and i:Team() == TEAM_SPECTATOR then continue end
                if bit.band(i:GetFlags(), FL_NOTARGET) ~= 0 then continue end

                if not ConsideredAsEnemy_basepills(ply, ent, i) then continue end
                
                if v and IsValid(i) then
                    local distance = self:GetPos():DistToSqr(i:GetPos())

                    if distance < nearestDistance then
                        nearestDistance = distance
                        nearest = i
                    end
                end
            end
        end

        if not IsValid(nearest) then

            local nearestWall
            local nearestWallDistance = math.huge

            for i = 0, 360, 15 do
                local direction = Angle(0, i, 0):Forward()

                local tr = util.TraceLine({
                    start = self:GetPos() + Vector(0,0,30),
                    endpos = self:GetPos() + Vector(0,0,30) + direction * 800,
                    filter = {self, self:GetPossessor()},
                    mask = MASK_SOLID_BRUSHONLY
                })

                if tr.Hit then
                    --debugoverlay.Line(self:GetPos(), tr.HitPos, 10, Color(255, 255, 0), false)
                end

                if tr.Hit and math.abs(tr.HitNormal.z) < 0.3 then
                    local distance = self:GetPos():DistToSqr(tr.HitPos)

                    if distance < nearestWallDistance then
                        nearestWallDistance = distance
                        nearestWall = tr.HitPos
                    end
                end
            end

            if nearestWall then
                nearest = nearestWall

                --debugoverlay.Cross(nearestWall, 20, 10, Color(0, 255, 0), false)
            end
        end

        if self:FollowPath(nearest) == "unreachable" then
            self:OnEnemyUnreachable(nearest)
        end
        shoulddefualtchase = false
    end

    if shoulddefualtchase then
        if self:FollowPath(enemy) == "unreachable" then
            self:OnEnemyUnreachable(enemy)
        end
    end
end

function ENT:HandleEnemy()
    local enemy = self:GetEnemy()
    local relationship = self:GetRelationship(enemy)
    if relationship == D_HT then
        local visible = self:Visible(enemy)
        if not self:IsInRange(enemy, self.ReachEnemyRange) or not visible then
            if self:OnChaseEnemy(enemy) ~= true then
            end
        elseif self:IsInRange(enemy, self.AvoidEnemyRange) and visible and
        not self:IsInRange(enemy, self.MeleeAttackRange) then
            if self:OnAvoidEnemy(enemy) ~= true then
                self:FollowPath(self:GetPos():DrG_Away(enemy:GetPos()))
            end
        elseif self:OnIdleEnemy(enemy) ~= true then self:FaceTowards(enemy) end
        if IsValid(enemy) and self:Visible(enemy) then self:AttackEntity(enemy) end
    elseif relationship == D_FR then
        local visible = self:Visible(enemy)
        if self:IsInRange(enemy, self.AvoidAfraidOfRange) and visible then
            if self:OnAvoidAfraidOf(enemy) ~= true then
                self:FollowPath(self:GetPos():DrG_Away(enemy:GetPos()))
            end
        elseif self:OnIdleAfraidOf(enemy) ~= true then self:FaceTowards(enemy) end
        if IsValid(enemy) and self:Visible(enemy) then self:AttackEntity(enemy) end
    elseif relationship == D_LI then self:OnAllyEnemy(enemy)
    elseif relationship == D_NU then self:OnNeutralEnemy(enemy) end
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