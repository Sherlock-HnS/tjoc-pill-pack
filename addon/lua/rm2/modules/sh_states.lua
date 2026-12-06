-- States: modes within a single pill (Foxy's stalk/chase/enraged), instead of
-- swapping to a different pill per mode. Swapping rebuilt the costume and
-- puppet every time, which caused double puppets, lost health and render gaps.
--
--     rm2 = {
--         initialState = "stalk",
--         states = {
--             stalk = { skin = 1 },
--             chase = {
--                 skin = 0,
--                 animSet = "chase",                  -- key in def.anims, merged over default
--                 moveSpeed = { walk = 41, run = 500 },
--                 animRates = { run = 1.5 },          -- speed up movement cycles to match
--                 eyeLights = { ... },                -- false for none (see sh_eyelights.lua)
--             },
--         },
--     }
--
-- Any field a state leaves out falls back to the pill definition.
--
--     RM2.States.Set(ply, "chase", { anim = "roaranim", sound = "roar" })
--     RM2.States.Get(ply) -- also works on the client
--
-- Server hook: RM2_StateChanged(ply, costume, oldState, newState)

RM2.States = RM2.States or {}
local States = RM2.States

function States.Get(ply)
	local form, costume = RM2.Pill.GetForm(ply)
	if not form then return nil end

	local state = costume:GetNW2String("RM2.State", "")
	return state ~= "" and state or nil
end

if CLIENT then return end

local function GetSpeed(form, state)
	return state.moveSpeed or form.moveSpeed or {}
end

local function ApplySpeed(ply, speed, costume)
	-- Sherlock HnS: a velocidade do estado entra como base do pill pack (pillMoveSpeed), que aplica os
	-- overrides de velocidade do servidor e a compatibilizacao (pk_pills.getMoveSpeed).
	if IsValid(costume) and costume.ApplyMoveSpeed and pk_pills.speedNormSupport then
		pk_pills.setCostumeMoveSpeed(costume, speed.walk or 200, speed.run or speed.walk or 200, speed.ducked)
		return
	end

	local walk = speed.walk or 200
	ply:SetWalkSpeed(walk)
	ply:SetRunSpeed(speed.run or walk)
	if speed.ducked then
		ply:SetCrouchedWalkSpeed(speed.ducked / walk)
	end
end

-- The pill base scales movement cycles by sequence name; translate the
-- state's anim keys ({ run = 1.8 }) into the sequences they resolve to.
local function BuildLocomotionRates(form, state)
	if not state.animRates then return nil end

	local anims = form.anims or {}
	local set = state.animSet and anims[state.animSet] or {}
	local rates = {}

	for key, rate in pairs(state.animRates) do
		local sequence = set[key]
		if sequence == nil then sequence = anims.default and anims.default[key] end
		if isstring(sequence) then
			rates[string.lower(sequence)] = rate
		end
	end

	return rates
end

-- Puppet is passed in because during the puppet's own initialize the costume
-- has not been linked to it yet.
local function Apply(ply, costume, puppet, form, name, options)
	local state = form.rm2.states and form.rm2.states[name]
	if not state then
		ErrorNoHalt("[RM2 states] Unknown state '" .. tostring(name) .. "' for " .. tostring(costume:GetPillForm()) .. "\n")
		return false
	end

	local oldName = costume.rm2State
	costume.rm2State = name
	costume:SetNW2String("RM2.State", name)
	costume.forceAnimSet = state.animSet
	costume.locomotionRates = BuildLocomotionRates(form, state)

	if IsValid(puppet) then
		puppet:SetSkin(state.skin or form.skin or 0)

		if state.eyeLights ~= nil then
			RM2.EyeLights.Apply(puppet, ply, state.eyeLights)
		end
	end

	ApplySpeed(ply, GetSpeed(form, state), costume)

	options = options or {}
	if RM2.Pill.HasAnim(costume, options.anim) then
		costume:PillAnim(options.anim, true)
	end
	if options.sound then
		costume:PillSound(options.sound)
	end

	hook.Run("RM2_StateChanged", ply, costume, oldName, name)
	return true
end

function States.Set(ply, name, options)
	local form, costume = RM2.Pill.GetForm(ply)
	if not form then return false end

	return Apply(ply, costume, costume:GetPuppet(), form, name, options)
end

hook.Add("RM2_PuppetInitialize", "RM2.States.Initial", function(ply, costume, puppet, form)
	if form.rm2.initialState and IsValid(ply) and IsValid(costume) then
		Apply(ply, costume, puppet, form, form.rm2.initialState)
	end
end)

-- The pill base restores the definition's move speed whenever an animation
-- that slowed the player finishes. Put the state's speed back afterwards,
-- but leave the base's slowdown alone while that animation is playing.
hook.Add("Think", "RM2.States.Speed", function()
	for _, ply in ipairs(player.GetAll()) do
		local form, costume = RM2.Pill.GetForm(ply)
		if not form or not costume.rm2State or costume.plyFrozen then continue end

		local state = form.rm2.states[costume.rm2State]
		local speed = GetSpeed(form, state)
		local walk = speed.walk or 200
		local run = speed.run or walk

		if costume.ApplyMoveSpeed and pk_pills.speedNormSupport then
			-- Sherlock HnS: o esperado e o que o pill pack resolve (estado + overrides + compatibilizacao)
			local sp = pk_pills.getMoveSpeed(costume.formTable, ply)
			if math.abs(ply:GetWalkSpeed() - sp.walk) > 0.01 or math.abs(ply:GetRunSpeed() - sp.run) > 0.01 then
				ApplySpeed(ply, speed, costume)
				costume:ApplyMoveSpeed()
			end
		elseif math.abs(ply:GetWalkSpeed() - walk) > 0.01 or math.abs(ply:GetRunSpeed() - run) > 0.01 then
			ApplySpeed(ply, speed)
		end
	end
end)
