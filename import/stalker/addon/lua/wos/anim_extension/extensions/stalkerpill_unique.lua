AddCSLuaFile()
if wOS and wOS.AnimExtension and wOS.AnimExtension.Mounted then
    wOS.AnimExtension.Mounted["StalkerPill Unique"] = true
end
-- Legacy wOS mounting alone does not merge arbitrary models. DynaBase mounts
-- the extension; the pill's shared file supplies a skeleton fallback when unavailable.
