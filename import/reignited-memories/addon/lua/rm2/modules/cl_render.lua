-- Client render pipeline for RM2 puppets.
--
-- One PreRender hook collects every visible RM2 pill, then runs the bone
-- stages in a fixed order. Order matters: foot IK must solve against the
-- root lean and aim offsets of the same frame, not the previous one.
--
--     RM2.Render.AddStage("lean", 10, function(entries) ... end)
--
-- Each entry: { ply, costume, puppet, form, config = form.rm2 }

RM2.Render = RM2.Render or {}
local Render = RM2.Render

Render.Stages = Render.Stages or {}

function Render.AddStage(name, order, func)
	for index, stage in ipairs(Render.Stages) do
		if stage.name == name then
			table.remove(Render.Stages, index)
			break
		end
	end

	table.insert(Render.Stages, { name = name, order = order, func = func })
	table.SortByMember(Render.Stages, "order", true)
end

function Render.GetBoneIndex(puppet, boneName)
	local model = puppet:GetModel()
	if puppet.rm2BoneCacheModel ~= model then
		puppet.rm2BoneCacheModel = model
		puppet.rm2BoneCache = {}
	end

	local cached = puppet.rm2BoneCache[boneName]
	if cached == nil then
		cached = puppet:LookupBone(boneName) or false
		puppet.rm2BoneCache[boneName] = cached
	end
	return cached or nil
end

-- Enhanced Pill Base briefly leaves the costume without a mapped puppet while
-- swapping forms; during that gap the player model and the old puppet can
-- render through. Hide every render source until the new puppet is mapped.
local function SetHidden(target, hidden)
	if not IsValid(target) then return end

	if hidden then
		if not target.rm2NoDrawApplied then
			target.rm2OriginalNoDraw = target:GetNoDraw()
			target.rm2NoDrawApplied = true
			target:SetNoDraw(true)
		end
	elseif target.rm2NoDrawApplied then
		target:SetNoDraw(target.rm2OriginalNoDraw or false)
		target.rm2OriginalNoDraw = nil
		target.rm2NoDrawApplied = nil
	end
end

local entries = {}

local function CollectEntries()
	table.Empty(entries)
	local activePuppets = {}

	for _, ply in ipairs(player.GetAll()) do
		local costume = ply.pk_pill_ent
		if not IsValid(costume) then
			SetHidden(ply, false)
			continue
		end

		local form = pk_pills.getPillTable(costume:GetPillForm() or "")
		if not RM2.Pill.IsRM2Form(form) then
			-- Switched to another pack's pill: hand rendering back to it.
			SetHidden(costume, false)
			SetHidden(ply, false)
			continue
		end

		local puppet = costume:GetPuppet()
		if not IsValid(puppet) then
			SetHidden(costume, true)
			SetHidden(ply, true)
			continue
		end

		SetHidden(costume, true)
		SetHidden(ply, true)
		activePuppets[puppet] = true

		entries[#entries + 1] = {
			ply = ply,
			costume = costume,
			puppet = puppet,
			form = form,
			config = form.rm2,
		}
	end

	-- A replaced puppet can linger a frame after the swap; keep it hidden.
	for _, puppet in ipairs(ents.FindByClass("pill_puppet")) do
		local owner = puppet:GetPillUser()
		local form = pk_pills.getPillTable(puppet:GetPillForm() or "")
		if RM2.Pill.IsRM2Form(form) and (IsValid(puppet:GetPillCostume()) or (IsValid(owner) and IsValid(owner.pk_pill_ent))) then
			SetHidden(puppet, not activePuppets[puppet])
		end
	end
end

hook.Add("PreRender", "RM2.Render.Pipeline", function()
	CollectEntries()

	for _, stage in ipairs(Render.Stages) do
		stage.func(entries)
	end
end)