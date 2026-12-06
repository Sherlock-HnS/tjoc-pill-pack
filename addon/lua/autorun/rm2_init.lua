--------------------------
-- BOOTSTRAP CODE START --
--------------------------

if not pcall(require, "pk_pills") then
	if SERVER then
		hook.Add("PlayerInitialSpawn", "RM2_PillBaseMissing_cl", function(ply)
			if game.SinglePlayer() or ply:IsListenServerHost() then
				ply:SendLua('notification.AddLegacy("Re-Ignited Memories failed to load. Did you forget to install Enhanced Pill Base?",NOTIFY_ERROR,30)')
			end
		end)
		hook.Add("Initialize", "RM2_PillBaseMissing_sv", function()
			print("[ALERT] Re-Ignited Memories failed to load. Did you forget to install Enhanced Pill Base?")
		end)
	end
	return
end

------------------------
-- BOOTSTRAP CODE END --
------------------------

AddCSLuaFile()

RM2 = RM2 or {}

-- sh_ files run on both realms, cl_ files only on the client.
local function IncludeShared(path)
	AddCSLuaFile(path)
	include(path)
end

local function IncludeClient(path)
	AddCSLuaFile(path)
	if CLIENT then include(path) end
end

-- Modules load before any pill so pill definitions can reference them.
-- Config and pill come first; everything else registers options and hooks on them.
IncludeShared("rm2/modules/sh_config.lua")
IncludeShared("rm2/modules/sh_pill.lua")
IncludeShared("rm2/modules/sh_assets.lua")
IncludeShared("rm2/modules/sh_ping.lua")
IncludeShared("rm2/modules/sh_jumpscare.lua")
IncludeShared("rm2/modules/sh_eyelights.lua")
IncludeShared("rm2/modules/sh_gestures.lua")
IncludeShared("rm2/modules/sh_states.lua")
IncludeShared("rm2/modules/sh_xray.lua")
IncludeShared("rm2/modules/sh_profiler.lua")

-- Render stages register into cl_render's pipeline, so it loads first.
IncludeClient("rm2/modules/cl_render.lua")
IncludeClient("rm2/modules/cl_lean.lua")
IncludeClient("rm2/modules/cl_aim.lua")
IncludeClient("rm2/modules/cl_footik.lua")

-- Only once: auto-refreshing this file would otherwise add a second category.
if not RM2.PackStarted then
	pk_pills.packStart("Re-Ignited Memories 2", "RM2", "icon/RM2_Icon.jpg")
	RM2.PackStarted = true
end

IncludeShared("rm2/pills/sh_bonnie.lua")
IncludeShared("rm2/pills/sh_foxy.lua")
