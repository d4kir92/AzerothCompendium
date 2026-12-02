local _, AzerothCompendium = ...
local _, _, CreateFrame = AzerothCompendium.TraceEnv("rarealert")
local RareAlert = {}
AzerothCompendium.RareAlert = RareAlert
RareAlert.config = {
    width = 230,
    height = 70,
    portrait = 46,
    skull = "Interface\\TargetingFrame\\UI-RaidTargetingIcon_8",
    fallback = "Interface\\Icons\\INV_Misc_QuestionMark",
}

RareAlert.testNpcs = {
    [250483] = true,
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
    for npcID in pairs(self.testNpcs) do
        watch[npcID] = {}
    end

    local tracker = AzerothCompendium.DungeonTracker
    if tracker and tracker.IsTracking and tracker:IsTracking() then
        local bosses, rares = tracker:GetBosses(tracker:GetRun())
        for _, list in ipairs({rares or {}, bosses or {}}) do
            for _, entry in ipairs(list) do
                local npcs = entry.boss and entry.boss.npcs
                if type(npcs) == "table" then
                    for _, npcID in ipairs(npcs) do
                        if list == rares or watch[npcID] then
                            watch[npcID] = {
                                boss = entry.boss
                            }
                        end
                    end
                end
            end
        end
    end

    self.watch = watch
end

function RareAlert:CheckUnit(unit)
    if unit == nil then return end
    local exists = UnitExists(unit)
    if IsSecret(exists) or not exists then return end
    local guid = UnitGUID(unit)
    if IsSecret(guid) or type(guid) ~= "string" or self.seen[guid] then return end
    local combat = self:InCombat()
    if combat and self.pending[guid] then return end
    local npcID = self:GetNpcID(guid)
    if npcID == nil then return end
    if self.watch == nil then self:RebuildWatch() end
    local info = self.watch[npcID]
    if info == nil then
        local classification = UnitClassification(unit)
        if IsSecret(classification) or not self.rareClassifications[classification] then return end
        info = {}
    end

    local dead = UnitIsDead(unit)
    if IsSecret(dead) or dead then return end
    local name = UnitName(unit)
    if IsSecret(name) or type(name) ~= "string" or name == "" then return end
    if combat then
        self.pending[guid] = {
            name = name,
            boss = info.boss
        }

        self:Announce(name)

        return
    end

    self.seen[guid] = true
    self.pending[guid] = nil
    self:Show(unit, name, info.boss)
end

function RareAlert:Announce(name)
    if RaidNotice_AddMessage ~= nil and RaidWarningFrame ~= nil then pcall(RaidNotice_AddMessage, RaidWarningFrame, AzerothCompendium:Trans("LID_RAREALERT") .. " " .. name, ChatTypeInfo and ChatTypeInfo["RAID_WARNING"]) end
    if PlaySound and SOUNDKIT and SOUNDKIT.RAID_WARNING then pcall(PlaySound, SOUNDKIT.RAID_WARNING, "Master") end
end

function RareAlert:Rescan()
    for _, unit in ipairs(self.scanUnits) do
        self:CheckUnit(unit)
    end

    for guid, entry in pairs(self.pending) do
        self.pending[guid] = nil
        if not self.seen[guid] then
            self.seen[guid] = true
            self:Show(nil, entry.name, entry.boss)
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
    local frame = CreateFrame("Frame", "AzerothCompendiumRareAlert", UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
    frame:SetSize(c.width, c.height)
    frame:SetFrameStrata("HIGH")
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", function(sel) sel:StartMoving() end)
    frame:SetScript("OnDragStop", function(sel)
        sel:StopMovingOrSizing()
        RareAlert:SavePosition()
    end)

    if frame.SetBackdrop then
        frame:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8X8",
            edgeFile = "Interface\\Buttons\\WHITE8X8",
            edgeSize = 1,
        })
        frame:SetBackdropColor(0.07, 0.08, 0.1, 0.94)
        frame:SetBackdropBorderColor(0.85, 0.87, 0.95, 0.9)
    end

    frame.portrait = frame:CreateTexture(nil, "ARTWORK")
    frame.portrait:SetSize(c.portrait, c.portrait)
    frame.portrait:SetPoint("LEFT", frame, "LEFT", 12, 0)
    if frame.CreateMaskTexture and frame.portrait.AddMaskTexture then
        local mask = frame:CreateMaskTexture()
        mask:SetAllPoints(frame.portrait)
        mask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        frame.portrait:AddMaskTexture(mask)
    end

    frame.ring = frame:CreateTexture(nil, "BORDER")
    frame.ring:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask")
    frame.ring:SetSize(c.portrait + 4, c.portrait + 4)
    frame.ring:SetPoint("CENTER", frame.portrait, "CENTER", 0, 0)
    frame.ring:SetVertexColor(0.85, 0.87, 0.95, 1)
    frame.title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    frame.title:SetPoint("TOPLEFT", frame.portrait, "TOPRIGHT", 10, -2)
    frame.title:SetPoint("RIGHT", frame, "RIGHT", -24, 0)
    frame.title:SetJustifyH("LEFT")
    frame.name = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    frame.name:SetPoint("TOPLEFT", frame.title, "BOTTOMLEFT", 0, -2)
    frame.name:SetPoint("RIGHT", frame, "RIGHT", -10, 0)
    frame.name:SetJustifyH("LEFT")
    frame.name:SetWordWrap(false)
    frame.close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
    frame.close:SetSize(20, 20)
    frame.close:SetPoint("TOPRIGHT", frame, "TOPRIGHT", 0, 0)
    frame.close:SetScript("OnClick", function() RareAlert:Hide() end)
    frame.target = self:CreateSecureButton(frame, 90, 20, "SecureActionButtonTemplate,UIPanelButtonTemplate")
    frame.target:SetPoint("BOTTOMLEFT", frame.portrait, "BOTTOMRIGHT", 10, -2)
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

function RareAlert:Show(unit, name, boss)
    if self:InCombat() then return end
    local frame = self:CreateFrame()
    frame.title:SetText(AzerothCompendium:Trans("LID_RAREALERT"))
    frame.name:SetText(name)
    frame.target:SetText(AzerothCompendium:Trans("LID_RARETARGET"))
    local applied = false
    if boss and boss.model and SetPortraitTextureFromCreatureDisplayID then applied = pcall(SetPortraitTextureFromCreatureDisplayID, frame.portrait, boss.model) end
    if not applied and SetPortraitTexture then applied = pcall(SetPortraitTexture, frame.portrait, unit) end
    if not applied then frame.portrait:SetTexture(self.config.fallback) end
    local targetMacro = "/targetexact " .. name
    frame.target:SetAttribute("macrotext", targetMacro)
    frame.mark:SetAttribute("macrotext", targetMacro .. "\n/run if GetRaidTargetIndex(\"target\") ~= 8 then SetRaidTarget(\"target\", 8) end")
    frame:Show()
    if PlaySound and SOUNDKIT and SOUNDKIT.RAID_WARNING then pcall(PlaySound, SOUNDKIT.RAID_WARNING, "Master") end
end

function RareAlert:Hide()
    if self.frame == nil then return end
    if self:InCombat() then
        self.hideAfterCombat = true

        return
    end

    self.frame:Hide()
end

function RareAlert:OnEvent(event, ...)
    if event == "NAME_PLATE_UNIT_ADDED" then
        self:CheckUnit(...)
    elseif event == "UPDATE_MOUSEOVER_UNIT" then
        self:CheckUnit("mouseover")
    elseif event == "PLAYER_TARGET_CHANGED" then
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
for _, event in ipairs({"NAME_PLATE_UNIT_ADDED", "UPDATE_MOUSEOVER_UNIT", "PLAYER_TARGET_CHANGED", "PLAYER_ENTERING_WORLD", "ZONE_CHANGED_NEW_AREA", "PLAYER_REGEN_ENABLED"}) do
    pcall(RareAlert.eventFrame.RegisterEvent, RareAlert.eventFrame, event)
end

RareAlert.eventFrame:SetScript("OnEvent", AzerothCompendium.ProfileEvent("rarealert OnEvent", function(_, event, ...) RareAlert:OnEvent(event, ...) end))
