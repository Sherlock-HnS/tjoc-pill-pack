wOS.DynaBase:RegisterSource({
    Name = "Tormentor Anim Extension",
    Type = WOS_DYNABASE.EXTENSION,
    Shared = "models/player/wiltos/anim_extension_stalker.mdl",
})

hook.Add("PreLoadAnimations", "wOS.DynaBase.MountBlastStalker", function(gender)
    if gender ~= WOS_DYNABASE.SHARED then return end
    IncludeModel("models/player/wiltos/anim_extension_stalker.mdl")
end)
