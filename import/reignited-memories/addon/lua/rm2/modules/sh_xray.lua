-- X-ray: outlines prey through walls for the pill user, for as long as it is
-- enabled. Turn it on for a whole pill or for one state:
--
--     rm2 = { xray = { color = Color(255, 30, 30) } }
--     rm2 = { states = { stalk = { xray = { color = Color(255, 30, 30) } } } }
--
-- Optional fields: range (units, default unlimited), includeNPCs (default
-- true), ignorePillUsers (default true). A state's xray, including false,
-- takes priority over the pill's.

RM2.XRay = RM2.XRay or {}
local XRay = RM2.XRay

function XRay.GetConfig(ply)
	local form = RM2.Pill.GetForm(ply)
	if not form then return nil end

	local stateName = RM2.States.Get(ply)
	local state = stateName and form.rm2.states and form.rm2.states[stateName]
	if state and state.xray ~= nil then
		return state.xray or nil
	end
	return form.rm2.xray
end

-- Calls `func(target)` for every entity this player's X-ray reveals.
function XRay.ForEachTarget(ply, config, func)
	local origin = ply:GetPos()
	local rangeSqr = config.range and config.range * config.range

	local function Consider(target)
		if target == ply or not IsValid(target) then return end
		if rangeSqr and origin:DistToSqr(target:GetPos()) > rangeSqr then return end
		func(target)
	end

	for _, target in ipairs(player.GetAll()) do
		if target:Alive() and not (config.ignorePillUsers ~= false and IsValid(target.pk_pill_ent)) then
			Consider(target)
		end
	end

	if config.includeNPCs ~= false then
		for _, target in ipairs(ents.FindByClass("npc_*")) do
			Consider(target)
		end
	end
end

if SERVER then
	-- Keep revealed targets networked to the viewer even when they are in
	-- another part of the map, so the outline does not drop out.
	hook.Add("SetupPlayerVisibility", "RM2.XRay.KeepTargetsVisible", function(ply)
		local config = XRay.GetConfig(ply)
		if not config then return end

		XRay.ForEachTarget(ply, config, function(target)
			AddOriginToPVS(target:GetPos())
		end)
	end)
end

if CLIENT then
	local DEFAULT_COLOR = Color(255, 30, 30)

	hook.Add("PreDrawHalos", "RM2.XRay.Halos", function()
		local ply = LocalPlayer()
		local config = XRay.GetConfig(ply)
		if not config then return end

		local targets = {}
		XRay.ForEachTarget(ply, config, function(target)
			if not target:IsDormant() then
				targets[#targets + 1] = target
			end
		end)

		if #targets > 0 then
			halo.Add(targets, config.color or DEFAULT_COLOR, 2, 2, 1, true, true)
		end
	end)
end
