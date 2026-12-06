AddCSLuaFile()


local fogborn_colors = {
    [0] = {0.322*0.75, 0.204*0.75, 0.216*0.75},       -- skin
    [1] = {0.65, 0, 0}, -- Skin
    [2] = {0, 0, 0}, -- Teeth
    [3] = {0.110, 0.071, 0.075}, -- Teeth
    [4] = {0.733, 0.635, 0.565}, -- Teeth
    [5] = {1, 1, 1}, -- Teeth
    [6] = {0.6, 0, 0} -- Teeth
}

if SERVER then
    util.AddNetworkString("fogborn_bodycolor_editor_closed")
    util.AddNetworkString("fogborn_modify_entity")


    net.Receive("fogborn_bodycolor_editor_closed", function(_, ply)
        local ent = net.ReadEntity()
        local Float = net.ReadFloat()
        local Vector = net.ReadVector()

        if !IsValid(ply) or !IsValid(ent) then return end
        if ent:GetModel() ~= "models/nick/pillarchaserecode/fogborn.mdl" then return end

        ent:SetNW2Float("fogborn_bodygroupcolor_"..Float.. "R", Vector.x )
        ent:SetNW2Float("fogborn_bodygroupcolor_"..Float.. "G", Vector.y )
        ent:SetNW2Float("fogborn_bodygroupcolor_"..Float.. "B", Vector.z )
    end)

    hook.Add("OnEntityCreated", "fogborn_bodycolor_check_spawn", function(ent)
        if !IsValid(ent) then return end

        timer.Simple(0, function()
            if !IsValid(ent) then return end
            if ent:GetModel() ~= "models/nick/pillarchaserecode/fogborn.mdl" then return end

            for i, v in pairs(fogborn_colors) do
                ent:SetNW2Float("fogborn_bodygroupcolor_" .. i .. "R", v[1])
                ent:SetNW2Float("fogborn_bodygroupcolor_" .. i .. "G", v[2])
                ent:SetNW2Float("fogborn_bodygroupcolor_" .. i .. "B", v[3])
            end
        end)
    end)


    local fogborn_list = {}

    function fogborn_eletricuted_pc2_status(target, fee)
        if not fogborn_list[target] then
            local effectData = EffectData()
            effectData:SetEntity(target)
            effectData:SetOrigin(target:GetPos())
            util.Effect("fogborn_Staticbiosis_loop_target", effectData)
        end
        fogborn_list[target] = {
            duration = CurTime() + fee.Nickpills_pillarchase_fogborn_Staticbiosis_electrocuted_damage *0.1,
            damagepersec = 1,
            tickspeed = 0.1,
            nexttick = CurTime()
        }
    end

    hook.Add("Think", "fogborn_eletricuted_pc2_status_think", function()
        for ent, data in pairs(fogborn_list) do
            if !IsValid(ent) or data.duration <= CurTime() then
                fogborn_list[ent] = nil
                continue
            end

            if data.nexttick <= CurTime() then
                ent:TakeDamage(data.damagepersec)
                data.nexttick = CurTime() + data.tickspeed
            end
            ent:SetNW2Float("fogborn_eletricuted_pc2_status_vfx", CurTime()+0.2)
        end
    end)


    local fogborn_gaze_list = {}

    function fogborn_gaze_pc2_status(target,owning, owningent)
        if not fogborn_gaze_list[target] then
            fogborn_gaze_list[target] = {
                meter = 0,
                shouldgoup = CurTime()+0.2,
                owning = owning,
                owningent = owningent,
                paralyzed = false,
                paralyzed_duration = 0,
                startpos = target:GetPos(),
            }
        else
            fogborn_gaze_list[target].shouldgoup = CurTime() + 0.2
            fogborn_gaze_list[target].owning = owning
            fogborn_gaze_list[target].owningent = owningent
        end
    end


        
    hook.Add("Think", "fogborn_staremeterhandle_pc2_status_think", function()
        for ent, data in pairs(fogborn_gaze_list) do
            local factor1 = not data.paralyzed and data.meter <= 0 and data.shouldgoup < CurTime()
            local factor2 = data.paralyzed and data.paralyzed_duration <= CurTime()
            if !IsValid(ent) or !IsValid(data.owningent) or factor1 or factor2 then
                fogborn_gaze_list[ent] = nil
                if IsValid(ent) then
                    ent:SetNW2Float("Fogborn_staring_pc2_meter", 0)
                    ent:SetNW2Float("fogborn_staring_pc2_status_vfx", CurTime()+0)
                end
                continue
            end

            if not data.paralyzed then
                ent:SetNW2Float("Fogborn_staring_pc2_meter", 
                    math.Clamp(ent:GetNW2Float("Fogborn_staring_pc2_meter") + (data.shouldgoup >= CurTime() and 0.6 * data.owningent.Nickpills_pillarchase_fogborn_ParalyzingGaze_victom_meterincrease_multiplyer or -0.2 * data.owningent.Nickpills_pillarchase_fogborn_ParalyzingGaze_victom_meterdecrease_multiplyer), 0, 100 ) )
                ent:SetNW2Float("fogborn_staring_pc2_status_vfx", CurTime()+0.2)
                data.meter = ent:GetNW2Float("Fogborn_staring_pc2_meter")

                if ent:GetNW2Float("Fogborn_staring_pc2_meter") >= 100 then
                    ent:SetNW2Float("Fogborn_staring_pc2_meter", 0)
                    data.paralyzed = true
                    data.paralyzed_duration = CurTime() + data.owningent.Nickpills_pillarchase_fogborn_ParalyzingGaze_Paralyzed_duration
                    data.startpos = ent:GetPos()

                    if IsValid(data.owning) then
                        if data.owning.fogborninteract then
                            data.owning.fogborninteract(ent)
                        end
                    end

                    local effectData = EffectData()
                    effectData:SetEntity(ent)
                    effectData:SetOrigin(ent:GetPos())
                    util.Effect("fogborn_stun_loop_target", effectData)
                    ent:SetNW2Float("fogborn_staring_pc2_status_vfx_stunned", CurTime()+0.2)

                end
                ent:SetNW2Float("fogborn_staring_pc2_status_vfx_holding", CurTime()+0.2)
            else
                ent:SetPos(data.startpos)

                if ent:IsPlayer() then
                    if IsValid(data.owning) then
                        local eyeangles = ((data.owning:GetPos()+Vector(0,0,40)) - ent:EyePos()):Angle()

                        eyeangles.p = math.Clamp(eyeangles.p, -89, 89)
                        eyeangles.r = 0

                        ent:SetEyeAngles(LerpAngle(FrameTime()*7, ent:EyeAngles(), eyeangles))
                    end
                else
                    if IsValid(data.owning) then
                        local angletowards = (data.owning:GetPos()-ent:GetPos()):Angle()
                        ent:SetAngles( LerpAngle(FrameTime()*7, ent:GetAngles(),angletowards) )
                    end
                end
                ent:SetNW2Float("fogborn_staring_pc2_status_vfx_stunned", CurTime()+0.2)

            end
        end
    end)
else

    local vignete = Material("icons/pillarchase/vignete.png")
    hook.Add("HUDPaint", "fogborn_eletricuted_pc2_status_hud", function()
        local ply = LocalPlayer()
        local screenW, screenH = ScrW(), ScrH()
        --
        ply.fogborn_eletricuted_pc2_status_vfx_lerp = ply.fogborn_eletricuted_pc2_status_vfx_lerp and Lerp(FrameTime() * 3, ply.fogborn_eletricuted_pc2_status_vfx_lerp, ply:GetNW2Float("fogborn_eletricuted_pc2_status_vfx") >= CurTime() and 1 or 0) or 0
        if ply.fogborn_eletricuted_pc2_status_vfx_lerp >= 0.02 then

            surface.SetMaterial(vignete)
            surface.SetDrawColor(175,215,255,255*ply.fogborn_eletricuted_pc2_status_vfx_lerp)
            surface.DrawTexturedRect( 0, 0, screenW, screenH )

        end

        ply.fogborn_staring_pc2_status_vfx_stunned_lerp = ply.fogborn_staring_pc2_status_vfx_stunned_lerp and Lerp(FrameTime() * 3, ply.fogborn_staring_pc2_status_vfx_stunned_lerp, (ply:GetNW2Float("fogborn_staring_pc2_status_vfx_stunned") >= CurTime() or ply:GetNW2Float("fogborn_staring_pc2_status_vfx_holding") >= CurTime()) and 1 or 0) or 0
        if ply.fogborn_staring_pc2_status_vfx_stunned_lerp >= 0.02 then

            local pulse = math.abs(math.sin(CurTime() * 2))
            local alpha = 100 + (pulse * 155)

            surface.SetMaterial(vignete)
            surface.SetDrawColor(255, 0, 0, alpha * ply.fogborn_staring_pc2_status_vfx_stunned_lerp)
            surface.DrawTexturedRect(0, 0, screenW, screenH)
        end
    end)


    local fogborn_bodycolor_preferences = {}

    if file.Exists("nickpills/fogborn_bodycolor_preferences3.json", "DATA") then
        fogborn_bodycolor_preferences = util.JSONToTable(file.Read("nickpills/fogborn_bodycolor_preferences3.json", "DATA")) or {}
    end

    local fogborndrawfunction = function(self, ent)
        local frame = vgui.Create("DFrame")
        frame:SetTitle("")
        frame:SetSize(760, 760)
        frame:Center()
        frame:MakePopup()
        frame:SetSizable(true)

        frame.Paint = function(self, w, h)
            draw.RoundedBox(8, 0, 0, w, h, Color(28, 30, 36))
            draw.RoundedBoxEx(8, 0, 0, w, 40, Color(42, 45, 54), true, true, false, false)

            draw.SimpleText("fogborn  /  BODY COLOR EDITOR", "DermaDefaultBold", 16, 20, Color(240, 240, 245), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        ent.CurrentlyBeingEdited_pc2_fogborn = true

        local haloHook = "fogbornBodycolorEditorHalo_" .. ent:EntIndex()

        hook.Add("PreDrawHalos", haloHook, function()
            if not IsValid(frame) or not IsValid(ent) then
                hook.Remove("PreDrawHalos", haloHook)
            
                if IsValid(ent) then ent.CurrentlyBeingEdited_pc2_fogborn = false end
                return
            end

            local pulse = (math.sin(CurTime() * 3) + 1) / 2

            halo.Add( {ent}, Color( 100 + pulse * 100, 80 + pulse * 80, 255, 255 ), 2 + pulse * 4, 2 + pulse * 4, 2, true, false )
        end)

        frame.OnClose = function(self)
            if !IsValid(ent) then return end
            hook.Remove("PreDrawHalos", haloHook)
            for i = 0, ent:GetNumBodyGroups() - 1 do
                local vector3 = ent["fogborn_bodygroupcolor_" .. i]

                if vector3 then
                    net.Start("fogborn_bodycolor_editor_closed")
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

            ent.CurrentlyBeingEdited_pc2_fogborn = false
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

            for name in pairs(fogborn_bodycolor_preferences) do
                preferenceList:AddChoice(name)
            end

            if selectedName and fogborn_bodycolor_preferences[selectedName] then
                preferenceList:SetValue(selectedName)
            end
        end

        local function SavePresetFile()
            file.Write("nickpills/fogborn_bodycolor_preferences3.json", util.TableToJSON(fogborn_bodycolor_preferences, true))
        end

        local function GetCurrentColors()
            local colors = {}

            for i = 0, ent:GetNumBodyGroups() - 1 do
                local color = ent["fogborn_bodygroupcolor_" .. i] or {1, 1, 1}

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

            local bodygroupcolor = ent["fogborn_bodygroupcolor_" .. bodygroupID] or {1, 1, 1}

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

                ent["fogborn_bodygroupcolor_" .. bodygroupID] = { color.r / 255, color.g / 255, color.b / 255 }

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
                    ent["fogborn_bodygroupcolor_" .. bodygroupID] = { color[1], color[2], color[3] }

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

            if fogborn_bodycolor_preferences[name] then
                Derma_Query(
                    "A preset with this name already exists. Overwrite it?",
                    "Overwrite Preset",
                    "Overwrite",
                    function()
                        if not IsValid(ent) then return end

                        fogborn_bodycolor_preferences[name] = GetCurrentColors()
                        SavePresetFile()
                        RefreshPresetList(name)
                        preferenceName:SetText("")
                    end,
                    "Cancel"
                )

                return
            end

            fogborn_bodycolor_preferences[name] = GetCurrentColors()

            SavePresetFile()
            RefreshPresetList(name)
            preferenceName:SetText("")
        end

        saveButton.DoClick = function()
            if not IsValid(ent) then return end

            local name = preferenceList:GetValue()

            if not fogborn_bodycolor_preferences[name] then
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

                    fogborn_bodycolor_preferences[name] = GetCurrentColors()

                    SavePresetFile()
                    RefreshPresetList(name)
                end,
                "Cancel"
            )
        end

        loadButton.DoClick = function()
            if not IsValid(ent) then return end

            local name = preferenceList:GetValue()
            local colors = fogborn_bodycolor_preferences[name]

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

            if not fogborn_bodycolor_preferences[name] then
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
                    if not fogborn_bodycolor_preferences[name] then return end

                    fogborn_bodycolor_preferences[name] = nil

                    SavePresetFile()
                    RefreshPresetList()
                end,
                "Cancel"
            )
        end

        resetColorsButton.DoClick = function()
            if not IsValid(ent) then return end

            local colors = {
                [0] = {0.322, 0.204, 0.216},       -- skin
                [1] = {0.65, 0, 0}, -- Skin
                [2] = {0, 0, 0}, -- Teeth
                [3] = {0.110, 0.071, 0.075}, -- Teeth
                [4] = {0.733, 0.635, 0.565}, -- Teeth
                [5] = {1, 1, 1}, -- Teeth
                [6] = {0.6, 0, 0} -- Teeth
            }

            Derma_Query(
                "Restore the original fogborn bodygroup colors?",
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


    net.Receive("fogborn_modify_entity", function()
        local ply = LocalPlayer()
        local ent = net.ReadEntity()

        if !IsValid(ply) then return end
        if !IsValid(ent) then return end

        fogborndrawfunction(ent, ent)
    end)


    properties.Add("ragdoll_custom_property_fogborn", {
        MenuLabel = "Edit Bodycolor",
        Order = 1000,
        MenuIcon = "icon16/color_wheel.png",

        Filter = function(self, ent, ply)
            if not IsValid(ent) then return false end
            if ent:GetModel() ~= "models/nick/pillarchaserecode/fogborn.mdl" then return false end

            return true
        end,

        Action = function(self, ent)
            fogborndrawfunction(self, ent)
        end,

        Receive = function(self, length, ply)
        end
    })


    hook.Add("PostDrawTranslucentRenderables", "fogborn_colorcode_pillarchase2recode", function()
        local ply = LocalPlayer()
        for _, ent in pairs(ents.FindByModel("models/nick/pillarchaserecode/fogborn.mdl")) do
            if not IsValid(ent) then continue end
            if ent:GetNoDraw() then continue end

            if not ent.CurrentlyBeingEdited_pc2_fogborn then
                for i = 0, 6 do
                    ent["fogborn_bodygroupcolor_" .. i] = {
                        ent:GetNW2Float("fogborn_bodygroupcolor_" .. i .. "R"),
                        ent:GetNW2Float("fogborn_bodygroupcolor_" .. i .. "G"),
                        ent:GetNW2Float("fogborn_bodygroupcolor_" .. i .. "B")
                    }
                end
            else
                ent.fogborn_bodygroupcolor_0 = ent.fogborn_bodygroupcolor_0 or fogborn_colors[0]
                ent.fogborn_bodygroupcolor_1 = ent.fogborn_bodygroupcolor_1 or fogborn_colors[1]
                ent.fogborn_bodygroupcolor_2 = ent.fogborn_bodygroupcolor_2 or fogborn_colors[2]
                ent.fogborn_bodygroupcolor_3 = ent.fogborn_bodygroupcolor_3 or fogborn_colors[3]
                ent.fogborn_bodygroupcolor_4 = ent.fogborn_bodygroupcolor_4 or fogborn_colors[4]
                ent.fogborn_bodygroupcolor_5 = ent.fogborn_bodygroupcolor_5 or fogborn_colors[5]
                ent.fogborn_bodygroupcolor_6 = ent.fogborn_bodygroupcolor_6 or fogborn_colors[6]
            end

            local bodygroups = {}

            for i = 0, 6 do
                bodygroups[i] = ent:GetBodygroup(i)
            end
            
            render.SetBlend(ent:GetColor().a / 255)

            -- skin
            render.SetColorModulation(unpack(ent.fogborn_bodygroupcolor_0))
            ent:DrawModel()
            ent:SetBodygroup(0, 1)

            -- Shirt
            render.SetColorModulation(unpack(ent.fogborn_bodygroupcolor_1))
            ent:DrawModel()
            ent:SetBodygroup(1, 1)

            -- Shirt
            render.SetColorModulation(unpack(ent.fogborn_bodygroupcolor_2))
            ent:DrawModel()
            ent:SetBodygroup(2, 1)

            -- Shirt
            render.SetColorModulation(unpack(ent.fogborn_bodygroupcolor_3))
            ent:DrawModel()
            ent:SetBodygroup(3, 1)

            -- Shirt
            render.SetColorModulation(unpack(ent.fogborn_bodygroupcolor_4))
            ent:DrawModel()
            ent:SetBodygroup(4, 1)

            -- Shirt
            render.SetColorModulation(unpack(ent.fogborn_bodygroupcolor_5))
            ent:DrawModel()
            ent:SetBodygroup(5, 1)

            render.SetColorModulation(unpack(ent.fogborn_bodygroupcolor_6))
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

    local previewModel = ClientsideModel("models/props_phx/construct/metal_angle360.mdl", RENDERGROUP_TRANSLUCENT)
    if IsValid(previewModel) then
        previewModel:SetNoDraw(true)
        previewModel:SetRenderMode(RENDERMODE_TRANSCOLOR)
    end

    hook.Add("PostDrawTranslucentRenderables", "Fogborn_pcr_nick", function()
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

        ent.fogborn_staticbiososgbool_ability_lerp = ent.fogborn_staticbiososgbool_ability_lerp and Lerp(FrameTime()*9, ent.fogborn_staticbiososgbool_ability_lerp, ent:GetNW2Bool("fogborn_staticbiososgbool_ability") and 1 or 0) or 0
        if ent.fogborn_staticbiososgbool_ability_lerp <= 0.02 then return end
        if not IsValid(previewModel) then return end

        local alpha = 175 * ent.fogborn_staticbiososgbool_ability_lerp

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


    hook.Add("PreDrawOutlines_nick_base", "fogborn_colorcode_pillarchase2recode", function()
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

        if ent:GetNW2Bool("fogborn_pcr_bool") then 
            local EntityTable2 = {}
            for i,ent2 in ipairs(entityTable_pillarchase_recode()) do -- gent_lookatpillfunction_type1
                if ent2:GetNW2Float("fogborn_detection_visible") >= CurTime() then table.insert(EntityTable2, ent2) end
            end

            if #EntityTable2 > 0 then
                nick_base_halo.Add( EntityTable2, Color(255,0,0,255), 1, true )
            end
        end
            
    end)

end

--[[

Any survivor who looks at The Fogborn will get outlined and give a UI pop-up indicator to him.

]]

local preservedmats = {
    ["stalking"] = Material("icons/pillarchase/stalking.png"),
    ["staticbiosos"] = Material("icons/pillarchase/staticbiosos.png"),
    ["ParalyzingGaze"] = Material("icons/pillarchase/ParalyzingGaze.png"),
}

pk_pills.register('pill_pillarchaserecode_fogborn', {

    printName='Fogborn',
    pc2_recode_pill = true,
    model="models/nick/pillarchaserecode/fogborn.mdl",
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
            CrouchStart = "CrouchStart",
            CrouchEnd = "CrouchEnd",
            StaticBosisStart = "StaticBosisStart",
            StaticBosisEnd = "StaticBosisEnd",
        },
        animrates={
            CrouchStart = 1.5,
            CrouchEnd = 1.5,
            walk= function(ent)
                if ent:GetNW2Bool("fogborn_stalkingbool_ability") then return GetConVar("Nickpills_pillarchase_walkframes"):GetBool() and ent:GetPillUser():GetVelocity():Length()/90 or 1 end
                return GetConVar("Nickpills_pillarchase_walkframes"):GetBool() and ent:GetPillUser():GetVelocity():Length()/75*2 or 2
            end,
            run= function(ent)
                if ent:GetNW2Bool("fogborn_stalkingbool_ability") then return GetConVar("Nickpills_pillarchase_walkframes"):GetBool() and ent:GetPillUser():GetVelocity():Length()/90 or 1 end
                
                --if ent:GetNW2Bool("fogborn_ParalyzingGaze_ability") then return GetConVar("Nickpills_pillarchase_walkframes"):GetBool() and ent:GetPillUser():GetVelocity():Length()/75*2 or 2 end
                return GetConVar("Nickpills_pillarchase_walkframes"):GetBool() and ent:GetPillUser():GetVelocity():Length()/470*1.5 or 1.5
            end,
        },
        ShouldMoveRotate_lerpspeed={
            StaticBosisStart= function(ent)
                return 10
            end,
        },
        ShouldMoveRotate={
            StaticBosisStart= function(ent)
                return 'assignedagnles'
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
            run= function(ent)
                --if ent:GetNW2Bool("fogborn_ParalyzingGaze_ability") then return "walk" end
                if ent:GetNW2Bool("IsInstaticbiosos") then return "ref" end
                if ent:GetNW2Bool("fogborn_stalkingbool_ability") then return "CrawlWalk" end
            end,
            walk= function(ent)
                if ent:GetNW2Bool("IsInstaticbiosos") then return "ref" end
                if ent:GetNW2Bool("fogborn_stalkingbool_ability") then return "CrawlWalk" end
            end,
            idle= function(ent)
                if ent:GetNW2Bool("IsInstaticbiosos") then return "ref" end
                if ent:GetNW2Bool("fogborn_stalkingbool_ability") then return "CrawlIdle" end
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
            cameraentity = ent:GetPuppet()
        }

        if ent:GetNW2Bool("staticbiosos_camtoggle") then
            basetable =  {
                startoffset = Vector(30,0,0),  -- left-up, front-back, up-down
                dist=110,
                fov = ply:GetInfoNum("gentoipills_basefov", 80),
                id = 1,
                transition = 0.85,
                bonecenter = "Head",
                cameraentity = ent:GetPuppet()
            }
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
                return preservedmats["ParalyzingGaze"]
            end,
            keybind = function(uselessvar,ply,ent)
                local input2 = 108
                local name = input.GetKeyName(input2)
                return string.upper(name)
            end,
            cooldown = function(uselessvar,ply,ent)
                return ent:GetNW2Float("fogborn_ParalyzingGaze_cd")
            end,
            maximumcooldown = function(uselessvar,ply,ent)
                return ent:GetNWFloat("fogborn_ParalyzingGaze_cd_duration")
            end,
            Name = "Paralyzing Gaze",
            survivor = false,
            font = "CreditsText",
        },
        [2] = {
            shouldappear = function(e,uselessvar,ply,ent)
                return true
            end,
            icons = function(uselessvar,ply,ent)
                return preservedmats["staticbiosos"]
            end,
            keybind = function(uselessvar,ply,ent)
                local input2 = KEY_R
                local name = input.GetKeyName(input2)
                return string.upper(name)
            end,
            cooldown = function(uselessvar,ply,ent)
                return ent:GetNW2Float("fogborn_staticbiosos_cd")
            end,
            maximumcooldown = function(uselessvar,ply,ent)
                return ent:GetNWFloat("fogborn_staticbiosos_cd_duration")
            end,
            Name = "Staticbiosis",
        },
        [3] = {
            shouldappear = function(e,uselessvar,ply,ent)
                return true
            end,
            icons = function(uselessvar,ply,ent)
                return preservedmats["stalking"]
            end,
            keybind = function(uselessvar,ply,ent)
                local input2 = KEY_SPACE
                local name = input.GetKeyName(input2)
                return string.upper(name)
            end,
            cooldown = function(uselessvar,ply,ent)
                return ent:GetNW2Float("fogborn_stalking_cd")
            end,
            maximumcooldown = function(uselessvar,ply,ent)
                return ent:GetNWFloat("fogborn_stalking_cd_duration")
            end,
            Name = "Stalking Stance",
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
                    stringe = "pillarchaserecode/fogborn/step1.wav",
                    pitchPercent = 100,
                    volume = ent:GetNW2Bool("fogborn_stalkingbool_ability") and 0.3 or 2,
                    soundLevel = 90
                },
                ent
            )

        end
    end,



    gentoi_basepill_uifunction_drawfunction=function(ply,ent,puppet)

        -- had to ask someone for this part of the code :,)
        local EntityTable = {}

        for i, v in ipairs(entityTable_pillarchase_recode()) do
            if not IsValid(v) then continue end

            local meter = v:GetNW2Float("Fogborn_staring_pc2_meter")

            if meter >= 0.1 then

                local pos = v:WorldSpaceCenter() + Vector(0, 0, 60)
                local screenPos = pos:ToScreen()

                if screenPos.visible then

                    local barWidth = 200
                    local barHeight = 20

                    local x = screenPos.x - barWidth / 2
                    local y = screenPos.y

                    draw.RoundedBox(4, x, y, barWidth, barHeight, Color(0, 0, 0, 200))

                    draw.RoundedBox(4, x + 2, y + 2, (barWidth - 4) * math.Clamp(meter/100, 0, 1), barHeight - 4, Color(255, 0, 0, 255))
                end
            end
        end
    end,

    gentoi_basepill_settingsinit = function(ply, ent)
        ent.nick_pc2_settingsapplied_state1 = 1
        if SERVER then

            ent.Nickpills_pillarchase_fogborn_health_fogborn = GetConVar("Nickpills_pillarchase_fogborn_health_fogborn"):GetFloat()

            -- base stats
            ent.Nickpills_pillarchase_fogborn_walk_normal = GetConVar("Nickpills_pillarchase_fogborn_walk_normal"):GetFloat()
            ent.Nickpills_pillarchase_fogborn_run_normal = GetConVar("Nickpills_pillarchase_fogborn_run_normal"):GetFloat()
            ent.Nickpills_pillarchase_fogborny_crawl_normal = GetConVar("Nickpills_pillarchase_fogborny_crawl_normal"):GetFloat()
            ent.Nickpills_pillarchase_fogborn_jumppower_normal = GetConVar("Nickpills_pillarchase_fogborn_jumppower_normal"):GetFloat()

            -- Staticbiosis stats
            ent.Nickpills_pillarchase_fogborn_walk_Staticbiosis = GetConVar("Nickpills_pillarchase_fogborn_walk_Staticbiosis"):GetFloat()
            ent.Nickpills_pillarchase_fogborn_run_Staticbiosis = GetConVar("Nickpills_pillarchase_fogborn_run_Staticbiosis"):GetFloat()
            ent.Nickpills_pillarchase_fogborny_crawl_Staticbiosis = GetConVar("Nickpills_pillarchase_fogborny_crawl_Staticbiosis"):GetFloat()
            ent.Nickpills_pillarchase_fogborn_jumppower_Staticbiosis = GetConVar("Nickpills_pillarchase_fogborn_jumppower_Staticbiosis"):GetFloat()

            -- Stalking Stance stats
            ent.Nickpills_pillarchase_fogborn_walk_stalkingstance = GetConVar("Nickpills_pillarchase_fogborn_walk_stalkingstance"):GetFloat()
            ent.Nickpills_pillarchase_fogborn_run_stalkingstance = GetConVar("Nickpills_pillarchase_fogborn_run_stalkingstance"):GetFloat()
            ent.Nickpills_pillarchase_fogborny_crawl_stalkingstance = GetConVar("Nickpills_pillarchase_fogborny_crawl_stalkingstance"):GetFloat()
            ent.Nickpills_pillarchase_fogborn_jumppower_stalkingstance = GetConVar("Nickpills_pillarchase_fogborn_jumppower_stalkingstance"):GetFloat()

            -- Stalking Stance Rage stats
            ent.Nickpills_pillarchase_fogborn_walk_stalkingstance_rage = GetConVar("Nickpills_pillarchase_fogborn_walk_stalkingstance_rage"):GetFloat()
            ent.Nickpills_pillarchase_fogborn_run_stalkingstance_rage = GetConVar("Nickpills_pillarchase_fogborn_run_stalkingstance_rage"):GetFloat()
            ent.Nickpills_pillarchase_fogborny_crawl_stalkingstance_rage = GetConVar("Nickpills_pillarchase_fogborny_crawl_stalkingstance_rage"):GetFloat()
            ent.Nickpills_pillarchase_fogborn_jumppower_stalkingstance_rage = GetConVar("Nickpills_pillarchase_fogborn_jumppower_stalkingstance_rage"):GetFloat()

            -- damage stats
            ent.Nickpills_pillarchase_fogborn_m1_damage = GetConVar("Nickpills_pillarchase_fogborn_m1_damage"):GetFloat()
            ent.Nickpills_pillarchase_fogborn_m1_stalkingstance = GetConVar("Nickpills_pillarchase_fogborn_m1_stalkingstance"):GetFloat()

            -- Detection
            ent.Nickpills_pillarchase_fogborn_detection = GetConVar("Nickpills_pillarchase_fogborn_detection"):GetBool()
            ent.Nickpills_pillarchase_fogborn_detection_duration = GetConVar("Nickpills_pillarchase_fogborn_detection_duration"):GetFloat()

            -- Rage
            ent.Nickpills_pillarchase_fogborn_enragedMeter_duringrage_decreasemultiplyer = GetConVar("Nickpills_pillarchase_fogborn_enragedMeter_duringrage_decreasemultiplyer"):GetFloat()
            ent.Nickpills_pillarchase_fogborn_enragedMeter_decreasemultiplyer = GetConVar("Nickpills_pillarchase_fogborn_enragedMeter_decreasemultiplyer"):GetFloat()

            -- Paralyzing Gaze
            ent.Nickpills_pillarchase_fogborn_CanUseParalyzingGaze = GetConVar("Nickpills_pillarchase_fogborn_CanUseParalyzingGaze"):GetBool()
            ent.Nickpills_pillarchase_fogborn_ParalyzingGaze_cd = GetConVar("Nickpills_pillarchase_fogborn_ParalyzingGaze_cd"):GetFloat()
            ent.Nickpills_pillarchase_fogborn_ParalyzingGaze_staminadrain_multiplyer = GetConVar("Nickpills_pillarchase_fogborn_ParalyzingGaze_staminadrain_multiplyer"):GetFloat()
            ent.Nickpills_pillarchase_fogborn_ParalyzingGaze_victom_meterincrease_multiplyer = GetConVar("Nickpills_pillarchase_fogborn_ParalyzingGaze_victom_meterincrease_multiplyer"):GetFloat()
            ent.Nickpills_pillarchase_fogborn_ParalyzingGaze_victom_meterdecrease_multiplyer = GetConVar("Nickpills_pillarchase_fogborn_ParalyzingGaze_victom_meterdecrease_multiplyer"):GetFloat()
            ent.Nickpills_pillarchase_fogborn_ParalyzingGaze_Paralyzed_duration = GetConVar("Nickpills_pillarchase_fogborn_ParalyzingGaze_Paralyzed_duration"):GetFloat()
            ent.Nickpills_pillarchase_fogborn_ParalyzingGaze_ragemetergain = GetConVar("Nickpills_pillarchase_fogborn_ParalyzingGaze_ragemetergain"):GetFloat()

            -- Staticbiosis
            ent.Nickpills_pillarchase_fogborn_CanUseStaticbiosis = GetConVar("Nickpills_pillarchase_fogborn_CanUseStaticbiosis"):GetBool()
            ent.Nickpills_pillarchase_fogborn_Staticbiosis_cd = GetConVar("Nickpills_pillarchase_fogborn_Staticbiosis_cd"):GetFloat()
            ent.Nickpills_pillarchase_fogborn_Staticbiosis_electrocuted = GetConVar("Nickpills_pillarchase_fogborn_Staticbiosis_electrocuted"):GetBool()
            ent.Nickpills_pillarchase_fogborn_Staticbiosis_electrocuted_damage = GetConVar("Nickpills_pillarchase_fogborn_Staticbiosis_electrocuted_damage"):GetFloat()

            -- Stalking Stance
            ent.Nickpills_pillarchase_fogborn_CanUseStalkingStance = GetConVar("Nickpills_pillarchase_fogborn_CanUseStalkingStance"):GetBool()
            ent.Nickpills_pillarchase_StalkingStance_stalkingstance_cd = GetConVar("Nickpills_pillarchase_StalkingStance_stalkingstance_cd"):GetFloat()
            ent.Nickpills_pillarchase_StalkingStance_stalkingstance_staminaregen_multiplyer = GetConVar("Nickpills_pillarchase_StalkingStance_stalkingstance_staminaregen_multiplyer"):GetFloat()
            ent.Nickpills_pillarchase_StalkingStance_stalkingstance_staminause_multiplyer = GetConVar("Nickpills_pillarchase_StalkingStance_stalkingstance_staminause_multiplyer"):GetFloat()
            ent.Nickpills_pillarchase_StalkingStance_stalkingstance_m1_staminagain = GetConVar("Nickpills_pillarchase_StalkingStance_stalkingstance_m1_staminagain"):GetFloat()

        end
    end,

    gentoi_basepill_init=function(ply,ent,puppet)
        ent.formTable.gentoi_basepill_settingsinit(ply,ent,puppet)

        if SERVER then
            local health = ent.Nickpills_pillarchase_fogborn_health_fogborn or 100
            ply:SetMaxHealth(health)
            ply:SetHealth(health)
        end

        if SERVER then
            ply:SetNW2String("gentoi_chasemusic_audio","pillarchaserecode/fogborn/FogbornChaseMusic.wav")
            ent:SetNW2Bool("fogborn_pcr_bool", true)

            ply.fogborninteract = function(target)
                if !IsValid(ent) or !IsValid(ply) then return end

                Gentoi_AdvancedPillSound(
                    {
                        stringe = "pillarchaserecode/fogborn/whistle.wav",
                        pitchPercent = 100,
                        volume = 2,
                        soundLevel = 85
                    },
                    ent
                )
                ent:SetNW2Float("Fogborn_exposure_Meter_dont", CurTime() + 1)
                ent:SetNW2Float("Fogborn_exposure_Meter", math.Clamp( ent:GetNW2Float("Fogborn_exposure_Meter"), 0, 100) + ent.Nickpills_pillarchase_fogborn_ParalyzingGaze_ragemetergain  )
            end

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

                    ent:FogbornCancel_m1animation()

                    Gentoi_AdvancedPillSound(
                        {
                            stringe = "pillarchaserecode/fogborn/KilLaNIMSoundWav.wav",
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

        else
            if ply == LocalPlayer() then
                --CinemaBarEnable_gentoi(100)
            end
        end
    end,

    gentoi_basepill_onremove=function(ply,ent,puppet)
        if IsValid(ply) then
            ply:RemoveFlags(FL_NOTARGET)
            ply.fogborninteract = nil
        end
        ent:StopSound("pillarchaserecode/fogborn/staringgaze.wav")
    end,

    nick_pcr_basepill_ui_activebars = {
        ["stalk"] = {
            ["Active"] = function(e,ply,ent)
                return ent:GetNW2Bool("fogborn_stalkingbool_ability")
            end,
            ["Factor"] = function(e,ply,ent)
                return ent:GetNW2Float("fogborn_stalkingbool_Meter")/100
            end,
            ["Color"] = Color(255, 255, 25, 255),
        },
        ["gaze"] = {
            ["Active"] = function(e,ply,ent)
                return ent:GetNW2Bool("fogborn_ParalyzingGaze_ability")
            end,
            ["Factor"] = function(e,ply,ent)
                return ent:GetNW2Float("fogborn_ParalyzingGaze_Meter")/100
            end,
            ["Color"] = Color(255, 150, 150, 255),
        }
    },


    gentoi_basepill_think = function(ply, ent)
        if not ent.nick_pc2_settingsapplied_state1 then return end
        if CLIENT then
            if not ent.SetChaseMusicInitilize_agatha_gentoi then
                ent.SetChaseMusicInitilize_agatha_gentoi = true
                ply.Gentoi_Chasemusic_shouldplay_killer = function(plye, currentenemy)
                    if !IsValid(ent) then return end
                    if ent:GetNW2Bool("fogborn_stalkingbool_ability") or ent:GetNW2Bool("IsInstaticbiosos") then return true end
                    return false
                end
                ply.Gentoi_Chasemusic_shouldplay = function(plye, currentenemy)
                    if !IsValid(ent) then return end
                    if ent:GetNW2Bool("fogborn_stalkingbool_ability") or ent:GetNW2Bool("IsInstaticbiosos") then return true end
                    return false
                end
            end
        end
        if SERVER then
            if ply.SetViewOffset then ply:SetViewOffset(Vector(0,0,90)) end
            local puppet = ent:GetPuppet()
            local speed = {
                ['walk'] = ent.Nickpills_pillarchase_fogborn_walk_normal,
                ['run'] = ent.Nickpills_pillarchase_fogborn_run_normal,
                ['ducked'] = ent.Nickpills_pillarchase_fogborny_crawl_normal,
                ['jumppower'] = ent.Nickpills_pillarchase_fogborn_jumppower_normal
            }

            if ent:GetNW2Bool("fogborn_ParalyzingGaze_ability") then
                if not ent.fogborn_ParalyzingGaze_ability_bool then
                    ent.fogborn_ParalyzingGaze_ability_bool = true
                end

                if ent:GetNW2Float("fogborn_ParalyzingGaze_Meter") <= 0 then
                    ent:SetNW2Bool("fogborn_ParalyzingGaze_ability", false)
                end
                ent:SetNW2Float("fogborn_ParalyzingGaze_Meter", math.Clamp(ent:GetNW2Float("fogborn_ParalyzingGaze_Meter")-0.36 * ent.Nickpills_pillarchase_fogborn_ParalyzingGaze_staminadrain_multiplyer, 0, 100))

                speed['walk'] = 60
                speed['run'] = 350
                speed['ducked'] = 60
                speed['jumppower'] = 0



                local function IsEntityVisible(ent1, ent2)

                    if not IsValid(ent1) or not IsValid(ent2) then return false end

                    local trace = util.TraceLine({
                        start = ent1:EyePos(),
                        endpos = ent2:EyePos(),
                        filter = {ent1, ent2},
                        mask = MASK_VISIBLE
                    })

                    return not trace.Hit
                end
                
                local attackPos = ent:GetPuppet():GetPos() + ent:GetPuppet():GetUp()*40

                for _, ent2 in pairs(ents.FindInSphere(attackPos, 4000 )) do
                    if (ent2:IsPlayer() or ent2:IsNextBot() or ent2:IsNPC()) and ent2:Health() >= 0.1 then
                        if ent2 == ply then continue end
                        if ent2:IsPlayer() and ent2:Team() == TEAM_SPECTATOR then continue end
                        if bit.band(ent2:GetFlags(), FL_NOTARGET) ~= 0 then continue end

                        if not ConsideredAsEnemy_basepills(ply, ent, ent2) then continue end

                        if IsValid(ent2) then
                            if IsEntityVisible(ply, ent2) then
                                fogborn_gaze_pc2_status(ent2, ply, ent)
                            end

                        end
                    end
                end
            else
                if ent.fogborn_ParalyzingGaze_ability_bool then
                    ent.fogborn_ParalyzingGaze_ability_bool = false
                    local cd = ent.Nickpills_pillarchase_fogborn_ParalyzingGaze_cd
                    ent:SetNW2Float("fogborn_ParalyzingGaze_cd", CurTime() + cd)
                    ent:SetNW2Float("fogborn_ParalyzingGaze_cd_duration", cd)
                end

            end

            if ent.Nickpills_pillarchase_fogborn_detection then
                for _, ent2 in pairs(gent_lookatpillfunction_type1(ply, ent)) do
                    if (ent2:IsPlayer() or ent2:IsNextBot() or ent2:IsNPC()) and ent2:Health() >= 0.1 then
                        if ent2 == ply then continue end
                        if ent2:IsPlayer() and ent2:Team() == TEAM_SPECTATOR then continue end
                        if bit.band(ent2:GetFlags(), FL_NOTARGET) ~= 0 then continue end

                        if not ConsideredAsEnemy_basepills(ply, ent, ent2) then continue end

                        if IsValid(ent2) then

                            ent2:SetNW2Float("fogborn_detection_visible", CurTime()+ent.Nickpills_pillarchase_fogborn_detection_duration or 5)

                        end
                    end
                end
            end

            if not ent:GetPuppet().layeredAnim then
                ent:GetPuppet().layeredAnim = ent:GetPuppet():AddGesture(ACT_RANGE_ATTACK1_LOW, false)
                ent:GetPuppet().layeredAnim_time = 0

                ent:GetPuppet():SetLayerWeight(ent:GetPuppet().layeredAnim, 0)
                ent:GetPuppet():SetLayerPriority(ent:GetPuppet().layeredAnim, 10)
            end

            if ent:GetNW2Bool("fogborn_ParalyzingGaze_ability") then

                if not ent.StrickenSpeedBoost_bool then
                    ent.StrickenSpeedBoost_bool = true
                    Gentoi_AdvancedPillSound(
                        {
                            stringe = "pillarchaserecode/fogborn/staringgaze.wav",
                            pitchPercent = 100,
                            volume = 0.7,
                            soundLevel = 87
                        },
                        ent
                    )
                end

                if ent:GetPuppet().layeredAnim then
                    ent:GetPuppet():SetLayerWeight(ent:GetPuppet().layeredAnim, ent:GetPuppet().layeredAnim_time)
                    ent:GetPuppet().layeredAnim_time = Lerp(FrameTime()*1, ent:GetPuppet().layeredAnim_time, 1)
                end
            else
                if ent.StrickenSpeedBoost_bool then
                    ent.StrickenSpeedBoost_bool = false
                    ent:StopSound("pillarchaserecode/fogborn/staringgaze.wav")
                end

                if ent:GetPuppet().layeredAnim then
                    ent:GetPuppet():SetLayerWeight(ent:GetPuppet().layeredAnim, ent:GetPuppet().layeredAnim_time)
                    ent:GetPuppet().layeredAnim_time = Lerp(FrameTime()*13, ent:GetPuppet().layeredAnim_time, 0)
                end
            end

            if ent:GetNW2Bool("IsInstaticbiosos") then
                speed['walk'] = ent.Nickpills_pillarchase_fogborn_walk_Staticbiosis
                speed['run'] = ent.Nickpills_pillarchase_fogborn_run_Staticbiosis
                speed['ducked'] = ent.Nickpills_pillarchase_fogborny_crawl_Staticbiosis
                speed['jumppower'] = ent.Nickpills_pillarchase_fogborn_jumppower_Staticbiosis
            end


            if ent:GetNW2Bool("fogborn_stalkingbool_ability") then
                if not ent.fogborn_stalkingbool_ability then
                    ent.fogborn_stalkingbool_ability = true

                    local dur = puppet:SequenceDuration(puppet:LookupSequence("CrouchStart")) * (1/1.5)
                    ply:SetNWFloat("DisablePlayerMovement_duringjumpscare_pcr", CurTime() + dur + 0.3)

                    ent:PillAnim("CrouchStart", 1.5)

                    Gentoi_AdvancedPillSound(
                        {
                            stringe = "pillarchaserecode/fogborn/CrouchEnter.wav",
                            pitchPercent = 100,
                            volume = 0.7,
                            soundLevel = 90
                        },
                        ent
                    )

                end

                if not ent:GetNW2Bool("Fogborn_ragemode_pcr") then
                    speed['walk'] = ent.Nickpills_pillarchase_fogborn_walk_stalkingstance
                    speed['run'] = ent.Nickpills_pillarchase_fogborn_run_stalkingstance
                    speed['ducked'] = ent.Nickpills_pillarchase_fogborny_crawl_stalkingstance
                    speed['jumppower'] = ent.Nickpills_pillarchase_fogborn_jumppower_stalkingstance
                else
                    speed['walk'] = ent.Nickpills_pillarchase_fogborn_walk_stalkingstance_rage
                    speed['run'] = ent.Nickpills_pillarchase_fogborn_run_stalkingstance_rage
                    speed['ducked'] = ent.Nickpills_pillarchase_fogborny_crawl_stalkingstance_rage
                    speed['jumppower'] = ent.Nickpills_pillarchase_fogborn_jumppower_stalkingstance_rage
                end

                if ply:GetVelocity():Length() > 15 then
                    ent:SetNW2Float("fogborn_stalkingbool_Meter", math.Clamp(ent:GetNW2Float("fogborn_stalkingbool_Meter")-0.2 * ent.Nickpills_pillarchase_StalkingStance_stalkingstance_staminause_multiplyer,0, 100) )
                else
                    ent:SetNW2Float("fogborn_stalkingbool_Meter", math.Clamp(ent:GetNW2Float("fogborn_stalkingbool_Meter")+0.3 * ent.Nickpills_pillarchase_StalkingStance_stalkingstance_staminaregen_multiplyer,0, 100) )
                end

                if ent:GetNW2Float("fogborn_stalkingbool_Meter") <= 0 then
                    ent:SetNW2Bool("fogborn_stalkingbool_ability", false)
                end

            else
                if ent.fogborn_stalkingbool_ability then
                    ent.fogborn_stalkingbool_ability = false
                    
                    local dur = puppet:SequenceDuration(puppet:LookupSequence("CrouchEnd")) * (1/1.5)
                    ply:SetNWFloat("DisablePlayerMovement_duringjumpscare_pcr", CurTime() + dur + 0.3)

                    ent:PillAnim("CrouchEnd", 1.5)

                    Gentoi_AdvancedPillSound(
                        {
                            stringe = "pillarchaserecode/fogborn/crawlend.wav",
                            pitchPercent = 100,
                            volume = 0.7,
                            soundLevel = 90
                        },
                        ent
                    )


                end
            end

            if IsValid(ply) and IsValid(ent) then
                ply:SetWalkSpeed(math.Clamp(speed.walk,1,1e9))
                ply:SetRunSpeed(math.Clamp(speed.run,1,1e9))
                ply:SetCrouchedWalkSpeed(math.Clamp(speed.ducked,1,1e9))
                ply:SetJumpPower(math.Clamp(speed.jumppower,0,1e9))
            end

            local amount = 0.2 * ent.Nickpills_pillarchase_fogborn_enragedMeter_decreasemultiplyer
            if ent:GetNW2Float("Fogborn_exposure_Meter") >= 100 then
                if not ent:GetNW2Bool("Fogborn_ragemode_pcr") then
                    ent:SetNW2Bool("Fogborn_ragemode_pcr", true)
                end
            else
                if ent:GetNW2Float("Fogborn_exposure_Meter") <= 0 then
                    if ent:GetNW2Bool("Fogborn_ragemode_pcr") then
                        ent:SetNW2Bool("Fogborn_ragemode_pcr", false)
                    end
                end
            end

            if ent:GetNW2Bool("Fogborn_ragemode_pcr") then
                amount = 0.03 * ent.Nickpills_pillarchase_fogborn_enragedMeter_duringrage_decreasemultiplyer
            end

            if ent:GetNW2Float("Fogborn_exposure_Meter_dont") >= CurTime() then else
                ent:SetNW2Float("Fogborn_exposure_Meter", math.Clamp(ent:GetNW2Float("Fogborn_exposure_Meter") -amount, 0, 100 ))
            end


            if ent:GetNW2Bool("InSwing_agatha") then
                if not ent.InSwing_agatha_bool then
                    ent.InSwing_agatha_bool = true
                end
                local nearest
                local nearestDist = math.huge

                local attackPos = ent:GetPuppet():GetPos() + ent:GetPuppet():GetUp()*40 + ent:GetPuppet():GetForward()*40

                local range = 90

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

        end
    end,


    GentoiDisablePlayerMovement = function(ply, ent, mv, cmd)
    end,

    Gentoiclientsidemovement = function(ply, ent, cmd)
    end,

    nick_pcr_basepill_ui_alternativesicons = {
        ["staticbiosos"] = {
            ["Active"] = function(e,ply,ent)
                return ent:GetNW2Bool("fogborn_staticbiososgbool_ability")
            end,
            ["Left Click"] = {
                shouldappear = function(e,uselessvar,ply,ent)
                    return true
                end,
                Name = "Select Location",
            },
            ["Right Click"] = {
                shouldappear = function(e,uselessvar,ply,ent)
                    return true
                end,
                Name = "Cancel",
            }
        },
        ["paralizegaze"] = {
            ["Active"] = function(e,ply,ent)
                return ent:GetNW2Bool("fogborn_ParalyzingGaze_ability")
            end,
            ["Right Click"] = {
                shouldappear = function(e,uselessvar,ply,ent)
                    return true
                end,
                Name = "Cancel",
            }
        },
    },

    nick_pcr_basepill_vignete = {
        ["staticbiosos"] = {
            ["Active"] = function(e,ply,ent)
                return ent:GetNW2Bool("IsInstaticbiosos") or ent.IsInstaticbiosos_ui and ent.IsInstaticbiosos_ui >0.04
            end,
            ["Factor"] = function(e,ply,ent)
                local should = ent:GetNW2Bool("IsInstaticbiosos")
                ent.IsInstaticbiosos_ui = ent.IsInstaticbiosos_ui and Lerp(FrameTime()*6, ent.IsInstaticbiosos_ui, should and 1 or 0) or 0
                return ent.IsInstaticbiosos_ui
            end,
            ["Color"] = function(e,ply,ent)
                return Color(175, 215, 255, 165)
            end,
        }
    },
    nick_pcr_basepill_horizontalbar = {
        ["RageMetr"] = {
            ["Active"] = function(e,ply,ent) return true end,
            ["Name"] = "Exposure",
            ["NormalBar"] = {
                ["Color"] = function(e,ply,ent) return Color(255, 175, 175, 255) end,
                ["Factor"] = function(e,ply,ent) 
                    ent.fogborn_exposure_lerp = ent.fogborn_exposure_lerp and Lerp(FrameTime()*9, ent.fogborn_exposure_lerp, math.Clamp(ent:GetNW2Float("Fogborn_exposure_Meter")/100,0,1)) or 0
                    return ent.fogborn_exposure_lerp
                end,
            },
        }
    },

    gentoi_basepill_buttondown = function(ply,ent,button)
        local puppet = ent:GetPuppet()

        if button == ply:GetInfoNum("Nickpills_pillarchase_keybind_changecolor", KEY_0) then
            if SERVER then
                if ply:IsPlayer() then
                    net.Start("fogborn_modify_entity")
                    net.WriteEntity(ent:GetPuppet())
                    net.Send(ply)
                else
                    if ply:IsPossessed() then
                        net.Start("fogborn_modify_entity")
                        net.WriteEntity(ent:GetPuppet())
                        net.Send(ply:GetPossessor())
                    end
                end
            end
            return
        end

        if button == 108 then
            if ent:GetNW2Bool("fogborn_ParalyzingGaze_ability") then
                ent:SetNW2Bool("fogborn_ParalyzingGaze_ability", false)
                return
            end
        end

        if button == 107 then -- !!!
            if ent:GetNW2Bool("fogborn_staticbiososgbool_ability") then
                ent:SetNW2Bool("fogborn_staticbiososgbool_ability", false)

                local dur = puppet:SequenceDuration(puppet:LookupSequence("StaticBosisStart"))
                ply:SetNWFloat("DisablePlayerMovement_duringjumpscare_pcr", CurTime() + dur)

                ent:PillAnim("StaticBosisStart", 1)

                local tr = util.TraceLine({
                    start = ply:GetShootPos(),
                    endpos = ply:GetShootPos() + ply:GetAimVector() * 10000,
                    filter = {ply, ent}
                })


                local angle = (tr.HitPos - ent:GetPos()):Angle()
                angle.p = 0
                angle.r = 0

                ent:SetNW2Angle("pill_assignedangle", angle)

                Gentoi_AdvancedPillSound(
                    {
                        stringe = "pillarchaserecode/fogborn/staticbiosos_start.wav",
                        pitchPercent = 100,
                        volume = 0.7,
                        soundLevel = 90
                    },
                    ent
                )


                timer.Simple(dur-0.2, function()
                    if !IsValid(ent) then return end
                    local effectdata = EffectData()
                    effectdata:SetEntity(ent)
                    effectdata:SetOrigin(ent:GetPos())

                    util.Effect("fogborn_pcr_thunderbolt", effectdata)
                end)

                local mins, maxs = ply:GetCollisionBounds()

                local hitSurface = "wall"

                if tr.HitNormal.z > 0.7 then
                    hitSurface = "floor"
                elseif tr.HitNormal.z < -0.7 then
                    hitSurface = "ceiling"
                    tr.HitPos = tr.HitPos + tr.HitNormal* maxs.z
                else
                    tr.HitPos = tr.HitPos + tr.HitNormal* maxs.z
                end

                timer.Simple(dur, function()
                    if !IsValid(ent) or !IsValid(ply) then return end

                    local center = tr.HitPos

                    local plyMins, plyMaxs = ply:GetCollisionBounds()

                    local startRadius = math.max(
                        math.abs(plyMins.x), math.abs(plyMaxs.x),
                        math.abs(plyMins.y), math.abs(plyMaxs.y)
                    ) + 16

                    local function IsSafe(pos)
                        local hull = util.TraceHull({
                            start = pos,
                            endpos = pos,
                            mins = plyMins,
                            maxs = plyMaxs,
                            filter = {ply, ent},
                            mask = MASK_PLAYERSOLID
                        })

                        return !hull.Hit and !hull.StartSolid
                    end

                    local function FindSafePos()
                        -- First try the destination itself and nearby vertical positions.
                        local verticalOffsets = {
                            2, 8, 16, 24, 32, 48, 64, 96,
                            -8, -16, -32, -48, -64
                        }

                        for _, height in ipairs(verticalOffsets) do
                            local pos = center + Vector(0, 0, height)

                            if IsSafe(pos) then
                                return pos
                            end
                        end

                        -- Search around the destination, including indoor spaces.
                        local extraRadii = {0, 12, 24, 40, 60, 80, 110, 150, 200, 260}

                        for _, extra in ipairs(extraRadii) do
                            local radius = startRadius + extra

                            for ang = 0, 350, 10 do
                                local dir = Angle(0, ang, 0):Forward()

                                local start = center + dir * radius

                                -- Search above and below the destination.
                                local verticalSearch = {
                                    128, 64, 32, 0, -32, -64, -128
                                }

                                for _, height in ipairs(verticalSearch) do
                                    local pos = start + Vector(0, 0, height)

                                    if IsSafe(pos) then
                                        return pos
                                    end
                                end

                                -- Look for nearby floors.
                                local ground = util.TraceHull({
                                    start = start + Vector(0, 0, 128),
                                    endpos = start - Vector(0, 0, 512),
                                    mins = plyMins,
                                    maxs = plyMaxs,
                                    filter = {ply, ent},
                                    mask = MASK_PLAYERSOLID
                                })

                                if ground.Hit and !ground.StartSolid then
                                    local pos = ground.HitPos + Vector(0, 0, 2)

                                    if IsSafe(pos) then
                                        return pos
                                    end
                                end
                            end
                        end

                        return nil
                    end

                    local safePos = FindSafePos()

                    if safePos then
                        ply:SetPos(safePos)
                    else
                        -- Last attempt: progressively search above the destination.
                        for height = 128, 512, 32 do
                            local fallback = center + Vector(0, 0, height)

                            if IsSafe(fallback) then
                                ply:SetPos(fallback)
                                break
                            end
                        end
                    end


                end)

                    

                timer.Simple(dur, function()
                    if !IsValid(ent) then return end

                    ent:SetNW2Bool("IsInstaticbiosos", true)
                    ent:SetNW2Bool("staticbiosos_camtoggle", not ent:GetNW2Bool("staticbiosos_camtoggle"))


                    puppet:SetColor(Color(255,255,255,0))
                    puppet:SetRenderMode(RENDERMODE_TRANSCOLOR)

                    timer.Simple(dur*0.25 + 0.1, function()
                        if !IsValid(ent) then return end


                        local effectdata = EffectData()
                        effectdata:SetEntity(ent)
                        effectdata:SetOrigin(ent:GetPos())

                        util.Effect("fogborn_pcr_thunderbolt_loop", effectdata)

                        Gentoi_AdvancedPillSound(
                            {
                                stringe = "pillarchaserecode/fogborn/staticbiosos_duration.wav",
                                pitchPercent = 100,
                                volume = 0.7,
                                soundLevel = 90
                            },
                            ent
                        )

                        local duration = SoundDuration("pillarchaserecode/fogborn/staticbiosos_duration.wav")

                        timer.Simple(duration, function()
                            if !IsValid(ent) then return end

                            local effectdata = EffectData()
                            effectdata:SetEntity(ent)
                            effectdata:SetOrigin(ent:GetPos())

                            util.Effect("fogborn_pcr_thunderbolt", effectdata)


                            ent:SetNW2Bool("IsInstaticbiosos", false)

                            local dur = puppet:SequenceDuration(puppet:LookupSequence("StaticBosisEnd"))
                            ply:SetNWFloat("DisablePlayerMovement_duringjumpscare_pcr", CurTime() + dur)

                            ent:PillAnim("StaticBosisEnd", 1)

                            ply:SetLocalVelocity(Vector(0,0,0))
                            ply:SetVelocity(Vector(0,0,0))

                            puppet:SetColor(Color(255,255,255,255))
                            puppet:SetRenderMode(RENDERMODE_NORMAL)

                            Gentoi_AdvancedPillSound(
                                {
                                    stringe = "pillarchaserecode/fogborn/staticbiosos_end.wav",
                                    pitchPercent = 100,
                                    volume = 0.7,
                                    soundLevel = 90
                                },
                                ent
                            )

                            if ent.Nickpills_pillarchase_fogborn_Staticbiosis_electrocuted then
                                local attackPos = ent:GetPuppet():GetPos() + ent:GetPuppet():GetUp()*40

                                for _, ent2 in pairs(ents.FindInSphere(attackPos, 200 )) do
                                    if (ent2:IsPlayer() or ent2:IsNextBot() or ent2:IsNPC()) and ent2:Health() >= 0.1 then
                                        if ent2 == ply then continue end
                                        if ent2:IsPlayer() and ent2:Team() == TEAM_SPECTATOR then continue end
                                        if bit.band(ent2:GetFlags(), FL_NOTARGET) ~= 0 then continue end

                                        if not ConsideredAsEnemy_basepills(ply, ent, ent2) then continue end

                                        if IsValid(ent2) then
                                            fogborn_eletricuted_pc2_status(ent2, ent)
                                        end
                                    end
                                end
                            end

                            local cd = ent.Nickpills_pillarchase_fogborn_Staticbiosis_cd
                            ent:SetNW2Float("fogborn_staticbiosos_cd", CurTime() + cd)
                            ent:SetNW2Float("fogborn_staticbiosos_cd_duration", cd)
                        end)
                    end)

                end )

                return
            end
        end

        if button == 108 then
            if ent:GetNW2Bool("fogborn_staticbiososgbool_ability") then
                ent:SetNW2Bool("fogborn_staticbiososgbool_ability", false)
                return
            end
        end

        if button == 108 then
            if not ent.Nickpills_pillarchase_fogborn_CanUseParalyzingGaze then return end
            if ent:GetNW2Float("fogborn_ParalyzingGaze_cd") >= CurTime() then return end

            if ent:GetNW2Bool("fogborn_ParalyzingGaze_ability") then return end
            if ent:GetNW2Bool("fogborn_staticbiososgbool_ability") then return end
            if ent:GetNW2Bool("fogborn_stalkingbool_ability") then return end
            if ent:GetNW2Bool("IsInstaticbiosos") then return end

            if ent:GetNW2Bool("InSwing_agatha") then return end
            if ent.InSwing_agatha_bool then return end

            if ply:GetNWFloat("DisablePlayerMovement_duringjumpscare_pcr") >= CurTime() then return end
            
            ent:SetNW2Bool("fogborn_ParalyzingGaze_ability", true)
            ent:SetNW2Float("fogborn_ParalyzingGaze_Meter", 100)
        end

        if button == KEY_SPACE then
            if not ent.Nickpills_pillarchase_fogborn_CanUseStalkingStance then return end
            if ent:GetNW2Float("fogborn_stalking_cd") >= CurTime() then return end

            if ent:GetNW2Bool("fogborn_ParalyzingGaze_ability") then return end
            if ent:GetNW2Bool("fogborn_staticbiososgbool_ability") then return end
            if ent:GetNW2Bool("IsInstaticbiosos") then return end

            if ent:GetNW2Bool("InSwing_agatha") then return end
            if ent.InSwing_agatha_bool then return end

            if ply:GetNWFloat("DisablePlayerMovement_duringjumpscare_pcr") >= CurTime() then return end
            
            ent:SetNW2Bool("fogborn_stalkingbool_ability", not ent:GetNW2Bool("fogborn_stalkingbool_ability"))
            ent:SetNW2Float("fogborn_stalkingbool_Meter", 100)

            local cd = ent.Nickpills_pillarchase_StalkingStance_stalkingstance_cd
            ent:SetNW2Float("fogborn_stalking_cd", CurTime() + cd)
            ent:SetNW2Float("fogborn_stalking_cd_duration", cd)
        end

        if button == KEY_R then
            if not ent.Nickpills_pillarchase_fogborn_CanUseStaticbiosis then return end
            if ent:GetNW2Float("fogborn_staticbiosos_cd") >= CurTime() then return end

            if ent:GetNW2Bool("fogborn_ParalyzingGaze_ability") then return end
            if ent:GetNW2Bool("fogborn_staticbiososgbool_ability") then return end
            if ent:GetNW2Bool("fogborn_stalkingbool_ability") then return end
            if ent:GetNW2Bool("IsInstaticbiosos") then return end

            if ent:GetNW2Bool("InSwing_agatha") then return end
            if ent.InSwing_agatha_bool then return end
            
            if ply:GetNWFloat("DisablePlayerMovement_duringjumpscare_pcr") >= CurTime() then return end
            
            ent:SetNW2Bool("fogborn_staticbiososgbool_ability", true)
        end
    end,
    
    gentoi_basepill_buttonup = function(ply,ent,button)
    end,

    attack = {
        mode = 'trigger',
        func = function(ply, ent)

            if ent:GetNW2Bool("fogborn_ParalyzingGaze_ability") then return end
            if ent:GetNW2Bool("fogborn_staticbiososgbool_ability") then return end
            if ent:GetNW2Bool("IsInstaticbiosos") then return end
            
            if ply:GetNWFloat("DisablePlayerMovement_duringjumpscare_pcr") >= CurTime() then return end

            if ent:GetNW2Bool("InSwing_agatha") then return end
            if ent.InSwing_agatha_bool then return end

            local puppet = ent:GetPuppet()
            local chosen = ACT_RANGE_ATTACK1
            local crawling = ent:GetNW2Bool("fogborn_stalkingbool_ability")
            if crawling then chosen = ACT_RANGE_ATTACK2 end
            local layeredAnim = puppet:AddGesture(chosen, false)

            local current = 0
            local playbackRate = 1
            local fadeInTime = 0.25
            local fadeOutTime = 0.35

            function m1function(time)
                timer.Simple(time * (1/playbackRate), function()
                    if !IsValid(ent) then return end

                    local nearest = ent:GetNW2Entity("InSwing_agatha_entity")

                    if IsValid(nearest) then
                        if SERVER and ply:IsPlayer() then
                            net.Start("ShakeCamera_gentoim1")
                            net.Send(ply)
                        end
                        local typeofdamage = ent.Nickpills_pillarchase_fogborn_m1_damage
                        if crawling then typeofdamage = ent.Nickpills_pillarchase_fogborn_m1_stalkingstance end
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


                                ent:SetNW2Float("fogborn_stalkingbool_Meter", math.Clamp( ent:GetNW2Float("fogborn_stalkingbool_Meter") + ent.Nickpills_pillarchase_StalkingStance_stalkingstance_m1_staminagain, 0, 100 ))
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
            end

            if crawling then
                m1function(0.3)
            else
                m1function(0.45-0.04)
                m1function(0.9-0.04)
            end

            if crawling then 
                Gentoi_AdvancedPillSound(
                    {
                        stringe = "pillarchaserecode/fogborn/FogSSbite.wav",
                        pitchPercent = 100,
                        volume = 1,
                        soundLevel = 87
                    },
                    ent
                )
            else
                Gentoi_AdvancedPillSound(
                    {
                        stringe = "pillarchaserecode/fogborn/FogM1.wav",
                        pitchPercent = 100,
                        volume = 1,
                        soundLevel = 87
                    },
                    ent
                )
            end

            puppet:SetLayerWeight(layeredAnim, current)
            puppet:SetLayerPriority(layeredAnim, 10)
            puppet:SetLayerPlaybackRate(layeredAnim, playbackRate)

            local deploy = false
            ent.FogbornCancel_m1animation = function()
                deploy = true
                ent:SetNW2Bool("InSwing_agatha", false)
                if IsValid(puppet) then
                    local layer = puppet:FindGestureLayer(chosen)
                    if layer >= 0 then
                        puppet:RemoveLayer(layer)
                    end
                end
                ent:StopSound("pillarchaserecode/fogborn/FogM1.wav")
                ent:StopSound("pillarchaserecode/fogborn/FogSSbite.wav")
            end

            local duration = puppet:SequenceDuration(puppet:SelectWeightedSequence(chosen))
            local startTime = CurTime()

            local fadeIn = "OM_GestureFadeIn_" .. layeredAnim.. " ".. ent:EntIndex()
            local fadeOut = "OM_GestureFadeOut_" .. layeredAnim.. " ".. ent:EntIndex()

            timer.Create(fadeIn, 0.01, 0, function()
                if !IsValid(ent) or !IsValid(puppet) or deploy then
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
                if !IsValid(ent) or !IsValid(puppet) or deploy then return end

                local fadeOutStart = CurTime()
                local startWeight = 1

                timer.Create(fadeOut, 0.01, 0, function()
                    if !IsValid(ent) or !IsValid(puppet) or deploy then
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