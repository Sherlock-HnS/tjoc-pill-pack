-- Options shared by every module.
--
-- Client options are userinfo convars, so the server reads them directly with
-- RM2.Config.GetBool/GetFloat; no manual sync is needed. Server options are
-- replicated convars owned by the server.
--
--     RM2.Config.AddClientOption("rm2_togglepelvis", 0, "Toggle Bonnie's pelvis")
--     RM2.Config.AddServerOption("rm2_frenzy_cooldown", 65, "Frenzy cooldown", 0, 300)
--     RM2.Config.AddMenu("Ignited Bonnie", function(panel) panel:CheckBox(...) end)
--
-- Server hook: RM2_ClientOptionChanged(ply, name) after a client changes an option.

RM2.Config = RM2.Config or {}
local Config = RM2.Config

local NET_CHANGED = "RM2.Config.Changed"

Config.ClientOptions = Config.ClientOptions or {}
Config.ServerOptions = Config.ServerOptions or {}
Config.Menus = Config.Menus or {}
Config.MenuOrder = Config.MenuOrder or {}

function Config.AddClientOption(name, default, help, min, max)
	Config.ClientOptions[name] = { default = default, min = min, max = max }

	if CLIENT then
		CreateClientConVar(name, tostring(default), true, true, help, min, max)

		cvars.AddChangeCallback(name, function()
			net.Start(NET_CHANGED)
				net.WriteString(name)
			net.SendToServer()
		end, "RM2.Config")
	end
end

function Config.AddServerOption(name, default, help, min, max)
	local conVar = CreateConVar(name, tostring(default), { FCVAR_ARCHIVE, FCVAR_REPLICATED }, help, min, max)
	Config.ServerOptions[name] = conVar
	return conVar
end

function Config.GetFloat(ply, name)
	local option = Config.ClientOptions[name]
	local default = option and option.default or 0
	if not IsValid(ply) then return default end

	local value = ply:GetInfoNum(name, default)
	if option and option.min then value = math.max(value, option.min) end
	if option and option.max then value = math.min(value, option.max) end
	return value
end

function Config.GetBool(ply, name)
	return Config.GetFloat(ply, name) ~= 0
end

-- Builders for one spawnmenu page run in the order they were added.
-- A builder is identified by where it is defined, so when auto-refresh re-runs
-- a file its builder replaces the old copy instead of adding a duplicate.
function Config.AddMenu(page, builder)
	if not Config.Menus[page] then
		Config.Menus[page] = {}
		table.insert(Config.MenuOrder, page)
	end

	local info = debug.getinfo(builder, "S")
	local key = info.short_src .. ":" .. info.linedefined

	for _, entry in ipairs(Config.Menus[page]) do
		if entry.key == key then
			entry.builder = builder
			return
		end
	end

	table.insert(Config.Menus[page], { key = key, builder = builder })
end

-- Entries registered before builders were keyed (a live session that has
-- auto-refreshed this file) are bare functions; re-add them so they dedupe.
for page, entries in pairs(Config.Menus) do
	local legacy = {}
	for index = #entries, 1, -1 do
		if isfunction(entries[index]) then
			table.insert(legacy, 1, table.remove(entries, index))
		end
	end
	for _, builder in ipairs(legacy) do
		Config.AddMenu(page, builder)
	end
end

if SERVER then
	util.AddNetworkString(NET_CHANGED)

	net.Receive(NET_CHANGED, function(_, ply)
		local name = net.ReadString()
		if not Config.ClientOptions[name] then return end

		-- The userinfo update travels separately from this message; give it a
		-- moment to land so hooks read the new value.
		timer.Simple(0.1, function()
			if IsValid(ply) then
				hook.Run("RM2_ClientOptionChanged", ply, name)
			end
		end)
	end)
end

if CLIENT then
	hook.Add("PopulateToolMenu", "RM2.Config.Menu", function()
		spawnmenu.AddToolCategory("Utilities", "RM2", "Re-Ignited Memories")

		for _, page in ipairs(Config.MenuOrder) do
			spawnmenu.AddToolMenuOption("Utilities", "RM2", "RM2_" .. page, page, "", "", function(panel)
				panel:ClearControls()
				for _, entry in ipairs(Config.Menus[page]) do
					entry.builder(panel)
				end
			end)
		end
	end)
end
