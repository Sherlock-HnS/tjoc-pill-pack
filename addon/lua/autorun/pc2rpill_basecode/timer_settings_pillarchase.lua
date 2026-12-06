
AddCSLuaFile()

if SERVER then
else
    CreateClientConVar("Nickpills_pillarchase_pillarchasetimer", 0, true, true, "")
    hook.Add("InitPostEntity", "Nickpills_pcr_nextupdate_prompt", function()
        timer.Simple(2, function()
            if GetConVar("Nickpills_pillarchase_pillarchasetimer"):GetInt() == 1 then return end

            Derma_Query(
                "Would you like to view the Next Update announcements?",
                "Pillar Chase - Next Update",
                "Yes", function()
                    RunConsoleCommand("Nickpills_pillarchase_pillarchasetimer", "1")
                    spawnmenu.ActivateTool("Nick_pills_pcr_nextupdate", true)
                end,
                "No", function()
                    RunConsoleCommand("Nickpills_pillarchase_pillarchasetimer", "1")
                end
            )
        end)
    end)

    local announcementURL = "https://docs.google.com/document/d/1hsWade7DuwKByQ6vspIHpwIMvZqyduHsmL-ItbU5aO8/export?format=txt"

    local announcementTimer = "Nick_pills_pcr_nextupdate_announcement_refresh"

    local announcementColors = {
        NEW = Color(255, 65, 85),
        IMPORTANT = Color(255, 175, 55),
        INFO = Color(75, 165, 255),
        UPDATE = Color(100, 220, 145)
    }

    local function DaysFromCivil(year, month, day)
        year = year - (month <= 2 and 1 or 0)

        local era = math.floor(year / 400)
        local yearOfEra = year - era * 400
        local monthAdjusted = month + (month > 2 and -3 or 9)

        local dayOfYear = math.floor((153 * monthAdjusted + 2) / 5) + day - 1
        local dayOfEra = yearOfEra * 365 + math.floor(yearOfEra / 4) - math.floor(yearOfEra / 100) + dayOfYear

        return era * 146097 + dayOfEra - 719468
    end

    local function GetEasternOffset(year, month, day, hour)
        local marchWeekday = (DaysFromCivil(year, 3, 1) + 4) % 7
        local novemberWeekday = (DaysFromCivil(year, 11, 1) + 4) % 7

        local secondSundayMarch = 1 + ((7 - marchWeekday) % 7) + 7
        local firstSundayNovember = 1 + ((7 - novemberWeekday) % 7)

        if month > 3 and month < 11 then
            return 4
        elseif month == 3 then
            if day > secondSundayMarch or (day == secondSundayMarch and hour >= 2) then
                return 4
            end
        elseif month == 11 then
            if day < firstSundayNovember or (day == firstSundayNovember and hour < 2) then
                return 4
            end
        end

        return 5
    end

    local function ParseDateTime(value, timezone)
        local year, month, day, hour, minute, second = string.match(
            value or "",
            "^%s*(%d%d%d%d)%-(%d%d)%-(%d%d)%s+(%d%d):(%d%d):(%d%d)%s*$"
        )

        if not year then return end

        year = tonumber(year)
        month = tonumber(month)
        day = tonumber(day)
        hour = tonumber(hour)
        minute = tonumber(minute)
        second = tonumber(second)

        if month < 1 or month > 12 or day < 1 or day > 31 or hour > 23 or minute > 59 or second > 59 then
            return
        end

        local timestamp = DaysFromCivil(year, month, day) * 86400 + hour * 3600 + minute * 60 + second

        if timezone == "America/New_York" then
            timestamp = timestamp + GetEasternOffset(year, month, day, hour) * 3600
        elseif timezone == "UTC" then
        else
            return
        end

        return timestamp
    end

    local function ParseAnnouncements(content)
        local announcements = {}
        local currentAnnouncement
        local countdown = {}

        content = string.gsub(content or "", "^\239\187\191", "")
        content = string.gsub(content, "\r", "")

        local countdownBlock = string.match(
            content,
            "%[COUNTDOWN%](.-)%[/COUNTDOWN%]"
        )

        if countdownBlock then
            for _, line in ipairs(string.Explode("\n", countdownBlock)) do
                line = string.Trim(line)
                line = string.gsub(line, "^%[+$", "")

                local key, value = string.match(line, "^([%w_]+):%s*(.-)%s*$")

                if key and value then
                    countdown[string.upper(key)] = value
                end
            end
        end

        local announcementContent = string.gsub(
            content,
            "%[COUNTDOWN%].-%[/COUNTDOWN%]",
            "",
            1
        )

        for _, line in ipairs(string.Explode("\n", announcementContent)) do
            line = string.Trim(line)

            local announcementType, announcementTitle = string.match(
                line,
                "^%[(%w+)%]%s*(.*)$"
            )

            if announcementType then
                if currentAnnouncement then
                    table.insert(announcements, currentAnnouncement)
                end

                currentAnnouncement = {
                    Type = string.upper(announcementType),
                    Title = announcementTitle,
                    Description = "",
                    ImageURL = nil
                }

            elseif currentAnnouncement and line ~= "" then
                local imageURL = string.match(line, "^[Ii][Mm][Aa][Gg][Ee]:%s*(https?://%S+)%s*$")

                if imageURL then
                    currentAnnouncement.ImageURL = imageURL
                else
                    if currentAnnouncement.Description ~= "" then
                        currentAnnouncement.Description = currentAnnouncement.Description .. "\n"
                    end

                    currentAnnouncement.Description = currentAnnouncement.Description .. line
                end
            end
        end

        if currentAnnouncement then
            table.insert(announcements, currentAnnouncement)
        end

        local timezone = countdown.TIMEZONE or "America/New_York"

        countdown.StartTime = ParseDateTime(countdown.START, timezone)
        countdown.ReleaseTime = ParseDateTime(countdown.RELEASE, timezone)

        return announcements, countdown
    end

    local announcementImages = {}
    local announcementImagePending = {}

    hook.Add("PopulateToolMenu", "pillarchaserecode_pill_basepills_populate_timer", function()
        spawnmenu.AddToolMenuOption("Pill Base Settings", "Pillar Chase", "Nick_pills_pcr_nextupdate", "Next Update", "", "", function(panel)

            panel:ClearControls()

            local targetTime
            local startTime
            local nextRefreshTime = CurTime() + 60

            local mainPanel = vgui.Create("DPanel", panel)
            mainPanel:SetTall(180)
            mainPanel:Dock(TOP)
            mainPanel:DockMargin(0, 5, 0, 10)

            mainPanel.Paint = function(self, w, h)
                draw.RoundedBox(8, 0, 0, w, h, Color(12, 13, 18))
                draw.RoundedBoxEx(8, 0, 0, w, 34, Color(25, 27, 36), true, true, false, false)

                draw.SimpleText(
                    "PILLAR CHASE",
                    "DermaDefaultBold",
                    12,
                    17,
                    Color(255, 255, 255),
                    TEXT_ALIGN_LEFT,
                    TEXT_ALIGN_CENTER
                )

                draw.SimpleText(
                    "NEXT UPDATE",
                    "DermaDefaultBold",
                    w - 12,
                    17,
                    Color(255, 75, 95),
                    TEXT_ALIGN_RIGHT,
                    TEXT_ALIGN_CENTER
                )

                draw.SimpleText(
                    "COUNTDOWN TO RELEASE",
                    "DermaDefault",
                    w * 0.5,
                    51,
                    Color(155, 160, 175),
                    TEXT_ALIGN_CENTER,
                    TEXT_ALIGN_CENTER
                )

                local timeLeft = targetTime and math.max(targetTime - os.time(), 0) or 0

                local days = math.floor(timeLeft / 86400)
                local hours = math.floor(timeLeft % 86400 / 3600)
                local minutes = math.floor(timeLeft % 3600 / 60)
                local seconds = math.floor(timeLeft % 60)

                local values = {
                    {targetTime and string.format("%02d", days) or "--", "DAYS"},
                    {targetTime and string.format("%02d", hours) or "--", "HOURS"},
                    {targetTime and string.format("%02d", minutes) or "--", "MINUTES"},
                    {targetTime and string.format("%02d", seconds) or "--", "SECONDS"}
                }

                local boxWidth = math.min((w - 36) / 4, 100)
                local totalWidth = boxWidth * 4 + 8 * 3
                local startX = (w - totalWidth) * 0.5

                for i, v in ipairs(values) do
                    local x = startX + (i - 1) * (boxWidth + 8)

                    draw.RoundedBox(6, x, 68, boxWidth, 67, Color(27, 29, 39))
                    draw.RoundedBox(6, x, 68, boxWidth, 2, Color(255, 65, 85))

                    draw.SimpleText(
                        v[1],
                        "DermaLarge",
                        x + boxWidth * 0.5,
                        94,
                        Color(255, 255, 255),
                        TEXT_ALIGN_CENTER,
                        TEXT_ALIGN_CENTER
                    )

                    draw.SimpleText(
                        v[2],
                        "DermaDefault",
                        x + boxWidth * 0.5,
                        120,
                        Color(140, 145, 160),
                        TEXT_ALIGN_CENTER,
                        TEXT_ALIGN_CENTER
                    )
                end

                local progress = 0

                if startTime and targetTime and targetTime > startTime then
                    progress = math.Clamp((os.time() - startTime) / (targetTime - startTime), 0, 1)
                end

                draw.RoundedBox(4, 12, 148, w - 24, 6, Color(35, 37, 48))
                draw.RoundedBox(4, 12, 148, (w - 24) * progress, 6, Color(255, 65, 85))

                draw.SimpleText(
                    not targetTime and "WAITING FOR GOOGLE DOCS..." or
                    timeLeft <= 0 and "THE UPDATE IS HERE!" or
                    "RELEASE PROGRESS: " .. math.floor(progress * 100) .. "%",
                    "DermaDefaultBold",
                    w * 0.5,
                    166,
                    targetTime and timeLeft <= 0 and Color(100, 255, 130) or Color(190, 190, 205),
                    TEXT_ALIGN_CENTER,
                    TEXT_ALIGN_CENTER
                )
            end

            panel:AddItem(mainPanel)


            local announcementHeader = vgui.Create("DPanel", panel)
            announcementHeader:SetTall(38)
            announcementHeader:Dock(TOP)
            announcementHeader:DockMargin(0, 0, 0, 5)

            announcementHeader.Paint = function(self, w, h)
                draw.RoundedBox(6, 0, 0, w, h, Color(20, 22, 29))

                draw.SimpleText(
                    "ANNOUNCEMENTS",
                    "DermaDefaultBold",
                    12,
                    h * 0.5,
                    Color(255, 255, 255),
                    TEXT_ALIGN_LEFT,
                    TEXT_ALIGN_CENTER
                )

                draw.SimpleText(
                    "REFRESH IN: " .. math.max(math.ceil(nextRefreshTime - CurTime()), 0) .. "s",
                    "DermaDefaultBold",
                    w - 12,
                    h * 0.5,
                    Color(255, 65, 95),
                    TEXT_ALIGN_RIGHT,
                    TEXT_ALIGN_CENTER
                )
            end

            panel:AddItem(announcementHeader)


            local announcementScroll = vgui.Create("DScrollPanel", panel)
            announcementScroll:SetTall(85)

            panel:AddItem(announcementScroll)

            local announcementStatus = "CONNECTING TO ANNOUNCEMENT SERVER..."
            local announcementData = {}
            local announcementSignature = ""

            local function RefreshAnnouncementList()
                if not IsValid(announcementScroll) then return end

                announcementScroll:GetCanvas():Clear()

                if #announcementData == 0 then
                    announcementScroll:SetTall(85)

                    local emptyPanel = vgui.Create("DPanel", announcementScroll)
                    emptyPanel:Dock(TOP)
                    emptyPanel:SetTall(85)

                    emptyPanel.Paint = function(self, w, h)
                        draw.RoundedBox(6, 0, 0, w, h, Color(18, 20, 27))

                        draw.SimpleText(
                            announcementStatus,
                            "DermaDefaultBold",
                            w * 0.5,
                            h * 0.5,
                            Color(150, 155, 170),
                            TEXT_ALIGN_CENTER,
                            TEXT_ALIGN_CENTER
                        )
                    end

                    return
                end

                local totalHeight = 0

                for _, announcement in ipairs(announcementData) do
                    local announcementColor = announcementColors[announcement.Type] or Color(180, 180, 195)
                    local imageMaterial = announcement.ImageURL and announcementImages[announcement.ImageURL]

                    local card = vgui.Create("DPanel", announcementScroll)
                    card:Dock(TOP)
                    card:DockMargin(0, 0, 5, 8)
                    card:SetWide(math.max(announcementScroll:GetWide() - 8, 100))
                    card:SetTall(85)

                    local title = vgui.Create("DLabel", card)
                    title:SetFont("DermaDefaultBold")
                    title:SetText(announcement.Title)
                    title:SetTextColor(Color(245, 245, 250))

                    local description = vgui.Create("DLabel", card)
                    description:SetFont("DermaDefault")
                    description:SetText(announcement.Description)
                    description:SetTextColor(Color(175, 180, 195))
                    description:SetWrap(true)
                    description:SetAutoStretchVertical(true)

                    local imagePanel

                    if imageMaterial then
                        imagePanel = vgui.Create("DPanel", card)
                        imagePanel:SetMouseInputEnabled(false)

                        imagePanel.Paint = function(self, w, h)
                            draw.RoundedBox(4, 0, 0, w, h, Color(28, 30, 40))
                            surface.SetMaterial(imageMaterial)
                            surface.SetDrawColor(255, 255, 255, 255)
                            surface.DrawTexturedRect(0, 0, w, h)
                        end
                    end

                    card.PerformLayout = function(self, w, h)
                        local imageWidth = imagePanel and 100 or 0
                        local textWidth = math.max(w - 24 - imageWidth, 80)

                        title:SetPos(12, 9)
                        title:SetWide(math.max(textWidth - 76, 80))
                        title:SetTall(18)

                        description:SetPos(12, 31)
                        description:SetWide(textWidth)
                        description:InvalidateLayout(true)

                        local cardHeight = math.max(65, 31 + description:GetTall() + 10)

                        if imagePanel then
                            imagePanel:SetPos(w - 96, 8)
                            imagePanel:SetSize(84, 84)
                            cardHeight = math.max(cardHeight, 100)
                        end

                        self:SetTall(cardHeight)
                    end

                    card:InvalidateLayout(true)
                    card:PerformLayout(card:GetWide(), card:GetTall())
                    totalHeight = totalHeight + card:GetTall() + 8

                    card.Paint = function(self, w, h)
                        draw.RoundedBox(6, 0, 0, w, h, Color(20, 22, 30))
                        draw.RoundedBoxEx(6, 0, 0, 4, h, announcementColor, true, false, true, false)

                        local badgeX = imagePanel and (w - 184) or (w - 78)

                        draw.RoundedBox(4, badgeX, 9, 66, 19, Color(
                            announcementColor.r * 0.25,
                            announcementColor.g * 0.25,
                            announcementColor.b * 0.25
                        ))

                        draw.SimpleText(
                            announcement.Type,
                            "DermaDefaultBold",
                            badgeX + 33,
                            18,
                            announcementColor,
                            TEXT_ALIGN_CENTER,
                            TEXT_ALIGN_CENTER
                        )
                    end
                end

                announcementScroll:SetTall(math.Clamp(totalHeight, 85, 500))
            end


            local function FetchAnnouncementImage(url)
                if not url or announcementImages[url] or announcementImagePending[url] then return end

                local imageDirectory = "nick_pcr_nextupdate"
                local cachedExtensions = {"png", "jpg", "gif", "webp"}

                for _, extension in ipairs(cachedExtensions) do
                    local cachedPath = imageDirectory .. "/" .. util.CRC(url) .. "." .. extension

                    if file.Exists(cachedPath, "DATA") then
                        local cachedMaterial = Material("../data/" .. cachedPath, "smooth")

                        if not cachedMaterial:IsError() then
                            announcementImages[url] = cachedMaterial
                            RefreshAnnouncementList()
                            return
                        end
                    end
                end

                announcementImagePending[url] = true

                http.Fetch(url,
                    function(body, size, headers, code)
                        announcementImagePending[url] = nil

                        if not IsValid(panel) or not IsValid(announcementScroll) then return end
                        if code ~= 200 or not body or body == "" then return end

                        local contentType = string.lower(headers and (headers["Content-Type"] or headers["content-type"] or "") or "")
                        local extension = "png"

                        if string.find(contentType, "jpeg", 1, true) or string.find(contentType, "jpg", 1, true) then
                            extension = "jpg"
                        elseif string.find(contentType, "gif", 1, true) then
                            extension = "gif"
                        elseif string.find(contentType, "webp", 1, true) then
                            extension = "webp"
                        elseif string.find(contentType, "png", 1, true) then
                            extension = "png"
                        else
                            local urlPath = string.match(string.lower(url), "^[^?]+") or string.lower(url)
                            local urlExtension = string.match(urlPath, "%.([%w]+)$")
                            if urlExtension == "jpg" or urlExtension == "jpeg" or urlExtension == "png" or urlExtension == "gif" then
                                extension = urlExtension == "jpeg" and "jpg" or urlExtension
                            end
                        end

                        file.CreateDir(imageDirectory)

                        local imagePath = imageDirectory .. "/" .. util.CRC(url) .. "." .. extension
                        file.Write(imagePath, body)

                        local imageMaterial = Material("../data/" .. imagePath, "smooth")

                        if not imageMaterial:IsError() then
                            announcementImages[url] = imageMaterial
                            RefreshAnnouncementList()
                        end
                    end,

                    function(errorMessage)
                        announcementImagePending[url] = nil
                    end
                )
            end


            local function FetchAnnouncements()
                nextRefreshTime = CurTime() + 60
                http.Fetch(announcementURL,

                    function(body, size, headers, code)
                        if not IsValid(panel) or not IsValid(announcementScroll) then return end

                        if code ~= 200 then
                            announcementStatus = "FAILED TO LOAD ANNOUNCEMENTS (" .. tostring(code) .. ")"
                            if #announcementData == 0 then
                                RefreshAnnouncementList()
                            end
                            return
                        end

                        local parsedAnnouncements, countdown = ParseAnnouncements(body)

                        targetTime = countdown.ReleaseTime or targetTime
                        startTime = countdown.StartTime or startTime

                        local newSignature = util.TableToJSON({
                            Announcements = parsedAnnouncements,
                            Start = countdown.START,
                            Release = countdown.RELEASE,
                            Timezone = countdown.TIMEZONE
                        }) or ""

                        if newSignature ~= announcementSignature then
                            announcementSignature = newSignature
                            announcementData = parsedAnnouncements
                            announcementStatus = #parsedAnnouncements > 0 and "ANNOUNCEMENTS LOADED" or "NO ANNOUNCEMENTS FOUND"

                            RefreshAnnouncementList()

                        end

                        for _, announcement in ipairs(announcementData) do
                            if announcement.ImageURL then
                                FetchAnnouncementImage(announcement.ImageURL)
                            end
                        end
                    end,

                    function(errorMessage)
                        if not IsValid(panel) or not IsValid(announcementScroll) then return end

                        announcementStatus = "CONNECTION FAILED: " .. tostring(errorMessage)

                        if #announcementData == 0 then
                            RefreshAnnouncementList()
                        end
                    end
                )
            end

            FetchAnnouncements()

            timer.Remove(announcementTimer)

            timer.Create(announcementTimer, 60, 0, function()
                if not IsValid(panel) then
                    timer.Remove(announcementTimer)
                    return
                end

                FetchAnnouncements()

                nextRefreshTime = CurTime() + 60
            end)

            panel.OnRemove = function()
                timer.Remove(announcementTimer)
            end

        end)
    end)
end
