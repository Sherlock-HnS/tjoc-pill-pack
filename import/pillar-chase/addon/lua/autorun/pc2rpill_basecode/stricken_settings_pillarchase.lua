AddCSLuaFile()

if SERVER then
    local function CreateAConvVarConstant(VarName, DefaultSetting, Text,min,max)
        CreateConVar(VarName, DefaultSetting, FCVAR_ARCHIVE, Text, min, max)     
    end

    CreateAConvVarConstant("Nickpills_pillarchase_stricken_health_stricken", 900, "", 0, 1e9) 

    -- base stats
    CreateAConvVarConstant("Nickpills_pillarchase_stricken_walk_normal", 40, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_stricken_run_normal", 470, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_strickeny_crawl_normal", 40, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_stricken_jumppower_normal", 0, "", 0, 1e9) 

    -- screaming stats
    CreateAConvVarConstant("Nickpills_pillarchase_stricken_walk_screaming", 40, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_stricken_run_screaming", 600, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_strickeny_crawl_screaming", 40, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_stricken_jumppower_screaming", 0, "", 0, 1e9) 

    -- Tank stats
    CreateAConvVarConstant("Nickpills_pillarchase_stricken_walk_tank", 60, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_stricken_run_tank", 530, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_strickeny_crawl_tank", 60, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_stricken_jumppower_tank", 0, "", 0, 1e9) 

    -- m1 stats
    CreateAConvVarConstant("Nickpills_pillarchase_stricken_m1_damage", 30, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_stricken_m1_tank_damage", 50, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_stricken_screech_minimum_damage", 10, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_stricken_screech_maximum_damage", 20, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_stricken_custard_burst_damage", 25, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_stricken_leap_minimum_damage", 15, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_stricken_leap_maximum_damage", 35, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_stricken_leap_land_damage", 45, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_stricken_rock_damage", 45, "", 0, 1e9) 

    -- Custard
    CreateAConvVarConstant("Nickpills_pillarchase_stricken_canusecustard", 1, "", 0, 1) 
    CreateAConvVarConstant("Nickpills_pillarchase_stricken_canusedrink", 1, "", 0, 1) 
    CreateAConvVarConstant("Nickpills_pillarchase_stricken_canusedeploy", 1, "", 0, 1) 
    CreateAConvVarConstant("Nickpills_pillarchase_stricken_custard_drink_cd", 3, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_stricken_custard_drink_infectiongive", 37, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_stricken_deploy_inflict_duration", 10, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_stricken_deploy_inflict_persecond", 2, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_stricken_deploy_inflict_tickspeed", 1, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_stricken_deploy_infectiongive", 35, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_stricken_deploy_cd", 7, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_stricken_deploy_radius_multiplyer", 1, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_stricken_deploy_explode_radius_multiplyer", 1, "", 0, 1e9) 

    -- Screech
    CreateAConvVarConstant("Nickpills_pillarchase_stricken_canusescreech", 1, "", 0, 1) 
    CreateAConvVarConstant("Nickpills_pillarchase_stricken_screech_speedmultiplyer", 1, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_stricken_screech_scalemultiplyer", 1, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_stricken_screech_screecheffectduration", 6.5, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_stricken_screech_screechdecay_multiplyer", 1, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_stricken_screech_canburst_custards", 1, "", 0, 1) 
    CreateAConvVarConstant("Nickpills_pillarchase_stricken_screech_custard_infectiongive", 10, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_stricken_screech_shouldspeedboost", 1, "", 0, 1) 
    CreateAConvVarConstant("Nickpills_pillarchase_stricken_screech_speedboostduration", 3.5, "", 0, 1e9) 

    -- Transform / Infection meter
    CreateAConvVarConstant("Nickpills_pillarchase_stricken_infectionmeter_cantransform", 1, "", 0, 1) 
    CreateAConvVarConstant("Nickpills_pillarchase_stricken_infectionmeter_drain_multiplyer", 1, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_stricken_infectionmeter_drain_transforming_multiplyer", 1, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_stricken_infectionmeter_drain_tank_multiplyer", 1, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_stricken_infectionmeter_m1give", 15, "", 0, 1e9) 

    -- Raging Leap
    CreateAConvVarConstant("Nickpills_pillarchase_stricken_canuseragingleap", 1, "", 0, 1) 
    CreateAConvVarConstant("Nickpills_pillarchase_stricken_ragingleap_cd", 8, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_stricken_ragingleap_horizontalpower_multiplyer", 1, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_stricken_ragingleap_verticalpower_multiplyer", 1, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_stricken_ragingleap_ragdollstun_duration", 1.4, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_stricken_ragingleap_stunrange_multiplyer", 1, "", 0, 1e9) 

    -- Rubble Toss
    CreateAConvVarConstant("Nickpills_pillarchase_stricken_canRubbleToss", 1, "", 0, 1) 
    CreateAConvVarConstant("Nickpills_pillarchase_stricken_canRubbleToss_speedmultiplyer", 1, "", 0, 1e9)  
    CreateAConvVarConstant("Nickpills_pillarchase_stricken_RubbleToss_cd", 5, "", 0, 1e9)  

else
    CreateClientConVar("Nickpills_pillarchase_stricken_keybind_ability1", KEY_R, true, true, "")
    CreateClientConVar("Nickpills_pillarchase_stricken_keybind_ability2", 108, true, true, "")
    CreateClientConVar("Nickpills_pillarchase_stricken_keybind_transformE", KEY_F, true, true, "")

    hook.Add("PopulateToolMenu", "pillarchaserecode_pill_basepills_populate_stricken", function()   
        spawnmenu.AddToolMenuOption("Pill Base Settings", "Pillar Chase", "Nick_pills_pcr_stricken", "Stricken", "", "", function(panel)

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
                {"Ability 1", "Nickpills_pillarchase_stricken_keybind_ability1"},
                {"Ability 2", "Nickpills_pillarchase_stricken_keybind_ability2"},
                {"Transform", "Nickpills_pillarchase_stricken_keybind_transformE"},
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
                name = "Nick_pcr_stricken_presets",

                listofdefualtconvars = {
                    "Nickpills_pillarchase_stricken_health_stricken",
                    "Nickpills_pillarchase_stricken_walk_normal",
                    "Nickpills_pillarchase_stricken_run_normal",
                    "Nickpills_pillarchase_strickeny_crawl_normal",
                    "Nickpills_pillarchase_stricken_jumppower_normal",
                    "Nickpills_pillarchase_stricken_walk_screaming",
                    "Nickpills_pillarchase_stricken_run_screaming",
                    "Nickpills_pillarchase_strickeny_crawl_screaming",
                    "Nickpills_pillarchase_stricken_jumppower_screaming",
                    "Nickpills_pillarchase_stricken_walk_tank",
                    "Nickpills_pillarchase_stricken_run_tank",
                    "Nickpills_pillarchase_strickeny_crawl_tank",
                    "Nickpills_pillarchase_stricken_jumppower_tank",
                    "Nickpills_pillarchase_stricken_m1_damage",
                    "Nickpills_pillarchase_stricken_m1_tank_damage",
                    "Nickpills_pillarchase_stricken_screech_minimum_damage",
                    "Nickpills_pillarchase_stricken_screech_maximum_damage",
                    "Nickpills_pillarchase_stricken_custard_burst_damage",
                    "Nickpills_pillarchase_stricken_leap_minimum_damage",
                    "Nickpills_pillarchase_stricken_leap_maximum_damage",
                    "Nickpills_pillarchase_stricken_leap_land_damage",
                    "Nickpills_pillarchase_stricken_rock_damage",
                    "Nickpills_pillarchase_stricken_canusecustard",
                    "Nickpills_pillarchase_stricken_canusedrink",
                    "Nickpills_pillarchase_stricken_canusedeploy",
                    "Nickpills_pillarchase_stricken_custard_drink_cd",
                    "Nickpills_pillarchase_stricken_deploy_inflict_duration",
                    "Nickpills_pillarchase_stricken_deploy_inflict_persecond",
                    "Nickpills_pillarchase_stricken_deploy_inflict_tickspeed",
                    "Nickpills_pillarchase_stricken_deploy_infectiongive",
                    "Nickpills_pillarchase_stricken_deploy_cd",
                    "Nickpills_pillarchase_stricken_deploy_radius_multiplyer",
                    "Nickpills_pillarchase_stricken_deploy_explode_radius_multiplyer",
                    "Nickpills_pillarchase_stricken_canusescreech",
                    "Nickpills_pillarchase_stricken_screech_speedmultiplyer",
                    "Nickpills_pillarchase_stricken_screech_scalemultiplyer",
                    "Nickpills_pillarchase_stricken_screech_screecheffectduration",
                    "Nickpills_pillarchase_stricken_screech_screechdecay_multiplyer",
                    "Nickpills_pillarchase_stricken_screech_canburst_custards",
                    "Nickpills_pillarchase_stricken_screech_custard_infectiongive",
                    "Nickpills_pillarchase_stricken_screech_shouldspeedboost",
                    "Nickpills_pillarchase_stricken_screech_speedboostduration",
                    "Nickpills_pillarchase_stricken_infectionmeter_cantransform",
                    "Nickpills_pillarchase_stricken_infectionmeter_drain_multiplyer",
                    "Nickpills_pillarchase_stricken_infectionmeter_drain_transforming_multiplyer",
                    "Nickpills_pillarchase_stricken_infectionmeter_drain_tank_multiplyer",
                    "Nickpills_pillarchase_stricken_infectionmeter_m1give",
                    "Nickpills_pillarchase_stricken_custard_drink_infectiongive",
                    "Nickpills_pillarchase_stricken_canuseragingleap",
                    "Nickpills_pillarchase_stricken_ragingleap_cd",
                    "Nickpills_pillarchase_stricken_ragingleap_horizontalpower_multiplyer",
                    "Nickpills_pillarchase_stricken_ragingleap_verticalpower_multiplyer",
                    "Nickpills_pillarchase_stricken_ragingleap_ragdollstun_duration",
                    "Nickpills_pillarchase_stricken_ragingleap_stunrange_multiplyer",
                    "Nickpills_pillarchase_stricken_canRubbleToss",
                    "Nickpills_pillarchase_stricken_canRubbleToss_speedmultiplyer",
                    "Nickpills_pillarchase_stricken_RubbleToss_cd"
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
                {"Walk Speed", "Nickpills_pillarchase_stricken_walk_normal", 0, 1000},
                {"Run Speed", "Nickpills_pillarchase_stricken_run_normal", 0, 1000},
                {"Crawl Speed", "Nickpills_pillarchase_stricken_crawl_normal", 0, 1000},
                {"Jump Power", "Nickpills_pillarchase_stricken_jumppower_normal", 0, 1000}
            })

            CreateStatColumns("Screaming Stats", {
                {"Walk Speed", "Nickpills_pillarchase_stricken_walk_screaming", 0, 1000},
                {"Run Speed", "Nickpills_pillarchase_stricken_run_screaming", 0, 1000},
                {"Crawl Speed", "Nickpills_pillarchase_strickeny_crawl_screaming", 0, 1000},
                {"Jump Power", "Nickpills_pillarchase_stricken_jumppower_screaming", 0, 1000}
            })


            CreateStatColumns("Tank Stats", {
                {"Walk Speed", "Nickpills_pillarchase_stricken_walk_tank", 0, 1000},
                {"Run Speed", "Nickpills_pillarchase_stricken_run_tank", 0, 1000},
                {"Crawl Speed", "Nickpills_pillarchase_strickeny_crawl_tank", 0, 1000},
                {"Jump Power", "Nickpills_pillarchase_stricken_jumppower_tank", 0, 1000}
            })

            panel:Help("")
            panel:Help("------------ Base Damage ------------")

            CreateStatColumns("m1", {
                {"Normal Damage", "Nickpills_pillarchase_stricken_m1_damage", 0, 100},
                {"Tank Damage", "Nickpills_pillarchase_stricken_m1_tank_damage", 0, 100},
            })
            CreateStatColumns("screech", {
                {"Min Damage", "Nickpills_pillarchase_stricken_screech_minimum_damage", 0, 100},
                {"Max Damage", "Nickpills_pillarchase_stricken_screech_maximum_damage", 0, 100},
            })
            CreateStatColumns("custard", {
                {"Burst Damage", "Nickpills_pillarchase_stricken_custard_burst_damage", 0, 100},
            })

            CreateStatColumns("Raging Leap", {
                {"Min Damage", "Nickpills_pillarchase_stricken_leap_minimum_damage", 0, 100},
                {"Max Damage", "Nickpills_pillarchase_stricken_leap_maximum_damage", 0, 100},
                {"Land Damage", "Nickpills_pillarchase_stricken_leap_land_damage", 0, 100},
            })

            CreateStatColumns("Rubble Toss", {
                {"Rubble Damage", "Nickpills_pillarchase_stricken_rock_damage", 0, 100},
            }) 


            panel:Help("")
            panel:Help("------------ Custard ------------")
            panel:CheckBox("Can Use Custard", "Nickpills_pillarchase_stricken_canusecustard")
            panel:CheckBox("Can Drink", "Nickpills_pillarchase_stricken_canusedrink")
            panel:CheckBox("Can Deploy", "Nickpills_pillarchase_stricken_canusedeploy")
            panel:NumSlider("Drink Cooldown", "Nickpills_pillarchase_stricken_custard_drink_cd", 0, 100, 0)
            panel:NumSlider("Drink Infection Given", "Nickpills_pillarchase_stricken_custard_drink_infectiongive", 0, 100, 0)

            panel:Help("")
            panel:Help("------------ Custard Deployment ------------")
            panel:NumSlider("Inflict Duration", "Nickpills_pillarchase_stricken_deploy_inflict_duration", 0, 100, 0)
            panel:NumSlider("Inflict Per Second", "Nickpills_pillarchase_stricken_deploy_inflict_persecond", 0, 100, 0)
            panel:NumSlider("Inflict Tick Speed", "Nickpills_pillarchase_stricken_deploy_inflict_tickspeed", 0, 100, 2)
            panel:NumSlider("Infection Given", "Nickpills_pillarchase_stricken_deploy_infectiongive", 0, 100, 0)
            panel:NumSlider("Cooldown", "Nickpills_pillarchase_stricken_deploy_cd", 0, 100, 0)
            panel:NumSlider("Radius Multiplier", "Nickpills_pillarchase_stricken_deploy_radius_multiplyer", 0, 10, 2)
            panel:NumSlider("Explosion Radius Multiplier", "Nickpills_pillarchase_stricken_deploy_explode_radius_multiplyer", 0, 10, 2)

            panel:Help("")
            panel:Help("------------ Screech ------------")
            panel:CheckBox("Can Use", "Nickpills_pillarchase_stricken_canusescreech")
            panel:NumSlider("Speed Multiplier", "Nickpills_pillarchase_stricken_screech_speedmultiplyer", 0, 10, 2)
            panel:NumSlider("Scale Multiplier", "Nickpills_pillarchase_stricken_screech_scalemultiplyer", 0, 10, 2)
            panel:NumSlider("Screech Effect Duration", "Nickpills_pillarchase_stricken_screech_screecheffectduration", 0, 100, 1)
            panel:NumSlider("Screech Decay Multiplier", "Nickpills_pillarchase_stricken_screech_screechdecay_multiplyer", 0, 10, 2)
            panel:CheckBox("Can Burst Custards", "Nickpills_pillarchase_stricken_screech_canburst_custards")
            panel:NumSlider("Custard Infection Given", "Nickpills_pillarchase_stricken_screech_custard_infectiongive", 0, 100, 0)
            panel:CheckBox("Should Speed Boost", "Nickpills_pillarchase_stricken_screech_shouldspeedboost")
            panel:NumSlider("Speed Boost Duration", "Nickpills_pillarchase_stricken_screech_speedboostduration", 0, 100, 1)

            panel:Help("")
            panel:Help("------------ Transform / Infection Meter ------------")
            panel:CheckBox("Can Transform", "Nickpills_pillarchase_stricken_infectionmeter_cantransform")
            panel:NumSlider("Drain Multiplier", "Nickpills_pillarchase_stricken_infectionmeter_drain_multiplyer", 0, 10, 2)
            panel:NumSlider("Transforming Drain Multiplier", "Nickpills_pillarchase_stricken_infectionmeter_drain_transforming_multiplyer", 0, 10, 2)
            panel:NumSlider("Tank Drain Multiplier", "Nickpills_pillarchase_stricken_infectionmeter_drain_tank_multiplyer", 0, 10, 2)
            panel:NumSlider("M1 Infection Given", "Nickpills_pillarchase_stricken_infectionmeter_m1give", 0, 100, 0)

            panel:Help("")
            panel:Help("------------ Raging Leap ------------")
            panel:CheckBox("Can Use", "Nickpills_pillarchase_stricken_canuseragingleap")
            panel:NumSlider("Cooldown", "Nickpills_pillarchase_stricken_ragingleap_cd", 0, 20, 2)
            panel:NumSlider("Horizontal Power Multiplier", "Nickpills_pillarchase_stricken_ragingleap_horizontalpower_multiplyer", 0, 10, 2)
            panel:NumSlider("Vertical Power Multiplier", "Nickpills_pillarchase_stricken_ragingleap_verticalpower_multiplyer", 0, 10, 2)
            panel:NumSlider("Ragdoll Stun Duration", "Nickpills_pillarchase_stricken_ragingleap_ragdollstun_duration", 0, 100, 1)
            panel:NumSlider("Stun Range Multiplier", "Nickpills_pillarchase_stricken_ragingleap_stunrange_multiplyer", 0, 10, 2)

            panel:Help("")
            panel:Help("------------ Rubble Toss ------------")
            panel:CheckBox("Can Use", "Nickpills_pillarchase_stricken_canRubbleToss")
            panel:NumSlider("Cooldown", "Nickpills_pillarchase_stricken_RubbleToss_cd", 0, 10, 2)
            panel:NumSlider("Speed Multiplier", "Nickpills_pillarchase_stricken_canRubbleToss_speedmultiplyer", 0, 10, 2)


            panel:Help("")
            panel:Help("------------ Health ------------")
            panel:NumSlider("Health", "Nickpills_pillarchase_stricken_health_stricken", 0, 900, 1)
            --
        end)       
    end)
end


