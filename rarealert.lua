local _, AzerothCompendium = ...
local _, _, CreateFrame = AzerothCompendium.TraceEnv("rarealert")
local RareAlert = {}
AzerothCompendium.RareAlert = RareAlert
_G["D4RareAlertOwner"] = "AzerothCompendium"
_G["D4RareAlertTest"] = function()
    RareAlert:Show(nil, "Witherfang", nil, nil, "test")
end
RareAlert.config = {
    width = 250,
    height = 100,
    top = 40,
    portrait = 46,
    macroLimit = 255,
    markLine = "/tm !8",
    skull = "Interface\\TargetingFrame\\UI-RaidTargetingIcon_8",
    fallback = "Interface\\Icons\\INV_Misc_QuestionMark",
}

RareAlert.rareClassifications = {
    rare = true,
    rareelite = true,
}

RareAlert.seen = {}
RareAlert.pending = {}
RareAlert.scanUnits = {"target", "mouseover", "focus"}
for index = 1, 40 do
    tinsert(RareAlert.scanUnits, "nameplate" .. index)
end

local function IsSecret(value)
    return issecretvalue ~= nil and issecretvalue(value)
end

function RareAlert:InCombat()
    return InCombatLockdown ~= nil and InCombatLockdown()
end

function RareAlert:GetNpcID(guid)
    if type(guid) ~= "string" or IsSecret(guid) then return nil end
    local unitType, _, _, _, _, npcID = strsplit("-", guid)
    if unitType ~= "Creature" and unitType ~= "Vehicle" then return nil end

    return tonumber(npcID)
end

function RareAlert:RebuildWatch()
    local watch = {}
    local tracker = AzerothCompendium.DungeonTracker
    local run = tracker and tracker:GetRun()
    self.watchInstance = tracker and tracker.instanceID
    if run ~= nil and tracker:IsCurrentInstance(run) then
        local _, rares = tracker:GetBosses(run)
        for _, entry in ipairs(rares or {}) do
            local npcs = entry.boss and entry.boss.npcs
            if type(npcs) == "table" then
                for _, npcID in ipairs(npcs) do
                    watch[npcID] = {
                        boss = entry.boss
                    }
                end
            end
        end
    end

    self.watch = watch
end

function RareAlert:IsEnabledHere()
    if IsInInstance() then return AzerothCompendium:GetConfig("RAREALERT_DUNGEON", true) == true end

    return AzerothCompendium:GetConfig("RAREALERT_WORLD", false) == true
end

function RareAlert:GetRareClassification(unit)
    local classification = UnitClassification(unit)
    if IsSecret(classification) then return nil end
    if self.rareClassifications[classification] then return classification end

    return nil
end

function RareAlert:MatchWatchByLevel(unit)
    local level = UnitLevel(unit)
    if IsSecret(level) then return nil, nil end
    local candidates = {}
    for npcID, info in pairs(self.watch) do
        if info.boss and AzerothCompendium:GetBossLevel(info.boss) == level then tinsert(candidates, npcID) end
    end

    sort(candidates)

    return #candidates == 1 and candidates[1] or nil, level, candidates
end

function RareAlert:IdentifySecretUnit(unit)
    local classification = self:GetRareClassification(unit)
    if classification == nil then return nil end
    local match, level, candidates = self:MatchWatchByLevel(unit)
    if match ~= nil then return "npc:" .. match, self.watch[match] end
    local bosses = {}
    for _, npcID in ipairs(candidates or {}) do
        tinsert(bosses, self.watch[npcID].boss)
    end

    return "rare:" .. classification .. ":" .. tostring(level), {
        candidates = bosses
    }
end

function RareAlert:IdentifyUnit(unit)
    local tracker = AzerothCompendium.DungeonTracker
    if self.watch == nil or (tracker and tracker.instanceID ~= self.watchInstance) then self:RebuildWatch() end
    local guid = UnitGUID(unit)
    if IsSecret(guid) then return self:IdentifySecretUnit(unit) end
    if type(guid) ~= "string" then return nil end
    local npcID = self:GetNpcID(guid)
    if npcID == nil then return nil end
    local info = self.watch[npcID]
    if info == nil then
        if self:GetRareClassification(unit) == nil then return nil end
        info = {}
    end

    return guid, info
end

function RareAlert:GetUnitName(unit, info)
    local name = UnitName(unit)
    if IsSecret(name) then
        if info.boss then return AzerothCompendium:GetBossName(info.boss) end

        return name
    end

    if type(name) ~= "string" or name == "" then return nil end

    return name
end

function RareAlert:CheckUnit(unit)
    if unit == nil or not self:IsEnabledHere() then return end
    local exists = UnitExists(unit)
    if IsSecret(exists) or not exists then return end
    local key, info = self:IdentifyUnit(unit)
    if key == nil or self.seen[key] then return end
    local combat = self:InCombat()
    if combat and self.pending[key] then return end
    local dead = UnitIsDead(unit)
    if IsSecret(dead) or dead then return end
    local name = self:GetUnitName(unit, info)
    if name == nil then return end
    if combat then
        self.pending[key] = {
            name = name,
            boss = info.boss,
            candidates = info.candidates
        }

        self:Announce(not IsSecret(name) and name or nil)

        return
    end

    self.seen[key] = true
    self.pending[key] = nil
    self:Show(unit, name, info.boss, info.candidates, key)
end

function RareAlert:Announce(name)
    local text = AzerothCompendium:Trans("LID_RAREALERT")
    if name ~= nil then text = text .. " " .. name end
    if RaidNotice_AddMessage ~= nil and RaidWarningFrame ~= nil then pcall(RaidNotice_AddMessage, RaidWarningFrame, text, ChatTypeInfo and ChatTypeInfo["RAID_WARNING"]) end
    if PlaySound and SOUNDKIT and SOUNDKIT.RAID_WARNING then pcall(PlaySound, SOUNDKIT.RAID_WARNING, "Master") end
end

function RareAlert:Rescan()
    for _, unit in ipairs(self.scanUnits) do
        self:CheckUnit(unit)
    end

    for key, entry in pairs(self.pending) do
        self.pending[key] = nil
        if not self.seen[key] then
            self.seen[key] = true
            self:Show(nil, entry.name, entry.boss, entry.candidates, key)
        end
    end
end

function RareAlert:SavePosition()
    local frame = self.frame
    local left, top = frame:GetLeft(), frame:GetTop()
    if left == nil or top == nil then return end
    AzerothCompendium:SetConfig("RAREALERTPOS", {left, top})
end

function RareAlert:RestorePosition()
    local frame = self.frame
    local pos = AzerothCompendium:GetConfig("RAREALERTPOS", nil)
    frame:ClearAllPoints()
    if type(pos) == "table" and pos[1] and pos[2] then
        frame:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", pos[1], pos[2])
    else
        frame:SetPoint("TOP", UIParent, "TOP", 0, -180)
    end
end

function RareAlert:CreateSecureButton(parent, width, height, template)
    local button = CreateFrame("Button", nil, parent, template)
    button:SetSize(width, height)
    button:RegisterForClicks("AnyUp", "AnyDown")
    button:SetAttribute("type", "macro")

    return button
end

function RareAlert:CreateFrame()
    if self.frame then return self.frame end
    local c = self.config
    local frame = AzerothCompendium:CreateCompendiumDialog("AzerothCompendiumRareAlert", AzerothCompendium:Trans("LID_RAREALERT"))
    if ButtonFrameTemplate_HidePortrait then pcall(ButtonFrameTemplate_HidePortrait, frame) end
    if type(frame.Inset) == "table" then frame.Inset:Hide() end
    frame:SetSize(c.width, c.height)
    frame:SetFrameStrata("HIGH")
    frame:SetMovable(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", function(sel) sel:StartMoving() end)
    frame:SetScript("OnDragStop", function(sel)
        sel:StopMovingOrSizing()
        RareAlert:SavePosition()
    end)

    if frame.CloseButton then frame.CloseButton:SetScript("OnClick", function() RareAlert:Hide() end) end
    frame.rarePortrait = frame:CreateTexture(nil, "ARTWORK")
    frame.rarePortrait:SetSize(c.portrait, c.portrait)
    frame.rarePortrait:SetPoint("TOPLEFT", frame, "TOPLEFT", 14, -c.top)
    if frame.CreateMaskTexture and frame.rarePortrait.AddMaskTexture then
        local mask = frame:CreateMaskTexture()
        mask:SetAllPoints(frame.rarePortrait)
        mask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        frame.rarePortrait:AddMaskTexture(mask)
    end

    frame.name = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
    frame.name:SetPoint("TOPLEFT", frame.rarePortrait, "TOPRIGHT", 10, -2)
    frame.name:SetPoint("RIGHT", frame, "RIGHT", -12, 0)
    frame.name:SetJustifyH("LEFT")
    frame.name:SetWordWrap(false)
    frame.target = self:CreateSecureButton(frame, 100, 22, "SecureActionButtonTemplate,UIPanelButtonTemplate")
    frame.target:SetPoint("TOPLEFT", frame, "TOPLEFT", 24 + c.portrait, 22 - c.top - c.portrait)
    frame.mark = self:CreateSecureButton(frame, 22, 22, "SecureActionButtonTemplate")
    frame.mark:SetPoint("LEFT", frame.target, "RIGHT", 6, 0)
    frame.mark.icon = frame.mark:CreateTexture(nil, "ARTWORK")
    frame.mark.icon:SetAllPoints()
    frame.mark.icon:SetTexture(c.skull)
    frame.mark:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
    frame.mark:SetScript("OnEnter", function(sel)
        GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
        GameTooltip:SetText(AzerothCompendium:Trans("LID_RAREMARK"))
        GameTooltip:Show()
    end)

    frame.mark:SetScript("OnLeave", function() AzerothCompendium:HideGameTooltip() end)
    frame:Hide()
    self.frame = frame
    self:RestorePosition()

    return frame
end

function RareAlert:GetCandidateNames(candidates)
    local names = {}
    for _, boss in ipairs(type(candidates) == "table" and candidates or {}) do
        local name = (AzerothCompendium:GetBossName(boss) or ""):gsub("%s*<.->", "")
        name = strtrim(name)
        if name ~= "" then tinsert(names, name) end
    end

    return names
end

function RareAlert:BuildCandidateMacros(names)
    local limit = self.config.macroLimit
    local target, mark = {}, {"/cleartarget"}
    local targetLength, markLength = -1, #mark[1]
    for _, name in ipairs(names) do
        local line = "/target " .. name
        local markAdd = #line + #self.config.markLine + 2
        if targetLength + #line + 1 > limit or markLength + markAdd > limit then break end
        tinsert(target, line)
        tinsert(mark, line)
        tinsert(mark, self.config.markLine)
        targetLength = targetLength + #line + 1
        markLength = markLength + markAdd
    end

    if #target == 0 then return nil end

    return table.concat(target, "\n"), table.concat(mark, "\n")
end

function RareAlert:SetTargetMacros(frame, target, mark)
    frame.target:SetAttribute("macrotext", target)
    frame.mark:SetAttribute("macrotext", mark or target .. "\n" .. self.config.markLine)
end

function RareAlert:ApplyTargetMacros(frame, unit, name, names)
    if #names > 0 then
        self:SetTargetMacros(frame, self:BuildCandidateMacros(names))

        return true
    end

    if not IsSecret(name) then
        self:SetTargetMacros(frame, "/target " .. name)

        return true
    end

    if unit ~= nil and unit ~= "mouseover" then
        self:SetTargetMacros(frame, "/target " .. unit)

        return true
    end

    return false
end

function RareAlert:SetDisplayName(frame, name, names)
    local list = #names > 1
    frame.name:SetFontObject(list and "GameFontHighlight" or "GameFontHighlightLarge")
    frame.name:SetWordWrap(list)
    if frame.name.SetMaxLines then frame.name:SetMaxLines(list and 2 or 1) end
    if list then
        frame.name:SetText(table.concat(names, ", "))
    elseif not pcall(frame.name.SetText, frame.name, name) then
        frame.name:SetText("")
    end
end

function RareAlert:CheckDeath(unit)
    if self.shownKey == nil or self.frame == nil or not self.frame:IsShown() or unit == nil then return end
    local exists = UnitExists(unit)
    if IsSecret(exists) or not exists then return end
    local dead = UnitIsDead(unit)
    if IsSecret(dead) or not dead then return end
    if self:IdentifyUnit(unit) == self.shownKey then self:Hide() end
end

function RareAlert:Show(unit, name, boss, candidates, key)
    if self:InCombat() then return end
    local frame = self:CreateFrame()
    local names = self:GetCandidateNames(candidates)
    if #names == 1 then names = {} end
    self.shownKey = key
    self:SetDisplayName(frame, name, names)
    frame.target:SetText(AzerothCompendium:Trans("LID_RARETARGET"))
    local applied = false
    if boss and boss.model and SetPortraitTextureFromCreatureDisplayID then applied = pcall(SetPortraitTextureFromCreatureDisplayID, frame.rarePortrait, boss.model) end
    if not applied and SetPortraitTexture then applied = pcall(SetPortraitTexture, frame.rarePortrait, unit) end
    if not applied then frame.rarePortrait:SetTexture(self.config.fallback) end
    local targetable = self:ApplyTargetMacros(frame, unit, name, names)
    frame.target:SetShown(targetable)
    frame.mark:SetShown(targetable)
    frame:Show()
    if PlaySound and SOUNDKIT and SOUNDKIT.RAID_WARNING then pcall(PlaySound, SOUNDKIT.RAID_WARNING, "Master") end
end

function RareAlert:Hide()
    if self.frame == nil then return end
    self.shownKey = nil
    if self:InCombat() then
        self.hideAfterCombat = true

        return
    end

    self.frame:Hide()
end

function RareAlert:OnEvent(event, ...)
    if event == "UNIT_HEALTH" then
        self:CheckDeath(...)
    elseif event == "NAME_PLATE_UNIT_ADDED" then
        self:CheckDeath(...)
        self:CheckUnit(...)
    elseif event == "UPDATE_MOUSEOVER_UNIT" then
        self:CheckDeath("mouseover")
        self:CheckUnit("mouseover")
    elseif event == "PLAYER_TARGET_CHANGED" then
        self:CheckDeath("target")
        self:CheckUnit("target")
    elseif event == "PLAYER_ENTERING_WORLD" or event == "ZONE_CHANGED_NEW_AREA" then
        self.watch = nil
        wipe(self.seen)
        wipe(self.pending)
    elseif event == "PLAYER_REGEN_ENABLED" then
        if self.hideAfterCombat then
            self.hideAfterCombat = nil
            self:Hide()
        end

        self:Rescan()
    end
end

RareAlert.eventFrame = CreateFrame("Frame")
for _, event in ipairs({"UNIT_HEALTH", "NAME_PLATE_UNIT_ADDED", "UPDATE_MOUSEOVER_UNIT", "PLAYER_TARGET_CHANGED", "PLAYER_ENTERING_WORLD", "ZONE_CHANGED_NEW_AREA", "PLAYER_REGEN_ENABLED"}) do
    pcall(RareAlert.eventFrame.RegisterEvent, RareAlert.eventFrame, event)
end

RareAlert.eventFrame:SetScript("OnEvent", AzerothCompendium.ProfileEvent("rarealert OnEvent", function(_, event, ...) RareAlert:OnEvent(event, ...) end))
