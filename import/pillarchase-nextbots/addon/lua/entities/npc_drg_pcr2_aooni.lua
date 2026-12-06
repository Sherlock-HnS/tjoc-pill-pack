if not DrGBase then return end -- return if DrGBase isn't installed
ENT.Base = 'npc_drg_pc2r_template' -- DO NOT TOUCH (obviously)

ENT.PrintName = 'Ao Oni'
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
    self.formTable = pk_pills.getPillTable("pill_pillarchaserecode_aooni")

    local tablevarable = {["player"] = self, ["entity"] = self, ["puppet"] = self}
    self.formTable.gentoi_basepill_init(self, self, self)

    self:SetModel("models/nick/pillarchaserecode/aooni.mdl") 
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

        local outofbody_entity = self:GetNW2Entity("aooni_grasshopper")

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
            for i,ent2 in ipairs(entityTable_pillarchase_recode()) do
                if self:GetNW2Bool("aooni_onivision_press") or ent2:GetNW2Float("aooni_infestion_debuff_pcr") >= CurTime() then  
                    if not self:HasSpotted(ent2) then
                        self:SpotEntity(ent2)
                    end
                end
            end

            local enemy = self:HasEnemy() and self:GetEnemy() or false

            if enemy then
                if self:GetNW2Bool("aooni_onivision_press") then
                    self.formTable.gentoi_basepill_buttondown(self, self, 107)
                end

                if self:GetNW2Float("palpercy_shouldturnaround") >= CurTime() then
                    self:FaceTowards(enemy)
                end
                if !IsValid(outofbody_entity) then
                    if not self:GetNW2Bool("aooni_burrow_press") and ((enemy:Health() > 20 and math.random(1,230) == 1) or (enemy:Health() <= 20 and math.random(1,30) == 1)) then
                        if self:IsInRange(enemy, 1300) and self:Visible(enemy) then
                            self.formTable.gentoi_basepill_buttondown(self, self, 108)
                        end
                    end

                    if not self:GetNW2Bool("aooni_BruteStrength_press") and math.random(1,230) == 1 then
                        self.formTable.gentoi_basepill_buttondown(self, self, KEY_R)
                    else
                        if self:GetNW2Bool("aooni_BruteStrength_press") then
                            local math2 = math.random(1,3)
                            if self:IsInRange(enemy, 1400) and self:Visible(enemy) and math2 ~= 1 then
                                self.formTable.gentoi_basepill_buttondown(self, self, 107)
                            else
                                self.formTable.gentoi_basepill_buttondown(self, self, 108)
                            end
                        end
                    end
                    if self:GetNW2Bool("aooni_burrow_press") and self:IsInRange(enemy, 140) then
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
                if self:GetNW2Bool("aooni_burrow_press") then
                    self.formTable.gentoi_basepill_buttondown(self, self, 108)
                end

                if math.random(1,175) == 1 then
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