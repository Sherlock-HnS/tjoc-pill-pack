AddCSLuaFile()

gentoi_slowdownfunctions_initialize({
    ["Name"] = "palpercy_pill_nick",
    ["SetupMove"] = function(ply, mv, cmd)
        if ply:GetNWFloat("PalPercy_trap_slowdown") >= CurTime() then
            mv:SetForwardSpeed(mv:GetForwardSpeed() * 0.75)
            mv:SetSideSpeed(mv:GetSideSpeed() * 0.75)
            mv:SetUpSpeed(mv:GetUpSpeed() * 0.75)
        end
    end,
    ["CreateMove"] = function(ply,cmd)
        if ply:GetNWFloat("PalPercy_trap_slowdown") >= CurTime() then
            cmd:SetForwardMove(cmd:GetForwardMove() * 0.75)
            cmd:SetSideMove(cmd:GetSideMove() * 0.75)
            cmd:SetUpMove(cmd:GetUpMove() * 0.75)
        end
    end,
})

if SERVER then
    util.AddNetworkString("palpercy_bodycolor_editor_closed")
    util.AddNetworkString("palpercy_modify_entity")

    net.Receive("palpercy_bodycolor_editor_closed", function(_, ply)
        local ent = net.ReadEntity()
        local Float = net.ReadFloat()
        local Vector = net.ReadVector()

        if !IsValid(ply) or !IsValid(ent) then return end
        if ent:GetModel() ~= "models/nick/pillarchaserecode/palpercy.mdl" then return end

        ent:SetNW2Float("palpercy_bodygroupcolor_"..Float.. "R", Vector.x )
        ent:SetNW2Float("palpercy_bodygroupcolor_"..Float.. "G", Vector.y )
        ent:SetNW2Float("palpercy_bodygroupcolor_"..Float.. "B", Vector.z )
    end)


    local palpercy_colors = {
        [0] = {1, 1, 1},             -- Eyes
        [1] = {34/255, 34/255, 34/255},             -- Eyes
        [2] = {0, 0, 0},             -- Eyes
        [3] = {0.274509804, 0.274509804, 0.274509804},             -- Eyes
        [4] = {0, 0, 0},             -- Eyes
        [5] = {0.584313725, 0, 0},             -- Eyes
        [6] = {1, 0.75, 0},             -- Eyes
        [7] = {1, 1, 1},             -- Eyes
        [8] = {1, 1, 1},             -- Eyes
        [9] = {0, 1, 0},             -- Eyes
        [10] = {1, 1, 1}             -- Eyes
    }

    hook.Add("OnEntityCreated", "palpercy_bodycolor_check_spawn", function(ent)
        if !IsValid(ent) then return end

        timer.Simple(0, function()
            if !IsValid(ent) then return end
            if ent:GetModel() ~= "models/nick/pillarchaserecode/palpercy.mdl" then return end

            for i, v in pairs(palpercy_colors) do
                ent:SetNW2Float("palpercy_bodygroupcolor_" .. i .. "R", v[1])
                ent:SetNW2Float("palpercy_bodygroupcolor_" .. i .. "G", v[2])
                ent:SetNW2Float("palpercy_bodygroupcolor_" .. i .. "B", v[3])
            end
        end)
    end)

else

    --_bodycolor_preferences3
    

    local palpercy_bodycolor_preferences = {}

    if file.Exists("nickpills/palpercy_bodycolor_preferences3.json", "DATA") then
        palpercy_bodycolor_preferences = util.JSONToTable(file.Read("nickpills/palpercy_bodycolor_preferences3.json", "DATA")) or {}
    end

    local palpercydrawfunction = function(self, ent)
        local frame = vgui.Create("DFrame")
        frame:SetTitle("")
        frame:SetSize(760, 760)
        frame:Center()
        frame:MakePopup()
        frame:SetSizable(true)

        frame.Paint = function(self, w, h)
            draw.RoundedBox(8, 0, 0, w, h, Color(28, 30, 36))
            draw.RoundedBoxEx(8, 0, 0, w, 40, Color(42, 45, 54), true, true, false, false)

            draw.SimpleText("palpercy  /  BODY COLOR EDITOR", "DermaDefaultBold", 16, 20, Color(240, 240, 245), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        ent.CurrentlyBeingEdited_pc2_palpercy = true

        local haloHook = "palpercyBodycolorEditorHalo_" .. ent:EntIndex()

        hook.Add("PreDrawHalos", haloHook, function()
            if not IsValid(frame) or not IsValid(ent) then
                hook.Remove("PreDrawHalos", haloHook)
            
                if IsValid(ent) then ent.CurrentlyBeingEdited_pc2_palpercy = false end
                return
            end

            local pulse = (math.sin(CurTime() * 3) + 1) / 2

            halo.Add( {ent}, Color( 100 + pulse * 100, 80 + pulse * 80, 255, 255 ), 2 + pulse * 4, 2 + pulse * 4, 2, true, false )
        end)

        frame.OnClose = function(self)
            if !IsValid(ent) then return end
            hook.Remove("PreDrawHalos", haloHook)
            for i = 0, ent:GetNumBodyGroups() - 1 do
                local vector3 = ent["palpercy_bodygroupcolor_" .. i]

                if vector3 then
                    net.Start("palpercy_bodycolor_editor_closed")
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

            ent.CurrentlyBeingEdited_pc2_palpercy = false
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

            for name in pairs(palpercy_bodycolor_preferences) do
                preferenceList:AddChoice(name)
            end

            if selectedName and palpercy_bodycolor_preferences[selectedName] then
                preferenceList:SetValue(selectedName)
            end
        end

        local function SavePresetFile()
            file.CreateDir("nickpills")

            file.Write(
                "nickpills/palpercy_bodycolor_preferences3.json",
                util.TableToJSON(palpercy_bodycolor_preferences, true)
            )
        end

        local function GetCurrentColors()
            local colors = {}

            for i = 0, ent:GetNumBodyGroups() - 1 do
                local color = ent["palpercy_bodygroupcolor_" .. i] or {1, 1, 1}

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

            local bodygroupcolor = ent["palpercy_bodygroupcolor_" .. bodygroupID] or {1, 1, 1}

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

                ent["palpercy_bodygroupcolor_" .. bodygroupID] = { color.r / 255, color.g / 255, color.b / 255 }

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
                    ent["palpercy_bodygroupcolor_" .. bodygroupID] = { color[1], color[2], color[3] }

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

            if palpercy_bodycolor_preferences[name] then
                Derma_Query(
                    "A preset with this name already exists. Overwrite it?",
                    "Overwrite Preset",
                    "Overwrite",
                    function()
                        if not IsValid(ent) then return end

                        palpercy_bodycolor_preferences[name] = GetCurrentColors()
                        SavePresetFile()
                        RefreshPresetList(name)
                        preferenceName:SetText("")
                    end,
                    "Cancel"
                )

                return
            end

            palpercy_bodycolor_preferences[name] = GetCurrentColors()

            SavePresetFile()
            RefreshPresetList(name)
            preferenceName:SetText("")
        end

        saveButton.DoClick = function()
            if not IsValid(ent) then return end

            local name = preferenceList:GetValue()

            if not palpercy_bodycolor_preferences[name] then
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

                    palpercy_bodycolor_preferences[name] = GetCurrentColors()

                    SavePresetFile()
                    RefreshPresetList(name)
                end,
                "Cancel"
            )
        end

        loadButton.DoClick = function()
            if not IsValid(ent) then return end

            local name = preferenceList:GetValue()
            local colors = palpercy_bodycolor_preferences[name]

            if not colors then
                print(1)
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

            if not palpercy_bodycolor_preferences[name] then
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
                    if not palpercy_bodycolor_preferences[name] then return end

                    palpercy_bodycolor_preferences[name] = nil

                    SavePresetFile()
                    RefreshPresetList()
                end,
                "Cancel"
            )
        end

        resetColorsButton.DoClick = function()
            if not IsValid(ent) then return end

            local colors = {
                [0] = {1, 1, 1},             -- Eyes
                [1] = {34/255, 34/255, 34/255},             -- Eyes
                [2] = {0, 0, 0},             -- Eyes
                [3] = {0.274509804, 0.274509804, 0.274509804},             -- Eyes
                [4] = {0, 0, 0},             -- Eyes
                [5] = {0.584313725, 0, 0},             -- Eyes
                [6] = {1, 0.75, 0},             -- Eyes
                [7] = {1, 1, 1},             -- Eyes
                [8] = {1, 1, 1},             -- Eyes
                [9] = {0, 1, 0},             -- Eyes
                [10] = {1, 1, 1}             -- Eyes
            }

            Derma_Query(
                "Restore the original palpercy bodygroup colors?",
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


    net.Receive("palpercy_modify_entity", function()
        local ply = LocalPlayer()
        local ent = net.ReadEntity()

        if !IsValid(ply) then return end
        if !IsValid(ent) then return end

        palpercydrawfunction(ent, ent)
    end)


    properties.Add("ragdoll_custom_property_palpercy", {
        MenuLabel = "Edit Bodycolor",
        Order = 1000,
        MenuIcon = "icon16/color_wheel.png",

        Filter = function(self, ent, ply)
            if not IsValid(ent) then return false end
            if ent:GetModel() ~= "models/nick/pillarchaserecode/palpercy.mdl" then return false end

            return true
        end,

        Action = function(self, ent)
            palpercydrawfunction(self, ent)
        end,

        Receive = function(self, length, ply)
        end
    })

    hook.Add("PostDrawTranslucentRenderables", "palpercy_colorcode_pillarchase2recode", function()
        for _, ent in pairs(ents.FindByModel("models/nick/pillarchaserecode/palpercy.mdl")) do
            if not IsValid(ent) then continue end
            if ent:GetNoDraw() then continue end

            if not ent.CurrentlyBeingEdited_pc2_palpercy then
                for i = 0, 10 do
                    ent["palpercy_bodygroupcolor_" .. i] = {
                        ent:GetNW2Float("palpercy_bodygroupcolor_" .. i .. "R"),
                        ent:GetNW2Float("palpercy_bodygroupcolor_" .. i .. "G"),
                        ent:GetNW2Float("palpercy_bodygroupcolor_" .. i .. "B")
                    }
                end
            else
                ent.palpercy_bodygroupcolor_0 = ent.palpercy_bodygroupcolor_0 or palpercy_colors[0]
                ent.palpercy_bodygroupcolor_1 = ent.palpercy_bodygroupcolor_1 or palpercy_colors[1]
                ent.palpercy_bodygroupcolor_2 = ent.palpercy_bodygroupcolor_2 or palpercy_colors[2]
                ent.palpercy_bodygroupcolor_3 = ent.palpercy_bodygroupcolor_3 or palpercy_colors[3]
                ent.palpercy_bodygroupcolor_4 = ent.palpercy_bodygroupcolor_4 or palpercy_colors[4]
                ent.palpercy_bodygroupcolor_5 = ent.palpercy_bodygroupcolor_5 or palpercy_colors[5]
                ent.palpercy_bodygroupcolor_6 = ent.palpercy_bodygroupcolor_6 or palpercy_colors[6]
                ent.palpercy_bodygroupcolor_7 = ent.palpercy_bodygroupcolor_7 or palpercy_colors[7]
                ent.palpercy_bodygroupcolor_8 = ent.palpercy_bodygroupcolor_8 or palpercy_colors[8]
                ent.palpercy_bodygroupcolor_9 = ent.palpercy_bodygroupcolor_9 or palpercy_colors[9]
                ent.palpercy_bodygroupcolor_10 = ent.palpercy_bodygroupcolor_10 or palpercy_colors[10]
            end

            local bodygroups = {}

            for i = 0, 10 do
                bodygroups[i] = ent:GetBodygroup(i)
            end
            
            render.SetBlend(ent:GetColor().a / 255)

            -- PalPercyWhite
            render.SetColorModulation(unpack(ent.palpercy_bodygroupcolor_0))
            ent:DrawModel()
            ent:SetBodygroup(0, 1)

            -- PalPercyBlack
            render.SetColorModulation(unpack(ent.palpercy_bodygroupcolor_1))
            ent:DrawModel()
            ent:SetBodygroup(1, 1)

            -- PalPercyDarkerBlack
            render.SetColorModulation(unpack(ent.palpercy_bodygroupcolor_2))
            ent:DrawModel()
            ent:SetBodygroup(2, 1)

            -- PalPercyEndo
            render.SetColorModulation(unpack(ent.palpercy_bodygroupcolor_3))
            ent:DrawModel()
            ent:SetBodygroup(3, 1)

            -- PalPercyWires
            render.SetColorModulation(unpack(ent.palpercy_bodygroupcolor_4))
            ent:DrawModel()
            ent:SetBodygroup(4, 1)

            -- Collar
            render.SetColorModulation(unpack(ent.palpercy_bodygroupcolor_5))
            ent:DrawModel()
            ent:SetBodygroup(5, 1)

            -- Button
            render.SetColorModulation(unpack(ent.palpercy_bodygroupcolor_6))
            ent:DrawModel()
            ent:SetBodygroup(6, 1)

            -- Teeth
            render.SetColorModulation(unpack(ent.palpercy_bodygroupcolor_7))
            ent:DrawModel()
            ent:SetBodygroup(7, 1)

            -- screen
            render.SetColorModulation(unpack(ent.palpercy_bodygroupcolor_8))
            ent:DrawModel()
            ent:SetBodygroup(8, 1)

            -- PalPercyCuffs
            render.SetColorModulation(unpack(ent.palpercy_bodygroupcolor_9))
            ent:DrawModel()
            ent:SetBodygroup(9, 1)

            -- PalPercyCuffs
            render.SetColorModulation(unpack(ent.palpercy_bodygroupcolor_10))
            ent:DrawModel()
            ent:SetBodygroup(10, 1)

            render.SetColorModulation(1, 1, 1)
            render.SetBlend(1)

            for i = 0, 10 do
                ent:SetBodygroup(i, bodygroups[i])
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
    end

    hook.Add("PostDrawTranslucentRenderables", "palpercyRing_pcr_nick", function()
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

        if ent:GetNW2Bool("PalPercy_pcr_bool") then else return end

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

        ent.PalPercy_wireterror_bool_lerp = ent.PalPercy_wireterror_bool_lerp and Lerp(FrameTime()*9, ent.PalPercy_wireterror_bool_lerp, ent:GetNW2Bool("PalPercy_wireterror_bool") and 1 or 0) or 0
        if ent.PalPercy_wireterror_bool_lerp <= 0.02 then return end
        if not IsValid(previewModel) then return end

        local alpha = 175 * ent.PalPercy_wireterror_bool_lerp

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



    hook.Add("PreDrawOutlines_nick_base", "palpercy_colorcode_pillarchase2recode", function()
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

        if ent:GetNW2Bool("PalPercy_pcr_bool") then 
            local EntityTable1 = {}
            local EntityTable2 = {}

            for i, ent2 in ipairs(ents.FindByClass("pcr_palpercy_trap")) do
                if ent2 == ent:GetNW2Entity("closestent_palpercy_pillarchase") then continue end

                if ent2:GetNW2Entity("palpercy_trap_entitty") then table.insert(EntityTable1, ent2:GetNW2Entity("palpercy_trap_entitty")) end
                table.insert(EntityTable1, ent2)
            end

            for i,ent2 in ipairs(entityTable_pillarchase_recode()) do
                if ent2:GetNW2Float("palpercy_minion_highlight") > CurTime() or ent2:GetNW2Float("PalPercy_Toy_count_indcator") >= CurTime() or ent2:GetNWFloat("PalPercy_trap_slowdown") >= CurTime() then table.insert(EntityTable2, ent2) end
            end

            if #EntityTable1 > 0 then
                nick_base_halo.Add( EntityTable1, Color(255,255,255,255), 1, true )
            end
            if #EntityTable2 > 0 then
                nick_base_halo.Add( EntityTable2, Color(0,255,0,255), 1, true )
            end

            if IsValid(ent:GetNW2Entity("closestent_palpercy_pillarchase")) then
                nick_base_halo.Add( {ent:GetNW2Entity("closestent_palpercy_pillarchase")}, Color(0,255,0,255), 1, true )
            end
        end
        
        if IsValid(ent:GetNW2Entity("npc_drg_pcr2_tamabruti")) then
            nick_base_halo.Add( {ent:GetNW2Entity("npc_drg_pcr2_tamabruti")}, Color(255,255,0,255), 1, true )
        end
        
        if IsValid(ent:GetNW2Entity("npc_drg_pcr2_tamaroachi")) then
            nick_base_halo.Add( {ent:GetNW2Entity("npc_drg_pcr2_tamaroachi")}, Color(0,0,255,255), 1, true )
        end
        
        if IsValid(ent:GetNW2Entity("npc_drg_pcr2_tamalanki")) then
            nick_base_halo.Add( {ent:GetNW2Entity("npc_drg_pcr2_tamalanki")}, Color(255,0,0,255), 1, true )
        end
        
        if IsValid(ent:GetNW2Entity("npc_drg_pcr2_tamaOpti")) then
            nick_base_halo.Add( {ent:GetNW2Entity("npc_drg_pcr2_tamaOpti")}, Color(0,255,0,255), 1, true )
        end
            
    end)
end




local preservedmats = {
    ["PalPercyTurboTime"] = Material("icons/pillarchase/PalPercyTurboTime.png"),
    ["PalPercyTogetherForever"] = Material("icons/pillarchase/PalPercyTogetherForever.png"),
    ["PalPercyWireTerror"] = Material("icons/pillarchase/PalPercyWireTerror.png"),
    ["vignete"] = Material("icons/pillarchase/vignete.png"),
}

pk_pills.register('pill_pillarchaserecode_palpercy', {

    printName='Pal Percy',
    pc2_recode_pill = true,
    model="models/nick/pillarchaserecode/palpercy.mdl",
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
            TurboTime1="TurboTime1",
            TurboTime2="TurboTime2",
            TogetherForever="TogetherForever",
            WireTerror="WireTerror",
        },
        animrates={
            walk= function(ent)
                if ent:GetNW2Float("PalPercy_TurboTime_speedboost_duration") >= CurTime() then return 1.5 end
                if ent:GetNW2Float("PalPercy_TurboTime_overcharge_duration") >= CurTime() then return 1.5 end
                return 1
            end,
            run= function(ent)
                if ent:GetNW2Float("PalPercy_TurboTime_speedboost_duration") >= CurTime() then return 1.75 end
                if ent:GetNW2Float("PalPercy_TurboTime_overcharge_duration") >= CurTime() then return 1.75 end
                return 1.175
            end,
        },
        ShouldMoveRotate_lerpspeed={
            TogetherForever= function(ent) 
                return 15
            end,
            WireTerror= function(ent) 
                return 15
            end,
        },
        ShouldMoveRotate={
            TogetherForever= function(ent) 
                if ent:GetNW2Float("palpercy_shouldturnaround") >= CurTime() then
                    return 'shiftlock'
                end
            end,
            WireTerror= function(ent) 
                if ent:GetNW2Float("palpercy_shouldturnaround") >= CurTime() then
                    return 'shiftlock'
                end
            end,
            idle= function(ent) 
                if ent:GetPillUser():IsOnGround() then
                    return 'notanything'
                else
                    return 'notshftlock'
                end
            end,
            run= function(ent)
                return 'notshftlock'
            end,
            walk= function(ent)
                return 'notshftlock'
            end,
        },

        ShouldAlternate={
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
        local should = ent:GetNW2Float("PalPercy_TurboTime_overchargecam") >= CurTime() or ent:GetNW2Float("PalPercy_TurboTime_overcharge_duration") >= CurTime()
        ent.palpercy_overchargefov = ent.palpercy_overchargefov and Lerp(FrameTime()*4, ent.palpercy_overchargefov, should and 1 or 0) or 0
        basetable['fov'] = basetable['fov'] + 10 * ent.palpercy_overchargefov
        basetable['dist'] = basetable['dist'] - 10 * ent.palpercy_overchargefov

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
                return preservedmats["PalPercyTurboTime"]
            end,
            keybind = function(uselessvar,ply,ent)
                local input2 = ply:GetInfoNum("Nickpills_pillarchase_palpercy_keybind_TurboTime", KEY_R)
                local name = input.GetKeyName(input2)
                return string.upper(name)
            end,
            cooldown = function(uselessvar,ply,ent)
                return ent:GetNW2Float("palpercy_Turbotime_cd")
            end,
            maximumcooldown = function(uselessvar,ply,ent)
                return ent:GetNWFloat("palpercy_Turbotime_cd_duration")
            end,
            InUse = function(ply,ent)
                return ent:GetNW2Float("PalPercy_TurboTime_overcharge_duration") >= CurTime() or ent:GetNW2Float("PalPercy_TurboTime_terrors_overcharge_duration") >= CurTime()
            end,
            Name = "Turbo Time",
            survivor = false,
            font = "CreditsText",
        },
        [2] = {
            shouldappear = function(e,uselessvar,ply,ent)
                return true
            end,
            icons = function(uselessvar,ply,ent)
                return preservedmats["PalPercyTogetherForever"]
            end,
            keybind = function(uselessvar,ply,ent)
                local input2 = ply:GetInfoNum("Nickpills_pillarchase_palpercy_keybind_TogetherForever", KEY_R)
                local name = input.GetKeyName(input2)
                return string.upper(name)
            end,
            cooldown = function(uselessvar,ply,ent)
                return ent:GetNW2Float("palpercy_TogetherForever_cd")
            end,
            maximumcooldown = function(uselessvar,ply,ent)
                return ent:GetNWFloat("palpercy_TogetherForever_cd_duration")
            end,
            InUse = function(ply,ent)
                return ent:GetNW2Float("TogetherForever_duration_palpercy") >= CurTime()
            end,
            Name = "Together Forever",
        },
        [3] = {
            shouldappear = function(e,uselessvar,ply,ent)
                return true
            end,
            icons = function(uselessvar,ply,ent)
                return preservedmats["PalPercyWireTerror"]
            end,
            keybind = function(uselessvar,ply,ent)
                local input2 = ply:GetInfoNum("Nickpills_pillarchase_palpercy_keybind_WirrorTerror", KEY_F)
                local name = input.GetKeyName(input2)
                return string.upper(name)
            end,
            cooldown = function(uselessvar,ply,ent)
                return ent:GetNW2Float("palpercy_WirrorTerror_cd")
            end,
            maximumcooldown = function(uselessvar,ply,ent)
                return ent:GetNWFloat("palpercy_WirrorTerror_cd_duration")
            end,
            InUse = function(ply,ent)
                return ent:GetNW2Float("WireTerror_duration_palpercy") >= CurTime()
            end,
            Name = "Wirror Terror",
        },
    },

    gentoi_basepill_event = function(ply, ent, event)
        if event == "Step" then
            local sequence = ent:GetPuppet():GetSequence()
            local animName = ent:GetPuppet():GetSequenceName(sequence)

            Gentoi_AdvancedPillSound(
                {
                    stringe = "pillarchaserecode/palpercy/Step"..math.random(1,2)..".wav",
                    pitchPercent = 100,
                    volume = 0.4,
                    soundLevel = 90
                },
                ent
            )
        end
    end,

    nick_pcr_basepill_vignete = {
        ["overcharge_vignete"] = {
            ["Active"] = function(e,ply,ent)
                local should = ent:GetNW2Float("PalPercy_TurboTime_overchargecam") >= CurTime() or ent:GetNW2Float("PalPercy_TurboTime_overcharge_duration") >= CurTime()
                ent.palpercy_overcharge_UI = ent.palpercy_overcharge_UI and Lerp(FrameTime()*4, ent.palpercy_overcharge_UI, should and 1 or 0) or 0
                return ent:GetNW2Float("PalPercy_TurboTime_overchargecam") >= CurTime() or ent:GetNW2Float("PalPercy_TurboTime_overcharge_duration") >= CurTime()
            end,
            ["Factor"] = function(e,ply,ent)
                return ent.palpercy_overcharge_UI or 0
            end,
            ["Color"] = function(e,ply,ent)
                return Color(255, 255, 0, 165)
            end,
        }
    },

    gentoi_basepill_uifunction_drawfunction=function(ply,ent,puppet)
        if ent.palpercy_overcharge_UI and ent.palpercy_overcharge_UI >= 0.01 then

            local screenW, screenH = ScrW(), ScrH()
            local segments = 30
            local thickness = 2
            local flicker = math.random(1, 3)

            if flicker == 1 then return end

            surface.SetDrawColor(255, 255, 0, 255*ent.palpercy_overcharge_UI)

            for side = 1, 4 do

                for i = 1, 6 do

                    local startpos
                    local endpos

                    if side == 1 then
                        startpos = Vector(math.random(0, screenW), 0, 0)
                        endpos = Vector(startpos.x + math.random(-100, 100), math.random(30, 120), 0)

                    elseif side == 2 then
                        startpos = Vector(screenW, math.random(0, screenH), 0)
                        endpos = Vector(screenW - math.random(30, 120), startpos.y + math.random(-100, 100), 0)

                    elseif side == 3 then
                        startpos = Vector(math.random(0, screenW), screenH, 0)
                        endpos = Vector(startpos.x + math.random(-100, 100), screenH - math.random(30, 120), 0)

                    else
                        startpos = Vector(0, math.random(0, screenH), 0)
                        endpos = Vector(math.random(30, 120), startpos.y + math.random(-100, 100), 0)
                    end

                    local previous = startpos

                    for segment = 1, segments do

                        local progress = segment / segments

                        local pos = LerpVector(progress, startpos, endpos)

                        pos.x = pos.x + math.random(-15, 15)
                        pos.y = pos.y + math.random(-15, 15)

                        surface.DrawLine(previous.x, previous.y, pos.x, pos.y)

                        previous = pos

                    end

                    surface.DrawLine(previous.x, previous.y, endpos.x, endpos.y)

                end

            end
        end


        local ent2 = ent:GetNW2Entity("closestent_palpercy_pillarchase")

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

            local input2 = ply:GetInfoNum("Nickpills_pillarchase_palpercy_keybind_ActivateWirror", KEY_T)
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

    end,

    gentoi_basepill_settingsinit = function(ply, ent)
        ent.nick_pc2_settingsapplied_state1 = 1
        if SERVER then

            ent.Nickpills_pillarchase_palpercy_health_palpercy = GetConVar("Nickpills_pillarchase_palpercy_health_palpercy"):GetFloat()

            -- base stats
            ent.Nickpills_pillarchase_palpercy_walk_normal = GetConVar("Nickpills_pillarchase_palpercy_walk_normal"):GetFloat()
            ent.Nickpills_pillarchase_palpercy_run_normal = GetConVar("Nickpills_pillarchase_palpercy_run_normal"):GetFloat()
            ent.Nickpills_pillarchase_palpercy_crawl_normal = GetConVar("Nickpills_pillarchase_palpercy_crawl_normal"):GetFloat()
            ent.Nickpills_pillarchase_palpercy_jumppower_normal = GetConVar("Nickpills_pillarchase_palpercy_jumppower_normal"):GetFloat()

            -- speed boost stats
            ent.Nickpills_pillarchase_palpercy_walk_speedboost = GetConVar("Nickpills_pillarchase_palpercy_walk_speedboost"):GetFloat()
            ent.Nickpills_pillarchase_palpercy_run_speedboost = GetConVar("Nickpills_pillarchase_palpercy_run_speedboost"):GetFloat()
            ent.Nickpills_pillarchase_palpercy_crawl_speedboost = GetConVar("Nickpills_pillarchase_palpercy_crawl_speedboost"):GetFloat()
            ent.Nickpills_pillarchase_palpercy_jumppower_speedboost = GetConVar("Nickpills_pillarchase_palpercy_jumppower_speedboost"):GetFloat()

            -- overcharged stats
            ent.Nickpills_pillarchase_palpercy_walk_overcharged = GetConVar("Nickpills_pillarchase_palpercy_walk_overcharged"):GetFloat()
            ent.Nickpills_pillarchase_palpercy_run_overcharged = GetConVar("Nickpills_pillarchase_palpercy_run_overcharged"):GetFloat()
            ent.Nickpills_pillarchase_palpercy_crawl_overcharged = GetConVar("Nickpills_pillarchase_palpercy_crawl_overcharged"):GetFloat()
            ent.Nickpills_pillarchase_palpercy_jumppower_overcharged = GetConVar("Nickpills_pillarchase_palpercy_jumppower_overcharged"):GetFloat()

            -- damage stats
            ent.Nickpills_pillarchase_palpercy_Damage_m1_normal = GetConVar("Nickpills_pillarchase_palpercy_Damage_m1_normal"):GetFloat()
            ent.Nickpills_pillarchase_palpercy_Damage_wirrorterror_damage = GetConVar("Nickpills_pillarchase_palpercy_Damage_wirrorterror_damage"):GetFloat()

            -- Turbo Time
            ent.Nickpills_pillarchase_palpercy_TurboTime_canuse = GetConVar("Nickpills_pillarchase_palpercy_TurboTime_canuse"):GetBool()
            ent.Nickpills_pillarchase_palpercy_TurboTime_EmpowerSelf_canuse = GetConVar("Nickpills_pillarchase_palpercy_TurboTime_EmpowerSelf_canuse"):GetBool()
            ent.Nickpills_pillarchase_palpercy_TurboTime_EmpowerTamaTerrors_canuse = GetConVar("Nickpills_pillarchase_palpercy_TurboTime_EmpowerTamaTerrors_canuse"):GetBool()
            ent.Nickpills_pillarchase_palpercy_TurboTime_EmpowerSelf_duration = GetConVar("Nickpills_pillarchase_palpercy_TurboTime_EmpowerSelf_duration"):GetFloat()
            ent.Nickpills_pillarchase_palpercy_TurboTime_EmpowerTamaTerrors_duration = GetConVar("Nickpills_pillarchase_palpercy_TurboTime_EmpowerTamaTerrors_duration"):GetFloat()
            ent.Nickpills_pillarchase_palpercy_TurboTime_cd = GetConVar("Nickpills_pillarchase_palpercy_TurboTime_cd"):GetFloat()

            -- Together Forever
            ent.Nickpills_pillarchase_palpercy_TogetherForever_canuse = GetConVar("Nickpills_pillarchase_palpercy_TogetherForever_canuse"):GetBool()
            ent.Nickpills_pillarchase_palpercy_TogetherForever_shouldspeedboost = GetConVar("Nickpills_pillarchase_palpercy_TogetherForever_shouldspeedboost"):GetBool()
            ent.Nickpills_pillarchase_palpercy_TogetherForever_speedboost = GetConVar("Nickpills_pillarchase_palpercy_TogetherForever_speedboost"):GetFloat()
            ent.Nickpills_pillarchase_palpercy_TogetherForever_cd = GetConVar("Nickpills_pillarchase_palpercy_TogetherForever_cd"):GetFloat()
            ent.Nickpills_pillarchase_palpercy_TogetherForever_grabdistance = GetConVar("Nickpills_pillarchase_palpercy_TogetherForever_grabdistance"):GetFloat()

            -- Wire Terror
            ent.Nickpills_pillarchase_palpercy_WireTerror_canuse = GetConVar("Nickpills_pillarchase_palpercy_WireTerror_canuse"):GetBool()
            ent.Nickpills_pillarchase_palpercy_WireTerror_shouldspeedboost = GetConVar("Nickpills_pillarchase_palpercy_WireTerror_shouldspeedboost"):GetBool()
            ent.Nickpills_pillarchase_palpercy_WireTerror_speedboost_duration = GetConVar("Nickpills_pillarchase_palpercy_WireTerror_speedboost_duration"):GetFloat()
            ent.Nickpills_pillarchase_palpercy_WireTerror_cd = GetConVar("Nickpills_pillarchase_palpercy_WireTerror_cd"):GetFloat()
            ent.Nickpills_pillarchase_palpercy_WireTerror_lifetime_onground = GetConVar("Nickpills_pillarchase_palpercy_WireTerror_lifetime_onground"):GetFloat()
            ent.Nickpills_pillarchase_palpercy_WireTerror_lifetime_triggered = GetConVar("Nickpills_pillarchase_palpercy_WireTerror_lifetime_triggered"):GetFloat()
            ent.Nickpills_pillarchase_palpercy_WireTerror_lifetime_captured = GetConVar("Nickpills_pillarchase_palpercy_WireTerror_lifetime_captured"):GetFloat()

            -- pal percy tool
            ent.Nickpills_pillarchase_palpercy_palpercy_shoulddistribute = GetConVar("Nickpills_pillarchase_palpercy_palpercy_shoulddistribute"):GetBool()

            -- Bruti
            ent.Nickpills_pillarchase_palpercy_tamaerror_bruti_canspawn = GetConVar("Nickpills_pillarchase_palpercy_tamaerror_bruti_canspawn"):GetBool()

            -- roachi
            ent.Nickpills_pillarchase_palpercy_tamaerror_roachi_canspawn = GetConVar("Nickpills_pillarchase_palpercy_tamaerror_roachi_canspawn"):GetBool()

            -- lanki
            ent.Nickpills_pillarchase_palpercy_tamaerror_lanki_canspawn = GetConVar("Nickpills_pillarchase_palpercy_tamaerror_lanki_canspawn"):GetBool()

            -- opti
            ent.Nickpills_pillarchase_palpercy_tamaerror_opti_canspawn = GetConVar("Nickpills_pillarchase_palpercy_tamaerror_opti_canspawn"):GetBool()

        end
    end,

    gentoi_basepill_init=function(ply,ent,puppet)
        ent.formTable.gentoi_basepill_settingsinit(ply,ent,puppet)

        if SERVER then
            local health = ent.Nickpills_pillarchase_palpercy_health_palpercy or 100
            ply:SetMaxHealth(health)
            ply:SetHealth(health)
        end

        if SERVER then
            ent:SetNW2Bool("PalPercy_pcr_bool", true)
            ply:SetNW2String("gentoi_chasemusic_audio","pillarchaserecode/palpercy/PalPercyChaseMusic.wav")


            ply.Gentoi_AttacterCustomFunction = function(table1, table2)
                if !IsValid(ent) then return end

                local entityfall = table2[1]
                local dmg = table2[2]

                if not ent:GetNW2Bool("InSwing_agatha") then return end

                if entityfall:IsPlayer() or entityfall:IsNPC() or entityfall:IsNextBot() then else return end

                if !IsValid(entityfall) then return end
                if entityfall:Health() - dmg:GetDamage()*1 <= 0.1 then
                    dmg:SetDamage(0)
                    ent:PillAnim('KillAnim', 1)

                    Gentoi_AdvancedPillSound(
                        {
                            stringe = "pillarchaserecode/palpercy/killanim.wav",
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

                            timer.Simple(180/60, function() if !IsValid(ent) then return end
                                ent:SetNW2Float("palpercy_wire_stretch_kill", CurTime()+1)
                            end)

                            timer.Simple(186/60, function() if !IsValid(ent) then return end if !IsValid(jumpscare_entity) then return end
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
    end,

    nick_pcr_basepill_ui_activebars = {
        ["charge"] = {
            ["Name"] = "Overcharged",
            ["Active"] = function(e,ply,ent)
                return ent:GetNW2Float("PalPercy_TurboTime_overcharge_duration") >= CurTime()
            end,
            ["Factor"] = function(e,ply,ent)
             
                return Lerp((ent:GetNW2Float("PalPercy_TurboTime_overcharge_duration")-CurTime())/ent.Nickpills_pillarchase_palpercy_TurboTime_EmpowerSelf_duration or 20, 1, 0)
            end,
            ["Color"] = Color(255, 175, 0, 255),
        },
        ["chargeTerrors"] = {
            ["Name"] = "Powered",
            ["Active"] = function(e,ply,ent)
                return ent:GetNW2Float("PalPercy_TurboTime_terrors_overcharge_duration") >= CurTime()
            end,
            ["Factor"] = function(e,ply,ent)
                   

                return Lerp((ent:GetNW2Float("PalPercy_TurboTime_terrors_overcharge_duration")-CurTime())/ent.Nickpills_pillarchase_palpercy_TurboTime_EmpowerTamaTerrors_duration or 20, 1, 0)
            end,
            ["Color"] = Color(0, 255, 0, 255),
        },
    },

    gentoi_basepill_think = function(ply, ent)
        if not ent.nick_pc2_settingsapplied_state1 then return end

if CLIENT then
    if not ent.ClientSide_INitialize_eeddygar_agatha then 
        ent.ClientSide_INitialize_eeddygar_agatha = true
        local name = "agatha_soundHandeler_" .. ent:EntIndex()

        local snd = nil
        local sndRage = "pillarchaserecode/palpercy/laughing.wav"
        local sndDur = snd and (SoundDuration(snd) or 2) or nil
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

            if not IsValid(ply) then return end

            local dist = ply:GetPos():DistToSqr(ent:GetPos())
            local range = 4000 * 4000

            if dist <= range then

                local overcharge = ent:GetNW2Float("PalPercy_TurboTime_overcharge_duration")
                local stat1 = not (overcharge <= CurTime())

                if stat1 then

                    local rage = overcharge >= CurTime()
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

                    if currentSnd ~= nil and currentDur ~= nil then
                        if CurTime() >= ent.x2011xbreathing_next then

                            if ent.x2011xBreathingSound then
                                ent.x2011xBreathingSound:Stop()
                            end

                            ent.x2011xBreathingSound = CreateSound(ent, currentSnd)
                            ent.x2011xBreathingSound:PlayEx(2, 100)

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
            ent:SetNW2Float("Nickpills_pillarchase_palpercy_TogetherForever_grabdistance", ent.Nickpills_pillarchase_palpercy_TogetherForever_grabdistance)
            ent:SetNW2Float("Nickpills_pillarchase_palpercy_TurboTime_EmpowerSelf_duration", ent.Nickpills_pillarchase_palpercy_TurboTime_EmpowerSelf_duration)
            ent:SetNW2Float("Nickpills_pillarchase_palpercy_TogetherForever_grabdistance", ent.Nickpills_pillarchase_palpercy_TogetherForever_grabdistance)
        else
            ent.Nickpills_pillarchase_palpercy_TogetherForever_grabdistance = ent:GetNW2Float("Nickpills_pillarchase_palpercy_TogetherForever_grabdistance")
            ent.Nickpills_pillarchase_palpercy_TurboTime_EmpowerSelf_duration = ent:GetNW2Float("Nickpills_pillarchase_palpercy_TurboTime_EmpowerSelf_duration")
            ent.Nickpills_pillarchase_palpercy_TurboTime_EmpowerTamaTerrors_duration = ent:GetNW2Float("Nickpills_pillarchase_palpercy_TurboTime_EmpowerTamaTerrors_duration")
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



            if ent:GetNW2Float("palpercy_terbotime_pc2_fast") >= CurTime() then
                if not ent.palpercy_terbotime_pc2_bool1 then
                    ent.palpercy_terbotime_pc2_bool1 = true
                    local puppet = ent:GetPuppet()

                    if IsValid(puppet) then
                        local effectdata = EffectData()
                        effectdata:SetEntity(puppet)
                        effectdata:SetOrigin(puppet:GetPos())
                        effectdata:SetScale(2)

                        util.Effect("palpercy_terbotime_pc2", effectdata)
                    end
                end
            else
                if ent.palpercy_terbotime_pc2_bool1 then
                    ent.palpercy_terbotime_pc2_bool1 = false
                end
            end

            if ent:GetNW2Float("palpercy_terbotime_pc2_slow") >= CurTime() then
                if not ent.palpercy_terbotime_pc2_bool2 then
                    ent.palpercy_terbotime_pc2_bool2 = true
                    local puppet = ent:GetPuppet()

                    if IsValid(puppet) then
                        local effectdata = EffectData()
                        effectdata:SetEntity(puppet)
                        effectdata:SetOrigin(puppet:GetPos())
                        effectdata:SetScale(1)

                        util.Effect("palpercy_terbotime_pc2", effectdata)
                    end
                end
            else
                if ent.palpercy_terbotime_pc2_bool2 then
                    ent.palpercy_terbotime_pc2_bool2 = false
                end
            end

            if ent:GetNW2Float("palpercy_shockwave_pc2") >= CurTime() then
                if not ent.palpercy_terbotime_pc2_bool3 then
                    ent.palpercy_terbotime_pc2_bool3 = true
                    local puppet = ent:GetPuppet()

                    if IsValid(puppet) then
                        local effectdata = EffectData()
                        effectdata:SetOrigin(puppet:GetPos())
                        effectdata:SetScale(1)

                        util.Effect("palpercy_shockwave_pc2", effectdata)
                    end
                end
            else
                if ent.palpercy_terbotime_pc2_bool3 then
                    ent.palpercy_terbotime_pc2_bool3 = false
                end
            end

            if ent:GetNW2Float("palpercy_shockwave_pc4") >= CurTime() then
                if not ent.palpercy_terbotime_pc2_bool4 then
                    ent.palpercy_terbotime_pc2_bool4 = true
                    local puppet = ent:GetPuppet()

                    if IsValid(puppet) then
                        local effectdata = EffectData()
                        effectdata:SetOrigin(ent:GetNW2Vector("palpercy_shockwave_pc4_spawnpos"))
                        effectdata:SetScale(1)

                        util.Effect("palpercy_shockwave_pc2", effectdata)
                    end
                end
            else
                if ent.palpercy_terbotime_pc2_bool4 then
                    ent.palpercy_terbotime_pc2_bool4 = false
                end
            end

            if ent:GetNW2Float("palpercy_wire_stretch") >= CurTime() then
                if not ent.palpercy_wire_stretch_bool then
                    ent.palpercy_wire_stretch_bool = true
                    local puppet = ent:GetPuppet()

                    if IsValid(puppet) then
                        local startpos = ent:GetPos()+Vector(0,0,40) + ent:GetPuppet():GetForward()*20
                        local endpos = startpos + ent:GetPuppet():GetForward()*ent.Nickpills_pillarchase_palpercy_TogetherForever_grabdistance or 900

                        local tr = util.TraceLine({
                            start = startpos,
                            endpos = endpos,
                            filter = function(ent2)
                                return not (ent2:IsPlayer() or ent2:IsNPC() or ent2:IsNextBot())
                            end
                        })

                        if tr.Hit then
                            endpos = tr.HitPos
                        end

                        ent:GetPuppet():SetNW2Vector("palpercy_wire_position", endpos)

                        local effectdata = EffectData()

                        effectdata:SetStart(endpos)
                        effectdata:SetOrigin(startpos)
                        effectdata:SetEntity(ent:GetPuppet())

                        util.Effect("palpercy_wire_stretch", effectdata)
                    end
                end
            else
                if ent.palpercy_wire_stretch_bool then
                    ent.palpercy_wire_stretch_bool = false
                end
            end
            if ent:GetNW2Float("palpercy_wire_stretch_kill") >= CurTime() then

                local puppet = ent:GetPuppet()
                local attachment = puppet:LookupAttachment("Camera")

                if attachment > 0 then
                    local attachmentData = puppet:GetAttachment(attachment)

                    if attachmentData then
                        puppet:SetNW2Vector("palpercy_wire_position", attachmentData.Pos)
                    end
                end

                if not ent.palpercy_wire_stretch_kill_bool then
                    ent.palpercy_wire_stretch_kill_bool = true
                    local puppet = ent:GetPuppet()

                    if IsValid(puppet) then
                        local startpos = ent:GetPos()+Vector(0,0,40) + ent:GetPuppet():GetForward()*20
                        local endpos = startpos + ent:GetPuppet():GetForward()*900

                        local effectdata = EffectData()

                        effectdata:SetStart(endpos)
                        effectdata:SetOrigin(startpos)
                        effectdata:SetEntity(ent:GetPuppet())

                        util.Effect("palpercy_wire_stretch", effectdata)
                    end
                end
            else
                if ent.palpercy_wire_stretch_kill_bool then
                    ent.palpercy_wire_stretch_kill_bool = false
                end
            end
        end
        if SERVER then
            if SERVER then
                if ent.Nickpills_pillarchase_palpercy_palpercy_shoulddistribute then
                    for _, ent2 in ipairs(player.GetAll()) do
                        if ent2:Health() >= 0.1 then
                            if ent2 == ply then continue end
                            if ent2:IsPlayer() and ent2:Team() == TEAM_SPECTATOR then continue end
                            if bit.band(ent2:GetFlags(), FL_NOTARGET) ~= 0 then continue end

                            if not ConsideredAsEnemy_basepills(ply, ent, ent2) then continue end

                            if not ent2:HasWeapon("pcr_palpercy_toy") then
                                ent2:Give("pcr_palpercy_toy")
                            end
                        end
                    end
                end

                if DrGBase then
                    if !IsValid(ent:GetNW2Entity("npc_drg_pcr2_tamabruti")) and ent.Nickpills_pillarchase_palpercy_tamaerror_bruti_canspawn then
                        local prop = ents.Create("npc_drg_pcr2_tamabruti")
                        prop:SetPos(ply:GetPos() + Vector(0,0,1))
                        prop:Spawn()
                        prop:Activate()
                        prop:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
                        ent:SetNW2Entity("npc_drg_pcr2_tamabruti", prop)
                        prop:SetNW2Entity("palpercyowner", ply)
                        prop:SetNW2Entity("palpercyowner_ent", ent)
                        ent:DeleteOnRemove(prop)
                    end
                    if !IsValid(ent:GetNW2Entity("npc_drg_pcr2_tamaroachi")) and ent.Nickpills_pillarchase_palpercy_tamaerror_roachi_canspawn then
                        local prop = ents.Create("npc_drg_pcr2_tamaroachi")
                        prop:SetPos(ply:GetPos() + Vector(0,0,1))
                        prop:Spawn()
                        prop:Activate()
                        prop:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
                        ent:SetNW2Entity("npc_drg_pcr2_tamaroachi", prop)
                        prop:SetNW2Entity("palpercyowner", ply)
                        prop:SetNW2Entity("palpercyowner_ent", ent)
                        ent:DeleteOnRemove(prop)
                    end
                    if !IsValid(ent:GetNW2Entity("npc_drg_pcr2_tamalanki")) and ent.Nickpills_pillarchase_palpercy_tamaerror_lanki_canspawn then
                        local prop = ents.Create("npc_drg_pcr2_tamalanki")
                        prop:SetPos(ply:GetPos() + Vector(0,0,1))
                        prop:Spawn()
                        prop:Activate()
                        prop:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
                        ent:SetNW2Entity("npc_drg_pcr2_tamalanki", prop)
                        prop:SetNW2Entity("palpercyowner", ply)
                        prop:SetNW2Entity("palpercyowner_ent", ent)
                        ent:DeleteOnRemove(prop)
                    end
                    if !IsValid(ent:GetNW2Entity("npc_drg_pcr2_tamaOpti")) and ent.Nickpills_pillarchase_palpercy_tamaerror_opti_canspawn then
                        local prop = ents.Create("npc_drg_pcr2_tamaOpti")
                        prop:SetPos(ply:GetPos() + Vector(0,0,1))
                        prop:Spawn()
                        prop:Activate()
                        prop:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
                        ent:SetNW2Entity("npc_drg_pcr2_tamaOpti", prop)
                        prop:SetNW2Entity("palpercyowner", ply)
                        prop:SetNW2Entity("palpercyowner_ent", ent)
                        ent:DeleteOnRemove(prop)
                    end
                end
            end

            local puppet = ent:GetPuppet()
            local speed = {
                ['walk'] = ent.Nickpills_pillarchase_palpercy_walk_normal,
                ['run'] = ent.Nickpills_pillarchase_palpercy_run_normal,
                ['ducked'] = ent.Nickpills_pillarchase_palpercy_crawl_normal,
                ['jumppower'] = ent.Nickpills_pillarchase_palpercy_jumppower_normal
            }

            if ent:GetNW2Float("PalPercy_TurboTime_speedboost_duration") >= CurTime() then
                speed['walk'] = ent.Nickpills_pillarchase_palpercy_walk_speedboost
                speed['run'] = ent.Nickpills_pillarchase_palpercy_run_speedboost
                speed['ducked'] = ent.Nickpills_pillarchase_palpercy_crawl_speedboost
                speed['jumppower'] = ent.Nickpills_pillarchase_palpercy_jumppower_speedboost
            end
            
            if ent:GetNW2Float("PalPercy_TurboTime_overcharge_duration") >= CurTime() then
                if not ent.PalPercy_TurboTime_overcharge_duration_bool then
                    ent.PalPercy_TurboTime_overcharge_duration_bool = true
                end
                speed['walk'] = ent.Nickpills_pillarchase_palpercy_walk_overcharged
                speed['run'] = ent.Nickpills_pillarchase_palpercy_run_overcharged
                speed['ducked'] = ent.Nickpills_pillarchase_palpercy_crawl_overcharged
                speed['jumppower'] = ent.Nickpills_pillarchase_palpercy_jumppower_overcharged
            else
                if ent.PalPercy_TurboTime_overcharge_duration_bool then
                    ent.PalPercy_TurboTime_overcharge_duration_bool = false

                    local cd = ent.Nickpills_pillarchase_palpercy_TurboTime_cd
                    ent:SetNW2Float("palpercy_Turbotime_cd", CurTime() + cd)
                    ent:SetNWFloat("palpercy_Turbotime_cd_duration", cd)
                end
            end
            
            if ent:GetNW2Float("PalPercy_TurboTime_terrors_overcharge_duration") >= CurTime() then
                if not ent.PalPercy_TurboTime_terrors_overcharge_duration_bool then
                    ent.PalPercy_TurboTime_terrors_overcharge_duration_bool = true
                end
            else
                if ent.PalPercy_TurboTime_terrors_overcharge_duration_bool then
                    ent.PalPercy_TurboTime_terrors_overcharge_duration_bool = false

                    local cd = ent.Nickpills_pillarchase_palpercy_TurboTime_cd
                    ent:SetNW2Float("palpercy_Turbotime_cd", CurTime() + cd)
                    ent:SetNWFloat("palpercy_Turbotime_cd_duration", cd)
                end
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

                local attackPos = ent:GetPuppet():GetPos() + ent:GetPuppet():GetUp()*40 + ent:GetPuppet():GetForward()*35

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


            local closestent = nil
            local closestdistance = math.huge
            local aimpos = ply:GetShootPos()
            local aimvector = ply:GetAimVector()
            local maxangle = 20

            for i, ent2 in ipairs(ents.FindByClass("pcr_palpercy_trap")) do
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
                                closestdistance = cursordistance
                                closestent = ent2
                            end
                        end
                    end
                end
            end

            ent:SetNW2Entity("closestent_palpercy_pillarchase", closestent)

        end
    end,


    GentoiDisablePlayerMovement = function(ply, ent, mv, cmd)
        if ent:GetNW2Float("palpercy_dontmove_ability") >= CurTime() then
            mv:SetForwardSpeed(0)
            mv:SetSideSpeed(0)
            mv:SetUpSpeed(0)
        end
    end,

    Gentoiclientsidemovement = function(ply, ent, cmd)
        if ent:GetNW2Float("palpercy_dontmove_ability") >= CurTime() then
            cmd:ClearMovement()
        end
    end,
    
    nick_pcr_basepill_ui_alternativesicons = {
        ["TurboTimeSelect"] = {
            ["Active"] = function(e,ply,ent)
                return ent:GetNW2Bool("PalPercy_turbotime_selection_bool")
            end,
            ["Left Click"] = {
                shouldappear = function(e,uselessvar,ply,ent)
                    return true
                end,
                Name = "Empower Self",
            },
            ["Right Click"] = {
                shouldappear = function(e,uselessvar,ply,ent)
                    return true
                end,
                Name = "Empower TamaTerrors",
            }
        },
        ["wireterror"] = {
            ["Active"] = function(e,ply,ent)
                return ent:GetNW2Bool("PalPercy_wireterror_bool")
            end,
            ["Left Click"] = {
                shouldappear = function(e,uselessvar,ply,ent)
                    return true
                end,
                Name = "Deploy",
            },
            ["Right Click"] = {
                shouldappear = function(e,uselessvar,ply,ent)
                    return true
                end,
                Name = "Cancel",
            }
        },
    },

    gentoi_basepill_buttondown = function(ply,ent,button)
        local puppet = ent:GetPuppet()

        if button == ply:GetInfoNum("Nickpills_pillarchase_keybind_changecolor", KEY_0) then
            if SERVER then
                if ply:IsPlayer() then
                    net.Start("palpercy_modify_entity")
                    net.WriteEntity(ent:GetPuppet())
                    net.Send(ply)
                else
                    if ply:IsPossessed() then
                        net.Start("palpercy_modify_entity")
                        net.WriteEntity(ent:GetPuppet())
                        net.Send(ply:GetPossessor())
                    end
                end
            end
        end

        if button == ply:GetInfoNum("Nickpills_pillarchase_palpercy_keybind_ActivateWirror", KEY_T) then
            if IsValid(ent:GetNW2Entity("closestent_palpercy_pillarchase")) then 
                ent:GetNW2Entity("closestent_palpercy_pillarchase"):Activatepc2()
                return
            end
        end

        if button == 107 then
            if not ent.Nickpills_pillarchase_palpercy_TurboTime_EmpowerSelf_canuse then return end
            if ent:GetNW2Bool("PalPercy_turbotime_selection_bool") then
                ent:SetNW2Bool("PalPercy_turbotime_selection_bool", false)

                local dur = puppet:SequenceDuration(puppet:LookupSequence("TurboTime1"))
                ent:SetNW2Float("palpercy_dontmove_ability", CurTime() + dur)

                if SERVER then
                    ent:PillAnim("TurboTime1")
                end
                
                Gentoi_AdvancedPillSound(
                    {
                        stringe = "pillarchaserecode/palpercy/ChargeUp1.wav",
                        pitchPercent = 100,
                        volume = 2,
                        soundLevel = 90
                    },
                    ent
                )

                ent:SetNW2Float("palpercy_terbotime_pc2_fast", CurTime() + dur-0.1)


                timer.Simple(dur-1.1,function() if !IsValid(ent) then return end
                    ent:SetNW2Float("PalPercy_TurboTime_overchargecam", CurTime() + 3)
                end)

                timer.Simple(dur,function() if !IsValid(ent) then return end
                    ent:SetNW2Float("PalPercy_TurboTime_overcharge_duration", CurTime() + ent.Nickpills_pillarchase_palpercy_TurboTime_EmpowerSelf_duration)
                    ent:SetNW2Float("PalPercy_TurboTime_overchargecam", 0)
                end)

                return
            end
        end
            
        if button == 108 then
            if not ent.Nickpills_pillarchase_palpercy_TurboTime_EmpowerTamaTerrors_canuse then return end
            if ent:GetNW2Bool("PalPercy_turbotime_selection_bool") then
                ent:SetNW2Bool("PalPercy_turbotime_selection_bool", false)

                local dur = puppet:SequenceDuration(puppet:LookupSequence("TurboTime2"))
                ent:SetNW2Float("palpercy_dontmove_ability", CurTime() + dur)

                if SERVER then
                    ent:PillAnim("TurboTime2")
                end

                Gentoi_AdvancedPillSound(
                    {
                        stringe = "pillarchaserecode/palpercy/empower.wav",
                        pitchPercent = 100,
                        volume = 1,
                        soundLevel = 90
                    },
                    ent
                )

                ent:SetNW2Float("palpercy_terbotime_pc2_slow", CurTime() + dur-0.1)

                timer.Simple(dur,function() if !IsValid(ent) then return end
                    ent:SetNW2Float("PalPercy_TurboTime_terrors_overcharge_duration", CurTime() + ent.Nickpills_pillarchase_palpercy_TurboTime_EmpowerTamaTerrors_duration)
                    ent:SetNW2Float("PalPercy_TurboTime_overchargecam", 0)
                end)

                
                return
            end
        end

        if button == 107 then
            if ent:GetNW2Bool("PalPercy_wireterror_bool") then
                ent:SetNW2Bool("PalPercy_wireterror_bool", false)

                local dur = puppet:SequenceDuration(puppet:LookupSequence("WireTerror"))
                ent:SetNW2Float("palpercy_dontmove_ability", CurTime() + dur)
                ent:SetNW2Float("palpercy_shouldturnaround", CurTime() + 0.6)
                ent:SetNW2Float("WireTerror_duration_palpercy", CurTime() + dur)

                if SERVER then
                    ent:PillAnim("WireTerror")
                end

                timer.Simple(dur-0.1, function()
                    if !IsValid(ent) then return end

                    local cd = ent.Nickpills_pillarchase_palpercy_WireTerror_cd
                    ent:SetNW2Float("palpercy_WirrorTerror_cd", CurTime() + cd)
                    ent:SetNWFloat("palpercy_WirrorTerror_cd_duration", cd)
                end)
                
                Gentoi_AdvancedPillSound(
                    {
                        stringe = "pillarchaserecode/palpercy/WireTerrorStart.wav",
                        pitchPercent = 160,
                        volume = 1,
                        soundLevel = 90
                    },
                    ent
                )

                local tr = util.TraceLine({
                    start = ply:GetShootPos(),
                    endpos = ply:GetShootPos() + ply:GetAimVector() * 10000,
                    filter = ply
                })
                timer.Simple(64/60, function()
                    if !IsValid(ent) then return end

                    if SERVER then
                        local prop = ents.Create("pcr_palpercy_trap")
                        prop:SetPos(tr.HitPos + Vector(0,0,1))
                        prop.OWNER_player_palpercy = ply
                        prop.OWNER_entity_palpercy = ent

                        local direction = (tr.HitPos-ply:GetPos()):GetNormalized()
                        direction.z = 0
                        prop:SetAngles(direction:Angle())
                        
                        prop.Nickpills_pillarchase_palpercy_WireTerror_lifetime_onground = ent.Nickpills_pillarchase_palpercy_WireTerror_lifetime_onground
                        prop.Nickpills_pillarchase_palpercy_WireTerror_lifetime_triggered = ent.Nickpills_pillarchase_palpercy_WireTerror_lifetime_triggered
                        prop.Nickpills_pillarchase_palpercy_WireTerror_lifetime_captured = ent.Nickpills_pillarchase_palpercy_WireTerror_lifetime_captured

                        prop:Spawn()
                        prop:Activate()
                        prop.OWNER_player_palpercy = ply
                        prop.OWNER_entity_palpercy = ent
                        ent:DeleteOnRemove(prop)
                        prop.Nickpills_pillarchase_palpercy_Damage_wirrorterror_damage = ent.Nickpills_pillarchase_palpercy_Damage_wirrorterror_damage

                        prop.Nickpills_pillarchase_palpercy_WireTerror_lifetime_onground = ent.Nickpills_pillarchase_palpercy_WireTerror_lifetime_onground
                        prop.Nickpills_pillarchase_palpercy_WireTerror_lifetime_triggered = ent.Nickpills_pillarchase_palpercy_WireTerror_lifetime_triggered
                        prop.Nickpills_pillarchase_palpercy_WireTerror_lifetime_captured = ent.Nickpills_pillarchase_palpercy_WireTerror_lifetime_captured


                        ent:SetNW2Vector("palpercy_shockwave_pc4_spawnpos", tr.HitPos + Vector(0,0,1))
                        timer.Simple(0.1, function()
                            if !IsValid(ent) then return end
                            ent:SetNW2Float("palpercy_shockwave_pc4", CurTime()+1)
                        end)

                    end

                    if SERVER then
                        local prop = ents.Create("pcr_palpercy_trap")
                        prop:SetPos(ent:GetPos()+ent:GetPuppet():GetForward()*30)
                        prop.OWNER_player_palpercy = ply
                        prop.OWNER_entity_palpercy = ent

                        local direction = (tr.HitPos-ply:GetPos()):GetNormalized()
                        direction.z = 0
                        prop:SetAngles(direction:Angle())
                        
                        prop.Nickpills_pillarchase_palpercy_WireTerror_lifetime_onground = ent.Nickpills_pillarchase_palpercy_WireTerror_lifetime_onground
                        prop.Nickpills_pillarchase_palpercy_WireTerror_lifetime_triggered = ent.Nickpills_pillarchase_palpercy_WireTerror_lifetime_triggered
                        prop.Nickpills_pillarchase_palpercy_WireTerror_lifetime_captured = ent.Nickpills_pillarchase_palpercy_WireTerror_lifetime_captured

                        prop:Spawn()
                        prop:Activate()
                        prop.OWNER_player_palpercy = ply
                        prop.OWNER_entity_palpercy = ent
                        prop.Nickpills_pillarchase_palpercy_Damage_wirrorterror_damage = ent.Nickpills_pillarchase_palpercy_Damage_wirrorterror_damage
                        
                        prop.Nickpills_pillarchase_palpercy_WireTerror_lifetime_onground = ent.Nickpills_pillarchase_palpercy_WireTerror_lifetime_onground
                        prop.Nickpills_pillarchase_palpercy_WireTerror_lifetime_triggered = ent.Nickpills_pillarchase_palpercy_WireTerror_lifetime_triggered
                        prop.Nickpills_pillarchase_palpercy_WireTerror_lifetime_captured = ent.Nickpills_pillarchase_palpercy_WireTerror_lifetime_captured

                        ent:DeleteOnRemove(prop)

                        ent:SetNW2Float("palpercy_shockwave_pc2", CurTime()+1)
                    end

                end)

                timer.Simple(dur, function()
                    if !IsValid(ent) then return end
                    if not ent.Nickpills_pillarchase_palpercy_WireTerror_shouldspeedboost then return end
                    ent:SetNW2Float("PalPercy_TurboTime_speedboost_duration", CurTime()+ent.Nickpills_pillarchase_palpercy_WireTerror_speedboost_duration)
                end)

                return
            end
        end
        if button == 108 then
            if ent:GetNW2Bool("PalPercy_wireterror_bool") then
                ent:SetNW2Bool("PalPercy_wireterror_bool", false)
                return
            end
        end

        if button == ply:GetInfoNum("Nickpills_pillarchase_palpercy_keybind_TurboTime", KEY_R) then
            if ent:GetNW2Float("palpercy_Turbotime_cd") >= CurTime() then return end
            if ent:GetNW2Float("PalPercy_TurboTime_overcharge_duration") >= CurTime() then return end
            if ent:GetNW2Float("PalPercy_TurboTime_terrors_overcharge_duration") >= CurTime() then return end

            if ent:GetNW2Bool("PalPercy_wireterror_bool") then return end
            if ent:GetNW2Float("palpercy_dontmove_ability") >= CurTime() then return end
            if ply:GetNWFloat("DisablePlayerMovement_duringjumpscare_pcr") >= CurTime() then return end

            if ent:GetNW2Bool("InSwing_agatha") then return end
            if ent.InSwing_agatha_bool then return end

            if ent:GetNW2Bool("PalPercy_turbotime_selection_bool") then return end

            if ent.PalPercy_TurboTime_overcharge_duration_bool then return end
            if ent.PalPercy_TurboTime_terrors_overcharge_duration_bool then return end

            if not ent.Nickpills_pillarchase_palpercy_TurboTime_canuse then return end

            ent:SetNW2Bool("PalPercy_turbotime_selection_bool", true)
        end


        if button == ply:GetInfoNum("Nickpills_pillarchase_palpercy_keybind_TogetherForever", KEY_R) then
            if not ent.Nickpills_pillarchase_palpercy_TogetherForever_canuse then return end
            if ent:GetNW2Float("palpercy_TogetherForever_cd") >= CurTime() then return end
            if ent:GetNW2Bool("PalPercy_wireterror_bool") then return end
            if ent:GetNW2Bool("PalPercy_turbotime_selection_bool") then return end
            if ent:GetNW2Float("palpercy_dontmove_ability") >= CurTime() then return end
            if ply:GetNWFloat("DisablePlayerMovement_duringjumpscare_pcr") >= CurTime() then return end

            if ent:GetNW2Bool("InSwing_agatha") then return end
            if ent.InSwing_agatha_bool then return end
            

            local dur = puppet:SequenceDuration(puppet:LookupSequence("TogetherForever"))
            ent:SetNW2Float("palpercy_dontmove_ability", CurTime() + dur + 0.3)
            ent:SetNW2Float("palpercy_shouldturnaround", CurTime() + 0.3)
            ent:SetNW2Float("TogetherForever_duration_palpercy", CurTime()+dur)
            if SERVER then
                ent:PillAnim("TogetherForever")
            end
            
            Gentoi_AdvancedPillSound(
                {
                    stringe = "pillarchaserecode/palpercy/launch.wav",
                    pitchPercent = 150,
                    volume = 1,
                    soundLevel = 90
                },
                ent
            )

            timer.Simple(dur-0.1, function()
                if !IsValid(ent) then return end
                local cd = ent.Nickpills_pillarchase_palpercy_TogetherForever_cd
                ent:SetNW2Float("palpercy_TogetherForever_cd", CurTime()+cd)
                ent:SetNW2Float("palpercy_TogetherForever_cd_duration", cd)
            end)

            local hit = false
            
            timer.Simple(dur, function()
                if !IsValid(ent) then return end
                if not hit then return end
                if not ent.Nickpills_pillarchase_palpercy_TogetherForever_shouldspeedboost then return end
                if ent:GetNW2Float("PalPercy_TurboTime_overcharge_duration") >= CurTime() then return end
                ent:SetNW2Float("PalPercy_TurboTime_speedboost_duration", CurTime()+ent.Nickpills_pillarchase_palpercy_TogetherForever_speedboost)
            end)
            

            timer.Simple(25/60, function()
                if !IsValid(ent) then return end
                local startpos = ent:GetPos()+Vector(0,0,40) + ent:GetPuppet():GetForward()*20
                local endpos = startpos + ent:GetPuppet():GetForward()*ent.Nickpills_pillarchase_palpercy_TogetherForever_grabdistance

                local tr = util.TraceLine({
                    start = startpos,
                    endpos = endpos,
                    filter = function(ent2)
                        return not (ent2:IsPlayer() or ent2:IsNPC() or ent2:IsNextBot())
                    end
                })

                if tr.Hit then
                    endpos = tr.HitPos
                end

                ent:SetNW2Float("palpercy_wire_stretch", CurTime()+0.3)

                local mins = Vector(-40, -40, -40)
                local maxs = Vector(40, 40, 40)

                local entities = ents.FindInBox(
                    startpos + mins,
                    endpos + maxs
                )
                local nearest
                local nearestDist = math.huge

                for _, ent2 in pairs(entities) do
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
                    Gentoi_AdvancedPillSound(
                        {
                            stringe = "pillarchaserecode/palpercy/TogetherHit.wav",
                            pitchPercent = 150,
                            volume = 1,
                            soundLevel = 90
                        },
                        ent
                    )

                    hit = true

                    local last = CurTime()+4
                    local ragdollpos, ragdollang = nearest:GetPos() + Vector(0,0,40), nearest:GetAngles()

                    local State = 1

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

                            local puppet = ent:GetPuppet()
                            if not IsValid(puppet) then return end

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
                            if not IsValid(headPhys) then return end
                            ent:GetPuppet():SetNW2Vector("palpercy_wire_position", createfakeragdoll:GetPos())
                            if State == 1 then
                                headPhys:SetPos(ragdollpos)
                                headPhys:SetAngles(ragdollang)
                                headPhys:SetVelocityInstantaneous(vector_origin)
                                headPhys:Wake()
                            elseif State == 2 then
                                local duration = 0.2
                                local targetpos = puppet:GetPos() + Vector(0,0,60) + puppet:GetForward()*50

                                local distance = targetpos - headPhys:GetPos()

                                headPhys:SetVelocity(distance*0.8 / duration)
                                headPhys:Wake()
                            elseif State == 3 then
                                State = 4
                                last = CurTime()+0.3
                            end
                        end
                    })
        
                    nearest:AddFlags(FL_NOTARGET)
                    enemyragdoll:CallOnRemove("agatha_ignoreneemy", function()
                        if !IsValid(nearest) then return end
                        nearest:RemoveFlags(FL_NOTARGET)
                    end)
                    timer.Simple(0.5,function()
                        if !IsValid(ent) then return end
                        State = 2
                    end)
                    timer.Simple(1,function()
                        if !IsValid(ent) then return end
                        State = 3
                    end)
                else
                    Gentoi_AdvancedPillSound(
                        {
                            stringe = "pillarchaserecode/palpercy/missreturn.wav",
                            pitchPercent = 150,
                            volume = 1,
                            soundLevel = 90
                        },
                        ent
                    )


                end

            end)
        end
        if button == ply:GetInfoNum("Nickpills_pillarchase_palpercy_keybind_WirrorTerror", KEY_F) then
            if not ent.Nickpills_pillarchase_palpercy_WireTerror_canuse then return end
            if ent:GetNW2Float("palpercy_WirrorTerror_cd") >= CurTime() then return end
            if ent:GetNW2Bool("PalPercy_wireterror_bool") then return end
            if ent:GetNW2Bool("PalPercy_turbotime_selection_bool") then return end
            if ent:GetNW2Float("palpercy_dontmove_ability") >= CurTime() then return end
            if ply:GetNWFloat("DisablePlayerMovement_duringjumpscare_pcr") >= CurTime() then return end

            if ent:GetNW2Bool("InSwing_agatha") then return end
            if ent.InSwing_agatha_bool then return end
            
            if not ent:GetNW2Bool("PalPercy_wireterror_bool") then
                ent:SetNW2Bool("PalPercy_wireterror_bool", true)
            end
        end
    end,
    
    gentoi_basepill_buttonup = function(ply,ent,button)
    end,

    attack = {
        mode = 'trigger',
        func = function(ply, ent)
            if ent:GetNW2Bool("PalPercy_wireterror_bool") then return end
            if ent:GetNW2Bool("PalPercy_turbotime_selection_bool") then return end
            if ent:GetNW2Float("palpercy_dontmove_ability") >= CurTime() then return end
            if ply:GetNWFloat("DisablePlayerMovement_duringjumpscare_pcr") >= CurTime() then return end
            

            if ent:GetNW2Bool("InSwing_agatha") then return end
            if ent.InSwing_agatha_bool then return end

            local puppet = ent:GetPuppet()
            local chosen = math.random(1,2) == 1 and ACT_RANGE_ATTACK1 or ACT_RANGE_ATTACK2
            local layeredAnim = puppet:AddGesture(chosen, false)

            local current = 0
            local playbackRate = 1
            local fadeInTime = 0.25
            local fadeOutTime = 0.35

            if ent:GetNW2Float("PalPercy_TurboTime_overcharge_duration") >= CurTime() then playbackRate = 1.2 end


            timer.Simple(0.5 * (1/playbackRate), function()
                if !IsValid(ent) then return end

                local nearest = ent:GetNW2Entity("InSwing_agatha_entity")

                if IsValid(nearest) then
                    if SERVER and ply:IsPlayer() then
                        net.Start("ShakeCamera_gentoim1")
                        net.Send(ply)
                    end
                    local typeofdamage = ent.Nickpills_pillarchase_palpercy_Damage_m1_normal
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
                    stringe = "pillarchaserecode/palpercy/m1.wav",
                    pitchPercent = 100 * playbackRate,
                    volume = 2,
                    soundLevel = 90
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
                        timer.Simple(0.1 + 0.5,function() if !IsValid(ent) then return end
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