-- Gestures: extra sequences layered on top of whatever the pill is playing,
-- such as blinking, twitches or a head tilt. A pill opts in per gesture:
--
--     rm2 = { gestures = {
--         blink = {
--             sequence = "Blink",
--             interval = { min = 2, max = 6 }, -- plays on its own; omit for trigger-only
--             weight = 1,
--             rate = 1,
--             blendIn = 0.05,  -- fraction of the gesture spent fading in/out;
--             blendOut = 0.05, -- omit to leave the engine default
--             canPlay = function(ply, costume, puppet) return true end, -- optional
--         },
--     } }
--
-- Trigger one from pill code (e.g. a twitch on ping):
--     RM2.Gestures.Play(puppet, "twitch")
--
-- Layers run on the server and are networked, so everyone sees the same thing.
--
-- The sequence must be compiled to affect only its own bones, either as a
-- delta (`delta` / `subtract` in the QC) or with a `weightlist` that zeroes
-- every other bone. Otherwise the layer overrides the whole body pose.

RM2.Gestures = RM2.Gestures or {}
local Gestures = RM2.Gestures

if CLIENT then return end

local THINK_INTERVAL = 0.1

local function GetConfig(puppet, name)
	local form = pk_pills.getPillTable(puppet:GetPillForm() or "")
	local gestures = RM2.Pill.IsRM2Form(form) and form.rm2.gestures
	return gestures and gestures[name]
end

local function NextDelay(interval)
	local minimum = interval.min or interval[1] or 1
	local maximum = interval.max or interval[2] or minimum
	if maximum < minimum then minimum, maximum = maximum, minimum end
	return math.Rand(minimum, maximum)
end

-- Plays the gesture now. Does nothing if the same gesture is still playing,
-- so a slow blink is never restarted mid-way.
function Gestures.Play(puppet, name)
	if not IsValid(puppet) then return false end

	local config = GetConfig(puppet, name)
	if not config then return false end

	local sequence = puppet:LookupSequence(config.sequence)
	if sequence < 0 then
		puppet.rm2GestureWarned = puppet.rm2GestureWarned or {}
		if not puppet.rm2GestureWarned[name] then
			print("[RM2 gestures] Sequence '" .. tostring(config.sequence) .. "' for '" .. name .. "' not found on " .. tostring(puppet:GetModel()))
			puppet.rm2GestureWarned[name] = true
		end
		return false
	end

	puppet.rm2GestureLayers = puppet.rm2GestureLayers or {}
	local current = puppet.rm2GestureLayers[name]
	if current and puppet:IsValidLayer(current) and puppet:GetLayerSequence(current) == sequence then
		return false
	end

	local layer = puppet:AddGestureSequence(sequence, true)
	if not layer or layer < 0 then return false end

	puppet:SetLayerWeight(layer, config.weight or 1)
	puppet:SetLayerPlaybackRate(layer, config.rate or 1)
	if config.blendIn then puppet:SetLayerBlendIn(layer, config.blendIn) end
	if config.blendOut then puppet:SetLayerBlendOut(layer, config.blendOut) end
	puppet.rm2GestureLayers[name] = layer
	return true
end

local function TickAmbient(ply, costume, puppet, gestures)
	local now = CurTime()
	puppet.rm2GestureNext = puppet.rm2GestureNext or {}

	for name, config in pairs(gestures) do
		if not config.interval then continue end

		local nextTime = puppet.rm2GestureNext[name]
		if not nextTime then
			puppet.rm2GestureNext[name] = now + NextDelay(config.interval)
		elseif now >= nextTime then
			puppet.rm2GestureNext[name] = now + NextDelay(config.interval)

			if not config.canPlay or config.canPlay(ply, costume, puppet) then
				Gestures.Play(puppet, name)
			end
		end
	end
end

local nextThink = 0

hook.Add("Think", "RM2.Gestures.Ambient", function()
	local now = CurTime()
	if now < nextThink then return end
	nextThink = now + THINK_INTERVAL

	for _, ply in ipairs(player.GetAll()) do
		local form, costume = RM2.Pill.GetForm(ply)
		local gestures = form and form.rm2.gestures
		if not gestures then continue end

		local puppet = costume:GetPuppet()
		if IsValid(puppet) then
			TickAmbient(ply, costume, puppet, gestures)
		end
	end
end)
