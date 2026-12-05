-- =====================================================================
--  Худ аниматроника от первого лица для пиллов TJOC (по образцу cl_sbn_hud.lua из fnafpill_springbonnie).
--  Конвары (клиент): tjoc_hud 0/1, tjoc_hud_lang auto/ru/en (auto - по gmod_language).
--  Phantasmagoric / Inner Freddy - режим со сбоями (как Withered у Spring Bonnie).
-- =====================================================================
if SERVER then return end

local cvOn = CreateClientConVar("tjoc_hud", "1", true, false, "TJOC Pills: first person animatronic HUD")
local cvLang = CreateClientConVar("tjoc_hud_lang", "auto", true, false, "TJOC Pills: HUD language (auto / ru / en)")

-- ===== локализация =====
local LANG = {
	ru = {
		mode1 = "РЕЖИМ", mode2 = "ОХОТЫ",
		origin = "ПРОИСХОЖДЕНИЕ", originV = "Fazbear's Fright [ПЕПЕЛ]",
		series = "СЕРИЯ", serial = "СЕРИЙНЫЙ №", core = "ТЕМП. ЯДРА",
		state = "СОСТОЯНИЕ", stateOn = "ОБГОРЕЛ / АКТИВЕН", stateOff = "ИСКАЖЁН",
		st1 = "A.I.// IGNITED CORE", st2 = "ПЛАМЯ ВНУТРИ: НЕ УГАСЛО", st3 = "ЦЕЛЬ: СОЗДАТЕЛЬ",
		st1Off = "A.I.// СИГНАЛ ИСКАЖЁН", st2Off = "РЕАЛЬНОСТЬ: НЕСТАБИЛЬНА", st3Off = "ЦЕЛЬ: С0ЗД4ТЕЛЬ",
		hull = "ЦЕЛОСТНОСТЬ ОСТОВА", hullOff = "ЦЕЛОСТНОСТЬ ОСТОВА",
		boot = "ЯДРО IGNITED // ПОВТОРНЫЙ ЗАПУСК", bootOff = "PHANTASM // СИГНАЛ ИЗ ПЕПЛА",
		b1 = "ОБГОРЕВШИЙ ЭНДОСКЕЛЕТ", b2 = "ОПЛАВЛЕННЫЕ СЕРВОПРИВОДЫ", b3 = "ВЫЖЖЕННАЯ ОПТИКА",
		b4 = "ПАМЯТЬ: ПОЖАР", b4v = "ВОССТАНОВЛЕНА", target = "> ЦЕЛЬ: НАЙТИ СОЗДАТЕЛЯ",
	},
	en = {
		mode1 = "HUNT", mode2 = "MODE",
		origin = "ORIGIN", originV = "Fazbear's Fright [ASHES]",
		series = "SERIES", serial = "SERIAL #", core = "CORE TEMP",
		state = "CONDITION", stateOn = "SCORCHED / ACTIVE", stateOff = "DISTORTED",
		st1 = "A.I.// IGNITED CORE", st2 = "FIRE WITHIN: STILL BURNING", st3 = "TARGET: THE CREATOR",
		st1Off = "A.I.// SIGNAL DISTORTED", st2Off = "REALITY: UNSTABLE", st3Off = "TARGET: THE CR34T0R",
		hull = "FRAME INTEGRITY", hullOff = "FRAME INTEGRITY",
		boot = "IGNITED CORE // RE-ACTIVATION", bootOff = "PHANTASM // SIGNAL FROM THE ASHES",
		b1 = "SCORCHED ENDOSKELETON", b2 = "MELTED SERVOS", b3 = "BURNED OPTICS",
		b4 = "MEMORY: THE FIRE", b4v = "RESTORED", target = "> TARGET: FIND THE CREATOR",
	},
}

local function Lang()
	local v = string.lower(cvLang:GetString())
	if LANG[v] then return v end
	local g = GetConVar("gmod_language")
	return (g and g:GetString() == "ru") and "ru" or "en"
end

local function T(key)
	return LANG[Lang()][key] or LANG.en[key] or key
end

-- первые n символов utf8-строки (кириллица - 2 байта на символ)
local function USub(s, n)
	if n <= 0 then return "" end
	local o = utf8.offset(s, n + 1)
	return o and string.sub(s, 1, o - 1) or s
end

surface.CreateFont("TJOCHUD_Mono", { font = "Consolas", size = math.max(14, math.floor(ScrH() / 62)), weight = 700, antialias = true })
surface.CreateFont("TJOCHUD_MonoS", { font = "Consolas", size = math.max(12, math.floor(ScrH() / 80)), weight = 600, antialias = true })
surface.CreateFont("TJOCHUD_Boot", { font = "Consolas", size = math.max(20, math.floor(ScrH() / 34)), weight = 800, antialias = true })

local ACCENT = Color(220, 25, 35)

local function IsTJOC(name)
	return isstring(name) and string.StartWith(name, "TJOC_")
end

local function Ent(lp)
	if not (pk_pills and pk_pills.getMappedEnt) then return end
	local ent = pk_pills.getMappedEnt(lp)
	if IsValid(ent) then return ent end
end

-- игрок в пилле этого аддона (вид любой)
local function InTJOC()
	if not cvOn:GetBool() then return false end
	-- худ базы уже рисуется для всех пиллов
	if TFLAO or TFL_DrawAnimHP then return false end
	local lp = LocalPlayer()
	if not IsValid(lp) or not lp:Alive() then return false end
	local ent = Ent(lp)
	return ent and ent.formTable and IsTJOC(ent.formTable.name) or false
end

-- то же, но только от первого лица
local cvTP
local function Active()
	if not InTJOC() then return false end
	local lp = LocalPlayer()
	cvTP = (pk_pills.convars and pk_pills.convars.cl_thirdperson) or cvTP
	if cvTP and cvTP:GetBool() then return false end
	if lp:ShouldDrawLocalPlayer() then return false end
	local ve = lp:GetViewEntity()
	if IsValid(ve) and ve ~= lp then return false end
	return true
end

-- ===== состояние =====
local st = {
	prox = 0, proxSm = 0, nextProx = 0, hurt = 0,
	wasActive = false, bootT = -100, startT = CurTime(), formName = "", accent = ACCENT,
}
local lastUpd = 0

local CORR = { "#", "%", "?", "/", "_", "0", "1", "X", "@", "$" }
local function Corrupt(text, k)
	local out = {}
	for _, ch in utf8.codes(text) do
		local c = utf8.char(ch)
		if c ~= " " and math.random() < k then c = CORR[math.random(#CORR)] end
		out[#out + 1] = c
	end
	return table.concat(out)
end

local function UpdateState(lp)
	local now = CurTime()
	if lastUpd == FrameNumber() then return end
	lastUpd = FrameNumber()
	local ft = FrameTime()

	if now >= st.nextProx then
		st.nextProx = now + 0.2
		local best
		local pos = lp:GetPos()
		for _, p in ipairs(player.GetAll()) do
			if p ~= lp and p:Alive() and not IsValid(pk_pills.getMappedEnt(p)) then
				local d = pos:DistToSqr(p:GetPos())
				if not best or d < best then best = d end
			end
		end
		st.prox = best and math.Clamp(1 - math.sqrt(best) / 1100, 0, 1) or 0
	end
	st.proxSm = Lerp(ft * 4, st.proxSm, st.prox)

	local hp = lp:Health()
	if st.lastHP and hp < st.lastHP then
		st.hurt = math.min(1, st.hurt + math.Clamp((st.lastHP - hp) / 40, 0.35, 1))
	end
	st.lastHP = hp
	st.hurt = math.max(0, st.hurt - ft * 1.6)

	-- виздеред: короткие сбои, текст местами ломается
	if st.mode == "withered" then
		if now >= (st.wdBurstT or 0) then
			st.wdBurstT = now + math.Rand(1.2, 4)
			st.wdBurstEnd = now + math.Rand(0.12, 0.45)
		end
		if now >= (st.corrT or 0) then
			st.corrT = now + math.Rand(0.1, 0.3)
			local k = (now < (st.wdBurstEnd or 0) and 0.18 or 0.025) + st.hurt * 0.2
			st.formName = Corrupt(st.baseName or "", k)
			st.passport = {}
			for i, l in ipairs(st.basePassport or {}) do st.passport[i] = { l[1], Corrupt(l[2], k) } end
			st.statusLines = {}
			for i, l in ipairs(st.baseStatus or {}) do st.statusLines[i] = Corrupt(l, k * 1.4) end
		end
	end
end

local function Booting(now) return now - st.bootT < 1.6 end

local function Series(low)
	if string.find(low, "phantasmagoric", 1, true) then return "Phantasmagoric", "PHM" end
	if string.find(low, "inner", 1, true) then return "Inner", "INR" end
	return "Ignited", "IGN"
end

local function BuildPassport(name, off)
	local low = string.lower(name)
	local series, pref = Series(low)
	local crc = tonumber(util.CRC(name)) or 0
	local serial = string.format("%s-%04d-%s", pref, crc % 10000, string.upper(string.sub(util.CRC(name .. "s"), 1, 4)))
	return {
		{ T("origin"), T("originV") },
		{ T("series"), series },
		{ T("serial"), serial },
		{ T("core"), off and "???°C" or (600 + crc % 400) .. "°C" },
		{ T("state"), off and T("stateOff") or T("stateOn") },
	}
end

-- все надписи худа на текущем языке
local function BuildTexts(fname)
	local off = st.mode == "withered"
	st.lang = Lang()
	st.passport = BuildPassport(fname, off)
	if off then
		st.statusLines = { T("st1Off"), T("st2Off"), T("st3Off") }
		st.hullLabel = T("hullOff")
	else
		st.statusLines = { T("st1"), T("st2"), T("st3") }
		st.hullLabel = T("hull")
	end
	st.baseName, st.basePassport, st.baseStatus = st.formName, st.passport, st.statusLines
end

-- вход в худ (новый пилл / вернулся вид от первого лица): заставка, имя, паспорт
local function CheckActive()
	local active = Active()
	if active then
		local now = CurTime()
		local lp = LocalPlayer()
		local ft = Ent(lp).formTable
		local fname = ft.name
		if not st.wasActive or st.formId ~= fname then
			st.bootT, st.startT, st.formId = now, now, fname
			st.formName = string.upper(ft.printName or fname)
			local low = string.lower(fname)
			-- Phantasmagoric и Inner Freddy - сбоящий интерфейс
			local off = string.find(low, "phantasmagoric", 1, true) ~= nil or string.find(low, "inner", 1, true) ~= nil
			st.mode = off and "withered" or "anim"
			BuildTexts(fname)
			st.lastHP = lp:Health()
			st.peakHP = lp:Health()
		elseif st.lang ~= Lang() then
			-- язык сменили на лету - только перестроить надписи
			BuildTexts(fname)
		end
	end
	st.wasActive = active
	return active
end

-- ===== рисование =====
local function MainCol(a)
	local c = st.accent
	return Color(c.r, c.g, c.b, a)
end

-- ровная толстая дуга: четырёхугольники без наложений
local function ThickArc(cx, cy, r, thick, a0, a1, col)
	draw.NoTexture()
	surface.SetDrawColor(col)
	local r0, r1 = r - thick / 2, r + thick / 2
	local d = a0
	while d < a1 do
		local e = math.min(a1, d + 1.5)
		local c0, s0 = math.cos(math.rad(d)), math.sin(math.rad(d))
		local c1, s1 = math.cos(math.rad(e)), math.sin(math.rad(e))
		surface.DrawPoly({
			{ x = cx + c0 * r0, y = cy + s0 * r0 },
			{ x = cx + c0 * r1, y = cy + s0 * r1 },
			{ x = cx + c1 * r1, y = cy + s1 * r1 },
			{ x = cx + c1 * r0, y = cy + s1 * r0 },
		})
		d = e
	end
end

-- ХП в виде батарейки
local function Battery(x, y, bw, bh, fr, o)
	local n, t = o.cells or 5, o.thick or 2
	draw.NoTexture()
	surface.SetDrawColor(o.outline or color_white)
	surface.DrawRect(x, y, bw, t)
	surface.DrawRect(x, y + bh - t, bw, t)
	surface.DrawRect(x, y, t, bh)
	surface.DrawRect(x + bw - t, y, t, bh)
	local cw, ch = math.max(4, bw * 0.05), bh * 0.45
	surface.DrawRect(x + bw, y + (bh - ch) / 2, cw, ch)
	local pad, gap = t + 2, o.gap or 3
	local cellW = (bw - pad * 2 - gap * (n - 1)) / n
	local filled = fr * n
	local now = CurTime()
	for i = 1, n do
		local cx = x + pad + (i - 1) * (cellW + gap)
		local amt = math.Clamp(filled - (i - 1), 0, 1)
		surface.SetDrawColor(o.empty or Color(255, 255, 255, 25))
		surface.DrawRect(cx, y + pad, cellW, bh - pad * 2)
		if amt > 0 then
			local c = o.cell and o.cell(i, n) or color_white
			local al = c.a
			-- последняя ячейка мигает, когда заряд низкий
			if fr <= 0.25 and i == math.ceil(filled) then al = al * (0.4 + 0.6 * math.abs(math.sin(now * 6))) end
			surface.SetDrawColor(c.r, c.g, c.b, al)
			surface.DrawRect(cx, y + pad, cellW * amt, bh - pad * 2)
		end
	end
end

local CODE_LOG = {
	"ash.residue [94%]", "core.heat>critical", "servo.melt [warn]", "fright.attr>burned", "endo.scorch [ok]", "return",
	"vox.crackle>flush", "eye.glow [lock]", "path.find>creator", "soul.bind [0x1F]", "smoke.sensor>NULL", "await.creator",
}

local function Interface(w, h, S, now, lp, beat)
	local a = 150 * S
	local C = MainCol(a)
	local Cd = MainCol(a * 0.45)
	draw.NoTexture()

	-- сверху слева: режим
	draw.SimpleText(T("mode1"), "TJOCHUD_Mono", 34, 30, C)
	draw.SimpleText(T("mode2"), "TJOCHUD_Mono", 34, 48, C)

	-- сверху по центру: линейка + волна детекта
	local rw = math.min(w * 0.46, 760)
	local rx0, ry = w / 2 - rw / 2, 40
	surface.SetDrawColor(C)
	surface.DrawRect(rx0, ry + 10, rw, 1)
	for i = 0, math.floor(rw / 5) do
		surface.DrawRect(rx0 + i * 5, ry + ((i % 5 == 0) and 0 or 4), 1, (i % 5 == 0) and 10 or 6)
	end
	surface.DrawRect(rx0 - 2, ry - 2, 1, 14) surface.DrawRect(rx0 + rw + 1, ry - 2, 1, 14)
	local ww = rw * 0.5
	local wx, wy = w / 2 - ww / 2, ry + 30
	local amp = 1.5 + st.proxSm * 12 + st.hurt * 8
	local freq = 6 + st.proxSm * 14
	local wc = Color(Lerp(st.proxSm, C.r, 255), Lerp(st.proxSm, C.g, 40), Lerp(st.proxSm, C.b, 70), a)
	surface.SetDrawColor(wc)
	local px, py
	for i = 0, 80 do
		local f = i / 80
		local env = math.sin(f * math.pi)
		local spike = math.exp(-((f - (now * 0.55 % 1)) * 9) ^ 2) * beat * (3 + st.proxSm * 16)
		local y = wy + (math.sin(f * freq * math.pi + now * 7) * amp + (math.random() - 0.5) * st.proxSm * 5 + spike) * env
		local x = wx + f * ww
		if px then surface.DrawLine(px, py, x, y) end
		px, py = x, y
	end

	-- слева сверху: лог системы (паспорт), печатается построчно
	local lx = 34
	local log = { "ignited.sys> LOAD_" .. string.upper((string.gsub(st.formName or "", "%s+", "_"))) }
	for _, l in ipairs(st.passport or {}) do log[#log + 1] = l[1] .. " " .. l[2] end
	for _, l in ipairs(st.statusLines or {}) do log[#log + 1] = l end
	log[#log + 1] = "END"
	local shown = math.min(#log, math.floor((now - st.startT) * 8) + 1)
	surface.SetFont("TJOCHUD_MonoS")
	local _, lh = surface.GetTextSize("A")
	for i = 1, shown do
		draw.SimpleText(log[i], "TJOCHUD_MonoS", lx, 78 + (i - 1) * (lh + 1), i == 1 and C or Cd)
	end
	surface.SetDrawColor(C)
	surface.DrawRect(lx - 8, 78, 1, shown * (lh + 1) + 6)

	-- слева по центру: код
	local cx0, cy0 = 32, h * 0.47
	surface.DrawRect(cx0 - 6, cy0, 1, 6 * (lh + 1) + 4)
	local base = math.floor(now / 1.6)
	for i = 0, 5 do
		draw.SimpleText(CODE_LOG[(base + i) % #CODE_LOG + 1], "TJOCHUD_MonoS", cx0, cy0 + i * (lh + 1), Cd)
	end

	-- справа по центру: ступенчатые полосы
	local bx, byy = w - 44, h * 0.58
	surface.SetDrawColor(C)
	surface.DrawRect(bx + 6, byy - 4, 1, 5 * 20 + 8)
	for i = 0, 4 do
		local bw = (52 - i * 7) * (0.75 + 0.25 * math.sin(now * 2 + i))
		surface.SetDrawColor(C.r, C.g, C.b, a * (0.35 + 0.1 * i))
		surface.DrawRect(bx - bw, byy + i * 20, bw, 10)
	end

	-- центр: большой прицел (сильно прозрачный)
	local cx, cy = w / 2, h / 2
	local R = h * 0.2 * (1 + beat * st.proxSm * 0.02)
	local rot = now * 8
	local RA = 0.22
	local thin = MainCol(a * 0.4 * RA)
	ThickArc(cx, cy, R * 0.55, 1.2, 0, 360, thin)
	ThickArc(cx, cy, R * 0.75, 1.2, 0, 360, thin)
	ThickArc(cx, cy, R, 1.2, 0, 360, MainCol(a * 0.3 * RA))
	ThickArc(cx, cy, R, 5, -125 + rot * 0.5, -60 + rot * 0.5, MainCol(a * 1.5 * RA))
	ThickArc(cx, cy, R * 0.75, 5, 160 - rot, 215 - rot, MainCol(a * 1.5 * RA))
	ThickArc(cx, cy, R * 0.75, 4, 112 - rot, 148 - rot, MainCol(a * RA))
	local Rd = R * 1.12
	local function Dashes(a0, a1)
		for d = a0, a1, 5 do
			local f = (d - a0) / math.max(1, a1 - a0)
			local r = math.rad(d)
			local c, sn = math.cos(r), math.sin(r)
			local len = 8 + f * 6
			surface.SetDrawColor(C.r, C.g, C.b, a * (0.35 + 0.65 * f) * RA)
			surface.DrawLine(cx + c * Rd, cy + sn * Rd, cx + c * (Rd + len), cy + sn * (Rd + len))
			surface.DrawLine(cx + c * Rd + 1, cy + sn * Rd, cx + c * (Rd + len) + 1, cy + sn * (Rd + len))
		end
	end
	Dashes(100, 205)
	Dashes(15, 85)

	-- снизу слева (над портретом): целостность корпуса
	local hp = math.max(0, lp:Health())
	st.peakHP = math.max(st.peakHP or 0, hp)
	local ent = Ent(lp)
	local maxhp = math.max(tonumber(ent and ent.formTable and ent.formTable.health) or 0, st.peakHP, 1)
	local fr = math.Clamp(hp / maxhp, 0, 1)
	local ix0, iy0 = 30, h - 286
	local low = fr <= 0.25
	local tc = low and Color(255, 60, 60, a) or C
	draw.SimpleText(st.hullLabel or T("hull"),"TJOCHUD_MonoS", ix0, iy0, C)
	local by = iy0 + lh + 4
	local bw, bh = 132, 30
	Battery(ix0, by, bw, bh, fr, {
		outline = tc, cells = 5, thick = 2, gap = 3,
		empty = Color(C.r, C.g, C.b, a * 0.15),
		cell = function(i, n)
			if low then return Color(255, 60, 60, a * 1.4) end
			local f = (i - 1) / math.max(1, n - 1)
			return Color(Lerp(f, C.r, C.r * 0.6 + 60), Lerp(f, C.g, C.g * 0.6 + 30), Lerp(f, C.b, math.min(255, C.b * 0.6 + 120)), math.min(255, a * 1.4))
		end,
	})
	draw.SimpleText(tostring(math.Round(hp)), "TJOCHUD_Mono", ix0 + bw + 16, by + bh / 2 - 7, tc, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText("/ " .. math.Round(maxhp), "TJOCHUD_MonoS", ix0 + bw + 16, by + bh / 2 + 9, Color(C.r, C.g, C.b, a * 0.6), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

-- заставка загрузки: ЭЛТ-включение и печать строк
-- строка вида "> ПУНКТ ....... OK" с выравниванием точек по колонке
local function BootRow(label, val)
	return "> " .. label .. " " .. string.rep(".", math.max(2, 27 - utf8.len(label))) .. " " .. val
end

local function BootLines()
	return {
		T(st.mode == "withered" and "bootOff" or "boot"),
		BootRow(T("b1"), "OK"),
		BootRow(T("b2"), "OK"),
		BootRow(T("b3"), "OK"),
		BootRow(T("b4"), T("b4v")),
		T("target"),
	}
end

local function DrawBoot(w, h, now)
	local t = now - st.bootT
	local p = t / 1.6
	draw.NoTexture()
	local open = math.Clamp((t - 0.18) / 0.45, 0, 1)
	open = 1 - (1 - open) ^ 3
	local lineW = math.Clamp(t / 0.18, 0, 1)
	local half = h / 2 * open
	local cover = math.Clamp(1 - (t - 0.9) / 0.7, 0, 1)
	surface.SetDrawColor(0, 0, 0, 255 * cover)
	surface.DrawRect(0, 0, w, h / 2 - half)
	surface.DrawRect(0, h / 2 + half, w, h / 2 - half + 1)
	if open < 1 then
		surface.SetDrawColor(255, 255, 255, 230)
		local lw = w * lineW
		surface.DrawRect(w / 2 - lw / 2, h / 2 - 1, lw, 3)
	end
	local flash = math.Clamp(1 - math.abs(t - 0.3) / 0.15, 0, 1)
	if flash > 0 then
		surface.SetDrawColor(255, 255, 255, 120 * flash)
		surface.DrawRect(0, 0, w, h)
	end
	if t > 0.25 then
		surface.SetFont("TJOCHUD_Boot")
		local _, lh = surface.GetTextSize("A")
		local chars = math.floor((t - 0.25) * 90)
		local fade = math.Clamp((1.6 - t) / 0.35, 0, 1)
		local y0 = h * 0.36
		local lines = BootLines()
		for i, line in ipairs(lines) do
			if chars <= 0 then break end
			local s = USub(line, chars)
			chars = chars - (utf8.len(line) or #line)
			local col = (i == 1 or i == #lines) and Color(st.accent.r, st.accent.g, st.accent.b, 255 * fade) or Color(230, 230, 230, 230 * fade)
			draw.SimpleText(s, "TJOCHUD_Boot", w / 2 - w * 0.22 + math.random(-1, 1) * (1 - p) * 3, y0 + (i - 1) * (lh + 4), col)
		end
	end
end

hook.Add("HUDPaintBackground", "TJOC_AnimHUD", function()
	if not CheckActive() then return end
	local lp = LocalPlayer()
	UpdateState(lp)
	local w, h = ScrW(), ScrH()
	local now = CurTime()
	local rate = 1.1 + st.proxSm * 2.2
	local beat = math.max(0, math.sin(now * rate * math.pi * 2)) ^ 5

	if st.mode == "withered" then
		-- искажённый и подрагивающий интерфейс
		local burst = now < (st.wdBurstEnd or 0)
		local k = burst and 1 or 0.25
		local m = Matrix()
		m:Translate(Vector(math.Rand(-1, 1) * 6 * k + (burst and math.Rand(-14, 14) or 0), math.Rand(-1, 1) * 3 * k, 0))
		cam.PushModelMatrix(m)
		local fl = (math.random() < 0.06 or burst) and math.Rand(0.35, 1) or 1
		local ok, err = pcall(Interface, w, h, fl, now, lp, beat)
		cam.PopModelMatrix()
		if not ok then ErrorNoHalt(err, "\n") end
	else
		Interface(w, h, 1, now, lp, beat)
	end

	-- вспышка от удара
	if st.hurt > 0.01 then
		draw.NoTexture()
		surface.SetDrawColor(200, 0, 0, st.hurt * 55)
		surface.DrawRect(0, 0, w, h)
	end

	if Booting(now) then DrawBoot(w, h, now) end
end)

-- ===== портрет пилла (снизу слева) =====
local portraits = {}
local function Portrait(name)
	local m = portraits[name]
	if m == nil then
		m = Material("pills/" .. name .. ".png", "smooth")
		if m:IsError() then m = false end
		portraits[name] = m
	end
	return m
end

-- ===== модель аниматроника (сверху справа) =====
local rtSize = 256
local renderTarget = GetRenderTarget("TJOC_PlayerModelRT", rtSize, rtSize)
local modelMaterial = CreateMaterial("TJOC_PlayerModelMat", "UnlitGeneric", {
	["$basetexture"] = renderTarget:GetName(),
	["$translucent"] = 1,
	["$vertexalpha"] = 1,
})
local displayModel

local function RenderModel()
	if not Active() then return end
	local ply = LocalPlayer()
	local anim = Ent(ply):GetPuppet()
	if not IsValid(anim) then return end
	if not IsValid(displayModel) then
		displayModel = ClientsideModel(anim:GetModel(), RENDERGROUP_OPAQUE)
		if not IsValid(displayModel) then return end
		displayModel:SetNoDraw(true)
	end
	if displayModel:GetModel() ~= anim:GetModel() then displayModel:SetModel(anim:GetModel()) end
	displayModel:SetSkin(anim:GetSkin())
	displayModel:SetModelScale(anim:GetModelScale())
	displayModel:SetColor(anim:GetColor())
	for i = 0, anim:GetNumBodyGroups() - 1 do displayModel:SetBodygroup(i, anim:GetBodygroup(i)) end
	displayModel:SetSequence(anim:GetSequence())
	displayModel:SetCycle(anim:GetCycle())
	for i = 0, displayModel:GetNumPoseParameters() - 1 do
		local name = displayModel:GetPoseParameterName(i)
		if name then displayModel:SetPoseParameter(name, anim:GetPoseParameter(name)) end
	end
	displayModel:InvalidateBoneCache()

	-- рамка камеры по границам модели (у слишком маленьких/странных - стандартный рост аниматроника)
	local mins, maxs = displayModel:GetModelBounds()
	local dmins, dmaxs = Vector(-9.8, -30.2, -0.2), Vector(32, 30.9, 114)
	if (mins.x > dmins.x and mins.y > dmins.y and mins.z > dmins.z) or (maxs.x < dmaxs.x and maxs.y < dmaxs.y and maxs.z < dmaxs.z) then
		mins, maxs = dmins, dmaxs
	end
	local pos = ply:GetPos()
	displayModel:SetPos(pos)
	displayModel:SetAngles(Angle(0, 0, 0))
	local center = (mins + maxs) * 0.6
	local size = maxs - mins
	local distance = math.max(size.x, size.y, size.z) * 1.1
	local camPos = pos + center + Vector(distance, distance, size.z * 0.1)
	local camAng = (pos + center - camPos):Angle()

	render.PushRenderTarget(renderTarget)
	render.Clear(0, 0, 0, 0, true, true)
	render.SuppressEngineLighting(true)
	render.ResetModelLighting(1, 1, 1)
	cam.Start3D(camPos, camAng, 50, 0, 0, rtSize, rtSize)
		cam.IgnoreZ(true)
		displayModel:DrawModel()
		cam.IgnoreZ(false)
	cam.End3D()
	render.SuppressEngineLighting(false)
	render.PopRenderTarget()
end

local nextRender = 0
hook.Add("PostRender", "TJOC_AnimHUD_Model", function()
	if CurTime() < nextRender then return end
	nextRender = CurTime() + 0.1
	RenderModel()
end)

hook.Add("HUDPaint", "TJOC_AnimHUD_Icons", function()
	if not InTJOC() then return end
	local lp = LocalPlayer()
	local ent = Ent(lp)
	local name = ent.formTable.name

	-- портрет пилла (снизу слева) - и от первого, и от третьего лица
	local mat = Portrait(name)
	if mat then
		surface.SetDrawColor(255, 255, 255, 255)
		surface.SetMaterial(mat)
		surface.DrawTexturedRect(0, ScrH() - 202, 192, 216)
	end

	-- остальное - только от первого лица
	if not Active() then return end

	-- модель (сверху справа), слегка прозрачная, тонкая линия под ней
	if IsValid(displayModel) then
		local x, y = ScrW() - rtSize - 30, 70
		surface.SetDrawColor(255, 255, 255, 165)
		surface.SetMaterial(modelMaterial)
		surface.DrawTexturedRect(x, y, rtSize, rtSize)
		draw.NoTexture()
		surface.SetDrawColor(st.accent.r, st.accent.g, st.accent.b, 70)
		surface.DrawRect(x + rtSize * 0.2, y + rtSize - 16, rtSize * 0.6, 1)
	end
end)

-- стандартные полоски здоровья/брони заменены батарейкой
hook.Add("HUDShouldDraw", "TJOC_AnimHUD_Hide", function(name)
	if (name == "CHudHealth" or name == "CHudBattery") and Active() then return false end
end)

hook.Add("OnReloaded", "TJOC_AnimHUD_Cleanup", function()
	if IsValid(displayModel) then displayModel:Remove() end
end)
