-- Eye lights: a projected texture, a short dynamic light spill and glow sprites,
-- all parented to the puppet's model attachments.
--
-- A pill opts in with rm2.eyeLights; pills with several states (Foxy) can call
-- RM2.EyeLights.Apply(puppet, owner, config) directly, or pass false to clear.
--
--     rm2 = { eyeLights = {
--         color = Color(155, 0, 0),
--         attachment = "Eyelight",                    -- projector + spill
--         projector = { fov = 60, farZ = 504, nearZ = 8, brightness = 2 },
--         spill = { brightness = 1, distance = 69 },  -- or false
--         glow = { attachments = { "L_Eye", "R_Eye" }, scale = 0.4, alpha = 204 },
--     } }

RM2.EyeLights = RM2.EyeLights or {}
local EyeLights = RM2.EyeLights

RM2.Config.AddClientOption("rm2_eyelight_enabled", 1, "Toggle the projected eye light (0 or 1)")
RM2.Config.AddClientOption("rm2_eyelight_shadows", 1, "Toggle projected eye light shadows (0 or 1)")
RM2.Config.AddClientOption("rm2_eyelight_spill", 1, "Toggle local eye light spill (0 or 1)")
RM2.Config.AddClientOption("rm2_eyelight_glow", 1, "Toggle eye glow sprites (0 or 1)")

RM2.Config.AddMenu("Settings", function(panel)
	panel:Help("Eye Lights")
	panel:CheckBox("Enable Eye Light", "rm2_eyelight_enabled")
	panel:CheckBox("Enable Eye Light Shadows", "rm2_eyelight_shadows")
	panel:CheckBox("Enable Light Spill", "rm2_eyelight_spill")
	panel:CheckBox("Enable Eye Glow (Sprites)", "rm2_eyelight_glow")
end)

if CLIENT then return end

local function ColorString(color, withAlpha)
	if withAlpha then
		return string.format("%d %d %d 255", color.r, color.g, color.b)
	end
	return string.format("%d %d %d", color.r, color.g, color.b)
end

local function Attach(puppet, ent, attachment)
	ent.rm2EyeLightComponent = true
	ent:SetParent(puppet)
	ent:Fire("SetParentAttachment", attachment, 0)
	puppet:DeleteOnRemove(ent)
end

function EyeLights.Remove(puppet)
	if not IsValid(puppet) then return end

	for _, child in ipairs(puppet:GetChildren()) do
		if child.rm2EyeLightComponent then
			child:Remove()
		end
	end
end

function EyeLights.Apply(puppet, owner, config)
	if not IsValid(puppet) then return end
	EyeLights.Remove(puppet)
	puppet.rm2EyeLightConfig = config or nil
	if not config then return end

	local Config = RM2.Config
	local attachment = config.attachment or "Eyelight"

	if config.projector and Config.GetBool(owner, "rm2_eyelight_enabled") then
		local settings = config.projector
		local projector = ents.Create("env_projectedtexture")
		if IsValid(projector) then
			Attach(puppet, projector, attachment)
			projector:SetKeyValue("enableshadows", Config.GetBool(owner, "rm2_eyelight_shadows") and 1 or 0)
			projector:SetKeyValue("farz", settings.farZ or 504)
			projector:SetKeyValue("nearz", settings.nearZ or 8)
			projector:SetKeyValue("lightfov", settings.fov or 60)
			projector:SetKeyValue("lightcolor", ColorString(config.color, true))
			projector:SetKeyValue("lightstrength", settings.brightness or 2)
			projector:Spawn()
			projector:Activate()
			projector:Input("SpotlightTexture", NULL, NULL, settings.texture or "effects/flashlight001")
		end
	end

	if config.spill and Config.GetBool(owner, "rm2_eyelight_spill") then
		local spill = ents.Create("light_dynamic")
		if IsValid(spill) then
			Attach(puppet, spill, attachment)
			spill:SetKeyValue("_light", ColorString(config.color, true))
			spill:SetKeyValue("brightness", config.spill.brightness or 1)
			spill:SetKeyValue("distance", config.spill.distance or 69)
			spill:SetKeyValue("style", 0)
			spill:Spawn()
			spill:Activate()
			spill:Fire("TurnOn", "", 0)
		end
	end

	if config.glow and Config.GetBool(owner, "rm2_eyelight_glow") then
		for _, glowAttachment in ipairs(config.glow.attachments or {}) do
			local attachmentID = puppet:LookupAttachment(glowAttachment)
			if not attachmentID or attachmentID <= 0 then continue end

			local sprite = ents.Create("env_sprite")
			if not IsValid(sprite) then continue end

			Attach(puppet, sprite, glowAttachment)
			sprite:SetKeyValue("rendermode", 9)
			sprite:SetKeyValue("renderfx", 14)
			sprite:SetKeyValue("renderamt", config.glow.alpha or 204)
			sprite:SetKeyValue("scale", config.glow.scale or 0.4)
			sprite:SetKeyValue("model", config.glow.sprite or "sprites/glow04.vmt")
			sprite:SetKeyValue("rendercolor", ColorString(config.color))
			sprite:Spawn()
		end
	end
end

hook.Add("RM2_PuppetInitialize", "RM2.EyeLights", function(ply, costume, puppet, form)
	if form.rm2.eyeLights then
		EyeLights.Apply(puppet, ply, form.rm2.eyeLights)
	end
end)

-- Rebuild with the owner's new preferences, keeping whatever state is active.
hook.Add("RM2_ClientOptionChanged", "RM2.EyeLights", function(ply, name)
	if not string.StartWith(name, "rm2_eyelight_") then return end

	local form, costume = RM2.Pill.GetForm(ply)
	local puppet = form and costume:GetPuppet()
	if IsValid(puppet) and puppet.rm2EyeLightConfig then
		EyeLights.Apply(puppet, ply, puppet.rm2EyeLightConfig)
	end
end)
