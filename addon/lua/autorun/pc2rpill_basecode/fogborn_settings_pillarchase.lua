AddCSLuaFile()

if SERVER then
    local function CreateAConvVarConstant(VarName, DefaultSetting, Text,min,max)
        CreateConVar(VarName, DefaultSetting, FCVAR_ARCHIVE, Text, min, max)     
    end

    CreateAConvVarConstant("Nickpills_pillarchase_fogborn_health_fogborn", 900, "", 0, 1e9) 

    -- base stats
    CreateAConvVarConstant("Nickpills_pillarchase_fogborn_walk_normal", 40, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_fogborn_run_normal", 470, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_fogborny_crawl_normal", 40, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_fogborn_jumppower_normal", 0, "", 0, 1e9) 


    CreateAConvVarConstant("Nickpills_pillarchase_fogborn_walk_Staticbiosis", 900, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_fogborn_run_Staticbiosis", 900, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_fogborny_crawl_Staticbiosis", 900, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_fogborn_jumppower_Staticbiosis", 0, "", 0, 1e9)


    CreateAConvVarConstant("Nickpills_pillarchase_fogborn_walk_stalkingstance", 460*0.625, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_fogborn_run_stalkingstance", 460*0.625, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_fogborny_crawl_stalkingstance", 460*0.625, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_fogborn_jumppower_stalkingstance", 0, "", 0, 1e9)


    CreateAConvVarConstant("Nickpills_pillarchase_fogborn_walk_stalkingstance_rage", 460*0.625, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_fogborn_run_stalkingstance_rage", 460*0.9, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_fogborny_crawl_stalkingstance_rage", 460*0.625, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_fogborn_jumppower_stalkingstance_rage", 0, "", 0, 1e9)


    CreateAConvVarConstant("Nickpills_pillarchase_fogborn_m1_damage", 15, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_fogborn_m1_stalkingstance", 35, "", 0, 1e9) 


    CreateAConvVarConstant("Nickpills_pillarchase_fogborn_detection", 1, "", 0, 1) 
    CreateAConvVarConstant("Nickpills_pillarchase_fogborn_detection_duration", 5, "", 0, 1e9) 

    CreateAConvVarConstant("Nickpills_pillarchase_fogborn_enragedMeter_decreasemultiplyer", 1, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_fogborn_enragedMeter_duringrage_decreasemultiplyer", 1, "", 0, 1e9) 


    CreateAConvVarConstant("Nickpills_pillarchase_fogborn_CanUseParalyzingGaze", 1, "", 0, 1) 
    CreateAConvVarConstant("Nickpills_pillarchase_fogborn_ParalyzingGaze_cd", 15, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_fogborn_ParalyzingGaze_staminadrain_multiplyer", 1, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_fogborn_ParalyzingGaze_victom_meterincrease_multiplyer", 1, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_fogborn_ParalyzingGaze_victom_meterdecrease_multiplyer", 1, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_fogborn_ParalyzingGaze_Paralyzed_duration", 3.5, "", 0, 1e9)
    CreateAConvVarConstant("Nickpills_pillarchase_fogborn_ParalyzingGaze_ragemetergain", 33.5, "", 0, 1e9)


    CreateAConvVarConstant("Nickpills_pillarchase_fogborn_CanUseStaticbiosis", 1, "", 0, 1) 
    CreateAConvVarConstant("Nickpills_pillarchase_fogborn_Staticbiosis_cd", 12, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_fogborn_Staticbiosis_electrocuted", 1, "", 0, 1) 
    CreateAConvVarConstant("Nickpills_pillarchase_fogborn_Staticbiosis_electrocuted_damage", 19, "", 0, 1e9)


    CreateAConvVarConstant("Nickpills_pillarchase_fogborn_CanUseStalkingStance", 1, "", 0, 1) 
    CreateAConvVarConstant("Nickpills_pillarchase_StalkingStance_stalkingstance_cd", 1, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_StalkingStance_stalkingstance_staminaregen_multiplyer", 1, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_StalkingStance_stalkingstance_staminause_multiplyer", 1, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_StalkingStance_stalkingstance_m1_staminagain", 10, "", 0, 1e9) 



else
    CreateClientConVar("Nickpills_pillarchase_fogborn_keybind_ParalyzingGaze", 108, true, true, "")
    CreateClientConVar("Nickpills_pillarchase_fogborn_keybind_Staticbiosis", KEY_R, true, true, "")
    CreateClientConVar("Nickpills_pillarchase_fogborn_keybind_StalkingStance", KEY_SPACE, true, true, "")

    hook.Add("PopulateToolMenu", "pillarchaserecode_pill_basepills_populate_fogborn", function()   
        spawnmenu.AddToolMenuOption("Pill Base Settings", "Pillar Chase", "Nick_pills_pcr_fogborn", "fogborn", "", "", function(panel)

            panel:ClearControls()

            panel:Help("------------ Keybinds settings ------------")
            panel:Help("")

            local keybinds = vgui.Create("DPanel", panel)
            keybinds:Dock(TOP)
            keybinds:SetTall(85)
            keybinds.Paint = function() end

            local layout = vgui.Create("DIconLayout", keybinds)
            layout:SetSpaceX(5)
            layout:SetSpaceY(0)

            local binds = {
                {"Paralyzing Gaze", "Nickpills_pillarchase_fogborn_keybind_ParalyzingGaze"},
                {"Staticbiosis", "Nickpills_pillarchase_fogborn_keybind_Staticbiosis"},
                {"Stalking Stance", "Nickpills_pillarchase_fogborn_keybind_StalkingStance"},
            }

            local totalWidth = 4 * 125 + 3 * 5

            layout:SetSize(totalWidth, 80)
            layout:SetPos((keybinds:GetWide() - totalWidth) / 2, 0)

            keybinds.PerformLayout = function(self)
                layout:SetPos((self:GetWide() - totalWidth) / 2, 0)
            end

            for _, bind in ipairs(binds) do
                local container = layout:Add("DPanel")
                container:SetSize(125, 80)
                container.Paint = function() end

                local label = vgui.Create("DLabel", container)
                label:Dock(TOP)
                label:SetText(bind[1])
                label:SetTextColor(Color(0, 0, 0))
                label:SetContentAlignment(5)

                local binder = vgui.Create("DBinder", container)
                binder:Dock(FILL)
                binder:SetConVar(bind[2])
            end


            panel:Help("")
            panel:Help("------------ Preset ------------")
            local presettable = {
                name = "Nick_pcr_fogborn_presets",

                listofdefualtconvars = {
                    "Nickpills_pillarchase_fogborn_health_fogborn",

                    -- base stats
                    "Nickpills_pillarchase_fogborn_walk_normal",
                    "Nickpills_pillarchase_fogborn_run_normal",
                    "Nickpills_pillarchase_fogborny_crawl_normal",
                    "Nickpills_pillarchase_fogborn_jumppower_normal",

                    "Nickpills_pillarchase_fogborn_walk_Staticbiosis",
                    "Nickpills_pillarchase_fogborn_run_Staticbiosis",
                    "Nickpills_pillarchase_fogborny_crawl_Staticbiosis",
                    "Nickpills_pillarchase_fogborn_jumppower_Staticbiosis",

                    "Nickpills_pillarchase_fogborn_walk_stalkingstance",
                    "Nickpills_pillarchase_fogborn_run_stalkingstance",
                    "Nickpills_pillarchase_fogborny_crawl_stalkingstance",
                    "Nickpills_pillarchase_fogborn_jumppower_stalkingstance",

                    "Nickpills_pillarchase_fogborn_walk_stalkingstance_rage",
                    "Nickpills_pillarchase_fogborn_run_stalkingstance_rage",
                    "Nickpills_pillarchase_fogborny_crawl_stalkingstance_rage",
                    "Nickpills_pillarchase_fogborn_jumppower_stalkingstance_rage",

                    "Nickpills_pillarchase_fogborn_m1_damage",
                    "Nickpills_pillarchase_fogborn_m1_stalkingstance",

                    "Nickpills_pillarchase_fogborn_detection",
                    "Nickpills_pillarchase_fogborn_detection_duration",

                    "Nickpills_pillarchase_fogborn_enragedMeter_decreasemultiplyer",
                    "Nickpills_pillarchase_fogborn_enragedMeter_duringrage_decreasemultiplyer",

                    "Nickpills_pillarchase_fogborn_CanUseParalyzingGaze",
                    "Nickpills_pillarchase_fogborn_ParalyzingGaze_cd",
                    "Nickpills_pillarchase_fogborn_ParalyzingGaze_staminadrain_multiplyer",
                    "Nickpills_pillarchase_fogborn_ParalyzingGaze_victom_meterincrease_multiplyer",
                    "Nickpills_pillarchase_fogborn_ParalyzingGaze_victom_meterdecrease_multiplyer",
                    "Nickpills_pillarchase_fogborn_ParalyzingGaze_Paralyzed_duration",
                    "Nickpills_pillarchase_fogborn_ParalyzingGaze_ragemetergain",

                    "Nickpills_pillarchase_fogborn_CanUseStaticbiosis",
                    "Nickpills_pillarchase_fogborn_Staticbiosis_cd",
                    "Nickpills_pillarchase_fogborn_Staticbiosis_electrocuted",
                    "Nickpills_pillarchase_fogborn_Staticbiosis_electrocuted_damage",

                    "Nickpills_pillarchase_fogborn_CanUseStalkingStance",
                    "Nickpills_pillarchase_StalkingStance_stalkingstance_cd",
                    "Nickpills_pillarchase_StalkingStance_stalkingstance_staminaregen_multiplyer",
                    "Nickpills_pillarchase_StalkingStance_stalkingstance_staminause_multiplyer",
                    "Nickpills_pillarchase_StalkingStance_stalkingstance_m1_staminagain",
                }
            }

            local presetName = presettable.name
            local listofdefualtconvars = presettable.listofdefualtconvars

            local combo = vgui.Create("DComboBox")
            combo:Dock(TOP)
            combo:SetTall(30)
            combo:SetValue("Default")

            local saveButton = vgui.Create("DButton")
            saveButton:Dock(TOP)
            saveButton:SetTall(25)
            saveButton:SetText("Save Current")

            local editButton = vgui.Create("DButton")
            editButton:Dock(TOP)
            editButton:SetTall(25)
            editButton:SetText("Edit Presets")

            panel:AddItem(combo)
            panel:AddItem(saveButton)
            panel:AddItem(editButton)

            local PRESET_FOLDER = "OM_LNZ"
            local PRESET_FILE = PRESET_FOLDER .. "/preset_" .. presetName .. ".json"

            local function EnsureFolder()
                if not file.Exists(PRESET_FOLDER, "DATA") then
                    file.CreateDir(PRESET_FOLDER)
                end
            end

            local function LoadPresets()
                EnsureFolder()

                if not file.Exists(PRESET_FILE, "DATA") then
                    return {}
                end

                return util.JSONToTable(file.Read(PRESET_FILE, "DATA")) or {}
            end

            local function SavePresets(presets)
                EnsureFolder()
                file.Write(PRESET_FILE, util.TableToJSON(presets, true))
            end

            local defaultValues = {}

            for _, cvar in ipairs(listofdefualtconvars) do
                local cv = GetConVar(cvar)

                if cv then
                    defaultValues[cvar] = cv:GetDefault()
                end
            end

            local function RefreshDropdown()
                combo:Clear()
                combo:AddChoice("Default")

                for name in pairs(LoadPresets()) do
                    combo:AddChoice(name)
                end
            end

            RefreshDropdown()

            function combo:OnSelect(_, value)
                if value == "Default" then
                    for cvar, default in pairs(defaultValues) do
                        RunConsoleCommand(cvar, tostring(default))
                    end

                    return
                end

                local preset = LoadPresets()[value]
                if not preset then return end

                for cvar, value in pairs(preset) do
                    RunConsoleCommand(cvar, tostring(value))
                end
            end

            saveButton.DoClick = function()
                Derma_StringRequest(
                    "Save Preset",
                    "Preset name:",
                    "",
                    function(name)
                        if not name or name == "" then return end

                        local presets = LoadPresets()
                        presets[name] = {}

                        for _, cvar in ipairs(listofdefualtconvars) do
                            local cv = GetConVar(cvar)

                            if cv then
                                presets[name][cvar] = cv:GetString()
                            end
                        end

                        SavePresets(presets)
                        RefreshDropdown()
                        combo:SetValue(name)
                    end
                )
            end

            local function OpenPresetEditor()
                local presets = LoadPresets()

                local frame = vgui.Create("DFrame")
                frame:SetSize(550, 420)
                frame:Center()
                frame:SetTitle("Preset Editor - " .. presetName)
                frame:MakePopup()

                local list = vgui.Create("DListView", frame)
                list:Dock(LEFT)
                list:SetWide(160)
                list:AddColumn("Presets")

                for name in pairs(presets) do
                    list:AddLine(name)
                end

                local right = vgui.Create("DScrollPanel", frame)
                right:Dock(FILL)

                local selected

                list.OnRowSelected = function(_, _, row)
                    right:Clear()
                    selected = row:GetColumnText(1)

                    for cvar, value in pairs(presets[selected] or {}) do
                        local rowPanel = right:Add("DPanel")
                        rowPanel:Dock(TOP)
                        rowPanel:SetTall(30)
                        rowPanel:DockMargin(4, 4, 4, 4)

                        local label = rowPanel:Add("DLabel")
                        label:Dock(LEFT)
                        label:SetWide(250)
                        label:SetText(cvar)

                        local entry = rowPanel:Add("DTextEntry")
                        entry:Dock(FILL)
                        entry:SetValue(value)

                        entry.OnChange = function(self)
                            presets[selected][cvar] = self:GetValue()
                        end
                    end
                end

                local bottom = vgui.Create("DPanel", frame)
                bottom:Dock(BOTTOM)
                bottom:SetTall(35)

                local save = bottom:Add("DButton")
                save:Dock(LEFT)
                save:SetWide(100)
                save:SetText("Save")
                save.DoClick = function()
                    SavePresets(presets)
                    RefreshDropdown()
                end

                local delete = bottom:Add("DButton")
                delete:Dock(RIGHT)
                delete:SetWide(100)
                delete:SetText("Delete")
                delete.DoClick = function()
                    if not selected then return end

                    presets[selected] = nil
                    SavePresets(presets)

                    frame:Close()
                    RefreshDropdown()
                end

                local rename = bottom:Add("DButton")
                rename:Dock(FILL)
                rename:SetText("Rename")
                rename.DoClick = function()
                    if not selected then return end

                    Derma_StringRequest(
                        "Rename Preset",
                        "New name:",
                        selected,
                        function(name)
                            if not name or name == "" or presets[name] then return end

                            presets[name] = presets[selected]
                            presets[selected] = nil

                            SavePresets(presets)
                            frame:Close()
                            RefreshDropdown()
                        end
                    )
                end
            end

            editButton.DoClick = OpenPresetEditor


            panel:Help("")
            panel:Help("------------ Base speed Stats ------------")

            local function CreateStatColumns(name, binds)
                panel:Help(name)

                local stats = vgui.Create("DPanel", panel)
                stats:Dock(TOP)
                stats:SetTall(55)
                stats.Paint = function() end

                local layout = vgui.Create("DIconLayout", stats)
                layout:Dock(FILL)
                layout:SetSpaceX(15)
                layout:SetSpaceY(0)

                for _, bind in ipairs(binds) do
                    local container = layout:Add("DPanel")
                    container:SetTall(55)
                    container.Paint = function() end

                    local label = vgui.Create("DLabel", container)
                    label:Dock(TOP)
                    label:SetTall(18)
                    label:SetText(bind[1])
                    label:SetTextColor(Color(0, 0, 0))
                    label:SetContentAlignment(5)

                    local slider = vgui.Create("DNumSlider", container)
                    slider:Dock(TOP)
                    slider:SetTall(30)
                    slider:SetText("")
                    slider:SetMin(bind[3])
                    slider:SetMax(bind[4])
                    slider:SetDecimals(0)
                    slider:SetConVar(bind[2])

                    slider.Label:SetWide(0)
                    slider.TextArea:SetWide(40)
                    slider.TextArea:SetTextColor(Color(0, 0, 0))
                end

                stats.PerformLayout = function(self)
                    layout:Dock(FILL)

                    for _, child in ipairs(layout:GetChildren()) do
                        child:SetWide((self:GetWide() - 45) / 4)

                        local slider = child:GetChildren()[2]

                        if IsValid(slider) then
                            slider:SetWide(child:GetWide())
                            slider.Slider:SetWide(child:GetWide() - 45)
                        end
                    end
                end
            end

            CreateStatColumns("Normal", {
                {"Walk Speed", "Nickpills_pillarchase_fogborn_walk_normal", 0, 1000},
                {"Run Speed", "Nickpills_pillarchase_fogborn_run_normal", 0, 1000},
                {"Crawl Speed", "Nickpills_pillarchase_fogborn_crawl_normal", 0, 1000},
                {"Jump Power", "Nickpills_pillarchase_fogborn_jumppower_normal", 0, 1000}
            })

            CreateStatColumns("Staticbiosis", {
                {"Walk Speed", "Nickpills_pillarchase_fogborn_walk_Staticbiosis", 0, 1000},
                {"Run Speed", "Nickpills_pillarchase_fogborn_run_Staticbiosis", 0, 1000},
                {"Crawl Speed", "Nickpills_pillarchase_fogborny_crawl_Staticbiosis", 0, 1000},
                {"Jump Power", "Nickpills_pillarchase_fogborn_jumppower_Staticbiosis", 0, 1000}
            })

            CreateStatColumns("Stalking Stance", {
                {"Walk Speed", "Nickpills_pillarchase_fogborn_walk_stalkingstance", 0, 1000},
                {"Run Speed", "Nickpills_pillarchase_fogborn_run_stalkingstance", 0, 1000},
                {"Crawl Speed", "Nickpills_pillarchase_fogborny_crawl_stalkingstance", 0, 1000},
                {"Jump Power", "Nickpills_pillarchase_fogborn_jumppower_stalkingstance", 0, 1000}
            })

            CreateStatColumns("Stalking Stance Rage", {
                {"Walk Speed", "Nickpills_pillarchase_fogborn_walk_stalkingstance_rage", 0, 1000},
                {"Run Speed", "Nickpills_pillarchase_fogborn_run_stalkingstance_rage", 0, 1000},
                {"Crawl Speed", "Nickpills_pillarchase_fogborny_crawl_stalkingstance_rage", 0, 1000},
                {"Jump Power", "Nickpills_pillarchase_fogborn_jumppower_stalkingstance_rage", 0, 1000}
            })


            panel:Help("")
            panel:Help("------------ Damage Stats ------------")

            CreateStatColumns("Base Damage", {
                {"M1 Damage", "Nickpills_pillarchase_fogborn_m1_damage", 0, 100},
                {"M1 Damage holding target", "Nickpills_pillarchase_fogborn_m1_stalkingstance", 0, 100}
            })

            
            panel:Help("")
            panel:Help("------------ Detection ------------")
            panel:CheckBox("Detection", "Nickpills_pillarchase_fogborn_detection")
            panel:NumSlider("Detection Duration", "Nickpills_pillarchase_fogborn_detection_duration", 0, 100, 1)

            
            panel:Help("")
            panel:Help("------------ Exposure ------------")
            panel:NumSlider("Decrease Multiplyer", "Nickpills_pillarchase_fogborn_enragedMeter_decreasemultiplyer", 0, 10, 1)
            panel:NumSlider("Decrease during rage Multiplyer", "Nickpills_pillarchase_fogborn_enragedMeter_duringrage_decreasemultiplyer", 0, 10, 1)

            panel:Help("")
            panel:Help("------------ Paralyzing Gaze ------------")
            panel:CheckBox("Can Use", "Nickpills_pillarchase_fogborn_CanUseParalyzingGaze")
            panel:NumSlider("Cooldown", "Nickpills_pillarchase_fogborn_ParalyzingGaze_cd", 0, 100, 0)
            panel:NumSlider("Stamina Drain Multiplier", "Nickpills_pillarchase_fogborn_ParalyzingGaze_staminadrain_multiplyer", 0, 10, 2)
            panel:NumSlider("Victim Meter Increase Multiplier", "Nickpills_pillarchase_fogborn_ParalyzingGaze_victom_meterincrease_multiplyer", 0, 10, 2)
            panel:NumSlider("Victim Meter Decrease Multiplier", "Nickpills_pillarchase_fogborn_ParalyzingGaze_victom_meterdecrease_multiplyer", 0, 10, 2)
            panel:NumSlider("Paralyzed Duration", "Nickpills_pillarchase_fogborn_ParalyzingGaze_Paralyzed_duration", 0, 100, 1)
            panel:NumSlider("Rage Gain", "Nickpills_pillarchase_fogborn_ParalyzingGaze_ragemetergain", 0, 100, 1)

            panel:Help("")
            panel:Help("------------ Staticbiosis ------------")
            panel:CheckBox("Can Use", "Nickpills_pillarchase_fogborn_CanUseStaticbiosis")
            panel:NumSlider("Cooldown", "Nickpills_pillarchase_fogborn_Staticbiosis_cd", 0, 100, 0)
            panel:CheckBox("Electrocuted", "Nickpills_pillarchase_fogborn_Staticbiosis_electrocuted")
            panel:NumSlider("Electrocuted Damage", "Nickpills_pillarchase_fogborn_Staticbiosis_electrocuted_damage", 0, 100, 0)

            panel:Help("")
            panel:Help("------------ Stalking Stance ------------")
            panel:CheckBox("Can Use", "Nickpills_pillarchase_fogborn_CanUseStalkingStance")
            panel:NumSlider("Cooldown", "Nickpills_pillarchase_StalkingStance_stalkingstance_cd", 0, 100, 0)
            panel:NumSlider("Stamina Regeneration Multiplier", "Nickpills_pillarchase_StalkingStance_stalkingstance_staminaregen_multiplyer", 0, 10, 2)
            panel:NumSlider("Stamina Use Multiplier", "Nickpills_pillarchase_StalkingStance_stalkingstance_staminause_multiplyer", 0, 10, 2)
            panel:NumSlider("M1 Stamina Gain", "Nickpills_pillarchase_StalkingStance_stalkingstance_m1_staminagain", 0, 100, 0)

            panel:Help("")
            panel:Help("------------ Health ------------")
            panel:NumSlider("Health", "Nickpills_pillarchase_fogborn_health_fogborn", 0, 900, 1)

        end)       
    end)
end


