AddCSLuaFile()

if SERVER then
    util.AddNetworkString("stricken_bodycolor_editor_closed")
    util.AddNetworkString("stricken_bodycolor_editor_closed_Alt")
    util.AddNetworkString("stricken_modify_entity")

    net.Receive("stricken_bodycolor_editor_closed", function(_, ply)
        local ent = net.ReadEntity()
        local Float = net.ReadFloat()
        local Vector = net.ReadVector()

        if !IsValid(ply) or !IsValid(ent) then return end
        if ent:GetModel() ~= "models/nick/pillarchaserecode/stricken.mdl" and ent:GetModel() ~= "models/nick/pillarchaserecode/stricken_tank.mdl" then return end

        ent:SetNW2Float("stricken_bodygroupcolor_"..Float.. "R", Vector.x )
        ent:SetNW2Float("stricken_bodygroupcolor_"..Float.. "G", Vector.y )
        ent:SetNW2Float("stricken_bodygroupcolor_"..Float.. "B", Vector.z )
    end)


    local stricken_colors = {
        [0] = {65/255, 2/255, 95/255},             -- Eyes
        [1] = {0, 0, 0},             -- Eyes
        [2] = {205/255, 205/255, 205/255},             -- Eyes
        [3] = {83/255, 46/255, 66/255},             -- Eyes
        [4] = {1, 1, 1},             -- Eyes
        [5] = {1, 1, 1},             -- Eyes
    }

    hook.Add("OnEntityCreated", "stricken_bodycolor_check_spawn", function(ent)
        if !IsValid(ent) then return end

        timer.Simple(0, function()
            if !IsValid(ent) then return end
            if ent:GetModel() ~= "models/nick/pillarchaserecode/stricken.mdl" and ent:GetModel() ~= "models/nick/pillarchaserecode/stricken_tank.mdl" then return end

            for i, v in pairs(stricken_colors) do
                ent:SetNW2Float("stricken_bodygroupcolor_" .. i .. "R", v[1])
                ent:SetNW2Float("stricken_bodygroupcolor_" .. i .. "G", v[2])
                ent:SetNW2Float("stricken_bodygroupcolor_" .. i .. "B", v[3])
            end
        end)
    end)

else
    local stricken_bodycolor_preferences = {}

    if file.Exists("nickpills/stricken_bodycolor_preferences3.json", "DATA") then
        stricken_bodycolor_preferences = util.JSONToTable(file.Read("nickpills/stricken_bodycolor_preferences3.json", "DATA")) or {}
    end

    local strickendrawfunction = function(self, ent)
        local frame = vgui.Create("DFrame")
        frame:SetTitle("")
        frame:SetSize(760, 760)
        frame:Center()
        frame:MakePopup()
        frame:SetSizable(true)

        frame.Paint = function(self, w, h)
            draw.RoundedBox(8, 0, 0, w, h, Color(28, 30, 36))
            draw.RoundedBoxEx(8, 0, 0, w, 40, Color(42, 45, 54), true, true, false, false)

            draw.SimpleText("stricken  /  BODY COLOR EDITOR", "DermaDefaultBold", 16, 20, Color(240, 240, 245), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        ent.CurrentlyBeingEdited_pc2_stricken = true

        local haloHook = "strickenBodycolorEditorHalo_" .. ent:EntIndex()

        hook.Add("PreDrawHalos", haloHook, function()
            if not IsValid(frame) or not IsValid(ent) then
                hook.Remove("PreDrawHalos", haloHook)
            
                if IsValid(ent) then ent.CurrentlyBeingEdited_pc2_stricken = false end
                return
            end

            local pulse = (math.sin(CurTime() * 3) + 1) / 2

            halo.Add( {ent}, Color( 100 + pulse * 100, 80 + pulse * 80, 255, 255 ), 2 + pulse * 4, 2 + pulse * 4, 2, true, false )
        end)

        frame.OnClose = function(self)
            if !IsValid(ent) then return end
            hook.Remove("PreDrawHalos", haloHook)
            for i = 0, ent:GetNumBodyGroups() - 1 do
                local vector3 = ent["stricken_bodygroupcolor_" .. i]

                if vector3 then
                    net.Start("stricken_bodycolor_editor_closed")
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

            ent.CurrentlyBeingEdited_pc2_stricken = false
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

            for name in pairs(stricken_bodycolor_preferences) do
                preferenceList:AddChoice(name)
            end

            if selectedName and stricken_bodycolor_preferences[selectedName] then
                preferenceList:SetValue(selectedName)
            end
        end

        local function SavePresetFile()
            file.Write("nickpills/stricken_bodycolor_preferences3.json", util.TableToJSON(stricken_bodycolor_preferences, true))
        end

        local function GetCurrentColors()
            local colors = {}

            for i = 0, ent:GetNumBodyGroups() - 1 do
                local color = ent["stricken_bodygroupcolor_" .. i] or {1, 1, 1}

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

            local bodygroupcolor = ent["stricken_bodygroupcolor_" .. bodygroupID] or {1, 1, 1}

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

                ent["stricken_bodygroupcolor_" .. bodygroupID] = { color.r / 255, color.g / 255, color.b / 255 }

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
                    ent["stricken_bodygroupcolor_" .. bodygroupID] = { color[1], color[2], color[3] }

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

            if stricken_bodycolor_preferences[name] then
                Derma_Query(
                    "A preset with this name already exists. Overwrite it?",
                    "Overwrite Preset",
                    "Overwrite",
                    function()
                        if not IsValid(ent) then return end

                        stricken_bodycolor_preferences[name] = GetCurrentColors()
                        SavePresetFile()
                        RefreshPresetList(name)
                        preferenceName:SetText("")
                    end,
                    "Cancel"
                )

                return
            end

            stricken_bodycolor_preferences[name] = GetCurrentColors()

            SavePresetFile()
            RefreshPresetList(name)
            preferenceName:SetText("")
        end

        saveButton.DoClick = function()
            if not IsValid(ent) then return end

            local name = preferenceList:GetValue()

            if not stricken_bodycolor_preferences[name] then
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

                    stricken_bodycolor_preferences[name] = GetCurrentColors()

                    SavePresetFile()
                    RefreshPresetList(name)
                end,
                "Cancel"
            )
        end

        loadButton.DoClick = function()
            if not IsValid(ent) then return end

            local name = preferenceList:GetValue()
            local colors = stricken_bodycolor_preferences[name]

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

            if not stricken_bodycolor_preferences[name] then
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
                    if not stricken_bodycolor_preferences[name] then return end

                    stricken_bodycolor_preferences[name] = nil

                    SavePresetFile()
                    RefreshPresetList()
                end,
                "Cancel"
            )
        end

        resetColorsButton.DoClick = function()
            if not IsValid(ent) then return end

            local colors = {

                [0] = {65/255, 2/255, 95/255},             -- Eyes
                [1] = {0, 0, 0},             -- Eyes
                [2] = {205/255, 205/255, 205/255},             -- Eyes
                [3] = {83/255, 46/255, 66/255},             -- Eyes
                [4] = {1, 1, 1},             -- Eyes
                [5] = {1, 1, 1},             -- Eyes
            }

            Derma_Query(
                "Restore the original stricken bodygroup colors?",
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


    net.Receive("stricken_modify_entity", function()
        local ply = LocalPlayer()
        local ent = net.ReadEntity()

        if !IsValid(ply) then return end
        if !IsValid(ent) then return end

        strickendrawfunction(ent, ent)
    end)


    properties.Add("ragdoll_custom_property_stricken", {
        MenuLabel = "Edit Bodycolor",
        Order = 1000,
        MenuIcon = "icon16/color_wheel.png",

        Filter = function(self, ent, ply)
            if not IsValid(ent) then return false end
            if ent:GetModel() ~= "models/nick/pillarchaserecode/stricken.mdl" and ent:GetModel() ~= "models/nick/pillarchaserecode/stricken_tank.mdl" then return false end

            return true
        end,

        Action = function(self, ent)
            strickendrawfunction(self, ent)
        end,

        Receive = function(self, length, ply)
        end
    })
    --"models/nick/pillarchaserecode/stricken_tank.mdl"
    hook.Add("PostDrawTranslucentRenderables", "stricken_colorcode_pillarchase2recode", function()
        for _, ent in pairs(table.Add( ents.FindByModel("models/nick/pillarchaserecode/stricken.mdl"), ents.FindByModel("models/nick/pillarchaserecode/stricken_tank.mdl") )) do
            if not IsValid(ent) then continue end
            if ent:GetNoDraw() then continue end

            if not ent.CurrentlyBeingEdited_pc2_stricken then
                for i = 0, 10 do
                    ent["stricken_bodygroupcolor_" .. i] = {
                        ent:GetNW2Float("stricken_bodygroupcolor_" .. i .. "R"),
                        ent:GetNW2Float("stricken_bodygroupcolor_" .. i .. "G"),
                        ent:GetNW2Float("stricken_bodygroupcolor_" .. i .. "B")
                    }
                end
            else
                ent.stricken_bodygroupcolor_0 = ent.stricken_bodygroupcolor_0 or stricken_colors[0]
                ent.stricken_bodygroupcolor_1 = ent.stricken_bodygroupcolor_1 or stricken_colors[1]
                ent.stricken_bodygroupcolor_2 = ent.stricken_bodygroupcolor_2 or stricken_colors[2]
                ent.stricken_bodygroupcolor_3 = ent.stricken_bodygroupcolor_3 or stricken_colors[3]
                ent.stricken_bodygroupcolor_4 = ent.stricken_bodygroupcolor_4 or stricken_colors[4]
                ent.stricken_bodygroupcolor_5 = ent.stricken_bodygroupcolor_5 or stricken_colors[5]
                ent.stricken_bodygroupcolor_6 = ent.stricken_bodygroupcolor_6 or stricken_colors[6]
                ent.stricken_bodygroupcolor_7 = ent.stricken_bodygroupcolor_7 or stricken_colors[7]
                ent.stricken_bodygroupcolor_8 = ent.stricken_bodygroupcolor_8 or stricken_colors[8]
                ent.stricken_bodygroupcolor_9 = ent.stricken_bodygroupcolor_9 or stricken_colors[9]
                ent.stricken_bodygroupcolor_10 = ent.stricken_bodygroupcolor_10 or stricken_colors[10]
            end

            local bodygroups = {}

            for i = 0, 10 do
                bodygroups[i] = ent:GetBodygroup(i)
            end
            
            render.SetBlend(ent:GetColor().a / 255)

            -- strickenWhite
            render.SetColorModulation(unpack(ent.stricken_bodygroupcolor_0))
            ent:DrawModel()
            ent:SetBodygroup(0, 1)

            -- strickenBlack
            render.SetColorModulation(unpack(ent.stricken_bodygroupcolor_1))
            ent:DrawModel()
            ent:SetBodygroup(1, 1)

            -- strickenDarkerBlack
            render.SetColorModulation(unpack(ent.stricken_bodygroupcolor_2))
            ent:DrawModel()
            ent:SetBodygroup(2, 1)

            -- strickenEndo
            render.SetColorModulation(unpack(ent.stricken_bodygroupcolor_3))
            ent:DrawModel()
            ent:SetBodygroup(3, 1)

            -- strickenWires
            render.SetColorModulation(unpack(ent.stricken_bodygroupcolor_4))
            ent:DrawModel()
            ent:SetBodygroup(4, 1)

            -- Collar
            render.SetColorModulation(unpack(ent.stricken_bodygroupcolor_5))
            ent:DrawModel()
            ent:SetBodygroup(5, 1)

            -- Button
            render.SetColorModulation(unpack(ent.stricken_bodygroupcolor_6))
            ent:DrawModel()
            ent:SetBodygroup(6, 1)

            -- Teeth
            render.SetColorModulation(unpack(ent.stricken_bodygroupcolor_7))
            ent:DrawModel()
            ent:SetBodygroup(7, 1)

            -- screen
            render.SetColorModulation(unpack(ent.stricken_bodygroupcolor_8))
            ent:DrawModel()
            ent:SetBodygroup(8, 1)

            -- strickenCuffs
            render.SetColorModulation(unpack(ent.stricken_bodygroupcolor_9))
            ent:DrawModel()
            ent:SetBodygroup(9, 1)

            -- strickenCuffs
            render.SetColorModulation(unpack(ent.stricken_bodygroupcolor_10))
            ent:DrawModel()
            ent:SetBodygroup(10, 1)

            render.SetColorModulation(1, 1, 1)
            render.SetBlend(1)

            for i = 0, 10 do
                ent:SetBodygroup(i, bodygroups[i])
            end
        end
    end)


    hook.Add("PreDrawOutlines_nick_base", "stricken_colorcode_pillarchase2recode", function()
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

        if ent:GetNW2Bool("stricken_pcr_bool") then 
            local EntityTable1 = {}
            local EntityTable2 = {}

            for i,ent2 in ipairs(entityTable_pillarchase_recode()) do
                if ent2:GetNW2Float("stricken_screech_vfx") > CurTime() then table.insert(EntityTable1, ent2) end
                if ent2:GetNW2Float("stricken_infection_vfx") > CurTime() then table.insert(EntityTable2, ent2) end
            end

            if #EntityTable1 > 0 then
                nick_base_halo.Add( EntityTable1, Color(255,255,255,255), 2, true )
            end
            if #EntityTable2 > 0 then
                nick_base_halo.Add( EntityTable2, Color(255,0,255,255), 2, true )
            end
        end
    end)


    local duration = 7
    local startTime = CurTime()
    local fadeduration = 1.4

    local previewModel = ClientsideModel("models/props_phx/construct/metal_angle360.mdl", RENDERGROUP_TRANSLUCENT)
    if IsValid(previewModel) then
        previewModel:SetNoDraw(true)
        previewModel:SetRenderMode(RENDERMODE_TRANSCOLOR)
        previewModel:SetModelScale(2)
    end

    hook.Add("PostDrawTranslucentRenderables", "strickenRing_pcr_nick", function()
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

        if ent:GetNW2Bool("stricken_pcr_bool") then else return end

        local pos = ent:LocalToWorld(Vector(0, 0, 50)) + ent:GetPuppet():GetUp()*0
        local tr = util.TraceLine({
            start = ply:GetShootPos(),
            endpos = ply:GetShootPos() + ply:GetAimVector() * 10000,
            filter = ply
        })
        if drgbase then
            tr = ent:GetEyeTrace()
        end

        pos = tr.HitPos

        ent.stricken_throwing_duration_indicate_lerp = ent.stricken_throwing_duration_indicate_lerp and Lerp(FrameTime()*9, ent.stricken_throwing_duration_indicate_lerp, ent:GetNW2Float("stricken_throwing_duration_indicate") >=CurTime() and 1 or 0) or 0
        if ent.stricken_throwing_duration_indicate_lerp <= 0.02 then return end
        
        if not IsValid(previewModel) then return end

        local alpha = 175 * ent.stricken_throwing_duration_indicate_lerp

        local ang = ply:GetAimVector():Angle()

        previewModel:SetPos(pos)
        previewModel:SetAngles(Angle(0, ang.y, 0))
        previewModel:SetColor(Color(0, 255, 0, alpha))
        previewModel:SetMaterial("models/debug/debugwhite")

        render.SetColorModulation(0, 1, 0)
        render.SetBlend(alpha / 255)
        render.SuppressEngineLighting(true)
        cam.IgnoreZ(true)

        previewModel:DrawModel()

        cam.IgnoreZ(false)
        render.SuppressEngineLighting(false)
        render.SetColorModulation(1, 1, 1)
        render.SetBlend(1)
    end)


end


--[[










]]

if CLIENT then
    resource.AddFile("resource/fonts/chalkboard.ttf")

    surface.CreateFont("stricken_font_small", {
        font = "Chalk Board",
        size = 60 * 0.8,
        weight = 700,
        antialias = true
    })

    surface.CreateFont("stricken_font_big", {
        font = "chalk board",
        size = 90 * 0.9,
        weight = 700,
        antialias = true
    })
end


local preservedmats = {
    ["CustardIcon"] = Material("icons/pillarchase/CustardIcon.png"),
    ["ShriekIcon"] = Material("icons/pillarchase/ShriekIcon.png"),
    ["vignete"] = Material("icons/pillarchase/vignete.png"),
    ["pillarchase_squareicon"] = Material("icons/pillarchase/pillarchase_squareicon.png"),

    ["Raging Leap"] = Material("icons/pillarchase/Raging Leap.png"),
    ["Rubble Toss"] = Material("icons/pillarchase/Rubble Toss.png"),
}
pk_pills.register('pill_pillarchaserecode_stricken', {

    printName='Stricken',
    pc2_recode_pill = true,
    model="models/nick/pillarchaserecode/stricken.mdl",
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
            StrickenTank_in = "StrickenTank_in",
            Throw = "Throw",
            Slam= "Slam",
            strickenTANK_OUT = "strickenTANK_OUT",
        },
        animrates={
            deploy = 1.5,
            walk= function(ent)
                if ent:GetNW2Bool("Stricken_isintank") then return GetConVar("Nickpills_pillarchase_walkframes"):GetBool() and ent:GetPillUser():GetVelocity():Length()/100*2 or 2 end
                return GetConVar("Nickpills_pillarchase_walkframes"):GetBool() and ent:GetPillUser():GetVelocity():Length()/90*2 or 2
            end,
            run= function(ent)
                if ent:GetNW2Bool('stricken_drinking_mode') then return GetConVar("Nickpills_pillarchase_walkframes"):GetBool() and ent:GetPillUser():GetVelocity():Length()/90*2 or 2 end
                return GetConVar("Nickpills_pillarchase_walkframes"):GetBool() and ent:GetPillUser():GetVelocity():Length()/420*1.175 or 1.175
            end,
        },
        ShouldMoveRotate_lerpspeed={
        },
        ShouldMoveRotate={
            Slam =function(ent) 
                if ent:GetNW2Float('stricken_slamshiftlock') >= CurTime() then return "shiftlock" end
            end, 
            Throw= function(ent) 
                if ent:GetNW2Float('stricken_throwing_shiftlock_duraion') >= CurTime() then return "shiftlock" end
            end,
            idle= function(ent) 
                if ent:GetNW2Bool('stricken_shriek_mode') then return "shiftlock" end
                if ent:GetPillUser():IsOnGround() then
                    return 'notanything'
                else
                    return 'notshftlock'
                end
            end,
            run= function(ent)
                if ent:GetNW2Bool('stricken_shriek_mode') then return "shiftlock" end
                return 'notshftlock'
            end,
            walk= function(ent)
                if ent:GetNW2Bool('stricken_shriek_mode') then return "shiftlock" end
                return 'notshftlock'
            end,
        },

        ShouldAlternate={
            run= function(ent)
                if ent:GetNW2Bool("Stricken_isintank") then
                else
                    if ent:GetNW2Float("StrickenSpeedBoost") >= CurTime() then
                        return "shake"
                    end
                end
                if ent:GetNW2Bool('stricken_drinking_mode') then return "walk" end
            end,
        },
    },

    gentoi_basepill_camtable = function(ply,ent)
        local basetable =  {
            startoffset = Vector(25,0,25),  -- left-up, front-back, up-down
            dist=110,
            fov = ply:GetInfoNum("gentoipills_basefov", 80),
            id = 0,
            transition = 2,
            bonecenter = "UpperTorso",
            cameraentity = ent:GetPuppet()
        }

        if ent:GetNW2Bool("Stricken_isintank") then
            basetable =  {
                startoffset = Vector(45,0,25),  -- left-up, front-back, up-down
                dist=175,
                fov = ply:GetInfoNum("gentoipills_basefov", 80),
                id = 1,
                transition = 2,
                bonecenter = "UpperTorso",
                cameraentity = ent:GetPuppet()
            }
        end

        ent.stricken_throwing_camswap_lerp = ent.stricken_throwing_camswap_lerp and Lerp(FrameTime()*6, ent.stricken_throwing_camswap_lerp, ent:GetNW2Float("stricken_throwing_camswap") >= CurTime() and 1 or 0) or 0
        basetable["startoffset"] = basetable["startoffset"] + Vector(0,0,40*ent.stricken_throwing_camswap_lerp)

        ent.stricken_throwing_infov_lerp = ent.stricken_throwing_infov_lerp and Lerp(FrameTime()*3, ent.stricken_throwing_infov_lerp, ent:GetNW2Float("stricken_throwing_infov") >= CurTime() and 1 or 0) or 0
        basetable["fov"] = basetable["fov"] -15 *ent.stricken_throwing_infov_lerp

        ent.stricken_throwing_outfov_lerp = ent.stricken_throwing_outfov_lerp and Lerp(FrameTime()*6, ent.stricken_throwing_outfov_lerp, ent:GetNW2Float("stricken_throwing_outfov") >= CurTime() and 1 or 0) or 0
        basetable["fov"] = basetable["fov"] + 15 *ent.stricken_throwing_outfov_lerp
        --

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
                if ent:GetNW2Bool("Stricken_isintank") then
                return preservedmats["Raging Leap"]
                else
                    return preservedmats["CustardIcon"]
                end
            end,
            keybind = function(uselessvar,ply,ent)
                local input2 = ply:GetInfoNum("Nickpills_pillarchase_stricken_keybind_ability1", KEY_R)
                local name = input.GetKeyName(input2)
                return string.upper(name)
            end,

            cooldown = function(uselessvar,ply,ent)
                if ent:GetNW2Bool("Stricken_isintank") then return ent:GetNW2Float("stricken_RagingLeap_cd") end
                return ent:GetNW2Float("stricken_InfectedCustard_cd")
            end,
            maximumcooldown = function(uselessvar,ply,ent)
                if ent:GetNW2Bool("Stricken_isintank") then return ent:GetNW2Float("stricken_RagingLeap_cd_dur") end
                return ent:GetNW2Float("stricken_InfectedCustard_cd_dur")
            end,
            Name = function(ply,ent)
                if ent:GetNW2Bool("Stricken_isintank") then return "Raging Leap" end
                return "Infected Custard"
            end,
            survivor = false,
            font = "CreditsText",
        },
        [2] = {
            shouldappear = function(e,uselessvar,ply,ent)
                return true
            end,
            icons = function(uselessvar,ply,ent)
                if ent:GetNW2Bool("Stricken_isintank") then
                    return preservedmats["Rubble Toss"]
                else
                    return preservedmats["ShriekIcon"]
                end
            end,
            keybind = function(uselessvar,ply,ent)
                local input2 = ply:GetInfoNum("Nickpills_pillarchase_stricken_keybind_ability2", 108)
                local name = input.GetKeyName(input2)
                return string.upper(name)
            end,
            cooldown = function(uselessvar,ply,ent)
                if ent:GetNW2Bool("Stricken_isintank") then return ent:GetNW2Float("stricken_Rubbletoss_cd") end
                return ent:GetNW2Float("stricken_Shriek_cd")
            end,
            maximumcooldown = function(uselessvar,ply,ent)
                if ent:GetNW2Bool("Stricken_isintank") then return ent:GetNW2Float("stricken_Rubbletoss_cd_dur") end
                return ent:GetNW2Float("stricken_Shriek_cd_dur")
            end,
            Name = function(ply,ent)

                if ent:GetNW2Bool("Stricken_isintank") then return "Rubble Toss" end
                return "Shriek"
            end,
        },
    },

    gentoi_basepill_event = function(ply, ent, event)
        if event == "Step" then
            local sequence = ent:GetPuppet():GetSequence()
            local animName = ent:GetPuppet():GetSequenceName(sequence)

            if ent:GetNW2Bool("Stricken_isintank") then
                Gentoi_AdvancedPillSound(
                    {
                        stringe = "pillarchaserecode/Stricken/giantstep"..math.random(1,2)..".wav",
                        pitchPercent = 85,
                        volume = 0.7,
                        soundLevel = 90
                    },
                    ent
                )
            else
                Gentoi_AdvancedPillSound(
                    {
                        stringe = "pillarchaserecode/Stricken/footstep"..math.random(1,2)..".wav",
                        pitchPercent = 85,
                        volume = 0.7,
                        soundLevel = 90
                    },
                    ent
                )
            end
        end
    end,



    gentoi_basepill_uifunction_drawfunction=function(ply,ent,puppet)
        local screenW, screenH = ScrW(), ScrH()
        local iconize = ScreenScale(50)
        local biggericoon = ScreenScale(100)

        if ent:GetNW2Bool("Stricken_tanktransform") then

            local x, y = ScrW() * 0.5 - ScreenScale(100), ScrH() - ScreenScale(150)
            local xscale, yscale = ScreenScale(200), ScreenScale(65)

            surface.SetMaterial(preservedmats["pillarchase_squareicon"])
            surface.SetDrawColor(255, 255, 255, 255)
            surface.DrawTexturedRect(x,y,xscale,yscale)

            local input2 = ply:GetInfoNum("Nickpills_pillarchase_stricken_keybind_transformE", KEY_F)
            local name = input.GetKeyName(input2)
             
            draw.SimpleText(
                "["..string.upper(name).."] TO TRANSFORM!",
                "stricken_font_big",
                x + xscale * 0.5,
                y + ScreenScale(12),
                Color(50, 150, 255, 255),
                TEXT_ALIGN_CENTER,
                TEXT_ALIGN_TOP
            )

            draw.SimpleText(
                "INFECTION IS RAPIDLY DRAINING!",
                "stricken_font_small",
                x + xscale * 0.5,
                y + yscale - ScreenScale(15),
                Color(255, 50, 50, 255),
                TEXT_ALIGN_CENTER,
                TEXT_ALIGN_BOTTOM
            )
        end
    end,

    nick_pcr_basepill_horizontalbar = {
        ["RageMetr"] = {
            ["Active"] = function(e,ply,ent) return true end,
            ["Name"] = "Infection",
            ["NormalBar"] = {
                ["Color"] = function(e,ply,ent) return Color(255, 175, 175, 255) end,
                ["Factor"] = function(e,ply,ent) 


                    ent.stricken_pillarchase_bar_lerp = ent.stricken_pillarchase_bar_lerp and Lerp(FrameTime()*9, ent.stricken_pillarchase_bar_lerp, ent:GetNW2Float("stricken_pillarchase_bar") / 100) or 0
                    local factor = ent.stricken_pillarchase_bar_lerp

                    return factor
                end,
            },
        }
    },

    nick_pcr_basepill_ui_activebars = {
        ["charge"] = {
            ["Name"] = "Speed Boost",
            ["Active"] = function(e,ply,ent)
                return ent:GetNW2Float("StrickenSpeedBoost") >= CurTime()
            end,
            ["Factor"] = function(e,ply,ent)
                return (ent:GetNW2Float("StrickenSpeedBoost") - CurTime())/3.55
            end,
            ["Color"] = Color(255, 25, 255, 255),
        }
    },

    gentoi_basepill_settingsinit = function(ply, ent)
        ent.nick_pc2_settingsapplied_state1 = 1
        if SERVER then
            ent.Nickpills_pillarchase_stricken_health_stricken = GetConVar("Nickpills_pillarchase_stricken_health_stricken"):GetFloat()

            -- base stats
            ent.Nickpills_pillarchase_stricken_walk_normal = GetConVar("Nickpills_pillarchase_stricken_walk_normal"):GetFloat()
            ent.Nickpills_pillarchase_stricken_run_normal = GetConVar("Nickpills_pillarchase_stricken_run_normal"):GetFloat()
            ent.Nickpills_pillarchase_strickeny_crawl_normal = GetConVar("Nickpills_pillarchase_strickeny_crawl_normal"):GetFloat()
            ent.Nickpills_pillarchase_stricken_jumppower_normal = GetConVar("Nickpills_pillarchase_stricken_jumppower_normal"):GetFloat()

            -- screaming stats
            ent.Nickpills_pillarchase_stricken_walk_screaming = GetConVar("Nickpills_pillarchase_stricken_walk_screaming"):GetFloat()
            ent.Nickpills_pillarchase_stricken_run_screaming = GetConVar("Nickpills_pillarchase_stricken_run_screaming"):GetFloat()
            ent.Nickpills_pillarchase_strickeny_crawl_screaming = GetConVar("Nickpills_pillarchase_strickeny_crawl_screaming"):GetFloat()
            ent.Nickpills_pillarchase_stricken_jumppower_screaming = GetConVar("Nickpills_pillarchase_stricken_jumppower_screaming"):GetFloat()

            -- Tank stats
            ent.Nickpills_pillarchase_stricken_walk_tank = GetConVar("Nickpills_pillarchase_stricken_walk_tank"):GetFloat()
            ent.Nickpills_pillarchase_stricken_run_tank = GetConVar("Nickpills_pillarchase_stricken_run_tank"):GetFloat()
            ent.Nickpills_pillarchase_strickeny_crawl_tank = GetConVar("Nickpills_pillarchase_strickeny_crawl_tank"):GetFloat()
            ent.Nickpills_pillarchase_stricken_jumppower_tank = GetConVar("Nickpills_pillarchase_stricken_jumppower_tank"):GetFloat()

            -- m1 stats
            ent.Nickpills_pillarchase_stricken_m1_damage = GetConVar("Nickpills_pillarchase_stricken_m1_damage"):GetFloat()
            ent.Nickpills_pillarchase_stricken_m1_tank_damage = GetConVar("Nickpills_pillarchase_stricken_m1_tank_damage"):GetFloat()
            ent.Nickpills_pillarchase_stricken_screech_minimum_damage = GetConVar("Nickpills_pillarchase_stricken_screech_minimum_damage"):GetFloat()
            ent.Nickpills_pillarchase_stricken_screech_maximum_damage = GetConVar("Nickpills_pillarchase_stricken_screech_maximum_damage"):GetFloat()
            ent.Nickpills_pillarchase_stricken_custard_burst_damage = GetConVar("Nickpills_pillarchase_stricken_custard_burst_damage"):GetFloat()
            ent.Nickpills_pillarchase_stricken_leap_minimum_damage = GetConVar("Nickpills_pillarchase_stricken_leap_minimum_damage"):GetFloat()
            ent.Nickpills_pillarchase_stricken_leap_maximum_damage = GetConVar("Nickpills_pillarchase_stricken_leap_maximum_damage"):GetFloat()
            ent.Nickpills_pillarchase_stricken_leap_land_damage = GetConVar("Nickpills_pillarchase_stricken_leap_land_damage"):GetFloat()
            ent.Nickpills_pillarchase_stricken_rock_damage = GetConVar("Nickpills_pillarchase_stricken_rock_damage"):GetFloat()

            -- Custard
            ent.Nickpills_pillarchase_stricken_canusecustard = GetConVar("Nickpills_pillarchase_stricken_canusecustard"):GetBool()
            ent.Nickpills_pillarchase_stricken_canusedrink = GetConVar("Nickpills_pillarchase_stricken_canusedrink"):GetBool()
            ent.Nickpills_pillarchase_stricken_canusedeploy = GetConVar("Nickpills_pillarchase_stricken_canusedeploy"):GetBool()
            ent.Nickpills_pillarchase_stricken_custard_drink_cd = GetConVar("Nickpills_pillarchase_stricken_custard_drink_cd"):GetFloat()
            ent.Nickpills_pillarchase_stricken_deploy_inflict_duration = GetConVar("Nickpills_pillarchase_stricken_deploy_inflict_duration"):GetFloat()
            ent.Nickpills_pillarchase_stricken_deploy_inflict_persecond = GetConVar("Nickpills_pillarchase_stricken_deploy_inflict_persecond"):GetFloat()
            ent.Nickpills_pillarchase_stricken_deploy_inflict_tickspeed = GetConVar("Nickpills_pillarchase_stricken_deploy_inflict_tickspeed"):GetFloat()
            ent.Nickpills_pillarchase_stricken_deploy_infectiongive = GetConVar("Nickpills_pillarchase_stricken_deploy_infectiongive"):GetFloat()
            ent.Nickpills_pillarchase_stricken_deploy_cd = GetConVar("Nickpills_pillarchase_stricken_deploy_cd"):GetFloat()
            ent.Nickpills_pillarchase_stricken_deploy_radius_multiplyer = GetConVar("Nickpills_pillarchase_stricken_deploy_radius_multiplyer"):GetFloat()
            ent.Nickpills_pillarchase_stricken_deploy_explode_radius_multiplyer = GetConVar("Nickpills_pillarchase_stricken_deploy_explode_radius_multiplyer"):GetFloat()

            -- Screech
            ent.Nickpills_pillarchase_stricken_canusescreech = GetConVar("Nickpills_pillarchase_stricken_canusescreech"):GetBool()
            ent.Nickpills_pillarchase_stricken_screech_speedmultiplyer = GetConVar("Nickpills_pillarchase_stricken_screech_speedmultiplyer"):GetFloat()
            ent.Nickpills_pillarchase_stricken_screech_scalemultiplyer = GetConVar("Nickpills_pillarchase_stricken_screech_scalemultiplyer"):GetFloat()
            ent.Nickpills_pillarchase_stricken_screech_screecheffectduration = GetConVar("Nickpills_pillarchase_stricken_screech_screecheffectduration"):GetFloat()
            ent.Nickpills_pillarchase_stricken_screech_screechdecay_multiplyer = GetConVar("Nickpills_pillarchase_stricken_screech_screechdecay_multiplyer"):GetFloat()
            ent.Nickpills_pillarchase_stricken_screech_canburst_custards = GetConVar("Nickpills_pillarchase_stricken_screech_canburst_custards"):GetBool()
            ent.Nickpills_pillarchase_stricken_screech_custard_infectiongive = GetConVar("Nickpills_pillarchase_stricken_screech_custard_infectiongive"):GetFloat()
            ent.Nickpills_pillarchase_stricken_screech_shouldspeedboost = GetConVar("Nickpills_pillarchase_stricken_screech_shouldspeedboost"):GetBool()
            ent.Nickpills_pillarchase_stricken_screech_speedboostduration = GetConVar("Nickpills_pillarchase_stricken_screech_speedboostduration"):GetFloat()

            -- Transform / Infection meter
            ent.Nickpills_pillarchase_stricken_infectionmeter_cantransform = GetConVar("Nickpills_pillarchase_stricken_infectionmeter_cantransform"):GetBool()
            ent.Nickpills_pillarchase_stricken_infectionmeter_drain_multiplyer = GetConVar("Nickpills_pillarchase_stricken_infectionmeter_drain_multiplyer"):GetFloat()
            ent.Nickpills_pillarchase_stricken_infectionmeter_drain_transforming_multiplyer = GetConVar("Nickpills_pillarchase_stricken_infectionmeter_drain_transforming_multiplyer"):GetFloat()
            ent.Nickpills_pillarchase_stricken_infectionmeter_drain_tank_multiplyer = GetConVar("Nickpills_pillarchase_stricken_infectionmeter_drain_tank_multiplyer"):GetFloat()
            ent.Nickpills_pillarchase_stricken_infectionmeter_m1give = GetConVar("Nickpills_pillarchase_stricken_infectionmeter_m1give"):GetFloat()
            ent.Nickpills_pillarchase_stricken_custard_drink_infectiongive = GetConVar("Nickpills_pillarchase_stricken_custard_drink_infectiongive"):GetFloat()

            -- Raging Leap
            ent.Nickpills_pillarchase_stricken_canuseragingleap = GetConVar("Nickpills_pillarchase_stricken_canuseragingleap"):GetBool()
            ent.Nickpills_pillarchase_stricken_ragingleap_cd = GetConVar("Nickpills_pillarchase_stricken_ragingleap_cd"):GetFloat()
            ent.Nickpills_pillarchase_stricken_ragingleap_horizontalpower_multiplyer = GetConVar("Nickpills_pillarchase_stricken_ragingleap_horizontalpower_multiplyer"):GetFloat()
            ent.Nickpills_pillarchase_stricken_ragingleap_verticalpower_multiplyer = GetConVar("Nickpills_pillarchase_stricken_ragingleap_verticalpower_multiplyer"):GetFloat()
            ent.Nickpills_pillarchase_stricken_ragingleap_ragdollstun_duration = GetConVar("Nickpills_pillarchase_stricken_ragingleap_ragdollstun_duration"):GetFloat()
            ent.Nickpills_pillarchase_stricken_ragingleap_stunrange_multiplyer = GetConVar("Nickpills_pillarchase_stricken_ragingleap_stunrange_multiplyer"):GetFloat()

            -- Rubble Toss
            ent.Nickpills_pillarchase_stricken_canRubbleToss = GetConVar("Nickpills_pillarchase_stricken_canRubbleToss"):GetBool()
            ent.Nickpills_pillarchase_stricken_canRubbleToss_speedmultiplyer = GetConVar("Nickpills_pillarchase_stricken_canRubbleToss_speedmultiplyer"):GetFloat()
            ent.Nickpills_pillarchase_stricken_RubbleToss_cd = GetConVar("Nickpills_pillarchase_stricken_RubbleToss_cd"):GetFloat()
        end
    end,

    gentoi_basepill_init=function(ply,ent,puppet)
        ent.formTable.gentoi_basepill_settingsinit(ply,ent,puppet)

        if SERVER then
            local health = ent.Nickpills_pillarchase_stricken_health_stricken or 100
            ply:SetMaxHealth(health)
            ply:SetHealth(health)
        end

        if SERVER then
            ent:SetNW2Bool("stricken_pcr_bool", true)
            ply:SetNW2String("gentoi_chasemusic_audio","pillarchaserecode/stricken/stricken_theme.wav")

            ply.Gentoi_AttacterCustomFunction = function(table1, table2)
                if !IsValid(ent) then return end

                local entityfall = table2[1]
                local dmg = table2[2]

                if not ent:GetNW2Bool("InSwing_agatha") then return end
                if ent:GetNW2Bool("InSwing_agatha_nokillanim") then return end
                if ent:GetNW2Bool("GoliathanLeap_grabplayer") then return end

                if entityfall:IsPlayer() or entityfall:IsNPC() or entityfall:IsNextBot() then else return end

                if !IsValid(entityfall) then return end
                if entityfall:Health() - dmg:GetDamage()*1 <= 0.1 then
                    dmg:SetDamage(0)
                    ent:PillAnim('KillAnim', 1)

                    if ent:GetNW2Bool("Stricken_isintank") then
                        Gentoi_AdvancedPillSound(
                            {
                                stringe = "pillarchaserecode/stricken/tankjumpscare.wav",
                                pitchPercent = 100,
                                volume = 2,
                                soundLevel = 87
                            },
                            ent
                        )
                    else
                        Gentoi_AdvancedPillSound(
                            {
                                stringe = "pillarchaserecode/stricken/jumpscare.wav",
                                pitchPercent = 100,
                                volume = 2,
                                soundLevel = 87
                            },
                            ent
                        )
                    end

                    if not ent:GetNW2Bool('Stricken_isintank') then
                        timer.Simple(2.4,function()
                            if !IsValid(ent) then return end
                            local ed = EffectData()

                            ed:SetOrigin(ent:GetPos())
                            ed:SetEntity(ent:GetPuppet())

                            util.Effect("stricken_kill_shockwave", ed)
                        end)
                    end

                    local jumpscare_entity = entityfall
                    gentoi_targetcamerahandling_cam({
                        ["ply"] = ply,
                        ["ent"] = ent,
                        ["target"] = jumpscare_entity,
                        ["OnStartFunction"] = function()


                            local anim = ent:GetPuppet():LookupSequence("Jumpscare")
                            local duration = ent:GetPuppet():SequenceDuration(anim)/1

                            ent.jumpscare_entity = jumpscare_entity
                            ent.entitylastpos = jumpscare_entity:GetPos()
                            ent.entitylastang = jumpscare_entity:GetAngles()

                            ply:SetNWFloat("DisablePlayerMovement_duringjumpscare_pcr", duration+CurTime())
                            jumpscare_entity:SetNWFloat("DisablePlayerMovement_duringjumpscare_pcr", duration+CurTime())
                            ent.IsInJumpscare = CurTime() + duration

                            local last = CurTime()+duration + 1
                            local flung = CurTime()+duration - 1.35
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
    
                            local durationminis = ent:GetNW2Bool('Stricken_isintank') and 1.35 or 1.8--
                            timer.Simple(duration-durationminis, function() if !IsValid(ent) then return end if !IsValid(jumpscare_entity) then return end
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

        ent:StopSound("pillarchaserecode/stricken/tinkyinfectedscreamloop.wav")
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
                ['walk'] = ent.Nickpills_pillarchase_stricken_walk_normal,
                ['run'] = ent.Nickpills_pillarchase_stricken_run_normal,
                ['ducked'] = ent.Nickpills_pillarchase_strickeny_crawl_normal,
                ['jumppower'] = ent.Nickpills_pillarchase_stricken_jumppower_normal
            }
            
            if ent:GetNW2Float("StrickenSpeedBoost") >= CurTime() and not ent:GetNW2Bool('Stricken_isintank') then

                speed['walk'] = ent.Nickpills_pillarchase_stricken_walk_screaming
                speed['run'] = ent.Nickpills_pillarchase_stricken_run_screaming
                speed['ducked'] = ent.Nickpills_pillarchase_strickeny_crawl_screaming
                speed['jumppower'] = ent.Nickpills_pillarchase_stricken_jumppower_screaming
                if not ent.StrickenSpeedBoost_bool then
                    ent.StrickenSpeedBoost_bool = true
                    Gentoi_AdvancedPillSound(
                        {
                            stringe = "pillarchaserecode/stricken/tinkyinfectedscreamloop.wav",
                            pitchPercent = 100,
                            volume = 1,
                            soundLevel = 87
                        },
                        ent
                    )
                end
            else
                if ent.StrickenSpeedBoost_bool then
                    ent.StrickenSpeedBoost_bool = false
                    ent:StopSound("pillarchaserecode/stricken/tinkyinfectedscreamloop.wav")
                end
            end
            --[[
            ent:SetNW2Bool("Stricken_isintank", true)
            ent:SetNW2Float("stricken_pillarchase_bar", 100)
            ]]

            --
            
            if ent:GetNW2Bool("Stricken_isintank") then
                speed['walk'] = ent.Nickpills_pillarchase_stricken_walk_tank
                speed['run'] = ent.Nickpills_pillarchase_stricken_run_tank
                speed['ducked'] = ent.Nickpills_pillarchase_strickeny_crawl_tank
                speed['jumppower'] = ent.Nickpills_pillarchase_stricken_jumppower_tank
            end

            if ent:GetNW2Bool('stricken_drinking_mode') then
                speed['walk'] = speed['walk']
                speed['run'] = speed['walk']
                speed['ducked'] = speed['walk']
            end

            if IsValid(ply) and IsValid(ent) then
                ply:SetWalkSpeed(math.Clamp(speed.walk,1,1e9))
                ply:SetRunSpeed(math.Clamp(speed.run,1,1e9))
                ply:SetCrouchedWalkSpeed(math.Clamp(speed.ducked,1,1e9))
                ply:SetJumpPower(math.Clamp(speed.jumppower,0,1e9))
            end


            if ent:GetNW2Bool("InSwing_agatha") then
                if not ent.InSwing_agatha_bool then
                    ent.InSwing_agatha_bool = true
                end
                local nearest
                local nearestDist = math.huge

                local attackPos = ent:GetPuppet():GetPos() + ent:GetPuppet():GetUp()*40 + ent:GetPuppet():GetForward()*40

                local range = 125

                if ent:GetNW2Bool("Stricken_isintank") then
                    range = 150
                    attackPos = ent:GetPuppet():GetPos() + ent:GetPuppet():GetUp()*40 + ent:GetPuppet():GetForward()*70
                end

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

            local drain = 0.026 * ent.Nickpills_pillarchase_stricken_infectionmeter_drain_multiplyer
            
            if ent:GetNW2Bool('Stricken_isintank') then
                if ply.SetViewOffset then ply:SetViewOffset(Vector(0,0,135)) end
                if ply.SetViewOffsetDucked then ply:SetViewOffsetDucked(Vector(0,0,28)) end
                if not ent.Stricken_isintank_bool then
                    ent.Stricken_isintank_bool = true

                    local oldMins, oldMaxs = ply:GetCollisionBounds()

                    ent:GetPuppet():SetModel("models/nick/pillarchaserecode/stricken_tank.mdl")

                    ply:SetCollisionBounds(oldMins, oldMaxs)

                end
                drain = drain * 1.4 * ent.Nickpills_pillarchase_stricken_infectionmeter_drain_tank_multiplyer

                local shouldrevert = true

                if ply:GetNWFloat("DisablePlayerMovement_duringjumpscare_pcr") >= CurTime() then shouldrevert = false end
                if ent:GetNW2Bool('stricken_custard_mode') then shouldrevert = false end
                if ent:GetNW2Bool('stricken_drinking_mode') then shouldrevert = false end
                if ent:GetNW2Bool("InSwing_agatha") then shouldrevert = false end
                if ent:GetNW2Bool('stricken_shriek_mode') then shouldrevert = false end
                if ent:GetNW2Bool('ragingLeap_Lanch') then shouldrevert = false end

                if ent:GetNW2Bool("InSwing_agatha") then shouldrevert = false end
                if ent.InSwing_agatha_bool then shouldrevert = false end

                if ent:GetNW2Float("stricken_pillarchase_bar") <= 0 and shouldrevert then
                    local dur = puppet:SequenceDuration(puppet:LookupSequence("strickenTANK_OUT"))
                    ply:SetNWFloat("DisablePlayerMovement_duringjumpscare_pcr", CurTime() + dur)
                    ent:PillAnim("strickenTANK_OUT")

                    Gentoi_AdvancedPillSound(
                        {
                            stringe = "pillarchaserecode/stricken/stricktransform_out.wav",
                            pitchPercent = 100,
                            volume = 1,
                            soundLevel = 87
                        },
                        ent
                    )

                    timer.Simple(dur-0.2,function()
                        if !IsValid(ent) then return end
                        local ed=EffectData()

                        ed:SetOrigin(ent:GetPos())
                        util.Effect("stricken_custard_busrt_pcr", ed)
                    end)

                    timer.Simple(dur, function()
                        if !IsValid(ent) then return end
                        ent:SetNW2Bool('Stricken_isintank', false)
                    end )

                end
            else


                if ent.Stricken_isintank_bool then
                    ent.Stricken_isintank_bool = true


                    local oldMins, oldMaxs = ply:GetCollisionBounds()

                    ent:GetPuppet():SetModel("models/nick/pillarchaserecode/stricken.mdl")

                    ply:SetCollisionBounds(oldMins, oldMaxs)
                    
                end

                if ply.SetViewOffset then ply:SetViewOffset(Vector(0,0,64)) end
                if ply.SetViewOffsetDucked then ply:SetViewOffsetDucked(Vector(0,0,28)) end

                if ent.Stricken_isintank_bool then
                    ent.Stricken_isintank_bool = false
                end

                if ent:GetNW2Float("stricken_pillarchase_bar") >= 100 and not ent:GetNW2Bool("Stricken_tanktransform") then
                    if ent.Nickpills_pillarchase_stricken_infectionmeter_cantransform then ent:SetNW2Bool("Stricken_tanktransform", true) end
                elseif ent:GetNW2Bool("Stricken_tanktransform") then
                    drain = drain * 3.25 * ent.Nickpills_pillarchase_stricken_infectionmeter_drain_transforming_multiplyer
                    if ent:GetNW2Float("stricken_pillarchase_bar") <= 0 then
                        ent:SetNW2Bool("Stricken_tanktransform", false)
                    end
                end
            end

            ent:SetNW2Float("stricken_pillarchase_bar", math.Clamp(ent:GetNW2Float("stricken_pillarchase_bar") - drain, 0, 100) )

            local aimDirection = ply:GetAimVector()
            aimDirection.x = aimDirection.x * 1450 * ent.Nickpills_pillarchase_stricken_ragingleap_horizontalpower_multiplyer
            aimDirection.y = aimDirection.y * 1450 * ent.Nickpills_pillarchase_stricken_ragingleap_horizontalpower_multiplyer
            aimDirection.z = aimDirection.z * 1450 * 1
            aimDirection.z = math.Clamp(aimDirection.z, 450 * ent.Nickpills_pillarchase_stricken_ragingleap_verticalpower_multiplyer, 1450*0.5 * ent.Nickpills_pillarchase_stricken_ragingleap_verticalpower_multiplyer)

            ent.flingvector = aimDirection

            if ent:GetNW2Bool("ragingLeap_Lanch") then
                if not ent.ragingLeap_Lanch_bool then
                    ent.ragingLeap_Lanch_bool = CurTime()+ 0.3
                end
                if ent.ragingLeap_Lanch_bool <= CurTime() then
                    if ply:IsOnGround() then

                        local puppet = ent:GetPuppet()
                        local ed = EffectData()

                        ed:SetOrigin(puppet:GetPos())

                        util.Effect("stricken_ground_pound", ed)


                        local cd = ent.Nickpills_pillarchase_stricken_ragingleap_cd
                        ent:SetNW2Float("stricken_RagingLeap_cd", CurTime() + cd)
                        ent:SetNW2Float("stricken_RagingLeap_cd_dur", cd)
                        ent:SetNW2Bool("ragingLeap_Lanch", false)
                        ply:SetLocalVelocity(Vector(0,0,0))
                        ply:SetVelocity(Vector(0,0,0))
                        ent.ragingLeap_Lanch_bool = nil

                        local nearest
                        local nearestDist = math.huge

                        local attackPos = ent:GetPuppet():GetPos() + ent:GetPuppet():GetUp()*0

                        for _, ent2 in pairs(ents.FindInSphere(attackPos, 800 * ent.Nickpills_pillarchase_stricken_ragingleap_stunrange_multiplyer )) do
                            if (ent2:IsPlayer() or ent2:IsNextBot() or ent2:IsNPC()) and ent2:Health() >= 0.1 then
                                if ent2 == ply then continue end
                                if ent2:IsPlayer() and ent2:Team() == TEAM_SPECTATOR then continue end
                                if bit.band(ent2:GetFlags(), FL_NOTARGET) ~= 0 then continue end

                                if not ConsideredAsEnemy_basepills(ply, ent, ent2) then continue end

                                if IsValid(ent2) then
                                    if ent2:GetPos():Distance(ply:GetPos()) >= 235 then
                                        if not ent2:IsOnGround() then continue end
                                    end

                                    if !IsValid(ent2:GetNWEntity("OM_ragdollentity")) then

                                        local distance = attackPos:Distance(ent2:GetPos())
                                        local damage = math.Remap(math.Clamp(distance, 0, 800 * ent.Nickpills_pillarchase_stricken_ragingleap_stunrange_multiplyer), 0, 800 * ent.Nickpills_pillarchase_stricken_ragingleap_stunrange_multiplyer, ent.Nickpills_pillarchase_stricken_leap_maximum_damage, ent.Nickpills_pillarchase_stricken_leap_minimum_damage)
                                        if ent2:GetPos():Distance(ply:GetPos()) < 235 then
                                            damage = ent.Nickpills_pillarchase_stricken_leap_land_damage
                                        end

                                        Gentoi_dynamic_attacking({
                                            ply = ply,
                                            target = ent2,
                                            DamageNumb = damage,
                                            damagetype = DMG_FALL,
                                            CustomDamageSound = nil,
                                            damagesound = true,
                                            ShouldBlood = true,
                                            flingremoveal = true,
                                            ShouldBloodEffect = true
                                        })

                                        local last = CurTime()+ent.Nickpills_pillarchase_stricken_ragingleap_ragdollstun_duration

                                        local plyvelocity = (ent2:GetPos()-ply:GetPos()):GetNormalized() * 400 + Vector(0,0,250)
                                        local set = CurTime() + 0.1
                                        local enemyragdoll = CreateRagdolLCharacter_pills_gent({
                                            target = ent2,
                                            host = ent,

                                            shouldremove = function(createfakeragdoll)
                                                if not IsValid(createfakeragdoll) then return true end
                                                if not IsValid(ent2) then return true end
                                                if not IsValid(ent) then return true end

                                                if last <= CurTime() then return true end
                                                return false
                                            end,

                                            shoulddocustomfunction = function(createfakeragdoll)
                                                if not IsValid(createfakeragdoll) then return end
                                                if not IsValid(ent) then return end
                                                if not IsValid(ent2) then return end
                                                if not IsValid(ent:GetPuppet()) then return end
                                                if set <= CurTime() then return end

                                                for i = 0, createfakeragdoll:GetPhysicsObjectCount() - 1 do
                                                    local phys = createfakeragdoll:GetPhysicsObjectNum(i)

                                                    if IsValid(phys) then
                                                        phys:SetVelocity(plyvelocity)
                                                    end
                                                end
                                            end
                                        })
                    print(enemyragdoll)

                                    end

                                end
                            end
                        end


                    end
                    if ply:IsPlayer() then
                        ply:SetGravity(5)
                    else
                        if ent.loco then
                            ent.loco:SetGravity(5000)
                        end
                    end
                else
                    if ply:IsPlayer() then
                        ply:SetGravity(0.5)
                    else
                        if ent.loco then
                            ent.loco:SetGravity(500)
                        end
                    end
                end
            else
                if ent.ragingLeap_Lanch_bool then
                    ent.ragingLeap_Lanch_bool = nil
                end
                if ply:IsPlayer() then
                    ply:SetGravity(1)
                else
                    if ent.loco then
                        ent.loco:SetGravity(1000)
                    end
                end
            end


        end
    end,



    GentoiDisablePlayerMovement = function(ply, ent, mv, cmd)
    end,

    Gentoiclientsidemovement = function(ply, ent, cmd)
    end,


    nick_pcr_basepill_ui_alternativesicons = {
        ["Custard"] = {
            ["Active"] = function(e,ply,ent)
                return ent:GetNW2Bool("stricken_custard_mode")
            end,
            ["Left Click"] = {
                shouldappear = function(e,uselessvar,ply,ent) return true end,
                Name = "Drink",
            },
            ["Right Click"] = {
                shouldappear = function(e,uselessvar,ply,ent) return true end,
                Name = "Deploy",
            }
        },
    },

    gentoi_basepill_buttondown = function(ply,ent,button)
        if SERVER then else return end
        local puppet = ent:GetPuppet()

        if button == ply:GetInfoNum("Nickpills_pillarchase_keybind_changecolor", KEY_0) then
            if SERVER then
                if ply:IsPlayer() then
                    net.Start("stricken_modify_entity")
                    net.WriteEntity(ent:GetPuppet())
                    net.Send(ply)
                else
                    if ply:IsPossessed() then
                        net.Start("stricken_modify_entity")
                        net.WriteEntity(ent:GetPuppet())
                        net.Send(ply:GetPossessor())
                    end
                end
            end
        end
        if button == 107 then
            if ent:GetNW2Bool('stricken_custard_mode') then
                if not ent.Nickpills_pillarchase_stricken_canusedrink then return end
                ent:SetNW2Bool("stricken_custard_mode", false)
                ent:SetNW2Bool("stricken_drinking_mode", true)
                --DrinkingaAnim

                if SERVER then
                    timer.Simple(0.5,function() if !IsValid(ent) then return end
                        local prop = ents.Create("pcr_custard_stricken")

                        local puppet = ent:GetPuppet()
                        if IsValid(puppet) then
                            local bone = puppet:LookupBone("custard")

                            if bone then
                                local bonePos, boneAng = puppet:GetBonePosition(bone)

                                prop:SetPos(bonePos)
                                prop:SetAngles(boneAng)
                            end
                        end

                        prop:SetPlyOwner(ply)
                        prop:SetEntOwner(ent)
                        prop:SetPuppetOwner(puppet)

                        prop:SetFollowEntity(true)

                        prop:Spawn()
                        prop:Activate()

                        ent:DeleteOnRemove(prop)

                        prop.Nickpills_pillarchase_stricken_custard_burst_damage = ent.Nickpills_pillarchase_stricken_custard_burst_damage


                        timer.Simple(2,function() if !IsValid(ent) then return end
                            prop:SetDrained(true)
                            ent:SetNW2Float("stricken_pillarchase_bar", math.Clamp(ent:GetNW2Float("stricken_pillarchase_bar") + ent.Nickpills_pillarchase_stricken_custard_drink_infectiongive, 0, 100) )
                        end)
                        

                        timer.Simple(3.9,function() if !IsValid(ent) then return end
                            prop:SetFollowEntity(false)
                            prop:SetShouldFunctionProp1(true)
                        end)
                    end)
                end

                local puppet = ent:GetPuppet()
                local chosen = ACT_DIESIMPLE
                local layeredAnim = puppet:AddGesture(chosen, false)

                local current = 0
                local playbackRate = 1
                local fadeInTime = 0.25
                local fadeOutTime = 0.35

                Gentoi_AdvancedPillSound(
                    {
                        stringe = "pillarchaserecode/stricken/DrinkingaAnim.wav",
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

                local fadeIn = "OM1_GestureFadeIn_" .. layeredAnim.. " ".. ent:EntIndex()
                local fadeOut = "OM1_GestureFadeOut_" .. layeredAnim.. " ".. ent:EntIndex()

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
                                ent:SetNW2Bool("stricken_drinking_mode", false)

                                local cd = ent.Nickpills_pillarchase_stricken_custard_drink_cd
                                ent:SetNW2Float("stricken_InfectedCustard_cd", CurTime() + cd)
                                ent:SetNW2Float("stricken_InfectedCustard_cd_dur", cd)

                            end)
                        end
                    end)
                end)


                return
            end
        end
        if button == 108 then
            if ent:GetNW2Bool('stricken_custard_mode') then
                if not ent.Nickpills_pillarchase_stricken_canusedeploy then return end
                ent:SetNW2Bool("stricken_custard_mode", false)
                --
                if SERVER then
                    local puppet = ent:GetPuppet()
                    local dur = puppet:SequenceDuration(puppet:LookupSequence("deploy")) * (1/1.5)
                    ply:SetNWFloat("DisablePlayerMovement_duringjumpscare_pcr", CurTime() + dur + 0.3)
                    ent:SetNW2Float("palpercy_shouldturnaround", CurTime() + 0.3)
                    ent:PillAnim("deploy",1.5)

                    timer.Simple(dur, function()
                        if !IsValid(ent) then return end

                        local cd = ent.Nickpills_pillarchase_stricken_deploy_cd
                        ent:SetNW2Float("stricken_InfectedCustard_cd", CurTime() + cd)
                        ent:SetNW2Float("stricken_InfectedCustard_cd_dur", cd)
                    end)


                    Gentoi_AdvancedPillSound(
                        {
                            stringe = "pillarchaserecode/stricken/deploysound.wav",
                            pitchPercent = 150,
                            volume = 0.4,
                            soundLevel = 90
                        },
                        ent
                    )

                    timer.Simple(0.5,function() if !IsValid(ent) then return end
                        local prop = ents.Create("pcr_custard_stricken")

                        local puppet = ent:GetPuppet()
                        if IsValid(puppet) then
                            local bone = puppet:LookupBone("custard")

                            if bone then
                                local bonePos, boneAng = puppet:GetBonePosition(bone)

                                prop:SetPos(bonePos)
                                prop:SetAngles(boneAng)
                            end
                        end

                        prop.Nickpills_pillarchase_stricken_deploy_inflict_duration = ent.Nickpills_pillarchase_stricken_deploy_inflict_duration
                        prop.Nickpills_pillarchase_stricken_deploy_inflict_persecond = ent.Nickpills_pillarchase_stricken_deploy_inflict_persecond
                        prop.Nickpills_pillarchase_stricken_deploy_inflict_tickspeed = ent.Nickpills_pillarchase_stricken_deploy_inflict_tickspeed
                        prop.Nickpills_pillarchase_stricken_deploy_infectiongive = ent.Nickpills_pillarchase_stricken_deploy_infectiongive
                        prop.Nickpills_pillarchase_stricken_deploy_radius_multiplyer = ent.Nickpills_pillarchase_stricken_deploy_radius_multiplyer
                        prop.Nickpills_pillarchase_stricken_deploy_explode_radius_multiplyer = ent.Nickpills_pillarchase_stricken_deploy_explode_radius_multiplyer

                        prop:SetPlyOwner(ply)
                        prop:SetEntOwner(ent)
                        prop:SetPuppetOwner(puppet)

                        prop:SetFollowEntity(true)

                        prop:Spawn()
                        prop:Activate()

                        prop.Nickpills_pillarchase_stricken_custard_burst_damage = ent.Nickpills_pillarchase_stricken_custard_burst_damage

                        ent:DeleteOnRemove(prop)
                        timer.Simple(0.7,function() if !IsValid(ent) then return end
                            prop:SetFollowEntity(false)
                            prop:SetShouldFunctiondeployed(true)
                            prop:SetPos(puppet:GetPos()+ puppet:GetForward()*25)
                            prop:SetAngles(Angle(0,0,0))
                        end)
                    end)
                end
                return
            end
        end
        if button == ply:GetInfoNum("Nickpills_pillarchase_stricken_keybind_transformE", KEY_F) then
            if ply:GetNWFloat("DisablePlayerMovement_duringjumpscare_pcr") >= CurTime() then return end
            if ent:GetNW2Bool('stricken_custard_mode') then return end
            if ent:GetNW2Bool('stricken_drinking_mode') then return end
            if ent:GetNW2Bool("InSwing_agatha") then return end
            if ent:GetNW2Bool('stricken_shriek_mode') then return end
            if ent:GetNW2Bool('Stricken_isintank') then return end

            if ent:GetNW2Bool("Stricken_tanktransform") then
                if not ent.Nickpills_pillarchase_stricken_infectionmeter_cantransform then return end
                ent:SetNW2Bool("Stricken_tanktransform", false)

                local dur = puppet:SequenceDuration(puppet:LookupSequence("StrickenTank_in"))
                ply:SetNWFloat("DisablePlayerMovement_duringjumpscare_pcr", CurTime() + dur)
                ent:PillAnim("StrickenTank_in",1)

                Gentoi_AdvancedPillSound(
                    {
                        stringe = "pillarchaserecode/stricken/stricktransform_in.wav",
                        pitchPercent = 100,
                        volume = 1,
                        soundLevel = 87
                    },
                    ent
                )
                timer.Simple(dur-0.2,function()
                    if !IsValid(ent) then return end
                    local ed=EffectData()

                    ed:SetOrigin(ent:GetPos())
                    util.Effect("stricken_custard_busrt_pcr", ed)
                end)

                timer.Simple(dur,function()
                    if !IsValid(ent) then return end
                    ent:SetNW2Bool("Stricken_isintank", true)
                    ent:SetNW2Float("stricken_pillarchase_bar", math.Clamp(ent:GetNW2Float("stricken_pillarchase_bar") + 100, 0, 100) )

                end)
            end
        end

        if button == ply:GetInfoNum("Nickpills_pillarchase_stricken_keybind_ability1", KEY_R) then
            if ply:GetNWFloat("DisablePlayerMovement_duringjumpscare_pcr") >= CurTime() then return end
            if ent:GetNW2Bool('stricken_custard_mode') then return end
            if ent:GetNW2Bool('stricken_drinking_mode') then return end
            if ent:GetNW2Bool("InSwing_agatha") then return end
            if ent:GetNW2Bool('stricken_shriek_mode') then return end
            if ent:GetNW2Bool('ragingLeap_Lanch') then return end

            if ent:GetNW2Bool("InSwing_agatha") then return end
            if ent.InSwing_agatha_bool then return end

            if ent:GetNW2Bool('Stricken_isintank') then
                if ent:GetNW2Float("stricken_RagingLeap_cd") >= CurTime() then return end
                if not ent.Nickpills_pillarchase_stricken_canuseragingleap then return end
                local dur = puppet:SequenceDuration(puppet:LookupSequence("Slam"))
                ply:SetNWFloat("DisablePlayerMovement_duringjumpscare_pcr", CurTime() + dur)
                ent:PillAnim("Slam",1)



                timer.Simple(1.12, function()
                    if !IsValid(ent) then return end

                    ent:SetNW2Bool("ragingLeap_Lanch", true)

                    if ply:IsNextBot() then
                        ply:SetPos(ply:GetPos()+Vector(0,0,25))
                    else
                        ply:SetPos(ply:GetPos()+Vector(0,0,10))
                    end

                    ply:SetVelocity(ent.flingvector)

                end)

                ent:SetNW2Float("stricken_slamshiftlock", CurTime() + 1)

                Gentoi_AdvancedPillSound(
                    {
                        stringe = "pillarchaserecode/stricken/tinkyjump.wav",
                        pitchPercent = 100,
                        volume = 1,
                        soundLevel = 87
                    },
                    ent
                )

            else
                if ent:GetNW2Float("stricken_InfectedCustard_cd") >= CurTime() then return end

                if not ent.Nickpills_pillarchase_stricken_canusecustard then return end
                
                if (ent.Nickpills_pillarchase_stricken_canusedrink and ent.Nickpills_pillarchase_stricken_canusedeploy) then else return end

                ent:SetNW2Bool("stricken_custard_mode", true)
            end
        end
        if button == ply:GetInfoNum("Nickpills_pillarchase_stricken_keybind_ability2", 108) then
            if ply:GetNWFloat("DisablePlayerMovement_duringjumpscare_pcr") >= CurTime() then return end
            if ent:GetNW2Bool('stricken_custard_mode') then return end
            if ent:GetNW2Bool('stricken_drinking_mode') then return end
            if ent:GetNW2Bool("InSwing_agatha") then return end
            if ent:GetNW2Bool('stricken_shriek_mode') then return end
            if ent:GetNW2Bool('ragingLeap_Lanch') then return end

            if ent:GetNW2Bool("InSwing_agatha") then return end
            if ent.InSwing_agatha_bool then return end

            if ent:GetNW2Bool('Stricken_isintank') then
                if ent:GetNW2Float("stricken_Rubbletoss_cd") >= CurTime() then return end
                if not ent.Nickpills_pillarchase_stricken_canRubbleToss then return end

                local dur = puppet:SequenceDuration(puppet:LookupSequence("Throw"))
                ply:SetNWFloat("DisablePlayerMovement_duringjumpscare_pcr", CurTime() + dur)
                ent:SetNW2Float("stricken_throwing_camswap", CurTime() + dur*0.75)
                ent:SetNW2Float("stricken_throwing_duration_indicate", CurTime() + dur*0.55)

                timer.Simple(dur,function()
                    if !IsValid(ent) then return end

                    local cd = ent.Nickpills_pillarchase_stricken_RubbleToss_cd
                    ent:SetNW2Float("stricken_Rubbletoss_cd", CurTime() + cd)
                    ent:SetNW2Float("stricken_Rubbletoss_cd_dur", cd)
                end)

                timer.Simple(0.5,function()
                    if !IsValid(ent) then return end
                    ent:SetNW2Float("stricken_throwing_infov", CurTime() + dur*4.8)

                    timer.Simple(1.2,function()
                        if !IsValid(ent) then return end
                        ent:SetNW2Float("stricken_throwing_duration_indicate", CurTime()+0.2)
                        ent:SetNW2Float("stricken_throwing_infov", 0)
                        ent:SetNW2Float("stricken_throwing_outfov", CurTime() + dur*0.3)
                    end)
                end)
                timer.Simple(1.4,function()
                    if !IsValid(ent) then return end
                    ent:SetNW2Float("stricken_throwing_shiftlock_duraion", CurTime() + 0.5)
                end)
                timer.Simple(0.65,function()
                    if !IsValid(ent) then return end

                    local ent2 = ents.Create("pcr_boulder_stricken")

                    if IsValid(ent2) then
                        ent2:SetPos(ply:GetPos())
                        ent2:SetPillUser(puppet)
                        ent2:Spawn()
                        ent2:Activate()
                        ent2:SetPillUser(puppet)
                        ent:DeleteOnRemove(ent2)
                    end
                    timer.Simple(1.15,function()
                        if !IsValid(ent2) then return end
                        local ent3 = ents.Create("pcr_boulder_projectile_stricken")

                        if IsValid(ent3) then
                            ent3:SetPos(ent2:GetPuppet():GetPos())
                            ent3:SetAngles(ent2:GetPuppet():GetAngles())

                            ent3:SetPlyOwner(ply)
                            ent3:SetEntOwner(ent)
                            ent3:SetPuppetOwner(ent:GetPuppet())

                            local tr = util.TraceLine({
                                start = ply:GetShootPos(),
                                endpos = ply:GetShootPos() + ply:GetAimVector() * 10000,
                                filter = ply
                            })

                            ent3:SetThrowPosition(tr.HitPos)

                            ent3:Spawn()
                            ent3:Activate()

                            ent3:SetPlyOwner(ply)
                            ent3:SetEntOwner(ent)
                            ent3:SetPuppetOwner(ent:GetPuppet())

                            ent3:SetThrowPosition(tr.HitPos)
                            
                            ent3.Nickpills_pillarchase_stricken_rock_damage = ent.Nickpills_pillarchase_stricken_rock_damage
                            ent3.Nickpills_pillarchase_stricken_canRubbleToss_speedmultiplyer = ent.Nickpills_pillarchase_stricken_canRubbleToss_speedmultiplyer

                            ent:DeleteOnRemove(ent3)
                        end
                        ent2:Remove()
                    end)
                end)
                ent:PillAnim("Throw",1)

                Gentoi_AdvancedPillSound(
                    {
                        stringe = "pillarchaserecode/stricken/tinkythrow.wav",
                        pitchPercent = 100,
                        volume = 1,
                        soundLevel = 87
                    },
                    ent
                )

            else
                if ent:GetNW2Float("stricken_Shriek_cd") >= CurTime() then return end
                if not ent.Nickpills_pillarchase_stricken_canusescreech then return end


                ent:SetNW2Bool("stricken_shriek_mode", true)
                local puppet = ent:GetPuppet()
                local chosen = ACT_DIEBACKWARD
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

                local fadeIn = "OM2_GestureFadeIn_" .. layeredAnim.. " ".. ent:EntIndex()
                local fadeOut = "OM2_GestureFadeOut_" .. layeredAnim.. " ".. ent:EntIndex()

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
                                ent:SetNW2Bool("stricken_shriek_mode", false)

                                local cd = 12
                                ent:SetNW2Float("stricken_Shriek_cd", CurTime() + cd)
                                ent:SetNW2Float("stricken_Shriek_cd_dur", cd)


                            end)
                        end
                    end)
                end)

                timer.Simple(0.7,function() if !IsValid(ent) then return end

                    local startpos = ply:GetShootPos() + ply:GetAimVector() * 2
                    local startangle = ply:GetAimVector():Angle()

                    local dyn = ents.Create("pcr_stricken_screechentity")
                    if IsValid(dyn) then

                        dyn:SetPos(startpos)
                        dyn:SetAngles(startangle)

                        dyn:SetPlyOwner(ply)
                        dyn:SetEntOwner(ent)
                        dyn:SetPuppetOwner(puppet)

                        dyn:Spawn()

                        dyn:SetPlyOwner(ply)
                        dyn:SetEntOwner(ent)
                        dyn:SetPuppetOwner(puppet)

                        ent:DeleteOnRemove(dyn)

                        dyn.Nickpills_pillarchase_stricken_screech_minimum_damage = ent.Nickpills_pillarchase_stricken_screech_minimum_damage
                        dyn.Nickpills_pillarchase_stricken_screech_maximum_damage = ent.Nickpills_pillarchase_stricken_screech_maximum_damage

                        dyn.Nickpills_pillarchase_stricken_screech_speedmultiplyer = ent.Nickpills_pillarchase_stricken_screech_speedmultiplyer
                        dyn.Nickpills_pillarchase_stricken_screech_scalemultiplyer = ent.Nickpills_pillarchase_stricken_screech_scalemultiplyer
                        dyn.Nickpills_pillarchase_stricken_screech_screecheffectduration = ent.Nickpills_pillarchase_stricken_screech_screecheffectduration
                        dyn.Nickpills_pillarchase_stricken_screech_screechdecay_multiplyer = ent.Nickpills_pillarchase_stricken_screech_screechdecay_multiplyer
                        dyn.Nickpills_pillarchase_stricken_screech_canburst_custards = ent.Nickpills_pillarchase_stricken_screech_canburst_custards
                        dyn.Nickpills_pillarchase_stricken_screech_custard_infectiongive = ent.Nickpills_pillarchase_stricken_screech_custard_infectiongive
                        dyn.Nickpills_pillarchase_stricken_screech_shouldspeedboost = ent.Nickpills_pillarchase_stricken_screech_shouldspeedboost
                        dyn.Nickpills_pillarchase_stricken_screech_speedboostduration = ent.Nickpills_pillarchase_stricken_screech_speedboostduration
                        dyn.Nickpills_pillarchase_stricken_screech_custard_infectiongive = ent.Nickpills_pillarchase_stricken_screech_custard_infectiongive
                    end

                end)

                Gentoi_AdvancedPillSound(
                    {
                        stringe = "pillarchaserecode/stricken/screech.wav",
                        pitchPercent = 100,
                        volume = 1,
                        soundLevel = 87
                    },
                    ent
                )
            end

        end
    end,
    
    gentoi_basepill_buttonup = function(ply,ent,button)
    end,

    attack = {
        mode = 'trigger',
        func = function(ply, ent)


            if ply:GetNWFloat("DisablePlayerMovement_duringjumpscare_pcr") >= CurTime() then return end
            if ent:GetNW2Bool('stricken_custard_mode') then return end
            if ent:GetNW2Bool('stricken_drinking_mode') then return end
            if ent:GetNW2Bool("InSwing_agatha") then return end
            if ent:GetNW2Bool('stricken_shriek_mode') then return end

            if ent:GetNW2Bool("InSwing_agatha") then return end
            if ent.InSwing_agatha_bool then return end

            local puppet = ent:GetPuppet()
            local chosen = math.random(1,2) == 1 and ACT_RANGE_ATTACK1 or ACT_RANGE_ATTACK2
            if ent:GetNW2Bool("Stricken_isintank") then
                chosen = ACT_RANGE_ATTACK1
            end
            local layeredAnim = puppet:AddGesture(chosen, false)

            local current = 0
            local playbackRate = 1.3
            local fadeInTime = 0.25
            local fadeOutTime = 0.35

            timer.Simple(0.4 * (1/playbackRate), function()
                if !IsValid(ent) then return end

                local nearest = ent:GetNW2Entity("InSwing_agatha_entity")

                if IsValid(nearest) then
                    if SERVER and ply:IsPlayer() then
                        net.Start("ShakeCamera_gentoim1")
                        net.Send(ply)
                    end
                    local typeofdamage = ent.Nickpills_pillarchase_stricken_m1_damage
                    if ent:GetNW2Bool("Stricken_isintank") then
                        typeofdamage = ent.Nickpills_pillarchase_stricken_m1_tank_damage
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
                            ent:SetNW2Float("stricken_pillarchase_bar", math.Clamp(ent:GetNW2Float("stricken_pillarchase_bar") + ent.Nickpills_pillarchase_stricken_infectionmeter_m1give, 0, 100) )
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

            if ent:GetNW2Bool("Stricken_isintank") then
                Gentoi_AdvancedPillSound(
                    {
                        stringe = "pillarchaserecode/stricken/giantattack"..math.random(1,2)..".wav",
                        pitchPercent = 100,
                        volume = 1,
                        soundLevel = 87
                    },
                    ent
                )
            else
                if ent:GetNW2Float("StrickenSpeedBoost") >= CurTime() then
                    Gentoi_AdvancedPillSound(
                        {
                            stringe = "pillarchaserecode/stricken/attackscream.wav",
                            pitchPercent = 100,
                            volume = 1,
                            soundLevel = 87
                        },
                        ent
                    )
                else
                    Gentoi_AdvancedPillSound(
                        {
                            stringe = "pillarchaserecode/stricken/attacknoscream.wav",
                            pitchPercent = 100,
                            volume = 1,
                            soundLevel = 87
                        },
                        ent
                    )
                end
            end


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