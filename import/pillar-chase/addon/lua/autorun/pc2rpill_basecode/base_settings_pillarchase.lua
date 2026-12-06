AddCSLuaFile()

if SERVER then
    local function CreateAConvVarConstant(VarName, DefaultSetting, Text,min,max)
        CreateConVar(VarName, DefaultSetting, FCVAR_ARCHIVE, Text, min, max)     
    end
    CreateAConvVarConstant("Nickpills_pillarchase_walkframes", 1, "", 0, 1) 
    CreateAConvVarConstant("Nickpills_pillarchase_othermonsterinteraction", 1, "", 0, 1) 
else
    CreateClientConVar("Nickpills_pillarchase_keybind_changecolor", KEY_0, true, true, "")

    hook.Add("PopulateToolMenu", "pillarchaserecode_pill_basepills_populate_base", function()   
        spawnmenu.AddToolMenuOption("Pill Base Settings", "Pillar Chase", "Nick_pills_pcr_Base", "Misc", "", "", function(panel)

            panel:ClearControls()


            local keybinds = vgui.Create("DPanel", panel)
            keybinds:Dock(TOP)
            keybinds:SetTall(85)
            keybinds.Paint = function() end

            local layout = vgui.Create("DIconLayout", keybinds)
            layout:SetSpaceX(5)
            layout:SetSpaceY(0)

            local binds = {
                {"Color Change Keybind", "Nickpills_pillarchase_keybind_changecolor"},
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
            panel:Help("This keybind allows you to decide your killer's color.")

            panel:CheckBox("Should Walkframe", "Nickpills_pillarchase_walkframes")
            panel:Help("Disabling this will make it so that the animations stop adapting to the pill user's/ nextbot's speed. NOTE: This convar updates on pills / nextbot's constantly")
        
            panel:CheckBox("Should Have interaction", "Nickpills_pillarchase_othermonsterinteraction")
            panel:Help("Disabling this will stop other characters from having double trouble interactions")
        
--

        end)       
    end)
end