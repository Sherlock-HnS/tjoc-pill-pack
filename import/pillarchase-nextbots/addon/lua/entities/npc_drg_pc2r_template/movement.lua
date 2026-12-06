ENT.SpeedMultiplyer = 1

ENT.InitialWalkSpeed = 1
ENT.InitialRunSpeed = 1
ENT.InitialWalkAnimRate = 1
ENT.InitialRunAnimRate = 1
ENT.ShouldWalkframe = false
ENT.SpeedMultiplyer = 1
ENT.AccelerationMultiplyer = 1


function ENT:GetPuppet() return self end
function ENT:GodDisable() end
function ENT:GetPillUser() return self end

function ENT:SetCrouchedWalkSpeed(numb) if SERVER then self.InitialCrouchSpeed = numb end end
function ENT:SetWalkSpeed(numb) if SERVER then self.InitialWalkSpeed = numb end end
function ENT:SetRunSpeed(numb) if SERVER then self.InitialRunSpeed = numb end end
function ENT:SetJumpPower(numb) if SERVER then self.JumpPowerValv = numb end end

    function ENT:ResetInitialSettings(walkspeed,runspeed,walkrate,runrate, walkframedanim)
        self.InitialWalkSpeed = walkspeed
        self.InitialRunSpeed = runspeed
        self.InitialWalkAnimRate = 1
        self.InitialRunAnimRate = 1
        self.ShouldWalkframe = walkframedanim
    end
    
    function ENT:DirectPoseParametersTowards(pos, pitch, yaw, center)
        if isentity(pos) then
            pos = pos:WorldSpaceCenter()
        end

        center = center or self:WorldSpaceCenter()

        if isvector(pos) then
            local angle = (pos - center):Angle()
            local currentPitch = self:GetPoseParameter(pitch)
            local currentYaw = self:GetPoseParameter(yaw)
            local targetPitch = math.AngleDifference(angle.p, self:GetAngles().p)
            local targetYaw = math.AngleDifference(angle.y, self:GetAngles().y)
            self:SetPoseParameter(pitch, math.ApproachAngle(currentPitch, targetPitch, FrameTime() * 400))
            self:SetPoseParameter(yaw, math.ApproachAngle(currentYaw, targetYaw, FrameTime() * 400))
        else
            local currentPitch = self:GetPoseParameter(pitch)
            local currentYaw = self:GetPoseParameter(yaw)
            self:SetPoseParameter(pitch, math.ApproachAngle(currentPitch, 0, FrameTime() * 400))
            self:SetPoseParameter(yaw, math.ApproachAngle(currentYaw, 0, FrameTime() * 400))
        end
    end

    function ENT:DirectPoseParametersAngle(pos, pitch, yaw, center)
        if isentity(pos) then
            pos = pos:WorldSpaceCenter()
        end

        center = center or self:WorldSpaceCenter()

        if isangle(pos) then

            local newPitch = math.ApproachAngle(self:GetPoseParameter(pitch), pos.p, FrameTime() * 400)
            local newYaw = math.ApproachAngle(self:GetPoseParameter(yaw), pos.y, FrameTime() * 400)

            self:SetPoseParameter(pitch, newPitch)
            self:SetPoseParameter(yaw, newYaw)
        end
    end
    ENT.JumpInAirAndStride = 0
    ENT.airspeed = 100
    function ENT:MoveInAir()
        --[[
        if self:GetNW2Float("OM_NoMovement_noodles_jump") > CurTime() then return end
        if self:GetNW2Float("OM_NoMovement_noodles") > CurTime() then return end
        if self:GetNW2Float("OM_Noairmovemtn_noodles") > CurTime() then return end
        if self:IsOnGround() then return end

        local airspeed = self.RunSpeed / 4
        local force = 1.6

        if self:IsPossessed() then
            local possessor = self:GetPossessor()
            if not IsValid(possessor) then return end

            local direction = Vector(0, 0, 0)
            if possessor:DrG_ButtonDown(KEY_W) then
                direction = direction + self:PossessorForward()
            end
            if possessor:DrG_ButtonDown(KEY_S) then
                direction = direction - self:PossessorForward()
            end
            if possessor:DrG_ButtonDown(KEY_D) then
                direction = direction + self:PossessorRight()
            end
            if possessor:DrG_ButtonDown(KEY_A) then
                direction = direction - self:PossessorRight()
            end

            direction:Normalize()

            if direction ~= vector_origin and self.JumpInAirAndStride <= CurTime() then
                self.JumpInAirAndStride = CurTime() + 0.15

                local movementVelocity = direction * airspeed * force
                local currentVel = self:GetVelocity()
                local newVel = Vector(
                    movementVelocity.x + currentVel.x *  0.8,
                    movementVelocity.y + currentVel.y *  0.8,
                    currentVel.z
                )

                self:SetVelocity(newVel)
            end

        elseif IsValid(self:GetEnemy()) then
            if self.JumpInAirAndStride <= CurTime() then
                self.JumpInAirAndStride = CurTime() + 0.3

                local Thinking = self:ShouldChaseEntity_OM_Survivor(self:GetEnemy())
                local Response = Thinking["Response"] or "Run"
                local Reason = Thinking["Reason"] or "NULL"

                local enemyDir
                if self:GetNW2Bool("OM_character") then
                    if self.GlideReasonFunction and self:GlideReasonFunction(self:GetEnemy(), Response) then
                        enemyDir = self:GlideReasonFunction(self:GetEnemy(), Response)
                    else
                        if Response == "Run" then
                            if SERVER then
                                local path = self:GetPath()
                                path:SetGoalTolerance(0)
                                if IsValid(path) then
                                    if path:NextSegment() then
                                        enemyDir = (path:NextSegment().pos-self:GetPos())
                                        enemyDir.z = 0
                                        enemyDir:Normalize()
                                    end
                                end
                            end
                        end
                        if Response == "Chase" then
                            enemyDir = (self:GetEnemy():GetPos() - self:GetPos())
                            enemyDir.z = 0
                            enemyDir:Normalize()
                            if self:IsValid(self:GetEnemy()) then else return end
                        end
                    end
                else
                    enemyDir = (self:GetEnemy():GetPos() - self:GetPos())
                    enemyDir.z = 0
                    enemyDir:Normalize()
                    if self:IsValid(self:GetEnemy()) then else return end
                end

                if enemyDir then

                    local movementVelocity = enemyDir * airspeed * force
                    local currentVel = self:GetVelocity()
                    local newVel = Vector(
                        movementVelocity.x + currentVel.x * 0.8,
                        movementVelocity.y + currentVel.y * 0.8,
                        currentVel.z
                    )

                    self:SetVelocity(newVel)
                end
            end
        end
        ]]
    end

    function ENT:DoorCollision()
        if self.DoorCollisionDelay then return end
        for k,door in ipairs(ents.FindInSphere(self:LocalToWorld(Vector(0,0,0)), 80)) do
            if (door:GetClass() == 'prop_door_rotating' or door:GetClass() == 'func_door_rotating') then
                if door:GetClass() == 'prop_door_rotating' then
                    if door:GetInternalVariable('m_eDoorState') == 0 then continue end
                elseif door:GetClass() == 'func_door_rotating' then
                    if door:GetInternalVariable('m_toggle_state') == 1 then continue end
                end
                door:SetCollisionGroup(COLLISION_GROUP_IN_VEHICLE)
                self.DoorCollisionDelay = true

                timer.Simple(0.5,function()
                    if not IsValid(self) then return end
                    self.DoorCollisionDelay = false
                end)
                timer.Simple(0.8,function()
                    if not IsValid(self) then return end
                    if door:IsValid() then
                        door:SetCollisionGroup(COLLISION_GROUP_INTERACTIVE)
                    end
                end)
            end
        end
    end

    function ENT:DoorCode()
        if self.DoorDelay then return end
        for k,door in ipairs(ents.FindInSphere(self:LocalToWorld(Vector(0,0,0)), 60)) do
            if (door:GetClass() == 'prop_door_rotating' or door:GetClass() == 'func_door_rotating') then
                local toggle
                if door:GetClass() == 'prop_door_rotating' then
                    if door:GetInternalVariable('m_eDoorState') == 0 then
                        if not door:GetInternalVariable('m_bLocked') then
                            door:Fire('OpenAwayFrom', self:GetName())
                        end
                        toggle = 1
                    else
                        if self:IsPossessed() then
                            door:Fire('Close')
                        end
                    end
                elseif door:GetClass() == 'func_door_rotating' then
                    if door:GetInternalVariable('m_toggle_state') == 1 then
                        if not door:GetInternalVariable('m_bLocked') then
                            door:Fire('Open')
                        end
                        toggle = 1
                    else
                        toggle = 0
                        if self:IsPossessed() then
                            door:Fire('Close')
                        end
                    end
                end

                self.DoorDelay = true
                timer.Simple(0.5,function()
                    if door:IsValid() then
                        door:SetCollisionGroup(COLLISION_GROUP_INTERACTIVE)
                    end
                    self.DoorDelay = false
                end)
            end
        end
    end
    
if SERVER then

    function ENT:Approach(pos, nb)
        --if self:GetNW2Float("OM_NoMovement_noodles") > CurTime() then return end
        --if self:GetNW2Float("OM_NoMovement_noodles_jump") > CurTime() then return end
        if isentity(pos) then pos = pos:GetPos() end
        self.loco:Approach(pos, nb or 1)
    end

end