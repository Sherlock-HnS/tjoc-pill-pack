if not pcall(require, "pk_pills") then
    if SERVER then
        hook.Add("PlayerInitialSpawn", "blast_stalker_missing_base", function(ply)
            if game.SinglePlayer() or ply:IsListenServerHost() then
                ply:SendLua([[notification.AddLegacy("Tormentor pill failed to load. Enhanced Parakeet's Pill Base is missing.", NOTIFY_ERROR, 30)]])
            end
        end)
        hook.Add("Initialize", "blast_stalker_missing_base_console", function()
            print("[ALERT] Tormentor pill failed to load. Enhanced Parakeet's Pill Base is missing.")
        end)
    end
    return
end

AddCSLuaFile()
AddCSLuaFile("autorun/include/stalker_pill.lua")
include("autorun/include/stalker_pill.lua")
