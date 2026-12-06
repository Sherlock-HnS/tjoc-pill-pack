AddCSLuaFile()

if SERVER then
    local function CreateAConvVarConstant(VarName, DefaultSetting, Text,min,max)
        CreateConVar(VarName, DefaultSetting, FCVAR_ARCHIVE, Text, min, max)     
    end
    CreateAConvVarConstant("Nickpills_pillarchase_agatha_health_agatha", 900, "", 0, 1e9) 

    -- base stats
    CreateAConvVarConstant("Nickpills_pillarchase_agatha_walk_normal", 45, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_agatha_run_normal", 500, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_agatha_crawl_normal", 45, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_agatha_jumppower_normal", 0, "", 0, 1e9) 

    -- rage stats 
    CreateAConvVarConstant("Nickpills_pillarchase_agatha_walk_rage", 45, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_agatha_run_rage", 650, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_agatha_crawl_rage", 45, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_agatha_jumppower_rage", 0, "", 0, 1e9)

    -- Peekaboo stats
    CreateAConvVarConstant("Nickpills_pillarchase_agatha_walk_Peekaboo", 400, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_agatha_run_Peekaboo", 935, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_agatha_crawl_Peekaboo", 400, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_agatha_jumppower_Peekaboo", 0, "", 0, 1e9) 

    -- Tag your it stats
    CreateAConvVarConstant("Nickpills_pillarchase_agatha_walk_TagYourIt", 1000, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_agatha_run_TagYourIt", 1000, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_agatha_crawl_TagYourIt", 1000, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_agatha_jumppower_TagYourIt", 0, "", 0, 1e9) 

    -- Base Damage
    CreateAConvVarConstant("Nickpills_pillarchase_agatha_Damage_m1_normal", 20, "", 0, 1e9) 
    CreateAConvVarConstant("Nickpills_pillarchase_agatha_Damage_m1_rage", 15, "", 0, 1e9)
    CreateAConvVarConstant("Nickpills_pillarchase_agatha_Damage_tagyourit", 20, "", 0, 1e9)
    CreateAConvVarConstant("Nickpills_pillarchase_agatha_Damage_peekaboo", 0, "", 0, 1e9)
    CreateAConvVarConstant("Nickpills_pillarchase_agatha_Damage_telekinesis_pull", 1, "", 0, 1e9)
    CreateAConvVarConstant("Nickpills_pillarchase_agatha_Damage_telekinesis_push", 5, "", 0, 1e9)
    CreateAConvVarConstant("Nickpills_pillarchase_agatha_Damage_telekinesis_pushhitwall", 15, "", 0, 1e9)
    CreateAConvVarConstant("Nickpills_pillarchase_agatha_Damage_telekinesis_duration", 10, "", 0, 1e9)

    --telekinesis
    CreateAConvVarConstant("Nickpills_pillarchase_agatha_telekinesis_canmutallyapply", 1, "", 0, 1e9)
    CreateAConvVarConstant("Nickpills_pillarchase_agatha_telekinesis_canuse", 1, "", 0, 1e9)
    CreateAConvVarConstant("Nickpills_pillarchase_agatha_telekinesis_canpush", 1, "", 0, 1e9)
    CreateAConvVarConstant("Nickpills_pillarchase_agatha_telekinesis_canpull", 1, "", 0, 1e9)

    --Rage
    CreateAConvVarConstant("Nickpills_pillarchase_agatha_rage_canuse", 1, "", 0, 1e9)
    CreateAConvVarConstant("Nickpills_pillarchase_agatha_rage_required", 20, "", 0, 1e9)
    CreateAConvVarConstant("Nickpills_pillarchase_agatha_rage_max", 100, "", 0, 1e9)
    CreateAConvVarConstant("Nickpills_pillarchase_agatha_rage_m1Gain", 4, "", 0, 1e9)

    CreateAConvVarConstant("Nickpills_pillarchase_agatha_rage_cd", 20, "", 0, 1e9)

    CreateAConvVarConstant("Nickpills_pillarchase_agatha_rage_tagyouritmiss_gain", 20, "", 0, 1e9)
    CreateAConvVarConstant("Nickpills_pillarchase_agatha_rage_peekaboo_gain", 20, "", 0, 1e9)

    CreateAConvVarConstant("Nickpills_pillarchase_agatha_rage_drain_multiplyer", 1, "", 0, 1e9)
    CreateAConvVarConstant("Nickpills_pillarchase_agatha_rage_inusedrain_multiplyer", 1, "", 0, 1e9)
    CreateAConvVarConstant("Nickpills_pillarchase_agatha_rage_neargain_multiplyer", 1, "", 0, 1e9)

    --TagYourIt
    CreateAConvVarConstant("Nickpills_pillarchase_agatha_TagYourIt_canuse", 1, "", 0, 1e9)
    CreateAConvVarConstant("Nickpills_pillarchase_agatha_TagYourIt_cd", 12, "", 0, 1e9)
    CreateAConvVarConstant("Nickpills_pillarchase_agatha_TagYourIt_ShouldApplyTelekinesis", 1, "", 0, 1e9)
    CreateAConvVarConstant("Nickpills_pillarchase_agatha_TagYourIt_duration", 1.35, "", 0, 1e9)

    --PeekABoo
    CreateAConvVarConstant("Nickpills_pillarchase_agatha_PeekABoo_canuse", 1, "", 0, 1e9)
    CreateAConvVarConstant("Nickpills_pillarchase_agatha_PeekABoo_cd", 12, "", 0, 1e9)
    CreateAConvVarConstant("Nickpills_pillarchase_agatha_PeekABoo_ShouldApplyTelekinesis", 1, "", 0, 1e9)
    CreateAConvVarConstant("Nickpills_pillarchase_agatha_PeekABoo_duration", 3, "", 0, 1e9)

else
    CreateClientConVar("Nickpills_pillarchase_agatha_keybind_agatha_rage", KEY_F, true, true, "")
    CreateClientConVar("Nickpills_pillarchase_agatha_keybind_agatha_tagyourit", 108, true, true, "")
    CreateClientConVar("Nickpills_pillarchase_agatha_keybind_agatha_foundyou", KEY_R, true, true, "")
    CreateClientConVar("Nickpills_pillarchase_agatha_keybind_agatha_Telekinesis", KEY_F, true, true, "")

    hook.Add("PopulateToolMenu", "pillarchaserecode_pill_basepills_populate_agatha", function()   
        spawnmenu.AddToolMenuOption("Pill Base Settings", "Pillar Chase", "Nick_pills_pcr_agatha", "Agatha", "", "", function(panel)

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
                {"Rage", "Nickpills_pillarchase_agatha_keybind_agatha_rage"},
                {"Tag Your It", "Nickpills_pillarchase_agatha_keybind_agatha_tagyourit"},
                {"Found You", "Nickpills_pillarchase_agatha_keybind_agatha_foundyou"},
                {"Telekinesis", "Nickpills_pillarchase_agatha_keybind_agatha_Telekinesis"}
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
                name = "Nick_pcr_agatha_presets",

                listofdefualtconvars = {
                    "Nickpills_pillarchase_agatha_health_agatha",

                    -- base stats
                    "Nickpills_pillarchase_agatha_walk_normal",
                    "Nickpills_pillarchase_agatha_run_normal",
                    "Nickpills_pillarchase_agatha_crawl_normal",
                    "Nickpills_pillarchase_agatha_jumppower_normal",

                    -- rage stats
                    "Nickpills_pillarchase_agatha_walk_rage",
                    "Nickpills_pillarchase_agatha_run_rage",
                    "Nickpills_pillarchase_agatha_crawl_rage",
                    "Nickpills_pillarchase_agatha_jumppower_rage",

                    -- Peekaboo stats
                    "Nickpills_pillarchase_agatha_walk_Peekaboo",
                    "Nickpills_pillarchase_agatha_run_Peekaboo",
                    "Nickpills_pillarchase_agatha_crawl_Peekaboo",
                    "Nickpills_pillarchase_agatha_jumppower_Peekaboo",

                    -- Tag your it stats
                    "Nickpills_pillarchase_agatha_walk_TagYourIt",
                    "Nickpills_pillarchase_agatha_run_TagYourIt",
                    "Nickpills_pillarchase_agatha_crawl_TagYourIt",
                    "Nickpills_pillarchase_agatha_jumppower_TagYourIt",

                    -- Base Damage
                    "Nickpills_pillarchase_agatha_Damage_m1_normal",
                    "Nickpills_pillarchase_agatha_Damage_m1_rage",
                    "Nickpills_pillarchase_agatha_Damage_tagyourit",
                    "Nickpills_pillarchase_agatha_Damage_peekaboo",
                    "Nickpills_pillarchase_agatha_Damage_telekinesis_pull",
                    "Nickpills_pillarchase_agatha_Damage_telekinesis_push",
                    "Nickpills_pillarchase_agatha_Damage_telekinesis_pushhitwall",
                    "Nickpills_pillarchase_agatha_Damage_telekinesis_duration",

                    -- telekinesis
                    "Nickpills_pillarchase_agatha_telekinesis_canmutallyapply",
                    "Nickpills_pillarchase_agatha_telekinesis_canuse",
                    "Nickpills_pillarchase_agatha_telekinesis_canpush",
                    "Nickpills_pillarchase_agatha_telekinesis_canpull",

                    -- Rage
                    "Nickpills_pillarchase_agatha_rage_canuse",
                    "Nickpills_pillarchase_agatha_rage_required",
                    "Nickpills_pillarchase_agatha_rage_max",
                    "Nickpills_pillarchase_agatha_rage_m1Gain",
                    "Nickpills_pillarchase_agatha_rage_cd",
                    "Nickpills_pillarchase_agatha_rage_tagyouritmiss_gain",
                    "Nickpills_pillarchase_agatha_rage_peekaboo_gain",
                    "Nickpills_pillarchase_agatha_rage_drain_multiplyer",
                    "Nickpills_pillarchase_agatha_rage_inusedrain_multiplyer",
                    "Nickpills_pillarchase_agatha_rage_neargain_multiplyer",

                    -- TagYourIt
                    "Nickpills_pillarchase_agatha_TagYourIt_canuse",
                    "Nickpills_pillarchase_agatha_TagYourIt_cd",
                    "Nickpills_pillarchase_agatha_TagYourIt_ShouldApplyTelekinesis",
                    "Nickpills_pillarchase_agatha_TagYourIt_duration",

                    -- PeekABoo
                    "Nickpills_pillarchase_agatha_PeekABoo_canuse",
                    "Nickpills_pillarchase_agatha_PeekABoo_cd",
                    "Nickpills_pillarchase_agatha_PeekABoo_ShouldApplyTelekinesis",
                    "Nickpills_pillarchase_agatha_PeekABoo_duration"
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
                {"Walk Speed", "Nickpills_pillarchase_agatha_walk_normal", 0, 1000},
                {"Run Speed", "Nickpills_pillarchase_agatha_run_normal", 0, 1000},
                {"Crawl Speed", "Nickpills_pillarchase_agatha_crawl_normal", 0, 1000},
                {"Jump Power", "Nickpills_pillarchase_agatha_jumppower_normal", 0, 1000}
            })

            CreateStatColumns("Rage", {
                {"Walk Speed", "Nickpills_pillarchase_agatha_walk_rage", 0, 1000},
                {"Run Speed", "Nickpills_pillarchase_agatha_run_rage", 0, 1000},
                {"Crawl Speed", "Nickpills_pillarchase_agatha_crawl_rage", 0, 1000},
                {"Jump Power", "Nickpills_pillarchase_agatha_jumppower_rage", 0, 1000}
            })

            CreateStatColumns("Peekaboo", {
                {"Walk Speed", "Nickpills_pillarchase_agatha_walk_Peekaboo", 0, 1000},
                {"Run Speed", "Nickpills_pillarchase_agatha_run_Peekaboo", 0, 1000},
                {"Crawl Speed", "Nickpills_pillarchase_agatha_crawl_Peekaboo", 0, 1000},
                {"Jump Power", "Nickpills_pillarchase_agatha_jumppower_Peekaboo", 0, 1000}
            })

            CreateStatColumns("Tag Your It", {
                {"Walk Speed", "Nickpills_pillarchase_agatha_walk_TagYourIt", 0, 1000},
                {"Run Speed", "Nickpills_pillarchase_agatha_run_TagYourIt", 0, 1000},
                {"Crawl Speed", "Nickpills_pillarchase_agatha_crawl_TagYourIt", 0, 1000},
                {"Jump Power", "Nickpills_pillarchase_agatha_jumppower_TagYourIt", 0, 1000}
            })

            panel:Help("")
            panel:Help("------------ Damage Stats ------------")

            CreateStatColumns("Base Damage", {
                {"M1 Damage", "Nickpills_pillarchase_agatha_Damage_m1_normal", 0, 100}
            })

            CreateStatColumns("Rage Damage", {
                {"Rage M1 Damage", "Nickpills_pillarchase_agatha_Damage_m1_rage", 0, 100}
            })

            CreateStatColumns("Tag Your It", {
                {"Land ability Damage", "Nickpills_pillarchase_agatha_Damage_tagyourit", 0, 100}
            })

            CreateStatColumns("Peekaboo", {
                {"Land ability Damage", "Nickpills_pillarchase_agatha_Damage_peekaboo", 0, 100}
            })

            CreateStatColumns("Telekinesis", {
                {"Pull Damage", "Nickpills_pillarchase_agatha_Damage_telekinesis_pull", 0, 100},
                {"Push Damage", "Nickpills_pillarchase_agatha_Damage_telekinesis_push", 0, 100},
                {"Push Hit Wall Damage", "Nickpills_pillarchase_agatha_Damage_telekinesis_pushhitwall", 0, 100}
            })

            -- Telekinesis
            panel:Help("")
            panel:Help("------------ Telekinesis ------------")
            panel:CheckBox("Can Mutually Apply", "Nickpills_pillarchase_agatha_telekinesis_canmutallyapply")
            panel:CheckBox("Can Use", "Nickpills_pillarchase_agatha_telekinesis_canuse")
            panel:CheckBox("Can Push", "Nickpills_pillarchase_agatha_telekinesis_canpush")
            panel:CheckBox("Can Pull", "Nickpills_pillarchase_agatha_telekinesis_canpull")
            panel:NumSlider("Telekinesis Apply Duration", "Nickpills_pillarchase_agatha_Damage_telekinesis_duration", 0, 100, 0)

            -- Rage
            panel:Help("")
            panel:Help("------------ Rage ------------")
            panel:CheckBox("Can Use", "Nickpills_pillarchase_agatha_rage_canuse")
            panel:NumSlider("Required Rage", "Nickpills_pillarchase_agatha_rage_required", 0, 100, 0)
            panel:NumSlider("Maximum Rage", "Nickpills_pillarchase_agatha_rage_max", 0, 1000, 0)
            panel:NumSlider("M1 Rage Gain", "Nickpills_pillarchase_agatha_rage_m1Gain", 0, 100, 0)
            panel:NumSlider("Cooldown", "Nickpills_pillarchase_agatha_rage_cd", 0, 300, 1)
            panel:NumSlider("Tag Your It Miss Gain", "Nickpills_pillarchase_agatha_rage_tagyouritmiss_gain", 0, 100, 0)
            panel:NumSlider("Peek A Boo Gain", "Nickpills_pillarchase_agatha_rage_peekaboo_gain", 0, 100, 0)
            panel:NumSlider("Drain Multiplier", "Nickpills_pillarchase_agatha_rage_drain_multiplyer", 0, 10, 2)
            panel:NumSlider("In-Use Drain Multiplier", "Nickpills_pillarchase_agatha_rage_inusedrain_multiplyer", 0, 10, 2)
            panel:NumSlider("Near Gain Multiplier", "Nickpills_pillarchase_agatha_rage_neargain_multiplyer", 0, 10, 2)

            -- TagYourIt
            panel:Help("")
            panel:Help("------------ Tag Your It ------------")
            panel:CheckBox("Can Use", "Nickpills_pillarchase_agatha_TagYourIt_canuse")
            panel:NumSlider("Cooldown", "Nickpills_pillarchase_agatha_TagYourIt_cd", 0, 300, 1)
            panel:CheckBox("Should Apply Telekinesis", "Nickpills_pillarchase_agatha_TagYourIt_ShouldApplyTelekinesis")
            panel:NumSlider("Duration", "Nickpills_pillarchase_agatha_TagYourIt_duration", 0, 30, 2)

            -- PeekABoo
            panel:Help("")
            panel:Help("------------ Peek A Boo ------------")
            panel:CheckBox("Can Use", "Nickpills_pillarchase_agatha_PeekABoo_canuse")
            panel:NumSlider("Cooldown", "Nickpills_pillarchase_agatha_PeekABoo_cd", 0, 300, 1)
            panel:CheckBox("Should Apply Telekinesis", "Nickpills_pillarchase_agatha_PeekABoo_ShouldApplyTelekinesis")
            panel:NumSlider("Duration", "Nickpills_pillarchase_agatha_PeekABoo_duration", 0, 30, 2)

            panel:Help("")
            panel:Help("------------ Health ------------")
            panel:NumSlider("Health", "Nickpills_pillarchase_agatha_health_agatha", 0, 900, 1)

        end)       
    end)
end