-- Pills do TJOC com motor simulado (Kill API, Abilities API, auditoria do gamemode).
-- O lua_shared não tem io, dofile nem loadstring: o runner coloca cada fonte em
-- FILES[nome] = function() ... end e o texto desses fontes em SOURCE (para a auditoria ler).
-- Precisa de: lua/tjoc_pills/pills.lua, bindHNSButtons (da base) e gamemode/sv_pillaudit.lua.
local function stub() end
print, ErrorNoHalt = stub, error -- o print do lua_shared derruba o processo sem console
local noop = setmetatable({}, { __index = function() return stub end })
local now = 100
function CurTime() return now end
function IsValid(x) return x ~= nil and x ~= false end
function isfunction(x) return type(x) == "function" end
function istable(x) return type(x) == "table" end
function Lerp(t, a, b) return a + (b - a) * t end
math.Clamp = function(v, a, b) return math.max(a, math.min(b, v)) end
math.Approach = function(c, t, d) return c < t and math.min(c + d, t) or math.max(c - d, t) end
table.Count = function(t) local n = 0 for _ in pairs(t) do n = n + 1 end return n end
string.Explode = function(sep, s) local o = {} for l in (s .. sep):gmatch("(.-)\n") do o[#o + 1] = l end return o end

local V = {}
V.__index = V
function Vector(x, y, z) return setmetatable({ x = x or 0, y = y or 0, z = z or 0 }, V) end
V.__add = function(a, b) return Vector(a.x + b.x, a.y + b.y, a.z + b.z) end
V.__sub = function(a, b) return Vector(a.x - b.x, a.y - b.y, a.z - b.z) end
V.__mul = function(a, k) if type(a) == "number" then a, k = k, a end return Vector(a.x * k, a.y * k, a.z * k) end
function V:Length2D() return math.sqrt(self.x ^ 2 + self.y ^ 2) end
function V:Distance(o) return math.sqrt((self.x - o.x) ^ 2 + (self.y - o.y) ^ 2 + (self.z - o.z) ^ 2) end

SERVER, CLIENT = true, false
IN_ATTACK, IN_ATTACK2, IN_RELOAD, IN_JUMP, IN_SPEED, KEY_G = 1, 2, 3, 4, 5, 17
CHAN_BODY, CHAN_AUTO, CHAN_USER_BASE, CHAN_VOICE, CHAN_STATIC, MASK_SOLID_BRUSHONLY = 1, 2, 3, 4, 5, 6
sound, concommand, net = noop, noop, noop
engine = { TickInterval = function() return 0.015 end }
local hooks = {}
hook = { Add = function(ev, id, fn) hooks[ev .. "/" .. id] = fn end, Remove = stub, Run = stub }
timer = { Simple = stub, Create = stub, Remove = stub }
AddCSLuaFile = stub

local walled, cone = {}, {}
util = setmetatable({
    AddNetworkString = stub,
    TraceLine = function(t) return { Hit = walled[t.endpos] == true } end,
}, { __index = function() return stub end })
ents = { FindInCone = function() return cone end }

-- Kill API / Abilities API simuladas
local killed, effects, used, ended, registered = {}, {}, {}, {}, {}
SherlockHNS = {
    CanTarget = function(v) return not v.spec end,
    Kill = function(v) if v.shield then return false end killed[#killed + 1] = v return true end,
    ApplyEffect = function(v, name) effects[#effects + 1] = name end,
    RegisterEffect = function(name, def) registered[name] = def end,
    Ability = { Use = function(_, id) used[#used + 1] = id end, End = function(_, id) ended[#ended + 1] = id end },
}

local forms = {}
pk_pills = {
    packStart = stub,
    register = function(name, t) t.name = name forms[name] = t end,
    helpers = { makeList = function(s) return { s } end },
    getMappedEnt = function(p) return p.pill end,
    getMoveSpeed = function(t) return t.moveSpeed end,
}
pk_pills.Forms = forms
local base = FILES["bindHNSButtons"]
setfenv(base, setmetatable({ SherlockHNS = SherlockHNS, SERVER = true }, { __index = _G }))
base()
pk_pills.bindHNSButtons = getfenv(base).bindHNSButtons

FILES["lua/tjoc_pills/pills.lua"]()

-- ===== registro e auditoria do próprio gamemode =====
local names = {}
for name in pairs(forms) do names[#names + 1] = name end
assert(#names == 10, "10 pills, achou " .. #names)
for name, t in pairs(forms) do
    assert(t.printName and t.hnsAbilities, name .. " sem hnsAbilities")
    assert(not (t.attack or t.attack2 or t.reload or t.init or t.tjdBlind), name .. " com campo antigo")
    local ids, keys = {}, {}
    for _, a in ipairs(t.hnsAbilities) do
        assert(a.id and not ids[a.id], name .. ": id repetido")
        ids[a.id] = true
        if a.key then assert(not keys[a.key], name .. ": tecla repetida") keys[a.key] = true end
    end
    assert(ids.tjoc_attack and ids.tjoc_music, name .. ": falta atacar ou música")
end
assert(not hooks["Think/TJOC_DemoThink"], "cegueira por lanterna removida")

file = { Read = function() return SOURCE end }
FILES["gamemode/sv_pillaudit.lua"]()
SherlockHNS.PillAudit.Scan()
for name in pairs(forms) do
    local r = SherlockHNS.PillAudit.Get(name)
    assert(r and r.kill == 1 and r.abil == 1, name .. ": auditoria kill=" .. tostring(r and r.kill) .. " abil=" .. tostring(r and r.abil))
end

-- ===== simulação =====
local function Player(hp, extra)
    local p = {
        hp = hp or 100, lagged = 1, walk = nil, nw = 0, keys = {},
        IsPlayer = function() return true end,
        Health = function(s) return s.hp end,
        SetHealth = function(s, v) s.hp = v end,
        EyePos = function() return Vector() end,
        GetPos = function() return Vector() end,
        GetEyeTraceNoCursor = function() return { StartPos = Vector(), Normal = Vector(1, 0, 0) } end,
        SetLaggedMovementValue = function(s, v) s.lagged = v end,
        IsOnGround = function() return false end,
        KeyDown = function(s, k) return s.keys[k] end,
        Crouching = function() return false end,
        GetNWFloat = function(s) return s.nw end,
        GetWalkSpeed = function(s) return s.walk end,
        SetWalkSpeed = function(s, v) s.walk = v end,
        SetCrouchedWalkSpeed = stub,
        SetRunSpeed = stub,
    }
    p.WorldSpaceCenter, p.EyePosV = nil, nil
    local center, eye = {}, {}
    p.WorldSpaceCenter = function() return center end
    p.EyePos = function() return eye end
    p.center, p.eye = center, eye
    for k, v in pairs(extra or {}) do p[k] = v end
    return p
end
local function Pill(form)
    local e = { formTable = forms[form], log = {} }
    e.PillSound = function(s, n) s.log[#s.log + 1] = "snd " .. n end
    e.PillAnim = function(s, n) s.log[#s.log + 1] = "anim " .. n end
    e.GetNW2Float = function() return 0 end
    e.GetPuppet = function() return nil end
    return e
end
local function Ab(form, id)
    for _, a in ipairs(forms[form].hnsAbilities) do if a.id == id then return a end end
end

local killer = Player()
killer.eye = Vector()
killer.EyePos = function() return Vector() end
local runner, spec, behind = Player(), Player(100, { spec = true }), Player()
walled[behind.center], walled[behind.eye] = true, true
cone = { killer, spec, behind, runner }

local ent = Pill("TJOC_IgnitedFreddy")
Ab("TJOC_IgnitedFreddy", "tjoc_attack").OnUse(killer, ent)
assert(#killed == 1 and killed[1] == runner, "só o runner à vista morre")
assert(ent.log[1] == "snd melee" and ent.log[2] == "anim scare", "susto depois da morte")

cone, killed = { Player(100, { shield = true }) }, {}
ent = Pill("TJOC_IgnitedFreddy")
Ab("TJOC_IgnitedFreddy", "tjoc_attack").OnUse(killer, ent)
assert(#killed == 0 and #ent.log == 0, "morte recusada não toca o susto")

local bitten = Player(100)
cone = { bitten }
Ab("TJOC_IgnitedCupcake", "tjoc_attack").OnUse(killer, Pill("TJOC_IgnitedCupcake"))
assert(bitten.hp == 80 and #killed == 0 and effects[#effects] == "tjoc_slow", "mordida tira 20 e atrasa")
bitten.hp = 20
Ab("TJOC_IgnitedCupcake", "tjoc_attack").OnUse(killer, Pill("TJOC_IgnitedCupcake"))
assert(killed[1] == bitten, "golpe final pela Kill API")

assert(Ab("TJOC_IgnitedFoxy", "tjoc_attack2").OnUse(killer, Pill("TJOC_IgnitedFoxy")) == false, "investida no ar não gasta recarga")
assert(Ab("TJOC_IgnitedFoxy", "tjoc_shake"), "Foxy tem tremor")

hooks["Initialize/TJOC_Effects"]()
local v = Player()
registered.tjoc_slow.OnStart(v)
registered.tjoc_daze.OnStart(v)
assert(v.lagged == 0.1, "vale a menor lentidão")
registered.tjoc_daze.OnEnd(v)
assert(v.lagged == 0.5, "a outra continua")
registered.tjoc_slow.OnEnd(v)
assert(v.lagged == 1, "volta ao normal")

local chica = forms.TJOC_IgnitedChica
chica.tjdButtons(killer, Pill("TJOC_IgnitedChica"), 99)
assert(#used == 0, "outra tecla não faz nada")
chica.tjdButtons(killer, Pill("TJOC_IgnitedChica"), KEY_G)
assert(used[1] == "tjoc_g", "G passa pela Abilities API")
assert(Ab("TJOC_IgnitedCupcake", "tjoc_g").initialCooldown == 2, "cupcake espera 2 s para voltar")

local climbed = 0
TJOC_SurfaceTick = function() climbed = climbed + 1 end
local climb = Ab("TJOC_ReignitedCreation", "tjoc_climb")
killer.keys[IN_ATTACK2] = true
climb.OnTick(killer, Pill("TJOC_ReignitedCreation"), { id = climb.id })
killer.keys[IN_ATTACK2] = nil
climb.OnTick(killer, Pill("TJOC_ReignitedCreation"), { id = climb.id })
assert(climbed == 1 and ended[1] == "tjoc_climb", "escala só com o botão apertado")

local mv = setmetatable({ KeyDown = function() return false end, GetVelocity = function() return Vector() end }, { __index = function() return stub end })
local mover = Player()
mover.nw = now + 5
forms.TJOC_IgnitedBonnie.moveMod(mover, Pill("TJOC_IgnitedBonnie"), mv)
assert(mover.walk == nil, "durante o cooldown do killer a pill não mexe na velocidade")
mover.nw = 0
forms.TJOC_IgnitedBonnie.moveMod(mover, Pill("TJOC_IgnitedBonnie"), mv)
assert(mover.walk == 74, "depois volta à velocidade da pill")

error("OK pills TJOC", 0)
