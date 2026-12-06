AddCSLuaFile()

hook.Add("OnNPCKilled", "AoOni_parasite_infection_pcr_1", function(ent, attacker, inflictor)

    local startpos = ent:GetPos()
    local jumpscare_entity_model = ent:GetModel()
    local endtime = ent:GetNW2Float("aooni_infestion_debuff_pcr")
    local plyMins, plyMaxs = ent:GetCollisionBounds()

    local owner = ent:GetCreator()


    --if true then--
    if endtime > CurTime() then
        timer.Simple(1,function()
            --if !IsValid(ent) then return end


            local targetPos = startpos + Vector(0,0,1)

            local tr = util.TraceHull({
                start = targetPos,
                endpos = targetPos,
                mins = plyMins,
                maxs = plyMaxs,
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

            local cloneent = ents.Create("npc_drg_pcr2_minion_aooni")

            if IsValid(cloneent) then
                cloneent:SetPos(startpos)
                cloneent:Spawn()
                cloneent:Activate()
                cloneent.StartModel = jumpscare_entity_model

                if IsValid(owner) then
                    undo.Create("Spawned Entity")
                        undo.AddEntity(cloneent)
                        undo.SetPlayer(owner)
                    undo.Finish()
                end

            end
        end)
    end
end)
hook.Add("PlayerDeath", "AoOni_parasite_infection_pcr_2", function(ply, inflictor, attacker)
    local endtime = ply:GetNW2Float("aooni_infestion_debuff_pcr")
    if endtime > CurTime() then
        ply:SetNW2Bool("aooni_infestion_debuff_pcr_spawn", true)
        ply.aooni_infestion_debuff_pcr_spawn_deathposition = ply:GetPos()
    end
end)

hook.Add("PlayerSpawn", "AoOni_parasite_infection_pcr_2_spawn", function(ply)


    if ply:GetNW2Bool("aooni_infestion_debuff_pcr_spawn") then
        ply:SetNW2Bool("aooni_infestion_debuff_pcr_spawn", false)

        pk_pills.apply(ply, "pill_pillarchaserecode_aooni_mini", "user", "user")
    end
end)



if SERVER then
    util.AddNetworkString("aooni_bodycolor_editor_closed")
    util.AddNetworkString("aooni_modify_entity")

    net.Receive("aooni_bodycolor_editor_closed", function(_, ply)
        local ent = net.ReadEntity()
        local Float = net.ReadFloat()
        local Vector = net.ReadVector()

        if !IsValid(ply) or !IsValid(ent) then return end
        if ent:GetModel() ~= "models/nick/pillarchaserecode/aooni.mdl" and ent:GetModel() ~= "models/nick/pillarchaserecode/aooni/clone.mdl" then return end

        ent:SetNW2Float("aooni_bodygroupcolor_"..Float.. "R", Vector.x )
        ent:SetNW2Float("aooni_bodygroupcolor_"..Float.. "G", Vector.y )
        ent:SetNW2Float("aooni_bodygroupcolor_"..Float.. "B", Vector.z )
    end)


    local aooni_colors = {
        [0] = {1,1,1},       -- skin
        [1] = {129/255, 80/255, 204/255}, -- Skin
        [2] = {129/255, 80/255, 204/255}, -- Skin
        [3] = {1,1,1}, -- Cast
    }

    hook.Add("OnEntityCreated", "aooni_bodycolor_check_spawn", function(ent)
        if !IsValid(ent) then return end

        timer.Simple(0, function()
            if !IsValid(ent) then return end
            if ent:GetModel() ~= "models/nick/pillarchaserecode/aooni.mdl" and ent:GetModel() ~= "models/nick/pillarchaserecode/aooni/clone.mdl" then return end


            for i, v in pairs(aooni_colors) do
                ent:SetNW2Float("aooni_bodygroupcolor_" .. i .. "R", v[1])
                ent:SetNW2Float("aooni_bodygroupcolor_" .. i .. "G", v[2])
                ent:SetNW2Float("aooni_bodygroupcolor_" .. i .. "B", v[3])
            end
        end)
    end)

else
    local aooni_bodycolor_preferences = {}

    if file.Exists("nickpills/aooni_bodycolor_preferences3.json", "DATA") then
        aooni_bodycolor_preferences = util.JSONToTable(file.Read("nickpills/aooni_bodycolor_preferences3.json", "DATA")) or {}
    end

    local aoonidrawfunction = function(self, ent)
        local frame = vgui.Create("DFrame")
        frame:SetTitle("")
        frame:SetSize(760, 760)
        frame:Center()
        frame:MakePopup()
        frame:SetSizable(true)

        frame.Paint = function(self, w, h)
            draw.RoundedBox(8, 0, 0, w, h, Color(28, 30, 36))
            draw.RoundedBoxEx(8, 0, 0, w, 40, Color(42, 45, 54), true, true, false, false)

            draw.SimpleText("aooni  /  BODY COLOR EDITOR", "DermaDefaultBold", 16, 20, Color(240, 240, 245), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        ent.CurrentlyBeingEdited_pc2_aooni = true

        local haloHook = "aooniBodycolorEditorHalo_" .. ent:EntIndex()

        hook.Add("PreDrawHalos", haloHook, function()
            if not IsValid(frame) or not IsValid(ent) then
                hook.Remove("PreDrawHalos", haloHook)
            
                if IsValid(ent) then ent.CurrentlyBeingEdited_pc2_aooni = false end
                return
            end

            local pulse = (math.sin(CurTime() * 3) + 1) / 2

            halo.Add( {ent}, Color( 100 + pulse * 100, 80 + pulse * 80, 255, 255 ), 2 + pulse * 4, 2 + pulse * 4, 2, true, false )
        end)

        frame.OnClose = function(self)
            if !IsValid(ent) then return end
            hook.Remove("PreDrawHalos", haloHook)
            for i = 0, ent:GetNumBodyGroups() - 1 do
                local vector3 = ent["aooni_bodygroupcolor_" .. i]

                if vector3 then
                    net.Start("aooni_bodycolor_editor_closed")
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

            ent.CurrentlyBeingEdited_pc2_aooni = false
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

            for name in pairs(aooni_bodycolor_preferences) do
                preferenceList:AddChoice(name)
            end

            if selectedName and aooni_bodycolor_preferences[selectedName] then
                preferenceList:SetValue(selectedName)
            end
        end

        local function SavePresetFile()
            file.Write("nickpills/aooni_bodycolor_preferences3.json", util.TableToJSON(aooni_bodycolor_preferences, true))
        end

        local function GetCurrentColors()
            local colors = {}

            for i = 0, ent:GetNumBodyGroups() - 1 do
                local color = ent["aooni_bodygroupcolor_" .. i] or {1, 1, 1}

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

            local bodygroupcolor = ent["aooni_bodygroupcolor_" .. bodygroupID] or {1, 1, 1}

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

                ent["aooni_bodygroupcolor_" .. bodygroupID] = { color.r / 255, color.g / 255, color.b / 255 }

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
                    ent["aooni_bodygroupcolor_" .. bodygroupID] = { color[1], color[2], color[3] }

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

            if aooni_bodycolor_preferences[name] then
                Derma_Query(
                    "A preset with this name already exists. Overwrite it?",
                    "Overwrite Preset",
                    "Overwrite",
                    function()
                        if not IsValid(ent) then return end

                        aooni_bodycolor_preferences[name] = GetCurrentColors()
                        SavePresetFile()
                        RefreshPresetList(name)
                        preferenceName:SetText("")
                    end,
                    "Cancel"
                )

                return
            end

            aooni_bodycolor_preferences[name] = GetCurrentColors()

            SavePresetFile()
            RefreshPresetList(name)
            preferenceName:SetText("")
        end

        saveButton.DoClick = function()
            if not IsValid(ent) then return end

            local name = preferenceList:GetValue()

            if not aooni_bodycolor_preferences[name] then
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

                    aooni_bodycolor_preferences[name] = GetCurrentColors()

                    SavePresetFile()
                    RefreshPresetList(name)
                end,
                "Cancel"
            )
        end

        loadButton.DoClick = function()
            if not IsValid(ent) then return end

            local name = preferenceList:GetValue()
            local colors = aooni_bodycolor_preferences[name]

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

            if not aooni_bodycolor_preferences[name] then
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
                    if not aooni_bodycolor_preferences[name] then return end

                    aooni_bodycolor_preferences[name] = nil

                    SavePresetFile()
                    RefreshPresetList()
                end,
                "Cancel"
            )
        end

        resetColorsButton.DoClick = function()
            if not IsValid(ent) then return end

            local colors = {
                [0] = {1,1,1},       -- skin
                [1] = {129/255, 80/255, 204/255}, -- Skin
                [2] = {129/255, 80/255, 204/255}, -- Skin
                [3] = {1,1,1}, -- Cast
            }

            Derma_Query(
                "Restore the original aooni bodygroup colors?",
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


    net.Receive("aooni_modify_entity", function()
        local ply = LocalPlayer()
        local ent = net.ReadEntity()

        if !IsValid(ply) then return end
        if !IsValid(ent) then return end

        aoonidrawfunction(ent, ent)
    end)


    properties.Add("ragdoll_custom_property_aooni", {
        MenuLabel = "Edit Bodycolor",
        Order = 1000,
        MenuIcon = "icon16/color_wheel.png",

        Filter = function(self, ent, ply)
            if not IsValid(ent) then return false end
            if ent:GetModel() ~= "models/nick/pillarchaserecode/aooni.mdl" or ent:GetModel() ~= "models/nick/pillarchaserecode/aooni/clone.mdl" then return false end

            return true
        end,

        Action = function(self, ent)
            aoonidrawfunction(self, ent)
        end,

        Receive = function(self, length, ply)
        end
    })

    hook.Add("PostDrawTranslucentRenderables", "aooni_colorcode_pillarchase2recode", function()

        for _, ent in pairs( table.Add( ents.FindByModel("models/nick/pillarchaserecode/AoOni.mdl"), ents.FindByModel("models/nick/pillarchaserecode/AoOni/clone.mdl") ) ) do
            if not IsValid(ent) then continue end
            if ent:GetNoDraw() then continue end

            if not ent.CurrentlyBeingEdited_pc2_aooni then
                for i = 0, 6 do
                    ent["aooni_bodygroupcolor_" .. i] = {
                        ent:GetNW2Float("aooni_bodygroupcolor_" .. i .. "R"),
                        ent:GetNW2Float("aooni_bodygroupcolor_" .. i .. "G"),
                        ent:GetNW2Float("aooni_bodygroupcolor_" .. i .. "B")
                    }
                end
            else
                ent.aooni_bodygroupcolor_0 = ent.aooni_bodygroupcolor_0 or aooni_colors[0]
                ent.aooni_bodygroupcolor_1 = ent.aooni_bodygroupcolor_1 or aooni_colors[1]
                ent.aooni_bodygroupcolor_2 = ent.aooni_bodygroupcolor_2 or aooni_colors[2]
                ent.aooni_bodygroupcolor_3 = ent.aooni_bodygroupcolor_3 or aooni_colors[3]
            end

            local bodygroups = {}

            for i = 0, 3 do
                bodygroups[i] = ent:GetBodygroup(i)
            end
            
            render.SetBlend(ent:GetColor().a / 255)

            -- skin
            render.SetColorModulation(unpack(ent.aooni_bodygroupcolor_0))
            ent:DrawModel()
            ent:SetBodygroup(0, 2)

            -- hair
            render.SetColorModulation(unpack(ent.aooni_bodygroupcolor_1))
            ent:DrawModel()
            ent:SetBodygroup(1, 2)

            -- boots
            render.SetColorModulation(unpack(ent.aooni_bodygroupcolor_2))
            ent:DrawModel()
            ent:SetBodygroup(2, 1)

            -- clothing
            render.SetColorModulation(unpack(ent.aooni_bodygroupcolor_3))
            ent:DrawModel()
            ent:SetBodygroup(3, 2)

            render.SetColorModulation(1, 1, 1)
            render.SetBlend(1)

            for i = 0, 3 do
                ent:SetBodygroup(i, bodygroups[i])
            end
        end
    end)

    hook.Add("PreDrawOutlines_nick_base", "aooni_colorcode_pillarchase2recode", function()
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

        if ent:GetNW2Bool("aooni_pcr_bool") then 
            local EntityTable1 = {}

            ent.aooni_onivision_press_lerp = ent.aooni_onivision_press_lerp and Lerp(FrameTime()*1, ent.aooni_onivision_press_lerp, ent:GetNW2Bool("aooni_onivision_press") and 1 or 0 ) or 0

            if ent.aooni_onivision_press_lerp >= 0.05 then
                for i,ent2 in ipairs(entityTable_pillarchase_recode()) do
                    table.insert(EntityTable1, ent2)
                end

                if #EntityTable1 > 0 then
                    nick_base_halo.Add( EntityTable1, Color(0,255,0,255*ent.aooni_onivision_press_lerp), 2, true )
                end
            end

            if IsValid(ent:GetNW2Entity("aooni_grasshopper")) then
                nick_base_halo.Add( {ent:GetNW2Entity("aooni_grasshopper")}, Color(255,255,255,255), 2, true )
            end
        end
    end)


    local DarkFog_Enabled = false
    local DarkFog_Amount = 0

    local startsound = "pillarchaserecode/aooni/OniVisionStart.wav"
    local loopsound = "pillarchaserecode/aooni/onivisionloop.wav"
    local endsound = "pillarchaserecode/aooni/OniVisionEnd.wav"

    local DarkFog_OldEnabled = false
    local DarkFog_LoopSound

    hook.Add("Think", "aooni_clientside_think_pcr", function()
        local ply = LocalPlayer()
        if not IsValid(ply) then return end

        local ent = ply.pk_pill_ent

        local drgbase = false
        if isfunction(ply.DrG_IsPossessing) then
            if ply:DrG_IsPossessing() then
                drgbase = true
                ent = ply:DrG_Possessing()
            end
        end

        local shouldset = false

        if IsValid(ent) and ent:GetNW2Bool("aooni_pcr_bool") then 
            if ent:GetNW2Bool("aooni_onivision_press") then
                shouldset = true
            end
        end

        DarkFog_Enabled = shouldset

        if DarkFog_Enabled ~= DarkFog_OldEnabled then

            if DarkFog_Enabled then
                if startsound then
                    surface.PlaySound(startsound)
                end

                if loopsound then
                    DarkFog_LoopSound = CreateSound(ply, loopsound)

                    if DarkFog_LoopSound then
                        DarkFog_LoopSound:Play()
                    end
                end
            else
                if DarkFog_LoopSound then
                    DarkFog_LoopSound:Stop()
                    DarkFog_LoopSound = nil
                end

                if endsound then
                    surface.PlaySound(endsound)
                end
            end

            DarkFog_OldEnabled = DarkFog_Enabled
        end

        if DarkFog_Enabled then
            DarkFog_Amount = math.min(DarkFog_Amount + FrameTime() * 1, 1)
        else
            DarkFog_Amount = math.max(DarkFog_Amount - FrameTime() * 1, 0)
        end
    end)

    hook.Add("RenderScreenspaceEffects", "aooni_clientside_World_vfx", function()
        DrawColorModify({
            ["$pp_colour_addr"] = 0,
            ["$pp_colour_addg"] = 0,
            ["$pp_colour_addb"] = 0,
            ["$pp_colour_brightness"] = -DarkFog_Amount * 0.2,
            ["$pp_colour_contrast"] = 1,
            ["$pp_colour_colour"] = 1,
            ["$pp_colour_mulr"] = 0,
            ["$pp_colour_mulg"] = 0,
            ["$pp_colour_mulb"] = 0
        })

        return true
    end)

    hook.Add("SetupWorldFog", "aooni_pcr_SimpleFog", function()
        if DarkFog_Amount <= 0 then return end

        render.FogMode(MATERIAL_FOG_LINEAR)
        render.FogStart(0)
        render.FogEnd(Lerp(DarkFog_Amount, 850*2, 850))
        render.FogMaxDensity(DarkFog_Amount)
        render.FogColor(1, 1, 1)

        return true
    end)

    hook.Add("SetupSkyboxFog", "aooni_pcr_SimpleFog_Skybox", function(scale)
        if DarkFog_Amount <= 0 then return end

        render.FogMode(MATERIAL_FOG_LINEAR)
        render.FogStart(0)
        render.FogEnd(Lerp(DarkFog_Amount, 850*2, 850) * scale)
        render.FogMaxDensity(DarkFog_Amount)
        render.FogColor(1, 1, 1)

        return true
    end)

    hook.Add("PostDraw2DSkyBox", "aooni_pcr_DarkFog_SkyboxMaterial", function()
        if DarkFog_Amount <= 0 then return end

        cam.Start2D()
            surface.SetDrawColor(1, 1, 1, 255 * DarkFog_Amount)
            surface.DrawRect(0, 0, ScrW(), ScrH())
        cam.End2D()
    end)

end
















local preservedmats = {
    ["brutestrength_png"] = Material("icons/pillarchase/brutestrength_png.png"),
    ["GrassHoper_png"] = Material("icons/pillarchase/GrassHoper_png.png"),
    ["OniVision_png"] = Material("icons/pillarchase/OniVision_png.png"),
}

pk_pills.register('pill_pillarchaserecode_aooni', {

    printName='Ao Oni',
    pc2_recode_pill = true,
    model="models/nick/pillarchaserecode/aooni.mdl",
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
            Spit="Spit",
            KillAnim = "KillAnim",
            Burrow_in="Burrow_in",
            Burrow_out="Burrow_out",
            Slam="Slam",
        },
        animrates={
            walk= function(ent)
                return GetConVar("Nickpills_pillarchase_walkframes"):GetBool() and ent:GetPillUser():GetVelocity():Length()/100 or 1
            end,
            run= function(ent)
                return GetConVar("Nickpills_pillarchase_walkframes"):GetBool() and ent:GetPillUser():GetVelocity():Length()/500*1 or 1
            end,
        },
        ShouldMoveRotate_lerpspeed={
            idle= function(ent) 
                return 9
            end,
            run= function(ent)
                return 9
            end,
            walk= function(ent)
                return 9
            end,
            Slam = 15,
        },

        ShouldMoveRotate={
            Slam= function(ent)
                if ent:GetNW2Float("palpercy_shouldturnaround") >= CurTime() then return "shiftlock" end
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
            idle= function(ent) 
                if ent:GetNW2Bool("aooni_burrow_press") then return "ref" end
            end,
            run= function(ent)
                if ent:GetNW2Bool("aooni_burrow_press") then return "ref" end
            end,
            walk= function(ent)
                if ent:GetNW2Bool("aooni_burrow_press") then return "ref" end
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

        if ent:GetNW2Bool("aooni_burrow_press") or ent:GetNW2Bool("aooni_burrow_press_swap") then
            basetable =  {
                startoffset = Vector(0,0,15),  -- left-up, front-back, up-down
                dist=85,
                fov = ply:GetInfoNum("gentoipills_basefov", 80),
                id = 1,
                transition = 4.85,
                targetviewentity = nil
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
                return preservedmats["brutestrength_png"]
            end,
            keybind = function(uselessvar,ply,ent)
                local input2 = ply:GetInfoNum("Nickpills_pillarchase_aooni_keybind_BruteStrength", KEY_R)
                local name = input.GetKeyName(input2)
                return string.upper(name)
            end,
            cooldown = function(uselessvar,ply,ent)
                return ent:GetNW2Float("aooni_brutestrength_cd")
            end,
            maximumcooldown = function(uselessvar,ply,ent)
                return ent:GetNWFloat("aooni_brutestrength_cd_duration")
            end,
            Name = "Brute Strength",
            survivor = false,
            font = "CreditsText",
        },
        [2] = {
            shouldappear = function(e,uselessvar,ply,ent)
                return true
            end,
            icons = function(uselessvar,ply,ent)
                return preservedmats["GrassHoper_png"]
            end,
            keybind = function(uselessvar,ply,ent)
                local input2 = ply:GetInfoNum("Nickpills_pillarchase_aooni_keybind_infestation", 108)
                local name = input.GetKeyName(input2)
                return string.upper(name)
            end,
            cooldown = function(uselessvar,ply,ent)
                return ent:GetNW2Float("aooni_infestation_cd")
            end,
            maximumcooldown = function(uselessvar,ply,ent)
                return ent:GetNW2Float("aooni_infestation_cd_duration")
            end,
            Name = "Infestation",
        },
        [3] = {
            shouldappear = function(e,uselessvar,ply,ent)
                return true
            end,
            icons = function(uselessvar,ply,ent)
                return preservedmats["OniVision_png"]
            end,
            keybind = function(uselessvar,ply,ent)
                local input2 = ply:GetInfoNum("Nickpills_pillarchase_aooni_keybind_OniVision", KEY_F)
                local name = input.GetKeyName(input2)
                return string.upper(name)
            end,
            cooldown = function(uselessvar,ply,ent)
                return ent:GetNW2Float("aooni_onivision_cd")
            end,
            maximumcooldown = function(uselessvar,ply,ent)
                return ent:GetNW2Float("aooni_onivision_cd_duration")
            end,
            Name = "Oni Vision",
        },
    },


    nick_pcr_basepill_ui_activebars = {
        ["Speedboost"] = {
            ["Name"] = function(ply, ent) return "Grasshopper lifetime" end,
            ["Active"] = function(e,ply,ent)
                return IsValid(ent:GetNW2Entity("aooni_grasshopper"))
            end,
            ["Factor"] = function(e,ply,ent)
                return math.Clamp(ent:GetNW2Float("aooni_grasshopper_lifetime")/100, 0, 1)
            end,
            ["Color"] = Color(129, 80, 204, 255),
        },
    },


    nick_pcr_basepill_ui_alternativesicons = {
        ["brutestrength"] = {
            ["Active"] = function(e,ply,ent)
                return ent:GetNW2Bool("aooni_BruteStrength_press")
            end,
            ["Left Click"] = {
                shouldappear = function(e,uselessvar,ply,ent) return true end,
                Name = "Ground Break",
            },
            ["Right Click"] = {
                shouldappear = function(e,uselessvar,ply,ent) return true end,
                Name = "Burrow",
            }
        },
        ["Burrow"] = {
            ["Active"] = function(e,ply,ent)
                return ent:GetNW2Bool("aooni_burrow_press")
            end,
            ["Right Click"] = {
                shouldappear = function(e,uselessvar,ply,ent) return true end,
                Name = "Emerge",
            }
        },
        ["onivsion"] = {
            ["Active"] = function(e,ply,ent)
                return ent:GetNW2Bool("aooni_onivision_press")
            end,
            ["Left Click"] = {
                shouldappear = function(e,uselessvar,ply,ent) return true end,
                Name = "Cancel",
            }
        },
    },
    gentoi_basepill_event = function(ply, ent, event)
        local puppet = ent:GetPuppet()
        if event == "KillBodygroup" then
            puppet:SetBodygroup(0,1)
            puppet:SetBodygroup(1,1)
            puppet:SetBodygroup(3,1)
        end
        if event == "NormalBodygroup" then
            puppet:SetBodygroup(0,0)
            puppet:SetBodygroup(1,0)
            puppet:SetBodygroup(3,0)
        end

        if event == "Step" then

            local sequence = ent:GetPuppet():GetSequence()
            local animName = ent:GetPuppet():GetSequenceName(sequence)

            Gentoi_AdvancedPillSound(
                {
                    stringe = "pillarchaserecode/aooni/step.wav",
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

            ent.Nickpills_pillarchase_aooni_health_aooni = GetConVar("Nickpills_pillarchase_aooni_health_aooni"):GetFloat()

            -- base stats
            ent.Nickpills_pillarchase_aooni_walk_normal = GetConVar("Nickpills_pillarchase_aooni_walk_normal"):GetFloat()
            ent.Nickpills_pillarchase_aooni_run_normal = GetConVar("Nickpills_pillarchase_aooni_run_normal"):GetFloat()
            ent.Nickpills_pillarchase_aooni_crawl_normal = GetConVar("Nickpills_pillarchase_aooni_crawl_normal"):GetFloat()
            ent.Nickpills_pillarchase_aooni_jumppower_normal = GetConVar("Nickpills_pillarchase_aooni_jumppower_normal"):GetFloat()

            -- burrow stats
            ent.Nickpills_pillarchase_aooni_walk_burrow = GetConVar("Nickpills_pillarchase_aooni_walk_burrow"):GetFloat()
            ent.Nickpills_pillarchase_aooni_run_burrow = GetConVar("Nickpills_pillarchase_aooni_run_burrow"):GetFloat()
            ent.Nickpills_pillarchase_aooni_crawl_burrow = GetConVar("Nickpills_pillarchase_aooni_crawl_burrow"):GetFloat()
            ent.Nickpills_pillarchase_aooni_jumppower_burrow = GetConVar("Nickpills_pillarchase_aooni_jumppower_burrow"):GetFloat()

            ent.Nickpills_pillarchase_aooni_grasshopper_speed = GetConVar("Nickpills_pillarchase_aooni_grasshopper_speed"):GetFloat()

            -- speed boost
            ent.Nickpills_pillarchase_aooni_speedboost_should = GetConVar("Nickpills_pillarchase_aooni_speedboost_should"):GetBool()
            ent.Nickpills_pillarchase_aooni_speedboost_duration = GetConVar("Nickpills_pillarchase_aooni_speedboost_duration"):GetFloat()
            ent.Nickpills_pillarchase_aooni_speedboost_speedmultiplyer = GetConVar("Nickpills_pillarchase_aooni_speedboost_speedmultiplyer"):GetFloat()

            -- Parasite Debuff
            ent.Nickpills_pillarchase_aooni_Parasitedebuff_should = GetConVar("Nickpills_pillarchase_aooni_Parasitedebuff_should"):GetBool()
            ent.Nickpills_pillarchase_aooni_Parasitedebuff_duration = GetConVar("Nickpills_pillarchase_aooni_Parasitedebuff_duration"):GetFloat()

            -- Oni Vision
            ent.Nickpills_pillarchase_aooni_OniVision_should = GetConVar("Nickpills_pillarchase_aooni_OniVision_should"):GetBool()
            ent.Nickpills_pillarchase_aooni_OniVision_cd = GetConVar("Nickpills_pillarchase_aooni_OniVision_cd"):GetFloat()
            ent.Nickpills_pillarchase_aooni_OniVision_staminadrain_multiplyer = GetConVar("Nickpills_pillarchase_aooni_OniVision_staminadrain_multiplyer"):GetFloat()
            ent.Nickpills_pillarchase_aooni_OniVision_staminaincrease_multiplyer = GetConVar("Nickpills_pillarchase_aooni_OniVision_staminaincrease_multiplyer"):GetFloat()

            -- Infestation
            ent.Nickpills_pillarchase_aooni_Infestation_should = GetConVar("Nickpills_pillarchase_aooni_Infestation_should"):GetBool()
            ent.Nickpills_pillarchase_aooni_Infestation_cd = GetConVar("Nickpills_pillarchase_aooni_Infestation_cd"):GetFloat()
            ent.Nickpills_pillarchase_aooni_Infestation_staminadrain_multiplyer = GetConVar("Nickpills_pillarchase_aooni_Infestation_staminadrain_multiplyer"):GetFloat()

            -- Brute Strength
            ent.Nickpills_pillarchase_aooni_BruteStrength_should = GetConVar("Nickpills_pillarchase_aooni_BruteStrength_should"):GetBool()
            ent.Nickpills_pillarchase_aooni_BruteStrength_smash_should = GetConVar("Nickpills_pillarchase_aooni_BruteStrength_smash_should"):GetBool()
            ent.Nickpills_pillarchase_aooni_BruteStrength_dig_should = GetConVar("Nickpills_pillarchase_aooni_BruteStrength_dig_should"):GetBool()
            ent.Nickpills_pillarchase_aooni_BruteStrength_smash_cd = GetConVar("Nickpills_pillarchase_aooni_BruteStrength_smash_cd"):GetFloat()
            ent.Nickpills_pillarchase_aooni_BruteStrength_dig_cd = GetConVar("Nickpills_pillarchase_aooni_BruteStrength_dig_cd"):GetFloat()

            -- m1 stats
            ent.Nickpills_pillarchase_aooni_m1_damage = GetConVar("Nickpills_pillarchase_aooni_m1_damage"):GetFloat()
            ent.Nickpills_pillarchase_aooni_infestation_damage = GetConVar("Nickpills_pillarchase_aooni_infestation_damage"):GetFloat()
            ent.Nickpills_pillarchase_aooni_brutestrength_burrow_damage = GetConVar("Nickpills_pillarchase_aooni_brutestrength_burrow_damage"):GetFloat()
            ent.Nickpills_pillarchase_aooni_brutestrength_smash_damage = GetConVar("Nickpills_pillarchase_aooni_brutestrength_smash_damage"):GetFloat()
        end

    end,

    gentoi_basepill_init=function(ply,ent,puppet)
        ent.formTable.gentoi_basepill_settingsinit(ply,ent,puppet)

        if SERVER then
            local health = ent.Nickpills_pillarchase_aooni_health_aooni or 100
            ply:SetMaxHealth(health)
            ply:SetHealth(health)

            ent:SetNW2Bool("aooni_pcr_bool", true)

            ent.rosemary_pillarchase_speedboost = {}


            ent.Rosemary_speedboost_function = function()
                if not ent.Nickpills_pillarchase_aooni_speedboost_should then return end
                table.insert(ent.rosemary_pillarchase_speedboost, {
                    ["Duration"] = CurTime()+ent.Nickpills_pillarchase_aooni_speedboost_duration,
                    ["SpeedBoostMultiplyer"] = ent.Nickpills_pillarchase_aooni_speedboost_speedmultiplyer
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

                ent:SetNW2Float("Rosemary_royal_speedboostduration", CurTime()+ent.Nickpills_pillarchase_aooni_speedboost_duration)

            end
        end

        if SERVER then
            ply:SetNW2String("gentoi_chasemusic_audio","pillarchaserecode/aooni/aoonichasemusic.wav")


            ply.Gentoi_AttacterCustomFunction = function(table1, table2)
                if !IsValid(ent) then return end

                local entityfall = table2[1]
                local dmg = table2[2]

                if not ent:GetNW2Bool("InSwing_agatha") then return end

                if entityfall:IsPlayer() or entityfall:IsNPC() or entityfall:IsNextBot() then else return end

                if !IsValid(entityfall) then return end
                if entityfall:Health() - dmg:GetDamage()*1 <= 0.1 then
                    dmg:SetDamage(0)
                    ent:PillAnim('KillAnim')
                    ent:FogbornCancel_m1animation()

                    Gentoi_AdvancedPillSound(
                        {
                            stringe = "pillarchaserecode/aooni/jumpscare.wav",
                            pitchPercent = 100,
                            volume = 1,
                            soundLevel = 87
                        },
                        ent
                    )




                    local jumpscare_entity = entityfall

                    local endtime = ply:GetNW2Float("aooni_infestion_debuff_pcr")
                    if endtime > CurTime() then
                        local duration = 6.85
                        jumpscare_entity:SetNW2Float("aooni_infestion_debuff_pcr", CurTime() + duration)
                        jumpscare_entity:SetNW2Float("aooni_infestion_debuff_pcr_duration", duration)
                    end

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

                            timer.Simple(duration-0.5, function() if !IsValid(ent) then return end if !IsValid(jumpscare_entity) then return end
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
                ['walk'] = ent.Nickpills_pillarchase_aooni_walk_normal,
                ['run'] = ent.Nickpills_pillarchase_aooni_run_normal,
                ['ducked'] = ent.Nickpills_pillarchase_aooni_crawl_normal,
                ['jumppower'] = ent.Nickpills_pillarchase_aooni_jumppower_normal
            }

            if ent:GetNW2Bool("aooni_burrow_press") then
                speed['walk'] = ent.Nickpills_pillarchase_aooni_walk_burrow
                speed['run'] = ent.Nickpills_pillarchase_aooni_run_burrow
                speed['ducked'] = ent.Nickpills_pillarchase_aooni_crawl_burrow
                speed['jumppower'] = ent.Nickpills_pillarchase_aooni_jumppower_burrow
            end
            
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

            local meterenergy = 3 * ent.Nickpills_pillarchase_aooni_OniVision_staminaincrease_multiplyer
            local cd = ent.Nickpills_pillarchase_aooni_OniVision_cd

            if ent:GetNW2Bool("aooni_onivision_press") then

                if not ent.aooni_onivision_press then
                    ent.aooni_onivision_press = true
                end
                meterenergy = -11 * ent.Nickpills_pillarchase_aooni_OniVision_staminadrain_multiplyer
                if ent:GetNW2Float("OniVision_energy_aooni") <= 0 then
                    ent:SetNW2Bool("aooni_onivision_press", false)


                    ent:SetNW2Float("aooni_onivision_cd", cd + CurTime() )
                    ent:SetNWFloat("aooni_onivision_cd_duration", cd)
                end
            else
                if ent.aooni_onivision_press then
                    ent.aooni_onivision_press = false
                    ent:SetNW2Float("aooni_onivision_cd", cd + CurTime() )
                    ent:SetNWFloat("aooni_onivision_cd_duration", cd)
                end
            end

            ent:SetNW2Float("OniVision_energy_aooni", math.Clamp(ent:GetNW2Float("OniVision_energy_aooni") + (meterenergy * FrameTime()), 0, 100))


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

            local ent_brute = ent:GetNW2Entity("pcr_aooni_brutestrength_entity")

            if ent:GetNW2Bool("pcr_aooni_brutestrength_entity_bool") then
                if not ent.pcr_aooni_brutestrength_entity_bool then
                    ent.pcr_aooni_brutestrength_entity_bool = true

                    local ent2 = ents.Create("pcr_aooni_brutestrength_entity")

                    if IsValid(ent2) then
                        ent2:SetPos(ply:GetPos()+Vector(0,0,1))
                        ent2.Nickpills_pillarchase_aooni_brutestrength_smash_damage = ent.Nickpills_pillarchase_aooni_brutestrength_smash_damage
                        ent2:Spawn()
                        ent2:Activate()
                        ent2.Nickpills_pillarchase_aooni_brutestrength_smash_damage = ent.Nickpills_pillarchase_aooni_brutestrength_smash_damage
                        ent:DeleteOnRemove(ent2)

                        ent:SetNW2Entity("pcr_aooni_brutestrength_entity", ent2)

                        ent2:SetPlyOwner(ply)
                        ent2:SetEntOwner(ent)
                        ent2:SetPuppetOwner(ent:GetPuppet())

                        ent2:SetIsEnabled(true)
                        ent2:SetAoOniNormals(ent:GetPuppet():GetForward())
                    end
                end

                if IsValid(ent_brute) then
                    ent_brute:SetIsEnabled(true)
                    ent_brute:SetLifeTime(CurTime()+5)
                    local AoOniNormals = ply:GetAimVector()
                    AoOniNormals.z = 0

                    ent_brute:SetAoOniNormals(AoOniNormals:GetNormalized())
                end
            else
                if IsValid(ent_brute) then
                    ent_brute:SetIsEnabled(false)
                end
                if ent.pcr_aooni_brutestrength_entity_bool then
                    ent:SetNW2Entity("pcr_aooni_brutestrength_entity", NULL)
                    ent.pcr_aooni_brutestrength_entity_bool = false
                end
            end

            if ent:GetNW2Bool("aooni_burrow_press") then
                local puppet = ent:GetPuppet()
                puppet:SetColor(Color(255,255,255,0))
                puppet:SetRenderMode(RENDERMODE_TRANSCOLOR)
            else
                local puppet = ent:GetPuppet()
                puppet:SetColor(Color(255,255,255,255))
                puppet:SetRenderMode(RENDERMODE_TRANSCOLOR)
            end



            local outofbody_entity = ent:GetNW2Entity("aooni_grasshopper")

            if IsValid(outofbody_entity) then
                local phys = outofbody_entity:GetPhysicsObject()
                if not IsValid(phys) then return end

                if phys:IsGravityEnabled() then
                    phys:EnableGravity(false)
                end

                local options = {
                    speed = ent.Nickpills_pillarchase_aooni_grasshopper_speed,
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

                    move = aim:Forward() * options.speed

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



                local mins, maxs = outofbody_entity:GetCollisionBounds() * 1

                local trace = util.TraceHull({
                    start = outofbody_entity:GetPos(),
                    endpos = outofbody_entity:GetPos(),
                    mins = mins,
                    maxs = maxs,
                    filter = function(v)
                        return not (v == outofbody_entity
                            or v:IsPlayer()
                            or v:IsNPC()
                            or v:IsNextBot())
                    end
                })

                local nearest
                local nearestDist = math.huge

                for _, ent2 in pairs(ents.FindInSphere(outofbody_entity:GetPos(), 150 )) do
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

                local shouldremove = false

                if IsValid(nearest) then

                    if ent.Nickpills_pillarchase_aooni_Parasitedebuff_should then
                        local duration = ent.Nickpills_pillarchase_aooni_Parasitedebuff_duration
                        nearest:SetNW2Float("aooni_infestion_debuff_pcr", CurTime() + duration)
                        nearest:SetNW2Float("aooni_infestion_debuff_pcr_duration", duration)
                    end

                    ent:Rosemary_speedboost_function()
                    shouldremove = true
                    Gentoi_dynamic_attacking({
                        ply = ply,
                        target = nearest,
                        DamageNumb = ent.Nickpills_pillarchase_aooni_infestation_damage,
                        damagetype = DMG_VEHICLE,
                        CustomDamageSound = nil,
                        damagesound = true,
                        ShouldBlood = true,
                        flingremoveal = true,
                        ShouldBloodEffect = true
                    })

                    Gentoi_AdvancedPillSound(
                        {
                            stringe = "pillarchaserecode/aooni/grasshopper_hit.wav",
                            pitchPercent = 100,
                            volume = 0.75,
                            soundLevel = 90
                        },
                        outofbody_entity
                    )
                end

                if trace.Hit then
                    shouldremove = true
                end


                ent:SetNW2Float("aooni_grasshopper_lifetime", math.Clamp(ent:GetNW2Float("aooni_grasshopper_lifetime") - 0.5 * ent.Nickpills_pillarchase_aooni_Infestation_staminadrain_multiplyer,0,100) )

                if ent:GetNW2Float("aooni_grasshopper_lifetime") <= 0 or shouldremove then

                    local effectData = EffectData()
                    effectData:SetOrigin(outofbody_entity:GetPos())
                    effectData:SetScale(0.3)
                    util.Effect("effect_pcr_aooni_explode", effectData)

                    outofbody_entity:Remove()
                end

            end



        end
    end,


    gentoi_basepill_uifunction_drawfunction=function(ply,ent,puppet)

        -- had to ask someone for this part of the code :,)
        local EntityTable = {}

        for i, v in ipairs(entityTable_pillarchase_recode()) do
            local endtime = v:GetNW2Float("aooni_infestion_debuff_pcr")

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
                local remaining = math.Clamp(v.EndTime - CurTime(), 0, ent2:GetNW2Float("aooni_infestion_debuff_pcr_duration") )
                local fraction = remaining / ent2:GetNW2Float("aooni_infestion_debuff_pcr_duration")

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
            end
        end

    end,

    GentoiDisablePlayerMovement = function(ply, ent, mv, cmd)
    end,

    Gentoiclientsidemovement = function(ply, ent, cmd)
    end,

    nick_pcr_basepill_horizontalbar = {
        ["RageMetr"] = {
            ["Active"] = function(e,ply,ent) return true end,
            ["Name"] = "Oni Enery",
            ["NormalBar"] = {
                ["Color"] = function(e,ply,ent) return Color(129, 80, 204, 255) end,
                ["Factor"] = function(e,ply,ent) 

                    return ent:GetNW2Float("OniVision_energy_aooni") / 100
                end,
            },
        },
    },



    gentoi_basepill_buttondown = function(ply,ent,button)
        local puppet = ent:GetPuppet()

        if button == ply:GetInfoNum("Nickpills_pillarchase_keybind_changecolor", KEY_0) then
            if SERVER then
                if ply:IsPlayer() then
                    net.Start("aooni_modify_entity")
                    net.WriteEntity(ent:GetPuppet())
                    net.Send(ply)
                else
                    if ply:IsPossessed() then
                        net.Start("aooni_modify_entity")
                        net.WriteEntity(ent:GetPuppet())
                        net.Send(ply:GetPossessor())
                    end
                end
            end
            return
        end

        if button == 107 then
            if ent:GetNW2Bool("aooni_onivision_press") then
                ent:SetNW2Bool("aooni_onivision_press", false)
                return
            end
        end

        if button == 107 then
            if ent:GetNW2Bool("aooni_BruteStrength_press") then
                ent:SetNW2Bool("aooni_BruteStrength_press", false)

                local dur = puppet:SequenceDuration(puppet:LookupSequence("Slam"))
                ply:SetNWFloat("DisablePlayerMovement_duringjumpscare_pcr", CurTime() + dur)
                ent:SetNW2Float("palpercy_shouldturnaround", CurTime() + 0.8)

                ent:PillAnim("Slam", 1)

                Gentoi_AdvancedPillSound(
                    {
                        stringe = "pillarchaserecode/aooni/brutestrength_smash.wav",
                        pitchPercent = 100,
                        volume = 1,
                        soundLevel = 87
                    },
                    ent
                )

                timer.Simple(0.8,function()
                    if !IsValid(ent) then return end
                    ent:SetNW2Bool("pcr_aooni_brutestrength_entity_bool", true)
                    Gentoi_AdvancedPillSound(
                        {
                            stringe = "pillarchaserecode/aooni/smash.wav",
                            pitchPercent = 100,
                            volume = 1,
                            soundLevel = 87
                        },
                        ent
                    )
                end)

                timer.Simple(dur-0.1,function()
                    if !IsValid(ent) then return end
                    ent:SetNW2Bool("pcr_aooni_brutestrength_entity_bool", false)

                    local cd = ent.Nickpills_pillarchase_aooni_BruteStrength_smash_cd
                    ent:SetNW2Float("aooni_brutestrength_cd", cd + CurTime() )
                    ent:SetNWFloat("aooni_brutestrength_cd_duration", cd)

                end)


                return
            end
        end

        if button == 108 then
            if ent:GetNW2Bool("aooni_BruteStrength_press") then
                ent:SetNW2Bool("aooni_BruteStrength_press", false)

                local dur = puppet:SequenceDuration(puppet:LookupSequence("Burrow_in"))
                ply:SetNWFloat("DisablePlayerMovement_duringjumpscare_pcr", CurTime() + dur)

                ent:PillAnim("Burrow_in", 1)

                Gentoi_AdvancedPillSound(
                    {
                        stringe = "pillarchaserecode/aooni/EnterBurrow.wav",
                        pitchPercent = 100,
                        volume = 1,
                        soundLevel = 87
                    },
                    ent
                )

                timer.Simple(dur*0.4, function()
                    if !IsValid(ent) then return end

                    local effect = EffectData()
                    effect:SetOrigin(ent:GetPos())
                    effect:SetScale(1.5)

                    util.Effect("aooni_pcr_digging_dirt_effect", effect)
                end)

                timer.Simple(dur*0.5, function()
                    if !IsValid(ent) then return end

                    local effect = EffectData()
                    effect:SetOrigin(ent:GetPos())
                    effect:SetScale(1.5)

                    util.Effect("aooni_pcr_digging_dirt_effect", effect)
                end)

                timer.Simple(dur*0.6, function()
                    if !IsValid(ent) then return end

                    local effect = EffectData()
                    effect:SetOrigin(ent:GetPos())
                    effect:SetScale(1.5)

                    util.Effect("aooni_pcr_digging_dirt_effect", effect)
                end)

                timer.Simple(dur*0.65, function()
                    if !IsValid(ent) then return end

                    local effect = EffectData()
                    effect:SetOrigin(ent:GetPos())
                    effect:SetScale(3.5)

                    util.Effect("aooni_pcr_digging_dirt_effect", effect)

                    local effect = EffectData()
                    effect:SetOrigin(ent:GetPos())
                    effect:SetScale(1.5)

                    util.Effect("aooni_pcr_digging_dirt_effect", effect)

                    local effect = EffectData()
                    effect:SetOrigin(ent:GetPos())
                    effect:SetScale(1.5)

                    util.Effect("aooni_pcr_digging_dirt_effect", effect)
                end)

                timer.Simple(dur*0.5, function()
                    if !IsValid(ent) then return end
                    ent:SetNW2Bool("aooni_burrow_press_swap", true)

                end)

                timer.Simple(dur, function()
                    if !IsValid(ent) then return end

                    ent:SetNW2Bool("aooni_burrow_press", true)
                    ent:SetNW2Bool("aooni_burrow_press_swap", false)

                end)


                return
            end
        end

        if button == 108 then
            if ent:GetNW2Bool("aooni_burrow_press") then
                ent:SetNW2Bool("aooni_burrow_press", false)

                local dur = puppet:SequenceDuration(puppet:LookupSequence("Burrow_out"))
                ply:SetNWFloat("DisablePlayerMovement_duringjumpscare_pcr", CurTime() + dur)

                ent:PillAnim("Burrow_out", 1)

                ent:SetNW2Bool("aooni_burrow_press_swap", true)

                Gentoi_AdvancedPillSound(
                    {
                        stringe = "pillarchaserecode/aooni/ExitBurrow.wav",
                        pitchPercent = 100,
                        volume = 1,
                        soundLevel = 87
                    },
                    ent
                )


                local attackPos = ent:GetPuppet():GetPos() + ent:GetPuppet():GetUp()*40

                local range = 200

                for _, ent2 in pairs(ents.FindInSphere(attackPos, range )) do
                    if (ent2:IsPlayer() or ent2:IsNextBot() or ent2:IsNPC()) and ent2:Health() >= 0.1 then
                        if ent2 == ply then continue end
                        if ent2:IsPlayer() and ent2:Team() == TEAM_SPECTATOR then continue end
                        if bit.band(ent2:GetFlags(), FL_NOTARGET) ~= 0 then continue end

                        if not ConsideredAsEnemy_basepills(ply, ent, ent2) then continue end

                        if IsValid(ent2) then


                            if !IsValid(ent2:GetNWEntity("OM_ragdollentity")) then

                                Gentoi_dynamic_attacking({
                                    ply = ply,
                                    target = ent2,
                                    DamageNumb = ent.Nickpills_pillarchase_aooni_brutestrength_burrow_damage,
                                    damagetype = DMG_VEHICLE,
                                    CustomDamageSound = nil,
                                    damagesound = true,
                                    ShouldBlood = true,
                                    flingremoveal = true,
                                    ShouldBloodEffect = true
                                })

                                local last = CurTime() + 1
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
                            end
                        end
                    end
                end



                local effect = EffectData()
                effect:SetOrigin(ent:GetPos())
                effect:SetScale(0.5)

                util.Effect("aooni_pcr_digging_burst", effect)

                timer.Simple(dur*0.5, function()
                    if !IsValid(ent) then return end
                    ent:SetNW2Bool("aooni_burrow_press_swap", false)

                end)
                timer.Simple(dur-0.1, function()
                    if !IsValid(ent) then return end
                    local cd = ent.Nickpills_pillarchase_aooni_BruteStrength_dig_cd
                    ent:SetNW2Float("aooni_brutestrength_cd", cd + CurTime() )
                    ent:SetNWFloat("aooni_brutestrength_cd_duration", cd)

                end)


                return
            end
        end

        if button == ply:GetInfoNum("Nickpills_pillarchase_aooni_keybind_BruteStrength", KEY_R) then
            if not ent.Nickpills_pillarchase_aooni_BruteStrength_should then return end
            if not ent.Nickpills_pillarchase_aooni_BruteStrength_smash_should and not ent.Nickpills_pillarchase_aooni_BruteStrength_dig_should then return end
            if ent:GetNW2Float("aooni_brutestrength_cd") >= CurTime() then return end

            if ent:GetNW2Bool("aooni_onivision_press") then return end
            if ent:GetNW2Bool("aooni_burrow_press") then return end
            if ply:GetNWFloat("DisablePlayerMovement_duringjumpscare_pcr") >= CurTime() then return end
            if ent:GetNW2Bool("aooni_BruteStrength_press") then return end

            if ent:GetNW2Bool("InSwing_agatha") then return end
            if ent.InSwing_agatha_bool then return end

            ent:SetNW2Bool("aooni_BruteStrength_press", true)
        end

        if button == ply:GetInfoNum("Nickpills_pillarchase_aooni_keybind_infestation", 108) then
            if not ent.Nickpills_pillarchase_aooni_Infestation_should then return end
            if ent:GetNW2Float("aooni_infestation_cd") >= CurTime() then return end

            if IsValid(ent:GetNW2Entity("aooni_grasshopper")) then return end
            if ent:GetNW2Bool("aooni_onivision_press") then return end
            if ent:GetNW2Bool("aooni_burrow_press") then return end
            if ply:GetNWFloat("DisablePlayerMovement_duringjumpscare_pcr") >= CurTime() then return end
            if ent:GetNW2Bool("aooni_BruteStrength_press") then return end

            if ent:GetNW2Bool("InSwing_agatha") then return end
            if ent.InSwing_agatha_bool then return end

            local dur = puppet:SequenceDuration(puppet:LookupSequence("Spit"))
            ply:SetNWFloat("DisablePlayerMovement_duringjumpscare_pcr", CurTime() + dur + 0.1)
            ent:SetNW2Float("palpercy_shouldturnaround", CurTime() + 0.5)
            ent:PillAnim("Spit")

            Gentoi_AdvancedPillSound(
                {
                    stringe = "pillarchaserecode/aooni/spitsound.wav",
                    pitchPercent = 100,
                    volume = 1,
                    soundLevel = 87
                },
                ent
            )


            timer.Simple(dur-0.1,function()
                if !IsValid(ent) then return end
                local cd = ent.Nickpills_pillarchase_aooni_Infestation_cd
                ent:SetNW2Float("aooni_infestation_cd", cd + CurTime() )
                ent:SetNWFloat("aooni_infestation_cd_duration", cd)
            end)

            timer.Simple(0.3,function()
                if !IsValid(ent) then return end



                local prop = ents.Create("prop_physics")

                if IsValid(prop) then
                    prop:SetModel("models/nick/pillarchaserecode/aooni/Grasshopper.mdl")
                    prop:SetPos(ply:GetPos() + Vector(0,0,40) + ent:GetPuppet():GetForward()*60)
                    prop:SetAngles(ply:GetAngles())
                    prop:Spawn()
                    prop:Activate()

                    ent:DeleteOnRemove(prop)
                    ent:SetNW2Entity("aooni_grasshopper", prop)

                    ent:SetNW2Float("aooni_grasshopper_lifetime", 100)

                    prop:SetCollisionGroup(COLLISION_GROUP_WORLD)

                    prop:SetColor(Color(255, 255, 255, 255))
                    prop:SetRenderMode(RENDERMODE_TRANSCOLOR)

                    local phys = prop:GetPhysicsObject()

                    if IsValid(phys) then
                        phys:EnableGravity(false)
                    end

                    local effectData = EffectData()
                    effectData:SetOrigin(prop:GetPos())
                    effectData:SetScale(0.3)
                    util.Effect("effect_pcr_aooni_explode", effectData)
                end
            end)
        end

        if button == ply:GetInfoNum("Nickpills_pillarchase_aooni_keybind_OniVision", KEY_F) then
            if not ent.Nickpills_pillarchase_aooni_OniVision_should then return end
            if ent:GetNW2Float("aooni_onivision_cd") >= CurTime() then return end

            if ent:GetNW2Bool("aooni_onivision_press") then return end
            if ent:GetNW2Bool("aooni_burrow_press") then return end
            if ply:GetNWFloat("DisablePlayerMovement_duringjumpscare_pcr") >= CurTime() then return end
            if ent:GetNW2Bool("aooni_BruteStrength_press") then return end

            if ent:GetNW2Bool("InSwing_agatha") then return end
            if ent.InSwing_agatha_bool then return end

            ent:SetNW2Bool("aooni_onivision_press", true)


        end
    end,
    
    gentoi_basepill_buttonup = function(ply,ent,button)
    end,

    attack = {
        mode = 'trigger',
        func = function(ply, ent)
            if ent:GetNW2Bool("aooni_onivision_press") then return end
            if ent:GetNW2Bool("aooni_burrow_press") then return end
            if ply:GetNWFloat("DisablePlayerMovement_duringjumpscare_pcr") >= CurTime() then return end

            if ent:GetNW2Bool("InSwing_agatha") then return end
            if ent.InSwing_agatha_bool then return end

            local puppet = ent:GetPuppet()
            local chosen = ACT_RANGE_ATTACK1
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
                        local typeofdamage = ent.Nickpills_pillarchase_aooni_m1_damage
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
            end

            m1function(0.25)
            m1function(0.5)


            Gentoi_AdvancedPillSound(
                {
                    stringe = "pillarchaserecode/aooni/aooniattack.wav",
                    pitchPercent = 100,
                    volume = 1,
                    soundLevel = 87
                },
                ent
            )

            local deploy = false
            timer.Simple(0.3,function()
                if !IsValid(ent) or deploy then return end
                Gentoi_AdvancedPillSound(
                    {
                        stringe = "pillarchaserecode/aooni/aooniattack.wav",
                        pitchPercent = 100,
                        volume = 1,
                        soundLevel = 87
                    },
                    ent
                )
            end)

            puppet:SetLayerWeight(layeredAnim, current)
            puppet:SetLayerPriority(layeredAnim, 10)
            puppet:SetLayerPlaybackRate(layeredAnim, playbackRate)

            ent.FogbornCancel_m1animation = function()
                deploy = true
                ent:SetNW2Bool("InSwing_agatha", false)
                if IsValid(puppet) then
                    local layer = puppet:FindGestureLayer(chosen)
                    if layer >= 0 then
                        puppet:RemoveLayer(layer)
                    end
                end
                ent:StopSound("pillarchaserecode/aooni/aooniattack.wav")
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