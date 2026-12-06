AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"

ENT.PrintName = "Custard"
ENT.Spawnable = false
ENT.AdminOnly = false

ENT.Category = "Pillar Chase Recode"

ENT.Nickpills_pillarchase_stricken_custard_burst_damage = 25

ENT.Nickpills_pillarchase_stricken_deploy_inflict_duration = 10
ENT.Nickpills_pillarchase_stricken_deploy_inflict_persecond = 2
ENT.Nickpills_pillarchase_stricken_deploy_inflict_tickspeed = 1
ENT.Nickpills_pillarchase_stricken_deploy_infectiongive = 35
ENT.Nickpills_pillarchase_stricken_deploy_radius_multiplyer = 1
ENT.Nickpills_pillarchase_stricken_deploy_explode_radius_multiplyer = 1

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "PlyOwner")
    self:NetworkVar("Entity", 1, "EntOwner")
    self:NetworkVar("Entity", 2, "PuppetOwner")

    self:NetworkVar("Bool", 3, "FollowEntity")
    self:NetworkVar("Bool", 4, "ShouldFunctiondeployed")
    self:NetworkVar("Bool", 5, "ShouldFunctionProp1")

    self:NetworkVar("Bool", 6, "Drained")
end

function ENT:Explode()

    if self:GetShouldFunctiondeployed() then
        self:EmitSound("pillarchaserecode/stricken/puddleexplod.wav")
        if SERVER then
            local ply = self:GetPlyOwner()
            local ent = self:GetEntOwner()

            for i, ent2 in pairs(ents.FindInSphere(self:GetPos(), 450 * self.Nickpills_pillarchase_stricken_deploy_explode_radius_multiplyer)) do
                if (ent2:IsPlayer() or ent2:IsNextBot() or ent2:IsNPC()) and ent2:Health() >= 0.1 then
                    if ent2 == user then continue end
                    if ent2 == ply then
                        ent:SetNW2Float("stricken_pillarchase_bar", math.Clamp(ent:GetNW2Float("stricken_pillarchase_bar") + self.Nickpills_pillarchase_stricken_deploy_infectiongive, 0, 100) )
                        continue
                    end
                    if ent2:IsPlayer() and ent2:Team() == TEAM_SPECTATOR then continue end
                    if bit.band(ent2:GetFlags(), FL_NOTARGET) ~= 0 then continue end

                    if not ConsideredAsEnemy_basepills(ply, ent, ent2) then continue end

                    if IsValid(ent2) then
                        Gentoi_dynamic_attacking({
                            ply = ply,
                            target = ent2,
                            DamageNumb = self.Nickpills_pillarchase_stricken_custard_burst_damage,
                            damagetype = DMG_RADIATION,
                            CustomDamageSound = nil,
                            damagesound = true,
                            ShouldBlood = true,
                            flingremoveal = true,
                            ShouldBloodEffect = true
                        })
                    end
                end
            end

            self:Remove()
        end
        
        local effectdata = EffectData()
        effectdata:SetOrigin(self:GetPos())
        util.Effect("stricken_custard_explode_pcr", effectdata, true, true)
    end
end

function ENT:Use(user)
    self:Explode()
end

if SERVER then

    function ENT:Initialize()
        if SERVER then
            self:SetModel("models/nick/pillarchaserecode/stricken/custard.mdl")
        end

        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_NONE)
        self:SetSolid(SOLID_VPHYSICS)

        local phys = self:GetPhysicsObject()

        if IsValid(phys) then
            phys:EnableMotion(false)
        end

        self:SetCollisionGroup(COLLISION_GROUP_DEBRIS)

        self:EmitSound("pillarchaserecode/stricken/custardboiling.wav")
    end
    function ENT:OnRemove()
        self:StopSound("pillarchaserecode/stricken/custardboiling.wav")
    end

    function ENT:Think()

        if self:GetDrained() then
            self:StopSound("pillarchaserecode/stricken/custardboiling.wav")
        else
        end

        if self:GetFollowEntity() then
            local puppet = self:GetPuppetOwner()

            if IsValid(puppet) then
                local bone = puppet:LookupBone("custard")

                if bone then
                    local bonePos, boneAng = puppet:GetBonePosition(bone)

                    self:SetPos(bonePos)
                    self:SetAngles(boneAng)
                end
            end
        end

        if self:GetShouldFunctionProp1() and not self.ShouldFunctionProp then

            self.ShouldFunctionProp = true
            self.ShouldFunctionPropStart = CurTime()

            self:SetMoveType(MOVETYPE_VPHYSICS)
            self:SetSolid(SOLID_VPHYSICS)

            local phys = self:GetPhysicsObject()

            if IsValid(phys) then
                phys:EnableMotion(true)
                phys:Wake()
            end
        end

        if self.ShouldFunctionProp then

            local elapsed = CurTime() - self.ShouldFunctionPropStart

            if elapsed >= 4 then

                local fade = math.Clamp(
                    (elapsed - 4) / 1,
                    0,
                    1
                )

                self:SetColor(Color(255, 255, 255, 255 * (1 - fade)))
                self:SetRenderMode(RENDERMODE_TRANSALPHA)

                if fade >= 1 then
                    self:Remove()
                end

            end

        end


        if self:GetShouldFunctiondeployed() then
            if SERVER then
                local ply = self:GetPlyOwner()
                local ent = self:GetEntOwner()

                for i, ent2 in pairs(ents.FindInSphere(self:GetPos(), 350 * self.Nickpills_pillarchase_stricken_deploy_radius_multiplyer)) do
                    if (ent2:IsPlayer() or ent2:IsNextBot() or ent2:IsNPC()) and ent2:Health() >= 0.1 then
                        if ent2 == ply then continue end
                        if ent2:IsPlayer() and ent2:Team() == TEAM_SPECTATOR then continue end
                        if bit.band(ent2:GetFlags(), FL_NOTARGET) ~= 0 then continue end

                        if not ConsideredAsEnemy_basepills(ply, ent, ent2) then continue end

                        if IsValid(ent2) then
                            if ent2:GetNW2Float("stricken_infection_vfx") <= CurTime() then
                                stricken_infection_affect({
                                    target = ent2,
                                    duration = self.Nickpills_pillarchase_stricken_deploy_inflict_duration,
                                    damagepersec = self.Nickpills_pillarchase_stricken_deploy_inflict_persecond,
                                    tickspeed = self.Nickpills_pillarchase_stricken_deploy_inflict_tickspeed
                                })
                            end
                        end
                    end
                end
            end
        end


        self:NextThink(CurTime())
        return true
    end
else

    function ENT:Think()
        if self:GetDrained() then
        else
            local dlight = DynamicLight(self:EntIndex())

            if dlight then
                dlight.pos = self:GetPos()
                dlight.r = 150
                dlight.g = 0
                dlight.b = 255

                dlight.brightness = 2
                dlight.Decay = 1000
                dlight.Size = 200
                dlight.DieTime = CurTime() + 0.1
            end
        end

        self:NextThink(CurTime())
        return true
    end
end



if SERVER then

    local stricken_list = {}

    function stricken_infection_affect(effectdata)
        stricken_list[effectdata.target] = {
            duration = CurTime() + (effectdata.duration or 2),
            damagepersec = effectdata.damagepersec or 2,
            tickspeed = effectdata.tickspeed or 2,
            nexttick = CurTime()
        }
    end

    hook.Add("Think", "stricken_infection_affect", function()
        for ent, data in pairs(stricken_list) do
            if !IsValid(ent) or data.duration <= CurTime() then
                stricken_list[ent] = nil
                continue
            end

            if data.nexttick <= CurTime() then
                if not (SherlockHNS and ent:IsPlayer()) then ent:TakeDamage(data.damagepersec) end
                data.nexttick = CurTime() + data.tickspeed
            end
            ent:SetNW2Float("stricken_infection_vfx", CurTime()+0.2)
        end
    end)

else

    local infectionloop = "pillarchaserecode/Stricken/custardeffect.wav"
    local vignete = Material("icons/pillarchase/vignete.png")

    local infection_sound

    hook.Add("Think", "stricken_infection_sound", function()
        local ply = LocalPlayer()
        if !IsValid(ply) then return end

        local infected = ply:GetNW2Float("stricken_infection_vfx") >= CurTime()

        if infected then
            if !infection_sound then
                infection_sound = CreateSound(ply, infectionloop)
                infection_sound:PlayEx(0, 100)
            end

            infection_sound:ChangeVolume(1, 0.5)
        else
            if infection_sound then
                infection_sound:ChangeVolume(0, 0.5)
            end
        end
    end)
    hook.Add("HUDPaint", "stricken_infection_hud", function()
        local ply = LocalPlayer()

        ply.stricken_infection_vfx_lerp = ply.stricken_infection_vfx_lerp and Lerp(FrameTime() * 3, ply.stricken_infection_vfx_lerp, ply:GetNW2Float("stricken_infection_vfx") >= CurTime() and 1 or 0) or 0

        if ply.stricken_infection_vfx_lerp >= 0.02 then
            local screenW, screenH = ScrW(), ScrH()

            local pulse = (math.sin(CurTime() * 4) + 1) * 0.5
            local alpha = Lerp(pulse, 100, 220) * ply.stricken_infection_vfx_lerp

            surface.SetMaterial(vignete)
            surface.SetDrawColor(255, 90, 255, alpha)
            surface.DrawTexturedRect(0, 0, screenW, screenH)
        end
    end)


end


