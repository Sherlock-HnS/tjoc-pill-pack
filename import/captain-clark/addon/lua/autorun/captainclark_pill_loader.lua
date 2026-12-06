if not pcall(require, "pk_pills") then
    if SERVER then
        hook.Add("PlayerInitialSpawn", "captainclark_pill_missing_base", function(ply)
            if game.SinglePlayer() or ply:IsListenServerHost() then
                ply:SendLua([[notification.AddLegacy("Captain Clark pill failed to load. Enhanced Parakeet's Pill Base is missing.", NOTIFY_ERROR, 30)]])
            end
        end)

        hook.Add("Initialize", "captainclark_pill_missing_base_console", function()
            print("[ALERT] Captain Clark pill failed to load. Enhanced Parakeet's Pill Base is missing.")
        end)
    end

    return
end

AddCSLuaFile()
AddCSLuaFile("autorun/include/captainclark_pill.lua")
include("autorun/include/captainclark_pill.lua")
