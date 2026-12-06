
if SERVER then

    function ENT:PillAnim(Anim,speed)
        local anim = self.formTable.anims.default[Anim]

        local newdefualt = self.formTable.anims.newdefualt and table.Copy(self.formTable.anims.newdefualt)
        if newdefualt and newdefualt[Anim] then anim = newdefualt[Anim] end

        if self.AlternatePlaySolution then
            self:PlaySequence(anim, speed)
        else
            self:CallInCoroutine(function(self,delay)
                self:PlaySequenceAndMove(anim, speed)
            end)
        end
    end
    
    function ENT:OnUpdateAnimation()
        if self:IsDown() or self:IsDead() then return end
        local vel = self:GetVelocity():Length()

        local anims = table.Copy(self.formTable.anims.default or {})
        local anim = "idle"
        local animstatus = nil
        if self.anim and anims[self.anim] then
            anim = anims[self.anim]
            overrideRate = anims[self.anim .. "_rate"] or 1
            animstatus = self.anim

            local cycle = puppet:GetCycle()

            if not self.animStart then
                if cycle == 1 or (self.animCycle and self.animCycle > cycle) or (string.lower(anim) ~= string.lower(puppet:GetSequenceName(puppet:GetSequence()))) then
                    self.anim = nil
                    self.animCycle = nil
                elseif self.animCycle then self.animCycle = cycle end
            end
        elseif self:IsOnGround() then
            if vel > (self.WalkSpeed + self.RunSpeed) / 2 then
                anim = anims["run"] or anims["walk"] or anims["idle"]
                animstatus = (anims["run"] and "run") or (anims["walk"] and "walk") or (anims["idle"] and "idle")
            elseif vel > self.WalkSpeed / 4 then
                anim = anims["walk"] or anims["idle"]
                animstatus = (anims["walk"] and "walk") or (anims["idle"] and "idle")
            else
                anim = anims["idle"]
                animstatus = (anims["idle"] and "idle")
            end
        else
            anim = anims["glide"] or anims["idle"]
            animstatus = (anims["glide"] and "glide") or (anims["idle"] and "idle")
        end

        if anim == anims["idle"] or anim == anims["crouch"] then overrideRate = 1 end

        local newdefualt = self.formTable.anims.newdefualt and table.Copy(self.formTable.anims.newdefualt)
        if newdefualt and newdefualt[animstatus] then
            anim = newdefualt[animstatus]
        end

        if type(anim) == "function" then
            anim = anim(self, self)
        end

        self.baseanim_nextbot_nick = anim

        if self.formTable.anims.ShouldAlternate and self.formTable.anims.ShouldAlternate[anim] then
            if self.formTable.anims.ShouldAlternate[anim](self) ~= nil then
                anim = self.formTable.anims.ShouldAlternate[anim](self)
            end
        end

        return anim, self.AnimationRate_new
    end



    local MultSpeed = CreateConVar("drgbase_multiplier_speed", "1", {FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED})

    function ENT:AnimationWalkframes()

        self.SpeedMultiplyer = 1

        if self:GetNW2Float("OM_NoMovement_noodles") > CurTime() or self:GetNW2Float("OM_NoMovement_noodles_jump") > CurTime() then
            self.WalkSpeed = 1
            self.RunSpeed = 1
        else
            self.WalkSpeed = self.InitialWalkSpeed * self.SpeedMultiplyer
            self.RunSpeed = self.InitialRunSpeed * self.SpeedMultiplyer
        end
        
        if self.ShouldWalkframe then 
            if self:IsMoving() then
                local currentspeed = self:GetSpeed()

                self.WalkAnimRate = self.InitialWalkAnimRate * ( currentspeed / self.InitialWalkSpeed )
                self.RunAnimRate = self.InitialRunAnimRate * ( currentspeed /self.InitialRunSpeed )
            end
        elseif not self.ShouldWalkframe then
            self.WalkAnimRate = self.InitialWalkAnimRate
            self.RunAnimRate = self.InitialRunAnimRate 
        end

        if self:IsMoving() and self:IsRunning() then
            self:SetAcceleration((7.7 * (self.RunSpeed*MultSpeed:GetFloat()) *1.3) * self.AccelerationMultiplyer)
            self:SetDeceleration((7.7 * (self.RunSpeed*MultSpeed:GetFloat()) *1.3) * self.AccelerationMultiplyer)
        elseif self:IsMoving() and not self:IsRunning() then
            self:SetAcceleration((7.7 * (self.WalkSpeed*MultSpeed:GetFloat()) *1.3) * self.AccelerationMultiplyer)
            self:SetDeceleration((7.7 * (self.WalkSpeed*MultSpeed:GetFloat()) *1.3) * self.AccelerationMultiplyer)
        end
    end
    
end