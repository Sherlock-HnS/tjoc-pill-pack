AddCSLuaFile()

--
gentoi_keybindfunctions_initialize({
    ["Name"] = "mxminigame",
    ["PlayerButtonDown"] = function(ply, button)
        --print(button)
    end
    --["PlayerButtonUp"] = functions.PlayerButtonUp
})

if SERVER then
    util.AddNetworkString("mx_bodycolor_editor_closed")
    util.AddNetworkString("mx_modify_entity")

    net.Receive("mx_bodycolor_editor_closed", function(_, ply)
        local ent = net.ReadEntity()
        local Float = net.ReadFloat()
        local Vector = net.ReadVector()

        if !IsValid(ply) or !IsValid(ent) then return end
        if ent:GetModel() ~= "models/nick/pillarchaserecode/mx.mdl" then return end

        ent:SetNW2Float("mx_bodygroupcolor_"..Float.. "R", Vector.x )
        ent:SetNW2Float("mx_bodygroupcolor_"..Float.. "G", Vector.y )
        ent:SetNW2Float("mx_bodygroupcolor_"..Float.. "B", Vector.z )
    end)


    local mx_colors = {
        [0] = {0.698, 0.698, 0.698},       -- skin
        [1] = {0, 0, 0}, -- Skin
        [2] = {0, 0, 0}, -- Teeth
        [3] = {0.322, 0, 0.004}, -- Cast
        [4] = {1, 1, 1},             -- Eyes
        [5] = {0.043, 0.043, 0.043},       -- Wig
        [6] = {1, 1, 1},             -- Eyes
    }

    local mx_colorsAlt = {
        [0] = {0.698, 0.698, 0.698},       -- skin
        [1] = {0, 0, 0}, -- Skin
        [2] = {0, 0, 0}, -- Teeth
        [3] = {0.322, 0, 0.004}, -- Cast
        [4] = {1, 1, 1},             -- Eyes
        [5] = {0.043, 0.043, 0.043},       -- Wig
        [6] = {1, 1, 1},             -- Eyes
    }

    hook.Add("OnEntityCreated", "mx_bodycolor_check_spawn", function(ent)
        if !IsValid(ent) then return end

        timer.Simple(0, function()
            if !IsValid(ent) then return end
            if ent:GetModel() ~= "models/nick/pillarchaserecode/mx.mdl" then return end

            for i, v in pairs(mx_colors) do
                ent:SetNW2Float("mx_bodygroupcolor_" .. i .. "R", v[1])
                ent:SetNW2Float("mx_bodygroupcolor_" .. i .. "G", v[2])
                ent:SetNW2Float("mx_bodygroupcolor_" .. i .. "B", v[3])
            end
        end)
    end)

else
    resource.AddFile("resource/fonts/supermario256.ttf")

    surface.CreateFont("SuperMario256_font_small", {
        font = "Super Mario 256",
        size = 60 * 0.5,
        weight = 700,
        antialias = true
    })

    surface.CreateFont("SuperMario256_font_big", {
        font = "Super Mario 256",
        size = 60 * 0.75,
        weight = 700,
        antialias = true
    })


    -- GoliathanLeap_hudpaint
    --[[


                            if ent:GetNW2Float("GoliathanLeap_minigamehold_keyduration") <= CurTime() then
                                ent:SetNW2Float("GoliathanLeap_minigamehold_keyduration", CurTime() + 2)
                                ent:SetNW2Float("GoliathanLeap_minigamehold_key", keys[math.random(1,4)])
                            end
    ]]
    hook.Add("HUDPaint", "MX_minigame_hud", function()
        local ply = LocalPlayer()
        local ent2 = ply:GetNW2Entity("Current_GoliathanLeap_grabedtargeted")
        if IsValid(ent2) then
            local screenW, screenH = ScrW(), ScrH()

            local buttonSize = 80
            local spacing = 15

            local totalWidth = (buttonSize * 4) + (spacing * 3)
            local startX = (screenW - totalWidth) / 2
            local startY = (screenH - buttonSize) / 2 + screenH * 0.15

            local buttons = {
                {"A", Color(255, 0, 0)},
                {"W", Color(255, 220, 0)},
                {"S", Color(0, 120, 255)},
                {"D", Color(0, 220, 0)}
            }

            local keys = {
                [IN_MOVELEFT] = "A",
                [IN_FORWARD] = "W",
                [IN_BACK] = 'S',
                [IN_MOVERIGHT] = "D"
            }

            local barWidth = totalWidth * 1.5
            local barHeight = 85
            local barX = startX - totalWidth * 0.25
            local barY = startY + barHeight + buttonSize * 0.135

            local factor = ent2:GetNW2Float("GoliathanLeap_grabplayer_strugglebar")/100

            draw.RoundedBox(6, barX-barWidth*0.015, barY-barHeight*0.025, barWidth+barWidth*0.015*2, barHeight+barHeight*0.025*2, Color(255, 0, 0, 253))
            draw.RoundedBox(6, barX, barY, barWidth, barHeight, Color(0, 0, 0, 253))
            draw.RoundedBox(6, barX + barWidth * 0.5 * Lerp(factor, 0, 1), barY, barWidth* Lerp(factor, 1, 0), barHeight, Color(85, 9, 9))

            draw.SimpleText(
                "Strggle",
                "SuperMario256_font_big",
                barX + barWidth * 0.5,
                barY + barHeight * 0.5,
                color,
                TEXT_ALIGN_CENTER,
                TEXT_ALIGN_CENTER
            )

            for i, data in ipairs(buttons) do
                local x = startX + (i - 1) * (buttonSize + spacing)
                local color = data[2]

                if keys[ent2:GetNW2Float("GoliathanLeap_minigamehold_key")] == data[1] then
                    local durationleft = math.Clamp((ent2:GetNW2Float("GoliathanLeap_minigamehold_keyduration")-CurTime())/1, 0, 2)
                    local size = buttonSize*durationleft
                    local thickness = buttonSize*0.12

                    local offset = (buttonSize-size)/2

                    draw.RoundedBox((size / 2), x+offset, startY+offset, size, size, Color(color.r*0.75,color.g*0.75,color.b*0.75,255))

                    draw.RoundedBox((size / 2), x+offset+thickness, startY+offset+thickness, size-thickness*2, size-thickness*2, Color(0,0,0,255))
                end

                draw.RoundedBox(buttonSize / 2, x, startY, buttonSize, buttonSize, color)
                draw.RoundedBox(buttonSize / 2, x + 4, startY + 4, buttonSize - 8, buttonSize - 8, Color(0, 0, 0, 253))


                draw.SimpleText(
                    data[1],
                    "SuperMario256_font_small",
                    x + buttonSize / 2,
                    startY + buttonSize / 2,
                    color,
                    TEXT_ALIGN_CENTER,
                    TEXT_ALIGN_CENTER
                )
            end
        end
    end)

    local mx_bodycolor_preferences = {}

    if file.Exists("nickpills/mx_bodycolor_preferences3.json", "DATA") then
        mx_bodycolor_preferences = util.JSONToTable(file.Read("nickpills/mx_bodycolor_preferences3.json", "DATA")) or {}
    end

    local mxdrawfunction = function(self, ent)
        local frame = vgui.Create("DFrame")
        frame:SetTitle("")
        frame:SetSize(760, 760)
        frame:Center()
        frame:MakePopup()
        frame:SetSizable(true)

        frame.Paint = function(self, w, h)
            draw.RoundedBox(8, 0, 0, w, h, Color(28, 30, 36))
            draw.RoundedBoxEx(8, 0, 0, w, 40, Color(42, 45, 54), true, true, false, false)

            draw.SimpleText("MX  /  BODY COLOR EDITOR", "DermaDefaultBold", 16, 20, Color(240, 240, 245), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        ent.CurrentlyBeingEdited_pc2_mx = true

        local haloHook = "mxBodycolorEditorHalo_" .. ent:EntIndex()

        hook.Add("PreDrawHalos", haloHook, function()
            if not IsValid(frame) or not IsValid(ent) then
                hook.Remove("PreDrawHalos", haloHook)
            
                if IsValid(ent) then ent.CurrentlyBeingEdited_pc2_mx = false end
                return
            end

            local pulse = (math.sin(CurTime() * 3) + 1) / 2

            halo.Add( {ent}, Color( 100 + pulse * 100, 80 + pulse * 80, 255, 255 ), 2 + pulse * 4, 2 + pulse * 4, 2, true, false )
        end)

        frame.OnClose = function(self)
            if !IsValid(ent) then return end
            hook.Remove("PreDrawHalos", haloHook)
            for i = 0, ent:GetNumBodyGroups() - 1 do
                local vector3 = ent["mx_bodygroupcolor_" .. i]

                if vector3 then
                    net.Start("mx_bodycolor_editor_closed")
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

            ent.CurrentlyBeingEdited_pc2_mx = false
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

            for name in pairs(mx_bodycolor_preferences) do
                preferenceList:AddChoice(name)
            end

            if selectedName and mx_bodycolor_preferences[selectedName] then
                preferenceList:SetValue(selectedName)
            end
        end

        local function SavePresetFile()
            file.Write("nickpills/mx_bodycolor_preferences3.json", util.TableToJSON(mx_bodycolor_preferences, true))
        end

        local function GetCurrentColors()
            local colors = {}

            for i = 0, ent:GetNumBodyGroups() - 1 do
                local color = ent["mx_bodygroupcolor_" .. i] or {1, 1, 1}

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

            local bodygroupcolor = ent["mx_bodygroupcolor_" .. bodygroupID] or {1, 1, 1}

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

                ent["mx_bodygroupcolor_" .. bodygroupID] = { color.r / 255, color.g / 255, color.b / 255 }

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
                    ent["mx_bodygroupcolor_" .. bodygroupID] = { color[1], color[2], color[3] }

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

            if mx_bodycolor_preferences[name] then
                Derma_Query(
                    "A preset with this name already exists. Overwrite it?",
                    "Overwrite Preset",
                    "Overwrite",
                    function()
                        if not IsValid(ent) then return end

                        mx_bodycolor_preferences[name] = GetCurrentColors()
                        SavePresetFile()
                        RefreshPresetList(name)
                        preferenceName:SetText("")
                    end,
                    "Cancel"
                )

                return
            end

            mx_bodycolor_preferences[name] = GetCurrentColors()

            SavePresetFile()
            RefreshPresetList(name)
            preferenceName:SetText("")
        end

        saveButton.DoClick = function()
            if not IsValid(ent) then return end

            local name = preferenceList:GetValue()

            if not mx_bodycolor_preferences[name] then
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

                    mx_bodycolor_preferences[name] = GetCurrentColors()

                    SavePresetFile()
                    RefreshPresetList(name)
                end,
                "Cancel"
            )
        end

        loadButton.DoClick = function()
            if not IsValid(ent) then return end

            local name = preferenceList:GetValue()
            local colors = mx_bodycolor_preferences[name]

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

            if not mx_bodycolor_preferences[name] then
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
                    if not mx_bodycolor_preferences[name] then return end

                    mx_bodycolor_preferences[name] = nil

                    SavePresetFile()
                    RefreshPresetList()
                end,
                "Cancel"
            )
        end

        resetColorsButton.DoClick = function()
            if not IsValid(ent) then return end

            local colors = {
                [0] = {0.698, 0.698, 0.698},       -- skin
                [1] = {0, 0, 0}, -- Skin
                [2] = {0, 0, 0}, -- Teeth
                [3] = {0.322, 0, 0.004},             -- Eyes
                [4] = {1, 1, 1},             -- Eyes
                [5] = {0.043, 0.043, 0.043},       -- Wig
                [6] = {1, 1, 1},             -- Eyes
            }

            Derma_Query(
                "Restore the original mx bodygroup colors?",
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


    net.Receive("mx_modify_entity", function()
        local ply = LocalPlayer()
        local ent = net.ReadEntity()

        if !IsValid(ply) then return end
        if !IsValid(ent) then return end

        mxdrawfunction(ent, ent)
    end)


    properties.Add("ragdoll_custom_property_mx", {
        MenuLabel = "Edit Bodycolor",
        Order = 1000,
        MenuIcon = "icon16/color_wheel.png",

        Filter = function(self, ent, ply)
            if not IsValid(ent) then return false end
            if ent:GetModel() ~= "models/nick/pillarchaserecode/mx.mdl" then return false end

            return true
        end,

        Action = function(self, ent)
            mxdrawfunction(self, ent)
        end,

        Receive = function(self, length, ply)
        end
    })

    hook.Add("PostDrawTranslucentRenderables", "mx_colorcode_pillarchase2recode", function()
        for _, ent in pairs(ents.FindByModel("models/nick/pillarchaserecode/mx.mdl")) do
            if not IsValid(ent) then continue end
            if ent:GetNoDraw() then continue end

            if not ent.CurrentlyBeingEdited_pc2_mx then
                for i = 0, 6 do
                    ent["mx_bodygroupcolor_" .. i] = {
                        ent:GetNW2Float("mx_bodygroupcolor_" .. i .. "R"),
                        ent:GetNW2Float("mx_bodygroupcolor_" .. i .. "G"),
                        ent:GetNW2Float("mx_bodygroupcolor_" .. i .. "B")
                    }
                end
            else
                ent.mx_bodygroupcolor_0 = ent.mx_bodygroupcolor_0 or mx_colors[0]
                ent.mx_bodygroupcolor_1 = ent.mx_bodygroupcolor_1 or mx_colors[1]
                ent.mx_bodygroupcolor_2 = ent.mx_bodygroupcolor_2 or mx_colors[2]
                ent.mx_bodygroupcolor_3 = ent.mx_bodygroupcolor_3 or mx_colors[3]
                ent.mx_bodygroupcolor_4 = ent.mx_bodygroupcolor_4 or mx_colors[4]
                ent.mx_bodygroupcolor_5 = ent.mx_bodygroupcolor_5 or mx_colors[5]
                ent.mx_bodygroupcolor_6 = ent.mx_bodygroupcolor_6 or mx_colors[5]
            end

            local bodygroups = {}

            for i = 0, 6 do
                bodygroups[i] = ent:GetBodygroup(i)
            end
            
            render.SetBlend(ent:GetColor().a / 255)

            -- skin
            render.SetColorModulation(unpack(ent.mx_bodygroupcolor_0))
            ent:DrawModel()
            ent:SetBodygroup(0, 1)

            -- hair
            render.SetColorModulation(unpack(ent.mx_bodygroupcolor_1))
            ent:DrawModel()
            ent:SetBodygroup(1, 1)

            -- boots
            render.SetColorModulation(unpack(ent.mx_bodygroupcolor_2))
            ent:DrawModel()
            ent:SetBodygroup(2, 1)

            -- clothing
            render.SetColorModulation(unpack(ent.mx_bodygroupcolor_3))
            ent:DrawModel()
            ent:SetBodygroup(3, 1)

            -- Teeth
            render.SetColorModulation(unpack(ent.mx_bodygroupcolor_4))
            ent:DrawModel()
            ent:SetBodygroup(4, 1)

            -- Shirt
            render.SetColorModulation(unpack(ent.mx_bodygroupcolor_5))
            ent:DrawModel()
            ent:SetBodygroup(5, 1)

            render.SetColorModulation(unpack(ent.mx_bodygroupcolor_6))
            ent:DrawModel()
            ent:SetBodygroup(6, 1)

            render.SetColorModulation(1, 1, 1)
            render.SetBlend(1)

            for i = 0, 6 do
                ent:SetBodygroup(i, bodygroups[i])
            end
        end
    end)


    local duration = 7
    local startTime = CurTime()
    local fadeduration = 1.4

    local previewModel = ClientsideModel("models/nick/pillarchaserecode/MX/brickwall.mdl", RENDERGROUP_TRANSLUCENT)
    if IsValid(previewModel) then
        previewModel:SetNoDraw(true)
        previewModel:SetRenderMode(RENDERMODE_TRANSCOLOR)
    end

    hook.Add("PostDrawTranslucentRenderables", "MXRing_pcr_nick", function()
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
        if ent:GetNW2Bool("mx_pcr_bool") then else return end

        local pos = ent:LocalToWorld(Vector(0, 0, 50)) + ent:GetPuppet():GetUp()*20
        local tr = util.TraceLine({
            start = ply:GetShootPos(),
            endpos = ply:GetShootPos() + ply:GetAimVector() * 10000,
            filter = ply
        })
        if drgbase then
            tr = ent:GetEyeTrace()
        end

        pos = tr.HitPos

        ent.BuildWall_bool_aura_lerp = ent.BuildWall_bool_aura_lerp and Lerp(FrameTime()*9, ent.BuildWall_bool_aura_lerp, ent:GetNW2Bool("CrumblingRoute_modde_brutum") and 1 or 0) or 0
        if ent.BuildWall_bool_aura_lerp <= 0.02 then return end
        if not IsValid(previewModel) then return end

        local alpha = 175 * ent.BuildWall_bool_aura_lerp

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


local preservedmats = {
    ["ChargingDemise"] = Material("icons/pillarchase/Charging Demise.png"),
    ["GoliathanLeap"] = Material("icons/pillarchase/Goliathan Leap.png"),
    ["CrumblingRoute"] = Material("icons/pillarchase/Crumbling Route.png"),
}

pk_pills.register('pill_pillarchaserecode_mx', {

    printName='MX',
    pc2_recode_pill = true,
    model="models/nick/pillarchaserecode/MX.mdl",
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
            DemiseStart = "DemiseStart",
            DemiseHitWall = "DemiseHitWall",
            DemiseEnd = "DemiseEnd",
            GoliathanLeap_start = "GoliathanLeap_start",
            GoliathanLeap_Lanch = "GoliathanLeap_Lanch",
            GoliathanLeap_End = "GoliathanLeap_End",
            WallUp = "WallUp",
            Dropped="Dropped",
        },
        animrates={
            walk= function(ent)
                if ent:GetNW2Bool("Demise_modde_brutum") then return GetConVar("Nickpills_pillarchase_walkframes"):GetBool() and ent:GetPillUser():GetVelocity():Length()/900 or 1 end
                return GetConVar("Nickpills_pillarchase_walkframes"):GetBool() and ent:GetPillUser():GetVelocity():Length()/75*2 or 2
            end,
            run= function(ent)
                if ent:GetNW2Bool("Demise_modde_brutum") then return GetConVar("Nickpills_pillarchase_walkframes"):GetBool() and ent:GetPillUser():GetVelocity():Length()/900 or 1 end
                return GetConVar("Nickpills_pillarchase_walkframes"):GetBool() and ent:GetPillUser():GetVelocity():Length()/470*1.5 or 1.5
            end,
        },
        ShouldMoveRotate_lerpspeed={
            GoliathanLeap_start = 10,
            idle= function(ent) 
                if ent:GetNW2Bool("CrumblingRoute_modde_brutum") then return 9 end
                if ent:GetNW2Bool("Demise_modde_brutum") then return 5 * ent.Nickpills_pillarchase_mx_yawrate_multiplyer end
                return 7
            end,
            run= function(ent)
                if ent:GetNW2Bool("CrumblingRoute_modde_brutum") then return 9 end
                if ent:GetNW2Bool("Demise_modde_brutum") then return 5 * ent.Nickpills_pillarchase_mx_yawrate_multiplyer end
                return 7
            end,
            walk= function(ent)
                if ent:GetNW2Bool("CrumblingRoute_modde_brutum") then return 9 end
                if ent:GetNW2Bool("Demise_modde_brutum") then return 5 * ent.Nickpills_pillarchase_mx_yawrate_multiplyer end
                return 7
            end,
        },
        ShouldMoveRotate={
            DemiseStart = "shiftlock",
            GoliathanLeap_start = "shiftlock",
            GoliathanLeap_Lanch= function(ent) 
                if ent:GetPillUser():IsOnGround() then
                    return 'notanything'
                else
                    return 'notshftlock'
                end
            end,
            GoliathanLeap_End= function(ent) 
                if ent:GetPillUser():IsOnGround() then
                    return 'notanything'
                else
                    return 'notshftlock'
                end
            end,
            idle= function(ent) 
                if ent:GetNW2Bool("Demise_modde_brutum") then return "shiftlock" end
                if ent:GetNW2Bool("CrumblingRoute_modde_brutum") then return "shiftlock" end
                if ent:GetPillUser():IsOnGround() then
                    return 'notanything'
                else
                    return 'notshftlock'
                end
            end,
            run= function(ent)
                if ent:GetNW2Bool("Demise_modde_brutum") then return "shiftlock" end
                if ent:GetNW2Bool("CrumblingRoute_modde_brutum") then return "shiftlock" end
                return 'notshftlock'
            end,
            walk= function(ent)
                if ent:GetNW2Bool("Demise_modde_brutum") then return "shiftlock" end
                if ent:GetNW2Bool("CrumblingRoute_modde_brutum") then return "shiftlock" end
                return 'notshftlock'
            end,
        },

        ShouldAlternate={
            run= function(ent)
                if ent:GetNW2Bool("GoliathanLeap_Lanch") then return "GoliathanLeap_Idle" end
                if ent:GetNW2Bool("Demise_modde_brutum") then return "DemiseLoop" end
            end,
            walk= function(ent)
                if ent:GetNW2Bool("GoliathanLeap_Lanch") then return "GoliathanLeap_Idle" end
                if ent:GetNW2Bool("Demise_modde_brutum") then return "DemiseLoop" end
            end,
            idle= function(ent)
                if ent:GetNW2Bool("GoliathanLeap_Lanch") then return "GoliathanLeap_Idle" end
                if ent:GetNW2Bool("Demise_modde_brutum") then return "DemiseLoop" end
            end,
        },
    },

    gentoi_basepill_camtable = function(ply,ent)
        local basetable =  {
            startoffset = Vector(30,0,0),  -- left-up, front-back, up-down
            dist=110,
            fov = ply:GetInfoNum("gentoipills_basefov", 80),
            id = 0,
            transition = 2,
            bonecenter = "Head",
            cameraentity = ent:GetPuppet()
        }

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
                return preservedmats["ChargingDemise"]
            end,
            keybind = function(uselessvar,ply,ent)
                local input2 = ply:GetInfoNum("Nickpills_pillarchase_mx_keybind_charge", 108)
                local name = input.GetKeyName(input2)
                return string.upper(name)
            end,
            cooldown = function(uselessvar,ply,ent)
                return ent:GetNW2Float("mx_ChargingDemise_cd")
            end,
            maximumcooldown = function(uselessvar,ply,ent)
                return ent:GetNWFloat("mx_ChargingDemise_cd_duration")
            end,
            InUse = function(ply,ent)
                return ent:GetNW2Bool("Demise_modde_brutum")
            end,
            Name = "Charging Demise",
            survivor = false,
            font = "CreditsText",
        },
        [2] = {
            shouldappear = function(e,uselessvar,ply,ent)
                return true
            end,
            icons = function(uselessvar,ply,ent)
                return preservedmats["GoliathanLeap"]
            end,
            keybind = function(uselessvar,ply,ent)
                local input2 = ply:GetInfoNum("Nickpills_pillarchase_mx_keybind_powhop", KEY_SPACE)
                local name = input.GetKeyName(input2)
                return string.upper(name)
            end,
            cooldown = function(uselessvar,ply,ent)
                return ent:GetNW2Float("mx_GoliathanLeap_cd")
            end,
            maximumcooldown = function(uselessvar,ply,ent)
                return ent:GetNWFloat("mx_GoliathanLeap_cd_duration")
            end,
            InUse = function(ply,ent)
                return ent:GetNW2Bool("GoliathanLeap_Lanch")
            end,
            Name = "Goliathan Leap",
        },
        [3] = {
            shouldappear = function(e,uselessvar,ply,ent)
                return true
            end,
            icons = function(uselessvar,ply,ent)
                return preservedmats["CrumblingRoute"]
            end,
            keybind = function(uselessvar,ply,ent)
                local input2 = ply:GetInfoNum("Nickpills_pillarchase_mx_keybind_wall", KEY_F)
                local name = input.GetKeyName(input2)
                return string.upper(name)
            end,
            cooldown = function(uselessvar,ply,ent)
                return ent:GetNW2Float("mx_CrumblingRoute_cd")
            end,
            maximumcooldown = function(uselessvar,ply,ent)
                return ent:GetNWFloat("mx_CrumblingRoute_cd_duration")
            end,
            InUse = function(ply,ent)
                return ent:GetNW2Bool("CrumblingRoute_modde_brutumdeply")
            end,
            Name = "Crumbling Route",
        },
    },

    gentoi_basepill_event = function(ply, ent, event)
        if event == "Step" then
            local sequence = ent:GetPuppet():GetSequence()
            local animName = ent:GetPuppet():GetSequenceName(sequence)

            if ent:GetNW2Bool("Demise_modde_brutum") then
                Gentoi_AdvancedPillSound(
                    {
                        stringe = "pillarchaserecode/mx/chargestep"..math.random(1,2)..".wav",
                        pitchPercent = 100,
                        volume = 2,
                        soundLevel = 90
                    },
                    ent
                )
            end

            Gentoi_AdvancedPillSound(
                {
                    stringe = "pillarchaserecode/mx/step"..math.random(1,2)..".wav",
                    pitchPercent = 100,
                    volume = 2,
                    soundLevel = 90
                },
                ent
            )
        end
    end,


    gentoi_basepill_uifunction_drawfunction=function(ply,ent,puppet)
    end,

    gentoi_basepill_settingsinit = function(ply, ent)
        ent.nick_pc2_settingsapplied_state1 = 1

        if SERVER then
            ent.Nickpills_pillarchase_mx_health_mx = GetConVar("Nickpills_pillarchase_mx_health_mx"):GetFloat()

            -- base stats
            ent.Nickpills_pillarchase_mx_walk_normal = GetConVar("Nickpills_pillarchase_mx_walk_normal"):GetFloat()
            ent.Nickpills_pillarchase_mx_run_normal = GetConVar("Nickpills_pillarchase_mx_run_normal"):GetFloat()
            ent.Nickpills_pillarchase_mx_crawl_normal = GetConVar("Nickpills_pillarchase_mx_crawl_normal"):GetFloat()
            ent.Nickpills_pillarchase_mx_jumppower_normal = GetConVar("Nickpills_pillarchase_mx_jumppower_normal"):GetFloat()

            -- charge demise stats
            ent.Nickpills_pillarchase_mx_walk_Demise = GetConVar("Nickpills_pillarchase_mx_walk_Demise"):GetFloat()
            ent.Nickpills_pillarchase_mx_run_Demise = GetConVar("Nickpills_pillarchase_mx_run_Demise"):GetFloat()
            ent.Nickpills_pillarchase_mx_crawl_Demise = GetConVar("Nickpills_pillarchase_mx_crawl_Demise"):GetFloat()
            ent.Nickpills_pillarchase_mx_jumppower_Demise = GetConVar("Nickpills_pillarchase_mx_jumppower_Demise"):GetFloat()
            
            -- charge demise
            ent.Nickpills_pillarchase_mx_chargedemise_canuse = GetConVar("Nickpills_pillarchase_mx_chargedemise_canuse"):GetBool()
            ent.Nickpills_pillarchase_mx_chargedemise_cancel_cd = GetConVar("Nickpills_pillarchase_mx_chargedemise_cancel_cd"):GetFloat()
            ent.Nickpills_pillarchase_mx_chargedemise_cd = GetConVar("Nickpills_pillarchase_mx_chargedemise_cd"):GetFloat()
            ent.Nickpills_pillarchase_mx_chargedemise_staminadrain_multiplyer = GetConVar("Nickpills_pillarchase_mx_chargedemise_staminadrain_multiplyer"):GetFloat()
            ent.Nickpills_pillarchase_mx_yawrate_multiplyer = GetConVar("Nickpills_pillarchase_mx_yawrate_multiplyer"):GetFloat()

            --Goliathan Leap
            ent.Nickpills_pillarchase_mx_GoliathanLeap_canuse = GetConVar("Nickpills_pillarchase_mx_GoliathanLeap_canuse"):GetBool()
            ent.Nickpills_pillarchase_mx_GoliathanLeap_cangrabplayers = GetConVar("Nickpills_pillarchase_mx_GoliathanLeap_cangrabplayers"):GetBool()
            ent.Nickpills_pillarchase_mx_GoliathanLeap_stunduration = GetConVar("Nickpills_pillarchase_mx_GoliathanLeap_stunduration"):GetFloat()
            ent.Nickpills_pillarchase_mx_GoliathanLeap_cd = GetConVar("Nickpills_pillarchase_mx_GoliathanLeap_cd"):GetFloat()
            ent.Nickpills_pillarchase_mx_GoliathanLeap_horizontal_multiplyer = GetConVar("Nickpills_pillarchase_mx_GoliathanLeap_horizontal_multiplyer"):GetFloat()
            ent.Nickpills_pillarchase_mx_GoliathanLeap_vertical_multiplyer = GetConVar("Nickpills_pillarchase_mx_GoliathanLeap_vertical_multiplyer"):GetFloat()
            ent.Nickpills_pillarchase_mx_GoliathanLeap_minigamegain = GetConVar("Nickpills_pillarchase_mx_GoliathanLeap_minigamegain"):GetFloat()
            ent.Nickpills_pillarchase_mx_GoliathanLeap_minigamelose = GetConVar("Nickpills_pillarchase_mx_GoliathanLeap_minigamelose"):GetFloat()
            ent.Nickpills_pillarchase_mx_GoliathanLeap_m1gain = GetConVar("Nickpills_pillarchase_mx_GoliathanLeap_m1gain"):GetFloat()
            ent.Nickpills_pillarchase_mx_GoliathanLeap_shockwavesize_multiplyer = GetConVar("Nickpills_pillarchase_mx_GoliathanLeap_shockwavesize_multiplyer"):GetFloat()

            --Crumbling Route
            ent.Nickpills_pillarchase_mx_CrumblingRoute_canuse = GetConVar("Nickpills_pillarchase_mx_CrumblingRoute_canuse"):GetBool()
            ent.Nickpills_pillarchase_mx_CrumblingRoute_cd = GetConVar("Nickpills_pillarchase_mx_CrumblingRoute_cd"):GetFloat()
            ent.Nickpills_pillarchase_mx_CrumblingRoute_walllifetime = GetConVar("Nickpills_pillarchase_mx_CrumblingRoute_walllifetime"):GetFloat()

            --Crumbling Route
            ent.Nickpills_pillarchase_mx_Damage_m1_normal = GetConVar("Nickpills_pillarchase_mx_Damage_m1_normal"):GetFloat()
            ent.Nickpills_pillarchase_mx_Damage_m1_withtargt = GetConVar("Nickpills_pillarchase_mx_Damage_m1_withtargt"):GetFloat()
            ent.Nickpills_pillarchase_mx_Damage_chargedemise_slamwall = GetConVar("Nickpills_pillarchase_mx_Damage_chargedemise_slamwall"):GetFloat()
            ent.Nickpills_pillarchase_mx_Damage_chargedemise_slamtargets = GetConVar("Nickpills_pillarchase_mx_Damage_chargedemise_slamtargets"):GetFloat()
            ent.Nickpills_pillarchase_mx_Damage_wall = GetConVar("Nickpills_pillarchase_mx_Damage_wall"):GetFloat()
        end
    end,

    gentoi_basepill_init=function(ply,ent,puppet)
        ent.formTable.gentoi_basepill_settingsinit(ply,ent,puppet)

        if SERVER then
            local health = ent.Nickpills_pillarchase_mx_health_mx or 100
            ply:SetMaxHealth(health)
            ply:SetHealth(health)
            ent:SetNW2Bool("mx_pcr_bool", true)
        end

        if SERVER then
            ply:SetNW2String("gentoi_chasemusic_audio","pillarchaserecode/mx/mxchasemusic.wav")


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

                    Gentoi_AdvancedPillSound(
                        {
                            stringe = "pillarchaserecode/mx/mxkill.wav",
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

                            timer.Simple(duration-1.35, function() if !IsValid(ent) then return end if !IsValid(jumpscare_entity) then return end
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
    
    nick_pcr_basepill_ui_alternativesicons = {
        ["charge"] = {
            ["Active"] = function(e,ply,ent)
                return ent:GetNW2Bool("Demise_modde_brutum")
            end,
            ["Right Click"] = {
                shouldappear = function(e,uselessvar,ply,ent)
                    return true
                end,
                Name = "Cancel",
            }
        },
        ["wallbuildd"] = {
            ["Active"] = function(e,ply,ent)
                return ent:GetNW2Bool("CrumblingRoute_modde_brutum")
            end,
            ["Left Click"] = {
                shouldappear = function(e,uselessvar,ply,ent)
                    return true
                end,
                Name = "Build Wall",
            },
            ["Right Click"] = {
                shouldappear = function(e,uselessvar,ply,ent)
                    return true
                end,
                Name = "Cancel",
            }
        },
        ["DropTarget"] = {
            ["Active"] = function(e,ply,ent)
                return ent:GetNW2Bool("GoliathanLeap_grabplayer")
            end,
            ["Right Click"] = {
                shouldappear = function(e,uselessvar,ply,ent)
                    return true
                end,
                Name = "Drop Target",
            }
        },
    },

    nick_pcr_basepill_ui_activebars = {
        ["charge"] = {
            ["Name"] = "Stamina",
            ["Active"] = function(e,ply,ent)
                return ent:GetNW2Bool("Demise_modde_brutum")
            end,
            ["Factor"] = function(e,ply,ent)
                ent.Demise_duration_brutum_stamina_bar = ent.Demise_duration_brutum_stamina_bar and Lerp(FrameTime()*9, ent.Demise_duration_brutum_stamina_bar, ent:GetNW2Float("Demise_duration_brutum_stamina")/100) or 0
                return ent.Demise_duration_brutum_stamina_bar
            end,
            ["Color"] = Color(255, 25, 25, 255),
        },
        ["strugglebar"] = {
            ["Name"] = "Victom Escape",
            ["Active"] = function(e,ply,ent)
                return ent:GetNW2Bool("GoliathanLeap_grabplayer")
            end,
            ["Factor"] = function(e,ply,ent)
                ent.GoliathanLeap_grabplayer_strugglebar = ent.GoliathanLeap_grabplayer_strugglebar and Lerp(FrameTime()*9, ent.GoliathanLeap_grabplayer_strugglebar, ent:GetNW2Float("GoliathanLeap_grabplayer_strugglebar")/100) or 0
                return ent.GoliathanLeap_grabplayer_strugglebar
            end,
            ["Color"] = Color(255, 25, 25, 255),
        }
    },

    gentoi_basepill_think = function(ply, ent)
        if not ent.nick_pc2_settingsapplied_state1 then return end
        if SERVER then
            if not ent.mx_handleminigame_hook then 
                ent.mx_handleminigame_hook = true
                local name = "mx_handleminigame_hook_" .. ent:EntIndex()

                hook.Add("Think", name, function()
                    if !IsValid(ent) then
                        hook.Remove("Think", name)
                        return
                    end

                    local keys = {
                        [0] = IN_MOVELEFT,
                        [1] = IN_FORWARD,
                        [2] = IN_BACK,
                        [3] = IN_MOVERIGHT
                    }

                    local ent2 = ent:GetNW2Entity("GoliathanLeap_grabedtargeted")
                    if ent:GetNW2Bool("GoliathanLeap_grabplayer") and IsValid(ent2) then
                        -- current key
                        -- GoliathanLeap_hudpaint
                        if ent:GetNW2Float("GoliathanLeap_grabplayer_starttime") <= CurTime() then
                            if not ent.GoliathanLeap_grabplayer_starttime then
                                ent.GoliathanLeap_grabplayer_starttime = true
                                ent:SetNW2Float("GoliathanLeap_minigamehold_key", 0)
                                ent:SetNW2Float("GoliathanLeap_minigamehold_lastkey", 0)
                            end
                    
                            if ent2:IsPlayer() then
                                if ent:GetNW2Float("GoliathanLeap_minigamehold_keyduration") <= CurTime() then
                                    ent:SetNW2Float("GoliathanLeap_minigamehold_keyduration", CurTime() + 2)
                                    ent:SetNW2Float("GoliathanLeap_minigamehold_key", keys[math.random(0,3)])
                                end
                                
                                local currentkey = ent:GetNW2Float("GoliathanLeap_minigamehold_key")
                                local lastkey = ent:GetNW2Float("GoliathanLeap_minigamehold_lastkey")
                                local varW_keydown = (ent2:KeyDown(IN_FORWARD) and IN_FORWARD ~= lastkey and IN_FORWARD == currentkey)
                                local varS_keydown = (ent2:KeyDown(IN_BACK) and IN_BACK ~= lastkey and IN_BACK == currentkey)
                                local varA_keydown = (ent2:KeyDown(IN_MOVELEFT) and IN_MOVELEFT ~= lastkey and IN_MOVELEFT == currentkey)
                                local varD_keydown = (ent2:KeyDown(IN_MOVERIGHT) and IN_MOVERIGHT ~= lastkey and IN_MOVERIGHT == currentkey)

                                if ent2:KeyDown(IN_FORWARD) then ent:SetNW2Float("GoliathanLeap_minigamehold_lastkey", IN_FORWARD) end
                                if ent2:KeyDown(IN_BACK) then ent:SetNW2Float("GoliathanLeap_minigamehold_lastkey", IN_BACK) end
                                if ent2:KeyDown(IN_MOVELEFT) then ent:SetNW2Float("GoliathanLeap_minigamehold_lastkey", IN_MOVELEFT) end
                                if ent2:KeyDown(IN_MOVERIGHT) then ent:SetNW2Float("GoliathanLeap_minigamehold_lastkey", IN_MOVERIGHT) end

                                if not ent2:KeyDown(IN_FORWARD) and not ent2:KeyDown(IN_BACK) and not ent2:KeyDown(IN_MOVELEFT) and not ent2:KeyDown(IN_MOVERIGHT) then ent:SetNW2Float("GoliathanLeap_minigamehold_lastkey", nil) end

                                local e = "GoliathanLeap_minigamehold_keyduration"
                                if ent:GetNW2Float(e) >= CurTime() + 0.8 and ent:GetNW2Float(e) <= CurTime() + 1.2 and (varW_keydown or varS_keydown or varA_keydown or varD_keydown) then
                                
                                    if (varW_keydown or varS_keydown or varA_keydown or varD_keydown) then
                                        ent:SetNW2Float("GoliathanLeap_minigamehold_keyduration", CurTime() + 2)
                                        ent:SetNW2Float("GoliathanLeap_minigamehold_key", keys[math.random(0,3)])
                                    end

                                    ent:SetNW2Float("GoliathanLeap_grabplayer_strugglebar", math.Clamp(ent:GetNW2Float("GoliathanLeap_grabplayer_strugglebar")+ent.Nickpills_pillarchase_mx_GoliathanLeap_minigamegain, 0, 100))
                                else
                                    if (ent2:KeyDown(IN_FORWARD) and lastkey ~= IN_FORWARD) or
                                        (ent2:KeyDown(IN_BACK) and lastkey ~= IN_BACK) or
                                        (ent2:KeyDown(IN_MOVELEFT) and lastkey ~= IN_MOVELEFT) or
                                        (ent2:KeyDown(IN_MOVERIGHT) and lastkey ~= IN_MOVERIGHT) then

                                        ent:SetNW2Float("GoliathanLeap_grabplayer_strugglebar", math.Clamp(ent:GetNW2Float("GoliathanLeap_grabplayer_strugglebar")-ent.Nickpills_pillarchase_mx_GoliathanLeap_minigamelose, 0, 100))

                                        ent:SetNW2Float("GoliathanLeap_minigamehold_keyduration", CurTime() + 2)
                                        ent:SetNW2Float("GoliathanLeap_minigamehold_key", keys[math.random(0,3)])
                                    end
                                end
                            else
                                if not GetConVar("ai_disabled"):GetBool() then
                                    if ent:GetNW2Float("GoliathanLeap_minigamehold_keyduration") <= CurTime() then
                                        ent:SetNW2Float("GoliathanLeap_minigamehold_keyduration", CurTime() + 1)
                                        if math.random(1,3) == 1 then
                                            ent:SetNW2Float("GoliathanLeap_grabplayer_strugglebar", math.Clamp(ent:GetNW2Float("GoliathanLeap_grabplayer_strugglebar")+ent.Nickpills_pillarchase_mx_GoliathanLeap_minigamegain, 0, 100))
                                        end
                                    end
                                end
                            end
                        end
                    end
                end)
            end
        end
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
            ent:SetNW2Float("Nickpills_pillarchase_mx_yawrate_multiplyer", ent.Nickpills_pillarchase_mx_yawrate_multiplyer)
        else
            ent.Nickpills_pillarchase_mx_yawrate_multiplyer = ent:GetNW2Float("Nickpills_pillarchase_mx_yawrate_multiplyer")
        end
        if SERVER then
            local puppet = ent:GetPuppet()
            local speed = {
                ['walk'] = ent.Nickpills_pillarchase_mx_walk_normal,
                ['run'] = ent.Nickpills_pillarchase_mx_run_normal,
                ['ducked'] = ent.Nickpills_pillarchase_mx_crawl_normal,
                ['jumppower'] = ent.Nickpills_pillarchase_mx_jumppower_normal
            }

            if ent:GetNW2Bool("InSwing_agatha") then
                if not ent.InSwing_agatha_bool then
                    ent.InSwing_agatha_bool = true
                end
                local nearest
                local nearestDist = math.huge

                local attackPos = ent:GetPuppet():GetPos() + ent:GetPuppet():GetUp()*40 + ent:GetPuppet():GetForward()*40

                for _, ent2 in pairs(ents.FindInSphere(attackPos, 90 )) do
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

            local function EndAbility(animtype)
                ent:SetNW2Bool("Demise_modde_brutum", false)
                if SERVER then
                    if animtype then
                        local dur = puppet:SequenceDuration(puppet:LookupSequence("DemiseHitWall"))
                        ent:SetNW2Float("Demise_startup_duration_brutum", CurTime() + dur)
                        ent:SetNW2Float("Demise_startup_duration_brutum_nomove", CurTime() + dur)
                        ent:PillAnim("DemiseHitWall")
                    else
                        local dur = puppet:SequenceDuration(puppet:LookupSequence("DemiseEnd"))
                        ent:SetNW2Float("Demise_startup_duration_brutum", CurTime() + dur)
                        ent:SetNW2Float("Demise_startup_duration_brutum_nomove", CurTime() + dur)
                        ent:PillAnim("DemiseEnd")

                        Gentoi_AdvancedPillSound(
                            {
                                stringe = "pillarchaserecode/mx/endcharge.wav",
                                pitchPercent = 100,
                                volume = 2,
                                soundLevel = 87
                            },
                            ent
                        )
                    end
                    ent.Demise_modde_brutum_bool = false

                    ply:SetLocalVelocity(Vector(0,0,0))
                    ply:SetVelocity(Vector(0,0,0))
                end
            end

            if ent:GetNW2Bool("Demise_modde_brutum") then
                if not ent.Demise_modde_brutum_bool then 
                    ent:SetNW2Entity("MX_demise_target", NULL)
                    ent.Demise_modde_brutum_bool = true
                end
                ent:SetNW2Float("Demise_duration_brutum_stamina", math.Clamp(ent:GetNW2Float("Demise_duration_brutum_stamina")-0.34 * ent.Nickpills_pillarchase_mx_chargedemise_staminadrain_multiplyer,0,100) )

                if ent:GetNW2Float("Demise_duration_brutum_stamina") <= 0 then
                    EndAbility(false)

                    local addduration = ent.Nickpills_pillarchase_mx_chargedemise_cd
                    ent:SetNW2Float("mx_ChargingDemise_cd", CurTime() + addduration)
                    ent:SetNWFloat("mx_ChargingDemise_cd_duration", addduration)
                end

                local startPos = ent:GetPuppet():GetPos() + Vector(0,0,35)
                local endPos = startPos + ent:GetPuppet():GetForward() * 25
                if IsValid(ent:GetNW2Entity("MX_demise_target")) then endPos = startPos + ent:GetPuppet():GetForward() * 75 end

                local hullSize = Vector(16, 16, 34)
                local tr = util.TraceHull({
                    start = startPos,
                    endpos = endPos,
                    filter = ply,
                    mask = MASK_SOLID_BRUSHONLY,
                    mins = -hullSize * 0.5,
                    maxs = hullSize * 0.5
                })

                local nothitwall

                local function latching()
                    local stairCheck = util.TraceLine({
                        start = tr.HitPos + tr.HitNormal * 4 + Vector(0, 0, 72),
                        endpos = tr.HitPos + tr.HitNormal * 4,
                        filter = ply,
                        mask = MASK_SOLID_BRUSHONLY
                    })

                    if stairCheck.Hit and stairCheck.HitNormal.z > 0.7 then
                        return
                    end

                    local groundTrace = util.TraceLine({
                        start = tr.HitPos + tr.HitNormal * 2,
                        endpos = tr.HitPos + tr.HitNormal * 2 - Vector(0, 0, 256),
                        filter = ply,
                        mask = MASK_SOLID_BRUSHONLY
                    })

                    local distance = tr.HitPos.z - groundTrace.HitPos.z

                    if distance >= 25 then
                        local normal = tr.HitNormal
                        if math.abs(normal.z) < 0.5 then

                            Gentoi_AdvancedPillSound(
                                {
                                    stringe = "pillarchaserecode/mx/powhopend.wav",
                                    pitchPercent = 100,
                                    volume = 2,
                                    soundLevel = 87
                                },
                                ent
                            )

                            local addduration = ent.Nickpills_pillarchase_mx_chargedemise_cd
                            ent:SetNW2Float("mx_ChargingDemise_cd", CurTime() + addduration)
                            ent:SetNWFloat("mx_ChargingDemise_cd_duration", addduration)

                            nothitwall = true
                            EndAbility(true)

                            if IsValid(ent:GetNW2Entity("MX_demise_target")) then

                                Gentoi_dynamic_attacking({
                                    ply = ply,
                                    target = ent:GetNW2Entity("MX_demise_target"),
                                    DamageNumb = ent.Nickpills_pillarchase_mx_Damage_chargedemise_slamwall,
                                    damagetype = DMG_BLAST,
                                    CustomDamageSound = nil,
                                    damagesound = true,
                                    ShouldBlood = true,
                                    flingremoveal = true,
                                    ShouldBloodEffect = true
                                })


                            end
                        end
                    end
                end

                if tr.Hit then
                    local hitEnt = tr.Entity

                    if IsValid(hitEnt) then
                        if hitEnt:IsPlayer() or hitEnt:IsNPC() or hitEnt:IsNextBot() then
                        else
                            if hitEnt ~= ply and hitEnt:Health() > 0 and hitEnt.GetMaxHealth and hitEnt:GetMaxHealth() > 0 then return end

                            local phys = hitEnt:GetPhysicsObject()

                            if not IsValid(phys) or not phys:IsMoveable() then
                                latching()
                            end
                        end
                    else
                        latching()
                    end
                end
                if not nothitwall and !IsValid(ent:GetNW2Entity("MX_demise_target")) then
                    local nearest
                    local nearestDist = math.huge

                    local attackPos = ent:GetPuppet():GetPos() + ent:GetPuppet():GetUp()*40 + ent:GetPuppet():GetForward()*40

                    for _, ent2 in pairs(ents.FindInSphere(attackPos, 90 )) do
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
                        ent:SetNW2Entity("MX_demise_target", nearest)
                        if SERVER then
                            local last = CurTime()+2.4
                            local flung = CurTime()+1.55
                            local plyvelocity = nearest:GetVelocity()
                            local enemyragdoll = CreateRagdolLCharacter_pills_gent({
                                target = nearest,
                                host = ent,

                                shouldremove = function(createfakeragdoll)
                                    if not IsValid(createfakeragdoll) then return true end
                                    if not IsValid(nearest) then return true end
                                    if not IsValid(ent) then return true end

                                    if last <= CurTime() then return true end
                                    return false
                                end,

                                shoulddocustomfunction = function(createfakeragdoll)
                                    if not IsValid(createfakeragdoll) then return end
                                    if not IsValid(ent) then return end
                                    if not IsValid(ent:GetPuppet()) then return end

                                    local puppet = ent:GetPuppet()

                                    if flung > CurTime() then
                                        if ent:GetNW2Bool("Demise_modde_brutum") then
                                            flung = CurTime()+0.1
                                            last = CurTime()+1.4
                                        end

                                        local handpos, handang = puppet:GetPos()+Vector(0,0,45)+puppet:GetForward()*60, puppet:GetAngles() + Angle(0,90,180)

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
                                    else
                                        if not createfakeragdoll.GentoiHasBeenFlung then
                                            nearest:RemoveFlags(FL_NOTARGET)
                                            createfakeragdoll:RemoveCallOnRemove("agatha_ignoreneemy")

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
                elseif IsValid(ent:GetNW2Entity("MX_demise_target")) then
                    local nearest
                    local nearestDist = math.huge

                    local attackPos = ent:GetPuppet():GetPos() + ent:GetPuppet():GetUp()*40 + ent:GetPuppet():GetForward()*40

                    for _, ent2 in pairs(ents.FindInSphere(attackPos, 90 )) do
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
                        Gentoi_dynamic_attacking({
                            ply = ply,
                            target = nearest,
                            DamageNumb = ent.Nickpills_pillarchase_mx_Damage_chargedemise_slamtargets,
                            damagetype = DMG_BLAST,
                            CustomDamageSound = nil,
                            damagesound = true,
                            ShouldBlood = true,
                            flingremoveal = true,
                            ShouldBloodEffect = true
                        })

                        local last = CurTime()+2.4
                        local plyvelocity = (nearest:GetPos()-ent:GetPos()):GetNormalized() * 1750
                        local set = false
                        local enemyragdoll = CreateRagdolLCharacter_pills_gent({
                            target = nearest,
                            host = ent,

                            shouldremove = function(createfakeragdoll)
                                if not IsValid(createfakeragdoll) then return true end
                                if not IsValid(nearest) then return true end
                                if not IsValid(ent) then return true end

                                if last <= CurTime() then return true end
                                return false
                            end,

                            shoulddocustomfunction = function(createfakeragdoll)
                                if not IsValid(createfakeragdoll) then return end
                                if not IsValid(ent) then return end
                                if not IsValid(nearest) then return end
                                if not IsValid(ent:GetPuppet()) then return end
                                if not set then else return end
                                set = true


                                for i = 0, createfakeragdoll:GetPhysicsObjectCount() - 1 do
                                    local physobj = createfakeragdoll:GetPhysicsObjectNum(i)

                                    if IsValid(physobj) then
                                        physobj:EnableMotion(true)
                                        physobj:Wake()
                                        physobj:SetVelocity(plyvelocity)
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

                speed['walk'] = ent.Nickpills_pillarchase_mx_walk_Demise
                speed['run'] = ent.Nickpills_pillarchase_mx_run_Demise
                speed['ducked'] = ent.Nickpills_pillarchase_mx_crawl_Demise
                speed['jumppower'] = ent.Nickpills_pillarchase_mx_jumppower_Demise
            else
                if ent.Demise_modde_brutum_bool then
                    ent.Demise_modde_brutum_bool = false

                    local addduration = ent.Nickpills_pillarchase_mx_chargedemise_cancel_cd
                    ent:SetNW2Float("mx_ChargingDemise_cd", CurTime() + addduration)
                    ent:SetNWFloat("mx_ChargingDemise_cd_duration", addduration)

                    EndAbility(false)
                end
            end

            if IsValid(ply) and IsValid(ent) then
                ply:SetWalkSpeed(math.Clamp(speed.walk,1,1e9))
                ply:SetRunSpeed(math.Clamp(speed.run,1,1e9))
                ply:SetCrouchedWalkSpeed(math.Clamp(speed.ducked,1,1e9))
                ply:SetJumpPower(math.Clamp(speed.jumppower,0,1e9))
            end

            if ent:GetNW2Bool("GoliathanLeap_Lanch") then
                if not ent.GoliathanLeap_Lanch_bool then
                    ent.GoliathanLeap_Lanch_bool = CurTime()+ 0.3
                end
                if ent.GoliathanLeap_Lanch_bool <= CurTime() then
                    if ply:IsOnGround() then

                        Gentoi_AdvancedPillSound(
                            {
                                stringe = "pillarchaserecode/mx/powhopend.wav",
                                pitchPercent = 100,
                                volume = 2,
                                soundLevel = 87
                            },
                            ent
                        )

                        local addduration = ent.Nickpills_pillarchase_mx_GoliathanLeap_cd
                        ent:SetNW2Float("mx_GoliathanLeap_cd", CurTime() + addduration)
                        ent:SetNWFloat("mx_GoliathanLeap_cd_duration", addduration)

                        ent:SetNW2Bool("GoliathanLeap_Lanch", false)

                        local dur = puppet:SequenceDuration(puppet:LookupSequence("GoliathanLeap_End"))
                        ent:SetNW2Float("Demise_startup_duration_brutum", CurTime() + dur)
                        ent:SetNW2Float("Demise_startup_duration_brutum_nomove", CurTime() + dur)
                        ent:PillAnim("GoliathanLeap_End")

                        ply:SetLocalVelocity(Vector(0,0,0))
                        ply:SetVelocity(Vector(0,0,0))
                        ent.GoliathanLeap_Lanch_bool = nil

                        local nearest
                        local nearestDist = math.huge

                        local attackPos = ent:GetPuppet():GetPos() + ent:GetPuppet():GetUp()*0

                        for _, ent2 in pairs(ents.FindInSphere(attackPos, 800 * ent.Nickpills_pillarchase_mx_GoliathanLeap_shockwavesize_multiplyer )) do
                            if (ent2:IsPlayer() or ent2:IsNextBot() or ent2:IsNPC()) and ent2:Health() >= 0.1 then
                                if ent2 == ply then continue end
                                if ent2:IsPlayer() and ent2:Team() == TEAM_SPECTATOR then continue end
                                if bit.band(ent2:GetFlags(), FL_NOTARGET) ~= 0 then continue end

                                if not ConsideredAsEnemy_basepills(ply, ent, ent2) then continue end

                                if IsValid(ent2) then
                                    if not ent2:IsOnGround() then continue end
                                    if !IsValid(ent2:GetNWEntity("OM_ragdollentity")) then
                                        local last = CurTime()+ent.Nickpills_pillarchase_mx_GoliathanLeap_stunduration

                                        local plyvelocity = (ent2:GetPos()-ent:GetPos()):GetNormalized() * 200 * Vector(0,0,650)
                                        local set = false
                                        local enemyragdoll = CreateRagdolLCharacter_pills_gent({
                                            target = ent2,
                                            host = ent,
                                            canpressbuttons = true,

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
                                            end
                                        })
                                    end


                                end
                            end
                        end

                        if ent.Nickpills_pillarchase_mx_GoliathanLeap_cangrabplayers then
                            for _, ent2 in pairs(ents.FindInSphere(attackPos, 200 )) do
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
                                -- grab player
                        -- GoliathanLeap_hudpaint
                                ent:SetNW2Bool("GoliathanLeap_grabplayer", true)
                                ent:SetNW2Entity("GoliathanLeap_grabedtargeted", nearest)
                                nearest:SetNW2Entity("Current_GoliathanLeap_grabedtargeted", ent)
                                ent:SetNW2Float("GoliathanLeap_grabplayer_strugglebar", 0)
                                ent:SetNW2Float("GoliathanLeap_grabplayer_starttime", CurTime()+1)

                                if SERVER then
                                    local last = CurTime()+1.4
                                    local flung = CurTime()+1.55
                                    local plyvelocity = nearest:GetVelocity()

                                    local enemyragdoll = CreateRagdolLCharacter_pills_gent({
                                        target = nearest,
                                        host = ent,
                                        canpressbuttons = true,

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

                                            if ent:GetNW2Bool("GoliathanLeap_grabplayer") then
                                                flung = CurTime()+0.3
                                                last = CurTime()+0.7

                                                local hand = puppet:LookupBone("RightHand")
                                                local handpos, handang = puppet:GetBonePosition(hand)

                                                if handpos and handang then
                                                    handpos = handpos + handang:Up()*30

                                                    if not createfakeragdoll.HandRestPose then
                                                        createfakeragdoll.HandRestPose = {}

                                                        local ragdollpos = createfakeragdoll:GetPos()
                                                        local ragdollang = createfakeragdoll:GetAngles()

                                                        for i = 0, createfakeragdoll:GetPhysicsObjectCount() - 1 do
                                                            local physobj = createfakeragdoll:GetPhysicsObjectNum(i)

                                                            if IsValid(physobj) then
                                                                local bonepos = physobj:GetPos()
                                                                local boneang = physobj:GetAngles()

                                                                local localpos, localang = WorldToLocal(
                                                                    bonepos,
                                                                    boneang,
                                                                    ragdollpos,
                                                                    ragdollang
                                                                )

                                                                createfakeragdoll.HandRestPose[i] = {
                                                                    pos = localpos,
                                                                    ang = localang
                                                                }

                                                                physobj:EnableMotion(false)
                                                                physobj:Wake()
                                                            end
                                                        end
                                                    end

                                                    local handoffset = Angle(180, -70, 0)
                                                    local targetpos, targetang = LocalToWorld(
                                                        vector_origin,
                                                        handoffset,
                                                        handpos,
                                                        handang
                                                    )

                                                    for i = 0, createfakeragdoll:GetPhysicsObjectCount() - 1 do
                                                        local physobj = createfakeragdoll:GetPhysicsObjectNum(i)
                                                        local pose = createfakeragdoll.HandRestPose[i]

                                                        if IsValid(physobj) and pose then
                                                            local newpos, newang = LocalToWorld(
                                                                pose.pos,
                                                                pose.ang,
                                                                targetpos,
                                                                targetang
                                                            )

                                                            physobj:EnableMotion(false)
                                                            physobj:SetPos(newpos)
                                                            physobj:SetAngles(newang)
                                                            physobj:Wake()
                                                        end
                                                    end
                                                end
                                            else
                                                if not createfakeragdoll.GentoiHasBeenFlung then
                                                    nearest:RemoveFlags(FL_NOTARGET)
                                                    createfakeragdoll:RemoveCallOnRemove("agatha_ignoreneemy")

                                                    createfakeragdoll.GentoiHasBeenFlung = true

                                                    local direction = puppet:GetForward()
                                                    local velocity = direction * 250 + Vector(0, 0, 30)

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
                                    --[[
                                    ]]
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
                if ply:IsPlayer() then
                    ply:SetGravity(1)
                else
                    if ent.loco then
                        ent.loco:SetGravity(1000)
                    end
                end
            end

            local aimDirection = ply:GetAimVector()
            aimDirection.x = aimDirection.x * 1450 * ent.Nickpills_pillarchase_mx_GoliathanLeap_horizontal_multiplyer
            aimDirection.y = aimDirection.y * 1450 * ent.Nickpills_pillarchase_mx_GoliathanLeap_horizontal_multiplyer
            aimDirection.z = aimDirection.z * 1450 * ent.Nickpills_pillarchase_mx_GoliathanLeap_vertical_multiplyer
            aimDirection.z = math.Clamp(aimDirection.z, 450 * ent.Nickpills_pillarchase_mx_GoliathanLeap_vertical_multiplyer, 1450*0.5 * ent.Nickpills_pillarchase_mx_GoliathanLeap_vertical_multiplyer)

            ent.flingvector = aimDirection

            if not ent:GetPuppet().layeredAnim then
                ent:GetPuppet().layeredAnim = ent:GetPuppet():AddGesture(ACT_RUN_PROTECTED, false)
                ent:GetPuppet().layeredAnim_time = 0

                ent:GetPuppet():SetLayerWeight(ent:GetPuppet().layeredAnim, 0)
                ent:GetPuppet():SetLayerPriority(ent:GetPuppet().layeredAnim, 10)
            end

            if ent:GetNW2Bool("CrumblingRoute_modde_brutum") or (ent:GetNW2Bool("GoliathanLeap_grabplayer") and not ent:GetNW2Bool("InSwing_agatha")) then
                if ent:GetPuppet().layeredAnim then
                    ent:GetPuppet():SetLayerWeight(ent:GetPuppet().layeredAnim, ent:GetPuppet().layeredAnim_time)
                    ent:GetPuppet().layeredAnim_time = Lerp(FrameTime()*13, ent:GetPuppet().layeredAnim_time, 1)
                end
            else
                if ent:GetPuppet().layeredAnim then
                    ent:GetPuppet():SetLayerWeight(ent:GetPuppet().layeredAnim, ent:GetPuppet().layeredAnim_time)
                    ent:GetPuppet().layeredAnim_time = Lerp(FrameTime()*13, ent:GetPuppet().layeredAnim_time, 0)
                end
            end

            if ent:GetNW2Bool("GoliathanLeap_grabplayer") then 
                if ent:GetNW2Float("GoliathanLeap_grabplayer_strugglebar") >= 100 or !IsValid(ent:GetNW2Entity("GoliathanLeap_grabedtargeted")) then
                    ent:SetNW2Bool("GoliathanLeap_grabplayer", false)
                end
            end
            if ent:GetNW2Bool("GoliathanLeap_grabplayer") then
                if not ent.GoliathanLeap_grabplayer then ent.GoliathanLeap_grabplayer = true end
            else
                if ent.GoliathanLeap_grabplayer then 
                    ent.GoliathanLeap_grabplayer = false
                    if SERVER then
                        -- GoliathanLeap_hudpaint
                        local ent2 = ent:GetNW2Entity("GoliathanLeap_grabedtargeted")
                        if IsValid(ent2) then
                            ent2:SetNW2Entity("Current_GoliathanLeap_grabedtargeted", NULL)
                        end
                        local dur = puppet:SequenceDuration(puppet:LookupSequence("Dropped"))
                        ent:SetNW2Float("Demise_startup_duration_brutum", CurTime() + dur)
                        ent:SetNW2Float("Demise_startup_duration_brutum_nomove", CurTime() + dur)
                        ent:PillAnim("Dropped")
                    end
                end
            end
        end
    end,


    GentoiDisablePlayerMovement = function(ply, ent, mv, cmd)
        if ent:GetNW2Float("Demise_startup_duration_brutum_nomove") >= CurTime() then
            mv:SetForwardSpeed(0)
            mv:SetSideSpeed(0)
            mv:SetUpSpeed(0)
        end

        if ent:GetNW2Bool("Demise_modde_brutum") then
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
        if ent:GetNW2Float("Demise_startup_duration_brutum_nomove") >= CurTime() then
            cmd:ClearMovement()
        end
    end,

    gentoi_basepill_buttondown = function(ply,ent,button)
        local puppet = ent:GetPuppet()

        if button == ply:GetInfoNum("Nickpills_pillarchase_keybind_changecolor", KEY_0) then
            if SERVER then
                if ply:IsPlayer() then
                    net.Start("mx_modify_entity")
                    net.WriteEntity(ent:GetPuppet())
                    net.Send(ply)
                else
                    if ply:IsPossessed() then
                        net.Start("mx_modify_entity")
                        net.WriteEntity(ent:GetPuppet())
                        net.Send(ply:GetPossessor())
                    end
                end
            end
            return
        end
        if button == 107 then
            if ent:GetNW2Bool("CrumblingRoute_modde_brutum") then
                ent:SetNW2Bool("CrumblingRoute_modde_brutum", false)
                ent:SetNW2Bool("CrumblingRoute_modde_brutumdeply", true)

                local dur = puppet:SequenceDuration(puppet:LookupSequence("WallUp"))
                ent:SetNW2Float("Demise_startup_duration_brutum", CurTime() + dur)
                ent:SetNW2Float("Demise_startup_duration_brutum_nomove", CurTime() + dur)
                
                timer.Simple(dur,function()
                    if !IsValid(ent) then return end

                    ent:SetNW2Bool("CrumblingRoute_modde_brutumdeply", false)

                end)

                if SERVER then
                    ent:PillAnim("WallUp")


                    local tr = util.TraceLine({
                        start = ply:GetShootPos(),
                        endpos = ply:GetShootPos() + ply:GetAimVector() * 10000,
                        filter = ply
                    })

                        Gentoi_AdvancedPillSound(
                            {
                                stringe = "pillarchaserecode/mx/slam.wav",
                                pitchPercent = 100,
                                volume = 2,
                                soundLevel = 87
                            },
                            ent
                        )

                    timer.Simple(0.5,function()
                        if !IsValid(ent) then return end

                        if SERVER then
                            local prop = ents.Create("pcr_brutum_wall")
                            prop:SetPos(tr.HitPos + Vector(0,0,1)+Vector(0,0,49))

                            local direction = (tr.HitPos-ply:GetPos()):GetNormalized()
                            direction.z = 0
                            prop:SetAngles(direction:Angle())
                            prop.Spawning_PLY = ply
                            prop.Spawning_ENT = ent
                            prop.Nickpills_pillarchase_mx_CrumblingRoute_walllifetime = ent.Nickpills_pillarchase_mx_CrumblingRoute_walllifetime
                            prop.Nickpills_pillarchase_mx_Damage_wall = ent.Nickpills_pillarchase_mx_Damage_wall
                            prop:Spawn()
                            prop:Activate()
                            ent:DeleteOnRemove(prop)
                            
                            local addduration = ent.Nickpills_pillarchase_mx_CrumblingRoute_cd
                            ent:SetNW2Float("mx_CrumblingRoute_cd", CurTime() + addduration)
                            ent:SetNWFloat("mx_CrumblingRoute_cd_duration", addduration)
                        end

                    end)
                end
                return
            end
        end
        if button == 108 then
            if ent:GetNW2Bool("CrumblingRoute_modde_brutum") then
                ent:SetNW2Bool("CrumblingRoute_modde_brutum", false)
                return
            end
        end
        if button == 108 then
            if ent:GetNW2Bool("Demise_modde_brutum") then
                ent:SetNW2Bool("Demise_modde_brutum", false)
                ent:SetNW2Float("Demise_duration_brutum_stamina", 0)
                return
            end
        end
        if button == 108 then
            if ent:GetNW2Bool("GoliathanLeap_grabplayer") then
                ent:SetNW2Bool("GoliathanLeap_grabplayer", false)
                return
            end
        end



        if button == ply:GetInfoNum("Nickpills_pillarchase_mx_keybind_charge", 108) then
            if not ent.Nickpills_pillarchase_mx_chargedemise_canuse then return end
            if ent:GetNW2Float("mx_ChargingDemise_cd") >= CurTime() then return end

            if ent:GetNW2Bool("GoliathanLeap_grabplayer") then return end
            if ent:GetNW2Float("Demise_startup_duration_brutum") >= CurTime() then return end
            if ent:GetNW2Bool("Demise_modde_brutum") then return end
            if ent:GetNW2Bool("GoliathanLeap_Lanch") then return end
            if ent:GetNW2Bool("CrumblingRoute_modde_brutum") then return end

            if ent:GetNW2Bool("InSwing_agatha") then return end
            if ent.InSwing_agatha_bool then return end
            if ent.GoliathanLeap_grabplayer then return end

            local dur = puppet:SequenceDuration(puppet:LookupSequence("DemiseStart"))
            ent:SetNW2Float("Demise_startup_duration_brutum", CurTime() + dur)
            ent:SetNW2Float("Demise_startup_duration_brutum_nomove", CurTime() + dur)
            
            if SERVER then
                ent:PillAnim("DemiseStart")
            end

            timer.Simple(dur-0.1, function()
                if !IsValid(ent) then return end

                ent:SetNW2Bool("Demise_modde_brutum", true)
                ent:SetNW2Float("Demise_duration_brutum_stamina", 100)

            end)

            Gentoi_AdvancedPillSound(
                {
                    stringe = "pillarchaserecode/mx/chargestart.wav",
                    pitchPercent = 100,
                    volume = 2,
                    soundLevel = 87
                },
                ent
            )

            --"Charging Demise"
        end
        if button == ply:GetInfoNum("Nickpills_pillarchase_mx_keybind_powhop", KEY_SPACE) then
            if not ent.Nickpills_pillarchase_mx_GoliathanLeap_canuse then return end
            if ent:GetNW2Float("mx_GoliathanLeap_cd") >= CurTime() then return end

            if ent:GetNW2Bool("GoliathanLeap_grabplayer") then return end
            if ent:GetNW2Float("Demise_startup_duration_brutum") >= CurTime() then return end
            if ent:GetNW2Bool("Demise_modde_brutum") then return end
            if ent:GetNW2Bool("GoliathanLeap_Lanch") then return end
            if ent:GetNW2Bool("CrumblingRoute_modde_brutum") then return end

            if ent:GetNW2Bool("InSwing_agatha") then return end
            if ent.InSwing_agatha_bool then return end
            if ent.GoliathanLeap_grabplayer then return end

            local dur = puppet:SequenceDuration(puppet:LookupSequence("GoliathanLeap_start"))
            ent:SetNW2Float("Demise_startup_duration_brutum", CurTime() + dur)
            ent:SetNW2Float("Demise_startup_duration_brutum_nomove", CurTime() + dur)
            
            if SERVER then
                ent:PillAnim("GoliathanLeap_start")
            end

            Gentoi_AdvancedPillSound(
                {
                    stringe = "pillarchaserecode/mx/powhopstart.wav",
                    pitchPercent = 100,
                    volume = 1,
                    soundLevel = 87
                },
                ent
            )

            timer.Simple(dur-0.1, function()
                if !IsValid(ent) then return end

                ent:SetNW2Bool("GoliathanLeap_Lanch", true)

                if SERVER then
                    ent:PillAnim("GoliathanLeap_Lanch")
                end

                if ply:IsNextBot() then
                    ply:SetPos(ply:GetPos()+Vector(0,0,25))
                else
                    ply:SetPos(ply:GetPos()+Vector(0,0,10))
                end

                ply:SetVelocity(ent.flingvector)

            end)
        end
        if button == ply:GetInfoNum("Nickpills_pillarchase_mx_keybind_wall", KEY_F) then
            if not ent.Nickpills_pillarchase_mx_CrumblingRoute_canuse then return end
            if ent:GetNW2Float("mx_CrumblingRoute_cd") >= CurTime() then return end
            --"Crumbling Route"
            if ent:GetNW2Bool("GoliathanLeap_grabplayer") then return end
            if ent:GetNW2Float("Demise_startup_duration_brutum") >= CurTime() then return end
            if ent:GetNW2Bool("Demise_modde_brutum") then return end
            if ent:GetNW2Bool("GoliathanLeap_Lanch") then return end
            if ent:GetNW2Bool("CrumblingRoute_modde_brutum") then return end

            if ent:GetNW2Bool("InSwing_agatha") then return end
            if ent.InSwing_agatha_bool then return end
            if ent.GoliathanLeap_grabplayer then return end

            ent:SetNW2Bool("CrumblingRoute_modde_brutum", true)
        end
    end,
    
    gentoi_basepill_buttonup = function(ply,ent,button)
    end,

    attack = {
        mode = 'trigger',
        func = function(ply, ent)


            if ent:GetNW2Float("Demise_startup_duration_brutum") >= CurTime() then return end
            if ent:GetNW2Bool("Demise_modde_brutum") then return end
            if ent:GetNW2Bool("GoliathanLeap_Lanch") then return end
            if ent:GetNW2Bool("CrumblingRoute_modde_brutum") then return end

            if ent:GetNW2Bool("InSwing_agatha") then return end
            if ent.InSwing_agatha_bool then return end

            local puppet = ent:GetPuppet()
            local chosen = ACT_RANGE_ATTACK1
            local layeredAnim = puppet:AddGesture(chosen, false)

            local current = 0
            local playbackRate = 1
            local fadeInTime = 0.25
            local fadeOutTime = 0.35


            timer.Simple(0.35 * (1/playbackRate), function()
                if !IsValid(ent) then return end

                local nearest = ent:GetNW2Entity("InSwing_agatha_entity")

                if IsValid(nearest) then
                    if SERVER and ply:IsPlayer() then
                        net.Start("ShakeCamera_gentoim1")
                        net.Send(ply)
                    end
                    local typeofdamage = ent.Nickpills_pillarchase_mx_Damage_m1_normal
                    ent:SetNW2Float("MeleeDuration", 0)
                    if ent:GetNW2Bool("GoliathanLeap_grabplayer") then
                        typeofdamage = ent.Nickpills_pillarchase_mx_Damage_m1_withtargt
                    end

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
                            if ent:GetNW2Bool("GoliathanLeap_grabplayer") then 
                                ent:SetNW2Float("GoliathanLeap_grabplayer_strugglebar", math.Clamp(ent:GetNW2Float("GoliathanLeap_grabplayer_strugglebar")+ent.Nickpills_pillarchase_mx_GoliathanLeap_m1gain, 0, 100))
                            end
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
                            stringe = "physics/body/body_medium_impact_hard2.wav",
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
                    stringe = "pillarchaserecode/mx/Swing"..math.random(1,2)..".wav",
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