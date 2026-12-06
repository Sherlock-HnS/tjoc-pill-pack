AddCSLuaFile()

if SERVER then
    local function CreateAConvVarConstant(VarName, DefaultSetting, Text,min,max)
        CreateConVar(VarName, DefaultSetting, FCVAR_ARCHIVE, Text, min, max)     
    end
    CreateAConvVarConstant("Nickpills_pillarchase_suitmations_health_suitmations", 900, "", 0, 1e9) 

    -- base stats
    CreateAConvVarConstant("Nickpills_pillarchase_suitmations_walk_normal", 40, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_suitmations_run_normal", 470, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_suitmationsy_crawl_normal", 40, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_suitmations_jumppower_normal", 0, "", 0, 1e9) 

    -- Persecution stats
    CreateAConvVarConstant("Nickpills_pillarchase_suitmations_walk_Persecution", 700, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_suitmations_run_Persecution", 700, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_suitmationsy_crawl_Persecution", 700, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_suitmations_jumppower_Persecution", 0, "", 0, 1e9) 

    -- Base Damage
    CreateAConvVarConstant("Nickpills_pillarchase_suitmations_Damage_m1_normal", 80, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_suitmations_Damage_Persecution_melee", 3, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_suitmations_Damage_DeitysSlumber_burst", 110, "", 0, 1e9) 

    --Persecution
    CreateAConvVarConstant("Nickpills_pillarchase_suitmations_Persecution_canuse", 1, "", 0, 1) 
    CreateAConvVarConstant("Nickpills_pillarchase_suitmations_Persecution_canradiationdrain", 1, "", 0, 1) 
    CreateAConvVarConstant("Nickpills_pillarchase_suitmations_Persecution_cd", 6, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_suitmations_Persecution_staminadrain_multiplyer", 1, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_suitmations_Persecution_radiationdrain_multiplyer", 1, "", 0, 1e9) 

    --Persecution Radiation
    CreateAConvVarConstant("Nickpills_pillarchase_suitmations_Persecution_radiation_apply", 1, "", 0, 1)
    CreateAConvVarConstant("Nickpills_pillarchase_suitmations_Persecution_radiation_duration", 10, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_suitmations_Persecution_radiation_damagepertick", 1, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_suitmations_Persecution_radiation_tickspeed", 1, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_suitmations_Persecution_radiation_basedamage", 3, "", 0, 1e9) 

    --DivineFlare
    CreateAConvVarConstant("Nickpills_pillarchase_suitmations_DivineFlare_canuse", 1, "", 0, 1) 
    CreateAConvVarConstant("Nickpills_pillarchase_suitmations_DivineFlare_cd", 2, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_suitmations_DivineFlare_radiationdrain_multiplyer", 1, "", 0, 1e9) 

    --Divine Flare Radiation
    CreateAConvVarConstant("Nickpills_pillarchase_suitmations_DivineFlare_radiation_apply", 1, "", 0, 1)
    CreateAConvVarConstant("Nickpills_pillarchase_suitmations_DivineFlare_radiation_duration", 10, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_suitmations_DivineFlare_radiation_damagepertick", 1, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_suitmations_DivineFlare_radiation_tickspeed", 1, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_suitmations_DivineFlare_radiation_basedamage", 4, "", 0, 1e9) 

    --Deity's Slumber
    CreateAConvVarConstant("Nickpills_pillarchase_suitmations_DeitySlumber_canuse", 1, "", 0, 1) 
    CreateAConvVarConstant("Nickpills_pillarchase_suitmations_DeitySlumber_pulse_canuse", 1, "", 0, 1) 
    CreateAConvVarConstant("Nickpills_pillarchase_suitmations_DeitySlumber_cd", 2, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_suitmations_DeitySlumber_cancel_cd", 2, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_suitmations_DeitySlumber_pulse_cd", 6, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_suitmations_DeitySlumber_pulse_raiationcost", 100, "", 0, 100) 
    CreateAConvVarConstant("Nickpills_pillarchase_suitmations_DeitySlumber_regeneratemultiplyer", 1, "", 0, 1e9) 

    --RadiationMeter
    CreateAConvVarConstant("Nickpills_pillarchase_suitmations_radiationmetergain_multiplyer", 1, "", 0, 1e9) 

else
    CreateClientConVar("gentoipills_suitmationseffect", 1, true, true, "")
    
    CreateClientConVar("Nickpills_pillarchase_suitmations_keybind_Persecution", KEY_R, true, true, "")
    CreateClientConVar("Nickpills_pillarchase_suitmations_keybind_DivineFlare", 108, true, true, "")
    CreateClientConVar("Nickpills_pillarchase_suitmations_keybind_DeitysSlumber", KEY_F, true, true, "")

    hook.Add("PopulateToolMenu", "pillarchaserecode_pill_basepills_populate_suitmations", function()   
        spawnmenu.AddToolMenuOption("Pill Base Settings", "Pillar Chase", "Nick_pills_pcr_suitmations", "Suitmations", "", "", function(panel)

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
                {"Persecution", "Nickpills_pillarchase_suitmations_keybind_Persecution"},
                {"Divine Flare", "Nickpills_pillarchase_suitmations_keybind_DivineFlare"},
                {"Deity's Slumber", "Nickpills_pillarchase_suitmations_keybind_DeitysSlumber"},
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
                    "Nickpills_pillarchase_suitmations_health_suitmations",

                    -- base stats
                    "Nickpills_pillarchase_suitmations_walk_normal",
                    "Nickpills_pillarchase_suitmations_run_normal",
                    "Nickpills_pillarchase_suitmationsy_crawl_normal",
                    "Nickpills_pillarchase_suitmations_jumppower_normal",

                    -- Persecution stats
                    "Nickpills_pillarchase_suitmations_walk_Persecution",
                    "Nickpills_pillarchase_suitmations_run_Persecution",
                    "Nickpills_pillarchase_suitmationsy_crawl_Persecution",
                    "Nickpills_pillarchase_suitmations_jumppower_Persecution",

                    -- Base Damage
                    "Nickpills_pillarchase_suitmations_Damage_m1_normal",
                    "Nickpills_pillarchase_suitmations_Damage_Persecution_melee",
                    "Nickpills_pillarchase_suitmations_Damage_DeitysSlumber_burst",

                    -- Persecution
                    "Nickpills_pillarchase_suitmations_Persecution_canuse",
                    "Nickpills_pillarchase_suitmations_Persecution_canradiationdrain",
                    "Nickpills_pillarchase_suitmations_Persecution_cd",
                    "Nickpills_pillarchase_suitmations_Persecution_staminadrain_multiplyer",
                    "Nickpills_pillarchase_suitmations_Persecution_radiationdrain_multiplyer",

                    -- Persecution Radiation
                    "Nickpills_pillarchase_suitmations_Persecution_radiation_apply",
                    "Nickpills_pillarchase_suitmations_Persecution_radiation_duration",
                    "Nickpills_pillarchase_suitmations_Persecution_radiation_damagepertick",
                    "Nickpills_pillarchase_suitmations_Persecution_radiation_tickspeed",
                    "Nickpills_pillarchase_suitmations_Persecution_radiation_basedamage",

                    -- Divine Flare
                    "Nickpills_pillarchase_suitmations_DivineFlare_canuse",
                    "Nickpills_pillarchase_suitmations_DivineFlare_cd",
                    "Nickpills_pillarchase_suitmations_DivineFlare_radiationdrain_multiplyer",

                    -- Divine Flare Radiation
                    "Nickpills_pillarchase_suitmations_DivineFlare_radiation_apply",
                    "Nickpills_pillarchase_suitmations_DivineFlare_radiation_duration",
                    "Nickpills_pillarchase_suitmations_DivineFlare_radiation_damagepertick",
                    "Nickpills_pillarchase_suitmations_DivineFlare_radiation_tickspeed",
                    "Nickpills_pillarchase_suitmations_DivineFlare_radiation_basedamage",

                    -- Deity's Slumber
                    "Nickpills_pillarchase_suitmations_DeitySlumber_canuse",
                    "Nickpills_pillarchase_suitmations_DeitySlumber_pulse_canuse",
                    "Nickpills_pillarchase_suitmations_DeitySlumber_cd",
                    "Nickpills_pillarchase_suitmations_DeitySlumber_cancel_cd",
                    "Nickpills_pillarchase_suitmations_DeitySlumber_pulse_cd",
                    "Nickpills_pillarchase_suitmations_DeitySlumber_pulse_raiationcost",
                    "Nickpills_pillarchase_suitmations_DeitySlumber_regeneratemultiplyer",

                    -- Radiation Meter
                    "Nickpills_pillarchase_suitmations_radiationmetergain_multiplyer",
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
                {"Walk Speed", "Nickpills_pillarchase_suitmations_walk_normal", 0, 1000},
                {"Run Speed", "Nickpills_pillarchase_suitmations_run_normal", 0, 1000},
                {"Crawl Speed", "Nickpills_pillarchase_suitmations_crawl_normal", 0, 1000},
                {"Jump Power", "Nickpills_pillarchase_suitmations_jumppower_normal", 0, 1000}
            })
            CreateStatColumns("Persecution", {
                {"Walk Speed", "Nickpills_pillarchase_suitmations_walk_Persecution", 0, 1000},
                {"Run Speed", "Nickpills_pillarchase_suitmations_run_Persecution", 0, 1000},
                {"Crawl Speed", "Nickpills_pillarchase_suitmationsy_crawl_Persecution", 0, 1000},
                {"Jump Power", "Nickpills_pillarchase_suitmations_jumppower_Persecution", 0, 1000}
            })

            panel:Help("")
            panel:Help("------------ Base Damage ------------")

            CreateStatColumns("m1", {
                {"Damage", "Nickpills_pillarchase_suitmations_Damage_m1_normal", 0, 1000},
            })
            CreateStatColumns("Persecution", {
                {"Ram Damage", "Nickpills_pillarchase_suitmations_Damage_Persecution_melee", 0, 1000},
            })
            CreateStatColumns("Deity's Slumber", {
                {"Fire Damage", "Nickpills_pillarchase_suitmations_Damage_DeitysSlumber_burst", 0, 1000},
            })

            panel:Help("")
            panel:Help("------------ Persecution ------------")
            panel:CheckBox("Can Use", "Nickpills_pillarchase_suitmations_Persecution_canuse")
            panel:CheckBox("Can Radiation Drain", "Nickpills_pillarchase_suitmations_Persecution_canradiationdrain")
            panel:NumSlider("Cooldown", "Nickpills_pillarchase_suitmations_Persecution_cd", 0, 100, 0)
            panel:NumSlider("Stamina Drain Multiplier", "Nickpills_pillarchase_suitmations_Persecution_staminadrain_multiplyer", 0, 10, 2)
            panel:NumSlider("Radiation Drain Multiplier", "Nickpills_pillarchase_suitmations_Persecution_radiationdrain_multiplyer", 0, 10, 2)

            panel:Help("")
            panel:Help("------------ Persecution Radiation ------------")
            panel:CheckBox("Apply Radiation", "Nickpills_pillarchase_suitmations_Persecution_radiation_apply")
            panel:NumSlider("Duration", "Nickpills_pillarchase_suitmations_Persecution_radiation_duration", 0, 100, 0)
            panel:NumSlider("Damage Per Tick", "Nickpills_pillarchase_suitmations_Persecution_radiation_damagepertick", 0, 100, 0)
            panel:NumSlider("Tick Speed", "Nickpills_pillarchase_suitmations_Persecution_radiation_tickspeed", 0, 100, 2)
            panel:NumSlider("Base Burn Damage", "Nickpills_pillarchase_suitmations_Persecution_radiation_basedamage", 0, 100, 2)

            panel:Help("")
            panel:Help("------------ Divine Flare ------------")
            panel:CheckBox("Can Use", "Nickpills_pillarchase_suitmations_DivineFlare_canuse")
            panel:NumSlider("Cooldown", "Nickpills_pillarchase_suitmations_DivineFlare_cd", 0, 100, 0)
            panel:NumSlider("Radiation Drain Multiplier", "Nickpills_pillarchase_suitmations_DivineFlare_radiationdrain_multiplyer", 0, 10, 2)

            panel:Help("")
            panel:Help("------------ Divine Flare Radiation ------------")
            panel:CheckBox("Apply Radiation", "Nickpills_pillarchase_suitmations_DivineFlare_radiation_apply")
            panel:NumSlider("Duration", "Nickpills_pillarchase_suitmations_DivineFlare_radiation_duration", 0, 100, 0)
            panel:NumSlider("Damage Per Tick", "Nickpills_pillarchase_suitmations_DivineFlare_radiation_damagepertick", 0, 100, 0)
            panel:NumSlider("Tick Speed", "Nickpills_pillarchase_suitmations_DivineFlare_radiation_tickspeed", 0, 100, 2)
            panel:NumSlider("Base Burn Damage", "Nickpills_pillarchase_suitmations_DivineFlare_radiation_basedamage", 0, 100, 2)

            panel:Help("")
            panel:Help("------------ Deity's Slumber ------------")
            panel:CheckBox("Can Use", "Nickpills_pillarchase_suitmations_DeitySlumber_canuse")
            panel:CheckBox("Pulse Can Use", "Nickpills_pillarchase_suitmations_DeitySlumber_pulse_canuse")
            panel:NumSlider("Cooldown", "Nickpills_pillarchase_suitmations_DeitySlumber_cd", 0, 100, 0)
            panel:NumSlider("Cancel Cooldown", "Nickpills_pillarchase_suitmations_DeitySlumber_cancel_cd", 0, 100, 0)
            panel:NumSlider("Pulse Cooldown", "Nickpills_pillarchase_suitmations_DeitySlumber_pulse_cd", 0, 100, 0)
            panel:NumSlider("Pulse Radiation Cost", "Nickpills_pillarchase_suitmations_DeitySlumber_pulse_raiationcost", 0, 100, 0)
            panel:NumSlider("Regenerate Multiplier", "Nickpills_pillarchase_suitmations_DeitySlumber_regeneratemultiplyer", 0, 10, 2)

            panel:Help("")
            panel:Help("------------ Radiation Meter ------------")
            panel:NumSlider("Radiation Meter Gain Multiplier", "Nickpills_pillarchase_suitmations_radiationmetergain_multiplyer", 0, 10, 2)

            panel:Help("")
            panel:Help("------------ Health ------------")
            panel:NumSlider("Health", "Nickpills_pillarchase_suitmations_health_suitmations", 0, 900, 1)
        end)       
    end)
end


