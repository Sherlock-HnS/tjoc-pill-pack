AddCSLuaFile()
if not wOS or not wOS.DynaBase or not WOS_DYNABASE then return end
wOS.DynaBase:RegisterSource({
    Name = "StalkerPill Unique Extension",
    Type = WOS_DYNABASE.EXTENSION,
    Shared = "models/player/wiltos/anim_extension_stalkerpill_unique.mdl",
})
hook.Add("PreLoadAnimations", "StalkerPill.Unique.Mount", function(gender)
    if gender == WOS_DYNABASE.SHARED then
        IncludeModel("models/player/wiltos/anim_extension_stalkerpill_unique.mdl")
    end
end)
