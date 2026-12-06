AddCSLuaFile()
ENT.Type = "anim"
ENT.AutomaticFrameAdvance = true

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "PillUser")
    self:NetworkVar("Entity", 1, "Puppet")
end

function ENT:Initialize()
    if SERVER then
        self:SetModel("models/Combine_Helicopter/helicopter_bomb01.mdl")
        local ply = self:GetPillUser()
        self:SetPos(ply:GetPos())
        self:SetParent(ply)
        self:DrawShadow(false)

        local puppet = ents.Create("pill_puppet")
        puppet:SetModel("models/nick/pillarchaserecode/Stricken/Rock.mdl")
        self:SetPuppet(puppet)
        puppet:Spawn()
        self:DeleteOnRemove(puppet)
    end
end

function ENT:OnRemove()
end

function ENT:Think()
    local ply = self:GetPillUser()
    local rock = self:GetPuppet()

    if not IsValid(ply) or not IsValid(rock) then
        self:NextThink(CurTime())
        return true
    end

    local camID = ply:LookupAttachment('camera')
    local cam = ply:GetAttachment(camID)

    local rightPos = cam.Pos
    local rightangle = cam.Ang

    if SERVER then
        rock:SetPos(rightPos)
        rock:SetAngles(rightangle)
    else
        rock:SetRenderOrigin(rightPos)
        rock:SetRenderAngles(rightangle)
    end

    self:NextThink(CurTime())

    return true
end

function ENT:Draw()
end
