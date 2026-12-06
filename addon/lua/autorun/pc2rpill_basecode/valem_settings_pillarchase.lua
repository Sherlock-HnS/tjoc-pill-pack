
AddCSLuaFile()

if SERVER then
    local function CreateAConvVarConstant(VarName, DefaultSetting, Text,min,max)
        CreateConVar(VarName, DefaultSetting, FCVAR_ARCHIVE, Text, min, max)     
    end
    CreateAConvVarConstant("Nickpills_pillarchase_valem_health_valem", 900, "", 0, 1e9) 

    -- base stats
    CreateAConvVarConstant("Nickpills_pillarchase_valem_walk_normal", 40, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_valem_run_normal", 490, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_valem_crawl_normal", 40, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_valem_jumppower_normal", 0, "", 0, 1e9) 

    -- Demonic warp stats
    CreateAConvVarConstant("Nickpills_pillarchase_valem_walk_demonicwarp", 800, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_valem_run_demonicwarp", 800, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_valem_crawl_demonicwarp", 800, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_valem_jumppower_demonicwarp", 0, "", 0, 1e9) 

    -- truth Bind stats
    CreateAConvVarConstant("Nickpills_pillarchase_valem_walk_truthbind", 170, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_valem_run_truthbind", 170, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_valem_crawl_truthbind", 170, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_valem_jumppower_truthbind", 0, "", 0, 1e9) 

    -- Impatient Mode stats
    CreateAConvVarConstant("Nickpills_pillarchase_valem_walk_Impatient", 300, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_valem_run_Impatient", 585, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_valem_crawl_Impatient", 300, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_valem_jumppower_Impatient", 0, "", 0, 1e9) 

    -- Damage stats
    CreateAConvVarConstant("Nickpills_pillarchase_valem_m1damage_normal", 30, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_valem_m1damage_inpatient", 20, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_valem_executiondamage", 75, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_valem_trickeryteleport_damage", 5, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_valem_trickeryrange_damage", 5, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_valem_warpexplode_damage", 5, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_valem_warprange_damage", 5, "", 0, 1e9) 

    --Speed boost
    CreateAConvVarConstant("Nickpills_pillarchase_valem_speedboost_canuse", 1, "", 0, 1) 
    CreateAConvVarConstant("Nickpills_pillarchase_valem_speedboost_duration", 5, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_valem_speedboost_multiplyer", 1.3, "", 0, 1e9) 


    CreateAConvVarConstant("Nickpills_pillarchase_valem_youresafe_damagemultiplyer", 1.3, "", 0, 1e9) 

    --Demonic Warp
    CreateAConvVarConstant("Nickpills_pillarchase_valem_DemonicWarp_canuse", 1, "", 0, 1) 
    CreateAConvVarConstant("Nickpills_pillarchase_valem_DemonicWarp_canexplode", 1, "", 0, 1) 
    CreateAConvVarConstant("Nickpills_pillarchase_valem_DemonicWarp_cd", 10, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_valem_DemonicWarp_staminadrain_multiplyer", 1, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_valem_DemonicWarp_lifetime", 15, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_valem_DemonicWarp_demonicblindness_duration", 8, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_valem_DemonicWarp_detect_rangemultiplyer", 1, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_valem_DemonicWarp_teleportdetect_rangemultiplyer", 1, "", 0, 1e9)  


    --Trickery
    CreateAConvVarConstant("Nickpills_pillarchase_valem_Trickery_canuse", 1, "", 0, 1) 
    CreateAConvVarConstant("Nickpills_pillarchase_valem_Trickery_canteleport", 1, "", 0, 1) 
    CreateAConvVarConstant("Nickpills_pillarchase_valem_Trickery_cd", 8, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_valem_Trickery_detection_rangemultiplyer", 1, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_valem_Trickery_yoursafe_duration", 13, "", 0, 1e9) 


    --Trust Bind
    CreateAConvVarConstant("Nickpills_pillarchase_valem_TrustBind_canuse", 1, "", 0, 1) 
    CreateAConvVarConstant("Nickpills_pillarchase_valem_TrustBind_cd", 12, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_valem_TrustBind_stamina_drainmultiplyer", 1, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_valem_TrustBind_impatience_gainmultiplyer", 1, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_valem_TrustBind_impatience_drainmultiplyer", 1, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_valem_TrustBind_impatience_dduring_drainmultiplyer", 1, "", 0, 1e9) 


    --Execution
    CreateAConvVarConstant("Nickpills_pillarchase_valem_Execution_canuse", 1, "", 0, 1) 
    CreateAConvVarConstant("Nickpills_pillarchase_valem_Execution_duration", 1.4, "", 0, 1e9) 

--[[
Demonic Warp - 10
Trickery - 8 (spawning)
Truth Bind - 12
Execution - 0
]]
else
    CreateClientConVar("Nickpills_pillarchase_valem_keybind_DemonicWarp", KEY_R, true, true, "")
    CreateClientConVar("Nickpills_pillarchase_valem_keybind_Trickery", 108, true, true, "")
    CreateClientConVar("Nickpills_pillarchase_valem_keybind_TruthBind", KEY_F, true, true, "")
    CreateClientConVar("Nickpills_pillarchase_valem_keybind_execution", 108, true, true, "")
    CreateClientConVar("Nickpills_pillarchase_valem_keybind_interact", KEY_F, true, true, "")

    hook.Add("PopulateToolMenu", "pillarchaserecode_pill_basepills_populate_valem", function()   
        spawnmenu.AddToolMenuOption("Pill Base Settings", "Pillar Chase", "Nick_pills_pcr_valem", "valem", "", "", function(panel)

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
                {"Demonic Warp", "Nickpills_pillarchase_valem_keybind_DemonicWarp"},
                {"Strickery", "Nickpills_pillarchase_valem_keybind_Trickery"},
                {"Truth Bind", "Nickpills_pillarchase_valem_keybind_TruthBind"},
                {"Execution", "Nickpills_pillarchase_valem_keybind_execution"},
                {"Interact", "Nickpills_pillarchase_valem_keybind_interact"},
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
                name = "Nick_pcr_suitmations_presets",

                listofdefualtconvars = {
                    "Nickpills_pillarchase_valem_health_valem",

                    "Nickpills_pillarchase_valem_walk_normal",
                    "Nickpills_pillarchase_valem_run_normal",
                    "Nickpills_pillarchase_valem_crawl_normal",
                    "Nickpills_pillarchase_valem_jumppower_normal",

                    "Nickpills_pillarchase_valem_walk_demonicwarp",
                    "Nickpills_pillarchase_valem_run_demonicwarp",
                    "Nickpills_pillarchase_valem_crawl_demonicwarp",
                    "Nickpills_pillarchase_valem_jumppower_demonicwarp",

                    "Nickpills_pillarchase_valem_walk_truthbind",
                    "Nickpills_pillarchase_valem_run_truthbind",
                    "Nickpills_pillarchase_valem_crawl_truthbind",
                    "Nickpills_pillarchase_valem_jumppower_truthbind",

                    "Nickpills_pillarchase_valem_walk_Impatient",
                    "Nickpills_pillarchase_valem_run_Impatient",
                    "Nickpills_pillarchase_valem_crawl_Impatient",
                    "Nickpills_pillarchase_valem_jumppower_Impatient",

                    "Nickpills_pillarchase_valem_m1damage_normal",
                    "Nickpills_pillarchase_valem_m1damage_inpatient",
                    "Nickpills_pillarchase_valem_executiondamage",
                    "Nickpills_pillarchase_valem_trickeryteleport_damage",
                    "Nickpills_pillarchase_valem_trickeryrange_damage",
                    "Nickpills_pillarchase_valem_warpexplode_damage",
                    "Nickpills_pillarchase_valem_warprange_damage",

                    "Nickpills_pillarchase_valem_speedboost_canuse",
                    "Nickpills_pillarchase_valem_speedboost_duration",
                    "Nickpills_pillarchase_valem_speedboost_multiplyer",

                    "Nickpills_pillarchase_valem_youresafe_damagemultiplyer",

                    "Nickpills_pillarchase_valem_DemonicWarp_canuse",
                    "Nickpills_pillarchase_valem_DemonicWarp_canexplode",
                    "Nickpills_pillarchase_valem_DemonicWarp_cd",
                    "Nickpills_pillarchase_valem_DemonicWarp_staminadrain_multiplyer",
                    "Nickpills_pillarchase_valem_DemonicWarp_lifetime",
                    "Nickpills_pillarchase_valem_DemonicWarp_demonicblindness_duration",
                    "Nickpills_pillarchase_valem_DemonicWarp_detect_rangemultiplyer",
                    "Nickpills_pillarchase_valem_DemonicWarp_teleportdetect_rangemultiplyer",
                    "Nickpills_pillarchase_valem_DemonicWarp_explode_rangemultiplyer",

                    "Nickpills_pillarchase_valem_Trickery_canuse",
                    "Nickpills_pillarchase_valem_Trickery_canteleport",
                    "Nickpills_pillarchase_valem_Trickery_cd",
                    "Nickpills_pillarchase_valem_Trickery_detection_rangemultiplyer",
                    "Nickpills_pillarchase_valem_Trickery_yoursafe_duration",

                    "Nickpills_pillarchase_valem_TrustBind_canuse",
                    "Nickpills_pillarchase_valem_TrustBind_cd",
                    "Nickpills_pillarchase_valem_TrustBind_stamina_drainmultiplyer",
                    "Nickpills_pillarchase_valem_TrustBind_impatience_gainmultiplyer",
                    "Nickpills_pillarchase_valem_TrustBind_impatience_drainmultiplyer",
                    "Nickpills_pillarchase_valem_TrustBind_impatience_dduring_drainmultiplyer",

                    "Nickpills_pillarchase_valem_Execution_canuse",
                    "Nickpills_pillarchase_valem_Execution_duration",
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
                {"Walk Speed", "Nickpills_pillarchase_valem_walk_normal", 0, 1000},
                {"Run Speed", "Nickpills_pillarchase_valem_run_normal", 0, 1000},
                {"Crawl Speed", "Nickpills_pillarchase_valem_crawl_normal", 0, 1000},
                {"Jump Power", "Nickpills_pillarchase_valem_crawl_normal", 0, 1000}
            })

            CreateStatColumns("Demonic Warp", {
                {"Walk Speed", "Nickpills_pillarchase_valem_walk_demonicwarp", 0, 1000},
                {"Run Speed", "Nickpills_pillarchase_valem_run_demonicwarp", 0, 1000},
                {"Crawl Speed", "Nickpills_pillarchase_valem_crawl_demonicwarp", 0, 1000},
                {"Jump Power", "Nickpills_pillarchase_valem_jumppower_demonicwarp", 0, 1000}
            })

            CreateStatColumns("Truth Bind", {
                {"Walk Speed", "Nickpills_pillarchase_valem_walk_truthbind", 0, 1000},
                {"Run Speed", "Nickpills_pillarchase_valem_run_truthbind", 0, 1000},
                {"Crawl Speed", "Nickpills_pillarchase_valem_crawl_truthbind", 0, 1000},
                {"Jump Power", "Nickpills_pillarchase_valem_jumppower_truthbind", 0, 1000}
            })

            CreateStatColumns("Impatience Mode", {
                {"Walk Speed", "Nickpills_pillarchase_valem_walk_Impatient", 0, 1000},
                {"Run Speed", "Nickpills_pillarchase_valem_run_Impatient", 0, 1000},
                {"Crawl Speed", "Nickpills_pillarchase_valem_crawl_Impatient", 0, 1000},
                {"Jump Power", "Nickpills_pillarchase_valem_jumppower_Impatient", 0, 1000}
            })


            panel:Help("")
            panel:Help("------------ Damage Stats ------------")

            CreateStatColumns("Base Damage", {
                {"m1", "Nickpills_pillarchase_valem_m1damage_normal", 0, 100},
                {"Impatience m1", "Nickpills_pillarchase_valem_m1damage_inpatient", 0, 100},
            })

            CreateStatColumns("Execytion Damage", {
                {"contact", "Nickpills_pillarchase_valem_executiondamage", 0, 100},
            })

            CreateStatColumns("Trickery Damage", {
                {"Teleport", "Nickpills_pillarchase_valem_trickeryteleport_damage", 0, 100},
                {"Range", "Nickpills_pillarchase_valem_trickeryrange_damage", 0, 100},
            })

            CreateStatColumns("Demonic Warp Damage", {
                {"Explode", "Nickpills_pillarchase_valem_warpexplode_damage", 0, 100},
                {"Range", "Nickpills_pillarchase_valem_warprange_damage", 0, 100},
            })

            panel:Help("")
            panel:Help("------------ Speed Boost ------------")
            panel:CheckBox("Should Boost", "Nickpills_pillarchase_valem_speedboost_canuse")
            panel:NumSlider("Duration", "Nickpills_pillarchase_valem_speedboost_duration", 0, 10, 0)
            panel:NumSlider("Multiplyer", "Nickpills_pillarchase_valem_speedboost_multiplyer", 0, 10, 0)

            panel:Help("------------ You're Safe Status ------------")
            panel:NumSlider("Damag Multiplier", "Nickpills_pillarchase_valem_youresafe_damagemultiplyer", 0, 10, 0)

            panel:Help("")
            panel:Help("------------ Demonic Warp ------------")
            panel:CheckBox("Can Use", "Nickpills_pillarchase_valem_DemonicWarp_canuse")
            panel:CheckBox("Can Explode", "Nickpills_pillarchase_valem_DemonicWarp_canexplode")
            panel:NumSlider("Cooldown", "Nickpills_pillarchase_valem_DemonicWarp_cd", 0, 100, 0)
            panel:NumSlider("Stamina Drain Multiplier", "Nickpills_pillarchase_valem_DemonicWarp_staminadrain_multiplyer", 0, 10, 2)
            panel:NumSlider("Lifetime", "Nickpills_pillarchase_valem_DemonicWarp_lifetime", 0, 100, 0)
            panel:NumSlider("Demonic Blindness Duration", "Nickpills_pillarchase_valem_DemonicWarp_demonicblindness_duration", 0, 100, 0)
            panel:NumSlider("Detection Range Multiplier", "Nickpills_pillarchase_valem_DemonicWarp_detect_rangemultiplyer", 0, 10, 2)
            panel:NumSlider("Teleport Detection Range Multiplier", "Nickpills_pillarchase_valem_DemonicWarp_teleportdetect_rangemultiplyer", 0, 10, 2)
            panel:NumSlider("Explosion Range Multiplier", "Nickpills_pillarchase_valem_DemonicWarp_explode_rangemultiplyer", 0, 10, 2)

            panel:Help("")
            panel:Help("------------ Trickery ------------")
            panel:CheckBox("Can Use", "Nickpills_pillarchase_valem_Trickery_canuse")
            panel:CheckBox("Can Teleport", "Nickpills_pillarchase_valem_Trickery_canteleport")
            panel:NumSlider("Cooldown", "Nickpills_pillarchase_valem_Trickery_cd", 0, 100, 0)
            panel:NumSlider("Stamina Drain Multiplier", "Nickpills_pillarchase_valem_Trickery_staminadrain_multiplyer", 0, 10, 2)
            panel:NumSlider("Detection Range Multiplier", "Nickpills_pillarchase_valem_Trickery_detection_rangemultiplyer", 0, 10, 2)
            panel:NumSlider("Your Safe Duration", "Nickpills_pillarchase_valem_Trickery_yoursafe_duration", 0, 100, 0)

            panel:Help("")
            panel:Help("------------ Trust Bind ------------")
            panel:CheckBox("Can Use", "Nickpills_pillarchase_valem_TrustBind_canuse")
            panel:NumSlider("Cooldown", "Nickpills_pillarchase_valem_TrustBind_cd", 0, 100, 0)
            panel:NumSlider("Stamina Drain Multiplier", "Nickpills_pillarchase_valem_TrustBind_stamina_drainmultiplyer", 0, 10, 2)
            panel:NumSlider("Impatience Gain Multiplier", "Nickpills_pillarchase_valem_TrustBind_impatience_gainmultiplyer", 0, 10, 2)
            panel:NumSlider("Impatience Drain Multiplier", "Nickpills_pillarchase_valem_TrustBind_impatience_drainmultiplyer", 0, 10, 2)
            panel:NumSlider("Impatience During Drain Multiplier", "Nickpills_pillarchase_valem_TrustBind_impatience_dduring_drainmultiplyer", 0, 10, 2)

            panel:Help("")
            panel:Help("------------ Execution ------------")
            panel:CheckBox("Can Use", "Nickpills_pillarchase_valem_Execution_canuse")
            panel:NumSlider("Duration", "Nickpills_pillarchase_valem_Execution_duration", 0, 100, 0)

            panel:Help("")
            panel:Help("------------ Health ------------")
            panel:NumSlider("Health", "Nickpills_pillarchase_valem_health_valem", 0, 900, 1)
        end)       
    end)
end


