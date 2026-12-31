local _, AzerothCompendium = ...
local _, C_Timer, CreateFrame = AzerothCompendium.TraceEnv("questtree")
local NODE_MIN_W = 180
local NODE_MAX_W = 240
local NODE_PAD_X = 6
local NODE_PAD_TOP = 5
local NODE_PAD_BOTTOM = 5
local TITLE_H = 16
local TEXT_LINE_H = 13
local REWARD_LINE_H = 20
local STATUS_ICON_SIZE = 14
local GAP_X = 14
local GAP_Y = 22
local PAD = 10
local HEADER_H = 32
local BOX_GAP = 24
local EMPTY_H = 26
local ICON_SIZE = 16
local ICON_GAP = 3
local LINE_W = 2
local SCROLLBAR_W = 18
local BOTTOM_H = 22
local MINIMAL_BAR_W = 8
local MINIMAL_STEPPER_INSET = 19
local MINIMAL_STEPPER_W = 17
local MINIMAL_STEPPER_H = 11
local ZOOM_LABEL_W = 36
local HBAR_H = 12
local HBAR_MIN_THUMB = 30
local DRAG_THRESHOLD = 4
local WHEEL_STEP = 60
local QUEST_TAG_DEFAULT_ICON = "Interface\\Icons\\INV_Misc_Bone_Skull_02"
local QUEST_TAG_PLAIN_ATLASES = {
    ["questlog-questtypeicon-dungeon"] = true,
    ["questlog-questtypeicon-raid"] = true
}

local QUEST_TAG_ATLASES = {
    [81] = {"questlog-questtypeicon-dungeon", "Dungeon", "DungeonSkull", "Dungeon-Normal"},
    [62] = {"questlog-questtypeicon-raid", "questlog-questtypeicon-dungeon", "Raid", "Dungeon", "DungeonSkull", "Dungeon-Normal"}
}

local questTagIcons = {}
local function GetQuestTagIcon(tagID)
    local atlases = QUEST_TAG_ATLASES[tagID]
    if atlases == nil then return nil end
    if questTagIcons[tagID] == nil then
        questTagIcons[tagID] = {QUEST_TAG_DEFAULT_ICON, false}
        for _, atlas in ipairs(atlases) do
            if AzerothCompendium:AtlasExists(atlas) then
                questTagIcons[tagID] = {atlas, true, QUEST_TAG_PLAIN_ATLASES[atlas] == true}
                break
            end
        end
    end

    return questTagIcons[tagID]
end

function AzerothCompendium:GetQuestTagIcon(tagID)
    return GetQuestTagIcon(tagID)
end

local OUTSIDE_ICON = "Interface\\Icons\\INV_Misc_Map_01"
local SECTION_COUNT = 4
local SECTION_TITLES = {"LID_QUESTTREEATTUNE", "LID_QUESTTREESTART", "LID_QUESTTREEINSTANCE", "LID_QUESTTREEAFTER"}
local SECTION_EMPTY = {"LID_NOENTRIES", "LID_QUESTTREENOSTART", "LID_NOENTRIES", "LID_QUESTTREENOAFTER"}

local function IsInsideSection(section)
    return section ~= nil and section >= 3 and section % 2 == 1
end

local function GetGraphSectionCount(graph)
    return graph and graph.sectionCount or SECTION_COUNT
end

local function GetGraphMaxRun(graph)
    return graph and graph.maxRun or 1
end

local function GetSectionTitle(section, graph)
    local attunement = graph and graph.attunement
    if section == 1 and attunement ~= nil and attunement.optional == true and (attunement.summonsBoss ~= nil or attunement.unlocksBosses ~= nil) then
        return AzerothCompendium:Trans("LID_QUESTTREEEXTRABOSS")
    end

    if section == nil or section <= 2 then return AzerothCompendium:Trans(SECTION_TITLES[section] or SECTION_TITLES[2]) end
    local maxRun = GetGraphMaxRun(graph)
    if maxRun <= 1 then return AzerothCompendium:Trans(SECTION_TITLES[section] or SECTION_TITLES[4]) end
    if IsInsideSection(section) then
        local run = floor((section - 1) / 2)
        return format(AzerothCompendium:Trans("LID_QUESTTREERUNINSTANCE"), run)
    end

    local run = floor((section - 2) / 2)
    if run < maxRun then return format(AzerothCompendium:Trans("LID_QUESTTREERUNAFTERPREP"), run, run + 1) end

    return format(AzerothCompendium:Trans("LID_QUESTTREERUNAFTER"), run)
end

local function GetSectionInfoText(section, graph)
    local attunement = graph and graph.attunement
    if section == 1 and attunement ~= nil and attunement.optional == true and (attunement.summonsBoss ~= nil or attunement.unlocksBosses ~= nil) then
        return AzerothCompendium:Trans("LID_QUESTSECTIONINFOEXTRABOSS")
    end

    if section == nil or section <= 2 then return AzerothCompendium:Trans("LID_QUESTSECTIONINFO" .. (section or 2)) end
    local maxRun = GetGraphMaxRun(graph)
    if maxRun <= 1 then return AzerothCompendium:Trans("LID_QUESTSECTIONINFO" .. (section == 3 and 3 or 4)) end
    if IsInsideSection(section) then
        local run = floor((section - 1) / 2)
        if run == 1 then return AzerothCompendium:Trans("LID_QUESTSECTIONINFO3") .. "\n\n" .. AzerothCompendium:Trans("LID_QUESTTREEMULTIRUNTIP") end

        return format(AzerothCompendium:Trans("LID_QUESTSECTIONINFORUNINSIDE"), run)
    end

    local run = floor((section - 2) / 2)
    if run < maxRun then return format(AzerothCompendium:Trans("LID_QUESTSECTIONINFORUNAFTERPREP"), run, run + 1) end

    return AzerothCompendium:Trans("LID_QUESTSECTIONINFO4")
end

local function GetSectionEmptyText(section)
    return AzerothCompendium:Trans(SECTION_EMPTY[section] or (IsInsideSection(section) and "LID_NOENTRIES" or "LID_QUESTTREENOAFTER"))
end
local KEY_LINE_H = 22
local KEY_OWNED_ICON = "Interface\\RaidFrame\\ReadyCheck-Ready"
local KEY_MISSING_ICON = "Interface\\RaidFrame\\ReadyCheck-NotReady"
local ZOOM_MIN = 0.4
local ZOOM_MAX = 1.5
local ZOOM_BAR_STEP = 5
local ZOOM_BAR_W = 130
local LIST_ROW_H = 22
local LIST_HEADER_H = 28
local LIST_HEADER_GAP = 8
local LIST_INDENT = 14
local LIST_TOGGLE_SIZE = 14
local VIEW_BUTTON_W = 60
local DETAIL_RATIO = 0.48
local DETAIL_MIN_W = 260
local DETAIL_PAD = 10
local DETAIL_ITEM_H = 22
local DETAIL_BUTTON_H = 22
local DETAIL_RETRIES = 3
local PLUS_TEXTURE = "Interface\\Buttons\\UI-PlusButton-Up"
local MINUS_TEXTURE = "Interface\\Buttons\\UI-MinusButton-Up"
local STATUS_ICON = {
    ["complete"] = {"Interface\\RaidFrame\\ReadyCheck-Ready", false},
    ["ready"] = {"Interface\\GossipFrame\\ActiveQuestIcon", false},
    ["active"] = {"Interface\\GossipFrame\\ActiveQuestIcon", true},
    ["open"] = {"Interface\\GossipFrame\\AvailableQuestIcon", false},
    ["lowlevel"] = {"Interface\\GossipFrame\\AvailableQuestIcon", true},
    ["locked"] = {"Interface\\LFGFrame\\UI-LFG-ICON-LOCK", false},
    ["skipped"] = {"Interface\\RaidFrame\\ReadyCheck-Ready", true, {0.55, 0.55, 0.58}},
    ["ignored"] = {"Interface\\RaidFrame\\ReadyCheck-NotReady", false, {0.9, 0.35, 0.35}}
}

local STATUS_BORDER = {
    ["complete"] = {0.13, 0.75, 0.13, 1},
    ["ready"] = {1, 0.82, 0, 1},
    ["active"] = {0.7, 0.6, 0.25, 1},
    ["open"] = {0.35, 0.35, 0.38, 1},
    ["lowlevel"] = {0.35, 0.35, 0.38, 1},
    ["locked"] = {0.35, 0.35, 0.38, 1},
    ["skipped"] = {0.35, 0.35, 0.38, 1},
    ["ignored"] = {0.65, 0.25, 0.25, 1}
}

local STATUS_TEXT = {
    ["complete"] = "LID_QUESTCOMPLETE",
    ["ready"] = "LID_QUESTREADY",
    ["active"] = "LID_QUESTACTIVE",
    ["open"] = "LID_QUESTNOTACCEPTED",
    ["lowlevel"] = "LID_QUESTLOWLEVEL",
    ["locked"] = "LID_QUESTLOCKED",
    ["skipped"] = "LID_QUESTSKIPPED",
    ["ignored"] = "LID_QUESTIGNORED"
}

local TREE_METRICS = {
    normal = {
        minW = NODE_MIN_W,
        maxW = NODE_MAX_W,
        padTop = NODE_PAD_TOP,
        padBottom = NODE_PAD_BOTTOM,
        gapX = GAP_X,
        gapY = GAP_Y,
        pad = PAD,
        headerH = HEADER_H,
        boxGap = BOX_GAP,
        compact = false,
    },
    compact = {
        minW = 140,
        maxW = 195,
        padTop = 4,
        padBottom = 4,
        gapX = 10,
        gapY = 16,
        pad = 10,
        headerH = 26,
        boxGap = 14,
        compact = true,
    },
}

local function GetTreeMetrics()
    if AzerothCompendium:GetConfig("QUESTTREECOMPACT", false) == true then return TREE_METRICS.compact end

    return TREE_METRICS.normal
end

local function IsNodeDone(node)
    if node == nil then return false end
    if node.step then return AzerothCompendium:IsAttunementStepDone(node.step) end

    return AzerothCompendium:IsQuestCompleted(node.id)
end

local function IsQuestLocked(node)
    while node and node.parents and #node.parents == 1 and node.parents[1].id == node.id do
        node = node.parents[1]
    end

    if node == nil then return false end
    if node.step then
        for _, parent in ipairs(node.parents or {}) do
            if not IsNodeDone(parent) then return true end
        end

        return false
    end

    local anyOf = {}
    for _, variantID in ipairs(AzerothCompendium:GetQuestVariants(node.id)) do
        for _, id in ipairs(AzerothCompendium.QUESTPREANY and AzerothCompendium.QUESTPREANY[variantID] or {}) do
            anyOf[AzerothCompendium:GetQuestCanonicalID(id)] = true
        end
    end

    local hasAny, anyDone = false, false
    for _, parent in ipairs(node.parents or {}) do
        if parent.step or not AzerothCompendium:IsQuestOptional(parent.id) then
            local completed = IsNodeDone(parent)
            if anyOf[parent.id] then
                hasAny = true
                if completed then anyDone = true end
            elseif not completed then
                return true
            end
        end
    end

    return hasAny and not anyDone
end

local function GetQuestStatus(questID, node)
    if node and node.step then
        if AzerothCompendium:IsAttunementStepDone(node.step) then return "complete" end
        if IsQuestLocked(node) then return "locked" end

        return "open"
    end

    local status = "open"
    if AzerothCompendium:IsQuestCompleted(questID) then
        status = "complete"
    elseif AzerothCompendium:IsQuestReadyForTurnIn(questID) then
        status = "ready"
    elseif AzerothCompendium:IsQuestActive(questID) then
        status = "active"
    elseif AzerothCompendium:IsQuestBreadcrumbSkipped(questID, node) then
        status = "skipped"
    elseif IsQuestLocked(node) then
        status = "locked"
    else
        local requiredLevel = AzerothCompendium:GetQuestRequiredLevel(node and node.quest or questID)
        local playerLevel = UnitLevel and UnitLevel("player") or 0
        if type(requiredLevel) == "number" and playerLevel > 0 and playerLevel < requiredLevel then status = "lowlevel" end
    end

    local phases = node and node.phases
    if phases == nil or phases.turnin then return status end
    if status == "ready" then return "complete" end
    if status == "active" then
        if phases.outsideObjective then return AzerothCompendium:IsQuestSplitPartDone(questID, "outside") and "complete" or "active" end
        if phases.splitInside then return AzerothCompendium:IsQuestSplitPartDone(questID, "inside") and "complete" or "active" end
        if not phases.objective then return "complete" end
    end

    return status
end

local function IsGatedByLaterSection(node, section)
    section = section or node.section or 2
    local seen, stack = {[node] = true}, {node}
    while #stack > 0 do
        local current = tremove(stack)
        for _, parent in ipairs(current.parents or {}) do
            if not seen[parent] then
                seen[parent] = true
                if (parent.section or 2) > section then return true end
                tinsert(stack, parent)
            end
        end
    end

    return false
end

local function LeadsToInside(node)
    local seen, stack = {[node] = true}, {node}
    while #stack > 0 do
        local current = tremove(stack)
        for _, child in ipairs(current.children or {}) do
            if not seen[child] then
                seen[child] = true
                if IsInsideSection(child.section) then return true end
                tinsert(stack, child)
            end
        end
    end

    return false
end

local function GraphHasInside(graph)
    for _, node in ipairs(graph or {}) do
        if IsInsideSection(node.section) then return true end
    end

    return false
end

local function IsExcludedFromSectionProgress(node, section, hasInside)
    section = section or node.section or 2
    if not node.step and AzerothCompendium:IsQuestOptional(node.id) then return true end
    if IsGatedByLaterSection(node, section) then return true end
    if hasInside and section == 2 and not node.step and node.phases == nil and not LeadsToInside(node) then return true end

    return false
end

local Spoiler = {}
function Spoiler.IsMasked(node)
    if node == nil or node.step or not AzerothCompendium:IsSpoilerFree() or AzerothCompendium:IsQuestKnown(node.id) then return false end

    return IsQuestLocked(node)
end

function Spoiler.Name(node)
    if Spoiler.IsMasked(node) then return AzerothCompendium:Trans("LID_QUESTSPOILERNAME") end
    if node.nameIndex then return format("%s (%d)", node.name, node.nameIndex) end

    return node.name
end

function Spoiler.FilterItems(list)
    if list == nil then return nil, 0 end
    local result, hidden = {}, 0
    for _, entry in ipairs(list) do
        if AzerothCompendium:IsLootSeen(entry[1]) then
            tinsert(result, entry)
        else
            hidden = hidden + 1
        end
    end

    return result, hidden
end

function Spoiler.Rewards(questID)
    local rewards = AzerothCompendium:GetQuestRewards(questID)
    if rewards == nil or not AzerothCompendium:IsSpoilerFree() or AzerothCompendium:IsQuestKnown(questID) then return rewards, 0 end
    local copy = {}
    for key, value in pairs(rewards) do
        copy[key] = value
    end

    local hiddenItems, hiddenChoices
    copy.items, hiddenItems = Spoiler.FilterItems(rewards.items)
    copy.choices, hiddenChoices = Spoiler.FilterItems(rewards.choices)

    return copy, hiddenItems + hiddenChoices
end

function AzerothCompendium:IsQuestNodeMasked(node)
    return Spoiler.IsMasked(node)
end

function AzerothCompendium:CountMaskedQuests(graph)
    local count = 0
    if not self:IsSpoilerFree() then return count end
    for _, node in ipairs(graph or {}) do
        if node.instance and Spoiler.IsMasked(node) then count = count + 1 end
    end

    return count
end

local function IsGroupUnitOnQuest(unit, questID)
    if unit == "player" then return AzerothCompendium:IsQuestActive(questID) end
    if C_QuestLog and C_QuestLog.IsUnitOnQuest then
        local ok, onQuest = pcall(C_QuestLog.IsUnitOnQuest, unit, questID)
        if ok then return onQuest == true end
    end

    if IsUnitOnQuest and GetQuestLogIndexByID then
        local ok, index = pcall(GetQuestLogIndexByID, questID)
        if ok and type(index) == "number" and index > 0 then
            local unitOk, onQuest = pcall(IsUnitOnQuest, index, unit)

            return unitOk and (onQuest == true or onQuest == 1)
        end
    end

    return false
end

local function GetGroupQuestCount(questID)
    if questID == nil or questID < 0 or IsInGroup == nil or not IsInGroup() or GetNumGroupMembers == nil then return nil end
    local total = GetNumGroupMembers()
    if total <= 1 then return nil end
    local count = 0
    if IsInRaid and IsInRaid() then
        for index = 1, total do
            if IsGroupUnitOnQuest(UnitIsUnit("raid" .. index, "player") and "player" or "raid" .. index, questID) then count = count + 1 end
        end
    else
        if IsGroupUnitOnQuest("player", questID) then count = count + 1 end
        for index = 1, total - 1 do
            if IsGroupUnitOnQuest("party" .. index, questID) then count = count + 1 end
        end
    end

    return count, total
end

local function GetQuestDifficultyColorCode(level)
    return AzerothCompendium:GetColorCode(AzerothCompendium:GetLevelDifficultyColor(level, 1, 1, 1))
end

local function AddQuestStatusToTooltip(questID, quest, node)
    local status = GetQuestStatus(questID, node)
    local ignored = AzerothCompendium:IsQuestIgnored(questID)
    local text = AzerothCompendium:Trans(STATUS_TEXT[status])
    local color = status == "locked" and {1, 0.3, 0.3} or (status == "open" or status == "lowlevel" or status == "skipped") and {0.65, 0.65, 0.65} or STATUS_BORDER[status]
    if ignored then
        text = format("%s (%s)", text, AzerothCompendium:Trans("LID_QUESTIGNORED"))
        color = {0.9, 0.35, 0.35}
    end

    GameTooltip:AddDoubleLine(AzerothCompendium:GetCompendiumTooltipLabel(_G.STATUS or "Status"), text, 0.9, 0.9, 0.9, color[1], color[2], color[3])
    if AzerothCompendium:IsQuestOptional(questID) then GameTooltip:AddLine(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_QUESTOPTIONALHINT")), 0.55, 0.8, 1, true) end
    if node ~= nil and not node.step and node.unlocksNextRun ~= nil and not Spoiler.IsMasked(node) then
        GameTooltip:AddLine(AzerothCompendium:GetCompendiumTooltipLabel(format(AzerothCompendium:Trans("LID_QUESTUNLOCKSNEXTRUN"), node.unlocksNextRun)), 1, 0.82, 0, true)
    end
    quest = quest or AzerothCompendium:GetQuestDataByID(questID) or questID
    GameTooltip:AddDoubleLine(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_QUESTREQUIREDLEVEL")), tostring(AzerothCompendium:GetQuestRequiredLevel(quest)), 0.9, 0.9, 0.9, 1, 0.82, 0)
    GameTooltip:AddDoubleLine(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_QUESTRECOMMENDEDLEVEL")), tostring(AzerothCompendium:GetQuestRecommendedLevel(quest)), 0.9, 0.9, 0.9, 1, 0.82, 0)
    local classText = AzerothCompendium:GetQuestClassText(questID)
    if classText then GameTooltip:AddDoubleLine(AzerothCompendium:GetCompendiumTooltipLabel(_G.CLASS or "Class"), classText, 0.9, 0.9, 0.9, 1, 1, 1) end
    local profText = AzerothCompendium:GetQuestProfessionText(questID)
    if profText then GameTooltip:AddDoubleLine(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_PROFESSION")), profText, 0.9, 0.9, 0.9, 1, 1, 1) end
    local reqItemText = (node == nil or not Spoiler.IsMasked(node)) and AzerothCompendium:GetQuestRequiredItemText(questID)
    if reqItemText then GameTooltip:AddDoubleLine(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_QUESTREQUIREDITEM")), reqItemText, 0.9, 0.9, 0.9, 1, 1, 1) end
    local reqRepText, reqRepMet = AzerothCompendium:GetQuestRequiredReputationText(questID)
    if reqRepText then GameTooltip:AddDoubleLine(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_QUESTREQUIREDREP")), reqRepText, 0.9, 0.9, 0.9, reqRepMet and 0.25 or 1, reqRepMet and 1 or 0.3, reqRepMet and 0.25 or 0.3) end
    local variants = AzerothCompendium:GetQuestVariants(questID)
    if #variants > 1 then GameTooltip:AddLine(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_QUESTVARIANTS", nil, #variants)), 0.75, 0.75, 0.75, true) end
end

function AzerothCompendium:ShowQuestWowheadLink(questID, force, node)
    if not force and (IsAltKeyDown == nil or not IsAltKeyDown()) then return false end
    if not force and node and Spoiler.IsMasked(node) then return false end
    local urlType, urlID = "quest", questID
    if node and node.step then
        if node.step.item == nil then return false end
        urlType, urlID = "item", node.step.item
    end
    if urlID == nil then return false end
    local popup = AzerothCompendium.questWowheadPopup or _G.AzerothCompendiumQuestWowhead
    if popup == nil then popup = AzerothCompendium:CreateCompendiumDialog("AzerothCompendiumQuestWowhead", "Wowhead") end
    AzerothCompendium.questWowheadPopup = popup
    if popup.link == nil then
        popup:SetSize(520, 130)
        popup:SetPoint("CENTER")
        popup:SetFrameStrata("DIALOG")
        popup.link = CreateFrame("EditBox", nil, popup, "InputBoxTemplate")
        popup.link:SetPoint("TOPLEFT", 24, -60)
        popup.link:SetPoint("TOPRIGHT", -24, -60)
        popup.link:SetHeight(24)
        popup.link:SetAutoFocus(false)
        popup.link:SetScript("OnEditFocusGained", function(sel) sel:HighlightText() end)
        popup.link:SetScript("OnMouseUp", function(sel) sel:HighlightText() end)
        popup.link:SetScript("OnEscapePressed", function() popup:Hide() end)
        popup.link:SetScript("OnEnterPressed", function() popup:Hide() end)
        popup:SetScript("OnHide", function(sel) sel.link:ClearFocus() end)
        popup.hint = popup:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
        popup.hint:SetPoint("TOP", popup.link, "BOTTOM", 0, -10)
        popup.hint:SetText("Ctrl+C")
    end

    popup.link:SetText("https://www.wowhead.com/" .. AzerothCompendium:GetWowheadBranch() .. "/" .. urlType .. "=" .. urlID)
    popup:Show()
    popup.link:SetFocus()
    popup.link:HighlightText()

    return true
end

local function LinkNodeInChat(node)
    if node == nil or Spoiler.IsMasked(node) then return false end
    if IsShiftKeyDown == nil or not IsShiftKeyDown() then return false end
    if ChatEdit_GetActiveWindow == nil or ChatEdit_GetActiveWindow() == nil then return false end
    if node.step then
        if node.step.item then
            local itemName, itemLink = AzerothCompendium:GetItemDisplay(node.step.item)

            return AzerothCompendium:InsertChatTextIfOpen(itemLink or itemName or node.name)
        end

        return AzerothCompendium:InsertChatTextIfOpen(node.name)
    end

    return AzerothCompendium:TryInsertQuestChatLink(node.id, node.level, node.name)
end

local COIN_ICON = "%d|TInterface\\MoneyFrame\\UI-%sIcon:0:0:2:0|t"
local function GetMoneyText(money)
    local gold = floor(money / 10000)
    local silver = floor(money / 100) % 100
    local copper = money % 100
    local parts = {}
    if gold > 0 then tinsert(parts, format(COIN_ICON, gold, "Gold")) end
    if silver > 0 then tinsert(parts, format(COIN_ICON, silver, "Silver")) end
    if copper > 0 or #parts == 0 then tinsert(parts, format(COIN_ICON, copper, "Copper")) end

    return table.concat(parts, " ")
end

local function GetFactionName(factionID)
    if C_Reputation and C_Reputation.GetFactionDataByID then
        local data = C_Reputation.GetFactionDataByID(factionID)
        if type(data) == "table" and type(data.name) == "string" and data.name ~= "" then return data.name end
    end

    if GetFactionInfoByID then
        local name = GetFactionInfoByID(factionID)
        if type(name) == "string" and name ~= "" then return name end
    end

    return tostring(factionID)
end

local function GetMapName(uiMapID)
    if C_Map and C_Map.GetMapInfo then
        local info = C_Map.GetMapInfo(uiMapID)
        if type(info) == "table" and type(info.name) == "string" then return info.name end
    end

    return nil
end

local function AddRewardItemsToTooltip(label, list)
    if list == nil or #list == 0 then return end
    GameTooltip:AddLine(AzerothCompendium:GetCompendiumTooltipLabel(label), 1, 0.82, 0)
    for _, entry in ipairs(list) do
        local name, _, quality, _, icon = AzerothCompendium:GetItemDisplay(entry[1])
        local color = quality ~= nil and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[quality]
        local text = format("|T%s:14:14:0:0|t %s", tostring(icon or 134400), name or AzerothCompendium:Trans("LID_LOADING"))
        if (entry[2] or 1) > 1 then text = text .. " x" .. entry[2] end
        if color then
            GameTooltip:AddLine(text, color.r, color.g, color.b)
        else
            GameTooltip:AddLine(text, 0.6, 0.6, 0.6)
        end
    end
end

local function AddRewardsToTooltip(questID)
    local rewards, hidden = Spoiler.Rewards(questID)
    local xp = AzerothCompendium:GetQuestRewardXP(questID)
    if rewards == nil and xp <= 0 then return end
    rewards = rewards or {}
    GameTooltip:AddLine(" ")
    AddRewardItemsToTooltip(AzerothCompendium:Trans("LID_QUESTREWARDS"), rewards.items)
    AddRewardItemsToTooltip(AzerothCompendium:Trans("LID_QUESTCHOICE"), rewards.choices)
    if hidden > 0 then GameTooltip:AddLine(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_QUESTSPOILERREWARDS", nil, hidden)), 0.6, 0.6, 0.6) end
    if xp > 0 then GameTooltip:AddDoubleLine(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_QUESTXP")), tostring(xp), 0.9, 0.9, 0.9, 0.6, 0.4, 1) end
    if rewards.money then GameTooltip:AddDoubleLine(AzerothCompendium:GetCompendiumTooltipLabel(_G.MONEY or "Money"), GetMoneyText(rewards.money), 0.9, 0.9, 0.9, 1, 1, 1) end
    for _, entry in ipairs(rewards.rep or {}) do
        GameTooltip:AddDoubleLine(AzerothCompendium:GetCompendiumTooltipLabel(GetFactionName(entry[1])), format("+%d %s", entry[2], _G.REPUTATION or "Reputation"), 0.9, 0.9, 0.9, 0.3, 0.8, 1)
    end
end

local function HasQuestTooltipData(questID)
    if C_TooltipInfo == nil or C_TooltipInfo.GetHyperlink == nil then return true end
    local ok, data = pcall(C_TooltipInfo.GetHyperlink, "quest:" .. questID)

    return ok and type(data) == "table" and type(data.lines) == "table" and #data.lines > 0
end

local function RequestQuestData(questID)
    if C_QuestLog and C_QuestLog.RequestLoadQuestByID then pcall(C_QuestLog.RequestLoadQuestByID, questID) end
end

local function ShowNodeTooltip(button)
    local node = button.node
    if node == nil then return end
    GameTooltip:SetOwner(button, "ANCHOR_RIGHT")
    if node.step then
        local step = node.step
        local status = GetQuestStatus(node.id, node)
        local statusColor = status == "locked" and {1, 0.3, 0.3} or status == "open" and {0.65, 0.65, 0.65} or STATUS_BORDER[status]
        GameTooltip:AddLine(node.name, 1, 0.82, 0)
        GameTooltip:AddDoubleLine(AzerothCompendium:GetCompendiumTooltipLabel(_G.STATUS or "Status"), AzerothCompendium:Trans(STATUS_TEXT[status]), 0.9, 0.9, 0.9, statusColor[1], statusColor[2], statusColor[3])
        if step.descKey then GameTooltip:AddLine(AzerothCompendium:Trans(step.descKey), 1, 1, 1, true) end
        if step.item then
            local name, link, _, _, icon = AzerothCompendium:GetItemDisplay(step.item)
            local itemText = (icon and format("|T%s:14:14:0:0:64:64:5:59:5:59|t ", tostring(icon)) or "") .. (link or name or step.fallbackName or ("Item " .. step.item))
            GameTooltip:AddDoubleLine(AzerothCompendium:GetCompendiumTooltipLabel(_G.ITEM or "Item"), itemText, 0.9, 0.9, 0.9, 1, 1, 1)
        end

        if step.factionID and step.standing then
            local factionName = AzerothCompendium:GetFactionName(step.factionID)
            local reqLabel = AzerothCompendium:GetStandingLabel(step.standing)
            local met, rep = AzerothCompendium:HasAttunementStanding(step.factionID, step.standing)
            local statusText = rep and AzerothCompendium.FormatReputationProgress and AzerothCompendium:FormatReputationProgress(rep) or reqLabel
            GameTooltip:AddDoubleLine(AzerothCompendium:GetCompendiumTooltipLabel(format("%s (%s)", factionName, reqLabel)), statusText, 0.9, 0.9, 0.9, met and 0.25 or 1, met and 1 or 0.4, met and 0.25 or 0.25)
        end

        if step.shards then
            local owned, total = AzerothCompendium:CountAttunementShards(step.shards)
            GameTooltip:AddDoubleLine(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_ATTUNESHARDS")), format("%d/%d", owned, total), 0.9, 0.9, 0.9, owned >= total and 0.25 or 1, owned >= total and 1 or 0.82, owned >= total and 0.25 or 0)
            for _, shardID in ipairs(step.shards) do
                local sName, sLink, _, _, sIcon = AzerothCompendium:GetItemDisplay(shardID)
                local hasShard, shardInBank = AzerothCompendium:HasAttunementKey(shardID)
                local shardText = (sIcon and format("|T%s:14:14:0:0:64:64:5:59:5:59|t ", tostring(sIcon)) or "") .. (sLink or sName or ("Item " .. shardID))
                GameTooltip:AddDoubleLine("  " .. shardText, AzerothCompendium:FormatAttunementKeyStatus(hasShard, shardInBank), 1, 1, 1, hasShard and 0.25 or 0.65, hasShard and 1 or 0.65, hasShard and 0.25 or 0.65)
            end
        end

        local npcName = step.npcKey and AzerothCompendium:Trans(step.npcKey) or step.npc
        local mapName = step.mapID and GetMapName(step.mapID)
        if npcName or mapName then
            local locText = npcName and mapName and format("%s (%s)", npcName, mapName) or npcName or mapName
            GameTooltip:AddDoubleLine(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_LOCATION")), locText, 0.9, 0.9, 0.9, 1, 1, 1)
        end

        if step.mapID then GameTooltip:AddDoubleLine(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_LEFTCLICK") .. ":"), AzerothCompendium:Trans("LID_SHOWONMAP"), 0.9, 0.9, 0.9, 1, 0.82, 0) end
        GameTooltip:AddDoubleLine(AzerothCompendium:GetCompendiumTooltipLabel((_G.SHIFT_KEY_TEXT or "Shift") .. " + " .. AzerothCompendium:Trans("LID_LEFTCLICK") .. ":"), AzerothCompendium:Trans("LID_CHANNEL_EDITBOX"), 0.9, 0.9, 0.9, 1, 0.82, 0)
        if step.item then GameTooltip:AddDoubleLine(AzerothCompendium:GetCompendiumTooltipLabel((_G.ALT_KEY_TEXT or "Alt") .. " + " .. AzerothCompendium:Trans("LID_LEFTCLICK") .. ":"), "Wowhead", 0.9, 0.9, 0.9, 1, 0.82, 0) end
        GameTooltip:Show()

        return
    end

    if Spoiler.IsMasked(node) then
        GameTooltip:AddLine(Spoiler.Name(node), 1, 0.82, 0)
        AddQuestStatusToTooltip(node.id, node.quest, node)
        GameTooltip:AddLine(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_QUESTSPOILERHINT")), 0.75, 0.75, 0.75, true)
        AddRewardsToTooltip(node.id)
        GameTooltip:Show()

        return
    end

    local shown = false
    if HasQuestTooltipData(node.id) then shown = pcall(GameTooltip.SetHyperlink, GameTooltip, "quest:" .. node.id) end
    if not shown or not GameTooltip:IsOwned(button) or GameTooltip:NumLines() == 0 then
        GameTooltip:SetOwner(button, "ANCHOR_RIGHT")
        GameTooltip:ClearLines()
        GameTooltip:AddLine(node.name, 1, 0.82, 0)
        RequestQuestData(node.id)
    end

    AddQuestStatusToTooltip(node.id, node.quest, node)
    GameTooltip:AddDoubleLine(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_QUESTID") .. ":"), tostring(node.id), 0.9, 0.9, 0.9, 1, 1, 1)
    if node.outside then GameTooltip:AddLine(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_QUESTOUTSIDE")), 1, 0.82, 0) end
    local note = AzerothCompendium:GetQuestNote(node.id)
    if note then GameTooltip:AddLine(AzerothCompendium:GetCompendiumTooltipLabel(note), 1, 0.82, 0, true) end
    AzerothCompendium:AddQuestSplitTooltipLines(node.id)
    local giver = AzerothCompendium.QUESTGIVERS and AzerothCompendium.QUESTGIVERS[node.id]
    local startItem = AzerothCompendium.QUESTSTARTITEMS and AzerothCompendium.QUESTSTARTITEMS[node.id]
    if startItem then
        local name, link = AzerothCompendium:GetItemDisplay(startItem[1])
        local itemText = link or name or startItem[2] or (startItem[1] and ("Item " .. tostring(startItem[1])))
        if itemText then GameTooltip:AddLine(AzerothCompendium:GetCompendiumTooltipLabel(format("%s: %s", _G.ITEM or "Item", itemText)), 1, 0.82, 0) end
        if giver and giver[5] then GameTooltip:AddLine(AzerothCompendium:GetCompendiumTooltipLabel(format("%s: %s", _G.SOURCE or "Source", giver[5])), 0.75, 0.75, 0.75) end
    elseif giver then
        local mapID, _, _, instanceID = AzerothCompendium:GetQuestGiverLocation(node.id)
        local mapName = AzerothCompendium:GetQuestGiverInstanceName(instanceID) or (mapID and GetMapName(mapID))
        local text = giver[5] or mapName
        if giver[5] and mapName then text = format("%s (%s)", giver[5], mapName) end
        if text then GameTooltip:AddDoubleLine(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_QUESTGIVER")), text, 0.9, 0.9, 0.9, 1, 1, 1) end
    end

    AddRewardsToTooltip(node.id)
    if AzerothCompendium:IsQuestActive(node.id) then
        GameTooltip:AddDoubleLine(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_LEFTCLICK") .. ":"), AzerothCompendium:Trans("LID_SHOWQUESTOBJECTIVE"), 0.9, 0.9, 0.9, 1, 0.82, 0)
    elseif AzerothCompendium:IsQuestStartInInstance(node.id) then
        GameTooltip:AddLine(AzerothCompendium:GetCompendiumTooltipLabel(format(AzerothCompendium:Trans("LID_QUESTSTARTSININSTANCE"), node.name)), 1, 0.82, 0)
    elseif giver then
        local locationText = startItem and "LID_SHOWQUESTITEMSOURCE" or "LID_SHOWQUESTGIVER"
        GameTooltip:AddDoubleLine(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_LEFTCLICK") .. ":"), AzerothCompendium:Trans(locationText), 0.9, 0.9, 0.9, 1, 0.82, 0)
    end

    GameTooltip:AddDoubleLine(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_RIGHTCLICK") .. ":"), AzerothCompendium:Trans("LID_SHAREQUEST"), 0.9, 0.9, 0.9, 1, 0.82, 0)
    GameTooltip:AddDoubleLine(AzerothCompendium:GetCompendiumTooltipLabel((_G.SHIFT_KEY_TEXT or "Shift") .. " + " .. AzerothCompendium:Trans("LID_LEFTCLICK") .. ":"), AzerothCompendium:Trans("LID_CHANNEL_EDITBOX"), 0.9, 0.9, 0.9, 1, 0.82, 0)
    GameTooltip:AddDoubleLine(AzerothCompendium:GetCompendiumTooltipLabel((_G.ALT_KEY_TEXT or "Alt") .. " + " .. AzerothCompendium:Trans("LID_LEFTCLICK") .. ":"), "Wowhead", 0.9, 0.9, 0.9, 1, 0.82, 0)
    GameTooltip:AddDoubleLine(AzerothCompendium:GetCompendiumTooltipLabel((_G.SHIFT_KEY_TEXT or "Shift") .. " + " .. AzerothCompendium:Trans("LID_RIGHTCLICK") .. ":"), AzerothCompendium:Trans(AzerothCompendium:IsQuestIgnored(node.id) and "LID_UNIGNOREQUEST" or "LID_IGNOREQUEST"), 0.9, 0.9, 0.9, 1, 0.82, 0)

    GameTooltip:Show()
end

local SHARE_ERRORS = {
    nogroup = "LID_SHAREQUESTNOGROUP",
    notinlog = "LID_SHAREQUESTNOTINLOG",
    notshareable = "LID_SHAREQUESTNOTSHAREABLE",
    unsupported = "LID_SHAREQUESTUNSUPPORTED",
}

local function ShareNodeQuest(node)
    local shared, reason = AzerothCompendium:ShareQuest(node.id)
    if not shared then AzerothCompendium:INFO(format(AzerothCompendium:Trans(SHARE_ERRORS[reason] or "LID_SHAREQUESTNOTSHAREABLE"), node.name)) end
end

local function GetActiveQuestFallbackMapID(node, inst)
    local id = node.id
    if AzerothCompendium:IsQuestReadyForTurnIn(id) then
        local ender = AzerothCompendium.QUESTENDERS and AzerothCompendium.QUESTENDERS[id]
        if ender and ender[1] then return ender[1] end
    else
        local objMapID = AzerothCompendium:GetQuestObjectiveLocation(id)
        if objMapID then return objMapID end
        if IsInsideSection(node.section) or (AzerothCompendium.QUESTINSIDE and AzerothCompendium.QUESTINSIDE[id] == true) then
            local entrance = inst and AzerothCompendium:GetInstanceEntrance(inst)
            if entrance and entrance[1] then return entrance[1] end
        end
    end

    local mapID = AzerothCompendium:GetQuestGiverLocation(id)
    if mapID then return mapID end
    local ender = AzerothCompendium.QUESTENDERS and AzerothCompendium.QUESTENDERS[id]

    return ender and ender[1] or nil
end

local function ShowNodeOnMap(node, inst)
    if node.step then
        local step = node.step
        if step.mapID == nil then return end
        local waypointSet, reason = AzerothCompendium:SetMapWaypoint(step.mapID, step.x, step.y)
        if waypointSet then
            AzerothCompendium:OpenWorldMapTo(step.mapID)
        elseif reason == "combat" then
            AzerothCompendium:INFO(AzerothCompendium:Trans("LID_WAYPOINTCOMBAT"))
        end

        return
    end

    if AzerothCompendium:IsQuestActive(node.id) then
        local opened, reason = AzerothCompendium:ShowActiveQuestOnMap(node.id, GetActiveQuestFallbackMapID(node, inst))
        if not opened and reason == "combat" then AzerothCompendium:INFO(AzerothCompendium:Trans("LID_WAYPOINTCOMBAT")) end

        return
    end

    if AzerothCompendium:IsQuestStartInInstance(node.id) then
        AzerothCompendium:INFO(format(AzerothCompendium:Trans("LID_QUESTSTARTSININSTANCE"), node.name))

        return
    end

    local waypointSet, reason = AzerothCompendium:SetQuestWaypoint(node.id)
    if waypointSet then
        local mapID = AzerothCompendium:GetQuestGiverLocation(node.id)
        AzerothCompendium:OpenWorldMapTo(mapID)
    else
        local message = reason == "combat" and "LID_WAYPOINTCOMBAT" or "LID_NOQUESTGIVER"
        AzerothCompendium:INFO(AzerothCompendium:Trans(message))
    end
end

local function ToggleNodeIgnore(node, owner)
    if node == nil or IsShiftKeyDown == nil or not IsShiftKeyDown() then return false end
    local ignored = AzerothCompendium:ToggleQuestIgnored(node.id)
    if AzerothCompendium.RefreshCompendium then AzerothCompendium:RefreshCompendium() end
    if AzerothCompendium.QuestWidget and AzerothCompendium.QuestWidget.Refresh then AzerothCompendium.QuestWidget:Refresh() end
    if ignored and AzerothCompendium:IsHideIgnoredQuests() then
        AzerothCompendium:HideGameTooltip()
    elseif owner and GameTooltip:IsOwned(owner) and owner:IsShown() then
        local onEnter = owner:GetScript("OnEnter")
        if onEnter then onEnter(owner) end
    end

    return true
end

local function OnNodeClick(button, mouseButton)
    local node = button.node
    if node == nil or button.tree.dragMoved or Spoiler.IsMasked(node) then return end
    if mouseButton == "RightButton" then
        if node.step then return end
        if ToggleNodeIgnore(node, button) then return end

        return ShareNodeQuest(node)
    end

    if LinkNodeInChat(node) then return end
    if AzerothCompendium:ShowQuestWowheadLink(node.id, nil, node) then return end
    ShowNodeOnMap(node, button.tree and button.tree.instance)
end

local function CreateBorder(frame, layer, sublevel, thickness)
    thickness = thickness or 3
    local edges = {}
    for index = 1, 4 do
        edges[index] = frame:CreateTexture(nil, layer, nil, sublevel)
    end

    edges[1]:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, 0)
    edges[1]:SetPoint("TOPRIGHT", frame, "TOPRIGHT", 0, 0)
    edges[1]:SetHeight(thickness)
    edges[2]:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 0, 0)
    edges[2]:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 0, 0)
    edges[2]:SetHeight(thickness)
    edges[3]:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, 0)
    edges[3]:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 0, 0)
    edges[3]:SetWidth(thickness)
    edges[4]:SetPoint("TOPRIGHT", frame, "TOPRIGHT", 0, 0)
    edges[4]:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 0, 0)
    edges[4]:SetWidth(thickness)
    function edges:SetColor(r, g, b, a)
        for _, edge in ipairs(self) do
            edge:SetColorTexture(r, g, b, a)
        end
    end

    return edges
end

local ModernStyle = {
    box = {0.11, 0.115, 0.133, 1},
    node = {0.175, 0.183, 0.212, 1},
    hover = {1, 1, 1, 0.06},
}

function ModernStyle.Skin(frame, background, border, color, radius)
    local Theme = AzerothCompendium.Theme
    local record = Theme:NewRecord(frame)
    Theme:Hide(record, background)
    for _, edge in ipairs(border) do
        Theme:Hide(record, edge)
    end

    Theme:Round(record, frame, "BACKGROUND", -8, color, radius)
    return record
end

function ModernStyle.SkinNode(node, highlight)
    local Theme = AzerothCompendium.Theme
    local record = ModernStyle.Skin(node, node.background, node.border, ModernStyle.node, Theme.radius.control)
    Theme:Hide(record, highlight)
    Theme:Round(record, node, "HIGHLIGHT", 0, ModernStyle.hover, Theme.radius.control)
    local anchor = Theme:Anchor(node)
    anchor:SetWidth(3)
    anchor:SetPoint("TOPLEFT", node, "TOPLEFT", 0, -6)
    anchor:SetPoint("BOTTOMLEFT", node, "BOTTOMLEFT", 0, 6)
    node.accent = Theme:Round(record, node, "BORDER", 0, Theme.colors.muted, 1.5, anchor)
    Theme:ApplyRecord(record, Theme:IsModern())
end

function ModernStyle.SkinPanel(frame, color)
    local Theme = AzerothCompendium.Theme
    local record = ModernStyle.Skin(frame, frame.background, frame.border, color or ModernStyle.box, Theme.radius.panel)
    Theme:ApplyRecord(record, Theme:IsModern())
end

local function CreateRewardIcon(node)
    local button = CreateFrame("Button", nil, node)
    button:SetSize(ICON_SIZE, ICON_SIZE)
    button.qualityFrame = button:CreateTexture(nil, "BACKGROUND")
    button.qualityFrame:SetPoint("TOPLEFT", button, "TOPLEFT", -1, 1)
    button.qualityFrame:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", 1, -1)
    button.qualityFrame:SetColorTexture(0.9, 0.75, 0.3, 0.9)
    button.icon = button:CreateTexture(nil, "ARTWORK")
    button.icon:SetAllPoints(button)
    button.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    button.count = button:CreateFontString(nil, "OVERLAY", "NumberFontNormalSmall")
    button.count:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", 3, -2)
    button:SetScript("OnMouseDown", function(sel, mouseButton) node.tree:StartDrag(mouseButton) end)
    button:SetScript("OnEnter", function(sel)
        GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
        if GameTooltip.SetItemByID then
            GameTooltip:SetItemByID(sel.itemID)
        else
            GameTooltip:SetHyperlink("item:" .. sel.itemID)
        end

        GameTooltip:AddLine(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans(sel.provided and "LID_QUESTPROVIDEDITEM" or sel.choice and "LID_QUESTCHOICE" or "LID_QUESTREWARDS")), 1, 0.82, 0)
        GameTooltip:Show()
    end)

    button:SetScript("OnLeave", function() AzerothCompendium:HideGameTooltip() end)
    button:SetScript("OnClick", function(sel)
        local _, link = AzerothCompendium:GetItemDisplay(sel.itemID)
        if link and IsModifiedClick and IsModifiedClick() and HandleModifiedItemClick then HandleModifiedItemClick(link) end
    end)

    return button
end

local function CreateNode(canvas, tree)
    local node = CreateFrame("Button", nil, canvas)
    node.tree = tree
    node.acoKeepLight = true
    node:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    node.background = node:CreateTexture(nil, "BACKGROUND")
    node.background:SetAllPoints(node)
    node.background:SetColorTexture(0.06, 0.06, 0.08, 0.95)
    node.border = CreateBorder(node, "BORDER", 0)
    local highlight = node:CreateTexture(nil, "HIGHLIGHT")
    highlight:SetAllPoints(node)
    highlight:SetColorTexture(1, 1, 1, 0.08)
    node.statusIcon = node:CreateTexture(nil, "ARTWORK")
    node.statusIcon:SetSize(STATUS_ICON_SIZE, STATUS_ICON_SIZE)
    node.statusIcon:SetPoint("TOPLEFT", node, "TOPLEFT", NODE_PAD_X - 1, -NODE_PAD_TOP)
    node.title = node:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    node.title:SetPoint("LEFT", node.statusIcon, "RIGHT", 3, 0)
    node.outsideIcon = node:CreateTexture(nil, "ARTWORK")
    node.outsideIcon:SetSize(STATUS_ICON_SIZE, STATUS_ICON_SIZE)
    node.outsideIcon:SetPoint("TOPRIGHT", node, "TOPRIGHT", -NODE_PAD_X + 1, -NODE_PAD_TOP)
    node.outsideIcon:SetTexture(OUTSIDE_ICON)
    node.outsideIcon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    node.outsideIcon:Hide()
    node.noteIcon = node:CreateTexture(nil, "ARTWORK")
    node.noteIcon:SetSize(STATUS_ICON_SIZE, STATUS_ICON_SIZE)
    node.noteIcon:SetTexture("Interface\\FriendsFrame\\InformationIcon")
    node.noteIcon:Hide()
    node.groupText = node:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    node.groupText:SetJustifyH("RIGHT")
    node.groupText:SetWordWrap(false)
    node.groupText:Hide()
    node.title:SetPoint("RIGHT", node, "RIGHT", -NODE_PAD_X, 0)
    node.title:SetJustifyH("LEFT")
    node.title:SetWordWrap(false)
    node.levelText = node:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    node.levelText:SetJustifyH("LEFT")
    node.levelText:SetWordWrap(false)
    node.classText = node:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    node.classText:SetJustifyH("RIGHT")
    node.classText:SetWordWrap(false)
    node.professionText = node:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    node.professionText:SetJustifyH("LEFT")
    node.professionText:SetWordWrap(false)
    node.professionText:SetTextColor(0.75, 0.75, 0.75)
    node.requiredItemText = node:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    node.requiredItemText:SetJustifyH("LEFT")
    node.requiredItemText:SetWordWrap(false)
    node.requiredItemText:SetTextColor(0.75, 0.75, 0.75)
    node.requiredRepText = node:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    node.requiredRepText:SetJustifyH("LEFT")
    node.requiredRepText:SetWordWrap(false)
    node.requiredRepText:SetTextColor(0.75, 0.75, 0.75)
    node.optionalText = node:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    node.optionalText:SetJustifyH("LEFT")
    node.optionalText:SetWordWrap(false)
    node.optionalText:SetTextColor(0.55, 0.8, 1)
    node.phaseText = node:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    node.phaseText:SetJustifyH("LEFT")
    node.phaseText:SetWordWrap(false)
    node.phaseText:SetTextColor(0.75, 0.75, 0.75)
    node.noteText = node:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    node.noteText:SetJustifyH("LEFT")
    node.noteText:SetWordWrap(true)
    node.noteText:SetTextColor(1, 0.82, 0)
    node.rewardLabel = node:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    node.rewardLabel:SetJustifyH("LEFT")
    node.rewardLabel:SetText(AzerothCompendium:Trans("LID_QUESTREWARDS") .. ":")
    node.overflow = node:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    node.overflow:SetJustifyH("RIGHT")
    node.xpText = node:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    node.xpText:SetJustifyH("LEFT")
    node.xpText:SetWordWrap(false)
    node.moneyText = node:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    node.moneyText:SetJustifyH("RIGHT")
    node.moneyText:SetWordWrap(false)
    node.icons = {}
    node.providedLabel = node:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    node.providedLabel:SetJustifyH("LEFT")
    node.providedIcon = CreateRewardIcon(node)
    node.providedIcon.provided = true
    node.providedName = node:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    node.providedName:SetJustifyH("LEFT")
    node.providedName:SetWordWrap(false)
    ModernStyle.SkinNode(node, highlight)
    node:SetScript("OnEnter", function(sel)
        sel.tree:SetQuestHighlight(sel.node and sel.node.id)
        ShowNodeTooltip(sel)
    end)

    node:SetScript("OnLeave", function(sel)
        sel.tree:SetQuestHighlight(nil)
        AzerothCompendium:HideGameTooltip()
    end)
    node:SetScript("OnMouseDown", function(sel, mouseButton) sel.tree:StartDrag(mouseButton) end)
    node:SetScript("OnClick", OnNodeClick)

    return node
end

local function GetRewardEntries(questID)
    local rewards = Spoiler.Rewards(questID)
    local entries = {}
    if rewards == nil then return entries, nil end
    for _, entry in ipairs(rewards.items or {}) do
        tinsert(entries, {entry[1], entry[2] or 1, false})
    end

    for _, entry in ipairs(rewards.choices or {}) do
        tinsert(entries, {entry[1], entry[2] or 1, true})
    end

    return entries, rewards
end

local function GetProvidedItem(questID, node)
    if node and node.step and node.step.provides ~= nil then return node.step.provides end
    for _, attunement in pairs(AzerothCompendium.ATTUNEMENTS or {}) do
        if attunement.key ~= nil and attunement.opens == nil then
            for _, doneID in ipairs(attunement.done or {}) do
                if doneID == questID then return attunement.key end
            end
        end
    end

    return nil
end

local function GetNodeNote(node)
    if node == nil or Spoiler.IsMasked(node) then return nil end
    if node.step then
        local step = node.step
        local base = step.shortKey and AzerothCompendium:Trans(step.shortKey) or nil
        if step.shards and not AzerothCompendium:IsAttunementStepDone(step) then
            local owned, total = AzerothCompendium:CountAttunementShards(step.shards)
            if total > 0 then return base and format("%s (%d/%d)", base, owned, total) or format("%d/%d", owned, total) end
        end

        if step.item == nil and step.factionID ~= nil and not AzerothCompendium:IsAttunementStepDone(step) then
            local rep = AzerothCompendium:GetFactionReputation(step.factionID)
            local prog = rep and AzerothCompendium.FormatReputationProgress and AzerothCompendium:FormatReputationProgress(rep)
            if prog then return base and format("%s · %s", prog, base) or prog end
        end

        return base
    end

    if node.phases and node.phases.outsideObjective then return AzerothCompendium:GetQuestSplitNote(node.id, "outside") end
    if node.phases and node.phases.splitInside then return AzerothCompendium:GetQuestSplitNote(node.id, "inside") end
    if node.phases and node.phases.afterObjective then return AzerothCompendium:GetQuestSplitNote(node.id, "after") end

    return AzerothCompendium:GetQuestNote(node.id)
end

local function GetNodeRequiredLevel(node)
    if node and node.step then return nil end
    local level = AzerothCompendium:GetQuestRequiredLevel(node.quest or node.id)

    return type(level) == "number" and level > 0 and level or nil
end

local function GetPhaseText(node, phases)
    phases = phases or node.phases
    if phases == nil or Spoiler.IsMasked(node) then return nil end
    if phases.accept then
        local startItem = AzerothCompendium.QUESTSTARTITEMS and AzerothCompendium.QUESTSTARTITEMS[node.id]
        if startItem then
            local name = AzerothCompendium:GetItemDisplay(startItem[1])
            local itemName = name or startItem[2] or (startItem[1] and ("Item " .. tostring(startItem[1])))
            if itemName then return format("%s: %s", _G.ITEM or "Item", itemName) end
        end

        local giver = AzerothCompendium.QUESTGIVERS and AzerothCompendium.QUESTGIVERS[node.id]
        return giver and giver[5] and format("%s: %s", AzerothCompendium:Trans("LID_QUESTGIVER"), giver[5]) or nil
    end

    if phases.turnin then
        local ender = AzerothCompendium.QUESTENDERS and AzerothCompendium.QUESTENDERS[node.id]
        return ender and ender[5] and format("%s: %s", AzerothCompendium:Trans("LID_QUESTENDER"), ender[5]) or nil
    end

    return AzerothCompendium:Trans("LID_QUESTPHASEDO")
end

local function IsCompactNode(node)
    return node.step ~= nil or node.phases ~= nil and not node.phases.turnin
end

local function GetNoteHeight(note, width, tree)
    if note == nil then return 0 end
    local textW = max(80, (width or NODE_MIN_W) - 2 * NODE_PAD_X)
    if tree and tree.canvas then
        if tree.noteMeasure == nil then
            local measure = tree.canvas:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
            measure:SetJustifyH("LEFT")
            measure:SetWordWrap(true)
            measure:Hide()
            tree.noteMeasure = measure
        end

        tree.noteMeasure:SetWidth(textW)
        tree.noteMeasure:SetHeight(0)
        tree.noteMeasure:SetText(note)
        local measured = tree.noteMeasure:GetStringHeight()
        if type(measured) == "number" and measured > 0 then return max(2 * TEXT_LINE_H, ceil((measured + 2) / TEXT_LINE_H) * TEXT_LINE_H) end
    end

    local charsPerLine = max(18, floor(textW / 5.5))

    return max(2, ceil(#note / charsPerLine)) * TEXT_LINE_H
end

local function GetNodeHeight(node, metrics, width, tree)
    metrics = metrics or TREE_METRICS.normal
    local height = metrics.padTop + TITLE_H + metrics.padBottom
    if metrics.compact then return height end
    if GetPhaseText(node) then height = height + TEXT_LINE_H end
    local note = GetNodeNote(node)
    if note then height = height + GetNoteHeight(note, width, tree) end
    if GetProvidedItem(node.id, node) then height = height + REWARD_LINE_H end
    if not IsCompactNode(node) then height = height + REWARD_LINE_H + TEXT_LINE_H end

    if GetNodeRequiredLevel(node) or AzerothCompendium:GetQuestClasses(node.id) then height = height + TEXT_LINE_H end
    if AzerothCompendium:GetQuestProfessionText(node.id) then height = height + TEXT_LINE_H end
    if not Spoiler.IsMasked(node) and AzerothCompendium:GetQuestRequiredItem(node.id) then height = height + TEXT_LINE_H end
    if AzerothCompendium:GetQuestRequiredReputation(node.id) then height = height + TEXT_LINE_H end
    if not node.step and AzerothCompendium:IsQuestOptional(node.id) then height = height + TEXT_LINE_H end

    return height
end

local function PlaceLine(region, button, y, height)
    region:ClearAllPoints()
    region:SetPoint("TOPLEFT", button, "TOPLEFT", NODE_PAD_X, -y)
    region:SetPoint("TOPRIGHT", button, "TOPRIGHT", -NODE_PAD_X, -y)
    region:SetHeight(height)
end

local function UpdateNode(button, node, width, metrics)
    metrics = metrics or TREE_METRICS.normal
    local padTop = metrics.padTop
    button.node = node
    button:SetSize(width, node.h)
    button.statusIcon:ClearAllPoints()
    button.statusIcon:SetPoint("TOPLEFT", button, "TOPLEFT", NODE_PAD_X - 1, -padTop)
    button.outsideIcon:ClearAllPoints()
    button.outsideIcon:SetPoint("TOPRIGHT", button, "TOPRIGHT", -NODE_PAD_X + 1, -padTop)
    local status = GetQuestStatus(node.id, node)
    local ignored = AzerothCompendium:IsQuestIgnored(node.id)
    local visualStatus = ignored and "ignored" or status
    local statusIcon = STATUS_ICON[visualStatus]
    button.statusIcon:SetTexture(statusIcon[1])
    button.statusIcon:SetDesaturated(statusIcon[2])
    local tint = statusIcon[3]
    button.statusIcon:SetVertexColor(tint and tint[1] or 1, tint and tint[2] or 1, tint and tint[3] or 1)
    button:SetAlpha(ignored and 0.6 or status == "skipped" and 0.65 or 1)
    local color = GetQuestDifficultyColorCode(node.level)
    local prefix = ""
    local masked = Spoiler.IsMasked(node)
    local note = GetNodeNote(node)
    local startItem = not masked and AzerothCompendium.QUESTSTARTITEMS and AzerothCompendium.QUESTSTARTITEMS[node.id]
    local iconItemID = startItem and startItem[1] or node.step and node.step.item
    if iconItemID then
        local _, _, _, _, icon = AzerothCompendium:GetItemDisplay(iconItemID)
        prefix = format("|T%s:%d:%d:0:0:64:64:5:59:5:59|t ", tostring(icon or 134400), STATUS_ICON_SIZE, STATUS_ICON_SIZE)
    elseif node.step and node.step.factionID then
        prefix = format("|T%s:%d:%d:0:0:64:64:5:59:5:59|t ", "Interface\\Icons\\INV_Shirt_GuildTabard_01", STATUS_ICON_SIZE, STATUS_ICON_SIZE)
    end

    if node.outside then button.outsideIcon:Show() else button.outsideIcon:Hide() end
    button.title:ClearAllPoints()
    button.title:SetPoint("LEFT", button.statusIcon, "RIGHT", 3, 0)

    local rightInset = node.outside and NODE_PAD_X + STATUS_ICON_SIZE + 3 or NODE_PAD_X
    if metrics.compact and note then
        button.noteIcon:ClearAllPoints()
        button.noteIcon:SetPoint("TOPRIGHT", button, "TOPRIGHT", -rightInset + 1, -padTop)
        button.noteIcon:Show()
        rightInset = rightInset + STATUS_ICON_SIZE + 3
    else
        button.noteIcon:Hide()
    end

    local groupCount, groupTotal = GetGroupQuestCount(node.id)
    if groupCount then
        button.groupText:ClearAllPoints()
        button.groupText:SetPoint("RIGHT", button, "TOPRIGHT", -rightInset, -(padTop + STATUS_ICON_SIZE / 2))
        button.groupText:SetText(format("%d/%d", groupCount, groupTotal))
        if groupCount >= groupTotal then
            button.groupText:SetTextColor(0.4, 0.9, 0.4)
        elseif groupCount > 0 then
            button.groupText:SetTextColor(1, 0.82, 0)
        else
            button.groupText:SetTextColor(0.6, 0.6, 0.6)
        end

        button.groupText:Show()
        button.title:SetPoint("RIGHT", button.groupText, "LEFT", -4, 0)
    else
        button.groupText:Hide()
        button.title:SetPoint("RIGHT", button, "RIGHT", -rightInset, 0)
    end

    button.title:SetText(prefix .. color .. "[" .. node.level .. "] " .. Spoiler.Name(node) .. "|r")
    local border = STATUS_BORDER[visualStatus]
    button.border:SetColor(border[1], border[2], border[3], border[4])
    AzerothCompendium.Theme:Paint(button.accent, border)
    if metrics.compact then
        button.levelText:Hide()
        button.classText:Hide()
        button.professionText:Hide()
        button.requiredItemText:Hide()
        button.requiredRepText:Hide()
        button.optionalText:Hide()
        button.noteText:Hide()
        button.phaseText:Hide()
        button.providedLabel:Hide()
        button.providedIcon:Hide()
        button.providedName:Hide()
        button.rewardLabel:Hide()
        button.overflow:Hide()
        button.xpText:Hide()
        button.moneyText:Hide()
        for _, icon in ipairs(button.icons) do
            icon:Hide()
        end

        button:Show()

        return
    end

    local y = padTop + TITLE_H
    local requiredLevel = GetNodeRequiredLevel(node)
    local classText = AzerothCompendium:GetQuestClassText(node.id)
    if requiredLevel then
        PlaceLine(button.levelText, button, y, TEXT_LINE_H)
        button.levelText:SetText(AzerothCompendium:Trans("LID_REQUIRESLEVEL", nil, requiredLevel))
        local playerLevel = UnitLevel and UnitLevel("player") or requiredLevel
        if playerLevel < requiredLevel then
            button.levelText:SetTextColor(1, 0.25, 0.25)
        else
            button.levelText:SetTextColor(0.75, 0.75, 0.75)
        end

        button.levelText:Show()
    else
        button.levelText:Hide()
    end

    if classText then
        PlaceLine(button.classText, button, y, TEXT_LINE_H)
        button.classText:SetText(classText)
        button.classText:Show()
    else
        button.classText:Hide()
    end

    if requiredLevel or classText then y = y + TEXT_LINE_H end
    local profText = AzerothCompendium:GetQuestProfessionText(node.id)
    if profText then
        PlaceLine(button.professionText, button, y, TEXT_LINE_H)
        button.professionText:SetText(AzerothCompendium:Trans("LID_REQUIRESPROFESSION", nil, profText))
        button.professionText:Show()
        y = y + TEXT_LINE_H
    else
        button.professionText:Hide()
    end

    local reqItemText = not masked and AzerothCompendium:GetQuestRequiredItemText(node.id)
    if reqItemText then
        PlaceLine(button.requiredItemText, button, y, TEXT_LINE_H)
        button.requiredItemText:SetText(AzerothCompendium:Trans("LID_REQUIRESITEM", nil, reqItemText))
        button.requiredItemText:Show()
        y = y + TEXT_LINE_H
    else
        button.requiredItemText:Hide()
    end

    local reqRepText, reqRepMet = AzerothCompendium:GetQuestRequiredReputationText(node.id)
    if reqRepText then
        PlaceLine(button.requiredRepText, button, y, TEXT_LINE_H)
        button.requiredRepText:SetText(AzerothCompendium:Trans("LID_REQUIRESREP", nil, reqRepText))
        if reqRepMet then
            button.requiredRepText:SetTextColor(0.25, 1, 0.25)
        else
            button.requiredRepText:SetTextColor(1, 0.35, 0.35)
        end

        button.requiredRepText:Show()
        y = y + TEXT_LINE_H
    else
        button.requiredRepText:Hide()
    end

    if not node.step and AzerothCompendium:IsQuestOptional(node.id) then
        PlaceLine(button.optionalText, button, y, TEXT_LINE_H)
        button.optionalText:SetText(AzerothCompendium:Trans(status == "skipped" and "LID_QUESTSKIPPED" or "LID_OPTIONAL"))
        button.optionalText:Show()
        y = y + TEXT_LINE_H
    else
        button.optionalText:Hide()
    end

    if note then
        local noteH = GetNoteHeight(note, width, button.tree)
        PlaceLine(button.noteText, button, y, noteH)
        button.noteText:SetText(note)
        button.noteText:Show()
        y = y + noteH
    else
        button.noteText:Hide()
    end

    local phaseText = GetPhaseText(node)
    if phaseText then
        PlaceLine(button.phaseText, button, y, TEXT_LINE_H)
        button.phaseText:SetText(phaseText)
        button.phaseText:Show()
        y = y + TEXT_LINE_H
    else
        button.phaseText:Hide()
    end

    local providedItem = not masked and GetProvidedItem(node.id, node)
    if providedItem then
        local name, _, quality, _, texture = AzerothCompendium:GetItemDisplay(providedItem)
        if name == nil and C_Item and C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(providedItem) end
        local itemColor = quality and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[quality]
        button.providedLabel:SetText(AzerothCompendium:Trans("LID_QUESTPROVIDEDITEM") .. ":")
        button.providedLabel:ClearAllPoints()
        button.providedLabel:SetPoint("LEFT", button, "TOPLEFT", NODE_PAD_X, -(y + REWARD_LINE_H / 2))
        button.providedLabel:Show()
        local icon = button.providedIcon
        icon.itemID = providedItem
        icon.icon:SetTexture(texture or 134400)
        icon.qualityFrame:SetColorTexture(itemColor and itemColor.r or 0.9, itemColor and itemColor.g or 0.75, itemColor and itemColor.b or 0.3, 0.9)
        icon.count:SetText("")
        icon:ClearAllPoints()
        icon:SetPoint("LEFT", button.providedLabel, "RIGHT", 6, 0)
        icon:Show()
        button.providedName:ClearAllPoints()
        button.providedName:SetPoint("LEFT", icon, "RIGHT", 4, 0)
        button.providedName:SetPoint("RIGHT", button, "RIGHT", -NODE_PAD_X, 0)
        button.providedName:SetText((itemColor and itemColor.hex or "") .. (name or ("Item " .. providedItem)) .. (itemColor and itemColor.hex and "|r" or ""))
        button.providedName:Show()
        y = y + REWARD_LINE_H
    else
        button.providedLabel:Hide()
        button.providedIcon:Hide()
        button.providedName:Hide()
    end

    if IsCompactNode(node) then
        button.rewardLabel:Hide()
        button.overflow:Hide()
        button.xpText:Hide()
        button.moneyText:Hide()
        for _, icon in ipairs(button.icons) do
            icon:Hide()
        end

        button:Show()

        return
    end

    button.xpText:Show()
    button.moneyText:Show()
    local entries, rewards = GetRewardEntries(node.id)
    local shown = 0
    button.rewardLabel:SetText(AzerothCompendium:Trans("LID_QUESTREWARDS") .. ":")
    button.rewardLabel:ClearAllPoints()
    button.rewardLabel:SetPoint("LEFT", button, "TOPLEFT", NODE_PAD_X, -(y + REWARD_LINE_H / 2))
    button.rewardLabel:Show()
    button.overflow:Hide()
    if #entries > 0 then
        local step = ICON_SIZE + ICON_GAP
        local free = width - 2 * NODE_PAD_X - (button.rewardLabel:GetStringWidth() or 0) - 6
        local capacity = max(1, floor((free + ICON_GAP) / step))
        shown = #entries
        if shown > capacity then shown = max(1, capacity - 1) end
        for index = 1, shown do
            local icon = button.icons[index]
            if icon == nil then
                icon = CreateRewardIcon(button)
                button.icons[index] = icon
            end

            local entry = entries[index]
            local _, _, quality, _, texture = AzerothCompendium:GetItemDisplay(entry[1])
            icon.itemID = entry[1]
            AzerothCompendium:UpdateWishlistStar(icon, icon.icon, entry[1])
            icon.choice = entry[3]
            icon.icon:SetTexture(texture or 134400)
            icon.count:SetText(entry[2] > 1 and entry[2] or "")
            local qualityColor = quality ~= nil and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[quality]
            if qualityColor then
                icon.qualityFrame:SetColorTexture(qualityColor.r, qualityColor.g, qualityColor.b, 1)
            else
                icon.qualityFrame:SetColorTexture(0.4, 0.4, 0.4, 1)
            end
            icon:ClearAllPoints()
            icon:SetPoint("RIGHT", button, "TOPRIGHT", -NODE_PAD_X - (shown - index) * step, -(y + REWARD_LINE_H / 2))
            icon:Show()
        end

        if #entries > shown then
            button.overflow:ClearAllPoints()
            button.overflow:SetPoint("RIGHT", button.icons[1], "LEFT", -3, 0)
            button.overflow:SetText("+" .. (#entries - shown))
            button.overflow:Show()
        end
    end

    y = y + REWARD_LINE_H

    for index = shown + 1, #button.icons do
        button.icons[index]:Hide()
    end

    PlaceLine(button.xpText, button, y, TEXT_LINE_H)
    PlaceLine(button.moneyText, button, y, TEXT_LINE_H)
    local xp = AzerothCompendium:GetQuestRewardXP(node.id)
    local money = rewards and rewards.money or 0
    button.xpText:SetText(xp .. " " .. AzerothCompendium:Trans("LID_QUESTXPSHORT"))
    button.moneyText:SetText(GetMoneyText(money))
    if xp > 0 then button.xpText:SetTextColor(1, 1, 1) else button.xpText:SetTextColor(1, 0.25, 0.25) end
    if money > 0 then button.moneyText:SetTextColor(1, 1, 1) else button.moneyText:SetTextColor(1, 0.25, 0.25) end
    button:Show()
end

local function SortNodes(a, b)
    if a.level ~= b.level then return a.level < b.level end
    if a.name ~= b.name then return a.name < b.name end

    return a.id < b.id
end

local function ComputeLayers(nodes)
    for _, node in ipairs(nodes) do
        node.layer = nil
    end

    local Layer
    local function ParentLayer(parent, section, stack)
        if parent.section == section then return Layer(parent, stack) + 1 end
        if parent.section < section or stack[parent] then return 0 end
        stack[parent] = true
        local layer = 0
        for _, grandParent in ipairs(parent.parents) do
            layer = max(layer, ParentLayer(grandParent, section, stack))
        end

        stack[parent] = nil

        return layer
    end

    Layer = function(node, stack)
        if node.layer ~= nil then return node.layer end
        if stack[node] then return 0 end
        stack[node] = true
        local layer = 0
        for _, parent in ipairs(node.parents) do
            local parentLayer = ParentLayer(parent, node.section, stack)
            if parent.section > node.section then parentLayer = max(0, parentLayer - 1) end
            layer = max(layer, parentLayer)
        end

        stack[node] = nil
        node.layer = layer

        return layer
    end

    for _, node in ipairs(nodes) do
        Layer(node, {})
    end
end

local function BuildComponents(nodes, include)
    local owner = {}
    local components = {}
    for _, start in ipairs(nodes) do
        if owner[start] == nil then
            local component = {
                nodes = {},
                level = math.huge,
                hasTop = false
            }

            owner[start] = component
            local stack = {start}
            while #stack > 0 do
                local node = tremove(stack)
                tinsert(component.nodes, node)
                if node.section <= 2 then component.hasTop = true end
                if node.instance and node.level < component.level then component.level = node.level end
                for _, list in ipairs({node.parents, node.children}) do
                    for _, other in ipairs(list) do
                        if owner[other] == nil and (include == nil or include[other]) then
                            owner[other] = component
                            tinsert(stack, other)
                        end
                    end
                end
            end

            table.sort(component.nodes, SortNodes)
            tinsert(components, component)
        end
    end

    table.sort(components, function(a, b)
        if a.level ~= b.level then return a.level < b.level end

        return SortNodes(a.nodes[1], b.nodes[1])
    end)

    return components
end

local function ArrangeComponent(component, sectionCount)
    sectionCount = sectionCount or SECTION_COUNT
    local layers = {}
    for section = 1, sectionCount do
        layers[section] = {}
    end

    for _, node in ipairs(component.nodes) do
        local list = layers[node.section]
        if list then
            for index = #list + 1, node.layer + 1 do
                list[index] = {}
            end

            tinsert(list[node.layer + 1], node)
        end
    end

    component.layers = {}
    for section = 1, sectionCount do
        component.layers[section] = #layers[section]
    end

    local placed = {}
    local width = 1
    for section = 1, sectionCount do
        for _, layer in ipairs(layers[section]) do
            for _, node in ipairs(layer) do
                local sum = 0
                local count = 0
                for _, parent in ipairs(node.parents) do
                    if placed[parent] then
                        sum = sum + parent.column
                        count = count + 1
                    end
                end

                node.desired = count > 0 and sum / count or nil
            end

            table.sort(layer, function(a, b)
                if (a.desired ~= nil) ~= (b.desired ~= nil) then return a.desired ~= nil end
                if a.desired ~= nil and a.desired ~= b.desired then return a.desired < b.desired end

                return SortNodes(a, b)
            end)

            local cursor = 0
            for _, node in ipairs(layer) do
                local column = cursor
                if node.desired ~= nil then column = max(cursor, floor(node.desired + 0.5)) end
                node.column = column
                cursor = column + 1
                placed[node] = true
                width = max(width, cursor)
            end
        end
    end

    component.width = width
end

local function CreateBox(canvas, titleText, tree)
    local box = CreateFrame("Frame", nil, canvas)
    box.background = box:CreateTexture(nil, "BACKGROUND", nil, -8)
    box.background:SetAllPoints(box)
    box.background:SetColorTexture(0, 0, 0, 0.3)
    box.border = CreateBorder(box, "BACKGROUND", -6)
    box.border:SetColor(0.75, 0.6, 0.25, 0.7)
    box.header = CreateFrame("Button", nil, box)
    box.header:SetPoint("TOPLEFT", box, "TOPLEFT", 1, -1)
    box.header:SetPoint("TOPRIGHT", box, "TOPRIGHT", -1, -1)
    box.header:SetHeight(HEADER_H - 2)
    box.header.background = box.header:CreateTexture(nil, "BACKGROUND")
    box.header.background:SetAllPoints(box.header)
    box.header.background:SetColorTexture(0.75, 0.6, 0.25, 0.16)
    box.header.highlight = box.header:CreateTexture(nil, "HIGHLIGHT")
    box.header.highlight:SetAllPoints(box.header)
    box.header.highlight:SetColorTexture(1, 1, 1, 0.06)
    box.header.toggle = box.header:CreateTexture(nil, "ARTWORK")
    box.header.toggle:SetSize(16, 16)
    box.header.toggle:SetPoint("LEFT", box.header, "LEFT", 8, 0)
    box.title = box.header:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    local font, size = box.title:GetFont()
    if font then box.title:SetFont(font, (size or 16) + 1, "OUTLINE") end
    box.info = AzerothCompendium:CreateInfoButton(box.header, function() return GetSectionTitle(box.section, tree and tree.graph) end, function() return GetSectionInfoText(box.section, tree and tree.graph) end)
    box.info:SetPoint("RIGHT", box.header, "RIGHT", -8, 0)
    box.title:SetPoint("LEFT", box.header, "LEFT", 8, 0)
    box.title:SetPoint("RIGHT", box.info, "LEFT", -4, 0)
    box.title:SetJustifyH("LEFT")
    box.title:SetWordWrap(false)
    box.title:SetText(titleText)
    box.empty = box:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    box.empty:SetPoint("TOPLEFT", box, "TOPLEFT", 10, -HEADER_H - 2)
    box.empty:Hide()
    ModernStyle.SkinPanel(box)

    return box
end

local function GetScrollRange(scroll, horizontal)
    local child = scroll:GetScrollChild()
    local range = horizontal and scroll:GetHorizontalScrollRange() or scroll:GetVerticalScrollRange()
    if child then
        if horizontal then
            range = (child:GetWidth() or 0) - (scroll:GetWidth() or 0)
        else
            range = (child:GetHeight() or 0) - (scroll:GetHeight() or 0)
        end
    end

    if range == nil or range <= 1 then return 0 end

    return range
end

local function ClampScroll(scroll, horizontal, value)
    return min(GetScrollRange(scroll, horizontal), max(0, value))
end

local function HasMinimalScrollBar()
    if ScrollUtil == nil or ScrollUtil.InitScrollFrameWithScrollBar == nil or BaseScrollBoxEvents == nil then return false end

    return AzerothCompendium:CheckTemplates("MinimalScrollBar")
end

local function GetAtlasInfo(atlas)
    if atlas == nil or C_Texture == nil or C_Texture.GetAtlasInfo == nil then return nil end

    return C_Texture.GetAtlasInfo(atlas)
end

local function SetRotatedAtlas(texture, atlas)
    local info = GetAtlasInfo(atlas)
    if info == nil then return false end
    texture:SetTexture(info.file or info.filename)
    local left, right, top, bottom = info.leftTexCoord, info.rightTexCoord, info.topTexCoord, info.bottomTexCoord
    texture:SetTexCoord(right, top, left, top, right, bottom, left, bottom)
    texture:SetSize(info.height, info.width)

    return true
end

local function LayoutHorizontalPieces(frame, beginAtlas, middleAtlas, endAtlas)
    SetRotatedAtlas(frame.Begin, beginAtlas)
    SetRotatedAtlas(frame.Middle, middleAtlas)
    SetRotatedAtlas(frame.End, endAtlas)
    frame.Begin:ClearAllPoints()
    frame.Begin:SetPoint("LEFT", frame, "LEFT", 0, 0)
    frame.End:ClearAllPoints()
    frame.End:SetPoint("RIGHT", frame, "RIGHT", 0, 0)
    frame.Middle:ClearAllPoints()
    frame.Middle:SetPoint("TOPLEFT", frame.Begin, "TOPRIGHT", 0, 0)
    frame.Middle:SetPoint("BOTTOMRIGHT", frame.End, "BOTTOMLEFT", 0, 0)
end

local function CreateMinimalHBar(parent)
    if not HasMinimalScrollBar() or GetAtlasInfo("minimal-scrollbar-track-top") == nil then return nil end
    local ok, bar = pcall(CreateFrame, "EventFrame", nil, parent, "MinimalScrollBar")
    if not ok or bar == nil or bar.Track == nil or bar.Track.Thumb == nil or bar.Back == nil or bar.Forward == nil then return nil end
    if bar.SetHorizontal then
        bar:SetHorizontal(true)
    else
        bar.isHorizontal = true
    end

    bar.thumbAnchor = "LEFT"
    bar:SetHeight(MINIMAL_BAR_W)
    local track = bar.Track
    track:ClearAllPoints()
    track:SetPoint("LEFT", bar, "LEFT", MINIMAL_STEPPER_INSET, 0)
    track:SetPoint("RIGHT", bar, "RIGHT", -MINIMAL_STEPPER_INSET, 0)
    track:SetHeight(MINIMAL_BAR_W)
    LayoutHorizontalPieces(track, "minimal-scrollbar-track-top", "!minimal-scrollbar-track-middle", "minimal-scrollbar-track-bottom")
    local thumb = track.Thumb
    thumb.isHorizontal = true
    thumb:ClearAllPoints()
    thumb:SetHeight(MINIMAL_BAR_W)
    thumb:SetScript("OnSizeChanged", nil)
    thumb.OnButtonStateChanged = function(sel)
        local middleAtlas, beginAtlas, endAtlas = sel:GetAtlas()
        LayoutHorizontalPieces(sel, beginAtlas, middleAtlas, endAtlas)
    end
    thumb:OnButtonStateChanged()
    for index, stepper in ipairs({bar.Back, bar.Forward}) do
        local point = index == 1 and "LEFT" or "RIGHT"
        stepper:ClearAllPoints()
        stepper:SetPoint(point, bar, point, 0, 0)
        stepper:SetSize(MINIMAL_STEPPER_H, MINIMAL_STEPPER_W)
        stepper.Texture:ClearAllPoints()
        stepper.Texture:SetPoint("CENTER", stepper, "CENTER", 0, 0)
        stepper.OnButtonStateChanged = function(sel)
            if not SetRotatedAtlas(sel.Texture, sel:GetAtlas()) then SetRotatedAtlas(sel.Texture, sel.normalTexture) end
        end
        stepper:OnButtonStateChanged()
    end

    return bar
end

local function CreateHBar(tree, scroll, leftAnchor, anchor)
    local bar = CreateMinimalHBar(tree)
    local syncing = false
    if bar then
        bar:SetPoint("LEFT", leftAnchor, "RIGHT", 10, 0)
        bar:SetPoint("RIGHT", anchor, "LEFT", -10, 0)
        bar:RegisterCallback(BaseScrollBoxEvents.OnScroll, function(_, percentage)
            if syncing then return end
            local range = GetScrollRange(scroll, true)
            scroll:SetHorizontalScroll(ClampScroll(scroll, true, percentage * range))
        end, scroll)
        bar.Sync = function(sel)
            local range = GetScrollRange(scroll, true)
            local viewW = scroll:GetWidth() or 0
            if range <= 0 or viewW <= 0 then
                sel:Hide()

                return
            end

            syncing = true
            sel:SetVisibleExtentPercentage(viewW / (viewW + range))
            if sel.SetPanExtentPercentage then sel:SetPanExtentPercentage(min(1, WHEEL_STEP / range)) end
            sel:SetScrollPercentage(min(1, scroll:GetHorizontalScroll() / range), true)
            syncing = false
            sel:Show()
        end
    else
        bar = CreateFrame("Slider", nil, tree)
        bar:SetOrientation("HORIZONTAL")
        bar:SetPoint("LEFT", leftAnchor, "RIGHT", 10, 0)
        bar:SetPoint("RIGHT", anchor, "LEFT", -10, 0)
        bar:SetHeight(HBAR_H)
        bar:SetMinMaxValues(0, 0)
        bar:SetValueStep(1)
        bar:SetValue(0)
        bar.track = bar:CreateTexture(nil, "BACKGROUND")
        bar.track:SetAllPoints(bar)
        bar.track:SetColorTexture(0, 0, 0, 0.45)
        bar.thumb = bar:CreateTexture(nil, "OVERLAY")
        bar.thumb:SetColorTexture(0.75, 0.6, 0.25, 0.9)
        bar.thumb:SetSize(HBAR_MIN_THUMB, HBAR_H)
        bar:SetThumbTexture(bar.thumb)
        bar:SetScript("OnValueChanged", function(_, value)
            if not syncing then scroll:SetHorizontalScroll(ClampScroll(scroll, true, value)) end
        end)

        bar.Sync = function(sel)
            local range = GetScrollRange(scroll, true)
            local barW = sel:GetWidth() or 0
            local viewW = scroll:GetWidth() or 0
            syncing = true
            sel:SetMinMaxValues(0, range)
            sel:SetValue(min(range, scroll:GetHorizontalScroll()))
            syncing = false
            if range <= 0 or barW <= 0 then
                sel:Hide()

                return
            end

            sel.thumb:SetWidth(max(HBAR_MIN_THUMB, floor(barW * viewW / (viewW + range))))
            sel:Show()
        end
    end

    bar:EnableMouseWheel(true)
    bar:SetScript("OnMouseWheel", function(sel, delta)
        scroll:SetHorizontalScroll(ClampScroll(scroll, true, scroll:GetHorizontalScroll() - delta * WHEEL_STEP))
        sel:Sync()
    end)

    return bar
end

local function FormatZoom(value)
    return format("%d%%", floor(value + 0.5))
end

local function CreateZoomSlider(tree, onChange)
    local ok, slider = pcall(CreateFrame, "Frame", nil, tree, "MinimalSliderWithSteppersTemplate")
    if ok and slider ~= nil and type(slider.Init) == "function" and type(slider.RegisterCallback) == "function" and slider.Slider then
        slider:SetPoint("RIGHT", tree, "BOTTOMRIGHT", -SCROLLBAR_W - ZOOM_LABEL_W, BOTTOM_H / 2)
        slider:SetSize(ZOOM_BAR_W, BOTTOM_H)
        local formatters = {}
        if MinimalSliderWithSteppersMixin and MinimalSliderWithSteppersMixin.Label then formatters[MinimalSliderWithSteppersMixin.Label.Right] = FormatZoom end
        slider:Init(100, ZOOM_MIN * 100, ZOOM_MAX * 100, (ZOOM_MAX - ZOOM_MIN) * 100 / ZOOM_BAR_STEP, formatters)
        slider:RegisterCallback("OnValueChanged", function(_, value) onChange(value) end, tree)
        slider:EnableMouseWheel(true)
        slider:SetScript("OnMouseWheel", function(sel, delta) sel.Slider:SetValue(sel.Slider:GetValue() + delta * ZOOM_BAR_STEP) end)

        return slider
    end

    local zoomText = tree:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    zoomText:SetPoint("RIGHT", tree, "BOTTOMRIGHT", -SCROLLBAR_W, BOTTOM_H / 2)
    zoomText:SetSize(34, HBAR_H + 2)
    zoomText:SetJustifyH("RIGHT")
    zoomText:SetText(FormatZoom(100))
    slider = CreateFrame("Slider", nil, tree)
    slider:SetOrientation("HORIZONTAL")
    slider:SetPoint("RIGHT", zoomText, "LEFT", -4, 0)
    slider:SetSize(ZOOM_BAR_W, HBAR_H)
    slider:SetMinMaxValues(ZOOM_MIN * 100, ZOOM_MAX * 100)
    slider:SetValueStep(ZOOM_BAR_STEP)
    if slider.SetObeyStepOnDrag then slider:SetObeyStepOnDrag(true) end
    slider:SetValue(100)
    slider.track = slider:CreateTexture(nil, "BACKGROUND")
    slider.track:SetPoint("LEFT", slider, "LEFT", 0, 0)
    slider.track:SetPoint("RIGHT", slider, "RIGHT", 0, 0)
    slider.track:SetHeight(4)
    slider.track:SetColorTexture(0, 0, 0, 0.6)
    slider.thumb = slider:CreateTexture(nil, "OVERLAY")
    slider.thumb:SetColorTexture(0.75, 0.6, 0.25, 1)
    slider.thumb:SetSize(8, HBAR_H)
    slider:SetThumbTexture(slider.thumb)
    slider:EnableMouseWheel(true)
    slider:SetScript("OnValueChanged", function(_, value)
        zoomText:SetText(FormatZoom(value))
        onChange(value)
    end)

    slider:SetScript("OnMouseWheel", function(sel, delta) sel:SetValue(sel:GetValue() + delta * ZOOM_BAR_STEP) end)

    return slider
end

local function GetInstanceLabel(id)
    local inst = AzerothCompendium:GetInstanceByID(id)

    return inst and AzerothCompendium:GetInstanceName(inst) or tostring(id)
end

local function GetBossNameByNpcID(targetNpcID)
    if targetNpcID == nil then return nil end
    for _, inst in ipairs(AzerothCompendium.INSTANCES or {}) do
        for _, boss in ipairs(inst.bosses or {}) do
            for _, npcID in ipairs(boss.npcs or {}) do
                if npcID == targetNpcID then return AzerothCompendium:GetBossName(boss) end
            end
        end
    end

    return nil
end

local function GetAttunementNpcName(attunement)
    return GetBossNameByNpcID(attunement.sourceNpc)
end

local function GetAttunementDetail(attunement)
    local npcName = GetAttunementNpcName(attunement)
    if attunement.source ~= nil then
        if npcName then return format(AzerothCompendium:Trans("LID_ATTUNEFOUNDNEAR"), GetInstanceLabel(attunement.source), npcName) end

        return format(AzerothCompendium:Trans("LID_ATTUNEFOUNDIN"), GetInstanceLabel(attunement.source))
    end

    if attunement.opens ~= nil then
        local names = {}
        for _, id in ipairs(attunement.opens) do
            local inst = AzerothCompendium:GetInstanceByID(id)
            tinsert(names, inst and AzerothCompendium:GetInstanceWingName(inst) or GetInstanceLabel(id))
        end

        local opens = format(AzerothCompendium:Trans("LID_ATTUNEOPENS"), table.concat(names, ", "))
        if npcName then return format(AzerothCompendium:Trans("LID_ATTUNENEAR"), npcName) .. " · " .. opens end

        return opens
    end

    if attunement.unlocksBosses ~= nil then
        local names = {}
        for _, npcID in ipairs(attunement.unlocksBosses) do
            local bossName = GetBossNameByNpcID(npcID)
            if bossName then tinsert(names, bossName) end
        end

        if #names > 0 then
            local detail = format(AzerothCompendium:Trans("LID_ATTUNEUNLOCKSBOSSES"), table.concat(names, ", "))
            if attunement.factionID ~= nil and attunement.standing ~= nil then
                detail = detail .. " · " .. format("%s (%s)", AzerothCompendium:GetFactionName(attunement.factionID), AzerothCompendium:GetStandingLabel(attunement.standing))
            end

            return detail
        end
    end

    if attunement.summonsBoss ~= nil then
        local bossName = GetBossNameByNpcID(attunement.summonsBoss)
        if bossName then return format(AzerothCompendium:Trans("LID_ATTUNESUMMONSBOSS"), bossName) end
    end

    return AzerothCompendium:Trans("LID_ATTUNEREQUIRED")
end

local function ShowKeyLineTooltip(sel, tree)
    local attunement = sel.attunement
    if attunement == nil then return end
    GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
    GameTooltip:SetItemByID(attunement.key)
    local hasKey, inBank = AzerothCompendium:HasAttunementKey(attunement.key)
    GameTooltip:AddLine(AzerothCompendium:FormatAttunementKeyStatus(hasKey, inBank), hasKey and 0.25 or 1, hasKey and 1 or 0.25, 0.25)

    if attunement.factionID ~= nil and attunement.standing ~= nil then
        local met, rep = AzerothCompendium:HasAttunementStanding(attunement.factionID, attunement.standing)
        local factionName = AzerothCompendium:GetFactionName(attunement.factionID)
        local reqLabel = AzerothCompendium:GetStandingLabel(attunement.standing)
        local statusText = rep and AzerothCompendium.FormatReputationProgress and AzerothCompendium:FormatReputationProgress(rep) or reqLabel
        GameTooltip:AddDoubleLine(format("%s (%s)", factionName, reqLabel), statusText, 0.9, 0.9, 0.9, met and 0.25 or 1, met and 1 or 0.4, met and 0.25 or 0.25)
    end

    GameTooltip:AddLine(GetAttunementDetail(attunement), 1, 1, 1, true)
    if attunement.hintKey then GameTooltip:AddLine(AzerothCompendium:Trans(attunement.hintKey), 1, 0.82, 0, true) end
    if attunement.source ~= nil and tree.OpenInstance then GameTooltip:AddLine(format(AzerothCompendium:Trans("LID_ATTUNEOPENSOURCE"), GetInstanceLabel(attunement.source)), 0.6, 0.6, 0.6, true) end
    if attunement.factionID ~= nil and tree.OpenFaction and AzerothCompendium:GetVendorByFactionID(attunement.factionID) ~= nil then
        GameTooltip:AddDoubleLine(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_RIGHTCLICK") .. ":"), format(AzerothCompendium:Trans("LID_ATTUNEOPENFACTION"), AzerothCompendium:GetFactionName(attunement.factionID)), 0.9, 0.9, 0.9, 1, 0.82, 0)
    end
    GameTooltip:Show()
end

local function OnKeyLineClick(sel, button, tree)
    if sel.attunement == nil then return end
    if button == "RightButton" and sel.attunement.factionID ~= nil and tree.OpenFaction then
        tree.OpenFaction(sel.attunement.factionID)
        return
    end

    if sel.attunement.source ~= nil and tree.OpenInstance then
        tree.OpenInstance(sel.attunement.source)
    elseif sel.attunement.steps ~= nil and #sel.attunement.steps > 0 then
        local target = sel.attunement.steps[#sel.attunement.steps]
        for _, step in ipairs(sel.attunement.steps) do
            if not AzerothCompendium:IsAttunementStepDone(step) then
                target = step
                break
            end
        end

        if target and tree.FocusQuest then tree:FocusQuest(target.id) end
    end
end

local function CreateKeyLine(box, tree)
    local line = CreateFrame("Button", nil, box)
    line:SetHeight(KEY_LINE_H)
    line:SetPoint("TOPLEFT", box, "TOPLEFT", 10, -HEADER_H)
    line:SetPoint("TOPRIGHT", box, "TOPRIGHT", -10, -HEADER_H)
    line:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    line.icon = line:CreateTexture(nil, "ARTWORK")
    line.icon:SetSize(ICON_SIZE, ICON_SIZE)
    line.icon:SetPoint("LEFT", line, "LEFT", 0, 0)
    line.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    line.status = line:CreateTexture(nil, "OVERLAY")
    line.status:SetSize(STATUS_ICON_SIZE, STATUS_ICON_SIZE)
    line.status:SetPoint("LEFT", line.icon, "RIGHT", 4, 0)
    line.text = line:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    line.text:SetPoint("LEFT", line.status, "RIGHT", 4, 0)
    line.text:SetPoint("RIGHT", line, "RIGHT", 0, 0)
    line.text:SetJustifyH("LEFT")
    line.text:SetWordWrap(false)
    line:SetScript("OnEnter", function(sel) ShowKeyLineTooltip(sel, tree) end)
    line:SetScript("OnLeave", function() AzerothCompendium:HideGameTooltip() end)
    line:SetScript("OnClick", function(sel, button) OnKeyLineClick(sel, button, tree) end)

    return line
end

local function GetKeyLineInfo(attunement)
    local name, _, quality, _, icon = AzerothCompendium:GetItemDisplay(attunement.key)
    if name == nil and C_Item and C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(attunement.key) end
    name = name or ("Item " .. attunement.key)
    local color = quality and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[quality]
    if color and color.hex then name = color.hex .. name .. "|r" end

    return icon or 134400, AzerothCompendium:HasAttunementKey(attunement.key) and KEY_OWNED_ICON or KEY_MISSING_ICON, name .. "  |cffa0a0a0" .. GetAttunementDetail(attunement) .. "|r"
end

local function UpdateKeyLine(line, attunement, box, headerH)
    headerH = headerH or HEADER_H
    line.attunement = attunement
    if attunement == nil or attunement.key == nil then
        line:Hide()

        return
    end

    if line:GetParent() ~= box then line:SetParent(box) end
    line:ClearAllPoints()
    line:SetPoint("TOPLEFT", box, "TOPLEFT", 10, -headerH)
    line:SetPoint("TOPRIGHT", box, "TOPRIGHT", -10, -headerH)

    line:SetFrameLevel(box:GetFrameLevel() + 1)
    local icon, status, text = GetKeyLineInfo(attunement)
    line.icon:SetTexture(icon)
    line.status:SetTexture(status)
    line.text:SetText(text)
    line:Show()
end

local function ShowMultiRunTipTooltip(owner, tree)
    local graph = tree and tree.graph
    if graph == nil or GetGraphMaxRun(graph) < 2 then return end
    GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
    GameTooltip:AddLine(AzerothCompendium:Trans("LID_QUESTTREEMULTIRUNTIPTITLE"), 1, 0.82, 0)
    GameTooltip:AddLine(AzerothCompendium:Trans("LID_QUESTTREEMULTIRUNTIP"), 1, 1, 1, true)
    local seen = {}
    local later = {}
    for _, node in ipairs(graph) do
        if not node.step and IsInsideSection(node.section) and (node.run or 1) >= 2 and not seen[node.id] then
            seen[node.id] = true
            tinsert(later, node)
        end
    end

    table.sort(later, function(a, b)
        if (a.run or 2) ~= (b.run or 2) then return (a.run or 2) < (b.run or 2) end

        return SortNodes(a, b)
    end)

    if #later > 0 then
        GameTooltip:AddLine(" ")
        local limit = min(#later, 8)
        for index = 1, limit do
            local node = later[index]
            local status = GetQuestStatus(node.id, node)
            local icon = STATUS_ICON[status] and STATUS_ICON[status][1] or STATUS_ICON.open[1]
            local runLabel = format(AzerothCompendium:Trans("LID_QUESTTREERUNLABEL"), node.run or 2)
            GameTooltip:AddLine(format("|T%s:12:12:0:0|t |cffffd100%s:|r %s[%d] %s|r", icon, runLabel, GetQuestDifficultyColorCode(node.level), node.level or 0, Spoiler.Name(node)), 1, 1, 1)
        end

        if #later > limit then GameTooltip:AddLine(format("+%d ...", #later - limit), 0.7, 0.7, 0.7) end
    end

    GameTooltip:Show()
end

local function CreateMultiRunTip(box, tree)
    local line = CreateFrame("Button", nil, box)
    line:SetHeight(KEY_LINE_H)
    line:RegisterForClicks("LeftButtonUp")
    line.background = line:CreateTexture(nil, "BACKGROUND")
    line.background:SetAllPoints(line)
    line.background:SetColorTexture(1, 0.82, 0, 0.08)
    line.icon = line:CreateTexture(nil, "ARTWORK")
    line.icon:SetSize(STATUS_ICON_SIZE, STATUS_ICON_SIZE)
    line.icon:SetPoint("LEFT", line, "LEFT", 6, 0)
    line.icon:SetTexture("Interface\\FriendsFrame\\InformationIcon")
    line.text = line:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    line.text:SetPoint("LEFT", line.icon, "RIGHT", 5, 0)
    line.text:SetPoint("RIGHT", line, "RIGHT", -6, 0)
    line.text:SetJustifyH("LEFT")
    line.text:SetWordWrap(false)
    line.text:SetTextColor(1, 0.86, 0.35)
    line:SetScript("OnEnter", function(sel) ShowMultiRunTipTooltip(sel, tree) end)
    line:SetScript("OnLeave", function() AzerothCompendium:HideGameTooltip() end)
    line:SetScript("OnClick", function()
        if tree.boxes and tree.boxes[5] and tree.boxes[5].collapsible then
            tree.collapseOverride[5] = false
            tree:Layout()
        end
    end)
    line:Hide()

    return line
end

local function IsListPrepEnd(node)
    if node.instance or node.phases ~= nil or (node.section or 2) > 2 then return false end
    for _, child in ipairs(node.children) do
        if child.phases == nil and not child.instance and (child.section or 2) <= 2 then return false end
    end

    return true
end

local function BuildListTree(graph)
    local quests, roots, objectiveSection = {}, {}, {}
    for _, node in ipairs(graph) do
        if node.phases and node.phases.objective then objectiveSection[node.id] = node.section end
    end

    local function GetListSection(node)
        return objectiveSection[node.id] or node.section or 2
    end

    for _, node in ipairs(graph) do
        local isMain = node.phases == nil or node.phases.turnin
        if isMain then
            quests[node.id] = node
            if node.instance or #node.children == 0 or IsListPrepEnd(node) then tinsert(roots, {node = node, section = GetListSection(node), key = "quest:" .. node.id, prerequisites = true}) end
        end

        if node.phases and node.section ~= GetListSection(node) then
            tinsert(roots, {node = node, section = node.section, key = "phase:" .. node.section .. ":" .. node.id, prerequisites = node.phases.accept == true})
        end
    end

    local hasInside = GraphHasInside(graph)
    local progress = {}
    for _, root in ipairs(roots) do
        progress[root.section] = progress[root.section] or {done = 0, total = 0}
        if not IsExcludedFromSectionProgress(root.node, root.section, hasInside) then
            progress[root.section].total = progress[root.section].total + 1
            if GetQuestStatus(root.node.id, root.node) == "complete" then progress[root.section].done = progress[root.section].done + 1 end
        end
    end

    table.sort(roots, function(a, b)
        if a.section ~= b.section then return a.section < b.section end
        if a.node.id == b.node.id then return a.key < b.key end

        return SortNodes(a.node, b.node)
    end)

    local items = {}
    for _, root in ipairs(roots) do
        local node, key = root.node, root.key
        local item = {node = node, key = key, section = root.section, children = {}}
        local visited, added = {}, {[node.id] = true}
        local function AddPrerequisites(step)
            if visited[step] then return end
            visited[step] = true
            for _, parent in ipairs(step.parents) do
                AddPrerequisites(parent)
            end

            if not added[step.id] then
                added[step.id] = true
                tinsert(item.children, {node = quests[step.id], key = key .. ":" .. step.id, children = {}})
            end
        end

        if root.prerequisites then AddPrerequisites(node) end
        tinsert(items, item)
    end

    items.progress = progress

    return items
end

local function BuildChainList(graph)
    local quests, order = {}, {}
    for _, node in ipairs(graph) do
        local isMain = node.phases == nil or node.phases.turnin
        if quests[node.id] == nil or isMain and quests[node.id].phases ~= nil and not quests[node.id].phases.turnin then
            if quests[node.id] == nil then tinsert(order, node.id) end
            quests[node.id] = node
        end
    end

    local neighbors, inside = {}, {}
    for _, node in ipairs(graph) do
        if IsInsideSection(node.section) then inside[node.id] = true end
        local links = neighbors[node.id] or {parents = {}, children = {}}
        neighbors[node.id] = links
        for _, parent in ipairs(node.parents) do
            if parent.id ~= node.id then links.parents[parent.id] = true end
        end

        for _, child in ipairs(node.children) do
            if child.id ~= node.id then links.children[child.id] = true end
        end
    end

    local owner, items = {}, {}
    for _, startID in ipairs(order) do
        if owner[startID] == nil then
            local members = {}
            owner[startID] = true
            local stack = {startID}
            while #stack > 0 do
                local id = tremove(stack)
                tinsert(members, quests[id])
                for _, list in ipairs({neighbors[id].parents, neighbors[id].children}) do
                    for other in pairs(list) do
                        if owner[other] == nil and quests[other] then
                            owner[other] = true
                            tinsert(stack, other)
                        end
                    end
                end
            end

            table.sort(members, SortNodes)
            local steps, visited = {}, {}
            local function Visit(node)
                if visited[node.id] then return end
                visited[node.id] = true
                local parents = {}
                for id in pairs(neighbors[node.id].parents) do
                    if quests[id] then tinsert(parents, quests[id]) end
                end

                table.sort(parents, SortNodes)
                for _, parent in ipairs(parents) do
                    Visit(parent)
                end

                tinsert(steps, node)
            end

            for _, node in ipairs(members) do
                Visit(node)
            end

            local root = steps[#steps]
            for index = #steps, 1, -1 do
                if next(neighbors[steps[index].id].children) == nil then
                    root = steps[index]
                    break
                end
            end

            local key = "chain:" .. root.id
            local item = {node = root, key = key, children = {}, start = steps[1]}
            local stepIndex, stages = {}, {}
            for index, step in ipairs(steps) do
                stepIndex[step.id] = index
            end

            item.isChain = true
            for _, step in ipairs(steps) do
                local stage = 1
                for id in pairs(neighbors[step.id].parents) do
                    if quests[id] and stages[id] then stage = max(stage, stages[id] + 1) end
                end

                stages[step.id] = stage
                item.unlocks = item.unlocks or GetProvidedItem(step.id, step)
                tinsert(item.children, {node = step, key = key .. ":" .. step.id, children = {}, stage = stage, inside = inside[step.id] == true})
            end

            table.sort(item.children, function(a, b)
                if a.stage ~= b.stage then return a.stage < b.stage end

                return stepIndex[a.node.id] < stepIndex[b.node.id]
            end)

            tinsert(items, item)
        end
    end

    table.sort(items, function(a, b)
        if (a.unlocks ~= nil) ~= (b.unlocks ~= nil) then return a.unlocks ~= nil end
        if a.start.id == b.start.id then return a.key < b.key end

        return SortNodes(a.start, b.start)
    end)

    return items
end

local function IsListItemOpen(item, expanded)
    return expanded ~= nil and expanded[item.key] == true
end

local ListBox = {
    gap = 4,
    padY = 3,
    padX = 3,
    marginX = 2,
    borderPixels = 1,
    maxStageDepth = 8,
    fill = {0.12, 0.12, 0.14, 0.5},
    modernFill = {0.145, 0.15, 0.17, 1},
    borders = {
        open = {0.45, 0.45, 0.48, 0.5},
        active = {1, 0.82, 0, 0.5},
        complete = {0.18, 0.78, 0.22, 0.5},
    },
}

function ListBox.GetState(item)
    local rootStatus = GetQuestStatus(item.node.id, item.node)
    if rootStatus == "complete" then return "complete" end
    if rootStatus == "active" or rootStatus == "ready" then return "active" end
    for _, child in ipairs(item.children) do
        if child.node then
            local status = GetQuestStatus(child.node.id, child.node)
            if status == "active" or status == "ready" then return "active" end
        end
    end

    return "open"
end

function ListBox.Create(parent)
    local box = CreateFrame("Frame", nil, parent)
    box.background = box:CreateTexture(nil, "BACKGROUND", nil, -8)
    box.background:SetAllPoints(box)
    box.background:SetColorTexture(ListBox.fill[1], ListBox.fill[2], ListBox.fill[3], ListBox.fill[4])
    box.border = CreateBorder(box, "BACKGROUND", -6, 2)
    ListBox.Snap(box.background)
    for _, edge in ipairs(box.border) do
        ListBox.Snap(edge)
    end

    AzerothCompendium:AddLayout(box, function() ListBox.Update(box, box.state) end)

    return box
end

function ListBox.Snap(texture)
    if texture.SetSnapToPixelGrid then texture:SetSnapToPixelGrid(true) end
    if texture.SetTexelSnappingBias then texture:SetTexelSnappingBias(0) end
end

function ListBox.GetThickness(box)
    local scale = box:GetEffectiveScale() or 1
    local _, physicalHeight = GetPhysicalScreenSize and GetPhysicalScreenSize()
    if physicalHeight == nil or physicalHeight <= 0 or scale <= 0 then return ListBox.borderPixels end

    return ListBox.borderPixels * 768 / physicalHeight / scale
end

function ListBox.SetThickness(box, thickness)
    if box.thickness ~= nil and math.abs(box.thickness - thickness) < 0.001 then return end
    box.thickness = thickness
    box.border[1]:SetHeight(thickness)
    box.border[2]:SetHeight(thickness)
    for index, side in ipairs({"LEFT", "RIGHT"}) do
        local edge = box.border[index + 2]
        edge:ClearAllPoints()
        edge:SetPoint("TOP" .. side, box, "TOP" .. side, 0, -thickness)
        edge:SetPoint("BOTTOM" .. side, box, "BOTTOM" .. side, 0, thickness)
        edge:SetWidth(thickness)
    end
end

function ListBox.Update(box, state)
    box.state = state
    local border = ListBox.borders[state] or ListBox.borders.open
    local fill = AzerothCompendium.Theme:IsModern() and ListBox.modernFill or ListBox.fill
    ListBox.SetThickness(box, ListBox.GetThickness(box))
    box.background:SetColorTexture(fill[1], fill[2], fill[3], fill[4])
    box.border:SetColor(border[1], border[2], border[3], border[4])
end

local function FlattenList(items, depth, expanded, out, box)
    for index, item in ipairs(items) do
        local open = #item.children > 0 and IsListItemOpen(item, expanded)
        local group = box
        if depth == 0 then
            group = {
                state = ListBox.GetState(item)
            }
        end

        tinsert(out, {
            kind = "quest",
            item = item,
            key = item.key,
            depth = depth,
            hasChildren = #item.children > 0,
            open = open,
            box = group,
            boxStart = depth == 0,
            number = depth > 0 and index or nil,
        })

        if open then FlattenList(item.children, depth + 1, expanded, out, group) end
        if depth == 0 then out[#out].boxEnd = true end
    end
end

function ListBox.FlattenChains(items, expanded, out)
    for _, item in ipairs(items) do
        local open = #item.children > 0 and IsListItemOpen(item, expanded)
        local group = {state = ListBox.GetState(item)}
        if #item.children == 1 then
            local child = item.children[1]
            tinsert(out, {kind = "quest", item = child, key = child.key, depth = 0, box = group, boxStart = true, inside = child.inside})
            open = false
        end

        local done = 0
        for _, child in ipairs(item.children) do
            local st = GetQuestStatus(child.node.id, child.node)
            if st == "complete" or st == "skipped" then done = done + 1 end
        end

        if #item.children ~= 1 then tinsert(out, {kind = "chain", item = item, key = item.key, depth = 0, hasChildren = #item.children > 0, open = open, box = group, boxStart = true, progress = {done = done, total = #item.children}}) end
        if open then
            for _, child in ipairs(item.children) do
                tinsert(out, {kind = "quest", item = child, key = child.key, depth = math.min(child.stage, ListBox.maxStageDepth), box = group, number = child.stage, inside = child.inside})
            end
        end

        out[#out].boxEnd = true
    end
end

ListBox.flow = {cardH = 42, lineH = 12, gap = 6, arrowH = 16, padTop = 2, columns = 3, minCardW = 150, boxGap = 14, lockedH = 32}

function ListBox.PassClicks(frame)
    if frame.SetMouseClickEnabled then
        frame:SetMouseClickEnabled(false)
    elseif frame.SetPropagateMouseClicks and not (InCombatLockdown and InCombatLockdown()) then
        frame:SetPropagateMouseClicks(true)
    end
end

function ListBox.SetFlowWidth(width)
    local flow = ListBox.flow
    flow.activeColumns = max(1, min(flow.columns, floor((width + flow.gap) / (flow.minCardW + flow.gap))))
    flow.cardW = max(flow.minCardW, floor((width - (flow.activeColumns - 1) * flow.gap) / flow.activeColumns))
end

function ListBox.CountCardLines(lines)
    if lines == nil or #lines == 0 then return 1 end
    local flow = ListBox.flow
    local textW = max(100, (flow.cardW or flow.minCardW) - 40)
    local charsPerLine = max(18, floor(textW / 5.5))
    local total = 0
    for _, line in ipairs(lines) do
        local plain = line:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
        total = total + max(1, ceil(#plain / charsPerLine))
    end

    return total
end

function ListBox.GetSplitSuffix(node)
    if node == nil or Spoiler.IsMasked(node) or node.phases == nil then return nil end
    local split = AzerothCompendium:GetQuestSplitObjectives(node.id)
    if split == nil then return nil end
    if node.phases.outsideObjective then
        local owned, total, done = AzerothCompendium:GetQuestSplitProgress(node.id, "outside")
        if total > 0 then
            local label = split.outsideShort and AzerothCompendium:Trans(split.outsideShort)
            local color = done and "|cff40ff40" or "|cffffd100"
            return label and format("%s%s (%d/%d)|r", color, label, owned, total) or format("%s(%d/%d)|r", color, owned, total)
        end
    elseif node.phases.splitInside then
        local owned, total, done = AzerothCompendium:GetQuestSplitProgress(node.id, "inside")
        if total > 0 then
            local label = split.insideShort and AzerothCompendium:Trans(split.insideShort)
            local color = done and "|cff40ff40" or "|cffffd100"
            return label and format("%s%s (%d/%d)|r", color, label, owned, total) or format("%s(%d/%d)|r", color, owned, total)
        elseif split.insideShort then
            local color = GetQuestStatus(node.id, node) == "complete" and "|cff40ff40" or "|cffffd100"
            return format("%s%s|r", color, AzerothCompendium:Trans(split.insideShort))
        end
    elseif node.phases.afterObjective and split.afterShort then
        local st = GetQuestStatus(node.id, node)
        local color = (st == "complete" or st == "ready") and "|cff40ff40" or "|cffffd100"
        return format("%s%s|r", color, AzerothCompendium:Trans(split.afterShort))
    end

    return nil
end

function ListBox.GetCardLines(node)
    if node == nil or Spoiler.IsMasked(node) then return nil end
    local status = GetQuestStatus(node.id, node)
    local phases = node.phases
    if phases and phases.outsideObjective then
        if status == "complete" then return nil end
        local splitNote = AzerothCompendium:GetQuestSplitNote(node.id, "outside")
        if splitNote then
            if status == "active" then return {"|cffffd100" .. splitNote .. "|r"} end
            return {AzerothCompendium:Trans(STATUS_TEXT[status] or "LID_QUESTNOTACCEPTED"), "|cffffd100" .. splitNote .. "|r"}
        end
    end

    if phases and phases.splitInside and status ~= "complete" then
        local splitNote = AzerothCompendium:GetQuestSplitNote(node.id, "inside")
        if status ~= "active" then
            if splitNote then return {AzerothCompendium:Trans(STATUS_TEXT[status] or "LID_QUESTNOTACCEPTED"), "|cffffd100" .. splitNote .. "|r"} end
            return nil
        end

        local lines = {}
        local widget = AzerothCompendium.QuestWidget
        if widget and widget.GetQuestObjectives then
            local activeID = widget.GetActiveQuestID and widget:GetActiveQuestID(node.id) or node.id
            local objectives = widget:GetQuestObjectives(activeID)
            if #objectives > 0 then
                for _, obj in ipairs(objectives) do
                    tinsert(lines, (obj.finished and "|cff40ff40" or "|cffebebeb") .. obj.text .. "|r")
                end
            elseif widget.GetQuestLogObjectiveText then
                local text = widget:GetQuestLogObjectiveText(activeID)
                if text then tinsert(lines, text) end
            end
        end

        if splitNote then tinsert(lines, "|cffffd100" .. splitNote .. "|r") end

        return #lines > 0 and lines or nil
    end

    if phases and phases.afterObjective and status ~= "complete" and status ~= "ready" then
        local splitNote = AzerothCompendium:GetQuestSplitNote(node.id, "after")
        if splitNote then
            if status == "active" then return {"|cffffd100" .. splitNote .. "|r"} end
            return {AzerothCompendium:Trans(STATUS_TEXT[status] or "LID_QUESTNOTACCEPTED"), "|cffffd100" .. splitNote .. "|r"}
        end
    end

    if status ~= "active" then return nil end
    local widget = AzerothCompendium.QuestWidget
    if widget == nil or widget.GetQuestObjectives == nil then return nil end
    local activeID = widget.GetActiveQuestID and widget:GetActiveQuestID(node.id) or node.id
    local objectives = widget:GetQuestObjectives(activeID)
    if #objectives == 0 then
        local text = widget.GetQuestLogObjectiveText and widget:GetQuestLogObjectiveText(activeID)
        if text then return {text} end

        return nil
    end

    local lines = {}
    for _, obj in ipairs(objectives) do
        tinsert(lines, (obj.finished and "|cff40ff40" or "|cffebebeb") .. obj.text .. "|r")
    end

    return lines
end

function ListBox.GetCardHeight(child)
    local flow = ListBox.flow
    local lines = child and child.node and ListBox.GetCardLines(child.node)
    local visualLines = ListBox.CountCardLines(lines)

    return flow.cardH + max(0, visualLines - 1) * flow.lineH
end

function ListBox.GetFlowLineHeights(cards)
    local flow = ListBox.flow
    local columns = flow.activeColumns or flow.columns
    local heights = {}
    for index, child in ipairs(cards) do
        local line = floor((index - 1) / columns) + 1
        heights[line] = max(heights[line] or flow.cardH, ListBox.GetCardHeight(child))
    end

    return heights
end

function ListBox.GetFlowHeight(cards, connector)
    local flow = ListBox.flow
    local height = connector and flow.arrowH or flow.padTop
    local heights = ListBox.GetFlowLineHeights(cards)
    for line, lineH in ipairs(heights) do
        height = height + lineH + (line > 1 and flow.gap or 0)
    end

    return height
end

function ListBox.CountDone(item)
    local done = 0
    for _, child in ipairs(item.children) do
        if child.node then
            local st = GetQuestStatus(child.node.id, child.node)
            if st == "complete" or st == "skipped" then done = done + 1 end
        end
    end

    return done
end

function ListBox.IsFlowOpen(item, expanded)
    if #item.children == 0 then return false end
    local stored = expanded and expanded[item.key]
    if stored ~= nil then return stored == true end
    return ListBox.GetState(item) ~= "complete" and ListBox.CountDone(item) < #item.children
end

function ListBox.GetCurrentStage(stages)
    for index, cards in ipairs(stages) do
        for _, child in ipairs(cards) do
            local st = GetQuestStatus(child.node.id, child.node)
            if st ~= "complete" and st ~= "skipped" then return index end
        end
    end

    return #stages
end

function ListBox.GetLastUnlockedStage(stages)
    for index = 2, #stages do
        local locked = true
        for _, child in ipairs(stages[index]) do
            if GetQuestStatus(child.node.id, child.node) ~= "locked" then
                locked = false
                break
            end
        end

        if locked then return index - 1 end
    end

    return #stages
end

function ListBox.FlattenFlow(items, expanded, out, compact, hideLocked)
    for _, item in ipairs(items) do
        local open = ListBox.IsFlowOpen(item, expanded)
        local group = {state = ListBox.GetState(item)}
        if #item.children == 1 then
            tinsert(out, {kind = "flow", cards = {item.children[1]}, depth = 0, box = group, boxStart = true, height = ListBox.GetFlowHeight({item.children[1]}, false)})
        else
            local done = ListBox.CountDone(item)

            tinsert(out, {kind = "chain", item = item, key = item.key, depth = 0, hasChildren = true, open = open, box = group, boxStart = true, progress = {done = done, total = #item.children}})
            if open then
                local stages = {}
                for _, child in ipairs(item.children) do
                    local cards = stages[#stages]
                    if cards == nil or cards.stage ~= child.stage then
                        cards = {stage = child.stage}
                        tinsert(stages, cards)
                    end

                    tinsert(cards, child)
                end

                local first, last = 1, #stages
                if compact then
                    first = ListBox.GetCurrentStage(stages)
                    last = first
                elseif hideLocked then
                    last = ListBox.GetLastUnlockedStage(stages)
                end

                for index = first, last do
                    local cards = stages[index]
                    tinsert(out, {kind = "flow", cards = cards, depth = 0, box = group, connector = index > first, height = ListBox.GetFlowHeight(cards, index > first)})
                end

                if compact and last < #stages then
                    local nextKey = item.key .. ":next"
                    local nextOpen = expanded ~= nil and expanded[nextKey] == true
                    tinsert(out, {kind = "flownext", key = nextKey, depth = 0, hasChildren = true, open = nextOpen, box = group, count = #stages - last})
                    if nextOpen then
                        for index = last + 1, #stages do
                            local cards = stages[index]
                            tinsert(out, {kind = "flow", cards = cards, depth = 0, box = group, connector = true, height = ListBox.GetFlowHeight(cards, true)})
                        end
                    end
                elseif hideLocked and last < #stages then
                    local hidden = 0
                    for index = last + 1, #stages do
                        hidden = hidden + #stages[index]
                    end

                    tinsert(out, {kind = "flowlocked", depth = 0, box = group, count = hidden, height = ListBox.flow.lockedH})
                end
            end
        end

        out[#out].boxEnd = true
    end
end

ListBox.cardFill = {
    complete = {0.15, 0.27, 0.17, 1},
    ready = {0.16, 0.23, 0.33, 1},
    active = {0.16, 0.23, 0.33, 1},
}

function ListBox.CreateCard(row)
    local tree = row.tree
    local card = CreateFrame("Button", nil, row)
    card:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    card.background = card:CreateTexture(nil, "BACKGROUND")
    card.background:SetAllPoints(card)
    card.border = CreateBorder(card, "BORDER", 0, 1)
    ListBox.Snap(card.background)
    for _, edge in ipairs(card.border) do
        ListBox.Snap(edge)
    end

    local highlight = card:CreateTexture(nil, "HIGHLIGHT")
    highlight:SetAllPoints(card)
    highlight:SetColorTexture(1, 1, 1, 0.06)
    card.title = card:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    card.title:SetPoint("TOPLEFT", card, "TOPLEFT", 20, -6)
    card.title:SetPoint("TOPRIGHT", card, "TOPRIGHT", -20, -6)
    card.title:SetJustifyH("CENTER")
    card.title:SetWordWrap(false)
    card.sub = card:CreateFontString(nil, "ARTWORK", "GameFontDisable")
    card.sub:SetPoint("BOTTOMLEFT", card, "BOTTOMLEFT", 20, 6)
    card.sub:SetPoint("BOTTOMRIGHT", card, "BOTTOMRIGHT", -20, 6)
    card.sub:SetJustifyH("CENTER")
    card.sub:SetWordWrap(false)
    card.status = card:CreateTexture(nil, "ARTWORK")
    card.status:SetSize(STATUS_ICON_SIZE, STATUS_ICON_SIZE)
    card.status:SetPoint("TOPRIGHT", card, "TOPRIGHT", -4, -4)
    card.inside = card:CreateTexture(nil, "ARTWORK")
    card.inside:SetSize(STATUS_ICON_SIZE, STATUS_ICON_SIZE)
    card.inside:SetPoint("BOTTOMRIGHT", card, "BOTTOMRIGHT", -4, 4)
    local entranceAtlas = AzerothCompendium:FindAtlas({"Dungeon", "DungeonSkull", "Dungeon-Normal"})
    if entranceAtlas then
        card.inside:SetAtlas(entranceAtlas)
    else
        card.inside:SetTexture(QUEST_TAG_DEFAULT_ICON)
    end

    card.key = card:CreateTexture(nil, "ARTWORK")
    card.key:SetSize(STATUS_ICON_SIZE, STATUS_ICON_SIZE)
    card.key:SetPoint("TOPLEFT", card, "TOPLEFT", 4, -4)
    card:SetScript("OnMouseDown", function() tree.dragMoved = false end)
    card:SetScript("OnEnter", function(sel)
        tree:SetQuestHighlight(sel.node.id)
        ShowNodeTooltip(sel)
        if sel.isInside then
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine(AzerothCompendium:Trans("LID_QUESTCHAININSIDE"), 1, 1, 1, true)
            GameTooltip:Show()
        end
    end)

    card:SetScript("OnLeave", function()
        tree:SetQuestHighlight(nil)
        AzerothCompendium:HideGameTooltip()
    end)

    card:SetScript("OnClick", function(sel, mouseButton)
        if mouseButton == "RightButton" then
            if sel.node and sel.node.step then return end
            if ToggleNodeIgnore(sel.node, sel) then return end
            ShareNodeQuest(sel.node)
        elseif not LinkNodeInChat(sel.node) and not AzerothCompendium:ShowQuestWowheadLink(sel.node.id, nil, sel.node) then
            tree:SelectListKey(sel.entryKey)
        end
    end)

    return card
end

function ListBox.UpdateCard(card, child, selected)
    local node = child.node
    local status = GetQuestStatus(node.id, node)
    local ignored = AzerothCompendium:IsQuestIgnored(node.id)
    local visualStatus = ignored and "ignored" or status
    local fill = ListBox.cardFill[status] or ListBox.modernFill
    local border = selected and ListBox.borders.active or STATUS_BORDER[visualStatus] or ListBox.borders.open
    card.node = node
    card.entryKey = child.key
    card.isInside = child.inside == true
    card:SetAlpha(ignored and 0.6 or status == "skipped" and 0.65 or 1)
    card.background:SetColorTexture(fill[1], fill[2], fill[3], fill[4])
    card.border:SetColor(border[1], border[2], border[3], selected and 1 or 0.6)
    local thickness = ListBox.GetThickness(card)
    card.border[1]:SetHeight(thickness)
    card.border[2]:SetHeight(thickness)
    card.border[3]:SetWidth(thickness)
    card.border[4]:SetWidth(thickness)
    card.title:SetText(ListBox.GetQuestTitle(node))
    local info = STATUS_ICON[visualStatus]
    card.status:SetTexture(info[1])
    card.status:SetDesaturated(info[2])
    if info[3] then
        card.status:SetVertexColor(info[3][1], info[3][2], info[3][3])
    else
        card.status:SetVertexColor(1, 1, 1)
    end

    local lines = ListBox.GetCardLines(node)
    local visualLines = ListBox.CountCardLines(lines)
    card.sub:SetWordWrap(lines ~= nil)
    if card.sub.SetMaxLines then card.sub:SetMaxLines(lines and visualLines or 1) end
    if lines then
        card.sub:SetText(table.concat(lines, "\n"))
    elseif node.step and node.step.shortKey and status ~= "complete" then
        card.sub:SetText(AzerothCompendium:Trans(node.step.shortKey))
    else
        card.sub:SetText(AzerothCompendium:Trans(STATUS_TEXT[visualStatus] or "LID_QUESTNOTACCEPTED"))
    end
    card.inside:SetShown(card.isInside)
    local provided = not Spoiler.IsMasked(node) and (GetProvidedItem(node.id, node) or node.step and node.step.item)
    if provided then
        local _, _, _, _, icon = AzerothCompendium:GetItemDisplay(provided)
        card.key:SetTexture(icon or 134400)
        card.key:Show()
    elseif node.step and node.step.factionID then
        card.key:SetTexture("Interface\\Icons\\INV_Shirt_GuildTabard_01")
        card.key:Show()
    else
        card.key:Hide()
    end
    card:Show()
end

function ListBox.ShowFlowArrow(row, shown)
    if row.arrow == nil then
        row.arrow = row:CreateTexture(nil, "ARTWORK")
        row.arrow:SetTexture(AzerothCompendium.Theme.MEDIA .. "chevron")
        row.arrow:SetSize(14, 14)
        row.arrow:SetVertexColor(0.7, 0.7, 0.72, 0.8)
    end

    row.arrow:ClearAllPoints()
    row.arrow:SetPoint("TOP", row, "TOP", 0, -1)
    row.arrow:SetShown(shown)
end

function ListBox.UpdateFlowLocked(row, entry)
    ListBox.ShowFlowArrow(row, true)
    row.text:ClearAllPoints()
    row.text:SetPoint("TOP", row.arrow, "BOTTOM", 0, -2)
    row.text:SetFontObject("GameFontDisableSmall")
    row.text:SetText(entry.count == 1 and AzerothCompendium:Trans("LID_QUESTFOLLOWUPONE") or format(AzerothCompendium:Trans("LID_QUESTFOLLOWUPCOUNT"), entry.count))
    row.text:Show()
end

function ListBox.UpdateFlow(row, entry, selectedKey)
    local flow = ListBox.flow
    local cards = entry.cards
    row.cards = row.cards or {}
    row.flowKeys = {}
    local top = entry.connector and flow.arrowH or flow.padTop
    ListBox.ShowFlowArrow(row, top == flow.arrowH)
    local width = row:GetWidth() or 0
    local lineHeights = ListBox.GetFlowLineHeights(cards)
    local lineTops = {}
    local offset = top
    for line, lineH in ipairs(lineHeights) do
        lineTops[line] = offset
        offset = offset + lineH + flow.gap
    end

    for index, child in ipairs(cards) do
        local card = row.cards[index]
        if card == nil then
            card = ListBox.CreateCard(row)
            row.cards[index] = card
        end

        local columns = flow.activeColumns or flow.columns
        local line = floor((index - 1) / columns)
        local first = line * columns + 1
        local inLine = min(columns, #cards - first + 1)
        local column = index - first
        local cardW = (width - (inLine - 1) * flow.gap) / inLine
        card:ClearAllPoints()
        card:SetSize(max(1, cardW), lineHeights[line + 1] or flow.cardH)
        card:SetPoint("TOPLEFT", row, "TOPLEFT", column * (cardW + flow.gap), -(lineTops[line + 1] or top))
        card:SetFrameLevel(row:GetFrameLevel() + 1)
        row.flowKeys[child.key] = true
        ListBox.UpdateCard(card, child, child.key == selectedKey)
    end

    for index = #cards + 1, #row.cards do
        row.cards[index]:Hide()
    end
end

local function FindListPath(items, questID, path)
    for _, item in ipairs(items) do
        if item.node.id == questID and not item.isChain then return item end
        tinsert(path, item.key)
        local found = FindListPath(item.children, questID, path)
        if found then return found end
        tremove(path)
    end

    return nil
end

local function FindListItem(items, key)
    for _, item in ipairs(items) do
        if item.key == key then return item end
        local found = FindListItem(item.children, key)
        if found then return found end
    end

    return nil
end

local function GetListQuestTitle(node)
    local text = GetQuestDifficultyColorCode(node.level) .. "[" .. node.level .. "] " .. Spoiler.Name(node) .. "|r"

    local classText = AzerothCompendium:GetQuestClassText(node.id)
    if classText then text = text .. "  " .. classText end
    local profText = AzerothCompendium:GetQuestProfessionText(node.id)
    if profText then text = text .. "  " .. profText end
    local reqItemText = not Spoiler.IsMasked(node) and AzerothCompendium:GetQuestRequiredItemText(node.id)
    if reqItemText then text = text .. "  " .. reqItemText end
    local reqRepText, reqRepMet = AzerothCompendium:GetQuestRequiredReputationText(node.id)
    if reqRepText then text = text .. "  " .. (reqRepMet and "|cff40ff40" or "|cffff4d4d") .. "(" .. reqRepText .. ")|r" end
    if not node.step and AzerothCompendium:IsQuestOptional(node.id) then text = text .. "  |cff88ccff(" .. AzerothCompendium:Trans("LID_OPTIONAL") .. ")|r" end

    return text
end

ListBox.GetQuestTitle = GetListQuestTitle

local function GetListQuestRight(node)
    local text = ""
    local groupCount, groupTotal = GetGroupQuestCount(node.id)
    if groupCount then
        local color = groupCount >= groupTotal and "|cff66e666" or groupCount > 0 and "|cffffd100" or "|cff999999"
        text = format("%s%d/%d|r", color, groupCount, groupTotal)
    end

    if node.outside then text = text .. format(" |T%s:%d:%d:0:0:64:64:5:59:5:59|t", OUTSIDE_ICON, STATUS_ICON_SIZE, STATUS_ICON_SIZE) end
    if not Spoiler.IsMasked(node) and AzerothCompendium:GetQuestNote(node.id) then
        text = text .. format(" |T%s:%d:%d:0:0|t", "Interface\\FriendsFrame\\InformationIcon", STATUS_ICON_SIZE, STATUS_ICON_SIZE)
    end
    local startItem = not Spoiler.IsMasked(node) and AzerothCompendium.QUESTSTARTITEMS and AzerothCompendium.QUESTSTARTITEMS[node.id]
    if startItem then
        local _, _, _, _, icon = AzerothCompendium:GetItemDisplay(startItem[1])
        text = text .. format(" |T%s:%d:%d:0:0:64:64:5:59:5:59|t", tostring(icon or 134400), STATUS_ICON_SIZE, STATUS_ICON_SIZE)
    end

    local providedItem = not Spoiler.IsMasked(node) and GetProvidedItem(node.id, node)
    local stepItem = node.step and node.step.item
    if stepItem and stepItem ~= providedItem then
        local _, _, _, _, icon = AzerothCompendium:GetItemDisplay(stepItem)
        text = text .. format(" |T%s:%d:%d:0:0:64:64:5:59:5:59|t", tostring(icon or 134400), STATUS_ICON_SIZE, STATUS_ICON_SIZE)
    elseif not stepItem and not providedItem and node.step and node.step.factionID then
        text = text .. format(" |T%s:%d:%d:0:0:64:64:5:59:5:59|t", "Interface\\Icons\\INV_Shirt_GuildTabard_01", STATUS_ICON_SIZE, STATUS_ICON_SIZE)
    end

    if providedItem then
        local _, _, _, _, icon = AzerothCompendium:GetItemDisplay(providedItem)
        text = text .. format(" |T%s:%d:%d:0:0:64:64:5:59:5:59|t", tostring(icon or 134400), STATUS_ICON_SIZE, STATUS_ICON_SIZE)
    end

    return text
end

local function CreateListRow(parent, tree)
    local row = CreateFrame("Button", nil, parent)
    row.tree = tree
    row:SetHeight(LIST_ROW_H)
    row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    row.background = row:CreateTexture(nil, "BACKGROUND")
    row.background:SetAllPoints(row)
    row.selected = row:CreateTexture(nil, "BORDER")
    row.selected:SetAllPoints(row)
    row.selected:Hide()
    local highlight = row:CreateTexture(nil, "HIGHLIGHT")
    highlight:SetAllPoints(row)
    highlight:SetColorTexture(1, 1, 1, 0.08)
    row.toggle = CreateFrame("Button", nil, row)
    row.toggle:SetSize(LIST_TOGGLE_SIZE, LIST_TOGGLE_SIZE)
    row.toggle:SetHighlightTexture("Interface\\Buttons\\UI-PlusButton-Hilight", "ADD")
    row.toggle:SetNormalTexture(PLUS_TEXTURE)
    row.toggle:SetScript("OnClick", function()
        if row.kind == "header" then
            tree:ToggleListSection(row.section)
        else
            tree:ToggleListKey(row.key)
        end
    end)
    local theme = AzerothCompendium.Theme
    theme:SkinCollapseButton(row.toggle)
    theme:ApplyRecord(row.toggle.acoTheme, theme:IsModern())
    row.bar = row:CreateTexture(nil, "BORDER")
    row.bar:SetSize(3, LIST_ROW_H - 4)
    row.bar:SetPoint("RIGHT", row.toggle, "LEFT", -2, 0)
    row.icon = row:CreateTexture(nil, "ARTWORK")
    row.icon:SetSize(STATUS_ICON_SIZE, STATUS_ICON_SIZE)
    row.icon:SetPoint("LEFT", row.toggle, "RIGHT", 3, 0)
    row.statusHit = CreateFrame("Frame", nil, row)
    row.statusHit:SetAllPoints(row.icon)
    row.statusHit:EnableMouse(true)
    ListBox.PassClicks(row.statusHit)
    row.statusHit:SetScript("OnEnter", function(sel)
        local status = row.status
        if status == nil or STATUS_TEXT[status] == nil then return end
        GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
        GameTooltip:SetText(format("|T%s:%d|t ", STATUS_ICON[status][1], STATUS_ICON_SIZE) .. AzerothCompendium:Trans("LID_LEGEND" .. string.upper(status)))
        GameTooltip:AddLine(AzerothCompendium:Trans(STATUS_TEXT[status]), 1, 1, 1, true)
        GameTooltip:Show()
    end)
    row.statusHit:SetScript("OnLeave", function(sel) if GameTooltip:IsOwned(sel) then GameTooltip:Hide() end end)
    row.instanceIcon = row:CreateTexture(nil, "ARTWORK")
    row.instanceIcon:SetSize(STATUS_ICON_SIZE, STATUS_ICON_SIZE)
    local entranceAtlas = AzerothCompendium:FindAtlas({"Dungeon", "DungeonSkull", "Dungeon-Normal"})
    if entranceAtlas then
        row.instanceIcon:SetAtlas(entranceAtlas)
    else
        row.instanceIcon:SetTexture(QUEST_TAG_DEFAULT_ICON)
    end
    row.instanceIcon:Hide()
    row.instanceHit = CreateFrame("Frame", nil, row)
    row.instanceHit:SetAllPoints(row.instanceIcon)
    row.instanceHit:EnableMouse(true)
    ListBox.PassClicks(row.instanceHit)
    row.instanceHit:SetScript("OnEnter", function(sel)
        GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
        GameTooltip:SetText(AzerothCompendium:Trans("LID_QUESTTREEINSTANCE"))
        GameTooltip:AddLine(AzerothCompendium:Trans("LID_QUESTCHAININSIDE"), 1, 1, 1, true)
        GameTooltip:Show()
    end)
    row.instanceHit:SetScript("OnLeave", function(sel) if GameTooltip:IsOwned(sel) then GameTooltip:Hide() end end)
    row.instanceHit:Hide()
    row.right = row:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    row.right:SetPoint("RIGHT", row, "RIGHT", -6, 0)
    row.right:SetJustifyH("RIGHT")
    row.right:SetWordWrap(false)
    row.text = row:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    row.text:SetPoint("LEFT", row.icon, "RIGHT", 4, 0)
    row.text:SetPoint("RIGHT", row.right, "LEFT", -6, 0)
    row.text:SetJustifyH("LEFT")
    row.text:SetWordWrap(false)
    row.headerRight = row:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    row.headerRight:SetPoint("RIGHT", row, "RIGHT", -8, 0)
    row.headerRight:SetJustifyH("RIGHT")
    row.headerRight:SetWordWrap(false)
    row.headerText = row:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    local font, size = row.headerText:GetFont()
    if font then row.headerText:SetFont(font, (size or 16) + 1, "OUTLINE") end
    row.info = AzerothCompendium:CreateInfoButton(row, function(sel) return GetSectionTitle(sel:GetParent().section, tree.graph) end, function(sel) return GetSectionInfoText(sel:GetParent().section, tree.graph) end)
    row.info:SetPoint("RIGHT", row.headerRight, "LEFT", -6, 0)
    row.info:Hide()
    row.headerText:SetPoint("LEFT", row.icon, "RIGHT", 4, 0)
    row.headerText:SetPoint("RIGHT", row.info, "LEFT", -4, 0)
    row.headerText:SetJustifyH("LEFT")
    row.headerText:SetWordWrap(false)
    row.headerText:Hide()
    row.headerRight:Hide()
    row:SetScript("OnMouseDown", function() tree.dragMoved = false end)
    row:SetScript("OnEnter", function(sel)
        if sel.kind == "quest" then
            tree:SetQuestHighlight(sel.node.id)
            ShowNodeTooltip(sel)
        elseif sel.kind == "key" then
            ShowKeyLineTooltip(sel, tree)
        elseif sel.kind == "tip" then
            ShowMultiRunTipTooltip(sel, tree)
        end
    end)

    row:SetScript("OnLeave", function()
        tree:SetQuestHighlight(nil)
        AzerothCompendium:HideGameTooltip()
    end)

    row:SetScript("OnClick", function(sel, mouseButton)
        if sel.kind == "quest" then
            if mouseButton == "RightButton" then
                if sel.node and sel.node.step then return end
                if ToggleNodeIgnore(sel.node, sel) then return end
                ShareNodeQuest(sel.node)
            elseif not LinkNodeInChat(sel.node) and not AzerothCompendium:ShowQuestWowheadLink(sel.node.id, nil, sel.node) then
                tree:SelectListKey(sel.key)
            end
        elseif sel.kind == "key" then
            OnKeyLineClick(sel, mouseButton, tree)
        elseif sel.kind == "tip" then
            if GetGraphMaxRun(tree.graph) >= 2 then
                tree.listCollapseOverride[5] = false
                tree:Layout()
            end
        elseif sel.kind == "header" then
            tree:ToggleListSection(sel.section)
        elseif sel.kind == "chain" or sel.kind == "flownext" then
            tree:ToggleListKey(sel.key)
        end
    end)

    return row
end

local function UpdateListRow(row, entry, index, expanded, selectedKey)
    row.kind = entry.kind
    row.key = entry.key
    row.section = entry.section
    row.collapsed = entry.collapsed
    local selectedColor = AzerothCompendium.Theme.colors.selected
    row.selected:SetColorTexture(selectedColor[1], selectedColor[2], selectedColor[3], selectedColor[4] or 1)
    row.selected:SetShown(entry.kind == "quest" and entry.key == selectedKey)
    row.node = entry.item and entry.item.node or nil
    row.attunement = entry.attunement
    row.flowKeys = nil
    row:SetAlpha(1)
    local flow = entry.kind == "flow" or entry.kind == "flowlocked"
    row:EnableMouse(not flow)
    if row.arrow then row.arrow:SetShown(false) end
    for _, card in ipairs(row.cards or {}) do
        card:SetShown(false)
    end

    if flow then
        for _, region in ipairs({row.toggle, row.icon, row.text, row.right, row.headerText, row.headerRight, row.info, row.statusHit, row.instanceIcon, row.instanceHit}) do
            region:Hide()
        end

        row.background:SetColorTexture(0, 0, 0, 0)
        row:SetHeight(entry.height)
        if entry.kind == "flowlocked" then
            ListBox.UpdateFlowLocked(row, entry)
        else
            ListBox.UpdateFlow(row, entry, selectedKey)
        end

        row:Show()

        return
    end

    row.toggle:ClearAllPoints()
    row.toggle:SetPoint("LEFT", row, "LEFT", (entry.box and 3 or 6) + (entry.depth or 0) * LIST_INDENT, 0)
    if entry.kind == "header" then
        row.toggle:SetNormalTexture(entry.collapsed and PLUS_TEXTURE or MINUS_TEXTURE)
        row.toggle:SetShown(entry.collapsible == true)
    elseif entry.hasChildren then
        row.toggle:SetNormalTexture(entry.open and MINUS_TEXTURE or PLUS_TEXTURE)
        row.toggle:Show()
    else
        row.toggle:Hide()
    end

    row.icon:ClearAllPoints()
    row.right:ClearAllPoints()
    row.text:ClearAllPoints()
    local inside = entry.kind == "quest" and entry.inside == true
    row.instanceIcon:SetShown(inside)
    row.instanceHit:SetShown(inside)
    if entry.kind == "quest" or entry.kind == "chain" then
        row.icon:SetPoint("RIGHT", row, "RIGHT", -6, 0)
        row.instanceIcon:ClearAllPoints()
        row.instanceIcon:SetPoint("RIGHT", row.icon, "LEFT", -4, 0)
        row.right:SetPoint("RIGHT", inside and row.instanceIcon or row.icon, "LEFT", -4, 0)
        row.text:SetPoint("LEFT", row.toggle, "RIGHT", 3, 0)
    elseif entry.kind == "header" then
        row.icon:SetPoint("RIGHT", row, "RIGHT", -6, 0)
        row.right:SetPoint("RIGHT", row, "RIGHT", -6, 0)
        row.text:SetPoint("LEFT", row.icon, "RIGHT", 4, 0)
        row.headerRight:ClearAllPoints()
        row.headerRight:SetPoint("RIGHT", row.icon, "LEFT", -4, 0)
        row.headerText:ClearAllPoints()
        row.headerText:SetPoint("LEFT", row.toggle, "RIGHT", 3, 0)
        row.headerText:SetPoint("RIGHT", row.info, "LEFT", -4, 0)
    else
        row.icon:SetPoint("LEFT", row.toggle, "RIGHT", 3, 0)
        row.right:SetPoint("RIGHT", row, "RIGHT", -6, 0)
        row.text:SetPoint("LEFT", row.icon, "RIGHT", 4, 0)
    end

    row.text:SetPoint("RIGHT", row.right, "LEFT", -6, 0)
    row.status = entry.kind == "header" and entry.progress and entry.progress.done >= entry.progress.total and "complete" or nil
    row.statusHit:SetShown(row.status ~= nil)
    row.icon:SetDesaturated(false)
    row.icon:SetVertexColor(1, 1, 1)
    row.icon:SetTexCoord(0, 1, 0, 1)
    row.bar:Hide()
    row.right:SetText("")
    row.headerText:Hide()
    row.headerRight:Hide()
    row.info:SetShown(entry.kind == "header")
    row.text:Show()
    row.right:Show()
    row:SetHeight(entry.height or LIST_ROW_H)
    if entry.kind == "header" then
        local progress = entry.progress or {done = 0, total = 0}
        local finished = progress.done >= progress.total
        row.background:SetColorTexture(0.75, 0.6, 0.25, 0.22)
        row.icon:SetTexture(STATUS_ICON.complete[1])
        row.icon:SetDesaturated(STATUS_ICON.complete[2])
        row.icon:SetShown(finished)
        row.text:Hide()
        row.right:Hide()
        row.headerText:SetText(GetSectionTitle(entry.section, row.tree and row.tree.graph))
        row.headerRight:SetText(progress.total > 0 and format("%s%d/%d|r", finished and "|cff66e666" or "|cffa0a0a0", progress.done, progress.total) or "")
        row.headerText:Show()
        row.headerRight:Show()
    elseif entry.kind == "tip" then
        row.background:SetColorTexture(1, 0.82, 0, 0.08)
        row.icon:SetTexture("Interface\\FriendsFrame\\InformationIcon")
        row.icon:Show()
        row.text:SetFontObject("GameFontHighlightSmall")
        row.text:SetText("|cffffdb59" .. AzerothCompendium:Trans("LID_QUESTTREEMULTIRUNTIP") .. "|r")
    elseif entry.kind == "empty" then
        row.background:SetColorTexture(0, 0, 0, 0)
        row.icon:Hide()
        row.text:SetFontObject("GameFontDisable")
        row.text:SetText(GetSectionEmptyText(entry.section))
    elseif entry.kind == "chain" then
        local progress = entry.progress
        local finished = progress.done >= progress.total
        row.status = finished and "complete" or nil
        row.statusHit:SetShown(finished)
        row.background:SetColorTexture(0, 0, 0, 0)
        row.icon:SetTexture(STATUS_ICON.complete[1])
        row.icon:SetDesaturated(STATUS_ICON.complete[2])
        row.icon:SetShown(finished)
        row.text:SetFontObject("GameFontHighlight")
        local title = Spoiler.Name(row.node)
        local unlocks = entry.item.unlocks
        if unlocks then
            local name, _, quality, _, icon = AzerothCompendium:GetItemDisplay(unlocks)
            if name == nil and C_Item and C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(unlocks) end
            local color = quality and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[quality]
            name = name or ("Item " .. unlocks)
            if color and color.hex then name = color.hex .. name .. "|r" end
            title = format("%s  |T%s:%d:%d:0:0:64:64:5:59:5:59|t |cffa0a0a0%s|r", title, tostring(icon or 134400), STATUS_ICON_SIZE, STATUS_ICON_SIZE, format(AzerothCompendium:Trans("LID_QUESTCHAINUNLOCKS"), name .. "|cffa0a0a0"))
        end

        row.text:SetText(title)
        row.right:SetText(format("%s%d/%d|r", finished and "|cff66e666" or "|cffa0a0a0", progress.done, progress.total))
    elseif entry.kind == "flownext" then
        row.background:SetColorTexture(0, 0, 0, 0)
        row.icon:Hide()
        row.text:SetFontObject("GameFontDisableSmall")
        row.text:SetText(format(AzerothCompendium:Trans("LID_QW_NEXTSTEPS"), entry.count))
    elseif entry.kind == "key" then
        row.background:SetColorTexture(0, 0, 0, index % 2 == 0 and 0.25 or 0)
        local icon, status, text = GetKeyLineInfo(entry.attunement)
        row.icon:SetTexture(icon)
        row.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        row.icon:Show()
        row.text:SetFontObject("GameFontHighlight")
        row.text:SetText(format("|T%s:%d|t ", status, STATUS_ICON_SIZE) .. text)
    else
        local node = row.node
        local status = GetQuestStatus(node.id, node)
        local ignored = AzerothCompendium:IsQuestIgnored(node.id)
        local visualStatus = ignored and "ignored" or status
        local info = STATUS_ICON[visualStatus]
        row.status = visualStatus
        row.statusHit:Show()
        row:SetAlpha(ignored and 0.6 or status == "skipped" and 0.65 or 1)
        row.background:SetColorTexture(0, 0, 0, 0)
        row.icon:SetTexture(info[1])
        row.icon:SetDesaturated(info[2])
        if info[3] then row.icon:SetVertexColor(info[3][1], info[3][2], info[3][3]) end
        row.icon:Show()
        row.text:SetFontObject("GameFontNormal")
        local title = GetListQuestTitle(node)
        local splitSuffix = ListBox.GetSplitSuffix(node)
        if splitSuffix then title = title .. "  " .. splitSuffix end
        if entry.number then title = format("|cffa0a0a0%d.|r %s", entry.number, title) end
        row.text:SetText(title)
        row.right:SetText(GetListQuestRight(node))
    end

    row:Show()
end

local function CreateViewSwitch(tree, onChange)
    local modes = {"flow", "chains", "list", "tree", "widget"}
    local switch = CreateFrame("Frame", nil, tree)
    switch:SetSize(#modes * VIEW_BUTTON_W, BOTTOM_H - 2)
    switch:SetPoint("LEFT", tree, "BOTTOMLEFT", 4, BOTTOM_H / 2)
    switch.buttons = {}
    switch.acoSegmentGroup = true
    switch.acoSegmentColor = AzerothCompendium.Theme.colors.control
    for index, mode in ipairs(modes) do
        local button = AzerothCompendium:CreateMenuButton(nil, switch)
        button:SetSize(VIEW_BUTTON_W, BOTTOM_H - 2)
        button:SetPoint("LEFT", switch, "LEFT", (index - 1) * VIEW_BUTTON_W, 0)
        button:SetNormalFontObject("GameFontNormalSmall")
        button:SetHighlightFontObject("GameFontHighlightSmall")
        button:SetScript("OnClick", function() onChange(mode) end)
        button.acoSegment = function() return switch.mode == mode end
        switch.buttons[mode] = button
    end

    function switch:SetMode(mode)
        self.mode = mode
        local modern = AzerothCompendium.Theme:IsModern()
        for key, button in pairs(self.buttons) do
            if key == mode then
                button:LockHighlight()
                button:SetNormalFontObject("GameFontHighlightSmall")
            else
                button:UnlockHighlight()
                button:SetNormalFontObject(modern and "GameFontDisableSmall" or "GameFontNormalSmall")
            end

            AzerothCompendium.Theme:UpdateFrame(button)
        end
    end

    AzerothCompendium:AddLayout(switch, function(modern)
        local inset = modern and 3 or 0
        switch:SetSize(#modes * VIEW_BUTTON_W + 2 * inset, BOTTOM_H - 2 + 2 * inset)
        switch:ClearAllPoints()
        switch:SetPoint("LEFT", tree, "BOTTOMLEFT", 4, BOTTOM_H / 2 + inset)
        for index, mode in ipairs(modes) do
            local button = switch.buttons[mode]
            button:ClearAllPoints()
            button:SetPoint("LEFT", switch, "LEFT", inset + (index - 1) * VIEW_BUTTON_W, 0)
        end

        if switch.mode then switch:SetMode(switch.mode) end
    end)

    local function UpdateTexts()
        switch.buttons.tree:SetText(AzerothCompendium:Trans("LID_QUESTVIEWTREE"))
        switch.buttons.list:SetText(AzerothCompendium:Trans("LID_QUESTVIEWLIST"))
        switch.buttons.chains:SetText(AzerothCompendium:Trans("LID_QUESTVIEWCHAINS"))
        switch.buttons.flow:SetText(AzerothCompendium:Trans("LID_QUESTVIEWFLOW"))
        switch.buttons.widget:SetText(AzerothCompendium:Trans("LID_QUESTVIEWWIDGET"))
    end

    UpdateTexts()
    AzerothCompendium:OnLanguage(UpdateTexts)

    return switch
end

local function GetQuestObjectiveText(questID)
    local lines = {}
    local function AddLine(text)
        if type(text) == "string" and text:match("%S") then tinsert(lines, text) end
    end

    if C_TooltipInfo and C_TooltipInfo.GetHyperlink then
        local ok, data = pcall(C_TooltipInfo.GetHyperlink, "quest:" .. questID)
        if ok and type(data) == "table" and type(data.lines) == "table" then
            for index = 2, #data.lines do
                AddLine(data.lines[index].leftText)
            end
        end
    else
        local scanner = AzerothCompendium.questScanTooltip
        if scanner == nil then
            scanner = CreateFrame("GameTooltip", "AzerothCompendiumQuestScanTooltip", UIParent, "GameTooltipTemplate")
            AzerothCompendium.questScanTooltip = scanner
        end

        scanner:SetOwner(WorldFrame, "ANCHOR_NONE")
        scanner:ClearLines()
        pcall(scanner.SetHyperlink, scanner, "quest:" .. questID)
        for index = 2, scanner:NumLines() do
            local region = _G["AzerothCompendiumQuestScanTooltipTextLeft" .. index]
            AddLine(region and region:GetText())
        end

        scanner:Hide()
    end

    if #lines == 0 then return nil end

    return table.concat(lines, "\n")
end

local function GetPhaseEnds(node)
    local first, last = node, node
    while #first.parents > 0 and first.parents[1].id == first.id do
        first = first.parents[1]
    end

    local guard = 0
    local moved = true
    while moved and guard < 10 do
        moved = false
        guard = guard + 1
        for _, child in ipairs(last.children or {}) do
            if child.id == last.id then
                last = child
                moved = true
                break
            end
        end
    end

    return first, last
end

local function CollectRelated(list, ownID)
    local result = {}
    local seen = {}
    for _, other in ipairs(list or {}) do
        if other.id ~= ownID and not seen[other.id] then
            seen[other.id] = true
            tinsert(result, other)
        end
    end

    table.sort(result, SortNodes)

    return result
end

local function CreateDetailItem(parent)
    local button = CreateFrame("Button", nil, parent)
    button:SetHeight(DETAIL_ITEM_H)
    button.background = button:CreateTexture(nil, "BACKGROUND")
    button.background:SetAllPoints(button)
    button.background:SetColorTexture(0, 0, 0, 0.35)
    button.icon = button:CreateTexture(nil, "ARTWORK")
    button.icon:SetSize(DETAIL_ITEM_H - 4, DETAIL_ITEM_H - 4)
    button.icon:SetPoint("LEFT", button, "LEFT", 2, 0)
    button.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    button.text = button:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    button.text:SetPoint("LEFT", button.icon, "RIGHT", 6, 0)
    button.text:SetPoint("RIGHT", button, "RIGHT", -4, 0)
    button.text:SetJustifyH("LEFT")
    button.text:SetWordWrap(false)
    local highlight = button:CreateTexture(nil, "HIGHLIGHT")
    highlight:SetAllPoints(button)
    highlight:SetColorTexture(1, 1, 1, 0.08)
    button:SetScript("OnEnter", function(sel)
        GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
        if GameTooltip.SetItemByID then
            GameTooltip:SetItemByID(sel.itemID)
        else
            GameTooltip:SetHyperlink("item:" .. sel.itemID)
        end

        GameTooltip:Show()
    end)

    button:SetScript("OnLeave", function() AzerothCompendium:HideGameTooltip() end)
    button:SetScript("OnClick", function(sel)
        local _, link = AzerothCompendium:GetItemDisplay(sel.itemID)
        if link and IsModifiedClick and IsModifiedClick() and HandleModifiedItemClick then HandleModifiedItemClick(link) end
    end)

    return button
end

local function CreateQuestDetail(tree)
    local panel = CreateFrame("Frame", nil, tree)
    panel.background = panel:CreateTexture(nil, "BACKGROUND", nil, -8)
    panel.background:SetAllPoints(panel)
    panel.background:SetColorTexture(0, 0, 0, 0.3)
    panel.border = CreateBorder(panel, "BACKGROUND", -6)
    panel.border:SetColor(0.75, 0.6, 0.25, 0.7)
    ModernStyle.SkinPanel(panel, AzerothCompendium.Theme.colors.detail)
    local scroll = CreateFrame("ScrollFrame", nil, panel)
    scroll:SetPoint("TOPLEFT", panel, "TOPLEFT", DETAIL_PAD, -DETAIL_PAD)
    scroll:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", -DETAIL_PAD, DETAIL_PAD)
    local content = CreateFrame("Frame", nil, scroll)
    content:SetSize(1, 1)
    scroll:SetScrollChild(content)
    scroll:EnableMouseWheel(true)
    scroll:SetScript("OnMouseWheel", function(sel, delta) sel:SetVerticalScroll(ClampScroll(sel, false, sel:GetVerticalScroll() - delta * WHEEL_STEP)) end)
    panel.empty = panel:CreateFontString(nil, "ARTWORK", "GameFontDisable")
    panel.empty:SetPoint("CENTER", panel, "CENTER", 0, 0)
    panel.fonts = {}
    panel.items = {}
    panel.retries = {}
    panel.buttons = {}
    local actions = {
        {"LID_SHOWQUESTCHAIN", function(node)
            tree:SetViewMode("tree")
            tree:FocusQuest(node.id)
        end},
        {"LID_SHOWONMAP", function(node) ShowNodeOnMap(node, tree.instance) end},
        {"LID_SHAREQUEST", ShareNodeQuest},
        {"Wowhead", function(node) AzerothCompendium:ShowQuestWowheadLink(node.id, true, node) end}
    }

    for index, action in ipairs(actions) do
        local button = AzerothCompendium:CreateMenuButton(nil, content)
        button:SetHeight(DETAIL_BUTTON_H)
        button:SetNormalFontObject("GameFontHighlightSmall")
        button:SetHighlightFontObject("GameFontHighlightSmall")
        button:SetDisabledFontObject("GameFontDisableSmall")
        button.label = action[1]
        button:SetScript("OnClick", function()
            if panel.node then action[2](panel.node) end
        end)

        panel.buttons[index] = button
    end

    function panel:SetNode(node)
        local changed = self.node ~= node and (self.node == nil or node == nil or self.node.id ~= node.id)
        self.node = node
        for _, fontString in ipairs(self.fonts) do
            fontString:Hide()
        end

        for _, item in ipairs(self.items) do
            item:Hide()
        end

        for _, button in ipairs(self.buttons) do
            button:SetText(button.label == "Wowhead" and button.label or AzerothCompendium:Trans(button.label))
            button:Hide()
        end

        if node == nil then
            self.empty:SetText(AzerothCompendium:Trans("LID_QUESTSELECT"))
            self.empty:Show()

            return
        end

        self.empty:Hide()
        local width = max(1, scroll:GetWidth() or 0)
        content:SetWidth(width)
        local y = 0
        local fontIndex = 0
        local itemIndex = 0
        local function AddText(text, fontObject, gap, r, g, b)
            fontIndex = fontIndex + 1
            local fontString = self.fonts[fontIndex]
            if fontString == nil then
                fontString = content:CreateFontString(nil, "ARTWORK")
                fontString:SetJustifyH("LEFT")
                self.fonts[fontIndex] = fontString
            end

            fontString:SetFontObject(fontObject)
            if r then fontString:SetTextColor(r, g, b) end
            fontString:ClearAllPoints()
            fontString:SetPoint("TOPLEFT", content, "TOPLEFT", 0, -(y + (gap or 0)))
            fontString:SetWidth(width)
            fontString:SetText(text)
            fontString:Show()
            y = y + (gap or 0) + (fontString:GetStringHeight() or 12)
        end

        local function AddHeader(text)
            AddText(text, "GameFontNormal", 12, 1, 0.82, 0)
        end

        local function AddBody(text, r, g, b)
            AddText(text, "GameFontHighlight", 3, r or 1, g or 1, b or 1)
        end

        local function AddItem(itemID, count, suffix)
            itemIndex = itemIndex + 1
            local item = self.items[itemIndex]
            if item == nil then
                item = CreateDetailItem(content)
                self.items[itemIndex] = item
            end

            local name, _, quality, _, icon = AzerothCompendium:GetItemDisplay(itemID)
            if name == nil and C_Item and C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(itemID) end
            local color = quality and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[quality]
            local text = (color and color.hex or "") .. (name or AzerothCompendium:Trans("LID_LOADING")) .. (color and color.hex and "|r" or "")
            if (count or 1) > 1 then text = text .. " x" .. count end
            if suffix then text = text .. "  |cffa0a0a0" .. suffix .. "|r" end
            item.itemID = itemID
            item.icon:SetTexture(icon or 134400)
            item.text:SetText(text)
            item:ClearAllPoints()
            item:SetPoint("TOPLEFT", content, "TOPLEFT", 0, -(y + 4))
            item:SetWidth(width)
            item:Show()
            y = y + 4 + DETAIL_ITEM_H
        end

        local function AddSplitObjectives(questID)
            local split = AzerothCompendium:GetQuestSplitObjectives(questID)
            if split == nil then return end
            for _, partInfo in ipairs({{"outside", "LID_QUESTTREEOUTSIDE"}, {"inside", "LID_QUESTTREEINSTANCE"}}) do
                local owned, total, _, items, allDone = AzerothCompendium:GetQuestSplitProgress(questID, partInfo[1])
                if total > 0 then
                    AddHeader(format("%s (%d/%d)", AzerothCompendium:Trans(partInfo[2]), owned, total))
                    for _, entry in ipairs(items) do
                        local hasItem = allDone or AzerothCompendium:HasAttunementKey(entry.id)
                        local statusMark = hasItem and ("|T" .. KEY_OWNED_ICON .. ":12:12:0:0|t ") or ("|T" .. KEY_MISSING_ICON .. ":12:12:0:0|t ")
                        local hint = entry.hintKey and AzerothCompendium:Trans(entry.hintKey) or entry.npc or ""
                        AddItem(entry.id, 1, statusMark .. hint)
                    end
                elseif partInfo[1] == "inside" and split.insideNote then
                    AddHeader(AzerothCompendium:Trans(partInfo[2]))
                    AddBody(AzerothCompendium:Trans(split.insideNote), 1, 0.82, 0)
                end
            end
            if split.afterNote then
                AddHeader(AzerothCompendium:Trans("LID_QUESTTREEAFTER"))
                AddBody(AzerothCompendium:Trans(split.afterNote), 1, 0.82, 0)
            end
        end

        local function AddQuestLines(list)
            for _, other in ipairs(list) do
                local icon = IsNodeDone(other) and KEY_OWNED_ICON or STATUS_ICON.open[1]
                AddBody(format("|T%s:%d|t ", icon, STATUS_ICON_SIZE) .. GetQuestDifficultyColorCode(other.level) .. "[" .. other.level .. "] " .. Spoiler.Name(other) .. "|r")
            end
        end

        local masked = Spoiler.IsMasked(node)
        AddText(GetQuestDifficultyColorCode(node.level) .. "[" .. node.level .. "] " .. Spoiler.Name(node) .. "|r", "GameFontNormalLarge", 0)
        local status = GetQuestStatus(node.id, node)
        local ignored = AzerothCompendium:IsQuestIgnored(node.id)
        local visualStatus = ignored and "ignored" or status
        local statusColor = ignored and {0.9, 0.35, 0.35} or status == "locked" and {1, 0.3, 0.3} or (status == "open" or status == "lowlevel" or status == "skipped") and {0.65, 0.65, 0.65} or STATUS_BORDER[status]
        local statusLabel = AzerothCompendium:Trans(STATUS_TEXT[status])
        if ignored then statusLabel = format("%s (%s)", statusLabel, AzerothCompendium:Trans("LID_QUESTIGNORED")) end
        AddText(format("|T%s:%d|t ", STATUS_ICON[visualStatus][1], STATUS_ICON_SIZE) .. statusLabel, "GameFontHighlight", 4, statusColor[1], statusColor[2], statusColor[3])
        if not node.step and AzerothCompendium:IsQuestOptional(node.id) then AddBody(AzerothCompendium:Trans("LID_QUESTOPTIONALHINT"), 0.55, 0.8, 1) end
        if not node.step and node.unlocksNextRun ~= nil and not masked then AddBody(format(AzerothCompendium:Trans("LID_QUESTUNLOCKSNEXTRUN"), node.unlocksNextRun), 1, 0.82, 0) end
        local requiredLevel = GetNodeRequiredLevel(node)
        if requiredLevel then
            local playerLevel = UnitLevel and UnitLevel("player") or requiredLevel
            if playerLevel < requiredLevel then
                AddBody(AzerothCompendium:Trans("LID_REQUIRESLEVEL", nil, requiredLevel), 1, 0.25, 0.25)
            else
                AddBody(AzerothCompendium:Trans("LID_REQUIRESLEVEL", nil, requiredLevel), 0.75, 0.75, 0.75)
            end
        end

        local classText = AzerothCompendium:GetQuestClassText(node.id)
        if classText then AddBody(classText) end
        local profText = AzerothCompendium:GetQuestProfessionText(node.id)
        if profText then AddBody(AzerothCompendium:Trans("LID_REQUIRESPROFESSION", nil, profText), 0.75, 0.75, 0.75) end
        if node.outside then AddBody(AzerothCompendium:Trans("LID_QUESTOUTSIDE"), 1, 0.82, 0) end
        local note = not masked and GetNodeNote(node)
        if note then AddBody(note, 1, 0.82, 0) end
        local giver = nil
        if node.step then
            local step = node.step
            AddHeader(AzerothCompendium:Trans("LID_QUESTOBJECTIVE"))
            AddBody(step.descKey and AzerothCompendium:Trans(step.descKey) or "-")
            if step.factionID and step.standing then
                AddHeader(AzerothCompendium:Trans("LID_REPUTATION"))
                local met, rep = AzerothCompendium:HasAttunementStanding(step.factionID, step.standing)
                local factionName = AzerothCompendium:GetFactionName(step.factionID)
                local reqLabel = AzerothCompendium:GetStandingLabel(step.standing)
                local prog = rep and AzerothCompendium.FormatReputationProgress and AzerothCompendium:FormatReputationProgress(rep)
                local repLine = prog and format("%s: %s (%s)", factionName, reqLabel, prog) or format("%s: %s", factionName, reqLabel)
                AddBody(repLine, met and 0.25 or 1, met and 1 or 0.5, 0.25)
            end

            if step.shards then
                local owned, total = AzerothCompendium:CountAttunementShards(step.shards)
                AddHeader(format("%s (%d/%d)", AzerothCompendium:Trans("LID_ATTUNESHARDS"), owned, total))
                for _, shardID in ipairs(step.shards) do
                    AddItem(shardID)
                end
            end

            if step.item then
                AddHeader(_G.ITEM or "Item")
                AddItem(step.item)
            end

            if step.provides and step.provides ~= step.item then
                AddHeader(AzerothCompendium:Trans("LID_QUESTPROVIDEDITEM"))
                AddItem(step.provides)
            end

            local npcName = step.npcKey and AzerothCompendium:Trans(step.npcKey) or step.npc
            local mapName = step.mapID and GetMapName(step.mapID)
            if npcName or mapName then
                AddHeader(AzerothCompendium:Trans("LID_LOCATION"))
                local locText = npcName and mapName and format("%s, %s", npcName, mapName) or npcName or mapName
                if step.x and step.y then locText = format("%s (%.1f, %.1f)", locText, step.x, step.y) end
                AddBody(locText)
            end
        elseif masked then
            AddBody(AzerothCompendium:Trans("LID_QUESTSPOILERHINT"), 0.75, 0.75, 0.75)
        else
            AddHeader(AzerothCompendium:Trans("LID_QUESTOBJECTIVE"))
            local objective = GetQuestObjectiveText(node.id)
            if objective then
                AddBody(objective)
            else
                AddBody(AzerothCompendium:Trans("LID_LOADING"), 0.6, 0.6, 0.6)
                RequestQuestData(node.id)
                local retries = self.retries[node.id] or 0
                if retries < DETAIL_RETRIES then
                    self.retries[node.id] = retries + 1
                    AzerothCompendium:After(1, function()
                        if self.node == node and self:IsVisible() then self:SetNode(node) end
                    end, "AzerothCompendium:QuestDetail")
                end
            end

            AddSplitObjectives(node.id)

            local objMapID, objX, objY, objName = AzerothCompendium:GetQuestObjectiveLocation(node.id)
            if objMapID then
                AddHeader(AzerothCompendium:Trans("LID_LOCATION"))
                local mapName = GetMapName(objMapID)
                local locText = objName and mapName and format("%s, %s", objName, mapName) or objName or mapName
                if objX and objY then locText = format("%s (%.1f, %.1f)", locText, objX, objY) end
                AddBody(locText)
            end

            local reqItemID = AzerothCompendium:GetQuestRequiredItem(node.id)
            if reqItemID then
                AddHeader(AzerothCompendium:Trans("LID_QUESTREQUIREDITEM"))
                AddItem(reqItemID)
            end

            local providedItem = GetProvidedItem(node.id, node)
            if providedItem then
                AddHeader(AzerothCompendium:Trans("LID_QUESTPROVIDEDITEM"))
                AddItem(providedItem)
            end

            AddHeader(AzerothCompendium:Trans("LID_QUESTGIVER"))
            giver = AzerothCompendium.QUESTGIVERS and AzerothCompendium.QUESTGIVERS[node.id]
            local startItem = AzerothCompendium.QUESTSTARTITEMS and AzerothCompendium.QUESTSTARTITEMS[node.id]
            if startItem then AddItem(startItem[1], 1, giver and giver[5]) end
            if AzerothCompendium:IsQuestStartInInstance(node.id) then
                AddBody(format(AzerothCompendium:Trans("LID_QUESTSTARTSININSTANCE"), node.name), 1, 0.82, 0)
            elseif giver and not startItem then
                local mapID, _, _, instanceID = AzerothCompendium:GetQuestGiverLocation(node.id)
                local mapName = AzerothCompendium:GetQuestGiverInstanceName(instanceID) or (mapID and GetMapName(mapID))
                local text = giver[5] and mapName and format("%s, %s", giver[5], mapName) or giver[5] or mapName
                if text then AddBody(text) end
            elseif not startItem then
                AddBody("-", 0.6, 0.6, 0.6)
            end

            local ender = AzerothCompendium.QUESTENDERS and AzerothCompendium.QUESTENDERS[node.id]
            if ender and ender[5] then
                AddHeader(AzerothCompendium:Trans("LID_QUESTENDER"))
                local mapName = ender[1] and GetMapName(ender[1])
                AddBody(mapName and format("%s, %s", ender[5], mapName) or ender[5])
            end
        end

        local first, last = GetPhaseEnds(node)
        local prereqs = CollectRelated(first.parents, node.id)
        if #prereqs > 0 then
            AddHeader(AzerothCompendium:Trans("LID_QUESTPREREQS"))
            AddQuestLines(prereqs)
        end

        local followups = CollectRelated(last.children, node.id)
        if #followups > 0 then
            AddHeader(AzerothCompendium:Trans("LID_QUESTFOLLOWUPS"))
            AddQuestLines(followups)
        end

        local rewards, hiddenRewards = Spoiler.Rewards(node.id)
        rewards = rewards or {}
        local xp = AzerothCompendium:GetQuestRewardXP(node.id)
        if #(rewards.items or {}) > 0 or xp > 0 or rewards.money or #(rewards.rep or {}) > 0 then
            AddHeader(AzerothCompendium:Trans("LID_QUESTREWARDS"))
            for _, entry in ipairs(rewards.items or {}) do
                AddItem(entry[1], entry[2])
            end

            if xp > 0 then AddBody(xp .. " " .. AzerothCompendium:Trans("LID_QUESTXPSHORT"), 0.6, 0.4, 1) end
            if rewards.money then AddBody(GetMoneyText(rewards.money)) end
            for _, entry in ipairs(rewards.rep or {}) do
                AddBody(format("+%d %s", entry[2], GetFactionName(entry[1])), 0.3, 0.8, 1)
            end
        end

        if #(rewards.choices or {}) > 0 then
            AddHeader(AzerothCompendium:Trans("LID_QUESTCHOICE"))
            for _, entry in ipairs(rewards.choices) do
                AddItem(entry[1], entry[2])
            end
        end

        if hiddenRewards > 0 then AddBody(AzerothCompendium:Trans("LID_QUESTSPOILERREWARDS", nil, hiddenRewards), 0.6, 0.6, 0.6) end
        y = y + 14
        if not masked then
            local buttonW = floor((width - 6) / 2)
            for index, button in ipairs(self.buttons) do
                button:ClearAllPoints()
                button:SetWidth(buttonW)
                button:SetPoint("TOPLEFT", content, "TOPLEFT", ((index - 1) % 2) * (buttonW + 6), -(y + floor((index - 1) / 2) * (DETAIL_BUTTON_H + 4)))
                button:Show()
            end

            local mapButton = self.buttons[2]
            local shareButton = self.buttons[3]
            local wowheadButton = self.buttons[4]
            if node.step then
                if node.step.mapID then mapButton:Enable() else mapButton:Disable() end
                shareButton:Disable()
                if node.step.item then wowheadButton:Enable() else wowheadButton:Disable() end
            else
                shareButton:Enable()
                wowheadButton:Enable()
                if AzerothCompendium:IsQuestActive(node.id) then
                    mapButton:Enable()
                elseif giver == nil or AzerothCompendium:IsQuestStartInInstance(node.id) then
                    mapButton:Disable()
                else
                    mapButton:Enable()
                end
            end
            y = y + 2 * DETAIL_BUTTON_H + 4
        end
        content:SetHeight(max(1, y))
        if scroll.UpdateScrollChildRect then scroll:UpdateScrollChildRect() end
        if changed then
            scroll:SetVerticalScroll(0)
        else
            scroll:SetVerticalScroll(ClampScroll(scroll, false, scroll:GetVerticalScroll()))
        end
    end

    return panel
end

local function CreateLegend(tree, anchor)
    local legend = nil
    local function Dismiss()
        if legend then legend:Hide() end
        AzerothCompendium:SetConfig("QUESTLEGENDSEEN", true)
    end

    local function EnsureLegend()
        if legend ~= nil then return legend end
        legend = CreateFrame("Frame", nil, tree, AzerothCompendium:CheckTemplates("BackdropTemplate") and "BackdropTemplate" or nil)
        legend:SetFrameStrata("HIGH")
        legend:SetSize(320, 10)
        legend:SetPoint("BOTTOMRIGHT", anchor, "BOTTOMRIGHT", -SCROLLBAR_W - 8, BOTTOM_H + 8)
        legend:EnableMouse(true)
        if legend.SetBackdrop then
            legend:SetBackdrop({
                bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
                edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
                tile = true,
                tileSize = 16,
                edgeSize = 16,
                insets = {left = 4, right = 4, top = 4, bottom = 4}
            })
            legend:SetBackdropColor(0.05, 0.05, 0.07, 0.96)
            legend:SetBackdropBorderColor(1, 0.82, 0, 1)
        end

        legend.title = legend:CreateFontString(nil, "ARTWORK", "GameFontNormal")
        legend.title:SetPoint("TOPLEFT", legend, "TOPLEFT", 12, -12)
        local close = CreateFrame("Button", nil, legend, "UIPanelCloseButton")
        close:SetPoint("TOPRIGHT", legend, "TOPRIGHT", 0, 0)
        local okay = AzerothCompendium:CreateMenuButton(nil, legend)
        okay:SetSize(90, 22)
        okay:SetPoint("BOTTOMRIGHT", legend, "BOTTOMRIGHT", -10, 10)
        okay:SetText(_G.OKAY or "OK")
        local rows = {}
        local function AddRow(text, setup)
            local row = legend:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
            row:SetJustifyH("LEFT")
            row:SetWidth(270)
            row:SetPoint("TOPLEFT", legend, "TOPLEFT", 38, -36 - #rows * 18)
            local icon = legend:CreateTexture(nil, "ARTWORK")
            icon:SetSize(STATUS_ICON_SIZE, STATUS_ICON_SIZE)
            icon:SetPoint("RIGHT", row, "LEFT", -6, 0)
            local label = legend:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
            label:SetPoint("RIGHT", row, "LEFT", -6, 0)
            setup(icon, label)
            tinsert(rows, {row, text})
        end

        for _, status in ipairs({"lowlevel", "open", "locked", "active", "ready", "complete", "ignored"}) do
            AddRow("LID_LEGEND" .. string.upper(status), function(icon)
                local info = STATUS_ICON[status]
                icon:SetTexture(info[1])
                icon:SetDesaturated(info[2])
                if info[3] then icon:SetVertexColor(info[3][1], info[3][2], info[3][3]) end
            end)
        end

        AddRow("LID_LEGENDTAG", function(icon)
            local tag = GetQuestTagIcon(81)
            if tag and tag[2] then icon:SetAtlas(tag[1]) elseif tag then icon:SetTexture(tag[1]) end
        end)

        AddRow("LID_LEGENDPHASES", function(icon)
            icon:SetColorTexture(0.35, 0.65, 1, 0.9)
            icon:SetSize(LINE_W + 1, STATUS_ICON_SIZE)
        end)

        AddRow("LID_LEGENDCHAIN", function(icon)
            icon:SetColorTexture(0.55, 0.55, 0.58, 0.8)
            icon:SetSize(LINE_W + 1, STATUS_ICON_SIZE)
        end)

        AddRow("LID_LEGENDCLASS", function(icon, label)
            icon:Hide()
            label:SetText("|cffff4040Abc|r")
        end)

        AddRow("LID_LEGENDGROUP", function(icon, label)
            icon:Hide()
            label:SetText("|cff66e666" .. "2/5" .. "|r")
        end)

        legend:SetHeight(36 + #rows * 18 + 40)
        local function UpdateTexts()
            legend.title:SetText(AzerothCompendium:Trans("LID_QUESTLEGEND"))
            local textWidth = 270
            for _, row in ipairs(rows) do
                row[1]:SetText(AzerothCompendium:Trans(row[2]))
                local width = row[1].GetUnboundedStringWidth and row[1]:GetUnboundedStringWidth() or row[1]:GetStringWidth()
                textWidth = max(textWidth, ceil(width or 0) + 4)
            end

            for _, row in ipairs(rows) do
                row[1]:SetWidth(textWidth)
            end

            legend:SetWidth(38 + textWidth + 14)
        end

        UpdateTexts()
        AzerothCompendium:OnLanguage(UpdateTexts)
        close:SetScript("OnClick", Dismiss)
        okay:SetScript("OnClick", Dismiss)
        legend:Hide()
        tree.legend = legend
        if AzerothCompendium.Theme and AzerothCompendium.Theme.QueueRefresh then AzerothCompendium.Theme:QueueRefresh() end
        return legend
    end

    local button = CreateFrame("Button", nil, tree)
    button:SetSize(BOTTOM_H - 4, BOTTOM_H - 4)
    button:SetNormalTexture("Interface\\FriendsFrame\\InformationIcon")
    button:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
    button:SetScript("OnClick", function()
        if legend and legend:IsShown() then Dismiss() else EnsureLegend():Show() end
    end)

    button:SetScript("OnEnter", function(sel)
        GameTooltip:SetOwner(sel, "ANCHOR_TOP")
        GameTooltip:SetText(AzerothCompendium:Trans("LID_QUESTLEGEND"))
        GameTooltip:Show()
    end)

    button:SetScript("OnLeave", function() AzerothCompendium:HideGameTooltip() end)
    local function ShowFirstTime()
        if not AzerothCompendium:GetConfig("QUESTLEGENDSEEN", false) then EnsureLegend():Show() end
    end

    tree:HookScript("OnShow", ShowFirstTime)
    if tree:IsVisible() then ShowFirstTime() end

    tree.legendButton = button

    return button
end

local EdgeRouter = {}

function EdgeRouter.ReturnGutterX(parentNode, childNode, nodeW, gapX)
    if childNode.x > parentNode.x then return childNode.x - gapX / 2 end
    if childNode.x < parentNode.x then return childNode.x + nodeW + gapX / 2 end

    return parentNode.x + nodeW + gapX / 2
end

function EdgeRouter.AreSegmentsCompatible(a, b)
    if a.kind ~= b.kind then return false end
    if a.kind == "normal" then return a.parent == b.parent or a.child == b.child end
    if a.kind == "returnExit" then return a.parent == b.parent end
    if a.kind == "returnEntry" then return a.child == b.child end

    return false
end

function EdgeRouter.HasHorizontalConflict(seg, track)
    for _, other in ipairs(track) do
        if not EdgeRouter.AreSegmentsCompatible(seg, other) and min(seg.x2, other.x2) > max(seg.x1, other.x1) - 3 then return true end
    end

    return false
end

function EdgeRouter.AssignBandTracks(band)
    local segs = band.segs
    table.sort(segs, function(a, b)
        if a.order ~= b.order then return a.order < b.order end
        if a.x1 ~= b.x1 then return a.x1 < b.x1 end

        return a.x2 < b.x2
    end)

    local tracks = {}
    for _, seg in ipairs(segs) do
        local chosen = nil
        for tIndex, track in ipairs(tracks) do
            if not EdgeRouter.HasHorizontalConflict(seg, track) then
                chosen = tIndex
                break
            end
        end

        if chosen == nil then
            chosen = #tracks + 1
            tracks[chosen] = {}
        end

        tinsert(tracks[chosen], seg)
        seg.track = chosen
    end

    local count = #tracks
    local yMin, yMax = band.yMin, band.yMax
    if count == 1 then
        local y = band.hasReturnEntry and not band.hasNormal and band.returnDefaultY or band.defaultY
        if y < yMin then y = yMin end
        if y > yMax then y = yMax end
        local rounded = floor(y + 0.5)
        for _, seg in ipairs(tracks[1]) do
            seg.y = rounded
        end
    elseif count > 1 then
        local avail = max(0, yMax - yMin)
        local step = min(6, avail / (count - 1))
        local span = step * (count - 1)
        local startY = yMin + (avail - span) / 2
        for tIndex, track in ipairs(tracks) do
            local y = floor(startY + (tIndex - 1) * step + 0.5)
            for _, seg in ipairs(track) do
                seg.y = y
            end
        end
    end
end

function EdgeRouter.AssignHorizontalTracks(corridors)
    for _, band in pairs(corridors) do
        EdgeRouter.AssignBandTracks(band)
    end
end

function EdgeRouter.HasRiserConflict(riser, lane)
    for _, other in ipairs(lane) do
        local sameParent = riser.parent ~= nil and riser.parent == other.parent
        if not sameParent and min(riser.y2, other.y2) > max(riser.y1, other.y1) - 3 then return true end
    end

    return false
end

function EdgeRouter.AssignGutterBucket(bucket, maxOff)
    table.sort(bucket, function(a, b)
        if a.y1 ~= b.y1 then return a.y1 < b.y1 end

        return a.y2 < b.y2
    end)

    local lanes = {}
    for _, riser in ipairs(bucket) do
        local chosen = nil
        for lIndex, lane in ipairs(lanes) do
            if not EdgeRouter.HasRiserConflict(riser, lane) then
                chosen = lIndex
                break
            end
        end

        if chosen == nil then
            chosen = #lanes + 1
            lanes[chosen] = {}
        end

        tinsert(lanes[chosen], riser)
        riser.lane = chosen
    end

    local count = #lanes
    if count <= 1 then
        for _, riser in ipairs(bucket) do
            riser.gutterX = riser.baseX
        end

        return
    end

    local step = min(4, (2 * maxOff) / (count - 1))
    local span = step * (count - 1)
    for lIndex, lane in ipairs(lanes) do
        local off = floor(-span / 2 + (lIndex - 1) * step + 0.5)
        for _, riser in ipairs(lane) do
            riser.gutterX = riser.baseX + off
        end
    end
end

function EdgeRouter.AssignVerticalGutterOffsets(risers, gapX)
    local byGutter = {}
    for _, riser in ipairs(risers) do
        local key = floor(riser.baseX + 0.5)
        local bucket = byGutter[key]
        if bucket == nil then
            bucket = {}
            byGutter[key] = bucket
        end

        tinsert(bucket, riser)
    end

    local maxOff = max(1, floor(gapX / 2) - 2)
    for _, bucket in pairs(byGutter) do
        EdgeRouter.AssignGutterBucket(bucket, maxOff)
    end
end

function EdgeRouter.GetCorridor(corridors, key, yMin, yMax, defaultY, returnDefaultY)
    local band = corridors[key]
    if band == nil then
        band = {
            yMin = yMin,
            yMax = yMax,
            defaultY = defaultY,
            returnDefaultY = returnDefaultY,
            segs = {}
        }

        corridors[key] = band
        return band
    end

    if yMin > band.yMin then band.yMin = yMin end
    if yMax < band.yMax then band.yMax = yMax end
    if returnDefaultY ~= nil then band.returnDefaultY = returnDefaultY end
    return band
end

function EdgeRouter.AddHorizontalSeg(band, kind, x1, x2, order, parentNode, childNode)
    local seg = {
        kind = kind,
        x1 = min(x1, x2),
        x2 = max(x1, x2),
        order = order,
        parent = parentNode,
        child = childNode
    }

    if kind == "normal" then band.hasNormal = true end
    if kind == "returnEntry" then band.hasReturnEntry = true end
    tinsert(band.segs, seg)
    return seg
end

function EdgeRouter.CollectNodeEdges(ctx, node)
    local incoming, outgoing, returnIn, returnOut = {}, {}, {}, {}
    local centerX = node.x + ctx.nodeW / 2
    local cx = centerX - ctx.half
    for _, parentNode in ipairs(node.parents) do
        if ctx.visibleSet[parentNode] and parentNode ~= node then
            EdgeRouter.CollectVisibleEdge(ctx, parentNode, node, centerX)
        elseif not ctx.visibleSet[parentNode] and parentNode.section < node.section and ctx.IsBoxVisible(parentNode.section) then
            local r, g, b, a, prio = ctx.EdgeColor(parentNode, node)
            local cur = incoming[parentNode.section]
            if cur == nil or prio > cur[5] then incoming[parentNode.section] = {r, g, b, a, prio} end
        elseif not ctx.visibleSet[parentNode] and parentNode.section > node.section and parentNode.x ~= nil and ctx.IsBoxVisible(parentNode.section) then
            local r, g, b, a, prio = ctx.EdgeColor(parentNode, node)
            local gutterX = EdgeRouter.ReturnGutterX(parentNode, node, ctx.nodeW, ctx.metrics.gapX)
            local key = parentNode.section .. ":" .. gutterX
            local cur = returnIn[key]
            if cur == nil or prio > cur[5] then returnIn[key] = {r, g, b, a, prio, parentNode.section, gutterX, parentNode} end
        end
    end

    for _, childNode in ipairs(node.children) do
        local childBox = ctx.tree.boxes[childNode.section]
        if childBox and childBox.collapsed and ctx.IsBoxVisible(childNode.section) then
            EdgeRouter.CollectCollapsedChild(ctx, node, childNode, outgoing, returnOut)
        end
    end

    EdgeRouter.FlushNodeCollapsed(ctx, node, centerX, cx, incoming, outgoing, returnIn, returnOut)
end

function EdgeRouter.CollectVisibleEdge(ctx, parentNode, node, centerX)
    local px = parentNode.x + ctx.nodeW / 2
    local py = parentNode.y + parentNode.h
    local cy = node.y
    local r, g, b, a = ctx.EdgeColor(parentNode, node)
    if cy <= py then
        local baseX = EdgeRouter.ReturnGutterX(parentNode, node, ctx.nodeW, ctx.metrics.gapX)
        local riser = {
            baseX = baseX,
            y1 = cy - 6,
            y2 = parentNode.y + ctx.nodeH + 5,
            parent = parentNode
        }

        tinsert(ctx.risers, riser)
        tinsert(ctx.returnEdges, {
            parent = parentNode,
            child = node,
            px = px,
            py = py,
            cx = centerX,
            cy = cy,
            riser = riser,
            r = r,
            g = g,
            b = b,
            a = a
        })
        return
    end

    if px == centerX then
        ctx.AddLine(px - ctx.half, py, LINE_W, cy - py, r, g, b, a)
        return
    end

    local band
    if parentNode.section ~= node.section then
        local topY = ctx.tree.boxTops[node.section]
        band = EdgeRouter.GetCorridor(ctx.corridors, "boxgap:" .. node.section, topY - ctx.metrics.boxGap + 3, topY - 3, topY - ctx.metrics.boxGap / 2)
    else
        local key = "row:" .. node.section .. ":" .. floor(cy + 0.5)
        band = EdgeRouter.GetCorridor(ctx.corridors, key, cy - ctx.metrics.gapY + 3, cy - 3, cy - ctx.metrics.gapY / 2)
    end

    local seg = EdgeRouter.AddHorizontalSeg(band, "normal", px, centerX, 1, parentNode, node)
    tinsert(ctx.normalEdges, {
        px = px,
        py = py,
        cx = centerX,
        cy = cy,
        seg = seg,
        r = r,
        g = g,
        b = b,
        a = a
    })
end

function EdgeRouter.CollectCollapsedChild(ctx, node, childNode, outgoing, returnOut)
    if childNode.section > node.section then
        local r, g, b, a, prio = ctx.EdgeColor(node, childNode)
        local cur = outgoing[childNode.section]
        if cur == nil or prio > cur[5] then outgoing[childNode.section] = {r, g, b, a, prio} end
    elseif childNode.section < node.section and childNode.x ~= nil then
        local r, g, b, a, prio = ctx.EdgeColor(node, childNode)
        local gutterX = EdgeRouter.ReturnGutterX(node, childNode, ctx.nodeW, ctx.metrics.gapX)
        local key = childNode.section .. ":" .. gutterX
        local cur = returnOut[key]
        if cur == nil or prio > cur[5] then returnOut[key] = {r, g, b, a, prio, childNode.section, gutterX} end
    end
end

function EdgeRouter.FlushNodeCollapsed(ctx, node, centerX, cx, incoming, outgoing, returnIn, returnOut)
    for section = 1, ctx.sectionCount or SECTION_COUNT do
        local inColor = incoming[section]
        if inColor then
            local startY = ctx.tree.boxTops[section] + ctx.metrics.headerH
            if node.y > startY then ctx.AddLine(cx, startY, LINE_W, node.y - startY, inColor[1], inColor[2], inColor[3], inColor[4]) end
        end

        local outColor = outgoing[section]
        if outColor then
            local startY = node.y + node.h
            local endY = ctx.tree.boxTops[section]
            if endY > startY then ctx.AddLine(cx, startY, LINE_W, endY - startY, outColor[1], outColor[2], outColor[3], outColor[4]) end
        end
    end

    for _, entry in pairs(returnIn) do
        local startY = ctx.tree.boxTops[entry[6]]
        if startY > node.y - 6 then
            local riser = {
                baseX = entry[7],
                y1 = node.y - 6,
                y2 = startY,
                parent = entry[8]
            }

            tinsert(ctx.risers, riser)
            tinsert(ctx.returnInEdges, {
                node = node,
                centerX = centerX,
                startY = startY,
                riser = riser,
                entry = entry
            })
        end
    end

    for _, entry in pairs(returnOut) do
        local endY = ctx.tree.boxTops[entry[6]] + ctx.metrics.headerH
        local estExitY = node.y + ctx.nodeH + 5
        if estExitY > endY then
            local riser = {
                baseX = entry[7],
                y1 = endY,
                y2 = estExitY,
                parent = node
            }

            tinsert(ctx.risers, riser)
            tinsert(ctx.returnOutEdges, {
                node = node,
                centerX = centerX,
                endY = endY,
                riser = riser,
                entry = entry
            })
        end
    end
end

function EdgeRouter.EntryCorridor(ctx, childNode)
    local topY = ctx.tree.boxTops[childNode.section] + ctx.HeaderHeight(childNode.section)
    if childNode.y <= topY + ctx.metrics.pad + 1 then
        return EdgeRouter.GetCorridor(ctx.corridors, "top:" .. childNode.section, topY + 3, childNode.y - 6, childNode.y - 6, childNode.y - 6)
    end

    local key = "row:" .. childNode.section .. ":" .. floor(childNode.y + 0.5)
    return EdgeRouter.GetCorridor(ctx.corridors, key, childNode.y - ctx.metrics.gapY + 3, childNode.y - 6, childNode.y - ctx.metrics.gapY / 2, childNode.y - 6)
end

function EdgeRouter.ExitCorridor(ctx, parentNode)
    local rowBottom = parentNode.y + ctx.nodeH
    local boxBottom = ctx.tree.boxTops[parentNode.section] + ctx.BoxHeight(parentNode.section, ctx.rows[parentNode.section])
    if rowBottom + ctx.metrics.pad >= boxBottom - 1 then
        return EdgeRouter.GetCorridor(ctx.corridors, "bottom:" .. parentNode.section, rowBottom + 3, boxBottom - 2, rowBottom + min(ctx.metrics.pad / 2, 5))
    end

    local nextRowY = parentNode.y + ctx.rowStep
    local key = "row:" .. parentNode.section .. ":" .. floor(nextRowY + 0.5)
    return EdgeRouter.GetCorridor(ctx.corridors, key, rowBottom + 3, nextRowY - 4, rowBottom + min(ctx.metrics.gapY / 2, 5))
end

function EdgeRouter.Render(ctx, graph)
    for _, node in ipairs(graph) do
        if ctx.visibleSet[node] then EdgeRouter.CollectNodeEdges(ctx, node) end
    end

    EdgeRouter.AssignVerticalGutterOffsets(ctx.risers, ctx.metrics.gapX)

    for _, edge in ipairs(ctx.returnEdges) do
        local gx = edge.riser.gutterX
        edge.exitSeg = EdgeRouter.AddHorizontalSeg(EdgeRouter.ExitCorridor(ctx, edge.parent), "returnExit", edge.px, gx, 1, edge.parent, edge.child)
        edge.entrySeg = EdgeRouter.AddHorizontalSeg(EdgeRouter.EntryCorridor(ctx, edge.child), "returnEntry", gx, edge.cx, 2, edge.parent, edge.child)
    end

    for _, item in ipairs(ctx.returnInEdges) do
        local gx = item.riser.gutterX
        item.entrySeg = EdgeRouter.AddHorizontalSeg(EdgeRouter.EntryCorridor(ctx, item.node), "returnEntry", gx, item.centerX, 2, item.entry[8], item.node)
    end

    for _, item in ipairs(ctx.returnOutEdges) do
        local gx = item.riser.gutterX
        item.exitSeg = EdgeRouter.AddHorizontalSeg(EdgeRouter.ExitCorridor(ctx, item.node), "returnExit", item.centerX, gx, 1, item.node, nil)
    end

    EdgeRouter.AssignHorizontalTracks(ctx.corridors)

    local half = ctx.half
    local AddLine = ctx.AddLine
    local AddArrow = ctx.AddArrow
    for _, edge in ipairs(ctx.normalEdges) do
        local midY = edge.seg.y
        AddLine(edge.px - half, edge.py, LINE_W, midY - edge.py, edge.r, edge.g, edge.b, edge.a)
        AddLine(min(edge.px, edge.cx) - half, midY - half, math.abs(edge.cx - edge.px) + LINE_W, LINE_W, edge.r, edge.g, edge.b, edge.a)
        AddLine(edge.cx - half, midY, LINE_W, edge.cy - midY, edge.r, edge.g, edge.b, edge.a)
    end

    for _, edge in ipairs(ctx.returnEdges) do
        local gx = edge.riser.gutterX
        local exitY = edge.exitSeg.y
        local entryY = edge.entrySeg.y
        AddLine(edge.px - half, edge.py, LINE_W, exitY - edge.py, edge.r, edge.g, edge.b, edge.a)
        AddLine(min(edge.px, gx) - half, exitY - half, math.abs(gx - edge.px) + LINE_W, LINE_W, edge.r, edge.g, edge.b, edge.a)
        AddLine(gx - half, entryY, LINE_W, exitY - entryY, edge.r, edge.g, edge.b, edge.a)
        AddLine(min(gx, edge.cx) - half, entryY - half, math.abs(edge.cx - gx) + LINE_W, LINE_W, edge.r, edge.g, edge.b, edge.a)
        AddLine(edge.cx - half, entryY, LINE_W, edge.cy - entryY, edge.r, edge.g, edge.b, edge.a)
        AddArrow(edge.cx, edge.cy, 1, edge.r, edge.g, edge.b, edge.a)
    end

    for _, item in ipairs(ctx.returnInEdges) do
        local entry = item.entry
        local gx = item.riser.gutterX
        local entryY = item.entrySeg.y
        if item.startY > entryY then
            AddLine(gx - half, entryY, LINE_W, item.startY - entryY, entry[1], entry[2], entry[3], entry[4])
            AddLine(min(gx, item.centerX) - half, entryY - half, math.abs(item.centerX - gx) + LINE_W, LINE_W, entry[1], entry[2], entry[3], entry[4])
            AddLine(item.centerX - half, entryY, LINE_W, item.node.y - entryY, entry[1], entry[2], entry[3], entry[4])
            AddArrow(item.centerX, item.node.y, 1, entry[1], entry[2], entry[3], entry[4])
        end
    end

    for _, item in ipairs(ctx.returnOutEdges) do
        local entry = item.entry
        local gx = item.riser.gutterX
        local exitY = item.exitSeg.y
        local py = item.node.y + item.node.h
        if exitY > item.endY then
            AddLine(item.centerX - half, py, LINE_W, exitY - py, entry[1], entry[2], entry[3], entry[4])
            AddLine(min(item.centerX, gx) - half, exitY - half, math.abs(gx - item.centerX) + LINE_W, LINE_W, entry[1], entry[2], entry[3], entry[4])
            AddLine(gx - half, item.endY, LINE_W, exitY - item.endY, entry[1], entry[2], entry[3], entry[4])
            AddArrow(gx, item.endY, -1, entry[1], entry[2], entry[3], entry[4])
        end
    end
end

function AzerothCompendium:CreateQuestTree(parent, compact)
    local tree = CreateFrame("Frame", nil, parent)
    tree.compact = compact == true
    local scroll = nil
    local minimal = HasMinimalScrollBar()
    if minimal then
        scroll = CreateFrame("ScrollFrame", nil, tree)
    elseif AzerothCompendium:CheckTemplates("UIPanelScrollFrameTemplate") then
        scroll = CreateFrame("ScrollFrame", nil, tree, "UIPanelScrollFrameTemplate")
    else
        scroll = CreateFrame("ScrollFrame", nil, tree)
    end

    scroll:SetPoint("TOPLEFT", tree, "TOPLEFT", 6, -6)
    scroll:SetPoint("BOTTOMRIGHT", tree, "BOTTOMRIGHT", -SCROLLBAR_W - 2, BOTTOM_H + 2)
    local holder = CreateFrame("Frame", nil, scroll)
    holder:SetSize(1, 1)
    scroll:SetScrollChild(holder)
    local canvas = CreateFrame("Frame", nil, holder)
    canvas:SetPoint("TOPLEFT", holder, "TOPLEFT", 0, 0)
    canvas:SetSize(1, 1)
    local listHolder = CreateFrame("Frame", nil, scroll)
    listHolder:SetSize(1, 1)
    listHolder:Hide()
    local detail = nil
    local widgetPane = nil
    if minimal then
        local vbar = CreateFrame("EventFrame", nil, tree, "MinimalScrollBar")
        vbar:SetPoint("TOPLEFT", scroll, "TOPRIGHT", 5, 0)
        vbar:SetPoint("BOTTOMLEFT", scroll, "BOTTOMRIGHT", 5, 6)
        ScrollUtil.InitScrollFrameWithScrollBar(scroll, vbar)
        tree.vbar = vbar
    end

    tree.zoom = 1
    local SetZoom = nil
    local zoomSlider = nil
    local zoomIcon = nil
    local legendButton = not tree.compact and CreateLegend(tree, tree) or nil
    local viewSwitch = not tree.compact and CreateViewSwitch(tree, function(mode) tree:SetViewMode(mode) end) or nil
    tree.viewSwitch = viewSwitch
    if viewSwitch ~= nil then
        local routeBtn = AzerothCompendium:CreateMenuButton(nil, tree)
        routeBtn:SetHeight(BOTTOM_H - 2)
        routeBtn:SetPoint("LEFT", viewSwitch, "RIGHT", 8, 0)
        routeBtn:SetNormalFontObject("GameFontNormalSmall")
        routeBtn:SetHighlightFontObject("GameFontHighlightSmall")
        routeBtn:SetText(AzerothCompendium:Trans("LID_QR_START"))
        routeBtn:SetWidth(max(86, (routeBtn:GetFontString() and routeBtn:GetFontString():GetStringWidth() or 70) + 18))
        routeBtn:SetScript("OnClick", function()
            if AzerothCompendium.QuestRoute ~= nil and tree.instance ~= nil then
                AzerothCompendium.QuestRoute:Start(tree.instance, "auto")
            end
        end)

        routeBtn:SetScript("OnEnter", function(sel)
            GameTooltip:SetOwner(sel, "ANCHOR_TOP")
            GameTooltip:SetText(AzerothCompendium:Trans("LID_QR_START"), 1, 0.82, 0)
            GameTooltip:AddLine(AzerothCompendium:Trans("LID_QR_STARTDESC"), 0.85, 0.85, 0.85, true)
            GameTooltip:Show()
        end)

        routeBtn:SetScript("OnLeave", function() AzerothCompendium:HideGameTooltip() end)
        routeBtn:SetShown(AzerothCompendium.QuestRoute ~= nil and AzerothCompendium.QuestRoute:IsEnabled())
        tree.routeButton = routeBtn
        AzerothCompendium.questRouteButtons = AzerothCompendium.questRouteButtons or {}
        tinsert(AzerothCompendium.questRouteButtons, routeBtn)
        if AzerothCompendium.UpdateQuestRouteButtons == nil then
            function AzerothCompendium:UpdateQuestRouteButtons()
                local on = AzerothCompendium.QuestRoute ~= nil and AzerothCompendium.QuestRoute:IsEnabled()
                for _, b in ipairs(AzerothCompendium.questRouteButtons or {}) do
                    b:SetShown(on)
                end
            end
        end
    end
    local hbar = nil
    local function SetHScroll(value)
        scroll:SetHorizontalScroll(ClampScroll(scroll, true, value))
        if hbar then hbar:Sync() end
    end

    local function UpdateHBar()
        if hbar then hbar:Sync() end
        local vbar = tree.vbar or scroll.ScrollBar
        if vbar then vbar:SetShown(tree.viewMode ~= "widget" and GetScrollRange(scroll, false) > 0) end
    end

    if scroll.HookScript then scroll:HookScript("OnScrollRangeChanged", UpdateHBar) end
    tree:HookScript("OnShow", UpdateHBar)
    SetZoom = function(zoom)
        zoom = min(ZOOM_MAX, max(ZOOM_MIN, zoom))
        if math.abs(zoom - tree.zoom) < 0.001 then return end
        local cx = (scroll:GetWidth() or 0) / 2
        local cy = (scroll:GetHeight() or 0) / 2
        local contentX = (scroll:GetHorizontalScroll() + cx) / tree.zoom
        local contentY = (scroll:GetVerticalScroll() + cy) / tree.zoom
        tree.zoom = zoom
        canvas:SetScale(zoom)
        tree:Layout()
        SetHScroll(contentX * zoom - cx)
        scroll:SetVerticalScroll(ClampScroll(scroll, false, contentY * zoom - cy))
        UpdateHBar()
    end

    scroll:EnableMouseWheel(true)
    scroll:SetScript("OnMouseWheel", function(sel, delta)
        if IsShiftKeyDown and IsShiftKeyDown() then
            SetHScroll(sel:GetHorizontalScroll() - delta * WHEEL_STEP)
        else
            sel:SetVerticalScroll(ClampScroll(sel, false, sel:GetVerticalScroll() - delta * WHEEL_STEP))
        end
    end)


    function tree:StartDrag(mouseButton)
        self.dragMoved = false
        if mouseButton ~= "LeftButton" then return end
        local x, y = GetCursorPosition()
        local scale = scroll:GetEffectiveScale()
        self.drag = {
            x = x / scale,
            y = y / scale,
            h = scroll:GetHorizontalScroll(),
            v = scroll:GetVerticalScroll()
        }
        self:SetScript("OnUpdate", self.OnDragUpdate)
    end

    function tree:StopDrag()
        self.drag = nil
        self:SetScript("OnUpdate", nil)
    end

    scroll:EnableMouse(true)
    scroll:SetScript("OnMouseDown", function(_, mouseButton) tree:StartDrag(mouseButton) end)
    scroll:SetScript("OnMouseUp", function() tree:StopDrag() end)
    tree:SetScript("OnHide", function() tree:StopDrag() end)
    function tree.OnDragUpdate(sel)
        local drag = sel.drag
        if drag == nil or IsMouseButtonDown and not IsMouseButtonDown("LeftButton") then
            sel:StopDrag()

            return
        end

        local x, y = GetCursorPosition()
        local scale = scroll:GetEffectiveScale()
        local dx = x / scale - drag.x
        local dy = y / scale - drag.y
        if not sel.dragMoved and math.abs(dx) < DRAG_THRESHOLD and math.abs(dy) < DRAG_THRESHOLD then return end
        sel.dragMoved = true
        SetHScroll(drag.h - dx)
        scroll:SetVerticalScroll(ClampScroll(scroll, false, drag.v + dy))
    end

    local lineLayer = CreateFrame("Frame", nil, canvas)
    lineLayer:SetAllPoints(canvas)
    tree.scroll = scroll
    tree.canvas = canvas
    tree.lineLayer = lineLayer
    tree.nodes = {}
    tree.lines = {}
    tree.graph = {}
    tree.boxes = {}
    tree.boxTops = {}
    tree.collapseOverride = {}

    function tree:UpdateBoxTitle(section)
        local box = self.boxes[section]
        if box == nil then return end
        local text = GetSectionTitle(section, self.graph)
        local progress = box.progress
        if progress and progress.total > 0 then
            local finished = progress.done >= progress.total
            if finished then text = format("|T%s:%d|t ", STATUS_ICON.complete[1], STATUS_ICON_SIZE) .. text end
            text = text .. format("  %s%d/%d|r", finished and "|cff66e666" or "|cffa0a0a0", progress.done, progress.total)
        elseif progress then
            text = format("|T%s:%d|t ", STATUS_ICON.complete[1], STATUS_ICON_SIZE) .. text
        end

        box.title:SetText(text)
    end

    tree.empty = tree:CreateFontString(nil, "ARTWORK", "GameFontDisableLarge")
    tree.empty:SetPoint("CENTER", tree, "CENTER", 0, 0)
    tree.empty:SetText(AzerothCompendium:Trans("LID_NOENTRIES"))
    tree.empty:Hide()
    tree.hint = tree:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    tree.hint:Hide()
    local function ApplyHintLayout(modern)
        tree.hint:ClearAllPoints()
        if hbar and viewSwitch and legendButton then
            hbar:ClearAllPoints()
            hbar:SetPoint("LEFT", viewSwitch, "RIGHT", 10, 0)
            if modern then
                tree.hint:SetPoint("RIGHT", legendButton, "LEFT", -12, 0)
                hbar:SetPoint("RIGHT", tree.hint, "LEFT", -10, 0)
            else
                tree.hint:SetPoint("BOTTOMRIGHT", scroll, "BOTTOMRIGHT", -4, 4)
                hbar:SetPoint("RIGHT", legendButton, "LEFT", -10, 0)
            end
        elseif modern and legendButton then
            tree.hint:SetPoint("RIGHT", legendButton, "LEFT", -12, 0)
        else
            tree.hint:SetPoint("BOTTOMRIGHT", scroll, "BOTTOMRIGHT", -4, 4)
        end
    end

    local function EnsureDetail()
        if detail ~= nil or tree.compact then return detail end
        detail = CreateQuestDetail(tree)
        detail:SetPoint("TOPRIGHT", tree, "TOPRIGHT", -6, -6)
        detail:SetPoint("BOTTOMRIGHT", tree, "BOTTOMRIGHT", -6, BOTTOM_H + 2)
        detail:SetWidth(DETAIL_MIN_W)
        detail:Hide()
        tree.detail = detail
        if AzerothCompendium.Theme and AzerothCompendium.Theme.QueueRefresh then AzerothCompendium.Theme:QueueRefresh() end
        return detail
    end

    local function EnsureWidgetPane()
        if widgetPane ~= nil or tree.compact then return widgetPane end
        if AzerothCompendium.QuestWidget == nil or AzerothCompendium.QuestWidget.CreateEmbeddedView == nil then return nil end
        widgetPane = AzerothCompendium.QuestWidget:CreateEmbeddedView(tree, function() return tree.instance end)
        if widgetPane then
            widgetPane:SetPoint("TOPLEFT", tree, "TOPLEFT", 6, -6)
            widgetPane:SetPoint("BOTTOMRIGHT", tree, "BOTTOMRIGHT", -6, BOTTOM_H + 2)
            widgetPane:Hide()
            if AzerothCompendium.Theme and AzerothCompendium.Theme.QueueRefresh then AzerothCompendium.Theme:QueueRefresh() end
        end
        return widgetPane
    end

    local function EnsureSectionBox(section)
        local box = tree.boxes[section]
        if box ~= nil then return box end
        box = CreateBox(canvas, GetSectionTitle(section, tree.graph), tree)
        box.section = section
        box.empty:SetText(GetSectionEmptyText(section))
        box.header:SetScript("OnMouseDown", function(_, mouseButton) tree:StartDrag(mouseButton) end)
        box.header:SetScript("OnMouseUp", function() tree:StopDrag() end)
        box.header:SetScript("OnClick", function()
            if tree.dragMoved or not box.collapsible then return end
            tree.collapseOverride[section] = not box.collapsed
            tree:Layout()
        end)
        tree.boxes[section] = box
        if AzerothCompendium.Theme and AzerothCompendium.Theme.QueueRefresh then AzerothCompendium.Theme:QueueRefresh() end

        return box
    end

    local function EnsureTreeControls()
        if tree.compact then return end
        local created = false
        if zoomSlider == nil then
            created = true
            zoomSlider = CreateZoomSlider(tree, function(value)
                if SetZoom then SetZoom(floor(value / ZOOM_BAR_STEP + 0.5) * ZOOM_BAR_STEP / 100) end
            end)
            zoomIcon = tree:CreateTexture(nil, "ARTWORK")
            zoomIcon:SetTexture("Interface\\Common\\UI-Searchbox-Icon")
            zoomIcon:SetSize(HBAR_H, HBAR_H)
            zoomIcon:SetPoint("RIGHT", zoomSlider, "LEFT", -2, 0)
            tree.zoomBar = zoomSlider
            hbar = CreateHBar(tree, scroll, viewSwitch, legendButton)
            tree.hbar = hbar
            hbar:HookScript("OnSizeChanged", UpdateHBar)
            ApplyHintLayout(AzerothCompendium.Theme:IsModern())
        end

        if #tree.boxes == 0 then
            created = true
            for section = 1, SECTION_COUNT do
                EnsureSectionBox(section)
            end

            tree.keyLine = CreateKeyLine(tree.boxes[1], tree)
            tree.multiRunTip = CreateMultiRunTip(tree.boxes[3], tree)
            tree.topBox = tree.boxes[1]
        end

        if created and AzerothCompendium.Theme and AzerothCompendium.Theme.QueueRefresh then AzerothCompendium.Theme:QueueRefresh() end
    end

    AzerothCompendium:AddLayout(tree.hint, ApplyHintLayout)
    AzerothCompendium:OnLanguage(function()
        for section = 1, #tree.boxes do
            if tree.boxes[section] then
                tree:UpdateBoxTitle(section)
                tree.boxes[section].empty:SetText(GetSectionEmptyText(section))
            end
        end

        if tree.multiRunTip then tree.multiRunTip.text:SetText(AzerothCompendium:Trans("LID_QUESTTREEMULTIRUNTIP")) end
        tree.empty:SetText(AzerothCompendium:Trans("LID_NOENTRIES"))
        tree.hint:SetText(AzerothCompendium:Trans("LID_QUESTTREESCROLL"))
    end)
    local lineCount = 0
    local function AddLine(x, y, width, height, r, g, b, a)
        lineCount = lineCount + 1
        local line = tree.lines[lineCount]
        if line == nil then
            line = lineLayer:CreateTexture(nil, "ARTWORK")
            tree.lines[lineCount] = line
        end

        line:ClearAllPoints()
        line:SetPoint("TOPLEFT", canvas, "TOPLEFT", x, -y)
        line:SetSize(max(1, width), max(1, height))
        line:SetColorTexture(r, g, b, a)
        line:Show()
    end

    local function EdgeColor(parentNode, childNode)
        if IsNodeDone(parentNode) then return 0.2, 0.75, 0.2, 0.85, 3 end
        if parentNode.id == childNode.id then return 0.35, 0.65, 1, 0.9, 2 end

        return 0.55, 0.55, 0.58, 0.8, 1
    end

    local function AddArrow(cx, tipY, dirY, r, g, b, a)
        for step = 1, 4 do
            local width = step * 2
            local y = dirY > 0 and (tipY - step) or (tipY + step - 1)
            AddLine(cx - step, y, width, 1, r, g, b, a)
        end
    end

    local function RenderAllEdges(graph, visibleSet, IsBoxVisible, nodeW, nodeH, rowStep, metrics, HeaderHeight, BoxHeight, rows)
        EdgeRouter.Render({
            tree = tree,
            visibleSet = visibleSet,
            IsBoxVisible = IsBoxVisible,
            nodeW = nodeW,
            nodeH = nodeH,
            rowStep = rowStep,
            metrics = metrics,
            HeaderHeight = HeaderHeight,
            BoxHeight = BoxHeight,
            rows = rows,
            sectionCount = GetGraphSectionCount(graph),
            half = LINE_W / 2,
            AddLine = AddLine,
            AddArrow = AddArrow,
            EdgeColor = EdgeColor,
            corridors = {},
            normalEdges = {},
            returnEdges = {},
            returnInEdges = {},
            returnOutEdges = {},
            risers = {}
        }, graph)
    end

    function tree:SetGraph(graph)
        self.graph = graph or {}
        local instID = self.instance and (self.instance.id or self.instance.name) or 0
        local graphKey = tostring(instID) .. ":" .. (self.graph[1] and self.graph[1].id or 0) .. ":" .. #self.graph
        if graphKey ~= self.graphKey then
            self.graphKey = graphKey
            self.collapseOverride = {}
            self.listCollapseOverride = {}
        end

        local keep = self.graphKey == self.lastScrollKey
        self.lastScrollKey = self.graphKey
        local hOffset = scroll:GetHorizontalScroll()
        local vOffset = scroll:GetVerticalScroll()
        self:Layout()
        SetHScroll(keep and hOffset or 0)
        scroll:SetVerticalScroll(keep and ClampScroll(scroll, false, vOffset) or 0)
    end

    tree.listRows = {}
    tree.listBoxes = {}
    tree.expanded = {}
    tree.listItems = {}
    function tree:GetListExpanded(create)
        if type(ACOTABPC) == "table" then
            if type(ACOTABPC.QUESTLISTEXPANDED) ~= "table" then
                if not create then return nil end
                ACOTABPC.QUESTLISTEXPANDED = {}
            end

            return ACOTABPC.QUESTLISTEXPANDED
        end

        return self.expanded
    end

    function tree:ToggleListKey(key)
        if key == nil then return end
        if type(key) == "string" and key:sub(-5) == ":next" then
            local nextExpanded = self:GetListExpanded(true)
            nextExpanded[key] = nextExpanded[key] ~= true or nil
            self:Layout()
            return
        end

        local item = FindListItem(self.listItems, key)
        if item == nil then return end
        local expanded = self:GetListExpanded(true)
        local open = self.viewMode == "flow" and ListBox.IsFlowOpen(item, expanded) or self.viewMode ~= "flow" and expanded[key] == true
        if self.viewMode == "flow" then
            expanded[key] = not open
        elseif open then
            expanded[key] = nil
        else
            expanded[key] = true
        end

        self:Layout()
    end

    tree.listCollapseOverride = {}
    function tree:ToggleListSection(section)
        if section == nil then return end
        for _, row in ipairs(self.listRows) do
            if row:IsShown() and row.kind == "header" and row.section == section then
                self.listCollapseOverride[section] = not row.collapsed
                break
            end
        end

        self:Layout()
    end

    function tree:SelectListKey(key)
        self.selectedKey = key
        if AzerothCompendium.ClearCompendiumSearch and AzerothCompendium:ClearCompendiumSearch() then return end
        self:Layout()
    end

    function tree:LayoutList()
        if not self.compact then EnsureDetail() end
        local graph = self.graph
        local attunement = graph.attunement
        local chains = self.viewMode == "chains" or self.viewMode == "flow"
        local items = chains and BuildChainList(graph) or BuildListTree(graph)
        self.listItems = items
        local treeW = floor((self:GetWidth() or 0) + 0.5)
        local narrow = treeW < 640
        local listW
        if self.compact then
            listW = treeW - 6 - SCROLLBAR_W
        elseif narrow ~= self.listNarrow then
            self.listNarrow = narrow
            detail:ClearAllPoints()
            detail:SetPoint("BOTTOMRIGHT", self, "BOTTOMRIGHT", -6, BOTTOM_H + 2)
            scroll:ClearAllPoints()
            scroll:SetPoint("TOPLEFT", self, "TOPLEFT", 6, -6)
            if narrow then
                detail:SetPoint("BOTTOMLEFT", self, "BOTTOMLEFT", 6, BOTTOM_H + 2)
                scroll:SetPoint("BOTTOMRIGHT", detail, "TOPRIGHT", -SCROLLBAR_W - 6, 4)
            else
                detail:SetPoint("TOPRIGHT", self, "TOPRIGHT", -6, -6)
                scroll:SetPoint("BOTTOMRIGHT", detail, "BOTTOMLEFT", -SCROLLBAR_W - 6, 0)
            end
        end

        if self.compact then
            if detail then detail:Hide() end
        elseif narrow then
            detail:SetHeight(max(1, floor(self:GetHeight() * 0.45)))
            listW = treeW - 18 - SCROLLBAR_W
        else
            local detailW = max(DETAIL_MIN_W, floor(treeW * DETAIL_RATIO))
            detail:SetWidth(detailW)
            listW = treeW - 18 - SCROLLBAR_W - detailW
        end

        local sectionCount = GetGraphSectionCount(graph)
        local maxRun = GetGraphMaxRun(graph)
        local activeSection = 0
        local firstActive = items[1]
        if chains then
            local found, firstOpen
            for _, item in ipairs(items) do
                for _, child in ipairs(item.children) do
                    local status = GetQuestStatus(child.node.id, child.node)
                    if found == nil and (status == "active" or status == "ready") then found = child end
                    if firstOpen == nil and status ~= "complete" and status ~= "skipped" then firstOpen = child end
                end
            end

            firstActive = found or firstOpen or items[1] and items[1].children[1]
        else
            for section = 1, sectionCount do
                local progress = items.progress[section]
                local optionalSection = section == 1 and attunement ~= nil and attunement.optional == true
                if not optionalSection and progress and progress.done < progress.total then
                    activeSection = section
                    break
                end
            end

            for _, item in ipairs(items) do
                if item.section == activeSection then
                    firstActive = item
                    break
                end
            end
        end

        local selected = self.selectedKey and FindListItem(items, self.selectedKey)
        selected = selected or self.selectedQuestID and FindListPath(items, self.selectedQuestID, {}) or firstActive
        self.selectedKey = selected and selected.key or nil
        self.selectedQuestID = selected and selected.node.id or nil
        local entries = {}
        self.empty:SetShown(#items == 0 and attunement == nil)
        if attunement and attunement.key and attunement.opens == nil then
            tinsert(entries, {kind = "key", attunement = attunement, depth = 0})
        end

        if activeSection ~= self.listActiveSection then
            self.listActiveSection = activeSection
            self.listCollapseOverride = {}
        end

        local expanded = self:GetListExpanded()
        if self.viewMode == "flow" then
            ListBox.SetFlowWidth(max(1, listW) - 2 * (ListBox.marginX + ListBox.padX))
            ListBox.FlattenFlow(items, expanded, entries, self.compact, not self.compact and type(ACOTABPC) == "table" and ACOTABPC.QUESTHIDELOCKED == true)
        elseif chains then
            ListBox.FlattenChains(items, expanded, entries)
        elseif #items > 0 or attunement ~= nil then
            local bySection = {}
            for _, item in ipairs(items) do
                bySection[item.section] = bySection[item.section] or {}
                tinsert(bySection[item.section], item)
            end

            for section = 1, sectionCount do
                local sectionItems = bySection[section]
                if sectionItems or (section > 1 and section <= SECTION_COUNT) then
                    local progress = items.progress[section]
                    local collapsible = sectionItems ~= nil
                    local collapsed = false
                    if collapsible then
                        collapsed = self.listCollapseOverride[section]
                        if collapsed == nil then
                            if section == 1 and attunement ~= nil and attunement.optional == true then
                                collapsed = progress ~= nil and progress.done >= progress.total
                            else
                                collapsed = section ~= activeSection
                            end
                        end
                    end

                    tinsert(entries, {kind = "header", section = section, progress = progress, depth = 0, height = LIST_HEADER_H, gap = #entries > 0 and LIST_HEADER_GAP or 0, collapsible = collapsible, collapsed = collapsed})
                    if sectionItems == nil then
                        tinsert(entries, {kind = "empty", section = section, depth = 0})
                    elseif not collapsed then
                        if section == 3 and maxRun >= 2 then
                            tinsert(entries, {kind = "tip", section = section, depth = 0, height = LIST_ROW_H + 2})
                        end
                        FlattenList(sectionItems, 0, expanded, entries)
                    end
                end
            end
        end

        if attunement and attunement.key and attunement.opens ~= nil then
            tinsert(entries, {kind = "key", attunement = attunement, depth = 0, gap = #entries > 0 and ListBox.gap or 0})
        end

        local baseLevel = listHolder:GetFrameLevel() or 0
        local width = max(1, listW)
        local boxWidth = max(1, width - 2 * ListBox.marginX)
        local boxRowX = ListBox.marginX + ListBox.padX
        local boxRowWidth = max(1, width - 2 * boxRowX)
        local listY = 0
        local boxCount = 0
        local activeBoxTop = nil
        local boxGap = self.viewMode == "flow" and ListBox.flow.boxGap or ListBox.gap
        for index, entry in ipairs(entries) do
            local row = self.listRows[index]
            if row == nil then
                row = CreateListRow(listHolder, self)
                self.listRows[index] = row
            end

            listY = listY + (entry.gap or 0)
            if entry.boxStart then
                listY = listY + (boxCount > 0 and boxGap or ListBox.gap)
                activeBoxTop = listY
                listY = listY + ListBox.padY
            end

            row.listY = listY
            row:ClearAllPoints()
            if entry.box then
                row:SetPoint("TOPLEFT", listHolder, "TOPLEFT", boxRowX, -listY)
                row:SetWidth(boxRowWidth)
            else
                row:SetPoint("TOPLEFT", listHolder, "TOPLEFT", 0, -listY)
                row:SetWidth(width)
            end

            row:SetFrameLevel(baseLevel + 2)
            UpdateListRow(row, entry, index, expanded, self.selectedKey)
            listY = listY + (entry.height or LIST_ROW_H)
            if entry.boxEnd and activeBoxTop ~= nil then
                listY = listY + ListBox.padY
                boxCount = boxCount + 1
                local box = self.listBoxes[boxCount]
                if box == nil then
                    box = ListBox.Create(listHolder)
                    self.listBoxes[boxCount] = box
                end

                box:ClearAllPoints()
                box:SetPoint("TOPLEFT", listHolder, "TOPLEFT", ListBox.marginX, -activeBoxTop)
                box:SetSize(boxWidth, max(1, listY - activeBoxTop))
                box:SetFrameLevel(baseLevel + 1)
                ListBox.Update(box, entry.box.state)
                box:Show()
                activeBoxTop = nil
            end
        end

        if boxCount > 0 then listY = listY + ListBox.gap end
        if detail and not self.compact then detail:SetNode(selected and selected.node or nil) end

        for index = #entries + 1, #self.listRows do
            self.listRows[index]:Hide()
        end

        for index = boxCount + 1, #self.listBoxes do
            self.listBoxes[index]:Hide()
        end

        listHolder:SetSize(width, max(1, listY))
        self.hint:Hide()
        if scroll.UpdateScrollChildRect then scroll:UpdateScrollChildRect() end
        SetHScroll(0)
        scroll:SetVerticalScroll(ClampScroll(scroll, false, scroll:GetVerticalScroll()))
        UpdateHBar()
    end

    function tree:SetViewMode(mode, skipLayout)
        if self.compact then mode = "flow" end
        local hasWidget = not self.compact and AzerothCompendium.QuestWidget ~= nil and AzerothCompendium.QuestWidget.CreateEmbeddedView ~= nil
        if mode ~= "list" and mode ~= "chains" and mode ~= "flow" and (mode ~= "widget" or not hasWidget) then mode = "tree" end
        if not self.compact then AzerothCompendium:SetConfig("QUESTVIEW", mode) end
        self.viewMode = mode
        local list = mode == "list" or mode == "chains" or mode == "flow"
        local widget = mode == "widget"
        local isTree = mode == "tree"
        if list and not self.compact then EnsureDetail() end
        if widget then EnsureWidgetPane() end
        if isTree then EnsureTreeControls() end
        scroll:SetShown(not widget)
        if self.vbar then self.vbar:SetShown(not widget and GetScrollRange(scroll, false) > 0) end
        if widgetPane then widgetPane:SetShown(widget) end
        holder:SetShown(isTree)
        listHolder:SetShown(list)
        if detail then detail:SetShown(list and not self.compact) end
        self.listNarrow = nil
        if not widget then
            scroll:ClearAllPoints()
            if self.compact then
                scroll:SetPoint("TOPLEFT", tree, "TOPLEFT", 0, 0)
                scroll:SetPoint("BOTTOMRIGHT", tree, "BOTTOMRIGHT", -SCROLLBAR_W - 2, 0)
            elseif list then
                scroll:SetPoint("TOPLEFT", tree, "TOPLEFT", 6, -6)
                scroll:SetPoint("BOTTOMRIGHT", detail, "BOTTOMLEFT", -SCROLLBAR_W - 6, 0)
            else
                scroll:SetPoint("TOPLEFT", tree, "TOPLEFT", 6, -6)
                scroll:SetPoint("BOTTOMRIGHT", tree, "BOTTOMRIGHT", -SCROLLBAR_W - 2, BOTTOM_H + 2)
            end

            scroll:SetScrollChild(list and listHolder or holder)
        else
            if hbar then hbar:Hide() end
            self.hint:Hide()
        end

        if zoomSlider then zoomSlider:SetShown(isTree) end
        if zoomIcon then zoomIcon:SetShown(isTree) end
        if hbar and not isTree then hbar:Hide() end
        if legendButton then
            legendButton:ClearAllPoints()
            if not isTree then
                legendButton:SetPoint("RIGHT", tree, "BOTTOMRIGHT", -8, BOTTOM_H / 2)
            elseif zoomIcon then
                legendButton:SetPoint("RIGHT", zoomIcon, "LEFT", -8, 0)
            end
        end
        if viewSwitch then viewSwitch:SetMode(mode) end

        if not skipLayout then self:Layout() end
        if not widget then
            SetHScroll(0)
            scroll:SetVerticalScroll(0)
        end

        if self.onViewModeChanged then self.onViewModeChanged(mode) end
    end

    function tree:Layout()
        if self.viewMode == "widget" then
            if EnsureWidgetPane() then widgetPane:Refresh() end

            return
        end

        if self.viewMode == "list" or self.viewMode == "chains" or self.viewMode == "flow" then return self:LayoutList() end
        EnsureTreeControls()
        local graph = self.graph
        local sectionCount = GetGraphSectionCount(graph)
        local maxRun = GetGraphMaxRun(graph)
        for section = 1, sectionCount do
            EnsureSectionBox(section)
        end

        lineCount = 0
        local baseLevel = canvas:GetFrameLevel() or 0
        for _, box in ipairs(self.boxes) do
            box:SetFrameLevel(baseLevel + 1)
        end
        lineLayer:SetFrameLevel(baseLevel + 2)
        local metrics = GetTreeMetrics()
        local pad = metrics.pad
        local gapX = metrics.gapX
        local gapY = metrics.gapY
        local headerH = metrics.headerH
        local boxGap = metrics.boxGap
        local viewW = (scroll:GetWidth() or 0) / self.zoom
        if viewW <= 0 then viewW = metrics.minW + 2 * pad end
        local attunement = graph.attunement
        local keySection = attunement ~= nil and attunement.key ~= nil and (attunement.opens ~= nil and 3 or 1) or nil

        for _, box in ipairs(self.boxes) do
            box.progress = {done = 0, total = 0}
        end

        local hasInside = GraphHasInside(graph)
        for _, node in ipairs(graph) do
            local progress = self.boxes[node.section] and self.boxes[node.section].progress
            if progress and not IsExcludedFromSectionProgress(node, node.section, hasInside) then
                progress.total = progress.total + 1
                if GetQuestStatus(node.id, node) == "complete" then progress.done = progress.done + 1 end
            end
        end

        ComputeLayers(graph)
        local components = BuildComponents(graph)
        local connected = {}
        local loose = {}
        for _, component in ipairs(components) do
            ArrangeComponent(component, sectionCount)
            if component.hasTop then
                tinsert(connected, component)
            else
                tinsert(loose, component)
            end
        end

        local totalCols = 0
        local rows = {}
        for section = 1, sectionCount do
            rows[section] = 0
        end

        for _, list in ipairs({connected, loose}) do
            for _, component in ipairs(list) do
                component.col = totalCols
                totalCols = totalCols + component.width
                for section = 1, sectionCount do
                    rows[section] = max(rows[section], component.layers[section] or 0)
                end
            end
        end

        local function IsBoxVisible(section)
            if section > sectionCount then return false end
            if section == 1 then return attunement ~= nil and attunement.opens == nil end
            if section > SECTION_COUNT then return (rows[section] or 0) > 0 end

            return true
        end

        local activeSection = 0
        for section = 1, sectionCount do
            local progress = self.boxes[section].progress
            local optionalSection = section == 1 and attunement ~= nil and attunement.optional == true
            if not optionalSection and IsBoxVisible(section) and progress.done < progress.total then
                activeSection = section
                break
            end
        end

        if activeSection ~= self.activeSection then
            self.activeSection = activeSection
            self.collapseOverride = {}
        end

        local expandAll = type(ACOTABPC) == "table" and ACOTABPC.QUESTTREEEXPANDALL == true
        for section = 1, sectionCount do
            local box = self.boxes[section]
            box.collapsible = box.progress.total > 0 or (rows[section] or 0) > 0
            box.collapsed = false
            if box.collapsible then
                local override = self.collapseOverride[section]
                if override == nil then
                    if section == 1 and attunement ~= nil and attunement.optional == true then
                        override = not expandAll and box.progress.done >= box.progress.total
                    else
                        override = not expandAll and section ~= activeSection
                    end
                end
                box.collapsed = override
            end
        end

        local visibleSet = {}
        for _, node in ipairs(graph) do
            node.x = nil
            node.y = nil
            local box = self.boxes[node.section]
            if not (box and box.collapsed) then visibleSet[node] = true end
        end

        local viewCols = max(1, floor((viewW - 2 * pad + gapX) / (metrics.minW + gapX)))
        local cols = max(viewCols, totalCols)
        local nodeW = metrics.minW
        if cols == viewCols then nodeW = max(metrics.minW, min(metrics.maxW, floor((viewW - 2 * pad - (cols - 1) * gapX) / cols))) end
        local nodeH = 0
        for _, node in ipairs(graph) do
            node.h = GetNodeHeight(node, metrics, nodeW, self)
            nodeH = max(nodeH, node.h)
        end

        local rowStep = nodeH + gapY
        local colStep = nodeW + gapX
        local showMultiRunTip = maxRun >= 2 and (rows[3] or 0) > 0 and not self.boxes[3].collapsed
        local function HeaderHeight(section)
            local h = headerH
            if section == keySection and not self.boxes[section].collapsed then h = h + KEY_LINE_H end
            if section == 3 and showMultiRunTip then h = h + KEY_LINE_H end

            return h
        end

        local function BoxHeight(section, count)
            if self.boxes[section].collapsed then return headerH end
            if count <= 0 then
                if section == 1 then return HeaderHeight(section) + 4 end

                return HeaderHeight(section) + EMPTY_H
            end

            return HeaderHeight(section) + pad + count * nodeH + (count - 1) * gapY + pad
        end

        local canvasW = max(viewW, 2 * pad + cols * nodeW + (cols - 1) * gapX)
        local canvasH = 0
        for section = 1, sectionCount do
            self.boxTops[section] = canvasH
            if IsBoxVisible(section) then canvasH = canvasH + BoxHeight(section, rows[section]) + boxGap end
        end

        canvasH = canvasH - boxGap
        self.bottomBoxTop = self.boxTops[3]
        for _, component in ipairs(components) do
            for _, node in ipairs(component.nodes) do
                node.x = pad + (component.col + node.column) * colStep
                if visibleSet[node] then
                    local row = node.layer
                    if node.section <= 2 then row = rows[node.section] - component.layers[node.section] + node.layer end
                    node.y = self.boxTops[node.section] + HeaderHeight(node.section) + pad + row * rowStep
                end
            end
        end

        UpdateKeyLine(self.keyLine, attunement, self.boxes[keySection or 1], headerH)
        if keySection and self.boxes[keySection].collapsed then self.keyLine:Hide() end
        if self.multiRunTip then
            if showMultiRunTip then
                local tipTop = headerH + (keySection == 3 and KEY_LINE_H or 0)
                if self.multiRunTip:GetParent() ~= self.boxes[3] then self.multiRunTip:SetParent(self.boxes[3]) end
                self.multiRunTip:ClearAllPoints()
                self.multiRunTip:SetPoint("TOPLEFT", self.boxes[3], "TOPLEFT", 10, -tipTop)
                self.multiRunTip:SetPoint("TOPRIGHT", self.boxes[3], "TOPRIGHT", -10, -tipTop)
                self.multiRunTip.text:SetText(AzerothCompendium:Trans("LID_QUESTTREEMULTIRUNTIP"))
                self.multiRunTip:Show()
            else
                self.multiRunTip:Hide()
            end
        end

        if #graph == 0 and attunement == nil then
            for _, box in ipairs(self.boxes) do
                box:Hide()
            end

            self.empty:Show()
            canvasH = 1
        else
            self.empty:Hide()
            for section, box in ipairs(self.boxes) do
                if section <= sectionCount and IsBoxVisible(section) then
                    self:UpdateBoxTitle(section)
                    box.header:SetHeight(headerH - 2)
                    box.header.toggle:SetTexture(box.collapsed and "Interface\\Buttons\\UI-PlusButton-Up" or "Interface\\Buttons\\UI-MinusButton-Up")
                    box.header.toggle:SetShown(box.collapsible)
                    box.title:SetPoint("LEFT", box.header, "LEFT", box.collapsible and 30 or 8, 0)
                    box:ClearAllPoints()
                    box:SetPoint("TOPLEFT", canvas, "TOPLEFT", 0, -self.boxTops[section])
                    box:SetSize(canvasW, BoxHeight(section, rows[section]))
                    box.empty:ClearAllPoints()
                    box.empty:SetPoint("TOPLEFT", box, "TOPLEFT", 10, -HeaderHeight(section) - 2)
                    if (rows[section] or 0) == 0 and section ~= 1 and not box.collapsed then box.empty:Show() else box.empty:Hide() end
                    box:Show()
                else
                    box:Hide()
                end
            end
        end

        for index, node in ipairs(graph) do
            local button = self.nodes[index]
            if button == nil then
                button = CreateNode(canvas, self)
                self.nodes[index] = button
            end

            button:SetFrameLevel(baseLevel + 3)
            if not visibleSet[node] then
                button.node = node
                button:Hide()
            else
                button:ClearAllPoints()
                button:SetPoint("TOPLEFT", canvas, "TOPLEFT", node.x, -node.y)
                UpdateNode(button, node, nodeW, metrics)
            end
        end

        RenderAllEdges(graph, visibleSet, IsBoxVisible, nodeW, nodeH, rowStep, metrics, HeaderHeight, BoxHeight, rows)

        for index = #graph + 1, #self.nodes do
            self.nodes[index]:Hide()
        end

        for index = lineCount + 1, #self.lines do
            self.lines[index]:Hide()
        end

        canvas:SetSize(canvasW, canvasH)
        holder:SetSize(canvasW * self.zoom, canvasH * self.zoom)
        if canvasW > viewW + 1 then self.hint:Show() else self.hint:Hide() end
        if scroll.UpdateScrollChildRect then scroll:UpdateScrollChildRect() end
        SetHScroll(scroll:GetHorizontalScroll())
        scroll:SetVerticalScroll(ClampScroll(scroll, false, scroll:GetVerticalScroll()))
        UpdateHBar()
    end

    function tree:FocusQuest(questID)
        if self.viewMode == "widget" then self:SetViewMode("list") end
        if self.viewMode == "list" or self.viewMode == "chains" or self.viewMode == "flow" then
            local path = {}
            local found = FindListPath(self.listItems, questID, path)
            if found then
                self.selectedKey = found.key
                if #path > 0 then
                    local expanded = self:GetListExpanded(true)
                    for _, key in ipairs(path) do
                        expanded[key] = true
                    end
                end

                if found.section then self.listCollapseOverride[found.section] = false end
                self:Layout()
                for _, row in ipairs(self.listRows) do
                    if row:IsShown() and (row.key == found.key or row.flowKeys and row.flowKeys[found.key]) then
                        scroll:SetVerticalScroll(ClampScroll(scroll, false, (row.listY or 0) + LIST_ROW_H / 2 - scroll:GetHeight() / 2))

                        return true
                    end
                end
            end

            return false
        end

        for index, node in ipairs(self.graph) do
            if node.id == questID then
                local nodeBox = self.boxes[node.section]
                if nodeBox and nodeBox.collapsed then
                    self.collapseOverride[node.section] = false
                    self:Layout()
                end

                local button = self.nodes[index]
                SetHScroll((node.x + button:GetWidth() / 2) * self.zoom - scroll:GetWidth() / 2)
                scroll:SetVerticalScroll(ClampScroll(scroll, false, (node.y + node.h / 2) * self.zoom - scroll:GetHeight() / 2))

                return true
            end
        end

        return false
    end

    function tree:SetQuestHighlight(questID)
        for _, button in ipairs(self.nodes) do
            if questID ~= nil and button:IsShown() and button.node and button.node.id == questID then
                button:LockHighlight()
            else
                button:UnlockHighlight()
            end
        end

        for _, row in ipairs(self.listRows) do
            if questID ~= nil and row:IsShown() and row.kind == "quest" and row.node.id == questID then
                row:LockHighlight()
            else
                row:UnlockHighlight()
            end
        end
    end

    function tree:Refresh()
        if self:IsShown() then self:Layout() end
    end

    tree:SetScript("OnSizeChanged", function(sel)
        if not sel:IsShown() then return end
        if C_Timer == nil then
            sel:Layout()
            return
        end
        if sel.layoutQueued then return end
        sel.layoutQueued = true
        local delay = 0
        if AzerothCompendium.liveResizing then delay = max(0, (sel.lastSizeLayout or 0) + 0.1 - GetTime()) end
        C_Timer.After(delay, function()
            sel.layoutQueued = false
            sel.lastSizeLayout = GetTime()
            if sel:IsShown() then sel:Layout() end
        end)
    end)
    tree:SetViewMode(AzerothCompendium:GetConfig("QUESTVIEW", "list"), true)
    if not ModernStyle.profiled then
        ModernStyle.profiled = true
        AzerothCompendium.ProfileTable("QuestTree.Spoiler", Spoiler)
        AzerothCompendium.ProfileTable("QuestTree.ModernStyle", ModernStyle)
        AzerothCompendium.ProfileTable("QuestTree.ListBox", ListBox)
    end
    AzerothCompendium.ProfileTable("QuestTree", tree)

    return tree
end
