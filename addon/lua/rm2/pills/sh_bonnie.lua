-- Ignited Bonnie BS

local frenzyCooldown = RM2.Config.AddServerOption("rm2_frenzy_cooldown", 65, "Bonnie's Frenzy cooldown in seconds", 0, 300)
RM2.Config.AddClientOption("rm2_togglepelvis", 0, "Toggle Ignited Bonnie's pelvis bodygroup (0 or 1)")

RM2.Config.AddMenu("Ignited Bonnie", function(panel)
	panel:CheckBox("Enable Pelvis Bodygroup", "rm2_togglepelvis")
	panel:Help("Server")
	panel:NumSlider("Frenzy Cooldown (seconds)", "rm2_frenzy_cooldown", 0, 300, 1)
end)

local DEATH_LINES = {
	"%s was punched in the face by Ignited Bonnie, they didn't see it coming.",
	"%s had a flight to catch, good thing Bonnie helped with that!",
	"%s had their skull shattered by Bonnie's fist.",
	"%s thought it was a good idea to challenge Bonnie to a fist fight.",
	"%s learned the hard way why everyone says Bonnie throws a good punch.",
	"Bonnie tried to fistbump %s, it did not go too well.",
	"%s broke their nose from Bonnie's punch.",
	"%s heard there was a free sale for an ass whooping.",
	"Bonnie punched %s so hard their skull shattered in an instant.",
	"%s experienced the full force of Ignited Bonnie's punch.",
}

-- Look-at offsets; see cl_aim.lua for the fields.
local AIM_BONES = {
	["Offset_Spine"] = {
		weight = 0.5,
		crouchWeight = 0.3,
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
	["Offset_Shoulder_R"] = {
		weight = 0.5,
		crouchWeight = 0.6,
		lockYaw = true,
		invertPitch = true,
		axis = "yaw",
		aimYawAxis = "yaw",
		aimPitchAxis = "roll",
	},
	["Offset_Head"] = {
		weight = 0.8,
		crouchWeight = 0.6,
		compensateLean = 0.3,
		axis = "yaw",
		crouchCompensateAxis = "pitch",
		crouchCompensateWeight = 0.6,
		aimYawAxis = "yaw",
		aimPitchAxis = "roll",
		crouchAimYawAxis = "pitch",
		crouchAimPitchAxis = "roll",
	},
}

RM2.Pill.Register("Pill_RM2_Bonnie", {
	printName = "Ignited Bonnie",
	model = "models/lexivex/rm2/Ignited_Bonnie.mdl",
	options = function()
		return { { skin = 0 } }
	end,

	health = 8000,

	moveSpeed = {
		walk = 54.8,
		run = 200,
		ducked = 44.7,
	},

	anims = {
		default = {
			idle = "Idle",
			idle2 = "IdleAct 1",
			idle3 = "IdleAct 2",
			walk = "Walk",
			run = "Sprint",
			glide = "Falling",
			
			crouch = "CIdle",
			crouch_walk = "CWalk",

			seekanim = "Seek",
			seeksecret = "Secret",
			
			scare = "Scare",
			scare_alt = "Scare Alt",
			scaremiss = "Scare Miss",

			-- Sherlock HnS: a investida e a nativa do pill pack (charge), que usa FindVictim + Kill API
			charge_start = "Frenzy Start",
			charge_loop = "Frenzy Sprint",
			charge_hit = "Scare Miss",
		},
	},

	sounds = {
		flash = pk_pills.helpers.makeList("LexiVex/TJOC/FreddyLaugh#.mp3", 3),
		jump = "LexiVex/TJOC/glitch.ogg",
		seeks = "LexiVex/TJOC/Ping.mp3",
		melee = "LexiVex/TJOC/jumpscarebonnie.mp3",
		melee_alt = "LexiVex/TJOC/BonnieScareDoor.mp3",
		roar = pk_pills.helpers.makeList("LexiVex/TJOC/Freddy_FlashScream#.wav", 3),
	},

	charge = {
		vel = 420,
		dmg = 1e9,
		delay = 1.2,
	},

	rm2 = {
		aim = { bones = AIM_BONES },
		lean = { rootBone = "Root", axis = "pitch" },
		footIK = {
			left = { upper = "L_UpperLeg_jnt", knee = "L_Knee_jnt", ankle = "L_Ankle_jnt" },
			right = { upper = "R_UpperLeg_jnt", knee = "R_Knee_jnt", ankle = "R_Ankle_jnt" },
			stepUpHeight = 40,
		},
		eyeLights = {
			color = Color(155, 0, 0),
			attachment = "Eyelight",
			projector = { fov = 60, farZ = 504, nearZ = 8, brightness = 2 },
			spill = { brightness = 1, distance = 69 },
			glow = { attachments = { "L_Eye", "R_Eye" }, scale = 0.4, alpha = 204 },
		},
		bodygroups = {
			{ name = "Pelvis", option = "rm2_togglepelvis" },
		},
	},

	attack = RM2.Jumpscare.Attack({
		scares = {
			{ anim = "scare", sound = "melee" },
			{ anim = "scare_alt", sound = "melee_alt" },
		},
		deathLines = DEATH_LINES,
		launch = { forward = 25000, up = 10000 },
		ragdollFallback = true,
	}),

	attack2 = RM2.Ping.Attack(),

	reload = function(ply, ent)
		-- The charge refuses to start in the air; check first so a failed attempt does not kill the cooldown.
		if not ply:OnGround() then return end

		local now = CurTime()
		if ply.RM2FrenzyReadyAt and now < ply.RM2FrenzyReadyAt then
			ply:PrintMessage(HUD_PRINTTALK, string.format("[Frenzy] Cooldown active! Please wait %.1fs.", ply.RM2FrenzyReadyAt - now))
			return
		end

		ply.RM2FrenzyReadyAt = now + frenzyCooldown:GetFloat()
		ply:SetNW2Float("RM2.FrenzyReadyAt", ply.RM2FrenzyReadyAt)

		ent.FrenzyActive = true
		ent:PillSound("roar")
		-- Sherlock HnS: o cooldown tambem aparece na HUD de habilidades
		if pk_pills.setHNSCooldown then pk_pills.setHNSCooldown(ent, "frenzy", frenzyCooldown:GetFloat()) end
		ent:PillChargeAttack()
	end,

	flashlight = function(ply, ent)
		ent:PillSound("flash")
	end,

	jump = function(ply, ent)
		ent:PillSound("jump")
	end,

	-- Sherlock HnS: teclas, recargas e HUD pela Abilities API; mortes pela Kill API (jumpscare e Frenzy).
	-- Os ramos de dano legado do codigo valem so para Sandbox/NPCs (sem SherlockHNS).
	hnsConfigure = function(form)
		form.hnsKillAPI = true
		form.hnsAbilities = {
			{ id = "punch", name = "Soco", key = IN_ATTACK, order = 1, OnUse = form.attack.func },
			{ id = "ping", name = "Ping", key = IN_ATTACK2, order = 2, OnUse = form.attack2.func },
			{ id = "frenzy", name = "Frenzy", key = IN_RELOAD, order = 3, OnUse = form.reload },
		}
		form.attack, form.attack2, form.reload = nil, nil, nil
	end,
})
