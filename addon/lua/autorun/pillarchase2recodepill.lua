if !pcall(require,"pk_pills") then
    if SERVER then
        hook.Add("PlayerInitialSpawn","pk_pill_extfail_cl",function(ply)
            if game.SinglePlayer() || ply:IsListenServerHost() then
                ply:SendLua('notification.AddLegacy("One or more pill extensions failed to load. Did you forget to install Parakeet\'s Pill Pack?",NOTIFY_ERROR,30)')
            end
        end)
        hook.Add("Initialize","pk_pill_extfail_sv",function(ply)
            print("[ALERT] One or more pill extensions failed to load. Did you forget to install Enhanced Parakeet's Pill Base?")
        end)
    end
    return
end

AddCSLuaFile()

local function IncludeFolder(path)
    local files, folders = file.Find(path .. "/*", "LUA")
    local returnamount = 0

    for _, fileName in ipairs(files) do
        if string.EndsWith(fileName, ".lua") then
            AddCSLuaFile(path .. "/" .. fileName)
            include(path .. "/" .. fileName)
            returnamount = returnamount + 1
        end
    end

    return returnamount

    --[[
    for _, folderName in ipairs(folders) do
        IncludeFolder(path .. "/" .. folderName)
    end
    ]]
end

IncludeFolder("autorun/pc2rpill_basecode")
pk_pills.packStart('Pillar Chase: Monsters', "noodlesPillz_pillarchase2recode_monsters", "icons/pillarchase_recode_icon.png")
IncludeFolder("autorun/include/pillarchase_KillerPills")

pk_pills.packStart('Pillar Chase: Minions', "noodlesPillz_pillarchase2recode_minions", "icons/pillarchase_recode_icon.png")
IncludeFolder("autorun/include/pillarchase_MinionsPills")

AddCSLuaFile()


game.AddParticles( "particles/mx_pcr_noodles.pcf" )
PrecacheParticleSystem( "mx_wall_pcr_dirt" )

if CLIENT then


    resource.AddFile("resource/fonts/chalkboard.ttf")

    surface.CreateFont("pcr_meter_font", {
        font = "Chalk Board",
        size = 60 * 0.8,
        weight = 700,
        antialias = true
    })

    local preservedmats = {
        ["pillarchase_icondisplay"] = Material("icons/pillarchase/pillarchase_icondisplay.png"),
        ["pillarchase_squareicon"] = Material("icons/pillarchase/pillarchase_squareicon.png"),
        ["vignete"] = Material("icons/pillarchase/vignete.png"),
        ["NewerBarVersion"] = Material("icons/pillarchase/NewerBarVersion.png"),
        ["NewerBarVersionVerical"] = Material("icons/pillarchase/NewerBarVersionVerical.png"),


        ["test"] = Material("icons/pillarchase/graffiti-stencil-frames-set-paint-splash-grunge-texture-borders-in-black-and-white-flat-style-vector.png"),
    }

    hook.Add("HUDPaint", "nick_pillarchase2_recode_hudpaint", function()
        local ply = LocalPlayer()
        if !IsValid(ply) then return end

        local pillentity = ply.pk_pill_ent

        local drgbase = false
        local pillentity = ply.pk_pill_ent
        if isfunction(ply.DrG_IsPossessing) then
            if ply:DrG_IsPossessing() then
                drgbase = true
                pillentity = ply:DrG_Possessing()
            end
        end
        
        if not IsValid(pillentity) then return end
        if not pillentity.GetPuppet then return end
        if not IsValid(pillentity:GetPuppet()) then return end
        if not pillentity.formTable.gentoi_basepill then return end

        if not pillentity:GetNWBool("gent_gentoibase_hudpaint_loaded") then return end
        if not pillentity.gentoi_hud_pillloadin then 
            pillentity.gentoi_hud_pillloadin = true
            return
        end

        local curtime = CurTime()

        local screenW, screenH = ScrW(), ScrH()
        local iconize = ScreenScale(60)
        local biggericoon = ScreenScale(100)

        local rx, ry = screenW/2 + screenW/6, screenH - ScreenScale(40)

        local yaxis = screenH - biggericoon/2

        if pillentity.formTable.pc2_recode_pill then


            local input2 = ply:GetInfoNum("Nickpills_pillarchase_keybind_changecolor", KEY_0)
            local name = input.GetKeyName(input2)
             
            local entries = {
                {"Change Color", string.upper(name)},
            }

            local boxSize = 28
            local spacing = 5
            local rightMargin = 12

            surface.SetFont("DermaDefaultBold")

            local maxTextW = 0

            for _, data in ipairs(entries) do
                local textW = surface.GetTextSize(data[1])
                maxTextW = math.max(maxTextW, textW)
            end

            local totalHeight = #entries * boxSize + (#entries - 1) * spacing
            local y = ScrH() / 2 - totalHeight / 2

            local boxX = ScrW() - boxSize - rightMargin
            local textX = boxX - 5 - maxTextW

            for _, data in ipairs(entries) do
                local text = data[1]

                local keyName
                if isstring(data[2]) then
                    keyName = data[2]
                else
                    keyName = input.GetKeyName(data[2]) or "?"
                end

                draw.SimpleText(
                    text,
                    "DermaDefaultBold",
                    textX + maxTextW,
                    y + boxSize / 2,
                    Color(255, 255, 255),
                    TEXT_ALIGN_RIGHT,
                    TEXT_ALIGN_CENTER
                )

                surface.SetDrawColor(30, 30, 30, 220)
                surface.DrawRect(
                    boxX,
                    y,
                    boxSize,
                    boxSize
                )

                draw.SimpleText(
                    string.upper(keyName),
                    "DermaDefaultBold",
                    boxX + boxSize / 2,
                    y + boxSize / 2,
                    Color(255, 255, 255),
                    TEXT_ALIGN_CENTER,
                    TEXT_ALIGN_CENTER
                )

                y = y + boxSize + spacing
            end
        end

        if pillentity.formTable.nick_pcr_basepill_ui_abilityicons then

            local screenW, screenH = ScrW(), ScrH()
            local iconize = ScreenScale(50)
            local biggericoon = ScreenScale(100)

            local iconamount = (#pillentity.formTable.nick_pcr_basepill_ui_abilityicons-1)/2
            local originarea = screenW * 0.75 - iconize * iconamount
            local rx, ry = screenW/2 + screenW/6, screenH - biggericoon*0.5

            local reali = 0

            local panelappear = 0
            local panelvisible = 0

            for i, v in ipairs(pillentity.formTable.nick_pcr_basepill_ui_abilityicons) do
                local abilityappear = "pc2r_killer_iconability_appear".. i

                local shouldappear = v:shouldappear(ply, pillentity) == true

                pillentity[abilityappear] = pillentity[abilityappear] or 0
                pillentity[abilityappear] = Lerp(FrameTime() * 7, pillentity[abilityappear], shouldappear and 1 or 0)

                local appearfrac = pillentity[abilityappear]

                panelappear = math.max(panelappear, appearfrac)

                if appearfrac > 0.01 then
                    panelvisible = panelvisible + appearfrac
                end
            end

            if panelappear > 0.01 then
                local panelwidth = (iconize * panelvisible + iconize * 0.5) * panelappear
                local panelheight = iconize * 1.2

                local panelcenter = originarea + iconize * 0.25 + (iconize * #pillentity.formTable.nick_pcr_basepill_ui_abilityicons + iconize * 0.5) * 0.5

                surface.SetMaterial(preservedmats["pillarchase_squareicon"])
                surface.SetDrawColor(255,255,255,255 * panelappear)
                surface.DrawTexturedRect(
                    panelcenter - panelwidth * 0.5,
                    ry - iconize * 0.55,
                    panelwidth,
                    panelheight
                )
            end

            local visibleabilities = {}

            for i, v in ipairs(pillentity.formTable.nick_pcr_basepill_ui_abilityicons) do

                local shouldappear = v:shouldappear(ply, pillentity) == true

                if shouldappear then
                    table.insert(visibleabilities, {
                        index = i,
                        data = v
                    })
                end
            end

            local visibleamount = #visibleabilities
            local iconamount = (visibleamount - 1) / 2
            local currentorigin = screenW * 0.75 - iconize * iconamount

            for reali, ability in ipairs(visibleabilities) do

                local i = ability.index
                local v = ability.data

                local abilityname = "pc2r_killer_iconability_lerp".. i
                local abilitynameColor = "pc2r_killer_iconability_lerp_color".. i

                local icons = v:icons(ply, pillentity) or ""
                local cooldown = v:cooldown(ply, pillentity) or 1
                local maxcd = v:maximumcooldown(ply, pillentity) or 1
                local keybind = v:keybind(ply, pillentity) or "E"
                local Name = v.Name or ""
                local InUse = v.InUse and v.InUse(ply, pillentity) or false

                if isfunction(Name) then Name = v.Name(ply, pillentity) end

                local iconposition = currentorigin + iconize * reali

                surface.SetMaterial(preservedmats["pillarchase_icondisplay"])
                surface.SetDrawColor(255,255,255,255)
                surface.DrawTexturedRect(
                    iconposition - iconize*0.95*0.5,
                    ry - iconize*0.9*0.5,
                    iconize*0.95,
                    (iconize*1.075)*0.95
                )

                pillentity[abilityname] = pillentity[abilityname] and Lerp(FrameTime()*7, pillentity[abilityname], cooldown >= CurTime() and 1 or 0) or 0

                draw.SimpleTextOutlined(
                    math.Round(cooldown-CurTime()),
                    "CreditsText_Large_pillarchaserecode_cd",
                    iconposition,
                    ry + iconize*0.08,
                    Color(255,255,255,255 * pillentity[abilityname]),
                    TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER,3,
                    Color(0,0,0,255 * pillentity[abilityname])
                )

                pillentity[abilitynameColor] = pillentity[abilitynameColor] and Lerp(FrameTime()*7, pillentity[abilitynameColor], InUse and 1 or 0) or 0

                local r = 255
                local g = 255
                local b = 255

                r = r * Lerp(pillentity[abilitynameColor], 1, 0)
                b = b * Lerp(pillentity[abilitynameColor], 1, 0)

                surface.SetDrawColor(r,g,b,255 * Lerp(pillentity[abilityname], 1, 0))
                surface.SetMaterial(icons)
                surface.DrawTexturedRectRotated(
                    iconposition,
                    ry + iconize*0.05,
                    iconize,
                    iconize,
                    0
                )

                draw.SimpleTextOutlined(
                    keybind,
                    "CreditsText_Large_pillarchaserecode_keybind",
                    iconposition,
                    ry -iconize*0.4 - ScreenScale(7),
                    Color(255,255,255,255),
                    TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER,3,
                    Color(0,0,0,255)
                )

                draw.SimpleTextOutlined(
                    Name,
                    "CreditsText_Large_pillarchaserecode_name",
                    iconposition,
                    ry + iconize*0.8 - ScreenScale(7),
                    Color(255,255,255,255),
                    TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER,3,
                    Color(0,0,0,255)
                )
            end


        end
        --vignete

        if pillentity.formTable.nick_pcr_basepill_vignete then
            local screenW, screenH = ScrW(), ScrH()
            local iconize = ScreenScale(50)
            local biggericoon = ScreenScale(100)

            for i, v in pairs(pillentity.formTable.nick_pcr_basepill_vignete) do
                local Active = v:Active(ply, pillentity)
                local variablename = "nick_pcr_basepill_vignete_lerp"..i

                if Active then
                    local factor = v["Factor"](false, ply, pillentity) or 0
                    local color = v["Color"](false, ply, pillentity) or Color(255,255,255,255)

                    if color.a >= 1 and factor > 0.02 then
                        surface.SetMaterial(preservedmats["vignete"])
                        surface.SetDrawColor(color.r,color.g,color.b,color.a*factor)
                        surface.DrawTexturedRect( 0, 0, screenW, screenH )
                    end
                end
            end
        end


        -- Horizontal


        if pillentity.formTable.nick_pcr_basepill_horizontalbar then
            local screenW, screenH = ScrW(), ScrH()
            local iconize = ScreenScale(50)
            local biggericoon = ScreenScale(100)

            local barx, bary = iconize*2.85, iconize*0.6
            local barposx = (screenW * 0.5) - barx*0.5
            local barposy = screenH - bary - iconize*0.15
            local borderradius = iconize*0.035

            -- Horizontal

            for i, v in pairs(pillentity.formTable.nick_pcr_basepill_horizontalbar) do
                local Active = v:Active(ply, pillentity)
                local variablename = "pillarchase_multi_lerp_bar_horizontal"..i
                pillentity[variablename] = pillentity[variablename] and Lerp(FrameTime()*7, pillentity[variablename], Active and 1 or 0) or 0

                if pillentity[variablename] >= 0.02 then

                    

                    draw.RoundedBox(
                        0, 
                        barposx + iconize * 0.19,
                        barposy + iconize * 0.1, 
                        barx - iconize * 0.19*2, 
                        bary - iconize * 0.2, 
                        Color(50*0.65, 50*0.65, 65*0.65, 255 * pillentity[variablename])
                    )

                    if v["NormalBar"] then
                        local factor = v["NormalBar"]["Factor"](false, ply, pillentity) or 1
                        local color = v["NormalBar"]["Color"](false, ply, pillentity) or Color(255,255,255,255)

                        draw.RoundedBox(
                            0, 
                            barposx + iconize * 0.19,
                            barposy + iconize * 0.1, 
                            (barx - iconize * 0.19*2)*factor, 
                            bary - iconize * 0.2, 
                            Color(color.r, color.g, color.b, color.a * pillentity[variablename])
                        )

                        surface.SetMaterial(Material("vgui/gradient-d"))
                        surface.SetDrawColor(
                            Color(color.r*0.5, color.g*0.5, color.b*0.5, color.a * pillentity[variablename])
                        )

                        surface.DrawTexturedRect(
                            barposx + iconize * 0.19,
                            barposy + iconize * 0.1,
                            (barx - iconize * 0.19 * 2) * factor,
                            bary - iconize * 0.2
                        )


                        local slitWidth = iconize * 0.025
                        local slitHeight = (bary - iconize * 0.2) * 1

                        draw.RoundedBox(
                            0,
                            barposx + iconize * 0.19 + (barx - iconize * 0.19 * 2) * factor - slitWidth * 0.5,
                            barposy + iconize * 0.1, 
                            slitWidth,
                            bary - iconize * 0.2, 
                            Color(255, 255, 255, 220 * pillentity[variablename])
                        )

                    end

                    if v["MinimumBar"] then
                        local factor = v["MinimumBar"]["Factor"](false, ply, pillentity) or 0
                        local color = v["MinimumBar"]["Color"](false, ply, pillentity) or Color(255,255,255,255)
                        draw.RoundedBox(
                            0, 
                            barposx + iconize * 0.19,
                            barposy + iconize * 0.1, 
                            (barx - iconize * 0.19*2)*factor, 
                            bary - iconize * 0.2, 
                            Color(color.r, color.g, color.b, color.a * pillentity[variablename])
                        )


                        surface.SetMaterial(Material("vgui/gradient-d"))
                        surface.SetDrawColor(
                            Color(color.r*0.1, color.g*0.1, color.b*0.1, color.a * pillentity[variablename])
                        )

                        surface.DrawTexturedRect(
                            barposx + iconize * 0.19,
                            barposy + iconize * 0.1,
                            (barx - iconize * 0.19 * 2) * factor,
                            bary - iconize * 0.2
                        )
                    end

                    surface.SetMaterial(preservedmats["NewerBarVersion"] )
                    surface.SetDrawColor(255,255,255,255 * pillentity[variablename])
                    surface.DrawTexturedRect( barposx, barposy, barx, bary )

                    draw.SimpleTextOutlined(
                        v["Name"] or "",
                        "pcr_meter_font",
                        barposx + barx*0.5,
                        barposy + bary * 0.56,
                        Color(255, 255, 255, 255 * pillentity[variablename]),
                        TEXT_ALIGN_CENTER,
                        TEXT_ALIGN_CENTER,
                        5,
                        Color(0, 0, 0, 255 * pillentity[variablename])
                    )


                end
            end
        end

        if pillentity.formTable.nick_pcr_basepill_ui_activebars then
            local screenW, screenH = ScrW(), ScrH()
            local iconize = ScreenScale(50)
            local biggericoon = ScreenScale(100)

            local barx, bary = iconize*2.85, iconize*0.6
            local barposx = screenW - iconize*1.5 - bary
            local barposy = (screenH * 0.5) - (barx)*0.5
            local borderradius = iconize*0.035

            local ActiveBars = {}

            for i, v in pairs(pillentity.formTable.nick_pcr_basepill_ui_activebars) do

                local Active = v:Active(ply, pillentity)
                local variablename = "pillarchase_multi_lerp_bar"..i

                pillentity[variablename] = pillentity[variablename] and Lerp(
                    FrameTime()*6,
                    pillentity[variablename],
                    Active and 1 or 0
                ) or 0

                if pillentity[variablename] >= 0.02 then

                    table.insert(ActiveBars, {
                        id = i,
                        data = v,
                        alpha = pillentity[variablename]
                    })

                end

            end

            local spacing = bary + iconize * 0.15
            local totalWidth = #ActiveBars * spacing
            local startX = barposx - totalWidth * 0.5 + spacing * 0.5

            for index, entry in ipairs(ActiveBars) do

                local i = entry.id
                local v = entry.data
                local alpha = entry.alpha

                local variablename = "pillarchase_multi_lerp_bar"..i
                local posname = "pillarchase_multi_lerp_bar_position"..i

                local targetX = startX + (index - 1) * spacing

                pillentity[posname] = pillentity[posname] and Lerp(
                    FrameTime()*6,
                    pillentity[posname],
                    targetX
                ) or targetX

                local currentX = pillentity[posname]

                draw.RoundedBox(
                    0,
                    currentX + iconize * 0.1,
                    barposy + iconize * 0.19,
                    bary - iconize * 0.2,
                    barx - iconize * 0.19*2,
                    Color(50*0.65, 50*0.65, 65*0.65, 255 * alpha)
                )

                local factor = v:Factor(ply, pillentity)
                local Color22 = v["Color"]

                local lerpYAxis = Lerp(
                    Lerp(factor, 1, 0),
                    barposy + iconize * 0.19,
                    barposy + iconize * 0.19 + barx*0.865
                )

                draw.RoundedBox(
                    0,
                    currentX + iconize * 0.1,
                    lerpYAxis,
                    bary - iconize * 0.2,
                    (barx - iconize * 0.19*2)*factor,
                    Color(Color22.r, Color22.g, Color22.b, Color22.a*alpha)
                )
                local height = (barx - iconize * 0.19 * 2) * factor

                surface.SetDrawColor(
                    Color(Color22.r*0.3, Color22.g*0.3, Color22.b*0.3, Color22.a * alpha)
                )

                surface.SetMaterial(Material("vgui/gradient-d"))
                surface.DrawTexturedRect(
                    currentX + iconize * 0.1,
                    lerpYAxis,
                    bary - iconize * 0.2,
                    height
                )

                draw.RoundedBox(
                    0,
                    currentX + iconize * 0.1,
                    lerpYAxis,
                    bary - iconize * 0.2,
                    iconize*0.05,
                    Color(255, 255, 255, 255*alpha)
                )

                surface.SetMaterial(preservedmats["NewerBarVersionVerical"])
                surface.SetDrawColor(255,255,255,255 * alpha)
                surface.DrawTexturedRect(currentX, barposy, bary, barx)

                draw.SimpleTextOutlined(
                    isfunction(v["Name"]) and v["Name"](ply, pillentity) or v["Name"] or "",
                    "pcr_meter_font",
                    currentX + barposy * 0.175,
                    barposy + bary * 0,
                    Color(255, 255, 255, 255 * alpha),
                    TEXT_ALIGN_CENTER,
                    TEXT_ALIGN_CENTER,
                    5,
                    Color(0, 0, 0, 255 * alpha)
                )

            end
        end

        if pillentity.formTable.nick_pcr_basepill_ui_alternativesicons then
            local screenW, screenH = ScrW(), ScrH()
            local iconize = ScreenScale(50)
            local biggericoon = ScreenScale(100)

            local barx, bary = iconize*2.4, iconize*0.2
            local barposx = (screenW * 0.5) - barx*0.5
            local barposy = screenH - iconize*0.35
            local borderradius = iconize*0.035

            for i, v in pairs(pillentity.formTable.nick_pcr_basepill_ui_alternativesicons) do
                local Active = v:Active(ply, pillentity)

                local variablename = "pillarchase_multi_lerp"..i
                pillentity[variablename] = pillentity[variablename] and Lerp(FrameTime()*6, pillentity[variablename], Active and 1 or 0) or 0

                local lefttable = v["Left Click"]
                if lefttable then

                    -- Left
                    draw.RoundedBox(
                        4, 
                        screenW* 0.5 - iconize - iconize * 0.5,
                        screenH* 0.5 + iconize * 0.5, 
                        iconize, 
                        iconize, 
                        Color(65, 65, 65, 154 * pillentity[variablename])
                    )

                    draw.SimpleText(
                        lefttable.Name,
                        "DermaLarge",
                        screenW* 0.5 - iconize,
                        screenH* 0.5 + iconize * 0.5, 
                        Color(255, 255, 255, 255 * pillentity[variablename]),
                        TEXT_ALIGN_CENTER,
                        TEXT_ALIGN_CENTER
                    )

                    draw.SimpleText(
                        "Left Click",
                        "DermaLarge",
                        screenW* 0.5 - iconize,
                        screenH* 0.5 + iconize * 0.5 + iconize, 
                        Color(255, 255, 255, 255 * pillentity[variablename]),
                        TEXT_ALIGN_CENTER,
                        TEXT_ALIGN_CENTER
                    )

                end

                local Righttable = v["Right Click"]
                if Righttable then

                    -- Left
                    draw.RoundedBox(
                        4, 
                        screenW* 0.5 + iconize * 0.5,
                        screenH* 0.5 + iconize * 0.5, 
                        iconize, 
                        iconize, 
                        Color(65, 65, 65, 154 * pillentity[variablename])
                    )

                    draw.SimpleText(
                        Righttable.Name,
                        "DermaLarge",
                        screenW* 0.5 + iconize * 0.5 + iconize * 0.5,
                        screenH* 0.5 + iconize * 0.5, 
                        Color(255, 255, 255, 255 * pillentity[variablename]),
                        TEXT_ALIGN_CENTER,
                        TEXT_ALIGN_CENTER
                    )

                    draw.SimpleText(
                        "Right Click",
                        "DermaLarge",
                        screenW* 0.5 + iconize * 0.5 + iconize * 0.5,
                        screenH* 0.5 + iconize * 0.5 + iconize,  
                        Color(255, 255, 255, 255 * pillentity[variablename]),
                        TEXT_ALIGN_CENTER,
                        TEXT_ALIGN_CENTER
                    )

                end
            end
        end

    end)


    surface.CreateFont("CreditsText_Large_pillarchaserecode_cd", {
        font = "Arial",
        size = 60,
        weight = 700,
        antialias = true,
    })

    surface.CreateFont("CreditsText_Large_pillarchaserecode_keybind", {
        font = "Arial",
        size = 40,
        weight = 700,
        antialias = true,
    })

    surface.CreateFont("CreditsText_Large_pillarchaserecode_name", {
        font = "Arial",
        size = 20,
        weight = 700,
        antialias = true,
    })



end

