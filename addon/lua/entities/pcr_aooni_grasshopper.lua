
AddCSLuaFile()
ENT.Type = "anim"
ENT.AutomaticFrameAdvance = true


function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "PlyOwner")
    self:NetworkVar("Entity", 1, "EntOwner")
    self:NetworkVar("Entity", 2, "PuppetOwner")

    self:NetworkVar("Bool",3, "IsEnabled")
    self:NetworkVar("Vector", 4, "AoOniNormals")
    self:NetworkVar("Float", 5, "LifeTime")
end

if SERVER then

    function ENT:Initialize()
        self:SetModel("models/Combine_Helicopter/helicopter_bomb01.mdl")
    end

    function ENT:OnRemove()
    end

    function ENT:Think()

        self:NextThink(CurTime() + 0.01)

        return true
    end

else


end
