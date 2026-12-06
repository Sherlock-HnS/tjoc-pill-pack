AddCSLuaFile()

if SERVER then
    util.AddNetworkString("agatha_bodycolor_editor_closed")
    util.AddNetworkString("agatha_bodycolor_editor_closed_Alt")
    util.AddNetworkString("agatha_modify_entity")

    net.Receive("agatha_bodycolor_editor_closed", function(_, ply)
        local ent = net.ReadEntity()
        local Float = net.ReadFloat()
        local Vector = net.ReadVector()

        if !IsValid(ply) or !IsValid(ent) then return end
        if ent:GetModel() ~= "models/nick/pillarchaserecode/agatha.mdl" then return end

        ent:SetNW2Float("agatha_bodygroupcolor_"..Float.. "R", Vector.x )
        ent:SetNW2Float("agatha_bodygroupcolor_"..Float.. "G", Vector.y )
        ent:SetNW2Float("agatha_bodygroupcolor_"..Float.. "B", Vector.z )
    end)

    net.Receive("agatha_bodycolor_editor_closed_Alt", function(_, ply)
        local ent = net.ReadEntity()
        local Float = net.ReadFloat()
        local Vector = net.ReadVector()

        if !IsValid(ply) or !IsValid(ent) then return end
        if ent:GetModel() ~= "models/nick/pillarchaserecode/agatha.mdl" then return end

        ent:SetNW2Float("agatha_bodygroupcolor_alt_"..Float.. "R", Vector.x )
        ent:SetNW2Float("agatha_bodygroupcolor_alt_"..Float.. "G", Vector.y )
        ent:SetNW2Float("agatha_bodygroupcolor_alt_"..Float.. "B", Vector.z )
    end)


    local agatha_colors = {
        [0] = {0.1, 0.1, 0.1},       -- Black dress
        [1] = {0.945, 0.725, 0.592}, -- Skin
        [2] = {1.000, 0.788, 0.529}, -- Teeth
        [3] = {0, 0, 0},             -- Eyes
        [4] = {0.957, 0.804, 0.416}, -- Cast
        [5] = {0.1, 0.1, 0.1},       -- Wig
        [6] = {1, 1, 1}               -- White Shirt
    }

    local agatha_colorsAlt = {
        [0] = {0.1, 0.1, 0.1},       -- Black dress
        [1] = {0.945, 0.725, 0.592}, -- Skin
        [2] = {1.000, 0.788, 0.529}, -- Teeth
        [3] = {1, 0, 0},             -- Eyes
        [4] = {0.957, 0.804, 0.416}, -- Cast
        [5] = {0.1, 0.1, 0.1},       -- Wig
        [6] = {1, 0, 0}               -- White Shirt
    }

    hook.Add("OnEntityCreated", "agatha_bodycolor_check_spawn", function(ent)
        if !IsValid(ent) then return end

        timer.Simple(0, function()
            if !IsValid(ent) then return end
            if ent:GetModel() ~= "models/nick/pillarchaserecode/agatha.mdl" then return end

            for i, v in pairs(agatha_colors) do
                ent:SetNW2Float("agatha_bodygroupcolor_" .. i .. "R", v[1])
                ent:SetNW2Float("agatha_bodygroupcolor_" .. i .. "G", v[2])
                ent:SetNW2Float("agatha_bodygroupcolor_" .. i .. "B", v[3])
            end

            for i, v in pairs(agatha_colorsAlt) do
                ent:SetNW2Float("agatha_bodygroupcolor_alt_" .. i .. "R", v[1])
                ent:SetNW2Float("agatha_bodygroupcolor_alt_" .. i .. "G", v[2])
                ent:SetNW2Float("agatha_bodygroupcolor_alt_" .. i .. "B", v[3])
            end
        end)
    end)

else



    hook.Add("PreDrawHalos", "AgathaRing_DrawEntityHalo_nick", function()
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
        

        local EntityTable = {}
        for i,v in ipairs(entityTable_pillarchase_recode()) do
            if v:GetNW2Float("AgathaRing_HasTelicinesus") >= CurTime() then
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

                table.insert(EntityTable, v)
            end
        end
        halo.Add(EntityTable, Color(155, 0, 0), 2, 2, 9, true, true)
    end)

    local duration = 7
    local startTime = CurTime()
    local fadeduration = 1.4

    hook.Add("PostDrawTranslucentRenderables", "AgathaRing_pcr_nick", function()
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

        if ent:GetNW2Bool("agatha_pcr_bool") then else return end

        local pos = ent:LocalToWorld(Vector(0, 0, 50)) + ent:GetPuppet():GetUp()*20
        local detail = math.min(math.floor(60), 100)
        local radiusno = 150
        local radius = math.floor(radiusno)

        ent.PeekABoo_bool_aura_lerp = ent.PeekABoo_bool_aura_lerp and Lerp(FrameTime()*3, ent.PeekABoo_bool_aura_lerp, ent:GetNW2Bool("PeekABoo_bool") and 1 or 0) or 0

        render.SetStencilEnable(false)
        render.SetStencilWriteMask(0xFF)
        render.SetStencilTestMask(0xFF)
        render.SetStencilReferenceValue(0)
        render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_ALWAYS)
        render.SetStencilPassOperation(STENCILOPERATION_KEEP)
        render.SetStencilFailOperation(STENCILOPERATION_KEEP)
        render.SetStencilZFailOperation(STENCILOPERATION_KEEP)

        render.SetStencilEnable(true)
        render.ClearStencil()
        render.SetStencilReferenceValue(0x55)
        render.SetStencilTestMask(0x1C)
        render.SetStencilWriteMask(0x1C)
        render.SetColorMaterial()

        local detailWithDs = detail + 1
        local radiusMinusThickness = radius - math.floor(10)

        render.SetStencilReferenceValue(1)
        render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_ALWAYS)
        render.SetStencilPassOperation(STENCILOPERATION_KEEP)
        render.SetStencilFailOperation(STENCILOPERATION_KEEP)
        render.SetStencilZFailOperation(STENCILOPERATION_INVERT)

        render.DrawSphere(pos, -radius, detail, detail, Color(0, 0, 0, 0))
        render.DrawSphere(pos, radius, detail, detail, Color(0, 0, 0, 0))
        render.DrawSphere(pos, -radiusMinusThickness, detailWithDs, detailWithDs, Color(0, 0, 0, 0))
        render.DrawSphere(pos, radiusMinusThickness, detailWithDs, detailWithDs, Color(0, 0, 0, 0))

        render.SetStencilZFailOperation(STENCILOPERATION_REPLACE)
        render.SetStencilPassOperation(STENCILOPERATION_KEEP)
        render.SetStencilFailOperation(STENCILOPERATION_KEEP)
        render.DrawSphere(pos, radius + 0.25, detailWithDs, detailWithDs, Color(0, 0, 0, 0))

        render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_NOTEQUAL)
        render.SetStencilPassOperation(STENCILOPERATION_KEEP)
        render.SetStencilFailOperation(STENCILOPERATION_KEEP)
        render.SetStencilZFailOperation(STENCILOPERATION_KEEP)

        cam.IgnoreZ(true)
        render.SetStencilReferenceValue(1)

        local alpha = 34 * ent.PeekABoo_bool_aura_lerp--

        render.DrawQuadEasy(
            ply:EyePos() + ply:GetAimVector():Angle():Forward() * 10,
            -ply:GetAimVector():Angle():Forward(),
            10000,
            10000,
            Color(255, 0, 255, alpha),
            ply:GetAimVector():Angle().roll
        )

        cam.IgnoreZ(false)

        render.SetStencilEnable(false)
        render.SetStencilWriteMask(0xFF)
        render.SetStencilTestMask(0xFF)
        render.SetStencilReferenceValue(0)
        render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_ALWAYS)
        render.SetStencilPassOperation(STENCILOPERATION_KEEP)
        render.SetStencilFailOperation(STENCILOPERATION_KEEP)
        render.SetStencilZFailOperation(STENCILOPERATION_KEEP)
    end)


    local agatha_bodycolor_preferences = {}

    if file.Exists("nickpills/agatha_bodycolor_preferences3.json", "DATA") then
        agatha_bodycolor_preferences = util.JSONToTable(file.Read("nickpills/agatha_bodycolor_preferences3.json", "DATA")) or {}
    end

    local agathadrawfunction = function(self, ent)
        local frame = vgui.Create("DFrame")
        frame:SetTitle("")
        frame:SetSize(760, 760)
        frame:Center()
        frame:MakePopup()
        frame:SetSizable(true)

        frame.Paint = function(self, w, h)
            draw.RoundedBox(8, 0, 0, w, h, Color(28, 30, 36))
            draw.RoundedBoxEx(8, 0, 0, w, 40, Color(42, 45, 54), true, true, false, false)

            draw.SimpleText("AGATHA  /  BODY COLOR EDITOR", "DermaDefaultBold", 16, 20, Color(240, 240, 245), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        ent.CurrentlyBeingEdited_pc2_agatha = true

        local haloHook = "AgathaBodycolorEditorHalo_" .. ent:EntIndex()

        hook.Add("PreDrawHalos", haloHook, function()
            if not IsValid(frame) or not IsValid(ent) then
                hook.Remove("PreDrawHalos", haloHook)
            
                if IsValid(ent) then ent.CurrentlyBeingEdited_pc2_agatha = false end
                return
            end

            local pulse = (math.sin(CurTime() * 3) + 1) / 2

            halo.Add( {ent}, Color( 100 + pulse * 100, 80 + pulse * 80, 255, 255 ), 2 + pulse * 4, 2 + pulse * 4, 2, true, false )
        end)

        frame.OnClose = function(self)
            if !IsValid(ent) then return end
            hook.Remove("PreDrawHalos", haloHook)
            for i = 0, ent:GetNumBodyGroups() - 1 do
                local vector3 = ent["agatha_bodygroupcolor_" .. i]

                if vector3 then
                    net.Start("agatha_bodycolor_editor_closed")
                    net.WriteEntity(ent)
                    net.WriteFloat(i)
                    net.WriteVector(Vector(
                        vector3[1] or 1,
                        vector3[2] or 1,
                        vector3[3] or 1
                    ))
                    net.SendToServer()
                end

                local vector3 = ent["agatha_bodygroupcolor_alt_" .. i]

                if vector3 then
                    net.Start("agatha_bodycolor_editor_closed_Alt")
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

            ent.CurrentlyBeingEdited_pc2_agatha = false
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

            for name in pairs(agatha_bodycolor_preferences) do
                preferenceList:AddChoice(name)
            end

            if selectedName and agatha_bodycolor_preferences[selectedName] then
                preferenceList:SetValue(selectedName)
            end
        end

        local function SavePresetFile()
            file.CreateDir("nickpills")

            file.Write(
                "nickpills/agatha_bodycolor_preferences3.json",
                util.TableToJSON(agatha_bodycolor_preferences, true)
            )
        end

        local function GetCurrentColors()
            local colors = {}

            for i = 0, ent:GetNumBodyGroups() - 1 do
                local color = ent["agatha_bodygroupcolor_" .. i] or {1, 1, 1}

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

            local bodygroupcolor = ent["agatha_bodygroupcolor_" .. bodygroupID] or {1, 1, 1}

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

                ent["agatha_bodygroupcolor_" .. bodygroupID] = { color.r / 255, color.g / 255, color.b / 255 }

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
                    ent["agatha_bodygroupcolor_" .. bodygroupID] = { color[1], color[2], color[3] }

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

            if agatha_bodycolor_preferences[name] then
                Derma_Query(
                    "A preset with this name already exists. Overwrite it?",
                    "Overwrite Preset",
                    "Overwrite",
                    function()
                        if not IsValid(ent) then return end

                        agatha_bodycolor_preferences[name] = GetCurrentColors()
                        SavePresetFile()
                        RefreshPresetList(name)
                        preferenceName:SetText("")
                    end,
                    "Cancel"
                )

                return
            end

            agatha_bodycolor_preferences[name] = GetCurrentColors()

            SavePresetFile()
            RefreshPresetList(name)
            preferenceName:SetText("")
        end

        saveButton.DoClick = function()
            if not IsValid(ent) then return end

            local name = preferenceList:GetValue()

            if not agatha_bodycolor_preferences[name] then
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

                    agatha_bodycolor_preferences[name] = GetCurrentColors()

                    SavePresetFile()
                    RefreshPresetList(name)
                end,
                "Cancel"
            )
        end

        loadButton.DoClick = function()
            if not IsValid(ent) then return end

            local name = preferenceList:GetValue()
            local colors = agatha_bodycolor_preferences[name]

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

            if not agatha_bodycolor_preferences[name] then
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
                    if not agatha_bodycolor_preferences[name] then return end

                    agatha_bodycolor_preferences[name] = nil

                    SavePresetFile()
                    RefreshPresetList()
                end,
                "Cancel"
            )
        end

        resetColorsButton.DoClick = function()
            if not IsValid(ent) then return end

            local colors = {
                [0] = {0.1, 0.1, 0.1},
                [1] = {0.945, 0.725, 0.592},
                [2] = {1.000, 0.788, 0.529},
                [3] = {0, 0, 0},
                [4] = {0.957, 0.804, 0.416},
                [5] = {0.1, 0.1, 0.1},
                [6] = {1, 1, 1}
            }

            Derma_Query(
                "Restore the original Agatha bodygroup colors?",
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


    net.Receive("agatha_modify_entity", function()
        local ply = LocalPlayer()
        local ent = net.ReadEntity()

        if !IsValid(ply) then return end
        if !IsValid(ent) then return end

        agathadrawfunction(ent, ent)
    end)


    properties.Add("ragdoll_custom_property_Agatha", {
        MenuLabel = "Edit Bodycolor",
        Order = 1000,
        MenuIcon = "icon16/color_wheel.png",

        Filter = function(self, ent, ply)
            if not IsValid(ent) then return false end
            if ent:GetModel() ~= "models/nick/pillarchaserecode/agatha.mdl" then return false end

            return true
        end,

        Action = function(self, ent)
            agathadrawfunction(self, ent)
        end,

        Receive = function(self, length, ply)
        end
    })

    hook.Add("PostDrawTranslucentRenderables", "agatha_colorcode_pillarchase2recode", function()
        for _, ent in pairs(ents.FindByModel("models/nick/pillarchaserecode/agatha.mdl")) do
            if not IsValid(ent) then continue end
            if ent:GetNoDraw() then continue end

            local testing = 0
            ent.Rage_Agatha_bool_colorlerp = ent.Rage_Agatha_bool_colorlerp and Lerp(FrameTime()*9, ent.Rage_Agatha_bool_colorlerp, ent:GetNW2Bool("Rage_Agatha_bool_display") and 1 or 0) or 0
            testing = ent.Rage_Agatha_bool_colorlerp

            if not ent.CurrentlyBeingEdited_pc2_agatha then
                for i = 0, 6 do
                    ent["agatha_bodygroupcolor_" .. i] = {
                        Lerp((i == 3 or i == 6) and testing or 0, ent:GetNW2Float("agatha_bodygroupcolor_" .. i .. "R"), ent:GetNW2Float("agatha_bodygroupcolor_alt_" .. i .. "R")),
                        Lerp((i == 3 or i == 6) and testing or 0, ent:GetNW2Float("agatha_bodygroupcolor_" .. i .. "G"), ent:GetNW2Float("agatha_bodygroupcolor_alt_" .. i .. "G")),
                        Lerp((i == 3 or i == 6) and testing or 0, ent:GetNW2Float("agatha_bodygroupcolor_" .. i .. "B"), ent:GetNW2Float("agatha_bodygroupcolor_alt_" .. i .. "B"))
                    }
                end
            else
                ent.agatha_bodygroupcolor_0 = ent.agatha_bodygroupcolor_0 or agatha_colors[0]
                ent.agatha_bodygroupcolor_1 = ent.agatha_bodygroupcolor_1 or agatha_colors[1]
                ent.agatha_bodygroupcolor_2 = ent.agatha_bodygroupcolor_2 or agatha_colors[2]
                ent.agatha_bodygroupcolor_3 = ent.agatha_bodygroupcolor_3 or agatha_colors[3]
                ent.agatha_bodygroupcolor_4 = ent.agatha_bodygroupcolor_4 or agatha_colors[4]
                ent.agatha_bodygroupcolor_5 = ent.agatha_bodygroupcolor_5 or agatha_colors[5]
                ent.agatha_bodygroupcolor_6 = ent.agatha_bodygroupcolor_6 or agatha_colors[6]
            end

            local bodygroups = {}

            for i = 0, 6 do
                bodygroups[i] = ent:GetBodygroup(i)
            end
            
            render.SetBlend(ent:GetColor().a / 255)

            -- Black dress
            render.SetColorModulation(unpack(ent.agatha_bodygroupcolor_0))
            ent:DrawModel()
            ent:SetBodygroup(0, 1)

            -- Teeth
            render.SetColorModulation(unpack(ent.agatha_bodygroupcolor_1))
            ent:DrawModel()
            ent:SetBodygroup(1, 1)

            -- Skin
            render.SetColorModulation(unpack(ent.agatha_bodygroupcolor_2))
            ent:DrawModel()
            ent:SetBodygroup(2, 1)

            -- Skin
            render.SetColorModulation(unpack(ent.agatha_bodygroupcolor_3))
            ent:DrawModel()
            ent:SetBodygroup(3, 1)

            -- Cast
            render.SetColorModulation(unpack(ent.agatha_bodygroupcolor_4))
            ent:DrawModel()
            ent:SetBodygroup(4, 1)

            -- Wig
            render.SetColorModulation(unpack(ent.agatha_bodygroupcolor_5))
            ent:DrawModel()
            ent:SetBodygroup(5, 1)

            -- White Shirt
            render.SetColorModulation(unpack(ent.agatha_bodygroupcolor_6))
            ent:DrawModel()

            render.SetColorModulation(1, 1, 1)
            render.SetBlend(1)

            for i = 0, 6 do
                ent:SetBodygroup(i, bodygroups[i])
            end
        end
    end)

    hook.Add("PreDrawOutlines_nick_base", "agatha_colorcode_pillarchase2recode", function()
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

        if ent:GetNW2Bool("Rage_Agatha_bool") then 
            local EntityTable = {}

            for i, ent2 in ipairs(entityTable_pillarchase_recode()) do
                if (ent2:IsPlayer() or ent2:IsNextBot() or ent2:IsNPC()) and ent2:Health() >= 0.1 then
                    if ent2 == ply then continue end
                    if ent2:IsPlayer() and ent2:Team() == TEAM_SPECTATOR then continue end
                    if bit.band(ent2:GetFlags(), FL_NOTARGET) ~= 0 then continue end
                    table.insert(EntityTable, ent2)
                end
            end

            if #EntityTable > 0 then
                nick_base_halo.Add( EntityTable, Color(255,0,0,255), 2, true )
            end
        end
    end)
end

local preservedmats = {
    ["childishrage"] = Material("icons/pillarchase/childishrage.png"),
    ["Agatha_tagyourit"] = Material("icons/pillarchase/Agatha_tagyourit.png"),
    ["Agatha_foundyou"] = Material("icons/pillarchase/Agatha_foundyou.png"),
}

pk_pills.register('pill_pillarchaserecode_agatha', {

    printName='Agatha',
    pc2_recode_pill = true,
    model="models/nick/pillarchaserecode/agatha.mdl",
    Health = 900,
    
    modelScale='1',

    gentoi_basepill = true,
    noragdoll = false,
    muteSteps = true,
    type='ply',
    
    nick_pcr_basepill_ui_abilityicons = {
        [1] = {
            shouldappear = function(e,uselessvar,ply,ent)
                return true
            end,
            icons = function(uselessvar,ply,ent)
                return preservedmats["childishrage"]
            end,
            keybind = function(uselessvar,ply,ent)
                local input2 = ply:GetInfoNum("Nickpills_pillarchase_agatha_keybind_agatha_rage", KEY_F)
                local name = input.GetKeyName(input2)
                return string.upper(name)
            end,
            cooldown = function(uselessvar,ply,ent)
                return ent:GetNW2Float("Agatha_abilities_rage_cd")
            end,
            maximumcooldown = function(uselessvar,ply,ent)
                return 5--ent:GetNWFloat("Gentoi_Dog_BloodhoundRush_cdduration")
            end,
            InUse = function(ply,ent)
                return ent:GetNW2Bool("Rage_Agatha_bool")
            end,
            Name = "Childish Rage",
            survivor = false,
            font = "CreditsText",
        },
        [2] = {
            shouldappear = function(e,uselessvar,ply,ent)
                return true
            end,
            icons = function(uselessvar,ply,ent)
                return preservedmats["Agatha_tagyourit"]
            end,
            keybind = function(uselessvar,ply,ent)
                local input2 = ply:GetInfoNum("Nickpills_pillarchase_agatha_keybind_agatha_tagyourit", 108)
                local name = input.GetKeyName(input2)
                return string.upper(name)
            end,
            cooldown = function(uselessvar,ply,ent)
                return ent:GetNW2Float("Agatha_abilities_tagyourit_cd")
            end,
            maximumcooldown = function(uselessvar,ply,ent)
                return ent:GetNWFloat("Gentoi_Dog_LaserEyes_cd_max")
            end,
            InUse = function(ply,ent)
                return ent:GetNW2Float("TagYourItDuration_Agatha") > CurTime()
            end,
            Name = "Tag Your're It!",
        },
        [3] = {
            shouldappear = function(e,uselessvar,ply,ent)
                return true
            end,
            icons = function(uselessvar,ply,ent)
                return preservedmats["Agatha_foundyou"]
            end,
            keybind = function(uselessvar,ply,ent)
                local input2 = ply:GetInfoNum("Nickpills_pillarchase_agatha_keybind_agatha_foundyou", KEY_R)
                local name = input.GetKeyName(input2)
                return string.upper(name)
            end,
            cooldown = function(uselessvar,ply,ent)
                return ent:GetNW2Float("Agatha_abilities_foundyou_cd")
            end,
            maximumcooldown = function(uselessvar,ply,ent)
                return ent:GetNWFloat("Gentoi_Dog_knifethrow_duration")
            end,
            InUse = function(ply,ent)
                return ent:GetNW2Bool("PeekABoo_bool")
            end,
            Name = "Peekaboo",
        },
    },

    anims={
        default={
            idle="idle",
            run="run",
            walk="walk",
            glide="idle",
            PeekABooStart = "PeekABooStart",
            PeekABooEnd = "PeekABooEnd",
            TagYourIt_start = "TagYourIt_start",
            TagYourIt_end = "TagYourIt_end",
            TagYourIt_Land = "TagYourIt_Land",
            Rage = "Rage",
            KillAnim = "KillAnim",
        },
        animrates={
            KillAnim= function(ent)
                return 0.5
            end,
            Rage= function(ent)
                return 0.8
            end,
            walk= function(ent)
                if ent:GetNW2Float("TagYourItDuration_Agatha") > CurTime() then 
                    return GetConVar("Nickpills_pillarchase_walkframes"):GetBool() and ent:GetPillUser():GetVelocity():Length()/1000*1.4 or 1.4
                end

                return GetConVar("Nickpills_pillarchase_walkframes"):GetBool() and ent:GetPillUser():GetVelocity():Length()/45*1.5 or 1.5
            end,
            run= function(ent)
                if ent:GetNW2Float("TagYourItDuration_Agatha") > CurTime() then 
                    return GetConVar("Nickpills_pillarchase_walkframes"):GetBool() and ent:GetPillUser():GetVelocity():Length()/1000*1.4 or 1.4
                end

                return GetConVar("Nickpills_pillarchase_walkframes"):GetBool() and ent:GetPillUser():GetVelocity():Length()/500*1.25 or 1.25
            end,
        },
        ShouldMoveRotate_lerpspeed={
            TagYourIt_start= function(ent) 
                return 10
            end,
            idle= function(ent) 
                if ent:GetNW2Float("TagYourItDuration_Agatha") > CurTime() then return 3.8 end
                return 6
            end,
            walk= function(ent) 
                if ent:GetNW2Float("TagYourItDuration_Agatha") > CurTime() then return 3.8 end
                return 6
            end,
            run= function(ent) 
                if ent:GetNW2Float("TagYourItDuration_Agatha") > CurTime() then return 3.8 end
                return 6
            end,
        },
        ShouldMoveRotate={
            TagYourIt_start = "shiftlock",
            idle= function(ent) 
                if ent:GetNW2Bool("closestent_agatha_pillarchase_telecinesis") then return "shiftlock" end
                if ent:GetNW2Float("TagYourItDuration_Agatha") > CurTime() then return "shiftlock" end
                if ent:GetNW2Bool("PeekABoo_bool") then return "shiftlock" end
                if ent:GetPillUser():IsOnGround() then
                    return 'notanything'
                else
                    return 'notshftlock'
                end
            end,
            run= function(ent)
                if ent:GetNW2Bool("closestent_agatha_pillarchase_telecinesis") then return "shiftlock" end
                if ent:GetNW2Float("TagYourItDuration_Agatha") > CurTime() then return "shiftlock" end
                if ent:GetNW2Bool("PeekABoo_bool") then return "shiftlock" end
                return 'notshftlock'
            end,
            walk= function(ent)
                if ent:GetNW2Bool("closestent_agatha_pillarchase_telecinesis") then return "shiftlock" end
                if ent:GetNW2Float("TagYourItDuration_Agatha") > CurTime() then return "shiftlock" end
                if ent:GetNW2Bool("PeekABoo_bool") then return "shiftlock" end
                return 'notshftlock'
            end,
        },

        ShouldAlternate={
            run= function(ent)
                local ply = ent:GetPillUser()
                if ent:GetNW2Float("TagYourItDuration_Agatha") > CurTime() then return "TagYourItLoop" end
                if ent:GetNW2Bool("PeekABoo_bool") then return "ref" end
            end,

            walk= function(ent)
                local ply = ent:GetPillUser()
                if ent:GetNW2Float("TagYourItDuration_Agatha") > CurTime() then return "TagYourItLoop" end
                if ent:GetNW2Bool("PeekABoo_bool") then return "ref" end
            end,

            idle= function(ent)
                local ply = ent:GetPillUser()
                if ent:GetNW2Float("TagYourItDuration_Agatha") > CurTime() then return "TagYourItLoop" end
                if ent:GetNW2Bool("PeekABoo_bool") then return "ref" end
            end,
        },
    },

    gentoi_basepill_camtable = function(ply,ent)
        local basetable =  {
            startoffset = Vector(30,0,0),  -- left-up, front-back, up-down
            dist=70,
            fov = ply:GetInfoNum("gentoipills_basefov", 80),
            id = 0,
            transition = 2,
            bonecenter = "Head",
            cameraentity = ent:GetPuppet()
        }
        
        ent.PeekABoo_bool_lerp_agatha = ent.PeekABoo_bool_lerp_agatha and Lerp(FrameTime()*9, ent.PeekABoo_bool_lerp_agatha, (ent:GetNW2Bool("PeekABoo_bool") and ent:GetNW2Float("startupanimation_ability_agatha") < CurTime()) and 1 or 0) or 0

        basetable["startoffset"].x = basetable["startoffset"].x * Lerp(ent.PeekABoo_bool_lerp_agatha, 1, 0)
        basetable["dist"] = basetable["dist"] * Lerp(ent.PeekABoo_bool_lerp_agatha, 1, 0)

        ent.TagYourItDuration_Agatha_lerp = ent.TagYourItDuration_Agatha_lerp and Lerp(FrameTime()*4, ent.TagYourItDuration_Agatha_lerp, (ent:GetNW2Float("TagYourItDuration_Agatha") >= CurTime() or ent:GetNW2Float("tagyouritchargeup_agatha") >= CurTime()) and 1 or 0) or 0
        basetable["startoffset"].x = basetable["startoffset"].x * Lerp(ent.TagYourItDuration_Agatha_lerp, 1, 0.35)
        basetable["startoffset"].z = basetable["startoffset"].z + 0 * ent.TagYourItDuration_Agatha_lerp

        ent.Rage_Agatha_bool_lerp = ent.Rage_Agatha_bool_lerp and Lerp(FrameTime()*4, ent.Rage_Agatha_bool_lerp, ent:GetNW2Bool("Rage_Agatha_bool") and 1 or 0 ) or 0
        basetable["fov"] = basetable["fov"] + 8 * Lerp(ent.Rage_Agatha_bool_lerp, 0, 1)

        return basetable
    end,

    movePoseMode="xy",

    aim={
        xPose="aim_yaw",
        yPose="aim_pitch",
        nocrosshair = true
    },  

    gentoi_basepill_event = function(ply, ent, event)
        if event == "Step" then
            local sequence = ent:GetPuppet():GetSequence()
            local animName = ent:GetPuppet():GetSequenceName(sequence)
            local pitch = 100

            if animName == "Run" then pitch = 145 end

            Gentoi_AdvancedPillSound(
                {
                    stringe = "pillarchaserecode/agatha/step"..math.random(1,2)..".wav",
                    pitchPercent = pitch,
                    volume = 3,
                    soundLevel = 90
                },
                ent
            )
        end
    end,

    nick_pcr_basepill_vignete = {
        ["rage_vignete"] = {
            ["Active"] = function(e,ply,ent)
                return ent:GetNW2Bool("Rage_Agatha_bool")
            end,
            ["Factor"] = function(e,ply,ent)
                ent.Rage_Agatha_bool_ragevignete_lerp = ent.Rage_Agatha_bool_ragevignete_lerp and Lerp(FrameTime()*7, ent.Rage_Agatha_bool_ragevignete_lerp, ent:GetNW2Bool("Rage_Agatha_bool") and 1 or 0 ) or 0
                return ent.Rage_Agatha_bool_ragevignete_lerp
            end,
            ["Color"] = function(e,ply,ent)
                return Color(255, 0, 0, 255)
            end,
        },
        ["PeekABoo_vignete"] = {
            ["Active"] = function(e,ply,ent)
                return ent:GetNW2Bool("PeekABoo_bool")
            end,
            ["Factor"] = function(e,ply,ent)
                ent.PeekABoo_boolvignete_lerp = ent.PeekABoo_boolvignete_lerp and Lerp(FrameTime()*7, ent.PeekABoo_boolvignete_lerp, ent:GetNW2Bool("PeekABoo_bool") and 1 or 0 ) or 0
                return ent.PeekABoo_boolvignete_lerp
            end,
            ["Color"] = function(e,ply,ent)
                return Color(255, 0, 255, 255)
            end,
        }
    },

    gentoi_basepill_uifunction_drawfunction=function(ply,ent,puppet)

        -- had to ask someone for this part of the code :,)
        local EntityTable = {}

        for i, v in ipairs(entityTable_pillarchase_recode()) do
            local endtime = v:GetNW2Float("AgathaRing_HasTelicinesus")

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
                local remaining = math.Clamp(v.EndTime - CurTime(), 0, 10)
                local fraction = remaining / 10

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

                if ent:GetNW2Entity("closestent_agatha_pillarchase") == ent2 then
                    local input2 = ply:GetInfoNum("Nickpills_pillarchase_agatha_keybind_agatha_Telekinesis", KEY_F)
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

    
    nick_pcr_basepill_ui_activebars = {
        ["InvisBar"] = {
            ["Name"] = "Teleporting",
            ["Active"] = function(e,ply,ent)
                return ent:GetNW2Bool("PeekABoo_bool") and ent:GetNW2Float("PeekABooDuration_Agatha")> CurTime()
            end,
            ["Factor"] = function(e,ply,ent)
                return math.Clamp( (ent:GetNW2Float("PeekABooDuration_Agatha")-CurTime()) / ent.Nickpills_pillarchase_agatha_PeekABoo_duration or 3 ,0,1)
            end,
            ["Color"] = Color(255, 75, 255, 255),
        }
    },

    nick_pcr_basepill_horizontalbar = {
        ["RageMetr"] = {
            ["Active"] = function(e,ply,ent) return true end,
            ["Name"] = "Rage",
            ["NormalBar"] = {
                ["Color"] = function(e,ply,ent) return Color(255, 175, 175, 255) end,
                ["Factor"] = function(e,ply,ent) return math.Clamp(ent:GetNW2Float("Rage_Agatha_meter")/ent:GetNW2Float("Nickpills_pillarchase_agatha_rage_max"),0,1) end,
            },
            ["MinimumBar"] = {
                ["Color"] = function(e,ply,ent) return Color(255, 50, 65, 50) end,
                ["Factor"] = function(e,ply,ent) return 0.2 end,
            },
        }
    },
            
    nick_pcr_basepill_ui_alternativesicons = {
        ["telekenesis"] = {
            ["Active"] = function(e,ply,ent)
                return ent:GetNW2Bool("closestent_agatha_pillarchase_telecinesis")
            end,
            ["Left Click"] = {
                shouldappear = function(e,uselessvar,ply,ent)
                    return true
                end,
                Name = "Pull Target",
            },
            ["Right Click"] = {
                shouldappear = function(e,uselessvar,ply,ent)
                    return true
                end,
                Name = "Push",
            }
        },
        ["invis"] = {
            ["Active"] = function(e,ply,ent)
                return ent:GetNW2Bool("PeekABoo_bool")
            end,
            ["Right Click"] = {
                shouldappear = function(e,uselessvar,ply,ent)
                    return true
                end,
                Name = "Reappear",
            }
        },
    },

    gentoi_basepill_settingsinit = function(ply, ent)
        ent.nick_pc2_settingsapplied_state1 = 1
        if SERVER then

            ent.Nickpills_pillarchase_agatha_health_agatha = GetConVar("Nickpills_pillarchase_agatha_health_agatha"):GetFloat()

            -- base stats
            ent.Nickpills_pillarchase_agatha_walk_normal = GetConVar("Nickpills_pillarchase_agatha_walk_normal"):GetFloat()
            ent.Nickpills_pillarchase_agatha_run_normal = GetConVar("Nickpills_pillarchase_agatha_run_normal"):GetFloat()
            ent.Nickpills_pillarchase_agatha_crawl_normal = GetConVar("Nickpills_pillarchase_agatha_crawl_normal"):GetFloat()
            ent.Nickpills_pillarchase_agatha_jumppower_normal = GetConVar("Nickpills_pillarchase_agatha_jumppower_normal"):GetFloat()

            -- rage stats
            ent.Nickpills_pillarchase_agatha_walk_rage = GetConVar("Nickpills_pillarchase_agatha_walk_rage"):GetFloat()
            ent.Nickpills_pillarchase_agatha_run_rage = GetConVar("Nickpills_pillarchase_agatha_run_rage"):GetFloat()
            ent.Nickpills_pillarchase_agatha_crawl_rage = GetConVar("Nickpills_pillarchase_agatha_crawl_rage"):GetFloat()
            ent.Nickpills_pillarchase_agatha_jumppower_rage = GetConVar("Nickpills_pillarchase_agatha_jumppower_rage"):GetFloat()

            -- Peekaboo stats
            ent.Nickpills_pillarchase_agatha_walk_Peekaboo = GetConVar("Nickpills_pillarchase_agatha_walk_Peekaboo"):GetFloat()
            ent.Nickpills_pillarchase_agatha_run_Peekaboo = GetConVar("Nickpills_pillarchase_agatha_run_Peekaboo"):GetFloat()
            ent.Nickpills_pillarchase_agatha_crawl_Peekaboo = GetConVar("Nickpills_pillarchase_agatha_crawl_Peekaboo"):GetFloat()
            ent.Nickpills_pillarchase_agatha_jumppower_Peekaboo = GetConVar("Nickpills_pillarchase_agatha_jumppower_Peekaboo"):GetFloat()

            -- Tag your it stats
            ent.Nickpills_pillarchase_agatha_walk_TagYourIt = GetConVar("Nickpills_pillarchase_agatha_walk_TagYourIt"):GetFloat()
            ent.Nickpills_pillarchase_agatha_run_TagYourIt = GetConVar("Nickpills_pillarchase_agatha_run_TagYourIt"):GetFloat()
            ent.Nickpills_pillarchase_agatha_crawl_TagYourIt = GetConVar("Nickpills_pillarchase_agatha_crawl_TagYourIt"):GetFloat()
            ent.Nickpills_pillarchase_agatha_jumppower_TagYourIt = GetConVar("Nickpills_pillarchase_agatha_jumppower_TagYourIt"):GetFloat()

            -- Base Damage
            ent.Nickpills_pillarchase_agatha_Damage_m1_normal = GetConVar("Nickpills_pillarchase_agatha_Damage_m1_normal"):GetFloat()
            ent.Nickpills_pillarchase_agatha_Damage_m1_rage = GetConVar("Nickpills_pillarchase_agatha_Damage_m1_rage"):GetFloat()
            ent.Nickpills_pillarchase_agatha_Damage_tagyourit = GetConVar("Nickpills_pillarchase_agatha_Damage_tagyourit"):GetFloat()
            ent.Nickpills_pillarchase_agatha_Damage_peekaboo = GetConVar("Nickpills_pillarchase_agatha_Damage_peekaboo"):GetFloat()
            ent.Nickpills_pillarchase_agatha_Damage_telekinesis_pull = GetConVar("Nickpills_pillarchase_agatha_Damage_telekinesis_pull"):GetFloat()
            ent.Nickpills_pillarchase_agatha_Damage_telekinesis_push = GetConVar("Nickpills_pillarchase_agatha_Damage_telekinesis_push"):GetFloat()
            ent.Nickpills_pillarchase_agatha_Damage_telekinesis_pushhitwall = GetConVar("Nickpills_pillarchase_agatha_Damage_telekinesis_pushhitwall"):GetFloat()
            ent.Nickpills_pillarchase_agatha_Damage_telekinesis_duration = GetConVar("Nickpills_pillarchase_agatha_Damage_telekinesis_duration"):GetFloat()

            --telekinesis
            ent.Nickpills_pillarchase_agatha_telekinesis_canmutallyapply = GetConVar("Nickpills_pillarchase_agatha_telekinesis_canmutallyapply"):GetBool()
            ent.Nickpills_pillarchase_agatha_telekinesis_canuse = GetConVar("Nickpills_pillarchase_agatha_telekinesis_canuse"):GetBool()
            ent.Nickpills_pillarchase_agatha_telekinesis_canpush = GetConVar("Nickpills_pillarchase_agatha_telekinesis_canpush"):GetBool()
            ent.Nickpills_pillarchase_agatha_telekinesis_canpull = GetConVar("Nickpills_pillarchase_agatha_telekinesis_canpull"):GetBool()

            --Rage
            ent.Nickpills_pillarchase_agatha_rage_canuse = GetConVar("Nickpills_pillarchase_agatha_rage_canuse"):GetBool()
            ent.Nickpills_pillarchase_agatha_rage_required = GetConVar("Nickpills_pillarchase_agatha_rage_required"):GetFloat()
            ent.Nickpills_pillarchase_agatha_rage_max = GetConVar("Nickpills_pillarchase_agatha_rage_max"):GetFloat()
            ent.Nickpills_pillarchase_agatha_rage_m1Gain = GetConVar("Nickpills_pillarchase_agatha_rage_m1Gain"):GetFloat()
            ent.Nickpills_pillarchase_agatha_rage_cd = GetConVar("Nickpills_pillarchase_agatha_rage_cd"):GetFloat()
            ent.Nickpills_pillarchase_agatha_rage_tagyouritmiss_gain = GetConVar("Nickpills_pillarchase_agatha_rage_tagyouritmiss_gain"):GetFloat()
            ent.Nickpills_pillarchase_agatha_rage_peekaboo_gain = GetConVar("Nickpills_pillarchase_agatha_rage_peekaboo_gain"):GetFloat()
            ent.Nickpills_pillarchase_agatha_rage_drain_multiplyer = GetConVar("Nickpills_pillarchase_agatha_rage_drain_multiplyer"):GetFloat()
            ent.Nickpills_pillarchase_agatha_rage_inusedrain_multiplyer = GetConVar("Nickpills_pillarchase_agatha_rage_inusedrain_multiplyer"):GetFloat()
            ent.Nickpills_pillarchase_agatha_rage_neargain_multiplyer = GetConVar("Nickpills_pillarchase_agatha_rage_neargain_multiplyer"):GetFloat()

            --TagYourIt
            ent.Nickpills_pillarchase_agatha_TagYourIt_canuse = GetConVar("Nickpills_pillarchase_agatha_TagYourIt_canuse"):GetBool()
            ent.Nickpills_pillarchase_agatha_TagYourIt_cd = GetConVar("Nickpills_pillarchase_agatha_TagYourIt_cd"):GetFloat()
            ent.Nickpills_pillarchase_agatha_TagYourIt_ShouldApplyTelekinesis = GetConVar("Nickpills_pillarchase_agatha_TagYourIt_ShouldApplyTelekinesis"):GetBool()
            ent.Nickpills_pillarchase_agatha_TagYourIt_duration = GetConVar("Nickpills_pillarchase_agatha_TagYourIt_duration"):GetFloat()

            --PeekABoo
            ent.Nickpills_pillarchase_agatha_PeekABoo_canuse = GetConVar("Nickpills_pillarchase_agatha_PeekABoo_canuse"):GetBool()
            ent.Nickpills_pillarchase_agatha_PeekABoo_cd = GetConVar("Nickpills_pillarchase_agatha_PeekABoo_cd"):GetFloat()
            ent.Nickpills_pillarchase_agatha_PeekABoo_ShouldApplyTelekinesis = GetConVar("Nickpills_pillarchase_agatha_PeekABoo_ShouldApplyTelekinesis"):GetBool()
            ent.Nickpills_pillarchase_agatha_PeekABoo_duration = GetConVar("Nickpills_pillarchase_agatha_PeekABoo_duration"):GetFloat()
        end
    end,

    gentoi_basepill_init=function(ply,ent,puppet)
        ent.formTable.gentoi_basepill_settingsinit(ply,ent,puppet)

        if SERVER then
            local health = ent.Nickpills_pillarchase_agatha_health_agatha or 100
            ply:SetMaxHealth(health)
            ply:SetHealth(health)
            ent:SetNW2Bool("agatha_pcr_bool", true)
        end

        if SERVER then
            ply:SetNW2String("gentoi_chasemusic_audio","pillarchaserecode/agatha/Agatha Chase PC2 Mad Collab Finished.wav")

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
                    ent:PillAnim('KillAnim', 0.5)

                    Gentoi_AdvancedPillSound(
                        {
                            stringe = "pillarchaserecode/agatha/Agatha_kill.wav",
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
                            local duration = ent:GetPuppet():SequenceDuration(anim)/0.5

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

                            timer.Simple(duration, function() if !IsValid(ent) then return end if !IsValid(jumpscare_entity) then return end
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
        end
    end,

    GentoiDisablePlayerMovement = function(ply, ent, mv, cmd)
        if ent:GetNW2Float("startupanimation_ability_agatha") >= CurTime() then
            mv:SetForwardSpeed(0)
            mv:SetSideSpeed(0)
            mv:SetUpSpeed(0)
        end

        if ent:GetNW2Float("TagYourItDuration_Agatha") > CurTime() then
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
        if ent:GetNW2Float("startupanimation_ability_agatha") >= CurTime() then
            cmd:ClearMovement()
        end
    end,

    gentoi_basepill_think = function(ply, ent)
        if not ent.nick_pc2_settingsapplied_state1 then return end

        if CLIENT then

            if not ent.ClientSide_INitialize_eeddygar_agatha then 
                ent.ClientSide_INitialize_eeddygar_agatha = true
                local name = "agatha_soundHandeler_" .. ent:EntIndex()

                local snd = "pillarchaserecode/agatha/agathaidle.wav"
                local sndRage = "pillarchaserecode/agatha/agatharageidle.wav"
                local sndDur = SoundDuration(snd) or 2
                local sndRageDur = SoundDuration(sndRage) or 2

                ent:CallOnRemove("stopsound", function()
                    if ent.x2011xBreathingSound then
                        ent.x2011xBreathingSound:Stop()
                        ent.x2011xBreathingSound = nil
                    end
                end)

                hook.Add("Think", name, function()

                    if not IsValid(ent) then
                        if ent.x2011xBreathingSound then
                            ent.x2011xBreathingSound:Stop()
                            ent.x2011xBreathingSound = nil
                        end

                        hook.Remove("Think", name)
                        return
                    end

                    local ply = LocalPlayer()
                    local dist = ply:GetPos():DistToSqr(ent:GetPos())
                    local range = 4000 * 4000

                    if dist <= range then

                        local stat1 = not ent:GetNW2Bool("PeekABoo_bool")

                        if stat1 then

                            local rage = ent:GetNW2Bool("Rage_Agatha_bool")
                            local currentSnd = rage and sndRage or snd
                            local currentDur = rage and sndRageDur or sndDur

                            if ent.x2011xbreathing_soundtype ~= currentSnd then
                                if ent.x2011xBreathingSound then
                                    ent.x2011xBreathingSound:Stop()
                                    ent.x2011xBreathingSound = nil
                                end

                                ent.x2011xbreathing_soundtype = currentSnd
                                ent.x2011xbreathing_next = 0
                            end

                            ent.x2011xbreathing_next = ent.x2011xbreathing_next or 0

                            if CurTime() >= ent.x2011xbreathing_next then

                                if ent.x2011xBreathingSound then
                                    ent.x2011xBreathingSound:Stop()
                                end

                                ent.x2011xBreathingSound = CreateSound(ent, currentSnd)
                                ent.x2011xBreathingSound:PlayEx(0.3, 100)

                                ent.x2011xbreathing_next = CurTime() + currentDur - 0.05
                            end

                        else

                            if ent.x2011xBreathingSound then
                                ent.x2011xBreathingSound:Stop()
                                ent.x2011xBreathingSound = nil
                            end

                            ent.x2011xbreathing_next = 0

                        end

                    else

                        if ent.x2011xBreathingSound then
                            ent.x2011xBreathingSound:Stop()
                            ent.x2011xBreathingSound = nil
                        end

                        ent.x2011xbreathing_next = 0

                    end
                end)
            end
            
        end

        if SERVER then
            ent:SetNW2Float("Nickpills_pillarchase_agatha_rage_max", ent.Nickpills_pillarchase_agatha_rage_max)
            ent:SetNW2Float("Nickpills_pillarchase_agatha_PeekABoo_duration", ent.Nickpills_pillarchase_agatha_PeekABoo_duration)
        else
            ent.Nickpills_pillarchase_agatha_rage_max = ent:GetNW2Float("Nickpills_pillarchase_agatha_rage_max")
            ent.Nickpills_pillarchase_agatha_PeekABoo_duration = ent:GetNW2Float("Nickpills_pillarchase_agatha_PeekABoo_duration")
        end
        if SERVER then else 
            if not ent.SetChaseMusicInitilize_agatha_gentoi then
                ent.SetChaseMusicInitilize_agatha_gentoi = true
                ply.Gentoi_Chasemusic_shouldplay_killer = function(plye, currentenemy)
                    if !IsValid(ent) then return end
                    return ent:GetNW2Bool("PeekABoo_bool")
                end
                ply.Gentoi_Chasemusic_shouldplay = function(plye, currentenemy)
                    if !IsValid(ent) then return end
                    if plye then end
                    return ent:GetNW2Bool("PeekABoo_bool")
                end
            end
        end

        if SERVER then
            local puppet = ent:GetPuppet()
            local speed = {
                ['walk'] = ent.Nickpills_pillarchase_agatha_walk_normal,
                ['run'] = ent.Nickpills_pillarchase_agatha_run_normal,
                ['ducked'] = ent.Nickpills_pillarchase_agatha_crawl_normal,
                ['jumppower'] = ent.Nickpills_pillarchase_agatha_jumppower_normal
            }
            if ent:GetNW2Bool("Rage_Agatha_bool") then 
                speed['walk'] = ent.Nickpills_pillarchase_agatha_walk_rage
                speed['run'] = ent.Nickpills_pillarchase_agatha_run_rage
                speed['ducked'] = ent.Nickpills_pillarchase_agatha_crawl_rage
                speed['jumppower'] = ent.Nickpills_pillarchase_agatha_jumppower_rage

                if ent:GetNW2Float("Rage_Agatha_meter") > 0 then
                    ent:SetNW2Float("Rage_Agatha_meter", math.Clamp(ent:GetNW2Float("Rage_Agatha_meter")-0.03*ent.Nickpills_pillarchase_agatha_rage_inusedrain_multiplyer, 0,  ent.Nickpills_pillarchase_agatha_rage_max ) )
                else
                    ent:SetNW2Float("Agatha_abilities_rage_cd", CurTime() + ent.Nickpills_pillarchase_agatha_rage_cd)
                    ent:SetNW2Bool("Rage_Agatha_bool", false)
                end
            else

                local shouldregen = false

                local attackPos = ent:GetPuppet():GetPos() + ent:GetPuppet():GetUp()*40 + ent:GetPuppet():GetForward()*20

                for _, ent2 in pairs(ents.FindInSphere(attackPos, 700 )) do
                    if (ent2:IsPlayer() or ent2:IsNextBot() or ent2:IsNPC()) and ent2:Health() >= 0.1 then
                        if ent2 == ply then continue end
                        if ent2:IsPlayer() and ent2:Team() == TEAM_SPECTATOR then continue end
                        if bit.band(ent2:GetFlags(), FL_NOTARGET) ~= 0 then continue end

                        if not ConsideredAsEnemy_basepills(ply, ent, ent2) then continue end

                        if IsValid(ent2) then
                            shouldregen = true
                            break
                        end
                    end
                end

                ent:SetNW2Float("Rage_Agatha_meter", math.Clamp(ent:GetNW2Float("Rage_Agatha_meter")-(shouldregen and -0.015*ent.Nickpills_pillarchase_agatha_rage_neargain_multiplyer or 0.0025*ent.Nickpills_pillarchase_agatha_rage_drain_multiplyer), 0, ent.Nickpills_pillarchase_agatha_rage_max) )      
            end

            if ent:GetNW2Bool("PeekABoo_bool") then 
                speed['walk'] = ent.Nickpills_pillarchase_agatha_walk_Peekaboo
                speed['run'] = ent.Nickpills_pillarchase_agatha_run_Peekaboo
                speed['ducked'] = ent.Nickpills_pillarchase_agatha_crawl_Peekaboo
                speed['jumppower'] = ent.Nickpills_pillarchase_agatha_jumppower_Peekaboo
            end

            if ent:GetNW2Float("TagYourItDuration_Agatha") > CurTime() then
                speed['walk'] = ent.Nickpills_pillarchase_agatha_walk_TagYourIt
                speed['run'] = ent.Nickpills_pillarchase_agatha_run_TagYourIt
                speed['ducked'] = ent.Nickpills_pillarchase_agatha_crawl_TagYourIt
                speed['jumppower'] = ent.Nickpills_pillarchase_agatha_jumppower_TagYourIt
                if not ent.TagYourItDuration_Agatha then
                    ent.TagYourItDuration_Agatha = true
                end

                local nearest
                local nearestDist = math.huge

                local attackPos = ent:GetPuppet():GetPos() + ent:GetPuppet():GetUp()*40 + ent:GetPuppet():GetForward()*20

                for _, ent2 in pairs(ents.FindInSphere(attackPos, 110 )) do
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
                    if ent.TagYourItDuration_Agatha then
                        ent:SetNW2Float("Agatha_abilities_tagyourit_cd", CurTime() + ent.Nickpills_pillarchase_agatha_TagYourIt_cd)
                        ent.TagYourItDuration_Agatha = false
                        ent:SetNW2Float("TagYourItDuration_Agatha", 0)

                        local dur = puppet:SequenceDuration(puppet:LookupSequence("TagYourIt_Land"))
                        ent:SetNW2Float("startupanimation_ability_agatha", CurTime() + dur)
                        
                        if SERVER then ent:PillAnim("TagYourIt_Land") end

                        Gentoi_AdvancedPillSound(
                            {
                                stringe = "pillarchaserecode/agatha/agathaGRABSUCCESS.wav",
                                pitchPercent = 100,
                                volume = 1,
                                soundLevel = 87
                            },
                            ent
                        )

                        Gentoi_AdvancedPillSound(
                            {
                                stringe = "pillarchaserecode/agatha/agathagrab"..math.random(1,3)..".wav",
                                pitchPercent = pitch,
                                volume = 1,
                                soundLevel = 87
                            },
                            ent
                        )

                        timer.Simple(0.75,function()
                            if !IsValid(ent) then return end

                            Gentoi_AdvancedPillSound(
                                {
                                    stringe = "pillarchaserecode/agatha/agathaGRABSTAB.wav",
                                    pitchPercent = 100,
                                    volume = 1,
                                    soundLevel = 87
                                },
                                ent
                            )

                        end)

                        if SERVER then
                            local last = CurTime()+2.4
                            local flung = CurTime()+1.55
                            local plyvelocity = nearest:GetVelocity()
                            local enemyragdoll = CreateRagdolLCharacter_pills_gent({
                                target = nearest,
                                host = nearest,

                                shouldremove = function(createfakeragdoll)
                                    if not IsValid(createfakeragdoll) then return true end
                                    if not IsValid(nearest) then return true end

                                    if last <= CurTime() then return true end
                                    return false
                                end,

                                shoulddocustomfunction = function(createfakeragdoll)
                                    if not IsValid(createfakeragdoll) then return end
                                    if not IsValid(ent) then return end
                                    if not IsValid(ent:GetPuppet()) then return end

                                    local puppet = ent:GetPuppet()

                                    if flung > CurTime() then
                                        local hand = puppet:LookupBone("LeftHand")
                                        if hand then
                                            local handpos, handang = puppet:GetBonePosition(hand)

                                            if handpos and handang then
                                                if not createfakeragdoll.HandRestPose then
                                                    createfakeragdoll.HandRestPose = {}

                                                    local ragdollpos = createfakeragdoll:GetPos()
                                                    local ragdollang = createfakeragdoll:GetAngles()

                                                    for i = 0, createfakeragdoll:GetPhysicsObjectCount() - 1 do
                                                        local physobj = createfakeragdoll:GetPhysicsObjectNum(i)

                                                        if IsValid(physobj) then
                                                            local bonepos = physobj:GetPos()
                                                            local boneang = physobj:GetAngles()

                                                            local localpos = WorldToLocal(bonepos, angle_zero, ragdollpos, ragdollang)
                                                            local _, localang = WorldToLocal(bonepos, boneang, ragdollpos, ragdollang)

                                                            createfakeragdoll.HandRestPose[i] = {
                                                                pos = localpos,
                                                                ang = localang
                                                            }

                                                            physobj:EnableMotion(false)
                                                        end
                                                    end
                                                end

                                                for i = 0, createfakeragdoll:GetPhysicsObjectCount() - 1 do
                                                    local physobj = createfakeragdoll:GetPhysicsObjectNum(i)
                                                    local pose = createfakeragdoll.HandRestPose[i]

                                                    if IsValid(physobj) and pose then
                                                        local handoffset = Angle(180, -70, 0)
                                                        local targetpos, targetang = LocalToWorld(vector_origin, handoffset, handpos, handang)
                                                        
                                                        local newpos, newang = LocalToWorld(
                                                            pose.pos,
                                                            pose.ang,
                                                            targetpos,
                                                            targetang
                                                        )

                                                        physobj:SetPos(newpos)
                                                        physobj:SetAngles(newang)
                                                    end
                                                end
                                            end
                                        end
                                    else
                                        if not createfakeragdoll.GentoiHasBeenFlung then
                                            nearest:RemoveFlags(FL_NOTARGET)
                                            createfakeragdoll:RemoveCallOnRemove("agatha_ignoreneemy")

                                            if ent.Nickpills_pillarchase_agatha_telekinesis_canmutallyapply and ent.Nickpills_pillarchase_agatha_TagYourIt_ShouldApplyTelekinesis then
                                                nearest:SetNW2Float("AgathaRing_HasTelicinesus", CurTime()+ent.Nickpills_pillarchase_agatha_Damage_telekinesis_duration)
                                            end

                                            Gentoi_dynamic_attacking({
                                                ply = ply,
                                                target = nearest,
                                                DamageNumb = ent.Nickpills_pillarchase_agatha_Damage_tagyourit,
                                                damagetype = DMG_CLUB,
                                                CustomDamageSound = nil,
                                                damagesound = true,
                                                ShouldBlood = true,
                                                flingremoveal = true,
                                                ShouldBloodEffect = true
                                            })
                                            createfakeragdoll.GentoiHasBeenFlung = true

                                            local direction = puppet:GetForward()
                                            local velocity = direction * 1000 + Vector(0, 0, 30)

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
                
                            nearest:AddFlags(FL_NOTARGET)
                            enemyragdoll:CallOnRemove("agatha_ignoreneemy", function()
                                if !IsValid(nearest) then return end
                                nearest:RemoveFlags(FL_NOTARGET)
                            end)
                        end

                    end
                end


            else
                if ent.TagYourItDuration_Agatha then
                    ent:SetNW2Float("Agatha_abilities_tagyourit_cd", CurTime() + ent.Nickpills_pillarchase_agatha_TagYourIt_cd)

                    local nearest = false
                    local attackPos = ent:GetPuppet():GetPos() + ent:GetPuppet():GetUp()*40 + ent:GetPuppet():GetForward()*20

                    for _, ent2 in pairs(ents.FindInSphere(attackPos, 500 )) do
                        if (ent2:IsPlayer() or ent2:IsNextBot() or ent2:IsNPC()) and ent2:Health() >= 0.1 then
                            if ent2 == ply then continue end
                            if ent2:IsPlayer() and ent2:Team() == TEAM_SPECTATOR then continue end
                            if bit.band(ent2:GetFlags(), FL_NOTARGET) ~= 0 then continue end

                            if not ConsideredAsEnemy_basepills(ply, ent, ent2) then continue end

                            if IsValid(ent2) then
                                nearest = true
                                break
                            end
                        end
                    end

                    if nearest and not ent:GetNW2Bool("Rage_Agatha_bool") then
                        ent:SetNW2Float("Rage_Agatha_meter", math.Clamp(ent:GetNW2Float("Rage_Agatha_meter")+ent.Nickpills_pillarchase_agatha_rage_tagyouritmiss_gain, 0, ent.Nickpills_pillarchase_agatha_rage_max) )
                    end

                    ent.TagYourItDuration_Agatha = false
                    local dur = puppet:SequenceDuration(puppet:LookupSequence("TagYourIt_end"))
                    ent:SetNW2Float("startupanimation_ability_agatha", CurTime() + dur)
                    
                    if SERVER then ent:PillAnim("TagYourIt_end") end

                    Gentoi_AdvancedPillSound(
                        {
                            stringe = "pillarchaserecode/agatha/agathaGRABFAIL.wav",
                            pitchPercent = 100,
                            volume = 1,
                            soundLevel = 87
                        },
                        ent
                    )

                    if ply:IsOnGround() then
                        ply:SetVelocity(Vector(0,0,0))
                        ply:SetLocalVelocity(Vector(0,0,0))
                    end
                end
            end

            if ent:GetNW2Bool("PeekABoo_bool") and ent:GetNW2Float("PeekABooDuration_Agatha") >= CurTime() then
                if not ent.PeekABooDuration_Agatha then
                    ply:AddFlags(FL_NOTARGET)
                    ent.PeekABooDuration_Agatha = true end
            else
                if ent.PeekABooDuration_Agatha then ent.PeekABooDuration_Agatha = false
                    
                    local effectdata = EffectData()
                    effectdata:SetOrigin(ply:GetPos()+Vector(0,0,30))
                    util.Effect("agatha_effects_pcr_poof", effectdata)

                    ply:RemoveFlags(FL_NOTARGET)

                    ent:SetNW2Float("Agatha_abilities_foundyou_cd", CurTime() + ent.Nickpills_pillarchase_agatha_PeekABoo_cd)
                    local nearest
                    local nearestDist = math.huge

                    local attackPos = ent:GetPuppet():GetPos() + ent:GetPuppet():GetUp()*40 + ent:GetPuppet():GetForward()*20

                    for _, ent2 in pairs(ents.FindInSphere(attackPos, 150 )) do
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

                    if nearest then
                        if SERVER then

                            Gentoi_AdvancedPillSound(
                                {
                                    stringe = "pillarchaserecode/agatha/agathareappear"..math.random(1,3)..".wav",
                                    pitchPercent = pitch,
                                    volume = 1,
                                    soundLevel = 87
                                },
                                ent
                            )

                            local typeofdamage = ent.Nickpills_pillarchase_agatha_Damage_peekaboo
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

                            if ent.Nickpills_pillarchase_agatha_telekinesis_canmutallyapply and ent.Nickpills_pillarchase_agatha_PeekABoo_ShouldApplyTelekinesis then
                                nearest:SetNW2Float("AgathaRing_HasTelicinesus", CurTime()+ent.Nickpills_pillarchase_agatha_Damage_telekinesis_duration)
                            end

                            local direction = (nearest:GetPos()-ply:GetPos()):GetNormalized()

                            local last = CurTime()+0.7
                            local plyvelocity = nearest:GetVelocity()
                            local enemyragdoll = CreateRagdolLCharacter_pills_gent({
                                target = nearest,
                                host = nearest,

                                shouldremove = function(createfakeragdoll)
                                    if not IsValid(createfakeragdoll) then return true end
                                    if not IsValid(nearest) then return true end

                                    if last <= CurTime() then return true end
                                    return false
                                end,

                                shoulddocustomfunction = function(createfakeragdoll)
                                    if not IsValid(createfakeragdoll) then return end
                                    if not IsValid(ent) then return end
                                    if not IsValid(ent:GetPuppet()) then return end

                                    local puppet = ent:GetPuppet()

                                    if not createfakeragdoll.GentoiHasBeenFlung then
                                        createfakeragdoll.GentoiHasBeenFlung = true

                                        for i = 0, createfakeragdoll:GetPhysicsObjectCount() - 1 do
                                            local physobj = createfakeragdoll:GetPhysicsObjectNum(i)

                                            if IsValid(physobj) then
                                                physobj:EnableMotion(true)
                                                physobj:Wake()
                                                physobj:SetVelocity(direction*600)
                                            end
                                        end
                                    end
                                end
                            })
                        end
                    else

                        local nearest = false
                        local attackPos = ent:GetPuppet():GetPos() + ent:GetPuppet():GetUp()*40 + ent:GetPuppet():GetForward()*20

                        for _, ent2 in pairs(ents.FindInSphere(attackPos, 500 )) do
                            if (ent2:IsPlayer() or ent2:IsNextBot() or ent2:IsNPC()) and ent2:Health() >= 0.1 then
                                if ent2 == ply then continue end
                                if ent2:IsPlayer() and ent2:Team() == TEAM_SPECTATOR then continue end
                                if bit.band(ent2:GetFlags(), FL_NOTARGET) ~= 0 then continue end

                                if not ConsideredAsEnemy_basepills(ply, ent, ent2) then continue end

                                if IsValid(ent2) then
                                    nearest = true
                                    break
                                end
                            end
                        end

                        if nearest and not ent:GetNW2Bool("Rage_Agatha_bool") then
                            ent:SetNW2Float("Rage_Agatha_meter", math.Clamp(ent:GetNW2Float("Rage_Agatha_meter")+ent.Nickpills_pillarchase_agatha_rage_peekaboo_gain, 0, ent.Nickpills_pillarchase_agatha_rage_max) )
                        end

                    end

                    local dur = puppet:SequenceDuration(puppet:LookupSequence("PeekABooEnd"))
                    ent:SetNW2Float("startupanimation_ability_agatha", CurTime() + dur)
                    
                    if SERVER then ent:PillAnim("PeekABooEnd") end

                    puppet:SetColor(Color(255,255,255,255))
                    puppet:SetRenderMode(RENDERMODE_NORMAL)

                    if ply:IsOnGround() then
                        ply:SetVelocity(Vector(0,0,0))
                        ply:SetLocalVelocity(Vector(0,0,0))
                    end
                    
                    ent:SetNW2Bool("PeekABoo_bool", false)

                    Gentoi_AdvancedPillSound(
                        {
                            stringe = "pillarchaserecode/agatha/exit.wav",
                            pitchPercent = 100,
                            volume = 1,
                            soundLevel = 87
                        },
                        ent
                    )
                end
            end

            ent:GetPuppet():SetNW2Bool("Rage_Agatha_bool_display", ent:GetNW2Bool("Rage_Agatha_bool"))

            if ent:GetNW2Bool("InSwing_agatha") then
                if not ent.InSwing_agatha_bool then
                    ent.InSwing_agatha_bool = true
                end
                local nearest
                local nearestDist = math.huge

                local attackPos = ent:GetPuppet():GetPos() + ent:GetPuppet():GetUp()*40 + ent:GetPuppet():GetForward()*35

                for _, ent2 in pairs(ents.FindInSphere(attackPos, 70 )) do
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
            local maxangle = 10

            for _, ent2 in ipairs(entityTable_pillarchase_recode()) do
                local endtime = ent2:GetNW2Float("AgathaRing_HasTelicinesus")

                if endtime > CurTime() then
                    if IsValid(ent2) and ent2 ~= ply then
                        local entpos = ent2:WorldSpaceCenter()
                        local direction = entpos - aimpos
                        local distance = direction:Length()

                        if distance > 0 then
                            local dot = aimvector:Dot(direction:GetNormalized())
                            local angle = math.deg(math.acos(math.Clamp(dot, -1, 1)))

                            if dot > 0 and angle <= maxangle then
                                local cursordistance = distance * math.sqrt(1 - dot * dot)

                                if cursordistance < closestdistance then
                                    closestdistance = cursordistance
                                    closestent = ent2
                                end
                            end
                        end
                    end
                end
            end

            if not ent.Nickpills_pillarchase_agatha_telekinesis_canuse or (not ent.Nickpills_pillarchase_agatha_telekinesis_canpush and not ent.Nickpills_pillarchase_agatha_telekinesis_canpull) then
                closestent = nil
            end

            ent:SetNW2Entity("closestent_agatha_pillarchase", closestent)
        end

    end,

    gentoi_basepill_buttondown = function(ply,ent,button)
        local puppet = ent:GetPuppet()

        if button == ply:GetInfoNum("Nickpills_pillarchase_agatha_keybind_changecolor", KEY_0) then
            if SERVER then
                if ply:IsPlayer() then
                    net.Start("agatha_modify_entity")
                    net.WriteEntity(ent:GetPuppet())
                    net.Send(ply)
                else
                    if ply:IsPossessed() then
                        net.Start("agatha_modify_entity")
                        net.WriteEntity(ent:GetPuppet())
                        net.Send(ply:GetPossessor())
                    end
                end
            end
        end
        
        if button == 107 then
            if ply:GetNWFloat("DisablePlayerMovement_duringjumpscare_pcr") >= CurTime() then return end
            if ent:GetNW2Float("startupanimation_ability_agatha") >= CurTime() then return end
            if ent.PeekABooDuration_Agatha then return end
            if ent:GetNW2Bool("PeekABoo_bool") then return end

            if ent:GetNW2Float("TagYourItDuration_Agatha") >= CurTime() then return end
            if ent.TagYourItDuration_Agatha then return end
            if not ent.Nickpills_pillarchase_agatha_telekinesis_canpush then return end

            if ent:GetNW2Bool("InSwing_agatha") then return end

            if ent:GetNW2Bool("closestent_agatha_pillarchase_telecinesis") then 

                if ent:GetNW2Bool("InSwing_agatha") then return end

                ent:SetNW2Bool("InSwing_agatha_nokillanim", true)
                ent:SetNW2Bool("InSwing_agatha", true)

                local puppet = ent:GetPuppet()
                local chosen = ACT_RANGE_ATTACK2_LOW
                local layeredAnim = puppet:AddGesture(chosen, false)

                local current = 0
                local playbackRate = 1
                local fadeInTime = 0.25
                local fadeOutTime = 0.35

                Gentoi_AdvancedPillSound(
                    {
                        stringe = "pillarchaserecode/agatha/agathaPUSH.wav",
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

                timer.Simple(0.5,function() if !IsValid(ent) then return end
                    local nearest = ent:GetNW2Entity("ChosenEntity_agatha_pillarchase")
                    if !IsValid(nearest) then return end
                    if nearest:GetNW2Float("AgathaRing_HasTelicinesus") <= CurTime() then return end

                    local typeofdamage = ent.Nickpills_pillarchase_agatha_Damage_telekinesis_push
                    
                    Gentoi_dynamic_attacking({
                        ply = ply,
                        target = nearest,
                        DamageNumb = typeofdamage,
                        damagetype = DMG_BLAST,
                        CustomDamageSound = nil,
                        damagesound = true,
                        ShouldBlood = true,
                        flingremoveal = true,
                        ShouldBloodEffect = true
                    })
                    ent:SetNW2Bool("InSwing_agatha_nokillanim", false)
                        
                    nearest:SetNW2Float("AgathaRing_HasTelicinesus", 0)


                    local direction = (nearest:GetPos()-ply:GetPos()):GetNormalized()

                    local last = CurTime()+1.7
                    local plyvelocity = nearest:GetVelocity()
                    local enemyragdoll = CreateRagdolLCharacter_pills_gent({
                        target = nearest,
                        host = nearest,

                        shouldremove = function(createfakeragdoll)
                            if not IsValid(createfakeragdoll) then return true end
                            if not IsValid(nearest) then return true end

                            if last <= CurTime() then return true end
                            return false
                        end,

                        shoulddocustomfunction = function(createfakeragdoll)
                            if not IsValid(createfakeragdoll) then return end
                            if not IsValid(ent) then return end
                            if not IsValid(ent:GetPuppet()) then return end

                            local puppet = ent:GetPuppet()

                            if not createfakeragdoll.GentoiHitWall then
                                for i = 0, createfakeragdoll:GetPhysicsObjectCount() - 1 do
                                    local physobj = createfakeragdoll:GetPhysicsObjectNum(i)

                                    if IsValid(physobj) then
                                        local velocity = physobj:GetVelocity()

                                        if velocity:LengthSqr() > 100 then
                                            local startpos = physobj:GetPos()
                                            local trace = util.TraceLine({
                                                start = startpos,
                                                endpos = startpos + velocity:GetNormalized() * 30,
                                                filter = createfakeragdoll
                                            })

                                            if trace.Hit and trace.HitNormal.z < 0.7 then

                                                local typeofdamage = ent.Nickpills_pillarchase_agatha_Damage_telekinesis_pushhitwall
                                                
                                                if not createfakeragdoll.GentoiHitWall then
                                                    ent:SetNW2Bool("InSwing_agatha_nokillanim", true)
                                                    Gentoi_dynamic_attacking({
                                                        ply = ply,
                                                        target = nearest,
                                                        DamageNumb = typeofdamage,
                                                        damagetype = DMG_BLAST,
                                                        CustomDamageSound = nil,
                                                        damagesound = true,
                                                        ShouldBlood = true,
                                                        flingremoveal = true,
                                                        ShouldBloodEffect = true
                                                    })
                                                    ent:SetNW2Bool("InSwing_agatha_nokillanim", false)
                                                    createfakeragdoll.GentoiHitWall = true
                                                    break
                                                end


                                            end
                                        end
                                    end
                                end
                            end

                            if not createfakeragdoll.GentoiHasBeenFlung then
                                createfakeragdoll.GentoiHasBeenFlung = true

                                for i = 0, createfakeragdoll:GetPhysicsObjectCount() - 1 do
                                    local physobj = createfakeragdoll:GetPhysicsObjectNum(i)

                                    if IsValid(physobj) then
                                        physobj:EnableMotion(true)
                                        physobj:Wake()
                                        physobj:SetVelocity(direction*900 + Vector(0,0,250))
                                    end
                                end
                            end
                        end
                    })


                end)

                local fadeIn = "OM_GestureFadeIn1_" .. layeredAnim.. " " .. ent:EntIndex()
                local fadeOut = "OM_GestureFadeOut1_" .. layeredAnim.. " " .. ent:EntIndex()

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
                            ent:SetNW2Bool("InSwing_agatha", false)
                            ent:SetNW2Bool("closestent_agatha_pillarchase_telecinesis", false)
                        end
                    end)
                end)

                return
            end
        end

        if button == 108 then
            if ply:GetNWFloat("DisablePlayerMovement_duringjumpscare_pcr") >= CurTime() then return end
            if ent:GetNW2Float("startupanimation_ability_agatha") >= CurTime() then return end

            if ent:GetNW2Float("TagYourItDuration_Agatha") >= CurTime() then return end
            if ent.TagYourItDuration_Agatha then return end
            if not ent.Nickpills_pillarchase_agatha_telekinesis_canpull then return end
            

            if ent:GetNW2Bool("closestent_agatha_pillarchase_telecinesis") then 


                if ent:GetNW2Bool("InSwing_agatha") then return end

                ent:SetNW2Bool("InSwing_agatha", true)
                ent:SetNW2Bool("InSwing_agatha_nokillanim", true)

                local puppet = ent:GetPuppet()
                local chosen = ACT_RANGE_ATTACK1_LOW
                local layeredAnim = puppet:AddGesture(chosen, false)

                local current = 0
                local playbackRate = 1
                local fadeInTime = 0.25
                local fadeOutTime = 0.35

                Gentoi_AdvancedPillSound(
                    {
                        stringe = "pillarchaserecode/agatha/agathaPULL.wav",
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

                timer.Simple(0.5,function() if !IsValid(ent) then return end
                    local nearest = ent:GetNW2Entity("ChosenEntity_agatha_pillarchase")
                    if !IsValid(nearest) then return end
                    if nearest:GetNW2Float("AgathaRing_HasTelicinesus") <= CurTime() then return end

                    local typeofdamage = ent.Nickpills_pillarchase_agatha_Damage_telekinesis_pull
                    
                    Gentoi_dynamic_attacking({
                        ply = ply,
                        target = nearest,
                        DamageNumb = typeofdamage,
                        damagetype = DMG_BLAST,
                        CustomDamageSound = nil,
                        damagesound = true,
                        ShouldBlood = true,
                        flingremoveal = true,
                        ShouldBloodEffect = true
                    })

                    ent:SetNW2Bool("InSwing_agatha_nokillanim", false)
                        
                    nearest:SetNW2Float("AgathaRing_HasTelicinesus", 0)

                    local direction = (ply:GetPos()-nearest:GetPos()):GetNormalized()

                    local last = CurTime()+1.5
                    local plyvelocity = nearest:GetVelocity()
                    local enemyragdoll = CreateRagdolLCharacter_pills_gent({
                        target = nearest,
                        host = nearest,

                        shouldremove = function(createfakeragdoll)
                            if not IsValid(createfakeragdoll) then return true end
                            if not IsValid(nearest) then return true end

                            if last <= CurTime() then return true end
                            return false
                        end,

                        shoulddocustomfunction = function(createfakeragdoll)
                            if not IsValid(createfakeragdoll) then return end
                            if not IsValid(ent) then return end
                            if not IsValid(ent:GetPuppet()) then return end

                            local puppet = ent:GetPuppet()

                            if not createfakeragdoll.GentoiHasBeenFlung then
                                createfakeragdoll.GentoiHasBeenFlung = true

                                for i = 0, createfakeragdoll:GetPhysicsObjectCount() - 1 do
                                    local physobj = createfakeragdoll:GetPhysicsObjectNum(i)

                                    if IsValid(physobj) then
                                        physobj:EnableMotion(true)
                                        physobj:Wake()
                                        physobj:SetVelocity(direction*900 + Vector(0,0,250))
                                    end
                                end
                            end
                        end
                    })
                end)

                local fadeIn = "OM_GestureFadeIn2_" .. layeredAnim.. " " .. ent:EntIndex()
                local fadeOut = "OM_GestureFadeOut2_" .. layeredAnim.. " " .. ent:EntIndex()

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
                            ent:SetNW2Bool("InSwing_agatha", false)
                            ent:SetNW2Bool("closestent_agatha_pillarchase_telecinesis", false)
                        end
                    end)
                end)

                return
            end


            local nearest
            local attackPos = ent:GetPuppet():GetPos() + ent:GetPuppet():GetUp()*40 + ent:GetPuppet():GetForward()*20

            for _, ent2 in pairs(ents.FindInSphere(attackPos, 150 )) do
                if (ent2:IsPlayer() or ent2:IsNextBot() or ent2:IsNPC()) and ent2:Health() >= 0.1 then
                    if ent2 == ply then continue end
                    if ent2:IsPlayer() and ent2:Team() == TEAM_SPECTATOR then continue end
                    if bit.band(ent2:GetFlags(), FL_NOTARGET) ~= 0 then continue end

                    if not ConsideredAsEnemy_basepills(ply, ent, ent2) then continue end

                    if IsValid(ent2) then
                        nearest = true
                    end
                end
            end

            if ent:GetNW2Bool("PeekABoo_bool") and nearest then
                ent:SetNW2Bool("PeekABoo_bool", false)
                return
            end
        end


        if button == ply:GetInfoNum("Nickpills_pillarchase_agatha_keybind_agatha_Telekinesis", KEY_F) then

            if ent:GetNW2Bool("closestent_agatha_pillarchase_telecinesis") then return end
            if IsValid(ent:GetNW2Entity("closestent_agatha_pillarchase")) then
                if not ent.Nickpills_pillarchase_agatha_telekinesis_canpush and not ent.Nickpills_pillarchase_agatha_telekinesis_canpull then
                else
                    ent:SetNW2Entity("ChosenEntity_agatha_pillarchase", ent:GetNW2Entity("closestent_agatha_pillarchase"))
                    ent:SetNW2Bool("closestent_agatha_pillarchase_telecinesis", true)
                    return
                end
            end
        end
            
        if button == ply:GetInfoNum("Nickpills_pillarchase_agatha_keybind_agatha_rage", KEY_F) then

            if ent:GetNW2Bool("closestent_agatha_pillarchase_telecinesis") then return end
            
            if ply:GetNWFloat("DisablePlayerMovement_duringjumpscare_pcr") >= CurTime() then return end
            if ent:GetNW2Float("Agatha_abilities_rage_cd") >= CurTime() then return end
            if ent:GetNW2Bool("Rage_Agatha_bool") then return end

            if ent:GetNW2Float("startupanimation_ability_agatha") >= CurTime() then return end
            if ent.PeekABooDuration_Agatha then return end
            if ent:GetNW2Bool("PeekABoo_bool") then return end

            if ent:GetNW2Float("TagYourItDuration_Agatha") >= CurTime() then return end
            if ent.TagYourItDuration_Agatha then return end

            if not ent.Nickpills_pillarchase_agatha_rage_canuse then return end

            if ent:GetNW2Bool("InSwing_agatha") then return end

            if ent:GetNW2Float("Rage_Agatha_meter") <= ent.Nickpills_pillarchase_agatha_rage_required then return end

            local dur = puppet:SequenceDuration(puppet:LookupSequence("Rage"))
            ent:SetNW2Float("startupanimation_ability_agatha", CurTime() + dur * (1 / 0.8))
            
            ent:PillAnim("Rage", 0.8)

            timer.Simple(1.45,function()
                if !IsValid(ent) then return end
                ent:SetNW2Bool("Rage_Agatha_bool", true)
            end)

            Gentoi_AdvancedPillSound(
                {
                    stringe = "pillarchaserecode/agatha/agathaRAGEstart.wav",
                    pitchPercent = 100,
                    volume = 2,
                    soundLevel = 87
                },
                ent
            )
        end
        if button == ply:GetInfoNum("Nickpills_pillarchase_agatha_keybind_agatha_tagyourit", 108) then
            if not ent.Nickpills_pillarchase_agatha_TagYourIt_canuse then return end

            if ply:GetNWFloat("DisablePlayerMovement_duringjumpscare_pcr") >= CurTime() then return end
            if ent:GetNW2Float("Agatha_abilities_tagyourit_cd") >= CurTime() then return end
            if ent:GetNW2Float("startupanimation_ability_agatha") >= CurTime() then return end
            if ent.PeekABooDuration_Agatha then return end
            if ent:GetNW2Bool("PeekABoo_bool") then return end

            if ent:GetNW2Float("TagYourItDuration_Agatha") >= CurTime() then return end
            if ent.TagYourItDuration_Agatha then return end

            if ent:GetNW2Bool("closestent_agatha_pillarchase_telecinesis") then return end
            if ent:GetNW2Bool("InSwing_agatha") then return end

            local dur = puppet:SequenceDuration(puppet:LookupSequence("TagYourIt_start"))
            ent:SetNW2Float("startupanimation_ability_agatha", CurTime() + dur)
            ent:SetNW2Float("tagyouritchargeup_agatha", CurTime() + dur)
            
            ent:PillAnim("TagYourIt_start")

            timer.Simple(dur-0.1, function()
                if !IsValid(ent) then return end

                ent:SetNW2Float("TagYourItDuration_Agatha", CurTime()+ent.Nickpills_pillarchase_agatha_TagYourIt_duration)

            end)

            Gentoi_AdvancedPillSound(
                {
                    stringe = "pillarchaserecode/agatha/agathaDASHSTART.wav",
                    pitchPercent = 100,
                    volume = 1,
                    soundLevel = 87
                },
                ent
            )

            Gentoi_AdvancedPillSound(
                {
                    stringe = "pillarchaserecode/agatha/agatharush"..math.random(1,2)..".wav",
                    pitchPercent = pitch,
                    volume = 1,
                    soundLevel = 87
                },
                ent
            )
        end

        if button == ply:GetInfoNum("Nickpills_pillarchase_agatha_keybind_agatha_foundyou", KEY_R) then
            if not ent.Nickpills_pillarchase_agatha_PeekABoo_canuse then return end
            if ent:GetNW2Float("Agatha_abilities_foundyou_cd") >= CurTime() then return end

            if ply:GetNWFloat("DisablePlayerMovement_duringjumpscare_pcr") >= CurTime() then return end
            if ent:GetNW2Float("startupanimation_ability_agatha") >= CurTime() then return end

            if ent:GetNW2Float("TagYourItDuration_Agatha") >= CurTime() then return end
            if ent.TagYourItDuration_Agatha then return end
            
            if ent:GetNW2Bool("closestent_agatha_pillarchase_telecinesis") then return end

            if ent:GetNW2Bool("InSwing_agatha") then return end

            if not ent:GetNW2Bool("PeekABoo_bool") then

                ent:SetNW2Bool("PeekABoo_bool", true)
                local dur = puppet:SequenceDuration(puppet:LookupSequence("PeekABooStart"))
                ent:SetNW2Float("startupanimation_ability_agatha", CurTime() + dur)
                
                ent:PillAnim("PeekABooStart")

                timer.Simple(dur-0.2, function()
                    if !IsValid(ent) then return end

                    local puppet = ent:GetPuppet()
                    puppet:SetColor(Color(255,255,255,0))
                    puppet:SetRenderMode(RENDERMODE_TRANSCOLOR)

                    ent:SetNW2Float("PeekABooDuration_Agatha", CurTime()+ent.Nickpills_pillarchase_agatha_PeekABoo_duration)
                
                    local effectdata = EffectData()
                    effectdata:SetOrigin(ply:GetPos()+Vector(0,0,30))
                    util.Effect("agatha_effects_pcr_poof", effectdata)
                end)

                if ply:IsOnGround() then
                    ply:SetVelocity(Vector(0,0,0))
                    ply:SetLocalVelocity(Vector(0,0,0))
                end

                Gentoi_AdvancedPillSound(
                    {
                        stringe = "pillarchaserecode/agatha/agathaTPin.wav",
                        pitchPercent = 100,
                        volume = 1,
                        soundLevel = 87
                    },
                    ent
                )
                timer.Simple(1,function()
                    if !IsValid(ent) then return end

                    Gentoi_AdvancedPillSound(
                        {
                            stringe = "pillarchaserecode/agatha/Crystal Ambience G (SFX).wav",
                            pitchPercent = 100,
                            volume = 1,
                            soundLevel = 87
                        },
                        ent
                    )
                end)

                Gentoi_AdvancedPillSound(
                    {
                        stringe = "pillarchaserecode/agatha/agathatp"..math.random(1,3)..".wav",
                        pitchPercent = pitch,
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
            if ent:GetNW2Bool("closestent_agatha_pillarchase_telecinesis") then return end
            if ply:GetNWFloat("DisablePlayerMovement_duringjumpscare_pcr") >= CurTime() then return end
            if ent:GetNW2Float("startupanimation_ability_agatha") >= CurTime() then return end
            if ent.PeekABooDuration_Agatha then return end
            if ent:GetNW2Bool("PeekABoo_bool") then return end

            if ent:GetNW2Float("TagYourItDuration_Agatha") >= CurTime() then return end
            if ent.TagYourItDuration_Agatha then return end

            if ent:GetNW2Bool("InSwing_agatha") then return end
            if ent.InSwing_agatha_bool then return end

            local puppet = ent:GetPuppet()
            local chosen = math.random(1,2) == 1 and ACT_RANGE_ATTACK1 or ACT_RANGE_ATTACK2
            local layeredAnim = puppet:AddGesture(chosen, false)

            local current = 0
            local playbackRate = 1
            local fadeInTime = 0.25
            local fadeOutTime = 0.35

            local pitch = 100

            if ent:GetNW2Bool("Rage_Agatha_bool") then 
                playbackRate = 2.1
                fadeOutTime = 0.1
                fadeInTime = 0.1
                pitch = 115
            end

            timer.Simple(0.35 * (1/playbackRate), function()
                if !IsValid(ent) then return end

                local nearest = ent:GetNW2Entity("InSwing_agatha_entity")

                if IsValid(nearest) then
                    if SERVER and ply:IsPlayer() then
                        net.Start("ShakeCamera_gentoim1")
                        net.Send(ply)
                    end
                    local typeofdamage = ent.Nickpills_pillarchase_agatha_Damage_m1_normal
                    if ent:GetNW2Bool("Rage_Agatha_bool") then 
                        typeofdamage = ent.Nickpills_pillarchase_agatha_Damage_m1_rage
                    end--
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

                    --nearest:SetNW2Float("AgathaRing_HasTelicinesus", CurTime()+10)
                else
                    local nearest = false
                    local attackPos = ent:LocalToWorld(Vector(0, 0, 50)) + ent:GetPuppet():GetForward()*20

                    for _, ent2 in pairs(ents.FindInSphere(attackPos, 500 )) do
                        if (ent2:IsPlayer() or ent2:IsNextBot() or ent2:IsNPC()) and ent2:Health() >= 0.1 then
                            if ent2 == ply then continue end
                            if ent2:IsPlayer() and ent2:Team() == TEAM_SPECTATOR then continue end
                            if bit.band(ent2:GetFlags(), FL_NOTARGET) ~= 0 then continue end

                            if not ConsideredAsEnemy_basepills(ply, ent, ent2) then continue end

                            if IsValid(ent2) then
                                nearest = true
                                break
                            end
                        end
                    end

                    if nearest and not ent:GetNW2Bool("Rage_Agatha_bool") then
                        ent:SetNW2Float("Rage_Agatha_meter", math.Clamp(ent:GetNW2Float("Rage_Agatha_meter")+ent.Nickpills_pillarchase_agatha_rage_m1Gain, 0, ent.Nickpills_pillarchase_agatha_rage_max) )
                    end
                end
            end)


            Gentoi_AdvancedPillSound(
                {
                    stringe = "pillarchaserecode/agatha/agatham1v"..math.random(1,2)..".wav",
                    pitchPercent = pitch,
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