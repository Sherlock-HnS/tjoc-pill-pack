AddCSLuaFile()

if SERVER then
    local function CreateAConvVarConstant(VarName, DefaultSetting, Text,min,max)
        CreateConVar(VarName, DefaultSetting, FCVAR_ARCHIVE, Text, min, max)     
    end
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_health_palpercy", 900, "", 0, 1e9) 

    -- base stats
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_walk_normal", 40, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_run_normal", 470, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_crawl_normal", 40, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_jumppower_normal", 0, "", 0, 1e9) 

    --speed boost stats
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_walk_speedboost", 60, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_run_speedboost", 575, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_crawl_speedboost", 60, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_jumppower_speedboost", 0, "", 0, 1e9) 

    --over charged stats
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_walk_overcharged", 60, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_run_overcharged", 575, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_crawl_overcharged", 60, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_jumppower_overcharged", 0, "", 0, 1e9) 

    --damage stats
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_Damage_m1_normal", 35, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_Damage_wirrorterror_damage", 5, "", 0, 1e9) 

    --Turbo Time
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_TurboTime_canuse", 1, "", 0, 1) 
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_TurboTime_EmpowerSelf_canuse", 1, "", 0, 1) 
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_TurboTime_EmpowerTamaTerrors_canuse", 1, "", 0, 1) 
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_TurboTime_EmpowerSelf_duration", 20, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_TurboTime_EmpowerTamaTerrors_duration", 20, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_TurboTime_cd", 18, "", 0, 1e9) 

    -- Together Forever
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_TogetherForever_canuse", 1, "", 0, 1) 
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_TogetherForever_shouldspeedboost", 1, "", 0, 1) 
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_TogetherForever_speedboost", 2.4, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_TogetherForever_cd", 12, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_TogetherForever_grabdistance", 1450, "", 0, 1e9) 

    -- Wire Terror
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_WireTerror_canuse", 1, "", 0, 1) 
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_WireTerror_shouldspeedboost", 1, "", 0, 1) 
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_WireTerror_speedboost_duration", 2.4, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_WireTerror_cd", 12, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_WireTerror_lifetime_onground", 130, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_WireTerror_lifetime_triggered", 15, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_WireTerror_lifetime_captured", 3, "", 0, 1e9) 

    -- pal percy tool
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_palpercy_shoulddistribute", 1, "", 0, 1) 
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_palpercy_maximumhighlight", 3, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_palpercy_drainmultiplyer", 1, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_palpercy_increasemultiplyer", 1, "", 0, 1e9) 


    -- Bruti
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_tamaerror_bruti_canspawn", 1, "", 0, 1) 
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_tamaerror_bruti_speedboost", 2.5, "", 0, 1e9) 

    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_tamaerror_bruti_health", 900, "", 0, 1e9) 

    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_tamaerror_bruti_walkspeed", 200, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_tamaerror_bruti_runspeed", 450, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_tamaerror_bruti_crouchspeed", 200, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_tamaerror_bruti_jumppower", 0, "", 0, 1e9) 

    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_tamaerror_bruti_Damage", 5, "", 0, 1e9) 

    -- roachi
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_tamaerror_roachi_canspawn", 1, "", 0, 1) 
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_tamaerror_roachi_speedboost", 2.5, "", 0, 1e9) 

    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_tamaerror_roachi_health", 900, "", 0, 1e9) 

    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_tamaerror_roachi_walkspeed", 200, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_tamaerror_roachi_runspeed", 470, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_tamaerror_roachi_crouchspeed", 200, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_tamaerror_roachi_jumppower", 0, "", 0, 1e9) 

    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_tamaerror_roachi_Damage", 1, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_tamaerror_roachi_afterdisabled", 7, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_tamaerror_roachi_pressesneeded", 15, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_tamaerror_roachi_speedmultiplyer", 0.1, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_tamaerror_roachi_damagemultiplyer", 1.35, "", 0, 1e9) 

    -- lanki
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_tamaerror_lanki_canspawn", 1, "", 0, 1) 
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_tamaerror_lanki_speedboost", 2.5, "", 0, 1e9) 

    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_tamaerror_lanki_health", 900, "", 0, 1e9) 

    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_tamaerror_lanki_walkspeed", 200, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_tamaerror_lanki_runspeed", 400, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_tamaerror_lanki_crouchspeed", 200, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_tamaerror_lanki_jumppower", 0, "", 0, 1e9) 

    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_tamaerror_lanki_afterdisabled", 7, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_tamaerror_lanki_gainmultiplyer", 1, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_tamaerror_lanki_losemultiplyer", 1, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_tamaerror_lanki_losepassivemultiplyer", 1, "", 0, 1e9) 

    -- opti
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_tamaerror_opti_canspawn", 1, "", 0, 1) 
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_tamaerror_opti_speedboost", 2.5, "", 0, 1e9) 

    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_tamaerror_opti_health", 900, "", 0, 1e9) 

    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_tamaerror_opti_walkspeed", 100, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_tamaerror_opti_runspeed", 300, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_tamaerror_opti_crouchspeed", 100, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_tamaerror_opti_jumppower", 0, "", 0, 1e9) 

    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_tamaerror_opti_highlight_duration", 15, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_tamaerror_opti_highlight_range_multiplyer", 1, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_palpercy_tamaerror_opti_disableduration", 3.5, "", 0, 1e9) 

else
    CreateClientConVar("Nickpills_pillarchase_palpercy_keybind_TurboTime", KEY_R, true, true, "")
    CreateClientConVar("Nickpills_pillarchase_palpercy_keybind_TogetherForever", 108, true, true, "")
    CreateClientConVar("Nickpills_pillarchase_palpercy_keybind_WirrorTerror", KEY_F, true, true, "")
    CreateClientConVar("Nickpills_pillarchase_palpercy_keybind_ActivateWirror", KEY_T, true, true, "")

    hook.Add("PopulateToolMenu", "pillarchaserecode_pill_basepills_populate_palpercy", function()   
        spawnmenu.AddToolMenuOption("Pill Base Settings", "Pillar Chase", "Nick_pills_pcr_palpercy", "Pal Percy", "", "", function(panel)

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
                {"Turbo Time", "Nickpills_pillarchase_palpercy_keybind_TurboTime"},
                {"Together Forever", "Nickpills_pillarchase_palpercy_keybind_TogetherForever"},
                {"Wirror Terror", "Nickpills_pillarchase_palpercy_keybind_WirrorTerror"},
                {"Activate Wires", "Nickpills_pillarchase_palpercy_keybind_ActivateWirror"}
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
                name = "Nick_pcr_palpercy_presets",

                listofdefualtconvars = {
                    "Nickpills_pillarchase_palpercy_health_palpercy",

                    "Nickpills_pillarchase_palpercy_walk_normal",
                    "Nickpills_pillarchase_palpercy_run_normal",
                    "Nickpills_pillarchase_palpercy_crawl_normal",
                    "Nickpills_pillarchase_palpercy_jumppower_normal",

                    -- Speed Boost Stats
                    "Nickpills_pillarchase_palpercy_walk_speedboost",
                    "Nickpills_pillarchase_palpercy_run_speedboost",
                    "Nickpills_pillarchase_palpercy_crawl_speedboost",
                    "Nickpills_pillarchase_palpercy_jumppower_speedboost",

                    -- Overcharged Stats
                    "Nickpills_pillarchase_palpercy_walk_overcharged",
                    "Nickpills_pillarchase_palpercy_run_overcharged",
                    "Nickpills_pillarchase_palpercy_crawl_overcharged",
                    "Nickpills_pillarchase_palpercy_jumppower_overcharged",

                    -- Damage Stats
                    "Nickpills_pillarchase_palpercy_Damage_m1_normal",
                    "Nickpills_pillarchase_palpercy_Damage_wirrorterror_damage",

                    -- Turbo Time
                    "Nickpills_pillarchase_palpercy_TurboTime_canuse",
                    "Nickpills_pillarchase_palpercy_TurboTime_EmpowerSelf_canuse",
                    "Nickpills_pillarchase_palpercy_TurboTime_EmpowerTamaTerrors_canuse",
                    "Nickpills_pillarchase_palpercy_TurboTime_EmpowerSelf_duration",
                    "Nickpills_pillarchase_palpercy_TurboTime_EmpowerTamaTerrors_duration",
                    "Nickpills_pillarchase_palpercy_TurboTime_cd",

                    -- Together Forever
                    "Nickpills_pillarchase_palpercy_TogetherForever_canuse",
                    "Nickpills_pillarchase_palpercy_TogetherForever_shouldspeedboost",
                    "Nickpills_pillarchase_palpercy_TogetherForever_speedboost",
                    "Nickpills_pillarchase_palpercy_TogetherForever_cd",
                    "Nickpills_pillarchase_palpercy_TogetherForever_grabdistance",

                    -- Wire Terror
                    "Nickpills_pillarchase_palpercy_WireTerror_canuse",
                    "Nickpills_pillarchase_palpercy_WireTerror_shouldspeedboost",
                    "Nickpills_pillarchase_palpercy_WireTerror_speedboost_duration",
                    "Nickpills_pillarchase_palpercy_WireTerror_cd",
                    "Nickpills_pillarchase_palpercy_WireTerror_lifetime_onground",
                    "Nickpills_pillarchase_palpercy_WireTerror_lifetime_triggered",
                    "Nickpills_pillarchase_palpercy_WireTerror_lifetime_captured",

                    -- Pal Percy Tool
                    "Nickpills_pillarchase_palpercy_palpercy_shoulddistribute",
                    "Nickpills_pillarchase_palpercy_palpercy_maximumhighlight",
                    "Nickpills_pillarchase_palpercy_palpercy_drainmultiplyer",
                    "Nickpills_pillarchase_palpercy_palpercy_increasemultiplyer",

                    -- Bruti
                    "Nickpills_pillarchase_palpercy_tamaerror_bruti_canspawn",
                    "Nickpills_pillarchase_palpercy_tamaerror_bruti_speedboost",
                    "Nickpills_pillarchase_palpercy_tamaerror_bruti_health",
                    "Nickpills_pillarchase_palpercy_tamaerror_bruti_walkspeed",
                    "Nickpills_pillarchase_palpercy_tamaerror_bruti_runspeed",
                    "Nickpills_pillarchase_palpercy_tamaerror_bruti_crouchspeed",
                    "Nickpills_pillarchase_palpercy_tamaerror_bruti_jumppower",
                    "Nickpills_pillarchase_palpercy_tamaerror_bruti_Damage",

                    -- Roachi
                    "Nickpills_pillarchase_palpercy_tamaerror_roachi_canspawn",
                    "Nickpills_pillarchase_palpercy_tamaerror_roachi_speedboost",
                    "Nickpills_pillarchase_palpercy_tamaerror_roachi_health",
                    "Nickpills_pillarchase_palpercy_tamaerror_roachi_walkspeed",
                    "Nickpills_pillarchase_palpercy_tamaerror_roachi_runspeed",
                    "Nickpills_pillarchase_palpercy_tamaerror_roachi_crouchspeed",
                    "Nickpills_pillarchase_palpercy_tamaerror_roachi_jumppower",
                    "Nickpills_pillarchase_palpercy_tamaerror_roachi_Damage",
                    "Nickpills_pillarchase_palpercy_tamaerror_roachi_afterdisabled",
                    "Nickpills_pillarchase_palpercy_tamaerror_roachi_pressesneeded",
                    "Nickpills_pillarchase_palpercy_tamaerror_roachi_speedmultiplyer",
                    "Nickpills_pillarchase_palpercy_tamaerror_roachi_damagemultiplyer",

                    -- Lanki
                    "Nickpills_pillarchase_palpercy_tamaerror_lanki_canspawn",
                    "Nickpills_pillarchase_palpercy_tamaerror_lanki_speedboost",
                    "Nickpills_pillarchase_palpercy_tamaerror_lanki_health",
                    "Nickpills_pillarchase_palpercy_tamaerror_lanki_walkspeed",
                    "Nickpills_pillarchase_palpercy_tamaerror_lanki_runspeed",
                    "Nickpills_pillarchase_palpercy_tamaerror_lanki_crouchspeed",
                    "Nickpills_pillarchase_palpercy_tamaerror_lanki_jumppower",
                    "Nickpills_pillarchase_palpercy_tamaerror_lanki_afterdisabled",
                    "Nickpills_pillarchase_palpercy_tamaerror_lanki_gainmultiplyer",
                    "Nickpills_pillarchase_palpercy_tamaerror_lanki_losemultiplyer",
                    "Nickpills_pillarchase_palpercy_tamaerror_lanki_losepassivemultiplyer",

                    -- Opti
                    "Nickpills_pillarchase_palpercy_tamaerror_opti_canspawn",
                    "Nickpills_pillarchase_palpercy_tamaerror_opti_speedboost",
                    "Nickpills_pillarchase_palpercy_tamaerror_opti_health",
                    "Nickpills_pillarchase_palpercy_tamaerror_opti_walkspeed",
                    "Nickpills_pillarchase_palpercy_tamaerror_opti_runspeed",
                    "Nickpills_pillarchase_palpercy_tamaerror_opti_crouchspeed",
                    "Nickpills_pillarchase_palpercy_tamaerror_opti_jumppower",
                    "Nickpills_pillarchase_palpercy_tamaerror_opti_highlight_duration",
                    "Nickpills_pillarchase_palpercy_tamaerror_opti_highlight_range_multiplyer",
                    "Nickpills_pillarchase_palpercy_tamaerror_opti_disableduration"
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
                {"Walk Speed", "Nickpills_pillarchase_palpercy_walk_normal", 0, 1000},
                {"Run Speed", "Nickpills_pillarchase_palpercy_run_normal", 0, 1000},
                {"Crawl Speed", "Nickpills_pillarchase_palpercy_crawl_normal", 0, 1000},
                {"Jump Power", "Nickpills_pillarchase_palpercy_jumppower_normal", 0, 1000}
            })

            CreateStatColumns("Speed Boost", {
                {"Walk Speed", "Nickpills_pillarchase_palpercy_walk_speedboost", 0, 1000},
                {"Run Speed", "Nickpills_pillarchase_palpercy_run_speedboost", 0, 1000},
                {"Crawl Speed", "Nickpills_pillarchase_palpercy_crawl_speedboost", 0, 1000},
                {"Jump Power", "Nickpills_pillarchase_palpercy_jumppower_speedboost", 0, 1000}
            })

            CreateStatColumns("Over Charged", {
                {"Walk Speed", "Nickpills_pillarchase_palpercy_walk_overcharged", 0, 1000},
                {"Run Speed", "Nickpills_pillarchase_palpercy_run_overcharged", 0, 1000},
                {"Crawl Speed", "Nickpills_pillarchase_palpercy_crawl_overcharged", 0, 1000},
                {"Jump Power", "Nickpills_pillarchase_palpercy_jumppower_overcharged", 0, 1000}
            })


            panel:Help("")
            panel:Help("------------ Damage Stats ------------")

            CreateStatColumns("m1", {
                {"Damage", "Nickpills_pillarchase_palpercy_Damage_m1_normal", 0, 1000},
            })

            CreateStatColumns("wirror terror", {
                {"Damage", "Nickpills_pillarchase_palpercy_Damage_wirrorterror_damage", 0, 1000},
            })

            panel:Help("")
            panel:Help("------------ Turbo Time ------------")
            panel:CheckBox("Can Use", "Nickpills_pillarchase_palpercy_TurboTime_canuse")
            panel:CheckBox("Empower Self Can Use", "Nickpills_pillarchase_palpercy_TurboTime_EmpowerSelf_canuse")
            panel:CheckBox("Empower Tama Terrors Can Use", "Nickpills_pillarchase_palpercy_TurboTime_EmpowerTamaTerrors_canuse")
            panel:NumSlider("Empower Self Duration", "Nickpills_pillarchase_palpercy_TurboTime_EmpowerSelf_duration", 0, 100, 0)
            panel:NumSlider("Empower Tama Terrors Duration", "Nickpills_pillarchase_palpercy_TurboTime_EmpowerTamaTerrors_duration", 0, 100, 0)
            panel:NumSlider("Cooldown", "Nickpills_pillarchase_palpercy_TurboTime_cd", 0, 100, 0)

            panel:Help("")
            panel:Help("------------ Together Forever ------------")
            panel:CheckBox("Can Use", "Nickpills_pillarchase_palpercy_TogetherForever_canuse")
            panel:CheckBox("Should Speed Boost", "Nickpills_pillarchase_palpercy_TogetherForever_shouldspeedboost")
            panel:NumSlider("Speed Boost", "Nickpills_pillarchase_palpercy_TogetherForever_speedboost", 0, 10, 2)
            panel:NumSlider("Cooldown", "Nickpills_pillarchase_palpercy_TogetherForever_cd", 0, 100, 0)
            panel:NumSlider("Grab Distance", "Nickpills_pillarchase_palpercy_TogetherForever_grabdistance", 0, 2000, 0)

            panel:Help("")
            panel:Help("------------ Wire Terror ------------")
            panel:CheckBox("Can Use", "Nickpills_pillarchase_palpercy_WireTerror_canuse")
            panel:CheckBox("Should Speed Boost", "Nickpills_pillarchase_palpercy_WireTerror_shouldspeedboost")
            panel:NumSlider("Speed Boost Duration", "Nickpills_pillarchase_palpercy_WireTerror_speedboost_duration", 0, 100, 0)
            panel:NumSlider("Cooldown", "Nickpills_pillarchase_palpercy_WireTerror_cd", 0, 100, 0)
            panel:NumSlider("Lifetime On Ground", "Nickpills_pillarchase_palpercy_WireTerror_lifetime_onground", 0, 200, 0)
            panel:NumSlider("Lifetime Triggered", "Nickpills_pillarchase_palpercy_WireTerror_lifetime_triggered", 0, 100, 0)
            panel:NumSlider("Lifetime Captured", "Nickpills_pillarchase_palpercy_WireTerror_lifetime_captured", 0, 100, 0)

            panel:Help("")
            panel:Help("------------ Pal Percy Tool ------------")
            panel:CheckBox("Should Distribute", "Nickpills_pillarchase_palpercy_palpercy_shoulddistribute")
            panel:NumSlider("Maximum Highlight", "Nickpills_pillarchase_palpercy_palpercy_maximumhighlight", 0, 10, 0)
            panel:NumSlider("Drain Multiplier", "Nickpills_pillarchase_palpercy_palpercy_drainmultiplyer", 0, 10, 2)
            panel:NumSlider("Increase Multiplier", "Nickpills_pillarchase_palpercy_palpercy_increasemultiplyer", 0, 10, 2)

            panel:Help("")
            panel:Help("------------ Bruti ------------")
            panel:CheckBox("Can Spawn", "Nickpills_pillarchase_palpercy_tamaerror_bruti_canspawn")
            panel:NumSlider("Speed Boost", "Nickpills_pillarchase_palpercy_tamaerror_bruti_speedboost", 0, 10, 2)
            panel:NumSlider("Health", "Nickpills_pillarchase_palpercy_tamaerror_bruti_health", 0, 2000, 0)
            panel:NumSlider("Walk Speed", "Nickpills_pillarchase_palpercy_tamaerror_bruti_walkspeed", 0, 1000, 0)
            panel:NumSlider("Run Speed", "Nickpills_pillarchase_palpercy_tamaerror_bruti_runspeed", 0, 1000, 0)
            panel:NumSlider("Crouch Speed", "Nickpills_pillarchase_palpercy_tamaerror_bruti_crouchspeed", 0, 1000, 0)
            panel:NumSlider("Jump Power", "Nickpills_pillarchase_palpercy_tamaerror_bruti_jumppower", 0, 1000, 0)
            panel:NumSlider("Damage", "Nickpills_pillarchase_palpercy_tamaerror_bruti_Damage", 0, 100, 0)

            panel:Help("")
            panel:Help("------------ Roachi ------------")
            panel:CheckBox("Can Spawn", "Nickpills_pillarchase_palpercy_tamaerror_roachi_canspawn")
            panel:NumSlider("Speed Boost", "Nickpills_pillarchase_palpercy_tamaerror_roachi_speedboost", 0, 10, 2)
            panel:NumSlider("Health", "Nickpills_pillarchase_palpercy_tamaerror_roachi_health", 0, 2000, 0)
            panel:NumSlider("Walk Speed", "Nickpills_pillarchase_palpercy_tamaerror_roachi_walkspeed", 0, 1000, 0)
            panel:NumSlider("Run Speed", "Nickpills_pillarchase_palpercy_tamaerror_roachi_runspeed", 0, 1000, 0)
            panel:NumSlider("Crouch Speed", "Nickpills_pillarchase_palpercy_tamaerror_roachi_crouchspeed", 0, 1000, 0)
            panel:NumSlider("Jump Power", "Nickpills_pillarchase_palpercy_tamaerror_roachi_jumppower", 0, 1000, 0)
            panel:NumSlider("Damage", "Nickpills_pillarchase_palpercy_tamaerror_roachi_Damage", 0, 100, 0)
            panel:NumSlider("After Disabled", "Nickpills_pillarchase_palpercy_tamaerror_roachi_afterdisabled", 0, 100, 0)
            panel:NumSlider("Presses Needed", "Nickpills_pillarchase_palpercy_tamaerror_roachi_pressesneeded", 0, 100, 0)
            panel:NumSlider("Speed Multiplier", "Nickpills_pillarchase_palpercy_tamaerror_roachi_speedmultiplyer", 0, 10, 2)
            panel:NumSlider("Damage Multiplier", "Nickpills_pillarchase_palpercy_tamaerror_roachi_damagemultiplyer", 0, 10, 2)

            panel:Help("")
            panel:Help("------------ Lanki ------------")
            panel:CheckBox("Can Spawn", "Nickpills_pillarchase_palpercy_tamaerror_lanki_canspawn")
            panel:NumSlider("Speed Boost", "Nickpills_pillarchase_palpercy_tamaerror_lanki_speedboost", 0, 10, 2)
            panel:NumSlider("Health", "Nickpills_pillarchase_palpercy_tamaerror_lanki_health", 0, 2000, 0)
            panel:NumSlider("Walk Speed", "Nickpills_pillarchase_palpercy_tamaerror_lanki_walkspeed", 0, 1000, 0)
            panel:NumSlider("Run Speed", "Nickpills_pillarchase_palpercy_tamaerror_lanki_runspeed", 0, 1000, 0)
            panel:NumSlider("Crouch Speed", "Nickpills_pillarchase_palpercy_tamaerror_lanki_crouchspeed", 0, 1000, 0)
            panel:NumSlider("Jump Power", "Nickpills_pillarchase_palpercy_tamaerror_lanki_jumppower", 0, 1000, 0)
            panel:NumSlider("After Disabled", "Nickpills_pillarchase_palpercy_tamaerror_lanki_afterdisabled", 0, 100, 0)
            panel:NumSlider("Gain Multiplier", "Nickpills_pillarchase_palpercy_tamaerror_lanki_gainmultiplyer", 0, 10, 2)
            panel:NumSlider("Lose Multiplier", "Nickpills_pillarchase_palpercy_tamaerror_lanki_losemultiplyer", 0, 10, 2)
            panel:NumSlider("Lose Passive Multiplier", "Nickpills_pillarchase_palpercy_tamaerror_lanki_losepassivemultiplyer", 0, 10, 2)

            panel:Help("")
            panel:Help("------------ Opti ------------")
            panel:CheckBox("Can Spawn", "Nickpills_pillarchase_palpercy_tamaerror_opti_canspawn")
            panel:NumSlider("Speed Boost", "Nickpills_pillarchase_palpercy_tamaerror_opti_speedboost", 0, 10, 2)
            panel:NumSlider("Health", "Nickpills_pillarchase_palpercy_tamaerror_opti_health", 0, 2000, 0)
            panel:NumSlider("Walk Speed", "Nickpills_pillarchase_palpercy_tamaerror_opti_walkspeed", 0, 1000, 0)
            panel:NumSlider("Run Speed", "Nickpills_pillarchase_palpercy_tamaerror_opti_runspeed", 0, 1000, 0)
            panel:NumSlider("Crouch Speed", "Nickpills_pillarchase_palpercy_tamaerror_opti_crouchspeed", 0, 1000, 0)
            panel:NumSlider("Jump Power", "Nickpills_pillarchase_palpercy_tamaerror_opti_jumppower", 0, 1000, 0)
            panel:NumSlider("Highlight Duration", "Nickpills_pillarchase_palpercy_tamaerror_opti_highlight_duration", 0, 100, 0)
            panel:NumSlider("Highlight Range Multiplier", "Nickpills_pillarchase_palpercy_tamaerror_opti_highlight_range_multiplyer", 0, 10, 2)
            panel:NumSlider("Disable Duration", "Nickpills_pillarchase_palpercy_tamaerror_opti_disableduration", 0, 100, 0)


            panel:Help("")
            panel:Help("------------ Health ------------")
            panel:NumSlider("Health", "Nickpills_pillarchase_palpercy_health_palpercy", 0, 900, 1)
        end)       
    end)
end


