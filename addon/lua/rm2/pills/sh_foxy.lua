-- Ignited Foxy BS

local STALK, CHASE, ENRAGED = "stalk", "chase", "enraged"

local AUTO_CHASE_RANGE = 1250
local AUTO_CHASE_DELAY = { min = 3, max = 15 }
local FLASHLIGHT_RANGE = 700
local FLASHLIGHT_DOT = 0.85
local STUN_DURATION = 7
local THINK_INTERVAL = 0.1

local flashlightCooldown = RM2.Config.AddServerOption("rm2_foxy_flashlight_cooldown", 60, "Seconds Foxy recovers after a flashlight stun", 0, 300)
local recoverMin = RM2.Config.AddServerOption("rm2_foxy_recover_min", 8, "Minimum seconds Foxy recovers after a chase ends", 0, 300)
local recoverMax = RM2.Config.AddServerOption("rm2_foxy_recover_max", 20, "Maximum seconds Foxy recovers after a chase ends", 0, 300)

RM2.Config.AddClientOption("rm2_foxy_eyepatch", 0, "Toggle Ignited Foxy's eyepatch bodygroup (0 or 1)")
RM2.Config.AddClientOption("rm2_foxy_cloth", 1, "Toggle Ignited Foxy's cloth bodygroup (0 or 1)")
RM2.Config.AddClientOption("rm2_foxy_tjocr_automatic", 1, "Foxy chases visible targets on his own (0 or 1)")

RM2.Config.AddMenu("Ignited Foxy", function(panel)
	panel:CheckBox("Enable Eyepatch", "rm2_foxy_eyepatch")
	panel:CheckBox("Enable Cloth", "rm2_foxy_cloth")
	panel:CheckBox("Automatic Chase", "rm2_foxy_tjocr_automatic")
	panel:Help("Server")
	panel:NumSlider("Flashlight Stun Recovery (seconds)", "rm2_foxy_flashlight_cooldown", 0, 300, 1)
	panel:NumSlider("Chase Recovery Minimum (seconds)", "rm2_foxy_recover_min", 0, 300, 1)
	panel:NumSlider("Chase Recovery Maximum (seconds)", "rm2_foxy_recover_max", 0, 300, 1)
end)

local DEATH_LINES = {
	"%s got their neck slashed by Foxy's hook.",
	"%s had their money taken by Foxy.",
	"Foxy sensed %s was hoarding treasure",
	"%s thought it'd be a smart idea to challenge Foxy to a knife fight.",
	"%s was an idiot and wanted to fight Foxy.",
	"%s couldn't outrun Foxy.",
	"%s had their neck snapped by Foxy.",
	"%s got their booty plundered.",
	"Foxy disembowelled %s without much effort at all.",
	"%s walked the plank.",
}

local AIM_LOOK = {
	weight = 0.5,
	crouchWeight = 0.6,
	compensateLean = 0.3,
	axis = "yaw",
	crouchCompensateAxis = "pitch",
	crouchCompensateWeight = 0.6,
	aimYawAxis = "yaw",
	aimPitchAxis = "roll",
	crouchAimYawAxis = "pitch",
	crouchAimPitchAxis = "roll",
}

local AIM_EYE = {
	weight = 0.5,
	crouchWeight = 0.6,
	compensateLean = 0.3,
	axis = "yaw",
	crouchCompensateAxis = "pitch",
	crouchCompensateWeight = 0.6,
	aimYawAxis = "yaw",
	aimPitchAxis = "roll",
	crouchAimYawAxis = "yaw",
	crouchAimPitchAxis = "roll",
}

local AIM_SHOULDER = {
	weight = 0.5,
	crouchWeight = 0.6,
	lockYaw = true,
	invertPitch = true,
	axis = "yaw",
	aimYawAxis = "yaw",
	aimPitchAxis = "roll",
}

local AIM_BONES = {
	["Offset_Spine"] = {
		weight = 0.5,
		crouchWeight = 0,
		compensateLean = 0.5,
		axis = "yaw",
		crouchCompensateAxis = "roll",
		crouchCompensateWeight = 0.0,
		aimYawAxis = "yaw",
		aimPitchAxis = "roll",
		crouchAimYawAxis = "yaw",
		crouchAimPitchAxis = "roll",
		skipCrouchLean = true,
	},
	["Offset_Shoulder_R"] = table.Merge(table.Copy(AIM_SHOULDER), { crouchWeight = 0 }),
	["Offset_Shoulder_L"] = table.Merge(table.Copy(AIM_SHOULDER), { crouchWeight = 0 }),
	["Offset_Head"] = table.Merge(table.Copy(AIM_LOOK), { crouchWeight = 0.9 }),
	["L_EyeStuffALL_jnt"] = AIM_EYE,
	["R_EyeStuffALL_jnt"] = AIM_EYE,
	["EyeStuffALL_jnt"] = {
		weight = 0.2,
		crouchWeight = 0.3,
		compensateLean = 0,
		lockYaw = true,
		axis = "pitch",
		crouchCompensateAxis = "pitch",
		crouchCompensateWeight = 0.6,
		aimYawAxis = "yaw",
		aimPitchAxis = "roll",
		crouchAimYawAxis = "pitch",
		crouchAimPitchAxis = "roll",
	},
}

local EYE_GLOW = { "L_Eye", "R_Eye" }

local Jumpscare = RM2.Jumpscare.Attack({
	scares = {
		{ anim = "scare",     sound = "melee",     killTime = 1.5, duration = 2.2 },
		{ anim = "scare_alt", sound = "melee_alt", killTime = 2.85, duration = 3.2 },
	},
	deathLines = DEATH_LINES,
})


local Foxy = {}

if SERVER then
	function Foxy.IsFoxy(ply)
		local form = RM2.Pill.GetForm(ply)
		return form ~= nil and form.name == "Pill_RM2_Foxy"
	end

	-- Sherlock HnS: Foxy fica sempre ativo (olhos acesos, estado "chase"), pode atacar a qualquer
	-- momento e nao espera mais o stalk/chase, a lanterna nem a recuperacao. Sandbox segue o original.
	function Foxy.AlwaysActive()
		return SherlockHNS ~= nil
	end

	function Foxy.Recovering(ply)
		return CurTime() < (ply.RM2FoxyRecoverAt or 0)
	end

	function Foxy.StartRecovery(ply, seconds)
		ply.RM2FoxyRecoverAt = math.max(ply.RM2FoxyRecoverAt or 0, CurTime() + seconds)
	end

	local function RandomRecovery()
		local minimum, maximum = recoverMin:GetFloat(), recoverMax:GetFloat()
		if maximum < minimum then minimum, maximum = maximum, minimum end
		return math.Rand(minimum, maximum)
	end

	function Foxy.EnterChase(ply, manual)
		if RM2.States.Get(ply) ~= STALK then return end

		if Foxy.Recovering(ply) then
			if manual then
				ply:PrintMessage(HUD_PRINTTALK, string.format("Foxy is recovering for %.1fs.", ply.RM2FoxyRecoverAt - CurTime()))
			end
			return
		end

		ply.RM2FoxyChaseAt = nil
		RM2.States.Set(ply, CHASE, { anim = "roaranim", sound = "roar" })
	end

	-- Recovery only gates chasing
	function Foxy.Enrage(ply)
		if RM2.States.Get(ply) ~= STALK then return end

		ply.RM2FoxyChaseAt = nil
		RM2.States.Set(ply, ENRAGED, { anim = "roaranim", sound = "roar" })
	end

	function Foxy.ReturnToStalk(ply, anim, recovery)
		if RM2.States.Get(ply) == STALK then return end

		Foxy.StartRecovery(ply, recovery or RandomRecovery())
		ply.RM2FoxyChaseAt = nil
		RM2.States.Set(ply, STALK, { anim = anim or "fail" })
	end

	function Foxy.Stun(ply)
		Foxy.ReturnToStalk(ply, "stun", flashlightCooldown:GetFloat())

		local costume = ply.pk_pill_ent
		if IsValid(costume) then costume:PillSound("stun") end

		ply.RM2FoxyStunnedUntil = CurTime() + STUN_DURATION
		ply:Freeze(true)
		timer.Create("RM2.Foxy.Stun." .. ply:EntIndex(), STUN_DURATION, 1, function()
			if IsValid(ply) then
				ply.RM2FoxyStunnedUntil = nil
				ply:Freeze(false)
			end
		end)
	end

	local function IsChaseTarget(ply, target)
		if target == ply or not IsValid(target) or target.RM2JumpscaredBy then return false end
		if target:IsPlayer() then
			return target:Alive() and not IsValid(target.pk_pill_ent)
		end
		return target:IsNPC() and target:Health() > 0
	end

	function Foxy.HasVisibleTarget(ply)
		local origin = ply:EyePos()

		for _, target in ipairs(ents.FindInSphere(ply:GetPos(), AUTO_CHASE_RANGE)) do
			if not IsChaseTarget(ply, target) then continue end

			local trace = util.TraceLine({
				start = origin,
				endpos = target:WorldSpaceCenter(),
				mask = MASK_SOLID_BRUSHONLY,
			})
			if not trace.Hit then return true end
		end

		return false
	end

	local function FlashlightTarget(puppet)
		local headBone = puppet:LookupBone("Head_jnt")
		local headPos = headBone and puppet:GetBonePosition(headBone)
		return isvector(headPos) and headPos or puppet:WorldSpaceCenter()
	end

	-- Is any living player shining a flashlight at Foxy's head?
	function Foxy.IsFlashed(ply, costume)
		local puppet = costume:GetPuppet()
		if not IsValid(puppet) then return false end

		local foxyPos = FlashlightTarget(puppet)

		for _, target in ipairs(player.GetAll()) do
			if target == ply or not target:Alive() or not target:FlashlightIsOn() then continue end

			local eyePos = target:EyePos()
			local toFoxy = foxyPos - eyePos
			local distance = toFoxy:Length()
			if distance <= 0 or distance > FLASHLIGHT_RANGE then continue end
			if target:GetAimVector():Dot(toFoxy / distance) < FLASHLIGHT_DOT then continue end

			local trace = util.TraceLine({
				start = eyePos,
				endpos = foxyPos,
				mask = MASK_SOLID,
				filter = { target, ply, costume, puppet },
			})
			if not trace.Hit then return true end
		end

		return false
	end

	local function Tick(ply, costume)
		-- Locked into a jumpscare or a stun. Nothing can change his state.
		if ply.RM2JumpscareToken or ply.RM2FoxyStunnedUntil then return end

		local state = RM2.States.Get(ply)

		if Foxy.AlwaysActive() then
			if state ~= CHASE then RM2.States.Set(ply, CHASE) end
			return
		end

		if state == STALK then
			if Foxy.IsFlashed(ply, costume) then
				Foxy.Enrage(ply)
				return
			end

			if RM2.Config.GetBool(ply, "rm2_foxy_tjocr_automatic") and Foxy.HasVisibleTarget(ply) then
				ply.RM2FoxyChaseAt = ply.RM2FoxyChaseAt or (CurTime() + math.Rand(AUTO_CHASE_DELAY.min, AUTO_CHASE_DELAY.max))
				if CurTime() >= ply.RM2FoxyChaseAt then
					Foxy.EnterChase(ply, false)
				end
			else
				ply.RM2FoxyChaseAt = nil
			end
		elseif state == CHASE and Foxy.IsFlashed(ply, costume) then
			Foxy.Stun(ply)
		end
	end

	local nextThink = 0
	hook.Add("Think", "RM2.Foxy.StateMachine", function()
		local now = CurTime()
		if now < nextThink then return end
		nextThink = now + THINK_INTERVAL

		for _, ply in ipairs(player.GetAll()) do
			if Foxy.IsFoxy(ply) then
				Tick(ply, ply.pk_pill_ent)
			end
		end
	end)

	-- A successful jumpscare ends the chase, once the animation has played out. YAAAAY
	hook.Remove("RM2_JumpscareKilled", "RM2.Foxy.ReturnOnKill")
	hook.Add("RM2_JumpscareFinished", "RM2.Foxy.ReturnOnKill", function(ply, ent, victim, killed)
		if killed and Foxy.IsFoxy(ply) and not Foxy.AlwaysActive() then
			Foxy.ReturnToStalk(ply, "fail")
		end
	end)
end

RM2.Foxy = Foxy

RM2.Pill.Register("Pill_RM2_Foxy", {
	printName = "Ignited Foxy",
	model = "models/lexivex/rm2/Ignited_Foxy.mdl",

	health = 5000,

	moveSpeed = {
		walk = 90.7,
		run = 225,
		ducked = 39.1,
	},

	anims = {
		default = {
			idle = "Quiet Idle",
			idle2 = "Quiet IdleAct 1",
			idle3 = "Quiet IdleAct 2",
			walk = "Quiet Walk",
			run = "Quiet Sprint",
			
			crouch = "CIdle",
			crouch_walk = "CWalk",

			glide = "Falling",

			scare = "Scare",
			scare_alt = "Scare Alt",
			scaremiss = "Scare Miss",

			roaranim = "Quiet to Loud",
			fail = "Loud to Quiet",
			stun = "Stunned",
		},
		chase = {
			idle = "Idle",
			idle2 = "IdleAct 1",
			idle3 = "IdleAct 2",
			
			walk = "Walk",
			run = "Chase Sprint",
		},
		enraged = {
			idle = "Idle",
			idle2 = "IdleAct 1",
			idle3 = "IdleAct 2",
			
			walk = "Walk",
			run = "Sprint",
		},
	},

	sounds = {
		flash = pk_pills.helpers.makeList("LexiVex/TJOC/FoxySnarl#.ogg", 2),
		jump = "LexiVex/TJOC/AlertSnd.wav",
		melee = "LexiVex/TJOC/jumpscarefoxy.mp3",
		melee_alt = "LexiVex/TJOC/OfficeFoxy_JS.wav",
		roar = pk_pills.helpers.makeList("LexiVex/TJOC/FoxyCamScream#.wav", 2),
		stun = "LexiVex/TJOC/FoxyStunNEW.wav",
	},

	rm2 = {
		aim = { bones = AIM_BONES },
		lean = { rootBone = "C_World_jnt", axis = "pitch" },
		footIK = {
			stepUpHeight = 40,
			limbs = {
				leftLeg = { upper = "L_UpperLeg_jnt", knee = "L_Knee_jnt", ankle = "L_Ankle_jnt" },
				rightLeg = { upper = "R_UpperLeg_jnt", knee = "R_Knee_jnt", ankle = "R_Ankle_jnt" },
			 leftArm = {
				upper = "L_Shoulder_jnt", knee = "L_Elbow_jnt", ankle = "L_Wrist_jnt",
					footHeight = 3, crouchOnly = true,
				},
			},
		},
		gestures = {
			blink = { sequence = "Blink", interval = { min = 1, max = 6 } },
		},
		bodygroups = {
			{ name = "Eyepatch", index = 0, option = "rm2_foxy_eyepatch" },
			{ name = "Cloth", index = 1, option = "rm2_foxy_cloth", invert = true },
		},

		initialState = STALK,
		states = {
			[STALK] = {
				skin = 2,
				eyeLights = false,
				xray = { color = Color(255, 25, 25) },
			},
			[CHASE] = {
				skin = 0,
				animSet = "chase",
				moveSpeed = {
					walk = 41.43,
					run = 430,
					ducked = 39.1,
				},
				eyeLights = {
					color = Color(235, 235, 235),
					projector = {
						fov = 104,
						farZ = 508,
						brightness = 3 
					},
					glow = { attachments = EYE_GLOW, scale = 0.25, alpha = 175 },
				},
			},
			[ENRAGED] = {
				skin = 1,
				animSet = "enraged",
				moveSpeed = {
					walk = 41.43,
					run = 800,
					ducked = 44.7,
				},
				animRates = { run = 1.35 },
				eyeLights = {
					color = Color(185, 15, 15),
					projector = { fov = 104, farZ = 602, brightness = 3 },
					spill = { brightness = 0, distance = 56 },
					glow = { attachments = EYE_GLOW, scale = 0.25, alpha = 255 },
				},
			},
		},
	},

	attack = {
		mode = "trigger",
		func = function(ply, ent)
			-- Sherlock HnS: sempre ativo, o ataque nao depende mais do estado
			if (Foxy.AlwaysActive and Foxy.AlwaysActive()) or RM2.States.Get(ply) ~= STALK then
				return Jumpscare.func(ply, ent)
			end
		end,
	},

	-- Stalking X-ray, no pinging needed :)
	attack2 = false,

	reload = function(ply, ent)
		local state = RM2.States.Get(ply)

		if state == STALK then
			if RM2.Config.GetBool(ply, "rm2_foxy_tjocr_automatic") then
				ply:PrintMessage(HUD_PRINTTALK, "Foxy is using automatic chase. Disable it in Foxy's settings to use Reload.")
				return
			end
			Foxy.EnterChase(ply, true)
		else
			Foxy.ReturnToStalk(ply, "fail")
		end
	end,

	flashlight = function(ply, ent)
		ent:PillSound("flash")
	end,

	jump = function(ply, ent)
		ent:PillSound("jump")
	end,

	-- Sherlock HnS: teclas, recargas e HUD pela Abilities API; mortes pela Kill API.
	-- Os ramos de dano legado do codigo valem so para Sandbox/NPCs (sem SherlockHNS).
	-- Sem o Reload: Foxy nao alterna mais entre stalk e chase.
	hnsConfigure = function(form)
		form.hnsKillAPI = true
		form.hnsAbilities = {
			{ id = "scare", name = "Ataque", key = IN_ATTACK, order = 1, OnUse = form.attack.func },
		}
		form.attack, form.reload = nil, nil
	end,
})
