AddCSLuaFile()


pk_pills.packStart("TJOC Pills","TJOC Pills","icon/tjoc.png")

if SERVER then
	util.AddNetworkString("tjoc_abil")
	util.AddNetworkString("tjoc_scream")

	hook.Add("OnEntityCreated", "TJOC_PillInit", function(ent)
		if ent:GetClass() ~= "pill_ent_costume" then return end
		timer.Simple(0.1, function()
			if not IsValid(ent) then return end
			local oec = hook.GetTable().OnEntityCreated
			if oec and oec.FUPPRCHECKINI then return end
			local ply = ent:GetPillUser()
			local ft = ent.formTable
			if IsValid(ply) and pk_pills.getMappedEnt(ply) == ent and ft and ft.init and string.StartWith(ft.name or "", "TJOC_") then
				ft.init(ply, ent)
			end
		end)
	end)
end

-- игрок уже аниматроник (любой пилл): его не убиваем и не оглушаем
local function InPill(v)
	return IsValid(pk_pills.getMappedEnt(v))
end

-- ЗАМЕДЛЕНИЕ: если есть TFL_SlowMul (fnafpill) - он (общий учёт с остальными замедлениями), иначе своё:
-- множители по ключам перемножаются, скорость - через SetLaggedMovementValue (без рывков предсказания)
local function SlowMul(v, key, mul, dur)
	if TFL_SlowMul then return TFL_SlowMul(v, key, mul, dur) end
	v.tjocSlow = v.tjocSlow or {}
	v.tjocSlow[key] = { mul=mul, t=CurTime() + dur }
	local function upd()
		if not IsValid(v) then return end
		local k, now, left = 1, CurTime(), false
		for n, s in pairs(v.tjocSlow) do
			if s.t > now and v:Alive() then k = k*s.mul left = true else v.tjocSlow[n] = nil end
		end
		v:SetLaggedMovementValue(k)
		if not left then timer.Remove("TJOCSlow" .. v:EntIndex()) end
	end
	timer.Create("TJOCSlow" .. v:EntIndex(), 0.25, 0, upd)
	upd()
end

-- СПОСОБНОСТИ НА ЭКРАНЕ: только буква клавиши в рамке (+ секунды перезарядки), без иконок.
-- slot 0 = очистить всё (новый пилл)
local function Ability(ply, slot, letter, cd)
	net.Start("tjoc_abil")
		net.WriteUInt(slot, 4)
		net.WriteString(letter or "")
		net.WriteFloat(cd or 0)
	net.Send(ply)
end

if CLIENT then
	surface.CreateFont("TJOCAbilFont", { font="Roboto", size=46, weight=800 })
	surface.CreateFont("TJOCAbilCDFont", { font="Roboto", size=24, weight=700 })
	surface.CreateFont("TJOCAbilFontS", { font="Roboto", size=26, weight=800 }) -- длинные подписи (SPACE)
	local abil = {}
	net.Receive("tjoc_abil", function()
		local slot, letter, cd = net.ReadUInt(4), net.ReadString(), net.ReadFloat()
		if slot == 0 then abil = {} return end
		abil[slot] = { letter=letter, t=CurTime() + cd }
	end)
	hook.Add("HUDPaint", "TJOC_AbilHUD", function()
		if not next(abil) then return end
		-- не в пилле - не рисуем (не чистим: сообщение init может прийти раньше, чем костюм появится у клиента)
		if not IsValid(pk_pills.getMappedEnt(LocalPlayer())) then return end
		local now = CurTime()
		for slot, a in pairs(abil) do
			local x, y = 100 + 110*slot, ScrH() - 110
			local left = a.t - now
			draw.RoundedBox(8, x, y, 100, 100, Color(0, 0, 0, 170))
			surface.SetDrawColor(255, 255, 255, left > 0 and 60 or 200)
			surface.DrawOutlinedRect(x, y, 100, 100, 2)
			draw.SimpleText(a.letter, #a.letter > 3 and "TJOCAbilFontS" or "TJOCAbilFont", x + 50, y + 50, Color(255, 255, 255, left > 0 and 70 or 230), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			if left > 0 then
				draw.SimpleText(math.ceil(left), "TJOCAbilCDFont", x + 50, y + 84, Color(255, 255, 255, 230), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
		end
	end)

	-- КРИК КЕКСА у жертвы: звон в ушах (DSP ставит сервер), тряска и размытие 8 с
	local screamT = 0
	net.Receive("tjoc_scream", function()
		screamT = CurTime() + 8
		util.ScreenShake(LocalPlayer():GetPos(), 5, 25, 4, 100)
	end)
	hook.Add("RenderScreenspaceEffects", "TJOC_ScreamFx", function()
		local left = screamT - CurTime()
		if left <= 0 then return end
		local k = math.min(left/8, 1)
		DrawMotionBlur(0.15, 0.8*k, 0.01)
		DrawBloom(0.65, 2*k, 9, 9, 1, 1, 1, 1, 1)
	end)
end


local function StepScript(name, list, level, vol)
	sound.Add({ name=name, channel=CHAN_BODY, volume=vol or 1, level=level, pitch={ 94, 106 }, sound=list })
	sound.Add({ name=name .. ".Crawl", channel=CHAN_BODY, volume=(vol or 1)*0.3, level=58, pitch={ 94, 106 }, sound=list })
end
local function SndList(fmt, n)
	local t = {}
	for i = 1, n do t[i] = string.format(fmt, i) end
	return t
end
StepScript("TJOC.Step.Heavy", SndList("team-x/tjoc/ignitedstep%d.ogg", 3), 80)
StepScript("TJOC.Run.Heavy", SndList("team-x/tjoc/ignitedrun%d.ogg", 3), 85)
StepScript("TJOC.Step.Bonnie", SndList("team-x/tjoc/ignitedstep%d.ogg", 3), 95)
StepScript("TJOC.Run.Bonnie", SndList("team-x/tjoc/ignitedrun%d.ogg", 3), 100)
StepScript("TJOC.Step.Inner", SndList("team-x/tjoc/gfstep%d.mp3", 3), 95)
StepScript("TJOC.Run.Inner", SndList("team-x/tjoc/gfstep%d.mp3", 3), 100)
StepScript("TJOC.Layer.Inner", SndList("team-x/tjoc/footstep%d.mp3", 3), 90, 0.8)
StepScript("TJOC.Step.Foxy", SndList("team-x/tjoc/foxywalk%d.mp3", 3), 80)
StepScript("TJOC.Run.Foxy", SndList("team-x/tjoc/foxyrunstep%d.wav", 3), 88)
StepScript("TJOC.Step.Cupcake", SndList("team-x/tjoc/softwalk%d.mp3", 3), 75)
StepScript("TJOC.Run.Cupcake", SndList("team-x/tjoc/softrun%d.mp3", 3), 80)

sound.Add({ name="TJOC.Vent", channel=CHAN_AUTO, volume=0.55, level=68, pitch={ 92, 104 }, sound=SndList("fnaf2/2ventwalk%d.mp3", 5) })

-- Reignited Creation: лазание (tjoc_surface_climb.lua, formTable.climbSounds) - тихие шаги TJOC повыше тоном
-- + металлический скрежет из вентиляции; приземление (хук TJOC_CreaFall) - грохот: металл + бетон + тяжёлый шаг
local CLIMB_STEP = SndList("team-x/tjoc/gfstep%d.mp3", 3)
for _, s in ipairs(SndList("team-x/tjoc/footstep%d.mp3", 3)) do CLIMB_STEP[#CLIMB_STEP + 1] = s end
sound.Add({ name="TJOC.Climb.Step", channel=CHAN_AUTO, volume=0.4, level=68, pitch={ 108, 122 }, sound=CLIMB_STEP })
sound.Add({ name="TJOC.Climb.Vent", channel=CHAN_AUTO, volume=0.32, level=64, pitch={ 96, 112 }, sound=SndList("team-x/tjoc/vent%d.wav", 10) })
sound.Add({ name="TJOC.Land.Crash", channel=CHAN_AUTO, volume=1.0, level=92, pitch={ 72, 84 },
	sound={ "physics/metal/metal_barrel_impact_hard1.wav", "physics/metal/metal_barrel_impact_hard2.wav",
		"physics/metal/metal_barrel_impact_hard3.wav", "physics/metal/metal_barrel_impact_hard5.wav",
		"physics/metal/metal_barrel_impact_hard6.wav", "physics/metal/metal_barrel_impact_hard7.wav" } })
sound.Add({ name="TJOC.Land.Thud", channel=CHAN_AUTO, volume=0.9, level=88, pitch={ 66, 76 },
	sound={ "physics/concrete/concrete_impact_hard1.wav", "physics/concrete/concrete_impact_hard2.wav",
		"physics/concrete/concrete_impact_hard3.wav" } })
sound.Add({ name="TJOC.Land.Step", channel=CHAN_AUTO, volume=1.0, level=90, pitch={ 70, 80 }, sound=SndList("team-x/tjoc/ignitedrun%d.ogg", 3) })

-- Ignited Springtrap (tj_springtrap.mdl): шаги - события 5004 в анимациях модели (Walk/Run/Crawl) с этими именами;
-- в fnafpill они заданы в fnafpill_base\lua\autorun\reignited_m_animsound.lua, тут те же - чтобы tjoc_pills звучал и без fnafpill
sound.Add({ name="tx.tjoc.foot1", channel=CHAN_USER_BASE+10, volume=1.0, sound=SndList("team-x/tjoc/ignitedstep%d.ogg", 3) })
sound.Add({ name="tx.tjoc.foot2", channel=CHAN_USER_BASE+10, volume=1.0, sound=SndList("team-x/tjoc/ignitedrun%d.ogg", 3) })
sound.Add({ name="tx.tjoc.vent", channel=CHAN_USER_BASE+10, volume=1.0, sound=SndList("team-x/tjoc/vent%d.wav", 10) })


local STEP_PHASES = {
	tjd_freddy={ Walk={ 0.208, 0.454, 0.707, 0.972 }, Run={ 0.109, 0.638 }, Run2={ 0.092, 0.350, 0.610, 0.866 }, CrouchWalk={ 0.0, 0.5 } },
	tjd_bonnie={ Walk={ 0.346, 0.862 }, Run={ 0.384, 0.804 }, Run2={ 0.050, 0.323, 0.578, 0.828 }, CrouchWalk={ 0.0, 0.4 } }, 
	tjd_chica={ Walk={ 0.212, 0.455, 0.712, 0.975 }, Run={ 0.129, 0.639 }, Run2={ 0.093, 0.351, 0.610, 0.867 }, CrouchWalk={ 0.0, 0.5 } },
	tjd_foxy={ Walk={ 0.402, 0.902 }, Run={ 0.167, 0.664 }, Run2={ 0.167, 0.664 }, CrouchWalk={ 0.0, 0.5 } },
	tjd_innerfreddy={ Walk={ 0.365, 0.878 }, Run={ 0.046, 0.566 }, Run2={ 0.090, 0.350, 0.607, 0.866 }, CrouchWalk={ 0.0, 0.5 } }, 
	tjd_cupcake={ Walk={ 0.404, 0.923 }, Run={ 0.398, 0.931 } },
}
-- Reignited Creation (tj_creation.mdl, _b30_creation_build.py): Walk - 3 ноги x 2 цикла, Run - 2 прыжка
-- (передняя пара + задняя нога), Crawl - упор основных рук; звуки шагов как у Inner Freddy
STEP_PHASES.tj_creation = { Walk={ 0.021, 0.188, 0.354, 0.521, 0.688, 0.854 }, Run={ 0.107, 0.357, 0.607, 0.857 }, Crawl={ 0.25, 0.75 } }
STEP_PHASES.tjd_phfreddy = STEP_PHASES.tjd_freddy
STEP_PHASES.tjd_phfoxy = STEP_PHASES.tjd_foxy
local RUN_SEQ = { Run=true, Run2=true }

local function StepThink(ply, ent)
	local puppet = ent:GetPuppet()
	if not IsValid(puppet) then return end
	local seq, raw, now = puppet:GetSequence(), puppet:GetCycle(), CurTime()
	if raw ~= ent.tjdStepRaw or seq ~= ent.tjdStepSeq then ent.tjdStepRaw, ent.tjdStepRawT = raw, now end
	local dur = puppet:SequenceDuration(seq)
	local cyc = dur > 0 and (raw + (now - ent.tjdStepRawT)*puppet:GetPlaybackRate()/dur) % 1 or raw
	local lastSeq, last = ent.tjdStepSeq, ent.tjdStepCyc
	ent.tjdStepSeq, ent.tjdStepCyc = seq, cyc
	if lastSeq ~= seq or not last or ent.anim or not ply:IsOnGround() or ply:GetVelocity():Length2D() < (ply:Crouching() and 10 or 25) then return end
	local adv = (cyc - last) % 1
	if adv > 0.9 then 
		ent.tjdStepCyc = last
		return
	end
	if adv <= 0 or adv > 0.45 then return end -- стоит на месте или фазу переставили (кроссфейд, новая анимация)
	local mdl = string.StripExtension(string.GetFileFromFilename(puppet:GetModel() or ""))
	local name = puppet:GetSequenceName(seq)
	local ph = STEP_PHASES[mdl] and STEP_PHASES[mdl][name]
	if not ph then return end
	for _, p in ipairs(ph) do
		if (p - last) % 1 < adv then
			local snd = ent.formTable.tjdStep
			if name == "CrouchWalk" or name == "Crawl" then -- ползком: тихий шаг + жесть вентиляции
				ply:EmitSound(snd.walk .. ".Crawl")
				if mdl ~= "tjd_chica" then ply:EmitSound("TJOC.Vent") end -- Чика крадётся пригнувшись, не по вентиляции
				return
			end
			ply:EmitSound(RUN_SEQ[name] and snd.run or snd.walk)
			if ent.formTable.stepLayer then ply:EmitSound(ent.formTable.stepLayer) end
			return
		end
	end
end

local function Stunned(ent)
	return ent:GetNW2Float("tjdStun", 0) > CurTime()
end

-- pk_pills на каждый прыжок зовёт PillAnim("jump"), а анимации jump у пилла нет: в оригинальном Pill Pack
-- имя так и висит в ent.anim навсегда, и шаги / разгон (ждут конца жеста) молчат до следующей способности
local function ClearStaleAnim(ent)
	local a = ent.anim
	if not a then return end
	local anims = ent.formTable.anims
	local set = ent.forceAnimSet and anims[ent.forceAnimSet]
	if anims.default[a] or (set and set[a]) then return end
	ent.anim, ent.animCycle, ent.animStart, ent.animFreeze = nil, nil, nil, nil
end

local function KillVictim(ply,ent,v)
	if not v:IsPlayer() then
		-- NPC / некстбот: урона с запасом, чтобы хватило и толстым
		local dmg = DamageInfo()
		dmg:SetDamage(math.max(999, v:Health() * 2))
		dmg:SetDamageType(DMG_SLASH)
		dmg:SetAttacker(ply)
		dmg:SetInflictor(IsValid(ent) and ent or ply)
		dmg:SetDamagePosition(v:WorldSpaceCenter())
		v:TakeDamageInfo(dmg)
		ent:PillSound("melee")
		ent:PillAnim("scare",true)
		return
	end
	v:TakeDamage(999, ply)
	ent:PillSound("melee")
	ent:PillAnim("scare",true)
	v:ConCommand( "pp_mat_overlay overlays/fivenights_static/none" )
	timer.Simple( 1.5, function()
		if !IsValid(v) then return end
		v:ConCommand( "pp_mat_overlay overlays/fivenights_static/none" )
		timer.Simple( 2, function()
			if !IsValid(v) then return end
			v:ConCommand( "pp_mat_overlay 0" )
		end)
	end)
end

local function KillInCone(ply,ent,range)
	if Stunned(ent) then return end
	local tr = ply:GetEyeTraceNoCursor()
	for k, v in pairs ( ents.FindInCone( tr.StartPos - tr.Normal*50, tr.Normal, range, math.cos( math.rad( 10 ) ) ) ) do
		if v != ply and v:Health() > 0 then
			if (v:IsPlayer() and not InPill(v)) or v:IsNPC() or v:IsNextBot() then
				KillVictim(ply,ent,v)
			end
		end
	end
end


local BITE_DMG, BITE_SLOW = 20, 0.5
local function CakeBite(ply, ent, range)
	if Stunned(ent) or (ent.tjdBiteT or 0) > CurTime() then return end
	local tr = ply:GetEyeTraceNoCursor()
	for _, v in ipairs(ents.FindInCone(tr.StartPos - tr.Normal*50, tr.Normal, range, math.cos(math.rad(10)))) do
		if v ~= ply and (v:IsNPC() or v:IsNextBot()) and v:Health() > 0 then
			-- NPC: просто урон укуса, без скримера и замедления
			ent.tjdBiteT = CurTime() + 1.5
			ent:PillSound("melee")
			v:TakeDamage(BITE_DMG, ply, ent)
			return
		end
		if v ~= ply and v:IsPlayer() and v:Alive() and not v.TFLScare and not InPill(v) then
			local puppet = ent:GetPuppet()
			local sid = IsValid(puppet) and puppet:LookupSequence("Jumpscare") or -1
			local dur = math.Clamp(sid >= 0 and puppet:SequenceDuration(sid) or 1.5, 0.8, 4.5)
			ent.tjdBiteT = CurTime() + dur + 1
			ent:PillSound("melee")

			local was = v.TFLScareDone
			v.TFLScareDone = true
			v:TakeDamage(BITE_DMG, ply, ent)
			if IsValid(v) then v.TFLScareDone = was end
			if not v:Alive() then return end
			SlowMul(v, "tjdbite", BITE_SLOW, dur + 5)
			return
		end
	end
end

-- withNPC: заодно живые NPC / некстботы в радиусе
local function Victims(pos, range, ply, withNPC)
	local out = {}
	for _, v in ipairs(player.GetAll()) do
		if v ~= ply and v:Alive() and not InPill(v) and v:GetPos():Distance(pos) < range then
			out[#out + 1] = v
		end
	end
	if withNPC then
		for _, v in ipairs(ents.FindInSphere(pos, range)) do
			if (v:IsNPC() or v:IsNextBot()) and v:Health() > 0 then
				out[#out + 1] = v
			end
		end
	end
	return out
end

-- КРИК (ПКМ, кекс): звон в ушах + тряска и размытие (tjoc_scream) и замедление тем, кто слышит в прямой видимости
local SCREAM_CD = 25
local function CakeScream(ply, ent)
	if (ent.tjdAbilT or 0) > CurTime() then return end
	ent.tjdAbilT = CurTime() + SCREAM_CD
	Ability(ply, 2, "RMB", SCREAM_CD)
	ent:PillAnim("special",true)
	ent:EmitSound("Team-X/TJOC/PhantasGlitchOutScream.mp3", 115, 140, 1, CHAN_VOICE)
	util.ScreenShake(ply:GetPos(), 6, 30, 1.5, 700)
	local puppet = ent:GetPuppet()
	for _, v in ipairs(Victims(ply:GetPos(), 700, ply)) do
		local tr = util.TraceLine({ start=ply:EyePos(), endpos=v:EyePos(), filter={ ply, ent, puppet, v }, mask=MASK_SOLID_BRUSHONLY })
		if not tr.Hit then
			net.Start("tjoc_scream")
			net.Send(v)
			v:SetDSP(35, false) -- штатный звон в ушах (как после взрыва)
			SlowMul(v, "tjdscream", 0.5, 6)
		end
	end
end

-- РЫВОК: прыжок вперёд по взгляду (ПКМ, или ПРОБЕЛ при c.dashJump), перезарядка DASH_CD
local DASH_CD = 3
-- mv: зов из moveMod (ПРОБЕЛ) - скорость через CMoveData, иначе ply:SetVelocity (ПКМ)
local function Dash(ply, ent, kill, mv)
	if (ent.tjdDashT or 0) > CurTime() or not ply:IsOnGround() or Stunned(ent) then return end
	ent.tjdDashT = CurTime() + DASH_CD
	if ent.formTable.tjdDashKey then Ability(ply, 3, ent.formTable.tjdDashKey, DASH_CD) end
	if not ent:PillSound("dash") then ent:PillSound("special") end -- свой звук рывка (Phant Foxy: крик)
	local step = ent.formTable.tjdStep and ent.formTable.tjdStep.run
	if step then ply:EmitSound(step) end -- толчок
	-- не сразу: на ПРОБЕЛ движок в этом же тике зовёт PillAnim("jump") (DoAnimationEvent) и перебил бы рывок
	timer.Simple(0, function()
		if IsValid(ent) then ent:PillAnim("dash",true) end
	end)
	local dir = ply:GetAimVector()
	dir.z = 0
	dir:Normalize()
	local push = dir*750 + Vector(0,0,260)
	if mv then
		ply:SetGroundEntity(NULL) -- прыжка движка больше нет (IN_JUMP снят в moveMod): без этого трение на земле обнулило бы подброс
		mv:SetVelocity(mv:GetVelocity() + push)
	else
		ply:SetVelocity(push)
	end
	if kill then ent.tjdDashKill = CurTime() + 0.9; ent.tjdDashDir = dir end
	if step then
		timer.Simple(0.6, function() -- приземление
			if IsValid(ply) and IsValid(ent) and pk_pills.getMappedEnt(ply) == ent then ply:EmitSound(step) end
		end)
	end
end

-- ОГЛУШЕНИЕ (Ignited Foxy, ПРОБЕЛ: c.shakeJump, иначе ПКМ): тряска из офиса (g_foxy_office_shake), Фокси стоит на месте всю анимацию;
-- в её конце - удар: всех впереди (по марионетке) в прямой видимости оглушает - звон, вспышка, тряска, почти стоят.
-- Рык (shake + shakehit) и удар - в момент, когда Фокси резко вскидывает голову: кадры 137-139 из 158 (SHAKE_HIT доли длины)
local SHAKE_CD, SHAKE_RANGE, SHAKE_TIME, SHAKE_SLOW, SHAKE_HIT = 20, 600, 3, 0.1, 0.865
local function FoxyShake(ply, ent)
	if (ent.tjdAbilT or 0) > CurTime() or not ply:IsOnGround() then return end
	local puppet = ent:GetPuppet()
	local sid = IsValid(puppet) and puppet:LookupSequence(ent.formTable.anims.default.stun or "") or -1
	local dur = sid >= 0 and puppet:SequenceDuration(sid) or 5.3
	ent.tjdAbilT = CurTime() + dur + SHAKE_CD
	Ability(ply, 2, ent.formTable.tjdShakeJump and "SPACE" or "RMB", dur + SHAKE_CD)
	ent:SetNW2Float("tjdStun", CurTime() + dur)
	ent.tjdRamp = 0
	ent:PillAnim("stun",true)
	timer.Create("TJOCFoxyShake" .. ent:EntIndex(), dur*SHAKE_HIT, 1, function()
		if not IsValid(ent) or not IsValid(ply) or not ply:Alive() or pk_pills.getMappedEnt(ply) ~= ent then return end
		ent:PillSound("shake")
		ent:PillSound("shakehit")
		local pup = ent:GetPuppet()
		local fwd = IsValid(pup) and pup:GetForward() or ply:GetAimVector()
		fwd.z = 0
		fwd:Normalize()
		local eye = ply:EyePos()
		for _, v in ipairs(Victims(ply:GetPos(), SHAKE_RANGE, ply)) do
			local to = v:EyePos() - eye
			to.z = 0
			if to:Length() < 60 or to:GetNormalized():Dot(fwd) > 0.5 then
				local tr = util.TraceLine({ start=eye, endpos=v:EyePos(), filter={ ply, ent, pup, v }, mask=MASK_SOLID_BRUSHONLY })
				if not tr.Hit then
					v:SetDSP(35, false)
					v:ScreenFade(SCREENFADE.IN, Color(255, 255, 255, 120), 0.8, 0.1)
					v:ViewPunch(Angle(-14, math.random(-10, 10), math.random(-6, 6)))
					util.ScreenShake(v:WorldSpaceCenter(), 12, 30, SHAKE_TIME, 64)
					SlowMul(v, "tjdfoxyshake", SHAKE_SLOW, SHAKE_TIME)
				end
			end
		end
	end)
end

-- ЧИКА (G): из пасти вырывается кекс (анимация Burst, 2.2 с), пустой костюм остаётся лежать, игрок становится кексом
local CAKE_MODEL = "models/fnafxrework/tjd_cupcake.mdl"
local function ChicaBurst(ply, ent)
	if ent.tjdBursting or Stunned(ent) or not ply:IsOnGround() then return end
	ent.tjdBursting = true
	ent:SetNW2Float("tjdStun", CurTime() + 3)
	ent:PillAnim("burst",true)
	ent:EmitSound("Team-X/TJOC/PhantasGlitchOutScream.mp3", 100, 75, 1, CHAN_VOICE)
	Ability(ply, 2, "G", 2.2)
	local id = ent:EntIndex()
	local yaw = Angle(0, ply:EyeAngles().y, 0)
	local fwd = yaw:Forward()
	-- место приземления кекса: впереди, куда влезает хитбокс игрока
	local mins, maxs = ply:GetHull()
	local tr = util.TraceHull({ start=ply:GetPos() + Vector(0,0,4), endpos=ply:GetPos() + Vector(0,0,4) + fwd*60, mins=mins, maxs=maxs, filter={ ply, ent, ent:GetPuppet() }, mask=MASK_PLAYERSOLID })
	local land = tr.HitPos - Vector(0,0,4)
	local cake

	timer.Simple(0.93, function()
		if not IsValid(ent) or not IsValid(ply) then return end
		local mouth = ply:GetPos() + Vector(0,0,58) + fwd*18
		cake = ents.Create("prop_dynamic")
		cake:SetModel(CAKE_MODEL)
		cake:SetPos(mouth)
		cake:SetAngles(yaw)
		cake:Spawn()
		cake:SetSolid(SOLID_NONE)
		local s = cake:LookupSequence("Idle")
		if s and s >= 0 then cake:ResetSequence(s) end
		ent:EmitSound("Team-X/TJOC/Vent" .. math.random(1,10) .. ".wav", 90)
		local t0 = CurTime()
		timer.Create("TJOCCakeFly" .. id, 0, 0, function()
			if not IsValid(cake) then timer.Remove("TJOCCakeFly" .. id) return end
			local u = math.min((CurTime() - t0)/1.1, 1)
			local p = LerpVector(u, mouth, land)
			p.z = p.z + math.sin(u*math.pi)*16
			cake:SetPos(p)
			cake:SetAngles(Angle(-50*(1 - u)*math.sin(u*9), yaw.y, 0))
			if u >= 1 then timer.Remove("TJOCCakeFly" .. id) end
		end)
	end)

	timer.Simple(2.2, function()
		if not IsValid(ent) or not IsValid(ply) or not ply:Alive() then
			if IsValid(cake) then cake:Remove() end
			return
		end
		local puppet = ent:GetPuppet()
		local body = ents.Create("prop_dynamic")
		body:SetModel(ent.formTable.model)
		body:SetPos(IsValid(puppet) and puppet:GetPos() or ply:GetPos())
		body:SetAngles(IsValid(puppet) and puppet:GetAngles() or yaw)
		body:Spawn()
		body:SetSolid(SOLID_NONE)
		local s = body:LookupSequence("Trance")
		if s and s >= 0 then
			body:ResetSequence(s)
			body:SetCycle(0)
			body:SetPlaybackRate(1)
		end
		if IsValid(ply.tjdChicaBody) then ply.tjdChicaBody:Remove() end
		-- тело живёт, пока игрок - кекс (смерть / другой пилл / выход - убрать)
		local tid = "TJOCChicaBody" .. ply:EntIndex()
		timer.Create(tid, 1, 0, function()
			local pe = IsValid(ply) and ply:Alive() and pk_pills.getMappedEnt(ply)
			if IsValid(body) and IsValid(pe) and pe.formTable and pe.formTable.tjdBack then return end
			timer.Remove(tid)
			if IsValid(body) then body:Remove() end
		end)
		local pos = IsValid(cake) and cake:GetPos() or land
		local eye = ply:EyeAngles()
		local locked = ent.locked
		local ne = pk_pills.apply(ply, "TJOC_IgnitedCupcake")
		if IsValid(ne) then
			ne.locked = locked
			ne.tjdBackT = CurTime() + 2 
		end
		ply.tjdChicaBody = body
		ply:SetPos(pos)
		ply:SetEyeAngles(eye)
		if IsValid(cake) then cake:Remove() end
	end)
end


-- (WakeUp) с истошным криком; тела нет - Чика встаёт на месте кекса
local CHICA_HULL_MIN, CHICA_HULL_MAX = Vector(-16,-16,0), Vector(16,16,72)
local WAKE_TIME = 1.6 -- WakeUp: 48 кадров
local function CakeBack(ply, ent)
	if (ent.tjdBackT or 0) > CurTime() or Stunned(ent) then return end
	local body = ply.tjdChicaBody
	local pos = IsValid(body) and body:GetPos() or ply:GetPos()
	local tr = util.TraceHull({ start=pos + Vector(0,0,2), endpos=pos + Vector(0,0,2), mins=CHICA_HULL_MIN, maxs=CHICA_HULL_MAX, filter={ ply, ent, ent:GetPuppet(), body }, mask=MASK_PLAYERSOLID })
	if tr.StartSolid or tr.Hit then
		ply:PrintMessage(HUD_PRINTCENTER, IsValid(body) and "Тело Чики загорожено" or "Здесь Чике не поместиться")
		ent.tjdBackT = CurTime() + 0.5
		return
	end
	ent.tjdBackT = CurTime() + 2
	local eye = IsValid(body) and Angle(0, body:GetAngles().y, 0) or ply:EyeAngles()
	if IsValid(body) then body:Remove() end
	ply.tjdChicaBody = nil
	timer.Remove("TJOCChicaBody" .. ply:EntIndex())
	local locked = ent.locked
	local ne = pk_pills.apply(ply, ent.formTable.tjdBack)
	ply:SetPos(pos)
	ply:SetEyeAngles(eye)
	if not IsValid(ne) then return end
	ne.locked = locked
	ne:SetNW2Float("tjdStun", CurTime() + WAKE_TIME)
	ne:EmitSound("Team-X/TJOC/JumpscareChica.wav", 105, 85, 1, CHAN_VOICE)
	ne:EmitSound("Team-X/TJOC/PhantasGlitchOutScream.mp3", 95, 120, 0.7, CHAN_STATIC)
	timer.Simple(0, function()
		if IsValid(ne) then ne:PillAnim("wakeup", true) end
	end)
end

-- ОСЛЕПЛЕНИЕ ФОНАРИКОМ (Freddy, Chica, Inner, Phantasmagoric Freddy): игрок светит фонариком в голову ~0.4 с ->
local BLIND_RANGE, BLIND_TIME, BLIND_CD = 700, 3.5, 10
local LEXI_SCREAM = "lexivex/tjoc/freddy_flashscream%d.wav" -- крик из TJOC-аддона GEOZEK/LexiVex, если он подключён

local function BlindScream(ent)
	local own = ent.formTable.tjdBlindSnd 
	if own then
		ent:EmitSound(own, 120, math.random(96,104), 1, CHAN_VOICE)
		return
	end
	if ent.tjdLexi == nil then ent.tjdLexi = file.Exists("sound/" .. string.format(LEXI_SCREAM, 1), "GAME") end
	local snd = ent.tjdLexi and string.format(LEXI_SCREAM, math.random(1,3)) or ent.formTable.tjdScream
	ent:EmitSound(snd, 120, math.random(96,104), 1, CHAN_VOICE)
end

local function Blind(ply, ent)
	ent.tjdLit = 0
	ent.tjdBlindCD = CurTime() + BLIND_TIME + (ent.formTable.tjdBlindCDTime or BLIND_CD)
	ent:SetNW2Float("tjdStun", CurTime() + BLIND_TIME)
	ent.tjdRamp = 0
	ent:PillAnim(ent.formTable.anims.default.blind and "blind" or "special", true)
	BlindScream(ent)
end

local function Lit(ply, ent)
	local head = ply:GetPos() + Vector(0,0,(ent.formTable.camera and ent.formTable.camera.offset.z or 64)*0.85)
	for _, v in ipairs(player.GetAll()) do
		if v ~= ply and v:Alive() and not InPill(v) and (v:FlashlightIsOn() or v.flenb or v:GetNWBool("TFLFl")) then
			local d = head - v:EyePos()
			if d:Length() < BLIND_RANGE and d:GetNormalized():Dot(v:GetAimVector()) > 0.9 then
				local tr = util.TraceLine({ start=v:EyePos(), endpos=head, filter={ v, ply, ent, ent:GetPuppet() }, mask=MASK_SOLID_BRUSHONLY })
				if not tr.Hit then return true end
			end
		end
	end
	return false
end

if SERVER then
	local nextThink = 0
	hook.Add("Think", "TJOC_DemoThink", function()
		local now = CurTime()
		if now < nextThink then return end
		nextThink = now + 0.1
		for _, ply in ipairs(player.GetAll()) do
			local ent = pk_pills.getMappedEnt(ply)
			if IsValid(ent) and ent.formTable and ent.formTable.tjdDemo then
				if ent.formTable.tjdBlind and not ent.tjdBursting and (ent.tjdBlindCD or 0) < now and ply:Alive() then
					ent.tjdLit = Lit(ply, ent) and (ent.tjdLit or 0) + 0.1 or 0
					if ent.tjdLit >= 0.4 then Blind(ply, ent) end
				end
			end
		end
	end)

	hook.Add("Think", "TJOC_DemoSteps", function()
		for _, ply in ipairs(player.GetAll()) do
			local ent = pk_pills.getMappedEnt(ply)
			if IsValid(ent) and ent.formTable and ent.formTable.tjdStep then
				ClearStaleAnim(ent)
				StepThink(ply, ent)
			end
		end
	end)

	-- падение / приземление (formTable.tjdFall, анимации fall / land): в воздухе дольше 0.2 с - Fall,
	-- после долгого полёта (> 0.75 с) или быстрого падения (< -350) - Land. Не мешает лазанию (SurfN / OnCeiling / SurfTime) и noclip.
	-- b35: у всех TJOC; анимации только если они есть у модели (у кекса нет), после приземления 1 с замедления
	hook.Add("Think", "TJOC_CreaFall", function()
		local now = CurTime()
		for _, ply in ipairs(player.GetAll()) do
			local ent = pk_pills.getMappedEnt(ply)
			if IsValid(ent) and ent.formTable and ent.formTable.tjdFall then
				local an = ent.formTable.anims and ent.formTable.anims.default or {}
				local climbing = ent.SurfN or ent.OnCeiling or (ent.SurfTime and now - ent.SurfTime < 0.3)
				if climbing or not ply:Alive() or ply:GetMoveType() ~= MOVETYPE_WALK or ply:WaterLevel() > 1 then
					ent.tjdAirT, ent.tjdFallV = nil, nil
				elseif not ply:IsOnGround() then
					ent.tjdAirT = ent.tjdAirT or now
					ent.tjdFallV = math.min(ent.tjdFallV or 0, ply:GetVelocity().z)
					if an.fall and now - ent.tjdAirT > 0.2 and not ent.anim then
						if ent.PillAnimTick then ent:PillAnimTick("fall") elseif ent.anim ~= "fall" then ent:PillAnim("fall") end
					end
				elseif ent.tjdAirT then
					local air, v = now - ent.tjdAirT, ent.tjdFallV or 0
					ent.tjdAirT, ent.tjdFallV = nil, nil
					if ent.anim == "fall" then ent.anim = nil end
					-- обычный прыжок (~0.65 с, до -200 по z) без приседа, падение с высоты - с ним
					if (air > 0.75 or v < -350) and (not ent.anim or ent.anim == "fall") then
						if an.land then ent:PillAnim("land") end
						SlowMul(ply, "tjocland", 0.4, 1)
						-- грохот: сильнее и дальше слышно чем выше падали; рядом трясёт экран
						local k = math.Clamp((-v - 250) / 450, 0, 1)
						ply:EmitSound("TJOC.Land.Crash", 85 + 10 * k)
						ply:EmitSound("TJOC.Land.Thud", 82 + 10 * k)
						ply:EmitSound("TJOC.Land.Step")
						util.ScreenShake(ply:GetPos(), 3 + 7 * k, 20, 0.5, 350 + 250 * k)
					end
				end
			end
		end
	end)

	-- смертельный рывок (dashKill): пока летит, первый игрок / NPC впереди в 72 юнитах без стены между ними - убит
	-- (скример ставит tfl_jumpscare.lua по смертельному урону от пилла)
	local DASH_HIT = 72
	hook.Add("Think", "TJOC_DemoDash", function()
		local now = CurTime()
		for _, ply in ipairs(player.GetAll()) do
			local ent = pk_pills.getMappedEnt(ply)
			if IsValid(ent) and (ent.tjdDashKill or 0) > now then
				if Stunned(ent) or not ply:Alive() then
					ent.tjdDashKill = nil
				else
					local c = ply:WorldSpaceCenter()
					for _, v in ipairs(Victims(c, DASH_HIT + 40, ply, true)) do
						local to = v:WorldSpaceCenter() - c
						local flat = Vector(to.x, to.y, 0)
						if flat:Length() < DASH_HIT and math.abs(to.z) < 72 and (flat:Length() < 24 or flat:GetNormalized():Dot(ent.tjdDashDir) > 0.3) then
							local tr = util.TraceLine({ start=c, endpos=v:WorldSpaceCenter(), filter={ ply, v, ent }, mask=MASK_SOLID_BRUSHONLY })
							if not tr.Hit then
								ent.tjdDashKill = nil
								ply:SetVelocity(-ply:GetVelocity())
								KillVictim(ply, ent, v)
								break
							end
						end
					end
				end
			end
		end
	end)

	hook.Add("PlayerButtonDown", "TJOC_DemoKeys", function(ply, button)
		local ent = pk_pills.getMappedEnt(ply)
		if not IsValid(ent) or not ent.formTable or not ent.formTable.tjdDemo then return end
		local ab = ent.formTable.tjdAbility
		if ab == "burst" and button == KEY_G then ChicaBurst(ply, ent) end
		if ent.formTable.tjdBack and button == KEY_G then CakeBack(ply, ent) end
	end)

	hook.Add("KeyPress", "TJOC_DemoJumpSnd", function(ply, key)
		if key ~= IN_JUMP then return end
		local ent = pk_pills.getMappedEnt(ply)
		if not IsValid(ent) or not ent.formTable or not ent.formTable.tjdDemo then return end
		if ent.formTable.tjdDashJump or ent.formTable.tjdShakeJump then return end -- ПРОБЕЛ занят способностью (moveMod), звука прыжка нет
		if not ent.formTable.sounds or not ent.formTable.sounds.jump then return end
		if (ent.tjdJumpSndT or 0) > CurTime() or Stunned(ent) then return end
		ent.tjdJumpSndT = CurTime() + 2.5
		ent:PillSound("jump")
	end)
end


if CLIENT then
	-- СВЕТ ИЗ ГЛАЗ от 3 лица: только DynamicLight перед глазами (светящиеся точки в глазах убраны).
	-- light - цвет, eye "L"/"R" - светится один глаз (у Чики в модели только левый, у Inner - правый),
	-- off - центр глаз в осях кости head, если глазных костей нет (Bonnie: компилятор их выкинул; меш eyes_0)
	local LIGHT_RED, LIGHT_WHITE = { 255, 10, 0 }, { 255, 255, 255 }
	local EYE_GLOW = {
		TJOC_IgnitedBonnie={ light=LIGHT_RED, off=Vector(-13.31, 0, 3.87) },
		TJOC_PhantasmagoricFoxy={ light=LIGHT_RED },
		TJOC_PhantasmagoricFreddy={ light=LIGHT_RED },
		TJOC_IgnitedFreddy={ light=LIGHT_WHITE },
		TJOC_IgnitedFoxy={ light=LIGHT_WHITE },
		TJOC_IgnitedChica={ light=LIGHT_WHITE, eye="L" },
		TJOC_InnerFreddy={ light=LIGHT_WHITE, eye="R" },
		-- не tjd_-модели: mdl - кусок пути модели, bone - кость головы, eyes - имена глазных костей
		TJOC_ReignitedCreation={ light=LIGHT_RED, mdl="tj_creation", bone="Bip_Head", off=Vector(-1.6, 5.97, 5.54) },
		TJOC_IgnitedSpringtrap={ light=LIGHT_WHITE, mdl="tj_springtrap", bone="Bip_Head", eyes={ "Bip_Eye_L", "Bip_Eye_R" } },
	}
	local EYE_DZ = { TJOC_PhantasmagoricFoxy=-1.2 }

	local function BonePos(puppet, name)
		local b = puppet:LookupBone(name)
		if not b then return end
		local m = puppet:GetBoneMatrix(b)
		return m and m:GetTranslation()
	end

	hook.Add("PostDrawTranslucentRenderables", "TJOC_EyeGlow", function(depth, sky)
		if depth or sky then return end
		for _, ent in ipairs(ents.FindByClass("pill_ent_costume")) do
			-- GetCloakHidden может не быть (старый pill_ent_costume у клиента/сервера) - как в tfl_pill_fx.lua
			if ent.GetPillForm and EYE_GLOW[ent:GetPillForm()] and not (ent.GetCloakHidden and ent:GetCloakHidden()) then
				local puppet = ent:GetPuppet()
				local user = ent:GetPillUser()
				local hidden = user == LocalPlayer() and not pk_pills.convars.cl_thirdperson:GetBool()
				local cfg = EYE_GLOW[ent:GetPillForm()]
				if IsValid(puppet) and not hidden and not puppet:GetNoDraw() and string.find(puppet:GetModel() or "", cfg.mdl or "tjd_", 1, true) then
					local hb = puppet:LookupBone(cfg.bone or "head")
					local hm = hb and puppet:GetBoneMatrix(hb)
					local c
					if hm then
						local en = cfg.eyes
						local l, r = BonePos(puppet, en and en[1] or "eye_L"), BonePos(puppet, en and en[2] or "eye_R")
						if cfg.eye == "L" then c = l
						elseif cfg.eye == "R" then c = r
						elseif l and r then c = (l + r)*0.5 end
						if not c and cfg.off then
							c = LocalToWorld(cfg.off*puppet:GetModelScale(), angle_zero, hm:GetTranslation(), hm:GetAngles())
						end
					end
					if c then
						local dir = c - hm:GetTranslation()
						dir.z = 0
						dir:Normalize()
						local dz = EYE_DZ[ent:GetPillForm()]
						if dz then c.z = c.z + dz end
						local dl = DynamicLight(ent:EntIndex())
						if dl then
							dl.pos = c + dir*8.5
							dl.r, dl.g, dl.b = cfg.light[1], cfg.light[2], cfg.light[3]
							dl.brightness = 1
							dl.decay = 1000
							dl.size = cfg.eye and 60 or 70
							dl.dietime = CurTime() + 0.1
						end
					end
				end
			end
		end
	end)

	-- ЗВУКИ ОТ 1 ЛИЦА: шаги этих пиллов - события 5004 модели, а они играют только у отрисованной куклы;
	-- от 1 лица кукла скрыта -> владелец сам себе играет те же звуки по фазам анимации (остальные слышат события модели)
	local FP_EVENTS = {
		TJOC_IgnitedSpringtrap={ -- кадры событий / (кадров-1) из tj_springtrap_rework.qc
			Walk={ snd="tx.tjoc.foot1", ph={ 0.5, 0.0 } },
			Run={ snd="tx.tjoc.foot2", ph={ 0.5, 0.0 } },
			Crawl={ snd="tx.tjoc.vent", ph={ 0.5, 0.0 } },
		},
	}
	local fpSeq, fpCyc, fpRaw, fpRawT
	hook.Add("Think", "TJOC_FirstPersonEvents", function()
		local lp = LocalPlayer()
		if not IsValid(lp) or pk_pills.convars.cl_thirdperson:GetBool() then fpSeq = nil return end
		local ent = pk_pills.getMappedEnt and pk_pills.getMappedEnt(lp)
		local tab = IsValid(ent) and ent.GetPillForm and FP_EVENTS[ent:GetPillForm()]
		local puppet = tab and ent:GetPuppet()
		if not IsValid(puppet) then fpSeq = nil return end
		local seq, raw, now = puppet:GetSequence(), puppet:GetCycle(), CurTime()
		if raw ~= fpRaw or seq ~= fpSeq then fpRaw, fpRawT = raw, now end
		local dur = puppet:SequenceDuration(seq)
		local cyc = dur > 0 and (raw + (now - fpRawT)*puppet:GetPlaybackRate()/dur) % 1 or raw
		local lastSeq, last = fpSeq, fpCyc
		fpSeq, fpCyc = seq, cyc
		if lastSeq ~= seq or not last or lp:GetVelocity():Length2D() < 10 then return end
		local adv = (cyc - last) % 1
		if adv <= 0 or adv > 0.45 then return end
		local ev = tab[puppet:GetSequenceName(seq)]
		if not ev then return end
		for _, p in ipairs(ev.ph) do
			if (p - last) % 1 < adv then
				lp:EmitSound(ev.snd)
				return
			end
		end
	end)

	local CURL_FORM = { TJOC_IgnitedBonnie=true, TJOC_PhantasmagoricFoxy=true }
	local CURL_SEQ = { Idle=true, Idle2=true, Walk=true, Run=true, Run2=true, Crouch=true, CrouchWalk=true }
	local CURL = { -- кость, сгиб (град), фаза шевеления
		{ "f_index_01", 28, 0 }, { "f_index_02", 32, 0.4 }, { "f_index_03", -18, 0.8 },
		{ "f_middle_01", 32, 0.7 }, { "f_middle_02", 36, 1.1 }, { "f_middle_03", -20, 1.5 },
		{ "f_pinky_01", 36, 1.4 }, { "f_pinky_02", 40, 1.8 }, { "f_pinky_03", -22, 2.2 },
		{ "thumb_01", -14, 2.6 }, { "thumb_02", -18, 3 },
	}
	local function SetCurl(puppet, k, t)
		local bones = puppet.tjdCurlBones
		if puppet.tjdCurlMdl ~= puppet:GetModel() then bones = nil end
		if not bones then
			puppet.tjdCurlMdl = puppet:GetModel()
			bones = {}
			for _, c in ipairs(CURL) do
				for _, s in ipairs({ "_L", "_R" }) do
					local b = puppet:LookupBone(c[1] .. s)
					if b then bones[#bones + 1] = { b, c[2], c[3] } end
				end
			end
			puppet.tjdCurlBones = bones
		end
		for _, v in ipairs(bones) do
			local a = k*v[2]*(1 + 0.18*math.sin(t*1.7 + v[3])) -- шевеление ±18% от сгиба, в ту же сторону
			puppet:ManipulateBoneAngles(v[1], Angle(a, 0, 0))
		end
	end

	hook.Add("Think", "TJOC_FingerCurl", function()
		local now, dt = CurTime(), FrameTime()
		for _, ent in ipairs(ents.FindByClass("pill_ent_costume")) do
			local puppet = ent.GetPuppet and ent:GetPuppet()
			if IsValid(puppet) and ent.GetPillForm then
				if puppet.tjdCurlMdl and puppet.tjdCurlMdl ~= puppet:GetModel() then
					puppet.tjdCurl, puppet.tjdCurlBones, puppet.tjdCurlMdl = 0, nil, nil
				end
				local on = CURL_FORM[ent:GetPillForm()] and string.find(puppet:GetModel() or "", "tjd_", 1, true)
				local want = on and CURL_SEQ[puppet:GetSequenceName(puppet:GetSequence())] and 1 or 0
				local k = math.Approach(puppet.tjdCurl or 0, want, dt*2.5)
				if k > 0 or (puppet.tjdCurl or 0) > 0 then
					puppet.tjdCurl = k
					SetCurl(puppet, k, now)
				end
				if not on and puppet.tjdCurlBones and k == 0 then puppet.tjdCurlBones = nil end
			end
		end
	end)
end


local FADE, HYST = 0.8, 0.06
local RAMP_SETS = { "rampwalk", nil, "fast" } -- Walk / Run (default) / Run2 для клавиши бега
local IDLE_FADE = 0.45
local REST_SEQ = { Idle=true, Crouch=true }
local CROUCH_SEQ = { Crouch=true, CrouchWalk=true }
local NO_BLEND = {}
local GEST_FADE = 0.25

local function RampFade(ent, puppet, now)
	local f = ent.tjdFade
	if not f then return end
	local k = 1 - (now - f.t0) / (f.dur or FADE)
	if k <= 0 or not puppet:IsValidLayer(f.id) or puppet:GetLayerSequence(f.id) ~= f.seq then
		if puppet:IsValidLayer(f.id) and puppet:GetLayerSequence(f.id) == f.seq then puppet:RemoveLayer(f.id) end
		ent.tjdFade = nil
		return
	end
	if not f.hold then puppet:SetLayerCycle(f.id, puppet:GetCycle()) end
	puppet:SetLayerWeight(f.id, k*k*(3 - 2*k))
end

local function AddFade(ent, puppet, seq, cyc, now, dur, hold)
	if ent.tjdFade and puppet:IsValidLayer(ent.tjdFade.id) then puppet:RemoveLayer(ent.tjdFade.id) end
	ent.tjdFade = nil
	local id = puppet:AddGestureSequence(seq, false)
	if id and id >= 0 then
		puppet:SetLayerPriority(id, 0)
		puppet:SetLayerPlaybackRate(id, 0)
		puppet:SetLayerLooping(id, true)
		puppet:SetLayerBlendIn(id, 0)
		puppet:SetLayerBlendOut(id, 0)
		puppet:SetLayerCycle(id, cyc or 0)
		ent.tjdFade = { id=id, seq=seq, t0=now, dur=dur, hold=hold }
	end
end

local function StunMove(ent, mv)
	if not Stunned(ent) then return false end
	mv:SetForwardSpeed(0)
	mv:SetSideSpeed(0)
	local v = mv:GetVelocity()
	mv:SetVelocity(Vector(0, 0, v.z))
	return true
end

local function RampMove(ply,ent,mv)
	local spd, g = ent.formTable.moveSpeed, ent.formTable.tjdGait
	local stun = StunMove(ent, mv)
	local crouch = ply:Crouching()
	local cf = ent.formTable.tjdCrouchFade
	if cf then
		if crouch ~= ent.tjdCrouchOn then ent.tjdCrouchOn, ent.tjdCrouchT = crouch, CurTime() end
		local k = crouch and math.Clamp((CurTime() - ent.tjdCrouchT - cf*0.6)/(cf*0.6), 0, 1) or 1
		if k < 1 then
			mv:SetForwardSpeed(mv:GetForwardSpeed()*k)
			mv:SetSideSpeed(mv:GetSideSpeed()*k)
		end
	end
	local vel = mv:GetVelocity():Length2D()
	local running = mv:KeyDown(IN_SPEED) and vel > 10 and not crouch and not stun
	local dt = engine.TickInterval()
	if crouch or stun then
		ent.tjdRamp = 0
	else
		ent.tjdRamp = math.Approach(ent.tjdRamp or 0, running and 1 or 0, running and dt/(ent.formTable.tjdRampTime or 3.5) or dt*2)
	end
	if not ent.plyFrozen then
		local fast = crouch and spd.ducked > spd.walk
		local w = fast and spd.ducked or spd.walk
		if ply:GetWalkSpeed() ~= w then
			ply:SetWalkSpeed(w)
			ply:SetCrouchedWalkSpeed(fast and 1 or math.min(spd.ducked/spd.walk, 1))
		end
		ply:SetRunSpeed(fast and w or Lerp(ent.tjdRamp, spd.walk, spd.run))
	end
	if not SERVER then return end
	-- ступень разгона по скорости: 1 = Walk, 2 = Run, 3 = Run2
	local st = ent.tjdStage or 1
	if ent.formTable.tjdNoMid then -- Bonnie / Foxy: без промежуточного Run, сразу Walk -> Run2
		local up = math.sqrt(g.Walk*g.Run2)
		if st ~= 3 and vel > up*(1 + HYST) then st = 3 end
		if st == 3 and vel < up*(1 - HYST) then st = 1 end
	else
		local up1, up2 = math.sqrt(g.Walk*g.Run), math.sqrt(g.Run*g.Run2)
		if st == 1 and vel > up1*(1 + HYST) then st = 2 end
		if st == 2 and vel > up2*(1 + HYST) then st = 3 end
		if st == 3 and vel < up2*(1 - HYST) then st = 2 end
		if st == 2 and vel < up1*(1 - HYST) then st = 1 end
	end
	ent.tjdStage = st
	ent.forceAnimSet = RAMP_SETS[st]

	local puppet = ent:GetPuppet()
	if not IsValid(puppet) then return end
	local now = CurTime()
	local seq = puppet:GetSequence()
	if ent.anim then
		if not ent.tjdGest and not ent.tjdFrom and (ent.tjdSeq or ent.tjdRest) then
			ent.tjdFrom = ent.tjdSeq and { seq=ent.tjdSeq, cyc=ent.tjdPhase } or ent.tjdRest
		end
		local from = ent.tjdFrom
		if from and from.seq ~= seq then
			AddFade(ent, puppet, from.seq, from.cyc, now, GEST_FADE, true)
			ent.tjdFrom = nil
		end
		if not ent.tjdFrom then ent.tjdGest = { seq=seq, cyc=puppet:GetCycle(), t=now } end
		ent.tjdSeq, ent.tjdRest, ent.tjdPhase = nil, nil, nil
		RampFade(ent, puppet, now)
		return
	end
	ent.tjdFrom = nil
	if ent.tjdGest then
		-- жест кончился: его последняя поза гаснет поверх стойки / шага (как только сменится последовательность)
		if ent.tjdGest.seq ~= seq then
			AddFade(ent, puppet, ent.tjdGest.seq, ent.tjdGest.cyc, now, IDLE_FADE, true)
			ent.tjdGest = nil
		elseif now - ent.tjdGest.t > 0.5 then
			ent.tjdGest = nil
		end
	end
	local name = puppet:GetSequenceName(seq)
	local base = g[name]
	local blend = ent.formTable.tjdIdleBlend or NO_BLEND
	local cf, cr = ent.formTable.tjdCrouchFade, CROUCH_SEQ[name] or false
	local cchg = cf and ent.tjdCrName ~= nil and ent.tjdCrName ~= cr
	ent.tjdCrName = cr
	local function Dur(d) return cchg and math.max(cf, d) or d end
	if base and ent.tjdSeq and ent.tjdSeq ~= seq and ent.tjdPhase then
		-- PlayAnim начал новую с кадра 0 -> та же фаза шага; старая - гаснущим слоем
		puppet:SetCycle(ent.tjdPhase)
		ent.animCycle = ent.tjdPhase
		AddFade(ent, puppet, ent.tjdSeq, ent.tjdPhase, now, Dur(FADE), false)
	elseif blend and base and not ent.tjdSeq and ent.tjdRest and ent.tjdRest.seq ~= seq then
		-- стойка -> шаг: шаг с фазы, ближайшей к позе стойки, стойка гаснет замершим слоем
		local st = blend[name]
		if st then
			puppet:SetCycle(st)
			ent.animCycle = st
		end
		AddFade(ent, puppet, ent.tjdRest.seq, ent.tjdRest.cyc, now, Dur(IDLE_FADE), true)
	elseif blend and not base and REST_SEQ[name] and ent.tjdSeq and ent.tjdPhase then
		-- шаг -> стойка: последняя поза шага гаснет
		AddFade(ent, puppet, ent.tjdSeq, ent.tjdPhase, now, Dur(IDLE_FADE), true)
	elseif cchg and not base and REST_SEQ[name] and ent.tjdRest and ent.tjdRest.seq ~= seq then
		-- стойка <-> присед на месте: стоячая поза замершим слоем гаснет за cf
		AddFade(ent, puppet, ent.tjdRest.seq, ent.tjdRest.cyc, now, cf, true)
	end
	ent.tjdRest = (not base and REST_SEQ[name]) and { seq=seq, cyc=puppet:GetCycle() } or nil
	if base and vel > 1 then
		local rate = math.Clamp(vel/base, 0.5, 2)
		ent.tjdRate = (ent.tjdSeq == seq) and math.Approach(ent.tjdRate or rate, rate, dt*2) or rate
		puppet:SetPlaybackRate(ent.tjdRate)
		ent.tflBaseRate = true -- idle / жесты сбросят темп на 1
	end
	RampFade(ent, puppet, now)
	ent.tjdSeq = base and seq or nil
	ent.tjdPhase = base and puppet:GetCycle() or nil
end


function TJOC_HandsThink(wep)
	local ply = wep.Owner
	if not IsValid(ply) then return false end
	local vm = ply:GetViewModel()
	local ent = pk_pills.getMappedEnt(ply)
	local ft = IsValid(ent) and ent.formTable
	local g = ft and ft.tjdGait
	local vel = ply:GetAbsVelocity():Length2D()
	local ok = g and ent.tjdStage and IsValid(vm) and not (wep.HoldAnim > 0 and CurTime() < wep.HoldAnim)
		and ply:GetNWString("f4hands_state", "") == "" and ply:OnGround() and ply:WaterLevel() <= 1
		and wep.PreviousOnGround and not ply:Crouching() and vel > ply:GetWalkSpeed()*0.5
	if not ok then
		if wep.tjdRate and IsValid(vm) then vm:SetPlaybackRate(1) end
		wep.tjdRate = nil
		return false
	end
	wep:SyncLook(vm, ent)
	local run = ent.tjdStage >= 2
	local key = run and wep.run_string or "walk"
	if wep.CurAnim ~= key then
		wep.Weapon:SendWeaponAnim(run and wep.run_act or ACT_WALK)
		wep.CurAnim = key
	end

	local rate = math.Clamp(vel/(run and (ft.tjdNoMid and g.Run2 or g.Run) or g.Walk), 0.6, 1.6)
	wep.tjdRate = math.Approach(wep.tjdRate or rate, rate, FrameTime()*2)
	vm:SetPlaybackRate(wep.tjdRate)
	return true
end


local function StillBodyAngles(ply,ent,angs)
	local eye = ply:EyeAngles().y
	local now = CurTime()
	local dt = math.Clamp(now - (ent.tjdBodyT or now), 0, 0.1)
	ent.tjdBodyT = now
	ent.tjdBodyYaw = ent.tjdBodyYaw or eye
	if ply:GetVelocity():Length2D() > 12 or not ply:IsOnGround() then
		ent.tjdBodyYaw = math.ApproachAngle(ent.tjdBodyYaw, eye, 540*dt)
	end
	return Angle(0, ent.tjdBodyYaw, 0)
end


local CROUCH_NOPITCH = { tjd_foxy=true, tjd_bonnie=true, tjd_innerfreddy=true, tjd_chica=true, tjd_freddy=true }
local aimEnt, aimT
local function CrouchAim(ply, ent)
	if CLIENT then return end
	aimEnt, aimT = ent, CurTime()
	if not ply:Crouching() then return end
	local puppet = ent:GetPuppet()
	if not IsValid(puppet) then return end
	ent.tflAimPitch = math.Approach(ent.tflAimPitch or 0, 0, FrameTime()*360)
	puppet:SetPoseParameter("aim_pitch", ent.tflAimPitch)
end
local CROUCH_AIM = { __index=function(t, k)
	if k ~= "yPose" then return end
	if aimEnt and aimT == CurTime() and IsValid(aimEnt) then
		local ply = aimEnt:GetPillUser()
		if IsValid(ply) and ply:Crouching() then return end
	end
	return "aim_pitch"
end }

local ABIL_KEY = { burst="G", scream="RMB", shake="RMB" } -- буква способности на экране

-- c: name, printName, model, swep, sounds, moveSpeed, camera, range, health, ramp, rampTime, blind, dash, dashKill (рывок убивает), gait,
--    stillBody, step={walk,run,layer}, ability ("burst"/"scream"), scream (крик ослепления),
--    blindSnd (свой звук ослепления вместо крика), blindCD (перезарядка ослепления, иначе BLIND_CD),
--    back (G: обратно в этот пилл - кекс Чики),
local function RegisterDemo(c)
	local g = c.gait
	local t = {
		printName=c.printName,
		model="models/fnafxrework/"..(c.skin or c.model)..".mdl",
		modelScale=c.modelScale or "0.9",
		anims={
			default={
				idle="Idle",
				walk="Walk",
				run="Run",
				crouch=c.ramp and "Crouch" or nil,
				crouch_walk=c.ramp and "CrouchWalk" or nil,
				special="Special",
				scare="Jumpscare",
				blind=(c.blind and c.model ~= "tjd_chica") and "Blind" or nil,
				dash=c.dash and "Dash" or nil,
				burst=c.ability == "burst" and "Burst" or nil,
				wakeup=c.ability == "burst" and "WakeUp" or nil,
				stun=c.ability == "shake" and (c.shakeAnim or "g_foxy_office_shake") or nil, -- оглушение Ignited Foxy
				fall=c.model ~= "tjd_cupcake" and "Fall" or nil, -- b35: падение / приземление (хук TJOC_CreaFall)
				land=c.model ~= "tjd_cupcake" and "Land" or nil,
			},
			fast=c.ramp and { run="Run2" } or nil,
			rampwalk=c.ramp and { run="Walk" } or nil,
		},
		moveMod=function(ply,ent,mv,cmd)
			if c.ramp then RampMove(ply,ent,mv) else StunMove(ent,mv) end
			-- ПРОБЕЛ - способность (рывок c.dashJump / оглушение c.shakeJump), а не прыжок: IN_JUMP снимаем до движения.
			-- Иначе движок прыгает даже с jumpPower 0: снимает с земли (Dash/FoxyShake проверяют IsOnGround())
			-- и шлёт PLAYERANIMEVENT_JUMP -> PillAnim("jump"), что сбивало анимацию оглушения (g_foxy_office_shake)
			if c.dashJump or c.shakeJump then
				local down = mv:KeyDown(IN_JUMP)
				local pressed = down and not ent.tjdJumpDown -- KeyPressed тут не годится: снятый IN_JUMP не попадает в OldButtons
				ent.tjdJumpDown = down
				mv:SetButtons(bit.band(mv:GetButtons(), bit.bnot(IN_JUMP)))
				if SERVER and pressed then
					if c.dashJump then Dash(ply, ent, c.dashKill, mv) elseif not Stunned(ent) then FoxyShake(ply, ent) end
				end
			end
		end,
		overrideAngles=CROUCH_NOPITCH[c.model] and function(ply,ent,angs)
			CrouchAim(ply,ent)
			if c.stillBody then return StillBodyAngles(ply,ent,angs) end
		end or c.stillBody and StillBodyAngles or nil,
		tjdDemo=true,
		tjdFall=true,
		tjdGait=g,
		tjdRampTime=c.rampTime,
		tjdNoMid=c.noMid,
		tjdIdleBlend=c.idleBlend,
		tjdCrouchFade=c.crouchFade,
		tjdBlind=c.blind,
		tjdScream=c.scream or "Team-X/TJOC/PhantasGlitchOutScream.mp3",
		tjdBlindSnd=c.blindSnd,
		tjdBlindCDTime=c.blindCD,
		tjdBack=c.back,
		tjdAbility=c.ability,
		tjdDashJump=c.dashJump,
		tjdShakeJump=c.shakeJump,
		tjdDashKey=c.dashJump and "SPACE" or (c.dash and c.shakeJump) and "RMB" or nil, -- значок рывка на экране
		tjdDashKill=c.dashKill,
		moveSpeed=c.moveSpeed or { walk=g.Walk, run=g.Run2, ducked=g.CrouchWalk },
		muteSteps=true,
		tjdStep={ walk=c.step.walk, run=c.step.run }, 
		stepLayer=c.step.layer,
		sounds=c.sounds,
		type="ply",
		camera=c.camera or { dist=100, offset=Vector(0,0,84) },
		duckOffset=c.ramp and 28 or 0,
		cloak={ max=-1 },
		jumpPower=0,
		health=c.health or 3000,
		movePoseMode="xy",
		aim=setmetatable({
			xPose="aim_yaw",
			yPose=not CROUCH_NOPITCH[c.model] and "aim_pitch" or nil,
			nocrosshair = true
		}, CROUCH_NOPITCH[c.model] and CROUCH_AIM or nil),
		canAim=function(ply,ent)
			return ent.active
		end,
		attack={
			mode="trigger",
			func=function(ply,ent)
				if c.bite then CakeBite(ply,ent,c.range or 150) return end
				KillInCone(ply,ent,c.range or 150)
			end
		},
		attack2={
			mode="trigger",
			func = function(ply,ent)
				if Stunned(ent) then return end
				if c.ability == "scream" then
					CakeScream(ply,ent)
					return
				end
				if c.ability == "shake" and not c.shakeJump then
					FoxyShake(ply,ent)
					return
				end
				if c.dash and not c.dashJump then
					Dash(ply,ent,c.dashKill)
					return
				end
				ent:PillSound("special")
				ent:PillAnim("special",true)
			end
		},
		noragdoll=true, 
		reload=function(ply,ent)
			if !ent.blades then
				ent:PillLoopSound("stare")
			else
				ent:PillLoopStop("stare")
			end
			ent.blades=!ent.blades
		end,
		flashlight=function(ply,ent)
			ent:PillSound("flash")
		end,
		init=function(ply,ent)
			if not SERVER then return end
			Ability(ply, 0)
			if ABIL_KEY[c.ability] then Ability(ply, 2, (c.ability == "shake" and c.shakeJump) and "SPACE" or ABIL_KEY[c.ability], 0) end
			if c.back then Ability(ply, 3, "G", 2) end
			if c.dashJump then Ability(ply, 3, "SPACE", 0) end
			if c.dash and c.shakeJump then Ability(ply, 3, "RMB", 0) end
		end
	}
	if c.swep then
		t.loadout={c.swep}
		t.viewmodel={ weapon=c.swep }
	end
	pk_pills.register(c.name,t)
end

local L = pk_pills.helpers.makeList
local STEP_HEAVY = { walk="TJOC.Step.Heavy", run="TJOC.Run.Heavy" }
local STEP_FOXY = { walk="TJOC.Step.Foxy", run="TJOC.Run.Foxy" }

-- тяжёлые (Freddy, Chica, Inner): долгий разгон, огромная выносливость; Bonnie и Foxy: разгон почти сразу, бег быстрее
RegisterDemo({
	name="TJOC_IgnitedFreddy", printName="Ignited Freddy", model="tjd_freddy", swep="tjoc_hands_freddy", ramp=true, rampTime=6, blind=true,
	blindCD=3, 
	gait={ Walk=108.6, Run=232.8, Run2=292.1, CrouchWalk=25.3 }, 
	step=STEP_HEAVY,
	scream="Team-X/TJOC/PhantasGlitchOutScream.mp3",
	sounds={
		loop_stare="Team-X/TJOC/Theme - Bed Room.wav",
		flash=L("Team-X/TJOC/RoboLaugh#.mp3",3),
		special="Team-X/TJOC/ChicaAlert.wav", 
		gs=L("Team-X/TJOC/Laugh#.mp3",4),
		melee="Team-X/TJOC/Jumpscare.mp3",
	}
})

RegisterDemo({
	name="TJOC_IgnitedBonnie", printName="Ignited Bonnie", model="tjd_bonnie", swep="tjoc_hands_bonnie", ramp=true, rampTime=1.2, noMid=true,
	gait={ Walk=66.7, Run=81.6, Run2=220.2, CrouchWalk=72.0 }, 
	moveSpeed={ walk=74, run=330, ducked=66 },
	idleBlend={ Walk=0.78 }, 
	step={ walk="TJOC.Step.Bonnie", run="TJOC.Run.Bonnie" },
	sounds={
		loop_stare="Team-X/TJOC/Theme - Living Room.wav",
		flash=L("Team-X/TJOC/PhobiaBonnieLaugh#.mp3",3),
		special="Team-X/TJOC/GlitchOut.mp3",
		gs=L("Team-X/TJOC/PhobiaBonnieLaugh#.mp3",3),
		melee="Team-X/TJOC/JumpscareBonnie.mp3",
	}
})

RegisterDemo({
	name="TJOC_IgnitedChica", printName="Ignited Chica", model="tjd_chica", swep="tjoc_hands_chica", ramp=true, rampTime=3, blind=true, ability="burst",
	blindCD=3,
	gait={ Walk=107.6, Run=242.5, Run2=270.9, CrouchWalk=25.4 }, 
	crouchFade=0.6, 
	step=STEP_HEAVY,
	scream="Team-X/TJOC/PhantasGlitchOutScream.mp3",
	sounds={
		loop_stare="Team-X/TJOC/Theme - Basement.wav",
		flash="Team-X/TJOC/ChicaAlert.wav",
		special="Team-X/TJOC/ChicaAlert.wav", 
		gs="Team-X/TJOC/ChicaAlert.wav",
		melee="Team-X/TJOC/JumpscareChica.wav",
	}
})

RegisterDemo({
	name="TJOC_IgnitedFoxy", printName="Ignited Foxy", model="tjd_foxy", swep="tjoc_hands_foxy", ramp=true, rampTime=1.2, dash=true, dashKill=true, noMid=true,
	shakeJump=true, ability="shake", -- ПКМ - рывок, ПРОБЕЛ - оглушение (g_foxy_office_shake)
	gait={ Walk=94.2, Run=500.0, Run2=500.0, CrouchWalk=61.0 },
	moveSpeed={ walk=94, run=500, ducked=55 },
	step=STEP_FOXY,
	sounds={
		loop_stare="Team-X/TJOC/FoxyGrowl.ogg",
		flash=L("Team-X/TJOC/FoxySnarl#.ogg",2),
		special="Team-X/TJOC/FoxyStun.wav",
		dash=L("Team-X/TJOC/FoxySnarl#.ogg",2), -- ПРОБЕЛ: рык на толчке (+ шаги бега на толчке и приземлении)
		shake="Team-X/TJOC/FoxyStun.wav", -- ПРОБЕЛ: начало тряски
		shakehit=L("Team-X/TJOC/FoxySnarl#.ogg",2), -- конец тряски - удар оглушения
		gs=L("Team-X/TJOC/FoxySnarl#.ogg",2),
		melee="Team-X/TJOC/JumpscareFoxy.mp3",
	}
})

RegisterDemo({
	name="TJOC_InnerFreddy", printName="Inner Freddy", model="tjd_innerfreddy", swep="tjoc_hands_innerfreddy", ramp=true, rampTime=6, blind=true,
	gait={ Walk=49.1, Run=250.7, Run2=305.9, CrouchWalk=74.4 },
	moveSpeed={ walk=49.1, run=305.9, ducked=74 },
	step={ walk="TJOC.Step.Inner", run="TJOC.Run.Inner", layer="TJOC.Layer.Inner" },
	scream="Team-X/TJOC/PhantasGlitchOutScream.mp3",
	sounds={
		loop_stare="Team-X/TJOC/Theme - Attic.wav",
		flash=L("Team-X/TJOC/AnimatronicMoan#.ogg",3),
		special="Team-X/TJOC/GFGlitchOut.mp3",
		gs=L("Team-X/TJOC/GFLaugh#.mp3",3),
		melee="Team-X/TJOC/GFJumpscare.mp3",
	}
})

RegisterDemo({
	name="TJOC_IgnitedCupcake", printName="Ignited Cupcake", model="tjd_cupcake", stillBody=true, ability="scream",
	back="TJOC_IgnitedChica",
	moveSpeed={ walk=40, run=300, ducked=40 },
	camera={ dist=60, offset=Vector(0,0,14) },
	range=90,
	bite=true,
	health=500,
	modelScale=1.5,
	step={ walk="TJOC.Step.Cupcake", run="TJOC.Run.Cupcake" },
	sounds={
		loop_stare="Team-X/TJOC/ReversedMusicBox1.mp3",
		flash=L("Team-X/TJOC/Vent#.wav",10),
		gs=L("Team-X/TJOC/ReversedMusicBox#.mp3",4),
		melee="Team-X/TJOC/Jumpscare.mp3",
	}
})


RegisterDemo({
	name="TJOC_PhantasmagoricFreddy", printName="Phantasmagoric Freddy", model="tjd_freddy", skin="tjd_phfreddy", swep="tjoc_hands_phfreddy", ramp=true, rampTime=6, blind=true,
	gait={ Walk=108.6, Run=232.8, Run2=292.1, CrouchWalk=25.3 },
	step=STEP_HEAVY,
	scream="Team-X/TJOC/PhantasGlitchOutScream.mp3",
	sounds={
		loop_stare="Team-X/TJOC/Theme - Base.wav",
		flash="Team-X/TJOC/PhantAlert.mp3",
		special="Team-X/TJOC/PhantStun.mp3",
		jump=L("Team-X/TJOC/PhantGlitchOut#.mp3",4),
		gs=L("Team-X/TJOC/PhantasLaugh#.mp3",3),
		melee="Team-X/TJOC/PhantFreddyJumpscare.mp3",
	}
})

RegisterDemo({
	name="TJOC_PhantasmagoricFoxy", printName="Phantasmagoric Foxy", model="tjd_foxy", skin="tjd_phfoxy", swep="tjoc_hands_phfoxy", ramp=true, rampTime=1.2, dash=true, noMid=true,
	shakeJump=true, ability="shake", -- как у Ignited Foxy: ПКМ - рывок, ПРОБЕЛ - тряска (g_foxy_office_shake), рык на вскидывании головы
	gait={ Walk=94.2, Run=500.0, Run2=500.0, CrouchWalk=61.0 },
	moveSpeed={ walk=94, run=500, ducked=55 },
	step=STEP_FOXY,
	sounds={
		loop_stare="Team-X/TJOC/Theme - Base.wav",
		flash="Team-X/TJOC/PhantAlert.mp3",
		special=L("Team-X/TJOC/PhantGlitchOut#.mp3",4),
		shake="Team-X/TJOC/PhantStun.mp3", -- ПРОБЕЛ: рык в конце тряски
		shakehit=L("Team-X/TJOC/PhantGlitchOut#.mp3",4),
		dash="Team-X/TJOC/PhantasGlitchOutScream.mp3",
		gs=L("Team-X/TJOC/PhantasLaugh#.mp3",3),
		melee="Team-X/TJOC/PhantFoxyJumpscare.mp3",
	}
})

-- Ignited Springtrap: перенесён из fnafpill (IgnitedSpringtrap, pill_reignited_m.lua) БЕЗ способностей -
-- нет Necromantia (ПКМ) и поиска пути (ПРОБЕЛ); остались: убийство (ЛКМ), музыка (R), смех (фонарик).
-- Модель models/fnafxrework/tj_springtrap.mdl (+ vm) - из compile_b26_ignst.bat
pk_pills.register("TJOC_IgnitedSpringtrap",{
	printName="Ignited Springtrap",
	model="models/fnafxrework/tj_springtrap.mdl",
	modelScale="1",
	loadout={"tjoc_hands_springtrap"},
	viewmodel={ weapon="tjoc_hands_springtrap" },
	anims={
		default={
			idle="Idle",
			walk="Walk",
			run="Run",
			crouch="Crawl_Idle",
			crouch_walk="Crawl",
			scare="Jumpscare",
			laugh="Laugh", -- b35: ПКМ
			fall="Fall", -- b35: падение / приземление (хук TJOC_CreaFall)
			land="Land",
		}
	},
	tjdFall=true,
	moveSpeed={ walk=27, run=100, ducked=25 }, -- ползание x2.5 (анимация Crawl в модели тоже ускорена: fps 60)
	sounds={
		loop_move="Team-X/TJOC/SpringtrapBreathing.wav",
		loop_stare="Team-X/TJOC/Theme - Halloween.wav",
		flash=L("Team-X/TJOC/Laugh#.mp3",4),
		melee="Team-X/TJOC/JumpscareSpringtrap.wav",
		step="none",
	},
	type="ply",
	camera={ dist=100, offset=Vector(0,0,84) },
	duckOffset=60,
	muteSteps=true,
	cloak={ max=-1 },
	jumpPower=0,
	health=3000,
	movePoseMode="xy",
	aim={
		xPose="aim_yaw",
		yPose="aim_pitch",
		nocrosshair=true
	},
	canAim=function(ply,ent)
		return ent.active
	end,
	attack={
		mode="trigger",
		func=function(ply,ent)
			KillInCone(ply,ent,150)
		end
	},
	-- b35: ПКМ - смех от 3 лица (последовательность Laugh) + звук смеха
	attack2={
		mode="trigger",
		func=function(ply,ent)
			if ent.anim then return end
			ent:PillSound("flash")
			ent:PillAnim("laugh",true)
		end
	},
	noragdoll=true,
	reload=function(ply,ent)
		if !ent.blades then
			ent:PillLoopSound("stare")
		else
			ent:PillLoopStop("stare")
		end
		ent.blades=!ent.blades
	end,
	flashlight=function(ply,ent)
		ent:PillSound("flash")
	end,
	init=function(ply,ent)
		if SERVER then Ability(ply, 0) end -- способностей нет: только убрать значки прошлого пилла
	end
})

-- Reignited Creation: 3 ноги, 4 руки. Модель models/fnafxrework/tj_creation.mdl (+ vm) - из compile_b30_creation.bat
-- (анимации процедурные: tools/_b30_creation_build.py). Шаги - события модели (tx.tjoc.foot1/foot2/vent), без способностей.
pk_pills.register("TJOC_ReignitedCreation",{
	printName="Reignited Creation",
	model="models/fnafxrework/tj_creation.mdl",
	modelScale="1.05",
	loadout={"tjoc_hands_creation"},
	viewmodel={ weapon="tjoc_hands_creation" },
	anims={
		default={
			idle="Idle",
			walk="Walk",
			run="Run",
			crouch="Crawl_Idle",
			crouch_walk="Crawl",
			scare="Jumpscare",
			-- лазание по стенам / потолку (ПКМ, fnaf_surface_climb.lua)
			climb="WallClimb",
			walldown="WallDown",
			wallleft="WallLeft",
			wallright="WallRight",
			wallhold="WallHold",
			wallmantle="WallMantle",
			ceiling="CeilingHang",
			ceilingcrawl="CeilingCrawl",
			-- падение / приземление (хук TJOC_CreaFall)
			fall="Fall",
			land="Land",
		}
	},
	tjdFall=true,
	-- звуки лазания (tjoc_surface_climb.lua): шаг на каждый перехват, скрежет вентиляции через раз
	climbSounds={ step="TJOC.Climb.Step", vent="TJOC.Climb.Vent", interval=0.34, ventEvery=2 },
	mantleWindup=0.2, -- b35: на уступ - сперва прижаться / сгорбиться (WallMantle кадры 0-6), потом рывок
	moveSpeed={ walk=45, run=420, ducked=45 }, -- шаг анимаций подогнан под эти скорости
	sounds={
		loop_stare="Team-X/TJOC/Theme - Base.wav",
		flash=L("Team-X/TJOC/CreationGrowl#.mp3",3), -- b36: на F случайный из 3 рыков
		melee="Team-X/TJOC/Jumpscare.mp3",
		step="none",
	},
	attack2={
		mode="tick",
		func=function(ply,ent)
			-- своя копия (lua/autorun/tjoc_surface_climb.lua): работает и без fnafpill_base
			if TJOC_SurfaceTick then TJOC_SurfaceTick(ply,ent) end
		end
	},
	type="ply",
	camera={ dist=110, offset=Vector(0,0,96) },
	duckOffset=60,
	muteSteps=true,
	-- шаги как у Inner Freddy (StepThink по STEP_PHASES.tj_creation; событий 5004 в Walk/Run/Crawl больше нет)
	tjdStep={ walk="TJOC.Step.Inner", run="TJOC.Run.Inner" },
	stepLayer="TJOC.Layer.Inner",
	cloak={ max=-1 },
	jumpPower=0,
	health=3000,
	movePoseMode="xy",
	aim={
		xPose="aim_yaw",
		yPose="aim_pitch",
		nocrosshair=true
	},
	canAim=function(ply,ent)
		return ent.active
	end,
	attack={
		mode="trigger",
		func=function(ply,ent)
			KillInCone(ply,ent,150)
		end
	},
	noragdoll=true,
	reload=function(ply,ent)
		if !ent.blades then
			ent:PillLoopSound("stare")
		else
			ent:PillLoopStop("stare")
		end
		ent.blades=!ent.blades
	end,
	flashlight=function(ply,ent)
		ent:PillSound("flash")
	end,
	init=function(ply,ent)
		if SERVER then Ability(ply, 0) end
	end
})
