AddCSLuaFile()

if SERVER then
    util.AddNetworkString("suitmations_bodycolor_editor_closed")
    util.AddNetworkString("suitmations_bodycolor_editor_closed_Alt")
    util.AddNetworkString("suitmations_modify_entity")

    net.Receive("suitmations_bodycolor_editor_closed", function(_, ply)
        local ent = net.ReadEntity()
        local Float = net.ReadFloat()
        local Vector = net.ReadVector()

        if !IsValid(ply) or !IsValid(ent) then return end
        if ent:GetModel() ~= "models/nick/pillarchaserecode/suitmations.mdl" then return end

        ent:SetNW2Float("suitmations_bodygroupcolor_"..Float.. "R", Vector.x )
        ent:SetNW2Float("suitmations_bodygroupcolor_"..Float.. "G", Vector.y )
        ent:SetNW2Float("suitmations_bodygroupcolor_"..Float.. "B", Vector.z )
    end)

    net.Receive("suitmations_bodycolor_editor_closed_Alt", function(_, ply)
        local ent = net.ReadEntity()
        local Float = net.ReadFloat()
        local Vector = net.ReadVector()

        if !IsValid(ply) or !IsValid(ent) then return end
        if ent:GetModel() ~= "models/nick/pillarchaserecode/suitmations.mdl" then return end

        ent:SetNW2Float("suitmations_bodygroupcolor_alt_"..Float.. "R", Vector.x )
        ent:SetNW2Float("suitmations_bodygroupcolor_alt_"..Float.. "G", Vector.y )
        ent:SetNW2Float("suitmations_bodygroupcolor_alt_"..Float.. "B", Vector.z )
    end)


    local suitmations_colors = {
        [0] = {0.1, 0.1, 0.1},       -- skin
        [1] = {1, 1, 1}, -- Skin
        [2] = {1, 1, 1}, -- Teeth
    }

    local suitmations_colorsAlt = {
        [0] = {0, 0, 0},       -- skin
        [1] = {0, 0, 0}, -- Skin
        [2] = {0, 0, 0}, -- Teeth
    }

    hook.Add("OnEntityCreated", "suitmations_bodycolor_check_spawn", function(ent)
        if !IsValid(ent) then return end

        timer.Simple(0, function()
            if !IsValid(ent) then return end
            if ent:GetModel() ~= "models/nick/pillarchaserecode/suitmations.mdl" then return end

            for i, v in pairs(suitmations_colors) do
                ent:SetNW2Float("suitmations_bodygroupcolor_" .. i .. "R", v[1])
                ent:SetNW2Float("suitmations_bodygroupcolor_" .. i .. "G", v[2])
                ent:SetNW2Float("suitmations_bodygroupcolor_" .. i .. "B", v[3])
            end

            for i, v in pairs(suitmations_colorsAlt) do
                ent:SetNW2Float("suitmations_bodygroupcolor_alt_" .. i .. "R", v[1])
                ent:SetNW2Float("suitmations_bodygroupcolor_alt_" .. i .. "G", v[2])
                ent:SetNW2Float("suitmations_bodygroupcolor_alt_" .. i .. "B", v[3])
            end
        end)
    end)

    local suitations_list = {}

    function suitmations_radiation_affect(effectdata)
        suitations_list[effectdata.target] = {
            duration = CurTime() + (effectdata.duration or 2),
            damagepersec = effectdata.damagepersec or 2,
            tickspeed = effectdata.tickspeed or 2,
            nexttick = CurTime()
        }
    end

    hook.Add("Think", "suitmations_radiation_affect", function()
        for ent, data in pairs(suitations_list) do
            if !IsValid(ent) or data.duration <= CurTime() then
                suitations_list[ent] = nil
                continue
            end

            if data.nexttick <= CurTime() then
                ent:TakeDamage(data.damagepersec)
                data.nexttick = CurTime() + data.tickspeed
            end
            ent:SetNW2Float("suitmations_radiation_vfx", CurTime()+0.2)
        end
    end)

else

    local vignete = Material("icons/pillarchase/vignete.png")
    hook.Add("HUDPaint", "suitmations_radiation_hud", function()
        local ply = LocalPlayer()
        --
        ply.suitmations_radiation_vfx_lerp = ply.suitmations_radiation_vfx_lerp and Lerp(FrameTime() * 3, ply.suitmations_radiation_vfx_lerp, ply:GetNW2Float("suitmations_radiation_vfx") >= CurTime() and 1 or 0) or 0
        if ply.suitmations_radiation_vfx_lerp >= 0.02 then

            local screenW, screenH = ScrW(), ScrH()
            surface.SetMaterial(vignete)
            surface.SetDrawColor(255,255,255,255*ply.suitmations_radiation_vfx_lerp)
            surface.DrawTexturedRect( 0, 0, screenW, screenH )

        end
    end)



    local suitmations_bodycolor_preferences = {}

    if file.Exists("nickpills/suitmations_bodycolor_preferences3.json", "DATA") then
        suitmations_bodycolor_preferences = util.JSONToTable(file.Read("nickpills/suitmations_bodycolor_preferences3.json", "DATA")) or {}
    end

    local suitmationsdrawfunction = function(self, ent)
        local frame = vgui.Create("DFrame")
        frame:SetTitle("")
        frame:SetSize(760, 760)
        frame:Center()
        frame:MakePopup()
        frame:SetSizable(true)

        frame.Paint = function(self, w, h)
            draw.RoundedBox(8, 0, 0, w, h, Color(28, 30, 36))
            draw.RoundedBoxEx(8, 0, 0, w, 40, Color(42, 45, 54), true, true, false, false)

            draw.SimpleText("suitmations  /  BODY COLOR EDITOR", "DermaDefaultBold", 16, 20, Color(240, 240, 245), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        ent.CurrentlyBeingEdited_pc2_suitmations = true

        local haloHook = "suitmationsBodycolorEditorHalo_" .. ent:EntIndex()

        hook.Add("PreDrawHalos", haloHook, function()
            if not IsValid(frame) or not IsValid(ent) then
                hook.Remove("PreDrawHalos", haloHook)
            
                if IsValid(ent) then ent.CurrentlyBeingEdited_pc2_suitmations = false end
                return
            end

            local pulse = (math.sin(CurTime() * 3) + 1) / 2

            halo.Add( {ent}, Color( 100 + pulse * 100, 80 + pulse * 80, 255, 255 ), 2 + pulse * 4, 2 + pulse * 4, 2, true, false )
        end)

        frame.OnClose = function(self)
            if !IsValid(ent) then return end
            hook.Remove("PreDrawHalos", haloHook)
            for i = 0, ent:GetNumBodyGroups() - 1 do
                local vector3 = ent["suitmations_bodygroupcolor_" .. i]

                if vector3 then
                    net.Start("suitmations_bodycolor_editor_closed")
                    net.WriteEntity(ent)
                    net.WriteFloat(i)
                    net.WriteVector(Vector(
                        vector3[1] or 1,
                        vector3[2] or 1,
                        vector3[3] or 1
                    ))
                    net.SendToServer()
                end

                local vector3 = ent["suitmations_bodygroupcolor_alt_" .. i]

                if vector3 then
                    net.Start("suitmations_bodycolor_editor_closed_Alt")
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

            ent.CurrentlyBeingEdited_pc2_suitmations = false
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

            for name in pairs(suitmations_bodycolor_preferences) do
                preferenceList:AddChoice(name)
            end

            if selectedName and suitmations_bodycolor_preferences[selectedName] then
                preferenceList:SetValue(selectedName)
            end
        end

        local function SavePresetFile()
            file.Write("nickpills/suitmations_bodycolor_preferences3.json", util.TableToJSON(suitmations_bodycolor_preferences, true))
        end

        local function GetCurrentColors()
            local colors = {}

            for i = 0, ent:GetNumBodyGroups() - 1 do
                local color = ent["suitmations_bodygroupcolor_" .. i] or {1, 1, 1}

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

            local bodygroupcolor = ent["suitmations_bodygroupcolor_" .. bodygroupID] or {1, 1, 1}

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

                ent["suitmations_bodygroupcolor_" .. bodygroupID] = { color.r / 255, color.g / 255, color.b / 255 }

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
                    ent["suitmations_bodygroupcolor_" .. bodygroupID] = { color[1], color[2], color[3] }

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

            if suitmations_bodycolor_preferences[name] then
                Derma_Query(
                    "A preset with this name already exists. Overwrite it?",
                    "Overwrite Preset",
                    "Overwrite",
                    function()
                        if not IsValid(ent) then return end

                        suitmations_bodycolor_preferences[name] = GetCurrentColors()
                        SavePresetFile()
                        RefreshPresetList(name)
                        preferenceName:SetText("")
                    end,
                    "Cancel"
                )

                return
            end

            suitmations_bodycolor_preferences[name] = GetCurrentColors()

            SavePresetFile()
            RefreshPresetList(name)
            preferenceName:SetText("")
        end

        saveButton.DoClick = function()
            if not IsValid(ent) then return end

            local name = preferenceList:GetValue()

            if not suitmations_bodycolor_preferences[name] then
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

                    suitmations_bodycolor_preferences[name] = GetCurrentColors()

                    SavePresetFile()
                    RefreshPresetList(name)
                end,
                "Cancel"
            )
        end

        loadButton.DoClick = function()
            if not IsValid(ent) then return end

            local name = preferenceList:GetValue()
            local colors = suitmations_bodycolor_preferences[name]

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

            if not suitmations_bodycolor_preferences[name] then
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
                    if not suitmations_bodycolor_preferences[name] then return end

                    suitmations_bodycolor_preferences[name] = nil

                    SavePresetFile()
                    RefreshPresetList()
                end,
                "Cancel"
            )
        end

        resetColorsButton.DoClick = function()
            if not IsValid(ent) then return end

            local colors = {
                [0] = {0.1, 0.1, 0.1},       -- skin
                [1] = {1, 1, 1}, -- Skin
                [2] = {1, 1, 1}, -- Teeth
            }

            Derma_Query(
                "Restore the original suitmations bodygroup colors?",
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


    net.Receive("suitmations_modify_entity", function()
        local ply = LocalPlayer()
        local ent = net.ReadEntity()

        if !IsValid(ply) then return end
        if !IsValid(ent) then return end

        suitmationsdrawfunction(ent, ent)
    end)


    properties.Add("ragdoll_custom_property_suitmations", {
        MenuLabel = "Edit Bodycolor",
        Order = 1000,
        MenuIcon = "icon16/color_wheel.png",

        Filter = function(self, ent, ply)
            if not IsValid(ent) then return false end
            if ent:GetModel() ~= "models/nick/pillarchaserecode/suitmations.mdl" then return false end

            return true
        end,

        Action = function(self, ent)
            suitmationsdrawfunction(self, ent)
        end,

        Receive = function(self, length, ply)
        end
    })


    hook.Add("PostDrawTranslucentRenderables", "suitmations_colorcode_pillarchase2recode", function()
        local ply = LocalPlayer()
        for _, ent in pairs(ents.FindByModel("models/nick/pillarchaserecode/suitmations.mdl")) do
            if not IsValid(ent) then continue end
            if ent:GetNoDraw() then continue end

            local testing = 0
            ent.suitmations_sleeping_lerp = ent.suitmations_sleeping_lerp and Lerp(FrameTime()*3, ent.suitmations_sleeping_lerp, ent:GetNW2Bool("suitmations_sleeping_lerp") and 1 or 0) or 0
            testing = ent.suitmations_sleeping_lerp

            if not ent.CurrentlyBeingEdited_pc2_suitmations then
                for i = 0, 2 do
                    ent["suitmations_bodygroupcolor_" .. i] = {
                        Lerp((i == 2) and testing or 0, ent:GetNW2Float("suitmations_bodygroupcolor_" .. i .. "R"), ent:GetNW2Float("suitmations_bodygroupcolor_alt_" .. i .. "R")),
                        Lerp((i == 2) and testing or 0, ent:GetNW2Float("suitmations_bodygroupcolor_" .. i .. "G"), ent:GetNW2Float("suitmations_bodygroupcolor_alt_" .. i .. "G")),
                        Lerp((i == 2) and testing or 0, ent:GetNW2Float("suitmations_bodygroupcolor_" .. i .. "B"), ent:GetNW2Float("suitmations_bodygroupcolor_alt_" .. i .. "B"))
                    }
                end
            else
                ent.suitmations_bodygroupcolor_0 = ent.suitmations_bodygroupcolor_0 or suitmations_colors[0]
                ent.suitmations_bodygroupcolor_1 = ent.suitmations_bodygroupcolor_1 or suitmations_colors[1]
                ent.suitmations_bodygroupcolor_2 = ent.suitmations_bodygroupcolor_2 or suitmations_colors[2]
            end

            local bodygroups = {}

            for i = 0, 2 do
                bodygroups[i] = ent:GetBodygroup(i)
            end
            
            render.SetBlend(ent:GetColor().a / 255)

            -- skin
            render.SetColorModulation(unpack(ent.suitmations_bodygroupcolor_0))
            ent:DrawModel()
            ent:SetBodygroup(0, 1)

            -- Shirt
            render.SetColorModulation(unpack(ent.suitmations_bodygroupcolor_1))
            ent:DrawModel()
            ent:SetBodygroup(1, 1)

            render.SetColorModulation(unpack(ent.suitmations_bodygroupcolor_2))
            ent:DrawModel()
            ent:SetBodygroup(2, 1)

            render.SetColorModulation(1, 1, 1)
            render.SetBlend(1)

            for i = 0, 2 do
                ent:SetBodygroup(i, bodygroups[i])
            end


--[[
render.SetStencilCompareFunction(STENCIL_EQUAL)
render.SetStencilPassOperation(STENCIL_KEEP)
render.SetStencilFailOperation(STENCIL_KEEP)
render.SetStencilZFailOperation(STENCIL_KEEP)

local alpha = ent:GetColor().a / 255

if ply:GetInfoNum("gentoipills_antiepilepsy", 0) == 0 and ply:GetInfoNum("gentoipills_suitmationseffect", 0) == 1 then
    DrawColorModify({
        ["$pp_colour_addr"]       = 0,
        ["$pp_colour_addg"]       = 0,
        ["$pp_colour_addb"]       = 0,
        ["$pp_colour_brightness"] = -0.14,
        ["$pp_colour_contrast"]   = 8,
        ["$pp_colour_colour"]     = 0.2,
        ["$pp_colour_mulr"]       = 0,
        ["$pp_colour_mulg"]       = 0,
        ["$pp_colour_mulb"]       = 0
    })
    DrawSharpen(1.75, 1)
end

render.SetStencilEnable(false)
]]

        end
    end)

    hook.Add("PreDrawOutlines_nick_base", "suitmations_highlight_sleeping", function()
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

        if ent:GetNW2Bool("suitmations_slumber_mode") then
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
    ["suitmations_Persecution"] = Material("icons/pillarchase/suitmations_Persecution.png"),
    ["suitmations_DivineFlare"] = Material("icons/pillarchase/suitmations_DivineFlare.png"),
    ["suitmations_DeitysSlumber"] = Material("icons/pillarchase/suitmations_DeitysSlumber.png"),
    ["vignete"] = Material("icons/pillarchase/vignete.png"),
}

pk_pills.register('pill_pillarchaserecode_Suitmations', {

    printName='Suitmations',
    pc2_recode_pill = true,
    model="models/nick/pillarchaserecode/Suitmations.mdl",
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
            KillAnim="KillAnim",
            PersecutionStart= "PersecutionStart",
            DivineFlareAnim= "DivineFlareAnim",
            DeitysSlumberStart= "DeitysSlumberStart",
            DeitysSlumberEnd= "DeitysSlumberEnd",
            DeitysSlumber_burst= "DeitysSlumber_burst",
        },
        animrates={
            idle= function(ent)
                if ent:GetNW2Bool("suitmations_Persecution_mode") or ent:GetNW2Float("suitmations_Persecution_speedup") > 0 then return GetConVar("Nickpills_pillarchase_walkframes"):GetBool() and ent:GetPillUser():GetVelocity():Length()/1000*1 or 1 end
                return 1
            end,
            walk= function(ent)
                if ent:GetNW2Bool("suitmations_Persecution_mode") or ent:GetNW2Float("suitmations_Persecution_speedup") > 0 then return GetConVar("Nickpills_pillarchase_walkframes"):GetBool() and ent:GetPillUser():GetVelocity():Length()/1000*1 or 1 end
                return GetConVar("Nickpills_pillarchase_walkframes"):GetBool() and ent:GetPillUser():GetVelocity():Length()/90*1.5 or 1.5
            end,
            run= function(ent)
                if ent:GetNW2Bool("suitmations_Persecution_mode") or ent:GetNW2Float("suitmations_Persecution_speedup") > 0 then return GetConVar("Nickpills_pillarchase_walkframes"):GetBool() and ent:GetPillUser():GetVelocity():Length()/1000*1 or 1 end
                
                if ent:GetNW2Bool("suitmations_holdingflare") then return GetConVar("Nickpills_pillarchase_walkframes"):GetBool() and ent:GetPillUser():GetVelocity():Length()/90*1.5 or 1.5 end
                return GetConVar("Nickpills_pillarchase_walkframes"):GetBool() and ent:GetPillUser():GetVelocity():Length()/400*1.175 or 1.175
            end,
        },
        ShouldMoveRotate_lerpspeed={
        },
        ShouldMoveRotate={
            DivineFlareAnim= function(ent)
                if ent:GetNW2Float("DivineFlareAnim_duration") > CurTime() then
                    return 'shiftlock'
                end
            end,
            PersecutionStart= function(ent)
                return 'shiftlock'
            end,
            idle= function(ent) 
                if ent:GetNW2Bool("suitmations_holdingflare") then return "shiftlock" end
                if ent:GetNW2Bool("suitmations_Persecution_mode") or ent:GetNW2Float("suitmations_Persecution_speedup") > 0 then return "shiftlock" end
                if ent:GetPillUser():IsOnGround() then
                    return 'notanything'
                else
                    return 'notshftlock'
                end
            end,
            run= function(ent)
                if ent:GetNW2Bool("suitmations_holdingflare") then return "shiftlock" end
                if ent:GetNW2Bool("suitmations_Persecution_mode") or ent:GetNW2Float("suitmations_Persecution_speedup") > 0 then return "shiftlock" end
                return 'notshftlock'
            end,
            walk= function(ent)
                if ent:GetNW2Bool("suitmations_holdingflare") then return "shiftlock" end
                if ent:GetNW2Bool("suitmations_Persecution_mode") or ent:GetNW2Float("suitmations_Persecution_speedup") > 0 then return "shiftlock" end
                return 'notshftlock'
            end,
        },

        ShouldAlternate={
            idle= function(ent) 
                if ent:GetNW2Bool("suitmations_slumber_mode") then return "DeitysSlumber" end
                if ent:GetNW2Bool("suitmations_Persecution_mode") or ent:GetNW2Float("suitmations_Persecution_speedup") > 0 then return "PersecutionLoop" end
            end,
            run= function(ent)
                if ent:GetNW2Bool("suitmations_slumber_mode") then return "DeitysSlumber" end
                if ent:GetNW2Bool("suitmations_Persecution_mode") or ent:GetNW2Float("suitmations_Persecution_speedup") > 0 then return "PersecutionLoop" end
                if ent:GetNW2Bool("suitmations_holdingflare") then return "walk" end
            end,
            walk= function(ent)
                if ent:GetNW2Bool("suitmations_slumber_mode") then return "DeitysSlumber" end
                if ent:GetNW2Bool("suitmations_Persecution_mode") or ent:GetNW2Float("suitmations_Persecution_speedup") > 0 then return "PersecutionLoop" end
            end,
        },
    },

    gentoi_basepill_camtable = function(ply,ent)
        local basetable =  {
            startoffset = Vector(45,0,30),  -- left-up, front-back, up-down
            dist=110,
            fov = ply:GetInfoNum("gentoipills_basefov", 80),
            id = 0,
            transition = 2,
            bonecenter = "UpperTorso",
            cameraentity = ent:GetPuppet()
        }

        ent.suitmations_radiation_burst_charge_camzoomin = ent.suitmations_radiation_burst_charge_camzoomin and
            Lerp(ent:GetNW2Float("suitmations_radiation_burst_charge_camzoomin") >= CurTime() and FrameTime()*0.3 or FrameTime()*8, ent.suitmations_radiation_burst_charge_camzoomin, ent:GetNW2Float("suitmations_radiation_burst_charge_camzoomin") >= CurTime() and 1 or 0) or 0

        basetable["fov"] = basetable["fov"] - (basetable["fov"] * 0.5) * ent.suitmations_radiation_burst_charge_camzoomin
        basetable["dist"] = basetable["dist"] - (basetable["dist"] * 0.35) * ent.suitmations_radiation_burst_charge_camzoomin

        ent.suitmations_radiation_burst_charge_camzoomout = ent.suitmations_radiation_burst_charge_camzoomout and
            Lerp(ent:GetNW2Float("suitmations_radiation_burst_charge_camzoomout") >= CurTime() and FrameTime()*5 or FrameTime()*1, ent.suitmations_radiation_burst_charge_camzoomout, ent:GetNW2Float("suitmations_radiation_burst_charge_camzoomout") >= CurTime() and 1 or 0) or 0

        basetable["fov"] = basetable["fov"] + (basetable["fov"] * 0.5) * ent.suitmations_radiation_burst_charge_camzoomout
        basetable["dist"] = basetable["dist"] + (basetable["dist"] * 0.35) * ent.suitmations_radiation_burst_charge_camzoomout
                    

        return basetable
    end,


    nick_pcr_basepill_vignete = {
        ["burst_vignete"] = {
            ["Active"] = function(e,ply,ent)
                return ent:GetNW2Float("suitmations_radiation_burst_charge_camzoomin") >= CurTime() or (ent.suitmations_radiation_burst_charge_camzoomin2 and ent.suitmations_radiation_burst_charge_camzoomin2 >= 0.02)
            end,
            ["Factor"] = function(e,ply,ent)

            ent.suitmations_radiation_burst_charge_camzoomin2 = ent.suitmations_radiation_burst_charge_camzoomin2 and
                Lerp(FrameTime()*3, ent.suitmations_radiation_burst_charge_camzoomin2, ent:GetNW2Float("suitmations_radiation_burst_charge_camzoomin") >= CurTime() and 1 or 0) or 0
                return ent.suitmations_radiation_burst_charge_camzoomin2 or 0
            end,
            ["Color"] = function(e,ply,ent)
                return Color(255, 255, 255, 255)
            end,
        },
        ["laser_vignete"] = {
            ["Active"] = function(e,ply,ent)
                return ent:GetNW2Bool("suitmations_holdingflare") or (ent.suitmations_radiation_burst_charge_camzoomin3 and ent.suitmations_radiation_burst_charge_camzoomin3 >= 0.01)
            end,
            ["Factor"] = function(e,ply,ent)

            ent.suitmations_radiation_burst_charge_camzoomin3 = ent.suitmations_radiation_burst_charge_camzoomin3 and
                Lerp(FrameTime()*3, ent.suitmations_radiation_burst_charge_camzoomin3, ent:GetNW2Bool("suitmations_holdingflare") and 1 or 0) or 0
                return ent.suitmations_radiation_burst_charge_camzoomin3 or 0
            end,
            ["Color"] = function(e,ply,ent)
                return Color(255, 255, 255, 255)
            end,
        },
    },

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
                return preservedmats["suitmations_Persecution"]
            end,
            keybind = function(uselessvar,ply,ent)
                local input2 = ply:GetInfoNum("Nickpills_pillarchase_suitmations_keybind_Persecution", KEY_F)
                local name = input.GetKeyName(input2)
                return string.upper(name)
            end,
            cooldown = function(uselessvar,ply,ent)
                return ent:GetNW2Float("suitmations_persecution_cd")
            end,
            maximumcooldown = function(uselessvar,ply,ent)
                return ent:GetNW2Float("suitmations_persecution_cd_dur")
            end,
            InUse = function(ply,ent)
                return ent:GetNW2Bool("suitmations_Persecution_mode") or ent:GetNW2Float("suitmations_Persecution_speedup") > 0
            end,
            Name = "Persecution",
            survivor = false,
            font = "CreditsText",
        },
        [2] = {
            shouldappear = function(e,uselessvar,ply,ent)
                return true
            end,
            icons = function(uselessvar,ply,ent)
                return preservedmats["suitmations_DivineFlare"]
            end,
            keybind = function(uselessvar,ply,ent)
                local input2 = ply:GetInfoNum("Nickpills_pillarchase_suitmations_keybind_DivineFlare", 108)
                local name = input.GetKeyName(input2)
                return string.upper(name)
            end,
            cooldown = function(uselessvar,ply,ent)
                return ent:GetNW2Float("suitmations_divineflar_cd")
            end,
            maximumcooldown = function(uselessvar,ply,ent)
                return ent:GetNW2Float("suitmations_divineflar_cd_dur")
            end,
            InUse = function(ply,ent)
                return ent:GetNW2Float("DivineFlareAnim_duration_ability") >= CurTime()
            end,
            Name = "Divine Flare",
        },
        [3] = {
            shouldappear = function(e,uselessvar,ply,ent)
                return true
            end,
            icons = function(uselessvar,ply,ent)
                return preservedmats["suitmations_DeitysSlumber"]
            end,
            keybind = function(uselessvar,ply,ent)
                local input2 = ply:GetInfoNum("Nickpills_pillarchase_suitmations_keybind_DeitysSlumber", KEY_F)
                local name = input.GetKeyName(input2)
                return string.upper(name)
            end,
            cooldown = function(uselessvar,ply,ent)
                return ent:GetNW2Float("suitmations_deitysslumber_cd")
            end,
            maximumcooldown = function(uselessvar,ply,ent)
                return ent:GetNWFloat("suitmations_deitysslumber_cd_dur")
            end,
            InUse = function(ply,ent)
                return ent:GetNW2Bool("suitmations_slumber_mode") or ent:GetNW2Float("DeitysSlumber_burst_duration") >= CurTime()
            end,
            Name = "Deity's Slumber",
        },
    },

    gentoi_basepill_event = function(ply, ent, event)
        if event == "Step" then
            local sequence = ent:GetPuppet():GetSequence()
            local animName = ent:GetPuppet():GetSequenceName(sequence)

            Gentoi_AdvancedPillSound(
                {
                    stringe = "pillarchaserecode/suitmations/Step"..math.random(1,2)..".wav",
                    pitchPercent = 85,
                    volume = 0.7,
                    soundLevel = 90
                },
                ent
            )
        end
    end,

    nick_pcr_basepill_horizontalbar = {
        ["Radiation"] = {
            ["Active"] = function(e,ply,ent) return true end,
            ["Name"] = "Radiation",
            ["NormalBar"] = {
                ["Color"] = function(e,ply,ent) return Color(255, 255, 255, 255) end,
                ["Factor"] = function(e,ply,ent) 
                    ent.suitmations_radiationbar_lerp = ent.suitmations_radiationbar_lerp and Lerp(FrameTime()*9, ent.suitmations_radiationbar_lerp, ent:GetNW2Float("suitmations_radiationbar")/100) or 0
                    return ent.suitmations_radiationbar_lerp
                end,
            },
        }
    },

    gentoi_basepill_uifunction_drawfunction=function(ply,ent,puppet)

    end,


    gentoi_basepill_settingsinit = function(ply, ent)
        ent.nick_pc2_settingsapplied_state1 = 1
        if SERVER then

            ent.Nickpills_pillarchase_suitmations_health_suitmations = GetConVar("Nickpills_pillarchase_suitmations_health_suitmations"):GetFloat()

            -- base stats
            ent.Nickpills_pillarchase_suitmations_walk_normal = GetConVar("Nickpills_pillarchase_suitmations_walk_normal"):GetFloat()
            ent.Nickpills_pillarchase_suitmations_run_normal = GetConVar("Nickpills_pillarchase_suitmations_run_normal"):GetFloat()
            ent.Nickpills_pillarchase_suitmationsy_crawl_normal = GetConVar("Nickpills_pillarchase_suitmationsy_crawl_normal"):GetFloat()
            ent.Nickpills_pillarchase_suitmations_jumppower_normal = GetConVar("Nickpills_pillarchase_suitmations_jumppower_normal"):GetFloat()

            -- Persecution stats
            ent.Nickpills_pillarchase_suitmations_walk_Persecution = GetConVar("Nickpills_pillarchase_suitmations_walk_Persecution"):GetFloat()
            ent.Nickpills_pillarchase_suitmations_run_Persecution = GetConVar("Nickpills_pillarchase_suitmations_run_Persecution"):GetFloat()
            ent.Nickpills_pillarchase_suitmationsy_crawl_Persecution = GetConVar("Nickpills_pillarchase_suitmationsy_crawl_Persecution"):GetFloat()
            ent.Nickpills_pillarchase_suitmations_jumppower_Persecution = GetConVar("Nickpills_pillarchase_suitmations_jumppower_Persecution"):GetFloat()

            -- Base Damage
            ent.Nickpills_pillarchase_suitmations_Damage_m1_normal = GetConVar("Nickpills_pillarchase_suitmations_Damage_m1_normal"):GetFloat()
            ent.Nickpills_pillarchase_suitmations_Damage_Persecution_melee = GetConVar("Nickpills_pillarchase_suitmations_Damage_Persecution_melee"):GetFloat()
            ent.Nickpills_pillarchase_suitmations_Damage_DeitysSlumber_burst = GetConVar("Nickpills_pillarchase_suitmations_Damage_DeitysSlumber_burst"):GetFloat()

            -- Persecution 
            ent.Nickpills_pillarchase_suitmations_Persecution_canuse = GetConVar("Nickpills_pillarchase_suitmations_Persecution_canuse"):GetBool()
            ent.Nickpills_pillarchase_suitmations_Persecution_canradiationdrain = GetConVar("Nickpills_pillarchase_suitmations_Persecution_canradiationdrain"):GetBool()
            ent.Nickpills_pillarchase_suitmations_Persecution_cd = GetConVar("Nickpills_pillarchase_suitmations_Persecution_cd"):GetFloat()
            ent.Nickpills_pillarchase_suitmations_Persecution_staminadrain_multiplyer = GetConVar("Nickpills_pillarchase_suitmations_Persecution_staminadrain_multiplyer"):GetFloat()
            ent.Nickpills_pillarchase_suitmations_Persecution_radiationdrain_multiplyer = GetConVar("Nickpills_pillarchase_suitmations_Persecution_radiationdrain_multiplyer"):GetFloat()

            -- Persecution Radiation
            ent.Nickpills_pillarchase_suitmations_Persecution_radiation_apply = GetConVar("Nickpills_pillarchase_suitmations_Persecution_radiation_apply"):GetBool()
            ent.Nickpills_pillarchase_suitmations_Persecution_radiation_duration = GetConVar("Nickpills_pillarchase_suitmations_Persecution_radiation_duration"):GetFloat()
            ent.Nickpills_pillarchase_suitmations_Persecution_radiation_damagepertick = GetConVar("Nickpills_pillarchase_suitmations_Persecution_radiation_damagepertick"):GetFloat()
            ent.Nickpills_pillarchase_suitmations_Persecution_radiation_tickspeed = GetConVar("Nickpills_pillarchase_suitmations_Persecution_radiation_tickspeed"):GetFloat()
            ent.Nickpills_pillarchase_suitmations_Persecution_radiation_basedamage = GetConVar("Nickpills_pillarchase_suitmations_Persecution_radiation_basedamage"):GetFloat()

            -- Divine Flare
            ent.Nickpills_pillarchase_suitmations_DivineFlare_canuse = GetConVar("Nickpills_pillarchase_suitmations_DivineFlare_canuse"):GetBool()
            ent.Nickpills_pillarchase_suitmations_DivineFlare_cd = GetConVar("Nickpills_pillarchase_suitmations_DivineFlare_cd"):GetFloat()
            ent.Nickpills_pillarchase_suitmations_DivineFlare_radiationdrain_multiplyer = GetConVar("Nickpills_pillarchase_suitmations_DivineFlare_radiationdrain_multiplyer"):GetFloat()

            -- Divine Flare Radiation
            ent.Nickpills_pillarchase_suitmations_DivineFlare_radiation_apply = GetConVar("Nickpills_pillarchase_suitmations_DivineFlare_radiation_apply"):GetBool()
            ent.Nickpills_pillarchase_suitmations_DivineFlare_radiation_duration = GetConVar("Nickpills_pillarchase_suitmations_DivineFlare_radiation_duration"):GetFloat()
            ent.Nickpills_pillarchase_suitmations_DivineFlare_radiation_damagepertick = GetConVar("Nickpills_pillarchase_suitmations_DivineFlare_radiation_damagepertick"):GetFloat()
            ent.Nickpills_pillarchase_suitmations_DivineFlare_radiation_tickspeed = GetConVar("Nickpills_pillarchase_suitmations_DivineFlare_radiation_tickspeed"):GetFloat()
            ent.Nickpills_pillarchase_suitmations_DivineFlare_radiation_basedamage = GetConVar("Nickpills_pillarchase_suitmations_DivineFlare_radiation_basedamage"):GetFloat()

            -- Deity's Slumber
            ent.Nickpills_pillarchase_suitmations_DeitySlumber_canuse = GetConVar("Nickpills_pillarchase_suitmations_DeitySlumber_canuse"):GetBool()
            ent.Nickpills_pillarchase_suitmations_DeitySlumber_pulse_canuse = GetConVar("Nickpills_pillarchase_suitmations_DeitySlumber_pulse_canuse"):GetBool()
            ent.Nickpills_pillarchase_suitmations_DeitySlumber_cd = GetConVar("Nickpills_pillarchase_suitmations_DeitySlumber_cd"):GetFloat()
            ent.Nickpills_pillarchase_suitmations_DeitySlumber_cancel_cd = GetConVar("Nickpills_pillarchase_suitmations_DeitySlumber_cancel_cd"):GetFloat()
            ent.Nickpills_pillarchase_suitmations_DeitySlumber_pulse_cd = GetConVar("Nickpills_pillarchase_suitmations_DeitySlumber_pulse_cd"):GetFloat()
            ent.Nickpills_pillarchase_suitmations_DeitySlumber_pulse_raiationcost = GetConVar("Nickpills_pillarchase_suitmations_DeitySlumber_pulse_raiationcost"):GetFloat()
            ent.Nickpills_pillarchase_suitmations_DeitySlumber_regeneratemultiplyer = GetConVar("Nickpills_pillarchase_suitmations_DeitySlumber_regeneratemultiplyer"):GetFloat()

            -- Radiation Meter
            ent.Nickpills_pillarchase_suitmations_radiationmetergain_multiplyer = GetConVar("Nickpills_pillarchase_suitmations_radiationmetergain_multiplyer"):GetFloat()

        end
    end,

    gentoi_basepill_init=function(ply,ent,puppet)
        ent.formTable.gentoi_basepill_settingsinit(ply,ent,puppet)

        if SERVER then
            local health = ent.Nickpills_pillarchase_suitmations_health_suitmations or 100
            ply:SetMaxHealth(health)
            ply:SetHealth(health)
        end

        if SERVER then
            ply:SetNW2String("gentoi_chasemusic_audio","pillarchaserecode/suitmations/suitmationschasemusic.wav")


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
                            stringe = "pillarchaserecode/suitmations/suitmationskillanim.wav",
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
                            local duration = ent:GetPuppet():SequenceDuration(anim)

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

                            timer.Simple(duration-3.6, function() if !IsValid(ent) then return end
                                ent:SetNW2Float("suitmations_killanim_effect",CurTime()+1) 
                            end)
                            timer.Simple(duration-2.7, function() if !IsValid(ent) then return end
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

    gentoi_basepill_think = function(ply, ent)
        if not ent.nick_pc2_settingsapplied_state1 then return end
        if CLIENT then
            if not ent.SetChaseMusicInitilize_agatha_gentoi then
                ent.SetChaseMusicInitilize_agatha_gentoi = true
                ply.Gentoi_Chasemusic_shouldplay_killer = function(plye, currentenemy)
                    if !IsValid(ent) then return end
                    if ent:GetNW2Bool("suitmations_slumber_mode") then return true end
                    return false
                end
                ply.Gentoi_Chasemusic_shouldplay = function(plye, currentenemy)
                    if !IsValid(ent) then return end
                    if plye then end
                    if ent:GetNW2Bool("suitmations_slumber_mode") then return true end
                    return false
                end
            end

            if ent:GetNW2Float("suitmations_killanim_effect") >= CurTime() then
                if not ent.suitmations_killanim_effect_bool then
                    ent.suitmations_killanim_effect_bool = true
                    local puppet = ent:GetPuppet()

                    if IsValid(puppet) then
                        local effectdata = EffectData()
                        effectdata:SetEntity(puppet)
                        effectdata:SetOrigin(ent:GetPos())
                        effectdata:SetScale(1.3)
                        util.Effect("suitmations_killanim_effect", effectdata)
                    end
                end
            else
                if ent.suitmations_killanim_effect_bool then
                    ent.suitmations_killanim_effect_bool = false
                end
            end

            local puppet = ent:GetPuppet()
            puppet:SetNW2Float("suitmations_radiation_effect", ent:GetNW2Float("suitmations_radiation_effect"))

            if ent:GetNW2Float("suitmations_radiation_effect") >= CurTime() then
                if not ent.suitmations_radiation_effect_bool then
                    ent.suitmations_radiation_effect_bool = true

                    if IsValid(puppet) then
                        local effectdata = EffectData()
                        effectdata:SetEntity(puppet)
                        effectdata:SetOrigin(ent:GetPos())
                        effectdata:SetScale(1.3)
                        util.Effect("suitmations_radiation_effect", effectdata)
                    end
                end
            else
                if ent.suitmations_radiation_effect_bool then
                    ent.suitmations_radiation_effect_bool = false
                end
            end


            if ent:GetNW2Float("suitmations_radioactive_explosion") >= CurTime() then
                if not ent.suitmations_radioactive_explosion then
                    ent.suitmations_radioactive_explosion = true
                    local puppet = ent:GetPuppet()

                    if IsValid(puppet) then
                        local effectdata = EffectData()
                        effectdata:SetEntity(puppet)
                        effectdata:SetOrigin(ent:GetPos())
                        effectdata:SetScale(1.3)
                        util.Effect("suitmations_radioactive_explosion", effectdata)


                        local effectdata = EffectData()
                        effectdata:SetOrigin(ent:GetPos() + ent:GetPuppet():OBBCenter())
                        effectdata:SetEntity(ent:GetPuppet())

                        util.Effect("suitmations_radiation_burst_release", effectdata)

                    end
                end
            else
                if ent.suitmations_radioactive_explosion then
                    ent.suitmations_radioactive_explosion = false
                end
            end

        end
        if SERVER then

            if ply.SetViewOffset then ply:SetViewOffset(Vector(0,0,135)) end

            if !IsValid(ent:GetNW2Entity("pcr_suitmations_fire")) then
                local ent2 = ents.Create("pcr_suitmations_fire")

                if IsValid(ent2) then
                    ent2:SetPos(ply:GetPos())
                    ent2.pcr_suitmations_fire_plyowner = ply
                    ent2.pcr_suitmations_fire_entowner = ent
                    ent2:Spawn()
                    ent2:Activate()
                    ent:DeleteOnRemove(ent2)
                    ent2:SetParent(ent)
                    ent:SetNW2Entity("pcr_suitmations_fire", ent2)
                    ent2.pcr_suitmations_fire_plyowner = ply
                    ent2.pcr_suitmations_fire_entowner = ent
                end
            else
                local ent2 = ent:GetNW2Entity("pcr_suitmations_fire")

                if IsValid(ent2) then
                    ent2.Nickpills_pillarchase_suitmations_Persecution_radiation_apply = ent.Nickpills_pillarchase_suitmations_Persecution_radiation_apply
                    ent2.Nickpills_pillarchase_suitmations_Persecution_radiation_duration = ent.Nickpills_pillarchase_suitmations_Persecution_radiation_duration
                    ent2.Nickpills_pillarchase_suitmations_Persecution_radiation_damagepertick = ent.Nickpills_pillarchase_suitmations_Persecution_radiation_damagepertick
                    ent2.Nickpills_pillarchase_suitmations_Persecution_radiation_tickspeed = ent.Nickpills_pillarchase_suitmations_Persecution_radiation_tickspeed
                    ent2.Nickpills_pillarchase_suitmations_Persecution_radiation_basedamage = ent.Nickpills_pillarchase_suitmations_Persecution_radiation_basedamage
                    ent2.Nickpills_pillarchase_suitmations_DivineFlare_radiation_apply = ent.Nickpills_pillarchase_suitmations_DivineFlare_radiation_apply
                    ent2.Nickpills_pillarchase_suitmations_DivineFlare_radiation_duration = ent.Nickpills_pillarchase_suitmations_DivineFlare_radiation_duration
                    ent2.Nickpills_pillarchase_suitmations_DivineFlare_radiation_damagepertick = ent.Nickpills_pillarchase_suitmations_DivineFlare_radiation_damagepertick
                    ent2.Nickpills_pillarchase_suitmations_DivineFlare_radiation_tickspeed = ent.Nickpills_pillarchase_suitmations_DivineFlare_radiation_tickspeed
                    ent2.Nickpills_pillarchase_suitmations_DivineFlare_radiation_basedamage = ent.Nickpills_pillarchase_suitmations_DivineFlare_radiation_basedamage
                end
            end

            local puppet = ent:GetPuppet()
            local speed = {
                ['walk'] = ent.Nickpills_pillarchase_suitmations_walk_normal,
                ['run'] = ent.Nickpills_pillarchase_suitmations_run_normal,
                ['ducked'] = ent.Nickpills_pillarchase_suitmationsy_crawl_normal,
                ['jumppower'] = ent.Nickpills_pillarchase_suitmations_jumppower_normal
            }

            local radiationregen = 0.009 * ent.Nickpills_pillarchase_suitmations_radiationmetergain_multiplyer

            if ent:GetNW2Float("DivineFlareAnim_duration") > CurTime() then
                if ent:GetNW2Bool("suitmations_DivineFlare_distribute_mode") then

                    radiationregen = -0.2 * ent.Nickpills_pillarchase_suitmations_DivineFlare_radiationdrain_multiplyer

                    if ent:GetNW2Float("suitmations_radiationbar") <= 0 then
                        ent:SetNW2Bool("suitmations_DivineFlare_distribute_mode", false)
                    end

                    local ent2 = ent:GetNW2Entity("pcr_suitmations_fire")
                    if IsValid(ent2) then

                        local bone = ent:GetPuppet():LookupBone("Head")

                        if bone then
                            local bonePos, boneAng = ent:GetPuppet():GetBonePosition(bone)
                            ent2:Insert_FirePos_flare({
                                pos = bonePos - Vector(0,0,10),
                                lifetime_ground = math.random(8,13),
                                lifetime_air = math.random(2,3),
                                normals = ply:GetAimVector(),
                                speed = 17,
                                amounted = false,
                                hitdata = nil
                            })
                        end

                    end
                end
            end

                
            if ent:GetNW2Bool("suitmations_holdingflare") then
                speed['walk'] = speed['walk']
                speed['run'] = speed['walk']
                speed['ducked'] = speed['walk']
                ent:SetNW2Float("suitmations_radiation_effect", CurTime() + 0.1)
            end
            if ent:GetNW2Bool("suitmations_holdingflare") then 
                ent:SetNW2Float("suitmations_radiation_effect", CurTime() + 0.1)
            end


            if ent:GetNW2Bool("suitmations_Persecution_mode") or ent:GetNW2Float("suitmations_Persecution_speedup") > 0 then
                if not ent.suitmations_Persecution_bool then
                    ent.suitmations_Persecution_bool = true
                end
                speed['walk'] = ent.Nickpills_pillarchase_suitmations_walk_Persecution*ent:GetNW2Float("suitmations_Persecution_speedup")/700
                speed['run'] = ent.Nickpills_pillarchase_suitmations_run_Persecution*ent:GetNW2Float("suitmations_Persecution_speedup")/700
                speed['ducked'] = ent.Nickpills_pillarchase_suitmationsy_crawl_Persecution*ent:GetNW2Float("suitmations_Persecution_speedup")/700
                speed['jumppower'] = ent.Nickpills_pillarchase_suitmations_jumppower_Persecution

                if ent:GetNW2Float("suitmations_Persecution_meter") <= 1 or not ent:GetNW2Bool("suitmations_Persecution_mode") then
                    ent:SetNW2Bool("suitmations_Persecution_mode", false)
                    ent:SetNW2Float("suitmations_Persecution_speedup", ent:GetNW2Float("suitmations_Persecution_speedup") - 5)
                else
                    if ent:GetNW2Bool("suitmations_Persecution_radiation") then
                        local ent2 = ent:GetNW2Entity("pcr_suitmations_fire")
                        if IsValid(ent2) then
                            ent2:Insert_FirePos_trail({
                                pos = ply:GetPos(),
                                lifetime = 10
                            })
                        end
                        ent:SetNW2Float("suitmations_radiation_effect", CurTime() + 0.1)

                        radiationregen = -0.15 * ent.Nickpills_pillarchase_suitmations_Persecution_radiationdrain_multiplyer

                        if ent:GetNW2Float("suitmations_radiationbar") <= 0 then
                            ent:SetNW2Bool("suitmations_Persecution_radiation", false)
                        end
                    end


                    ent:SetNW2Float("suitmations_Persecution_speedup", math.Clamp(ent:GetNW2Float("suitmations_Persecution_speedup") + 5, 0, 700))

                    local attackPos = ent:GetPuppet():GetPos() + ent:GetPuppet():GetUp()*40 + ent:GetPuppet():GetForward()*50

                    for _, ent2 in pairs(ents.FindInSphere(attackPos, 135 )) do
                        if (ent2:IsPlayer() or ent2:IsNextBot() or ent2:IsNPC()) and ent2:Health() >= 0.1 then
                            if ent2 == ply then continue end
                            if ent2:IsPlayer() and ent2:Team() == TEAM_SPECTATOR then continue end
                            if bit.band(ent2:GetFlags(), FL_NOTARGET) ~= 0 then continue end

                            if not ConsideredAsEnemy_basepills(ply, ent, ent2) then continue end

                            if IsValid(ent2) then
                                if not ent2["suitmations_pcr_chargehit_c"] or ent2["suitmations_pcr_chargehit_c"] <= CurTime() then
                                    ent2["suitmations_pcr_chargehit_c"] = CurTime() + 0.6
                                    Gentoi_dynamic_attacking({
                                        ply = ply,
                                        target = ent2,
                                        DamageNumb = ent.Nickpills_pillarchase_suitmations_Damage_Persecution_melee,
                                        damagetype = DMG_CRUSH,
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
                end

                ent:SetNW2Float("suitmations_Persecution_meter", ent:GetNW2Float("suitmations_Persecution_meter")-0.13 * ent.Nickpills_pillarchase_suitmations_Persecution_staminadrain_multiplyer)
            else
                if ent.suitmations_Persecution_bool then
                    ent.suitmations_Persecution_bool = false
                    local cd = ent.Nickpills_pillarchase_suitmations_Persecution_cd
                    ent:SetNW2Float("suitmations_persecution_cd", CurTime() + cd)
                    ent:SetNW2Float("suitmations_persecution_cd_dur", cd)
                end
            end


            if ent:GetNW2Bool("suitmations_slumber_mode") then
                radiationregen = 0.2 * ent.Nickpills_pillarchase_suitmations_DeitySlumber_regeneratemultiplyer
                ply:SetNWFloat("DisablePlayerMovement_duringjumpscare_pcr", CurTime() + 0.1)
                ent:SetNW2Float("suitmations_radiation_effect", CurTime() + 0.1)
            end

            ent:SetNW2Float("suitmations_radiationbar", math.Clamp( ent:GetNW2Float("suitmations_radiationbar") + radiationregen, 0, 100) )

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

                for _, ent2 in pairs(ents.FindInSphere(attackPos, 125 )) do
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

            if not ent:GetPuppet().layeredAnim then
                ent:GetPuppet().layeredAnim = ent:GetPuppet():AddGesture(ACT_BARNACLE_HIT, false)
                ent:GetPuppet().layeredAnim_time = 0

                ent:GetPuppet():SetLayerWeight(ent:GetPuppet().layeredAnim, 0)
                ent:GetPuppet():SetLayerPriority(ent:GetPuppet().layeredAnim, 10)
            end

            if ent:GetNW2Bool("suitmations_holdingflare") then
                if ent:GetPuppet().layeredAnim then
                    ent:GetPuppet():SetLayerWeight(ent:GetPuppet().layeredAnim, ent:GetPuppet().layeredAnim_time)
                    ent:GetPuppet().layeredAnim_time = Lerp(FrameTime()*1, ent:GetPuppet().layeredAnim_time, 1)
                end
            else
                if ent:GetPuppet().layeredAnim then
                    ent:GetPuppet():SetLayerWeight(ent:GetPuppet().layeredAnim, ent:GetPuppet().layeredAnim_time)
                    ent:GetPuppet().layeredAnim_time = Lerp(FrameTime()*13, ent:GetPuppet().layeredAnim_time, 0)
                end
            end

            ent:GetPuppet():SetNW2Bool("suitmations_sleeping_lerp", ent:GetNW2Bool("suitmations_slumber_mode"))

        end
    end,



    GentoiDisablePlayerMovement = function(ply, ent, mv, cmd)

        if ent:GetNW2Bool("suitmations_Persecution_mode") or ent:GetNW2Float("suitmations_Persecution_speedup") > 0 then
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
        if ent:GetNW2Float("palpercy_dontmove_ability") >= CurTime() then
            cmd:ClearMovement()
        end
    end,


    nick_pcr_basepill_ui_alternativesicons = {
        ["Persecution"] = {
            ["Active"] = function(e,ply,ent)
                return ent:GetNW2Bool("suitmations_Persecution_mode")
            end,
            ["Left Click"] = {
                shouldappear = function(e,uselessvar,ply,ent) return true end,
                Name = "Trail Fire",
            },
            ["Right Click"] = {
                shouldappear = function(e,uselessvar,ply,ent) return true end,
                Name = "Cancel",
            }
        },
        ["DeitysSlumber"] = {
            ["Active"] = function(e,ply,ent)
                return ent:GetNW2Bool("suitmations_slumber_mode")
            end,
            ["Left Click"] = {
                shouldappear = function(e,uselessvar,ply,ent) return true end,
                Name = "Burst",
            },
            ["Right Click"] = {
                shouldappear = function(e,uselessvar,ply,ent) return true end,
                Name = "Cancel",
            }
        },
    },

    nick_pcr_basepill_ui_activebars = {
        ["charge"] = {
            ["Name"] = "Stamina",
            ["Active"] = function(e,ply,ent)
                return ent:GetNW2Bool("suitmations_Persecution_mode")
            end,
            ["Factor"] = function(e,ply,ent)
                return ent:GetNW2Float("suitmations_Persecution_meter")/100
            end,
            ["Color"] = Color(255, 255, 255, 255),
        },
    },

    gentoi_basepill_buttondown = function(ply,ent,button)
        local puppet = ent:GetPuppet()

        if button == ply:GetInfoNum("Nickpills_pillarchase_keybind_changecolor", KEY_0) then
            if SERVER then
                if ply:IsPlayer() then
                    net.Start("suitmations_modify_entity")
                    net.WriteEntity(ent:GetPuppet())
                    net.Send(ply)
                else
                    if ply:IsPossessed() then
                        net.Start("suitmations_modify_entity")
                        net.WriteEntity(ent:GetPuppet())
                        net.Send(ply:GetPossessor())
                    end
                end
            end
        end

        if button == KEY_T then
        end

        if button == 107 then
            if not ent.Nickpills_pillarchase_suitmations_Persecution_canuse then return end
            if ent:GetNW2Bool("suitmations_Persecution_mode") and not ent:GetNW2Bool("suitmations_Persecution_radiation_used") then
                ent:SetNW2Bool("suitmations_Persecution_radiation_used", true)
                ent:SetNW2Bool("suitmations_Persecution_radiation", true)

                Gentoi_AdvancedPillSound(
                    {
                        stringe = "pillarchaserecode/suitmations/persucution_start.wav",
                        pitchPercent = 100,
                        volume = 1,
                        soundLevel = 87
                    },
                    ent
                )   
                return
            end
        end

        if button == 108 then
            if ent:GetNW2Bool("suitmations_Persecution_mode") then
                ent:SetNW2Bool("suitmations_Persecution_mode", false)
                return
            end
        end

        if button == 107 then
            if ent:GetNW2Bool("suitmations_slumber_mode") then
                if ent:GetNW2Float("suitmations_radiationbar") - ent.Nickpills_pillarchase_suitmations_DeitySlumber_pulse_raiationcost >= 0 then
                    if ent:GetNW2Float("suitmations_deitysslumber_cd") > CurTime() then return end
                    if not ent.Nickpills_pillarchase_suitmations_DeitySlumber_pulse_canuse then return end

                    ent:SetNW2Bool("suitmations_slumber_mode", false)

                    local puppet = ent:GetPuppet()
                    local dur = puppet:SequenceDuration(puppet:LookupSequence("DeitysSlumber_burst"))
                    ply:SetNWFloat("DisablePlayerMovement_duringjumpscare_pcr", CurTime() + dur)
                    ent:SetNW2Float("DeitysSlumber_burst_duration", CurTime() + dur)

                    ent:PillAnim("DeitysSlumber_burst")
                    ent:SetNW2Float("suitmations_radiationbar", math.Clamp( ent:GetNW2Float("suitmations_radiationbar") - ent.Nickpills_pillarchase_suitmations_DeitySlumber_pulse_raiationcost, 0, 100) )
                
                    Gentoi_AdvancedPillSound(
                        {
                            stringe = "pillarchaserecode/suitmations/WakeUp.wav",
                            pitchPercent = 100,
                            volume = 1,
                            soundLevel = 87
                        },
                        ent
                    )
                    Gentoi_AdvancedPillSound(
                        {
                            stringe = "pillarchaserecode/suitmations/pulsesoun.wav",
                            pitchPercent = 100,
                            volume = 1,
                            soundLevel = 87
                        },
                        ent
                    )
                    Gentoi_AdvancedPillSound(
                        {
                            stringe = "pillarchaserecode/suitmations/ChargeUp.wav",
                            pitchPercent = 100,
                            volume = 2,
                            soundLevel = 87
                        },
                        ent
                    )   
                    Gentoi_AdvancedPillSound(
                        {
                            stringe = "pillarchaserecode/suitmations/BurstChargeup.wav",
                            pitchPercent = 100,
                            volume = 2,
                            soundLevel = 87
                        },
                        ent
                    )   

                    local effectdata = EffectData()
                    effectdata:SetOrigin(ent:GetPos() + ent:GetPuppet():OBBCenter())
                    effectdata:SetEntity(ent:GetPuppet())

                    util.Effect("suitmations_radiation_burst_charge", effectdata)

                    ent:SetNW2Float("suitmations_radiation_burst_charge_camzoomin", CurTime()+1.8)

                    timer.Simple(dur-0.1,function()
                        if !IsValid(ent) then return end
                        local cd = ent.Nickpills_pillarchase_suitmations_DeitySlumber_pulse_cd
                        ent:SetNW2Float("suitmations_deitysslumber_cd", CurTime() + cd)
                        ent:SetNW2Float("suitmations_deitysslumber_cd_dur", cd)
                    end)
                    timer.Simple(1.75,function()
                        if !IsValid(ent) then return end
                        ent:SetNW2Float("suitmations_radiation_burst_charge_camzoomout", CurTime()+1.2)
                    end)

                    timer.Simple(1.8,function()
                        if !IsValid(ent) then return end

                        Gentoi_AdvancedPillSound(
                            {
                                stringe = "pillarchaserecode/suitmations/Burst2.wav",
                                pitchPercent = 100,
                                volume = 1.3,
                                soundLevel = 87
                            },
                            ent
                        )   
                        Gentoi_AdvancedPillSound(
                            {
                                stringe = "pillarchaserecode/suitmations/Burst.wav",
                                pitchPercent = 100,
                                volume = 2,
                                soundLevel = 87
                            },
                            ent
                        )   


                        ent:SetNW2Float("suitmations_radioactive_explosion", CurTime() + 1)

                        local attackPos = ent:GetPuppet():GetPos() + ent:GetPuppet():GetUp()*40 + ent:GetPuppet():GetForward()*0


                        for _, ent2 in pairs(ents.FindInSphere(attackPos, 900 )) do
                            if (ent2:IsPlayer() or ent2:IsNextBot() or ent2:IsNPC()) and ent2:Health() >= 0.1 then
                                if ent2 == ply then continue end
                                if ent2:IsPlayer() and ent2:Team() == TEAM_SPECTATOR then continue end
                                if bit.band(ent2:GetFlags(), FL_NOTARGET) ~= 0 then continue end

                                if not ConsideredAsEnemy_basepills(ply, ent, ent2) then continue end

                                if IsValid(ent2) then

                                    Gentoi_dynamic_attacking({
                                        ply = ply,
                                        target = ent2,
                                        DamageNumb = ent.Nickpills_pillarchase_suitmations_Damage_DeitysSlumber_burst,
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
                    end)
                    return
                end
            end
            --[[explode

            ]]
        end

        if button == 108 then
            if ent:GetNW2Bool("suitmations_slumber_mode") then
                if ent:GetNW2Float("suitmations_deitysslumber_cd") > CurTime() then return end
                ent:SetNW2Bool("suitmations_slumber_mode", false)

                local puppet = ent:GetPuppet()
                local dur = puppet:SequenceDuration(puppet:LookupSequence("DeitysSlumberEnd"))
                ply:SetNWFloat("DisablePlayerMovement_duringjumpscare_pcr", CurTime() + dur)

                ent:PillAnim("DeitysSlumberEnd")
            
                Gentoi_AdvancedPillSound(
                    {
                        stringe = "pillarchaserecode/suitmations/WakeUp.wav",
                        pitchPercent = 100,
                        volume = 1,
                        soundLevel = 87
                    },
                    ent
                )

                timer.Simple(dur-0.1,function()
                    if !IsValid(ent) then return end
                    local cd = ent.Nickpills_pillarchase_suitmations_DeitySlumber_cancel_cd
                    ent:SetNW2Float("suitmations_deitysslumber_cd", CurTime() + cd)
                    ent:SetNW2Float("suitmations_deitysslumber_cd_dur", cd)
                end)

                return
            end
        end

    
        if button == ply:GetInfoNum("Nickpills_pillarchase_suitmations_keybind_Persecution", KEY_R) then

            if ent:GetNW2Bool("InSwing_agatha") then return end
            if ent.InSwing_agatha_bool then return end
            
            if not ent.Nickpills_pillarchase_suitmations_Persecution_canuse then return end
            if ent:GetNW2Float("suitmations_persecution_cd") > CurTime() then return end
            if ply:GetNWFloat("DisablePlayerMovement_duringjumpscare_pcr") >= CurTime() then return end
            if ent:GetNW2Bool("suitmations_Persecution_mode") then return end
            if ent:GetNW2Float("suitmations_Persecution_speedup") > 0 then return end
            if ent:GetNW2Bool("suitmations_slumber_mode") then return end
            if ent:GetNW2Bool("suitmations_holdingflare") then return end

            if SERVER then
                local puppet = ent:GetPuppet()
                local dur = puppet:SequenceDuration(puppet:LookupSequence("PersecutionStart"))
                ply:SetNWFloat("DisablePlayerMovement_duringjumpscare_pcr", CurTime() + dur)
                ent:PillAnim("PersecutionStart")

                Gentoi_AdvancedPillSound(
                    {
                        stringe = "pillarchaserecode/suitmations/persucution_start.wav",
                        pitchPercent = 100,
                        volume = 1,
                        soundLevel = 87
                    },
                    ent
                )   

                ent:SetNW2Bool("suitmations_Persecution_radiation_used", false)
                ent:SetNW2Bool("suitmations_Persecution_radiation", false)


                timer.Simple(dur,function()
                    if !IsValid(ent) then return end
                    ent:SetNW2Bool("suitmations_Persecution_mode", true)
                    ent:SetNW2Float("suitmations_Persecution_meter", 100)
                    ent:SetNW2Float("suitmations_Persecution_speedup", 200)
                end)
            end
        end

        if button == ply:GetInfoNum("Nickpills_pillarchase_suitmations_keybind_DivineFlare", 108) then

            if ent:GetNW2Bool("InSwing_agatha") then return end
            if ent.InSwing_agatha_bool then return end
            
            if SERVER then
                if not ent.Nickpills_pillarchase_suitmations_DivineFlare_canuse then return end
                if ent:GetNW2Float("suitmations_divineflar_cd") > CurTime() then return end
                if ply:GetNWFloat("DisablePlayerMovement_duringjumpscare_pcr") >= CurTime() then return end
                if ent:GetNW2Bool("suitmations_Persecution_mode") then return end
                if ent:GetNW2Float("suitmations_Persecution_speedup") > 0 then return end
                if ent:GetNW2Bool("suitmations_slumber_mode") then return end
                if ent:GetNW2Bool("suitmations_holdingflare") then return end
            
                Gentoi_AdvancedPillSound(
                    {
                        stringe = "pillarchaserecode/suitmations/flarechargeup.wav",
                        pitchPercent = 100,
                        volume = 1,
                        soundLevel = 87
                    },
                    ent
                )

                ent:SetNW2Bool("suitmations_holdingflare", true)

                timer.Simple(2.6, function()
                    if !IsValid(ent) then return end
                    ent:SetNW2Bool("suitmations_holdingflare", false)

                    local puppet = ent:GetPuppet()
                    local dur = puppet:SequenceDuration(puppet:LookupSequence("DivineFlareAnim"))
                    ply:SetNWFloat("DisablePlayerMovement_duringjumpscare_pcr", CurTime() + dur)
                    ent:SetNW2Float("DivineFlareAnim_duration_ability", CurTime() + dur)
                    ent:SetNW2Float("DivineFlareAnim_duration", CurTime() + 2.85)
                    ent:PillAnim("DivineFlareAnim")


                    Gentoi_AdvancedPillSound(
                        {
                            stringe = "pillarchaserecode/suitmations/Suitmationsspray.wav",
                            pitchPercent = 100,
                            volume = 1,
                            soundLevel = 87
                        },
                        ent
                    )
                
                    Gentoi_AdvancedPillSound(
                        {
                            stringe = "pillarchaserecode/suitmations/flarerelease.wav",
                            pitchPercent = 100,
                            volume = 1,
                            soundLevel = 87
                        },
                        ent
                    )

                    ent:SetNW2Bool("suitmations_DivineFlare_distribute_mode", true)

                    timer.Simple(dur-0.8,function()
                        if !IsValid(ent) then return end
                        ent:StopSound("pillarchaserecode/suitmations/Suitmationsspray.wav")

                        Gentoi_AdvancedPillSound(
                            {
                                stringe = "pillarchaserecode/suitmations/firespraystop.wav",
                                pitchPercent = 100,
                                volume = 1,
                                soundLevel = 87
                            },
                            ent
                        )

                    end)

                    timer.Simple(dur-0.1,function()
                        if !IsValid(ent) then return end
                        local cd = ent.Nickpills_pillarchase_suitmations_DivineFlare_cd
                        ent:SetNW2Float("suitmations_divineflar_cd", CurTime() + cd)
                        ent:SetNW2Float("suitmations_divineflar_cd_dur", cd)

                    end)
                end)
            end
        end

        if button == ply:GetInfoNum("Nickpills_pillarchase_suitmations_keybind_DeitysSlumber", KEY_F) then

            if ent:GetNW2Bool("InSwing_agatha") then return end
            if ent.InSwing_agatha_bool then return end
            
            if not ent.Nickpills_pillarchase_suitmations_DeitySlumber_canuse then return end
            if ent:GetNW2Float("suitmations_deitysslumber_cd") > CurTime() then return end
            if ply:GetNWFloat("DisablePlayerMovement_duringjumpscare_pcr") >= CurTime() then return end
            if ent:GetNW2Bool("suitmations_Persecution_mode") then return end
            if ent:GetNW2Float("suitmations_Persecution_speedup") > 0 then return end
            if ent:GetNW2Bool("suitmations_slumber_mode") then return end
            if ent:GetNW2Bool("suitmations_holdingflare") then return end

            ent:SetNW2Bool("suitmations_slumber_mode", true)
            local puppet = ent:GetPuppet()
            local dur = puppet:SequenceDuration(puppet:LookupSequence("DeitysSlumberStart"))
            ply:SetNWFloat("DisablePlayerMovement_duringjumpscare_pcr", CurTime() + dur)

            ent:PillAnim("DeitysSlumberStart")

            Gentoi_AdvancedPillSound(
                {
                    stringe = "pillarchaserecode/suitmations/SlumberStart.wav",
                    pitchPercent = 100,
                    volume = 1,
                    soundLevel = 87
                },
                ent
            )
            local cd = ent.Nickpills_pillarchase_suitmations_DeitySlumber_cd
            ent:SetNW2Float("suitmations_deitysslumber_cd", CurTime() + cd)
            ent:SetNW2Float("suitmations_deitysslumber_cd_dur", cd)
        end
    end,
    
    gentoi_basepill_buttonup = function(ply,ent,button)
    end,

    attack = {
        mode = 'trigger',
        func = function(ply, ent)
            if ply:GetNWFloat("DisablePlayerMovement_duringjumpscare_pcr") >= CurTime() then return end
            if ent:GetNW2Bool("suitmations_Persecution_mode") then return end
            if ent:GetNW2Float("suitmations_Persecution_speedup") > 0 then return end
            if ent:GetNW2Bool("suitmations_slumber_mode") then return end
            if ent:GetNW2Bool("suitmations_holdingflare") then return end

            if ent:GetNW2Bool("InSwing_agatha") then return end
            if ent.InSwing_agatha_bool then return end

            local puppet = ent:GetPuppet()
            local chosen = ACT_RANGE_ATTACK1
            local layeredAnim = puppet:AddGesture(chosen, false)

            local current = 0
            local playbackRate = 1.3
            local fadeInTime = 0.25
            local fadeOutTime = 0.35

            timer.Simple(0.8 * (1/playbackRate), function()
                if !IsValid(ent) then return end

                local nearest = ent:GetNW2Entity("InSwing_agatha_entity")

                if IsValid(nearest) then
                    if SERVER and ply:IsPlayer() then
                        net.Start("ShakeCamera_gentoim1")
                        net.Send(ply)
                    end
                    local typeofdamage = ent.Nickpills_pillarchase_suitmations_Damage_m1_normal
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
                    stringe = "pillarchaserecode/suitmations/m1.wav",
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