AddCSLuaFile()


gentoi_attackfunctions_initialize({
    Name = "valem_defense_pcr",
    Function = function(ply, dmg)
        local endTime = ply:GetNW2Float("valem_youaresafe_darken_vfx", 0)

        if endTime >= CurTime() then
            dmg:SetDamage(dmg:GetDamage()*GetConVar("Nickpills_pillarchase_valem_youresafe_damagemultiplyer"):GetFloat())
        end
    end
})


if SERVER then
    util.AddNetworkString("valem_bodycolor_editor_closed")
    util.AddNetworkString("valem_modify_entity")

    net.Receive("valem_bodycolor_editor_closed", function(_, ply)
        local ent = net.ReadEntity()
        local Float = net.ReadFloat()
        local Vector = net.ReadVector()

        if !IsValid(ply) or !IsValid(ent) then return end
        if ent:GetModel() ~= "models/nick/pillarchaserecode/valem.mdl" then return end

        ent:SetNW2Float("valem_bodygroupcolor_"..Float.. "R", Vector.x )
        ent:SetNW2Float("valem_bodygroupcolor_"..Float.. "G", Vector.y )
        ent:SetNW2Float("valem_bodygroupcolor_"..Float.. "B", Vector.z )
    end)


    local valem_colors = {
        [0] = {32/255,32/255,32/255},             -- Eyes
        [1] = {255/255,46/255,190/255},             -- Eyes
        [2] = {1,1,1},             -- Eyes
        [3] = {1,0,0},             -- Eyes
        [4] = {0, 0, 0},             -- Eyes
        [5] = {205/255, 148/255, 88/255},             -- Eyes
    }
    hook.Add("OnEntityCreated", "valem_bodycolor_check_spawn", function(ent)
        if !IsValid(ent) then return end

        timer.Simple(0, function()
            if !IsValid(ent) then return end
            if ent:GetModel() ~= "models/nick/pillarchaserecode/valem.mdl" then return end

            for i, v in pairs(valem_colors) do
                ent:SetNW2Float("valem_bodygroupcolor_" .. i .. "R", v[1])
                ent:SetNW2Float("valem_bodygroupcolor_" .. i .. "G", v[2])
                ent:SetNW2Float("valem_bodygroupcolor_" .. i .. "B", v[3])
            end
        end)
    end)

else
    local valem_bodycolor_preferences = {}

    if file.Exists("nickpills/valem_bodycolor_preferences3.json", "DATA") then
        valem_bodycolor_preferences = util.JSONToTable(file.Read("nickpills/valem_bodycolor_preferences3.json", "DATA")) or {}
    end

    local valemdrawfunction = function(self, ent)
        local frame = vgui.Create("DFrame")
        frame:SetTitle("")
        frame:SetSize(760, 760)
        frame:Center()
        frame:MakePopup()
        frame:SetSizable(true)

        frame.Paint = function(self, w, h)
            draw.RoundedBox(8, 0, 0, w, h, Color(28, 30, 36))
            draw.RoundedBoxEx(8, 0, 0, w, 40, Color(42, 45, 54), true, true, false, false)

            draw.SimpleText("valem  /  BODY COLOR EDITOR", "DermaDefaultBold", 16, 20, Color(240, 240, 245), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        ent.CurrentlyBeingEdited_pc2_valem = true

        local haloHook = "valemBodycolorEditorHalo_" .. ent:EntIndex()

        hook.Add("PreDrawHalos", haloHook, function()
            if not IsValid(frame) or not IsValid(ent) then
                hook.Remove("PreDrawHalos", haloHook)
            
                if IsValid(ent) then ent.CurrentlyBeingEdited_pc2_valem = false end
                return
            end

            local pulse = (math.sin(CurTime() * 3) + 1) / 2

            halo.Add( {ent}, Color( 100 + pulse * 100, 80 + pulse * 80, 255, 255 ), 2 + pulse * 4, 2 + pulse * 4, 2, true, false )
        end)

        frame.OnClose = function(self)
            if !IsValid(ent) then return end
            hook.Remove("PreDrawHalos", haloHook)
            for i = 0, ent:GetNumBodyGroups() - 1 do
                local vector3 = ent["valem_bodygroupcolor_" .. i]

                if vector3 then
                    net.Start("valem_bodycolor_editor_closed")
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

            ent.CurrentlyBeingEdited_pc2_valem = false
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

            for name in pairs(valem_bodycolor_preferences) do
                preferenceList:AddChoice(name)
            end

            if selectedName and valem_bodycolor_preferences[selectedName] then
                preferenceList:SetValue(selectedName)
            end
        end

        local function SavePresetFile()
            file.Write("nickpills/valem_bodycolor_preferences3.json", util.TableToJSON(valem_bodycolor_preferences, true))
        end

        local function GetCurrentColors()
            local colors = {}

            for i = 0, ent:GetNumBodyGroups() - 1 do
                local color = ent["valem_bodygroupcolor_" .. i] or {1, 1, 1}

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

            local bodygroupcolor = ent["valem_bodygroupcolor_" .. bodygroupID] or {1, 1, 1}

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

                ent["valem_bodygroupcolor_" .. bodygroupID] = { color.r / 255, color.g / 255, color.b / 255 }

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
                    ent["valem_bodygroupcolor_" .. bodygroupID] = { color[1], color[2], color[3] }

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

            if valem_bodycolor_preferences[name] then
                Derma_Query(
                    "A preset with this name already exists. Overwrite it?",
                    "Overwrite Preset",
                    "Overwrite",
                    function()
                        if not IsValid(ent) then return end

                        valem_bodycolor_preferences[name] = GetCurrentColors()
                        SavePresetFile()
                        RefreshPresetList(name)
                        preferenceName:SetText("")
                    end,
                    "Cancel"
                )

                return
            end

            valem_bodycolor_preferences[name] = GetCurrentColors()

            SavePresetFile()
            RefreshPresetList(name)
            preferenceName:SetText("")
        end

        saveButton.DoClick = function()
            if not IsValid(ent) then return end

            local name = preferenceList:GetValue()

            if not valem_bodycolor_preferences[name] then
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

                    valem_bodycolor_preferences[name] = GetCurrentColors()

                    SavePresetFile()
                    RefreshPresetList(name)
                end,
                "Cancel"
            )
        end

        loadButton.DoClick = function()
            if not IsValid(ent) then return end

            local name = preferenceList:GetValue()
            local colors = valem_bodycolor_preferences[name]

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

            if not valem_bodycolor_preferences[name] then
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
                    if not valem_bodycolor_preferences[name] then return end

                    valem_bodycolor_preferences[name] = nil

                    SavePresetFile()
                    RefreshPresetList()
                end,
                "Cancel"
            )
        end

        resetColorsButton.DoClick = function()
            if not IsValid(ent) then return end

            local colors = {

                [0] = {32/255,32/255,32/255},             -- Eyes
                [1] = {255/255,46/255,190/255},             -- Eyes
                [2] = {1,1,1},             -- Eyes
                [3] = {1,0,0},             -- Eyes
                [4] = {0, 0, 0},             -- Eyes
                [5] = {205/255, 148/255, 88/255},             -- Eyes
            }

            Derma_Query(
                "Restore the original valem bodygroup colors?",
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


    net.Receive("valem_modify_entity", function()
        local ply = LocalPlayer()
        local ent = net.ReadEntity()

        if !IsValid(ply) then return end
        if !IsValid(ent) then return end

        valemdrawfunction(ent, ent)
    end)


    properties.Add("ragdoll_custom_property_valem", {
        MenuLabel = "Edit Bodycolor",
        Order = 1000,
        MenuIcon = "icon16/color_wheel.png",

        Filter = function(self, ent, ply)
            if not IsValid(ent) then return false end
            if ent:GetModel() ~= "models/nick/pillarchaserecode/valem.mdl" then return false end

            return true
        end,

        Action = function(self, ent)
            valemdrawfunction(self, ent)
        end,

        Receive = function(self, length, ply)
        end
    })
    --"models/nick/pillarchaserecode/valem_tank.mdl"
    hook.Add("PostDrawTranslucentRenderables", "valem_colorcode_pillarchase2recode", function()
        for _, ent in pairs( ents.FindByModel("models/nick/pillarchaserecode/valem.mdl" )) do
            if not IsValid(ent) then continue end
            if ent:GetNoDraw() then continue end

            if not ent.CurrentlyBeingEdited_pc2_valem then
                for i = 0, 5 do
                    ent["valem_bodygroupcolor_" .. i] = {
                        ent:GetNW2Float("valem_bodygroupcolor_" .. i .. "R"),
                        ent:GetNW2Float("valem_bodygroupcolor_" .. i .. "G"),
                        ent:GetNW2Float("valem_bodygroupcolor_" .. i .. "B")
                    }
                end
            else
                ent.valem_bodygroupcolor_0 = ent.valem_bodygroupcolor_0 or valem_colors[0]
                ent.valem_bodygroupcolor_1 = ent.valem_bodygroupcolor_1 or valem_colors[1]
                ent.valem_bodygroupcolor_2 = ent.valem_bodygroupcolor_2 or valem_colors[2]
                ent.valem_bodygroupcolor_3 = ent.valem_bodygroupcolor_3 or valem_colors[3]
                ent.valem_bodygroupcolor_4 = ent.valem_bodygroupcolor_4 or valem_colors[4]
                ent.valem_bodygroupcolor_5 = ent.valem_bodygroupcolor_5 or valem_colors[5]
            end

            local bodygroups = {}

            for i = 0, 5 do
                bodygroups[i] = ent:GetBodygroup(i)
            end
            
            render.SetBlend(ent:GetColor().a / 255)

            -- valemWhite
            render.SetColorModulation(unpack(ent.valem_bodygroupcolor_0))
            ent:DrawModel()
            ent:SetBodygroup(0, 1)

            -- valemBlack
            render.SetColorModulation(unpack(ent.valem_bodygroupcolor_1))
            ent:DrawModel()
            ent:SetBodygroup(1, 2)

            -- valemDarkerBlack
            render.SetColorModulation(unpack(ent.valem_bodygroupcolor_2))
            ent:DrawModel()
            ent:SetBodygroup(2, 1)

            -- valemEndo
            render.SetColorModulation(unpack(ent.valem_bodygroupcolor_3))
            ent:DrawModel()
            ent:SetBodygroup(3, 1)

            -- valemWires
            render.SetColorModulation(unpack(ent.valem_bodygroupcolor_4))
            ent:DrawModel()
            ent:SetBodygroup(4, 1)

            -- Collar
            render.SetColorModulation(unpack(ent.valem_bodygroupcolor_5))
            ent:DrawModel()
            ent:SetBodygroup(5, 1)

            render.SetColorModulation(1, 1, 1)
            render.SetBlend(1)

            for i = 0, 5 do
                ent:SetBodygroup(i, bodygroups[i])
            end
        end
    end)




    hook.Add("PreDrawOutlines_nick_base", "valem_colorcode_pillarchase2recode", function()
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

        if ent:GetNW2Bool("valem_pcr_bool") then 
            local EntityTable1 = {}
            local EntityTable2 = {}

            for i,ent2 in ipairs(entityTable_pillarchase_recode()) do
                if ent2:GetNW2Float("valem_youaresafe_darken_vfx") > CurTime() or ent2:GetNW2Float("valem_DemonicBlindness_darken_vfx") > CurTime() then table.insert(EntityTable1, ent2) end
                if ent2:GetNW2Float("valem_nearby_darken_vfx") > CurTime() then table.insert(EntityTable2, ent2) end
            end
            
            if ent:GetNW2Bool("Valem_demonic_warp_ablity") then table.insert(EntityTable1, ent:GetPuppet()) end

            if #EntityTable1 > 0 then
                nick_base_halo.Add( EntityTable1, Color(255,255,255,255), 2, true )
            end
            if #EntityTable2 > 0 then
                nick_base_halo.Add( EntityTable2, Color(255,0,0,255), 2, true )
            end
        end
    end)

    hook.Add("RenderScreenspaceEffects", "valem_youaresafe_darken_vfx", function()
        local ply = LocalPlayer()
        local ailookingvariable = ply:GetNW2Float("valem_youaresafe_darken_vfx")>= CurTime()-- or true

        ply.valem_youaresafe_darken_vfx_lerp = ply.valem_youaresafe_darken_vfx_lerp and Lerp(FrameTime()*6, ply.valem_youaresafe_darken_vfx_lerp, ailookingvariable and 1 or 0) or 0

        if ply.valem_youaresafe_darken_vfx_lerp >= 0.02 then
            DrawColorModify({
                ["$pp_colour_addr"] = 0,
                ["$pp_colour_addg"] = 0,
                ["$pp_colour_addb"] = 0,
                ["$pp_colour_brightness"] = 0 - 0.25* ply.valem_youaresafe_darken_vfx_lerp,
                ["$pp_colour_contrast"] = 1 + 0.25* ply.valem_youaresafe_darken_vfx_lerp,
                ["$pp_colour_colour"] = 1 - 0.25* ply.valem_youaresafe_darken_vfx_lerp,
                ["$pp_colour_mulr"] = 0,
                ["$pp_colour_mulg"] = 0,
                ["$pp_colour_mulb"] = 0
            })
        end

        local ailookingvariable = ply:GetNW2Float("valem_DemonicBlindness_darken_vfx")>= CurTime()

        ply.valem_DemonicBlindness_darken_vfx_lerp = ply.valem_DemonicBlindness_darken_vfx_lerp and Lerp(FrameTime()*6, ply.valem_DemonicBlindness_darken_vfx_lerp, ailookingvariable and 1 or 0) or 0

        if ply.valem_DemonicBlindness_darken_vfx_lerp >= 0.02 then
            DrawColorModify({
                ["$pp_colour_addr"] = 0 + ply.valem_DemonicBlindness_darken_vfx_lerp*0.125,
                ["$pp_colour_addg"] = 0,
                ["$pp_colour_addb"] = 0,
                ["$pp_colour_brightness"] = 0 - 0.4* ply.valem_DemonicBlindness_darken_vfx_lerp,
                ["$pp_colour_contrast"] = 1 + 0.25* ply.valem_DemonicBlindness_darken_vfx_lerp,
                ["$pp_colour_colour"] = 1 - 0.25* ply.valem_DemonicBlindness_darken_vfx_lerp,
                ["$pp_colour_mulr"] = 0,
                ["$pp_colour_mulg"] = 0,
                ["$pp_colour_mulb"] = 0
            })
        end

    end)

--



    resource.AddFile("resource/fonts/IMFellEnglish-Italic.ttf")

    surface.CreateFont("IMFellEnglish_valem_text", {
        font = "IM FELL English",
        size = 60 * 0.5,
        weight = 700,
        antialias = true
    })


    local valemTexts = {
        "YOU ARE SAFE",
        "DON'T BE AFRAID",
        "I'M HERE",
        "THERE IS NOTHING TO FEAR",
        "YOU CAN TRUST ME",
        "YOU ARE NOT ALONE",
        "REST NOW",
        "EVERYTHING IS FINE",
        "I WILL PROTECT YOU",
        "YOU ARE SAFE HERE",
    }

    local valemGlitchChars = {"#", "/", "\\", "?", "!", "0", "1", "_", "X"}

    local ValemActiveTexts = {}

    local vignete = Material("icons/pillarchase/vignete.png")

    hook.Add("HUDPaint", "valem_youaresafe_darken_vfx_hudpaint", function()
        local ply = LocalPlayer()
        local ailookingvariable = ply:GetNW2Float("valem_youaresafe_darken_vfx") >= CurTime()-- or true

        if ply.valem_youaresafe_darken_vfx_lerp and ply.valem_youaresafe_darken_vfx_lerp >= 0.02 then
            local screenW, screenH = ScrW(), ScrH()
            surface.SetMaterial(vignete)
            surface.SetDrawColor(0,0,0,255*ply.valem_youaresafe_darken_vfx_lerp)
            surface.DrawTexturedRect( 0, 0, screenW, screenH )
        end

        if ply.valem_DemonicBlindness_darken_vfx_lerp and ply.valem_DemonicBlindness_darken_vfx_lerp >= 0.02 then
            local screenW, screenH = ScrW(), ScrH()
            surface.SetMaterial(vignete)
            surface.SetDrawColor(0,0,0,255*ply.valem_DemonicBlindness_darken_vfx_lerp)
            surface.DrawTexturedRect( 0, 0, screenW, screenH )
        end


        if ailookingvariable then

            if not ValemNextText or ValemNextText <= CurTime() then
                local text = table.Random(valemTexts)

                local entry = {
                    Text = text,
                    X = math.random(100, ScrW() - 100),
                    Y = math.random(100, ScrH() - 100),
                    Start = CurTime(),
                    Duration = math.Rand(2, 4),
                    Letters = {}
                }

                for i = 1, #text do
                    entry.Letters[i] = {
                        X = math.Rand(-3, 3),
                        Y = math.Rand(-3, 3),
                        Glitch = math.random(1, 100) <= 20
                    }
                end

                table.insert(ValemActiveTexts, entry)

                ValemNextText = CurTime() + math.Rand(0.2, 0.8)
            end

            for k, entry in ipairs(ValemActiveTexts) do
                local elapsed = CurTime() - entry.Start

                if elapsed >= entry.Duration then
                    table.remove(ValemActiveTexts, k)
                else
                    local fadeIn = math.Clamp(elapsed / 0.4, 0, 1)
                    local fadeOut = math.Clamp((entry.Duration - elapsed) / 0.7, 0, 1)
                    local alpha = math.min(fadeIn, fadeOut) * 255

                    local x = entry.X + math.Rand(-2, 2)
                    local y = entry.Y + math.Rand(-2, 2)

                    local totalWidth = surface.GetTextSize(entry.Text)
                    local currentX = x - totalWidth / 2

                    surface.SetFont("IMFellEnglish_valem_text")

                    for i = 1, #entry.Text do
                        local char = string.sub(entry.Text, i, i)
                        local letter = entry.Letters[i]

                        local charWidth, charHeight = surface.GetTextSize(char)

                        if char ~= " " then
                            local offsetX = letter.X
                            local offsetY = letter.Y

                            if math.random(1, 100) <= 5 then
                                offsetX = math.Rand(-15, 15)
                                offsetY = math.Rand(-15, 15)
                            end

                            local glitch = letter.Glitch and math.random(1, 100) <= 15

                            if glitch then
                                char = table.Random(valemGlitchChars)
                            end

                            draw.SimpleTextOutlined(
                                char,
                                "DermaLarge",
                                currentX + offsetX,
                                y + offsetY,
                                Color(255, 255, 255, alpha),
                                TEXT_ALIGN_LEFT,
                                TEXT_ALIGN_CENTER,
                                1,
                                Color(0, 0, 0, alpha)
                            )

                            if math.random(1, 100) <= 3 then
                                draw.SimpleText(
                                    char,
                                    "DermaLarge",
                                    currentX + offsetX + math.Rand(-8, 8),
                                    y + offsetY + math.Rand(-8, 8),
                                    Color(255, 30, 30, alpha),
                                    TEXT_ALIGN_LEFT,
                                    TEXT_ALIGN_CENTER
                                )
                            end
                        end

                        currentX = currentX + charWidth
                    end
                end
            end
        end
    end)



end
--[[



You are safe.Hinders your vision, and allows for a instant kill.
Type: Debuff / Disorient
Cooldown: N/A
XP Gain: N/A
While active, survivors are highlighted to Valem, they suffer darkened vision, have various lines of text appear on their screen, and have their defense reduced by 30%. This debuff can be applied through survivors when hit by a illusion or when they are being actively affected by Truth Bind.

]]

--[[
Upon use, Valem will turn invisible, spawning an Warp Orb at his initial position. He can exit invisibility passively after 4s(?) or by pressing the keybind again, which after reappearing, will spawn another Warp Orb. These Warp Orbs can last for 17.5s max. After a Warp Orb expires it will explode, applying the Demonic Blindness debuff for 3s to any nearby sinners.

When interacting with a Warp Orb, Valem will have it explode, removing it and applying the Demonic Blindness debuff to any nearby sinners for 3s. If either Valem or a sinner comes into contact with a Warp Orb, they will be transported to the other corresponding Warp Orb. Sinners take 5 DMG and have the Demonic Blindness debuff applied for TBAs

]]

--[[
Upon use, Valem will envelop himself in black smoke, applying the You are safe. debuff to any sinners near him. While active, Valem is unable to sprint but has increased walkspeed, and he slowly gains Boredom at a rate of 1.6/s, increasing in gain based on the amount of sinners affected.

If an illusion is teleported to while this ability is active, it will not be despawned, with a ~3s delay before he can teleport to it again.

]]

local preservedmats = {
    ["DemonicWarpValemAbilityIcon"] = Material("icons/pillarchase/DemonicWarpValemAbilityIcon.png"),
    ["TrickeryIcon"] = Material("icons/pillarchase/TrickeryIcon.png"),
    ["TruthBindIcon"] = Material("icons/pillarchase/TruthBindIcon.png"),
    ["ExecutionIcon"] = Material("icons/pillarchase/ExecutionIcon.png"),
}
pk_pills.register('pill_pillarchaserecode_valem', {

    printName='Valem',
    pc2_recode_pill = true,
    model="models/nick/pillarchaserecode/valem.mdl",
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
            KillAnim="Jumpscare",
            deploy = "deploy",
            Summon = "Summon",
            RageStart = "RageStart",
            RageExecution_start = "RageExecution_start",
            KillAnim="KillAnim",
        },
        animrates={
            walk= function(ent)
                if ent:GetNW2Bool("Valem_demonic_warp_ablity") then return 1 end
                if ent:GetNW2Bool("Valem_impatientmode") then return 1 end
                return GetConVar("Nickpills_pillarchase_walkframes"):GetBool() and ent:GetPillUser():GetVelocity():Length()/90*1.3 or 1.3
            end,
            run= function(ent)
                if ent:GetNW2Bool("Valem_demonic_warp_ablity") then return 1 end
                if ent:GetNW2Bool("Valem_impatientmode") then return 1 end
                if ent:GetNW2Bool("Valem_TruthBind_bool") then return GetConVar("Nickpills_pillarchase_walkframes"):GetBool() and ent:GetPillUser():GetVelocity():Length()/90*1.3 or 1.3 end
                return GetConVar("Nickpills_pillarchase_walkframes"):GetBool() and ent:GetPillUser():GetVelocity():Length()/500*1.175 or 1.175
            end,
        },
        ShouldMoveRotate_lerpspeed={
            Summon = 14,
            RageExecution_start = 14,
        },
        ShouldMoveRotate={
            RageExecution_start = "shiftlock",
            Summon= function(ent)
                if ent:GetNW2Float("palpercy_shouldturnaround") >= CurTime() then return "shiftlock" end
            end,
            idle= function(ent) 
                if ent:GetNW2Float("valem_RageExecution_chargeup") > CurTime() then return end
                if ent:GetNW2Bool("Valem_demonic_warp_ablity") then return "shiftlock" end
                if ent:GetPillUser():IsOnGround() then
                    return 'notanything'
                else
                    return 'notshftlock'
                end
            end,
            run= function(ent)
                if ent:GetNW2Float("valem_RageExecution_chargeup") > CurTime() then return end
                if ent:GetNW2Bool("Valem_demonic_warp_ablity") then return "shiftlock" end
                return 'notshftlock'
            end,
            walk= function(ent)
                if ent:GetNW2Float("valem_RageExecution_chargeup") > CurTime() then return end
                if ent:GetNW2Bool("Valem_demonic_warp_ablity") then return "shiftlock" end
                return 'notshftlock'
            end,
        },

        ShouldAlternate={
            idle= function(ent) 
                if ent:GetNW2Float("valem_RageExecution_chargeup") > CurTime() then return "RageExecution_Loop" end
                if ent:GetNW2Bool("Valem_impatientmode") then return "RageIdle" end
                if ent:GetNW2Bool("Valem_demonic_warp_ablity") then return "Levitate" end
            end,
            run= function(ent)
                if ent:GetNW2Float("valem_RageExecution_chargeup") > CurTime() then return "RageExecution_Loop" end
                if ent:GetNW2Bool("Valem_impatientmode") then return "RageMoving" end
                if ent:GetNW2Bool("Valem_demonic_warp_ablity") then return "Levitate" end
                if ent:GetNW2Bool("Valem_TruthBind_bool") then return "walk" end
            end,
            walk= function(ent)
                if ent:GetNW2Float("valem_RageExecution_chargeup") > CurTime() then return "RageExecution_Loop" end
                if ent:GetNW2Bool("Valem_impatientmode") then return "RageMoving" end
                if ent:GetNW2Bool("Valem_demonic_warp_ablity") then return "Levitate" end
            end,
        },
    },

    gentoi_basepill_camtable = function(ply,ent)
        local basetable =  {
            startoffset = Vector(25,0,0),  -- left-up, front-back, up-down
            dist=110,
            fov = ply:GetInfoNum("gentoipills_basefov", 80),
            id = 0,
            transition = 2,
            bonecenter = "Head",
            cameraentity = ent:GetPuppet()
        }

        ent.valem_RageExecution_duration = ent.valem_RageExecution_duration and Lerp(ent:GetNW2Float("valem_RageExecution_duration") > CurTime() and FrameTime()*6 or FrameTime()*3, ent.valem_RageExecution_duration, ent:GetNW2Float("valem_RageExecution_duration") > CurTime() and 1 or 0) or 0
        basetable['fov'] = basetable['fov'] + 15 * ent.valem_RageExecution_duration

        ent.valem_RageExecution_chargeup = ent.valem_RageExecution_chargeup and Lerp(ent:GetNW2Float("valem_RageExecution_chargeup") > CurTime() and FrameTime()*3 or FrameTime()*11, ent.valem_RageExecution_chargeup, ent:GetNW2Float("valem_RageExecution_chargeup") > CurTime() and 1 or 0) or 0
        basetable['fov'] = basetable['fov'] - 25 * ent.valem_RageExecution_chargeup
        basetable['dist'] = basetable['dist'] - 35 * ent.valem_RageExecution_chargeup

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
            shouldappear = function(e,ply,ent)
                return not ent:GetNW2Bool("Valem_impatientmode")
            end,
            icons = function(uselessvar,ply,ent)
                return preservedmats["DemonicWarpValemAbilityIcon"]
            end,
            keybind = function(uselessvar,ply,ent)
                local input2 = ply:GetInfoNum("Nickpills_pillarchase_valem_keybind_DemonicWarp", KEY_R)
                local name = input.GetKeyName(input2)
                return string.upper(name)
            end,

            cooldown = function(uselessvar,ply,ent)
                return ent:GetNW2Float("valem_demonicwarp_cd")
            end,
            maximumcooldown = function(uselessvar,ply,ent)
                return ent:GetNW2Float("valem_demonicwarp_cd_duration")
            end,
            Name = "Demonic Warp",
            font = "CreditsText",
        },
        [2] = {
            shouldappear = function(e,ply,ent)
                return not ent:GetNW2Bool("Valem_impatientmode")
            end,
            icons = function(uselessvar,ply,ent)
                return preservedmats["TrickeryIcon"]
            end,
            keybind = function(uselessvar,ply,ent)
                local input2 = ply:GetInfoNum("Nickpills_pillarchase_valem_keybind_Trickery", 108)
                local name = input.GetKeyName(input2)
                return string.upper(name)
            end,
            cooldown = function(uselessvar,ply,ent)
                return ent:GetNW2Float("valem_Trickery_cd")
            end,
            maximumcooldown = function(uselessvar,ply,ent)
                return ent:GetNW2Float("valem_Trickery_cd_duration")
            end,
            Name = "Trickery"
        },
        [3] = {
            shouldappear = function(e,ply,ent)
                return not ent:GetNW2Bool("Valem_impatientmode")
            end,
            icons = function(uselessvar,ply,ent)
                return preservedmats["TruthBindIcon"]
            end,
            keybind = function(uselessvar,ply,ent)
                local input2 = ply:GetInfoNum("Nickpills_pillarchase_valem_keybind_TruthBind", KEY_F)
                local name = input.GetKeyName(input2)
                return string.upper(name)
            end,
            cooldown = function(uselessvar,ply,ent)
                return ent:GetNW2Float("valem_TruthBind_cd")
            end,
            maximumcooldown = function(uselessvar,ply,ent)
                return ent:GetNW2Float("valem_TruthBind_cd_duration")
            end,
            Name = "Truth Bind"
        },
        [4] = {
            shouldappear = function(e,ply,ent)
                return ent:GetNW2Bool("Valem_impatientmode")
            end,
            icons = function(uselessvar,ply,ent)
                return preservedmats["ExecutionIcon"]
            end,
            keybind = function(uselessvar,ply,ent)
                local input2 = ply:GetInfoNum("Nickpills_pillarchase_valem_keybind_execution", 108)
                local name = input.GetKeyName(input2)
                return string.upper(name)
            end,
            cooldown = function(uselessvar,ply,ent)
                return ent:GetNW2Float("stricken_Shriek_cd")
            end,
            maximumcooldown = function(uselessvar,ply,ent)
                return ent:GetNW2Float("stricken_Shriek_cd_dur")
            end,
            Name = "Execution"
        },
    },

    gentoi_basepill_event = function(ply, ent, event)
        if event == "Step" then
            local sequence = ent:GetPuppet():GetSequence()
            local animName = ent:GetPuppet():GetSequenceName(sequence)

            Gentoi_AdvancedPillSound(
                {
                    stringe = "pillarchaserecode/valem/valemstep"..math.random(1,2)..".wav",
                    pitchPercent = 85,
                    volume = 0.7,
                    soundLevel = 90
                },
                ent
            )
        end
    end,



    GentoiDisablePlayerMovement = function(ply, ent, mv, cmd)
        if ent:GetNW2Float("valem_RageExecution_duration") > CurTime() then
            local direction = ent:GetPuppet():GetAngles()
            direction = Angle(0, direction.y, 0)

            local viewAngles = Angle(0, mv:GetAngles().y, 0)

            local forward = viewAngles:Forward()
            local right = viewAngles:Right()

            local forwardMove = direction:Forward():Dot(forward)
            local sideMove = direction:Forward():Dot(right)

            local speed = ply:GetWalkSpeed()
            if ply:KeyDown(IN_DUCK) then
                speed = ply:GetCrouchedWalkSpeed()
            end
            if ply:KeyDown(IN_SPEED) then
                speed = ply:GetRunSpeed()
            end
            local moveLength = math.sqrt(forwardMove * forwardMove + sideMove * sideMove)

            if moveLength > 0 then
                forwardMove = forwardMove / moveLength
                sideMove = sideMove / moveLength
            end

            mv:SetForwardSpeed(forwardMove * speed)
            mv:SetSideSpeed(sideMove * speed)
        end
    end,

    Gentoiclientsidemovement = function(ply, ent, cmd)
        if ent:GetNW2Float("valem_RageExecution_duration") >= CurTime() then
            cmd:ClearMovement()
        end
    end,

    nick_pcr_basepill_horizontalbar = {
        ["RageMetr"] = {
            ["Active"] = function(e,ply,ent) return true end,
            ["Name"] = "Impatience",
            ["NormalBar"] = {
                ["Color"] = function(e,ply,ent) return Color(255, 255, 255, 255) end,
                ["Factor"] = function(e,ply,ent) 
                    return ent:GetNW2Float("valem_impatiencebar")/100
                end,
            },
        }
    },

    gentoi_basepill_settingsinit = function(ply, ent)
        ent.nick_pc2_settingsapplied_state1 = 1
        if SERVER then

            ent.Nickpills_pillarchase_valem_health_valem = GetConVar("Nickpills_pillarchase_valem_health_valem"):GetFloat()

            -- base stats
            ent.Nickpills_pillarchase_valem_walk_normal = GetConVar("Nickpills_pillarchase_valem_walk_normal"):GetFloat()
            ent.Nickpills_pillarchase_valem_run_normal = GetConVar("Nickpills_pillarchase_valem_run_normal"):GetFloat()
            ent.Nickpills_pillarchase_valem_crawl_normal = GetConVar("Nickpills_pillarchase_valem_crawl_normal"):GetFloat()
            ent.Nickpills_pillarchase_valem_jumppower_normal = GetConVar("Nickpills_pillarchase_valem_jumppower_normal"):GetFloat()

            -- Demonic Warp stats
            ent.Nickpills_pillarchase_valem_walk_demonicwarp = GetConVar("Nickpills_pillarchase_valem_walk_demonicwarp"):GetFloat()
            ent.Nickpills_pillarchase_valem_run_demonicwarp = GetConVar("Nickpills_pillarchase_valem_run_demonicwarp"):GetFloat()
            ent.Nickpills_pillarchase_valem_crawl_demonicwarp = GetConVar("Nickpills_pillarchase_valem_crawl_demonicwarp"):GetFloat()
            ent.Nickpills_pillarchase_valem_jumppower_demonicwarp = GetConVar("Nickpills_pillarchase_valem_jumppower_demonicwarp"):GetFloat()

            -- Truth Bind stats
            ent.Nickpills_pillarchase_valem_walk_truthbind = GetConVar("Nickpills_pillarchase_valem_walk_truthbind"):GetFloat()
            ent.Nickpills_pillarchase_valem_run_truthbind = GetConVar("Nickpills_pillarchase_valem_run_truthbind"):GetFloat()
            ent.Nickpills_pillarchase_valem_crawl_truthbind = GetConVar("Nickpills_pillarchase_valem_crawl_truthbind"):GetFloat()
            ent.Nickpills_pillarchase_valem_jumppower_truthbind = GetConVar("Nickpills_pillarchase_valem_jumppower_truthbind"):GetFloat()

            -- Impatient Mode stats
            ent.Nickpills_pillarchase_valem_walk_Impatient = GetConVar("Nickpills_pillarchase_valem_walk_Impatient"):GetFloat()
            ent.Nickpills_pillarchase_valem_run_Impatient = GetConVar("Nickpills_pillarchase_valem_run_Impatient"):GetFloat()
            ent.Nickpills_pillarchase_valem_crawl_Impatient = GetConVar("Nickpills_pillarchase_valem_crawl_Impatient"):GetFloat()
            ent.Nickpills_pillarchase_valem_jumppower_Impatient = GetConVar("Nickpills_pillarchase_valem_jumppower_Impatient"):GetFloat()

            -- Damage stats
            ent.Nickpills_pillarchase_valem_m1damage_normal = GetConVar("Nickpills_pillarchase_valem_m1damage_normal"):GetFloat()
            ent.Nickpills_pillarchase_valem_m1damage_inpatient = GetConVar("Nickpills_pillarchase_valem_m1damage_inpatient"):GetFloat()
            ent.Nickpills_pillarchase_valem_executiondamage = GetConVar("Nickpills_pillarchase_valem_executiondamage"):GetFloat()
            ent.Nickpills_pillarchase_valem_trickeryteleport_damage = GetConVar("Nickpills_pillarchase_valem_trickeryteleport_damage"):GetFloat()
            ent.Nickpills_pillarchase_valem_trickeryrange_damage = GetConVar("Nickpills_pillarchase_valem_trickeryrange_damage"):GetFloat()
            ent.Nickpills_pillarchase_valem_warpexplode_damage = GetConVar("Nickpills_pillarchase_valem_warpexplode_damage"):GetFloat()
            ent.Nickpills_pillarchase_valem_warprange_damage = GetConVar("Nickpills_pillarchase_valem_warprange_damage"):GetFloat()
            
            -- Speed Boost
            ent.Nickpills_pillarchase_valem_speedboost_canuse = GetConVar("Nickpills_pillarchase_valem_speedboost_canuse"):GetBool()
            ent.Nickpills_pillarchase_valem_speedboost_duration = GetConVar("Nickpills_pillarchase_valem_speedboost_duration"):GetFloat()
            ent.Nickpills_pillarchase_valem_speedboost_multiplyer = GetConVar("Nickpills_pillarchase_valem_speedboost_multiplyer"):GetFloat()

            -- Demonic Warp
            ent.Nickpills_pillarchase_valem_DemonicWarp_canuse = GetConVar("Nickpills_pillarchase_valem_DemonicWarp_canuse"):GetBool()
            ent.Nickpills_pillarchase_valem_DemonicWarp_canexplode = GetConVar("Nickpills_pillarchase_valem_DemonicWarp_canexplode"):GetBool()
            ent.Nickpills_pillarchase_valem_DemonicWarp_cd = GetConVar("Nickpills_pillarchase_valem_DemonicWarp_cd"):GetFloat()
            ent.Nickpills_pillarchase_valem_DemonicWarp_staminadrain_multiplyer = GetConVar("Nickpills_pillarchase_valem_DemonicWarp_staminadrain_multiplyer"):GetFloat()
            ent.Nickpills_pillarchase_valem_DemonicWarp_lifetime = GetConVar("Nickpills_pillarchase_valem_DemonicWarp_lifetime"):GetFloat()
            ent.Nickpills_pillarchase_valem_DemonicWarp_demonicblindness_duration = GetConVar("Nickpills_pillarchase_valem_DemonicWarp_demonicblindness_duration"):GetFloat()
            ent.Nickpills_pillarchase_valem_DemonicWarp_detect_rangemultiplyer = GetConVar("Nickpills_pillarchase_valem_DemonicWarp_detect_rangemultiplyer"):GetFloat()
            ent.Nickpills_pillarchase_valem_DemonicWarp_teleportdetect_rangemultiplyer = GetConVar("Nickpills_pillarchase_valem_DemonicWarp_teleportdetect_rangemultiplyer"):GetFloat()

            -- Trickery
            ent.Nickpills_pillarchase_valem_Trickery_canuse = GetConVar("Nickpills_pillarchase_valem_Trickery_canuse"):GetBool()
            ent.Nickpills_pillarchase_valem_Trickery_canteleport = GetConVar("Nickpills_pillarchase_valem_Trickery_canteleport"):GetBool()
            ent.Nickpills_pillarchase_valem_Trickery_cd = GetConVar("Nickpills_pillarchase_valem_Trickery_cd"):GetFloat()
            ent.Nickpills_pillarchase_valem_Trickery_detection_rangemultiplyer = GetConVar("Nickpills_pillarchase_valem_Trickery_detection_rangemultiplyer"):GetFloat()
            ent.Nickpills_pillarchase_valem_Trickery_yoursafe_duration = GetConVar("Nickpills_pillarchase_valem_Trickery_yoursafe_duration"):GetFloat()

            -- Trust Bind
            ent.Nickpills_pillarchase_valem_TrustBind_canuse = GetConVar("Nickpills_pillarchase_valem_TrustBind_canuse"):GetBool()
            ent.Nickpills_pillarchase_valem_TrustBind_cd = GetConVar("Nickpills_pillarchase_valem_TrustBind_cd"):GetFloat()
            ent.Nickpills_pillarchase_valem_TrustBind_stamina_drainmultiplyer = GetConVar("Nickpills_pillarchase_valem_TrustBind_stamina_drainmultiplyer"):GetFloat()
            ent.Nickpills_pillarchase_valem_TrustBind_impatience_gainmultiplyer = GetConVar("Nickpills_pillarchase_valem_TrustBind_impatience_gainmultiplyer"):GetFloat()
            ent.Nickpills_pillarchase_valem_TrustBind_impatience_drainmultiplyer = GetConVar("Nickpills_pillarchase_valem_TrustBind_impatience_drainmultiplyer"):GetFloat()
            ent.Nickpills_pillarchase_valem_TrustBind_impatience_dduring_drainmultiplyer = GetConVar("Nickpills_pillarchase_valem_TrustBind_impatience_dduring_drainmultiplyer"):GetFloat()

            -- Execution
            ent.Nickpills_pillarchase_valem_Execution_canuse = GetConVar("Nickpills_pillarchase_valem_Execution_canuse"):GetBool()
            ent.Nickpills_pillarchase_valem_Execution_duration = GetConVar("Nickpills_pillarchase_valem_Execution_duration"):GetFloat()
        end
    end,

    gentoi_basepill_init=function(ply,ent,puppet)
        ent.formTable.gentoi_basepill_settingsinit(ply,ent,puppet)

        if SERVER then
            local health = ent.Nickpills_pillarchase_valem_health_valem or 100
            ply:SetMaxHealth(health)
            ply:SetHealth(health)
        end

        if SERVER then
            ent:SetNW2Bool("valem_pcr_bool", true)
            ply:SetNW2String("gentoi_chasemusic_audio","pillarchaserecode/valem/valemchasemusic.wav")

            ent.rosemary_pillarchase_speedboost = {}


            ent.Rosemary_speedboost_function = function()
                if not ent.Nickpills_pillarchase_valem_speedboost_canuse then return end
                table.insert(ent.rosemary_pillarchase_speedboost, {
                    ["Duration"] = CurTime()+ent.Nickpills_pillarchase_valem_speedboost_duration,
                    ["SpeedBoostMultiplyer"] = ent.Nickpills_pillarchase_valem_speedboost_multiplyer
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

                ent:SetNW2Float("Rosemary_royal_speedboostduration", CurTime()+ent.Nickpills_pillarchase_valem_speedboost_duration)
            end


            ent.valem_pillarchase_hand = function(data, data)
                local effect = EffectData()

                effect:SetRadius(data.LifeTime or 5) -- Lifetime
                effect:SetScale(data.Radius or 0.05) -- Radius
                effect:SetEntity(data.Entity or ent:GetPuppet()) -- Entity to follow
                effect:SetMagnitude(data.BonePosition or 0)
                effect:SetOrigin(data.Origin or Vector(0,0,0))

                util.Effect("valem_telekenesis_pcr", effect)
            end



            ply.Gentoi_AttacterCustomFunction = function(table1, table2)
                if !IsValid(ent) then return end

                local entityfall = table2[1]
                local dmg = table2[2]

                if ent:GetNW2Bool("InSwing_agatha") or ent:GetNW2Float("valem_RageExecution_duration") >= CurTime() then else return end

                if entityfall:IsPlayer() or entityfall:IsNPC() or entityfall:IsNextBot() then else return end

                if !IsValid(entityfall) then return end
                if entityfall:Health() - dmg:GetDamage()*1 <= 0.1 then

                    ent:SetNW2Float("valem_RageExecution_duration", 0)
                    dmg:SetDamage(0)
                    ent:PillAnim('KillAnim', 1)

                    Gentoi_AdvancedPillSound(
                        {
                            stringe = "pillarchaserecode/valem/ValemKillAnim.wav",
                            pitchPercent = 100,
                            volume = 2,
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

                            local last = CurTime()+duration + 3
                            local flung = CurTime()+duration 
                            local plyvelocity = jumpscare_entity:GetVelocity()
                            local enemyragdoll = CreateRagdolLCharacter_pills_gent({
                                target = jumpscare_entity,
                                host = jumpscare_entity,
                                shouldntdraw = true,

                                shouldremove = function(createfakeragdoll)
                                    if not IsValid(createfakeragdoll) then return true end
                                    if not IsValid(jumpscare_entity) then return true end
                                    if not IsValid(ent) then return true end
                                    if flung < CurTime() then return true end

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

                            timer.Simple(0.65, function()
                                if !IsValid(enemyragdoll) then return end

                                ent:valem_pillarchase_hand({
                                    LifeTime = 1.75,
                                    Radius = 0.65,
                                    Entity = enemyragdoll,
                                    BonePosition = 0,
                                    Origin = ent:GetPos()
                                })
                                ent:valem_pillarchase_hand({
                                    LifeTime = 2.6,
                                    Radius = 0.08,
                                    Entity = ent:GetPuppet(),
                                    BonePosition = ent:GetPuppet():LookupBone("LeftMiddleFinger2"),
                                    Origin = ent:GetPos()
                                })
                            end)

                            timer.Simple(2.4, function()
                                if !IsValid(enemyragdoll) then return end

                                ent:valem_pillarchase_hand({
                                    LifeTime = 1.3,
                                    Radius = 0.08,
                                    Entity = ent:GetPuppet(),
                                    BonePosition = ent:GetPuppet():LookupBone("RightMiddleFinger2"),
                                    Origin = ent:GetPos()
                                })
                            end)

                            timer.Simple(duration-1.1, function() if !IsValid(ent) then return end if !IsValid(jumpscare_entity) then return end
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

            --ply:SetViewOffsetDucked(Vector(0,0,))
        else
            if ply == LocalPlayer() then
                --CinemaBarEnable_gentoi(100)
            end
        end
    end,

    gentoi_basepill_onremove=function(ply,ent,puppet)
        if IsValid(ply) then
            ply:RemoveFlags(FL_NOTARGET)
        end
        ent:StopSound("pillarchaserecode/valem/truthbindloop.wav")
    end,


    gentoi_basepill_uifunction_drawfunction=function(ply,ent,puppet)

        -- had to ask someone for this part of the code :,)
        local EntityTable = {}

        for i, v in ipairs(ents.FindByClass("pcr_valem_warps")) do
            if v:GetIsEnabled() then else continue end
            local endtime = v:GetLifeTime()
                        --
            if endtime > CurTime() then
                local rag = v:GetNWEntity("OM_ragdollentity")
                local ball = v:GetNW2Entity("GlowingBallThingy_OM")

                if IsValid(rag) then
                    v = rag
                end

                if v.pk_pill_ent then
                    if v.pk_pill_ent.GetPuppet then
                        v = v.pk_pill_ent:GetPuppet()
                    else
                        v = v.pk_pill_ent
                    end
                end

                table.insert(EntityTable, {
                    Entity = v,
                    EndTime = endtime
                })
            end
        end

        for i, v in ipairs(EntityTable) do
            local ent2 = v.Entity

            if IsValid(ent2) then
                local remaining = math.Clamp(v.EndTime - CurTime(), 0, ent2:GetDurationTime())
                local fraction = remaining / ent2:GetDurationTime()

                local pos = ent2:WorldSpaceCenter():ToScreen()

                local radius = 50
                local thickness = 10
                local segments = 64

                draw.NoTexture()

                for j = 0, segments - 1 do
                    local startang = 90 - (j / segments) * 360
                    local endang = 90 - ((j + 1) / segments) * 360

                    for k = -thickness / 2, thickness / 2 do
                        local x1 = pos.x + math.cos(math.rad(startang)) * (radius + k)
                        local y1 = pos.y + math.sin(math.rad(startang)) * (radius + k)

                        local x2 = pos.x + math.cos(math.rad(endang)) * (radius + k)
                        local y2 = pos.y + math.sin(math.rad(endang)) * (radius + k)

                        surface.SetDrawColor(35, 35, 35, 200)
                        surface.DrawLine(x1, y1, x2, y2)
                    end
                end

                for j = 0, math.floor(segments * fraction) - 1 do
                    local startang = -90 - (j / segments) * 360 * fraction
                    local endang = -90 - ((j + 1) / segments) * 360 * fraction

                    for k = -thickness / 2, thickness / 2 do
                        local x1 = pos.x + math.cos(math.rad(startang)) * (radius + k)
                        local y1 = pos.y + math.sin(math.rad(startang)) * (radius + k)

                        local x2 = pos.x + math.cos(math.rad(endang)) * (radius + k)
                        local y2 = pos.y + math.sin(math.rad(endang)) * (radius + k)

                        surface.SetDrawColor(200, 200, 215, 255)
                        surface.DrawLine(x1, y1, x2, y2)
                    end
                end

                if ent:GetNW2Entity("closestent_valem_pillarchase") == ent2 then
                    local input2 = ply:GetInfoNum("Nickpills_pillarchase_valem_keybind_interact", KEY_F)
                    local name = input.GetKeyName(input2)
                    draw.SimpleText(
                        name,
                        "DermaLarge",
                        pos.x,
                        pos.y,
                        Color(255, 255, 255, 255),
                        TEXT_ALIGN_CENTER,
                        TEXT_ALIGN_CENTER
                    )
                end
            end
        end

        local EntityTable = {}

        for i, v in ipairs(ents.FindByClass("pcr_valem_clones")) do
            table.insert(EntityTable, {
                Entity = v,
            })
        end

        for i, v in ipairs(EntityTable) do
            local ent2 = v.Entity

            if IsValid(ent2) then
                local fraction = 1

                local pos = ent2:WorldSpaceCenter():ToScreen()

                local radius = 50
                local thickness = 10
                local segments = 64

                draw.NoTexture()

                for j = 0, segments - 1 do
                    local startang = 90 - (j / segments) * 360
                    local endang = 90 - ((j + 1) / segments) * 360

                    for k = -thickness / 2, thickness / 2 do
                        local x1 = pos.x + math.cos(math.rad(startang)) * (radius + k)
                        local y1 = pos.y + math.sin(math.rad(startang)) * (radius + k)

                        local x2 = pos.x + math.cos(math.rad(endang)) * (radius + k)
                        local y2 = pos.y + math.sin(math.rad(endang)) * (radius + k)

                        surface.SetDrawColor(35, 35, 35, 200)
                        surface.DrawLine(x1, y1, x2, y2)
                    end
                end

                for j = 0, math.floor(segments * fraction) - 1 do
                    local startang = -90 - (j / segments) * 360 * fraction
                    local endang = -90 - ((j + 1) / segments) * 360 * fraction

                    for k = -thickness / 2, thickness / 2 do
                        local x1 = pos.x + math.cos(math.rad(startang)) * (radius + k)
                        local y1 = pos.y + math.sin(math.rad(startang)) * (radius + k)

                        local x2 = pos.x + math.cos(math.rad(endang)) * (radius + k)
                        local y2 = pos.y + math.sin(math.rad(endang)) * (radius + k)

                        surface.SetDrawColor(200, 200, 215, 255)
                        surface.DrawLine(x1, y1, x2, y2)
                    end
                end

                if ent:GetNW2Entity("closestent_valem_pillarchase") == ent2 then
                    local input2 = ply:GetInfoNum("Nickpills_pillarchase_valem_keybind_interact", KEY_F)
                    local name = input.GetKeyName(input2)
                    draw.SimpleText(
                        name,
                        "DermaLarge",
                        pos.x,
                        pos.y,
                        Color(255, 255, 255, 255),
                        TEXT_ALIGN_CENTER,
                        TEXT_ALIGN_CENTER
                    )
                end
            end
        end

    end,

    gentoi_basepill_think = function(ply, ent)
        if CLIENT then
            if not ent.SetChaseMusicInitilize_agatha_gentoi then
                ent.SetChaseMusicInitilize_agatha_gentoi = true
                ply.Gentoi_Chasemusic_shouldplay_killer = function(plye, currentenemy)
                    if !IsValid(ent) then return end
                    return false
                end
                ply.Gentoi_Chasemusic_shouldplay = function(plye, currentenemy)
                    if !IsValid(ent) then return end
                    if plye then end
                    return false
                end
            end
        end

        if SERVER then

            local puppet = ent:GetPuppet()
            local speed = {
                ['walk'] = ent.Nickpills_pillarchase_valem_walk_normal,
                ['run'] = ent.Nickpills_pillarchase_valem_run_normal,
                ['ducked'] = ent.Nickpills_pillarchase_valem_crawl_normal,
                ['jumppower'] = ent.Nickpills_pillarchase_valem_jumppower_normal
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
            if ent:GetNW2Bool("Valem_demonic_warp_ablity") then
                if not ent.Valem_demonic_warp_ablity_bool1 then
                    ent.Valem_demonic_warp_ablity_bool1 = true

                    local warpent = ents.Create("pcr_valem_warps")

                    if IsValid(warpent) then
                        warpent:SetPos(ply:GetPos()+Vector(0,0,40))
                        warpent:SetAngles(Angle(0, 0, 0))
                        warpent:Spawn()
                        warpent:Activate()

                        warpent:SetPlyOwner(ply)
                        warpent:SetEntOwner(ent)

                        ent:DeleteOnRemove(warpent)

                        ent:SetNW2Entity("valem_warpent_start", warpent)

                        warpent.Nickpills_pillarchase_valem_warpexplode_damage = ent.Nickpills_pillarchase_valem_warpexplode_damage
                        warpent.Nickpills_pillarchase_valem_warprange_damage = ent.Nickpills_pillarchase_valem_warprange_damage
                    
                        warpent.Nickpills_pillarchase_valem_DemonicWarp_demonicblindness_duration = ent.Nickpills_pillarchase_valem_DemonicWarp_demonicblindness_duration
                        warpent.Nickpills_pillarchase_valem_DemonicWarp_detect_rangemultiplyer = ent.Nickpills_pillarchase_valem_DemonicWarp_detect_rangemultiplyer
                        warpent.Nickpills_pillarchase_valem_DemonicWarp_teleportdetect_rangemultiplyer = ent.Nickpills_pillarchase_valem_DemonicWarp_teleportdetect_rangemultiplyer
                    end

                end
                speed['walk'] = ent.Nickpills_pillarchase_valem_walk_demonicwarp
                speed['run'] = ent.Nickpills_pillarchase_valem_run_demonicwarp
                speed['ducked'] = ent.Nickpills_pillarchase_valem_crawl_demonicwarp
                speed['jumppower'] = ent.Nickpills_pillarchase_valem_jumppower_demonicwarp

                ent:SetNW2Float("Valem_demonic_warp_ablity_meter_ability", math.Clamp(ent:GetNW2Float("Valem_demonic_warp_ablity_meter_ability")-0.3 * ent.Nickpills_pillarchase_valem_DemonicWarp_staminadrain_multiplyer,0, 100) )
                if ent:GetNW2Float("Valem_demonic_warp_ablity_meter_ability") <= 0 then
                    ent:SetNW2Bool("Valem_demonic_warp_ablity", false)
                end
            else

                if ent.Valem_demonic_warp_ablity_bool1 then
                    ent.Valem_demonic_warp_ablity_bool1 = false

                    local CD = ent.Nickpills_pillarchase_valem_DemonicWarp_cd
                    ent:SetNW2Float("valem_demonicwarp_cd", CurTime() + CD)
                    ent:SetNW2Float("valem_demonicwarp_cd_duration",  CD)

                    Gentoi_AdvancedPillSound(
                        {
                            stringe = "pillarchaserecode/valem/DemonicWarp_End.wav",
                            pitchPercent = 100,
                            volume = 1,
                            soundLevel = 87
                        },
                        ent
                    )

                    ent:SetNW2Float("Valem_endlag_slowdown", CurTime()+1.5)
                    
                    local warpent = ents.Create("pcr_valem_warps")

                    local duration = CurTime() + ent.Nickpills_pillarchase_valem_DemonicWarp_lifetime

                    if IsValid(warpent) then
                        warpent:SetPos(ply:GetPos()+Vector(0,0,40))
                        warpent:SetAngles(Angle(0, 0, 0))
                        warpent:Spawn()
                        warpent:Activate()

                        ent:DeleteOnRemove(warpent)

                        warpent:SetIsEnabled(true)
                        warpent:SetLifeTime(duration)
                        warpent:SetDurationTime(duration-CurTime())

                        warpent:SetPlyOwner(ply)
                        warpent:SetEntOwner(ent)

                        warpent.Nickpills_pillarchase_valem_warpexplode_damage = ent.Nickpills_pillarchase_valem_warpexplode_damage
                        warpent.Nickpills_pillarchase_valem_warprange_damage = ent.Nickpills_pillarchase_valem_warprange_damage
                    
                        warpent.Nickpills_pillarchase_valem_DemonicWarp_demonicblindness_duration = ent.Nickpills_pillarchase_valem_DemonicWarp_demonicblindness_duration
                        warpent.Nickpills_pillarchase_valem_DemonicWarp_detect_rangemultiplyer = ent.Nickpills_pillarchase_valem_DemonicWarp_detect_rangemultiplyer
                        warpent.Nickpills_pillarchase_valem_DemonicWarp_teleportdetect_rangemultiplyer = ent.Nickpills_pillarchase_valem_DemonicWarp_teleportdetect_rangemultiplyer
                    end

                    if IsValid(ent:GetNW2Entity("valem_warpent_start")) then
                        ent:GetNW2Entity("valem_warpent_start"):SetIsEnabled(true)
                        ent:GetNW2Entity("valem_warpent_start"):SetLifeTime(duration)
                        ent:GetNW2Entity("valem_warpent_start"):SetDurationTime(duration-CurTime())
                    end

                end
            end


            if ent:GetNW2Bool("Valem_TruthBind_bool") then 
                speed['walk'] = ent.Nickpills_pillarchase_valem_walk_truthbind
                speed['run'] = ent.Nickpills_pillarchase_valem_run_truthbind
                speed['ducked'] = ent.Nickpills_pillarchase_valem_crawl_truthbind
                speed['jumppower'] = ent.Nickpills_pillarchase_valem_jumppower_truthbind
            end

            if ent:GetNW2Bool("Valem_impatientmode") then 
                speed['walk'] = ent.Nickpills_pillarchase_valem_walk_Impatient
                speed['run'] = ent.Nickpills_pillarchase_valem_run_Impatient
                speed['ducked'] = ent.Nickpills_pillarchase_valem_crawl_Impatient
                speed['jumppower'] = ent.Nickpills_pillarchase_valem_jumppower_Impatient
            end


            local valem_impatiencebar = -0.1 * ent.Nickpills_pillarchase_valem_TrustBind_impatience_drainmultiplyer
            if ent:GetNW2Float("valem_RageExecution_duration") >= CurTime() then
                if not ent.valem_RageExecution_duration then
                    ent.valem_RageExecution_duration = {}


                    local offset = Vector(0, 0, 50)
                    local trailOrigin = ents.Create("info_target")
                    if IsValid(trailOrigin) then
                        trailOrigin:SetPos(ent:GetPos() + offset)
                        trailOrigin:SetParent(ent)
                        trailOrigin:Spawn()
                        ent:DeleteOnRemove(trailOrigin)

                        local trail = util.SpriteTrail(
                            trailOrigin,
                            0,
                            Color(255, 46, 190),
                            true,
                            16,
                            1,
                            0.75,
                            0.2,
                            "models/nick/pillarchaserecode/shared/trail.vmt"
                        )
                        ent.trailOrigin = trailOrigin
                    end
                    
                end
                speed['walk'] = 1300
                speed['run'] = 1300
                speed['ducked'] = 1300
                speed['jumppower'] = 0

                local nearest
                local nearestDist = math.huge

                local attackPos = ent:GetPuppet():GetPos() + ent:GetPuppet():GetUp()*40 + ent:GetPuppet():GetForward()*40

                local range = 130
                valem_impatiencebar = 0

                for _, ent2 in pairs(ents.FindInSphere(attackPos, range )) do
                    if (ent2:IsPlayer() or ent2:IsNextBot() or ent2:IsNPC()) and ent2:Health() >= 0.1 then
                        if ent2 == ply then continue end
                        if ent2:IsPlayer() and ent2:Team() == TEAM_SPECTATOR then continue end
                        if bit.band(ent2:GetFlags(), FL_NOTARGET) ~= 0 then continue end

                        if not ConsideredAsEnemy_basepills(ply, ent, ent2) then continue end

                        if IsValid(ent2) then
                            if ent.valem_RageExecution_duration[ent2] then continue end

                            local dist = ent:GetPos():DistToSqr(ent2:GetPos())

                            if dist < nearestDist then
                                nearestDist = dist
                                nearest = ent2
                            end
                        end
                    end
                end

                if IsValid(nearest) then

                    Gentoi_dynamic_attacking({
                        ply = ply,
                        target = nearest,
                        DamageNumb = ent.Nickpills_pillarchase_valem_executiondamage,
                        damagetype = DMG_CLUB,
                        CustomDamageSound = nil,
                        damagesound = true,
                        ShouldBlood = true,
                        flingremoveal = true,
                        ShouldBloodEffect = true
                    })
                    ent.valem_RageExecution_duration[nearest] = true


                    if SERVER and ply:IsPlayer() then
                        net.Start("ShakeCamera_gentoim1")
                        net.Send(ply)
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
            else
                if ent.valem_RageExecution_duration then
                    ent:SetNW2Float("valem_impatiencebar", 0 )
                    ent.valem_RageExecution_duration = nil


                    if ent.trailOrigin and IsValid(ent.trailOrigin) then
                        ent.trailOrigin:SetParent(nil)
                        local trailOrigin = ent.trailOrigin

                        timer.Simple(1, function()
                            if !IsValid(ent) then return end
                            trailOrigin:Remove()
                        end)

                        ent.trailOrigin = nil
                    end

                end
            end

            local factor = math.Clamp( (ent:GetNW2Float("Valem_endlag_slowdown")-CurTime())/1.5, 0, 1)
            speed['walk'] = speed['walk'] - (speed['walk'] * 0.9) * factor
            speed['run'] = speed['run'] - (speed['run'] * 0.9) * factor
            speed['ducked'] = speed['ducked'] - (speed['ducked'] * 0.9) * factor

            if IsValid(ply) and IsValid(ent) then
                ply:SetWalkSpeed(math.Clamp(speed.walk,1,1e9))
                ply:SetRunSpeed(math.Clamp(speed.run,1,1e9))
                ply:SetCrouchedWalkSpeed(math.Clamp(speed.ducked,1,1e9))
                ply:SetJumpPower(math.Clamp(speed.jumppower,0,1e9))
            end




            local closestent = nil
            local closestdistance = math.huge
            local aimpos = ply:GetShootPos()
            local aimvector = ply:GetAimVector()
            local maxangle = 20

            local valemEntities = ents.FindByClass("pcr_valem_warps")
            table.Add(valemEntities, ents.FindByClass("pcr_valem_clones"))

            for _, ent2 in ipairs(valemEntities) do
                if IsValid(ent2) and ent2 ~= ply then
                    if ent2.Activated_pc2 then continue end
                    local entpos = ent2:WorldSpaceCenter()
                    local direction = entpos - aimpos
                    local distance = direction:Length()

                    if distance > 0 then
                        local dot = aimvector:Dot(direction:GetNormalized())
                        local angle = math.deg(math.acos(math.Clamp(dot, -1, 1)))-5

                        if dot > 0 and angle <= maxangle then
                            local cursordistance = distance * math.sqrt(1 - dot * dot)

                            if cursordistance < closestdistance then
                                if (ent2:GetClass() == "pcr_valem_warps" and ent2:GetIsEnabled()) or (ent2:GetClass() == "pcr_valem_clones" and ent2:GetIsEnabled()) then
                                    if ent2:GetClass() == "pcr_valem_warps" and not ent.Nickpills_pillarchase_valem_DemonicWarp_canexplode then continue end
                                    if ent2:GetClass() == "pcr_valem_clones" and not ent.Nickpills_pillarchase_valem_Trickery_canteleport then continue end
                                    closestdistance = cursordistance
                                    closestent = ent2
                                end
                            end
                        end
                    end
                end
            end

            ent:SetNW2Entity("closestent_valem_pillarchase", closestent)

            if ent:GetNW2Bool("Valem_TruthBind_bool") then 
                if not ent.Valem_TruthBind_bool then
                    ent.Valem_TruthBind_bool = {}

                    ent:EmitSound(
                        "pillarchaserecode/valem/truthbindloop.wav",
                        87,
                        100,
                        2
                    )
                end
                if ent:GetNW2Float("Valem_TruthBind_stamina") <= 0 then
                    ent:SetNW2Bool("Valem_TruthBind_bool", false)
                end
                ent:SetNW2Float("Valem_TruthBind_stamina", math.Clamp(ent:GetNW2Float("Valem_TruthBind_stamina") - 0.2 * ent.Nickpills_pillarchase_valem_TrustBind_stamina_drainmultiplyer, 0, 100) )


                local attackPos = ent:GetPuppet():GetPos() + ent:GetPuppet():GetUp()*40
                local range = 600

                for _, ent2 in pairs(ents.FindInSphere(attackPos, range )) do
                    if (ent2:IsPlayer() or ent2:IsNextBot() or ent2:IsNPC()) and ent2:Health() >= 0.1 then
                        if ent2 == ply then continue end
                        if ent2:IsPlayer() and ent2:Team() == TEAM_SPECTATOR then continue end
                        if bit.band(ent2:GetFlags(), FL_NOTARGET) ~= 0 then continue end

                        if not ConsideredAsEnemy_basepills(ply, ent, ent2) then continue end

                        local adding = 0.4 * ent.Nickpills_pillarchase_valem_TrustBind_impatience_gainmultiplyer
                        if valem_impatiencebar <= 0 then
                            valem_impatiencebar = adding
                        else
                            valem_impatiencebar = valem_impatiencebar + adding
                        end
                        ent2:SetNW2Float("valem_youaresafe_darken_vfx", CurTime()+13)
                        ent2:SetNW2Float("valem_impatience_beamshowup".. ent:EntIndex(), CurTime()+0.2)

                        
                        if not (ent.Valem_TruthBind_bool and ent.Valem_TruthBind_bool[ent2]) or ent.Valem_TruthBind_bool[ent2] <= CurTime() then
                            ent.Valem_TruthBind_bool[ent2] = CurTime()+0.1

                            local effectdata = EffectData()

                            effectdata:SetEntity(ent)
                            effectdata:SetMagnitude(ent2:EntIndex())

                            util.Effect("valem_pillarchase_recode_beam", effectdata, true, true)
                        else
                            ent.Valem_TruthBind_bool[ent2] = CurTime()+0.1
                        end
                    end
                end
                --[[
                    
                
                ]]
            else
                if ent.Valem_TruthBind_bool then
                    ent.Valem_TruthBind_bool = nil

                    local CD = ent.Nickpills_pillarchase_valem_TrustBind_cd
                    ent:SetNW2Float("valem_TruthBind_cd", CurTime() + CD)
                    ent:SetNW2Float("valem_TruthBind_cd_duration", CD)
                        
                    ent:StopSound("pillarchaserecode/valem/truthbindloop.wav")

                end
            end

            if ent:GetNW2Float("valem_impatiencebar") >= 100 then
                if not ent:GetNW2Bool("Valem_impatientmode") and not (ply:GetNWFloat("DisablePlayerMovement_duringjumpscare_pcr") >= CurTime()) then 
                    ent:SetNW2Bool("Valem_impatientmode", true)
                    ent:SetNW2Bool("Valem_TruthBind_bool", false)

                    Gentoi_AdvancedPillSound(
                        {
                            stringe = "pillarchaserecode/valem/RageStart.wav",
                            pitchPercent = 100,
                            volume = 2,
                            soundLevel = 87
                        },
                        ent
                    )


                    local puppet = ent:GetPuppet()
                    local dur = puppet:SequenceDuration(puppet:LookupSequence("RageStart"))
                    ply:SetNWFloat("DisablePlayerMovement_duringjumpscare_pcr", CurTime() + dur + 0.3)
                    ent:SetNW2Float("palpercy_shouldturnaround", CurTime() + 0.5)
                    ent:PillAnim("RageStart")

                    timer.Simple(0.65,function( )
                        if !IsValid(ent) then return end
                        ent:GetPuppet():SetBodygroup(1,1)
                    end)

                end
            end

            if ent:GetNW2Bool("Valem_impatientmode") then 
                valem_impatiencebar = -0.075 * ent.Nickpills_pillarchase_valem_TrustBind_impatience_dduring_drainmultiplyer
                if ent:GetNW2Float("valem_impatiencebar") <= 0 then
                    ent:SetNW2Bool("Valem_impatientmode", false)

                    ent:GetPuppet():SetBodygroup(1,0)
                end
            end
            if ent:GetNW2Float("valem_RageExecution_duration") >= CurTime() then
                valem_impatiencebar = 0
            end

            --valem_impatiencebar = 100
            
            ent:SetNW2Float("valem_impatiencebar", math.Clamp( ent:GetNW2Float("valem_impatiencebar") + valem_impatiencebar, 0, 100) )
        else

            local colorset = Color(255,255,255,255)
            local puppet = ent:GetPuppet()

            local owningentity = ply

            if ent:GetNW2Bool("Valem_demonic_warp_ablity") then
                if not ent.Valem_demonic_warp_ablity_bool then 
                    ent.Valem_demonic_warp_ablity_bool = true

                    if LocalPlayer() == owningentity then
                        ent:EmitSound(
                            "pillarchaserecode/valem/DemonicWarp_loop.wav",
                            87,
                            100,
                            1
                        )

                        ent:CallOnRemove("DemonicWarp_loop", function()
                            ent:StopSound("pillarchaserecode/valem/DemonicWarp_loop.wav")
                        end)
                    end

                end
                colorset = Color(255,255,255,0)
                if LocalPlayer() == owningentity then
                    colorset = Color(255,255,255,255)

                end
            else
                if ent.Valem_demonic_warp_ablity_bool then 
                    if LocalPlayer() == owningentity then
                        ent:RemoveCallOnRemove("DemonicWarp_loop")
                        ent:StopSound("pillarchaserecode/valem/DemonicWarp_loop.wav")
                    end
                    ent.Valem_demonic_warp_ablity_bool = false
                end
            end
            
            puppet:SetRenderMode(RENDERMODE_TRANSALPHA)
            puppet:SetColor(colorset)

        end
    end,


    nick_pcr_basepill_ui_alternativesicons = {
        ["DemonicWarp"] = {
            ["Active"] = function(e,ply,ent)
                return ent:GetNW2Bool("Valem_demonic_warp_ablity")
            end,
            ["Right Click"] = {
                shouldappear = function(e,uselessvar,ply,ent) return true end,
                Name = "Reappear",
            }
        },
        ["truthbind"] = {
            ["Active"] = function(e,ply,ent)
                return ent:GetNW2Bool("Valem_TruthBind_bool")
            end,
            ["Right Click"] = {
                shouldappear = function(e,uselessvar,ply,ent) return true end,
                Name = "Cancel",
            }
        },
    },
    nick_pcr_basepill_ui_activebars = {
        ["InvisBar"] = {
            ["Name"] = "Shriek",
            ["Active"] = function(e,ply,ent)
                return ent:GetNW2Bool("Valem_demonic_warp_ablity")
            end,
            ["Factor"] = function(e,ply,ent)
                return ent:GetNW2Float("Valem_demonic_warp_ablity_meter_ability")/100
            end,
            ["Color"] = Color(125, 125, 255, 255),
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
        ["truthbind"] = {
            ["Name"] = function(ply, ent) return "Truth Bind" end,
            ["Active"] = function(e,ply,ent)
                return ent:GetNW2Bool("Valem_TruthBind_bool")
            end,
            ["Factor"] = function(e,ply,ent)
                return ent:GetNW2Float("Valem_TruthBind_stamina")/100
            end,
            ["Color"] = Color(255, 255, 255, 255),
        },
    },

    gentoi_basepill_buttondown = function(ply,ent,button)
        if SERVER then else return end
        local puppet = ent:GetPuppet()

        if button == ply:GetInfoNum("Nickpills_pillarchase_keybind_changecolor", KEY_0) then
            if SERVER then
                if ply:IsPlayer() then
                    net.Start("valem_modify_entity")
                    net.WriteEntity(ent:GetPuppet())
                    net.Send(ply)
                else
                    if ply:IsPossessed() then
                        net.Start("valem_modify_entity")
                        net.WriteEntity(ent:GetPuppet())
                        net.Send(ply:GetPossessor())
                    end
                end
            end
        end

        if button == 108 then
            if ent:GetNW2Bool("Valem_TruthBind_bool") then
                ent:SetNW2Bool("Valem_TruthBind_bool", false)
                return
            end
        end

        if button == ply:GetInfoNum("Nickpills_pillarchase_valem_keybind_execution", 108) then -- Trickery
            if not ent.Nickpills_pillarchase_valem_Execution_canuse then return end
            if ent:GetNW2Float("Valem_endlag_slowdown") >= CurTime() then return end
            if ply:GetNWFloat("DisablePlayerMovement_duringjumpscare_pcr") >= CurTime() then return end
            if ent:GetNW2Bool("InSwing_snap_valem") then return end
            if ent:GetNW2Bool("Valem_impatientmode") then
                local puppet = ent:GetPuppet()
                local dur = puppet:SequenceDuration(puppet:LookupSequence("RageExecution_start"))
                ply:SetNWFloat("DisablePlayerMovement_duringjumpscare_pcr", CurTime() + dur + 0.3)
                ent:SetNW2Float("palpercy_shouldturnaround", CurTime() + 0.5)
                ent:PillAnim("RageExecution_start")
                
                ent:SetNW2Float("valem_RageExecution_chargeup", CurTime() + dur)

                Gentoi_AdvancedPillSound(
                    {
                        stringe = "pillarchaserecode/valem/ChargeStartUp.wav",
                        pitchPercent = 100,
                        volume = 1,
                        soundLevel = 87
                    },
                    ent
                )

                timer.Simple(dur, function()
                    if !IsValid(ent) then return end
                    ent:SetNW2Float("valem_RageExecution_duration", CurTime() + ent.Nickpills_pillarchase_valem_Execution_duration)
                    Gentoi_AdvancedPillSound(
                        {
                            stringe = "pillarchaserecode/valem/ChargeStartTrig.wav",
                            pitchPercent = 100,
                            volume = 1,
                            soundLevel = 87
                        },
                        ent
                    )
                end)

                return
            end
        end


        if button == 108 then
            if ent:GetNW2Bool("InSwing_snap_valem") then return end
            if ent:GetNW2Bool("Valem_impatientmode") then return end

            if ent:GetNW2Float("Valem_endlag_slowdown") >= CurTime() then return end
            if ply:GetNWFloat("DisablePlayerMovement_duringjumpscare_pcr") >= CurTime() then return end

            if ent:GetNW2Bool("InSwing_agatha") then return end
            if ent.InSwing_agatha_bool then return end

            if ent:GetNW2Bool("Valem_demonic_warp_ablity") then
                ent:SetNW2Bool("Valem_demonic_warp_ablity", false)
                ent:SetNW2Float("Valem_endlag_slowdown", CurTime()+ent.Nickpills_pillarchase_valem_Execution_duration)
                return
            end
        end

        if button == ply:GetInfoNum("Nickpills_pillarchase_valem_keybind_interact", KEY_F) then
            if ent.Valem_demonic_warp_ablity_bool1 then return end
            if ent.valem_RageExecution_duration then return end
            if ent.Valem_TruthBind_bool then return end

            if ent:GetNW2Bool("InSwing_snap_valem") then return end

            if ply:GetNWFloat("DisablePlayerMovement_duringjumpscare_pcr") >= CurTime() then return end


            if ent:GetNW2Bool("Valem_demonic_warp_ablity") then return end

            if ent:GetNW2Bool("InSwing_agatha") then return end
            if ent.InSwing_agatha_bool then return end

            local ent2 = ent:GetNW2Entity("closestent_valem_pillarchase")

            if IsValid(ent2) and ent2:GetClass() == "pcr_valem_clones" then
                ent2:SetIsEnabled(false)

                local puppet = ent:GetPuppet()
                local chosen = ACT_RANGE_ATTACK2
                local layeredAnim = puppet:AddGesture(chosen, false)

                local current = 0
                local playbackRate = 1
                local fadeInTime = 0.25
                local fadeOutTime = 0.35

                timer.Simple(0.5 * (1/playbackRate), function()
                    if !IsValid(ent) then return end
                    if !IsValid(ent2) then return end
                    local effectdata = EffectData()
                    effectdata:SetOrigin(ent2:GetPos() + Vector(0,0,40))
                    util.Effect("valem_pillarchase_recode_black_smokeburst", effectdata)
                    local effectdata = EffectData()
                    effectdata:SetOrigin(ent:GetPos() + Vector(0,0,40))
                    util.Effect("valem_pillarchase_recode_black_smokeburst", effectdata)
                end)
                    

                timer.Simple(0.6 * (1/playbackRate), function()
                    if !IsValid(ent) then return end
                    if !IsValid(ent2) then return end

                    local targetPos = ent2:GetPos()

                    local plyMins, plyMaxs = ply:GetCollisionBounds()

                    local tr = util.TraceHull({
                        start = targetPos,
                        endpos = targetPos,
                        mins = plyMins,
                        maxs = plyMaxs,
                        filter = ply,
                        mask = MASK_PLAYERSOLID
                    })

                    if tr.Hit or tr.StartSolid then
                        local foundPosition = false

                        for radius = 25, 200, 25 do
                            for angle = 0, 360, 45 do
                                local checkPos = targetPos + Vector(
                                    math.cos(math.rad(angle)) * radius,
                                    math.sin(math.rad(angle)) * radius,
                                    0
                                )

                                local check = util.TraceHull({
                                    start = checkPos,
                                    endpos = checkPos,
                                    mins = plyMins,
                                    maxs = plyMaxs,
                                    filter = ply,
                                    mask = MASK_PLAYERSOLID
                                })

                                if not check.Hit and not check.StartSolid then
                                    targetPos = checkPos
                                    foundPosition = true
                                    break
                                end
                            end

                            if foundPosition then break end
                        end
                    end

                    ply:SetPos(targetPos)

                    
                    ent:Rosemary_speedboost_function()

                    local attackPos = ent2:GetPos() + Vector(0,0,40)

                    for _, ent2 in pairs(ents.FindInSphere(attackPos, 400 )) do
                        if (ent2:IsPlayer() or ent2:IsNextBot() or ent2:IsNPC()) and ent2:Health() >= 0.1 then
                            if ent2 == ply then continue end
                            if ent2:IsPlayer() and ent2:Team() == TEAM_SPECTATOR then continue end
                            if bit.band(ent2:GetFlags(), FL_NOTARGET) ~= 0 then continue end

                            if not ConsideredAsEnemy_basepills(ply, ent, ent2) then continue end

                            if IsValid(ent2) then
                                local dist = ent:GetPos():DistToSqr(ent2:GetPos())

                                Gentoi_dynamic_attacking({
                                    ply = ply,
                                    target = ent2,
                                    DamageNumb = ent.Nickpills_pillarchase_valem_trickeryteleport_damage,
                                    damagetype = DMG_PLASMA,
                                    CustomDamageSound = nil,
                                    damagesound = true,
                                    ShouldBlood = true,
                                    flingremoveal = true,
                                    ShouldBloodEffect = true
                                })

                                if !IsValid(ent2) then continue end
                                ent2:SetNW2Float("valem_youaresafe_darken_vfx", CurTime()+ent.Nickpills_pillarchase_valem_Trickery_yoursafe_duration)

                            end
                        end
                    end
                    ent2:Remove()

                end)

                Gentoi_AdvancedPillSound(
                    {
                        stringe = "pillarchaserecode/valem/Snap.wav",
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

                local fadeIn = "OM_GestureFadeIn_snap_" .. layeredAnim.. " ".. ent:EntIndex()
                local fadeOut = "OM_GestureFadeOut_snap_" .. layeredAnim.. " ".. ent:EntIndex()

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
                                ent:SetNW2Bool("InSwing_snap_valem", false)
                            end)
                        end
                    end)
                end)

                ent:SetNW2Bool("InSwing_snap_valem", true)
                return
            end

            if IsValid(ent2) and ent2:GetClass() == "pcr_valem_warps" then
                ent2:SetBeingSnapped(true)

                local puppet = ent:GetPuppet()
                local chosen = ACT_RANGE_ATTACK2
                local layeredAnim = puppet:AddGesture(chosen, false)

                local current = 0
                local playbackRate = 1
                local fadeInTime = 0.25
                local fadeOutTime = 0.35

                timer.Simple(0.6 * (1/playbackRate), function()
                    if !IsValid(ent) then return end
                    ent2:ValemExplode()
                end)

                Gentoi_AdvancedPillSound(
                    {
                        stringe = "pillarchaserecode/valem/Snap.wav",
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

                local fadeIn = "OM_GestureFadeIn_snap_" .. layeredAnim.. " ".. ent:EntIndex()
                local fadeOut = "OM_GestureFadeOut_snap_" .. layeredAnim.. " ".. ent:EntIndex()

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
                                ent:SetNW2Bool("InSwing_snap_valem", false)
                            end)
                        end
                    end)
                end)

                ent:SetNW2Bool("InSwing_snap_valem", true)
                return
            end
        end

        if button == ply:GetInfoNum("Nickpills_pillarchase_valem_keybind_DemonicWarp", KEY_R) then -- Demonic Warp
            if not ent.Nickpills_pillarchase_valem_DemonicWarp_canuse then return end
            if ent:GetNW2Float("valem_demonicwarp_cd") >= CurTime() then return end

            if ent:GetNW2Bool("InSwing_snap_valem") then return end
            if ent:GetNW2Bool("Valem_impatientmode") then return end

            if ent:GetNW2Float("Valem_endlag_slowdown") >= CurTime() then return end
            if ply:GetNWFloat("DisablePlayerMovement_duringjumpscare_pcr") >= CurTime() then return end

            if ent:GetNW2Bool("InSwing_agatha") then return end
            if ent.InSwing_agatha_bool then return end

            if ent:GetNW2Bool("Valem_demonic_warp_ablity") then return end
            ent:SetNW2Bool("Valem_demonic_warp_ablity", true)
            ent:SetNW2Float("Valem_demonic_warp_ablity_meter_ability", 100)

            Gentoi_AdvancedPillSound(
                {
                    stringe = "pillarchaserecode/valem/DemonicWarpStart.wav",
                    pitchPercent = 100,
                    volume = 1,
                    soundLevel = 87
                },
                ent
            )
        end
        if button == ply:GetInfoNum("Nickpills_pillarchase_valem_keybind_Trickery", 108) then -- Trickery
            if not ent.Nickpills_pillarchase_valem_Trickery_canuse then return end
            if ent:GetNW2Float("valem_Trickery_cd") >= CurTime() then return end

            if ent:GetNW2Bool("InSwing_snap_valem") then return end
            if ent:GetNW2Bool("Valem_impatientmode") then return end

            if ent:GetNW2Float("Valem_endlag_slowdown") >= CurTime() then return end
            if ply:GetNWFloat("DisablePlayerMovement_duringjumpscare_pcr") >= CurTime() then return end

            if ent:GetNW2Bool("InSwing_agatha") then return end
            if ent.InSwing_agatha_bool then return end
            
            if ent:GetNW2Bool("Valem_demonic_warp_ablity") then return end


            if ent:GetNW2Float("pcr_valem_clones_count") >= 4 then return end

            local puppet = ent:GetPuppet()
            local dur = puppet:SequenceDuration(puppet:LookupSequence("Summon"))
            ply:SetNWFloat("DisablePlayerMovement_duringjumpscare_pcr", CurTime() + dur + 0.3)
            ent:SetNW2Float("palpercy_shouldturnaround", CurTime() + 0.5)
            ent:PillAnim("Summon")


            ent:valem_pillarchase_hand({
                LifeTime = 1,
                Radius = 0.05,
                Entity = ent:GetPuppet(),
                BonePosition = ent:GetPuppet():LookupBone("RightMiddleFinger2"),
                Origin = ent:GetPos()
            })

            timer.Simple(dur-0.1,function()
                if !IsValid(ent) then return end
                local CD = ent.Nickpills_pillarchase_valem_Trickery_cd
                ent:SetNW2Float("valem_Trickery_cd", CurTime() + CD)
                ent:SetNW2Float("valem_Trickery_cd_duration", CD)
            end)


            timer.Simple(0.9,function()
                if !IsValid(ent) then return end
                local cloneent = ents.Create("pcr_valem_clones")

                if IsValid(cloneent) then

                    cloneent:SetPos(ply:GetPos())
                    cloneent:SetAngles(ent:GetPuppet():GetAngles())
                    cloneent:Spawn()
                    cloneent:Activate()

                    ent:DeleteOnRemove(cloneent)

                    cloneent:SetMoveForwardDuration(6)

                    cloneent:SetPlyOwner(ply)
                    cloneent:SetEntOwner(ent)
                    cloneent:SetPuppetOwner(ent:GetPuppet())

                    cloneent:SetIsEnabled(true)

                    cloneent.Nickpills_pillarchase_valem_trickeryrange_damage = ent.Nickpills_pillarchase_valem_trickeryrange_damage
                    
                    ent:SetNW2Float("pcr_valem_clones_count", ent:GetNW2Float("pcr_valem_clones_count") + 1)

                    cloneent:CallOnRemove("pcr_valem_clones", function()
                        ent:SetNW2Float("pcr_valem_clones_count", ent:GetNW2Float("pcr_valem_clones_count") - 1)
                    end)

                    cloneent.Nickpills_pillarchase_valem_Trickery_detection_rangemultiplyer = ent.Nickpills_pillarchase_valem_Trickery_detection_rangemultiplyer
                    cloneent.Nickpills_pillarchase_valem_Trickery_yoursafe_duration = ent.Nickpills_pillarchase_valem_Trickery_yoursafe_duration

                    local effectdata = EffectData()
                    effectdata:SetOrigin(cloneent:GetPos() + Vector(0,0,40))
                    util.Effect("valem_pillarchase_recode_black_smokeburst", effectdata)

                    ent:valem_pillarchase_hand({
                        LifeTime = 0.6,
                        Radius = 0.6,
                        Entity = cloneent,
                        BonePosition = cloneent:LookupBone("Neck"),
                        Origin = ent:GetPos()
                    })
                end
            end)
            
            Gentoi_AdvancedPillSound(
                {
                    stringe = "pillarchaserecode/valem/SummonClone.wav",
                    pitchPercent = 100,
                    volume = 1,
                    soundLevel = 87
                },
                ent
            )
        end
        if button == ply:GetInfoNum("Nickpills_pillarchase_valem_keybind_TruthBind", KEY_F) then -- Truth Bind
            if not ent.Nickpills_pillarchase_valem_TrustBind_canuse then return end
            if ent:GetNW2Float("valem_TruthBind_cd") >= CurTime() then return end

            if ent:GetNW2Bool("Valem_impatientmode") then return end
            if ent:GetNW2Bool("Valem_TruthBind_bool") then return end
            if ply:GetNWFloat("DisablePlayerMovement_duringjumpscare_pcr") >= CurTime() then return end

            ent:SetNW2Bool("Valem_TruthBind_bool", true)
            ent:SetNW2Float("Valem_TruthBind_stamina", 100)

        end
        if button == KEY_2 then
            --[[
            ]]
        end
    end,
    
    gentoi_basepill_buttonup = function(ply,ent,button)
    end,

    attack = {
        mode = 'trigger',
        func = function(ply, ent)

            if ent:GetNW2Bool("InSwing_snap_valem") then return end

            if ent:GetNW2Float("Valem_endlag_slowdown") >= CurTime() then return end
            if ply:GetNWFloat("DisablePlayerMovement_duringjumpscare_pcr") >= CurTime() then return end

            if ent:GetNW2Bool("InSwing_agatha") then return end
            if ent.InSwing_agatha_bool then return end
            
            if ent:GetNW2Bool("Valem_demonic_warp_ablity") then return end

            if ent:GetNW2Bool("InSwing_agatha") then return end
            if ent.InSwing_agatha_bool then return end

            local puppet = ent:GetPuppet()
            local chosen = ACT_RANGE_ATTACK1
            local layeredAnim = puppet:AddGesture(chosen, false)

            local current = 0
            local playbackRate = 1.3
            local fadeInTime = 0.25
            local fadeOutTime = 0.35

            timer.Simple(0.6 * (1/playbackRate), function()
                if !IsValid(ent) then return end

                local startPos = ply:GetShootPos()
                local endPos = startPos + ent:GetPuppet():GetForward()*400--ply:GetAimVector() * 400
                if ent:GetNW2Bool("Valem_impatientmode") then 
                    --endPos = startPos + ply:GetAimVector() * 900
                end

                local laserdirection = (endPos-startPos):GetNormalized()

                local tr = util.TraceLine({
                    start = startPos,
                    endpos = endPos,
                    mask = MASK_SHOT,
                    filter = function(ent2)
                        if !IsValid(ent2) then return false end

                        if ent2:IsPlayer() then return false end

                        if ent2:IsNPC() then return false end

                        if ent2:IsNextBot() then return false end

                        return true
                    end
                })

                local hits = ents.FindAlongRay(
                    startPos,
                    tr.HitPos,
                    Vector(-40, -40, -40),
                    Vector(40, 40, 40)
                )

                local ClosestEntity
                local ClosestDistance = math.huge

                for _, ent2 in ipairs(hits) do
                    if (ent2:IsPlayer() or ent2:IsNextBot() or ent2:IsNPC()) and ent2:Health() >= 0.1 then
                        if ent2 == ply then continue end
                        if ent2:IsPlayer() and ent2:Team() == TEAM_SPECTATOR then continue end
                        if bit.band(ent2:GetFlags(), FL_NOTARGET) ~= 0 then continue end

                        if not ConsideredAsEnemy_basepills(ply, ent, ent2) then continue end
                        if IsValid(ent2) then

                            local distance = ent2:GetPos():DistToSqr(tr.HitPos)

                            if distance < ClosestDistance then
                                ClosestDistance = distance
                                ClosestEntity = ent2
                            end

                        end
                    end
                end

                ent:SetNW2Entity("InSwing_agatha_entity", NULL)
                if IsValid(ClosestEntity) then
                    tr.HitPos = ClosestEntity:WorldSpaceCenter()
                    ent:SetNW2Entity("InSwing_agatha_entity", ClosestEntity)
                end

                local effectdata = EffectData()

                effectdata:SetStart(startPos)
                effectdata:SetOrigin(tr.HitPos)

                if ent:GetNW2Bool("Valem_impatientmode") then 
                    util.Effect("valem_pillarchase_recode_shootout_red", effectdata)
                else
                    util.Effect("valem_pillarchase_recode_shootout", effectdata)
                end

                local nearest = ent:GetNW2Entity("InSwing_agatha_entity")

                if IsValid(nearest) then
                    if SERVER and ply:IsPlayer() then
                        net.Start("ShakeCamera_gentoim1")
                        net.Send(ply)
                    end
                    local typeofdamage = ent.Nickpills_pillarchase_valem_m1damage_normal

                    if ent:GetNW2Bool("Valem_impatientmode") then 
                        typeofdamage = ent.Nickpills_pillarchase_valem_m1damage_inpatient
                    end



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
                    stringe = "pillarchaserecode/valem/eyeblast.wav",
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