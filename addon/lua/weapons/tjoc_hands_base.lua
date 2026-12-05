-- Общая база рук от первого лица для аниматроников FNAF 4 / 5 / 6 (pill_curse.lua, pill_5slremake.lua, pill_6rockstarsassemble.lua)
SWEP.PrintName = "FNAF 4 руки (база)"

if CLIENT then
	local vfov = CreateClientConVar('tjoc_hands_fov', 100, true, false, 'Fov of FNAF 4 hands')
	SWEP.ViewModelFOV = vfov:GetFloat() or 100

	cvars.AddChangeCallback("tjoc_hands_fov", function(name, old_value, new_value)
		local wep = LocalPlayer():GetActiveWeapon()
		if IsValid(wep) and wep.Base == "tjoc_hands_base" then
			wep.ViewModelFOV = tonumber(new_value) or 100
		end
	end)
end

SWEP.ViewModel = "models/fnaf4rework/vm/grimm_foxy.mdl"
SWEP.WorldModel = ""
SWEP.UseHands = false
SWEP.DrawAmmo = false
SWEP.Spawnable = false
SWEP.m_WeaponDeploySpeed = 0.7
SWEP.CurAnim = 'idle'
SWEP.PreviousOnGround = true
SWEP.HoldAnim = 0

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Ammo = "none"

local LAND_ANIM_DELAY = 0.2

function SWEP:Deploy()
	self.CurAnim = "deploy"
	return true
end

function SWEP:Holster()
	return true
end

function SWEP:PrimaryAttack()
	if timer.Exists("TJOCHands"..self:EntIndex()) then return end
	local ply = self.Owner
	if !IsValid(pk_pills.getMappedEnt(ply)) then return end
	if ply:IsFrozen() then return end

	self:PlayCustomAnimation("ACT_MELEE_ATTACK1", 0.8)
	timer.Create("TJOCHands"..self:EntIndex(), 1, 1, function() end)
end

function SWEP:SecondaryAttack()
	return true
end

-- скин и бодигруппы рук такие же, как у модели пилла
function SWEP:SyncLook(vm, ent)
	local puppet = ent.GetPuppet and ent:GetPuppet()
	if !IsValid(puppet) then return end
	if vm:GetSkin() != puppet:GetSkin() then vm:SetSkin(puppet:GetSkin()) end
	for i = 0, puppet:GetNumBodyGroups() - 1 do
		local bg = puppet:GetBodygroup(i)
		if vm:GetBodygroup(i) != bg then vm:SetBodygroup(i, bg) end
	end
end

SWEP.StateActs = {wall = ACT_CLIMB_UP, walldown = ACT_VM_PULLBACK_LOW, wallside = ACT_VM_PULLBACK_HIGH,
	wallhold = ACT_CLIMB_DOWN, ceiling = ACT_CLIMB_DISMOUNT, ceilingcrawl = ACT_VM_PULLBACK, mantle = ACT_VM_THROW}
SWEP.run_string = "run"
SWEP.run_act = ACT_VM_SPRINT_IDLE
function SWEP:Think()
	if SERVER then
		local ply = self.Owner
		local speed = ply:GetAbsVelocity():Length()
		local onGround = ply:OnGround()
		local runSpeed = ply:GetRunSpeed()
		local walkSpeed = ply:GetWalkSpeed()
		local crouchSpeed = ply:GetCrouchedWalkSpeed()

		local vm = ply:GetViewModel()
		local ent = pk_pills.getMappedEnt(ply)
		if IsValid(vm) and IsValid(ent) then self:SyncLook(vm, ent) end

		if self.HoldAnim > 0 and CurTime() < self.HoldAnim then
			return
		end

		-- особые состояния пилла (стена / потолок), пилл ставит их NW-строкой f4hands_state
		local st = ply:GetNWString("f4hands_state", "")
		if st != "" and self.StateActs[st] then
			if self.CurAnim ~= st then
				self.Weapon:SendWeaponAnim(self.StateActs[st])
				self.CurAnim = st
			end
			self.PreviousOnGround = onGround
			return
		end

		if (onGround and ply:WaterLevel() <= 1) and not self.PreviousOnGround then
			if self.CurAnim ~= 'land' then
				self.Weapon:SendWeaponAnim(ACT_LAND)
				self.CurAnim = 'land'
				self.HoldAnim = CurTime() + LAND_ANIM_DELAY
				return
			end
		elseif not onGround and self.PreviousOnGround then
			if self.CurAnim ~= 'jump' then
				self.Weapon:SendWeaponAnim(ACT_JUMP)
				self.CurAnim = 'jump'
			end
		end

		self.PreviousOnGround = onGround

		if (onGround and ply:WaterLevel() <= 1) and walkSpeed > 10 then
			if speed >= runSpeed * 0.9 and walkSpeed != runSpeed then
				if self.CurAnim ~= self.run_string then
					self.Weapon:SendWeaponAnim(self.run_act)
					self.CurAnim = self.run_string
				end
			elseif speed >= walkSpeed * 0.9 and speed > 5 or ply:Crouching() and speed >= crouchSpeed then
				if self.CurAnim ~= 'walk' then
					self.Weapon:SendWeaponAnim(ACT_WALK)
					self.CurAnim = 'walk'
				end
			elseif speed <= walkSpeed * 0.5 and self.CurAnim ~= 'idle' and self.CurAnim != 'land' then
				self.Weapon:SendWeaponAnim(ACT_IDLE)
				self.CurAnim = 'idle'
			end
		else
			if ply:GetVelocity().z < 0 or ply:WaterLevel() > 1 then
				if self.CurAnim ~= 'glide' then
					self.Weapon:SendWeaponAnim(ACT_GLIDE)
					self.CurAnim = 'glide'
				end
			end
		end
	end
end

function SWEP:PlayCustomAnimation(anim, hold)
	if not IsValid(self) then return end
	local act = _G[anim]
	if act then
		self:SendWeaponAnim(act)
		self.CurAnim = anim
		self.HoldAnim = CurTime() + hold
	end
end
