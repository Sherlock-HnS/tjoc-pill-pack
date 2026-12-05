-- Руки от первого лица: Ignited Chica (TJOC)
SWEP.Base = "tjoc_hands_base"
SWEP.PrintName = "Ignited Chica SWEP (руки)"
SWEP.Category = "TJOC"
SWEP.Spawnable = true
SWEP.ViewModel = "models/fnafxrework/vm/tjd_chica.mdl"

-- при разгоне руки идут по ступени и в темпе тела (TJOC_HandsThink, tjoc_pills/pills.lua), иначе - как в базе
function SWEP:Think()
	if SERVER and TJOC_HandsThink and TJOC_HandsThink(self) then return end
	return weapons.GetStored("tjoc_hands_base").Think(self)
end
