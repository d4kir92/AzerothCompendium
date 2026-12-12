local _, AzerothCompendium = ...
local _, _, CreateFrame = AzerothCompendium.TraceEnv("abilities")

local Abilities = {}
AzerothCompendium.Abilities = Abilities
Abilities.views = {}
Abilities.descCache = {}
Abilities.IGNORED_SPELLS = {
    [1604] = true,
    [5101] = true,
    [13496] = true,
    [15571] = true,
}

Abilities.FLAGS = {
    tank = {
        texture = "Interface\\LFGFrame\\UI-LFG-ICON-PORTRAITROLES",
        coords = {0 / 64, 19 / 64, 22 / 64, 41 / 64},
        label = "LID_ABILITYFLAG_TANK",
    },
    healer = {
        texture = "Interface\\LFGFrame\\UI-LFG-ICON-PORTRAITROLES",
        coords = {20 / 64, 39 / 64, 1 / 64, 20 / 64},
        label = "LID_ABILITYFLAG_HEALER",
    },
    dps = {
        texture = "Interface\\LFGFrame\\UI-LFG-ICON-PORTRAITROLES",
        coords = {20 / 64, 39 / 64, 22 / 64, 41 / 64},
        label = "LID_ABILITYFLAG_DPS",
    },
    deadly = {
        texture = "Interface\\TargetingFrame\\UI-TargetingFrame-Skull",
        label = "LID_ABILITYFLAG_DEADLY",
    },
    important = {
        texture = "Interface\\GossipFrame\\AvailableQuestIcon",
        label = "LID_ABILITYFLAG_IMPORTANT",
    },
    interrupt = {
        texture = "Interface\\Icons\\Ability_Kick",
        coords = {0.07, 0.93, 0.07, 0.93},
        label = "LID_ABILITYFLAG_INTERRUPT",
    },
    magic = {
        texture = "Interface\\Icons\\Spell_Holy_DispelMagic",
        coords = {0.07, 0.93, 0.07, 0.93},
        label = "LID_ABILITYFLAG_MAGIC",
    },
    poison = {
        texture = "Interface\\Icons\\Spell_Nature_NullifyPoison",
        coords = {0.07, 0.93, 0.07, 0.93},
        label = "LID_ABILITYFLAG_POISON",
    },
    curse = {
        texture = "Interface\\Icons\\Spell_Nature_RemoveCurse",
        coords = {0.07, 0.93, 0.07, 0.93},
        label = "LID_ABILITYFLAG_CURSE",
    },
    disease = {
        texture = "Interface\\Icons\\Spell_Holy_NullifyDisease",
        coords = {0.07, 0.93, 0.07, 0.93},
        label = "LID_ABILITYFLAG_DISEASE",
    },
    enrage = {
        texture = "Interface\\Icons\\Spell_Shadow_UnholyFrenzy",
        coords = {0.07, 0.93, 0.07, 0.93},
        label = "LID_ABILITYFLAG_ENRAGE",
    },
}

local FLAT_BACKDROP = {
    bgFile = "Interface\\Buttons\\WHITE8X8",
    edgeFile = "Interface\\Buttons\\WHITE8X8",
    edgeSize = 1,
}

local function IsSecret(value)
    return issecretvalue ~= nil and issecretvalue(value) or false
end

local function CleanText(text)
    if IsSecret(text) or type(text) ~= "string" then return "" end
    text = gsub(text, "|c%x%x%x%x%x%x%x%x", "")
    text = gsub(text, "|r", "")
    text = gsub(text, "|T.-|t", "")
    text = gsub(text, "%s+", " ")
    return strtrim(text)
end

local function StripTitleTag(name)
    if type(name) ~= "string" then return "" end
    return strtrim(gsub(name, "%s*<[^>]*>", ""))
end

local function GetPalette()
    local theme = AzerothCompendium.Theme
    local design = AzerothCompendium.GetDesign and AzerothCompendium:GetDesign() or "modern"
    if design == "forever" then
        return {
            forever = true,
            bg = {0.84, 0.76, 0.60, 0.96},
            overviewBg = {0.88, 0.81, 0.66, 0.95},
            overviewBorder = {0.60, 0.46, 0.28, 0.9},
            overviewText = {0.16, 0.10, 0.04, 1},
            headerBg = {0.33, 0.20, 0.10, 0.98},
            headerHover = {0.42, 0.26, 0.13, 0.98},
            headerBorder = {0.58, 0.42, 0.22, 1},
            headerText = {0.99, 0.93, 0.78, 1},
            bodyBg = {0.91, 0.85, 0.72, 0.96},
            bodyBorder = {0.62, 0.48, 0.30, 0.85},
            bodyText = {0.15, 0.09, 0.04, 1},
            metaText = {0.40, 0.27, 0.14, 1},
            accent = {0.72, 0.50, 0.20, 1},
            buttonBg = {0.35, 0.22, 0.11, 0.98},
            buttonHover = {0.46, 0.29, 0.15, 0.98},
            buttonText = {1, 0.92, 0.72, 1},
        }
    end

    local c = theme and theme.colors or nil
    local isLight = design == "materiallight"
    return {
        forever = false,
        bg = c and c.panel or {0.094, 0.098, 0.114, 1},
        overviewBg = isLight and {0.42, 0.51, 0.56, 1} or (c and c.detail or {0.133, 0.137, 0.153, 1}),
        overviewBorder = c and c.border or {0.22, 0.23, 0.26, 1},
        overviewText = isLight and {0.98, 0.99, 1, 1} or {0.86, 0.88, 0.92, 1},
        headerBg = c and c.control or {0.125, 0.13, 0.15, 1},
        headerHover = c and c.hover or {0.17, 0.18, 0.205, 1},
        headerBorder = c and c.border or {0.22, 0.23, 0.26, 1},
        headerText = c and c.title or {1, 0.82, 0.2, 1},
        bodyBg = isLight and {0.34, 0.44, 0.49, 0.95} or {0.105, 0.11, 0.128, 0.98},
        bodyBorder = c and c.border or {0.22, 0.23, 0.26, 0.9},
        bodyText = isLight and {0.96, 0.98, 1, 1} or {0.88, 0.90, 0.93, 1},
        metaText = c and c.muted or {0.58, 0.60, 0.65, 1},
        accent = c and c.accent or {0.36, 0.78, 0.98, 1},
        buttonBg = c and c.control or {0.125, 0.13, 0.15, 1},
        buttonHover = c and c.hover or {0.17, 0.18, 0.205, 1},
        buttonText = isLight and {1, 1, 1, 1} or {0.94, 0.95, 0.97, 1},
    }
end

local function ApplyFrameBackdrop(frame, bg, border)
    if frame.SetBackdrop == nil and BackdropTemplateMixin ~= nil then Mixin(frame, BackdropTemplateMixin) end
    if frame.SetBackdrop then
        frame:SetBackdrop(FLAT_BACKDROP)
        frame:SetBackdropColor(bg[1], bg[2], bg[3], bg[4] or 1)
        frame:SetBackdropBorderColor(border[1], border[2], border[3], border[4] or 1)
    end
end

function Abilities:GetBossData(boss)
    if type(boss) ~= "table" or type(boss.npcs) ~= "table" then return nil end
    local db = AzerothCompendium.BOSSABILITIES
    if type(db) ~= "table" then return nil end
    for _, npcID in ipairs(boss.npcs) do
        if db[npcID] ~= nil then return db[npcID] end
    end
    return nil
end

function Abilities:GetText(key, lang)
    if type(key) ~= "string" or key == "" then return nil end
    local texts = AzerothCompendium.BOSSABILITYTEXT
    if type(texts) ~= "table" then return nil end
    lang = lang or AzerothCompendium:GetLanguage()
    local loc = texts[lang]
    if type(loc) == "table" and type(loc[key]) == "string" and loc[key] ~= "" then return loc[key] end
    local en = texts.enUS
    if type(en) == "table" and type(en[key]) == "string" and en[key] ~= "" then return en[key] end
    return nil
end

function Abilities:ScanSpellTooltip(spellID)
    local tooltip = _G["AzerothCompendiumScanTooltip"] or CreateFrame("GameTooltip", "AzerothCompendiumScanTooltip", UIParent, "GameTooltipTemplate")
    if tooltip == nil or tooltip.SetSpellByID == nil then return "" end
    tooltip:SetOwner(UIParent, "ANCHOR_NONE")
    tooltip:ClearLines()
    local ok = pcall(tooltip.SetSpellByID, tooltip, spellID)
    if not ok then
        tooltip:Hide()
        return ""
    end

    local numLines = tooltip.NumLines and tooltip:NumLines() or 0
    if IsSecret(numLines) or type(numLines) ~= "number" or numLines < 2 then
        tooltip:Hide()
        return ""
    end

    local yellowLines = {}
    local fallbackLine = nil
    for i = 2, numLines do
        local left = _G["AzerothCompendiumScanTooltipTextLeft" .. i]
        local right = _G["AzerothCompendiumScanTooltipTextRight" .. i]
        local leftText = left and left.GetText and left:GetText()
        local rightText = right and right.GetText and right:GetText()
        if not IsSecret(leftText) and type(leftText) == "string" and strtrim(leftText) ~= "" then
            local cleaned = strtrim(leftText)
            local hasRight = not IsSecret(rightText) and type(rightText) == "string" and strtrim(rightText) ~= ""
            local r, g, b = 1, 1, 1
            if left.GetTextColor then
                local okColor, cr, cg, cb = pcall(left.GetTextColor, left)
                if okColor and not IsSecret(cr) and type(cr) == "number" then
                    r, g, b = cr, cg, cb
                end
            end

            if not hasRight and r > 0.85 and g > 0.65 and b < 0.35 then
                tinsert(yellowLines, cleaned)
            elseif not hasRight and i == numLines then
                fallbackLine = cleaned
            end
        end
    end

    tooltip:Hide()
    if #yellowLines > 0 then return table.concat(yellowLines, "\n") end
    return fallbackLine or ""
end

function Abilities:GetLiveSpellDescription(spellID)
    if type(spellID) ~= "number" or spellID <= 0 then return "" end
    local cacheKey = spellID .. ":" .. (GetLocale and GetLocale() or "enUS")
    local cached = self.descCache[cacheKey]
    if cached ~= nil then return cached end

    local desc = nil
    if C_Spell and C_Spell.GetSpellDescription then
        local ok, value = pcall(C_Spell.GetSpellDescription, spellID)
        if ok and not IsSecret(value) and type(value) == "string" then desc = strtrim(value) end
    elseif GetSpellDescription then
        local ok, value = pcall(GetSpellDescription, spellID)
        if ok and not IsSecret(value) and type(value) == "string" then desc = strtrim(value) end
    end

    if desc == nil or desc == "" then
        desc = self:ScanSpellTooltip(spellID)
    end

    desc = desc or ""
    if desc ~= "" then self.descCache[cacheKey] = desc end
    return desc
end

function Abilities:GetSpellMeta(spellID)
    if type(spellID) ~= "number" or spellID <= 0 then return nil end
    local _, _, _, castTime, _, maxRange = AzerothCompendium:GetSpellInfo(spellID)
    local parts = {}
    if type(castTime) == "number" and not IsSecret(castTime) then
        if castTime > 0 then
            local sec = castTime / 1000
            if type(SPELL_CAST_TIME_SEC) == "string" then
                tinsert(parts, format(SPELL_CAST_TIME_SEC, sec))
            else
                tinsert(parts, format("%.1f s", sec))
            end
        elseif type(SPELL_CAST_TIME_INSTANT) == "string" and SPELL_CAST_TIME_INSTANT ~= "" then
            tinsert(parts, SPELL_CAST_TIME_INSTANT)
        end
    end

    if type(maxRange) == "number" and not IsSecret(maxRange) and maxRange > 0 then
        if type(SPELL_RANGE) == "string" then
            tinsert(parts, format(SPELL_RANGE, maxRange))
        else
            tinsert(parts, maxRange .. " yd")
        end
    end

    if #parts == 0 then return nil end
    return table.concat(parts, " · ")
end

function Abilities:GetSectionTitle(section, lang)
    if type(section) ~= "table" then return "" end
    lang = lang or AzerothCompendium:GetLanguage()
    local clientLocale = GetLocale and GetLocale() or "enUS"
    local liveName = section.spellID and AzerothCompendium:GetSpellInfo(section.spellID) or nil
    if IsSecret(liveName) then liveName = nil end
    local localized = section.title and self:GetText(section.title, lang) or nil

    if lang == clientLocale then
        if type(liveName) == "string" and liveName ~= "" then return liveName end
        if type(localized) == "string" and localized ~= "" then return localized end
    else
        if type(localized) == "string" and localized ~= "" then return localized end
        if type(liveName) == "string" and liveName ~= "" then return liveName end
    end

    if section.npcID and AzerothCompendium.GetCreatureName then
        local npcName = AzerothCompendium:GetCreatureName(section.npcID)
        if type(npcName) == "string" and npcName ~= "" then return npcName end
    end

    return section.spellID and tostring(section.spellID) or ""
end

function Abilities:GetSectionIcon(section)
    if type(section) ~= "table" then return 134400 end
    if section.icon ~= nil then return section.icon end
    if section.spellID then
        local _, _, icon = AzerothCompendium:GetSpellInfo(section.spellID)
        if icon ~= nil then return icon end
    end
    return 134400
end

function Abilities:GetSectionDescription(section, lang)
    if type(section) ~= "table" then return "" end
    lang = lang or AzerothCompendium:GetLanguage()
    local clientLocale = GetLocale and GetLocale() or "enUS"
    local isGenerated = type(section.desc) == "string" and strsub(section.desc, 1, 2) == "S_"

    if section.desc and not isGenerated then
        local curated = self:GetText(section.desc, lang)
        if type(curated) == "string" and curated ~= "" then return curated end
    end

    if lang == clientLocale and section.spellID then
        local live = self:GetLiveSpellDescription(section.spellID)
        if type(live) == "string" and live ~= "" then return live end
    end

    if section.desc then
        local localized = self:GetText(section.desc, lang)
        if type(localized) == "string" and localized ~= "" then return localized end
    end

    if section.spellID then
        local live = self:GetLiveSpellDescription(section.spellID)
        if type(live) == "string" and live ~= "" then return live end
    end

    return AzerothCompendium:Trans("LID_ABILITYNODESC", lang)
end

function Abilities:GetBossSections(boss)
    if type(boss) ~= "table" then return {}, nil end
    local data = self:GetBossData(boss)
    if data and type(data.sections) == "table" and #data.sections > 0 then
        return data.sections, data.overview
    end

    local list = {}
    local seen = {}
    for _, spellID in ipairs(boss.spells or {}) do
        if not self.IGNORED_SPELLS[spellID] then
            local name = AzerothCompendium:GetSpellInfo(spellID)
            if type(name) == "string" and name ~= "" and not IsSecret(name) and not seen[name] then
                seen[name] = true
                tinsert(list, {spellID = spellID})
            end
        end
    end
    return list, data and data.overview or nil
end

function Abilities:CountSections(sections)
    local count = 0
    for _, section in ipairs(sections or {}) do
        count = count + 1
        if type(section.children) == "table" then
            count = count + self:CountSections(section.children)
        end
    end
    return count
end

function Abilities:GetSpellLink(spellID)
    if type(spellID) ~= "number" or spellID <= 0 then return nil end
    if C_Spell and C_Spell.GetSpellLink then
        local ok, link = pcall(C_Spell.GetSpellLink, spellID)
        if ok and not IsSecret(link) and type(link) == "string" and link ~= "" then return link end
    elseif GetSpellLink then
        local ok, link = pcall(GetSpellLink, spellID)
        if ok and not IsSecret(link) and type(link) == "string" and link ~= "" then return link end
    end
    return nil
end

function Abilities:SplitChatMessage(text, maxBytes)
    maxBytes = maxBytes or 245
    text = CleanText(text)
    if text == "" then return {} end
    if #text <= maxBytes then return {text} end

    local chunks = {}
    local remaining = text
    while #remaining > maxBytes do
        local cut = maxBytes
        while cut > 1 do
            local b = strbyte(remaining, cut)
            if b == 32 then break end
            cut = cut - 1
        end

        if cut <= 1 then
            cut = maxBytes
            while cut > 1 do
                local b = strbyte(remaining, cut + 1)
                if b == nil or b < 128 or b >= 192 then break end
                cut = cut - 1
            end
        end

        local part = strtrim(strsub(remaining, 1, cut))
        if part ~= "" then tinsert(chunks, part) end
        remaining = strtrim(strsub(remaining, cut + 1))
    end

    if remaining ~= "" then tinsert(chunks, remaining) end
    return chunks
end

function Abilities:FormatSectionChatLine(boss, section, lang, includeBoss, useLink)
    lang = lang or AzerothCompendium:GetChatLanguage()
    local clientLocale = GetLocale and GetLocale() or "enUS"
    local title = self:GetSectionTitle(section, lang)
    local label = title
    if useLink and lang == clientLocale and section.spellID then
        local link = self:GetSpellLink(section.spellID)
        if link then label = link end
    end

    local desc = CleanText(self:GetSectionDescription(section, lang))
    local noDesc = AzerothCompendium:Trans("LID_ABILITYNODESC", lang)
    if desc == noDesc then desc = "" end

    local prefix = ""
    if includeBoss then
        local tag = "[" .. AzerothCompendium:Trans("LID_TITLE", lang) .. "] "
        local bossName = boss and StripTitleTag(AzerothCompendium:GetBossName(boss, lang)) or ""
        prefix = bossName ~= "" and (tag .. "[" .. bossName .. "] ") or tag
    end

    if desc ~= "" then return prefix .. label .. ": " .. desc end
    return prefix .. label
end

function Abilities:FormatBossChatLines(boss, lang)
    lang = lang or AzerothCompendium:GetChatLanguage()
    local sections, overviewKey = self:GetBossSections(boss)
    local bossName = StripTitleTag(AzerothCompendium:GetBossName(boss, lang))
    local lines = {}
    local tag = "[" .. AzerothCompendium:Trans("LID_TITLE", lang) .. "] "
    local overview = overviewKey and CleanText(self:GetText(overviewKey, lang)) or ""
    if overview ~= "" then
        tinsert(lines, tag .. "[" .. bossName .. "] " .. overview)
    elseif bossName ~= "" then
        tinsert(lines, tag .. "[" .. bossName .. "] " .. AzerothCompendium:Trans("LID_ABILITIES", lang) .. ":")
    else
        tinsert(lines, tag .. AzerothCompendium:Trans("LID_ABILITIES", lang) .. ":")
    end

    local AppendSection = nil
    AppendSection = function(list, depth)
        for _, section in ipairs(list or {}) do
            local indent = depth > 0 and "  - " or "- "
            local line = indent .. self:FormatSectionChatLine(boss, section, lang, false, false)
            tinsert(lines, line)
            if type(section.children) == "table" and #section.children > 0 then
                AppendSection(section.children, depth + 1)
            end
        end
    end

    AppendSection(sections, 0)
    return lines
end

function Abilities:GetAutoChannel()
    if IsInGroup and LE_PARTY_CATEGORY_INSTANCE and IsInGroup(LE_PARTY_CATEGORY_INSTANCE) then return "INSTANCE_CHAT" end
    if IsInRaid and IsInRaid() then return "RAID" end
    if (IsInGroup and IsInGroup()) or (GetNumPartyMembers and GetNumPartyMembers() > 0) then return "PARTY" end
    return nil
end

function Abilities:GetChannelLabel(channel, lang)
    if channel == "INSTANCE_CHAT" then return AzerothCompendium:Trans("LID_CHANNEL_INSTANCE", lang) end
    if channel == "RAID" then return AzerothCompendium:Trans("LID_CHANNEL_RAID", lang) end
    if channel == "PARTY" then return AzerothCompendium:Trans("LID_CHANNEL_PARTY", lang) end
    if channel == "GUILD" then return AzerothCompendium:Trans("LID_CHANNEL_GUILD", lang) end
    if channel == "SAY" then return AzerothCompendium:Trans("LID_CHANNEL_SAY", lang) end
    if channel == "EDITBOX" then return AzerothCompendium:Trans("LID_CHANNEL_EDITBOX", lang) end
    return AzerothCompendium:Trans("LID_CHANNEL_LOCAL", lang)
end

function Abilities:InsertIntoChatBox(text)
    if type(text) ~= "string" or text == "" then return false end
    if ChatEdit_InsertLink then
        local active = ChatEdit_GetActiveWindow and ChatEdit_GetActiveWindow() or nil
        if active == nil and ChatEdit_ActivateChat and DEFAULT_CHAT_FRAME and DEFAULT_CHAT_FRAME.editBox then
            ChatEdit_ActivateChat(DEFAULT_CHAT_FRAME.editBox)
        end
        if ChatEdit_InsertLink(text) then return true end
    end

    local editBox = ChatEdit_GetActiveWindow and ChatEdit_GetActiveWindow() or (DEFAULT_CHAT_FRAME and DEFAULT_CHAT_FRAME.editBox)
    if editBox and editBox.Insert then
        if not editBox:IsShown() and ChatEdit_ActivateChat then ChatEdit_ActivateChat(editBox) end
        editBox:Insert(text)
        return true
    end
    return false
end

function Abilities:PostLines(lines, channel)
    if type(lines) ~= "table" or #lines == 0 then return false end
    if channel == "EDITBOX" then
        local joined = table.concat(lines, " | ")
        local first = self:SplitChatMessage(joined, 245)[1] or joined
        return self:InsertIntoChatBox(first)
    end

    local target = channel
    if target == nil or target == "AUTO" then
        target = self:GetAutoChannel()
        if target == nil then
            local active = ChatEdit_GetActiveWindow and ChatEdit_GetActiveWindow() or nil
            if active then
                local joined = table.concat(lines, " | ")
                local first = self:SplitChatMessage(joined, 245)[1] or joined
                return self:InsertIntoChatBox(first)
            end
        end
    end

    if target == nil then
        if DEFAULT_CHAT_FRAME and DEFAULT_CHAT_FRAME.AddMessage then
            local title = AzerothCompendium:Trans("LID_TITLE")
            local plainTag = "[" .. title .. "]"
            local coloredTag = "|cff55d2ff" .. plainTag .. "|r"
            for _, line in ipairs(lines) do
                for _, chunk in ipairs(self:SplitChatMessage(line, 245)) do
                    if strsub(chunk, 1, #plainTag) == plainTag then
                        chunk = coloredTag .. strsub(chunk, #plainTag + 1)
                    end
                    DEFAULT_CHAT_FRAME:AddMessage(chunk)
                end
            end
        end
        return true
    end

    local send = C_ChatInfo and C_ChatInfo.SendChatMessage or SendChatMessage
    if send == nil then return false end
    local sentAny = false
    for _, line in ipairs(lines) do
        for _, chunk in ipairs(self:SplitChatMessage(line, 245)) do
            local ok = pcall(send, chunk, target)
            if ok then sentAny = true end
        end
    end
    return sentAny
end

function Abilities:PostAbility(boss, section, channel)
    if boss == nil or section == nil then return false end
    local lang = AzerothCompendium:GetChatLanguage()
    local useLink = channel == "EDITBOX"
    local line = self:FormatSectionChatLine(boss, section, lang, true, useLink)
    return self:PostLines({line}, channel)
end

function Abilities:PostBoss(boss, channel)
    if boss == nil then return false end
    local lang = AzerothCompendium:GetChatLanguage()
    local lines = self:FormatBossChatLines(boss, lang)
    return self:PostLines(lines, channel)
end

function Abilities:ShowPostMenu(owner, postFunc)
    local autoChannel = self:GetAutoChannel()
    local autoLabel = self:GetChannelLabel(autoChannel)
    local entries = {
        {
            text = AzerothCompendium:Trans("LID_POSTAUTO", nil, autoLabel),
            func = function() postFunc("AUTO") end,
        },
    }
    if IsInGroup and LE_PARTY_CATEGORY_INSTANCE and IsInGroup(LE_PARTY_CATEGORY_INSTANCE) then
        tinsert(entries, {
            text = self:GetChannelLabel("INSTANCE_CHAT"),
            func = function() postFunc("INSTANCE_CHAT") end,
        })
    end
    if IsInRaid and IsInRaid() then
        tinsert(entries, {
            text = self:GetChannelLabel("RAID"),
            func = function() postFunc("RAID") end,
        })
    end
    if (IsInGroup and IsInGroup()) or (GetNumPartyMembers and GetNumPartyMembers() > 0) then
        tinsert(entries, {
            text = self:GetChannelLabel("PARTY"),
            func = function() postFunc("PARTY") end,
        })
    end
    if IsInGuild and IsInGuild() then
        tinsert(entries, {
            text = self:GetChannelLabel("GUILD"),
            func = function() postFunc("GUILD") end,
        })
    end
    tinsert(entries, {
        text = self:GetChannelLabel("SAY"),
        func = function() postFunc("SAY") end,
    })
    tinsert(entries, {
        text = self:GetChannelLabel("EDITBOX"),
        func = function() postFunc("EDITBOX") end,
    })

    if type(AzerothCompendium.LANGUAGES) == "table" then
        tinsert(entries, {divider = true})
        for _, info in ipairs(AzerothCompendium.LANGUAGES) do
            local code = info[2]
            tinsert(entries, {
                text = AzerothCompendium:Trans("LID_DUNGEONTRACKER_CHATLANG") .. ": " .. info[1],
                checked = function() return AzerothCompendium:GetChatLanguage() == code end,
                func = function()
                    if AzerothCompendium:GetChatLanguage() ~= code then AzerothCompendium:SetChatLanguage(code) end
                end,
            })
        end
    end

    AzerothCompendium:ShowContextMenu(owner, entries, "cursor")
end

function Abilities:GetChatLanguageDisplayName()
    local code = AzerothCompendium:GetChatLanguage()
    for _, info in ipairs(AzerothCompendium.LANGUAGES or {}) do
        if info[2] == code then return info[1] end
    end
    return code
end

local function CreateSectionCard(content)
    local card = CreateFrame("Frame", nil, content)
    card.header = CreateFrame("Button", nil, card)
    card.header:SetHeight(30)
    card.header:SetPoint("TOPLEFT", card, "TOPLEFT", 0, 0)
    card.header:SetPoint("TOPRIGHT", card, "TOPRIGHT", 0, 0)
    card.header:RegisterForClicks("LeftButtonUp", "RightButtonUp")

    card.accent = card.header:CreateTexture(nil, "OVERLAY")
    card.accent:SetWidth(3)
    card.accent:SetPoint("TOPLEFT", card.header, "TOPLEFT", 1, -1)
    card.accent:SetPoint("BOTTOMLEFT", card.header, "BOTTOMLEFT", 1, 1)

    card.toggle = card.header:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    card.toggle:SetWidth(16)
    card.toggle:SetPoint("LEFT", card.header, "LEFT", 6, 0)
    card.toggle:SetJustifyH("CENTER")

    card.icon = card.header:CreateTexture(nil, "ARTWORK")
    card.icon:SetSize(22, 22)
    card.icon:SetPoint("LEFT", card.toggle, "RIGHT", 2, 0)
    card.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)

    card.postBtn = CreateFrame("Button", nil, card.header)
    card.postBtn:SetSize(20, 20)
    card.postBtn:SetPoint("RIGHT", card.header, "RIGHT", -6, 0)
    card.postBtn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    card.postBtn:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIcon-Chat-Up")
    card.postBtn:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIcon-Chat-Down")
    card.postBtn:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")

    card.flags = {}
    for i = 1, 5 do
        local badge = CreateFrame("Frame", nil, card.header)
        badge:SetSize(16, 16)
        badge:EnableMouse(true)
        badge.tex = badge:CreateTexture(nil, "ARTWORK")
        badge.tex:SetAllPoints(badge)
        badge:Hide()
        badge:SetScript("OnEnter", function(sel)
            if sel.labelKey == nil then return end
            GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
            GameTooltip:SetText(AzerothCompendium:Trans(sel.labelKey), 1, 0.82, 0)
            GameTooltip:Show()
        end)
        badge:SetScript("OnLeave", function() AzerothCompendium:HideGameTooltip() end)
        card.flags[i] = badge
    end

    card.title = card.header:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    card.title:SetPoint("LEFT", card.icon, "RIGHT", 8, 0)
    card.title:SetPoint("RIGHT", card.postBtn, "LEFT", -8, 0)
    card.title:SetJustifyH("LEFT")
    card.title:SetWordWrap(false)

    card.body = CreateFrame("Frame", nil, card)
    card.body:SetPoint("TOPLEFT", card.header, "BOTTOMLEFT", 0, 1)
    card.body:SetPoint("TOPRIGHT", card.header, "BOTTOMRIGHT", 0, 1)

    card.meta = card.body:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    card.meta:SetPoint("TOPLEFT", card.body, "TOPLEFT", 10, -7)
    card.meta:SetPoint("TOPRIGHT", card.body, "TOPRIGHT", -10, -7)
    card.meta:SetJustifyH("LEFT")
    card.meta:SetWordWrap(true)

    card.desc = card.body:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    card.desc:SetPoint("TOPLEFT", card.body, "TOPLEFT", 10, -8)
    card.desc:SetPoint("TOPRIGHT", card.body, "TOPRIGHT", -10, -8)
    card.desc:SetJustifyH("LEFT")
    card.desc:SetWordWrap(true)

    return card
end

local function BindFlagBadges(card, section)
    local rightAnchor = card.postBtn
    local flagList = type(section.flags) == "table" and section.flags or {}
    local shownFlags = 0
    for f = 1, #card.flags do
        local badge = card.flags[f]
        local flagName = flagList[f]
        local def = flagName and Abilities.FLAGS[flagName] or nil
        if def then
            shownFlags = shownFlags + 1
            badge.labelKey = def.label
            badge.tex:SetTexture(def.texture)
            if def.coords then
                badge.tex:SetTexCoord(def.coords[1], def.coords[2], def.coords[3], def.coords[4])
            else
                badge.tex:SetTexCoord(0, 1, 0, 1)
            end
            badge:ClearAllPoints()
            badge:SetPoint("RIGHT", rightAnchor, "LEFT", shownFlags == 1 and -6 or -3, 0)
            badge:Show()
            rightAnchor = badge
        else
            badge.labelKey = nil
            badge:Hide()
        end
    end
    return rightAnchor
end

local function LayoutCardBody(card, section, cardWidth, palette, lang)
    ApplyFrameBackdrop(card.body, palette.bodyBg, palette.bodyBorder)
    local meta = section.spellID and Abilities:GetSpellMeta(section.spellID) or nil
    local descText = Abilities:GetSectionDescription(section, lang)
    local bodyTop = 8
    if type(meta) == "string" and meta ~= "" then
        card.meta:SetWidth(cardWidth - 20)
        card.meta:SetText(meta)
        card.meta:SetTextColor(palette.metaText[1], palette.metaText[2], palette.metaText[3], 1)
        card.meta:Show()
        local metaH = card.meta.GetStringHeight and card.meta:GetStringHeight() or 12
        if IsSecret(metaH) or type(metaH) ~= "number" or metaH < 10 then metaH = 12 end
        bodyTop = ceil(metaH) + 12
    else
        card.meta:Hide()
    end

    card.desc:ClearAllPoints()
    card.desc:SetPoint("TOPLEFT", card.body, "TOPLEFT", 10, -bodyTop)
    card.desc:SetPoint("TOPRIGHT", card.body, "TOPRIGHT", -10, -bodyTop)
    card.desc:SetWidth(cardWidth - 20)
    card.desc:SetText(descText)
    card.desc:SetTextColor(palette.bodyText[1], palette.bodyText[2], palette.bodyText[3], 1)
    local descH = card.desc.GetStringHeight and card.desc:GetStringHeight() or 18
    if IsSecret(descH) or type(descH) ~= "number" or descH < 14 then descH = 18 end
    local bodyH = bodyTop + ceil(descH) + 10
    card.body:SetHeight(bodyH)
    card.body:Show()
    return bodyH
end

local function LayoutCard(view, card, item, width, y, palette, lang)
    local section = item.section
    local indent = item.depth * 18
    local cardWidth = max(120, width - indent)
    local isCollapsed = view.collapsed[item.key] == true

    card:ClearAllPoints()
    card:SetPoint("TOPLEFT", view.content, "TOPLEFT", indent, -y)
    card:SetPoint("TOPRIGHT", view.content, "TOPRIGHT", 0, -y)
    card:Show()

    ApplyFrameBackdrop(card.header, palette.headerBg, palette.headerBorder)
    card.accent:SetColorTexture(palette.accent[1], palette.accent[2], palette.accent[3], palette.forever and 0 or 0.9)
    card.toggle:SetText(isCollapsed and "+" or "-")
    card.toggle:SetTextColor(palette.headerText[1], palette.headerText[2], palette.headerText[3], 1)
    card.icon:SetTexture(Abilities:GetSectionIcon(section))
    card.title:SetText(Abilities:GetSectionTitle(section, lang))
    card.title:SetTextColor(palette.headerText[1], palette.headerText[2], palette.headerText[3], 1)

    local rightAnchor = BindFlagBadges(card, section)
    card.title:ClearAllPoints()
    card.title:SetPoint("LEFT", card.icon, "RIGHT", 8, 0)
    card.title:SetPoint("RIGHT", rightAnchor, "LEFT", -8, 0)

    local function PostSection(channel)
        Abilities:PostAbility(view.boss, section, channel)
    end

    card.header:SetScript("OnClick", function(sel, button)
        if button == "RightButton" then
            Abilities:ShowPostMenu(sel, PostSection)
        elseif IsShiftKeyDown and IsShiftKeyDown() then
            PostSection("EDITBOX")
        else
            view.collapsed[item.key] = not view.collapsed[item.key]
            view:Layout()
        end
    end)

    card.header:SetScript("OnEnter", function(sel)
        ApplyFrameBackdrop(sel, palette.headerHover, palette.accent)
        GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
        if section.spellID then
            GameTooltip:SetSpellByID(section.spellID)
        else
            GameTooltip:SetText(Abilities:GetSectionTitle(section, lang), 1, 0.82, 0)
        end
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine(AzerothCompendium:Trans("LID_ABILITYHEADERHINT"), 0.7, 0.7, 0.7, true)
        GameTooltip:Show()
    end)

    card.header:SetScript("OnLeave", function(sel)
        ApplyFrameBackdrop(sel, palette.headerBg, palette.headerBorder)
        AzerothCompendium:HideGameTooltip()
    end)

    card.postBtn:SetScript("OnClick", function(sel, button)
        if button == "RightButton" then
            Abilities:ShowPostMenu(sel, PostSection)
        elseif IsShiftKeyDown and IsShiftKeyDown() then
            PostSection("EDITBOX")
        else
            PostSection("AUTO")
        end
    end)

    card.postBtn:SetScript("OnEnter", function(sel)
        GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
        GameTooltip:SetText(AzerothCompendium:Trans("LID_POSTABILITY"), 1, 0.82, 0)
        GameTooltip:AddLine(AzerothCompendium:Trans("LID_POSTABILITYDESC", nil, Abilities:GetChatLanguageDisplayName()), 1, 1, 1, true)
        GameTooltip:AddLine(AzerothCompendium:Trans("LID_POSTCHANNELHINT"), 0.7, 0.7, 0.7, true)
        GameTooltip:Show()
    end)

    card.postBtn:SetScript("OnLeave", function() AzerothCompendium:HideGameTooltip() end)

    local cardH = 30
    if not isCollapsed then
        cardH = cardH + LayoutCardBody(card, section, cardWidth, palette, lang) - 1
    else
        card.body:Hide()
    end

    card:SetHeight(cardH)
    return y + cardH + 6
end

function AzerothCompendium:CreateAbilityView(parent)
    local view = CreateFrame("Frame", nil, parent)
    view.data = {}
    view.collapsed = {}
    view.cards = {}
    view.boss = nil

    view.bg = view:CreateTexture(nil, "BACKGROUND", nil, -6)
    view.bg:SetAllPoints(view)
    view.bg:SetTexture("Interface\\Buttons\\WHITE8X8")

    local topBar = CreateFrame("Frame", nil, view)
    topBar:SetHeight(28)
    topBar:SetPoint("TOPLEFT", view, "TOPLEFT", 6, -4)
    topBar:SetPoint("TOPRIGHT", view, "TOPRIGHT", -6, -4)
    view.topBar = topBar

    local postBossBtn = CreateFrame("Button", nil, topBar)
    postBossBtn:SetHeight(22)
    postBossBtn:SetPoint("RIGHT", topBar, "RIGHT", 0, 0)
    postBossBtn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    postBossBtn.icon = postBossBtn:CreateTexture(nil, "ARTWORK")
    postBossBtn.icon:SetSize(16, 16)
    postBossBtn.icon:SetPoint("LEFT", postBossBtn, "LEFT", 6, 0)
    postBossBtn.icon:SetTexture("Interface\\ChatFrame\\UI-ChatIcon-Chat-Up")
    postBossBtn.label = postBossBtn:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    postBossBtn.label:SetPoint("LEFT", postBossBtn.icon, "RIGHT", 4, 0)
    postBossBtn.label:SetPoint("RIGHT", postBossBtn, "RIGHT", -8, 0)
    postBossBtn.label:SetJustifyH("LEFT")
    view.postBossBtn = postBossBtn

    local toggleAllBtn = CreateFrame("Button", nil, topBar)
    toggleAllBtn:SetSize(22, 22)
    toggleAllBtn:SetPoint("RIGHT", postBossBtn, "LEFT", -6, 0)
    toggleAllBtn.label = toggleAllBtn:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    toggleAllBtn.label:SetPoint("CENTER", toggleAllBtn, "CENTER", 0, 0)
    view.toggleAllBtn = toggleAllBtn

    local langInfo = topBar:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    langInfo:SetPoint("LEFT", topBar, "LEFT", 2, 0)
    langInfo:SetPoint("RIGHT", toggleAllBtn, "LEFT", -8, 0)
    langInfo:SetJustifyH("LEFT")
    langInfo:SetWordWrap(false)
    view.langInfo = langInfo

    local scroll = nil
    local hasModernScroll = ScrollUtil and ScrollUtil.InitScrollFrameWithScrollBar and AzerothCompendium:CheckTemplates("MinimalScrollBar")
    if hasModernScroll then
        scroll = CreateFrame("ScrollFrame", nil, view)
        scroll:SetPoint("TOPLEFT", topBar, "BOTTOMLEFT", 0, -4)
        scroll:SetPoint("BOTTOMRIGHT", view, "BOTTOMRIGHT", -18, 6)
        local bar = CreateFrame("EventFrame", nil, view, "MinimalScrollBar")
        bar:SetPoint("TOPLEFT", scroll, "TOPRIGHT", 4, -2)
        bar:SetPoint("BOTTOMLEFT", scroll, "BOTTOMRIGHT", 4, 2)
        ScrollUtil.InitScrollFrameWithScrollBar(scroll, bar)
        view.scrollBar = bar
    elseif AzerothCompendium:CheckTemplates("UIPanelScrollFrameTemplate") then
        scroll = CreateFrame("ScrollFrame", nil, view, "UIPanelScrollFrameTemplate")
        scroll:SetPoint("TOPLEFT", topBar, "BOTTOMLEFT", 0, -4)
        scroll:SetPoint("BOTTOMRIGHT", view, "BOTTOMRIGHT", -24, 6)
    else
        scroll = CreateFrame("ScrollFrame", nil, view)
        scroll:SetPoint("TOPLEFT", topBar, "BOTTOMLEFT", 0, -4)
        scroll:SetPoint("BOTTOMRIGHT", view, "BOTTOMRIGHT", -6, 6)
    end
    view.scroll = scroll

    local content = CreateFrame("Frame", nil, scroll)
    content:SetWidth(260)
    content:SetHeight(1)
    scroll:SetScrollChild(content)
    view.content = content

    scroll:EnableMouseWheel(true)
    scroll:SetScript("OnMouseWheel", function(sel, delta)
        local current = sel:GetVerticalScroll() or 0
        local maxScroll = sel:GetVerticalScrollRange() or 0
        local nextScroll = current - delta * 36
        if nextScroll < 0 then nextScroll = 0 end
        if nextScroll > maxScroll then nextScroll = maxScroll end
        sel:SetVerticalScroll(nextScroll)
    end)

    local overviewBox = CreateFrame("Frame", nil, content)
    overviewBox:SetPoint("TOPLEFT", content, "TOPLEFT", 0, 0)
    overviewBox:SetPoint("TOPRIGHT", content, "TOPRIGHT", 0, 0)
    overviewBox.text = overviewBox:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    overviewBox.text:SetPoint("TOPLEFT", overviewBox, "TOPLEFT", 10, -8)
    overviewBox.text:SetPoint("TOPRIGHT", overviewBox, "TOPRIGHT", -10, -8)
    overviewBox.text:SetJustifyH("LEFT")
    overviewBox.text:SetWordWrap(true)
    overviewBox:Hide()
    view.overviewBox = overviewBox

    local function AllCollapsed()
        if #view.flatSections == 0 then return false end
        for _, item in ipairs(view.flatSections) do
            if not view.collapsed[item.key] then return false end
        end
        return true
    end

    local function UpdateTopBar()
        local palette = GetPalette()
        local hasBoss = view.boss ~= nil and #view.flatSections > 0
        topBar:SetShown(hasBoss)
        if not hasBoss then return end

        local postLabel = AzerothCompendium:Trans("LID_POSTBOSS")
        postBossBtn.label:SetText(postLabel)
        postBossBtn.label:SetTextColor(palette.buttonText[1], palette.buttonText[2], palette.buttonText[3], 1)
        local labelWidth = postBossBtn.label.GetStringWidth and postBossBtn.label:GetStringWidth() or 80
        if IsSecret(labelWidth) or type(labelWidth) ~= "number" or labelWidth < 30 then labelWidth = 80 end
        postBossBtn:SetWidth(labelWidth + 34)
        ApplyFrameBackdrop(postBossBtn, palette.buttonBg, palette.headerBorder)

        local allCol = AllCollapsed()
        toggleAllBtn.label:SetText(allCol and "+" or "-")
        toggleAllBtn.label:SetTextColor(palette.buttonText[1], palette.buttonText[2], palette.buttonText[3], 1)
        ApplyFrameBackdrop(toggleAllBtn, palette.buttonBg, palette.headerBorder)

        local chatLangName = Abilities:GetChatLanguageDisplayName()
        local autoChannel = Abilities:GetAutoChannel()
        local channelName = Abilities:GetChannelLabel(autoChannel)
        langInfo:SetText(channelName .. " · " .. chatLangName)
        langInfo:SetTextColor(palette.metaText[1], palette.metaText[2], palette.metaText[3], 1)
    end

    postBossBtn:SetScript("OnClick", function(sel, button)
        if view.boss == nil then return end
        if button == "RightButton" then
            Abilities:ShowPostMenu(sel, function(channel) Abilities:PostBoss(view.boss, channel) end)
        elseif IsShiftKeyDown and IsShiftKeyDown() then
            Abilities:PostBoss(view.boss, "EDITBOX")
        else
            Abilities:PostBoss(view.boss, "AUTO")
        end
    end)

    postBossBtn:SetScript("OnEnter", function(sel)
        local palette = GetPalette()
        ApplyFrameBackdrop(sel, palette.buttonHover, palette.accent)
        GameTooltip:SetOwner(sel, "ANCHOR_TOP")
        GameTooltip:SetText(AzerothCompendium:Trans("LID_POSTBOSS"), 1, 0.82, 0)
        GameTooltip:AddLine(AzerothCompendium:Trans("LID_POSTBOSSDESC", nil, Abilities:GetChatLanguageDisplayName()), 1, 1, 1, true)
        GameTooltip:AddLine(AzerothCompendium:Trans("LID_POSTCHANNELHINT"), 0.7, 0.7, 0.7, true)
        GameTooltip:Show()
    end)

    postBossBtn:SetScript("OnLeave", function(sel)
        local palette = GetPalette()
        ApplyFrameBackdrop(sel, palette.buttonBg, palette.headerBorder)
        AzerothCompendium:HideGameTooltip()
    end)

    toggleAllBtn:SetScript("OnClick", function()
        local collapse = not AllCollapsed()
        for _, item in ipairs(view.flatSections) do
            view.collapsed[item.key] = collapse
        end
        view:Layout()
    end)

    toggleAllBtn:SetScript("OnEnter", function(sel)
        local palette = GetPalette()
        ApplyFrameBackdrop(sel, palette.buttonHover, palette.accent)
        GameTooltip:SetOwner(sel, "ANCHOR_TOP")
        GameTooltip:SetText(AzerothCompendium:Trans(AllCollapsed() and "LID_EXPANDALL" or "LID_COLLAPSEALL"), 1, 0.82, 0)
        GameTooltip:Show()
    end)

    toggleAllBtn:SetScript("OnLeave", function(sel)
        local palette = GetPalette()
        ApplyFrameBackdrop(sel, palette.buttonBg, palette.headerBorder)
        AzerothCompendium:HideGameTooltip()
    end)

    local function FlattenSections(sections, depth, prefix, parentKey, out)
        for index, section in ipairs(sections or {}) do
            local key = prefix .. index .. ":" .. (section.spellID or section.title or section.npcID or index)
            tinsert(out, {
                section = section,
                depth = depth,
                key = key,
                parentKey = parentKey,
            })
            if type(section.children) == "table" and #section.children > 0 then
                FlattenSections(section.children, depth + 1, key .. "/", key, out)
            end
        end
    end

    local function IsHiddenByAncestor(item, byKey)
        local p = item.parentKey
        while p ~= nil do
            if view.collapsed[p] then return true end
            local parentItem = byKey[p]
            p = parentItem and parentItem.parentKey or nil
        end
        return false
    end

    function view:Layout()
        local palette = GetPalette()
        view.bg:SetVertexColor(palette.bg[1], palette.bg[2], palette.bg[3], palette.bg[4] or 1)
        UpdateTopBar()

        local width = scroll.GetWidth and scroll:GetWidth() or 0
        if IsSecret(width) or type(width) ~= "number" or width < 80 then width = 260 end
        content:SetWidth(width)

        local y = 0
        local lang = AzerothCompendium:GetLanguage()
        local overview = view.overviewKey and Abilities:GetText(view.overviewKey, lang) or nil
        if type(overview) == "string" and overview ~= "" then
            overviewBox:ClearAllPoints()
            overviewBox:SetPoint("TOPLEFT", content, "TOPLEFT", 0, -y)
            overviewBox:SetPoint("TOPRIGHT", content, "TOPRIGHT", 0, -y)
            ApplyFrameBackdrop(overviewBox, palette.overviewBg, palette.overviewBorder)
            overviewBox.text:SetWidth(width - 20)
            overviewBox.text:SetText(overview)
            overviewBox.text:SetTextColor(palette.overviewText[1], palette.overviewText[2], palette.overviewText[3], 1)
            local textH = overviewBox.text.GetStringHeight and overviewBox.text:GetStringHeight() or 28
            if IsSecret(textH) or type(textH) ~= "number" or textH < 14 then textH = 28 end
            local boxH = ceil(textH) + 16
            overviewBox:SetHeight(boxH)
            overviewBox:Show()
            y = y + boxH + 8
        else
            overviewBox:Hide()
        end

        local byKey = {}
        for _, item in ipairs(view.flatSections) do
            byKey[item.key] = item
        end

        for i, item in ipairs(view.flatSections) do
            local card = view.cards[i]
            if card == nil then
                card = CreateSectionCard(content)
                view.cards[i] = card
            end

            if IsHiddenByAncestor(item, byKey) then
                card:Hide()
            else
                y = LayoutCard(view, card, item, width, y, palette, lang)
            end
        end

        for i = #view.flatSections + 1, #view.cards do
            view.cards[i]:Hide()
        end

        content:SetHeight(max(1, y))
    end

    view.flatSections = {}

    function view:SetBoss(boss, keepScroll)
        local changed = view.boss ~= boss
        view.boss = boss
        if changed then view.collapsed = {} end

        local sections, overviewKey = Abilities:GetBossSections(boss)
        view.overviewKey = overviewKey
        view.flatSections = {}
        FlattenSections(sections, 0, "", nil, view.flatSections)
        view.data = view.flatSections

        if not keepScroll and scroll.SetVerticalScroll then scroll:SetVerticalScroll(0) end
        view:Layout()
        return #view.flatSections
    end

    scroll:SetScript("OnSizeChanged", function()
        if view:IsShown() then view:Layout() end
    end)

    view:SetScript("OnShow", function()
        view:Layout()
    end)

    tinsert(Abilities.views, view)
    return view
end

function Abilities:RefreshAll()
    for _, view in ipairs(self.views) do
        if view.boss ~= nil and view:IsShown() then view:Layout() end
    end
end
