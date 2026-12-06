if not DrGBase then return end -- return if DrGBase isn't installed
ENT.Base = 'drgbase_nextbot' -- DO NOT TOUCH (obviously)

-- lua --
DrGBase.IncludeFile("possession.lua")
DrGBase.IncludeFile("movement.lua")
DrGBase.IncludeFile("animations.lua")
DrGBase.IncludeFile("relationship.lua")


-- Misc --
ENT.RagdollOnDeath = true

-- AI --
ENT.Omniscient = false
ENT.SpotDuration = 30
ENT.RangeAttackRange = 800
ENT.MeleeAttackRange = 80
ENT.ReachEnemyRange = 40
ENT.AvoidEnemyRange = 0

-- Relationships --
ENT.Factions = {'FACTION_PC2R'}
ENT.Frightening = true
ENT.DefaultRelationship = D_HT
ENT.AllyDamageTolerance = 0
ENT.AfraidDamageTolerance = 0.33
ENT.NeutralDamageTolerance = 0.33

-- Locomotion --
ENT.Acceleration = 3000 
ENT.Deceleration = 3000 
ENT.JumpHeight = 30
ENT.StepHeight = 30
ENT.MaxYawRate = 400
ENT.DeathDropHeight = 5


-- Detection --
ENT.EyeBone = "head"
ENT.EyeOffset = Vector(0, 0, 0)
ENT.EyeAngle = Angle(0, 0, 0)
ENT.SightFOV = 150
ENT.SightRange = 15000
ENT.MinLuminosity = 0
ENT.MaxLuminosity = 1
ENT.HearingCoefficient = 1

-- Locomotion --
ENT.Acceleration = 1000
ENT.Deceleration = 1000
ENT.JumpHeight = 50
ENT.StepHeight = 20
ENT.MaxYawRate = 250
ENT.DeathDropHeight = 200

-- Climbing --
ENT.ClimbLedges = false
ENT.ClimbLedgesMaxHeight = math.huge
ENT.ClimbLedgesMinHeight = 0
ENT.LedgeDetectionDistance = 20
ENT.ClimbProps = false
ENT.ClimbLadders = false
ENT.ClimbLaddersUp = true
ENT.LaddersUpDistance = 20
ENT.ClimbLaddersUpMaxHeight = math.huge
ENT.ClimbLaddersUpMinHeight = 0
ENT.ClimbLaddersDown = false
ENT.LaddersDownDistance = 20
ENT.ClimbLaddersDownMaxHeight = math.huge
ENT.ClimbLaddersDownMinHeight = 0
ENT.ClimbSpeed = 60
ENT.ClimbUpAnimation = ACT_CLIMB_UP
ENT.ClimbDownAnimation = ACT_CLIMB_DOWN
ENT.ClimbAnimRate = 1
ENT.ClimbOffset = Vector(0, 0, 0)

function ENT:SetCrouchedWalkSpeed(numb) if SERVER then end end

function ENT:GetInfoNum(name, key)
    if self.IsPossessed and self:IsPossessed() then
        return self:GetPossessor():GetInfoNum(name, key)
    end
    return key
end

    function ENT:IsEnemy40(ent)
        if self:GetRelationship(ent) == D_HT then
            return true
        end
        return false
    end
    ENT.SpawnTime = 0 
    function ENT:CustomInitialize()
        self.SpawnTime = CurTime() +1
        if self.AddCustomInitialize then
            self:AddCustomInitialize()
        end
        
        self:SetNWBool("gentoi_basepill_faction", true)
        self:SetNW2Bool("gentoi_basepill_faction", true)
        self:SetNWBool("gent_gentoibase_hudpaint_loaded", true)

        if SERVER then
            self:LeaveFaction("FACTION_PC2R")
            self:AnimationWalkframes(self.WalkSpeed, self.RunSpeed, self.WalkAnimRate, self.RunAnimRate, true)
        end
    end

    function ENT:HandleAnimEvent(a,b,c,d,e)
        if self.CustomHandleAnimEvent then
            self:CustomHandleAnimEvent(a,b,c,d,e)
        end
    end
    
    function ENT:OnRemove()
        if self.RemoveSounds then
            self:RemoveSounds()
        end
    end

    ENT.AnimationRate_new = 0


    function ENT:CustomThink()
        --[[]
        if IsValid(self:GetEnemy()) then
            if self:GetEnemy():IsPlayer() then
            else
            end
        end
        ]]

        
        if self.AddCustomThink then
            self:AddCustomThink()
        end
        
        if self.CustomThinkKeybinds then
            self:CustomThinkKeybinds()
        end
        --self:MoveInAir()

        if self.formTable then
            local seq = self:GetSequence()
            local currentanim = self:GetSequenceName(seq)
            local rate = 1
            local animsshouldspn = table.Copy(self.formTable.anims.animrates or {})

            if animsshouldspn[currentanim] or (type(animsshouldspn[currentanim]) == "function" and animsshouldspn[currentanim](self)) then
                rate = (type(animsshouldspn[currentanim]) == "function" and animsshouldspn[currentanim](self)) or animsshouldspn[currentanim]
            end
            if rate > 12 then
                rate = 12
            end

            self.IdleAnimRate = rate
            self.InitialWalkAnimRate = rate
            self.InitialRunAnimRate = rate
            self.JumpAnimRate = rate
            self.AnimationRate_new = rate
        end
        
        if SERVER then
            if self:IsMoving() and not self:IsPossessed() then
                self:DoorCode() 
            end
            self:DoorCollision()

            if self.AltSoundEffectsPC2Think then
                self:AltSoundEffectsPC2Think()
            end
            self:AnimationWalkframes()
            if not self.CustomParameters then
                if self:IsPossessed() then
                    self:DirectPoseParametersAngle(self:PossessorTrace({}, true), "aim_pitch", "aim_yaw", self:EyePos())
                elseif self:HasEnemy() then
                    self:DirectPoseParametersTowards(self:GetEnemy():EyePos(), "aim_pitch", "aim_yaw", self:EyePos())
                else
                    self:DirectPoseParametersTowards(nil, "aim_pitch", "aim_yaw", self:EyePos())
                end
            else
                self:CustomParameters()
            end
        end
    end

    function ENT:OnTakeDamage(dmg, hitgroup)
        self:SpotEntity(dmg:GetAttacker())
     end  
    
if SERVER then
    function ENT:_BaseInitialize()
        self.Width = self:BoundingRadius() * 0.1
    end

    function ENT:OnLandOnGround()
    end

    function ENT:OnIdle()
        if self.OnIdleDebounceN then return end
        self.OnIdleDebounceN = true
        local OnIdleCount = math.random(1,2)
        if OnIdleCount == 1 or self.ShouldIdlePatrol_PC2 then
            self:AddPatrolPos(self:RandomPos(1500))
        end
        timer.Simple(1,function()
            if not IsValid(self) then return end
            self.OnIdleDebounceN = false
        end)
    end

    function ENT:OnChaseEnemy(enemy) 
    end

    function ENT:OnLastEnemy() 
    end

    function ENT:OnAvoidAfraidOf(enemy) 
    end

    function ENT:OnReachedPatrol(pos)
    end 

    function ENT:OnPatrolling(pos) 
    end
end

AddCSLuaFile()
DrGBase.AddNextbot(ENT)