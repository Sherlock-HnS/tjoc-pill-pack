-- Sherlock HnS integration for the Pillar Chase pills.
-- Loaded before pillarchase2recodepill.lua (autorun is alphabetical) so the
-- helpers exist when the killer files register their pills.
--
--  * PCR_HNS.Kill        : jumpscare / execution ends through SherlockHNS.Kill
--  * PCR_HNS.ApplySpeed  : per-tick speed goes through the server speed API
--  * PCR_HNS.Configure   : register callback (Abilities API + hnsKillAPI)
--  * Gentoi_dynamic_attacking wrapper: every lethal hit on a player goes
--    through CanTarget + the Kill API instead of removing HP.
--
-- Outside the Sherlock gamemode (Sandbox) nothing here changes behaviour.

PCR_HNS = PCR_HNS or {}
local H = PCR_HNS

local function hnsActive()
    return SherlockHNS ~= nil and SherlockHNS.Kill ~= nil
end
H.Active = hnsActive

-- Resolves the player behind an attacker entity (pill user, projectile owner).
function H.Attacker(a)
    if not IsValid(a) then return nil end
    if a:IsPlayer() then return a end
    local owner
    if a.GetPillUser then owner = a:GetPillUser() end
    if not IsValid(owner) and a.GetOwner then owner = a:GetOwner() end
    if IsValid(owner) and owner:IsPlayer() then return owner end
    return nil
end

-- Returns nil outside the gamemode (caller keeps the legacy kill),
-- otherwise the Kill API result.
function H.Kill(victim, attacker, inflictor)
    if not SERVER or not hnsActive() then return nil end
    if not IsValid(victim) or not victim:IsPlayer() then return nil end
    return SherlockHNS.Kill(victim, H.Attacker(attacker), {
        reason = "pillarchase",
        inflictor = inflictor,
    })
end

-- True if the victim may be hit (always true outside the gamemode / for NPCs).
function H.CanHit(victim, attacker)
    if not hnsActive() then return true end
    if not IsValid(victim) or not victim:IsPlayer() then return true end
    return SherlockHNS.CanTarget(victim, H.Attacker(attacker))
end

-- speed = { walk =, run =, ducked =, jumppower = } as the pills build it.
function H.ApplySpeed(ply, ent, speed)
    if not SERVER or not IsValid(ply) or not IsValid(ent) then return end
    local walk = math.Clamp(speed.walk or 200, 1, 1e9)
    local run = math.Clamp(speed.run or walk, 1, 1e9)
    local jump = math.Clamp(speed.jumppower or 200, 0, 1e9)
    if hnsActive() and pk_pills and pk_pills.speedNormSupport
        and pk_pills.setCostumeMoveSpeed and ent.ApplyMoveSpeed then
        -- The gamemode normalizes / overrides the numbers (SPEED_OVERRIDES.md)
        pk_pills.setCostumeMoveSpeed(ent, walk, run, nil, jump)
        return
    end
    ply:SetWalkSpeed(walk)
    ply:SetRunSpeed(run)
    ply:SetCrouchedWalkSpeed(math.Clamp(speed.ducked or 1, 1, 1e9))
    ply:SetJumpPower(jump)
end

-- register callback: gamemode abilities instead of the native attack keys.
function H.Configure(form)
    form.hnsKillAPI = true
    local attack = istable(form.attack) and form.attack.func
    if isfunction(attack) then
        form.hnsAbilities = {
            {
                id = "attack",
                name = form.printName or "Attack",
                key = IN_ATTACK,
                keyLabel = "M1",
                cooldown = 0, -- each pill keeps its own timing; killer CD is shared
                OnUse = function(ply, ent)
                    return attack(ply, ent)
                end,
            },
        }
        form.attack = nil
    end
    form.attack2 = nil
    form.reload = nil
end

if not SERVER then return end

-- Wrap Gentoi_dynamic_attacking (Pill Base Modification, 3808384740). All HP
-- damage of the pills and their minions/entities goes through it.
local function install()
    if H.Installed or not isfunction(Gentoi_dynamic_attacking) then return end
    H.Installed = true
    local orig = Gentoi_dynamic_attacking

    function Gentoi_dynamic_attacking(data)
        if not hnsActive() or not istable(data) then return orig(data) end

        local victim = data.target
        if not IsValid(victim) or not victim:IsPlayer() or (data.DamageNumb or 0) <= 0 then
            return orig(data)
        end

        local attacker = H.Attacker(data.ply)
        if attacker == victim then return orig(data) end
        if not SherlockHNS.CanTarget(victim, attacker) then return end

        -- Let the pill run its own kill animation (jumpscare / execution)
        -- with a lethal hit, but keep the real death on the Kill API: god mode
        -- swallows the damage while the damage hooks still run.
        local copy = {}
        for k, v in pairs(data) do copy[k] = v end
        copy.DamageNumb = victim:Health() + victim:Armor() + 1000

        local hadGod = victim:HasGodMode()
        local wasNoTarget = victim:IsFlagSet(FL_NOTARGET)
        if not hadGod then victim:GodEnable() end
        local ok, err = pcall(orig, copy)
        if not hadGod and IsValid(victim) then victim:GodDisable() end
        if not ok then ErrorNoHaltWithStack(err) end

        if not IsValid(victim) or not victim:Alive() then return end
        -- The pill's jumpscare marks the victim FL_NOTARGET; it kills on its own.
        if not wasNoTarget and victim:IsFlagSet(FL_NOTARGET) then return end
        if victim:GetNWFloat("DisablePlayerMovement_duringjumpscare_pcr", 0) > CurTime() then return end

        SherlockHNS.Kill(victim, attacker, {
            reason = "pillarchase",
            inflictor = IsValid(data.ply) and data.ply or nil,
        })
    end
end

install()
hook.Add("Initialize", "PCR_HNS_Install", install)
hook.Add("InitPostEntity", "PCR_HNS_Install", install)
timer.Simple(0, install)
