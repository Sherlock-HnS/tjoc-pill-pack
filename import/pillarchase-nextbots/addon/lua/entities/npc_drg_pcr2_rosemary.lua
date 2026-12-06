
if not DrGBase then return end -- return if DrGBase isn't installed
ENT.Base = 'npc_drg_pc2r_template' -- DO NOT TOUCH (obviously)

ENT.PrintName = 'Rosemary'
ENT.Category = 'Pillar Chase Recode'
ENT.Models = {""}
ENT.ModelScale = 1
ENT.SpawnHealth = 1000
ENT.CollisionBounds = Vector(10, 10, 70)
ENT.BloodColor = BLOOD_COLOR_RED
ENT.MeleeAttackRange = 130

ENT.UseWalkframes = false

function ENT:IsAIDisabled()
    return self:GetNW2Bool("DrGBaseAIDisabled") or GetConVar("ai_disabled"):GetBool()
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
                local predictionTime = 0.95
                local enemyVelocity = enemy:GetVelocity()

                local predictedPos = enemy:EyePos()
                    + enemyVelocity * predictionTime
                    + Vector(0, 0, -50)

                tr = util.TraceLine({
                    start = startPos,
                    endpos = predictedPos,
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
    self.formTable = pk_pills.getPillTable("pill_pillarchaserecode_Rosemary")

    local tablevarable = {["player"] = self, ["entity"] = self, ["puppet"] = self}
    self.formTable.gentoi_basepill_init(self, self, self)

    self:SetModel("models/nick/pillarchaserecode/rosemary.mdl") 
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
        local outofbody_entity = self:GetNW2Entity("Rosemary_outofbody_entity")

        if self:GetNWFloat("DisablePlayerMovement_duringjumpscare_pcr") >= CurTime() or IsValid(outofbody_entity) then
            self:SetWalkSpeed(1)
            self:SetRunSpeed(1)
        end

        local Rosemary_FlightDirections = {
            Vector(1, 0, 0),
            Vector(-1, 0, 0),
            Vector(0, 1, 0),
            Vector(0, -1, 0),
            Vector(0, 0, 1),
            Vector(0, 0, -1),

            Vector(1, 1, 0):GetNormalized(),
            Vector(1, -1, 0):GetNormalized(),
            Vector(-1, 1, 0):GetNormalized(),
            Vector(-1, -1, 0):GetNormalized(),

            Vector(1, 0, 1):GetNormalized(),
            Vector(-1, 0, 1):GetNormalized(),
            Vector(0, 1, 1):GetNormalized(),
            Vector(0, -1, 1):GetNormalized(),

            Vector(1, 0, -1):GetNormalized(),
            Vector(-1, 0, -1):GetNormalized(),
            Vector(0, 1, -1):GetNormalized(),
            Vector(0, -1, -1):GetNormalized()
        }
        --[[ target:SetNW2Float("rosemary_SoulShiver_vfx" ]]
        if not self:IsPossessed() and not self:IsAIDisabled() then
            local enemy = self:HasEnemy() and self:GetEnemy() or false

            if enemy then
                if !IsValid(outofbody_entity) then
                    if enemy:GetNW2Float("rosemary_SoulShiver_vfx") <= CurTime() and enemy:GetNW2Float("rosemary_wilting_vfx") <= CurTime() and self:IsInRange(enemy, 900) and not self:GetNW2Bool("rosemary_essence_ability") and self:GetNW2Float("Rosemary_royal_speedboostduration") <= CurTime() and math.random(1,175) == 1 then
                        self.formTable.gentoi_basepill_buttondown(self, self, KEY_F)
                    end

                    if not self:GetNW2Bool("rosemary_demonicshriek_hold_ability") and self:GetNW2Float("Rosemary_royal_speedboostduration") <= CurTime() and math.random(1,75) == 1 and self:IsInRange(enemy, 1750) then
                        self.formTable.gentoi_basepill_buttondown(self, self, 108)
                    end 

                    if math.random(1,135) == 1 and self:IsInRange(enemy, 850) and self:GetNW2Float("Rosemary_royal_speedboostduration") <= CurTime()  then
                        self.formTable.gentoi_basepill_buttondown(self, self, KEY_R)
                    end 
                end

                if self:GetNW2Bool("rosemary_demonicshriek_hold_ability") then
                    local distance = 1000 * self:GetNW2Float("rosemary_demonicshriek_meter_ability")/100
                    if self:IsInRange(enemy,distance) then
                        self.formTable.gentoi_basepill_buttondown(self, self, 108)
                    end
                end

                if IsValid(outofbody_entity) then
                    if enemy:GetNW2Float("rosemary_SoulShiver_vfx") >= CurTime() then
                        self.formTable.gentoi_basepill_buttondown(self, self, 108)
                    end
                    local currentTime = CurTime()

                    if not outofbody_entity.Rosemary_NextPathUpdate or currentTime >= outofbody_entity.Rosemary_NextPathUpdate then
                        outofbody_entity.Rosemary_NextPathUpdate = currentTime + 0.5

                        local startPos = outofbody_entity:GetPos()
                        local targetPos = enemy:WorldSpaceCenter()

                        local step = 100
                        local stepSquared = step * step
                        local mins = Vector(-16, -16, -16)
                        local maxs = Vector(16, 16, 16)

                        local function GetKey(pos)
                            local x = math.Round(pos.x / step)
                            local y = math.Round(pos.y / step)
                            local z = math.Round(pos.z / step)

                            return x .. "_" .. y .. "_" .. z
                        end

                        local function CanMove(from, to)
                            return not util.TraceHull({
                                start = from,
                                endpos = to,
                                mins = mins,
                                maxs = maxs,
                                filter = {outofbody_entity, self},
                                mask = MASK_SOLID
                            }).Hit
                        end

                        local openSet = {}
                        local openSetLookup = {}
                        local cameFrom = {}
                        local gScore = {}
                        local fScore = {}
                        local positions = {}
                        local closedSet = {}

                        local startKey = GetKey(startPos)
                        local goalKey = GetKey(targetPos)

                        positions[startKey] = startPos
                        gScore[startKey] = 0
                        fScore[startKey] = startPos:DistToSqr(targetPos)

                        openSet[1] = startKey
                        openSetLookup[startKey] = true

                        local foundPath = false
                        local iterations = 0

                        while #openSet > 0 and iterations < 2500 do
                            iterations = iterations + 1

                            local bestIndex = 1
                            local bestKey = openSet[1]
                            local bestScore = fScore[bestKey]

                            for i = 2, #openSet do
                                local key = openSet[i]
                                local score = fScore[key]

                                if score < bestScore then
                                    bestIndex = i
                                    bestKey = key
                                    bestScore = score
                                end
                            end

                            local current = bestKey

                            openSetLookup[current] = nil
                            openSet[bestIndex] = openSet[#openSet]
                            openSet[#openSet] = nil

                            local currentPos = positions[current]

                            if current == goalKey or currentPos:DistToSqr(targetPos) <= stepSquared then
                                foundPath = current
                                break
                            end

                            closedSet[current] = true

                            for _, dir in ipairs(Rosemary_FlightDirections) do
                                local nextPos = currentPos + dir * step
                                local nextKey = GetKey(nextPos)

                                if not closedSet[nextKey] then
                                    if CanMove(currentPos, nextPos) then
                                        local tentativeG = gScore[current] + step

                                        if not gScore[nextKey] or tentativeG < gScore[nextKey] then
                                            cameFrom[nextKey] = current
                                            positions[nextKey] = nextPos
                                            gScore[nextKey] = tentativeG
                                            fScore[nextKey] = tentativeG + nextPos:DistToSqr(targetPos)

                                            if not openSetLookup[nextKey] then
                                                openSet[#openSet + 1] = nextKey
                                                openSetLookup[nextKey] = true
                                            end
                                        end
                                    end
                                end
                            end
                        end

                        if foundPath then
                            local path = {}
                            local current = foundPath

                            while current do
                                table.insert(path, 1, positions[current])
                                current = cameFrom[current]
                            end

                            outofbody_entity.Rosemary_FlightPath = path
                            outofbody_entity.Rosemary_FlightPathIndex = math.min(2, #path)
                        end
                    end

                    local path = outofbody_entity.Rosemary_FlightPath
                    local index = outofbody_entity.Rosemary_FlightPathIndex or 1

                    if path and path[index] then
                        local currentPos = outofbody_entity:GetPos()
                        local waypoint = path[index]

                        if currentPos:DistToSqr(waypoint) <= 80 * 80 then
                            index = index + 1
                            outofbody_entity.Rosemary_FlightPathIndex = index
                            waypoint = path[index]
                        end

                        if waypoint then
                            self:SetNW2Vector( "Rosemary_soultraversal_movevector", (waypoint - currentPos):GetNormalized() )
                        end
                    end
                end
            else
                if IsValid(outofbody_entity) then
                    --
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