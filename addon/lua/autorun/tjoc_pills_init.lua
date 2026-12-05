-- TJOC Pills: только пиллы, основа - установленный Pill Pack (модуль pk_pills: fnafpill или Parakeet's Pill Pack)
AddCSLuaFile()
AddCSLuaFile("tjoc_pills/pills.lua")

if not file.Exists("includes/modules/pk_pills.lua", "LUA") then
	print("[TJOC Pills] не найден Pill Pack (pk_pills) - пиллы не загружены")
	return
end
require("pk_pills")
include("tjoc_pills/pills.lua")
