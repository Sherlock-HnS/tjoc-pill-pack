-- Руки от первого лица: Phantasmagoric Freddy (TJOC)
SWEP.Base = "tjoc_hands_base"
SWEP.PrintName = "Phantasmagoric Freddy SWEP (руки)"
SWEP.Category = "TJOC"
SWEP.Spawnable = true
SWEP.ViewModel = "models/fnafxrework/vm/tjd_phfreddy.mdl"

-- при разгоне руки идут по ступени и в темпе тела (TJOC_HandsThink, tjoc_pills/pills.lua), иначе - как в базе
function SWEP:Think()
	if SERVER and TJOC_HandsThink and TJOC_HandsThink(self) then return end
	return weapons.GetStored("tjoc_hands_base").Think(self)
end
