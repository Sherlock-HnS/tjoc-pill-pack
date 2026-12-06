-- Pinging: right-click marks nearby players for the pill user.
--
-- Every pill in the pack wires this in as its attack2:
--
--     attack2 = RM2.Ping.Attack(),
--     attack2 = RM2.Ping.Attack({ color = Color(255, 255, 255), radius = 1000 }),
--
-- Hooks for pill-specific mechanics:
--     RM2_PingCanUse(ply, ent)              return false to block the ping
--     RM2_PingShouldMark(ply, ent, target)  return false to skip a target
--     RM2_PingPerformed(ply, ent, targets)  runs after a successful ping

RM2.Ping = RM2.Ping or {}
local Ping = RM2.Ping

Ping.Defaults = {
	radius = 800,
	duration = 4.2,
	cooldown = nil, -- nil uses rm2_ping_cooldown
	color = Color(255, 30, 30),

	sound = "seeks", -- pill sound key played on the user
	anim = "seekanim", -- pill anim keys; skipped if the pill does not define them
	secretAnim = "seeksecret",
	secretChance = 100, -- 1 in N pings play secretAnim instead

	targetSound = "LexiVex/TJOC/UISelect.wav",
	ignorePillUsers = true, -- other animatronics are not prey
	includeNPCs = false,
}

local NET_MARKED = "RM2.Ping.Marked"
local NET_SPOTTED = "RM2.Ping.Spotted"
local MAX_NETWORKED_TARGETS = 255

local cooldownConVar = RM2.Config.AddServerOption("rm2_ping_cooldown", 1,
	"Seconds between pings for every Re-Ignited Memories pill", 0, 300)

RM2.Config.AddMenu("Settings", function(panel)
	panel:Help("Pinging (server)")
	panel:NumSlider("Ping Cooldown (seconds)", "rm2_ping_cooldown", 0, 300, 1)
end)

function Ping.Attack(overrides)
	local options = table.Copy(Ping.Defaults)
	if overrides then table.Merge(options, overrides) end

	return {
		mode = "trigger",
		func = function(ply, ent)
			return Ping.Perform(ply, ent, options)
		end,
	}
end

if SERVER then
	util.AddNetworkString(NET_MARKED)
	util.AddNetworkString(NET_SPOTTED)

	local HasAnim = RM2.Pill.HasAnim

	local function IsMarkable(ply, ent, target, options)
		if target == ply or not IsValid(target) then return false end

		if target:IsPlayer() then
			if not target:Alive() then return false end
			if options.ignorePillUsers and IsValid(target.pk_pill_ent) then return false end
		elseif not (options.includeNPCs and target:IsNPC() and target:Health() > 0) then
			return false
		end

		-- Sherlock HnS: so marca quem o killer poderia atacar (nada de espectadores/bystanders)
		if SherlockHNS and SherlockHNS.CanTarget and target:IsPlayer() and not SherlockHNS.CanTarget(target, ply) then
			return false
		end

		return hook.Run("RM2_PingShouldMark", ply, ent, target) ~= false
	end

	function Ping.FindTargets(ply, ent, options)
		local origin = ply:GetPos()
		local radiusSqr = options.radius * options.radius
		local targets = {}

		for _, target in ipairs(player.GetAll()) do
			if origin:DistToSqr(target:GetPos()) <= radiusSqr and IsMarkable(ply, ent, target, options) then
				targets[#targets + 1] = target
			end
		end

		if options.includeNPCs then
			for _, target in ipairs(ents.FindInSphere(origin, options.radius)) do
				if target:IsNPC() and IsMarkable(ply, ent, target, options) then
					targets[#targets + 1] = target
				end
			end
		end

		return targets
	end

	function Ping.Perform(ply, ent, options)
		local now = CurTime()
		local readyAt = ply.RM2PingReadyAt or 0
		if now < readyAt then
			ply:PrintMessage(HUD_PRINTTALK, string.format("[Ping] Cooldown active! Please wait %.1fs.", readyAt - now))
			return false
		end

		if hook.Run("RM2_PingCanUse", ply, ent) == false then return false end

		-- Stored on the player, not the costume, so swapping forms cannot reset it.
		ply.RM2PingReadyAt = now + (options.cooldown or cooldownConVar:GetFloat())
		ply:SetNW2Float("RM2.PingReadyAt", ply.RM2PingReadyAt)
		-- Sherlock HnS: o cooldown tambem aparece na HUD de habilidades
		if pk_pills.setHNSCooldown then
			pk_pills.setHNSCooldown(ent, "ping", options.cooldown or cooldownConVar:GetFloat())
		end

		ent:PillSound(options.sound)

		local useSecret = HasAnim(ent, options.secretAnim) and math.random(options.secretChance) == 1
		local anim = useSecret and options.secretAnim or options.anim
		if HasAnim(ent, anim) then
			ent:PillAnim(anim, true)
		end

		local targets = Ping.FindTargets(ply, ent, options)
		local count = math.min(#targets, MAX_NETWORKED_TARGETS)

		for i = 1, count do
			local target = targets[i]
			if options.targetSound then
				sound.Play(options.targetSound, target:GetPos(), 75, 120, 1)
			end
			if target:IsPlayer() then
				net.Start(NET_SPOTTED)
				net.Send(target)
			end
		end

		if count > 0 then
			ply.RM2PingMarked = { targets = targets, expires = now + options.duration }

			net.Start(NET_MARKED)
				net.WriteFloat(options.duration)
				net.WriteColor(options.color, false)
				net.WriteUInt(count, 8)
				for i = 1, count do
					net.WriteEntity(targets[i])
				end
			net.Send(ply)
		end

		hook.Run("RM2_PingPerformed", ply, ent, targets)
		return true
	end

	-- Marked targets can be behind walls in another visleaf; keep them networked
	-- to the pinger while the halo is up so it does not vanish mid-ping.
	hook.Add("SetupPlayerVisibility", "RM2.Ping.KeepMarkedVisible", function(ply)
		local marked = ply.RM2PingMarked
		if not marked then return end

		if CurTime() > marked.expires then
			ply.RM2PingMarked = nil
			return
		end

		for _, target in ipairs(marked.targets) do
			if IsValid(target) then
				AddOriginToPVS(target:GetPos())
			end
		end
	end)
end

if CLIENT then
	local marked = {}
	local markedExpires = 0
	local markedDuration = 1
	local markedColor = Color(255, 30, 30)

	net.Receive(NET_MARKED, function()
		markedDuration = math.max(net.ReadFloat(), 0.01)
		markedColor = net.ReadColor(false)

		marked = {}
		for _ = 1, net.ReadUInt(8) do
			marked[#marked + 1] = net.ReadEntity()
		end

		markedExpires = CurTime() + markedDuration
	end)

	net.Receive(NET_SPOTTED, function()
		chat.AddText(Color(153, 0, 0), "!!IT HAS SPOTTED YOUR LOCATION!!")
	end)

	-- A player inside a pill is hidden behind their puppet; outline that instead.
	local function GetVisibleEntity(target)
		local pill = target.pk_pill_ent
		if IsValid(pill) then
			local puppet = pill:GetPuppet()
			if IsValid(puppet) then return puppet end
		end
		return target
	end

	hook.Add("PreDrawHalos", "RM2.Ping.Halos", function()
		local remaining = markedExpires - CurTime()
		if remaining <= 0 then return end

		local visible = {}
		for _, target in ipairs(marked) do
			if IsValid(target) and not (target:IsPlayer() and not target:Alive()) then
				visible[#visible + 1] = GetVisibleEntity(target)
			end
		end
		if #visible == 0 then return end

		local alpha = math.Round(255 * math.Clamp(remaining / markedDuration, 0, 1))
		halo.Add(visible, Color(markedColor.r, markedColor.g, markedColor.b, alpha), 4, 0, 0, true, true)
	end)
end
