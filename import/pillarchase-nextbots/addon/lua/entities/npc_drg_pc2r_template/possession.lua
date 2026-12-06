
ENT.PossessionMovement = POSSESSION_MOVE_CUSTOM--POSSESSION_MOVE_8DIR

ENT.PossessionBinds = {
    [IN_JUMP] = {{
        coroutine = false,
        onkeydown = function(self)
            if self.JUMPFunc then
                self:JUMPFunc()
            end
        end
    }},
    [IN_ATTACK] = {{
        coroutine = true,
        onkeydown = function(self)
            if self.ATTACKFunc then
                self:ATTACKFunc()
            end
        end
    }},
    [IN_RELOAD] = {{
        coroutine = true,
        onkeydown = function(self)
            if self.RELOADFunc then
                self:RELOADFunc()
            end
        end
    }},
    [IN_ATTACK2] = {{
        coroutine = true,
        onkeydown = function(self)
            if self.ATTACK2Func then
                self:ATTACK2Func()
            end
        end
    }},
    [IN_USE] = {{
        coroutine = true,
        onkeydown = function(self)
            if self.INUSEFunc then
                self:INUSEFunc()
            end
        end
    }},
    [IN_DUCK] = {{
        coroutine = true,
        onkeydown = function(self)
            if self.INDUCKFunc then
                self:INDUCKFunc()
            end
        end
    }}
}

ENT.PossessionEnabled = true
ENT.PossessionPrompt = true
ENT.PossessionCrosshair = true
ENT.PossessionViews = {
   {
    offset = Vector(0, 35, -5),
    distance = 150,
    eyepos = false
  },
  {
    offset = Vector(20, 0, 20),
    distance = 0,
    eyepos = false
  }
}

ENT.JumpPowerValv = 400




    function ENT:INUSEFunc()
        self:DoorCode()
    end

if SERVER then

    function ENT:OnPossessed(possess)
        net.Start("OM_gentoi_base_CameraCode_n")
        net.WriteEntity(self)
        net.Send(possess)
    end
    function ENT:OnDispossessed(possess)
    end
    function ENT:KeyDown(press)
        local key = false
        if self:IsPossessed() then 
            local possesser = self:GetPossessor()
            key = possesser:KeyDown(press)
        else
            if math.random(1,45) == 1 then key = true end
        end
        return key
    end
    function ENT:PossessorTrace(options, anglewise)
        if not self:IsPossessed() then return end
        local origin, angles = self:PossessorView()
        if not anglewise then
            options = options or {}
            options.start = origin
            options.endpos = origin + angles:Forward() * 999999999
            return self:TraceLine(nil, options)
        else
            local entAng = self:GetAngles()
            local diff = Angle(math.NormalizeAngle(angles.p- entAng.p), math.NormalizeAngle(angles.y-entAng.y), math.NormalizeAngle(angles.r - entAng.r))
            return diff
        end
    end

    function ENT:CanUseControl_WASD(control)
        if control == "w" or control == "a" or control == "s" or control == "d" then
            return true
        end
    end
    function ENT:PossessionControls(forward, backward, right, left)
        if self._DisabledPossessionControls then return end

        local direction = self:GetPos()
        if forward and self:CanUseControl_WASD("w") then 
            direction = direction + self:PossessorForward() * 5
        elseif backward and self:CanUseControl_WASD("s") then 
            direction = direction - self:PossessorForward()   * 5  
        end

        if right and self:CanUseControl_WASD("d") then 
            direction = direction + self:PossessorRight() * 5
        elseif left and self:CanUseControl_WASD("a")  then
            direction = direction - self:PossessorRight() * 5
        end

        local currentanim = self.baseanim_nextbot_nick
        local lerpspeed = 7

        local animsshouldspnLerpSpeed = table.Copy(self.formTable.anims.ShouldMoveRotate_lerpspeed or {})
        if animsshouldspnLerpSpeed[currentanim] or (type(animsshouldspnLerpSpeed[currentanim]) == "function" and animsshouldspnLerpSpeed[currentanim](self)) then
            lerpspeed = (type(animsshouldspnLerpSpeed[currentanim]) == "function" and animsshouldspnLerpSpeed[currentanim](self)) or animsshouldspnLerpSpeed[currentanim]
        end
        self:SetMaxYawRate(300*(lerpspeed/7))

        local angle = direction

        if self.formTable.anims.ShouldMoveRotate and self.formTable.anims.ShouldMoveRotate[currentanim] ~= nil then
            local value = self.formTable.anims.ShouldMoveRotate[currentanim](self)

            if value == "notanything" then
                angle = self:GetPos()
            elseif value == "shiftlock" then
                --self:PossessionFaceForward()
                angle = self:GetPos()+self:GetPossessor():GetAimVector()
            elseif value == "notshftlock" then
                angle = direction
            elseif value == "assignedagnles" then
                angle = self:GetPos()+self:GetNW2Angle("pill_assignedangle"):Forward()*2
            end
        else
            angle = self:GetAngles():Forward()
                angle = direction
        end

        if direction ~= self:GetPos() then
            self:Approach(direction)
        end
        if angle ~= self:GetPos() then
            self:FaceTowards(angle)
        end
    end
end
