AddCSLuaFile()

if SERVER then
    local function CreateAConvVarConstant(VarName, DefaultSetting, Text,min,max)
        CreateConVar(VarName, DefaultSetting, FCVAR_ARCHIVE, Text, min, max)     
    end
    CreateAConvVarConstant("Nickpills_pillarchase_aooni_health_aooni", 900, "", 0, 1e9) 

    -- base stats
    CreateAConvVarConstant("Nickpills_pillarchase_aooni_walk_normal", 100, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_aooni_run_normal", 490, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_aooni_crawl_normal", 100, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_aooni_jumppower_normal", 0, "", 0, 1e9) 

    -- burrow stats
    CreateAConvVarConstant("Nickpills_pillarchase_aooni_walk_burrow", 200, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_aooni_run_burrow", 600, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_aooni_crawl_burrow", 200, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_aooni_jumppower_burrow", 0, "", 0, 1e9) 

    CreateAConvVarConstant("Nickpills_pillarchase_aooni_grasshopper_speed", 50, "", 0, 1e9) 

    -- speed boost
    CreateAConvVarConstant("Nickpills_pillarchase_aooni_speedboost_should", 1, "", 011e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_aooni_speedboost_duration", 1.85, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_aooni_speedboost_speedmultiplyer", 1.3, "", 0, 1e9) 

    -- Parasite Debuff
    CreateAConvVarConstant("Nickpills_pillarchase_aooni_Parasitedebuff_should", 1, "", 0, 1) 
    CreateAConvVarConstant("Nickpills_pillarchase_aooni_Parasitedebuff_duration", 6.85, "", 0, 1e9) 

    -- Oni Vision
    CreateAConvVarConstant("Nickpills_pillarchase_aooni_OniVision_should", 1, "", 0, 1) 
    CreateAConvVarConstant("Nickpills_pillarchase_aooni_OniVision_cd", 3, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_aooni_OniVision_staminadrain_multiplyer", 1, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_aooni_OniVision_staminaincrease_multiplyer", 1, "", 0, 1e9)

    -- Infestation
    CreateAConvVarConstant("Nickpills_pillarchase_aooni_Infestation_should", 1, "", 0, 1) 
    CreateAConvVarConstant("Nickpills_pillarchase_aooni_Infestation_cd", 2, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_aooni_Infestation_staminadrain_multiplyer", 1, "", 0, 1e9) 

    -- Brute Strength 
    CreateAConvVarConstant("Nickpills_pillarchase_aooni_BruteStrength_should", 1, "", 0, 1) 
    CreateAConvVarConstant("Nickpills_pillarchase_aooni_BruteStrength_smash_should", 1, "", 0, 1) 
    CreateAConvVarConstant("Nickpills_pillarchase_aooni_BruteStrength_dig_should", 1, "", 0, 1) 
    CreateAConvVarConstant("Nickpills_pillarchase_aooni_BruteStrength_smash_cd", 10, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_aooni_BruteStrength_dig_cd", 5, "", 0, 1e9) 

    -- m1 stats
    CreateAConvVarConstant("Nickpills_pillarchase_aooni_m1_damage", 20, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_aooni_infestation_damage", 5, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_aooni_brutestrength_burrow_damage", 15, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_aooni_brutestrength_smash_damage", 30, "", 0, 1e9) 


    --Minion

    -- base stats
    CreateAConvVarConstant("Nickpills_pillarchase_minioni_health_minioni", 900, "", 0, 1e9) 

    CreateAConvVarConstant("Nickpills_pillarchase_minioni_walk_normal", 100, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_minioni_run_normal", 200, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_minioni_crawl_normal", 100, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_minioni_jumppower_normal", 0, "", 0, 1e9) 

    -- shapeshift stats
    CreateAConvVarConstant("Nickpills_pillarchase_minioni_walk_shapeshift", 200, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_minioni_run_shapeshift", 450, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_minioni_crawl_shapeshift", 200, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_minioni_jumppower_shapeshift", 200, "", 0, 1e9) 

    -- Oni Vision
    CreateAConvVarConstant("Nickpills_pillarchase_minioni_OniVision_should", 1, "", 0, 1) 
    CreateAConvVarConstant("Nickpills_pillarchase_minioni_OniVision_cd", 3, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_minioni_OniVision_staminadrain_multiplyer", 1, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_minioni_OniVision_staminaincrease_multiplyer", 1, "", 0, 1e9)

    -- Shape Shift
    CreateAConvVarConstant("Nickpills_pillarchase_minioni_ShapeShift_should", 1, "", 0, 1) 
    CreateAConvVarConstant("Nickpills_pillarchase_minioni_ShapeShif_cd", 10, "", 0, 1e9) 

    -- m1 stats
    CreateAConvVarConstant("Nickpills_pillarchase_minioni_m1_damage", 5, "", 0, 1e9) 

else
    CreateClientConVar("Nickpills_pillarchase_aooni_keybind_BruteStrength", KEY_R, true, true, "")
    CreateClientConVar("Nickpills_pillarchase_aooni_keybind_infestation", 108, true, true, "")
    CreateClientConVar("Nickpills_pillarchase_aooni_keybind_OniVision", KEY_F, true, true, "")

    CreateClientConVar("Nickpills_pillarchase_aooni_minion_keybind_shapeshift", 108, true, true, "")
    CreateClientConVar("Nickpills_pillarchase_aooni_minion_keybind_OniVision", KEY_F, true, true, "")

    hook.Add("PopulateToolMenu", "pillarchaserecode_pill_basepills_populate_aooni", function()   
        spawnmenu.AddToolMenuOption("Pill Base Settings", "Pillar Chase", "Nick_pills_pcr_aooni", "Ao Oni", "", "", function(panel)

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
                {"Brute Strength", "Nickpills_pillarchase_aooni_keybind_BruteStrength"},
                {"Infestation", "Nickpills_pillarchase_aooni_keybind_infestation"},
                {"Oni Vision", "Nickpills_pillarchase_aooni_keybind_OniVision"},
                {"Minion Shapeshift", "Nickpills_pillarchase_aooni_minion_keybind_shapeshift"},
                {"Minion Oni Vision", "Nickpills_pillarchase_aooni_minion_keybind_OniVision"}
            }

            local totalWidth = 5 * 125 + 4 * 5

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
                name = "Nick_pcr_aooni_presets",

                listofdefualtconvars = {
                    "Nickpills_pillarchase_aooni_health_aooni",

                    -- base stats
                    "Nickpills_pillarchase_aooni_walk_normal",
                    "Nickpills_pillarchase_aooni_run_normal",
                    "Nickpills_pillarchase_aooni_crawl_normal",
                    "Nickpills_pillarchase_aooni_jumppower_normal",

                    -- burrow stats
                    "Nickpills_pillarchase_aooni_walk_burrow",
                    "Nickpills_pillarchase_aooni_run_burrow",
                    "Nickpills_pillarchase_aooni_crawl_burrow",
                    "Nickpills_pillarchase_aooni_jumppower_burrow",

                    "Nickpills_pillarchase_aooni_grasshopper_speed",

                    -- speed boost
                    "Nickpills_pillarchase_aooni_speedboost_should",
                    "Nickpills_pillarchase_aooni_speedboost_duration",
                    "Nickpills_pillarchase_aooni_speedboost_speedmultiplyer",

                    -- Parasite Debuff
                    "Nickpills_pillarchase_aooni_Parasitedebuff_should",
                    "Nickpills_pillarchase_aooni_Parasitedebuff_duration",

                    -- Oni Vision
                    "Nickpills_pillarchase_aooni_OniVision_should",
                    "Nickpills_pillarchase_aooni_OniVision_cd",
                    "Nickpills_pillarchase_aooni_OniVision_staminadrain_multiplyer",
                    "Nickpills_pillarchase_aooni_OniVision_staminaincrease_multiplyer",

                    -- Infestation
                    "Nickpills_pillarchase_aooni_Infestation_should",
                    "Nickpills_pillarchase_aooni_Infestation_cd",
                    "Nickpills_pillarchase_aooni_Infestation_staminadrain_multiplyer",

                    -- Brute Strength
                    "Nickpills_pillarchase_aooni_BruteStrength_should",
                    "Nickpills_pillarchase_aooni_BruteStrength_smash_should",
                    "Nickpills_pillarchase_aooni_BruteStrength_dig_should",
                    "Nickpills_pillarchase_aooni_BruteStrength_smash_cd",
                    "Nickpills_pillarchase_aooni_BruteStrength_dig_cd",

                    -- m1 stats
                    "Nickpills_pillarchase_aooni_m1_damage",
                    "Nickpills_pillarchase_aooni_infestation_damage",
                    "Nickpills_pillarchase_aooni_brutestrength_burrow_damage",
                    "Nickpills_pillarchase_aooni_brutestrength_smash_damage",

                    -- Minion

                    -- base stats
                    "Nickpills_pillarchase_minioni_health_minioni",
                    "Nickpills_pillarchase_minioni_walk_normal",
                    "Nickpills_pillarchase_minioni_run_normal",
                    "Nickpills_pillarchase_minioni_crawl_normal",
                    "Nickpills_pillarchase_minioni_jumppower_normal",

                    -- shapeshift stats
                    "Nickpills_pillarchase_minioni_walk_shapeshift",
                    "Nickpills_pillarchase_minioni_run_shapeshift",
                    "Nickpills_pillarchase_minioni_crawl_shapeshift",
                    "Nickpills_pillarchase_minioni_jumppower_shapeshift",

                    -- Oni Vision
                    "Nickpills_pillarchase_minioni_OniVision_should",
                    "Nickpills_pillarchase_minioni_OniVision_cd",
                    "Nickpills_pillarchase_minioni_OniVision_staminadrain_multiplyer",
                    "Nickpills_pillarchase_minioni_OniVision_staminaincrease_multiplyer",

                    -- Shape Shift
                    "Nickpills_pillarchase_minioni_ShapeShift_should",
                    "Nickpills_pillarchase_minioni_ShapeShif_cd",

                    -- m1 stats
                    "Nickpills_pillarchase_minioni_m1_damage",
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
                {"Walk Speed", "Nickpills_pillarchase_aooni_walk_normal", 0, 1000},
                {"Run Speed", "Nickpills_pillarchase_aooni_run_normal", 0, 1000},
                {"Crawl Speed", "Nickpills_pillarchase_aooni_crawl_normal", 0, 1000},
                {"Jump Power", "Nickpills_pillarchase_aooni_jumppower_normal", 0, 1000}
            })

            CreateStatColumns("Burrow", {
                {"Walk Speed", "Nickpills_pillarchase_aooni_walk_burrow", 0, 1000},
                {"Run Speed", "Nickpills_pillarchase_aooni_run_burrow", 0, 1000},
                {"Crawl Speed", "Nickpills_pillarchase_aooni_crawl_burrow", 0, 1000},
                {"Jump Power", "Nickpills_pillarchase_aooni_jumppower_burrow", 0, 1000}
            })

            CreateStatColumns("Grass Hopper speed", {
                {"Fly Speed", "Nickpills_pillarchase_aooni_grasshopper_speed", 0, 1000},
                {"Run Speed", "Nickpills_pillarchase_aooni_run_burrow", 0, 1000},
                {"Crawl Speed", "Nickpills_pillarchase_aooni_crawl_burrow", 0, 1000},
                {"Jump Power", "Nickpills_pillarchase_aooni_jumppower_burrow", 0, 1000}
            })


            panel:Help("")
            panel:Help("------------ Damage Stats ------------")

            CreateStatColumns("Base Damage", {
                {"M1 Damage", "Nickpills_pillarchase_aooni_m1_damage", 0, 100}
            })

            CreateStatColumns("Infestation Damage", {
                {"Land Damage", "Nickpills_pillarchase_aooni_infestation_damage", 0, 100}
            })

            CreateStatColumns("Brute Strength", {
                {"Burrow Damage", "Nickpills_pillarchase_aooni_brutestrength_burrow_damage", 0, 100},
                {"Smash Damage", "Nickpills_pillarchase_aooni_brutestrength_smash_damage", 0, 100}
            })

            panel:Help("")
            panel:Help("------------ Speed Boost ------------")
            panel:CheckBox("Should Apply", "Nickpills_pillarchase_aooni_speedboost_should")
            panel:NumSlider("Duration", "Nickpills_pillarchase_aooni_speedboost_duration", 0, 100, 0)
            panel:NumSlider("Speed Multiplier", "Nickpills_pillarchase_aooni_speedboost_speedmultiplyer", 0, 100, 0)

            panel:Help("")
            panel:Help("------------ Parasite Debuff ------------")
            panel:CheckBox("Should Apply", "Nickpills_pillarchase_aooni_Parasitedebuff_should")
            panel:NumSlider("Duration", "Nickpills_pillarchase_aooni_Parasitedebuff_duration", 0, 100, 0)

            panel:Help("")
            panel:Help("------------ Oni Vision ------------")
            panel:CheckBox("Should Apply", "Nickpills_pillarchase_aooni_OniVision_should")
            panel:NumSlider("Cooldown", "Nickpills_pillarchase_aooni_OniVision_cd", 0, 100, 0)
            panel:NumSlider("Stamina Drain Multiplier", "Nickpills_pillarchase_aooni_OniVision_staminadrain_multiplyer", 0, 100, 0)
            panel:NumSlider("Stamina Increase Multiplier", "Nickpills_pillarchase_aooni_OniVision_staminaincrease_multiplyer", 0, 100, 0)

            panel:Help("")
            panel:Help("------------ Infestation ------------")
            panel:CheckBox("Should Apply", "Nickpills_pillarchase_aooni_Infestation_should")
            panel:NumSlider("Cooldown", "Nickpills_pillarchase_aooni_Infestation_cd", 0, 100, 0)
            panel:NumSlider("Stamina Drain Multiplier", "Nickpills_pillarchase_aooni_Infestation_staminadrain_multiplyer", 0, 100, 0)

            panel:Help("")
            panel:Help("------------ Brute Strength ------------")
            panel:CheckBox("Should Apply", "Nickpills_pillarchase_aooni_BruteStrength_should")
            panel:CheckBox("Can Smash", "Nickpills_pillarchase_aooni_BruteStrength_smash_should")
            panel:CheckBox("Can Dig", "Nickpills_pillarchase_aooni_BruteStrength_dig_should")
            panel:NumSlider("Smash Cooldown", "Nickpills_pillarchase_aooni_BruteStrength_smash_cd", 0, 100, 0)
            panel:NumSlider("Dig Cooldown", "Nickpills_pillarchase_aooni_BruteStrength_dig_cd", 0, 100, 0)


            panel:Help("")
            panel:Help("------------ Health ------------")
            panel:NumSlider("Health", "Nickpills_pillarchase_aooni_health_aooni", 0, 900, 1)



            panel:Help("")
            panel:Help("------------ MINI ONI SETTINGS ------------")


            panel:Help("")
            panel:Help("------------ Base speed Stats ------------")

            CreateStatColumns("Normal", {
                {"Walk Speed", "Nickpills_pillarchase_minioni_walk_normal", 0, 1000},
                {"Run Speed", "Nickpills_pillarchase_minioni_run_normal", 0, 1000},
                {"Crawl Speed", "Nickpills_pillarchase_minioni_crawl_normal", 0, 1000},
                {"Jump Power", "Nickpills_pillarchase_minioni_jumppower_normal", 0, 1000}
            })

            CreateStatColumns("Shape Shift", {
                {"Walk Speed", "Nickpills_pillarchase_minioni_walk_shapeshift", 0, 1000},
                {"Run Speed", "Nickpills_pillarchase_minioni_run_shapeshift", 0, 1000},
                {"Crawl Speed", "Nickpills_pillarchase_minioni_crawl_shapeshift", 0, 1000},
                {"Jump Power", "Nickpills_pillarchase_minioni_jumppower_shapeshift", 0, 1000}
            })


            panel:Help("")
            panel:Help("------------ Damage Stats ------------")

            CreateStatColumns("Base Damage", {
                {"M1 Damage", "Nickpills_pillarchase_minioni_m1_damage", 0, 100}
            })

            panel:Help("")
            panel:Help("------------ Oni Vision ------------")
            panel:CheckBox("Should Apply", "Nickpills_pillarchase_minioni_OniVision_should")
            panel:NumSlider("Cooldown", "Nickpills_pillarchase_minioni_OniVision_cd", 0, 20, 0)
            panel:NumSlider("Stamina Drain Multiplier", "Nickpills_pillarchase_minioni_OniVision_staminadrain_multiplyer", 0, 100, 0)
            panel:NumSlider("Stamina Increase Multiplier", "Nickpills_pillarchase_minioni_OniVision_staminaincrease_multiplyer", 0, 100, 0)



            panel:Help("")
            panel:Help("------------ Shape Shift ------------")
            panel:CheckBox("Should Apply", "Nickpills_pillarchase_minioni_ShapeShift_should")
            panel:NumSlider("Cooldown", "Nickpills_pillarchase_minioni_ShapeShif_cd", 0, 20, 0)


            panel:Help("")
            panel:Help("------------ Health ------------")
            panel:NumSlider("Health", "Nickpills_pillarchase_minioni_health_minioni", 0, 900, 1)



        end)       
    end)
end