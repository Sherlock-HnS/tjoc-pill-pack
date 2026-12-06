AddCSLuaFile()
local shared = {
    "autorun/include/stalkerpill_unique.lua",
    "wos/dynabase/registers/stalkerpill_unique.lua",
    "wos/anim_extension/extensions/stalkerpill_unique.lua",
}
for _, path in ipairs(shared) do AddCSLuaFile(path) end
if not pcall(require, "pk_pills") then
    ErrorNoHalt("[Stalker] Enhanced Parakeet Pills is required (installed locally as enhanced).\n")
    return
end
include("autorun/include/stalkerpill_unique.lua")
