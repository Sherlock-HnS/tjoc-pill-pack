AddCSLuaFile()

ENT.Base = "base_anim"
ENT.Type = "anim"

ENT.PrintName = "Valem Clones"
ENT.Spawnable = false
ENT.AdminOnly = false

ENT.AutomaticFrameAdvance = true

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "PlyOwner")
    self:NetworkVar("Entity", 1, "EntOwner")
    self:NetworkVar("Entity", 2, "PuppetOwner")

    self:NetworkVar("Bool", 3, "IsEnabled")
    self:NetworkVar("Float", 4, "MoveForwardDuration")
    self:NetworkVar("Float", 5, "DurationTime")
    self:NetworkVar("Bool", 6, "BeingSnapped")
end

if SERVER then
    ENT.Nickpills_pillarchase_valem_trickeryrange_damage = 5
    ENT.Nickpills_pillarchase_valem_Trickery_detection_rangemultiplyer = 1
    ENT.Nickpills_pillarchase_valem_Trickery_yoursafe_duration = 13
    function ENT:Initialize()
        self:SetModel("models/nick/pillarchaserecode/valem.mdl")
        self:SetNotSolid(true)
        self:DrawShadow(false)
        self:SetMoveType(MOVETYPE_NONE)
        self:SetSolid(SOLID_NONE)
        self:SetCollisionGroup(COLLISION_GROUP_IN_VEHICLE)


        local sequence = self:LookupSequence("idle")

        if sequence >= 0 then
            self:ResetSequence(sequence)
            self:SetCycle(0)
            self:SetPlaybackRate(1)
        end
    end

    ENT.Valem_clone_distribute = {}

    function ENT:Think()


        local ply = self:GetPlyOwner()
        local ent = self:GetEntOwner()

        if self:GetMoveForwardDuration() > 2 then
            self:SetPos(self:GetPos()+self:GetForward()*self:GetMoveForwardDuration())
            self:SetMoveForwardDuration(self:GetMoveForwardDuration() * 0.95)
        else

            local nearest
            local nearestDist = math.huge

            local attackPos = self:GetPos() + Vector(0,0,30)
            local range = 750
            for _, ent2 in pairs(ents.FindInSphere(attackPos, range )) do
                if (ent2:IsPlayer() or ent2:IsNextBot() or ent2:IsNPC()) and ent2:Health() >= 0.1 then
                    if ent2 == ply then continue end
                    if ent2:IsPlayer() and ent2:Team() == TEAM_SPECTATOR then continue end
                    if bit.band(ent2:GetFlags(), FL_NOTARGET) ~= 0 then continue end

                    if not ConsideredAsEnemy_basepills(ply, ent, ent2) then continue end

                    if IsValid(ent2) then
                        local dist = self:GetPos():Distance(ent2:GetPos())

                        if dist <= 150 * self.Nickpills_pillarchase_valem_Trickery_detection_rangemultiplyer then
                            if ent2:GetNW2Float("valem_youaresafe_darken_vfx") <= CurTime() then
                                Gentoi_dynamic_attacking({
                                    ply = ply,
                                    target = ent2,
                                    DamageNumb = self.Nickpills_pillarchase_valem_trickeryrange_damage,
                                    damagetype = DMG_PLASMA,
                                    CustomDamageSound = nil,
                                    damagesound = true,
                                    ShouldBlood = true,
                                    flingremoveal = true,
                                    ShouldBloodEffect = true
                                })
                            end

                            ent2:SetNW2Float("valem_youaresafe_darken_vfx", CurTime()+self.Nickpills_pillarchase_valem_Trickery_yoursafe_duration)
                        end

                        if dist < nearestDist then
                            nearestDist = dist
                            nearest = ent2
                        end
                        ent2:SetNW2Float("valem_nearby_darken_vfx", CurTime()+0.2)
                    end
                end
            end

            if IsValid(nearest) then
                local targetAngle = (nearest:GetPos() - self:GetPos()):Angle()
                targetAngle.p = 0
                targetAngle.r = 0

                self:SetAngles(LerpAngle(FrameTime() * 6, self:GetAngles(), targetAngle))

                if not self.Valem_clone_distribute[nearest] then
                    self.Valem_clone_distribute[nearest] = true

                    local items = {
                        "item_healthkit",
                        "item_healthvial",
                        "item_battery"
                    }

                    local item = ents.Create(items[math.random(#items)])

                    if IsValid(item) then
                        item:SetPos(self:GetPos() + Vector(0, 0, 30))
                        item:SetAngles(Angle(0, math.random(0, 360), 0))
                        item:Spawn()
                        item:Activate()
                    end
                end
            end

        end

        self:NextThink(CurTime())
        return true
    end
end

if CLIENT then

end