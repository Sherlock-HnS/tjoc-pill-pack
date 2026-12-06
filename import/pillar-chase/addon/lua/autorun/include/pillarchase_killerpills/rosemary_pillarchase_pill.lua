AddCSLuaFile()


gentoi_attackfunctions_initialize({
    Name = "rosemary_defense_pcr",
    Function = function(ply, dmg)
        if SERVER then
            local endTime = ply:GetNW2Float("rosemary_SoulShiver_vfx", 0)

            if endTime >= CurTime() then
                dmg:SetDamage(dmg:GetDamage()*GetConVar("Nickpills_pillarchase_rosemaryy_soulshiver_damage_multiplyer"):GetFloat())
            end
        end
    end
})

if SERVER then
    util.AddNetworkString("rosemary_bodycolor_editor_closed")
    util.AddNetworkString("rosemary_bodycolor_editor_closed_Alt")
    util.AddNetworkString("rosemary_modify_entity")

    net.Receive("rosemary_bodycolor_editor_closed", function(_, ply)
        local ent = net.ReadEntity()
        local Float = net.ReadFloat()
        local Vector = net.ReadVector()

        if !IsValid(ply) or !IsValid(ent) then return end
        if ent:GetModel() ~= "models/nick/pillarchaserecode/rosemary.mdl" then return end

        ent:SetNW2Float("rosemary_bodygroupcolor_"..Float.. "R", Vector.x )
        ent:SetNW2Float("rosemary_bodygroupcolor_"..Float.. "G", Vector.y )
        ent:SetNW2Float("rosemary_bodygroupcolor_"..Float.. "B", Vector.z )
    end)

    net.Receive("rosemary_bodycolor_editor_closed_Alt", function(_, ply)
        local ent = net.ReadEntity()
        local Float = net.ReadFloat()
        local Vector = net.ReadVector()

        if !IsValid(ply) or !IsValid(ent) then return end
        if ent:GetModel() ~= "models/nick/pillarchaserecode/rosemary.mdl" then return end

        ent:SetNW2Float("rosemary_bodygroupcolor_alt_"..Float.. "R", Vector.x )
        ent:SetNW2Float("rosemary_bodygroupcolor_alt_"..Float.. "G", Vector.y )
        ent:SetNW2Float("rosemary_bodygroupcolor_alt_"..Float.. "B", Vector.z )
    end)


    local rosemary_colors = {
        [0] = {0.3843, 0.2902, 0.2078},       -- skin
        [1] = {0.0353, 0.2196, 0}, -- Skin
        [2] = {1, 0.3216, 0.5216}, -- Teeth
    }

    hook.Add("OnEntityCreated", "rosemary_bodycolor_check_spawn", function(ent)
        if !IsValid(ent) then return end

        timer.Simple(0, function()
            if !IsValid(ent) then return end
            if ent:GetModel() ~= "models/nick/pillarchaserecode/rosemary.mdl" then return end

            for i, v in pairs(rosemary_colors) do
                ent:SetNW2Float("rosemary_bodygroupcolor_" .. i .. "R", v[1])
                ent:SetNW2Float("rosemary_bodygroupcolor_" .. i .. "G", v[2])
                ent:SetNW2Float("rosemary_bodygroupcolor_" .. i .. "B", v[3])
            end
        end)
    end)


    local rosemary_wilting = {}

    function rosemary_wilting_affect(target)
        if not rosemary_wilting[target] then
            rosemary_wilting[target] = {
                duration = CurTime() + GetConVar("Nickpills_pillarchase_rosemaryy_wiltinghdamage"):GetFloat()/2,
                damagepersec = 1,
                tickspeed = 0.5,
                nexttick = CurTime()
            }

            target:SetNW2Float("rosemary_wilting_vfx", CurTime()+0.2)

            local effectdata = EffectData()
            effectdata:SetEntity(target)
            effectdata:SetOrigin(target:GetPos())

            util.Effect("rosemary_demonicessence_effect2", effectdata, true, true)

        else
            rosemary_wilting["duration"] = CurTime() + 6
        end
    end

    hook.Add("Think", "rosemary_wilting_affect", function()
        for ent, data in pairs(rosemary_wilting) do
            if !IsValid(ent) or data["duration"] <= CurTime() then
                rosemary_wilting[ent] = nil
                continue
            end

            if data.nexttick <= CurTime() then
                ent:TakeDamage(data.damagepersec)
                data.nexttick = CurTime() + data.tickspeed
            end
            ent:SetNW2Float("rosemary_wilting_vfx", CurTime()+0.2)
        end
    end)


    local rosemary_SoulShiver = {}

    function rosemary_SoulShiver_affect(target)
        if not GetConVar("Nickpills_pillarchase_rosemaryy_shouldsoulshiver"):GetBool() then return end
        if not rosemary_SoulShiver[target] then
            rosemary_SoulShiver[target] = {
                duration = CurTime() + GetConVar("Nickpills_pillarchase_rosemaryy_soulshiverduration"):GetFloat()
            }

            target:SetNW2Float("rosemary_SoulShiver_vfx", CurTime()+0.2)

            local effectdata = EffectData()
            effectdata:SetEntity(target)
            effectdata:SetOrigin(target:GetPos())

            util.Effect("rosemary_SoulShiver_effect2", effectdata, true, true)
        else

            rosemary_SoulShiver.duration = CurTime() + 13
        end
    end

    hook.Add("Think", "rosemary_SoulShiver_affect", function()
        for ent, data in pairs(rosemary_SoulShiver) do
            if !IsValid(ent) or data.duration <= CurTime() then
                rosemary_SoulShiver[ent] = nil
                continue
            end
            ent:SetNW2Float("rosemary_SoulShiver_vfx", CurTime()+0.2)
        end
    end)
else


    hook.Add("RenderScreenspaceEffects", "rosemary_SoulShiver_vfx", function()
        local ply = LocalPlayer()
        local ailookingvariable = ply:GetNW2Float("rosemary_SoulShiver_vfx")>= CurTime()-- or true

        ply.rosemary_SoulShiver_vfx_lerp = ply.rosemary_SoulShiver_vfx_lerp and Lerp(FrameTime()*6, ply.rosemary_SoulShiver_vfx_lerp, ailookingvariable and 1 or 0) or 0

        if ply.rosemary_SoulShiver_vfx_lerp >= 0.02 then
            DrawColorModify({
                ["$pp_colour_addr"] = 0,
                ["$pp_colour_addg"] = 0,
                ["$pp_colour_addb"] = 0,
                ["$pp_colour_brightness"] = 0 - 0.25* ply.rosemary_SoulShiver_vfx_lerp,
                ["$pp_colour_contrast"] = 1 + 0.25* ply.rosemary_SoulShiver_vfx_lerp,
                ["$pp_colour_colour"] = 1 - 0.25* ply.rosemary_SoulShiver_vfx_lerp,
                ["$pp_colour_mulr"] = 0,
                ["$pp_colour_mulg"] = 0,
                ["$pp_colour_mulb"] = 0
            })
        end

    end)
    hook.Add("PreDrawOutlines_nick_base", "rosemary_colorcode_pillarchase2recode", function()
        local ply = LocalPlayer()

        local ent = ply.pk_pill_ent

        local drgbase = false
        if isfunction(ply.DrG_IsPossessing) then
            if ply:DrG_IsPossessing() then
                drgbase = true
                ent = ply:DrG_Possessing()
            end
        end
        if not IsValid(ent) then return end
        if not ent.GetPuppet then return end
        if not IsValid(ent:GetPuppet()) then return end
        if not ent.formTable.gentoi_basepill then return end

        if not ent:GetNWBool("gent_gentoibase_hudpaint_loaded") then return end
        if not ent.gentoi_hud_pillloadin then 
            ent.gentoi_hud_pillloadin = true
            return
        end

        if ent:GetNW2Bool("rosemary_pcr_bool") then 
            local EntityTable1 = {}

            for i,ent2 in ipairs(entityTable_pillarchase_recode()) do
                if ent2:GetNW2Float("rosemary_wilting_vfx") > CurTime() or ent2:GetNW2Float("rosemary_screech_vfx") > CurTime() then table.insert(EntityTable1, ent2) end
            end

            if #EntityTable1 > 0 then
                nick_base_halo.Add( EntityTable1, Color(255,255,255,255), 2, true )
            end
        end
    end)

    local vignete = Material("icons/pillarchase/vignete.png")
    local SmokeMaterial = Material("particle/particle_smokegrenade")

    hook.Add("HUDPaint", "rosemary_wilting_hud", function()

        local ply = LocalPlayer()
        if not IsValid(ply) then return end

        ply.rosemary_wilting_vfx_lerp = ply.rosemary_wilting_vfx_lerp and Lerp( FrameTime() * 3, ply.rosemary_wilting_vfx_lerp, ply:GetNW2Float("rosemary_wilting_vfx") >= CurTime() and 1 or 0 ) or 0

        if ply.rosemary_wilting_vfx_lerp >= 0.02 then

            local intensity = ply.rosemary_wilting_vfx_lerp
            local w, h = ScrW(), ScrH()

            surface.SetMaterial(vignete)
            surface.SetDrawColor(0, 0, 0, 180 * intensity)
            surface.DrawTexturedRect(0, 0, w, h)

            render.SetMaterial(SmokeMaterial)

            ply.rosemary_wilting_smoke = ply.rosemary_wilting_smoke or {}

            if not ply.rosemary_wilting_smoke_next or CurTime() >= ply.rosemary_wilting_smoke_next then

                ply.rosemary_wilting_smoke_next = CurTime() + 0.045

                for i = 1, 2 do

                    local side = math.random(0, 1) == 0 and -1 or 1

                    table.insert(ply.rosemary_wilting_smoke, {
                        x = side == -1 and math.Rand(-80, 100) or math.Rand(w - 100, w + 80),
                        y = math.Rand(0, h),
                        size = math.Rand(100, 220),
                        alpha = math.Rand(35, 75),
                        speed = math.Rand(-25, 25),
                        drift = math.Rand(-12, 12),
                        life = CurTime() + math.Rand(2, 4),
                        side = side
                    })

                end

            end

            for k = #ply.rosemary_wilting_smoke, 1, -1 do

                local v = ply.rosemary_wilting_smoke[k]

                v.y = v.y + v.speed * FrameTime()
                v.x = v.x + v.drift * FrameTime()

                local remaining = v.life - CurTime()
                local fade = math.Clamp(remaining / 1.5, 0, 1)

                local alpha = v.alpha * intensity * fade

                surface.SetMaterial(SmokeMaterial)
                surface.SetDrawColor(190, 175, 125, alpha)

                surface.DrawTexturedRect(
                    v.x - v.size * 0.5,
                    v.y - v.size * 0.5,
                    v.size,
                    v.size
                )

                if remaining <= 0 then
                    table.remove(ply.rosemary_wilting_smoke, k)
                end

            end

        end

    end)


    local rosemary_bodycolor_preferences = {}

    if file.Exists("nickpills/rosemary_bodycolor_preferences3.json", "DATA") then
        rosemary_bodycolor_preferences = util.JSONToTable(file.Read("nickpills/rosemary_bodycolor_preferences3.json", "DATA")) or {}
    end

    local rosemarydrawfunction = function(self, ent)
        local frame = vgui.Create("DFrame")
        frame:SetTitle("")
        frame:SetSize(760, 760)
        frame:Center()
        frame:MakePopup()
        frame:SetSizable(true)

        frame.Paint = function(self, w, h)
            draw.RoundedBox(8, 0, 0, w, h, Color(28, 30, 36))
            draw.RoundedBoxEx(8, 0, 0, w, 40, Color(42, 45, 54), true, true, false, false)

            draw.SimpleText("rosemary  /  BODY COLOR EDITOR", "DermaDefaultBold", 16, 20, Color(240, 240, 245), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        ent.CurrentlyBeingEdited_pc2_rosemary = true

        local haloHook = "rosemaryBodycolorEditorHalo_" .. ent:EntIndex()

        hook.Add("PreDrawHalos", haloHook, function()
            if not IsValid(frame) or not IsValid(ent) then
                hook.Remove("PreDrawHalos", haloHook)
            
                if IsValid(ent) then ent.CurrentlyBeingEdited_pc2_rosemary = false end
                return
            end

            local pulse = (math.sin(CurTime() * 3) + 1) / 2

            halo.Add( {ent}, Color( 100 + pulse * 100, 80 + pulse * 80, 255, 255 ), 2 + pulse * 4, 2 + pulse * 4, 2, true, false )
        end)

        frame.OnClose = function(self)
            if !IsValid(ent) then return end
            hook.Remove("PreDrawHalos", haloHook)
            for i = 0, ent:GetNumBodyGroups() - 1 do
                local vector3 = ent["rosemary_bodygroupcolor_" .. i]

                if vector3 then
                    net.Start("rosemary_bodycolor_editor_closed")
                    net.WriteEntity(ent)
                    net.WriteFloat(i)
                    net.WriteVector(Vector(
                        vector3[1] or 1,
                        vector3[2] or 1,
                        vector3[3] or 1
                    ))
                    net.SendToServer()
                end

                local vector3 = ent["rosemary_bodygroupcolor_alt_" .. i]

                if vector3 then
                    net.Start("rosemary_bodycolor_editor_closed_Alt")
                    net.WriteEntity(ent)
                    net.WriteFloat(i)
                    net.WriteVector(Vector(
                        vector3[1] or 1,
                        vector3[2] or 1,
                        vector3[3] or 1
                    ))
                    net.SendToServer()
                end
            end

            ent.CurrentlyBeingEdited_pc2_rosemary = false
        end

        local preferences = vgui.Create("DPanel", frame)
        preferences:Dock(TOP)
        preferences:SetTall(216)
        preferences:DockMargin(10, 48, 10, 8)

        preferences.Paint = function(self, w, h)
            draw.RoundedBox(6, 0, 0, w, h, Color(38, 41, 49))
            draw.SimpleText("Preset Manager", "DermaDefaultBold", 12, 12, Color(240, 240, 245), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
            draw.SimpleText("Create presets, edit saved colors, or restore the original colors.", "DermaDefault", 12, 32, Color(175, 180, 192), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        local preferenceName = vgui.Create("DTextEntry", preferences)
        preferenceName:SetPos(12, 52)
        preferenceName:SetSize(220, 28)
        preferenceName:SetPlaceholderText("New preset name...")
        preferenceName:SetUpdateOnType(true)

        local preferenceList = vgui.Create("DComboBox", preferences)
        preferenceList:SetPos(242, 52)
        preferenceList:SetSize(220, 28)
        preferenceList:SetValue("Select a preset")

        local function StyleButton(button, color)
            button:SetTextColor(Color(245, 245, 250))

            button.Paint = function(self, w, h)
                local buttonColor = color

                if self:IsHovered() then
                    buttonColor = Color(math.min(color.r + 15, 255), math.min(color.g + 15, 255), math.min(color.b + 15, 255))
                end

                if not self:IsEnabled() then buttonColor = Color(65, 67, 74) end
                draw.RoundedBox(5, 0, 0, w, h, buttonColor)
            end
        end

        local function RefreshPresetList(selectedName)
            preferenceList:Clear()
            preferenceList:SetValue(selectedName or "Select a preset")

            for name in pairs(rosemary_bodycolor_preferences) do
                preferenceList:AddChoice(name)
            end

            if selectedName and rosemary_bodycolor_preferences[selectedName] then
                preferenceList:SetValue(selectedName)
            end
        end

        local function SavePresetFile()
            file.Write("nickpills/rosemary_bodycolor_preferences3.json", util.TableToJSON(rosemary_bodycolor_preferences, true))
        end

        local function GetCurrentColors()
            local colors = {}

            for i = 0, ent:GetNumBodyGroups() - 1 do
                local color = ent["rosemary_bodygroupcolor_" .. i] or {1, 1, 1}

                colors[tostring(i)] = {color[1], color[2], color[3]}
            end

            return colors
        end

        local colorHistory = {}
        local colorHistoryIndex = 0
        local applyingColorHistory = false

        local undoButton
        local redoButton

        local function UpdateHistoryButtons()
            if IsValid(undoButton) then
                undoButton:SetEnabled(colorHistoryIndex > 1)
            end

            if IsValid(redoButton) then
                redoButton:SetEnabled(colorHistoryIndex < #colorHistory)
            end
        end

        local function PushColorHistory()
            if not IsValid(ent) then return end

            local colors = GetCurrentColors()
            local previous = colorHistory[colorHistoryIndex]

            if previous then
                local identical = true

                for i = 0, ent:GetNumBodyGroups() - 1 do
                    local key = tostring(i)
                    local oldColor = previous[key]
                    local newColor = colors[key]

                    if not oldColor or not newColor or oldColor[1] ~= newColor[1] or oldColor[2] ~= newColor[2] or oldColor[3] ~= newColor[3] then
                        identical = false
                        break
                    end
                end

                if identical then return end
            end

            for i = #colorHistory, colorHistoryIndex + 1, -1 do
                colorHistory[i] = nil
            end

            colorHistory[#colorHistory + 1] = colors
            colorHistoryIndex = #colorHistory

            if #colorHistory > 100 then
                table.remove(colorHistory, 1)
                colorHistoryIndex = colorHistoryIndex - 1
            end

            UpdateHistoryButtons()
        end

        local scroll = vgui.Create("DScrollPanel", frame)
        scroll:Dock(FILL)
        scroll:DockMargin(10, 0, 10, 10)

        local scrollBar = scroll:GetVBar()
        scrollBar:SetWide(8)

        scrollBar.Paint = function(self, w, h)
            draw.RoundedBox(4, 0, 0, w, h, Color(32, 34, 40))
        end

        scrollBar.btnGrip.Paint = function(self, w, h)
            draw.RoundedBox(4, 0, 0, w, h, Color(90, 95, 110))
        end

        local sectionHeader = scroll:Add("DPanel")
        sectionHeader:Dock(TOP)
        sectionHeader:SetTall(55)
        sectionHeader:DockMargin(0, 0, 0, 8)

        sectionHeader.Paint = function(self, w, h)
            draw.RoundedBox(6, 0, 0, w, h, Color(38, 41, 49))

            draw.SimpleText("Bodygroup Colors", "DermaDefaultBold", 12, 17, Color(240, 240, 245), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
            draw.SimpleText("Choose an individual color for each bodygroup.","DermaDefault", 12, 37, Color(175, 180, 192), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
        end

        local mixers = {}

        for i = 0, ent:GetNumBodyGroups() - 1 do
            local bodygroupID = i

            local panel = scroll:Add("DPanel")
            panel:Dock(TOP)
            panel:SetTall(225)
            panel:DockMargin(0, 0, 0, 8)

            panel.Paint = function(self, w, h)
                draw.RoundedBox(6, 0, 0, w, h, Color(38, 41, 49))

                draw.RoundedBoxEx( 6, 0, 0, w, 36, Color(49, 53, 64), true, true, false, false )

                draw.SimpleText( "BODYGROUP  " .. bodygroupID, "DermaDefaultBold", 12, 18, Color(240, 240, 245), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
            end

            local bodygroupcolor = ent["rosemary_bodygroupcolor_" .. bodygroupID] or {1, 1, 1}

            local mixer = vgui.Create("DColorMixer", panel)
            mixer:Dock(FILL)
            mixer:DockMargin(10, 42, 10, 10)
            mixer:SetPalette(true)
            mixer:SetAlphaBar(false)
            mixer:SetWangs(true)

            mixer:SetColor( Color( bodygroupcolor[1] * 255, bodygroupcolor[2] * 255, bodygroupcolor[3] * 255 ))

            mixers[bodygroupID] = mixer

            mixer.ValueChanged = function(self, color)
                if not IsValid(ent) then return end

                ent["rosemary_bodygroupcolor_" .. bodygroupID] = { color.r / 255, color.g / 255, color.b / 255 }

                if not applyingColorHistory then PushColorHistory() end
            end
        end

        local function ApplyColors(colors, saveHistory)
            if not IsValid(ent) then return end

            applyingColorHistory = true

            for i = 0, ent:GetNumBodyGroups() - 1 do
                local bodygroupID = i
                local color = colors[i]

                if color then
                    ent["rosemary_bodygroupcolor_" .. bodygroupID] = { color[1], color[2], color[3] }

                    if IsValid(mixers[bodygroupID]) then
                        mixers[bodygroupID]:SetColor(Color( color[1] * 255, color[2] * 255, color[3] * 255 ))
                    end
                end
            end

            applyingColorHistory = false

            if saveHistory ~= false then
                PushColorHistory()
            end
        end

        PushColorHistory()

        local createButton = vgui.Create("DButton", preferences)
        createButton:SetPos(12, 90)
        createButton:SetSize(170, 28)
        createButton:SetText("Create New Preset")
        StyleButton(createButton, Color(55, 135, 95))

        local saveButton = vgui.Create("DButton", preferences)
        saveButton:SetPos(192, 90)
        saveButton:SetSize(170, 28)
        saveButton:SetText("Save Selected")
        StyleButton(saveButton, Color(65, 105, 175))

        local loadButton = vgui.Create("DButton", preferences)
        loadButton:SetPos(372, 90)
        loadButton:SetSize(170, 28)
        loadButton:SetText("Load Preset")
        StyleButton(loadButton, Color(65, 105, 175))

        local deleteButton = vgui.Create("DButton", preferences)
        deleteButton:SetPos(552, 90)
        deleteButton:SetSize(185, 28)
        deleteButton:SetText("Delete Selected")
        StyleButton(deleteButton, Color(165, 65, 70))

        local resetColorsButton = vgui.Create("DButton", preferences)
        resetColorsButton:SetPos(12, 126)
        resetColorsButton:SetSize(260, 28)
        resetColorsButton:SetText("Reset Bodygroup Colors")
        StyleButton(resetColorsButton, Color(115, 95, 155))

        undoButton = vgui.Create("DButton", preferences)
        undoButton:SetPos(282, 126)
        undoButton:SetSize(220, 28)
        undoButton:SetText("Undo  (Ctrl+Z)")
        StyleButton(undoButton, Color(95, 105, 145))

        redoButton = vgui.Create("DButton", preferences)
        redoButton:SetPos(512, 126)
        redoButton:SetSize(225, 28)
        redoButton:SetText("Redo  (Ctrl+Y)")
        StyleButton(redoButton, Color(95, 105, 145))

        undoButton.DoClick = function()
            if colorHistoryIndex <= 1 then return end

            colorHistoryIndex = colorHistoryIndex - 1

            ApplyColors(colorHistory[colorHistoryIndex], false)
            UpdateHistoryButtons()
        end

        redoButton.DoClick = function()
            if colorHistoryIndex >= #colorHistory then return end

            colorHistoryIndex = colorHistoryIndex + 1

            ApplyColors(colorHistory[colorHistoryIndex], false)
            UpdateHistoryButtons()
        end

        UpdateHistoryButtons()

        createButton.DoClick = function()
            if not IsValid(ent) then return end

            local name = string.Trim(preferenceName:GetValue())

            if name == "" then
                notification.AddLegacy("Enter a name for the new preset.",NOTIFY_ERROR,3)
                return
            end

            if rosemary_bodycolor_preferences[name] then
                Derma_Query(
                    "A preset with this name already exists. Overwrite it?",
                    "Overwrite Preset",
                    "Overwrite",
                    function()
                        if not IsValid(ent) then return end

                        rosemary_bodycolor_preferences[name] = GetCurrentColors()
                        SavePresetFile()
                        RefreshPresetList(name)
                        preferenceName:SetText("")
                    end,
                    "Cancel"
                )

                return
            end

            rosemary_bodycolor_preferences[name] = GetCurrentColors()

            SavePresetFile()
            RefreshPresetList(name)
            preferenceName:SetText("")
        end

        saveButton.DoClick = function()
            if not IsValid(ent) then return end

            local name = preferenceList:GetValue()

            if not rosemary_bodycolor_preferences[name] then
                notification.AddLegacy(
                    "Select an existing preset to edit.",
                    NOTIFY_ERROR,
                    3
                )
                return
            end

            Derma_Query(
                "Save your current bodygroup colors over '" .. name .. "'?",
                "Save Preset Changes",
                "Save Changes",
                function()
                    if not IsValid(ent) then return end

                    rosemary_bodycolor_preferences[name] = GetCurrentColors()

                    SavePresetFile()
                    RefreshPresetList(name)
                end,
                "Cancel"
            )
        end

        loadButton.DoClick = function()
            if not IsValid(ent) then return end

            local name = preferenceList:GetValue()
            local colors = rosemary_bodycolor_preferences[name]

            if not colors then
                notification.AddLegacy(
                    "Select a preset to load.",
                    NOTIFY_ERROR,
                    3
                )
                return
            end

            ApplyColors(colors)
        end

        deleteButton.DoClick = function()
            local name = preferenceList:GetValue()

            if not rosemary_bodycolor_preferences[name] then
                notification.AddLegacy(
                    "Select a preset to delete.",
                    NOTIFY_ERROR,
                    3
                )
                return
            end

            Derma_Query(
                "Are you sure you want to permanently delete '" .. name .. "'?",
                "Delete Preset",
                "Delete",
                function()
                    if not rosemary_bodycolor_preferences[name] then return end

                    rosemary_bodycolor_preferences[name] = nil

                    SavePresetFile()
                    RefreshPresetList()
                end,
                "Cancel"
            )
        end

        resetColorsButton.DoClick = function()
            if not IsValid(ent) then return end

            local colors = {
                [0] = {0.3843, 0.2902, 0.2078},       -- skin
                [1] = {0.0353, 0.2196, 0}, -- Skin
                [2] = {1, 0.3216, 0.5216}, -- Teeth 
            }

            Derma_Query(
                "Restore the original rosemary bodygroup colors?",
                "Reset Bodygroup Colors",
                "Reset Colors",
                function()
                    if not IsValid(ent) then return end

                    ApplyColors(colors)
                end,
                "Cancel"
            )
        end

        preferenceList.OnSelect = function(self, index, value)
            preferenceName:SetText(value)
        end

        frame:SetKeyboardInputEnabled(true)

        frame.OnKeyCodePressed = function(self, key)
            local ctrl = input.IsKeyDown(KEY_LCONTROL)
                or input.IsKeyDown(KEY_RCONTROL)

            local shift = input.IsKeyDown(KEY_LSHIFT)
                or input.IsKeyDown(KEY_RSHIFT)

            if not ctrl then return end

            if key == KEY_Z then
                if shift then
                    if IsValid(redoButton) then
                        redoButton:DoClick()
                    end
                else
                    if IsValid(undoButton) then
                        undoButton:DoClick()
                    end
                end
            elseif key == KEY_Y then
                if IsValid(redoButton) then
                    redoButton:DoClick()
                end
            end
        end

        RefreshPresetList()
    end


    net.Receive("rosemary_modify_entity", function()
        local ply = LocalPlayer()
        local ent = net.ReadEntity()

        if !IsValid(ply) then return end
        if !IsValid(ent) then return end

        rosemarydrawfunction(ent, ent)
    end)


    properties.Add("ragdoll_custom_property_rosemary", {
        MenuLabel = "Edit Bodycolor",
        Order = 1000,
        MenuIcon = "icon16/color_wheel.png",

        Filter = function(self, ent, ply)
            if not IsValid(ent) then return false end
            if ent:GetModel() ~= "models/nick/pillarchaserecode/rosemary.mdl" then return false end

            return true
        end,

        Action = function(self, ent)
            rosemarydrawfunction(self, ent)
        end,

        Receive = function(self, length, ply)
        end
    })


    hook.Add("PostDrawTranslucentRenderables", "rosemary_colorcode_pillarchase2recode", function()
        local ply = LocalPlayer()
        for _, ent in pairs(ents.FindByModel("models/nick/pillarchaserecode/rosemary.mdl")) do
            if not IsValid(ent) then continue end
            if ent:GetNoDraw() then continue end

            if not ent.CurrentlyBeingEdited_pc2_rosemary then
                for i = 0, 2 do
                    ent["rosemary_bodygroupcolor_" .. i] = {
                        ent:GetNW2Float("rosemary_bodygroupcolor_" .. i .. "R"),
                        ent:GetNW2Float("rosemary_bodygroupcolor_" .. i .. "G"),
                        ent:GetNW2Float("rosemary_bodygroupcolor_" .. i .. "B")
                    }
                end
            else
                ent.rosemary_bodygroupcolor_0 = ent.rosemary_bodygroupcolor_0 or rosemary_colors[0]
                ent.rosemary_bodygroupcolor_1 = ent.rosemary_bodygroupcolor_1 or rosemary_colors[1]
                ent.rosemary_bodygroupcolor_2 = ent.rosemary_bodygroupcolor_2 or rosemary_colors[2]
            end

            local bodygroups = {}

            for i = 0, 2 do
                bodygroups[i] = ent:GetBodygroup(i)
            end
            
            render.SetBlend(ent:GetColor().a / 255)

            -- skin
            render.SetColorModulation(unpack(ent.rosemary_bodygroupcolor_0))
            ent:DrawModel()
            ent:SetBodygroup(0, 1)

            -- Shirt
            render.SetColorModulation(unpack(ent.rosemary_bodygroupcolor_1))
            ent:DrawModel()
            ent:SetBodygroup(1, 1)

            render.SetColorModulation(unpack(ent.rosemary_bodygroupcolor_2))
            ent:DrawModel()
            ent:SetBodygroup(2, 1)

            render.SetColorModulation(1, 1, 1)
            render.SetBlend(1)

            for i = 0, 2 do
                ent:SetBodygroup(i, bodygroups[i])
            end

        end
    end)
end

--[[


]]

local preservedmats = {
    ["DemonicEssence"] = Material("icons/pillarchase/DemonicEssence.png"),
    ["DemonicShriek"] = Material("icons/pillarchase/DemonicShriek.png"),
    ["SoulTraversal"] = Material("icons/pillarchase/SoulTraversal.png"),
}

pk_pills.register('pill_pillarchaserecode_Rosemary', {

    printName='Rosemary',
    pc2_recode_pill = true,
    model="models/nick/pillarchaserecode/rosemary.mdl",
    Health = 900,
    
    modelScale='1',

    gentoi_basepill = true,
    noragdoll = false,
    muteSteps = true,
    type='ply',

    anims={
        default={
            idle="idle",
            run="run",
            walk="walk",
            glide="idle",
            KillAnim = "KillAnim",
            NoSpirt="NoSpirt",
        },
        animrates={
            walk= function(ent)
                return GetConVar("Nickpills_pillarchase_walkframes"):GetBool() and ent:GetPillUser():GetVelocity():Length()/75*2 or 2
            end,
            run= function(ent)
                return GetConVar("Nickpills_pillarchase_walkframes"):GetBool() and ent:GetPillUser():GetVelocity():Length()/500*1 or 1
            end,
        },
        ShouldMoveRotate_lerpspeed={
            idle= function(ent) 
                if ent:GetNW2Bool("rosemary_demonicshriek_hold_ability") then return 12 end
                return 6
            end,
            run= function(ent)
                if ent:GetNW2Bool("rosemary_demonicshriek_hold_ability") then return 12 end
                return 6
            end,
            walk= function(ent)
                if ent:GetNW2Bool("rosemary_demonicshriek_hold_ability") then return 12 end
                return 6
            end,
        },
        ShouldMoveRotate={
            StaticBosisStart= function(ent)
                return 'assignedagnles'
            end,
            idle= function(ent) 
                if ent:GetNW2Bool("rosemary_demonicshriek_hold_ability") then return "shiftlock" end
                if ent:GetPillUser():IsOnGround() then
                    return 'notanything'
                else
                    return 'notshftlock'
                end
            end,
            run= function(ent)
                if ent:GetNW2Bool("rosemary_demonicshriek_hold_ability") then return "shiftlock" end
                return 'notshftlock'
            end,
            walk= function(ent)
                if ent:GetNW2Bool("rosemary_demonicshriek_hold_ability") then return "shiftlock" end
                return 'notshftlock'
            end,
        },

        ShouldAlternate={
            run= function(ent)
                if IsValid(ent:GetNW2Entity("Rosemary_outofbody_entity")) then return "NoSpirt_loop" end
            end,
            walk= function(ent)
                if IsValid(ent:GetNW2Entity("Rosemary_outofbody_entity")) then return "NoSpirt_loop" end
            end,
            idle= function(ent)
                if IsValid(ent:GetNW2Entity("Rosemary_outofbody_entity")) then return "NoSpirt_loop" end
            end,
        },
    },

    gentoi_basepill_camtable = function(ply,ent)
        local basetable =  {
            startoffset = Vector(30,0,0),  -- left-up, front-back, up-down
            dist=110,
            fov = ply:GetInfoNum("gentoipills_basefov", 80),
            id = 0,
            transition = 0.85,
            bonecenter = "Head",
            cameraentity = ent:GetPuppet(),
            targetviewentity = nil
        }
        --Rosemary_outofbody_entityRosemary_outofbody_entity
        if IsValid(ent:GetNW2Entity("Rosemary_outofbody_entity")) then
            if ent:IsNextBot() then
                basetable["startoffset"] = Vector(5,0,5)
                basetable["id"] = 1
                basetable["transition"] = 0.85
                basetable["dist"] = 90
                basetable["bonecenter"] = nil
                basetable["cameraentity"] = ent:GetNW2Entity("Rosemary_outofbody_entity")
            else
                --[[]]
                basetable["startoffset"] = Vector(5,0,5)
                basetable["id"] = 1
                basetable["transition"] = 0.85
                basetable["dist"] = 90
                basetable["bonecenter"] = nil
                basetable["cameraentity"] = ent:GetNW2Entity("Rosemary_outofbody_entity")
                basetable["targetviewentity"] = ent:GetNW2Entity("Rosemary_outofbody_entity")
                --print(ply:GetViewEntity() == ent:GetNW2Entity("Rosemary_outofbody_entity"))
            end
        end

        return basetable
    end,

    movePoseMode="xy",

    aim={
        xPose="aim_yaw",
        yPose="aim_pitch",
        nocrosshair = true
    },  
    
    nick_pcr_basepill_ui_abilityicons = {
        [1] = {
            shouldappear = function(e,uselessvar,ply,ent)
                return true
            end,
            icons = function(uselessvar,ply,ent)
                return preservedmats["DemonicEssence"]
            end,
            keybind = function(uselessvar,ply,ent)
                local input2 = ply:GetInfoNum("Nickpills_pillarchase_rosemary_keybind_DemonicEssence", KEY_R)
                local name = input.GetKeyName(input2)
                return string.upper(name)
            end,
            cooldown = function(uselessvar,ply,ent)
                return ent:GetNW2Float("rosemary_DemonicEssence_cd")
            end,
            maximumcooldown = function(uselessvar,ply,ent)
                return ent:GetNWFloat("rosemary_DemonicEssence_cd_duration")
            end,
            Name = "Demonic Essence",
            survivor = false,
            font = "CreditsText",
        },
        [2] = {
            shouldappear = function(e,uselessvar,ply,ent)
                return true
            end,
            icons = function(uselessvar,ply,ent)
                return preservedmats["DemonicShriek"]
            end,
            keybind = function(uselessvar,ply,ent)
                local input2 = ply:GetInfoNum("Nickpills_pillarchase_rosemary_keybind_DemonicShriek", 108)
                local name = input.GetKeyName(input2)
                return string.upper(name)
            end,
            cooldown = function(uselessvar,ply,ent)
                return ent:GetNW2Float("rosemary_DemonicShriek_cd")
            end,
            maximumcooldown = function(uselessvar,ply,ent)
                return ent:GetNW2Float("rosemary_DemonicShriek_cd_duration")
            end,
            Name = "Demonic Shriek",
        },
        [3] = {
            shouldappear = function(e,uselessvar,ply,ent)
                return true
            end,
            icons = function(uselessvar,ply,ent)
                return preservedmats["SoulTraversal"]
            end,
            keybind = function(uselessvar,ply,ent)
                local input2 = ply:GetInfoNum("Nickpills_pillarchase_rosemary_keybind_SoulTraversal", KEY_F)
                local name = input.GetKeyName(input2)
                return string.upper(name)
            end,
            cooldown = function(uselessvar,ply,ent)
                return ent:GetNW2Float("rosemary_SoulTraversal_cd")
            end,
            maximumcooldown = function(uselessvar,ply,ent)
                return ent:GetNW2Float("rosemary_SoulTraversal_cd_duration")
            end,
            Name = "Soul Traversal",
        },
    },

    --[[
    nick_pcr_basepill_horizontalbar = {
        ["RageMetr"] = {
            ["Active"] = function(e,ply,ent) return true end,
            ["Name"] = "Rage Meter",
            ["NormalBar"] = {
                ["Color"] = function(e,ply,ent) return Color(255, 255, 255, 255) end,
                ["Factor"] = function(e,ply,ent) return 0 end,
            }
        }
    },
    ]]

    gentoi_basepill_event = function(ply, ent, event)
        if event == "Step" then

            local sequence = ent:GetPuppet():GetSequence()
            local animName = ent:GetPuppet():GetSequenceName(sequence)

            Gentoi_AdvancedPillSound(
                {
                    stringe = "pillarchaserecode/rosemary/step"..math.random(1,2)..".wav",
                    pitchPercent = 100,
                    volume = 0.75,
                    soundLevel = 90
                },
                ent
            )

        end
    end,

    gentoi_basepill_settingsinit = function(ply, ent)
        ent.nick_pc2_settingsapplied_state1 = 1
        if SERVER then

            ent.Nickpills_pillarchase_rosemary_health_rosemary = GetConVar("Nickpills_pillarchase_rosemary_health_rosemary"):GetFloat()

            -- base stats
            ent.Nickpills_pillarchase_rosemary_walk_normal = GetConVar("Nickpills_pillarchase_rosemary_walk_normal"):GetFloat()
            ent.Nickpills_pillarchase_rosemary_run_normal = GetConVar("Nickpills_pillarchase_rosemary_run_normal"):GetFloat()
            ent.Nickpills_pillarchase_rosemaryy_crawl_normal = GetConVar("Nickpills_pillarchase_rosemaryy_crawl_normal"):GetFloat()
            ent.Nickpills_pillarchase_rosemary_jumppower_normal = GetConVar("Nickpills_pillarchase_rosemary_jumppower_normal"):GetFloat()

            ent.Nickpills_pillarchase_rosemaryy_outofbodyspeed = GetConVar("Nickpills_pillarchase_rosemaryy_outofbodyspeed"):GetFloat()

            -- m1 damage
            ent.Nickpills_pillarchase_rosemaryy_m1damage = GetConVar("Nickpills_pillarchase_rosemaryy_m1damage"):GetFloat()
            ent.Nickpills_pillarchase_rosemaryy_screechdamage = GetConVar("Nickpills_pillarchase_rosemaryy_screechdamage"):GetFloat()

            -- speed boost
            ent.Nickpills_pillarchase_rosemaryy_shouldspeedboost = GetConVar("Nickpills_pillarchase_rosemaryy_shouldspeedboost"):GetBool()
            ent.Nickpills_pillarchase_rosemaryy_speedboostduration = GetConVar("Nickpills_pillarchase_rosemaryy_speedboostduration"):GetFloat()
            ent.Nickpills_pillarchase_rosemaryy_speedboostmultiplyer = GetConVar("Nickpills_pillarchase_rosemaryy_speedboostmultiplyer"):GetFloat()

            -- speed boost
            ent.Nickpills_pillarchase_rosemaryy_shouldsoulshiver = GetConVar("Nickpills_pillarchase_rosemaryy_shouldsoulshiver"):GetBool()
            ent.Nickpills_pillarchase_rosemaryy_soulshiverduration = GetConVar("Nickpills_pillarchase_rosemaryy_soulshiverduration"):GetFloat()
            ent.Nickpills_pillarchase_rosemaryy_soulshiver_damage_multiplyer = GetConVar("Nickpills_pillarchase_rosemaryy_soulshiver_damage_multiplyer"):GetFloat()

            -- outofbody
            ent.Nickpills_pillarchase_rosemaryy_shouldSoulTraversal = GetConVar("Nickpills_pillarchase_rosemaryy_shouldSoulTraversal"):GetBool()
            ent.Nickpills_pillarchase_rosemaryy_SoulTraversal_cd = GetConVar("Nickpills_pillarchase_rosemaryy_SoulTraversal_cd"):GetFloat()
            ent.Nickpills_pillarchase_rosemaryy_SoulTraversal_staminadrain_multiplyer = GetConVar("Nickpills_pillarchase_rosemaryy_SoulTraversal_staminadrain_multiplyer"):GetFloat()
            ent.Nickpills_pillarchase_rosemaryy_speedboost_shouldgrantspeedboost = GetConVar("Nickpills_pillarchase_rosemaryy_speedboost_shouldgrantspeedboost"):GetBool()

            -- DemonicEssence
            ent.Nickpills_pillarchase_rosemaryy_shouldDemonicEssence = GetConVar("Nickpills_pillarchase_rosemaryy_shouldDemonicEssence"):GetBool()
            ent.Nickpills_pillarchase_rosemaryy_DemonicEssence_cd = GetConVar("Nickpills_pillarchase_rosemaryy_DemonicEssence_cd"):GetFloat()
            ent.Nickpills_pillarchase_rosemaryy_DemonicEssence_staminadrain_multiplyer = GetConVar("Nickpills_pillarchase_rosemaryy_DemonicEssence_staminadrain_multiplyer"):GetFloat()
            ent.Nickpills_pillarchase_rosemaryy_DemonicEssence_range_multiplyer = GetConVar("Nickpills_pillarchase_rosemaryy_DemonicEssence_range_multiplyer"):GetFloat()
            ent.Nickpills_pillarchase_rosemaryy_DemonicEssence_shouldgrantspeedboost = GetConVar("Nickpills_pillarchase_rosemaryy_DemonicEssence_shouldgrantspeedboost"):GetBool()

            -- DemonicShriek
            ent.Nickpills_pillarchase_rosemaryy_shouldDemonicShriek = GetConVar("Nickpills_pillarchase_rosemaryy_shouldDemonicShriek"):GetBool()
            ent.Nickpills_pillarchase_rosemaryy_DemonicShriek_cd = GetConVar("Nickpills_pillarchase_rosemaryy_DemonicShriek_cd"):GetFloat()
            ent.Nickpills_pillarchase_rosemaryy_DemonicShriek_staminadrain_multiplyer = GetConVar("Nickpills_pillarchase_rosemaryy_DemonicShriek_staminadrain_multiplyer"):GetFloat()
            ent.Nickpills_pillarchase_rosemaryy_DemonicShriek_shouldgrantspeedboost = GetConVar("Nickpills_pillarchase_rosemaryy_DemonicShriek_shouldgrantspeedboost"):GetBool()
            ent.Nickpills_pillarchase_rosemaryy_DemonicShriek_shockwave_decay_multiplyer = GetConVar("Nickpills_pillarchase_rosemaryy_DemonicShriek_shockwave_decay_multiplyer"):GetFloat()
            ent.Nickpills_pillarchase_rosemaryy_DemonicShriek_shockwave_sizeincrease_multiplyer = GetConVar("Nickpills_pillarchase_rosemaryy_DemonicShriek_shockwave_sizeincrease_multiplyer"):GetFloat()

        end

    end,

    gentoi_basepill_init=function(ply,ent,puppet)
        ent.formTable.gentoi_basepill_settingsinit(ply,ent,puppet)

        if SERVER then
            local health = ent.Nickpills_pillarchase_rosemary_health_rosemary or 100
            ply:SetMaxHealth(health)
            ply:SetHealth(health)

            ent.rosemary_pillarchase_speedboost = {}

            ent.Rosemary_speedboost_function = function()
                if not ent.Nickpills_pillarchase_rosemaryy_shouldspeedboost then return end
                table.insert(ent.rosemary_pillarchase_speedboost, {
                    ["Duration"] = CurTime()+ent.Nickpills_pillarchase_rosemaryy_speedboostduration,
                    ["SpeedBoostMultiplyer"] = ent.Nickpills_pillarchase_rosemaryy_speedboostmultiplyer
                })

                local effectdata = EffectData()
                effectdata:SetOrigin(ent:GetPos() + Vector(0,0,40))
                effectdata:SetEntity(ent)

                util.Effect("rosemary_speedboost_effect", effectdata)

                Gentoi_AdvancedPillSound(
                    {
                        stringe = "pillarchaserecode/rosemary/speedboost.wav",
                        pitchPercent = 100,
                        volume = 1,
                        soundLevel = 87
                    },
                    ent
                )

                ent:SetNW2Float("Rosemary_royal_speedboostduration", CurTime()+ent.Nickpills_pillarchase_rosemaryy_speedboostduration)

            end

            ent:SetNW2Bool("rosemary_pcr_bool", true)
        end

        if SERVER then
            ply:SetNW2String("gentoi_chasemusic_audio","pillarchaserecode/rosemary/RoseChaseRecode.wav")


            ply.Gentoi_AttacterCustomFunction = function(table1, table2)
                if !IsValid(ent) then return end

                local entityfall = table2[1]
                local dmg = table2[2]

                if not ent:GetNW2Bool("InSwing_agatha") then return end
                if ent:GetNW2Bool("InSwing_agatha_nokillanim") then return end

                if entityfall:IsPlayer() or entityfall:IsNPC() or entityfall:IsNextBot() then else return end

                if !IsValid(entityfall) then return end
                if entityfall:Health() - dmg:GetDamage()*1 <= 0.1 then
                    dmg:SetDamage(0)
                    ent:PillAnim('KillAnim')

                    Gentoi_AdvancedPillSound(
                        {
                            stringe = "pillarchaserecode/rosemary/killanim_rosemary.wav",
                            pitchPercent = 100,
                            volume = 1,
                            soundLevel = 87
                        },
                        ent
                    )

                    local jumpscare_entity = entityfall
                    gentoi_targetcamerahandling_cam({
                        ["ply"] = ply,
                        ["ent"] = ent,
                        ["target"] = jumpscare_entity,
                        ["OnStartFunction"] = function()


                            local anim = ent:GetPuppet():LookupSequence("KillAnim")
                            local duration = ent:GetPuppet():SequenceDuration(anim)/1

                            ent.jumpscare_entity = jumpscare_entity
                            ent.entitylastpos = jumpscare_entity:GetPos()
                            ent.entitylastang = jumpscare_entity:GetAngles()

                            ply:SetNWFloat("DisablePlayerMovement_duringjumpscare_pcr", duration+CurTime())
                            jumpscare_entity:SetNWFloat("DisablePlayerMovement_duringjumpscare_pcr", duration+CurTime())
                            ent.IsInJumpscare = CurTime() + duration

                            local last = CurTime()+duration + 1
                            local flung = CurTime()+duration - 0.25
                            local plyvelocity = jumpscare_entity:GetVelocity()
                            local enemyragdoll = CreateRagdolLCharacter_pills_gent({
                                target = jumpscare_entity,
                                host = jumpscare_entity,
                                shouldntdraw = true,

                                shouldremove = function(createfakeragdoll)
                                    if not IsValid(createfakeragdoll) then return true end
                                    if not IsValid(jumpscare_entity) then return true end

                                    if last <= CurTime() then return true end
                                    return false
                                end,

                                shoulddocustomfunction = function(createfakeragdoll)
                                    if not IsValid(createfakeragdoll) then return end
                                    if not IsValid(ent) then return end
                                    if not IsValid(ent:GetPuppet()) then return end

                                    local puppet = ent:GetPuppet()

                                    if flung > CurTime() then
                                        local hand = puppet:LookupBone("Camera")
                                        if hand then
                                            local handpos, handang = puppet:GetBonePosition(hand)

                                            if handpos and handang then


                                                local headPhys
                                                for i = 0, createfakeragdoll:GetPhysicsObjectCount() - 1 do
                                                    local phys = createfakeragdoll:GetPhysicsObjectNum(i)
                                                    if IsValid(phys) then
                                                        local boneIndex = createfakeragdoll:TranslatePhysBoneToBone(i)
                                                        local boneName = createfakeragdoll:GetBoneName(boneIndex) or ""

                                                        if string.find(string.lower(boneName), "head", 1, true) then
                                                            headPhys = phys
                                                            break
                                                        end
                                                    end
                                                end
                                                if not IsValid(headPhys) then headPhys = createfakeragdoll:GetPhysicsObject() end

                                                handang:RotateAroundAxis(handang:Up(), 90)

                                                headPhys:SetPos(handpos)
                                                headPhys:SetAngles(handang)
                                                headPhys:SetVelocityInstantaneous(vector_origin)
                                                headPhys:Wake()
                                            end
                                        end
                                    else
                                        if not createfakeragdoll.GentoiHasBeenFlung then

                                            createfakeragdoll.GentoiHasBeenFlung = true

                                            local direction = puppet:GetForward()
                                            local velocity = direction * 1000 + Vector(0, 0, 150)

                                            for i = 0, createfakeragdoll:GetPhysicsObjectCount() - 1 do
                                                local physobj = createfakeragdoll:GetPhysicsObjectNum(i)

                                                if IsValid(physobj) then
                                                    physobj:EnableMotion(true)
                                                    physobj:Wake()
                                                    physobj:SetVelocity(velocity + plyvelocity)
                                                end
                                            end
                                        end
                                    end
                                end
                            })

                            timer.Simple(duration-2.7, function() if !IsValid(ent) then return end if !IsValid(jumpscare_entity) then return end
                                gentoi_targetcamerahandling_cam({
                                    ["ply"] = ply,
                                    ["ent"] = ent,
                                    ["target"] = jumpscare_entity,
                                    ["OnEndFunction"] = function()
                                        if !IsValid(jumpscare_entity) or !IsValid(ent) then return end
                                        local pos = ent.entitylastpos
                                        local ang = ent.entitylastang

                                        local tr = util.TraceHull({
                                            start = pos,
                                            endpos = pos,
                                            mins = jumpscare_entity:OBBMins(),
                                            maxs = jumpscare_entity:OBBMaxs(),
                                            filter = jumpscare_entity,
                                            mask = MASK_SOLID
                                        })

                                        if tr.StartSolid or tr.AllSolid then
                                            local directions = {
                                                Vector(1, 0, 0),
                                                Vector(-1, 0, 0),
                                                Vector(0, 1, 0),
                                                Vector(0, -1, 0),
                                                Vector(0, 0, 1),
                                                Vector(0, 0, -1)
                                            }

                                            for _, dir in ipairs(directions) do
                                                local testPos = pos + dir * 20

                                                local test = util.TraceHull({
                                                    start = testPos,
                                                    endpos = testPos,
                                                    mins = jumpscare_entity:OBBMins(),
                                                    maxs = jumpscare_entity:OBBMaxs(),
                                                    filter = jumpscare_entity,
                                                    mask = MASK_SOLID
                                                })

                                                if not test.StartSolid and not test.AllSolid then
                                                    pos = testPos
                                                    break
                                                end
                                            end
                                        end

                                        --jumpscare_entity:SetPos(pos)
                                        --jumpscare_entity:SetAngles(ang)
                                        if jumpscare_entity:IsPlayer() then
                                            jumpscare_entity:Kill(ply)
                                        else
                                            jumpscare_entity:SetHealth(0)
                                            for i=1,10 do
                                                if !IsValid(jumpscare_entity) then break end
                                                jumpscare_entity:TakeDamage(1, ply)
                                            end
                                        end
                                        ent.jumpscare_entity = nil
                                    end,
                                    ["Toggle"] = false
                                })
                            end)
                        end,
                        ["OnRemoveFunction"] = function()
                            ent.jumpscare_entity = nil
                            if !IsValid(jumpscare_entity) then return end
                        end,
                        ["OnEndFunction"] = nil,
                        ["Toggle"] = true
                    })
                end
            end

        else
            if ply == LocalPlayer() then
                --CinemaBarEnable_gentoi(100)
            end
        end
    end,

    gentoi_basepill_onremove=function(ply,ent,puppet)
        if IsValid(ply) then
            ply:RemoveFlags(FL_NOTARGET)
            if SERVER then
                if ply.SetViewEntity then ply:SetViewEntity(nil) end
            end
        end
    end,


    gentoi_basepill_think = function(ply, ent)
        if not ent.nick_pc2_settingsapplied_state1 then return end
        if CLIENT then
            if not ent.SetChaseMusicInitilize_agatha_gentoi then
                ent.SetChaseMusicInitilize_agatha_gentoi = true
                ply.Gentoi_Chasemusic_shouldplay_killer = function(plye, currentenemy)
                    if !IsValid(ent) then return end
                    return false
                end
                ply.Gentoi_Chasemusic_shouldplay = function(plye, currentenemy)
                    if !IsValid(ent) then return end
                    return false
                end
            end
        end
        if SERVER then
            if ply.SetViewOffset then ply:SetViewOffset(Vector(0,0,90)) end
            local puppet = ent:GetPuppet()
            local speed = {
                ['walk'] = ent.Nickpills_pillarchase_rosemary_walk_normal,
                ['run'] = ent.Nickpills_pillarchase_rosemary_run_normal,
                ['ducked'] = ent.Nickpills_pillarchase_rosemaryy_crawl_normal,
                ['jumppower'] = ent.Nickpills_pillarchase_rosemary_jumppower_normal
            }

            local done = 0

            ent:SetNW2Float("rosemary_royal_speedboost_count", #ent.rosemary_pillarchase_speedboost)

            for i,v in ipairs(ent.rosemary_pillarchase_speedboost) do
                if v.Duration >= CurTime() then
                    done = done + 1

                    local multiplier = v["SpeedBoostMultiplyer"]
                    local reduction = 1 / (done ^ 2.5)

                    speed['run'] = speed['run'] * (1 + (multiplier - 1) * reduction)
                else
                    table.remove(ent.rosemary_pillarchase_speedboost, i)
                end
            end

            if IsValid(ply) and IsValid(ent) then
                ply:SetWalkSpeed(math.Clamp(speed.walk,1,1e9))
                ply:SetRunSpeed(math.Clamp(speed.run,1,1e9))
                ply:SetCrouchedWalkSpeed(math.Clamp(speed.ducked,1,1e9))
                ply:SetJumpPower(math.Clamp(speed.jumppower,0,1e9))
            end

            local outofbody_entity = ent:GetNW2Entity("Rosemary_outofbody_entity") --Rosemary_outofbody_entityRosemary_outofbody_entity

            if IsValid(outofbody_entity) then
                if not ent.outofbody_entity then
                    ent.outofbody_entity = true
                end
                if ply.SetViewEntity then 
                    ply:SetViewEntity(outofbody_entity)
                else
                    if ply:IsNextBot() and ply:IsPossessed() then
                        ply:GetPossessor():GetViewEntity(outofbody_entity)
                    end
                end
            else
                if ent.outofbody_entity then
                    ent.outofbody_entity = false
                    if ply.SetViewEntity then ply:SetViewEntity(nil) 
                    else
                        if ply:IsNextBot() and ply:IsPossessed() then
                            ply:GetPossessor():GetViewEntity(nil)
                        end
                    end
                end
            end

            if IsValid(outofbody_entity) then
                local phys = outofbody_entity:GetPhysicsObject()
                if not IsValid(phys) then return end

                if phys:IsGravityEnabled() then
                    phys:EnableGravity(false)
                end

                local options = {
                    speed = ent.Nickpills_pillarchase_rosemaryy_outofbodyspeed,
                }

                -- Lateral Movement
                local move = Vector(0, 0, 0)


                local rotatedAngle = outofbody_entity:GetAngles()
                local aim = Angle(0, ply:EyeAngles().y, 0)

                if ply:IsPlayer() or (ply:IsNextBot() and ply:IsPossessed()) then
                    if (ply:IsNextBot() and ply:IsPossessed()) then
                        local angle = ply:GetEyeTrace().Normal:Angle()
                        aim = Angle(0, angle.y, 0)
                        aim.p = math.Clamp(angle.p, -80, 80)
                    else
                        aim.p = math.Clamp(ply:EyeAngles().p, -80, 80)
                    end
                    if ply:KeyDown(IN_FORWARD) then
                        move = move + rotatedAngle:Forward() * options.speed
                    elseif ply:KeyDown(IN_BACK) then
                        move = move - rotatedAngle:Forward() * options.speed
                    end

                    if ply:KeyDown(IN_MOVERIGHT) then
                        move = move + rotatedAngle:Right() * options.speed
                    elseif ply:KeyDown(IN_MOVELEFT) then
                        move = move - rotatedAngle:Right() * options.speed
                    end

                elseif ply:IsNextBot() then 
                    move = ent:GetNW2Vector("Rosemary_soultraversal_movevector"):GetNormalized() * options.speed
                end


                phys:AddVelocity(move - phys:GetVelocity() * .05)

                if ply:IsPlayer() or (ply:IsNextBot() and ply:IsPossessed()) then
                    local localAim = outofbody_entity:WorldToLocalAngles(aim)

                    local moveAng = Vector(0, 0, 0)
                    moveAng.y = localAim.p * 9
                    moveAng.z = localAim.y * 9
                    moveAng.x = localAim.r * 9

                    phys:AddAngleVelocity(-phys:GetAngleVelocity() + moveAng)

                end


                outofbody_entity.TableOfEntitiesTouched_rosemary = outofbody_entity.TableOfEntitiesTouched_rosemary or {}
                outofbody_entity.TableOfEntitiesTouched_rosemary_ammount = outofbody_entity.TableOfEntitiesTouched_rosemary_ammount or 0
                ent:SetNW2Float("rosemary_outsideofbody_meter", math.Clamp(ent:GetNW2Float("rosemary_outsideofbody_meter")-0.12 * ent.Nickpills_pillarchase_rosemaryy_SoulTraversal_staminadrain_multiplyer, 0, 100) )
                if ent:GetNW2Float("rosemary_outsideofbody_meter") <= 0 then
                    if ent.Nickpills_pillarchase_rosemaryy_speedboost_shouldgrantspeedboost then

                        timer.Simple(0.75,function() if !IsValid(ent) then return end
                            for i=1,outofbody_entity.TableOfEntitiesTouched_rosemary_ammount do
                                ent:Rosemary_speedboost_function()
                            end
                        end)
                    end

                    local CD = ent.Nickpills_pillarchase_rosemaryy_SoulTraversal_cd
                    ent:SetNW2Float("rosemary_SoulTraversal_cd", CurTime() + CD)
                    ent:SetNWFloat("rosemary_SoulTraversal_cdd_duration", CD)

                    Gentoi_AdvancedPillSound(
                        {
                            stringe = "pillarchaserecode/rosemary/OutOfBodyEnd.wav",
                            pitchPercent = 100,
                            volume = 1,
                            soundLevel = 87
                        },
                        ent
                    )

                    outofbody_entity:Remove()
                else

                    local attackPos = outofbody_entity:GetPos()

                    local range = 130

                    for _, ent2 in pairs(ents.FindInSphere(attackPos, range )) do
                        if (ent2:IsPlayer() or ent2:IsNextBot() or ent2:IsNPC()) and ent2:Health() >= 0.1 then
                            if ent2 == ply then continue end
                            if ent2:IsPlayer() and ent2:Team() == TEAM_SPECTATOR then continue end
                            if bit.band(ent2:GetFlags(), FL_NOTARGET) ~= 0 then continue end

                            if not ConsideredAsEnemy_basepills(ply, ent, ent2) then continue end

                            if outofbody_entity.TableOfEntitiesTouched_rosemary[ent2] then continue end

                            outofbody_entity.TableOfEntitiesTouched_rosemary[ent2] = true
                            outofbody_entity.TableOfEntitiesTouched_rosemary_ammount = outofbody_entity.TableOfEntitiesTouched_rosemary_ammount + 1

                            Gentoi_AdvancedPillSound(
                                {
                                    stringe = "pillarchaserecode/rosemary/touch.wav",
                                    pitchPercent = 100,
                                    volume = 1,
                                    soundLevel = 87
                                },
                                outofbody_entity
                            )
                            rosemary_SoulShiver_affect(ent2)
                        end
                    end

                end
            end

            if ent:GetNW2Bool("InSwing_agatha") then
                if not ent.InSwing_agatha_bool then
                    ent.InSwing_agatha_bool = true
                end
                local nearest
                local nearestDist = math.huge

                local attackPos = ent:GetPuppet():GetPos() + ent:GetPuppet():GetUp()*40 + ent:GetPuppet():GetForward()*40

                local range = 125

                for _, ent2 in pairs(ents.FindInSphere(attackPos, range )) do
                    if (ent2:IsPlayer() or ent2:IsNextBot() or ent2:IsNPC()) and ent2:Health() >= 0.1 then
                        if ent2 == ply then continue end
                        if ent2:IsPlayer() and ent2:Team() == TEAM_SPECTATOR then continue end
                        if bit.band(ent2:GetFlags(), FL_NOTARGET) ~= 0 then continue end

                        if not ConsideredAsEnemy_basepills(ply, ent, ent2) then continue end

                        if IsValid(ent2) then
                            local dist = ent:GetPos():DistToSqr(ent2:GetPos())

                            if dist < nearestDist then
                                nearestDist = dist
                                nearest = ent2
                            end
                        end
                    end
                end

                if IsValid(nearest) then
                    ent:SetNW2Entity("InSwing_agatha_entity", nearest)
                else
                    ent:SetNW2Entity("InSwing_agatha_entity", NULL)
                end
            else
                if ent.InSwing_agatha_bool then
                    ent.InSwing_agatha_bool = false
                end
                ent:SetNW2Entity("InSwing_agatha_entity", NULL)
            end


            if ent:GetNW2Bool("rosemary_essence_ability") then
                if not ent.rosemary_essence_ability_bool then
                    ent.rosemary_essence_ability_bool = true
                end
                if ent:GetNW2Float("rosemary_essence_ability_meter") <= 0 then
                    ent:SetNW2Bool("rosemary_essence_ability", false)
                    ent:GetPuppet():SetNW2Bool("rosemary_essence_ability_staminadrain", false)
                end
                ent:SetNW2Float("rosemary_essence_ability_meter", math.Clamp(ent:GetNW2Float("rosemary_essence_ability_meter")-0.1*ent.Nickpills_pillarchase_rosemaryy_DemonicEssence_staminadrain_multiplyer, 0, 100) )


                local attackPos = ent:GetPuppet():GetPos() + ent:GetPuppet():GetUp()*40

                local range = 300 * ent.Nickpills_pillarchase_rosemaryy_DemonicEssence_range_multiplyer

                for _, ent2 in pairs(ents.FindInSphere(attackPos, range )) do
                    if (ent2:IsPlayer() or ent2:IsNextBot() or ent2:IsNPC()) and ent2:Health() >= 0.1 then
                        if ent2 == ply then continue end
                        if ent2:IsPlayer() and ent2:Team() == TEAM_SPECTATOR then continue end
                        if bit.band(ent2:GetFlags(), FL_NOTARGET) ~= 0 then continue end

                        if not ConsideredAsEnemy_basepills(ply, ent, ent2) then continue end

                        if ent2:GetNW2Float("rosemary_wilting_vfx") <= CurTime() then
                            if ent.Nickpills_pillarchase_rosemaryy_DemonicEssence_shouldgrantspeedboost then
                                ent:Rosemary_speedboost_function()
                            end
                        end
                        rosemary_wilting_affect(ent2)
                    end
                end
            else

                if ent.rosemary_essence_ability_bool then
                    ent.rosemary_essence_ability_bool = false
                    local CD = ent.Nickpills_pillarchase_rosemaryy_DemonicEssence_cd
                    ent:SetNW2Float("rosemary_DemonicEssence_cd", CurTime() + CD)
                    ent:SetNWFloat("rosemary_DemonicEssence_cd_duration", CD)
                end
            end



            if not ent:GetPuppet().layeredAnim1 then
                ent:GetPuppet().layeredAnim1 = ent:GetPuppet():AddGesture(ACT_DIEBACKWARD, false)
                ent:GetPuppet().layeredAnim1_time = 0

                ent:GetPuppet():SetLayerWeight(ent:GetPuppet().layeredAnim1, 0)
                ent:GetPuppet():SetLayerPriority(ent:GetPuppet().layeredAnim1, 10)
            end



            if not ent:GetPuppet().layeredAnim2 then
                ent:GetPuppet().layeredAnim2 = ent:GetPuppet():AddGesture(ACT_VM_RELOAD, false)
                ent:GetPuppet().layeredAnim2_time = 0

                ent:GetPuppet():SetLayerWeight(ent:GetPuppet().layeredAnim2, 0)
                ent:GetPuppet():SetLayerPriority(ent:GetPuppet().layeredAnim2, 10)
            end

            if ent:GetNW2Bool("rosemary_demonicshriek_hold_ability") then

                if not ent.rosemary_demonicshriek_hold_ability_bool then
                    ent.rosemary_demonicshriek_hold_ability_bool = true
                end

                if ent:GetPuppet().layeredAnim1 then
                    ent:GetPuppet():SetLayerWeight(ent:GetPuppet().layeredAnim1, ent:GetPuppet().layeredAnim1_time)
                    ent:GetPuppet().layeredAnim1_time = Lerp(FrameTime()*15, ent:GetPuppet().layeredAnim1_time, 1)
                end

                if ent:GetPuppet().layeredAnim2 then
                    ent:GetPuppet():SetLayerWeight(ent:GetPuppet().layeredAnim2, ent:GetPuppet().layeredAnim2_time)
                    ent:GetPuppet().layeredAnim2_time = Lerp(FrameTime()*15, ent:GetPuppet().layeredAnim2_time, 1)
                end

                if ent:GetNW2Float("rosemary_demonicshriek_meter_ability") >= 100 or ent:GetNW2Bool("rosemary_demonicshriek_cancel_ability") then
                ent:SetNW2Bool("rosemary_demonicshriek_cancel_ability", false)
                    ent:SetNW2Bool("rosemary_demonicshriek_hold_ability", false)


                    local startpos = ply:GetShootPos() + ply:GetAimVector() * 2
                    local startangle = ply:GetAimVector():Angle()

                    local dyn = ents.Create("pcr_rosemary_screechentity")
                    if IsValid(dyn) then

                        dyn:SetPos(startpos)
                        dyn:SetAngles(startangle)

                        dyn:SetPlyOwner(ply)
                        dyn:SetEntOwner(ent)
                        dyn:SetPuppetOwner(puppet)

                        dyn.Nickpills_pillarchase_rosemaryy_DemonicShriek_shouldgrantspeedboost = ent.Nickpills_pillarchase_rosemaryy_DemonicShriek_shouldgrantspeedboost
                        dyn.Nickpills_pillarchase_rosemaryy_DemonicShriek_shockwave_decay_multiplyer = ent.Nickpills_pillarchase_rosemaryy_DemonicShriek_shockwave_decay_multiplyer
                        dyn.Nickpills_pillarchase_rosemaryy_DemonicShriek_shockwave_sizeincrease_multiplyer = ent.Nickpills_pillarchase_rosemaryy_DemonicShriek_shockwave_sizeincrease_multiplyer

                        dyn.Nickpills_pillarchase_rosemaryy_screechdamage = ent.Nickpills_pillarchase_rosemaryy_screechdamage

                        dyn:Spawn()

                        dyn:SetPlyOwner(ply)
                        dyn:SetEntOwner(ent)
                        dyn:SetPuppetOwner(puppet)

                        dyn.Nickpills_pillarchase_rosemaryy_DemonicShriek_shouldgrantspeedboost = ent.Nickpills_pillarchase_rosemaryy_DemonicShriek_shouldgrantspeedboost
                        dyn.Nickpills_pillarchase_rosemaryy_DemonicShriek_shockwave_decay_multiplyer = ent.Nickpills_pillarchase_rosemaryy_DemonicShriek_shockwave_decay_multiplyer
                        dyn.Nickpills_pillarchase_rosemaryy_DemonicShriek_shockwave_sizeincrease_multiplyer = ent.Nickpills_pillarchase_rosemaryy_DemonicShriek_shockwave_sizeincrease_multiplyer

                        dyn.Nickpills_pillarchase_rosemaryy_screechdamage = ent.Nickpills_pillarchase_rosemaryy_screechdamage

                        dyn:SetNW2Float("rosemary_demonicshriek_meter_ability", ent:GetNW2Float("rosemary_demonicshriek_meter_ability"))

                        ent:DeleteOnRemove(dyn)

                        Gentoi_AdvancedPillSound(
                            {
                                stringe = "pillarchaserecode/rosemary/rosemaryscraem.wav",
                                pitchPercent = 100,
                                volume = 1,
                                soundLevel = 87
                            },
                            dyn
                        )
                    end


                    local puppet = ent:GetPuppet()
                    local chosen = ACT_RANGE_ATTACK2

                    local layeredAnim = puppet:AddGesture(chosen, false)

                    local current = 0
                    local playbackRate = 1
                    local fadeInTime = 0.25
                    local fadeOutTime = 0.35

                    puppet:SetLayerWeight(layeredAnim, current)
                    puppet:SetLayerPriority(layeredAnim, 10)
                    puppet:SetLayerPlaybackRate(layeredAnim, playbackRate)

                    local duration = puppet:SequenceDuration(puppet:SelectWeightedSequence(chosen))
                    local startTime = CurTime()

                    local fadeIn = "OM_GestureFadeIn22_" .. layeredAnim.. " ".. ent:EntIndex()
                    local fadeOut = "OM_GestureFadeOut22_" .. layeredAnim.. " ".. ent:EntIndex()

                    timer.Create(fadeIn, 0.01, 0, function()
                        if !IsValid(ent) or !IsValid(puppet) then
                            timer.Remove(fadeIn)
                            timer.Remove(fadeOut)
                            return
                        end

                        local progress = math.Clamp((CurTime() - startTime) / fadeInTime, 0, 1)
                        puppet:SetLayerWeight(layeredAnim, progress)

                        if progress >= 1 then
                            timer.Remove(fadeIn)
                        end
                    end)

                    timer.Simple(duration / playbackRate - fadeOutTime, function()
                        if !IsValid(ent) or !IsValid(puppet) then return end

                        local fadeOutStart = CurTime()
                        local startWeight = 1

                        timer.Create(fadeOut, 0.01, 0, function()
                            if !IsValid(ent) or !IsValid(puppet) then
                                timer.Remove(fadeOut)
                                return
                            end

                            local progress = math.Clamp((CurTime() - fadeOutStart) / fadeOutTime, 0, 1)
                            puppet:SetLayerWeight(layeredAnim, startWeight * (1 - progress))

                            if progress >= 1 then
                                timer.Remove(fadeOut)

                                if IsValid(puppet) then
                                    local layer = puppet:FindGestureLayer(chosen)
                                    if layer >= 0 then
                                        puppet:RemoveLayer(layer)
                                    end
                                end
                                timer.Simple(0.1,function() if !IsValid(ent) then return end
                                    ent:SetNW2Bool("rosemary_screech", false)
                                end)
                            end
                        end)
                    end)

                    ent:SetNW2Bool("rosemary_screech", true)
                else

                    ent:SetNW2Float("rosemary_demonicshriek_meter_ability", math.Clamp(ent:GetNW2Float("rosemary_demonicshriek_meter_ability") + 1.05 * ent.Nickpills_pillarchase_rosemaryy_DemonicShriek_staminadrain_multiplyer , 0, 100 ))

                end
            else
                if ent.rosemary_demonicshriek_hold_ability_bool then
                    ent.rosemary_demonicshriek_hold_ability_bool = false
                    local CD = ent.Nickpills_pillarchase_rosemaryy_DemonicShriek_cd
                    ent:SetNW2Float("rosemary_DemonicShriek_cd", CurTime() + CD)
                    ent:SetNWFloat("rosemary_DemonicShriek_cd_duration", CD)
                end

                if ent:GetPuppet().layeredAnim1 then
                    ent:GetPuppet():SetLayerWeight(ent:GetPuppet().layeredAnim1, ent:GetPuppet().layeredAnim1_time)
                    ent:GetPuppet().layeredAnim1_time = Lerp(FrameTime()*13, ent:GetPuppet().layeredAnim1_time, 0)
                end

                if ent:GetPuppet().layeredAnim2 then
                    ent:GetPuppet():SetLayerWeight(ent:GetPuppet().layeredAnim2, ent:GetPuppet().layeredAnim2_time)
                    ent:GetPuppet().layeredAnim2_time = Lerp(FrameTime()*15, ent:GetPuppet().layeredAnim2_time, 0)
                end
            end
        end
    end,

    nick_pcr_basepill_ui_activebars = {
        ["InvisBar"] = {
            ["Name"] = "Shriek",
            ["Active"] = function(e,ply,ent)
                return ent:GetNW2Bool("rosemary_demonicshriek_hold_ability")
            end,
            ["Factor"] = function(e,ply,ent)
                return ent:GetNW2Float("rosemary_demonicshriek_meter_ability")/100
            end,
            ["Color"] = Color(125, 125, 255, 255),
        },
        ["InvisBar2"] = {
            ["Name"] = "Essence",
            ["Active"] = function(e,ply,ent)
                return ent:GetNW2Bool("rosemary_essence_ability")
            end,
            ["Factor"] = function(e,ply,ent)
                return ent:GetNW2Float("rosemary_essence_ability_meter")/100
            end,
            ["Color"] = Color(65*2, 35*2, 25, 255),
        },
        ["InvisBar3"] = {
            ["Name"] = "Out of body",
            ["Active"] = function(e,ply,ent)
                return IsValid(ent:GetNW2Entity("Rosemary_outofbody_entity"))
            end,
            ["Factor"] = function(e,ply,ent)
                return ent:GetNW2Float("rosemary_outsideofbody_meter")/100
            end,
            ["Color"] = Color(255, 25, 25, 255),
        },
        ["Speedboost"] = {
            ["Name"] = function(ply, ent) return "Speed Boost ("..ent:GetNW2Float("rosemary_royal_speedboost_count")..") " end,
            ["Active"] = function(e,ply,ent)
                return ent:GetNW2Float("Rosemary_royal_speedboostduration") >= CurTime()
            end,
            ["Factor"] = function(e,ply,ent)
                return math.Clamp((ent:GetNW2Float("Rosemary_royal_speedboostduration")-CurTime())/5, 0, 1)
            end,
            ["Color"] = Color(255, 255, 25, 255),
        },
    },
            

    nick_pcr_basepill_ui_alternativesicons = {
        ["OutsideOfBody"] = {
            ["Active"] = function(e,ply,ent)
                return IsValid(ent:GetNW2Entity("Rosemary_outofbody_entity"))
            end,
            ["Right Click"] = {
                shouldappear = function(e,uselessvar,ply,ent) return true end,
                Name = "Body Return",
            }
        },
        ["DemonicShriek"] = {
            ["Active"] = function(e,ply,ent)
                return ent:GetNW2Bool("rosemary_demonicshriek_hold_ability")
            end,
            ["Right Click"] = {
                shouldappear = function(e,uselessvar,ply,ent) return true end,
                Name = "Release Early",
            }
        },
    },

    GentoiDisablePlayerMovement = function(ply, ent, mv, cmd)
        if IsValid(ent:GetNW2Entity("Rosemary_outofbody_entity")) then
            mv:SetForwardSpeed(0)
            mv:SetSideSpeed(0)
            mv:SetUpSpeed(0)
        end
    end,

    Gentoiclientsidemovement = function(ply, ent, cmd)
        if IsValid(ent:GetNW2Entity("Rosemary_outofbody_entity")) then
            cmd:ClearMovement()
        end
    end,

    gentoi_basepill_buttondown = function(ply,ent,button)
        local puppet = ent:GetPuppet()

        if button == ply:GetInfoNum("Nickpills_pillarchase_keybind_changecolor", KEY_0) then
            if SERVER then
                if ply:IsPlayer() then
                    net.Start("rosemary_modify_entity")
                    net.WriteEntity(ent:GetPuppet())
                    net.Send(ply)
                else
                    if ply:IsPossessed() then
                        net.Start("rosemary_modify_entity")
                        net.WriteEntity(ent:GetPuppet())
                        net.Send(ply:GetPossessor())
                    end
                end
            end
            return
        end

        if button == 108 then
            if IsValid(ent:GetNW2Entity("Rosemary_outofbody_entity")) then 
                ent:SetNW2Float("rosemary_outsideofbody_meter", 0 )
                return
            end
        end

        if button == 108 then
            if ent:GetNW2Bool("rosemary_demonicshriek_hold_ability") then 
                ent:SetNW2Bool("rosemary_demonicshriek_cancel_ability", true)
                return
            end
        end

        if button == ply:GetInfoNum("Nickpills_pillarchase_rosemary_keybind_DemonicShriek", 108) then -- Trickery
            if not ent.Nickpills_pillarchase_rosemaryy_shouldDemonicShriek then return end
            if ent:GetNW2Float("rosemary_DemonicShriek_cd") >= CurTime() then return end

            if IsValid(ent:GetNW2Entity("Rosemary_outofbody_entity")) then return end

            if ent.rosemary_demonicshriek_hold_ability_bool then return end
            if ent:GetNW2Bool("rosemary_demonicshriek_hold_ability") then return end
            
            if ply:GetNWFloat("DisablePlayerMovement_duringjumpscare_pcr") >= CurTime() then return end

            if ent:GetNW2Bool("rosemary_essence") then return end

            if ent:GetNW2Bool("InSwing_agatha") then return end
            if ent.InSwing_agatha_bool then return end
            

            ent:SetNW2Bool("rosemary_demonicshriek_hold_ability", true)
            Gentoi_AdvancedPillSound(
                {
                    stringe = "pillarchaserecode/rosemary/shriekstart.wav",
                    pitchPercent = 100,
                    volume = 1,
                    soundLevel = 87
                },
                ent
            )
            ent:SetNW2Float("rosemary_demonicshriek_meter_ability", 0)
        end

        if button == ply:GetInfoNum("Nickpills_pillarchase_rosemary_keybind_DemonicEssence", KEY_R) then -- Demonic Warp
            if not ent.Nickpills_pillarchase_rosemaryy_shouldDemonicEssence then return end
            if ent:GetNW2Float("rosemary_DemonicEssence_cd") >= CurTime() then return end

            if ent.rosemary_demonicshriek_hold_ability_bool then return end
            if ent:GetNW2Bool("rosemary_demonicshriek_hold_ability") then return end
            if ent:GetNW2Bool("rosemary_essence") then return end
            if ent:GetNW2Bool("rosemary_essence_ability") then return end
            if IsValid(ent:GetNW2Entity("Rosemary_outofbody_entity")) then return end
            
            if ply:GetNWFloat("DisablePlayerMovement_duringjumpscare_pcr") >= CurTime() then return end


            if ent:GetNW2Bool("InSwing_agatha") then return end
            if ent.InSwing_agatha_bool then return end
            
            

            local puppet = ent:GetPuppet()
            local chosen = ACT_DIESIMPLE

            local layeredAnim = puppet:AddGesture(chosen, false)

            local current = 0
            local playbackRate = 1
            local fadeInTime = 0.25
            local fadeOutTime = 0.35

            puppet:SetLayerWeight(layeredAnim, current)
            puppet:SetLayerPriority(layeredAnim, 10)
            puppet:SetLayerPlaybackRate(layeredAnim, playbackRate)

            local duration = puppet:SequenceDuration(puppet:SelectWeightedSequence(chosen))
            local startTime = CurTime()

            local fadeIn = "OM_GestureFadeIn21_" .. layeredAnim.. " ".. ent:EntIndex()
            local fadeOut = "OM_GestureFadeOut21_" .. layeredAnim.. " ".. ent:EntIndex()

            timer.Simple(0.75,function()
                if !IsValid(ent) then return end

                ent:GetPuppet():SetNW2Bool("rosemary_essence_ability_staminadrain", true)
                ent:SetNW2Float("rosemary_essence_ability_meter", 100)

                local effectdata = EffectData()
                effectdata:SetEntity(ent:GetPuppet())
                effectdata:SetOrigin(ent:GetPos())

                util.Effect("rosemary_demonicessence_effect", effectdata, true, true)
            end)

            timer.Create(fadeIn, 0.01, 0, function()
                if !IsValid(ent) or !IsValid(puppet) then
                    timer.Remove(fadeIn)
                    timer.Remove(fadeOut)
                    return
                end

                local progress = math.Clamp((CurTime() - startTime) / fadeInTime, 0, 1)
                puppet:SetLayerWeight(layeredAnim, progress)

                if progress >= 1 then
                    timer.Remove(fadeIn)
                end
            end)

            timer.Simple(duration / playbackRate - fadeOutTime, function()
                if !IsValid(ent) or !IsValid(puppet) then return end

                local fadeOutStart = CurTime()
                local startWeight = 1

                timer.Create(fadeOut, 0.01, 0, function()
                    if !IsValid(ent) or !IsValid(puppet) then
                        timer.Remove(fadeOut)
                        return
                    end

                    local progress = math.Clamp((CurTime() - fadeOutStart) / fadeOutTime, 0, 1)
                    puppet:SetLayerWeight(layeredAnim, startWeight * (1 - progress))

                    if progress >= 1 then
                        timer.Remove(fadeOut)

                        if IsValid(puppet) then
                            local layer = puppet:FindGestureLayer(chosen)
                            if layer >= 0 then
                                puppet:RemoveLayer(layer)
                            end
                        end
                        timer.Simple(0.1,function() if !IsValid(ent) then return end
                            ent:SetNW2Bool("rosemary_essence", false)
                            ent:SetNW2Bool("rosemary_essence_ability", true)
                            ent:SetNW2Float("rosemary_essence_stamina", 100)
                        end)
                    end
                end)
            end)

            ent:SetNW2Bool("rosemary_essence", true)

            Gentoi_AdvancedPillSound(
                {
                    stringe = "pillarchaserecode/rosemary/eceence.wav",
                    pitchPercent = 100,
                    volume = 1,
                    soundLevel = 87
                },
                ent
            )
        end

        if button == ply:GetInfoNum("Nickpills_pillarchase_rosemary_keybind_SoulTraversal", KEY_F) then -- Truth Bind
            if not ent.Nickpills_pillarchase_rosemaryy_shouldSoulTraversal then return end
            if ent:GetNW2Float("rosemary_SoulTraversal_cd") >= CurTime() then return end

            if ent.rosemary_demonicshriek_hold_ability_bool then return end
            if ent:GetNW2Bool("rosemary_demonicshriek_hold_ability") then return end
            if ent:GetNW2Bool("rosemary_essence") then return end
            if IsValid(ent:GetNW2Entity("Rosemary_outofbody_entity")) then return end
            
            if ply:GetNWFloat("DisablePlayerMovement_duringjumpscare_pcr") >= CurTime() then return end


            if ent:GetNW2Bool("InSwing_agatha") then return end
            if ent.InSwing_agatha_bool then return end
            
            
            if SERVER then

                local dur = puppet:SequenceDuration(puppet:LookupSequence("NoSpirt"))
                ply:SetNWFloat("DisablePlayerMovement_duringjumpscare_pcr", CurTime() + dur)
                ent:PillAnim("NoSpirt")

                Gentoi_AdvancedPillSound(
                    {
                        stringe = "pillarchaserecode/rosemary/OutOfBodyStart.wav",
                        pitchPercent = 100,
                        volume = 1,
                        soundLevel = 87
                    },
                    ent
                )

                timer.Simple(0.75,function() if !IsValid(ent) then return end
                    local prop = ents.Create("prop_physics")

                    if IsValid(prop) then
                        prop:SetModel("models/Combine_Helicopter/helicopter_bomb01.mdl")
                        prop:SetPos(ply:GetPos() + Vector(0,0,40))
                        prop:SetAngles(ply:GetAngles())
                        prop:Spawn()
                        prop:Activate()

                        ent:DeleteOnRemove(prop)
                        ent:SetNW2Entity("Rosemary_outofbody_entity", prop)

                        ent:SetNW2Float("rosemary_outsideofbody_meter", 100)

                        local effectdata = EffectData()
                        effectdata:SetEntity(prop)
                        util.Effect("rosemary_outofbody_orb_effect", effectdata)

                        prop:SetCollisionGroup(COLLISION_GROUP_WORLD)

                        prop:SetColor(Color(255, 255, 255, 1))
                        prop:SetRenderMode(RENDERMODE_TRANSCOLOR)

                        local phys = prop:GetPhysicsObject()

                        if IsValid(phys) then
                            phys:EnableGravity(false)
                        end

                        prop:CallOnRemove("rosemary_outofbody_loop", function()
                            prop:StopSound("pillarchaserecode/rosemary/rosemary_outofbody_loop.wav")
                        end)

                        Gentoi_AdvancedPillSound(
                            {
                                stringe = "pillarchaserecode/rosemary/rosemary_outofbody_loop.wav",
                                pitchPercent = 100,
                                volume = 1,
                                soundLevel = 87
                            },
                            prop
                        )

                    end
                end)
            end
        end
    end,
    
    gentoi_basepill_buttonup = function(ply,ent,button)
    end,

    attack = {
        mode = 'trigger',
        func = function(ply, ent)

            
            if ply:GetNWFloat("DisablePlayerMovement_duringjumpscare_pcr") >= CurTime() then return end

            if ent:GetNW2Bool("rosemary_demonicshriek_hold_ability") then return end
            if ent:GetNW2Bool("rosemary_essence") then return end
            if IsValid(ent:GetNW2Entity("Rosemary_outofbody_entity")) then return end

            if ent:GetNW2Bool("InSwing_agatha") then return end
            if ent.InSwing_agatha_bool then return end

            local puppet = ent:GetPuppet()
            local chosen = ACT_RANGE_ATTACK1

            local layeredAnim = puppet:AddGesture(chosen, false)

            local current = 0
            local playbackRate = 1
            local fadeInTime = 0.25
            local fadeOutTime = 0.35

            timer.Simple(0.7 * (1/playbackRate), function()
                if !IsValid(ent) then return end

                local nearest = ent:GetNW2Entity("InSwing_agatha_entity")

                if IsValid(nearest) then
                    if SERVER and ply:IsPlayer() then
                        net.Start("ShakeCamera_gentoim1")
                        net.Send(ply)
                    end
                    local typeofdamage = ent.Nickpills_pillarchase_rosemaryy_m1damage
                    ent:SetNW2Float("MeleeDuration", 0)

                    local shoulddamage = true

                    if (nearest:IsPlayer() or nearest:IsNextBot() or nearest:IsNPC()) and nearest:Health() >= 0.1 then
                        if nearest == ply then shoulddamage = false end
                        if nearest:IsPlayer() and nearest:Team() == TEAM_SPECTATOR then shoulddamage = false end
                        if bit.band(nearest:GetFlags(), FL_NOTARGET) ~= 0 then shoulddamage = false end

                        if not ConsideredAsEnemy_basepills(ply, ent, nearest) then shoulddamage = false end
                    
                        if shoulddamage then
                            Gentoi_dynamic_attacking({
                                ply = ply,
                                target = nearest,
                                DamageNumb = typeofdamage,
                                damagetype = DMG_CLUB,
                                CustomDamageSound = nil,
                                damagesound = true,
                                ShouldBlood = true,
                                flingremoveal = true,
                                ShouldBloodEffect = true
                            })
                        end
                    end


                    local blood = EffectData()
                    blood:SetOrigin(nearest:LocalToWorld(Vector(0, 0, 50)))
                    blood:SetNormal(Vector(0, 0, 1))
                    blood:SetScale(10)
                    blood:SetFlags(3)
                    util.Effect("BloodImpact", blood, true, true)

                    Gentoi_AdvancedPillSound(
                        {
                            stringe = "pillarchaserecode/agatha/Audio_hit_"..math.random(1,4)..".wav",
                            pitchPercent = 100,
                            volume = 2,
                            soundLevel = 87
                        },
                        ent
                    )
                end
            end)

            Gentoi_AdvancedPillSound(
                {
                    stringe = "pillarchaserecode/rosemary/m1.wav",
                    pitchPercent = 100,
                    volume = 1,
                    soundLevel = 87
                },
                ent
            )


            puppet:SetLayerWeight(layeredAnim, current)
            puppet:SetLayerPriority(layeredAnim, 10)
            puppet:SetLayerPlaybackRate(layeredAnim, playbackRate)

            local duration = puppet:SequenceDuration(puppet:SelectWeightedSequence(chosen))
            local startTime = CurTime()

            local fadeIn = "OM_GestureFadeIn_" .. layeredAnim.. " ".. ent:EntIndex()
            local fadeOut = "OM_GestureFadeOut_" .. layeredAnim.. " ".. ent:EntIndex()

            timer.Create(fadeIn, 0.01, 0, function()
                if !IsValid(ent) or !IsValid(puppet) then
                    timer.Remove(fadeIn)
                    timer.Remove(fadeOut)
                    return
                end

                local progress = math.Clamp((CurTime() - startTime) / fadeInTime, 0, 1)
                puppet:SetLayerWeight(layeredAnim, progress)

                if progress >= 1 then
                    timer.Remove(fadeIn)
                end
            end)

            timer.Simple(duration / playbackRate - fadeOutTime, function()
                if !IsValid(ent) or !IsValid(puppet) then return end

                local fadeOutStart = CurTime()
                local startWeight = 1

                timer.Create(fadeOut, 0.01, 0, function()
                    if !IsValid(ent) or !IsValid(puppet) then
                        timer.Remove(fadeOut)
                        return
                    end

                    local progress = math.Clamp((CurTime() - fadeOutStart) / fadeOutTime, 0, 1)
                    puppet:SetLayerWeight(layeredAnim, startWeight * (1 - progress))

                    if progress >= 1 then
                        timer.Remove(fadeOut)

                        if IsValid(puppet) then
                            local layer = puppet:FindGestureLayer(chosen)
                            if layer >= 0 then
                                puppet:RemoveLayer(layer)
                            end
                        end
                        timer.Simple(0.1,function() if !IsValid(ent) then return end
                            ent:SetNW2Bool("InSwing_agatha", false)
                        end)
                    end
                end)
            end)

            ent:SetNW2Bool("InSwing_agatha", true)
        end
    },

    attack2 = {
        mode = "trigger",
        func = function(ply, ent)
        end,
    },

    reload=function(ply,ent) end,
    flashlight = function(ply, ent) end,
    jump = function(ply, ent) end
})