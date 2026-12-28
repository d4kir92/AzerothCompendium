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

RareAlert.baseEvents = {"PLAYER_LOGIN", "PLAYER_ENTERING_WORLD", "ZONE_CHANGED_NEW_AREA", "PLAYER_REGEN_ENABLED"}
RareAlert.scanEvents = {"NAME_PLATE_UNIT_ADDED", "UPDATE_MOUSEOVER_UNIT", "PLAYER_TARGET_CHANGED", "PLAYER_FOCUS_CHANGED"}
RareAlert.shownEvents = {"UNIT_HEALTH", "UNIT_PORTRAIT_UPDATE", "PORTRAITS_UPDATED", "UNIT_NAME_UPDATE"}
RareAlert.scanEventsActive = false
RareAlert.shownEventsActive = false

function RareAlert:IsEnabledHere()
    local inInstance = self.inInstance
    if inInstance == nil then inInstance = IsInInstance ~= nil and IsInInstance() == true end
    if inInstance then return AzerothCompendium:GetConfig("RAREALERT_DUNGEON", true) == true end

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
    local tracker = AzerothCompendium.DungeonTracker
    local run = tracker and tracker:GetRun()
    local checkKilled = run ~= nil and tracker:IsCurrentInstance(run)
    local all, alive = {}, {}
    for npcID, info in pairs(self.watch) do
        if info.boss and AzerothCompendium:GetBossLevel(info.boss) == level then
            tinsert(all, npcID)
            if not checkKilled or not tracker:IsKilled(run, info.boss) then tinsert(alive, npcID) end
        end
    end

    local candidates = #alive > 0 and alive or all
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
    if self.shownKey == nil and not self:IsEnabledHere() and next(self.pending) == nil then return end
    for _, unit in ipairs(self.scanUnits) do
        if not self:RefreshShown(unit) then self:CheckUnit(unit) end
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
    if frame == nil or self:InCombat() then return end
    local pos = AzerothCompendium:GetConfig("RAREALERTPOS", nil)
    frame:ClearAllPoints()
    if type(pos) == "table" and pos[1] and pos[2] then
        frame:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", pos[1], pos[2])
    else
        frame:SetPoint("TOP", UIParent, "TOP", 0, -180)
    end
end

function RareAlert:StartDrag(frame)
    frame = frame or self.frame
    if frame == nil or self:InCombat() then return end
    self.isMoving = true
    self.stopMovingAfterCombat = nil
    frame:StartMoving()
end

function RareAlert:StopDrag(frame)
    frame = frame or self.frame
    if frame == nil then return end
    if self:InCombat() then
        if self.isMoving then self.stopMovingAfterCombat = true end

        return
    end

    if not self.isMoving then return end
    self.isMoving = nil
    self.stopMovingAfterCombat = nil
    frame:StopMovingOrSizing()
    self:SavePosition()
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
    frame:SetScript("OnDragStart", function(sel) RareAlert:StartDrag(sel) end)
    frame:SetScript("OnDragStop", function(sel) RareAlert:StopDrag(sel) end)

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
    if name ~= nil then
        frame.name:SetFontObject("GameFontHighlightLarge")
        frame.name:SetWordWrap(false)
        if frame.name.SetMaxLines then frame.name:SetMaxLines(1) end
        if pcall(frame.name.SetText, frame.name, name) then return end
    end

    local list = type(names) == "table" and #names > 1
    frame.name:SetFontObject(list and "GameFontHighlight" or "GameFontHighlightLarge")
    frame.name:SetWordWrap(list)
    if frame.name.SetMaxLines then frame.name:SetMaxLines(list and 2 or 1) end
    if list then
        frame.name:SetText(table.concat(names, ", "))
    else
        frame.name:SetText("")
    end
end

function RareAlert:GetUnitPriority(unit)
    if unit == "target" then return 3 end
    if unit == "focus" or unit == "mouseover" then return 2 end
    if type(unit) == "string" then return 1 end

    return 0
end

function RareAlert:ApplyPortrait(frame, unit, boss, preserveExisting)
    if boss and boss.model and SetPortraitTextureFromCreatureDisplayID and pcall(SetPortraitTextureFromCreatureDisplayID, frame.rarePortrait, boss.model) then
        self.shownPortraitFixed = true
        self.shownPortraitApplied = true
        self.shownPortraitPriority = 4

        return true
    end

    local priority = self:GetUnitPriority(unit)
    if unit ~= nil and UnitExists(unit) and SetPortraitTexture and (not preserveExisting or not self.shownPortraitApplied or priority >= (self.shownPortraitPriority or 0)) then
        local visible = UnitIsVisible == nil or UnitIsVisible(unit)
        if (IsSecret(visible) or visible) and pcall(SetPortraitTexture, frame.rarePortrait, unit) then
            self.shownPortraitApplied = true
            self.shownPortraitPriority = priority
            self.shownUnit = unit

            return true
        end
    end

    if not preserveExisting then
        frame.rarePortrait:SetTexture(self.config.fallback)
        self.shownPortraitApplied = false
        self.shownPortraitPriority = 0
    end

    return false
end

function RareAlert:SchedulePortraitRetry(key)
    if self.shownPortraitFixed or self.retryScheduled or C_Timer == nil or C_Timer.After == nil then return end
    self.retryScheduled = true
    C_Timer.After(0.25, function()
        RareAlert.retryScheduled = nil
        if RareAlert.shownKey == key and not RareAlert.shownPortraitFixed then RareAlert:RefreshShownFromScan() end
    end)
end

function RareAlert:IsBossInCandidates(boss, candidates)
    if type(boss) ~= "table" or type(candidates) ~= "table" then return false end
    for _, candidate in ipairs(candidates) do
        if candidate == boss then return true end
        if type(boss.npcs) == "table" and type(candidate.npcs) == "table" then
            for _, id in ipairs(boss.npcs) do
                for _, cid in ipairs(candidate.npcs) do
                    if id == cid then return true end
                end
            end
        end
    end

    return false
end

function RareAlert:MatchesShown(key, info)
    if self.shownKey == nil or key == nil then return false, false end
    if key == self.shownKey then return true, false end
    if type(self.shownKey) == "string" and strsub(self.shownKey, 1, 5) == "rare:" and type(info) == "table" and self:IsBossInCandidates(info.boss, self.shownCandidates) then return true, true end

    return false, false
end

function RareAlert:RefreshShown(unit)
    if self.shownKey == nil or self.frame == nil or not self.frame:IsShown() or unit == nil then return false end
    local exists = UnitExists(unit)
    if IsSecret(exists) or not exists then return false end
    local dead = UnitIsDead(unit)
    if IsSecret(dead) or dead then return false end
    local key, info = self:IdentifyUnit(unit)
    local matched, upgraded = self:MatchesShown(key, info)
    if not matched then return false end
    if upgraded then
        self.shownKey = key
        self.seen[key] = true
        if info.boss then
            self.shownBoss = info.boss
            self.shownCandidates = nil
            self.shownNames = {}
        end
    end

    local boss = (info and info.boss) or self.shownBoss
    if not self.shownPortraitFixed then self:ApplyPortrait(self.frame, unit, boss, self.shownPortraitApplied) end
    local name = self:GetUnitName(unit, info or {})
    if name ~= nil then self:SetDisplayName(self.frame, name, self.shownNames or {}) end
    if upgraded and not self:InCombat() and name ~= nil then
        local targetable = self:ApplyTargetMacros(self.frame, unit, name, self.shownNames or {})
        self.frame.target:SetShown(targetable)
        self.frame.mark:SetShown(targetable)
    end

    return true
end

function RareAlert:RefreshShownFromScan()
    if self.shownKey == nil or self.frame == nil or not self.frame:IsShown() then return end
    for _, unit in ipairs(self.scanUnits) do
        if self:RefreshShown(unit) then return end
    end
end

function RareAlert:CheckDeath(unit)
    if self.shownKey == nil or self.frame == nil or not self.frame:IsShown() or unit == nil then return end
    local exists = UnitExists(unit)
    if IsSecret(exists) or not exists then return end
    local dead = UnitIsDead(unit)
    if IsSecret(dead) or not dead then return end
    local key, info = self:IdentifyUnit(unit)
    if self:MatchesShown(key, info) then
        local shownKey = self.shownKey
        self:Hide()
        if type(shownKey) == "string" and strsub(shownKey, 1, 5) == "rare:" then self.seen[shownKey] = nil end
    end
end

function RareAlert:Show(unit, name, boss, candidates, key)
    if self:InCombat() then return end
    local frame = self:CreateFrame()
    local names = self:GetCandidateNames(candidates)
    if #names == 1 then names = {} end
    self.shownKey = key
    self.shownBoss = boss
    self.shownCandidates = candidates
    self.shownNames = names
    self.shownUnit = unit
    self.shownPortraitFixed = false
    self.shownPortraitApplied = false
    self.shownPortraitPriority = 0
    self:SetDisplayName(frame, name, names)
    frame.target:SetText(AzerothCompendium:Trans("LID_RARETARGET"))
    self:ApplyPortrait(frame, unit, boss, false)
    if not self.shownPortraitFixed then self:SchedulePortraitRetry(key) end
    local targetable = self:ApplyTargetMacros(frame, unit, name, names)
    frame.target:SetShown(targetable)
    frame.mark:SetShown(targetable)
    frame:Show()
    self:SyncEvents()
    if PlaySound and SOUNDKIT and SOUNDKIT.RAID_WARNING then pcall(PlaySound, SOUNDKIT.RAID_WARNING, "Master") end
end

function RareAlert:Hide()
    self.shownKey = nil
    self.shownBoss = nil
    self.shownCandidates = nil
    self.shownNames = nil
    self.shownUnit = nil
    self.shownPortraitFixed = false
    self.shownPortraitApplied = false
    self.shownPortraitPriority = 0
    self:SyncEvents()
    if self.frame == nil then return end
    if self:InCombat() then
        self.hideAfterCombat = true

        return
    end

    if self.isMoving then
        self.isMoving = nil
        self.stopMovingAfterCombat = nil
        self.frame:StopMovingOrSizing()
    end

    self.frame:Hide()
end

function RareAlert:HandleUnit(unit)
    self:CheckDeath(unit)
    if not self:RefreshShown(unit) then self:CheckUnit(unit) end
end

function RareAlert:SyncEvents()
    local frame = self.eventFrame
    if frame == nil then return end
    local wantShown = self.shownKey ~= nil
    local wantScan = wantShown or self:IsEnabledHere()
    if wantScan ~= self.scanEventsActive then
        self.scanEventsActive = wantScan
        local fn = wantScan and frame.RegisterEvent or frame.UnregisterEvent
        for _, event in ipairs(self.scanEvents) do
            pcall(fn, frame, event)
        end
    end

    if wantShown ~= self.shownEventsActive then
        self.shownEventsActive = wantShown
        local fn = wantShown and frame.RegisterEvent or frame.UnregisterEvent
        for _, event in ipairs(self.shownEvents) do
            pcall(fn, frame, event)
        end
    end
end

function RareAlert:OnEvent(event, ...)
    if event == "PLAYER_LOGIN" then
        self.inInstance = IsInInstance ~= nil and IsInInstance() == true
        self:SyncEvents()

        return
    elseif event == "UNIT_HEALTH" then
        self:CheckDeath(...)
    elseif event == "NAME_PLATE_UNIT_ADDED" then
        self:HandleUnit(...)
    elseif event == "UPDATE_MOUSEOVER_UNIT" then
        self:HandleUnit("mouseover")
    elseif event == "PLAYER_TARGET_CHANGED" then
        self:HandleUnit("target")
    elseif event == "PLAYER_FOCUS_CHANGED" then
        self:HandleUnit("focus")
    elseif event == "UNIT_PORTRAIT_UPDATE" or event == "UNIT_NAME_UPDATE" then
        self:RefreshShown(...)
    elseif event == "PORTRAITS_UPDATED" then
        if self.shownKey ~= nil and not self.shownPortraitFixed then self:RefreshShownFromScan() end
    elseif event == "PLAYER_ENTERING_WORLD" or event == "ZONE_CHANGED_NEW_AREA" then
        self.inInstance = IsInInstance ~= nil and IsInInstance() == true
        self.watch = nil
        wipe(self.seen)
        wipe(self.pending)
        self:SyncEvents()
    elseif event == "PLAYER_REGEN_ENABLED" then
        if self.stopMovingAfterCombat then self:StopDrag(self.frame) end
        if self.hideAfterCombat then
            self.hideAfterCombat = nil
            self:Hide()
        end

        self:Rescan()
    end
end

RareAlert.eventFrame = CreateFrame("Frame")
for _, event in ipairs(RareAlert.baseEvents) do
    pcall(RareAlert.eventFrame.RegisterEvent, RareAlert.eventFrame, event)
end

RareAlert.eventFrame:SetScript("OnEvent", AzerothCompendium.ProfileEvent("rarealert OnEvent", function(_, event, ...) RareAlert:OnEvent(event, ...) end))
if AzerothCompendium.ProfileTable ~= nil then AzerothCompendium.ProfileTable("RareAlert", RareAlert) end
