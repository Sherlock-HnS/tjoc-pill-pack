-- TJOC Pills: ползание по стенам и потолку (Reignited Creation - ПКМ), своя копия fnafpill_base/fnaf_surface_climb.lua,
-- чтобы работало без fnafpill_base. Своё имя функции (TJOC_SurfaceTick) и хуков - с копией fnafpill не конфликтует.
-- Вызывать каждый тик, пока зажата кнопка.
-- Стена: тело прилипает и разворачивается к стене; W вверх (вниз, если смотришь сильно вниз), S вниз, A/D вбок,
-- у края стены - перелезание наверх, пробел - отскок от стены. Вверху потолок - переползает на него.
-- Потолок: WASD относительно взгляда, пробел - спрыгнуть. Кнопку отпустили - падает.
-- Анимации пилла (anims.default): climb, walldown, wallleft, wallright, wallhold, wallmantle, ceiling, ceilingcrawl
-- (каких нет - берётся замена); руки от 1 лица (tjoc_hands_base) берут состояние из NW-строки f4hands_state.
AddCSLuaFile()

-- ForceAngles без fnafpill: у pill_puppet из обычного Pill Pack нет SetForceAngles/SetUseForceAngles,
-- поэтому угол тела кладём в NW (tjocFA / tjocFAng / tflPupOff) и применяем после Think костюма
-- (обёртка Think у конкретного pill_ent_costume - базовый Think каждый тик ставит углы по камере).
local function FAWrap(cost)
	if cost.TJOCFAWrapped then return end
	cost.TJOCFAWrapped = true
	local orig = cost.Think
	cost.Think = function(self, ...)
		local r = orig and orig(self, ...)
		local pup = self.GetPuppet and self:GetPuppet()
		local ply = self.GetPillUser and self:GetPillUser()
		if not IsValid(pup) or not IsValid(ply) or pup.SetForceAngles then return r end
		if pup:GetNWBool("tjocFA", false) then
			local a = pup:GetNWAngle("tjocFAng", angle_zero)
			local p = ply:GetPos() + pup:GetNWVector("tflPupOff", vector_origin)
			if SERVER then
				pup:SetAngles(a)
				pup:SetPos(p)
			else
				pup:SetRenderAngles(a)
				pup:SetRenderOrigin(p)
			end
			self.TJOCFAOn = true
		elseif self.TJOCFAOn then
			-- отпустили: тело сразу по камере, а не стоит боком до первого шага
			self.TJOCFAOn = nil
			local a = Angle(0, ply:EyeAngles().y, 0)
			if SERVER then pup:SetAngles(a) else pup:SetRenderAngles(a) end
		end
		return r
	end
end

if CLIENT then
	-- на клиенте свой экземпляр костюма: оборачиваем, как только у его puppet включили tjocFA
	hook.Add("Think", "TJOC_ForceAnglesCl", function()
		for _, cost in ipairs(pk_pills.getCostumes and pk_pills.getCostumes() or ents.FindByClass("pill_ent_costume")) do
			if not cost.TJOCFAWrapped then
				local pup = cost.GetPuppet and cost:GetPuppet()
				if IsValid(pup) and not pup.SetForceAngles and pup:GetNWBool("tjocFA", false) then FAWrap(cost) end
			end
		end
	end)
	return
end

local SPEED_UP, SPEED_DOWN, SPEED_SIDE, SPEED_CEIL = 125, 150, 95, 85
local PROBE = 26 -- насколько дальше края хитбокса ищем стену

-- первая анимация из списка, которая есть у пилла
local function Anim(ent, ...)
	local anims = ent.formTable and ent.formTable.anims and ent.formTable.anims.default or {}
	for _, n in ipairs({...}) do
		if anims[n] then
			-- PillAnimTick есть в pk_pills из fnafpill; в другом Pill Pack - обычный PillAnim
			if ent.PillAnimTick then ent:PillAnimTick(n) elseif ent.anim ~= n then ent:PillAnim(n) end
			return
		end
	end
end

-- flipZ: модель вверх ногами, ступни на высоте flipZ над игроком (потолок у пиллов с ceilingFlip)
local function Face(ent, yaw, flipZ)
	local pup = ent:GetPuppet()
	if not IsValid(pup) then return end
	if not pup.SetForceAngles then
		-- обычный Pill Pack: своя замена через NW (FAWrap выше)
		FAWrap(ent)
		if yaw then
			pup:SetNWAngle("tjocFAng", Angle(0, yaw, flipZ and 180 or 0))
			if not pup:GetNWBool("tjocFA", false) then pup:SetNWBool("tjocFA", true) end
		elseif pup:GetNWBool("tjocFA", false) then
			pup:SetNWBool("tjocFA", false)
		end
	elseif yaw then
		pup:SetForceAngles(Angle(0, yaw, flipZ and 180 or 0))
		pup:SetUseForceAngles(true)
	elseif pup:GetUseForceAngles() then
		pup:SetUseForceAngles(false)
	end
	local off = flipZ and Vector(0, 0, flipZ) or vector_origin
	if pup:GetNWVector("tflPupOff", vector_origin) ~= off then pup:SetNWVector("tflPupOff", off) end
end

-- звуки лазания (formTable.climbSounds = { step=, vent=, interval=, ventEvery= }): шаг на каждый перехват
-- (пока ползём), скрежет вентиляции через ventEvery шагов; first - сразу при зацепе
local function ClimbSound(ply, ent, moving, first)
	local cs = ent.formTable and ent.formTable.climbSounds
	if not cs then return end
	local now = CurTime()
	if first then
		if cs.step then ply:EmitSound(cs.step) end
		ent.SurfSndT, ent.SurfSndN = now + (cs.interval or 0.35), 0
		return
	end
	if not moving or now < (ent.SurfSndT or 0) then return end
	ent.SurfSndT = now + (cs.interval or 0.35) * math.Rand(0.9, 1.1)
	ent.SurfSndN = (ent.SurfSndN or 0) + 1
	if cs.step then ply:EmitSound(cs.step) end
	if cs.vent and ent.SurfSndN % (cs.ventEvery or 2) == 0 then ply:EmitSound(cs.vent) end
end

-- отцепились: обычные анимации и поворот тела
local function Release(ply, ent)
	if IsValid(ent) then
		ent.SurfN = nil
		ent.OnCeiling = false
		ent.SurfMantle = nil
		ent.SurfCeilYaw = nil
		Face(ent, nil)
	end
	if IsValid(ply) then ply:SetNWString("f4hands_state", "") end
end

local function SetState(ply, ent, st)
	ent.SurfTime = CurTime()
	if ply:GetNWString("f4hands_state", "") ~= st then ply:SetNWString("f4hands_state", st) end
	if ent.TJOCSurfHook then return end
	local name = "TJOCSurf" .. ent:EntIndex()
	ent.TJOCSurfHook = name
	-- кнопку отпустили (тики больше не идут), умер или пилл сняли
	hook.Add("Think", name, function()
		if IsValid(ent) and IsValid(ply) and ply:Alive() and CurTime() - (ent.SurfTime or 0) < 0.2 then return end
		Release(ply, ent)
		if IsValid(ent) then ent.TJOCSurfHook = nil end
		hook.Remove("Think", name)
	end)
end

local function Input(ply)
	local f = (ply:KeyDown(IN_FORWARD) and 1 or 0) - (ply:KeyDown(IN_BACK) and 1 or 0)
	local r = (ply:KeyDown(IN_MOVERIGHT) and 1 or 0) - (ply:KeyDown(IN_MOVELEFT) and 1 or 0)
	return f, r
end

local function Ceiling(ply, ent, pos, h, filter)
	local tr = util.TraceHull({start = pos + Vector(0, 0, h - 4), endpos = pos + Vector(0, 0, h + 22), filter = filter,
		mins = Vector(-6, -6, -2), maxs = Vector(6, 6, 2), mask = MASK_PLAYERSOLID})
	return tr.Hit and tr.HitNormal.z < -0.6, tr
end

function TJOC_SurfaceTick(ply, ent)
	if not IsValid(ply) or not IsValid(ent) then return end
	local now = CurTime()
	local jump = ply:KeyDown(IN_JUMP)
	local jumpPressed = jump and not ent.SurfJumpHeld
	ent.SurfJumpHeld = jump

	-- после перелезания / отскока даём долететь, не цепляясь сразу снова
	if (ent.SurfCool or 0) > now then
		if ent.SurfMantle then SetState(ply, ent, "mantle") end
		if ent.SurfMantleGo then ply:SetLocalVelocity(vector_origin) end -- b35: замах - прижат к стене
		return
	end
	if ent.SurfMantle then Release(ply, ent) end

	local pos = ply:GetPos()
	local maxs = ply:OBBMaxs()
	local h, r = maxs.z, maxs.x
	local filter = {ply, ent, ent:GetPuppet()}
	local onGround = ply:IsOnGround()
	local f, side = Input(ply)

	-- стену ищем по нормали той, на которой висим, иначе - по горизонтальному взгляду
	local fwd
	if ent.SurfN then
		fwd = -ent.SurfN
	else
		fwd = ply:GetAimVector()
		fwd.z = 0
		fwd:Normalize()
	end
	local function probe(z)
		local s = pos + Vector(0, 0, z)
		return util.TraceHull({start = s, endpos = s + fwd * (r + PROBE), filter = filter,
			mins = Vector(-4, -4, -4), maxs = Vector(4, 4, 4), mask = MASK_PLAYERSOLID})
	end
	local body = probe(h * 0.5)
	local wall = body.Hit and math.abs(body.HitNormal.z) < 0.6
	local ceil, ceilTr = Ceiling(ply, ent, pos, h, filter)

	-------------------------------------------------- потолок
	if ceil and (ent.OnCeiling or ent.SurfN or (not onGround and ply:GetVelocity().z > -50)) then
		if jumpPressed then
			Release(ply, ent)
			ent.SurfCool = now + 0.4
			return
		end
		if not ent.OnCeiling then ClimbSound(ply, ent, false, true) end
		ent.OnCeiling = true
		ent.SurfN = nil
		local yaw = Angle(0, ply:EyeAngles().y, 0)
		local mv = yaw:Forward() * f + yaw:Right() * side
		if mv:LengthSqr() > 0 then mv:Normalize() end
		-- тело не крутится за камерой: держит свой угол, ползя - плавно доворачивает по направлению движения
		if not ent.SurfCeilYaw then
			local pup = ent:GetPuppet()
			ent.SurfCeilYaw = IsValid(pup) and pup:GetAngles().y or yaw.y
		end
		if mv:LengthSqr() > 0 then
			ent.SurfCeilYaw = math.ApproachAngle(ent.SurfCeilYaw, mv:Angle().y, 240 * engine.TickInterval())
		end
		-- своей анимации потолка нет (formTable.ceilingFlip): переворачиваем модель, ceiling/ceilingcrawl = idle/walk
		if ent.formTable and ent.formTable.ceilingFlip then
			Face(ent, ent.SurfCeilYaw, ceilTr.HitPos.z - pos.z)
		else
			Face(ent, ent.SurfCeilYaw)
		end
		ClimbSound(ply, ent, f ~= 0 or side ~= 0)
		ply:SetLocalVelocity(mv * SPEED_CEIL + Vector(0, 0, 40))
		if f ~= 0 or side ~= 0 then
			Anim(ent, "ceilingcrawl", "ceiling")
			SetState(ply, ent, "ceilingcrawl")
		else
			Anim(ent, "ceiling")
			SetState(ply, ent, "ceiling")
		end
		return
	end

	-------------------------------------------------- стена
	-- с земли цепляемся, только когда идём в стену
	if wall and (ent.SurfN or not onGround or f > 0) then
		local n = Vector(body.HitNormal.x, body.HitNormal.y, 0)
		n:Normalize()
		if not ent.SurfN then ClimbSound(ply, ent, false, true) end
		ent.SurfN = n
		ent.OnCeiling = false
		ent.SurfCeilYaw = nil
		Face(ent, (-n):Angle().y)

		if jumpPressed then
			-- отскок от стены
			Release(ply, ent)
			ply:SetLocalVelocity(n * 260 + Vector(0, 0, 220))
			ent.SurfCool = now + 0.35
			return
		end

		-- W при взгляде сильно вниз - спуск
		local vert = f
		if f > 0 and ply:EyeAngles().p > 50 then vert = -1 end
		if onGround and vert < 0 then
			Release(ply, ent)
			return
		end

		-- перелезание: на уровне головы стены уже нет, а сверху есть на что встать
		if vert > 0 and not probe(h * 0.95).Hit then
			local top = pos + Vector(0, 0, h + 16) + fwd * (r + 18)
			local ledge = util.TraceHull({start = top, endpos = top - Vector(0, 0, h * 0.75), filter = filter,
				mins = Vector(-r * 0.7, -r * 0.7, 0), maxs = Vector(r * 0.7, r * 0.7, 4), mask = MASK_PLAYERSOLID})
			if ledge.Hit and not ledge.StartSolid and ledge.HitNormal.z > 0.7 then
				local need = math.max(ledge.HitPos.z - pos.z + 10, 8)
				local g = GetConVar("sv_gravity"):GetFloat()
				local vel = Vector(0, 0, math.sqrt(2 * g * need)) + fwd * 150
				-- b35: formTable.mantleWindup - сначала прижаться и сгорбиться (анимация), рывок через столько секунд
				local wu = ent.formTable and ent.formTable.mantleWindup or 0
				if wu > 0 then
					ply:SetLocalVelocity(vector_origin)
					ent.SurfMantleGo = true
					timer.Simple(wu, function()
						if not IsValid(ent) or not ent.SurfMantleGo then return end
						ent.SurfMantleGo = nil
						if IsValid(ply) and ply:Alive() and pk_pills.getMappedEnt(ply) == ent then ply:SetLocalVelocity(vel) end
					end)
				else
					ply:SetLocalVelocity(vel)
				end
				ent:PillAnim("wallmantle")
				ClimbSound(ply, ent, false, true)
				local cs = ent.formTable and ent.formTable.climbSounds
				if cs and cs.vent then ply:EmitSound(cs.vent) end
				ent.SurfMantle = true
				ent.SurfCool = now + wu + 0.55
				SetState(ply, ent, "mantle")
				return
			end
		end

		-- пружина держит на постоянном расстоянии от стены
		local dist = body.Fraction * (r + PROBE) + 4
		local pull = math.Clamp((dist - (r + 4)) * 8, -80, 120)
		local right = fwd:Cross(Vector(0, 0, 1))
		local vel = fwd * pull
		if vert > 0 then
			-- движок не отрывает игрока от земли, пока скорость вверх < 140: с земли отрываем явно
			if onGround then
				ply:SetGroundEntity(NULL)
				vel = vel + Vector(0, 0, 180)
			else
				vel = vel + Vector(0, 0, SPEED_UP)
			end
		elseif vert < 0 then
			vel = vel + Vector(0, 0, -SPEED_DOWN)
		else
			vel = vel + Vector(0, 0, 6) -- компенсируем гравитацию тика
		end
		if side ~= 0 then vel = vel + right * side * SPEED_SIDE end
		ply:SetLocalVelocity(vel)
		ClimbSound(ply, ent, vert ~= 0 or side ~= 0)

		if vert > 0 then
			Anim(ent, "climb")
			SetState(ply, ent, "wall")
		elseif vert < 0 then
			Anim(ent, "walldown", "climb")
			SetState(ply, ent, "walldown")
		elseif side ~= 0 then
			if side > 0 then Anim(ent, "wallright", "climb") else Anim(ent, "wallleft", "climb") end
			SetState(ply, ent, "wallside")
		else
			Anim(ent, "wallhold")
			SetState(ply, ent, "wallhold")
		end
		return
	end

	-------------------------------------------------- ничего нет (обогнули угол / слезли)
	if ent.SurfN or ent.OnCeiling then Release(ply, ent) end
end
