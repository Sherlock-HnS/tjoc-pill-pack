-- Shared pill base. Every pill in the pack registers through RM2.Pill.Register,
-- which merges its definition over RM2.Pill.Base.
--
-- Pack-specific settings live under def.rm2 and are read by the modules:
--     rm2.aim        look-at bone offsets       (cl_aim.lua)
--     rm2.lean       8-way root lean            (cl_lean.lua)
--     rm2.footIK     leg bones for foot IK      (cl_footik.lua)
--     rm2.eyeLights  projector/spill/glow       (sh_eyelights.lua)
--     rm2.gestures   layered sequences, e.g. blinking (sh_gestures.lua)
--     rm2.states     modes such as stalk/chase  (sh_states.lua)
--     rm2.xray       see prey through walls     (sh_xray.lua)
--     rm2.bodygroups { { name = "Pelvis", option = "rm2_togglepelvis" } }
--                    a bodygroup set to 1 while the client option is on;
--                    `invert = true` sets it to 1 while off, and `index`
--                    is used if the model has no bodygroup by that name
--
-- Hook: RM2_PuppetInitialize(ply, costume, puppet, form), on both realms,
-- whenever an RM2 puppet is created.

RM2.Pill = RM2.Pill or {}
local Pill = RM2.Pill

Pill.Base = {
	type = "ply",
	modelScale = 1,

	camera = {
		dist = 110,
		offset = Vector(0, 0, 55),
		orbitBone = "Neck_jnt",
	},

	aim = {
		xPose = "aim_yaw",
		yPose = "aim_pitch",
		nocrosshair = true,
	},
	-- Nothing sets ent.active, so the base's aim pose parameters stay off and
	-- aiming is done by the client offset bones instead (cl_aim.lua).
	canAim = function(ply, ent)
		return ent.active
	end,

	idleVariationDelay = { min = 2, max = 30 },
	cloak = { max = -1 },
	jumpPower = 0,
	movePoseMode = "xy",
	reverseOnBackpedal = true,
	noFallDamage = true,
	muteSteps = true,
	noragdoll = true,
}

function Pill.IsRM2Form(form)
	return istable(form) and istable(form.rm2)
end

-- The costume's pill table, or nil if the player is not in an RM2 pill.
function Pill.GetForm(ply)
	local costume = IsValid(ply) and ply.pk_pill_ent or nil
	if not IsValid(costume) then return nil end

	local form = pk_pills.getPillTable(costume:GetPillForm())
	return Pill.IsRM2Form(form) and form or nil, costume
end

-- True if the costume's current anim set maps `key` to a sequence the model
-- actually has. Playing a missing sequence resets the puppet to sequence -1.
function Pill.HasAnim(costume, key)
	if not key or not costume.formTable then return false end

	local anims = costume.formTable.anims or {}
	local set = costume.forceAnimSet and anims[costume.forceAnimSet]
	local sequence = (set and set[key] ~= nil) and set[key] or (anims.default and anims.default[key])
	if not sequence then return false end

	local puppet = costume:GetPuppet()
	return IsValid(puppet) and puppet:LookupSequence(sequence) >= 0
end

function Pill.Register(id, def)
	local form = table.Copy(Pill.Base)
	table.Merge(form, def)

	form.rm2 = form.rm2 or {}
	-- Every pill pings by default; `attack2 = false` opts out.
	if form.attack2 == nil then
		form.attack2 = RM2.Ping.Attack()
	elseif form.attack2 == false then
		form.attack2 = nil
	end

	local initialize = def.initialize
	form.initialize = function(ply, costume, puppet)
		if initialize then initialize(ply, costume, puppet) end
		hook.Run("RM2_PuppetInitialize", ply, costume, puppet, form)
	end

	-- pk_pills.register adds a spawnmenu icon whenever it sees a printName.
	-- On auto-refresh the pill already exists, so hide the name during the
	-- call to skip the duplicate icon. It must be restored afterwards: the
	-- base refuses to let players pick a pill without one.
	local printName = form.printName
	if pk_pills.getPillTable(id) then
		form.printName = nil
	end

	-- Sherlock HnS: def.hnsConfigure(form) roda quando o gamemode esta carregado (ver pk_pills.register)
	-- e converte teclas/recargas para a Abilities API e marca a pill como migrada para a Kill API.
	pk_pills.register(id, form, def.hnsConfigure)
	form.printName = printName
	return form
end

if SERVER then
	local function ApplyBodygroups(ply, puppet, form)
		for _, bodygroup in ipairs(form.rm2.bodygroups or {}) do
			local index = puppet:FindBodygroupByName(bodygroup.name or "")
			if index < 0 then index = bodygroup.index or -1 end

			if index >= 0 then
				local enabled = RM2.Config.GetBool(ply, bodygroup.option)
				if bodygroup.invert then enabled = not enabled end
				puppet:SetBodygroup(index, enabled and 1 or 0)
			end
		end
	end

	hook.Add("RM2_PuppetInitialize", "RM2.Pill.Bodygroups", function(ply, costume, puppet, form)
		ApplyBodygroups(ply, puppet, form)
	end)

	hook.Add("RM2_ClientOptionChanged", "RM2.Pill.Bodygroups", function(ply)
		local form, costume = Pill.GetForm(ply)
		if not form or not IsValid(costume:GetPuppet()) then return end

		ApplyBodygroups(ply, costume:GetPuppet(), form)
	end)
end
