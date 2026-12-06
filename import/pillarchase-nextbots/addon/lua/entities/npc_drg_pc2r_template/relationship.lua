if SERVER then
    function ENT:ReconizedAsOMCharacter(ent)
        local valv = false
        if self.DRG_NPCinfected then return false end

        if IsValid(ent) then
            if ent:GetNW2Bool("gentoi_basepill_faction") then
                valv = true
                if GetConVar("gentoipills_pvp"):GetBool() then
                    valv = false
                end
            end
        end
        return valv
    end

    function ENT:HasSpotted(ent, absolute)
        if not IsValid(ent) then return false end

        if self:ReconizedAsOMCharacter(ent) == true then
            return false
        end
        if ent == self then return true end
        if not absolute and self:IsOmniscient() then return true end
        return self._DrGBaseSpotted[ent] or false
    end

    function ENT:SetEnemy(enemy)

        if self:ReconizedAsOMCharacter(enemy) == true then
            return
        else
        end
        self:SetNW2Entity("DrGBaseEnemy", enemy)
        self:SetNW2Bool("DrGBaseNemesis", false)
    end
    function ENT:SetNemesis(nemesis)
        if self:ReconizedAsOMCharacter(enemy) == true then
            return
        else
        end
        self:SetNW2Entity("DrGBaseEnemy", nemesis)
        self:SetNW2Bool("DrGBaseNemesis", true)
    end

    local function SpotTimerName(self, ent)
        return "DrGBaseNB"..self:GetCreationID().."SpotENT"..ent:GetCreationID()
    end
    
    function ENT:SpotEntity(ent)
        if not IsValid(ent) then return end
        if ent:IsPlayer() and not ent:Alive() then return end
        if ent:IsPlayer() and GetConVar("ai_ignoreplayers"):GetBool() then return end
        if self:GetSpotDuration() == 0 then return end
        
        if self:ReconizedAsOMCharacter(ent) == true then
            return
        else
        end

        local spotted = self:HasSpotted(ent)
        self._DrGBaseLastTimeSpotted[ent] = CurTime()
        self._DrGBaseSpotted[ent] = true
        local disp = self:GetRelationship(ent, true)
        if disp == D_HT or disp == D_LI or disp == D_FR then
            self._DrGBaseRelationshipCachesSpotted[disp][ent] = true
        end
        self:UpdateKnownPosition(ent)
        if self._DrGBasePatrolSound and
        self._DrGBasePatrolSound:GetSound().Entity == ent then
            self:RemovePatrol(self._DrGBasePatrolSound)
        end
        if not spotted then
            self:OnSpotted(ent)
            if ent:IsPlayer() then
                net.Start("DrGBaseNextbotPlayerAwareness")
                net.WriteEntity(self)
                net.WriteBit(true)
                net.Send(ent)
            end
        end
        local timerName = SpotTimerName(self, ent)
        timer.Remove(timerName)
        if self:GetSpotDuration() <= 0 then return end
        timer.Create(timerName, self:GetSpotDuration(), 1, function()
            if not IsValid(self) or not IsValid(ent) then return end
            self:LoseEntity(ent)
        end)
    end

    function ENT:GetRelationship(ent, absolute)
        if not IsValid(ent) then return D_ER end
        if self == ent then return D_ER end
        if self:ReconizedAsOMCharacter(ent) == true then return D_LI end
        local disp = self._DrGBaseRelationships[ent]
        if not absolute and self:IsIgnored(ent) then
            return D_NU
        else return disp or DEFAULT_DISP end
    end
    
    function ENT:IsAlly(ent)
        if self:ReconizedAsOMCharacter(ent) == true then return true end

        return self:GetRelationship(ent) == D_LI
    end
    function ENT:IsEnemy(ent)
        if self:ReconizedAsOMCharacter(ent) == true then return false end

        return self:GetRelationship(ent) == D_HT
    end
    function ENT:IsAfraidOf(ent)
        if self:ReconizedAsOMCharacter(ent) == true then return false end

        return self:GetRelationship(ent) == D_FR
    end
    function ENT:IsHostile(ent)
        if self:ReconizedAsOMCharacter(ent) == true then return true end

        local disp = self:GetRelationship(ent)
        return disp == D_HT or disp == D_FR
    end
    function ENT:IsNeutral(ent)
        if self:ReconizedAsOMCharacter(ent) == true then return false end

        return self:GetRelationship(ent) == D_NU
    end
end
