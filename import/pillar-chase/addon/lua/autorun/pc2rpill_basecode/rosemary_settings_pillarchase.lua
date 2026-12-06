AddCSLuaFile()

if SERVER then
    local function CreateAConvVarConstant(VarName, DefaultSetting, Text,min,max)
        CreateConVar(VarName, DefaultSetting, FCVAR_ARCHIVE, Text, min, max)     
    end
    CreateAConvVarConstant("Nickpills_pillarchase_rosemary_health_rosemary", 900, "", 0, 1e9) 

    -- base stats
    CreateAConvVarConstant("Nickpills_pillarchase_rosemary_walk_normal", 40, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_rosemary_run_normal", 490, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_rosemaryy_crawl_normal", 40, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_rosemary_jumppower_normal", 0, "", 0, 1e9) 

    CreateAConvVarConstant("Nickpills_pillarchase_rosemaryy_outofbodyspeed", 75, "", 0, 1e9) 

    -- m1 damage
    CreateAConvVarConstant("Nickpills_pillarchase_rosemaryy_m1damage", 20, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_rosemaryy_screechdamage", 5, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_rosemaryy_wiltinghdamage", 12, "", 0, 1e9) 

    -- speed boost
    CreateAConvVarConstant("Nickpills_pillarchase_rosemaryy_shouldspeedboost", 1, "", 0, 1) 
    CreateAConvVarConstant("Nickpills_pillarchase_rosemaryy_speedboostduration", 5, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_rosemaryy_speedboostmultiplyer", 1.25, "", 0, 1e9) 

    -- speed boost
    CreateAConvVarConstant("Nickpills_pillarchase_rosemaryy_shouldsoulshiver", 1, "", 0, 1) 
    CreateAConvVarConstant("Nickpills_pillarchase_rosemaryy_soulshiverduration", 13, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_rosemaryy_soulshiver_damage_multiplyer", 1.3, "", 0, 1e9) 

    -- outofbody
    CreateAConvVarConstant("Nickpills_pillarchase_rosemaryy_shouldSoulTraversal", 1, "", 0, 1) 
    CreateAConvVarConstant("Nickpills_pillarchase_rosemaryy_SoulTraversal_cd", 8, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_rosemaryy_SoulTraversal_staminadrain_multiplyer", 1, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_rosemaryy_speedboost_shouldgrantspeedboost", 1, "", 0, 1) 

    -- DemonicEssence
    CreateAConvVarConstant("Nickpills_pillarchase_rosemaryy_shouldDemonicEssence", 1, "", 0, 1) 
    CreateAConvVarConstant("Nickpills_pillarchase_rosemaryy_DemonicEssence_cd", 28, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_rosemaryy_DemonicEssence_staminadrain_multiplyer", 1, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_rosemaryy_DemonicEssence_range_multiplyer", 1, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_rosemaryy_DemonicEssence_shouldgrantspeedboost", 1, "", 0, 1) 

    -- DemonicShriek
    CreateAConvVarConstant("Nickpills_pillarchase_rosemaryy_shouldDemonicShriek", 1, "", 0, 1) 
    CreateAConvVarConstant("Nickpills_pillarchase_rosemaryy_DemonicShriek_cd", 12, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_rosemaryy_DemonicShriek_staminadrain_multiplyer", 1, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_rosemaryy_DemonicShriek_shouldgrantspeedboost", 1, "", 0, 1) 
    CreateAConvVarConstant("Nickpills_pillarchase_rosemaryy_DemonicShriek_shockwave_decay_multiplyer", 1, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_rosemaryy_DemonicShriek_shockwave_sizeincrease_multiplyer", 1, "", 0, 1e9) 


else
    CreateClientConVar("Nickpills_pillarchase_rosemary_keybind_DemonicEssence", KEY_R, true, true, "")
    CreateClientConVar("Nickpills_pillarchase_rosemary_keybind_DemonicShriek", 108, true, true, "")
    CreateClientConVar("Nickpills_pillarchase_rosemary_keybind_SoulTraversal", KEY_F, true, true, "")

    hook.Add("PopulateToolMenu", "pillarchaserecode_pill_basepills_populate_rosemary", function()   
        spawnmenu.AddToolMenuOption("Pill Base Settings", "Pillar Chase", "Nick_pills_pcr_rosemary", "Rosemary", "", "", function(panel)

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
                {"Demonic Essence", "Nickpills_pillarchase_rosemary_keybind_DemonicEssence"},
                {"Demonic Shriek", "Nickpills_pillarchase_rosemary_keybind_DemonicShriek"},
                {"Soul Traversal", "Nickpills_pillarchase_rosemary_keybind_SoulTraversal"},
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
                    "Nickpills_pillarchase_rosemary_health_rosemary",
                    "Nickpills_pillarchase_rosemary_walk_normal",
                    "Nickpills_pillarchase_rosemary_run_normal",
                    "Nickpills_pillarchase_rosemaryy_crawl_normal",
                    "Nickpills_pillarchase_rosemary_jumppower_normal",
                    "Nickpills_pillarchase_rosemaryy_outofbodyspeed",
                    "Nickpills_pillarchase_rosemaryy_m1damage",
                    "Nickpills_pillarchase_rosemaryy_screechdamage",
                    "Nickpills_pillarchase_rosemaryy_wiltinghdamage",
                    "Nickpills_pillarchase_rosemaryy_shouldspeedboost",
                    "Nickpills_pillarchase_rosemaryy_speedboostduration",
                    "Nickpills_pillarchase_rosemaryy_speedboostmultiplyer",
                    "Nickpills_pillarchase_rosemaryy_shouldsoulshiver",
                    "Nickpills_pillarchase_rosemaryy_soulshiverduration",
                    "Nickpills_pillarchase_rosemaryy_soulshiver_damage_multiplyer",
                    "Nickpills_pillarchase_rosemaryy_shouldSoulTraversal",
                    "Nickpills_pillarchase_rosemaryy_SoulTraversal_cd",
                    "Nickpills_pillarchase_rosemaryy_SoulTraversal_staminadrain_multiplyer",
                    "Nickpills_pillarchase_rosemaryy_speedboost_shouldgrantspeedboost",
                    "Nickpills_pillarchase_rosemaryy_shouldDemonicEssence",
                    "Nickpills_pillarchase_rosemaryy_DemonicEssence_cd",
                    "Nickpills_pillarchase_rosemaryy_DemonicEssence_staminadrain_multiplyer",
                    "Nickpills_pillarchase_rosemaryy_DemonicEssence_range_multiplyer",
                    "Nickpills_pillarchase_rosemaryy_DemonicEssence_shouldgrantspeedboost",
                    "Nickpills_pillarchase_rosemaryy_shouldDemonicShriek",
                    "Nickpills_pillarchase_rosemaryy_DemonicShriek_cd",
                    "Nickpills_pillarchase_rosemaryy_DemonicShriek_staminadrain_multiplyer",
                    "Nickpills_pillarchase_rosemaryy_DemonicShriek_shouldgrantspeedboost",
                    "Nickpills_pillarchase_rosemaryy_DemonicShriek_shockwave_decay_multiplyer",
                    "Nickpills_pillarchase_rosemaryy_DemonicShriek_shockwave_sizeincrease_multiplyer",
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
                {"Walk Speed", "Nickpills_pillarchase_rosemary_walk_normal", 0, 1000},
                {"Run Speed", "Nickpills_pillarchase_rosemary_run_normal", 0, 1000},
                {"Crawl Speed", "Nickpills_pillarchase_rosemaryy_crawl_normal", 0, 1000},
                {"Jump Power", "Nickpills_pillarchase_rosemaryy_crawl_normal", 0, 1000}
            })

            panel:Help("------------ Soul Traversal ------------")
            panel:NumSlider("Speed", "Nickpills_pillarchase_rosemaryy_outofbodyspeed", 0, 100, 0)
            

            panel:Help("")
            panel:Help("------------ Damage Stats ------------")

            CreateStatColumns("m1", {
                {"Damage", "Nickpills_pillarchase_rosemaryy_m1damage", 0, 100},
            })

            CreateStatColumns("Screech", {
                {"Damage", "Nickpills_pillarchase_rosemaryy_screechdamage", 0, 100},
            })

            CreateStatColumns("Wilting Damage", {
                {"Damage", "Nickpills_pillarchase_rosemaryy_wiltinghdamage", 0, 100},
            })

            panel:Help("")
            panel:Help("------------ Speed Boost ------------")
            panel:CheckBox("Should Speed Boost", "Nickpills_pillarchase_rosemaryy_shouldspeedboost")
            panel:NumSlider("Duration", "Nickpills_pillarchase_rosemaryy_speedboostduration", 0, 100, 0)
            panel:NumSlider("Speed Multiplier", "Nickpills_pillarchase_rosemaryy_speedboostmultiplyer", 0, 10, 2)

            panel:Help("")
            panel:Help("------------ Soul Shiver ------------")
            panel:CheckBox("Should Soul Shiver", "Nickpills_pillarchase_rosemaryy_shouldsoulshiver")
            panel:NumSlider("Duration", "Nickpills_pillarchase_rosemaryy_soulshiverduration", 0, 100, 0)
            panel:NumSlider("Damage Multiplier", "Nickpills_pillarchase_rosemaryy_soulshiver_damage_multiplyer", 0, 10, 2)

            panel:Help("")
            panel:Help("------------ Soul Traversal ------------")
            panel:CheckBox("Can Use", "Nickpills_pillarchase_rosemaryy_shouldSoulTraversal")
            panel:NumSlider("Cooldown", "Nickpills_pillarchase_rosemaryy_SoulTraversal_cd", 0, 100, 0)
            panel:NumSlider("Stamina Drain Multiplier", "Nickpills_pillarchase_rosemaryy_SoulTraversal_staminadrain_multiplyer", 0, 10, 2)
            panel:CheckBox("Should Grant Speed Boost", "Nickpills_pillarchase_rosemaryy_speedboost_shouldgrantspeedboost")

            panel:Help("")
            panel:Help("------------ Demonic Essence ------------")
            panel:CheckBox("Can Use", "Nickpills_pillarchase_rosemaryy_shouldDemonicEssence")
            panel:NumSlider("Cooldown", "Nickpills_pillarchase_rosemaryy_DemonicEssence_cd", 0, 100, 0)
            panel:NumSlider("Stamina Drain Multiplier", "Nickpills_pillarchase_rosemaryy_DemonicEssence_staminadrain_multiplyer", 0, 10, 2)
            panel:NumSlider("Range Multiplier", "Nickpills_pillarchase_rosemaryy_DemonicEssence_range_multiplyer", 0, 10, 2)
            panel:CheckBox("Should Grant Speed Boost", "Nickpills_pillarchase_rosemaryy_DemonicEssence_shouldgrantspeedboost")

            panel:Help("")
            panel:Help("------------ Demonic Shriek ------------")
            panel:CheckBox("Can Use", "Nickpills_pillarchase_rosemaryy_shouldDemonicShriek")
            panel:NumSlider("Cooldown", "Nickpills_pillarchase_rosemaryy_DemonicShriek_cd", 0, 100, 0)
            panel:NumSlider("Stamina Drain Multiplier", "Nickpills_pillarchase_rosemaryy_DemonicShriek_staminadrain_multiplyer", 0, 10, 2)
            panel:CheckBox("Should Grant Speed Boost", "Nickpills_pillarchase_rosemaryy_DemonicShriek_shouldgrantspeedboost")
            panel:NumSlider("Shockwave Decay Multiplier", "Nickpills_pillarchase_rosemaryy_DemonicShriek_shockwave_decay_multiplyer", 0, 10, 2)
            panel:NumSlider("Shockwave Size Increase Multiplier", "Nickpills_pillarchase_rosemaryy_DemonicShriek_shockwave_sizeincrease_multiplyer", 0, 10, 2)
        end)       
    end)
end


