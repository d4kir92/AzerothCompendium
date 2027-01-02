local _, AzerothCompendium = ...
local hooksecurefunc, _, CreateFrame = AzerothCompendium.TraceEnv("compendium")
local WIDTH = 860
local HEIGHT = 580
local MIN_WIDTH = 700
local MIN_HEIGHT = 400
local ROW_H = 22
local INSTANCE_ROW_H = ROW_H * 4
local BOSS_ROW_H = 54
local MEDIA_PATH = "Interface\\AddOns\\AzerothCompendium\\media\\"
local BOSS_PORTRAIT_FALLBACK = "Interface\\Icons\\INV_Misc_QuestionMark"
local TRASH_PORTRAIT = 133639
local ALL_PORTRAIT = 132594
local PORTRAIT_ICON_ZOOM = 0.05
local LOOT_ROW_H = 34
local WORLD_QUEST_ITEM_ROW_H = LOOT_ROW_H + 6
local INSTANCE_TYPE_ICON_SIZE = 16
local INSTANCE_TYPE_ATLAS_SIZE = 24
local INSTANCE_TYPE_ATLAS_INSET = 4
local INSTANCE_TYPE_ICON_OFFSET = 3
local INSTANCE_NAME_FONT_SIZE = 11
local INSTANCE_TYPE_TAGS = {
    ["dungeon"] = 81,
    ["raid"] = 62
}

local QUEST_COUNT_ICON = "Interface\\GossipFrame\\ActiveQuestIcon"
local TAB_ICONS = {
    ["map"] = {
        texture = "Interface\\AddOns\\AzerothCompendium\\media\\ui\\map"
    },
    ["bosses"] = {
        texture = "Interface\\TargetingFrame\\UI-RaidTargetingIcons",
        texCoords = {0.75, 1, 0.25, 0.5},
        scale = 0.75
    },
    ["quests"] = {
        texture = "Interface\\GossipFrame\\ActiveQuestIcon",
        texCoords = {0, 1, 0, 1},
        scale = 0.75
    },
    ["lfg"] = {
        texture = "Interface\\LFGFrame\\LFG-Eye",
        texCoords = {0, 0.125, 0, 0.25}
    },
    ["loot"] = {
        texture = "Interface\\Icons\\INV_Misc_Bag_08"
    },
    ["spells"] = {
        texture = "Interface\\Icons\\Spell_Nature_Lightning"
    },
    ["model"] = {
        texture = "Interface\\Icons\\INV_Misc_Head_Dragon_01"
    },
    ["reputation"] = {
        texture = "Interface\\Icons\\INV_Shirt_GuildTabard_01"
    }
}

local BOSS_PORTRAIT_SIZE = 34
local BOSS_PORTRAIT_X = 9
local BOSS_PORTRAIT_Y = 3
local BOSS_TEXT_GAP = 27
local DRAGON_SCALE = BOSS_PORTRAIT_SIZE / 64
local LEVEL_BADGE_SIZE = 16
local LEVEL_BADGE_FONT_SIZE = 9
local LEVEL_SKULL_MIN = 63
local BOSS_UNKNOWN_LEVEL = 1000
local DEFAULT_BOSS_RANK = 1
local LEVEL_BADGE_STYLE = {
    [0] = {
        ring = {0.55, 0.5, 0.4}
    },
    [1] = {
        ring = {0.95, 0.75, 0.25},
        dragon = "BossDragon-Elite"
    },
    [2] = {
        ring = {0.85, 0.87, 0.95},
        dragon = "BossDragon-Rare-Elite"
    },
    [3] = {
        ring = {0.95, 0.75, 0.25},
        dragon = "BossDragon-Elite"
    },
    [4] = {
        ring = {0.85, 0.87, 0.95},
        dragon = "BossDragon-Rare"
    }
}

local LOADSCREEN_CLASSIC = {
    aspect = 4 / 3,
    uSpan = 0.96,
    vSpanMax = 0.56,
    vCenter = 0.49
}

local LOADSCREEN_WIDE = {
    aspect = 2992 / 1684,
    uSpan = 1,
    vSpanMax = 0.66,
    vCenter = 0.5
}

local INSTANCE_COL_W = 200
local MIDDLE_COL_W = 240
local SCROLLBAR_W = 18
local SIDE_TAB_TOP = 62
local SIDE_TAB_GAP = 3
local MODEL_START_ROTATION = 0.4
local MODEL_ZOOM_MIN = 0.4
local MODEL_ZOOM_MAX = 4
local SCALE_MIN = 0.5
local SCALE_MAX = 1.5
local SCALE_STEP = 0.01
local compendium = nil
AzerothCompendium.ContentLayout = {
    left = 16,
    right = 16,
    top = 106,
    bottom = 36,
    columnGap = 14,
    tabHeight = 32,
    tabIconPadding = 8,
    tabGap = 1,
    tabOffset = -2,
    searchTop = 33,
    searchRight = 16,
    searchHeight = 20
}

AzerothCompendium.ContentLayoutModern = setmetatable({
    left = 10,
    right = 66,
    top = 76,
    bottom = 10,
    tabGap = 4,
    tabOffset = 4,
    railLeft = 190,
    sideRight = 8,
    sideTop = 40,
    headerY = -20,
    headerHeight = 28,
    continentWidth = 170,
    searchTop = 6,
    searchRight = 40,
    searchHeight = 28,
    searchWidth = 260
}, {
    __index = AzerothCompendium.ContentLayout
})

AzerothCompendium.LayoutEntries = {}
function AzerothCompendium:GetContentLayout()
    return self.Theme:IsModern() and self.ContentLayoutModern or self.ContentLayout
end

function AzerothCompendium:UpdateHeaderLeft()
    local title = compendium and self.Theme:GetTitleText(compendium)
    local width = title and title:GetStringWidth() or 0
    if width > 0 then self.ContentLayoutModern.railLeft = math.ceil(14 + 22 + 8 + width + 16) end
end

function AzerothCompendium:AddLayout(region, apply)
    self.LayoutEntries[region] = apply
    self:UpdateHeaderLeft()
    apply(self.Theme:IsModern())
end

function AzerothCompendium:ApplyCompendiumLayout()
    local modern = self.Theme:IsModern()
    self:UpdateHeaderLeft()
    for _, apply in pairs(self.LayoutEntries) do
        apply(modern)
    end

    if compendium == nil then return end
    self:RefreshModuleTabs()
    if compendium.updateInstanceSelection then compendium.updateInstanceSelection() end
end

function AzerothCompendium:AnchorContent(frame, leftAnchor)
    self:AddLayout(frame, function(modern)
        local layout = modern and self.ContentLayoutModern or self.ContentLayout
        frame:ClearAllPoints()
        if leftAnchor then
            frame:SetPoint("TOPLEFT", leftAnchor, "TOPRIGHT", layout.columnGap, 0)
        else
            frame:SetPoint("TOPLEFT", compendium, "TOPLEFT", layout.left, -layout.top)
        end

        frame:SetPoint("BOTTOMRIGHT", compendium, "BOTTOMRIGHT", -layout.right, layout.bottom)
    end)
end

function AzerothCompendium:AnchorContentTab(tab, content, previous, offset)
    self:AddLayout(tab, function(modern)
        local layout = modern and self.ContentLayoutModern or self.ContentLayout
        tab:ClearAllPoints()
        if offset and offset > 0 then
            tab:SetFrameLevel(content:GetFrameLevel() + 4)
            if tab.chrome then tab.chrome:SetFrameLevel(modern and content:GetFrameLevel() or max(0, content:GetFrameLevel() - 1)) end
        end
        if previous then
            tab:SetPoint("LEFT", previous, "RIGHT", layout.tabGap, 0)
        else
            tab:SetPoint("BOTTOMLEFT", content, "TOPLEFT", not modern and (offset or 20) or 0, layout.tabOffset)
        end
    end)
end

local selectedInstance = nil
local selectedBoss = nil
local validListKinds = {
    dashboard = true,
    dungeon = true,
    raid = true,
    pvp = true,
    faction = true,
    currencies = true,
    sets = true,
    allitems = true,
    worldquestitems = true,
    wishlist = true
}

local validMiddleKinds = {
    map = true,
    bosses = true,
    quests = true
}

local validDetailKinds = {
    loot = true,
    spells = true,
    model = true,
    quests = true
}

local listKind = "dashboard"
local middleKind = "map"
local detailKind = "loot"
local mapLevel = 1
local restoreInstanceKey = nil
local restoreBossKey = nil
local mapInstance = nil
local savedSearchText = ""
local searchText = ""
local navigationLoaded = false
local refreshPending = false
local FLAVOR_FOREVER = "forever"
local function Lower(text)
    if text == nil then return "" end
    return strlower(text)
end

local function LoadNavigationState()
    if navigationLoaded then return end
    navigationLoaded = true
    local navigation = type(ACOTABPC) == "table" and type(ACOTABPC["NAVIGATION"]) == "table" and ACOTABPC["NAVIGATION"] or {}
    listKind = validListKinds[navigation.listKind] and navigation.listKind or "dashboard"
    middleKind = validMiddleKinds[navigation.middleKind] and navigation.middleKind or "map"
    detailKind = validDetailKinds[navigation.detailKind] and navigation.detailKind or "loot"
    mapLevel = max(1, floor(tonumber(navigation.mapLevel) or 1))
    restoreInstanceKey = type(navigation.instance) == "string" and navigation.instance or nil
    restoreBossKey = type(navigation.boss) == "string" and navigation.boss or nil
    savedSearchText = type(navigation.search) == "string" and navigation.search or ""
    searchText = Lower(strtrim(savedSearchText))
end

local function Matches(text)
    if searchText == "" then return true end
    if text == nil then return false end
    return strfind(Lower(text), searchText, 1, true) ~= nil
end

local function IsClassicEra()
    return AzerothCompendium:GetFlavor() ~= FLAVOR_FOREVER
end

local function IsItemVisible(itemID)
    if AzerothCompendium:IsJunkItem(itemID) then return false end
    return not IsClassicEra() or not AzerothCompendium:IsForeverItem(itemID)
end

local allEntries = {}
local function GetLootCountCache()
    local flavor = AzerothCompendium:GetFlavor()
    local heroic = flavor == "tbc" and AzerothCompendium:IsHeroicSelected() and "1" or "0"
    local classFilter = AzerothCompendium:IsClassFilterOn() == true and "1" or "0"
    local junkRev = AzerothCompendium.PerfCache.junkRevision or 0
    local key = flavor .. ":" .. heroic .. ":" .. classFilter .. ":" .. junkRev
    if allEntries.countKey ~= key then
        allEntries.countKey = key
        allEntries.bossCounts = {}
        allEntries.allCounts = {}
        allEntries.recipeCounts = {}
    end
    return allEntries
end

local function HasVisibleLoot(boss)
    for _, entry in ipairs(AzerothCompendium:GetBossLoot(boss)) do
        if IsItemVisible(entry[1]) then return true end
    end
    return false
end

local function VisibleLootCount(boss)
    if boss == nil then return 0 end
    local cached = GetLootCountCache().bossCounts[boss]
    if cached ~= nil then return cached end
    local count = 0
    for _, entry in ipairs(AzerothCompendium:GetBossLoot(boss)) do
        if IsItemVisible(entry[1]) then count = count + 1 end
    end
    GetLootCountCache().bossCounts[boss] = count
    return count
end

local function HasAllRecipes(inst)
    if inst == nil then return false end
    for _, boss in ipairs(inst.bosses or {}) do
        if AzerothCompendium:IsBossForPlayer(boss) then
            for _, entry in ipairs(AzerothCompendium:GetBossLoot(boss)) do
                local itemID = entry[1]
                if (entry.itemClass or select(6, AzerothCompendium:GetItemInfoInstant(itemID))) == 9 and IsItemVisible(itemID) then return true end
            end
        end
    end
    return false
end

local function GetAllLootCount(inst, recipesOnly)
    if inst == nil then return 0 end
    local caches = GetLootCountCache()
    local cached = (recipesOnly and caches.recipeCounts or caches.allCounts)[inst]
    if cached ~= nil then return cached end
    local seen = {}
    local count = 0
    for _, boss in ipairs(inst.bosses or {}) do
        if AzerothCompendium:IsBossForPlayer(boss) then
            for _, entry in ipairs(AzerothCompendium:GetBossLoot(boss)) do
                local itemID = entry[1]
                if not seen[itemID] and (not recipesOnly or (entry.itemClass or select(6, AzerothCompendium:GetItemInfoInstant(itemID))) == 9) and IsItemVisible(itemID) then
                    seen[itemID] = true
                    count = count + 1
                end
            end
        end
    end
    local target = GetLootCountCache()
    local targetBucket = recipesOnly and target.recipeCounts or target.allCounts
    targetBucket[inst] = count
    return count
end

local function GetAllEntry(inst, recipes)
    if allEntries[inst] == nil then
        allEntries[inst] = {
            all = true
        }
    end
    local entry = allEntries[inst]
    if recipes then
        entry.recipesEntry = entry.recipesEntry or {
            all = true,
            recipes = true
        }
        return entry.recipesEntry
    end
    return entry
end

local function GetAllLoot(inst, countOnly, recipesOnly)
    local list = {}
    local seen = {}
    if inst == nil then return list end
    for _, boss in ipairs(inst.bosses or {}) do
        for _, entry in ipairs(AzerothCompendium:IsBossForPlayer(boss) and AzerothCompendium:GetBossLoot(boss) or {}) do
            local itemID = entry[1]
            if IsItemVisible(itemID) and (not recipesOnly or (entry.itemClass or select(6, AzerothCompendium:GetItemInfoInstant(itemID))) == 9) then
                local row = seen[itemID]
                if row == nil then
                    row = {
                        itemID,
                        entry[2],
                        mobs = {},
                        itemClass = entry.itemClass,
                        source = boss
                    }
                    seen[itemID] = row
                    tinsert(list, row)
                end

                if not countOnly and boss.trash and entry.mobs and #entry.mobs > 0 then
                    for _, mob in ipairs(entry.mobs) do
                        tinsert(row.mobs, {
                            name = mob.name,
                            npcs = mob.npcs or {},
                            model = mob.model,
                            classification = mob.classification,
                            chance = mob.chance,
                            level = mob.level,
                            boss = boss
                        })
                    end
                elseif not countOnly then
                    local npcID = boss.npcs and boss.npcs[1]
                    tinsert(row.mobs, {
                        name = AzerothCompendium:GetBossName(boss),
                        npcs = boss.npcs or {},
                        model = boss.model,
                        classification = boss.classification or npcID and AzerothCompendium.BOSSRANKS and AzerothCompendium.BOSSRANKS[npcID] or (not boss.trash and DEFAULT_BOSS_RANK or nil),
                        chance = entry[2],
                        level = AzerothCompendium:GetBossLevel(boss),
                        boss = boss
                    })
                end
            end
        end
    end
    return list
end

local function IsInstanceVisible(inst)
    if AzerothCompendium:IsForeverHiddenInstance(inst) then return false end
    if not IsClassicEra() then return true end
    if inst.forever then return false end
    if not AzerothCompendium:IsInstanceInFlavor(inst) then return false end
    if not inst.vendor then return true end
    for _, boss in ipairs(inst.bosses or {}) do
        if HasVisibleLoot(boss) then return true end
    end
    return false
end

local sharedLootIndexes = {}
local function GetSharedLootSources(itemID)
    local flavor = AzerothCompendium:GetFlavor()
    local sharedLootIndex = sharedLootIndexes[flavor]
    if sharedLootIndex == nil then
        sharedLootIndex = {}
        sharedLootIndexes[flavor] = sharedLootIndex
        for _, kind in ipairs({"dungeon", "raid"}) do
            for _, inst in ipairs(AzerothCompendium:GetInstances(kind)) do
                if not inst.vendor and IsInstanceVisible(inst) then
                    for _, boss in ipairs(inst.bosses or {}) do
                        if not boss.trash and AzerothCompendium:IsBossForPlayer(boss) then
                            local seen = {}
                            for _, drop in ipairs(boss.loot or {}) do
                                local id = drop[1]
                                if not seen[id] then
                                    seen[id] = true
                                    sharedLootIndex[id] = sharedLootIndex[id] or {}
                                    tinsert(sharedLootIndex[id], {
                                        kind = kind,
                                        inst = inst,
                                        boss = boss,
                                        chance = drop[2]
                                    })
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    return sharedLootIndex[itemID] or {}
end

local function BossMatches(boss)
    if searchText == "" then return true end
    if Matches(AzerothCompendium:GetBossName(boss)) then return true end
    if Matches(boss.name) then return true end
    for _, entry in ipairs(AzerothCompendium:GetBossLoot(boss)) do
        local name = AzerothCompendium:GetCachedItemNameLower(entry[1])
        if name ~= nil and strfind(name, searchText, 1, true) and IsItemVisible(entry[1]) then return true end
    end
    return false
end

local function QuestMatches(quest)
    if searchText == "" then return true end
    return Matches(AzerothCompendium:GetQuestName(quest))
end

local function InstanceMatches(inst)
    if searchText == "" then return true end
    if Matches(AzerothCompendium:GetInstanceName(inst)) then return true end
    if Matches(inst.name) then return true end
    if inst.currencyID and Matches(AzerothCompendium:GetCostCurrencyName(inst.currencyID)) then return true end
    for _, boss in ipairs(inst.bosses or {}) do
        if AzerothCompendium:IsBossForPlayer(boss) and BossMatches(boss) then return true end
    end

    for _, quest in ipairs(AzerothCompendium:GetInstanceQuests(inst)) do
        if QuestMatches(quest) then return true end
    end

    local attunement = AzerothCompendium:GetAttunement(inst)
    if attunement ~= nil then
        local function MatchesItem(itemID, fallback)
            if itemID == nil or not IsItemVisible(itemID) then return false end
            local name = AzerothCompendium:GetCachedItemNameLower(itemID)
            if name ~= nil and strfind(name, searchText, 1, true) then return true end
            return fallback ~= nil and Matches(fallback)
        end

        if MatchesItem(attunement.key) then return true end
        for _, step in ipairs(attunement.steps or {}) do
            if MatchesItem(step.item, step.fallbackName) then return true end
            if step.provides ~= nil and step.provides ~= step.item and MatchesItem(step.provides) then return true end
            if step.descKey and Matches(AzerothCompendium:Trans(step.descKey)) then return true end
        end
    end
    return false
end

local function HasModernScroll()
    if ScrollUtil == nil then return false end
    if ScrollUtil.InitScrollBoxWithScrollBar == nil then return false end
    if CreateScrollBoxLinearView == nil then return false end
    return AzerothCompendium:CheckTemplates("WowScrollBox, MinimalScrollBar")
end

local function AddContentBorder(frame)
    frame.contentBackground = frame:CreateTexture(nil, "BACKGROUND", nil, -8)
    AzerothCompendium.Theme:ApplyPageBackground(frame.contentBackground)
    frame.contentBackground:SetAllPoints(frame)
    AzerothCompendium.Theme.PageText:Register(frame)
    frame.border = frame:CreateTexture(nil, "BACKGROUND", nil, -7)
    TabSystemButtonArtMixinFallback.SetAtlasOrTexture(frame.border, "common-insideframe")
    frame.border:SetPoint("TOPLEFT", frame, "TOPLEFT", -4, 4)
    frame.border:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 4, -4)
end

local function CreateScroller(parent, rowHeight, initRow, padding, inset, virtual)
    padding = padding or 0
    local scroller = CreateFrame("Frame", nil, parent)
    AddContentBorder(scroller)
    if inset then
        scroller.borderOverlay = CreateFrame("Frame", nil, scroller)
        scroller.borderOverlay:SetAllPoints()
        scroller.borderOverlay:SetFrameLevel(scroller:GetFrameLevel() + 20)
        scroller.border:SetParent(scroller.borderOverlay)
        scroller.border:SetDrawLayer("OVERLAY", 7)
    end
    local rightInset = inset or 0
    inset = inset or padding
    scroller.rowHeight = rowHeight
    scroller.rowGap = padding
    scroller.initRow = initRow
    scroller.rows = {}
    scroller.data = {}
    local content = nil
    if not virtual and HasModernScroll() then
        local box = CreateFrame("Frame", nil, scroller, "WowScrollBox")
        box:SetPoint("TOPLEFT", scroller, "TOPLEFT", inset, -inset)
        box:SetPoint("BOTTOMRIGHT", scroller, "BOTTOMRIGHT", -SCROLLBAR_W - rightInset - 2, inset)
        local bar = CreateFrame("EventFrame", nil, scroller, "MinimalScrollBar")
        bar:SetPoint("TOPRIGHT", scroller, "TOPRIGHT", -7, -6)
        bar:SetPoint("BOTTOMRIGHT", scroller, "BOTTOMRIGHT", -7, 6)
        content = CreateFrame("Frame", nil, box)
        content.scrollable = true
        content:SetSize(1, 1)
        local view = CreateScrollBoxLinearView()
        view:SetPanExtent(rowHeight + padding)
        ScrollUtil.InitScrollBoxWithScrollBar(box, bar, view)
        scroller.box = box
        scroller.bar = bar
        scroller.view = view
    else
        local scroll = nil
        if virtual and ScrollUtil and ScrollUtil.InitScrollFrameWithScrollBar and AzerothCompendium:CheckTemplates("MinimalScrollBar") then
            scroll = CreateFrame("ScrollFrame", nil, scroller)
            local bar = CreateFrame("EventFrame", nil, scroller, "MinimalScrollBar")
            bar:SetPoint("TOPRIGHT", scroller, "TOPRIGHT", -7, -6)
            bar:SetPoint("BOTTOMRIGHT", scroller, "BOTTOMRIGHT", -7, 6)
            ScrollUtil.InitScrollFrameWithScrollBar(scroll, bar)
            scroller.bar = bar
        elseif AzerothCompendium:CheckTemplates("UIPanelScrollFrameTemplate") then
            scroll = CreateFrame("ScrollFrame", nil, scroller, "UIPanelScrollFrameTemplate")
        else
            scroll = CreateFrame("ScrollFrame", nil, scroller)
        end

        scroll:SetPoint("TOPLEFT", scroller, "TOPLEFT", inset, -inset)
        scroll:SetPoint("BOTTOMRIGHT", scroller, "BOTTOMRIGHT", -SCROLLBAR_W - rightInset - 2, inset)
        scroll:EnableMouseWheel(true)
        scroll:SetScript("OnMouseWheel", function(sel, delta)
            local range = max(0, (sel.djHeight or 0) - sel:GetHeight())
            local step = scroller.rowHeight + scroller.rowGap
            local mult = step >= 100 and 0.5 or (step >= 45 and 1 or 3)
            sel:SetVerticalScroll(min(range, max(0, sel:GetVerticalScroll() - delta * step * mult)))
        end)

        content = CreateFrame("Frame", nil, scroll)
        content:SetSize(1, 1)
        scroll:SetScrollChild(content)
        scroller.scroll = scroll
    end

    scroller.content = content
    local function IsProtectedInCombat(sel)
        if not (InCombatLockdown and InCombatLockdown()) then return false end
        if sel.protectedInCombat then return true end
        if sel.content and sel.content.IsProtected and sel.content:IsProtected() then return true end
        if sel.IsProtected and sel:IsProtected() then return true end
        return false
    end

    local function DeferCombatRefresh(sel)
        local watcher = AzerothCompendium.scrollerCombatWatcher
        if watcher == nil then
            watcher = CreateFrame("Frame")
            watcher.pending = {}
            watcher:SetScript("OnEvent", function(w)
                w:UnregisterEvent("PLAYER_REGEN_ENABLED")
                local pending = w.pending
                w.pending = {}
                for target in pairs(pending) do
                    target:QueueRefresh()
                end
            end)
            AzerothCompendium.scrollerCombatWatcher = watcher
        end
        sel.layoutDirty = true
        watcher.pending[sel] = true
        watcher:RegisterEvent("PLAYER_REGEN_ENABLED")
    end

    function scroller:GetViewport()
        if type(self.box) == "table" then return self.box end
        if type(self.scroll) == "table" then return self.scroll end
        return nil
    end

    function scroller:UpdateScroll()
        if IsProtectedInCombat(self) then
            DeferCombatRefresh(self)
            return
        end
        local height = max(1, (self.contentHeight or #self.data * (self.rowHeight + self.rowGap)) - self.rowGap)
        self.content:SetHeight(height)
        if type(self.scroll) == "table" then
            self.scroll.djHeight = height
            self.scroll:SetVerticalScroll(min(self.scroll:GetVerticalScroll(), max(0, height - self.scroll:GetHeight())))
        end

        if type(self.box) == "table" and self.box.FullUpdate and ScrollBoxConstants then self.box:FullUpdate(ScrollBoxConstants.UpdateImmediately) end
        AzerothCompendium.Theme.PageText:Refresh(self)
    end

    function scroller:ScrollToTop()
        if type(self.box) == "table" and self.box.ScrollToBegin then
            self.box:ScrollToBegin()
        elseif type(self.scroll) == "table" then
            self.scroll:SetVerticalScroll(0)
        end
    end

    function scroller:Scroll(offset)
        local viewport = self:GetViewport()
        if viewport == nil then return end
        local step = self.rowHeight + self.rowGap
        local range = max(0, (self.contentHeight or #self.data * step) - self.rowGap - viewport:GetHeight())
        local target = min(range, max(0, offset * step))
        if type(self.box) == "table" and self.box.SetScrollPercentage then
            local percentage = 0
            if range > 0 then percentage = target / range end
            self.box:SetScrollPercentage(percentage)
        elseif type(self.scroll) == "table" then
            self.scroll:SetVerticalScroll(target)
        end
    end

    function scroller:ScrollToIndex(index)
        if type(index) ~= "number" or self.data[index] == nil then return end
        local entry = self.data[index]
        local function Apply()
            if self.data[index] ~= entry then return end
            local viewport = self:GetViewport()
            if viewport == nil or viewport:GetHeight() <= 0 then return end
            self:Scroll(((self.rowOffsets and self.rowOffsets[index] or (index - 1) * (self.rowHeight + self.rowGap)) + (type(entry) == "table" and entry.rowHeight or self.rowHeight) / 2 - viewport:GetHeight() / 2) / (self.rowHeight + self.rowGap))
        end

        Apply()
        AzerothCompendium:After(0, Apply, "AzerothCompendium:ScrollToIndex")
    end

    function scroller:GetScrollOffset()
        local viewport = self:GetViewport()
        if viewport == nil then return 0 end
        if type(self.box) == "table" and self.box.GetScrollPercentage then
            local range = max(0, (self.contentHeight or #self.data * (self.rowHeight + self.rowGap)) - self.rowGap - viewport:GetHeight())
            return (self.box:GetScrollPercentage() or 0) * range
        elseif type(self.scroll) == "table" then
            return self.scroll:GetVerticalScroll()
        end
        return 0
    end

    function scroller:SetScrollOffset(offset)
        local step = self.rowHeight + self.rowGap
        self:Scroll(offset / step)
        AzerothCompendium:After(0, function() self:Scroll(offset / step) end, "AzerothCompendium:SetScrollOffset")
    end

    function scroller:SetRowHeight(height)
        self.rowHeight = height
        if type(self.view) == "table" and self.view.SetPanExtent then self.view:SetPanExtent(height + self.rowGap) end
    end

    function scroller:SetData(data, keepScroll)
        if IsProtectedInCombat(self) then
            self.data = data or {}
            DeferCombatRefresh(self)
            return
        end
        if virtual and not keepScroll then
            self.layingOutRows = true
            self:ScrollToTop()
            self.layingOutRows = nil
        end
        self.data = data or {}
        self:Refresh()
        if not virtual and not keepScroll then self:ScrollToTop() end
    end

    function scroller.OnRefreshUpdate(sel)
        sel:SetScript("OnUpdate", nil)
        if not sel.refreshPending then return end
        sel.refreshPending = nil
        if IsProtectedInCombat(sel) then
            DeferCombatRefresh(sel)
            return
        end
        sel:Refresh()
        AzerothCompendium.Theme.PageText:Refresh(sel)
    end

    function scroller:QueueRefresh()
        if IsProtectedInCombat(self) then
            DeferCombatRefresh(self)
            return
        end
        self.refreshPending = true
        self:SetScript("OnUpdate", self.OnRefreshUpdate)
    end

    function scroller:GetOrCreateRow(index)
        local row = self.rows[index]
        if row == nil then
            row = self.initRow(self.content)
            self.rows[index] = row
        end
        if row.stripe == nil and row.loadingScreen == nil then
            row.stripe = row:CreateTexture(nil, "BACKGROUND", nil, -8)
            row.stripe:SetAllPoints(row)
        end
        return row
    end

    function scroller:RenderVisibleRows(force)
        if self.rowOffsets == nil or self.layingOutRows or IsProtectedInCombat(self) then return end
        local viewH = self.scroll:GetHeight()
        if viewH <= 0 then return end
        local top = self.scroll:GetVerticalScroll()
        local bottom = top + viewH
        local low, high = 1, #self.data + 1
        while low < high do
            local middle = math.floor((low + high) / 2)
            local rowEnd = self.rowOffsets[middle + 1] or self.contentHeight
            if rowEnd <= top then
                low = middle + 1
            else
                high = middle
            end
        end

        local first, last = low, low - 1
        while self.rowOffsets[last + 1] and self.rowOffsets[last + 1] < bottom do
            last = last + 1
        end
        if not force and first == self.firstVisibleRow and last == self.lastVisibleRow then return end
        self.firstVisibleRow, self.lastVisibleRow = first, last
        for index = first, last do
            local row = self:GetOrCreateRow(index - first + 1)
            local offset = self.rowOffsets[index]
            if row.stripe then row.stripe:SetColorTexture(1, 1, 1, index % 2 == 1 and 0.03 or 0.06) end
            row:SetHeight((self.rowOffsets[index + 1] or self.contentHeight) - offset - self.rowGap)
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", self.content, "TOPLEFT", 0, -offset)
            row:SetPoint("TOPRIGHT", self.content, "TOPRIGHT", 0, -offset)
            row:Update(self.data[index])
            row:Show()
        end
        for slot = last - first + 2, #self.rows do self.rows[slot]:Hide() end
        AzerothCompendium.Theme.PageText:Refresh(self)
    end

    function scroller:Refresh()
        if IsProtectedInCombat(self) then
            DeferCombatRefresh(self)
            return
        end
        local watcher = AzerothCompendium.scrollerCombatWatcher
        if watcher and watcher.pending then watcher.pending[self] = nil end
        local viewport = self:GetViewport()
        local width = viewport and viewport:GetWidth() or 0
        if width <= 0 then
            self:QueueRefresh()
            return
        end
        self.content:SetWidth(width)
        local offset = 0
        self.rowOffsets = {}
        if virtual then
            local row = #self.data > 0 and self:GetOrCreateRow(1)
            for index, entry in ipairs(self.data) do
                self.rowOffsets[index] = offset
                local height = type(entry) == "table" and entry.rowHeight or self.rowHeight
                if row and row.GetRowHeight then height = row:GetRowHeight(entry, width, height) end
                offset = offset + height + self.rowGap
            end
            self.contentHeight = offset
            if self.empty then
                self.empty:SetText(AzerothCompendium:Trans("LID_NOENTRIES"))
                self.empty:SetShown(#self.data == 0)
            end
            self.layingOutRows = true
            self:UpdateScroll()
            self.layingOutRows = nil
            self.firstVisibleRow = nil
            self.lastVisibleRow = nil
            self:RenderVisibleRows(true)
            return
        end
        for index, entry in ipairs(self.data) do
            local row = self:GetOrCreateRow(index)

            if row.stripe then row.stripe:SetColorTexture(1, 1, 1, index % 2 == 1 and 0.03 or 0.06) end
            self.rowOffsets[index] = offset
            local height = type(entry) == "table" and entry.rowHeight or self.rowHeight
            if row.GetRowHeight then height = row:GetRowHeight(entry, width, height) end
            row:SetHeight(height)
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", self.content, "TOPLEFT", 0, -offset)
            row:SetPoint("TOPRIGHT", self.content, "TOPRIGHT", 0, -offset)
            offset = offset + height + self.rowGap
            row:Update(entry)
            row:Show()
        end

        for index = #self.data + 1, #self.rows do
            self.rows[index]:Hide()
        end

        self.contentHeight = offset
        if self.empty then
            self.empty:SetText(AzerothCompendium:Trans("LID_NOENTRIES"))
            self.empty:SetShown(#self.data == 0)
        end

        self:UpdateScroll()
    end

    function scroller:EnableEmptyText()
        self.empty = self:CreateFontString(nil, "ARTWORK", "GameFontDisableLarge")
        self.empty:SetPoint("CENTER", self, "CENTER", 0, 0)
        self.empty:SetText(AzerothCompendium:Trans("LID_NOENTRIES"))
        self.empty:SetShown(#self.data == 0)
    end

    scroller.bannerHeight = 0
    function scroller:SetBannerOffset(offset)
        if self.bannerHeight == offset or IsProtectedInCombat(self) then return end
        self.bannerHeight = offset
        local viewport = self:GetViewport()
        if viewport then viewport:SetPoint("TOPLEFT", self, "TOPLEFT", inset, -inset - offset) end
        if self.bar then self.bar:SetPoint("TOPRIGHT", self, "TOPRIGHT", -7, -6 - offset) end
    end

    function scroller:SetBanner(text, info, onClear, options)
        local banner = self.banner
        if text == nil then
            if banner then banner:Hide() end
            self:SetBannerOffset(0)
            return
        end

        if banner == nil then
            banner = CreateFrame("Frame", nil, self)
            banner:SetHeight(24)
            banner:SetPoint("TOPLEFT", self, "TOPLEFT", padding + 3, -padding - 3)
            banner:SetPoint("TOPRIGHT", self, "TOPRIGHT", -padding - 3, -padding - 3)
            banner:SetFrameLevel(self:GetFrameLevel() + 10)
            banner:EnableMouse(true)
            banner.background = banner:CreateTexture(nil, "BACKGROUND")
            banner.background:SetAllPoints(banner)
            banner.background:SetColorTexture(1, 0.82, 0, 0.15)
            banner.highlight = banner:CreateTexture(nil, "BORDER")
            banner.highlight:SetAllPoints(banner)
            banner.highlight:SetColorTexture(1, 1, 1, 0.08)
            banner.highlight:Hide()
            banner:SetScript("OnMouseUp", function(sel, button)
                if sel.onClick then sel.onClick(sel, button) end
            end)
            banner:SetScript("OnEnter", function(sel)
                if sel.clickable then sel.highlight:Show() end
                if sel.onEnter then sel.onEnter(sel) end
            end)
            banner:SetScript("OnLeave", function(sel)
                sel.highlight:Hide()
                if sel.onLeave then sel.onLeave(sel) end
            end)
            local ok, close = pcall(CreateFrame, "Button", nil, banner, "UIPanelCloseButton")
            if not ok or close == nil then
                close = CreateFrame("Button", nil, banner)
                close:SetNormalTexture("Interface\\Buttons\\UI-Panel-MinimizeButton-Up")
                close:SetPushedTexture("Interface\\Buttons\\UI-Panel-MinimizeButton-Down")
                close:SetHighlightTexture("Interface\\Buttons\\UI-Panel-MinimizeButton-Highlight", "ADD")
            end

            close:SetSize(24, 24)
            close:ClearAllPoints()
            close:SetPoint("RIGHT", banner, "RIGHT", 0, 0)
            close:SetScript("OnClick", function() if banner.onClear then banner.onClear() end end)
            close:SetScript("OnEnter", function(sel)
                GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
                GameTooltip:SetText(AzerothCompendium:Trans("LID_CLEARFILTER"))
                GameTooltip:Show()
            end)
            close:SetScript("OnLeave", function() GameTooltip:Hide() end)
            banner.close = close
            banner.info = banner:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
            banner.info:SetPoint("RIGHT", close, "LEFT", -2, 0)
            banner.info:SetJustifyH("RIGHT")
            banner.text = banner:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
            banner.text:SetPoint("LEFT", banner, "LEFT", 8, 0)
            banner.text:SetPoint("RIGHT", banner.info, "LEFT", -6, 0)
            banner.text:SetJustifyH("LEFT")
            banner.text:SetWordWrap(false)
            self.banner = banner
        end

        local hideClose = options and options.hideClose == true
        banner.close:SetShown(not hideClose)
        banner.info:ClearAllPoints()
        if hideClose then
            banner.info:SetPoint("RIGHT", banner, "RIGHT", -8, 0)
        else
            banner.info:SetPoint("RIGHT", banner.close, "LEFT", -2, 0)
        end

        local color = options and options.color
        if color then
            banner.background:SetColorTexture(color[1], color[2], color[3], color[4] or 0.15)
        else
            banner.background:SetColorTexture(1, 0.82, 0, 0.15)
        end

        banner.clickable = options and options.clickable == true or false
        banner.onClick = options and options.onClick or nil
        banner.onEnter = options and options.onEnter or nil
        banner.onLeave = options and options.onLeave or nil
        banner.highlight:Hide()
        banner.text:SetText(text)
        banner.info:SetText(info or "")
        banner.onClear = onClear
        banner:Show()
        self:SetBannerOffset(28)
    end

    scroller:SetScript("OnSizeChanged", function(sel) sel:QueueRefresh() end)
    local viewport = scroller:GetViewport()
    if viewport then viewport:HookScript("OnSizeChanged", function() scroller:QueueRefresh() end) end
    if virtual then scroller.scroll:HookScript("OnVerticalScroll", function() scroller:RenderVisibleRows() end) end
    return scroller
end

local function StyleRow(row)
    local highlight = row:CreateTexture(nil, "HIGHLIGHT")
    highlight:SetAllPoints(row)
    highlight:SetColorTexture(1, 1, 1, 0.12)
    row.highlight = highlight
    row.selected = row:CreateTexture(nil, "BACKGROUND")
    row.selected:SetAllPoints(row)
    row.selected:SetColorTexture(0.9, 0.75, 0.3, 0.2)
    row.selected:Hide()
end

local function CreateTextRow(scroller, onClick)
    local row = CreateFrame("Button", nil, scroller)
    StyleRow(row)
    row.text = row:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    row.text:SetPoint("LEFT", row, "LEFT", 6, 0)
    row.text:SetJustifyH("LEFT")
    row.info = row:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    row.info:SetPoint("RIGHT", row, "RIGHT", -6, 0)
    row.info:SetJustifyH("RIGHT")
    row.text:SetPoint("RIGHT", row.info, "LEFT", -4, 0)
    row:SetScript("OnClick", function(sel) if sel.entry ~= nil then onClick(sel.entry) end end)
    return row
end

local function UsesLoadingScreens()
    return AzerothCompendium:IsGroupedKind(listKind)
end

local TILE_STYLE = {
    media = "Interface\\AddOns\\AzerothCompendium\\media\\",
    radius = 10,
    fade = 22,
    fadeAlpha = 0.6,
    corners = {{"TOPLEFT", "tl", {0, 1, 0, 1}}, {"TOPRIGHT", "tr", {1, 0, 0, 1}}, {"BOTTOMLEFT", "bl", {0, 1, 1, 0}}, {"BOTTOMRIGHT", "br", {1, 0, 1, 0}}},
    sides = {{"TOPLEFT", "BOTTOMLEFT", false, {0, 0, 0, 1, 1, 0, 1, 1}}, {"TOPRIGHT", "BOTTOMRIGHT", false, {1, 0, 1, 1, 0, 0, 0, 1}}, {"TOPLEFT", "TOPRIGHT", true, {0, 0, 1, 0, 0, 1, 1, 1}}, {"BOTTOMLEFT", "BOTTOMRIGHT", true, {1, 0, 0, 0, 1, 1, 0, 1}}},
}

function TILE_STYLE.Mask(row, texture)
    if row.cornerMasks == nil or texture == nil or texture.AddMaskTexture == nil then return end
    for _, mask in ipairs(row.cornerMasks) do
        texture:AddMaskTexture(mask)
    end
end

function TILE_STYLE.UpdateMasks(row)
    local height = row:GetHeight()
    local scale = min(160, max(50, floor((height > 0 and height / 1.5 or 100) / 5 + 0.5) * 5))
    if row.tileMaskScale == scale then return end
    row.tileMaskScale = scale
    for _, mask in ipairs(row.cornerMasks) do
        mask:SetTexture(TILE_STYLE.media .. "tilemask_" .. mask.tileSide .. "_" .. scale, "CLAMPTOWHITE", "CLAMPTOWHITE")
    end
end

function TILE_STYLE.Apply(row)
    if row.CreateMaskTexture == nil or row.cornerMasks ~= nil then return end
    row.cornerMasks = {}
    for index, side in ipairs({{"TOPLEFT", "BOTTOMLEFT", "left"}, {"TOPRIGHT", "BOTTOMRIGHT", "right"}}) do
        local mask = row:CreateMaskTexture()
        mask.tileSide = side[3]
        mask:SetWidth(TILE_STYLE.radius)
        mask:SetPoint(side[1], row, side[1], 0, 0)
        mask:SetPoint(side[2], row, side[2], 0, 0)
        row.cornerMasks[index] = mask
    end

    row:HookScript("OnSizeChanged", function(sel) TILE_STYLE.UpdateMasks(sel) end)
    TILE_STYLE.UpdateMasks(row)
    row.tileFade = {}
    for index, side in ipairs(TILE_STYLE.sides) do
        local fade = row:CreateTexture(nil, "BACKGROUND", nil, -6)
        fade:SetTexture(TILE_STYLE.media .. "tilefade")
        fade:SetTexCoord(unpack(side[4]))
        fade:SetPoint(side[1], row, side[1], 0, 0)
        fade:SetPoint(side[2], row, side[2], 0, 0)
        if side[3] then
            fade:SetHeight(TILE_STYLE.fade)
        else
            fade:SetWidth(TILE_STYLE.fade)
        end

        fade:SetAlpha(TILE_STYLE.fadeAlpha)
        fade:Hide()
        TILE_STYLE.Mask(row, fade)
        row.tileFade[index] = fade
    end

    for _, texture in pairs({row.loadingScreen, row.loadingShade, row.highlight, row.selected}) do
        TILE_STYLE.Mask(row, texture)
    end
end

function TILE_STYLE.AddSelectionCorners(row)
    if row.cornerMasks == nil then return end
    for index = 1, 4 do
        TILE_STYLE.Mask(row, row.selectionBorder[index])
    end

    for _, corner in ipairs(TILE_STYLE.corners) do
        local arc = row:CreateTexture(nil, "OVERLAY")
        arc:SetTexture(TILE_STYLE.media .. "tilering")
        arc:SetTexCoord(unpack(corner[3]))
        arc:SetVertexColor(1, 0.82, 0, 1)
        arc:SetSize(TILE_STYLE.radius, TILE_STYLE.radius)
        arc:SetPoint(corner[1], row, corner[1], 0, 0)
        tinsert(row.selectionBorder, arc)
    end
end

function TILE_STYLE.SyncFade(row)
    if row.tileFade == nil then return end
    local shown = row.loadingScreen:IsShown() or row.vendorMap ~= nil
    for _, fade in ipairs(row.tileFade) do
        fade:SetShown(shown)
    end
end

function AzerothCompendium:GetOverviewTileScale()
    local value = tonumber(self:GetConfig("OVERVIEWTILESCALE", 1)) or 1
    return min(1.6, max(0.5, value))
end

local VENDOR_MAP = {zoom = 1.6, cache = {}}

function VENDOR_MAP.GetArt(uiMapID)
    if VENDOR_MAP.cache[uiMapID] ~= nil then return VENDOR_MAP.cache[uiMapID] or nil end
    local art = false
    if C_Map and C_Map.GetMapArtLayers and C_Map.GetMapArtLayerTextures then
        local layers = C_Map.GetMapArtLayers(uiMapID)
        local layer = layers and layers[1]
        local textures = C_Map.GetMapArtLayerTextures(uiMapID, 1)
        if layer and textures and #textures > 0 and layer.layerWidth > 0 and layer.layerHeight > 0 and layer.tileWidth > 0 and layer.tileHeight > 0 then
            art = {
                width = layer.layerWidth,
                height = layer.layerHeight,
                tileWidth = layer.tileWidth,
                tileHeight = layer.tileHeight,
                cols = ceil(layer.layerWidth / layer.tileWidth),
                textures = textures,
            }
        end
    end

    VENDOR_MAP.cache[uiMapID] = art
    return art or nil
end

function VENDOR_MAP.Hide(row)
    row.vendorMap = nil
    for _, tile in ipairs(row.vendorMapTiles or {}) do
        tile:Hide()
    end
end

function VENDOR_MAP.Update(row)
    local map = row.vendorMap
    if map == nil then return end
    local width, height = row:GetWidth(), row:GetHeight() - 2
    if width <= 0 or height <= 0 then return end
    local art = map.art
    local scale = max(width / art.width, height / art.height) * VENDOR_MAP.zoom
    local viewWidth, viewHeight = width / scale, height / scale
    local left = min(max(map.x * art.width - viewWidth / 2, 0), art.width - viewWidth)
    local top = min(max(map.y * art.height - viewHeight / 2, 0), art.height - viewHeight)
    row.vendorMapTiles = row.vendorMapTiles or {}
    for index, fileID in ipairs(art.textures) do
        local tile = row.vendorMapTiles[index]
        if tile == nil then
            tile = row:CreateTexture(nil, "BACKGROUND", nil, -8)
            TILE_STYLE.Mask(row, tile)
            row.vendorMapTiles[index] = tile
        end

        local tileX = ((index - 1) % art.cols) * art.tileWidth
        local tileY = floor((index - 1) / art.cols) * art.tileHeight
        local x0, x1 = max(tileX, left), min(tileX + art.tileWidth, left + viewWidth)
        local y0, y1 = max(tileY, top), min(tileY + art.tileHeight, top + viewHeight)
        if x1 > x0 and y1 > y0 then
            tile:SetTexture(fileID)
            tile:SetTexCoord((x0 - tileX) / art.tileWidth, (x1 - tileX) / art.tileWidth, (y0 - tileY) / art.tileHeight, (y1 - tileY) / art.tileHeight)
            tile:ClearAllPoints()
            tile:SetPoint("TOPLEFT", row, "TOPLEFT", (x0 - left) * scale, -1 - (y0 - top) * scale)
            tile:SetSize((x1 - x0) * scale, (y1 - y0) * scale)
            tile:Show()
        else
            tile:Hide()
        end
    end

    for index = #art.textures + 1, #row.vendorMapTiles do
        row.vendorMapTiles[index]:Hide()
    end
end

function VENDOR_MAP.Show(row, inst)
    local location = (listKind == "faction" and inst.factionID or listKind == "currencies" and inst.vendor) and AzerothCompendium.VENDORLOCATIONS and AzerothCompendium.VENDORLOCATIONS[inst.id]
    local art = location and VENDOR_MAP.GetArt(location[1])
    if not art then
        VENDOR_MAP.Hide(row)
        return false
    end

    row.vendorMap = {art = art, x = (location[2] or 50) / 100, y = (location[3] or 50) / 100}
    VENDOR_MAP.Update(row)
    return true
end

local function UpdateLoadingScreenCrop(row)
    VENDOR_MAP.Update(row)
    local width, height = row:GetWidth(), row:GetHeight()
    if width <= 0 or height <= 0 then return end
    local layout = row.loadingLayout or LOADSCREEN_CLASSIC
    local uSpan = layout.uSpan
    local vSpan = uSpan * layout.aspect * height / width
    if vSpan > layout.vSpanMax then
        vSpan = layout.vSpanMax
        uSpan = vSpan * width / (height * layout.aspect)
    end

    row.loadingScreen:SetTexCoord(0.5 - uSpan / 2, 0.5 + uSpan / 2, layout.vCenter - vSpan / 2, layout.vCenter + vSpan / 2)
end

local function GetLoadingScreen(inst)
    if inst.loadingInstance then
        local id = inst.loadingInstance
        if AzerothCompendium.LOADINGSCREENS_WIDE and AzerothCompendium.LOADINGSCREENS_WIDE[id] then return AzerothCompendium.LOADINGSCREENS_WIDE[id], LOADSCREEN_WIDE end
        if AzerothCompendium.LOADINGSCREENS and AzerothCompendium.LOADINGSCREENS[id] then return AzerothCompendium.LOADINGSCREENS[id], LOADSCREEN_CLASSIC end
        return nil, nil
    end
    if inst.vendor then
        local fileID = AzerothCompendium.LOADINGSCREENS_VENDOR and AzerothCompendium.LOADINGSCREENS_VENDOR[inst.id]
        if fileID then return fileID, LOADSCREEN_CLASSIC end
        return nil, nil
    end
    if AzerothCompendium.LOADINGSCREENS_WIDE and AzerothCompendium.LOADINGSCREENS_WIDE[inst.id] then return AzerothCompendium.LOADINGSCREENS_WIDE[inst.id], LOADSCREEN_WIDE end
    if AzerothCompendium.LOADINGSCREENS and AzerothCompendium.LOADINGSCREENS[inst.id] then return AzerothCompendium.LOADINGSCREENS[inst.id], LOADSCREEN_CLASSIC end
    return nil, nil
end

local function AddLoadingScreen(row)
    row.loadingScreen = row:CreateTexture(nil, "BACKGROUND", nil, -8)
    row.loadingScreen:SetPoint("TOPLEFT", row, "TOPLEFT", 0, -1)
    row.loadingScreen:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", 0, 1)
    row.loadingScreen:Hide()
    row.loadingShade = row:CreateTexture(nil, "BACKGROUND", nil, -7)
    row.loadingShade:SetAllPoints(row.loadingScreen)
    row.loadingShade:SetColorTexture(0, 0, 0, 0.35)
    row.loadingShade:Hide()
    row:HookScript("OnSizeChanged", UpdateLoadingScreenCrop)
end

local LOCATION_PIN_SIZE = 20
local LOCATION_PIN_SPACING = 2
local LOCATION_PIN_BADGE_SIZE = 11
local LOCATION_PIN_BADGE_ATLAS = "Waypoint-MapPin-Untracked"
local LOCATION_PIN_BADGE_HIGHLIGHT_ATLAS = "Waypoint-MapPin-Highlight"
local LOCATION_PIN_BADGE_FALLBACK = 134269
local DUNGEON_ICON_CANDIDATES = {"Dungeon", "DungeonSkull", "Dungeon-Normal"}
local DUNGEON_ICON_FALLBACK = "Interface\\Icons\\INV_Misc_Bone_Skull_02"
local RAID_ICON_CANDIDATES = {"Raid"}
local PATH_ICON_CANDIDATES = {"CaveUnderground-Down", "CaveUnderground-Up"}
local PATH_ICON_FALLBACK = "Interface\\Icons\\Ability_Tracking"
local MEETING_STONE_ICON = {"Interface\\AddOns\\AzerothCompendium\\media\\meetingstone", false, true, 3}
local resolvedIcons = {}
local function ResolveIcon(candidates, fallback)
    if resolvedIcons[candidates] == nil then
        local atlas = AzerothCompendium:FindAtlas(candidates)
        resolvedIcons[candidates] = atlas and {atlas, true} or {fallback, false}
    end
    return resolvedIcons[candidates]
end

local function ApplyIcon(texture, icon)
    local inset = icon[4] or 0
    local parent = texture:GetParent()
    texture:ClearAllPoints()
    texture:SetPoint("TOPLEFT", parent, "TOPLEFT", inset, -inset)
    texture:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", -inset, inset)
    AzerothCompendium:SetIconTexture(texture, icon[1], icon[3])
end

local function SetBadgeHighlight(pin, highlighted)
    if not AzerothCompendium:HasAtlasOrFallback(LOCATION_PIN_BADGE_ATLAS) then return end
    if highlighted and AzerothCompendium:HasAtlasOrFallback(LOCATION_PIN_BADGE_HIGHLIGHT_ATLAS) then
        AzerothCompendium:SetAtlasOrFallback(pin.badge, LOCATION_PIN_BADGE_HIGHLIGHT_ATLAS, false)
    else
        AzerothCompendium:SetAtlasOrFallback(pin.badge, LOCATION_PIN_BADGE_ATLAS, false)
    end
end

local function SetLocationBadge(badge)
    if AzerothCompendium:SetAtlasOrFallback(badge, LOCATION_PIN_BADGE_ATLAS, false) then return end
    badge:SetTexture(LOCATION_PIN_BADGE_FALLBACK)
    badge:SetTexCoord(0.07, 0.93, 0.07, 0.93)
end

local LOCATION_PINS = {
    entrance = {
        getIcon = function(inst)
            if inst.type == "raid" then return ResolveIcon(RAID_ICON_CANDIDATES, DUNGEON_ICON_FALLBACK) end
            return ResolveIcon(DUNGEON_ICON_CANDIDATES, DUNGEON_ICON_FALLBACK)
        end,
        get = function(inst) return AzerothCompendium:GetInstanceEntrance(inst) end,
        getZone = function(inst) return AzerothCompendium:GetInstanceEntranceZoneName(inst) end,
        setWaypoint = function(inst) return AzerothCompendium:SetInstanceEntranceWaypoint(inst) end,
        title = "LID_SETENTRANCEWAYPOINT",
        label = "LID_ENTRANCE",
    },
    path = {
        getIcon = function() return ResolveIcon(PATH_ICON_CANDIDATES, PATH_ICON_FALLBACK) end,
        get = function(inst) return AzerothCompendium:GetInstancePath(inst) end,
        getZone = function(inst) return AzerothCompendium:GetInstancePathZoneName(inst) end,
        setWaypoint = function(inst) return AzerothCompendium:SetInstancePathWaypoint(inst) end,
        title = "LID_SETPATHWAYPOINT",
        label = "LID_DUNGEONPATH",
    },
    meetingStone = {
        getIcon = function() return MEETING_STONE_ICON end,
        get = function(inst) return AzerothCompendium:GetInstanceMeetingStone(inst) end,
        getZone = function(inst) return AzerothCompendium:GetInstanceMeetingStoneZoneName(inst) end,
        setWaypoint = function(inst) return AzerothCompendium:SetInstanceMeetingStoneWaypoint(inst) end,
        title = "LID_SETMEETINGSTONEWAYPOINT",
        label = "LID_MEETINGSTONE",
    },
    vendor = {
        getIcon = function() return {"Interface\\GossipFrame\\VendorGossipIcon", false, true, 2} end,
        get = function(inst) return AzerothCompendium:GetVendorLocation(inst) end,
        getZone = function(inst) return AzerothCompendium:GetVendorZoneName(inst) end,
        setWaypoint = function(inst) return AzerothCompendium:SetVendorWaypoint(inst) end,
        title = "LID_SETVENDORWAYPOINT",
        label = "LID_VENDOR",
    },
}

local function CreateLocationPin(row, def)
    local pin = CreateFrame("Button", nil, row)
    pin.def = def
    pin:SetSize(LOCATION_PIN_SIZE, LOCATION_PIN_SIZE)
    pin:SetFrameLevel(row:GetFrameLevel() + 2)
    pin.icon = pin:CreateTexture(nil, "ARTWORK")
    pin.icon:SetAllPoints(pin)
    pin.highlight = pin:CreateTexture(nil, "HIGHLIGHT")
    pin.highlight:SetAllPoints(pin)
    pin.highlight:SetBlendMode("ADD")
    pin.highlight:SetAlpha(0.5)
    pin.badge = pin:CreateTexture(nil, "OVERLAY")
    pin.badge:SetSize(LOCATION_PIN_BADGE_SIZE, LOCATION_PIN_BADGE_SIZE)
    pin.badge:SetPoint("BOTTOMRIGHT", pin, "BOTTOMRIGHT", 3, -2)
    SetLocationBadge(pin.badge)

    pin:SetScript("OnClick", function(sel)
        local inst = sel:GetParent().entry
        local waypointSet, reason = sel.def.setWaypoint(inst)
        if waypointSet then
            local location = sel.def.get(inst)
            if location then AzerothCompendium:OpenWorldMapTo(location[1]) end
        elseif reason == "combat" then
            AzerothCompendium:INFO(AzerothCompendium:Trans("LID_WAYPOINTCOMBAT"))
        end
    end)

    pin:SetScript("OnEnter", function(sel)
        SetBadgeHighlight(sel, true)
        if not AzerothCompendium:CanOpenWorldMapTo() then AzerothCompendium:AttachMapOpener(sel, function(owner) return owner.def.setWaypoint(owner:GetParent().entry) end) end
        local inst = sel:GetParent().entry
        GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
        GameTooltip:SetText(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans(sel.def.title)))
        GameTooltip:AddLine(AzerothCompendium:Trans(sel.def.label), 1, 0.82, 0)
        local zone = sel.def.getZone(inst)
        if zone then GameTooltip:AddLine(zone, 1, 1, 1) end
        GameTooltip:AddLine(AzerothCompendium:Trans("LID_WORLDMAPWAYPOINTHINT"), 0.6, 0.6, 0.6)
        GameTooltip:Show()
    end)

    pin:SetScript("OnLeave", function(sel)
        SetBadgeHighlight(sel, false)
        AzerothCompendium:HideGameTooltip()
    end)

    pin:Hide()
    return pin
end

local function AddIconRing(parent, icon, size, round)
    local ring = parent:CreateTexture(nil, "OVERLAY", nil, 1)
    ring:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    ring:SetTexCoord(0, 0.6, 0, 0.6)
    ring:SetSize(size * 1.55, size * 1.55)
    ring:SetPoint("CENTER", icon, "CENTER", 0, 0)
    if round and parent.CreateMaskTexture and icon.AddMaskTexture then
        local mask = parent:CreateMaskTexture()
        mask:SetAllPoints(icon)
        mask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        icon:AddMaskTexture(mask)
    end
    return ring
end

local function AddRankBorder(parent, icon, size, round)
    if round and parent.CreateMaskTexture and icon.AddMaskTexture then
        local mask = parent:CreateMaskTexture()
        mask:SetAllPoints(icon)
        mask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        icon:AddMaskTexture(mask)
    end

    local border = parent:CreateTexture(nil, "BACKGROUND", nil, 1)
    border:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask")
    border:SetSize(size + 3, size + 3)
    border:SetPoint("CENTER", icon, "CENTER", 0, 0)
    border:Hide()
    return border
end

function AzerothCompendium:IsDragonShownForRank(rank)
    local style = LEVEL_BADGE_STYLE[rank or 0]
    return style ~= nil and style.dragon ~= nil and AzerothCompendium:IsBossDragonShown(rank)
end

function AzerothCompendium:MakeIconToggle(check, texture, coords)
    check.acoTheme = check.acoTheme or {}
    check:SetSize(28, 28)
    for _, getter in ipairs({"GetNormalTexture", "GetPushedTexture", "GetCheckedTexture", "GetDisabledCheckedTexture", "GetHighlightTexture"}) do
        local region = check[getter] and check[getter](check)
        if region then region:SetAlpha(0) end
    end

    if check.label then
        check.label:ClearAllPoints()
        check.label:SetAllPoints(check)
        check.label:SetAlpha(0)
    end

    check.icon = check:CreateTexture(nil, "ARTWORK")
    check.icon:SetPoint("TOPLEFT", 3, -3)
    check.icon:SetPoint("BOTTOMRIGHT", -3, 3)
    check.icon:SetTexture(texture)
    if coords then check.icon:SetTexCoord(unpack(coords)) end
    check.ring = AddIconRing(check, check.icon, 22, true)
    check.backdrop = check:CreateTexture(nil, "BACKGROUND")
    check.backdrop:SetAllPoints(check.icon)
    check.backdrop:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask")
    check.backdrop:SetVertexColor(0, 0, 0, 0.75)
    check.glow = check:CreateTexture(nil, "OVERLAY", nil, 2)
    check.glow:SetTexture("Interface\\Buttons\\ButtonHilight-Square")
    check.glow:SetBlendMode("ADD")
    check.glow:SetAllPoints(check.icon)
    check.glow:SetAlpha(0)
    if check.CreateMaskTexture and check.glow.AddMaskTexture then
        local mask = check:CreateMaskTexture()
        mask:SetAllPoints(check.icon)
        mask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        check.glow:AddMaskTexture(mask)
    end

    local function Update()
        local on = check:GetChecked() == true
        check.icon:SetDesaturated(not on)
        check.icon:SetAlpha(on and 1 or 0.45)
        check.ring:SetDesaturated(not on)
        check.ring:SetAlpha(on and 1 or 0.45)
    end

    hooksecurefunc(check, "SetChecked", Update)
    check:HookScript("OnClick", Update)
    check:HookScript("OnEnter", function() check.glow:SetAlpha(0.6) end)
    check:HookScript("OnLeave", function() check.glow:SetAlpha(0) end)
    Update()
end

local function UpdateLocationPins(row, inst)
    local right = -4
    for _, pin in ipairs(row.locationPins) do
        pin:Hide()
        if pin.def.get(inst) then
            local icon = pin.def.getIcon(inst)
            ApplyIcon(pin.icon, icon)
            ApplyIcon(pin.highlight, icon)
            pin:ClearAllPoints()
            pin:SetPoint("TOPRIGHT", row, "TOPRIGHT", right, -INSTANCE_TYPE_ICON_OFFSET - (INSTANCE_TYPE_ICON_SIZE - LOCATION_PIN_SIZE) / 2)
            pin:Show()
            right = right - LOCATION_PIN_SIZE - LOCATION_PIN_SPACING
        end
    end

    row.sideIcons = row.sideIcons or {}
    local vendorSide = listKind == "faction" and inst.vendor and (AzerothCompendium.VENDORSIDES and AzerothCompendium.VENDORSIDES[inst.id] or 0)
    for side = 2, 1, -1 do
        local icon = row.sideIcons[side]
        if icon then icon:Hide() end
        if vendorSide and (vendorSide == 0 or vendorSide == side) then
            if icon == nil then
                icon = CreateFrame("Frame", nil, row)
                icon:SetSize(LOCATION_PIN_SIZE, LOCATION_PIN_SIZE)
                icon:SetFrameLevel(row:GetFrameLevel() + 2)
                icon.texture = icon:CreateTexture(nil, "ARTWORK")
                icon.texture:SetPoint("TOPLEFT", 3, -3)
                icon.texture:SetPoint("BOTTOMRIGHT", -3, 3)
                icon.texture:SetTexture(side == 1 and "Interface\\Icons\\INV_BannerPVP_02" or "Interface\\Icons\\INV_BannerPVP_01")
                icon.ring = AddIconRing(icon, icon.texture, LOCATION_PIN_SIZE - 6, true)
                icon:SetScript("OnEnter", function(sel)
                    GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
                    GameTooltip:SetText(AzerothCompendium:GetCompendiumTooltipLabel(side == 1 and FACTION_ALLIANCE or FACTION_HORDE))
                    GameTooltip:Show()
                end)
                icon:SetScript("OnLeave", function() AzerothCompendium:HideGameTooltip() end)
                row.sideIcons[side] = icon
            end

            icon:ClearAllPoints()
            icon:SetPoint("TOPRIGHT", row, "TOPRIGHT", right, -INSTANCE_TYPE_ICON_OFFSET - (INSTANCE_TYPE_ICON_SIZE - LOCATION_PIN_SIZE) / 2)
            icon:Show()
            right = right - LOCATION_PIN_SIZE - LOCATION_PIN_SPACING
        end
    end
    return right
end

local function UpdateInstanceBackground(row, inst)
    if row.loadingScreen == nil then return end
    for _, edge in ipairs(row.selectionBorder or {}) do edge:Hide() end
    local fileID, layout = nil, nil
    if UsesLoadingScreens() and not inst.levelGroup then fileID, layout = GetLoadingScreen(inst) end
    if row.factionEmblem then row.factionEmblem:Hide() end
    VENDOR_MAP.Hide(row)
    if UsesLoadingScreens() and not inst.levelGroup and VENDOR_MAP.Show(row, inst) then
        row.loadingScreen:Hide()
    elseif fileID ~= nil then
        row.loadingLayout = layout
        row.loadingScreen:SetTexture(fileID)
        UpdateLoadingScreenCrop(row)
        row.loadingScreen:Show()
    elseif UsesLoadingScreens() and not inst.levelGroup and inst.honor then
        local horde = AzerothCompendium:IsQuestSideVisible(2)
        if row.factionEmblem == nil then
            row.factionEmblem = row:CreateTexture(nil, "BORDER")
            row.factionEmblem:SetPoint("TOP", row, "TOP", 0, -2)
            row.factionEmblem:SetPoint("BOTTOM", row, "BOTTOM", 0, 2)
            row.factionEmblem:SetAlpha(0.6)
            row:HookScript("OnSizeChanged", function(sel) sel.factionEmblem:SetWidth(max(1, sel:GetHeight() - 4)) end)
        end

        row.loadingScreen:SetTexCoord(0, 1, 0, 1)
        if horde then
            row.loadingScreen:SetColorTexture(0.22, 0.03, 0.03, 1)
            row.factionEmblem:SetTexture("Interface\\Timer\\Horde-Logo")
        else
            row.loadingScreen:SetColorTexture(0.03, 0.08, 0.22, 1)
            row.factionEmblem:SetTexture("Interface\\Timer\\Alliance-Logo")
        end

        row.factionEmblem:SetWidth(max(1, row:GetHeight() - 4))
        row.loadingScreen:Show()
        row.factionEmblem:Show()
    else
        row.loadingScreen:Hide()
    end

    TILE_STYLE.SyncFade(row)

    row.text:ClearAllPoints()
    row.info:ClearAllPoints()
    if row.subText == nil then
        row.subText = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
        row.subText:SetJustifyH("LEFT")
        row.subText:SetWordWrap(false)
    end

    if row.typeIcon == nil then
        row.typeIcon = row:CreateTexture(nil, "ARTWORK")
        row.questCount = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
        row.questCount:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", -6, 6)
        row.questCount:SetJustifyH("RIGHT")
        row.bossCount = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
        row.bossCount:SetJustifyH("RIGHT")
        row.questCountHover = CreateFrame("Frame", nil, row)
        row.questCountHover:SetAllPoints(row.questCount)
        row.questCountHover:SetFrameLevel(row:GetFrameLevel() + 2)
        row.questCountHover:EnableMouse(true)
        if row.questCountHover.SetMouseClickEnabled then
            row.questCountHover:SetMouseClickEnabled(false)
        else
            row.questCountHover:SetScript("OnMouseUp", function(sel)
                local parent = sel:GetParent()
                if parent.Click then parent:Click() end
            end)
        end

        row.questCountHover:SetScript("OnEnter", function(sel)
            local parent = sel:GetParent()
            if parent.LockHighlight then parent:LockHighlight() end
            GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
            GameTooltip:SetText(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_QUESTS")))
            GameTooltip:AddLine(format(AzerothCompendium:Trans("LID_QUESTSCOMPLETED"), parent.questsDone or 0, parent.questsTotal or 0), 1, 1, 1)
            if parent.achievementDone == true then
                GameTooltip:AddLine(AzerothCompendium:Trans("LID_DUNGEONACHIEVEMENTDONE"), 0.25, 1, 0.25)
            elseif parent.achievementDone == false then
                GameTooltip:AddLine(AzerothCompendium:Trans("LID_DUNGEONACHIEVEMENTOPEN"), 1, 1, 1)
            end
            GameTooltip:AddLine(AzerothCompendium:Trans("LID_QUESTSCOMPLETEDHINT"), 0.6, 0.6, 0.6, true)
            GameTooltip:Show()
        end)

        row.questCountHover:SetScript("OnLeave", function(sel)
            local parent = sel:GetParent()
            if parent.UnlockHighlight then parent:UnlockHighlight() end
            AzerothCompendium:HideGameTooltip()
        end)

        row.realsCount = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
        row.realsCount:SetPoint("BOTTOM", row, "BOTTOM", 0, 6)
        row.realsCount:SetJustifyH("CENTER")
        row.realsHover = CreateFrame("Frame", nil, row)
        row.realsHover:SetAllPoints(row.realsCount)
        row.realsHover:SetFrameLevel(row:GetFrameLevel() + 2)
        row.realsHover:EnableMouse(true)
        if row.realsHover.SetMouseClickEnabled then
            row.realsHover:SetMouseClickEnabled(false)
        else
            row.realsHover:SetScript("OnMouseUp", function(sel)
                local parent = sel:GetParent()
                if parent.Click then parent:Click() end
            end)
        end

        row.realsHover:SetScript("OnEnter", function(sel)
            local parent = sel:GetParent()
            if parent.entry == nil then return end
            if parent.LockHighlight then parent:LockHighlight() end
            AzerothCompendium:ShowInstanceDailyRealsTooltip(sel, parent.entry)
        end)

        row.realsHover:SetScript("OnLeave", function(sel)
            local parent = sel:GetParent()
            if parent.UnlockHighlight then parent:UnlockHighlight() end
            AzerothCompendium:HideGameTooltip()
        end)

        row.locationPins = {CreateLocationPin(row, LOCATION_PINS.entrance), CreateLocationPin(row, LOCATION_PINS.path), CreateLocationPin(row, LOCATION_PINS.meetingStone), CreateLocationPin(row, LOCATION_PINS.vendor)}
        row.legacyIcon = CreateFrame("Frame", nil, row)
        row.legacyIcon:SetSize(14, 20)
        row.legacyIcon:SetPoint("RIGHT", row.questCount, "LEFT", -5, 1)
        row.legacyIcon:SetFrameLevel(row:GetFrameLevel() + 2)
        row.legacyIcon:EnableMouse(true)
        if row.legacyIcon.SetMouseClickEnabled then
            row.legacyIcon:SetMouseClickEnabled(false)
        else
            row.legacyIcon:SetScript("OnMouseUp", function(sel)
                local parent = sel:GetParent()
                if parent.Click then parent:Click() end
            end)
        end

        row.legacyIcon.texture = row.legacyIcon:CreateTexture(nil, "ARTWORK")
        row.legacyIcon.texture:SetAllPoints(row.legacyIcon)
        if C_Texture ~= nil and type(C_Texture.GetAtlasInfo) == "function" and C_Texture.GetAtlasInfo("Legacy-Tree-Frame-Points-Icon") ~= nil then
            row.legacyIcon.texture:SetAtlas("Legacy-Tree-Frame-Points-Icon")
        elseif C_Texture ~= nil and type(C_Texture.GetAtlasInfo) == "function" and C_Texture.GetAtlasInfo("UI-Legacy-Points-icon-c60") ~= nil then
            row.legacyIcon.texture:SetAtlas("UI-Legacy-Points-icon-c60")
        else
            row.legacyIcon.texture:SetTexture("Interface\\AchievementFrame\\UI-Achievement-Shields")
            row.legacyIcon.texture:SetTexCoord(0, 0.5, 0, 0.5)
        end

        row.legacyIcon.check = row.legacyIcon:CreateTexture(nil, "OVERLAY", nil, 2)
        row.legacyIcon.check:SetSize(14, 14)
        row.legacyIcon.check:SetPoint("CENTER", row.legacyIcon, "CENTER", 0, -1)
        row.legacyIcon.check:SetTexture("Interface\\RaidFrame\\ReadyCheck-Ready")
        row.legacyIcon.check:Hide()
        row.legacyIcon:SetScript("OnEnter", function(sel)
            local parent = sel:GetParent()
            local info = parent.achievementInfo
            if info == nil then return end
            if parent.LockHighlight then parent:LockHighlight() end
            GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
            local title = info.achievementName and info.achievementName ~= "" and info.achievementName or AzerothCompendium:Trans("LID_LEGACYACHIEVEMENT")
            GameTooltip:SetText(title)
            if info.criterionName and info.criterionName ~= "" then
                local statusIcon = info.done and "|TInterface\\RaidFrame\\ReadyCheck-Ready:12:12|t " or "|TInterface\\RaidFrame\\ReadyCheck-NotReady:12:12|t "
                GameTooltip:AddLine(statusIcon .. info.criterionName, info.done and 0.25 or 1, 1, info.done and 0.25 or 1)
            end

            if info.done then
                GameTooltip:AddLine(AzerothCompendium:Trans("LID_LEGACYACHIEVEMENTDONE"), 0.25, 1, 0.25)
            else
                GameTooltip:AddLine(AzerothCompendium:Trans("LID_LEGACYACHIEVEMENTOPEN"), 1, 1, 1)
            end

            if info.progressTotal and info.progressTotal > 1 then
                local progressDone = info.progressDone or 0
                local allDone = info.parentCompleted or progressDone >= info.progressTotal
                GameTooltip:AddLine(format("%s: %d/%d", title, progressDone, info.progressTotal), allDone and 0.25 or 0.7, allDone and 1 or 0.7, allDone and 0.25 or 0.7)
            end

            GameTooltip:Show()
        end)

        row.legacyIcon:SetScript("OnLeave", function(sel)
            local parent = sel:GetParent()
            if parent.UnlockHighlight then parent:UnlockHighlight() end
            AzerothCompendium:HideGameTooltip()
        end)

        row.clearedIcon = CreateFrame("Frame", nil, row)
        row.clearedIcon:SetSize(32, 32)
        row.clearedIcon:SetPoint("CENTER", row, "CENTER", 0, 0)
        row.clearedIcon:SetFrameLevel(row:GetFrameLevel() + 3)
        row.clearedIcon:EnableMouse(true)
        if row.clearedIcon.SetMouseClickEnabled then
            row.clearedIcon:SetMouseClickEnabled(false)
        else
            row.clearedIcon:SetScript("OnMouseUp", function(sel)
                local parent = sel:GetParent()
                if parent.Click then parent:Click() end
            end)
        end

        row.clearedIcon.texture = row.clearedIcon:CreateTexture(nil, "ARTWORK")
        row.clearedIcon.texture:SetAllPoints(row.clearedIcon)
        row.clearedIcon:SetScript("OnEnter", function(sel)
            local parent = sel:GetParent()
            local info = parent.clearedInfo
            local entry = parent.entry
            if info == nil or not info.cleared or entry == nil then return end
            if parent.LockHighlight then parent:LockHighlight() end
            local isRaid = entry.type == "raid"
            GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
            GameTooltip:SetText(AzerothCompendium:Trans(isRaid and "LID_RAIDCLEARED" or "LID_DUNGEONCLEARED"))
            GameTooltip:AddLine(AzerothCompendium:Trans(isRaid and "LID_RAIDCLEAREDDESC" or "LID_DUNGEONCLEAREDDESC"), 0.25, 1, 0.25, true)
            AzerothCompendium:AddInstanceProgressTooltipLines(entry, info)
            GameTooltip:Show()
        end)

        row.clearedIcon:SetScript("OnLeave", function(sel)
            local parent = sel:GetParent()
            if parent.UnlockHighlight then parent:UnlockHighlight() end
            AzerothCompendium:HideGameTooltip()
        end)

        row:HookScript("OnSizeChanged", function(sel)
            AzerothCompendium:LayoutInstanceHeader(sel)
            AzerothCompendium:SizeInstanceClearedIcon(sel)
        end)

        row:HookScript("OnEnter", function(sel)
            AzerothCompendium:ShowInstanceCardTooltip(sel)
        end)

        row:HookScript("OnLeave", function()
            AzerothCompendium:HideGameTooltip()
        end)

        row.attuneIcon = CreateFrame("Frame", nil, row)
        row.attuneIcon:SetSize(16, 16)
        row.attuneIcon:SetPoint("RIGHT", row.questCount, "LEFT", -6, 0)
        row.attuneIcon:SetFrameLevel(row:GetFrameLevel() + 2)
        row.attuneIcon:EnableMouse(true)
        row.attuneIcon:SetScript("OnMouseUp", function(sel, button)
            local parent = sel:GetParent()
            if parent.Click then parent:Click(button) end
            if button == "LeftButton" then AzerothCompendium:ShowCompendiumQuestsTab() end
        end)

        row.attuneIcon.texture = row.attuneIcon:CreateTexture(nil, "ARTWORK")
        row.attuneIcon.texture:SetAllPoints(row.attuneIcon)
        row.attuneIcon.texture:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        row.attuneIcon:SetScript("OnEnter", function(sel)
            local parent = sel:GetParent()
            local attunement = AzerothCompendium:GetAttunement(parent.entry)
            if attunement == nil then return end
            if parent.LockHighlight then parent:LockHighlight() end
            GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
            GameTooltip:SetText(AzerothCompendium:Trans("LID_QUESTTREEATTUNE"))
            local name = AzerothCompendium:GetItemDisplay(attunement.key) or tostring(attunement.key)
            if AzerothCompendium:IsAttuned(parent.entry) then
                local hasKey, inBank = AzerothCompendium:HasAttunementKey(attunement.key)
                GameTooltip:AddLine(name .. ": " .. AzerothCompendium:FormatAttunementKeyStatus(true, hasKey and inBank), 0.25, 1, 0.25)
            else
                GameTooltip:AddLine(name .. ": " .. AzerothCompendium:Trans("LID_ATTUNENOKEY"), 1, 0.25, 0.25)
            end

            GameTooltip:AddLine(AzerothCompendium:Trans("LID_ATTUNEHINT"), 0.6, 0.6, 0.6, true)
            GameTooltip:Show()
        end)

        row.attuneIcon:SetScript("OnLeave", function(sel)
            local parent = sel:GetParent()
            if parent.UnlockHighlight then parent:UnlockHighlight() end
            AzerothCompendium:HideGameTooltip()
        end)
    end

    row.subText:Hide()
    row.typeIcon:Hide()
    row.questCount:Hide()
    row.bossCount:Hide()
    row.questCountHover:Hide()
    row.realsCount:Hide()
    row.realsHover:Hide()
    row.legacyIcon:Hide()
    row.clearedIcon:Hide()
    row.attuneIcon:Hide()
    for _, pin in ipairs(row.locationPins) do
        pin:Hide()
    end
    for _, icon in pairs(row.sideIcons or {}) do
        icon:Hide()
    end

    if UsesLoadingScreens() and not inst.levelGroup then
        row.loadingShade:Show()
        row.text:SetFontObject("GameFontNormal")
        local fontFile, _, fontFlags = row.text:GetFont()
        if fontFile then row.text:SetFont(fontFile, INSTANCE_NAME_FONT_SIZE, fontFlags) end
        row.text:SetWordWrap(false)
        if row.text.SetMaxLines then row.text:SetMaxLines(1) end
        if row.subText.SetMaxLines then row.subText:SetMaxLines(1) end
        row.bossCount:SetWordWrap(false)
        if row.bossCount.SetMaxLines then row.bossCount:SetMaxLines(1) end
        local textX = 6
        local typeIcon = AzerothCompendium:GetQuestTagIcon(INSTANCE_TYPE_TAGS[inst.type or listKind])
        if typeIcon then
            row.typeIcon:ClearAllPoints()
            if typeIcon[2] and not typeIcon[3] then
                row.typeIcon:SetTexCoord(0, 1, 0, 1)
                row.typeIcon:SetAtlas(typeIcon[1])
                row.typeIcon:SetSize(INSTANCE_TYPE_ATLAS_SIZE, INSTANCE_TYPE_ATLAS_SIZE)
                row.typeIcon:SetPoint("TOPLEFT", row, "TOPLEFT", INSTANCE_TYPE_ICON_OFFSET - INSTANCE_TYPE_ATLAS_INSET, INSTANCE_TYPE_ATLAS_INSET - INSTANCE_TYPE_ICON_OFFSET)
            elseif typeIcon[2] then
                row.typeIcon:SetTexCoord(0, 1, 0, 1)
                row.typeIcon:SetAtlas(typeIcon[1])
                row.typeIcon:SetSize(INSTANCE_TYPE_ICON_SIZE, INSTANCE_TYPE_ICON_SIZE)
                row.typeIcon:SetPoint("TOPLEFT", row, "TOPLEFT", INSTANCE_TYPE_ICON_OFFSET, -INSTANCE_TYPE_ICON_OFFSET)
            else
                row.typeIcon:SetTexture(typeIcon[1])
                row.typeIcon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
                row.typeIcon:SetSize(INSTANCE_TYPE_ICON_SIZE, INSTANCE_TYPE_ICON_SIZE)
                row.typeIcon:SetPoint("TOPLEFT", row, "TOPLEFT", INSTANCE_TYPE_ICON_OFFSET, -INSTANCE_TYPE_ICON_OFFSET)
            end

            textX = INSTANCE_TYPE_ICON_OFFSET + INSTANCE_TYPE_ICON_SIZE + 3
            row.typeIcon:Show()
        end

        local textY = -INSTANCE_TYPE_ICON_OFFSET - INSTANCE_TYPE_ICON_SIZE / 2
        local textRight = UpdateLocationPins(row, inst) - 2
        local bossTotal = (inst.type == "dungeon" or inst.type == "raid") and AzerothCompendium:GetInstanceBossCount(inst) or 0
        if bossTotal > 0 then
            row.bossCount:SetText(format("|TInterface\\TargetingFrame\\UI-TargetingFrame-Skull:14:14|t %s", format(AzerothCompendium:Trans("LID_BOSSCOUNT"), bossTotal)))
            row.bossCount:Show()
        end

        row.headerLayout = {
            textX = textX,
            pinRight = textRight,
            textY = textY,
            hasBossCount = bossTotal > 0
        }
        row.text:SetPoint("LEFT", row, "TOPLEFT", textX, textY)
        row.text:SetPoint("RIGHT", row, "TOPRIGHT", textRight, textY)
        row.subText:ClearAllPoints()
        row.subText:SetPoint("TOPLEFT", row.text, "BOTTOMLEFT", 0, -2)
        row.subText:SetPoint("TOPRIGHT", row.text, "BOTTOMRIGHT", 0, -2)
        row.info:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", 6, 6)
        row.info:SetJustifyH("LEFT")
        row.info:SetTextColor(1, 1, 1)
    else
        row.headerLayout = nil
        row.headerHasLine2 = false
        row.loadingShade:Hide()
        row.text:SetFontObject("GameFontNormalSmall")
        row.text:SetWordWrap(false)
        if row.text.SetMaxLines then row.text:SetMaxLines(1) end
        row.info:SetPoint("RIGHT", row, "RIGHT", -6, 0)
        row.info:SetJustifyH("RIGHT")
        row.info:SetTextColor(0.5, 0.5, 0.5)
        row.text:SetPoint("LEFT", row, "LEFT", 6, 0)
        row.text:SetPoint("RIGHT", row.info, "LEFT", -4, 0)
    end
end

function AzerothCompendium:LayoutInstanceHeader(row)
    if row == nil or row.headerLayout == nil or row.text == nil then return end
    local layout = row.headerLayout
    local textX, pinRight, textY = layout.textX, layout.pinRight, layout.textY
    if not layout.hasBossCount or row.bossCount == nil or not row.bossCount:IsShown() then
        row.headerHasLine2 = row.subText ~= nil and row.subText:IsShown()
        row.text:ClearAllPoints()
        row.text:SetPoint("LEFT", row, "TOPLEFT", textX, textY)
        row.text:SetPoint("RIGHT", row, "TOPRIGHT", pinRight, textY)
        if row.subText ~= nil then
            row.subText:ClearAllPoints()
            row.subText:SetPoint("TOPLEFT", row.text, "BOTTOMLEFT", 0, -2)
            row.subText:SetPoint("TOPRIGHT", row.text, "BOTTOMRIGHT", 0, -2)
        end

        return
    end

    local nameW = row.text.GetUnboundedStringWidth and row.text:GetUnboundedStringWidth() or (row.text.GetStringWidth and row.text:GetStringWidth()) or 0
    local bossW = row.bossCount.GetUnboundedStringWidth and row.bossCount:GetUnboundedStringWidth() or (row.bossCount.GetStringWidth and row.bossCount:GetStringWidth()) or 0
    local rowW = row.GetWidth and row:GetWidth() or 0
    local avail = rowW - textX + pinRight
    local fitsLine1 = rowW <= 0 or (nameW + 10 + bossW <= avail)
    row.headerHasLine2 = (not fitsLine1) or (row.subText ~= nil and row.subText:IsShown())
    if fitsLine1 then
        row.bossCount:ClearAllPoints()
        row.bossCount:SetJustifyH("RIGHT")
        row.bossCount:SetPoint("RIGHT", row, "TOPRIGHT", pinRight, textY)
        row.text:ClearAllPoints()
        row.text:SetPoint("LEFT", row, "TOPLEFT", textX, textY)
        row.text:SetPoint("RIGHT", row, "TOPRIGHT", pinRight - bossW - 6, textY)
        if row.subText ~= nil then
            row.subText:ClearAllPoints()
            row.subText:SetPoint("TOPLEFT", row.text, "BOTTOMLEFT", 0, -2)
            row.subText:SetPoint("RIGHT", row, "RIGHT", -6, 0)
        end
    else
        row.text:ClearAllPoints()
        row.text:SetPoint("LEFT", row, "TOPLEFT", textX, textY)
        row.text:SetPoint("RIGHT", row, "TOPRIGHT", pinRight, textY)
        if row.subText ~= nil and row.subText:IsShown() then
            row.bossCount:ClearAllPoints()
            row.bossCount:SetJustifyH("RIGHT")
            row.bossCount:SetPoint("TOP", row.text, "BOTTOM", 0, -2)
            row.bossCount:SetPoint("RIGHT", row, "RIGHT", -6, 0)
            row.subText:ClearAllPoints()
            row.subText:SetPoint("TOPLEFT", row.text, "BOTTOMLEFT", 0, -2)
            row.subText:SetPoint("RIGHT", row.bossCount, "LEFT", -6, 0)
        else
            row.bossCount:ClearAllPoints()
            row.bossCount:SetJustifyH("LEFT")
            row.bossCount:SetPoint("TOPLEFT", row.text, "BOTTOMLEFT", 0, -2)
        end
    end
end

function AzerothCompendium:AddInstanceProgressTooltipLines(inst, clearedInfo)
    if inst == nil then return end
    local cleared = clearedInfo or AzerothCompendium:GetInstanceClearedInfo(inst)
    if cleared ~= nil and cleared.cleared then
        if cleared.kills ~= nil and cleared.kills > 0 then
            GameTooltip:AddLine(format(AzerothCompendium:Trans("LID_INSTANCECLEAREDKILLS"), cleared.kills), 0.25, 1, 0.25)
        elseif cleared.achievementName ~= nil and cleared.achievementName ~= "" then
            GameTooltip:AddLine(format("%s (%s)", format(AzerothCompendium:Trans("LID_CARDTOOLTIP_ENDBOSS"), 1, 1), cleared.achievementName), 0.25, 1, 0.25)
        else
            GameTooltip:AddLine(format(AzerothCompendium:Trans("LID_CARDTOOLTIP_ENDBOSS"), 1, 1), 0.25, 1, 0.25)
        end
    else
        GameTooltip:AddLine(format(AzerothCompendium:Trans("LID_CARDTOOLTIP_ENDBOSS"), 0, 1), 1, 1, 1)
    end

    local _, done, total, achievement, achievementInfo = AzerothCompendium:GetInstanceCompletion(inst)
    if achievementInfo ~= nil then
        local achDone = achievement == true and 1 or 0
        GameTooltip:AddLine(format(AzerothCompendium:Trans("LID_CARDTOOLTIP_LEGACY"), achDone, 1), achDone == 1 and 0.25 or 1, 1, achDone == 1 and 0.25 or 1)
    end

    GameTooltip:AddLine(format(AzerothCompendium:Trans("LID_CARDTOOLTIP_QUESTS"), done, total), done == total and 0.25 or 1, 1, done == total and 0.25 or 1)
    local tmog = AzerothCompendium:GetInstanceTransmogProgress(inst)
    if tmog ~= nil and tmog.total > 0 then
        GameTooltip:AddLine(format(AzerothCompendium:Trans("LID_CARDTOOLTIP_TRANSMOGS"), tmog.collected, tmog.total), tmog.complete and 0.25 or 1, 1, tmog.complete and 0.25 or 1)
    end

    local recipes = AzerothCompendium:GetInstanceRecipeProgress(inst)
    if recipes ~= nil and recipes.total > 0 then
        local allLearned = recipes.learned >= recipes.total
        GameTooltip:AddLine(format(AzerothCompendium:Trans("LID_CARDTOOLTIP_RECIPES"), recipes.learned, recipes.total), allLearned and 0.25 or 1, 1, allLearned and 0.25 or 1)
    end

    local keyOwned, keyTotal = AzerothCompendium:GetInstanceKeyStatus(inst)
    if keyOwned ~= nil then
        local hasKey = keyOwned >= keyTotal
        GameTooltip:AddLine(format(AzerothCompendium:Trans("LID_CARDTOOLTIP_KEY"), keyOwned, keyTotal), hasKey and 0.25 or 1, 1, hasKey and 0.25 or 1)
    end

    if inst.type == "dungeon" and AzerothCompendium:IsDailyRealsActive() then
        local realsDone, realsTotal = AzerothCompendium:GetInstanceDailyRealProgress(inst)
        if realsTotal > 0 then
            local r, g, b = 1, 1, 1
            if realsDone >= realsTotal then
                r, g, b = 0.25, 1, 0.25
            elseif realsDone > 0 then
                r, g, b = 1, 0.9, 0.55
            end

            GameTooltip:AddLine(format("%d/%d %s", realsDone, realsTotal, AzerothCompendium:Trans("LID_UNDERMINEREALS")), r, g, b)
        end
    end

    local bestTime = AzerothCompendium:GetInstanceBestRunTime(inst)
    if bestTime ~= nil then
        GameTooltip:AddLine(format(AzerothCompendium:Trans("LID_CARDTOOLTIP_BESTTIME"), AzerothCompendium:FormatRunDuration(bestTime)), 1, 0.9, 0.55)
    end
end

function AzerothCompendium:ShowInstanceCardTooltip(row)
    local inst = row and row.entry
    if inst == nil or inst.levelGroup or (inst.type ~= "dungeon" and inst.type ~= "raid") then return end
    GameTooltip:SetOwner(row, "ANCHOR_RIGHT")
    GameTooltip:SetText(AzerothCompendium:GetInstanceName(inst))
    AzerothCompendium:AddInstanceProgressTooltipLines(inst, row.clearedInfo)
    GameTooltip:Show()
end

function AzerothCompendium:RefreshHoveredInstanceTooltip()
    if GameTooltip == nil or not GameTooltip:IsShown() then return end
    local owner = GameTooltip:GetOwner()
    if type(owner) ~= "table" or (owner.IsMouseOver ~= nil and not owner:IsMouseOver()) then return end
    if owner.entry ~= nil and (owner.entry.type == "dungeon" or owner.entry.type == "raid") then
        AzerothCompendium:ShowInstanceCardTooltip(owner)
        return
    end
    local parent = owner.GetParent and owner:GetParent()
    if parent ~= nil and parent.clearedIcon == owner and parent.entry ~= nil then
        local onEnter = owner:GetScript("OnEnter")
        if onEnter ~= nil then onEnter(owner) end
    end
end

function AzerothCompendium:ApplyClearedCheckmarkStyle(texture, gold)
    if texture == nil then return end
    local hasAtlas = C_Texture ~= nil and type(C_Texture.GetAtlasInfo) == "function"
    if gold then
        if hasAtlas and C_Texture.GetAtlasInfo("common-icon-checkmark-yellow") ~= nil then
            texture:SetAtlas("common-icon-checkmark-yellow")
            if texture.SetDesaturated then texture:SetDesaturated(false) end
            texture:SetVertexColor(1, 1, 1, 1)
        else
            texture:SetTexture("Interface\\RaidFrame\\ReadyCheck-Ready")
            texture:SetTexCoord(0, 1, 0, 1)
            if texture.SetDesaturated then texture:SetDesaturated(true) end
            texture:SetVertexColor(1, 0.82, 0, 1)
        end
    else
        if hasAtlas and C_Texture.GetAtlasInfo("common-icon-checkmark") ~= nil then
            texture:SetAtlas("common-icon-checkmark")
            if texture.SetDesaturated then texture:SetDesaturated(false) end
            texture:SetVertexColor(1, 1, 1, 1)
        else
            texture:SetTexture("Interface\\RaidFrame\\ReadyCheck-Ready")
            texture:SetTexCoord(0, 1, 0, 1)
            if texture.SetDesaturated then texture:SetDesaturated(false) end
            texture:SetVertexColor(1, 1, 1, 1)
        end
    end
end

function AzerothCompendium:QueueInstanceGoldCheck(inst)
    if inst == nil then return end
    local state = AzerothCompendium.InstanceGoldCheck
    if state == nil then
        state = {queue = {}, queued = {}, index = 1, pending = false}
        AzerothCompendium.InstanceGoldCheck = state
    end
    if state.queued[inst] then return end
    state.queued[inst] = true
    state.queue[#state.queue + 1] = inst
    if not state.pending then
        state.pending = true
        AzerothCompendium:After(0, function() AzerothCompendium:ProcessInstanceGoldCheck() end, "AzerothCompendium:GoldCheck")
    end
end

function AzerothCompendium:UpdateVisibleGoldCheckmark(inst, isGold)
    if compendium == nil then return end
    if compendium.overview and compendium.overview:IsShown() then
        for _, row in ipairs(compendium.overview.rows or {}) do
            if row:IsShown() then
                for _, tile in ipairs(row.tiles or {}) do
                    if tile:IsShown() and tile.entry == inst and tile.clearedIcon and tile.clearedIcon:IsShown() then
                        AzerothCompendium:ApplyClearedCheckmarkStyle(tile.clearedIcon.texture, isGold)
                    end
                end
            end
        end
    end
    if compendium.instancePopup and compendium.instancePopup:IsShown() and compendium.instances then
        for _, row in ipairs(compendium.instances.rows or {}) do
            if row:IsShown() and row.entry == inst and row.clearedIcon and row.clearedIcon:IsShown() then
                AzerothCompendium:ApplyClearedCheckmarkStyle(row.clearedIcon.texture, isGold)
            end
        end
    end
end

function AzerothCompendium:ProcessInstanceGoldCheck()
    local state = AzerothCompendium.InstanceGoldCheck
    if state == nil then return end
    state.pending = false
    if compendium == nil or not compendium:IsShown() then
        if compendium ~= nil and (state.index or 1) <= #state.queue then compendium.viewDirty = true end
        wipe(state.queue)
        wipe(state.queued)
        state.index = 1
        return
    end

    local queue = state.queue
    local total = #queue
    if total == 0 then return end
    local getMs = debugprofilestop
    local deadline = getMs and (getMs() + 6) or 0
    local idx = state.index or 1
    while idx <= total do
        local inst = queue[idx]
        idx = idx + 1
        if inst ~= nil then
            state.queued[inst] = nil
            local isGold = AzerothCompendium:IsInstanceGoldComplete(inst) == true
            AzerothCompendium:UpdateVisibleGoldCheckmark(inst, isGold)
        end
        if getMs == nil or getMs() >= deadline then break end
    end

    if idx > total then
        wipe(queue)
        state.index = 1
    else
        state.index = idx
        state.pending = true
        AzerothCompendium:After(0, function() AzerothCompendium:ProcessInstanceGoldCheck() end, "AzerothCompendium:GoldCheck")
    end
end

function AzerothCompendium:SizeInstanceClearedIcon(row)
    if row == nil or row.clearedIcon == nil or not row.clearedIcon:IsShown() then return end
    local size = 16
    local offsetY = 0
    if UsesLoadingScreens() and (row.entry == nil or not row.entry.levelGroup) then
        local rowH = row.GetHeight and row:GetHeight() or INSTANCE_ROW_H
        if rowH <= 0 then rowH = INSTANCE_ROW_H end
        size = max(22, min(44, floor(rowH * 0.30)))
        if row.headerHasLine2 and rowH < 105 then offsetY = -4 end
    end

    row.clearedIcon:SetSize(size, size)
    row.clearedIcon:ClearAllPoints()
    row.clearedIcon:SetPoint("CENTER", row, "CENTER", 0, offsetY)
end

function AzerothCompendium:UpdateReputationBar(row, inst)
    local factionID = UsesLoadingScreens() and not inst.levelGroup and inst.factionID
    local rep = factionID and AzerothCompendium:GetFactionReputation(factionID)
    if not rep then
        if row.repBar then row.repBar:Hide() end
        return
    end

    if row.repBar == nil then
        row.repBar = AzerothCompendium:CreateReputationBar(row, 14)
        row.repBar:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", 6, 6)
        row.repBar:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", -6, 6)
    end

    AzerothCompendium:ApplyReputationBar(row.repBar, rep)
    row.repBar:SetFrameLevel(row:GetFrameLevel() + 2)
    row.repBar:Show()
end

function AzerothCompendium:CreateReputationBar(parent, height)
    local bar = CreateFrame("StatusBar", nil, parent)
    bar.acoKeepLight = true
    bar:SetHeight(height)
    bar:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
    bar.background = bar:CreateTexture(nil, "BACKGROUND")
    bar.background:SetAllPoints(bar)
    bar.background:SetColorTexture(0, 0, 0, 0.6)
    bar.text = bar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    bar.text:SetPoint("LEFT", bar, "LEFT", 4, 0)
    bar.text:SetPoint("RIGHT", bar, "RIGHT", -4, 0)
    bar.text:SetWordWrap(false)
    return bar
end

function AzerothCompendium:ApplyReputationBar(bar, rep, name)
    local standing, barMin, barMax, value = rep.standing, rep.barMin, rep.barMax, rep.value
    local color = FACTION_BAR_COLORS and FACTION_BAR_COLORS[standing] or {r = 0, g = 0.6, b = 0.1}
    local maxValue = max(1, barMax - barMin)
    bar:SetStatusBarColor(color.r, color.g, color.b)
    bar:SetMinMaxValues(0, maxValue)
    bar:SetValue(min(maxValue, max(0, value - barMin)))
    local label = _G["FACTION_STANDING_LABEL" .. standing] or ""
    local status = standing >= 8 and label or format("%s %d/%d", label, value - barMin, maxValue)
    bar.text:SetText(name and format("%s - %s", name, status) or status)
end

local function UpdateInstanceRow(row, inst)
    row.entry = inst
    UpdateInstanceBackground(row, inst)
    local wing = AzerothCompendium:GetInstanceWingName(inst)
    if wing and row.subText and UsesLoadingScreens() then
        row.text:SetText(wing)
        row.subText:SetText(AzerothCompendium:GetInstanceBaseName(inst))
        row.subText:Show()
    else
        row.text:SetText(AzerothCompendium:GetInstanceName(inst))
        local currencySub = inst.currencyID and row.subText and UsesLoadingScreens() and AzerothCompendium:GetCurrencySubText(inst.currencyID)
        if currencySub then
            row.subText:SetText(currencySub)
            row.subText:Show()
        end
    end

    AzerothCompendium:LayoutInstanceHeader(row)

    if inst.minLevel and inst.maxLevel and inst.minLevel == inst.maxLevel then
        row.info:SetText(inst.minLevel)
    elseif inst.minLevel and inst.maxLevel then
        row.info:SetText(inst.minLevel .. "-" .. inst.maxLevel)
    else
        row.info:SetText("")
    end

    local players = UsesLoadingScreens() and not inst.levelGroup and AzerothCompendium:GetRaidSize(inst)
    if players then
        local playersText = format(AzerothCompendium:Trans("LID_PLAYERCOUNT"), tostring(players))
        local level = row.info:GetText()
        row.info:SetText(level and level ~= "" and format("%s (%s)", level, playersText) or playersText)
    end

    AzerothCompendium:UpdateReputationBar(row, inst)
    if listKind == "dungeon" or listKind == "raid" then
        local _, done, total, achievement, achievementInfo = AzerothCompendium:GetInstanceCompletion(inst)
        local questsCompleted = done == total
        if questsCompleted then
            row.questCount:SetTextColor(0.25, 1, 0.25)
        else
            row.questCount:SetTextColor(1, 1, 1)
        end

        row.questCount:SetText(format("|T%s:14:14|t %d/%d", QUEST_COUNT_ICON, done, total))
        row.questCount:Show()
        row.questsDone = done
        row.questsTotal = total
        row.achievementDone = achievement
        row.achievementInfo = achievementInfo
        row.questCountHover:Show()
        local clearedInfo = not inst.levelGroup and AzerothCompendium:GetInstanceClearedInfo(inst) or nil
        local fullyCompleted = clearedInfo ~= nil and clearedInfo.cleared == true and achievement ~= false and questsCompleted
        row.clearedInfo = fullyCompleted and clearedInfo or nil
        if fullyCompleted then
            local isGold = AzerothCompendium:IsInstanceGoldComplete(inst, true)
            if isGold == nil then
                AzerothCompendium:QueueInstanceGoldCheck(inst)
                isGold = false
            end
            row.transmogInfo = nil
            AzerothCompendium:ApplyClearedCheckmarkStyle(row.clearedIcon.texture, isGold == true)
            row.clearedIcon:Show()
            AzerothCompendium:SizeInstanceClearedIcon(row)
        else
            row.transmogInfo = nil
            row.clearedIcon:Hide()
        end

        if achievementInfo ~= nil and UsesLoadingScreens() and not inst.levelGroup then
            if row.legacyIcon.texture.SetDesaturated then row.legacyIcon.texture:SetDesaturated(not achievement) end
            row.legacyIcon.texture:SetAlpha(achievement and 1 or 0.7)
            row.legacyIcon.check:SetShown(achievement == true)
            row.legacyIcon:Show()
        end

        if listKind == "dungeon" and UsesLoadingScreens() and not inst.levelGroup and AzerothCompendium:IsDailyRealsActive() then
            local realsDone, realsTotal = AzerothCompendium:GetInstanceDailyRealProgress(inst)
            if realsTotal > 0 then
                if realsDone >= realsTotal then
                    row.realsCount:SetTextColor(0.25, 1, 0.25)
                elseif realsDone > 0 then
                    row.realsCount:SetTextColor(1, 0.9, 0.55)
                else
                    row.realsCount:SetTextColor(1, 1, 1)
                end

                row.realsCount:SetText(format("%d/%d |T%s:14:14:0:0:64:64:5:59:5:59|t", realsDone, realsTotal, tostring(AzerothCompendium:GetDailyRealIcon())))
                row.realsCount:Show()
                row.realsHover:Show()
            end
        end

        local attunement = AzerothCompendium:RequiresAttunement(inst) and AzerothCompendium:GetAttunement(inst)
        if attunement and attunement.key ~= nil then
            local _, _, _, _, icon = AzerothCompendium:GetItemDisplay(attunement.key)
            local attuned = AzerothCompendium:IsAttuned(inst)
            row.attuneIcon:ClearAllPoints()
            if row.legacyIcon:IsShown() then
                row.attuneIcon:SetPoint("RIGHT", row.legacyIcon, "LEFT", -4, -1)
            else
                row.attuneIcon:SetPoint("RIGHT", row.questCount, "LEFT", -6, 0)
            end
            row.attuneIcon.texture:SetTexture(icon or 134400)
            row.attuneIcon.texture:SetDesaturated(not attuned)
            row.attuneIcon.texture:SetAlpha(attuned and 1 or 0.6)
            row.attuneIcon:Show()
        end
    end

    if row.selectionBorder == nil then
        row.selectionBorder = {}
        for index = 1, 4 do
            local edge = row:CreateTexture(nil, "OVERLAY")
            edge:SetColorTexture(1, 0.82, 0, 1)
            row.selectionBorder[index] = edge
        end
        row.selectionBorder[1]:SetPoint("TOPLEFT")
        row.selectionBorder[1]:SetPoint("TOPRIGHT")
        row.selectionBorder[1]:SetHeight(2)
        row.selectionBorder[2]:SetPoint("BOTTOMLEFT")
        row.selectionBorder[2]:SetPoint("BOTTOMRIGHT")
        row.selectionBorder[2]:SetHeight(2)
        row.selectionBorder[3]:SetPoint("TOPLEFT")
        row.selectionBorder[3]:SetPoint("BOTTOMLEFT")
        row.selectionBorder[3]:SetWidth(2)
        row.selectionBorder[4]:SetPoint("TOPRIGHT")
        row.selectionBorder[4]:SetPoint("BOTTOMRIGHT")
        row.selectionBorder[4]:SetWidth(2)
        TILE_STYLE.AddSelectionCorners(row)
    end
    for _, edge in ipairs(row.selectionBorder) do edge:SetShown(selectedInstance == inst) end
    if selectedInstance == inst then
        row.text:SetTextColor(1, 0.82, 0)
        row.selected:Show()
    else
        row.text:SetTextColor(0.9, 0.9, 0.9)
        row.selected:Hide()
    end
end

local function UsesBossPortraits()
    return selectedInstance ~= nil and selectedInstance.vendor ~= true
end

local function AddBossPortrait(row)
    local size = BOSS_PORTRAIT_SIZE
    row.portraitFrame = CreateFrame("Frame", nil, row)
    row.portraitFrame:SetSize(size, size)
    row.portraitFrame:SetPoint("LEFT", row, "LEFT", BOSS_PORTRAIT_X, BOSS_PORTRAIT_Y)
    row.portrait = row.portraitFrame:CreateTexture(nil, "ARTWORK")
    row.portrait:SetSize(size, size)
    row.portrait:SetPoint("CENTER", row.portraitFrame, "CENTER", 0, 0)
    if row.portraitFrame.CreateMaskTexture and row.portrait.AddMaskTexture then
        local mask = row.portraitFrame:CreateMaskTexture()
        mask:SetAllPoints(row.portraitFrame)
        mask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        row.portrait:AddMaskTexture(mask)
        row.portraitZoomable = true
    elseif row.portrait.SetMask then
        row.portrait:SetMask("Interface\\CharacterFrame\\TempPortraitAlphaMask")
    end

    row.rankBorder = AddRankBorder(row.portraitFrame, row.portraitFrame, size)
    row.bossDragon = row.portraitFrame:CreateTexture(nil, "OVERLAY", nil, 2)
    row.bossDragon:SetSize(256 * DRAGON_SCALE, 128 * DRAGON_SCALE)
    row.bossDragon:SetPoint("CENTER", row.portraitFrame, "CENTER", -54 * DRAGON_SCALE, -20 * DRAGON_SCALE)
    row.bossDragon:Hide()
    row.levelBadge = CreateFrame("Frame", nil, row.portraitFrame)
    row.levelBadge:SetSize(LEVEL_BADGE_SIZE, LEVEL_BADGE_SIZE)
    row.levelBadge:SetPoint("CENTER", row.portraitFrame, "CENTER", 19.5 * DRAGON_SCALE, -22 * DRAGON_SCALE)
    row.levelBadge:SetFrameLevel(row.portraitFrame:GetFrameLevel() + 2)
    row.levelRing = row.levelBadge:CreateTexture(nil, "BORDER")
    row.levelRing:SetAllPoints(row.levelBadge)
    row.levelFill = row.levelBadge:CreateTexture(nil, "ARTWORK")
    row.levelFill:SetPoint("TOPLEFT", row.levelBadge, "TOPLEFT", 1.5, -1.5)
    row.levelFill:SetPoint("BOTTOMRIGHT", row.levelBadge, "BOTTOMRIGHT", -1.5, 1.5)
    row.levelFill:SetColorTexture(0.05, 0.04, 0.03, 0.95)
    if row.levelBadge.CreateMaskTexture and row.levelRing.AddMaskTexture then
        local ringMask = row.levelBadge:CreateMaskTexture()
        ringMask:SetAllPoints(row.levelRing)
        ringMask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        row.levelRing:AddMaskTexture(ringMask)
        local fillMask = row.levelBadge:CreateMaskTexture()
        fillMask:SetAllPoints(row.levelFill)
        fillMask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        row.levelFill:AddMaskTexture(fillMask)
    end

    row.levelText = row.levelBadge:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.levelText:SetPoint("CENTER", row.levelBadge, "CENTER", 0.5, 0)
    local fontFile, _, fontFlags = row.levelText:GetFont()
    if fontFile then row.levelText:SetFont(fontFile, LEVEL_BADGE_FONT_SIZE, fontFlags) end
    row.levelSkull = row.levelBadge:CreateTexture(nil, "OVERLAY")
    row.levelSkull:SetSize(LEVEL_BADGE_SIZE - 6, LEVEL_BADGE_SIZE - 6)
    row.levelSkull:SetPoint("CENTER", row.levelBadge, "CENTER", 0, 0)
    row.levelSkull:SetTexture("Interface\\TargetingFrame\\UI-TargetingFrame-Skull")
    row.levelBadge:Hide()
    row.portraitFrame:Hide()
end

local function UpdateBossLevelBadge(row, boss)
    if row.levelBadge == nil then return end
    row.bossDragon:Hide()
    row.levelBadge:Hide()
    local npcID = boss.npcs and boss.npcs[1]
    local rank = not (boss.all or boss.trash) and (boss.classification or npcID and AzerothCompendium.BOSSRANKS and AzerothCompendium.BOSSRANKS[npcID] or DEFAULT_BOSS_RANK) or 0
    local style = LEVEL_BADGE_STYLE[rank] or LEVEL_BADGE_STYLE[0]
    if row.rankBorder then
        row.rankBorder:SetVertexColor(style.ring[1], style.ring[2], style.ring[3], 1)
        row.rankBorder:Show()
    end

    if boss.all or boss.trash then return end
    if style.dragon and AzerothCompendium:IsBossDragonShown(rank) then
        row.bossDragon:SetTexture(MEDIA_PATH .. style.dragon)
        row.bossDragon:Show()
    end

    local bossLevel = AzerothCompendium:GetBossLevel(boss)
    local isSkull = rank == 3 or (bossLevel ~= nil and bossLevel >= LEVEL_SKULL_MIN)
    if bossLevel == nil and not isSkull then return end
    row.levelRing:SetColorTexture(style.ring[1], style.ring[2], style.ring[3], 1)
    if isSkull then
        row.levelText:Hide()
        row.levelSkull:Show()
    else
        local levelString = tostring(bossLevel)
        local shift = levelString:sub(1, 1) == "1" and -1 or 0
        row.levelText:ClearAllPoints()
        if row.levelBadgeBase then
            row.levelText:SetPoint("TOPLEFT", row.levelBadge, "TOPLEFT", 1, 0)
            row.levelText:SetPoint("BOTTOMRIGHT", row.levelBadge, "BOTTOMRIGHT", 1, 0)
        else
            row.levelText:SetPoint("CENTER", row.levelBadge, "CENTER", shift + 0.5, 0)
        end
        row.levelText:SetText(levelString)
        row.levelText:SetTextColor(AzerothCompendium:GetLevelDifficultyColor(bossLevel))
        row.levelText:Show()
        row.levelSkull:Hide()
    end

    if row.levelBadgeBase then
        local badgeSize = isSkull and row.levelBadgeBase or math.max(row.levelBadgeBase, math.ceil(row.levelText.GetUnboundedStringWidth and row.levelText:GetUnboundedStringWidth() or row.levelText:GetStringWidth()) + 5)
        row.levelBadge:SetSize(badgeSize, badgeSize)
    end

    row.levelBadge:Show()
end

local function UpdateBossPortrait(row, boss)
    if row.portrait == nil then return end
    row.text:ClearAllPoints()
    row.info:ClearAllPoints()
    if not UsesBossPortraits() then
        row.portraitFrame:Hide()
        if row.levelLabel then row.levelLabel:Hide() end
        row.info:SetPoint("RIGHT", row, "RIGHT", -6, 0)
        row.text:SetPoint("LEFT", row, "LEFT", 6, 0)
        row.text:SetPoint("RIGHT", row.info, "LEFT", -4, 0)
        return
    end

    row.info:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", -6, 5)
    local npcID = boss.npcs and boss.npcs[1]
    local dragons = not (boss.all or boss.trash) and AzerothCompendium:IsDragonShownForRank(boss.classification or npcID and AzerothCompendium.BOSSRANKS and AzerothCompendium.BOSSRANKS[npcID] or DEFAULT_BOSS_RANK)
    local frameSize = dragons and BOSS_PORTRAIT_SIZE or 42
    local offsetY = (dragons and not (boss.all or boss.trash)) and BOSS_PORTRAIT_Y or 0
    row.portraitFrame:SetSize(frameSize, frameSize)
    row.portraitFrame:ClearAllPoints()
    row.portraitFrame:SetPoint("LEFT", row, "LEFT", dragons and BOSS_PORTRAIT_X or 6, offsetY)
    if row.rankBorder then row.rankBorder:SetSize(frameSize + 3, frameSize + 3) end
    if row.levelBadge then
        row.levelBadge:ClearAllPoints()
        row.levelBadge:SetPoint("CENTER", row.portraitFrame, "CENTER", 19.5 * frameSize / 64, -22 * frameSize / 64)
    end
    local size = row.portraitFrame:GetWidth()
    if boss.all or boss.trash then
        row.portrait:SetTexture(boss.recipes and "Interface\\Icons\\INV_Scroll_03" or boss.all and ALL_PORTRAIT or TRASH_PORTRAIT)
        if row.portraitZoomable then size = size / (1 - 2 * PORTRAIT_ICON_ZOOM) end
    else
        local applied = false
        if boss.model ~= nil and SetPortraitTextureFromCreatureDisplayID then applied = pcall(SetPortraitTextureFromCreatureDisplayID, row.portrait, boss.model) end
        if not applied then row.portrait:SetTexture(BOSS_PORTRAIT_FALLBACK) end
    end

    row.portrait:SetSize(size, size)
    UpdateBossLevelBadge(row, boss)
    row.levelBadge:Hide()
    row.portraitFrame:Show()
    if row.levelLabel == nil then
        row.levelLabel = row:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
        row.levelLabel:SetJustifyH("LEFT")
        row.levelLabel:SetTextColor(0.6, 0.6, 0.6)
    end

    local bossLevel = not (boss.all or boss.trash) and AzerothCompendium:GetBossLevel(boss) or nil
    local labelText = AzerothCompendium:FormatBossLevel(bossLevel)

    local textY = -offsetY
    row.levelLabel:ClearAllPoints()
    if labelText then
        textY = textY + 6
        row.levelLabel:SetText(labelText)
        row.levelLabel:SetPoint("TOPLEFT", row.text, "BOTTOMLEFT", 0, -1)
        row.levelLabel:Show()
    else
        row.levelLabel:Hide()
    end

    row.text:SetPoint("LEFT", row.portraitFrame, "RIGHT", dragons and BOSS_TEXT_GAP or 6, textY)
    row.text:SetPoint("RIGHT", row, "RIGHT", -6, 0)
end

local function UpdateBossRow(row, boss)
    row.entry = boss
    UpdateBossPortrait(row, boss)
    row.text:SetText(AzerothCompendium:GetBossName(boss))
    local count = boss.all and GetAllLootCount(selectedInstance, boss.recipes) or VisibleLootCount(boss)
    if count > 0 then
        row.info:SetText(AzerothCompendium:Trans("LID_ITEMCOUNT", nil, count))
    else
        row.info:SetText("")
    end

    if selectedBoss == boss then
        row.text:SetTextColor(1, 0.82, 0)
        row.selected:Show()
    else
        row.text:SetTextColor(0.9, 0.9, 0.9)
        row.selected:Hide()
    end
end

function AzerothCompendium:GetFilterScope()
    if self.filterScopeOverride then return self.filterScopeOverride end
    if listKind ~= "dungeon" and listKind ~= "raid" then return nil end
    local tab = compendium ~= nil and compendium.overviewActive and "overview" or middleKind or "bosses"
    return strupper(listKind .. "_" .. tab)
end

function AzerothCompendium:IsClassFilterOn()
    local base = self:GetConfig("CLASSFILTER", true) == true
    local scope = self:GetFilterScope()
    local scoped = scope and ACOTAB and ACOTAB.CLASSFILTERS and ACOTAB.CLASSFILTERS[scope]
    if scoped == nil then return base end
    return scoped == true
end

function AzerothCompendium:SetScopedClassFilter(value)
    local scope = self:GetFilterScope()
    if scope == nil then return self:SetClassFilter(value) end
    ACOTAB = ACOTAB or {}
    ACOTAB.CLASSFILTERS = ACOTAB.CLASSFILTERS or {}
    ACOTAB.CLASSFILTERS[scope] = value == true
    self:RefreshCompendium()
end

function AzerothCompendium:IsOnlyMyProfessions()
    local base = self:GetConfig("ONLYMYPROFESSIONS", true) ~= false
    local scope = self:GetFilterScope()
    local scoped = scope and ACOTAB and ACOTAB.PROFESSIONFILTERS and ACOTAB.PROFESSIONFILTERS[scope]
    if scoped == nil then return base end
    return scoped == true
end

function AzerothCompendium:SetScopedProfessionFilter(value)
    local scope = self:GetFilterScope()
    if scope == nil then
        self:SetOnlyMyProfessions(value)
        self:RefreshCompendium()
        return
    end
    ACOTAB = ACOTAB or {}
    ACOTAB.PROFESSIONFILTERS = ACOTAB.PROFESSIONFILTERS or {}
    ACOTAB.PROFESSIONFILTERS[scope] = value == true
    self:RefreshCompendium()
end

function AzerothCompendium:IsSpoilerFree()
    return (listKind == "dungeon" or listKind == "raid") and type(ACOTABPC) == "table" and ACOTABPC.SPOILERFREE == true
end

function AzerothCompendium:IsFactionSpoilerFree()
    return listKind == "faction" and type(ACOTABPC) == "table" and ACOTABPC.SPOILERFREE == true
end

function AzerothCompendium:IsBossSpoilerHidden(boss)
    return self:IsSpoilerFree() and selectedInstance ~= nil and not selectedInstance.vendor and not self:IsBossFound(boss)
end

function AzerothCompendium:GetLevelFilterMode()
    if listKind ~= "dungeon" and listKind ~= "raid" or type(ACOTABPC) ~= "table" then return "all" end
    if ACOTABPC.ONLYMAXLEVEL == true then return "max" end
    if listKind == "dungeon" and ACOTABPC.ONLYRELEVANT == true then return "mine" end
    return "all"
end

local function GetInstanceKey(inst)
    if inst == nil then return nil end
    if inst.honor then return "honor" end
    if inst.factionID ~= nil then return "faction:" .. inst.factionID end
    if inst.id ~= nil then return "instance:" .. inst.id end
    return "name:" .. (inst.name or "")
end

local function IsDungeonHidden(inst)
    return type(ACOTABPC) == "table" and type(ACOTABPC.HIDDENDUNGEONS) == "table" and ACOTABPC.HIDDENDUNGEONS[GetInstanceKey(inst)] == true
end

local function GetInstanceList(editVisibility)
    local list, hidden = {}, 0
    if editVisibility then
        for _, inst in ipairs(AzerothCompendium:GetInstances("dungeon")) do
            if IsInstanceVisible(inst) then tinsert(list, inst) end
        end
        return list, hidden
    end

    local continent = (listKind == "dungeon" or listKind == "raid") and AzerothCompendium:GetSelectedContinent() or nil
    local levelMode = AzerothCompendium:GetLevelFilterMode()
    local onlyMaxLevel = levelMode == "max"
    for _, inst in ipairs(AzerothCompendium:GetInstances(listKind)) do
        local relevant = true
        if listKind == "dungeon" and IsDungeonHidden(inst) then relevant = false end
        if levelMode == "mine" then
            local level = UnitLevel("player")
            relevant = relevant and inst.minLevel ~= nil and inst.maxLevel ~= nil and level >= inst.minLevel and level <= inst.maxLevel
        end

        if onlyMaxLevel and not AzerothCompendium:IsMaxLevelInstance(inst) then relevant = false end

        if listKind == "dungeon" and inst.forever and type(ACOTABPC) == "table" and ACOTABPC.HIDENEWFOREVER == true then relevant = false end

        if relevant and listKind == "dungeon" and type(ACOTABPC) == "table" and ACOTABPC.HIDECOMPLETED == true and AzerothCompendium:GetInstanceCompletion(inst) then relevant = false end

        if relevant and listKind == "dungeon" and AzerothCompendium:IsDailyRealsActive() and type(ACOTABPC) == "table" and ACOTABPC.HIDECOMPLETEDREALS == true and AzerothCompendium:IsInstanceDailyRealsDone(inst) then relevant = false end

        if relevant and inst.factionID and AzerothCompendium:IsFactionSpoilerFree() and AzerothCompendium:GetFactionReputation(inst.factionID) == nil then relevant = false end

        local side = inst.vendor and AzerothCompendium.VENDORSIDES and AzerothCompendium.VENDORSIDES[inst.id]
        if IsInstanceVisible(inst) and InstanceMatches(inst) and AzerothCompendium:IsQuestSideVisible(side) and (continent == nil or AzerothCompendium:GetInstanceContinent(inst) == continent) then
            if relevant then
                tinsert(list, inst)
            else
                hidden = hidden + 1
            end
        end
    end
    return list, hidden
end

function AzerothCompendium:GetGroupedInstanceList(list)
    local categorized = AzerothCompendium:HasKindCategories(listKind)
    if listKind ~= "dungeon" and listKind ~= "raid" and not categorized then return list end
    ACOTABPC = ACOTABPC or {}
    ACOTABPC.INSTANCEGROUPS = ACOTABPC.INSTANCEGROUPS or {}
    local searching = searchText ~= "" or (compendium and compendium.instances and compendium.instances.popupSearch or "") ~= ""
    local groups, levels, result = {}, {}, {}
    if categorized then
        for _, group in ipairs(AzerothCompendium:GetKindCategoryGroups(listKind, list)) do
            local key = listKind .. ":" .. group.category
            local collapsed = ACOTABPC.INSTANCEGROUPS[key] == true and not searching
            tinsert(result, {
                levelGroup = true,
                key = key,
                label = group.label,
                count = #group.entries,
                collapsed = collapsed,
                rowHeight = 26
            })

            if not collapsed then
                for _, inst in ipairs(group.entries) do
                    tinsert(result, inst)
                end
            end
        end
        return result
    end

    for _, inst in ipairs(list) do
        local level = max(1, ceil((inst.minLevel or 0) / 10)) * 10 - 9
        if groups[level] == nil then
            groups[level] = {}
            tinsert(levels, level)
        end

        tinsert(groups[level], inst)
    end

    table.sort(levels)
    for _, level in ipairs(levels) do
        local key = listKind .. ":" .. level
        local collapsed = ACOTABPC.INSTANCEGROUPS[key] == true and not searching
        tinsert(result, {
            levelGroup = true,
            key = key,
            level = level,
            count = #groups[level],
            collapsed = collapsed,
            rowHeight = 26
        })

        if not collapsed then
            for _, inst in ipairs(groups[level]) do
                tinsert(result, inst)
            end
        end
    end
    return result
end

local function GetBossList()
    local list = {}
    if selectedInstance == nil then return list end
    local order = {}
    local found, total = 0, 0
    for index, boss in ipairs(selectedInstance.bosses or {}) do
        order[boss] = index
        local forPlayer = AzerothCompendium:IsBossForPlayer(boss)
        if not selectedInstance.vendor and not boss.trash and forPlayer then
            total = total + 1
            if AzerothCompendium:IsBossFound(boss) then found = found + 1 end
        end
        if (not selectedInstance.vendor or HasVisibleLoot(boss)) and BossMatches(boss) and not AzerothCompendium:IsBossSpoilerHidden(boss) and forPlayer then tinsert(list, boss) end
    end
    compendium.bossesFound, compendium.bossesTotal = found, total

    if not selectedInstance.vendor and (listKind == "dungeon" or listKind == "raid") then
        table.sort(list, function(a, b)
            if (a.trash == true) ~= (b.trash == true) then return b.trash == true end
            local levelA = a.level or BOSS_UNKNOWN_LEVEL
            local levelB = b.level or BOSS_UNKNOWN_LEVEL
            if levelA ~= levelB then return levelA < levelB end
            return order[a] < order[b]
        end)
    end

    if #list > 0 and not selectedInstance.vendor and (listKind == "dungeon" or listKind == "raid") then
        if HasAllRecipes(selectedInstance) then
            local position = #list + 1
            for index, boss in ipairs(list) do
                if boss.trash then
                    position = index
                    break
                end
            end

            tinsert(list, position, GetAllEntry(selectedInstance, true))
        end

        tinsert(list, 1, GetAllEntry(selectedInstance))
    end
    return list
end

local function GetQuestGraph()
    if selectedInstance == nil then return {} end
    local filter = nil
    if searchText ~= "" then
        filter = function(node)
            if AzerothCompendium:IsQuestNodeMasked(node) then return false end
            if node.step then
                if Matches(AzerothCompendium:GetAttunementStepName(node.step)) then return true end
                if node.step.fallbackName and Matches(node.step.fallbackName) then return true end
                if node.step.provides ~= nil and node.step.provides ~= node.step.item then
                    local providedName = AzerothCompendium:GetCachedItemNameLower(node.step.provides)
                    if providedName ~= nil and strfind(providedName, searchText, 1, true) then return true end
                end
                return node.step.descKey and Matches(AzerothCompendium:Trans(node.step.descKey)) or false
            end

            return Matches(node.quest and AzerothCompendium:GetQuestName(node.quest) or AzerothCompendium:GetQuestNameByID(node.id))
        end
    end
    return AzerothCompendium:GetInstanceQuestGraph(selectedInstance, filter, type(ACOTABPC) ~= "table" or ACOTABPC.QUESTHIDECOMPLETED ~= false, nil, nil, nil, AzerothCompendium:IsHideIgnoredQuests())
end

local function CountInstanceQuests(graph)
    return graph and #graph or 0
end

local function GetLootList()
    local list, hidden = {}, 0
    local filterItems = {}
    compendium.loot.filterItems = filterItems
    if selectedBoss == nil then return list, hidden end
    local onlyClass = AzerothCompendium:IsClassFilterOn()
    local class = select(2, UnitClass("player"))
    local loot = AzerothCompendium:GetBossLoot(selectedBoss)
    if selectedBoss.all then loot = GetAllLoot(selectedInstance, nil, selectedBoss.recipes) end
    local qualityFilter = (listKind == "dungeon" or listKind == "raid") and selectedInstance ~= nil and not selectedInstance.vendor
    local qualities, pending = {}, false
    local tokenChildren = {}
    local professionFilter = (listKind == "dungeon" or listKind == "raid") and selectedInstance ~= nil and not selectedInstance.vendor and AzerothCompendium:IsOnlyMyProfessions()
    compendium.loot.professionHidden = 0
    local lowChanceFilter = (listKind == "dungeon" or listKind == "raid") and selectedInstance ~= nil and not selectedInstance.vendor and AzerothCompendium:IsHideLowChance(selectedBoss)
    compendium.loot.lowChanceHidden = 0
    local hideCollectedTransmog = AzerothCompendium:IsHideCollectedTransmog()
    compendium.loot.collectedTransmogHidden = 0
    for _, entry in ipairs(loot) do
        local itemID = entry[1]
        filterItems[itemID] = true
        local boss = entry.source or selectedBoss
        local ok = IsItemVisible(itemID)
        local quality = select(3, AzerothCompendium:GetItemDisplay(itemID))
        if quality == nil then pending = true end
        local isToken = not selectedBoss.recipes and AzerothCompendium:GetSetTokenInfo(itemID) ~= nil
        local children = isToken and AzerothCompendium:GetSetTokenItems(itemID, onlyClass, class) or nil
        if children then
            for _, child in ipairs(children) do
                filterItems[child[1]] = true
            end
        end

        if ok and qualityFilter and not AzerothCompendium:IsLootQualityShown(quality, selectedBoss) then
            ok = false
            hidden = hidden + 1
        end
        if ok and professionFilter then
            local _, _, _, _, _, classID, subClassID = AzerothCompendium:GetItemInfoInstant(itemID)
            if (entry.itemClass or classID) == 9 and not AzerothCompendium:IsRecipeForMyProfessions(subClassID) then
                ok = false
                hidden = hidden + 1
                compendium.loot.professionHidden = compendium.loot.professionHidden + 1
            end
        end
        if ok and lowChanceFilter then
            local chance = tonumber(entry[2])
            for _, mob in ipairs(entry.mobs or {}) do
                local mobChance = tonumber(mob.chance)
                if mobChance and (chance == nil or mobChance > chance) then chance = mobChance end
            end

            if chance ~= nil and chance < AzerothCompendium.LOW_CHANCE_LIMIT then
                ok = false
                hidden = hidden + 1
                compendium.loot.lowChanceHidden = compendium.loot.lowChanceHidden + 1
            end
        end
        if ok and (listKind == "pvp" or listKind == "sets") and not AzerothCompendium:IsQuestSideVisible(AzerothCompendium.ITEMSIDES and AzerothCompendium.ITEMSIDES[itemID]) then ok = false end
        if ok and searchText ~= "" then
            local directMatch = Matches(AzerothCompendium:GetBossName(boss)) or Matches(boss.name) or Matches(AzerothCompendium:GetItemDisplay(itemID))
            if not directMatch then
                if children then
                    local matched = {}
                    for _, child in ipairs(children) do
                        if Matches(AzerothCompendium:GetItemDisplay(child[1])) or Matches(child.setName) then tinsert(matched, child) end
                    end

                    if #matched > 0 then
                        children = matched
                    else
                        ok = false
                    end
                else
                    ok = false
                end
            end
        end
        if ok and onlyClass and not AzerothCompendium:IsUsableByClass(itemID, class) then
            ok = false
            hidden = hidden + 1
        end
        if ok and AzerothCompendium:IsSpoilerFree() and not AzerothCompendium:IsLootSeen(itemID) then
            ok = false
            hidden = hidden + 1
        end
        if ok and hideCollectedTransmog then
            if children and #children > 0 then
                local uncollected = {}
                for _, child in ipairs(children) do
                    local collected, childPending = AzerothCompendium:IsItemTransmogCollected(child[1])
                    if childPending then pending = true end
                    if not collected then tinsert(uncollected, child) end
                end

                if #uncollected > 0 then
                    children = uncollected
                else
                    ok = false
                    hidden = hidden + 1
                    compendium.loot.collectedTransmogHidden = compendium.loot.collectedTransmogHidden + 1
                end
            elseif not isToken then
                local collected, itemPending = AzerothCompendium:IsItemTransmogCollected(itemID)
                if itemPending then pending = true end
                if collected then
                    ok = false
                    hidden = hidden + 1
                    compendium.loot.collectedTransmogHidden = compendium.loot.collectedTransmogHidden + 1
                end
            end
        end
        if ok then
            qualities[entry] = quality
            if children then tokenChildren[entry] = children end
            tinsert(list, entry)
        end
    end
    local order = {[-1] = 0, [2] = 1, [4] = 2, [9] = 3, [0] = 4, [7] = 5, [12] = 6, [15] = 7}
    local keys = {}
    for index, entry in ipairs(list) do
        local _, _, _, _, _, instantClass, subClassID = AzerothCompendium:GetItemInfoInstant(entry[1])
        local classID = tokenChildren[entry] ~= nil and -1 or entry.itemClass or instantClass
        if selectedBoss.recipes then classID = subClassID or 99 end
        local ranked = selectedInstance ~= nil and not selectedInstance.vendor
        keys[entry] = {not selectedBoss.recipes and order[classID] or 8, classID or 99, ranked and -(qualities[entry] or -1) or 0, ranked and -(tonumber(entry[2]) or -1) or 0, index}
    end
    table.sort(list, function(a, b)
        local keyA, keyB = keys[a], keys[b]
        for index = 1, 4 do
            if keyA[index] ~= keyB[index] then return keyA[index] < keyB[index] end
        end
        return keyA[5] < keyB[5]
    end)
    ACOTABPC = ACOTABPC or {}
    ACOTABPC.LOOTGROUPS = ACOTABPC.LOOTGROUPS or {}
    ACOTABPC.LOOTTOKENS = ACOTABPC.LOOTTOKENS or {}
    if selectedInstance == nil or selectedInstance.vendor then return list, hidden, pending end
    local own, shared = {}, {}
    for _, entry in ipairs(list) do
        local quality = qualities[entry]
        local mobs = nil
        if quality ~= nil and quality >= 3 and not selectedBoss.trash and not selectedBoss.all then
            for _, source in ipairs(GetSharedLootSources(entry[1])) do
                local boss = source.boss
                if boss ~= selectedBoss then
                    local npcID = boss.npcs and boss.npcs[1]
                    mobs = mobs or {}
                    tinsert(mobs, {
                        name = boss.name,
                        npcs = boss.npcs or {},
                        model = boss.model,
                        classification = boss.classification or npcID and AzerothCompendium.BOSSRANKS and AzerothCompendium.BOSSRANKS[npcID] or DEFAULT_BOSS_RANK,
                        chance = source.chance,
                        boss = boss,
                        level = AzerothCompendium:GetBossLevel(boss),
                        inst = source.inst,
                        kind = source.kind,
                        itemID = entry[1]
                    })
                end
            end
        end

        if mobs then
            local sharedEntry = {
                entry[1],
                entry[2],
                itemClass = entry.itemClass,
                mobs = mobs,
                sharedLoot = true
            }
            keys[sharedEntry] = keys[entry]
            tokenChildren[sharedEntry] = tokenChildren[entry]
            tinsert(shared, sharedEntry)
        else
            tinsert(own, entry)
        end
    end

    local grouped, group = {}, nil
    local getClassInfo = C_Item and C_Item.GetItemClassInfo or GetItemClassInfo
    if selectedBoss.recipes then
        local getSubClassInfo = C_Item and C_Item.GetItemSubClassInfo or GetItemSubClassInfo
        getClassInfo = getSubClassInfo and function(subClassID) return getSubClassInfo(9, subClassID) end or nil
    end
    local function AddGroup(key, name, count, indent)
        group = {
            lootHeader = true,
            rowHeight = 26,
            key = key,
            name = name,
            count = count or 0,
            indent = indent,
            collapsed = ACOTABPC.LOOTGROUPS[key] == true and searchText == ""
        }
        tinsert(grouped, group)
    end

    local function AddClassGroups(entries, prefix, indent)
        group = nil
        for _, entry in ipairs(entries) do
            local classID = keys[entry][2]
            if group == nil or group.classID ~= classID then
                local groupKey = classID == -1 and (prefix .. "settoken") or (prefix .. (selectedBoss.recipes and "recipe:" or "") .. classID)
                local name = classID == -1 and AzerothCompendium:Trans("LID_SETTOKENS") or (classID ~= 99 and getClassInfo and getClassInfo(classID) or nil)
                AddGroup(groupKey, name or AzerothCompendium:Trans("LID_OTHER"), 0, indent)
                group.classID = classID
            end

            group.count = group.count + 1
            if not group.collapsed then
                local children = tokenChildren[entry]
                if children and #children > 0 then
                    local expanded = ACOTABPC.LOOTTOKENS[entry[1]] == true or searchText ~= ""
                    tinsert(grouped, {
                        entry[1],
                        entry[2],
                        itemClass = entry.itemClass,
                        source = entry.source,
                        mobs = entry.mobs,
                        sharedLoot = entry.sharedLoot,
                        indent = indent,
                        tokenExpandable = true,
                        tokenExpanded = expanded,
                        tokenCount = #children,
                        tokenKey = entry[1],
                    })
                    if expanded then
                        for _, child in ipairs(children) do
                            if C_Item and C_Item.RequestLoadItemDataByID and AzerothCompendium:GetItemInfo(child[1]) == nil then C_Item.RequestLoadItemDataByID(child[1]) end
                            tinsert(grouped, {
                                child[1],
                                indent = (indent or 0) + 1,
                                tokenChild = true,
                                tokenID = entry[1],
                                setName = child.setName,
                                setID = child.setID,
                                classMask = child.classMask,
                                source = entry.source,
                            })
                        end
                    end
                else
                    entry.indent = indent
                    tinsert(grouped, entry)
                end
            end
        end
    end

    AddClassGroups(own, "class:", nil)
    if #shared > 0 then
        AddGroup("shared", AzerothCompendium:Trans("LID_SHAREDLOOT"), #shared)
        if not group.collapsed then AddClassGroups(shared, "shared:class:", 1) end
    end
    return grouped, hidden, pending, #own + #shared
end

local function GetBossKey(boss)
    if boss == nil then return nil end
    if boss.recipes then return "recipes" end
    if boss.all then return "all" end
    if boss.trash then return "trash" end
    if boss.npcs and boss.npcs[1] then return "npc:" .. boss.npcs[1] end
    if boss.standing ~= nil then return "standing:" .. boss.standing end
    if boss.rank ~= nil then return "rank:" .. boss.rank end
    return "name:" .. (boss.name or "")
end

local function SaveNavigationState()
    ACOTABPC = ACOTABPC or {}
    local previous = type(ACOTABPC["NAVIGATION"]) == "table" and ACOTABPC["NAVIGATION"] or {}
    local kinds = type(previous.kinds) == "table" and previous.kinds or {}
    local overview = compendium ~= nil and compendium.overviewActive == true
    kinds[listKind] = {
        overview = overview,
        middleKind = middleKind,
        detailKind = detailKind,
        instance = GetInstanceKey(selectedInstance),
        boss = GetBossKey(selectedBoss),
        mapLevel = mapLevel
    }

    ACOTABPC["NAVIGATION"] = {
        listKind = listKind,
        overview = overview,
        middleKind = middleKind,
        detailKind = detailKind,
        instance = GetInstanceKey(selectedInstance),
        boss = GetBossKey(selectedBoss),
        mapLevel = mapLevel,
        search = compendium ~= nil and compendium.search ~= nil and compendium.search:GetText() or savedSearchText,
        kinds = kinds
    }
end

local function ApplyKindNavigation(kind)
    local navigation = type(ACOTABPC) == "table" and type(ACOTABPC["NAVIGATION"]) == "table" and ACOTABPC["NAVIGATION"] or {}
    local state = AzerothCompendium:GetConfig("REMEMBERNAVIGATION", true) == true and type(navigation.kinds) == "table" and type(navigation.kinds[kind]) == "table" and navigation.kinds[kind] or {}
    listKind = kind
    selectedInstance = nil
    selectedBoss = nil
    restoreInstanceKey = type(state.instance) == "string" and state.instance or nil
    restoreBossKey = type(state.boss) == "string" and state.boss or nil
    middleKind = validMiddleKinds[state.middleKind] and state.middleKind or "map"
    detailKind = validDetailKinds[state.detailKind] and state.detailKind or detailKind
    mapLevel = max(1, floor(tonumber(state.mapLevel) or 1))
    if compendium ~= nil then compendium.overviewActive = state.overview ~= false end
end

local function BossHasItem(boss, itemID)
    for _, loot in ipairs(boss.loot or {}) do
        if loot[1] == itemID then return true end
    end
    return false
end

local function FindWishlistSource(itemID, source)
    if type(source) == "table" and source.kind == "worldquestitems" then return nil, nil, nil end
    if not IsItemVisible(itemID) then return nil, nil, nil end
    local kinds = {"dungeon", "raid", "pvp", "faction", "currencies", "sets"}
    if type(source) == "table" and source.kind ~= nil then
        for _, inst in ipairs(AzerothCompendium:GetInstances(source.kind)) do
            if IsInstanceVisible(inst) and GetInstanceKey(inst) == source.instance then
                for _, boss in ipairs(inst.bosses or {}) do
                    if GetBossKey(boss) == source.boss and BossHasItem(boss, itemID) then return source.kind, inst, boss end
                end
            end
        end
    end

    for _, kind in ipairs(kinds) do
        for _, inst in ipairs(AzerothCompendium:GetInstances(kind)) do
            if IsInstanceVisible(inst) then
                for _, boss in ipairs(inst.bosses or {}) do
                    if BossHasItem(boss, itemID) then return kind, inst, boss end
                end
            end
        end
    end
    return nil, nil, nil
end

local function GetCurrentWishlistSource(boss)
    boss = boss or selectedBoss
    if selectedInstance == nil or boss == nil or boss.all then return nil end
    return {
        ["kind"] = listKind,
        ["instance"] = GetInstanceKey(selectedInstance),
        ["boss"] = GetBossKey(boss)
    }
end

local function GetWishlistList()
    local list = {}
    for itemID, source in pairs(AzerothCompendium:GetWishlist()) do
        itemID = tonumber(itemID)
        if itemID ~= nil and IsItemVisible(itemID) then
            local name = AzerothCompendium:GetItemDisplay(itemID)
            local kind, inst, boss = FindWishlistSource(itemID, source)
            local worldItem = nil
            if kind == nil or type(source) == "table" and source.kind == "worldquestitems" then
                for _, entry in ipairs(AzerothCompendium.WORLDQUESTITEMS or {}) do
                    if entry.itemID == itemID and (not IsClassicEra() or not entry.forever) then
                        worldItem = entry
                        kind, inst, boss = "worldquestitems", nil, nil
                        break
                    end
                end
            end

            if worldItem == nil and type(source) == "table" and source.kind == "worldquestitems" and (not IsClassicEra() or not source.forever) then
                worldItem = source
                kind, inst, boss = "worldquestitems", nil, nil
            end

            if worldItem then name = name or worldItem.itemName end
            local sourceText = ""
            if inst ~= nil and boss ~= nil then sourceText = AzerothCompendium:GetInstanceName(inst) .. " - " .. AzerothCompendium:GetBossName(boss) end
            if worldItem then
                sourceText = worldItem.sourceText or worldItem.source or ""
                if worldItem.questID then sourceText = AzerothCompendium:GetQuestNameByID(worldItem.questID) .. " - " .. (worldItem.zone or sourceText) end
            end

            if (not IsClassicEra() or inst ~= nil or worldItem ~= nil) and (Matches(name) or Matches(sourceText)) then
                tinsert(list, {
                    kind = kind or "worldquestitems",
                    instanceKey = GetInstanceKey(inst) or worldItem and (worldItem.zone or worldItem.source),
                    instanceName = inst and AzerothCompendium:GetInstanceName(inst) or worldItem and (worldItem.zone or worldItem.source),
                    itemID = itemID,
                    source = source,
                    sourceText = sourceText,
                    name = name
                })
            end
        end
    end

    table.sort(list, function(a, b)
        local aName = Lower(a.name or tostring(a.itemID))
        local bName = Lower(b.name or tostring(b.itemID))
        if aName == bName then return a.itemID < b.itemID end
        return aName < bName
    end)
    return list
end

function AzerothCompendium:GetGroupedWishlistList(list)
    ACOTABPC = ACOTABPC or {}
    ACOTABPC.WISHLISTGROUPS = ACOTABPC.WISHLISTGROUPS or {}
    local result, instances, ordered = {}, {}, {}
    local kind = type(ACOTABPC) == "table" and ACOTABPC.WISHLISTCATEGORY or "dungeon"
    for _, entry in ipairs(list) do
        if entry.kind == kind then
            local key = entry.instanceKey or "other"
            if instances[key] == nil then
                instances[key] = {
                    name = entry.instanceName or self:Trans("LID_OTHER"),
                    key = key,
                    items = {}
                }

                tinsert(ordered, instances[key])
            end

            tinsert(instances[key].items, entry)
        end
    end

    table.sort(ordered, function(a, b)
        if a.name == b.name then return a.key < b.key end
        return Lower(a.name) < Lower(b.name)
    end)

    for _, instance in ipairs(ordered) do
        local key = kind .. ":" .. instance.key
        local collapsed = ACOTABPC.WISHLISTGROUPS[key] == true and searchText == ""
        tinsert(result, {
            wishlistCategory = true,
            key = key,
            collapsed = collapsed,
            name = instance.name,
            count = #instance.items,
            rowHeight = 26
        })

        if not collapsed then
            for _, entry in ipairs(instance.items) do
                tinsert(result, entry)
            end
        end
    end
    return result
end

local function GetWorldQuestItemList()
    local list = {}
    for _, entry in ipairs(AzerothCompendium.WORLDQUESTITEMS or {}) do
        if not IsClassicEra() or not entry.forever then
            local itemName = AzerothCompendium:GetItemDisplay(entry.itemID) or entry.itemName or tostring(entry.itemID)
            local questName = AzerothCompendium:GetQuestNameByID(entry.questID)
            local source = entry.source or AzerothCompendium:Trans("LID_WORLDDROPUNKNOWN")
            local sourceText = source
            if entry.zone ~= nil then sourceText = sourceText .. " - " .. entry.zone end
            local quest = AzerothCompendium:GetQuestDataByID(entry.questID)
            local side = quest and quest[3] or AzerothCompendium.QUESTSIDES and AzerothCompendium.QUESTSIDES[entry.questID] or entry.side
            local classOk = true
            if entry.classMask and bit and AzerothCompendium:IsClassFilterOn() == true then
                local classID = select(3, UnitClass("player"))
                classOk = type(classID) ~= "number" or bit.band(entry.classMask, 2 ^ (classID - 1)) ~= 0
            end
            if classOk and AzerothCompendium:IsQuestSideVisible(side) and (Matches(itemName) or Matches(entry.itemName) or Matches(questName) or Matches(sourceText) or Matches(entry.description)) then
                tinsert(list, {
                    itemID = entry.itemID,
                    questID = entry.questID,
                    itemName = itemName,
                    questName = questName,
                    sourceText = sourceText,
                    data = entry
                })
            end
        end
    end

    table.sort(list, function(a, b)
        local aName = Lower(a.itemName or tostring(a.itemID))
        local bName = Lower(b.itemName or tostring(b.itemID))
        if aName == bName then return a.itemID < b.itemID end
        return aName < bName
    end)
    local groups = {{key = "open", label = "LID_NOTCOMPLETED", entries = {}}, {key = "done", label = "LID_LEGENDCOMPLETE", entries = {}}}
    for _, entry in ipairs(list) do
        tinsert(groups[AzerothCompendium:IsQuestCompleted(entry.questID) and 2 or 1].entries, entry)
    end

    ACOTABPC = ACOTABPC or {}
    ACOTABPC.WORLDQUESTITEMGROUPS = ACOTABPC.WORLDQUESTITEMGROUPS or {}
    local grouped = {}
    for _, group in ipairs(groups) do
        if #group.entries > 0 then
            local collapsed = ACOTABPC.WORLDQUESTITEMGROUPS[group.key] == true and searchText == ""
            tinsert(grouped, {
                worldQuestHeader = true,
                rowHeight = 26,
                key = group.key,
                name = AzerothCompendium:Trans(group.label),
                count = #group.entries,
                collapsed = collapsed
            })
            if not collapsed then
                for _, entry in ipairs(group.entries) do
                    tinsert(grouped, entry)
                end
            end
        end
    end
    return grouped, #list
end

local function UpdateTabs(tabs, active)
    for kind, button in pairs(tabs) do
        button:SetTabSelected(kind == active)
        if not AzerothCompendium.Theme:IsModern() then button.Icon:SetPoint("CENTER", button, "CENTER", button.questIcon and -2 or 0, button:GetIconYOffset(kind == active)) end
    end
end

local function UpdateModel()
    local frame = AzerothCompendium:EnsureModel()
    if frame == nil then return false end
    local displayID = nil
    local npcID = nil
    if selectedBoss ~= nil then
        displayID = selectedBoss.model
        if selectedBoss.npcs then npcID = selectedBoss.npcs[1] end
    end

    if displayID == nil and npcID == nil then
        frame.shownID = nil
        frame.shownNPC = nil
        frame:Hide()
        return false
    end

    frame:Show()
    if frame.shownID == displayID and frame.shownNPC == npcID then return true end
    frame.shownID = displayID
    frame.shownNPC = npcID
    frame.rotation = MODEL_START_ROTATION
    frame.zoom = 1
    local applied = false
    if displayID ~= nil and frame.SetDisplayInfo then applied = pcall(frame.SetDisplayInfo, frame, displayID) end
    if not applied and npcID ~= nil and frame.SetCreature then applied = pcall(frame.SetCreature, frame, npcID) end
    frame:ApplyCamera()
    AzerothCompendium:After(0, function() frame:ApplyCamera() end, "AzerothCompendium:ModelCamera")
    return applied
end

AzerothCompendium.KindTabOrder = {"dashboard", "dungeon", "raid", "pvp", "faction", "currencies", "sets", "worldquestitems", "allitems", "wishlist", "settings"}
AzerothCompendium.KindTabIcons = {
    ["dashboard"] = "Interface\\Icons\\INV_Misc_Map_01",
    ["dungeon"] = "Interface\\AddOns\\AzerothCompendium\\media\\ui\\dungeons",
    ["raid"] = "Interface\\Icons\\INV_Misc_Head_Dragon_01",
    ["faction"] = "Interface\\Icons\\INV_Shirt_GuildTabard_01",
    ["currencies"] = "Interface\\Icons\\INV_Misc_Coin_16",
    ["sets"] = "Interface\\Icons\\INV_Chest_Plate03",
    ["worldquestitems"] = "Interface\\Icons\\INV_Misc_Book_09",
    ["allitems"] = 134442,
    ["wishlist"] = "Interface\\Icons\\INV_Misc_Note_01",
    ["settings"] = "Interface\\Icons\\INV_Misc_Gear_01",
}

function AzerothCompendium:GetKindTabIcon(kind)
    if kind == "pvp" then return UnitFactionGroup and UnitFactionGroup("player") == "Horde" and "Interface\\Icons\\INV_BannerPVP_01" or "Interface\\Icons\\INV_BannerPVP_02" end

    return self.KindTabIcons[kind]
end

function AzerothCompendium:HasVisibleKindInstances(kind)
    for _, inst in ipairs(self:GetInstances(kind)) do
        if IsInstanceVisible(inst) then return true end
    end
    return false
end

function AzerothCompendium:IsKindTabShown(kind)
    if kind == "settings" then return true end
    if kind == "wishlist" then return self:IsWishlistEnabled() end
    if kind == "currencies" and not self:HasVisibleKindInstances(kind) then return false end
    return self:GetConfig("SHOWTAB_" .. strupper(kind), true) ~= false
end

function AzerothCompendium:GetFirstShownKindTab()
    for _, kind in ipairs(self.KindTabOrder) do
        if self:IsKindTabShown(kind) then return kind end
    end
    return "settings"
end

local function UpdateKindTabs()
    if compendium == nil then return end
    if compendium.search and compendium.search.acoUpdatePlaceholder then compendium.search.acoUpdatePlaceholder() end
    if listKind ~= "dungeon" then compendium.editDungeonVisibility = nil end
    for kind, tab in pairs(compendium.kindTabs) do
        tab:SetShown(AzerothCompendium:IsKindTabShown(kind))
        tab:SetChecked(kind == listKind)
    end

    for id, tab in pairs(compendium.moduleTabs or {}) do
        tab:SetChecked(id == listKind)
    end

    AzerothCompendium:UpdateMinimumHeight()
end

local function GetInstanceMaps()
    if selectedInstance == nil or AzerothCompendium.INSTANCEMAPS == nil then return nil end
    return AzerothCompendium.INSTANCEMAPS[selectedInstance.id]
end

local function GetMapLevelLabel(maps, index)
    local info = maps[index]
    if info == nil then return "" end
    if info.name then return info.name end
    return selectedInstance and AzerothCompendium:GetInstanceName(selectedInstance) or ""
end

local MapPins = {
    pool = {},
    size = 26,
    bossSize = 34,
    downIcons = {"CaveUnderground-Down", "CaveUnderground-Up"},
    upIcons = {"CaveUnderground-Up", "CaveUnderground-Down"},
    levelFallback = "Interface\\Icons\\INV_Misc_Map_01",
}
AzerothCompendium.MapPins = MapPins

function MapPins.FindBoss(npcID, inst)
    inst = inst or selectedInstance
    if inst == nil then return nil end
    for _, boss in ipairs(inst.bosses or {}) do
        for _, id in ipairs(boss.npcs or {}) do
            if id == npcID then return boss end
        end
    end
    return nil
end

function MapPins.GetBossLevel(boss)
    if not MapPins.ready then MapPins.Init() end
    local data = AzerothCompendium.INSTANCEMAPPINS
    if data == nil or boss == nil or boss.npcs == nil then return nil end
    if not MapPins.debug and selectedInstance ~= nil then
        local instID = selectedInstance.id
        if MapPins.bossLevelInstID ~= instID then
            MapPins.bossLevelInstID = instID
            local map = {}
            for index, info in ipairs(GetInstanceMaps() or {}) do
                for _, entry in ipairs(data[info.id] or {}) do
                    if entry[1] == "boss" and not MapPins.IsHidden(entry) and map[entry[4]] == nil then map[entry[4]] = index end
                end
            end

            MapPins.bossLevelMap = map
        end

        local map = MapPins.bossLevelMap
        for _, id in ipairs(boss.npcs) do
            if map[id] ~= nil then return map[id] end
        end

        return nil
    end

    MapPins.bossLevelInstID = nil
    for index, info in ipairs(GetInstanceMaps() or {}) do
        for _, entry in ipairs(data[info.id] or {}) do
            if entry[1] == "boss" and not MapPins.IsHidden(entry) then
                for _, id in ipairs(boss.npcs) do
                    if id == entry[4] then return index end
                end
            end
        end
    end
    return nil
end

function MapPins.AddRowButton(row)
    local button = CreateFrame("Button", nil, row)
    button:SetSize(16, 16)
    button:SetPoint("TOPRIGHT", row, "TOPRIGHT", -4, -4)
    button:SetFrameLevel(row:GetFrameLevel() + 2)
    button.icon = button:CreateTexture(nil, "ARTWORK")
    button.icon:SetAllPoints(button)
    button.highlight = button:CreateTexture(nil, "HIGHLIGHT")
    button.highlight:SetAllPoints(button)
    button.highlight:SetBlendMode("ADD")
    button.highlight:SetAlpha(0.5)
    if not AzerothCompendium:HasNativeWaypoints() and AzerothCompendium:SetAtlasOrFallback(button.icon, LOCATION_PIN_BADGE_ATLAS, false) then
        AzerothCompendium:SetAtlasOrFallback(button.highlight, LOCATION_PIN_BADGE_HIGHLIGHT_ATLAS, false)
    else
        button.icon:SetTexture(TAB_ICONS["map"].texture)
        button.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        button.highlight:SetTexture(TAB_ICONS["map"].texture)
        button.highlight:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    end
    button:SetScript("OnClick", function(sel) MapPins.ShowBoss(sel:GetParent().entry) end)
    button:SetScript("OnEnter", function(sel)
        local maps = GetInstanceMaps() or {}
        GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
        GameTooltip:SetText(AzerothCompendium:Trans("LID_SHOWONMAP"))
        if #maps > 1 then GameTooltip:AddLine(GetMapLevelLabel(maps, MapPins.GetBossLevel(sel:GetParent().entry)), 1, 1, 1) end
        GameTooltip:Show()
    end)

    button:SetScript("OnLeave", function() AzerothCompendium:HideGameTooltip() end)
    button:Hide()
    row.mapButton = button
end

function MapPins.UpdateRowButton(row, boss)
    row.mapButton:SetShown(MapPins.GetBossLevel(boss) ~= nil)
    AzerothCompendium:UpdateBossUnlockButton(row, boss)
    AzerothCompendium:UpdateBossRealButton(row, boss)
end

function AzerothCompendium:ShowInstanceDailyRealsTooltip(owner, inst)
    if inst == nil then return end
    local done, total, entries = AzerothCompendium:GetInstanceDailyRealProgress(inst)
    if total <= 0 or entries == nil then return end
    local realName = AzerothCompendium:GetDailyRealName()
    local realIcon = tostring(AzerothCompendium:GetDailyRealIcon())
    local qty, cap = AzerothCompendium:GetDailyRealWallet()
    GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
    GameTooltip:SetText(format("|T%s:16:16:0:0:64:64:5:59:5:59|t %s", realIcon, realName), 1, 0.82, 0)
    GameTooltip:AddDoubleLine(AzerothCompendium:Trans("LID_DAILYREALSTODAY"), format("%d / %d", done, total), 0.9, 0.9, 0.9, done >= total and 0.25 or 1, done >= total and 1 or 0.9, done >= total and 0.25 or 0.55)
    GameTooltip:AddDoubleLine(AzerothCompendium:Trans("LID_DAILYREALSWALLET"), format("%d / %d", qty, cap), 0.9, 0.9, 0.9, qty >= cap and 1 or 1, qty >= cap and 0.4 or 1, qty >= cap and 0.25 or 1)
    GameTooltip:AddLine(" ")
    for _, entry in ipairs(entries) do
        local collected = AzerothCompendium:IsDailyRealCollected(inst.id, entry.key)
        local names = {}
        for _, b in ipairs(entry.bosses) do
            tinsert(names, AzerothCompendium:GetBossName(b))
        end

        local bossLabel = table.concat(names, " / ")
        if entry.worth > 1 then bossLabel = format("%s (%dx)", bossLabel, entry.worth) end
        local statusIcon = collected and "|TInterface\\RaidFrame\\ReadyCheck-Ready:12:12|t " or "|T" .. realIcon .. ":12:12:0:0:64:64:5:59:5:59|t "
        GameTooltip:AddDoubleLine(statusIcon .. bossLabel, AzerothCompendium:Trans(collected and "LID_DAILYREALSCOLLECTED" or "LID_DAILYREALSAVAILABLE"), collected and 0.55 or 1, collected and 0.85 or 1, collected and 0.55 or 1, collected and 0.25 or 1, collected and 1 or 0.82, collected and 0.25 or 0)
    end

    GameTooltip:AddLine(" ")
    GameTooltip:AddLine(format(AzerothCompendium:Trans("LID_DAILYREALSRESET"), AzerothCompendium:FormatDailyResetRemaining()), 0.65, 0.65, 0.65)
    GameTooltip:Show()
end

function AzerothCompendium:AddBossRealButton(row)
    local button = CreateFrame("Button", nil, row)
    button:SetSize(16, 16)
    button:SetFrameLevel(row:GetFrameLevel() + 2)
    button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    button.icon = button:CreateTexture(nil, "ARTWORK")
    button.icon:SetAllPoints(button)
    button.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    button.status = button:CreateTexture(nil, "OVERLAY")
    button.status:SetSize(10, 10)
    button.status:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", 2, -2)
    button.status:SetTexture("Interface\\RaidFrame\\ReadyCheck-Ready")
    button.status:Hide()
    button.worthText = button:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    button.worthText:SetPoint("RIGHT", button, "LEFT", -2, 0)
    button.worthText:SetTextColor(1, 0.9, 0.55)
    button.worthText:Hide()
    button:SetScript("OnClick", function(sel, btn)
        if sel.realEntry == nil or selectedInstance == nil then return end
        if btn == "RightButton" and IsShiftKeyDown and IsShiftKeyDown() then
            local collected = AzerothCompendium:IsDailyRealCollected(selectedInstance.id, sel.realEntry.key)
            AzerothCompendium:SetDailyRealCollected(selectedInstance.id, sel.realEntry.key, not collected)
            return
        end

        local parent = sel:GetParent()
        if parent and parent.Click then parent:Click(btn) end
    end)
    button:SetScript("OnEnter", function(sel)
        local entry = sel.realEntry
        if entry == nil or selectedInstance == nil then return end
        local collected = AzerothCompendium:IsDailyRealCollected(selectedInstance.id, entry.key)
        local realName = AzerothCompendium:GetDailyRealName()
        local realIcon = tostring(AzerothCompendium:GetDailyRealIcon())
        GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
        local title = format("|T%s:16:16:0:0:64:64:5:59:5:59|t %s", realIcon, realName)
        if entry.worth > 1 then title = format("%s (%dx)", title, entry.worth) end
        GameTooltip:SetText(title, 1, 0.82, 0)
        GameTooltip:AddLine(AzerothCompendium:Trans(collected and "LID_DAILYREALSCOLLECTED" or "LID_DAILYREALSAVAILABLE"), collected and 0.25 or 1, collected and 1 or 0.82, collected and 0.25 or 0)
        GameTooltip:AddLine(format(AzerothCompendium:Trans("LID_DAILYREALSRESET"), AzerothCompendium:FormatDailyResetRemaining()), 0.65, 0.65, 0.65)
        GameTooltip:AddDoubleLine(AzerothCompendium:GetCompendiumTooltipLabel((_G.SHIFT_KEY_TEXT or "Shift") .. " + " .. AzerothCompendium:Trans("LID_RIGHTCLICK") .. ":"), AzerothCompendium:Trans("LID_DAILYREALSTOGGLE"), 0.9, 0.9, 0.9, 1, 0.82, 0)
        GameTooltip:Show()
    end)
    button:SetScript("OnLeave", function() AzerothCompendium:HideGameTooltip() end)
    button:Hide()
    row.realButton = button
end

function AzerothCompendium:UpdateBossRealButton(row, boss)
    local button = row.realButton
    if button == nil then return end
    local entry = listKind == "dungeon" and AzerothCompendium:IsDailyRealsActive() and AzerothCompendium:GetBossDailyRealEntry(selectedInstance, boss) or nil
    button.realEntry = entry
    local rightPad = 6
    if row.mapButton and row.mapButton:IsShown() then rightPad = rightPad + 18 end
    if row.unlockButton and row.unlockButton:IsShown() then rightPad = rightPad + 18 end
    if entry == nil then
        button:Hide()
        if UsesBossPortraits() and row.portrait ~= nil then row.text:SetPoint("RIGHT", row, "RIGHT", -rightPad, 0) end
        return
    end

    local collected = AzerothCompendium:IsDailyRealCollected(selectedInstance.id, entry.key)
    button.icon:SetTexture(AzerothCompendium:GetDailyRealIcon())
    button.icon:SetDesaturated(collected)
    button.icon:SetAlpha(collected and 0.45 or 1)
    button.status:SetShown(collected)
    button:ClearAllPoints()
    if row.unlockButton and row.unlockButton:IsShown() then
        button:SetPoint("RIGHT", row.unlockButton, "LEFT", -2, 0)
    elseif row.mapButton and row.mapButton:IsShown() then
        button:SetPoint("RIGHT", row.mapButton, "LEFT", -2, 0)
    else
        button:SetPoint("TOPRIGHT", row, "TOPRIGHT", -4, -4)
    end

    rightPad = rightPad + 18
    if entry.worth > 1 then
        button.worthText:SetText(entry.worth .. "x")
        button.worthText:SetAlpha(collected and 0.45 or 1)
        button.worthText:Show()
        rightPad = rightPad + 18
    else
        button.worthText:Hide()
    end

    if UsesBossPortraits() and row.portrait ~= nil then row.text:SetPoint("RIGHT", row, "RIGHT", -rightPad, 0) end
    button:Show()
end

function AzerothCompendium:FormatBossUnlockNames(attunement, inst)
    if attunement == nil then return nil end
    local names = {}
    local targetList = attunement.unlocksBosses or (attunement.summonsBoss and {attunement.summonsBoss}) or {}
    local searchInst = inst or selectedInstance
    for _, npcID in ipairs(targetList) do
        local found = nil
        for _, boss in ipairs(searchInst and searchInst.bosses or {}) do
            for _, id in ipairs(boss.npcs or {}) do
                if id == npcID then
                    found = AzerothCompendium:GetBossName(boss)
                    break
                end
            end
            if found then break end
        end
        if found then tinsert(names, found) end
    end

    return #names > 0 and table.concat(names, ", ") or nil
end

function AzerothCompendium:FormatReputationProgress(rep)
    if rep == nil then return nil end
    local label = AzerothCompendium:GetStandingLabel(rep.standing)
    if rep.standing >= 8 then return label end
    local maxValue = max(1, (rep.barMax or 0) - (rep.barMin or 0))
    local curValue = max(0, (rep.value or 0) - (rep.barMin or 0))

    return format("%s %d/%d", label, curValue, maxValue)
end

function AzerothCompendium:ShowBossUnlockTooltip(owner, attunement, boss, inst)
    if attunement == nil then return end
    local targetInst = inst or selectedInstance
    GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
    GameTooltip:SetText(AzerothCompendium:Trans("LID_QUESTTREEEXTRABOSS"), 1, 0.82, 0)
    if attunement.key ~= nil then
        local name, link, quality, _, icon = AzerothCompendium:GetItemDisplay(attunement.key)
        if name == nil and C_Item and C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(attunement.key) end
        local color = quality and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[quality]
        local itemName = link or (color and color.hex and (color.hex .. (name or ("Item " .. attunement.key)) .. "|r")) or name or ("Item " .. attunement.key)
        local itemText = (icon and format("|T%s:14:14:0:0:64:64:5:59:5:59|t ", tostring(icon)) or "") .. itemName
        local hasKey, inBank = AzerothCompendium:HasAttunementKey(attunement.key)
        GameTooltip:AddDoubleLine(itemText, AzerothCompendium:FormatAttunementKeyStatus(hasKey, inBank), 1, 1, 1, hasKey and 0.25 or 1, hasKey and 1 or 0.25, 0.25)
    end

    if attunement.factionID ~= nil and attunement.standing ~= nil then
        local factionName = AzerothCompendium:GetFactionName(attunement.factionID)
        local reqLabel = AzerothCompendium:GetStandingLabel(attunement.standing)
        local met, rep = AzerothCompendium:HasAttunementStanding(attunement.factionID, attunement.standing)
        local statusText = rep and AzerothCompendium:FormatReputationProgress(rep) or reqLabel
        GameTooltip:AddDoubleLine(format("%s (%s)", factionName, reqLabel), statusText, 0.9, 0.9, 0.9, met and 0.25 or 1, met and 1 or 0.4, met and 0.25 or 0.25)
    end

    if attunement.repItem ~= nil then
        local name, link, quality, _, icon = AzerothCompendium:GetItemDisplay(attunement.repItem)
        if name == nil and C_Item and C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(attunement.repItem) end
        local color = quality and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[quality]
        local itemName = link or (color and color.hex and (color.hex .. (name or ("Item " .. attunement.repItem)) .. "|r")) or name or ("Item " .. attunement.repItem)
        local itemText = (icon and format("|T%s:14:14:0:0:64:64:5:59:5:59|t ", tostring(icon)) or "") .. itemName
        local hasRep, repInBank = AzerothCompendium:HasAttunementKey(attunement.repItem)
        local hasMain, mainInBank = false, false
        if not hasRep and attunement.key ~= nil then hasMain, mainInBank = AzerothCompendium:HasAttunementKey(attunement.key) end
        local hasItem = hasRep or hasMain
        local itemInBank = hasRep and repInBank or (not hasRep and hasMain and mainInBank)
        GameTooltip:AddDoubleLine(itemText, AzerothCompendium:FormatAttunementKeyStatus(hasItem, itemInBank), 1, 1, 1, hasItem and 0.25 or 1, hasItem and 1 or 0.5, 0.25)
    end

    if boss == nil then
        local bossNames = AzerothCompendium:FormatBossUnlockNames(attunement, targetInst)
        if bossNames then
            local key = attunement.unlocksBosses and "LID_ATTUNEUNLOCKSBOSSES" or "LID_ATTUNESUMMONSBOSS"
            GameTooltip:AddLine(format(AzerothCompendium:Trans(key), bossNames), 1, 1, 1, true)
        end
    end

    if attunement.hintKey then GameTooltip:AddLine(AzerothCompendium:Trans(attunement.hintKey), 1, 0.82, 0, true) end
    GameTooltip:AddDoubleLine(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_LEFTCLICK") .. ":"), AzerothCompendium:Trans("LID_ATTUNEVIEWSTEPS"), 0.9, 0.9, 0.9, 1, 0.82, 0)
    if attunement.factionID ~= nil and AzerothCompendium:GetVendorByFactionID(attunement.factionID) ~= nil then
        GameTooltip:AddDoubleLine(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_RIGHTCLICK") .. ":"), format(AzerothCompendium:Trans("LID_ATTUNEOPENFACTION"), AzerothCompendium:GetFactionName(attunement.factionID)), 0.9, 0.9, 0.9, 1, 0.82, 0)
    end

    GameTooltip:Show()
end

function AzerothCompendium:BuildBossUnlockBanner(attunement, boss, compact)
    if attunement == nil or attunement.key == nil then return nil end
    local name, _, quality, _, icon = AzerothCompendium:GetItemDisplay(attunement.key)
    if name == nil and C_Item and C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(attunement.key) end
    local color = quality and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[quality]
    local itemName = color and color.hex and (color.hex .. (name or ("Item " .. attunement.key)) .. "|r") or name or ("Item " .. attunement.key)
    local hasKey = AzerothCompendium:HasAttunementKey(attunement.key)
    local iconTag = format("|T%s:14:14:0:0:64:64:5:59:5:59|t ", tostring(icon or 134400))
    local statusTag = format("|T%s:12:12|t ", hasKey and "Interface\\RaidFrame\\ReadyCheck-Ready" or "Interface\\RaidFrame\\ReadyCheck-NotReady")
    local text
    if compact and attunement.unlocksBosses ~= nil then
        text = iconTag .. statusTag .. format(AzerothCompendium:Trans("LID_ATTUNEBOSSCOUNT"), #attunement.unlocksBosses, itemName)
    else
        text = iconTag .. statusTag .. format(AzerothCompendium:Trans("LID_ATTUNEREQUIRESKEY"), itemName)
    end

    local info = ""
    if attunement.factionID ~= nil and attunement.standing ~= nil then
        local met = AzerothCompendium:HasAttunementStanding(attunement.factionID, attunement.standing)
        local repColor = met and "|cff40ff40" or "|cffff6640"
        local repText = format("%s (%s)", AzerothCompendium:GetFactionName(attunement.factionID), AzerothCompendium:GetStandingLabel(attunement.standing))
        if compact then
            info = repColor .. AzerothCompendium:GetStandingLabel(attunement.standing) .. "|r"
        else
            info = repColor .. repText .. "|r"
        end
    elseif boss == nil and attunement.summonsBoss ~= nil then
        local bossNames = AzerothCompendium:FormatBossUnlockNames(attunement, selectedInstance)
        if bossNames then info = bossNames end
    end

    local options = {
        hideClose = true,
        clickable = true,
        color = hasKey and {0.15, 0.65, 0.2, 0.16} or {0.85, 0.55, 0.1, 0.18},
        onClick = function(_, button)
            if button == "RightButton" and attunement.factionID ~= nil then
                AzerothCompendium:OpenFaction(attunement.factionID)
            else
                AzerothCompendium:OpenAttunementSteps(selectedInstance)
            end
        end,
        onEnter = function(sel) AzerothCompendium:ShowBossUnlockTooltip(sel, attunement, boss, selectedInstance) end,
        onLeave = function() AzerothCompendium:HideGameTooltip() end,
    }

    return text, info, options
end

function AzerothCompendium:AddBossUnlockButton(row)
    local button = CreateFrame("Button", nil, row)
    button:SetSize(16, 16)
    button:SetFrameLevel(row:GetFrameLevel() + 2)
    button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    button.icon = button:CreateTexture(nil, "ARTWORK")
    button.icon:SetAllPoints(button)
    button.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    button.status = button:CreateTexture(nil, "OVERLAY")
    button.status:SetSize(10, 10)
    button.status:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", 2, -2)
    button.highlight = button:CreateTexture(nil, "HIGHLIGHT")
    button.highlight:SetAllPoints(button)
    button.highlight:SetColorTexture(1, 1, 1, 0.25)
    button:SetScript("OnClick", function(sel, btn)
        local unlock = sel.unlock
        if unlock == nil then return end
        if btn == "RightButton" and unlock.factionID ~= nil then
            AzerothCompendium:OpenFaction(unlock.factionID)
        else
            AzerothCompendium:OpenAttunementSteps(selectedInstance)
        end
    end)
    button:SetScript("OnEnter", function(sel)
        if sel.unlock == nil then return end
        AzerothCompendium:ShowBossUnlockTooltip(sel, sel.unlock, sel:GetParent().entry, selectedInstance)
    end)
    button:SetScript("OnLeave", function() AzerothCompendium:HideGameTooltip() end)
    button:Hide()
    row.unlockButton = button
end

function AzerothCompendium:UpdateBossUnlockButton(row, boss)
    local button = row.unlockButton
    if button == nil then return end
    local unlock = (listKind == "dungeon" or listKind == "raid") and AzerothCompendium:GetBossUnlock(selectedInstance, boss) or nil
    button.unlock = unlock
    if unlock == nil or unlock.key == nil then
        button:Hide()
        if UsesBossPortraits() and row.portrait ~= nil then
            row.text:SetPoint("RIGHT", row, "RIGHT", row.mapButton and row.mapButton:IsShown() and -22 or -6, 0)
        end
        return
    end

    local _, _, _, _, icon = AzerothCompendium:GetItemDisplay(unlock.key)
    local hasKey = AzerothCompendium:HasAttunementKey(unlock.key)
    button.icon:SetTexture(icon or 134400)
    button.icon:SetDesaturated(not hasKey)
    button.icon:SetAlpha(hasKey and 1 or 0.7)
    button.status:SetTexture(hasKey and "Interface\\RaidFrame\\ReadyCheck-Ready" or "Interface\\RaidFrame\\ReadyCheck-NotReady")
    button:ClearAllPoints()
    if row.mapButton and row.mapButton:IsShown() then
        button:SetPoint("RIGHT", row.mapButton, "LEFT", -2, 0)
        if UsesBossPortraits() and row.portrait ~= nil then row.text:SetPoint("RIGHT", row, "RIGHT", -40, 0) end
    else
        button:SetPoint("TOPRIGHT", row, "TOPRIGHT", -4, -4)
        if UsesBossPortraits() and row.portrait ~= nil then row.text:SetPoint("RIGHT", row, "RIGHT", -22, 0) end
    end
    button:Show()
end

function MapPins.FindLevel(maps, artID)
    if artID == nil then return nil end
    local artNum = tonumber(artID)
    for index, info in ipairs(maps or {}) do
        local id = info.id or info.key
        if id == artID or (artNum ~= nil and tonumber(id) == artNum) then return index end
    end
    return nil
end

MapPins.questItemProviders = MapPins.questItemProviders or {}

function MapPins.ParseItemArg(value)
    if type(value) == "number" then
        if value > 0 and floor(value) == value then return value end
        return nil
    end

    if type(value) ~= "string" then return nil end
    local id = tonumber(strmatch(value, "item[:=](%d+)") or strtrim(value))
    if id ~= nil and id > 0 and floor(id) == id then return id end
    return nil
end

function MapPins.IsBagSlotQuestItem(bag, slot, id, getQuestInfo, questClass)
    if getQuestInfo ~= nil then
        local ok, a, b = pcall(getQuestInfo, bag, slot)
        if ok then
            if type(a) == "table" then
                if a.isQuestItem == true or a.questID ~= nil then return true end
            elseif a == true or b ~= nil then
                return true
            end
        end
    end

    local _, _, _, _, _, classID = AzerothCompendium:GetItemInfoInstant(id)
    return classID == questClass
end

function MapPins.GetItemIcon(itemID)
    if type(itemID) ~= "number" or itemID <= 0 then return nil end
    local _, _, _, _, icon = AzerothCompendium:GetItemDisplay(itemID)
    if icon ~= nil then return icon end
    local _, _, _, _, instantIcon = AzerothCompendium:GetItemInfoInstant(itemID)
    return instantIcon or 134400
end

function MapPins.AddBagQuestItems(items, seen)
    local getSlots = C_Container and C_Container.GetContainerNumSlots or GetContainerNumSlots
    local getItemID = C_Container and C_Container.GetContainerItemID or GetContainerItemID
    local getQuestInfo = C_Container and C_Container.GetContainerItemQuestInfo or GetContainerItemQuestInfo
    if getSlots == nil or getItemID == nil then return end
    local questClass = Enum and Enum.ItemClass and Enum.ItemClass.Questitem or 12
    local maxBag = NUM_BAG_SLOTS or 4
    for bag = 0, maxBag do
        local slots = getSlots(bag) or 0
        for slot = 1, slots do
            local id = getItemID(bag, slot)
            if type(id) == "number" and id > 0 and not seen[id] and MapPins.IsBagSlotQuestItem(bag, slot, id, getQuestInfo, questClass) then
                seen[id] = true
                local name = AzerothCompendium:GetItemDisplay(id) or tostring(id)
                tinsert(items, {
                    format("%s (%d) - Bag", name, id),
                    id,
                    MapPins.GetItemIcon(id),
                    name = name,
                    source = "Bag",
                    lower = Lower(name .. " bag"),
                    nameLower = Lower(name),
                    idText = tostring(id),
                    inLog = false,
                    inBag = true,
                })
            end
        end
    end
end

function MapPins.GetQuestItems()
    local items = {}
    local seen = {}
    local questSet = {}
    local logQuestSet = {}
    local questNames = {}
    local target = MapPins.GetDebugTarget and MapPins.GetDebugTarget() or nil
    local targetInst = target and target.inst or selectedInstance

    local function AddItem(itemID, label, fallbackName, inLog)
        if type(itemID) ~= "number" or itemID <= 0 or seen[itemID] then return end
        seen[itemID] = true
        local name = AzerothCompendium:GetItemDisplay(itemID) or fallbackName or tostring(itemID)
        local source = label ~= nil and label ~= "" and tostring(label) or ""
        tinsert(items, {
            source ~= "" and format("%s (%d) - %s", name, itemID, source) or format("%s (%d)", name, itemID),
            itemID,
            MapPins.GetItemIcon(itemID),
            name = name,
            source = source,
            lower = Lower(source ~= "" and (name .. " " .. source) or name),
            nameLower = Lower(name),
            idText = tostring(itemID),
            inLog = inLog == true,
            inBag = false,
        })
    end

    local function AddQuestID(qid, title, isLog)
        if type(qid) ~= "number" or qid <= 0 then return end
        questSet[qid] = true
        if isLog then logQuestSet[qid] = true end
        if questNames[qid] == nil then questNames[qid] = title or AzerothCompendium:GetQuestNameByID(qid) end
        for _, step in ipairs(AzerothCompendium:GetQuestChain(qid)) do
            questSet[step[1]] = true
            if isLog and step[1] == qid then logQuestSet[step[1]] = true end
            if questNames[step[1]] == nil then questNames[step[1]] = step[2] end
        end
    end

    if C_QuestLog ~= nil and C_QuestLog.GetNumQuestLogEntries ~= nil and C_QuestLog.GetInfo ~= nil then
        local count = C_QuestLog.GetNumQuestLogEntries() or 0
        for index = 1, count do
            local info = C_QuestLog.GetInfo(index)
            if info ~= nil and not info.isHeader and type(info.questID) == "number" and info.questID > 0 then
                AddQuestID(info.questID, info.title, true)
            end
        end
    elseif GetNumQuestLogEntries ~= nil and GetQuestLogTitle ~= nil then
        local count = GetNumQuestLogEntries() or 0
        for index = 1, count do
            local title, _, _, isHeader, _, _, _, id = GetQuestLogTitle(index)
            if not isHeader and type(id) == "number" and id > 0 then
                AddQuestID(id, title, true)
            end
        end
    end

    if targetInst ~= nil then
        for _, quest in ipairs(AzerothCompendium:GetInstanceQuests(targetInst)) do
            AddQuestID(quest[1], quest[4], false)
        end
        for _, quest in ipairs(targetInst.id and AzerothCompendium.QUESTS and AzerothCompendium.QUESTS[targetInst.id] or {}) do
            if AzerothCompendium:IsQuestForFlavor(quest[1]) and not AzerothCompendium:IsQuestUnavailable(quest[1]) then
                AddQuestID(quest[1], quest[4], false)
            end
        end
    end

    for qid in pairs(questSet) do
        local qname = questNames[qid] or AzerothCompendium:GetQuestNameByID(qid) or tostring(qid)
        local inLog = logQuestSet[qid] == true
        local startItem = AzerothCompendium.QUESTSTARTITEMS and AzerothCompendium.QUESTSTARTITEMS[qid]
        if startItem ~= nil then AddItem(startItem[1], qname, startItem[2], inLog) end
        local reqItem = AzerothCompendium.QUESTREQUIREDITEMS and AzerothCompendium.QUESTREQUIREDITEMS[qid]
        if reqItem ~= nil then AddItem(reqItem[1], qname, reqItem[2], inLog) end
        local split = AzerothCompendium.QUESTSPLITOBJECTIVES and AzerothCompendium.QUESTSPLITOBJECTIVES[qid]
        if split ~= nil then
            for _, entry in ipairs(split.outsideItems or {}) do
                if type(entry) == "table" then AddItem(entry.id, qname, nil, inLog) end
            end
            for _, entry in ipairs(split.insideItems or {}) do
                if type(entry) == "table" then AddItem(entry.id, qname, nil, inLog) end
            end
            for _, itemID in ipairs(split.doneItems or {}) do
                AddItem(itemID, qname, nil, inLog)
            end
        end
    end

    for _, provider in pairs(MapPins.questItemProviders) do
        local ok, extra = pcall(provider, questSet)
        if ok and type(extra) == "table" then
            for _, pair in ipairs(extra) do
                local itemID, questID = pair[1], pair[2]
                local qname = questNames[questID] or AzerothCompendium:GetQuestNameByID(questID) or tostring(questID)
                AddItem(itemID, qname, nil, logQuestSet[questID] == true)
            end
        end
    end

    local attunement = targetInst ~= nil and AzerothCompendium:GetAttunement(targetInst) or nil
    if attunement ~= nil and attunement.opens ~= nil and attunement.key ~= nil then
        AddItem(attunement.key, AzerothCompendium:Trans("LID_QUESTTREEATTUNE"), nil, false)
    end

    MapPins.AddBagQuestItems(items, seen)
    table.sort(items, function(a, b)
        if a.inLog ~= b.inLog then return a.inLog end
        if a.inBag ~= b.inBag then return a.inBag end
        if a.nameLower ~= b.nameLower then return a.nameLower < b.nameLower end
        return a[2] < b[2]
    end)
    return items
end

function MapPins.FindQuestForItem(itemID, nodes)
    local questSet = {}
    for _, node in ipairs(nodes or {}) do
        questSet[node.id] = true
        local item = AzerothCompendium.QUESTSTARTITEMS and AzerothCompendium.QUESTSTARTITEMS[node.id]
        if item ~= nil and item[1] == itemID then return node.id end
        local req = AzerothCompendium.QUESTREQUIREDITEMS and AzerothCompendium.QUESTREQUIREDITEMS[node.id]
        if req ~= nil and req[1] == itemID then return node.id end
        local split = AzerothCompendium.QUESTSPLITOBJECTIVES and AzerothCompendium.QUESTSPLITOBJECTIVES[node.id]
        if split ~= nil then
            for _, entry in ipairs(split.outsideItems or {}) do
                if type(entry) == "table" and entry.id == itemID then return node.id end
            end
            for _, entry in ipairs(split.insideItems or {}) do
                if type(entry) == "table" and entry.id == itemID then return node.id end
            end
            for _, id in ipairs(split.doneItems or {}) do
                if id == itemID then return node.id end
            end
        end
    end

    for _, provider in pairs(MapPins.questItemProviders) do
        local ok, extra = pcall(provider, questSet)
        if ok and type(extra) == "table" then
            for _, pair in ipairs(extra) do
                if pair[1] == itemID and questSet[pair[2]] then return pair[2] end
            end
        end
    end

    return nil
end

function MapPins.GetItemName(itemID)
    local name = AzerothCompendium:GetItemDisplay(itemID)
    if name ~= nil then return name end
    for _, item in pairs(AzerothCompendium.QUESTSTARTITEMS or {}) do
        if item[1] == itemID then return item[2] or tostring(itemID) end
    end
    return tostring(itemID)
end

function MapPins.Create(view)
    local pin = CreateFrame("Button", nil, view.viewport)
    pin:SetSize(MapPins.size, MapPins.size)
    pin:SetFrameLevel(view:GetFrameLevel() + 2)
    pin.icon = pin:CreateTexture(nil, "ARTWORK")
    pin.highlight = pin:CreateTexture(nil, "HIGHLIGHT")
    pin.highlight:SetBlendMode("ADD")
    pin.highlight:SetAlpha(0.5)
    pin.portrait = pin:CreateTexture(nil, "ARTWORK")
    pin.portrait:SetPoint("TOPLEFT", pin, "TOPLEFT", 2, -2)
    pin.portrait:SetPoint("BOTTOMRIGHT", pin, "BOTTOMRIGHT", -2, 2)
    pin.ring = AddIconRing(pin, pin.portrait, MapPins.bossSize - 4)
    pin.rankBorder = AddRankBorder(pin, pin.portrait, MapPins.bossSize - 4, true)
    local scale = (MapPins.bossSize - 4) / 64
    local badgeSize = MapPins.bossSize * 0.5
    pin.bossDragon = pin:CreateTexture(nil, "OVERLAY", nil, 2)
    pin.bossDragon:SetSize(256 * scale, 128 * scale)
    pin.bossDragon:SetPoint("CENTER", pin, "CENTER", -54 * scale, -20 * scale)
    pin.bossDragon:Hide()
    pin.levelBadge = CreateFrame("Frame", nil, pin)
    pin.levelBadge:SetSize(badgeSize, badgeSize)
    pin.levelBadgeBase = badgeSize
    pin.levelBadge:SetPoint("CENTER", pin, "CENTER", 32 * scale, -30 * scale)
    pin.levelBadge:SetFrameLevel(pin:GetFrameLevel() + 2)
    pin.levelRing = pin.levelBadge:CreateTexture(nil, "BORDER")
    pin.levelRing:SetAllPoints(pin.levelBadge)
    pin.levelFill = pin.levelBadge:CreateTexture(nil, "ARTWORK")
    pin.levelFill:SetPoint("TOPLEFT", pin.levelBadge, "TOPLEFT", 1.5, -1.5)
    pin.levelFill:SetPoint("BOTTOMRIGHT", pin.levelBadge, "BOTTOMRIGHT", -1.5, 1.5)
    pin.levelFill:SetColorTexture(0.05, 0.04, 0.03, 0.95)
    pin.levelText = pin.levelBadge:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    pin.levelText:SetAllPoints(pin.levelBadge)
    pin.levelText:SetJustifyH("CENTER")
    pin.levelText:SetJustifyV("MIDDLE")
    pin.levelText:SetWordWrap(false)
    local fontFile = pin.levelText:GetFont()
    if fontFile then pin.levelText:SetFont(fontFile, 10, "OUTLINE") end
    pin.levelSkull = pin.levelBadge:CreateTexture(nil, "OVERLAY")
    pin.levelSkull:SetSize(badgeSize - 5, badgeSize - 5)
    pin.levelSkull:SetPoint("CENTER", pin.levelBadge, "CENTER", 0, 0)
    pin.levelSkull:SetTexture("Interface\\TargetingFrame\\UI-TargetingFrame-Skull")
    pin.levelBadge:Hide()
    pin.realBadge = CreateFrame("Frame", nil, pin)
    pin.realBadge:SetSize(badgeSize, badgeSize)
    pin.realBadge:SetPoint("CENTER", pin, "CENTER", 32 * scale, 30 * scale)
    pin.realBadge:SetFrameLevel(pin:GetFrameLevel() + 2)
    pin.realRing = pin.realBadge:CreateTexture(nil, "BORDER")
    pin.realRing:SetAllPoints(pin.realBadge)
    pin.realFill = pin.realBadge:CreateTexture(nil, "ARTWORK", nil, 0)
    pin.realFill:SetPoint("TOPLEFT", pin.realBadge, "TOPLEFT", 1.5, -1.5)
    pin.realFill:SetPoint("BOTTOMRIGHT", pin.realBadge, "BOTTOMRIGHT", -1.5, 1.5)
    pin.realFill:SetColorTexture(0.05, 0.04, 0.03, 0.95)
    pin.realIcon = pin.realBadge:CreateTexture(nil, "ARTWORK", nil, 1)
    pin.realIcon:SetPoint("TOPLEFT", pin.realBadge, "TOPLEFT", 2, -2)
    pin.realIcon:SetPoint("BOTTOMRIGHT", pin.realBadge, "BOTTOMRIGHT", -2, 2)
    pcall(pin.realIcon.SetTexCoord, pin.realIcon, 0.08, 0.92, 0.08, 0.92)
    pin.realCount = pin.realBadge:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    pcall(pin.realCount.SetDrawLayer, pin.realCount, "ARTWORK", 3)
    pin.realCount:SetAllPoints(pin.realBadge)
    pin.realCount:SetJustifyH("CENTER")
    pin.realCount:SetJustifyV("MIDDLE")
    pin.realCount:SetWordWrap(false)
    if fontFile then pin.realCount:SetFont(fontFile, 11, "THICKOUTLINE") end
    pin.realCount:SetTextColor(1, 0.96, 0.72)
    pin.realCount:Hide()
    pin.realCheck = pin.realBadge:CreateTexture(nil, "OVERLAY", nil, 2)
    pin.realCheck:SetSize(badgeSize - 2, badgeSize - 2)
    pin.realCheck:SetPoint("CENTER", pin.realBadge, "CENTER", 0, 0)
    pin.realCheck:SetTexture("Interface\\RaidFrame\\ReadyCheck-Ready")
    pin.realCheck:Hide()
    pin.realBadge:Hide()
    pin.label = pin:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    pin.label:SetPoint("BOTTOMRIGHT", pin, "BOTTOMRIGHT", 4, -2)
    local labelFont, labelSize = pin.label:GetFont()
    if labelFont then pin.label:SetFont(labelFont, labelSize + 2, "THICKOUTLINE") end
    pin.label:Hide()
    pin.factionBadge = pin:CreateTexture(nil, "OVERLAY", nil, 6)
    pin.factionBadge:SetSize(14, 14)
    pin.factionBadge:SetPoint("TOPLEFT", pin, "TOPLEFT", -4, 4)
    pin.factionBadge:Hide()
    pin.dead = pin:CreateTexture(nil, "OVERLAY", nil, 3)
    pin.dead:SetTexture("Interface\\RaidFrame\\ReadyCheck-NotReady")
    pin.dead:SetPoint("TOPLEFT", pin.portrait, "TOPLEFT", 1, -1)
    pin.dead:SetPoint("BOTTOMRIGHT", pin.portrait, "BOTTOMRIGHT", -1, 1)
    pin.dead:Hide()
    pin.owned = pin:CreateTexture(nil, "OVERLAY", nil, 3)
    pin.owned:SetTexture("Interface\\RaidFrame\\ReadyCheck-Ready")
    pin.owned:SetPoint("TOPLEFT", pin.portrait, "TOPLEFT", 1, -1)
    pin.owned:SetPoint("BOTTOMRIGHT", pin.portrait, "BOTTOMRIGHT", -1, 1)
    pin.owned:Hide()
    if pin.CreateMaskTexture and pin.portrait.AddMaskTexture then
        for _, texture in ipairs({pin.portrait, pin.levelRing, pin.levelFill, pin.realRing, pin.realFill, pin.realIcon}) do
            local mask = pin:CreateMaskTexture()
            mask:SetAllPoints(texture)
            mask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
            texture:AddMaskTexture(mask)
        end

        pin.masked = true
    end

    pin:EnableMouseWheel(true)
    pin:SetScript("OnMouseWheel", function(_, delta) MapPins.Zoom(view, delta) end)
    pin:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    pin:SetScript("OnClick", function(sel, mouse) MapPins.OnClick(sel, mouse) end)
    pin:SetScript("OnEnter", function(sel) MapPins.OnEnter(sel) end)
    pin:SetScript("OnLeave", function(sel) MapPins.OnLeave(sel) end)
    return pin
end

function MapPins.Style(pin)
    local isBoss = pin.kind == "boss"
    local size = isBoss and MapPins.bossSize or MapPins.size
    pin:SetSize(size, size)
    local isItem = pin.kind == "item"
    AzerothCompendium:UpdateWishlistStar(pin, pin.portrait, isItem and pin.entry[4] or nil)
    pin.portrait:SetShown(isBoss or isItem)
    pin.portrait:SetDesaturated(false)
    pin.portrait:SetVertexColor(1, 1, 1)
    pin.icon:SetShown(not isBoss and not isItem)
    pin.icon:SetDesaturated(false)
    pin.icon:SetAlpha(1)
    pcall(pin.portrait.SetTexCoord, pin.portrait, 0, 1, 0, 1)
    pin.ring:SetSize((size - 4) * 1.55, (size - 4) * 1.55)
    pin.rankBorder:SetSize(size - 1, size - 1)
    pin.rankBorder:Hide()
    pin.bossDragon:Hide()
    pin.dead:Hide()
    pin.owned:Hide()
    pin.levelBadge:Hide()
    pin.realBadge:Hide()
    pin.realCount:Hide()
    pin.realCheck:Hide()
    pin.ring:Hide()
    pin.label:Hide()
    local showFaction = MapPins.debug or (AzerothCompendium.InstanceRouteDebug ~= nil and AzerothCompendium.InstanceRouteDebug:IsEditing())
    local fSide = showFaction and pin.entry ~= nil and AzerothCompendium.GetMapPinFactionSide ~= nil and AzerothCompendium:GetMapPinFactionSide(pin.kind, pin.entry[4], pin.entry.quest) or nil
    if fSide == 1 or fSide == 2 then
        local fSize = isBoss and 16 or 14
        pin.factionBadge:SetSize(fSize, fSize)
        pin.factionBadge:SetTexture(fSide == 1 and "Interface\\Timer\\Alliance-Logo" or "Interface\\Timer\\Horde-Logo")
        pin.factionBadge:Show()
    else
        pin.factionBadge:Hide()
    end
    pin.icon:SetTexCoord(0, 1, 0, 1)
    pin.highlight:SetTexCoord(0, 1, 0, 1)
    if MapPins.extraKinds[pin.kind] then
        pin.portraitModel = nil
        MapPins.ApplyExtraIcon(pin)
        return
    end

    if isBoss then
        UpdateBossLevelBadge(pin, pin.boss)
        pin.highlight:SetTexture(nil)
        local model = pin.boss.model
        if model == nil or pin.portraitModel ~= model then
            local applied = false
            if model ~= nil and SetPortraitTextureFromCreatureDisplayID then applied = pcall(SetPortraitTextureFromCreatureDisplayID, pin.portrait, model) end
            if applied then
                pin.portraitModel = model
            else
                pin.portraitModel = nil
                pin.portrait:SetTexture(BOSS_PORTRAIT_FALLBACK)
            end
        end
        local killed = AzerothCompendium.DungeonTracker ~= nil and AzerothCompendium.DungeonTracker:IsBossKilled(pin.boss or pin.entry[4])
        if killed then
            pin.portrait:SetDesaturated(true)
            pin.portrait:SetVertexColor(0.6, 0.6, 0.6)
            pin.dead:Show()
        end
        local realInfo = AzerothCompendium:GetBossDailyRealStatus(pin.boss, selectedInstance)
        if realInfo ~= nil then
            local collected = realInfo.collected == true
            if collected then
                pin.realRing:SetColorTexture(0.28, 0.85, 0.38, 1)
            else
                pin.realRing:SetColorTexture(0.95, 0.78, 0.28, 1)
            end
            pin.realIcon:SetTexture(realInfo.icon or "Interface\\Icons\\INV_Misc_Coin_16")
            pin.realIcon:SetDesaturated(collected)
            pin.realIcon:SetAlpha(collected and 0.55 or 1)
            local worth = tonumber(realInfo.worth) or 1
            if worth > 1 then
                pin.realCount:SetText(tostring(worth))
                pin.realCount:SetAlpha(collected and 0.65 or 1)
                pin.realCount:Show()
            else
                pin.realCount:Hide()
            end
            pin.realCheck:SetShown(collected)
            pin.realBadge:Show()
        end
        return
    end

    pin.portraitModel = nil
    if isItem then
        local _, _, _, _, texture = AzerothCompendium:GetItemDisplay(pin.entry[4])
        pin.portrait:SetTexture(texture or 134400)
        pcall(pin.portrait.SetTexCoord, pin.portrait, 0.07, 0.93, 0.07, 0.93)
        if not MapPins.debug and AzerothCompendium.IsInstanceItemOwned ~= nil and AzerothCompendium:IsInstanceItemOwned(pin.entry[4]) then
            pin.portrait:SetVertexColor(0.65, 0.65, 0.65)
            pin.owned:Show()
        end
        pin.rankBorder:SetVertexColor(1, 1, 1, 1)
        pin.rankBorder:Show()
        pin.highlight:SetTexture(nil)
        return
    end

    local icon = nil
    if pin.kind == "entrance" then
        local raid = selectedInstance ~= nil and selectedInstance.type == "raid"
        icon = ResolveIcon(raid and RAID_ICON_CANDIDATES or DUNGEON_ICON_CANDIDATES, DUNGEON_ICON_FALLBACK)
    else
        icon = ResolveIcon(pin.up and MapPins.upIcons or MapPins.downIcons, MapPins.levelFallback)
    end

    ApplyIcon(pin.icon, icon)
    ApplyIcon(pin.highlight, icon)
    local pairLabel = pin.kind == "level" and pin.entry ~= nil and AzerothCompendium.GetInstanceLevelPairLabel ~= nil and AzerothCompendium:GetInstanceLevelPairLabel(pin.entry[2], pin.entry[3], pin.entry.pair) or nil
    if pairLabel == nil then return end
    pin.levelRing:SetColorTexture(0.95, 0.78, 0.3, 1)
    pin.levelSkull:Hide()
    pin.levelText:ClearAllPoints()
    pin.levelText:SetPoint("TOPLEFT", pin.levelBadge, "TOPLEFT", 1, 0)
    pin.levelText:SetPoint("BOTTOMRIGHT", pin.levelBadge, "BOTTOMRIGHT", 1, 0)
    pin.levelText:SetText(pairLabel)
    pin.levelText:SetTextColor(1, 0.92, 0.6)
    pin.levelText:Show()
    pin.levelBadge:SetSize(pin.levelBadgeBase, pin.levelBadgeBase)
    pin.levelBadge:Show()
end

MapPins.extraKinds = {queststart = true, questend = true, npc = true, marker = true, objective = true}
MapPins.tier = {boss = 2, item = 3, marker = 3, objective = 3, queststart = 4, questend = 4, npc = 4}
MapPins.questIcons = {
    queststart = {{"QuestNormal", "Quest-Available"}, "Interface\\GossipFrame\\AvailableQuestIcon"},
    questend = {{"QuestTurnin", "Quest-Complete"}, "Interface\\GossipFrame\\ActiveQuestIcon"},
    questobjective = {{}, "Interface\\GossipFrame\\GossipGossipIcon"},
}
MapPins.markerIcons = {
    {"Vial / Potion", "Interface\\Icons\\INV_Potion_83"},
    {"Crystal Pool / Water", "Interface\\Icons\\Spell_Frost_SummonWaterElemental"},
    {"Vine / Plant", "Interface\\Icons\\INV_Misc_Herb_01"},
    {"Crystal", "Interface\\Icons\\INV_Misc_Gem_Topaz_01"},
    {"Stone tablet", "Interface\\Icons\\INV_Misc_StoneTablet_04"},
    {"Serpent", "Interface\\Icons\\Ability_Hunter_Pet_WindSerpent"},
    {"Serpent statue", "Interface\\AddOns\\AzerothCompendium\\media\\serpentstatue"},
    {"Idol", "Interface\\Icons\\INV_Misc_Idol_02"},
    {"Idol 2", "Interface\\Icons\\INV_Misc_Idol_03"},
    {"Lever / gear", "Interface\\Icons\\INV_Misc_Gear_01"},
    {"Key", "Interface\\Icons\\INV_Misc_Key_03"},
    {"Chest", "Interface\\Icons\\INV_Box_02"},
    {"Crate", "Interface\\Icons\\INV_Crate_01"},
    {"Book", "Interface\\Icons\\INV_Misc_Book_09"},
    {"Scroll", "Interface\\Icons\\INV_Scroll_03"},
    {"Torch", "Interface\\Icons\\INV_Torch_Lit"},
    {"Fire / Brazier", "Interface\\Icons\\Spell_Fire_Fire"},
    {"Altar / Shrine", "Interface\\Icons\\Spell_Holy_Resurrection"},
    {"Rune", "Interface\\Icons\\INV_Misc_Rune_01"},
    {"Orb", "Interface\\Icons\\INV_Misc_Orb_01"},
    {"Banner / Flag", "Interface\\Icons\\INV_Banner_03"},
    {"Bag / Loot", "Interface\\Icons\\INV_Misc_Bag_10"},
    {"Map / Location", "Interface\\Icons\\INV_Misc_Map_01"},
    {"Target / Kill", "Interface\\Icons\\Ability_Hunter_SniperShot"},
    {"Eye / Scout", "Interface\\Icons\\Spell_Shadow_EvilEye"},
    {"Sparkle / Magic", "Interface\\Icons\\Spell_Nature_StarFall"},
    {"Corpse / Skeleton", "Interface\\Icons\\INV_Misc_Bone_HumanSkull_01"},
    {"Skull", "Interface\\TargetingFrame\\UI-TargetingFrame-Skull"},
    {"Star", "Interface\\TargetingFrame\\UI-RaidTargetingIcon_1"},
    {"Exclamation", "Interface\\GossipFrame\\AvailableQuestIcon"},
    {"Question", "Interface\\GossipFrame\\ActiveQuestIcon"},
}

function MapPins.CloneQuest(quest)
    if type(quest) == "number" then
        local id = floor(quest)
        return id > 0 and id or nil
    end
    if type(quest) == "table" then
        local copy, seen = {}, {}
        for _, v in ipairs(quest) do
            local id = tonumber(v)
            if id ~= nil and id > 0 then
                id = floor(id)
                if not seen[id] then
                    seen[id] = true
                    tinsert(copy, id)
                end
            end
        end
        if #copy == 1 then return copy[1] end
        if #copy > 1 then return copy end
    end
    return nil
end

function MapPins.ParseQuestArg(value)
    if type(value) == "number" or type(value) == "table" then return MapPins.CloneQuest(value) end
    if type(value) ~= "string" then return nil end
    local ids, seen = {}, {}
    for token in string.gmatch(value, "%d+") do
        local id = tonumber(token)
        if id ~= nil and id > 0 then
            id = floor(id)
            if not seen[id] then
                seen[id] = true
                tinsert(ids, id)
            end
        end
    end
    if #ids == 1 then return ids[1] end
    if #ids > 1 then return ids end
    return nil
end

function MapPins.SameQuest(a, b)
    a = MapPins.CloneQuest(a)
    b = MapPins.CloneQuest(b)
    if a == nil and b == nil then return true end
    if type(a) ~= type(b) then return false end
    if type(a) == "number" then return a == b end
    if #a ~= #b then return false end
    for i = 1, #a do
        if a[i] ~= b[i] then return false end
    end
    return true
end

function MapPins.FormatQuestInput(quest)
    if type(quest) == "number" and quest > 0 then return tostring(quest) end
    if type(quest) == "table" and #quest > 0 then
        local parts = {}
        for _, id in ipairs(quest) do
            if type(id) == "number" and id > 0 then tinsert(parts, tostring(id)) end
        end
        return table.concat(parts, ", ")
    end
    return ""
end

function MapPins.FormatQuestLua(quest)
    if type(quest) == "number" and quest > 0 then return format("quest = %d", quest) end
    if type(quest) == "table" and #quest > 0 then
        local parts = {}
        for _, id in ipairs(quest) do
            if type(id) == "number" and id > 0 then tinsert(parts, tostring(id)) end
        end
        if #parts == 1 then return "quest = " .. parts[1] end
        if #parts > 1 then return "quest = {" .. table.concat(parts, ", ") .. "}" end
    end
    return nil
end

function MapPins.GetPrimaryQuestID(quest)
    if type(quest) == "number" and quest > 0 then return quest end
    if type(quest) == "table" then
        for _, id in ipairs(quest) do
            if type(id) == "number" and id > 0 then
                local data = AzerothCompendium:GetQuestDataByID(id)
                if data == nil or AzerothCompendium:IsQuestSideVisible(data[3]) then return id end
            end
        end
        return type(quest[1]) == "number" and quest[1] > 0 and quest[1] or nil
    end
    return nil
end

function MapPins.IsSquareIcon(icon)
    if type(icon) == "number" then return true end
    if type(icon) ~= "string" then return false end
    return strfind(strlower(icon), "^interface\\icons\\") ~= nil
end

function MapPins.SetIcon(texture, icon)
    if type(icon) == "string" and C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(icon) then
        texture:SetAtlas(icon)
    else
        texture:SetTexture(tonumber(icon) or icon or 134400)
    end
end

function MapPins.ApplyExtraIcon(pin)
    local icon = pin.entry[4]
    local isCustom = pin.kind == "marker" or pin.kind == "objective"
    if isCustom and MapPins.IsSquareIcon(icon) then
        pin.icon:Hide()
        pin.portrait:Show()
        pin.portrait:SetTexture(icon or 134400)
        pcall(pin.portrait.SetTexCoord, pin.portrait, 0.07, 0.93, 0.07, 0.93)
        if pin.kind == "objective" or pin.entry.quest ~= nil then
            pin.rankBorder:SetVertexColor(1, 0.82, 0.2, 1)
        else
            pin.rankBorder:SetVertexColor(1, 1, 1, 1)
        end
        pin.rankBorder:Show()
        pin.highlight:SetTexture(nil)
    else
        local desat = false
        if not isCustom then
            local iconKind = pin.kind
            if pin.kind == "npc" then
                local _, resolvedKind, resolvedDesat = AzerothCompendium:EvaluateQuestNpcPin(pin.entry[4], MapPins.debug)
                iconKind = resolvedKind or "queststart"
                desat = resolvedDesat == true
            end
            local def = MapPins.questIcons[iconKind] or MapPins.questIcons.queststart
            icon = ResolveIcon(def[1], def[2])[1]
        end
        pin.portrait:Hide()
        pin.icon:Show()
        pin.icon:SetDesaturated(desat)
        pin.icon:SetAlpha(desat and 0.85 or 1)
        pin.icon:ClearAllPoints()
        pin.icon:SetAllPoints(pin)
        pin.highlight:ClearAllPoints()
        pin.highlight:SetAllPoints(pin)
        MapPins.SetIcon(pin.icon, icon)
        MapPins.SetIcon(pin.highlight, icon)
    end

    local label = isCustom and pin.entry.label or nil
    pin.label:SetText(label or "")
    pin.label:SetShown(label ~= nil and label ~= "")
end

function MapPins.IsQuestPinVisible(entry)
    if MapPins.debug then return true end
    if entry ~= nil and entry[1] == "npc" then
        local visible = AzerothCompendium:EvaluateQuestNpcPin(entry[4], false)
        return visible
    end
    local questID = entry[4]
    if type(questID) ~= "number" then return false end
    if entry[1] == "questend" then return AzerothCompendium:IsQuestEndReady(questID) end
    return AzerothCompendium:IsQuestStartAcceptable(questID)
end

function MapPins.IsItemPinVisible(entry)
    if MapPins.debug then return true end
    local itemID = entry[4]
    if type(itemID) ~= "number" or itemID <= 0 then return false end
    if AzerothCompendium.IsInstanceItemPinVisible ~= nil then return AzerothCompendium:IsInstanceItemPinVisible(itemID) end
    return true
end

function MapPins.IsMarkerPinVisible(entry)
    if MapPins.debug then return true end
    local quest = entry ~= nil and entry.quest or nil
    local isObjective = entry ~= nil and entry[1] == "objective"
    if quest == nil then return not isObjective end
    local function CheckQuest(questID)
        if type(questID) ~= "number" or questID <= 0 then return false end
        local data = AzerothCompendium:GetQuestDataByID(questID)
        if data ~= nil and not AzerothCompendium:IsQuestSideVisible(data[3]) then return false end
        if AzerothCompendium:IsQuestCompleted(questID) then return false end
        return AzerothCompendium:IsQuestActive(questID) and not AzerothCompendium:IsQuestReadyForTurnIn(questID)
    end

    if type(quest) == "number" then return quest <= 0 and not isObjective or CheckQuest(quest) end
    if type(quest) == "table" then
        if #quest == 0 then return not isObjective end
        for _, questID in ipairs(quest) do
            if CheckQuest(questID) then return true end
        end

        return false
    end

    return not isObjective
end

function MapPins.ShowExtraTooltip(pin)
    local entry = pin.entry
    if entry[1] == "npc" then
        AzerothCompendium:AddQuestNpcTooltip(GameTooltip, entry[4], nil, MapPins.debug, entry.hint)
        return
    end
    if entry[1] == "marker" or entry[1] == "objective" then
        local qid = MapPins.GetPrimaryQuestID(entry.quest)
        local qName = qid ~= nil and AzerothCompendium:GetQuestNameByID(qid) or nil
        if entry.label ~= nil and entry.label ~= "" then
            GameTooltip:SetText(entry.label)
            if entry.tip ~= nil and entry.tip ~= "" then GameTooltip:AddLine(entry.tip, 1, 1, 1, true) end
        elseif entry.tip ~= nil and entry.tip ~= "" then
            GameTooltip:SetText(entry.tip)
        else
            GameTooltip:SetText(entry[1] == "objective" and qName or " ")
        end
        if qid ~= nil then
            if qName ~= nil and qName ~= "" and qName ~= entry.tip then GameTooltip:AddLine(qName, 1, 0.82, 0, true) end
            if C_QuestLog and C_QuestLog.RequestLoadQuestByID then pcall(C_QuestLog.RequestLoadQuestByID, qid) end
        end
        if entry.hint ~= nil and entry.hint ~= "" then GameTooltip:AddLine(entry.hint, 0.6, 0.9, 1, true) end
        return
    end

    local questID = entry[4]
    local shown = false
    local hasData = C_TooltipInfo == nil or C_TooltipInfo.GetHyperlink == nil
    if not hasData then
        local ok, data = pcall(C_TooltipInfo.GetHyperlink, "quest:" .. questID)
        hasData = ok and type(data) == "table" and type(data.lines) == "table" and #data.lines > 0
    end

    if hasData then shown = pcall(GameTooltip.SetHyperlink, GameTooltip, "quest:" .. questID) end

    if not shown or not GameTooltip:IsOwned(pin) or GameTooltip:NumLines() == 0 then
        GameTooltip:SetOwner(pin, "ANCHOR_RIGHT")
        GameTooltip:SetText(AzerothCompendium:GetQuestNameByID(questID), 1, 0.82, 0)
        if C_QuestLog and C_QuestLog.RequestLoadQuestByID then pcall(C_QuestLog.RequestLoadQuestByID, questID) end
    end

    GameTooltip:AddLine(AzerothCompendium:Trans(entry[1] == "queststart" and "LID_MAPPINQUESTSTART" or "LID_MAPPINQUESTEND"), 1, 0.82, 0)
    if entry.hint ~= nil and entry.hint ~= "" then GameTooltip:AddLine(entry.hint, 0.6, 0.9, 1, true) end
    GameTooltip:AddLine(AzerothCompendium:Trans("LID_MAPPINQUESTHINT"), 0.6, 0.6, 0.6)
end

function MapPins.GetQuestOptions()
    local options = {}
    local seen = {}
    local function AddOption(id, name, level, inLog)
        if type(id) ~= "number" or id <= 0 or seen[id] then return end
        seen[id] = true
        local title = name ~= nil and name ~= "" and tostring(name) or tostring(AzerothCompendium:GetQuestNameByID(id) or id)
        local qLevel = tonumber(level)
        if qLevel == nil or qLevel <= 0 then qLevel = AzerothCompendium:GetQuestRecommendedLevel(id) or 0 end
        local prefix = inLog and "[Log] " or ""
        local lvlTag = qLevel > 0 and format("[%d] ", qLevel) or ""
        tinsert(options, {
            format("%s%s%s (%d)", prefix, lvlTag, title, id),
            id,
            name = title,
            lower = Lower(title),
            idText = tostring(id),
            level = qLevel,
            inLog = inLog == true,
        })
    end

    if C_QuestLog ~= nil and C_QuestLog.GetNumQuestLogEntries ~= nil and C_QuestLog.GetInfo ~= nil then
        local count = C_QuestLog.GetNumQuestLogEntries() or 0
        for index = 1, count do
            local info = C_QuestLog.GetInfo(index)
            if info ~= nil and not info.isHeader and type(info.questID) == "number" and info.questID > 0 then
                AddOption(info.questID, info.title, info.level, true)
            end
        end
    elseif GetNumQuestLogEntries ~= nil and GetQuestLogTitle ~= nil then
        local count = GetNumQuestLogEntries() or 0
        for index = 1, count do
            local title, lvl, _, isHeader, _, _, _, id = GetQuestLogTitle(index)
            if not isHeader and type(id) == "number" and id > 0 then
                AddOption(id, title, lvl, true)
            end
        end
    end

    local target = MapPins.GetDebugTarget and MapPins.GetDebugTarget() or nil
    local targetInst = target and target.inst or selectedInstance
    if targetInst ~= nil then
        for _, quest in ipairs(AzerothCompendium:GetInstanceQuests(targetInst)) do
            for _, step in ipairs(AzerothCompendium:GetQuestChain(quest[1])) do
                AddOption(step[1], step[2], nil, false)
            end
        end
        for _, quest in ipairs(targetInst.id and AzerothCompendium.QUESTS and AzerothCompendium.QUESTS[targetInst.id] or {}) do
            if AzerothCompendium:IsQuestForFlavor(quest[1]) and not AzerothCompendium:IsQuestUnavailable(quest[1]) then
                for _, step in ipairs(AzerothCompendium:GetQuestChain(quest[1])) do
                    AddOption(step[1], step[2], nil, false)
                end
            end
        end
    end

    table.sort(options, function(a, b)
        if a.inLog ~= b.inLog then return a.inLog end
        local aKnown = (a.level or 0) > 0
        local bKnown = (b.level or 0) > 0
        if aKnown ~= bKnown then return aKnown end
        if (a.level or 0) ~= (b.level or 0) then return (a.level or 0) < (b.level or 0) end
        if a.lower ~= b.lower then return a.lower < b.lower end
        return a[2] < b[2]
    end)
    return options
end

MapPins.patrolPins = {}
MapPins.patrolItems = {}

function MapPins.StepPatrols(view)
    local list = MapPins.patrolPins
    if view == nil or not view:IsVisible() or #list == 0 then
        if MapPins.patrolTicker ~= nil then MapPins.patrolTicker:Hide() end
        return
    end
    local w = view.art:GetWidth() or 0
    local h = view.art:GetHeight() or 0
    if w <= 0 or h <= 0 or AzerothCompendium.EvalInstancePatrol == nil then return end
    local now = GetTime()
    for i = 1, #list do
        local pin = list[i]
        local entry = pin.entry
        if pin:IsShown() and entry ~= nil and type(entry.path) == "table" and not pin:IsMouseOver() then
            local px, py = AzerothCompendium:EvalInstancePatrol(entry.path, entry.loop, entry.speed, now)
            if px ~= nil then
                local scale = pin._acScale or 1
                local ax = w * px / scale
                local ay = -h * py / scale
                if pin._acAx == nil or abs(ax - pin._acAx) > 0.15 or abs(ay - pin._acAy) > 0.15 then
                    pin._acAx = ax
                    pin._acAy = ay
                    pin:ClearAllPoints()
                    pin:SetPoint("CENTER", view.art, "TOPLEFT", ax, ay)
                end
            end
        end
    end
end

function MapPins.Layout(view)
    local w = view.art:GetWidth()
    local h = view.art:GetHeight()
    local zoom = view.zoom or 1
    local baseW = view.baseWidth or (w / zoom)
    local baseH = view.baseHeight or (h / zoom)
    local artScale = AzerothCompendium.GetInstancePinArtScale ~= nil and AzerothCompendium:GetInstancePinArtScale(baseW, baseH) or 1
    local bossScale = MapPins.bossScale.base * MapPins.GetBossScale()
    wipe(MapPins.patrolPins)
    wipe(MapPins.patrolItems)
    local now = GetTime()
    local patrolEnabled = AzerothCompendium:GetSharedOption("INSTANCEPINS_PATROL")
    for _, pin in ipairs(MapPins.pool) do
        if pin:IsShown() then
            local entry = pin.entry
            local isBoss = pin.kind == "boss" and entry ~= nil
            local canPatrol = entry ~= nil and (pin.kind == "boss" or pin.kind == "npc")
            local hasPath = canPatrol and type(entry.path) == "table" and #entry.path >= 2
            local isSel = MapPins.debug and MapPins.selected ~= nil and MapPins.selected == entry
            local killed = isBoss and AzerothCompendium.DungeonTracker ~= nil and AzerothCompendium.DungeonTracker:IsBossKilled(entry[4]) == true
            local animate = hasPath and not killed and ((isSel and MapPins.patrolPreview) or (not isSel and patrolEnabled)) and AzerothCompendium.EvalInstancePatrol ~= nil
            local px, py = pin.x, pin.y
            if animate then
                local ex, ey = AzerothCompendium:EvalInstancePatrol(entry.path, entry.loop, entry.speed, now)
                if ex ~= nil then px, py = ex, ey end
            end
            local scale = (pin.kind == "boss" and bossScale or 1) * artScale
            if scale <= 0 then scale = 1 end
            pin._acScale = scale
            pin:SetScale(scale)
            local ax = w * px / scale
            local ay = -h * py / scale
            pin._acAx = ax
            pin._acAy = ay
            pin:ClearAllPoints()
            pin:SetPoint("CENTER", view.art, "TOPLEFT", ax, ay)
            if animate then tinsert(MapPins.patrolPins, pin) end
            if hasPath and (not killed or isSel) then
                tinsert(MapPins.patrolItems, {
                    ["path"] = entry.path,
                    ["loop"] = entry.loop == true,
                    ["selected"] = isSel,
                    ["selectedPoint"] = isSel and MapPins.patrolPoint or nil,
                    ["drawing"] = isSel and MapPins.patrolMode == true,
                    ["entry"] = entry,
                })
            elseif isSel and type(entry.path) == "table" and #entry.path == 1 then
                tinsert(MapPins.patrolItems, {
                    ["path"] = entry.path,
                    ["loop"] = false,
                    ["selected"] = true,
                    ["selectedPoint"] = MapPins.patrolPoint,
                    ["drawing"] = MapPins.patrolMode == true,
                    ["entry"] = entry,
                })
            end
        end
    end

    if #MapPins.patrolItems > 0 and AzerothCompendium.CreateInstancePatrolLayer ~= nil then
        if MapPins.patrolLayer == nil then MapPins.patrolLayer = AzerothCompendium:CreateInstancePatrolLayer(view.viewport) end
        MapPins.patrolLayer:Update(MapPins.patrolItems, view.art, nil, view.viewport:GetFrameLevel(), MapPins.OnPatrolPointClick)
    elseif MapPins.patrolLayer ~= nil then
        MapPins.patrolLayer:Hide()
    end

    local routeInst = selectedInstance ~= nil and selectedInstance.id or nil
    local routeArt = view.info ~= nil and view.info.id or nil
    local routeDebug = AzerothCompendium.InstanceRouteDebug
    local editingRoute = routeDebug ~= nil and routeDebug:IsEditingInstance(routeInst)
    local allRoutes = routeInst ~= nil and AzerothCompendium.InstanceRoute ~= nil and AzerothCompendium.InstanceRoute:GetRoutes(routeInst) or {}
    MapPins.hasRoutes = #allRoutes > 0 or editingRoute
    local activeRoute = nil
    if editingRoute then
        activeRoute = routeDebug.selectedRoute
    elseif MapPins.hasRoutes and AzerothCompendium:GetSharedOption("INSTANCEPINS_ROUTE") and AzerothCompendium.InstanceRoute ~= nil then
        activeRoute = AzerothCompendium.InstanceRoute:GetActiveRoute(routeInst)
    end
    if activeRoute ~= nil and routeArt ~= nil and AzerothCompendium.CreateInstanceRouteLayer ~= nil then
        if MapPins.routeLayer == nil then MapPins.routeLayer = AzerothCompendium:CreateInstanceRouteLayer(view.viewport) end
        local showFull = editingRoute or AzerothCompendium:GetSharedOption("INSTANCEPINS_ROUTEFULL")
        local isKilled = AzerothCompendium.DungeonTracker ~= nil and function(npcID) return AzerothCompendium.DungeonTracker:IsBossKilled(npcID) == true end or nil
        local state = AzerothCompendium.InstanceRoute:BuildViewState(activeRoute, routeArt, isKilled, showFull, editingRoute)
        MapPins.routeLayer:Update(state, view.art, nil, view.viewport:GetFrameLevel(), editingRoute and routeDebug:GetDotClickHandler() or nil, MapPins.GetNpcName)
    elseif MapPins.routeLayer ~= nil then
        MapPins.routeLayer:Hide()
    end

    if #MapPins.patrolPins > 0 then
        if MapPins.patrolTicker == nil then
            local ticker = CreateFrame("Frame", nil, view)
            ticker.elapsed = 0
            ticker:SetScript("OnUpdate", function(sel, elapsed)
                sel.elapsed = sel.elapsed + elapsed
                if sel.elapsed < 0.05 then return end
                sel.elapsed = 0
                MapPins.StepPatrols(view)
            end)
            MapPins.patrolTicker = ticker
        end
        MapPins.patrolTicker:Show()
    elseif MapPins.patrolTicker ~= nil then
        MapPins.patrolTicker:Hide()
    end
end

MapPins.bossScale = {
    ["base"] = 0.6,
    ["min"] = 0.5,
    ["max"] = 1.5,
    ["step"] = 0.05,
    ["width"] = 100,
}
function MapPins.GetBossScale()
    return tonumber(AzerothCompendium:GetConfig("MAPPINS_BOSSSCALE", 1)) or 1
end

function MapPins.UpdateBossScaleSlider(view, last)
    local def = MapPins.bossScale
    local slider = view.bossScaleSlider
    if slider == nil then
        local template = DoesTemplateExist ~= nil and (DoesTemplateExist("MinimalSliderTemplate") and "MinimalSliderTemplate" or DoesTemplateExist("UISliderTemplate") and "UISliderTemplate") or "OptionsSliderTemplate"
        slider = CreateFrame("Slider", nil, view, template)
        slider:SetSize(def.width, 16)
        slider:SetMinMaxValues(def.min, def.max)
        slider:SetValueStep(def.step)
        if slider.SetObeyStepOnDrag ~= nil then slider:SetObeyStepOnDrag(true) end
        for _, region in ipairs({slider:GetRegions()}) do
            if region.GetObjectType ~= nil and region:GetObjectType() == "FontString" then region:SetText("") end
        end

        slider.label = slider:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        slider.label:SetPoint("BOTTOM", slider, "TOP", 0, 1)
        slider.UpdateLabel = function(value) slider.label:SetText(format(AzerothCompendium:Trans("LID_BOSSPINSCALE"), floor(value * 100 + 0.5))) end
        slider:SetValue(MapPins.GetBossScale())
        slider.UpdateLabel(slider:GetValue())
        slider:SetScript("OnValueChanged", function(_, value)
            value = floor(value / def.step + 0.5) * def.step
            slider.UpdateLabel(value)
            if abs(value - MapPins.GetBossScale()) < 0.001 then return end
            AzerothCompendium:SetConfig("MAPPINS_BOSSSCALE", value)
            MapPins.Layout(view)
        end)

        view.bossScaleSlider = slider
    end

    if abs(slider:GetValue() - MapPins.GetBossScale()) >= 0.001 then slider:SetValue(MapPins.GetBossScale()) end
    slider:ClearAllPoints()
    slider:SetPoint("RIGHT", last, "LEFT", -12, -4)
    slider:SetFrameLevel((view.pinTopLevel or view:GetFrameLevel()) + 1)
    slider:SetShown(view.info ~= nil)
    return slider:IsShown() and slider or last
end

MapPins.types = {{"boss", "MAPPINS_BOSS", "BOSSPINS", {"Interface\\TargetingFrame\\UI-RaidTargetingIcons", false, true}, {0.75, 1, 0.25, 0.5}}, {"item", "MAPPINS_ITEM", "QUESTITEMPINS", {"Interface\\Icons\\INV_Misc_Bag_10"}, {0.08, 0.92, 0.08, 0.92}}, {"quest", "MAPPINS_QUEST", "QUESTPINS", {"Interface\\GossipFrame\\AvailableQuestIcon"}}, {"entrance", "MAPPINS_ENTRANCE", "ENTRANCEPINS"}, {"level", "MAPPINS_LEVEL", "LEVELPINS"},}
function MapPins.IsEnabled(kind)
    if MapPins.debug then return true end
    if kind == "queststart" or kind == "questend" or kind == "objective" then kind = "quest" end
    for _, def in ipairs(MapPins.types) do
        if def[1] == kind then return AzerothCompendium:GetConfig(def[2], AzerothCompendium:GetConfig("MAPPINS", true)) ~= false end
    end
    return true
end

function MapPins.UpdateToggle(view)
    view.pinToggles = view.pinToggles or {}
    local anchor, point, relativePoint, anchorX, anchorY = view, "BOTTOMRIGHT", "TOPRIGHT", 0, 5
    for index, def in ipairs(MapPins.types) do
        local button = view.pinToggles[index]
        if button == nil then
            button = CreateFrame("Button", nil, view)
            button:SetSize(20, 20)
            button:SetHitRectInsets(-3, -3, -3, -3)
            button.bg = button:CreateTexture(nil, "BACKGROUND")
            button.bg:SetAllPoints(button)
            button.bg:SetColorTexture(0.07, 0.07, 0.09, 0.92)
            button.icon = button:CreateTexture(nil, "ARTWORK")
            button.icon:SetPoint("TOPLEFT", button, "TOPLEFT", 1, -1)
            button.icon:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -1, 1)
            button.highlight = button:CreateTexture(nil, "HIGHLIGHT")
            button.highlight:SetAllPoints(button.icon)
            local icon = def[3] == "ENTRANCEPINS" and ResolveIcon(DUNGEON_ICON_CANDIDATES, DUNGEON_ICON_FALLBACK) or def[3] == "LEVELPINS" and ResolveIcon(MapPins.upIcons, MapPins.levelFallback) or def[4]
            ApplyIcon(button.icon, icon)
            ApplyIcon(button.highlight, icon)
            if def[5] then
                button.icon:SetTexCoord(unpack(def[5]))
                button.highlight:SetTexCoord(unpack(def[5]))
            end

            button.highlight:SetBlendMode("ADD")
            button.highlight:SetAlpha(0.35)
            button.ring = AddIconRing(button, button, 20)
            button.ring:SetDesaturated(true)
            if button.CreateMaskTexture and button.icon.AddMaskTexture then
                local mask = button:CreateMaskTexture()
                mask:SetAllPoints(button)
                mask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
                button.bg:AddMaskTexture(mask)
                button.icon:AddMaskTexture(mask)
                button.highlight:AddMaskTexture(mask)
            end

            button:SetScript("OnClick", function(sel)
                local key = "INSTANCEPINS_" .. strupper(def[1])
                AzerothCompendium:SetSharedOption(key, not AzerothCompendium:GetSharedOption(key))
                MapPins.Update(view)
                if GameTooltip:IsOwned(sel) then sel:GetScript("OnEnter")(sel) end
            end)

            button:SetScript("OnEnter", function(sel)
                local on = MapPins.IsEnabled(def[1])
                if on then
                    sel.ring:SetVertexColor(0.42, 0.98, 0.5)
                else
                    sel.ring:SetVertexColor(0.95, 0.38, 0.38)
                end

                GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
                local hidden = AzerothCompendium:GetConfig(def[2], AzerothCompendium:GetConfig("MAPPINS", true)) == false
                GameTooltip:SetText(AzerothCompendium:Trans((hidden and "LID_SHOW" or "LID_HIDE") .. def[3]))
                GameTooltip:Show()
            end)

            button:SetScript("OnLeave", function(sel)
                local on = MapPins.IsEnabled(def[1])
                if on then
                    sel.ring:SetVertexColor(0.26, 0.86, 0.36)
                else
                    sel.ring:SetVertexColor(0.78, 0.26, 0.26)
                end

                AzerothCompendium:HideGameTooltip()
            end)
            view.pinToggles[index] = button
        end

        button:ClearAllPoints()
        button:SetPoint(point, anchor, relativePoint, anchorX - 4 - (index - 1) * 28, anchorY)
        local enabled = MapPins.IsEnabled(def[1])
        if enabled then
            button.ring:SetVertexColor(0.26, 0.86, 0.36)
        else
            button.ring:SetVertexColor(0.78, 0.26, 0.26)
        end

        button.icon:SetDesaturated(not enabled)
        button.icon:SetAlpha(enabled and 1 or 0.45)
        button:SetShown(view.info ~= nil)
        button:SetFrameLevel((view.pinTopLevel or view:GetFrameLevel()) + 1)
    end

    local last = view.pinToggles[#MapPins.types]
    if last and AzerothCompendium.CreateInstancePatrolToggle ~= nil then
        local patrolToggle = view.patrolToggle
        if patrolToggle == nil then
            local function ShowPatrolTooltip(sel)
                local enabled = AzerothCompendium:GetSharedOption("INSTANCEPINS_PATROL")
                GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
                GameTooltip:SetText(AzerothCompendium:Trans(enabled and "LID_PAUSEPATROLBOSSES" or "LID_PLAYPATROLBOSSES"))
                GameTooltip:Show()
            end

            patrolToggle = AzerothCompendium:CreateInstancePatrolToggle(view, {
                ["size"] = 20,
                ["onEnter"] = ShowPatrolTooltip,
                ["onLeave"] = function() AzerothCompendium:HideGameTooltip() end,
                ["onClick"] = function(sel)
                    AzerothCompendium:SetSharedOption("INSTANCEPINS_PATROL", not AzerothCompendium:GetSharedOption("INSTANCEPINS_PATROL"))
                    if GameTooltip:IsOwned(sel) then ShowPatrolTooltip(sel) end
                end,
            })
            view.patrolToggle = patrolToggle
        end

        local showPatrol = view.info ~= nil and #MapPins.patrolItems > 0
        patrolToggle:ClearAllPoints()
        patrolToggle:SetPoint("RIGHT", last, "LEFT", -8, 0)
        patrolToggle:SetFrameLevel((view.pinTopLevel or view:GetFrameLevel()) + 1)
        patrolToggle:SetPlaying(AzerothCompendium:GetSharedOption("INSTANCEPINS_PATROL"))
        patrolToggle:SetShown(showPatrol)
        if showPatrol then last = patrolToggle end
    end
    if last and AzerothCompendium.CreateInstanceRouteToggle ~= nil then
        local routeToggle = view.routeToggle
        if routeToggle == nil then
            local function ShowRouteTooltip(sel)
                local enabled = AzerothCompendium:GetSharedOption("INSTANCEPINS_ROUTE")
                GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
                GameTooltip:SetText(AzerothCompendium:Trans(enabled and "LID_HIDEINSTANCEROUTE" or "LID_SHOWINSTANCEROUTE"))
                GameTooltip:AddLine(AzerothCompendium:Trans("LID_RIGHTCLICK") .. ": " .. AzerothCompendium:Trans("LID_SELECTINSTANCEROUTE"), 0.75, 0.75, 0.75)
                GameTooltip:Show()
            end

            routeToggle = AzerothCompendium:CreateInstanceRouteToggle(view, {
                ["size"] = 20,
                ["onEnter"] = ShowRouteTooltip,
                ["onLeave"] = function() AzerothCompendium:HideGameTooltip() end,
                ["onClick"] = function(sel)
                    AzerothCompendium:SetSharedOption("INSTANCEPINS_ROUTE", not AzerothCompendium:GetSharedOption("INSTANCEPINS_ROUTE"))
                    if GameTooltip:IsOwned(sel) then ShowRouteTooltip(sel) end
                end,
                ["onRightClick"] = function(sel)
                    local instID = selectedInstance ~= nil and selectedInstance.id or nil
                    if instID == nil or AzerothCompendium.InstanceRoute == nil then return end
                    local routes = AzerothCompendium.InstanceRoute:GetRoutes(instID)
                    local active = AzerothCompendium.InstanceRoute:GetActiveRoute(instID)
                    local entries = {}
                    for _, r in ipairs(routes) do
                        tinsert(entries, {
                            text = AzerothCompendium.InstanceRoute:GetDisplayName(r, instID),
                            checked = function() return active ~= nil and active.key == r.key end,
                            func = function()
                                AzerothCompendium.InstanceRoute:SetSelectedKey(instID, r.key)
                                AzerothCompendium:RefreshMapPins()
                            end,
                        })
                    end
                    tinsert(entries, {
                        text = AzerothCompendium:Trans("LID_ROUTENEXTBOSS"),
                        checked = function() return not AzerothCompendium:GetSharedOption("INSTANCEPINS_ROUTEFULL") end,
                        func = function() AzerothCompendium:SetSharedOption("INSTANCEPINS_ROUTEFULL", false) end,
                    })
                    tinsert(entries, {
                        text = AzerothCompendium:Trans("LID_ROUTESHOWFULL"),
                        checked = function() return AzerothCompendium:GetSharedOption("INSTANCEPINS_ROUTEFULL") end,
                        func = function() AzerothCompendium:SetSharedOption("INSTANCEPINS_ROUTEFULL", true) end,
                    })
                    AzerothCompendium:ShowContextMenu(sel, entries)
                end,
            })
            view.routeToggle = routeToggle
        end

        local showRoute = view.info ~= nil and MapPins.hasRoutes == true
        routeToggle:ClearAllPoints()
        routeToggle:SetPoint("RIGHT", last, "LEFT", -8, 0)
        routeToggle:SetFrameLevel((view.pinTopLevel or view:GetFrameLevel()) + 1)
        routeToggle:SetRingState(AzerothCompendium:GetSharedOption("INSTANCEPINS_ROUTE") and "on" or "off")
        routeToggle:SetShown(showRoute)
        if showRoute then last = routeToggle end
    end
    if last and view.spoilerToggle == nil then
        view.spoilerToggle = CreateFrame("CheckButton", nil, view, "UICheckButtonTemplate")
        view.spoilerToggle:SetSize(24, 24)
        view.spoilerToggle.label = view.spoilerToggle:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
        view.spoilerToggle.label:SetPoint("RIGHT", view.spoilerToggle, "LEFT", 0, 0)
        view.spoilerToggle:SetScript("OnClick", function(sel)
            ACOTABPC = ACOTABPC or {}
            ACOTABPC.SPOILERFREE = sel:GetChecked() == true
            AzerothCompendium:RefreshCompendium()
        end)
        view.spoilerToggle:SetScript("OnEnter", function(sel)
            GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
            GameTooltip:SetText(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_SPOILERFREE")))
            GameTooltip:AddLine(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_SPOILERFREEHINT")), 1, 1, 1, true)
            GameTooltip:Show()
        end)
        view.spoilerToggle:SetScript("OnLeave", function() GameTooltip:Hide() end)
        AzerothCompendium:MakeIconToggle(view.spoilerToggle, "Interface\\Icons\\Ability_Stealth")
    end
    local spoilerToggle = view.spoilerToggle
    if spoilerToggle then
        spoilerToggle:ClearAllPoints()
        spoilerToggle:SetPoint("RIGHT", last, "LEFT", -6, 0)
        spoilerToggle.label:SetText(AzerothCompendium:Trans("LID_SPOILERFREE"))
        spoilerToggle.label:SetFontObject(AzerothCompendium:IsSpoilerFree() and GameFontNormalSmall or GameFontDisableSmall)
        spoilerToggle:SetChecked(AzerothCompendium:IsSpoilerFree())
        spoilerToggle:SetFrameLevel((view.pinTopLevel or view:GetFrameLevel()) + 1)
        spoilerToggle:Hide()
        if spoilerToggle:IsShown() then last = spoilerToggle.label end
    end
    if last then last = MapPins.UpdateBossScaleSlider(view, last) end
    if last and compendium.detailCount and view:IsShown() then
        compendium.detailCount:ClearAllPoints()
        compendium.detailCount:SetPoint("RIGHT", last, "LEFT", -8, 0)
        local left = compendium.difficultyControl and compendium.difficultyControl:IsShown() and compendium.difficultyControl:GetRight() or compendium.repTab and compendium.repTab:IsShown() and compendium.repTab:GetRight() or compendium.middleTabs.quests:GetRight()
        local right = last:GetLeft()
        if left and right then
            compendium.detailCount:SetWidth(max(1, right - left - 16))
            compendium.detailCount:SetHeight(30)
            compendium.detailCount:SetWordWrap(true)
            compendium.detailCount:SetJustifyV("MIDDLE")
            compendium.detailCount:SetJustifyH("RIGHT")
        end
    end
end

function MapPins.Update(view)
    MapPins.Init()
    local info = view.info
    local data = info and AzerothCompendium.INSTANCEMAPPINS and AzerothCompendium.INSTANCEMAPPINS[info.id] or nil
    local maps = GetInstanceMaps()
    local count = 0
    local spoilerHidden = 0
    local routeEditing = AzerothCompendium.InstanceRouteDebug ~= nil and AzerothCompendium.InstanceRouteDebug:IsEditing()
    local showAllPins = MapPins.debug or routeEditing
    for _, entry in ipairs(data or {}) do
        local kind = entry[1]
        local boss = nil
        local level = nil
        if kind == "boss" then
            boss = MapPins.FindBoss(entry[4])
            if boss ~= nil and not showAllPins and not AzerothCompendium:IsBossForPlayer(boss) then
                boss = nil
            elseif boss ~= nil and not showAllPins and AzerothCompendium:IsBossSpoilerHidden(boss) then
                boss = nil
                spoilerHidden = spoilerHidden + 1
            end
        elseif kind == "level" then
            level = MapPins.FindLevel(maps, entry[4])
        end

        local extra = (kind == "marker" or kind == "objective") and MapPins.IsMarkerPinVisible(entry) or (kind == "queststart" or kind == "questend" or kind == "npc") and MapPins.IsQuestPinVisible(entry)
        local itemVisible = kind == "item" and type(entry[4]) == "number" and MapPins.IsItemPinVisible(entry)
        local toggleKind = (kind == "npc" or kind == "objective" or kind == "marker" and entry.quest ~= nil) and "quest" or kind
        if (routeEditing or MapPins.IsEnabled(toggleKind)) and not MapPins.IsHidden(entry) and (kind == "entrance" or extra or itemVisible or boss ~= nil or level ~= nil) then
            count = count + 1
            local pin = MapPins.pool[count]
            if pin == nil then
                pin = MapPins.Create(view)
                MapPins.pool[count] = pin
            end

            pin.kind = kind
            pin.x = entry[2]
            pin.y = entry[3]
            pin.boss = boss
            pin.level = level
            pin.up = entry[5] == true
            pin.entry = entry
            local itemDone = not MapPins.debug and kind == "item" and AzerothCompendium.IsInstanceItemQuestCompleted ~= nil and AzerothCompendium:IsInstanceItemQuestCompleted(entry[4])
            pin:SetAlpha(entry.deleted and 0.25 or MapPins.debug and MapPins.selected ~= nil and MapPins.selected ~= entry and 0.5 or itemDone and 0.5 or 1)
            MapPins.Style(pin)
            pin:Show()
        end
    end

    local baseLevel = view.viewport:GetFrameLevel()
    local order = 0
    for tier = 1, 4 do
        for i = 1, count do
            local pin = MapPins.pool[i]
            if (MapPins.tier[pin.kind] or 1) == tier then
                order = order + 1
                local pinFrameLevel = baseLevel + 2 + order * 3
                pin:SetFrameLevel(pinFrameLevel)
                pin.levelBadge:SetFrameLevel(pinFrameLevel + 2)
                pin.realBadge:SetFrameLevel(pinFrameLevel + 2)
            end
        end
    end

    for i = count + 1, #MapPins.pool do
        MapPins.pool[i]:Hide()
    end

    if view.spoilerNotice == nil then
        view.spoilerNotice = CreateFrame("Frame", nil, view)
        view.spoilerNotice.acoKeepLight = true
        view.spoilerNotice:SetHeight(24)
        view.spoilerNotice:SetPoint("BOTTOMLEFT", view, "BOTTOMLEFT", 8, 8)
        view.spoilerNotice:SetPoint("BOTTOMRIGHT", view, "BOTTOMRIGHT", -8, 8)
        view.spoilerNotice.background = view.spoilerNotice:CreateTexture(nil, "BACKGROUND")
        view.spoilerNotice.background:SetAllPoints(view.spoilerNotice)
        view.spoilerNotice.background:SetColorTexture(0, 0, 0, 0.7)
        view.spoilerNotice.text = view.spoilerNotice:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        view.spoilerNotice.text:SetPoint("LEFT", view.spoilerNotice, "LEFT", 8, 0)
        view.spoilerNotice.text:SetPoint("RIGHT", view.spoilerNotice, "RIGHT", -8, 0)
        view.spoilerNotice.text:SetWordWrap(false)
    end
    view.pinTopLevel = baseLevel + 6 + count * 3
    view.spoilerNotice:SetFrameLevel(view.pinTopLevel + 4)
    view.spoilerNotice.text:SetText(AzerothCompendium:Trans("LID_SPOILERFREEMAP", nil, spoilerHidden))
    view.spoilerNotice:SetShown(spoilerHidden > 0 and view.info ~= nil)
    if compendium.mapLevel and compendium.mapLevel:IsShown() then compendium.mapLevel:SetFrameLevel(view.pinTopLevel + 5) end
    MapPins.Layout(view)
    MapPins.UpdateToggle(view)
    MapPins.DebugRefresh()
end

function AzerothCompendium:RefreshMapPins()
    if compendium ~= nil and compendium.mapView ~= nil and compendium.mapView:IsShown() then MapPins.Update(compendium.mapView) end
    if AzerothCompendiumAPI ~= nil and AzerothCompendiumAPI.RefreshInstanceMap ~= nil then AzerothCompendiumAPI.RefreshInstanceMap() end
end

function MapPins.OnEnter(pin)
    GameTooltip:SetOwner(pin, "ANCHOR_RIGHT")
    if MapPins.extraKinds[pin.kind] then
        MapPins.ShowExtraTooltip(pin)
    elseif pin.kind == "boss" then
        pin.ring:SetVertexColor(1, 1, 1, 1)
        GameTooltip:SetText(AzerothCompendium:GetBossName(pin.boss))
        local pinLevel = AzerothCompendium:FormatBossLevel(AzerothCompendium:GetBossLevel(pin.boss))
        if pinLevel ~= nil then GameTooltip:AddLine(pinLevel, 1, 1, 1) end
        AzerothCompendium:AddBossDailyRealTooltipLine(GameTooltip, AzerothCompendium:GetBossDailyRealStatus(pin.boss, selectedInstance))
        if pin.entry ~= nil and pin.entry.hint ~= nil and pin.entry.hint ~= "" then GameTooltip:AddLine(pin.entry.hint, 0.6, 0.9, 1, true) end
        GameTooltip:AddLine(AzerothCompendium:Trans("LID_MAPPINBOSSHINT"), 0.6, 0.6, 0.6)
    elseif pin.kind == "item" then
        GameTooltip:SetItemByID(pin.entry[4])
        if pin.entry.hint ~= nil and pin.entry.hint ~= "" then GameTooltip:AddLine(pin.entry.hint, 0.6, 0.9, 1, true) end
    elseif pin.kind == "level" then
        local levelLabel = GetMapLevelLabel(GetInstanceMaps() or {}, pin.level) or ""
        local pairLabel = pin.entry ~= nil and AzerothCompendium.GetInstanceLevelPairLabel ~= nil and AzerothCompendium:GetInstanceLevelPairLabel(pin.entry[2], pin.entry[3], pin.entry.pair) or nil
        GameTooltip:SetText(pairLabel ~= nil and pairLabel .. ": " .. levelLabel or levelLabel)
        GameTooltip:AddLine(AzerothCompendium:Trans("LID_MAPPINLEVELHINT"), 0.6, 0.6, 0.6)
    else
        GameTooltip:SetText(AzerothCompendium:Trans("LID_ENTRANCE"))
        if AzerothCompendium:GetInstanceEntrance(selectedInstance) then GameTooltip:AddLine(AzerothCompendium:Trans("LID_WORLDMAPWAYPOINTHINT"), 0.6, 0.6, 0.6) end
    end

    GameTooltip:Show()
end

function MapPins.OnLeave(pin)
    if pin.kind == "boss" then pin.ring:SetVertexColor(1, 1, 1, 1) end
    AzerothCompendium:HideGameTooltip()
end

local function LayoutMapArt()
    local view = compendium.mapView
    local info = view.info
    if info == nil then return end
    local w = view.viewport:GetWidth()
    local h = view.viewport:GetHeight()
    if w == nil or h == nil or w <= 0 or h <= 0 then return end
    local ratio = info.height / info.width
    local width = w
    local height = w * ratio
    if height > h then
        height = h
        width = h / ratio
    end

    view.baseWidth = width
    view.baseHeight = height
    width = width * (view.zoom or 1)
    height = height * (view.zoom or 1)
    local maxX = math.max(0, (width - w) / 2)
    local maxY = math.max(0, (height - h) / 2)
    view.offsetX = math.max(-maxX, math.min(maxX, view.offsetX or 0))
    view.offsetY = math.max(-maxY, math.min(maxY, view.offsetY or 0))
    local alignX = width < w and (width - w) / 2 or 0
    view.art:ClearAllPoints()
    view.art:SetPoint("CENTER", view.viewport, "CENTER", view.offsetX + alignX, view.offsetY)
    view.art:SetSize(width, height)
    AzerothCompendium:LayoutInstanceMapArt(view.art, width)
    MapPins.Layout(view)
    MapPins.UpdateToggle(view)
    if AzerothCompendium.UpdateCompendiumPosArrow ~= nil then AzerothCompendium:UpdateCompendiumPosArrow() end
    if compendium.mapLevel and compendium.mapLevel:IsShown() and compendium.mapLevel.Layout then compendium.mapLevel:Layout() end
end

function MapPins.Zoom(view, delta)
    if view.info == nil then return end
    local old = view.zoom or 1
    local zoom = math.max(1, math.min(4, old + delta * 0.25))
    if zoom == old then return end
    local x, y = GetCursorPosition()
    local scale = view:GetEffectiveScale()
    local cx, cy = view.viewport:GetCenter()
    x, y = x / scale - cx, y / scale - cy
    local factor = zoom / old
    view.offsetX = x - (x - (view.offsetX or 0)) * factor
    view.offsetY = y - (y - (view.offsetY or 0)) * factor
    view.zoom = zoom
    LayoutMapArt()
end

local function UpdateMapView()
    local view = compendium.mapView
    local control = compendium.mapLevel
    local maps = GetInstanceMaps()
    view:Show()
    local defaultLevel = AzerothCompendium.GetDefaultInstanceFloorIndex ~= nil and AzerothCompendium:GetDefaultInstanceFloorIndex(maps) or 1
    if selectedInstance ~= mapInstance then
        mapInstance = selectedInstance
        mapLevel = defaultLevel
        if AzerothCompendium.ResetInstanceAutoFloor ~= nil then AzerothCompendium:ResetInstanceAutoFloor(view.autoFloor) end
    end

    if maps == nil or #maps == 0 then
        view.info = nil
        AzerothCompendium:HideInstanceMapArt(view.art)
        view.empty:Show()
        control:Hide()
        MapPins.Update(view)
        return
    end

    if mapLevel > #maps then mapLevel = defaultLevel end
    local info = maps[mapLevel]
    if view.info ~= info then
        view.zoom = 1
        view.offsetX, view.offsetY = 0, 0
        view.dragX, view.dragY = nil, nil
    end

    view.info = info
    AzerothCompendium:ApplyInstanceMapArt(view.viewport, view.art, info)
    view.empty:Hide()
    compendium.detailCount:SetText(info.source and format(AzerothCompendium:Trans("LID_MAPSOURCE"), info.source) or "")
    LayoutMapArt()
    MapPins.Update(view)
    if #maps > 1 then
        compendium.detailTitle:SetText("")
        control:Refresh(maps, mapLevel)
        control:Show()
    else
        control:Hide()
    end
end

local function SelectMapLevel(index, isAuto)
    if not isAuto and compendium ~= nil and compendium.mapView ~= nil and AzerothCompendium.MarkInstanceFloorManual ~= nil then
        compendium.mapView.autoFloor = compendium.mapView.autoFloor or {}
        AzerothCompendium:MarkInstanceFloorManual(compendium.mapView.autoFloor)
    end

    mapLevel = index
    UpdateMapView()
    SaveNavigationState()
end

local function RefreshDetail(keepLootScroll)
    if compendium == nil then return end
    compendium.detailCount:ClearAllPoints()
    compendium.detailCount:SetPoint("BOTTOMRIGHT", compendium.loot, "TOPRIGHT", 0, 6)
    compendium.detailCount:SetWidth(0)
    compendium.detailCount:SetHeight(0)
    compendium.detailCount:SetWordWrap(false)
    if middleKind == "map" and (listKind == "dungeon" or listKind == "raid") then
        compendium.loot:Hide()
        if compendium.spells then compendium.spells:Hide() end
        if compendium.detailQuestTree then compendium.detailQuestTree:Hide() end
        if compendium.model then compendium.model:Hide() end
        for _, button in pairs(compendium.detailTabs) do
            button:Hide()
        end

        compendium.classFilter:Hide()
        compendium.classFilterLabel:Hide()
        compendium.lootQuality:Hide()
        compendium.professionFilter:Hide()
        compendium.lowChanceFilter:Hide()
        compendium.transmogFilter:Hide()
        compendium.empty:Hide()
        compendium.detailTitle:SetText("")
        compendium.detailCount:SetText("")
        UpdateMapView()
        return
    end

    if middleKind == "quests" and (listKind == "dungeon" or listKind == "raid") then
        compendium.loot:Hide()
        if compendium.spells then compendium.spells:Hide() end
        if compendium.detailQuestTree then compendium.detailQuestTree:Hide() end
        if compendium.model then compendium.model:Hide() end
        for _, button in pairs(compendium.detailTabs) do
            button:Hide()
        end

        compendium.classFilter:Hide()
        compendium.classFilterLabel:Hide()
        compendium.lootQuality:Hide()
        compendium.professionFilter:Hide()
        compendium.lowChanceFilter:Hide()
        compendium.transmogFilter:Hide()
        compendium.empty:Hide()
        compendium.detailTitle:SetText("")
        compendium.detailCount:ClearAllPoints()
        compendium.detailCount:SetPoint("RIGHT", compendium.factionToggle:GetLeftmostFilter(), "LEFT", -12, 0)
        local questGraph = compendium.questTree and compendium.questTree.graph or {}
        local countText = AzerothCompendium:Trans("LID_QUESTCOUNT", nil, CountInstanceQuests(questGraph))
        local masked = AzerothCompendium:CountMaskedQuests(questGraph)
        if masked > 0 then countText = countText .. " · " .. AzerothCompendium:Trans("LID_QUESTSPOILERCOUNT", nil, masked) end
        compendium.detailCount:SetText(countText)
        compendium.detailCount:Show()
        return
    end

    if compendium.questTree then compendium.questTree:Hide() end
    compendium.detailTitle:Show()
    compendium.detailCount:Show()
    local count = 0
    local showCount = false
    local empty = false
    local lootOnly = selectedInstance ~= nil and (selectedInstance.vendor == true or selectedBoss ~= nil and (selectedBoss.trash == true or selectedBoss.all == true))
    local hasSetQuests = listKind == "sets" and selectedInstance ~= nil and AzerothCompendium:HasSetQuests(selectedInstance, selectedBoss)
    if lootOnly and detailKind ~= "loot" and not (detailKind == "quests" and hasSetQuests) then detailKind = "loot" end
    if not hasSetQuests and detailKind == "quests" then detailKind = "loot" end
    for kind, button in pairs(compendium.detailTabs) do
        if kind == "quests" then
            button:SetShown(hasSetQuests)
        elseif kind ~= "loot" and lootOnly then
            button:Hide()
        else
            button:Show()
        end
    end

    if compendium.detailQuestTree then compendium.detailQuestTree:Hide() end
    if detailKind == "quests" and hasSetQuests then
        compendium.loot:Hide()
        if compendium.spells then compendium.spells:Hide() end
        if compendium.model then compendium.model:Hide() end
        compendium.classFilter:Hide()
        compendium.classFilterLabel:Hide()
        compendium.lootQuality:Hide()
        compendium.professionFilter:Hide()
        compendium.lowChanceFilter:Hide()
        compendium.transmogFilter:Hide()
        compendium.empty:Hide()
        compendium.detailTitle:SetText("")
        local hideCompleted = type(ACOTABPC) == "table" and ACOTABPC.HIDECOMPLETEDQUESTS == true
        local graph = AzerothCompendium:GetSetQuestGraph(selectedInstance, selectedBoss, searchText ~= "" and QuestNodeMatches or nil, hideCompleted, AzerothCompendium:IsHideIgnoredQuests())
        local detailQuestTree = AzerothCompendium:EnsureDetailQuestTree()
        detailQuestTree.instance = selectedInstance
        detailQuestTree:SetGraph(graph)
        detailQuestTree:Show()
        compendium.factionToggle:ClearAllPoints()
        compendium.factionToggle:SetPoint("BOTTOMRIGHT", detailQuestTree, "TOPRIGHT", -2, 4)
        compendium.factionToggle:Show()
        compendium.factionToggle.completedFilter:Show()
        compendium.factionToggle.ignoredFilter:Show()
        compendium.factionToggle.classHeader:Hide()
        compendium.factionToggle.professionHeader:Hide()
        compendium.factionToggle:LayoutButtons(true)
        compendium.factionToggle:UpdateLockedFilter()
        compendium.detailCount:ClearAllPoints()
        compendium.detailCount:SetPoint("RIGHT", compendium.factionToggle:GetLeftmostFilter(), "LEFT", -12, 0)
        compendium.detailCount:SetText(AzerothCompendium:Trans("LID_QUESTCOUNT", nil, CountInstanceQuests(graph)))
        compendium.detailCount:Show()
        UpdateTabs(compendium.detailTabs, detailKind)
        SaveNavigationState()
        return
    end

    if detailKind == "loot" then
        local lootList, hidden, pending, itemCount = GetLootList()
        compendium.loot.sharedPending = pending
        local lootFilters = {}
        if AzerothCompendium:IsClassFilterOn() then tinsert(lootFilters, AzerothCompendium:Trans("LID_CLASSFILTER")) end
        if AzerothCompendium:IsSpoilerFree() then tinsert(lootFilters, AzerothCompendium:Trans("LID_SPOILERFREE")) end
        local qualityNames = {}
        if (listKind == "dungeon" or listKind == "raid") and selectedInstance ~= nil and not selectedInstance.vendor and selectedBoss ~= nil then
            for quality = 1, 4 do
                if not AzerothCompendium:IsLootQualityShown(quality, selectedBoss) then
                    local r, g, b = AzerothCompendium.DungeonTracker:GetQualityColor(quality)
                    tinsert(qualityNames, format("|cff%02x%02x%02x%s|r", r * 255, g * 255, b * 255, AzerothCompendium.DungeonTracker:GetQualityName(quality)))
                end
            end
        end

        if #qualityNames > 0 then tinsert(lootFilters, AzerothCompendium:Trans("LID_QUALITYHIDDEN", nil, table.concat(qualityNames, ", "))) end
        if (compendium.loot.professionHidden or 0) > 0 then tinsert(lootFilters, AzerothCompendium:Trans("LID_ONLYMYPROFESSIONS")) end
        if (compendium.loot.lowChanceHidden or 0) > 0 then tinsert(lootFilters, AzerothCompendium:Trans("LID_HIDELOWCHANCE")) end
        if AzerothCompendium:IsHideCollectedTransmog() then tinsert(lootFilters, AzerothCompendium:Trans("LID_HIDECOLLECTEDTRANSMOG")) end
        if #lootFilters > 0 then
            compendium.loot:SetBanner(AzerothCompendium:Trans("LID_FILTEREDRESULT") .. ": " .. table.concat(lootFilters, ", "), AzerothCompendium:Trans("LID_HIDDENCOUNT", nil, hidden), function()
                ACOTABPC = ACOTABPC or {}
                ACOTABPC.SPOILERFREE = false
                for quality = 1, 4 do
                    AzerothCompendium:SetLootQualityShown(quality, true, selectedBoss)
                end

                AzerothCompendium:SetScopedProfessionFilter(false)
                AzerothCompendium:SetHideLowChance(false, selectedBoss)
                AzerothCompendium:SetHideCollectedTransmog(false)

                AzerothCompendium:SetScopedClassFilter(false)
            end)
        else
            local bossUnlock = (listKind == "dungeon" or listKind == "raid") and AzerothCompendium:GetBossUnlock(selectedInstance, selectedBoss) or nil
            if bossUnlock ~= nil then
                local text, info, options = AzerothCompendium:BuildBossUnlockBanner(bossUnlock, selectedBoss, false)
                compendium.loot:SetBanner(text, info, nil, options)
            else
                compendium.loot:SetBanner(nil)
            end
        end

        compendium.loot:SetData(lootList, keepLootScroll)
        compendium.loot:Show()
        if compendium.spells then compendium.spells:Hide() end
        if compendium.model then compendium.model:Hide() end
        count = itemCount or #compendium.loot.data
        showCount = true
        compendium.detailCount:SetText("")
        compendium.classFilter:Show()
        compendium.classFilterLabel:Show()
        if listKind == "sets" and not compendium.overviewActive then
            compendium.factionToggle:ClearAllPoints()
            compendium.factionToggle:SetPoint("RIGHT", compendium.classFilterLabel, "LEFT", -12, 0)
            compendium.factionToggle:Show()
            compendium.factionToggle.completedFilter:Hide()
            compendium.factionToggle.ignoredFilter:Hide()
            compendium.factionToggle.classHeader:Hide()
            compendium.factionToggle.professionHeader:Hide()
            compendium.factionToggle:LayoutButtons(false)
            compendium.factionToggle:UpdateLockedFilter()
        end
        empty = count == 0
    elseif detailKind == "spells" then
        local spells = AzerothCompendium:EnsureSpells()
        count = spells:SetBoss(selectedBoss)
        spells:Show()
        compendium.loot:Hide()
        if compendium.model then compendium.model:Hide() end
        showCount = true
        compendium.detailCount:SetText("")
        compendium.classFilter:Hide()
        compendium.classFilterLabel:Hide()
        compendium.lootQuality:Hide()
        compendium.professionFilter:Hide()
        compendium.lowChanceFilter:Hide()
        compendium.transmogFilter:Hide()
        empty = count == 0
    else
        compendium.loot:Hide()
        if compendium.spells then compendium.spells:Hide() end
        compendium.detailCount:SetText("")
        compendium.classFilter:Hide()
        compendium.classFilterLabel:Hide()
        compendium.lootQuality:Hide()
        compendium.professionFilter:Hide()
        compendium.lowChanceFilter:Hide()
        compendium.transmogFilter:Hide()
        empty = not UpdateModel()
    end

    local title = selectedBoss ~= nil and AzerothCompendium:GetBossName(selectedBoss) or ""
    if showCount then title = strtrim(title .. " (" .. AzerothCompendium:Trans(detailKind == "spells" and "LID_ABILITYCOUNT" or "LID_ITEMCOUNT", nil, count) .. ")") end
    compendium.detailTitle:SetText(title)
    local qualityShown = compendium.classFilter:IsShown() and detailKind == "loot" and (listKind == "dungeon" or listKind == "raid") and selectedInstance ~= nil and not selectedInstance.vendor and selectedBoss ~= nil
    compendium.lootQuality:SetShown(qualityShown)
    if qualityShown then AzerothCompendium.DungeonTracker:UpdateQualityButtons(compendium.lootQualityButtons) end
    local professionShown = compendium.classFilter:IsShown() and detailKind == "loot" and (listKind == "dungeon" or listKind == "raid") and selectedInstance ~= nil and not selectedInstance.vendor and selectedBoss ~= nil
    local professionFilter = compendium.professionFilter
    professionFilter:ClearAllPoints()
    professionFilter:SetPoint("RIGHT", compendium.classFilter, "LEFT", -6, 0)
    compendium.lootQuality:ClearAllPoints()
    local lowChanceShown = professionShown
    local lowChanceFilter = compendium.lowChanceFilter
    lowChanceFilter:ClearAllPoints()
    lowChanceFilter:SetPoint("RIGHT", professionShown and professionFilter or compendium.classFilter, "LEFT", -6, 0)
    lowChanceFilter:SetChecked(AzerothCompendium:IsHideLowChance(selectedBoss))
    lowChanceFilter:SetShown(lowChanceShown)
    local transmogShown = compendium.classFilter:IsShown() and detailKind == "loot" and selectedBoss ~= nil and AzerothCompendium:HasTransmogCollectionAPI()
    local transmogFilter = compendium.transmogFilter
    transmogFilter:ClearAllPoints()
    transmogFilter:SetPoint("RIGHT", lowChanceShown and lowChanceFilter or professionShown and professionFilter or compendium.classFilter, "LEFT", -6, 0)
    transmogFilter:SetChecked(AzerothCompendium:IsHideCollectedTransmog())
    transmogFilter:SetShown(transmogShown)
    compendium.lootQuality:SetPoint("RIGHT", transmogShown and transmogFilter or lowChanceShown and lowChanceFilter or professionShown and professionFilter or compendium.classFilter, "LEFT", -8, 0)
    professionFilter:SetChecked(AzerothCompendium:IsOnlyMyProfessions())
    professionFilter:SetShown(professionShown)
    if compendium.classFilter:IsShown() then
        local y = AzerothCompendium.Theme:IsModern() and 18 or 20
        compendium.classFilter:ClearAllPoints()
        compendium.classFilter:SetPoint("RIGHT", compendium.loot, "TOPRIGHT", 2, y)
        local spoiler = compendium.spoilerLootFilter
        spoiler:Hide()
        spoiler:SetChecked(AzerothCompendium:IsSpoilerFree())
        spoiler.label:SetFontObject(AzerothCompendium:IsSpoilerFree() and GameFontNormalSmall or GameFontDisableSmall)
        local sided = listKind == "pvp" or listKind == "sets"
        if sided and not compendium.overviewActive then
            compendium.factionToggle:ClearAllPoints()
            compendium.factionToggle:SetPoint("RIGHT", transmogShown and transmogFilter or compendium.classFilterLabel, "LEFT", -12, 0)
        end
        compendium.detailTitle:ClearAllPoints()
        compendium.detailTitle:SetPoint("RIGHT", sided and compendium.factionToggle.factionSeparator or qualityShown and compendium.lootQuality or transmogShown and transmogFilter or lowChanceShown and lowChanceFilter or professionShown and professionFilter or compendium.classFilterLabel, "LEFT", -12, 0)
        compendium.detailTitle:SetJustifyH("RIGHT")
    elseif AzerothCompendium.LayoutEntries[compendium.detailTitle] then
        AzerothCompendium.LayoutEntries[compendium.detailTitle](AzerothCompendium.Theme:IsModern())
        compendium.detailTitle:SetJustifyH("RIGHT")
    end
    if empty then
        if detailKind == "model" then
            compendium.empty:SetText(AzerothCompendium:Trans("LID_NOMODEL"))
        elseif selectedInstance ~= nil and selectedInstance.forever then
            compendium.empty:SetText(AzerothCompendium:Trans("LID_NODATAYET"))
        else
            compendium.empty:SetText(AzerothCompendium:Trans("LID_NOENTRIES"))
        end

        compendium.empty:Show()
    else
        compendium.empty:Hide()
    end

    UpdateTabs(compendium.detailTabs, detailKind)
    SaveNavigationState()
end

local function RefreshBosses()
    if compendium == nil then return end
    if not compendium.overviewActive then compendium.editDungeonVisibility = nil end
    if (listKind == "dungeon" or listKind == "raid") and not compendium.overviewActive and middleKind == "quests" then
        AzerothCompendium:EnsureQuestTree()
    end
    compendium.foreverNotice.active = listKind == "dungeon" and not compendium.overviewActive and selectedInstance ~= nil and selectedInstance.forever == true and AzerothCompendium:GetFlavor() == FLAVOR_FOREVER
    compendium.foreverNotice:UpdatePlacement()
    local lootToggle = (listKind == "pvp" or listKind == "sets") and not compendium.overviewActive
    compendium.factionToggle:ClearAllPoints()
    if lootToggle then
        compendium.factionToggle:SetPoint("RIGHT", AzerothCompendium:HasTransmogCollectionAPI() and compendium.transmogFilter or compendium.classFilterLabel, "LEFT", -12, 0)
    else
        compendium.factionToggle:SetPoint("BOTTOMRIGHT", compendium.overviewActive and compendium.overview or compendium.questTree or compendium.loot, "TOPRIGHT", -2, 4)
    end
    compendium.factionToggle:SetShown((listKind == "dungeon" or listKind == "raid") and (compendium.overviewActive or middleKind == "quests") or listKind == "faction" and compendium.overviewActive or listKind == "pvp" or listKind == "sets")
    compendium.factionToggle.completedFilter:SetShown(not compendium.overviewActive and not lootToggle)
    compendium.factionToggle.ignoredFilter:SetShown(not compendium.overviewActive and not lootToggle)
    compendium.factionToggle.spoilerFilter:Hide()
    compendium.factionToggle.spoilerFilter:SetChecked(AzerothCompendium:IsSpoilerFree())
    compendium.factionToggle.spoilerFilter.label:SetFontObject(AzerothCompendium:IsSpoilerFree() and GameFontNormalSmall or GameFontHighlightSmall)
    compendium.factionToggle.classHeader:SetShown(not compendium.overviewActive and not lootToggle)
    compendium.factionToggle.professionHeader:SetShown(not compendium.overviewActive and not lootToggle)
    compendium.factionToggle:LayoutButtons(not compendium.overviewActive and not lootToggle)
    compendium.factionToggle:UpdateLockedFilter()
    AzerothCompendium:SyncCompendiumClassFilter()
    AzerothCompendium:SyncCompendiumProfessionFilter()
    if compendium.filterDropdown and compendium.filterDropdown.Refresh then compendium.filterDropdown:Refresh() end
    for side, button in ipairs(compendium.factionToggle.buttons) do
        local enabled = AzerothCompendium:IsQuestSideVisible(side)
        button.ring:Show()
        button.ring:SetDesaturated(not enabled)
        button.ring:SetAlpha(enabled and 1 or 0.45)
        button.icon:SetDesaturated(not enabled)
        button.icon:SetAlpha(enabled and 1 or 0.45)
    end
    if compendium.overviewActive and AzerothCompendium:IsGroupedKind(listKind) then
        for _, key in ipairs({"bosses", "bossTitle", "questTree", "detailQuestTree", "mapView", "mapLevel", "loot", "spells", "model", "detailCount", "detailTitle", "classFilter", "classFilterLabel", "lootQuality", "professionFilter", "lowChanceFilter", "transmogFilter", "empty"}) do
            if compendium[key] then compendium[key]:Hide() end
        end
        for _, tab in pairs(compendium.middleTabs) do tab:Hide() end
        if compendium.repTab then compendium.repTab:Hide() end
        compendium.lfgTab:Hide()
        for _, tab in pairs(compendium.detailTabs) do tab:Hide() end
        if compendium.difficultyControl then compendium.difficultyControl:Hide() end
        compendium.overview:Show()
        compendium:RefreshOverview()
        return
    end
    if compendium.overview then compendium.overview:Hide() end
    local showMiddleTabs = listKind == "dungeon" or listKind == "raid"
    if not showMiddleTabs then middleKind = "bosses" end
    for _, tab in pairs(compendium.middleTabs) do
        if showMiddleTabs then
            tab:Show()
        else
            tab:Hide()
        end
    end

    local instFactionID = showMiddleTabs and AzerothCompendium:GetInstanceFaction(selectedInstance) or nil
    local instFactionVendor = instFactionID and AzerothCompendium:GetVendorByFactionID(instFactionID) or nil
    local showRepTab = showMiddleTabs and instFactionVendor ~= nil and IsInstanceVisible(instFactionVendor)
    if compendium.repTab then
        compendium.repTab.factionID = showRepTab and instFactionID or nil
        compendium.repTab:SetShown(showRepTab)
        if AzerothCompendium.LayoutEntries[compendium.lfgTab] then AzerothCompendium.LayoutEntries[compendium.lfgTab](AzerothCompendium.Theme:IsModern()) end
    end

    compendium.lfgTab:SetShown(showMiddleTabs and AzerothCompendium:GetLFGClickButton() ~= nil)
    UpdateTabs(compendium.middleTabs, middleKind)
    if compendium.difficultyControl then compendium.difficultyControl:Refresh() end
    if middleKind == "map" then
        compendium.bosses:Hide()
        compendium.bossTitle:Hide()
        if compendium.questTree then compendium.questTree:Hide() end
        RefreshDetail()
        return
    end

    compendium.mapView:Hide()
    compendium.mapLevel:Hide()
    if middleKind == "quests" then
        compendium.bosses:Hide()
        compendium.bossTitle:Hide()
        local questTree = AzerothCompendium:EnsureQuestTree()
        questTree:Show()
        questTree.instance = selectedInstance
        questTree:SetGraph(GetQuestGraph())
        RefreshDetail()
        return
    end

    if compendium.questTree then compendium.questTree:Hide() end
    compendium.bosses:Show()
    local list = GetBossList()
    if UsesBossPortraits() then
        compendium.bosses:SetRowHeight(BOSS_ROW_H)
    else
        compendium.bosses:SetRowHeight(ROW_H)
    end

    if AzerothCompendium:IsSpoilerFree() and selectedInstance ~= nil and not selectedInstance.vendor then
        compendium.bosses:SetBanner(AzerothCompendium:Trans("LID_FILTEREDRESULT") .. ": " .. AzerothCompendium:Trans("LID_SPOILERFREE"), AzerothCompendium:Trans("LID_BOSSESFOUND", nil, compendium.bossesFound or 0, compendium.bossesTotal or 0), function()
            ACOTABPC = ACOTABPC or {}
            ACOTABPC.SPOILERFREE = false
            AzerothCompendium:RefreshCompendium()
        end)
    else
        local instAttune = (listKind == "dungeon" or listKind == "raid") and AzerothCompendium:GetAttunement(selectedInstance) or nil
        if instAttune ~= nil and instAttune.optional == true and (instAttune.unlocksBosses ~= nil or instAttune.summonsBoss ~= nil) then
            local text, info, options = AzerothCompendium:BuildBossUnlockBanner(instAttune, nil, true)
            compendium.bosses:SetBanner(text, info, nil, options)
        else
            compendium.bosses:SetBanner(nil)
        end
    end

    local restoredIndex = nil
    if selectedBoss == nil and restoreBossKey ~= nil then
        for index, boss in ipairs(list) do
            if GetBossKey(boss) == restoreBossKey then
                selectedBoss = boss
                restoredIndex = index
                break
            end
        end
    end

    restoreBossKey = nil
    local found = false
    for _, boss in ipairs(list) do
        if boss == selectedBoss then found = true end
    end

    if not found then selectedBoss = list[1] end
    compendium.bosses:SetData(list)
    if restoredIndex ~= nil then compendium.bosses:ScrollToIndex(restoredIndex) end
    if selectedInstance ~= nil then
        compendium.bossTitle:SetText(AzerothCompendium:GetInstanceName(selectedInstance))
    else
        compendium.bossTitle:SetText("")
    end

    if showMiddleTabs then
        compendium.bossTitle:Hide()
    else
        compendium.bossTitle:Show()
    end

    RefreshDetail()
end

function AzerothCompendium:GetInstancePopupList(list)
    local query = compendium and compendium.instances and compendium.instances.popupSearch or ""
    if query == "" then return self:GetGroupedInstanceList(list) end
    local filtered = {}
    for _, inst in ipairs(list or {}) do
        if strfind(Lower(self:GetInstanceName(inst)), query, 1, true) or type(inst.name) == "string" and strfind(Lower(inst.name), query, 1, true) then tinsert(filtered, inst) end
    end
    return self:GetGroupedInstanceList(filtered)
end

local function RefreshInstances()
    if compendium == nil then return end
    local list, hidden = GetInstanceList()
    AzerothCompendium:UpdateInstanceFilterBanner(compendium.instances, hidden)
    if UsesLoadingScreens() then
        compendium.instances:SetRowHeight(INSTANCE_ROW_H)
    else
        compendium.instances:SetRowHeight(ROW_H)
    end

    local keys = {listKind or ""}
    for _, inst in ipairs(list) do
        tinsert(keys, tostring(GetInstanceKey(inst)))
    end
    local signature = table.concat(keys, "|")
    local sameList = compendium.instances.listSignature == signature
    if not sameList then compendium.instances.savedScroll = nil end
    if compendium.instances.searchKind ~= listKind then
        compendium.instances.searchKind = listKind
        compendium.instances.popupSearch = ""
        if compendium.instancePopup and compendium.instancePopup.search then compendium.instancePopup.search:SetText("") end
    end
    compendium.instances.listSignature = signature
    compendium.instances.fullList = list
    local restoredIndex = nil
    if selectedInstance == nil and restoreInstanceKey ~= nil then
        for index, inst in ipairs(list) do
            if GetInstanceKey(inst) == restoreInstanceKey then
                selectedInstance = inst
                restoredIndex = index
                mapInstance = inst
                break
            end
        end
    end

    restoreInstanceKey = nil
    local found = false
    for _, inst in ipairs(list) do
        if inst == selectedInstance then found = true end
    end

    local keepSearched = searchText ~= "" and selectedInstance ~= nil and selectedInstance.type == listKind and IsInstanceVisible(selectedInstance)
    if not found and not keepSearched then
        selectedInstance = list[1]
        selectedBoss = nil
    end

    local popupList = AzerothCompendium:GetInstancePopupList(list)
    if compendium.instancePopup and compendium.instancePopup:IsShown() then
        compendium.instances:SetData(popupList, sameList)
        if restoredIndex ~= nil then
            for index, inst in ipairs(compendium.instances.data) do
                if inst == selectedInstance then compendium.instances:ScrollToIndex(index) end
            end
        end
    else
        compendium.instances.data = popupList
    end

    if compendium.updateInstanceSelection then compendium.updateInstanceSelection() end

    RefreshBosses()
end

function AzerothCompendium:UpdateInstanceFilterBanner(scroller, hidden)
    if scroller == nil then return end
    local names = {}
    if listKind == "dungeon" and type(ACOTABPC) == "table" then
        if AzerothCompendium:GetLevelFilterMode() == "mine" then tinsert(names, AzerothCompendium:Trans("LID_ONLYRELEVANT")) end
        if ACOTABPC.HIDECOMPLETED == true then tinsert(names, AzerothCompendium:Trans("LID_HIDECOMPLETED")) end
        if AzerothCompendium:IsDailyRealsActive() and ACOTABPC.HIDECOMPLETEDREALS == true then tinsert(names, AzerothCompendium:Trans("LID_HIDECOMPLETEDREALS")) end
        if AzerothCompendium:GetFlavor() == FLAVOR_FOREVER and ACOTABPC.HIDENEWFOREVER == true then tinsert(names, AzerothCompendium:Trans("LID_HIDENEWFOREVER")) end
    end

    if (listKind == "dungeon" or listKind == "raid") and type(ACOTABPC) == "table" and ACOTABPC.ONLYMAXLEVEL == true then tinsert(names, AzerothCompendium:Trans("LID_ONLYMAXLEVEL", nil, AzerothCompendium:GetMaxLevel())) end
    local factionSpoiler = AzerothCompendium:IsFactionSpoilerFree()
    if factionSpoiler then tinsert(names, AzerothCompendium:Trans("LID_SPOILERFREE")) end
    if #names == 0 then
        scroller:SetBanner(nil)
        return
    end

    scroller:SetBanner(AzerothCompendium:Trans("LID_FILTEREDRESULT") .. ": " .. table.concat(names, ", "), AzerothCompendium:Trans("LID_HIDDENCOUNT", nil, hidden or 0), function()
        ACOTABPC.ONLYRELEVANT = false
        ACOTABPC.HIDECOMPLETED = false
        ACOTABPC.HIDECOMPLETEDREALS = false
        ACOTABPC.HIDENEWFOREVER = false
        ACOTABPC.ONLYMAXLEVEL = false
        if factionSpoiler then ACOTABPC.SPOILERFREE = false end
        RefreshInstances()
        if compendium.filterDropdown and compendium.filterDropdown.Refresh then compendium.filterDropdown:Refresh() end
        if compendium.instancePopup and compendium.instancePopup:IsShown() then compendium.instancePopup:UpdateHeight() end
    end)
end

function AzerothCompendium:ClearCompendiumSearch()
    if compendium == nil or compendium.search == nil then return false end
    compendium.search:ClearFocus()
    if (compendium.search:GetText() or "") ~= "" then
        compendium.search:SetText("")
        return true
    end

    return false
end

local function OnInstanceClick(inst)
    compendium.overviewActive = false
    selectedInstance = inst
    selectedBoss = nil
    mapLevel = AzerothCompendium.GetDefaultInstanceFloorIndex ~= nil and AzerothCompendium:GetDefaultInstanceFloorIndex(GetInstanceMaps()) or 1
    SaveNavigationState()
    if compendium.instancePopup then
        if compendium.instancePopup.search then
            compendium.instancePopup.search:ClearFocus()
            if (compendium.instancePopup.search:GetText() or "") ~= "" then compendium.instancePopup.search:SetText("") end
        end

        compendium.instancePopup:Hide()
    end

    if AzerothCompendium:ClearCompendiumSearch() then return end
    if compendium.instancePopup and compendium.instancePopup:IsShown() then compendium.instances:Refresh() end
    if compendium.updateInstanceSelection then compendium.updateInstanceSelection() end
    RefreshBosses()
end

function AzerothCompendium:ShowCompendiumQuestsTab()
    if compendium == nil or compendium.overviewActive or selectedInstance == nil then return end
    AzerothCompendium:HideGameTooltip()
    middleKind = "quests"
    SaveNavigationState()
    RefreshBosses()
end

GetLootList = AzerothCompendium.Profile("Compendium.GetLootList", GetLootList)
GetSpellList = AzerothCompendium.Profile("Compendium.GetSpellList", GetSpellList)
UpdateModel = AzerothCompendium.Profile("Compendium.UpdateModel", UpdateModel)
UpdateMapView = AzerothCompendium.Profile("Compendium.UpdateMapView", UpdateMapView)
RefreshDetail = AzerothCompendium.Profile("Compendium.RefreshDetail", RefreshDetail)
RefreshBosses = AzerothCompendium.Profile("Compendium.RefreshBosses", RefreshBosses)
local function OnBossClick(boss)
    selectedBoss = boss
    SaveNavigationState()
    if AzerothCompendium:ClearCompendiumSearch() then return end
    compendium.bosses:Refresh()
    RefreshDetail()
end

function MapPins.OnClick(pin, mouse)
    if mouse == "RightButton" then
        if MapPins.debug then
            AzerothCompendium:HideGameTooltip()
            if MapPins.selected ~= pin.entry then
                MapPins.patrolPoint = nil
                MapPins.patrolMode = false
                MapPins.patrolPreview = false
            end
            MapPins.selected = pin.entry
            MapPins.Update(compendium.mapView)
        end
        return
    end

    if mouse == "LeftButton" and MapPins.debug and AzerothCompendium.InstanceRouteDebug ~= nil and AzerothCompendium.InstanceRouteDebug:CanHandleClick() and compendium ~= nil and compendium.mapView ~= nil and compendium.mapView.info ~= nil then
        AzerothCompendium:HideGameTooltip()
        local cu, cv = MapPins.GetCursorArtPos(compendium.mapView.art)
        if AzerothCompendium.InstanceRouteDebug:HandlePinClick(pin.kind, compendium.mapView.info.id, pin.entry[2], pin.entry[3], pin.entry[4], mouse, cu, cv, pin.kind == "level" and pin.entry.pair or pin.entry.label) then return end
    end

    if mouse == "LeftButton" and MapPins.debug and MapPins.patrolMode and MapPins.SupportsPatrol(MapPins.selected) and compendium ~= nil and compendium.mapView ~= nil and compendium.mapView.info ~= nil and MapPins.selected.art == compendium.mapView.info.id then
        AzerothCompendium:HideGameTooltip()
        if pin.entry == MapPins.selected then
            if type(MapPins.selected.path) == "table" and #MapPins.selected.path >= 3 then
                MapPins.ClosePatrolLoop()
            end
            return
        end
        local u, v = MapPins.GetCursorArtPos(compendium.mapView.art)
        if u ~= nil then MapPins.AddPatrolPoint(u, v) end
        return
    end

    if pin.kind == "marker" then return end
    if pin.kind == "objective" then
        local qid = MapPins.GetPrimaryQuestID(pin.entry.quest)
        if qid ~= nil then
            if AzerothCompendium:TryInsertQuestChatLink(qid) then return end
            if AzerothCompendium.ShowQuestWowheadLink and AzerothCompendium:ShowQuestWowheadLink(qid) then return end
            AzerothCompendium:HideGameTooltip()
            middleKind = "quests"
            if searchText ~= "" then compendium.search:SetText("") end
            SaveNavigationState()
            RefreshBosses()
            if compendium.questTree then compendium.questTree:FocusQuest(qid) end
        end
        return
    end
    if pin.kind == "npc" then
        local _, _, _, entries = AzerothCompendium:EvaluateQuestNpcPin(pin.entry[4], MapPins.debug)
        local first = entries and entries[1]
        if first ~= nil then
            if AzerothCompendium:TryInsertQuestChatLink(first.id) then return end
            if AzerothCompendium.ShowQuestWowheadLink and AzerothCompendium:ShowQuestWowheadLink(first.id) then return end
            AzerothCompendium:HideGameTooltip()
            middleKind = "quests"
            if searchText ~= "" then compendium.search:SetText("") end
            SaveNavigationState()
            RefreshBosses()
            if compendium.questTree then compendium.questTree:FocusQuest(first.id) end
        end
        return
    end
    if pin.kind == "queststart" or pin.kind == "questend" then
        if AzerothCompendium:TryInsertQuestChatLink(pin.entry[4]) then return end
        if AzerothCompendium.ShowQuestWowheadLink and AzerothCompendium:ShowQuestWowheadLink(pin.entry[4]) then return end
        AzerothCompendium:HideGameTooltip()
        middleKind = "quests"
        if searchText ~= "" then compendium.search:SetText("") end
        SaveNavigationState()
        RefreshBosses()
        if compendium.questTree then compendium.questTree:FocusQuest(pin.entry[4]) end
        return
    end

    if pin.kind == "item" then
        local questID = MapPins.FindQuestForItem(pin.entry[4], AzerothCompendium:GetInstanceQuestGraph(selectedInstance))
        if questID ~= nil then
            AzerothCompendium:HideGameTooltip()
            middleKind = "quests"
            if searchText ~= "" then compendium.search:SetText("") end
            SaveNavigationState()
            RefreshBosses()
            if compendium.questTree then compendium.questTree:FocusQuest(questID) end
            return
        end

        local attunement = AzerothCompendium:GetAttunement(selectedInstance)
        if attunement ~= nil and attunement.key == pin.entry[4] then
            AzerothCompendium:HideGameTooltip()
            middleKind = "quests"
            if searchText ~= "" then compendium.search:SetText("") end
            SaveNavigationState()
            RefreshBosses()
        end
        return
    end

    if pin.kind == "entrance" then
        local waypointSet, reason = AzerothCompendium:SetInstanceEntranceWaypoint(selectedInstance)
        if waypointSet then
            local location = AzerothCompendium:GetInstanceEntrance(selectedInstance)
            if location then AzerothCompendium:OpenWorldMapTo(location[1]) end
        elseif reason == "combat" then
            AzerothCompendium:INFO(AzerothCompendium:Trans("LID_WAYPOINTCOMBAT"))
        end
        return
    end

    AzerothCompendium:HideGameTooltip()
    if pin.kind == "level" then
        SelectMapLevel(pin.level)
        return
    end

    middleKind = "bosses"
    selectedBoss = pin.boss
    SaveNavigationState()
    RefreshBosses()
    for index, boss in ipairs(GetBossList()) do
        if boss == selectedBoss then compendium.bosses:ScrollToIndex(index) end
    end
end

function MapPins.ShowBoss(boss)
    local level = MapPins.GetBossLevel(boss)
    if level == nil then return end
    AzerothCompendium:HideGameTooltip()
    middleKind = "map"
    selectedBoss = boss
    mapInstance = selectedInstance
    mapLevel = level
    SaveNavigationState()
    RefreshBosses()
end

local function ShowItemTooltip(row)
    if row.itemID == nil then return end
    GameTooltip:SetOwner(row, "ANCHOR_RIGHT")
    if GameTooltip.SetItemByID then
        GameTooltip:SetItemByID(row.itemID)
    elseif row.link then
        GameTooltip:SetHyperlink(row.link)
    else
        GameTooltip:SetHyperlink("item:" .. row.itemID)
    end

    if row.boss ~= nil then GameTooltip:AddLine(AzerothCompendium:GetCompendiumTooltipLabel(format(AzerothCompendium:Trans("LID_DROPPEDBY"), AzerothCompendium:GetBossName(row.boss))), 1, 0.82, 0) end
    if not row.isWishlist and selectedInstance and selectedInstance.vendor then AzerothCompendium:AddItemCostToTooltip(GameTooltip, row.itemID) end
    if not row.isWishlist and row.setQuestID ~= nil and row.setSourceText ~= nil then
        GameTooltip:AddLine(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_QUESTS") .. ": " .. row.setSourceText), 1, 0.82, 0)
    elseif not row.isWishlist and row.setSourceText ~= nil then
        GameTooltip:AddLine(AzerothCompendium:GetCompendiumTooltipLabel(format(AzerothCompendium:Trans("LID_SOURCE"), row.setSourceText)), 1, 1, 1)
    end
    if row.worldQuestItem ~= nil then
        GameTooltip:AddLine(AzerothCompendium:GetCompendiumTooltipLabel(format(AzerothCompendium:Trans("LID_STARTSQUEST"), row.worldQuestItem.questName)), 1, 0.82, 0)
        GameTooltip:AddLine(AzerothCompendium:GetCompendiumTooltipLabel(format(AzerothCompendium:Trans("LID_SOURCE"), row.worldQuestItem.sourceText)), 1, 1, 1)
    end

    if not row.isWishlist and row.tokenExpandable then
        GameTooltip:AddDoubleLine(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_LEFTCLICK") .. ":"), AzerothCompendium:Trans(row.tokenExpanded and "LID_HIDESETITEMS" or "LID_SHOWSETITEMS"), 0.9, 0.9, 0.9, 1, 0.82, 0)
    elseif not row.isWishlist and row.setQuestID ~= nil then
        GameTooltip:AddDoubleLine(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_LEFTCLICK") .. ":"), AzerothCompendium:Trans("LID_GOTOSOURCE"), 0.9, 0.9, 0.9, 1, 0.82, 0)
    elseif not row.isWishlist and row.boss ~= nil and MapPins.GetBossLevel(row.boss) ~= nil then
        GameTooltip:AddDoubleLine(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_LEFTCLICK") .. ":"), AzerothCompendium:Trans("LID_SHOWBOSSONMAP"), 0.9, 0.9, 0.9, 1, 0.82, 0)
    elseif row.isWishlist then
        GameTooltip:AddDoubleLine(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_LEFTCLICK") .. ":"), AzerothCompendium:Trans("LID_GOTOSOURCE"), 0.9, 0.9, 0.9, 1, 0.82, 0)
    end

    GameTooltip:AddDoubleLine(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_RIGHTCLICK") .. ":"), AzerothCompendium:Trans("LID_MARKFAVORITE") .. " / " .. AzerothCompendium:Trans("LID_NICETOHAVE"), 0.9, 0.9, 0.9, 1, 0.82, 0)
    GameTooltip:Show()
end

local function ShowWishlistMenu(owner, itemID, source)
    if not AzerothCompendium:IsWishlistEnabled() then return end
    itemID = tonumber(itemID)
    if itemID == nil then return end
    if owner.worldQuestItem then
        local entry = owner.worldQuestItem
        local data = entry.data or {}
        source = {
            kind = "worldquestitems",
            questID = data.questID or entry.questID,
            itemName = data.itemName or entry.itemName,
            zone = data.zone,
            sourceText = entry.sourceText,
            forever = data.forever
        }
    end

    local saved = AzerothCompendium:GetWishlist()[itemID]
    local itemSource = source or type(saved) == "table" and saved or {}
    local entries = {
        {
            text = AzerothCompendium:Trans("LID_MARKFAVORITE"),
            func = function() AzerothCompendium:SetWishlistItem(itemID, itemSource, "favorite") end
        },
        {
            text = AzerothCompendium:Trans("LID_NICETOHAVE"),
            func = function() AzerothCompendium:SetWishlistItem(itemID, itemSource, "nice") end
        }
    }
    if saved ~= nil then
        entries[#entries + 1] = {
            text = AzerothCompendium:Trans("LID_REMOVEFROMWISHLIST"),
            func = function() AzerothCompendium:SetWishlistItem(itemID, nil) end
        }
    end
    AzerothCompendium:ShowContextMenu(owner, entries, "cursor")
end

function AzerothCompendium:ShowItemWishlistMenu(owner, itemID)
    local kind, inst, boss = FindWishlistSource(itemID)
    local source = inst and boss and {["kind"] = kind, ["instance"] = GetInstanceKey(inst), ["boss"] = GetBossKey(boss)} or nil
    ShowWishlistMenu(owner, itemID, source)
end

local NavigateToWishlistItem = nil
local function CreateLootRow(scroller)
    local row = CreateFrame("Button", nil, scroller)
    row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    StyleRow(row)
    row.icon = row:CreateTexture(nil, "ARTWORK")
    row.icon:SetSize(26, 26)
    row.icon:SetPoint("LEFT", row, "LEFT", 5, 0)
    row.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    row.chance = row:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    row.chance:SetPoint("RIGHT", row, "RIGHT", -8, 0)
    row.chance:SetJustifyH("RIGHT")
    row.name = row:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    row.name:SetPoint("TOPLEFT", row.icon, "TOPRIGHT", 8, -1)
    row.name:SetPoint("RIGHT", row.chance, "LEFT", -6, 0)
    row.name:SetJustifyH("LEFT")
    row.slot = row:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    row.slot:SetPoint("BOTTOMLEFT", row.icon, "BOTTOMRIGHT", 8, 1)
    row.slot:SetPoint("RIGHT", row.chance, "LEFT", -6, 0)
    row.slot:SetJustifyH("LEFT")
    row.collapseIcon = row:CreateTexture(nil, "OVERLAY")
    row.collapseIcon:SetSize(16, 16)
    row.collapseIcon:SetPoint("LEFT", row, "LEFT", 6, 0)
    row.collapseIcon:Hide()
    row:SetScript("OnEnter", function(sel) ShowItemTooltip(sel) end)
    row:SetScript("OnLeave", function() AzerothCompendium:HideGameTooltip() end)
    row:SetScript("OnClick", function(sel, button)
        if sel.lootHeader then
            if button ~= "LeftButton" then return end
            ACOTABPC = ACOTABPC or {}
            ACOTABPC.LOOTGROUPS = ACOTABPC.LOOTGROUPS or {}
            ACOTABPC.LOOTGROUPS[sel.lootGroup] = not ACOTABPC.LOOTGROUPS[sel.lootGroup]
            compendium.loot.data = GetLootList()
            compendium.loot:Refresh()
            return
        end

        if button == "RightButton" then
            ShowWishlistMenu(sel, sel.itemID, sel.wishlistSource)
            return
        end

        if button == "LeftButton" and sel.tokenExpandable and not (IsModifiedClick and IsModifiedClick()) then
            ACOTABPC = ACOTABPC or {}
            ACOTABPC.LOOTTOKENS = ACOTABPC.LOOTTOKENS or {}
            ACOTABPC.LOOTTOKENS[sel.tokenKey] = not sel.tokenExpanded
            compendium.loot.data = GetLootList()
            compendium.loot:Refresh()
            return
        end

        if button == "LeftButton" and sel.setQuestID ~= nil and not (IsModifiedClick and IsModifiedClick()) then
            detailKind = "quests"
            SaveNavigationState()
            RefreshDetail()
            if compendium.detailQuestTree and compendium.detailQuestTree.FocusQuest then compendium.detailQuestTree:FocusQuest(sel.setQuestID) end
            return
        end

        if button == "LeftButton" and sel.boss ~= nil and MapPins.GetBossLevel(sel.boss) ~= nil and not (IsModifiedClick and IsModifiedClick()) then
            MapPins.ShowBoss(sel.boss)
            return
        end

        if sel.jumpBoss ~= nil and not (IsModifiedClick and IsModifiedClick()) then
            OnBossClick(sel.jumpBoss)
            return
        end

        if sel.link == nil then return end
        if HandleModifiedItemClick then HandleModifiedItemClick(sel.link) end
    end)

    row.mobFrame = CreateFrame("Frame", nil, row)
    row.mobFrame:SetPoint("RIGHT", row.chance, "LEFT", -20, 0)
    row.mobs = {}
    function row:SortMobSources(list)
        local sources = {}
        for _, source in ipairs(list or {}) do tinsert(sources, source) end
        table.sort(sources, function(a, b)
            if a.chance ~= b.chance then return (a.chance or -1) < (b.chance or -1) end
            return (a.npcs[1] or 0) < (b.npcs[1] or 0)
        end)
        return sources
    end
    row.mobLayout = {size = 29, gap = 6, left = 5, right = 16, up = 4, down = 9}
    function row:GetMobLines(sources, width)
        local layout = self.mobLayout
        local maxWidth = math.max(1, width * 0.45)
        local lines, line = {}, nil
        for index, source in ipairs(sources) do
            local wide = AzerothCompendium:IsDragonShownForRank(source.classification)
            local cell = layout.size + layout.gap + (wide and layout.left + layout.right or 0)
            if line == nil or line.width > 0 and line.width + cell > maxWidth then
                line = {first = index, last = index, width = 0, height = layout.size + layout.gap, up = 0}
                tinsert(lines, line)
            end
            line.last = index
            line.width = line.width + cell
            if wide then
                line.height = layout.size + layout.gap + layout.up + layout.down
                line.up = layout.up
            end
        end
        return lines
    end
    function row:GetRowHeight(entry, width, baseHeight)
        local height = 0
        for _, line in ipairs(self:GetMobLines(self:SortMobSources(entry.mobs), width)) do height = height + line.height end
        return math.max(baseHeight or LOOT_ROW_H + 6, height + 6)
    end
    function row:LayoutMobs()
        local width = self:GetWidth()
        if not self.mobCount or width <= 0 or not self.mobSources then return end
        local lines = self:GetMobLines(self.mobSources, width)
        local frameWidth, frameHeight = 0, 0
        for _, line in ipairs(lines) do
            frameWidth = math.max(frameWidth, line.width)
            frameHeight = frameHeight + line.height
        end
        self.mobFrame:SetSize(math.max(1, frameWidth), math.max(1, frameHeight))
        local top = 0
        for _, line in ipairs(lines) do
            local x = frameWidth - line.width
            for index = line.first, line.last do
                local layout = self.mobLayout
                local wide = AzerothCompendium:IsDragonShownForRank(self.mobSources[index].classification)
                local mob = self.mobs[index]
                mob:ClearAllPoints()
                mob:SetPoint("CENTER", self.mobFrame, "TOPLEFT", x + layout.gap / 2 + (wide and layout.left or 0) + layout.size / 2, -top - layout.gap / 2 - line.up - layout.size / 2)
                mob:SetFrameLevel(self.mobFrame:GetFrameLevel() + (wide and 1 or (self.mobCount - index + 2) * 2))
                x = x + layout.size + layout.gap + (wide and layout.left + layout.right or 0)
            end
            top = top + line.height
        end
    end
    row:HookScript("OnSizeChanged", function(sel) sel:LayoutMobs() end)
    function row:UpdateMobs(entry)
        local sources = self:SortMobSources(entry.mobs)
        self.mobSources = sources
        for _, mob in ipairs(self.mobs) do mob:Hide() end
        self.mobCount = nil
        self.mobFrame:SetShown(#sources > 0)
        for index = #sources, 1, -1 do
            local mob = self.mobs[index]
            if not mob then
                mob = CreateFrame("Frame", nil, self.mobFrame)
                mob:SetSize(26, 26)
                mob:EnableMouse(true)
                mob.icon = mob:CreateTexture(nil, "ARTWORK")
                mob.icon:SetAllPoints(mob)
                mob.rankBorder = AddRankBorder(mob, mob.icon, 26, true)
                mob.dragon = mob:CreateTexture(nil, "OVERLAY", nil, 2)
                mob.dragon:SetSize(104, 52)
                mob.dragon:SetPoint("CENTER", mob, "CENTER", -21.94, -8.13)
                mob:SetScript("OnEnter", function(sel)
                    local tooltip = GameTooltip
                    tooltip:SetOwner(sel, "ANCHOR_RIGHT")
                    tooltip:SetText(AzerothCompendium:GetBossName(sel.source))
                    local levelText = AzerothCompendium:FormatBossLevel(sel.source.level)
                    if levelText ~= nil then
                        local r, g, b = AzerothCompendium:GetLevelDifficultyColor(sel.source.level)
                        tooltip:AddLine(levelText, r, g, b)
                    end
                    if sel.source.inst ~= nil and sel.source.inst ~= selectedInstance then tooltip:AddLine(AzerothCompendium:GetInstanceName(sel.source.inst), 0.9, 0.9, 0.9) end
                    if sel.source.chance ~= nil then tooltip:AddLine(format("%.2f%%", sel.source.chance), 1, 0.82, 0) end
                    if sel.source.boss ~= nil then tooltip:AddDoubleLine(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_LEFTCLICK") .. ":"), AzerothCompendium:Trans("LID_GOTOSOURCE"), 0.9, 0.9, 0.9, 1, 0.82, 0) end
                    tooltip:Show()
                end)
                mob:SetScript("OnLeave", function() AzerothCompendium:HideGameTooltip() end)
                mob:SetScript("OnMouseUp", function(sel, button)
                    if button ~= "LeftButton" or sel.source == nil or sel.source.boss == nil then return end
                    AzerothCompendium:HideGameTooltip()
                    if sel.source.inst == nil or sel.source.inst == selectedInstance then
                        OnBossClick(sel.source.boss)
                    elseif NavigateToWishlistItem then
                        NavigateToWishlistItem({
                            itemID = sel.source.itemID,
                            source = {
                                kind = sel.source.kind,
                                instance = GetInstanceKey(sel.source.inst),
                                boss = GetBossKey(sel.source.boss)
                            }
                        })
                    end
                end)
                self.mobs[index] = mob
            end
            mob.source = sources[index]
            local applied = false
            if mob.source.model and SetPortraitTextureFromCreatureDisplayID then applied = pcall(SetPortraitTextureFromCreatureDisplayID, mob.icon, mob.source.model) end
            if not applied then mob.icon:SetTexture(BOSS_PORTRAIT_FALLBACK) end
            local style = LEVEL_BADGE_STYLE[mob.source.classification or 0] or LEVEL_BADGE_STYLE[0]
            mob.rankBorder:SetVertexColor(style.ring[1], style.ring[2], style.ring[3], 1)
            mob.rankBorder:Show()
            mob.dragon:Hide()
            if style.dragon and AzerothCompendium:IsBossDragonShown(mob.source.classification or 0) then
                mob.dragon:SetTexture(MEDIA_PATH .. style.dragon)
                mob.dragon:Show()
            end

            mob:Show()
        end
        self.mobCount = #sources
        self:LayoutMobs()
        local anchor = #sources > 0 and self.mobFrame or self.chance
        self.name:SetPoint("RIGHT", anchor, "LEFT", -8, 0)
        self.slot:SetPoint("RIGHT", anchor, "LEFT", -8, 0)
    end

    function row:Update(entry)
        local header = entry.lootHeader == true
        local expandable = not header and entry.tokenExpandable == true
        local tokenChild = not header and entry.tokenChild == true
        self.lootHeader = header
        self.lootGroup = entry.key
        self.tokenExpandable = expandable
        self.tokenExpanded = expandable and entry.tokenExpanded == true
        self.tokenKey = expandable and entry.tokenKey or nil
        self.icon:SetShown(not header)
        self.slot:SetShown(not header)
        self.collapseIcon:SetShown(header or expandable)
        self.collapseIcon:ClearAllPoints()
        self.icon:ClearAllPoints()
        self.name:ClearAllPoints()
        if header then
            AzerothCompendium.Theme:SetCollapseIcon(self.collapseIcon, entry.collapsed)
            self.collapseIcon:SetPoint("LEFT", self, "LEFT", 6 + (entry.indent or 0) * 16, 0)
            self.name:SetPoint("LEFT", self.collapseIcon, "RIGHT", 4, 0)
            if entry.indent then
                self.name:SetFontObject("GameFontNormalSmall")
            else
                self.name:SetFontObject("GameFontNormal")
            end
        elseif expandable then
            AzerothCompendium.Theme:SetCollapseIcon(self.collapseIcon, not entry.tokenExpanded)
            self.collapseIcon:SetPoint("LEFT", self, "LEFT", 6 + (entry.indent or 0) * 16, 0)
            self.icon:SetPoint("LEFT", self.collapseIcon, "RIGHT", 4, 0)
            self.name:SetFontObject("GameFontNormal")
            self.name:SetPoint("TOPLEFT", self.icon, "TOPRIGHT", 8, -1)
        else
            self.icon:SetPoint("LEFT", self, "LEFT", 5 + (entry.indent or 0) * 16, 0)
            self.name:SetFontObject("GameFontNormal")
            self.name:SetPoint("TOPLEFT", self.icon, "TOPRIGHT", 8, -1)
        end

        if header then
            self:UpdateMobs(entry)
            self.itemID = nil
            self.link = nil
            self.boss = nil
            self.jumpBoss = nil
            self.wishlistSource = nil
            self.setQuestID = nil
            self.setSourceText = nil
            AzerothCompendium:UpdateWishlistStar(self, self.icon, nil)
            self.name:SetText(entry.name .. " (" .. entry.count .. ")")
            self.name:SetTextColor(1, 0.82, 0)
            self.chance:SetText("")
            return
        end

        local itemID = entry[1]
        local chance = entry[2]
        for _, mob in ipairs(entry.mobs or {}) do
            if not entry.sharedLoot and mob.chance ~= nil and (chance == nil or mob.chance > chance) then chance = mob.chance end
        end
        self:UpdateMobs(entry)
        self.itemID = itemID
        self.setQuestID = nil
        self.setSourceText = nil
        AzerothCompendium:UpdateWishlistStar(self, self.icon, itemID)
        self.jumpBoss = not tokenChild and entry.source or nil
        self.boss = not tokenChild and (entry.source or selectedInstance and not selectedInstance.vendor and selectedBoss) or nil
        self.wishlistSource = GetCurrentWishlistSource(entry.source)
        if AzerothCompendium:IsSpoilerFree() then chance = AzerothCompendium:GetOwnDropChance(self.boss, itemID) or chance end
        local name, link, quality, _, icon = AzerothCompendium:GetItemDisplay(itemID)
        self.link = link
        self.icon:SetTexture(icon or 134400)
        self.name:SetText(name or AzerothCompendium:Trans("LID_LOADING"))
        local color = nil
        if quality ~= nil and ITEM_QUALITY_COLORS ~= nil then color = ITEM_QUALITY_COLORS[quality] end
        if color ~= nil then
            self.name:SetTextColor(color.r, color.g, color.b)
        else
            self.name:SetTextColor(0.6, 0.6, 0.6)
        end

        local slotText = AzerothCompendium:GetItemSlotText(itemID)
        if expandable and entry.tokenCount then slotText = format("%s (%d)", slotText, entry.tokenCount) end
        self.slot:SetText(slotText)
        local cost = selectedInstance and selectedInstance.vendor and not entry.source and AzerothCompendium:GetItemCostText(itemID)
        local setSource, setQuestID, setSourcePlain = nil, nil, nil
        if not cost and listKind == "sets" then setSource, setQuestID, setSourcePlain = AzerothCompendium:GetSetItemSourceText(itemID, selectedBoss) end
        if tokenChild and entry.setName then
            self.chance:SetText(entry.setName)
            local cr, cg, cb = AzerothCompendium:GetClassColorForMask(entry.classMask)
            if cr then
                self.chance:SetTextColor(cr, cg, cb)
            else
                self.chance:SetTextColor(0.78, 0.84, 0.9)
            end
        elseif cost then
            self.chance:SetText(cost)
            self.chance:SetTextColor(1, 1, 1)
        elseif setSource then
            self.setQuestID = setQuestID
            self.setSourceText = setSourcePlain
            self.chance:SetText(setSource)
            if setQuestID then
                self.chance:SetTextColor(1, 0.82, 0)
            else
                self.chance:SetTextColor(0.78, 0.84, 0.9)
            end
        elseif chance ~= nil and AzerothCompendium:GetConfig("SHOWCHANCE", true) then
            self.chance:SetText(format("%.2f%%", chance))
            if chance >= 50 then
                self.chance:SetTextColor(0.4, 0.9, 0.4)
            elseif chance >= 10 then
                self.chance:SetTextColor(0.95, 0.85, 0.4)
            else
                self.chance:SetTextColor(0.9, 0.55, 0.45)
            end
        elseif AzerothCompendium:IsForeverItem(itemID) then
            self.chance:SetText(AzerothCompendium:Trans("LID_NEWITEM"))
            self.chance:SetTextColor(0.4, 0.8, 1)
        else
            self.chance:SetText("")
        end
    end
    return row
end

local function CreateWishlistRow(scroller)
    local row = CreateFrame("Button", nil, scroller)
    row.isWishlist = true
    row.collapseIcon = row:CreateTexture(nil, "OVERLAY")
    row.collapseIcon:SetSize(16, 16)
    row.collapseIcon:SetPoint("LEFT", row, "LEFT", 6, 0)
    row.collapseIcon:Hide()
    row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    StyleRow(row)
    row.icon = row:CreateTexture(nil, "ARTWORK")
    row.icon:SetSize(26, 26)
    row.icon:SetPoint("LEFT", row, "LEFT", 5, 0)
    row.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    row.name = row:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    row.name:SetPoint("TOPLEFT", row.icon, "TOPRIGHT", 8, -1)
    row.name:SetPoint("RIGHT", row, "RIGHT", -8, 0)
    row.name:SetJustifyH("LEFT")
    row.source = row:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    row.source:SetPoint("BOTTOMLEFT", row.icon, "BOTTOMRIGHT", 8, 1)
    row.source:SetPoint("RIGHT", row, "RIGHT", -8, 0)
    row.source:SetJustifyH("LEFT")
    row:SetScript("OnEnter", function(sel) ShowItemTooltip(sel) end)
    row:SetScript("OnLeave", function() AzerothCompendium:HideGameTooltip() end)
    row:SetScript("OnClick", function(sel, button)
        if sel.entry == nil then return end
        if sel.entry.wishlistCategory then
            if button ~= "LeftButton" then return end
            ACOTABPC.WISHLISTGROUPS[sel.entry.key] = not ACOTABPC.WISHLISTGROUPS[sel.entry.key]
            compendium.wishlist.data = AzerothCompendium:GetGroupedWishlistList(compendium.wishlist.fullList or {})
            compendium.wishlist:Refresh()
            return
        end

        if button == "RightButton" then
            ShowWishlistMenu(sel, sel.itemID, nil)
            return
        end

        if NavigateToWishlistItem then NavigateToWishlistItem(sel.entry) end
    end)

    function row:Update(entry)
        self.entry = entry
        self.itemID = entry.itemID
        AzerothCompendium:UpdateWishlistStar(self, self.icon, entry.itemID)
        self.boss = nil
        self.link = nil
        self.icon:SetShown(not entry.wishlistCategory)
        self.source:SetShown(not entry.wishlistCategory)
        self.collapseIcon:SetShown(entry.wishlistCategory == true)
        self.name:ClearAllPoints()
        if entry.wishlistCategory then
            self.selected:Hide()
            AzerothCompendium.Theme:SetCollapseIcon(self.collapseIcon, entry.collapsed)
            self.name:SetPoint("LEFT", self.collapseIcon, "RIGHT", 4, 0)
            self.name:SetPoint("RIGHT", self, "RIGHT", -8, 0)
            self.name:SetText(entry.name .. " (" .. entry.count .. ")")
            self.name:SetTextColor(1, 0.82, 0)
            return
        end

        self.name:SetPoint("TOPLEFT", self.icon, "TOPRIGHT", 8, -1)
        self.name:SetPoint("RIGHT", self, "RIGHT", -8, 0)
        local name, link, quality, _, icon = AzerothCompendium:GetItemDisplay(entry.itemID)
        self.link = link
        self.icon:SetTexture(icon or 134400)
        self.name:SetText(name or AzerothCompendium:Trans("LID_LOADING"))
        self.source:SetText(entry.sourceText or "")
        local color = nil
        if quality ~= nil and ITEM_QUALITY_COLORS ~= nil then color = ITEM_QUALITY_COLORS[quality] end
        if color ~= nil then
            self.name:SetTextColor(color.r, color.g, color.b)
        else
            self.name:SetTextColor(0.6, 0.6, 0.6)
        end

        local _, _, boss = FindWishlistSource(entry.itemID, entry.source)
        self.boss = boss
    end
    return row
end

local function CreateWorldQuestItemRow(scroller)
    local row = CreateFrame("Button", nil, scroller)
    row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    StyleRow(row)
    row.icon = row:CreateTexture(nil, "ARTWORK")
    row.icon:SetSize(26, 26)
    row.icon:SetPoint("LEFT", row, "LEFT", 5, 0)
    row.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    row.pin = CreateFrame("Button", nil, row)
    row.pin:SetSize(28, 28)
    row.pin:SetPoint("RIGHT", row, "RIGHT", -6, 0)
    row.pin.icon = row.pin:CreateTexture(nil, "ARTWORK")
    row.pin.icon:SetAllPoints(row.pin)
    row.pin.icon:SetTexture("Interface\\Icons\\INV_Misc_Map_01")
    row.pin.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    row.pin.badge = row.pin:CreateTexture(nil, "OVERLAY")
    row.pin.badge:SetSize(LOCATION_PIN_BADGE_SIZE, LOCATION_PIN_BADGE_SIZE)
    row.pin.badge:SetPoint("BOTTOMRIGHT", row.pin, "BOTTOMRIGHT", 3, -2)
    SetLocationBadge(row.pin.badge)

    row.name = row:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    row.name:SetPoint("TOPLEFT", row.icon, "TOPRIGHT", 8, -1)
    row.name:SetPoint("RIGHT", row.pin, "LEFT", -8, 0)
    row.name:SetJustifyH("LEFT")
    row.detail = row:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    row.detail:SetPoint("BOTTOMLEFT", row.icon, "BOTTOMRIGHT", 8, 1)
    row.detail:SetPoint("RIGHT", row.pin, "LEFT", -8, 0)
    row.detail:SetJustifyH("LEFT")
    row.detail:SetWordWrap(false)
    row:SetScript("OnEnter", function(sel) ShowItemTooltip(sel) end)
    row:SetScript("OnLeave", function() AzerothCompendium:HideGameTooltip() end)
    row.collapseIcon = row:CreateTexture(nil, "OVERLAY")
    row.collapseIcon:SetSize(16, 16)
    row.collapseIcon:SetPoint("LEFT", row, "LEFT", 6, 0)
    row.collapseIcon:Hide()
    row:SetScript("OnClick", function(sel, button)
        if sel.worldQuestHeader then
            if button ~= "LeftButton" then return end
            ACOTABPC = ACOTABPC or {}
            ACOTABPC.WORLDQUESTITEMGROUPS = ACOTABPC.WORLDQUESTITEMGROUPS or {}
            ACOTABPC.WORLDQUESTITEMGROUPS[sel.worldQuestGroup] = not ACOTABPC.WORLDQUESTITEMGROUPS[sel.worldQuestGroup]
            AzerothCompendium:RefreshCompendium()
            return
        end

        if button == "RightButton" then
            ShowWishlistMenu(sel, sel.itemID, {
                kind = "worldquestitems"
            })
            return
        end

        if sel.link ~= nil and HandleModifiedItemClick then HandleModifiedItemClick(sel.link) end
    end)

    row.pin:SetScript("OnClick", function(sel)
        local entry = sel:GetParent().worldQuestItem
        if entry == nil then return end
        local data = entry.data
        local waypointSet, reason = AzerothCompendium:SetMapWaypoint(data.mapID, data.x, data.y)
        if waypointSet then
            AzerothCompendium:OpenWorldMapTo(data.mapID)
        elseif reason == "combat" then
            AzerothCompendium:INFO(AzerothCompendium:Trans("LID_WAYPOINTCOMBAT"))
        end
    end)

    row.pin:SetScript("OnEnter", function(sel)
        SetBadgeHighlight(sel, true)
        if not AzerothCompendium:CanOpenWorldMapTo() then
            AzerothCompendium:AttachMapOpener(sel, function(owner)
                local entry = owner:GetParent().worldQuestItem
                if entry == nil then return false end
                return AzerothCompendium:SetMapWaypoint(entry.data.mapID, entry.data.x, entry.data.y)
            end)
        end

        local entry = sel:GetParent().worldQuestItem
        GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
        GameTooltip:SetText(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_SETITEMSOURCEWAYPOINT")))
        if entry ~= nil and entry.data.zone ~= nil then GameTooltip:AddLine(entry.data.zone, 1, 1, 1) end
        GameTooltip:AddLine(AzerothCompendium:Trans("LID_WORLDMAPWAYPOINTHINT"), 0.6, 0.6, 0.6)
        GameTooltip:Show()
    end)

    row.pin:SetScript("OnLeave", function(sel)
        SetBadgeHighlight(sel, false)
        AzerothCompendium:HideGameTooltip()
    end)

    function row:Update(entry)
        local header = entry.worldQuestHeader == true
        self.worldQuestHeader = header
        self.worldQuestGroup = entry.key
        self.icon:SetShown(not header)
        self.detail:SetShown(not header)
        self.collapseIcon:SetShown(header)
        self.name:ClearAllPoints()
        if header then
            self.worldQuestItem = nil
            self.itemID = nil
            self.link = nil
            self.pin:Hide()
            AzerothCompendium:UpdateWishlistStar(self, self.icon, nil)
            AzerothCompendium.Theme:SetCollapseIcon(self.collapseIcon, entry.collapsed)
            self.name:SetPoint("LEFT", self.collapseIcon, "RIGHT", 4, 0)
            self.name:SetPoint("RIGHT", self, "RIGHT", -8, 0)
            self.name:SetText(entry.name .. " (" .. entry.count .. ")")
            self.name:SetTextColor(1, 0.82, 0)
            return
        end

        self.name:SetPoint("TOPLEFT", self.icon, "TOPRIGHT", 8, -1)
        self.worldQuestItem = entry
        self.itemID = entry.itemID
        AzerothCompendium:UpdateWishlistStar(self, self.icon, entry.itemID)
        local name, link, quality, _, icon = AzerothCompendium:GetItemDisplay(entry.itemID)
        self.link = link
        self.icon:SetTexture(icon or 134400)
        self.name:SetText(name or entry.itemName or AzerothCompendium:Trans("LID_LOADING"))
        self.detail:SetText(format(AzerothCompendium:Trans("LID_WORLDQUESTITEMDETAIL"), entry.questName, entry.sourceText))
        local color = nil
        if quality ~= nil and ITEM_QUALITY_COLORS ~= nil then color = ITEM_QUALITY_COLORS[quality] end
        if color ~= nil then
            self.name:SetTextColor(color.r, color.g, color.b)
        else
            self.name:SetTextColor(0.6, 0.6, 0.6)
        end

        local data = entry.data
        if data.mapID ~= nil and data.x ~= nil and data.y ~= nil then
            self.pin:Show()
            self.name:SetPoint("RIGHT", self.pin, "LEFT", -8, 0)
            self.detail:SetPoint("RIGHT", self.pin, "LEFT", -8, 0)
        else
            self.pin:Hide()
            self.name:SetPoint("RIGHT", self, "RIGHT", -8, 0)
            self.detail:SetPoint("RIGHT", self, "RIGHT", -8, 0)
        end
    end
    return row
end

local function CreateTabButton(parent, label, iconInfo, onClick)
    local useNative = AzerothCompendium.useNativeSquareTab
    local button
    if useNative == nil then
        if AzerothCompendium:CheckTemplates("TabSystemButtonArtTemplate") then
            button = CreateFrame("Button", nil, parent, "TabSystemButtonArtTemplate")
            useNative = button.Icon ~= nil and button.IconMask ~= nil and button.SquareBackground ~= nil and button.SquareBackgroundActive ~= nil and button.SquareBackgroundActiveGlow ~= nil and type(button.GetIconYOffset) == "function" and type(button.SetTabSelected) == "function" and type(button.HandleRotation) == "function" and type(button.RotatedTextures) == "table" and button.Text ~= nil
            if not useNative then
                button:Hide()
                button:ClearAllPoints()
                button.acoTheme = false
                pcall(button.SetParent, button, nil)
                button = nil
            end
        else
            useNative = false
        end

        AzerothCompendium.useNativeSquareTab = useNative
    end

    if button == nil then button = CreateFrame("Button", nil, parent, useNative and "TabSystemButtonArtTemplate" or "TabSystemButtonArtTemplateFallback") end
    button:SetSize(button.Icon:GetWidth() + AzerothCompendium.ContentLayout.tabIconPadding, AzerothCompendium.ContentLayout.tabHeight)
    button:SetFrameLevel(parent:GetFrameLevel() + 4)
    button.isTabOnTop = true
    button:HandleRotation()
    button.squareMode = true
    for _, texture in ipairs(button.RotatedTextures) do
        texture:Hide()
    end

    button.chrome = CreateFrame("Frame", nil, parent)
    button.chrome:SetAllPoints(button)
    button.chrome:SetFrameLevel(parent:GetFrameLevel())
    button.chrome:EnableMouse(false)
    button.chrome:Hide()
    for _, def in ipairs({{"SquareBackground", "spellbook-Tab-Frame-C60", 1}, {"SquareBackgroundActive", "spellbook-Tab-Frame-Glow-C60", 1}, {"SquareBackgroundActiveGlow", "spellbook-Tab-Frame-glow-gradient-C60", 0},}) do
        local texture = button[def[1]]
        texture:SetParent(button.chrome)
        texture:SetDrawLayer("ARTWORK", 1)
        texture:ClearAllPoints()
        texture:SetPoint("BOTTOM", button, "BOTTOM", 0, def[3])
        TabSystemButtonArtMixinFallback.SetAtlasOrTexture(texture, def[2], true)
    end

    button.Icon:SetParent(button.chrome)
    button.Icon:SetDrawLayer("ARTWORK", 0)
    button.IconMask:SetParent(button.chrome)
    pcall(button.Icon.RemoveMaskTexture, button.Icon, button.IconMask)
    button.Icon:AddMaskTexture(button.IconMask)
    button.questIcon = iconInfo == TAB_ICONS.quests
    button.iconScale = iconInfo.scale
    button.Icon:SetTexture(iconInfo.texture)
    if iconInfo.texCoords then
        button.Icon:SetTexCoord(unpack(iconInfo.texCoords))
    else
        button.Icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    end

    if iconInfo.scale then
        button.Icon:SetSize(button.Icon:GetWidth() * iconInfo.scale, button.Icon:GetHeight() * iconInfo.scale)
        button.Icon:ClearAllPoints()
        button.Icon:SetPoint("CENTER", button, "CENTER")
    end

    button.Icon:Show()
    button.IconMask:Show()
    button.Text:Hide()
    button:SetTabSelected(false)
    button:SetScript("OnClick", onClick)
    button:SetScript("OnEnter", function(sel)
        GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
        GameTooltip:SetText(type(label) == "string" and label:find("LID_", 1, true) == 1 and AzerothCompendium:Trans(label) or label)
        GameTooltip:Show()
    end)

    button:SetScript("OnLeave", function() AzerothCompendium:HideGameTooltip() end)
    button:SetScript("OnShow", function(sel) sel.chrome:Show() end)
    button:SetScript("OnHide", function(sel) sel.chrome:Hide() end)
    return button
end

local function CreateTemplated(kind, name, parent, templates)
    for _, template in ipairs(templates) do
        local ok, frame = pcall(CreateFrame, kind, name, parent, template)
        if ok and frame ~= nil then return frame, template end
    end
    return CreateFrame(kind, name, parent), nil
end

local function GetFlavorText()
    return AzerothCompendium:GetFlavorText()
end

local function ShowFlavorMenu(owner)
    local entries = {}
    for _, choice in ipairs(AzerothCompendium:GetFlavorChoices()) do
        tinsert(entries, {
            text = choice.label,
            checked = function() return AzerothCompendium:GetFlavor() == choice.value end,
            func = function() AzerothCompendium:SetFlavor(choice.value) end
        })
    end
    AzerothCompendium:ShowContextMenu(owner, entries)
end

local function CreateFlavorControl(parent)
    if AzerothCompendium:CheckTemplates("SettingsDropdownWithButtonsTemplate") then
        local control = CreateFrame("Frame", "AzerothCompendiumFlavorControl", parent, "SettingsDropdownWithButtonsTemplate")
        control:SetPoint("LEFT", parent, "TOPLEFT", 59, -11)
        control:SetWidth(190)
        control.Dropdown:SetWidth(120)
        local function GetFlavorIndex()
            local choices = AzerothCompendium:GetFlavorChoices()
            for index, choice in ipairs(choices) do
                if choice.value == AzerothCompendium:GetFlavor() then return index, choices end
            end
            return 1, choices
        end

        local function StepFlavor(delta)
            local index, choices = GetFlavorIndex()
            local choice = choices[index + delta]
            if choice then AzerothCompendium:SetFlavor(choice.value) end
        end

        local steppers = AzerothCompendium:SetupDropdownSteppers(control, function() StepFlavor(-1) end, function() StepFlavor(1) end, true)
        control.Dropdown:SetupMenu(function(_, rootDescription)
            rootDescription:CreateTitle(AzerothCompendium:Trans("LID_FLAVOR"))
            for _, choice in ipairs(AzerothCompendium:GetFlavorChoices()) do
                rootDescription:CreateButton(choice.label, function() AzerothCompendium:SetFlavor(choice.value) end)
            end
        end)

        parent.flavorControl = control
        parent.flavorDropdown = control.Dropdown
        parent.updateFlavorSteppers = function()
            local index, choices = GetFlavorIndex()
            steppers:SetEnabled(index > 1, index < #choices)
        end

        control:HookScript("OnShow", parent.updateFlavorSteppers)
    else
        local button = CreateTemplated("Button", "AzerothCompendiumFlavorDropdown", parent, {"UIPanelButtonTemplate"})
        button:SetSize(190, 22)
        button:SetPoint("LEFT", parent, "TOPLEFT", 59, -11)
        button:SetScript("OnClick", function(sel) ShowFlavorMenu(sel) end)
        local arrow = button:CreateTexture(nil, "ARTWORK")
        arrow:SetSize(16, 16)
        arrow:SetPoint("RIGHT", button, "RIGHT", -3, 0)
        arrow:SetTexture("Interface\\Buttons\\UI-ScrollBar-ScrollDownButton-Up")
        parent.flavorDropdown = button
    end

    AzerothCompendium:SetDropdownText(parent.flavorDropdown, GetFlavorText())
    if parent.updateFlavorSteppers then parent.updateFlavorSteppers() end
end

local function SetFrameTitle(frame, text)
    if type(frame.SetTitle) == "function" then pcall(frame.SetTitle, frame, text) end
    local name = frame:GetName()
    local title = type(frame.GetTitleText) == "function" and frame:GetTitleText() or type(frame.TitleContainer) == "table" and frame.TitleContainer.TitleText or frame.TitleText or name and _G[name .. "TitleText"]
    if title == nil then
        title = frame:CreateFontString(nil, "ARTWORK", "GameFontNormal")
        title:SetPoint("TOP", frame, "TOP", 0, -6)
    end

    title:SetText(text)
    local points = {}
    for index = 1, title:GetNumPoints() do
        points[index] = {title:GetPoint(index)}
    end

    title:ClearAllPoints()
    for _, point in ipairs(points) do
        title:SetPoint(point[1], point[2], point[3], point[4], point[5] + 1)
    end
end

local function SetFramePortrait(frame, icon)
    local portrait = nil
    if type(frame.PortraitContainer) == "table" then portrait = frame.PortraitContainer.portrait end
    if type(portrait) ~= "table" and type(frame.portrait) == "table" then portrait = frame.portrait end
    if type(portrait) ~= "table" then return end
    if type(portrait.SetTexture) ~= "function" then return end
    pcall(portrait.SetTexture, portrait, icon)
end

local function AddFallbackChrome(frame)
    local background = frame:CreateTexture(nil, "BACKGROUND")
    background:SetAllPoints(frame)
    background:SetColorTexture(0.05, 0.05, 0.06, 0.94)
    local close = CreateTemplated("Button", "AzerothCompendiumCloseButton", frame, {"UIPanelCloseButton"})
    close:SetPoint("TOPRIGHT", frame, "TOPRIGHT", 0, 0)
    close:SetSize(28, 28)
    close:SetScript("OnClick", function() frame:Hide() end)
    if close.SetText and close.GetFontString and close:GetFontString() ~= nil then close:SetText("X") end
    frame.fallbackBackground = background
    frame.CloseButton = frame.CloseButton or close
end

function AzerothCompendium:ApplyCompendiumScale(frame, value)
    local left, top = frame:GetLeft(), frame:GetTop()
    local oldScale = frame:GetEffectiveScale()
    local parent = frame:GetParent() or UIParent
    local parentScale = parent:GetEffectiveScale()
    local screenScale = UIParent:GetEffectiveScale()
    local screenWidth = UIParent:GetWidth() * screenScale
    local screenHeight = UIParent:GetHeight() * screenScale
    local fit = min(screenWidth / (frame:GetWidth() * parentScale), screenHeight / (frame:GetHeight() * parentScale))
    value = min(value, floor(fit * 100 + 0.000001) / 100)
    value = max(0.01, value)
    frame:SetScale(value)
    if left ~= nil and top ~= nil then
        local scale = frame:GetEffectiveScale()
        local x = min(max(0, left * oldScale), max(0, screenWidth - frame:GetWidth() * scale))
        local y = min(max(frame:GetHeight() * scale, top * oldScale), screenHeight)
        frame:ClearAllPoints()
        frame:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", x / scale, y / scale)
    end

    AzerothCompendium:SetConfig("COMPENDIUMSCALE", value)
    if frame.SavePosition then frame:SavePosition() end
    return value
end

local function MakeResizable(frame)
    frame:SetResizable(true)
    if frame.SetResizeBounds then
        frame:SetResizeBounds(MIN_WIDTH, MIN_HEIGHT, 0, 0)
    elseif frame.SetMinResize then
        frame:SetMinResize(MIN_WIDTH, MIN_HEIGHT)
    end

    local function GetMaxSize()
        local left, top = frame:GetLeft(), frame:GetTop()
        local scale = frame:GetEffectiveScale()
        local right = UIParent:GetRight()
        if left == nil or top == nil or right == nil or scale == nil or scale <= 0 then return nil, nil end
        local screenRight = right * UIParent:GetEffectiveScale() / scale
        return max(MIN_WIDTH, screenRight - left), max(frame.minimumHeight or MIN_HEIGHT, top)
    end

    local function ApplySize(width, height)
        local maxWidth, maxHeight = GetMaxSize()
        if maxWidth then
            width = min(width, maxWidth)
            height = min(height, maxHeight)
        end

        width = floor(max(MIN_WIDTH, width) + 0.5)
        height = floor(max(frame.minimumHeight or MIN_HEIGHT, height) + 0.5)
        if width ~= floor(frame:GetWidth() + 0.5) or height ~= floor(frame:GetHeight() + 0.5) then frame:SetSize(width, height) end
    end

    local grip = CreateFrame("Button", "AzerothCompendiumResize", frame)
    grip:SetSize(16, 16)
    grip:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -4, 4)
    grip:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
    grip:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
    grip:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")
    grip:SetScript("OnEnter", function(sel)
        if sel.sizing ~= nil then return end
        GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
        GameTooltip:ClearLines()
        GameTooltip:AddDoubleLine(AzerothCompendium:Trans("LID_LEFTCLICK"), AzerothCompendium:Trans("LID_RESIZEWINDOW"), 1, 0.82, 0, 1, 1, 1)
        GameTooltip:AddDoubleLine((SHIFT_KEY_TEXT or "Shift") .. " + " .. AzerothCompendium:Trans("LID_LEFTCLICK"), AzerothCompendium:Trans("LID_SCALE"), 1, 0.82, 0, 1, 1, 1)
        GameTooltip:AddDoubleLine(AzerothCompendium:Trans("LID_RIGHTCLICK"), AzerothCompendium:Trans("LID_RESETSIZEANDSCALE"), 1, 0.82, 0, 1, 1, 1)
        GameTooltip:Show()
    end)
    grip:SetScript("OnLeave", function(sel) if sel.sizing == nil and GameTooltip:IsOwned(sel) then GameTooltip:Hide() end end)
    grip:SetScript("OnMouseDown", function(sel, button)
        if button == "RightButton" then
            sel.sizing = nil
            local left, top = frame:GetLeft(), frame:GetTop()
            local effective = frame:GetEffectiveScale()
            frame:SetScale(1)
            frame:SetSize(WIDTH, HEIGHT)
            if left ~= nil and top ~= nil then
                frame:ClearAllPoints()
                frame:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", left * effective / frame:GetEffectiveScale(), top * effective / frame:GetEffectiveScale())
            end

            AzerothCompendium:ApplyCompendiumScale(frame, 1)
            AzerothCompendium:SetConfig("COMPENDIUMWIDTH", WIDTH)
            AzerothCompendium:SetConfig("COMPENDIUMHEIGHT", HEIGHT)
            AzerothCompendium:SyncSettingsScale()
            if frame.SavePosition then frame:SavePosition() end
            return
        end

        if button ~= "LeftButton" then return end
        local left, top = frame:GetLeft(), frame:GetTop()
        if left == nil or top == nil then return end
        frame:ClearAllPoints()
        frame:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", left, top)
        local x, y = GetCursorPosition()
        local scale = frame:GetEffectiveScale()
        sel.sizing = {
            x = x / scale,
            y = y / scale,
            w = frame:GetWidth(),
            h = frame:GetHeight(),
            scaling = IsShiftKeyDown(),
            startScale = frame:GetScale(),
            effectiveScale = scale,
            left = left * scale,
            top = top * scale,
        }
        AzerothCompendium.liveResizing = true
        if GameTooltip:IsOwned(sel) then GameTooltip:Hide() end
        sel:SetScript("OnUpdate", sel.OnSizingUpdate)
    end)

    local function StopSizing(sel)
        sel:SetScript("OnUpdate", nil)
        AzerothCompendium.liveResizing = nil
        if sel.sizing == nil then return end
        sel.sizing = nil
        AzerothCompendium:SetConfig("COMPENDIUMSCALE", frame:GetScale())
        AzerothCompendium:SyncSettingsScale()
        AzerothCompendium:SetConfig("COMPENDIUMWIDTH", floor(frame:GetWidth() + 0.5))
        AzerothCompendium:SetConfig("COMPENDIUMHEIGHT", floor(frame:GetHeight() + 0.5))
        if frame.SavePosition then frame:SavePosition() end
    end

    grip:SetScript("OnMouseUp", StopSizing)
    grip:SetScript("OnHide", StopSizing)
    function grip.OnSizingUpdate(sel)
        local sizing = sel.sizing
        if sizing == nil then
            sel:SetScript("OnUpdate", nil)
            return
        end
        if IsMouseButtonDown and not IsMouseButtonDown("LeftButton") then
            StopSizing(sel)
            return
        end

        local x, y = GetCursorPosition()
        if sizing.scaling then
            local w, h = sizing.w * sizing.effectiveScale, sizing.h * sizing.effectiveScale
            local dx, dy = x - sizing.x * sizing.effectiveScale, y - sizing.y * sizing.effectiveScale
            local value = sizing.startScale * (1 + (dx * w - dy * h) / (w * w + h * h))
            value = min(SCALE_MAX, max(SCALE_MIN, floor(value / SCALE_STEP + 0.5) * SCALE_STEP))
            if value ~= frame:GetScale() then
                AzerothCompendium:ApplyCompendiumScale(frame, value)
            end

            return
        end

        local scale = frame:GetEffectiveScale()
        ApplySize(sizing.w + x / scale - sizing.x, sizing.h + sizing.y - y / scale)
    end

    frame:HookScript("OnShow", function() ApplySize(frame:GetWidth(), frame:GetHeight()) end)
    frame.resizeGrip = grip
end

local function CreateSideTab(parent, label, icon, onClick)
    local useNative = AzerothCompendium.useNativeSideTab
    local tab
    if useNative == nil then
        if AzerothCompendium:CheckTemplates("LargeSideTabButtonTemplate") then
            tab = CreateFrame("Frame", nil, parent, "LargeSideTabButtonTemplate")
            useNative = tab.Icon ~= nil and tab.Background ~= nil and tab.SelectedTexture ~= nil and type(tab.SetFillToInterior) == "function" and type(tab.SetCustomOnMouseUpHandler) == "function" and type(tab.SetChecked) == "function"
            if not useNative then
                tab:Hide()
                tab:ClearAllPoints()
                tab.acoTheme = false
                pcall(tab.SetParent, tab, nil)
                tab = nil
            end
        else
            useNative = false
        end

        AzerothCompendium.useNativeSideTab = useNative
    end

    if tab == nil then tab = CreateFrame("Frame", nil, parent, useNative and "LargeSideTabButtonTemplate" or "LargeSideTabButtonTemplateFallback") end
    tab.Icon:SetTexture(icon)
    tab:SetFillToInterior(true)
    AzerothCompendium:OnLanguage(function()
        tab.tooltip = AzerothCompendium:TryTrans(label)
        tab.tooltipText = tab.tooltip
    end)

    tab:SetScript("OnEnter", function(sel)
        GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
        GameTooltip:SetText(AzerothCompendium:GetCompendiumTooltipLabel(sel.tooltip))
        GameTooltip:Show()
    end)

    tab:SetScript("OnLeave", function() AzerothCompendium:HideGameTooltip() end)
    tab:EnableMouse(true)
    tab.OpenDashboardTarget = onClick
    tab:SetCustomOnMouseUpHandler(function(_, button, upInside) if button == "LeftButton" and upInside then onClick() end end)
    return tab
end

AzerothCompendiumAPI = AzerothCompendiumAPI or {}
AzerothCompendiumAPI.AddContentBorder = AddContentBorder
AzerothCompendium.ModuleTabs = {}
function AzerothCompendiumAPI.CreateContentTab(parent, label, icon, onClick)
    return CreateTabButton(parent, label, {
        texture = icon
    }, onClick)
end

function AzerothCompendiumAPI.PositionContentTab(tab, content, previous)
    local panels = compendium and compendium.modulePanels
    local trainer = panels and (content == panels["TrainerSpells:class"] or content == panels["TrainerSpells:professions"])
    AzerothCompendium:AnchorContentTab(tab, content, previous, trainer and 20 or nil)
end

AzerothCompendium.HeaderSliders = {}
function AzerothCompendium:HasHeaderSlider()
    for slider in pairs(self.HeaderSliders) do
        local region = slider
        while region and region ~= compendium and region:IsShown() do
            region = region:GetParent()
        end

        if region == compendium then return true end
    end
    return false
end

function AzerothCompendiumAPI.PositionHeaderSlider(slider)
    AzerothCompendium.HeaderSliders[slider] = true
    AzerothCompendium:AddLayout(slider, function(modern)
        local scale = slider:GetScale()
        slider:ClearAllPoints()
        local layout = AzerothCompendium.ContentLayout
        if modern then
            layout = AzerothCompendium.ContentLayoutModern
            slider:SetPoint("LEFT", compendium, "TOPLEFT", layout.railLeft / scale + 50, layout.headerY / scale)
        else
            slider:SetPoint("LEFT", compendium, "TOPLEFT", layout.left / scale + 50, -(layout.searchTop + layout.searchHeight / 2) / scale)
        end

        slider:SetWidth(168 / scale)
    end)
end

function AzerothCompendium:UpdateMinimumHeight()
    if not compendium or not compendium.kindTabs then return end
    local firstHeight, firstCount, secondHeight, secondCount = 0, 0, 0, 0
    for _, tab in pairs(compendium.kindTabs) do
        if tab:IsShown() then
            firstHeight = firstHeight + tab:GetHeight()
            firstCount = firstCount + 1
        end
    end

    for _, entry in ipairs(self.ModuleTabs) do
        local tab = compendium.moduleTabs and compendium.moduleTabs[entry.id]
        if tab and tab:IsShown() then
            if entry.insertBefore == "wishlist" then
                firstHeight = firstHeight + tab:GetHeight()
                firstCount = firstCount + 1
            else
                secondHeight = secondHeight + tab:GetHeight()
                secondCount = secondCount + 1
            end
        end
    end

    firstHeight = firstHeight + max(0, firstCount - 1) * SIDE_TAB_GAP
    secondHeight = secondHeight + max(0, secondCount - 1) * SIDE_TAB_GAP
    local modern = self.Theme:IsModern()
    local layout = self:GetContentLayout()
    local sideTop = modern and layout.sideTop or SIDE_TAB_TOP
    if modern then
        firstHeight = firstHeight + secondHeight + (secondCount > 0 and SIDE_TAB_GAP or 0)
        secondHeight = 0
    end

    local availableHeight = max(1, compendium:GetHeight() - sideTop - layout.bottom)
    local scale = min(1, availableHeight / max(1, firstHeight, secondHeight))
    if modern then
        local right = floor(layout.sideRight + 58 * scale + 0.5)
        if layout.right ~= right then
            layout.right = right
            for _, apply in pairs(self.LayoutEntries) do
                apply(true)
            end
        end
    end

    for _, tab in pairs(compendium.kindTabs) do
        tab:SetScale(scale)
    end

    for _, tab in pairs(compendium.moduleTabs or {}) do
        tab:SetScale(scale)
    end

    self:LayoutSideTabs(modern, layout, scale, sideTop)
    compendium.minimumHeight = MIN_HEIGHT
    if compendium.SetResizeBounds then
        compendium:SetResizeBounds(MIN_WIDTH, compendium.minimumHeight, 0, 0)
    elseif compendium.SetMinResize then
        compendium:SetMinResize(MIN_WIDTH, compendium.minimumHeight)
    end

    if compendium:GetHeight() < compendium.minimumHeight then compendium:SetHeight(compendium.minimumHeight) end
end

local function FindSideTabIndex(order, id)
    for index, value in ipairs(order) do
        if value == id then return index end
    end

    return nil
end

function AzerothCompendium:GetSideTabOrder()
    local defaults = {}
    for _, kind in ipairs(self.KindTabOrder) do
        if kind == "allitems" then
            local known = {}
            for _, id in ipairs({"LibraryBooks", "TrainerSpells:professions", "TrainerSpells:class", "NextInSlot"}) do
                if id ~= "LibraryBooks" or self.Library then
                    known[id] = true
                    tinsert(defaults, id)
                end
            end

            for _, entry in ipairs(self.ModuleTabs) do
                if entry.insertBefore == "wishlist" and not known[entry.id] then tinsert(defaults, entry.id) end
            end
        end

        if kind ~= "dashboard" and kind ~= "settings" then tinsert(defaults, kind) end
    end

    local order, seen = {}, {}
    local saved = self:GetConfig("TABORDER", nil)
    for _, id in ipairs(type(saved) == "table" and saved or {}) do
        if type(id) == "string" and id ~= "dashboard" and id ~= "settings" and not seen[id] then
            seen[id] = true
            tinsert(order, id)
        end
    end

    for index, id in ipairs(defaults) do
        if not seen[id] then
            local position = 1
            for previous = index - 1, 1, -1 do
                local found = FindSideTabIndex(order, defaults[previous])
                if found then
                    position = found + 1
                    break
                end
            end

            tinsert(order, position, id)
            seen[id] = true
        end
    end

    return order
end

function AzerothCompendium:MoveSideTab(id, delta, movable)
    local order = self:GetSideTabOrder()
    local from = FindSideTabIndex(order, id)
    if from == nil then return false end
    local to = from + delta
    while order[to] ~= nil and movable ~= nil and not movable[order[to]] do
        to = to + delta
    end

    if order[to] == nil then return false end
    order[from], order[to] = order[to], order[from]
    self:SetConfig("TABORDER", order)
    if compendium ~= nil and compendium.kindTabs ~= nil then self:UpdateMinimumHeight() end

    return true
end

function AzerothCompendium:LayoutSideTabs(modern, layout, scale, sideTop)
    local tabs = compendium.kindTabs
    local column, extra = {tabs.dashboard}, {}
    local columnModules = {}
    for _, entry in ipairs(self.ModuleTabs) do
        if entry.insertBefore == "wishlist" then columnModules[entry.id] = true end
    end

    for _, id in ipairs(self:GetSideTabOrder()) do
        local tab = tabs[id] or columnModules[id] and compendium.moduleTabs and compendium.moduleTabs[id]
        if tab then tinsert(column, tab) end
    end

    tinsert(column, tabs.settings)

    for _, entry in ipairs(self.ModuleTabs) do
        local tab = compendium.moduleTabs and compendium.moduleTabs[entry.id]
        if tab and entry.insertBefore ~= "wishlist" then tinsert(modern and column or extra, tab) end
    end

    local previous, first, second = nil, nil, nil
    for _, tab in ipairs(column) do
        if tab:IsShown() then
            tab:ClearAllPoints()
            if previous == nil then
                if modern then
                    tab:SetPoint("TOPRIGHT", compendium, "TOPRIGHT", -layout.sideRight / scale, -sideTop / scale)
                else
                    tab:SetPoint("TOPLEFT", compendium, "TOPRIGHT", -2 / scale, -SIDE_TAB_TOP / scale)
                end

                first = tab
            else
                tab:SetPoint("TOPLEFT", previous, "BOTTOMLEFT", 0, -SIDE_TAB_GAP)
                second = second or tab
            end

            previous = tab
        end
    end

    local anchor = tabs.dungeon:IsShown() and tabs.dungeon or second or first
    previous = nil
    for _, tab in ipairs(extra) do
        tab:ClearAllPoints()
        if previous == nil then
            tab:SetPoint("TOPLEFT", anchor, "TOPRIGHT", 4, 0)
        else
            tab:SetPoint("TOPLEFT", previous, "BOTTOMLEFT", 0, -SIDE_TAB_GAP)
        end

        previous = tab
    end
end

function AzerothCompendium:RefreshModuleTabs()
    if compendium == nil or compendium.kindTabs == nil then return end
    compendium.moduleTabs = compendium.moduleTabs or {}
    for _, entry in ipairs(self.ModuleTabs) do
        local tab = compendium.moduleTabs[entry.id]
        if tab == nil then
            tab = CreateSideTab(compendium, entry.id, entry.icon, function()
                if entry.createPanel then
                    listKind = entry.id
                    UpdateKindTabs()
                    AzerothCompendium:RefreshModuleView()
                else
                    entry.onClick()
                    compendium.moduleTabs[entry.id]:SetChecked(false)
                end
            end)

            tab:SetScript("OnEnter", function(sel)
                GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
                GameTooltip:SetText(type(entry.label) == "function" and entry.label() or entry.label)
                GameTooltip:Show()
            end)

            compendium.moduleTabs[entry.id] = tab
        end

        tab.Icon:SetTexture(entry.icon)
    end

    UpdateKindTabs()
end

AzerothCompendium.TrainerSpellsTabSettings = {
    ["TrainerSpells:class"] = "TRAINERSPELLS_COMPENDIUM_CLASS",
    ["TrainerSpells:professions"] = "TRAINERSPELLS_COMPENDIUM_PROFESSIONS",
    ["NextInSlot"] = "NEXTINSLOT_COMPENDIUM_TAB"
}

function AzerothCompendium:IsModuleTabEnabled(id)
    local key = self.TrainerSpellsTabSettings[id]
    return key == nil or self:GetConfig(key, true) ~= false
end

function AzerothCompendium:RemoveModuleTab(id)
    for index, entry in ipairs(self.ModuleTabs) do
        if entry.id == id then
            tremove(self.ModuleTabs, index)
            if compendium ~= nil then
                if compendium.moduleTabs and compendium.moduleTabs[id] then
                    compendium.moduleTabs[id]:Hide()
                    compendium.moduleTabs[id] = nil
                end

                if compendium.modulePanels and compendium.modulePanels[id] then
                    compendium.modulePanels[id]:Hide()
                    compendium.removedModulePanels = compendium.removedModulePanels or {}
                    compendium.removedModulePanels[id] = {panel = compendium.modulePanels[id], placeholder = entry.placeholder}
                    compendium.modulePanels[id] = nil
                end

                if listKind == id and compendium.kindTabs and compendium.kindTabs.dungeon then compendium.kindTabs.dungeon:Click() end
            end

            self:RefreshModuleTabs()
            return true
        end
    end

    return false
end

function AzerothCompendium:OnTrainerSpellsTabSettingChanged(key, value)
    for id, settingKey in pairs(self.TrainerSpellsTabSettings) do
        if settingKey == key then
            if value == false then
                self:RemoveModuleTab(id)
            elseif id == "NextInSlot" then
                self:RegisterNextInSlotPlaceholder()
            else
                self:RegisterTrainerSpellsPlaceholders()
            end
        end
    end

    local checkbox = self.TrainerSpellsTabCheckboxes and self.TrainerSpellsTabCheckboxes[key]
    if checkbox and checkbox.SetChecked then checkbox:SetChecked(value ~= false) end
end

function AzerothCompendium:SetTrainerSpellsTabSetting(key, value)
    self:SetConfig(key, value)
    self:SetSharedSetting(key, value)
    self:OnTrainerSpellsTabSettingChanged(key, value)
end

AzerothCompendium:RegisterSharedSettings({
    ["keys"] = {"TRAINERSPELLS_COMPENDIUM_CLASS", "TRAINERSPELLS_COMPENDIUM_PROFESSIONS", "NEXTINSLOT_COMPENDIUM_TAB"},
    ["getDB"] = function() return ACOTAB end,
    ["get"] = function(key) return AzerothCompendium:GetConfig(key, true) ~= false end,
    ["set"] = function(key, value) AzerothCompendium:SetConfig(key, value) end,
    ["onChange"] = function(key, value) AzerothCompendium:OnTrainerSpellsTabSettingChanged(key, value) end,
})

function AzerothCompendiumAPI.UnregisterTab(id)
    if type(id) ~= "string" or id == "MapUtils" then return false end
    return AzerothCompendium:RemoveModuleTab(id)
end

function AzerothCompendiumAPI.RegisterPageText(frame)
    AzerothCompendium.Theme.PageText:Register(frame)
end

function AzerothCompendiumAPI.RegisterTab(id, definition)
    if id == "MapUtils" then return false end
    if type(id) ~= "string" or id == "" or type(definition) ~= "table" then return false end
    if not AzerothCompendium:IsModuleTabEnabled(id) then
        AzerothCompendium:RemoveModuleTab(id)
        return false
    end
    if (type(definition.onClick) ~= "function" and type(definition.createPanel) ~= "function") or definition.icon == nil then return false end
    if type(definition.label) ~= "string" and type(definition.label) ~= "function" then return false end
    for _, entry in ipairs(AzerothCompendium.ModuleTabs) do
        if entry.id == id then
            if entry.placeholder and compendium and compendium.modulePanels and compendium.modulePanels[id] then
                compendium.modulePanels[id]:Hide()
                compendium.modulePanels[id] = nil
            end

            entry.placeholder = definition.placeholder
            entry.label = definition.label
            entry.icon = definition.icon
            entry.onClick = definition.onClick
            entry.createPanel = definition.createPanel
            entry.insertBefore = definition.insertBefore
            AzerothCompendium:RefreshModuleTabs()
            if listKind == id then AzerothCompendium:RefreshModuleView() end
            return true
        end
    end

    local removed = compendium and compendium.removedModulePanels and compendium.removedModulePanels[id]
    if removed then
        compendium.removedModulePanels[id] = nil
        if (removed.placeholder and true or false) == (definition.placeholder and true or false) then
            compendium.modulePanels = compendium.modulePanels or {}
            compendium.modulePanels[id] = removed.panel
        end
    end

    table.insert(AzerothCompendium.ModuleTabs, {
        id = id,
        placeholder = definition.placeholder,
        label = definition.label,
        icon = definition.icon,
        onClick = definition.onClick,
        createPanel = definition.createPanel,
        insertBefore = definition.insertBefore
    })

    AzerothCompendium:RefreshModuleTabs()
    return true
end

local function CreateModelFrame(parent)
    local frame = nil
    for _, kind in ipairs({"PlayerModel", "DressUpModel", "CinematicModel", "Model"}) do
        local ok, created = pcall(CreateFrame, kind, "AzerothCompendiumModel", parent)
        if ok and created ~= nil then
            frame = created
            break
        end
    end

    if frame == nil then return nil end
    frame.rotation = MODEL_START_ROTATION
    frame.zoom = 1
    function frame:ApplyCamera()
        if self.RefreshCamera then pcall(self.RefreshCamera, self) end
        if self.SetCamDistanceScale then pcall(self.SetCamDistanceScale, self, self.zoom or 1) end
        if self.SetRotation then pcall(self.SetRotation, self, self.rotation or 0) end
    end

    pcall(frame.SetScript, frame, "OnModelLoaded", function(sel) sel:ApplyCamera() end)
    frame:SetScript("OnSizeChanged", function(sel) sel:ApplyCamera() end)
    frame:EnableMouse(true)
    frame:EnableMouseWheel(true)
    frame:SetScript("OnMouseDown", function(sel, button)
        if button ~= "LeftButton" then return end
        sel.dragging = true
        sel.cursorX = GetCursorPosition()
        sel:SetScript("OnUpdate", sel.OnRotateUpdate)
    end)

    local function StopRotating(sel)
        sel.dragging = false
        sel:SetScript("OnUpdate", nil)
    end

    frame:SetScript("OnMouseUp", StopRotating)
    frame:SetScript("OnHide", StopRotating)
    function frame.OnRotateUpdate(sel)
        if not sel.dragging then
            StopRotating(sel)
            return
        end

        local x = GetCursorPosition()
        local last = sel.cursorX or x
        sel.cursorX = x
        sel.rotation = (sel.rotation or 0) + (x - last) / 60
        if sel.SetRotation then pcall(sel.SetRotation, sel, sel.rotation) end
    end

    frame:SetScript("OnMouseWheel", function(sel, delta)
        sel.zoom = min(MODEL_ZOOM_MAX, max(MODEL_ZOOM_MIN, (sel.zoom or 1) - delta * 0.15))
        if sel.SetCamDistanceScale then pcall(sel.SetCamDistanceScale, sel, sel.zoom) end
    end)
    return frame
end

local function NormalizeScale(value)
    value = tonumber(value) or 1
    return min(SCALE_MAX, max(SCALE_MIN, floor(value / SCALE_STEP + 0.5) * SCALE_STEP))
end

function AzerothCompendium:CreateCompendiumDialog(name, title)
    local frame, template = CreateTemplated("Frame", name, UIParent, {"ButtonFrameTemplate", "PortraitFrameTemplate", "BasicFrameTemplateWithInset"})
    if template == nil then AddFallbackChrome(frame) end
    if frame.CloseButton then frame.CloseButton:SetScript("OnClick", function() frame:Hide() end) end
    if type(frame.Inset) == "table" and type(frame.Inset.Bg) == "table" then frame.Inset.Bg:SetAlpha(0.6) end
    SetFramePortrait(frame, self:GetIcon())
    SetFrameTitle(frame, title)
    frame:SetScale(NormalizeScale(self:GetConfig("COMPENDIUMSCALE", 1)))
    frame:SetToplevel(true)
    frame:SetClampedToScreen(true)
    frame:EnableMouse(true)
    self.Theme:RegisterRoot(frame)
    return frame
end

AzerothCompendium.WidgetLayers = {
    quest = 1,
    tracker = 2,
    map = 3,
}

function AzerothCompendium:ApplyWidgetLayer(frame, layer)
    local index = self.WidgetLayers[layer] or 1
    frame:SetFrameStrata("MEDIUM")
    frame:SetFrameLevel(200 + index * 100)
end

function AzerothCompendium:GetWidgetAlpha(key, default)
    local value = tonumber(self:GetConfig(key, default))
    if value == nil then return default end

    return min(1, max(0, value))
end

function AzerothCompendium:SetWidgetAlpha(key, value, default)
    value = tonumber(value) or default
    value = floor(min(1, max(0, value)) * 100 + 0.5) / 100
    self:SetConfig(key, value)

    return value
end

function AzerothCompendium:FadeThemedRegion(owner, region, alpha)
    if region == nil or region.SetAlpha == nil then return end
    local record = owner.acoTheme
    local base = record and record.alpha and record.alpha[region]
    if base ~= nil then
        region:SetAlpha(self.Theme:IsModern() and 0 or base * alpha)
    else
        region:SetAlpha(alpha)
    end
end

function AzerothCompendium:FadePanelBackgrounds(frame, alpha, depth)
    if depth > 6 then return end
    if frame.contentBackground then
        self:FadeThemedRegion(frame, frame.contentBackground, alpha)
        if frame.border and frame.border.GetObjectType and frame.border:GetObjectType() == "Texture" then self:FadeThemedRegion(frame, frame.border, alpha) end
        local record = frame.acoTheme
        for _, piece in ipairs(record and record.show or {}) do
            if piece.GetDrawLayer and piece:GetDrawLayer() == "BACKGROUND" then piece:SetAlpha(alpha) end
        end
    end

    for _, child in ipairs({frame:GetChildren()}) do
        self:FadePanelBackgrounds(child, alpha, depth + 1)
    end
end

function AzerothCompendium:ApplyWindowBackgroundAlpha(frame, alpha, textures)
    if frame == nil then return end
    frame.acoBgAlpha = alpha
    frame.acoBgTextures = textures
    if self.FadedWindows == nil then
        self.FadedWindows = {}
        if hooksecurefunc and self.Theme and self.Theme.Refresh then
            hooksecurefunc(self.Theme, "Refresh", function()
                for faded in pairs(AzerothCompendium.FadedWindows) do
                    AzerothCompendium:ApplyWindowBackgroundAlpha(faded, faded.acoBgAlpha, faded.acoBgTextures)
                end
            end)
        end
    end

    self.FadedWindows[frame] = true
    if frame.SetIgnoreParentAlpha then
        frame:SetAlpha(alpha)
        for _, child in ipairs({frame:GetChildren()}) do
            if child ~= frame.NineSlice and child.SetIgnoreParentAlpha then child:SetIgnoreParentAlpha(true) end
        end

        for _, region in ipairs({frame:GetRegions()}) do
            if region.SetIgnoreParentAlpha then
                local layer = region.GetDrawLayer and region:GetDrawLayer()
                local chrome = region:GetObjectType() == "Texture" and (layer == "BACKGROUND" or layer == "BORDER")
                region:SetIgnoreParentAlpha(not chrome)
            end
        end
    else
        if frame.NineSlice then frame.NineSlice:SetAlpha(alpha) end
        self:FadeThemedRegion(frame, frame.Bg, alpha)
    end

    self:FadePanelBackgrounds(frame, alpha, 0)
    for _, texture in ipairs(textures or {}) do
        texture:SetAlpha(alpha)
    end
end

function AzerothCompendium:CreateWidgetSettingsButton(frame, onClick)
    local button = CreateFrame("Button", nil, frame)
    button:SetSize(16, 16)
    button:SetFrameLevel(frame:GetFrameLevel() + 30)
    button.icon = button:CreateTexture(nil, "ARTWORK")
    button.icon:SetAllPoints()
    if C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo("QuestLog-icon-setting") then
        button.icon:SetAtlas("QuestLog-icon-setting")
    else
        button.icon:SetTexture("Interface\\Buttons\\UI-OptionsButton")
    end

    button:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
    button:SetScript("OnClick", onClick)
    button:SetScript("OnEnter", function(sel)
        GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
        GameTooltip:SetText(AzerothCompendium:Trans("LID_SETTINGS"))
        GameTooltip:Show()
    end)

    button:SetScript("OnLeave", function() AzerothCompendium:HideGameTooltip() end)

    return button
end

function AzerothCompendium:CreateAlphaPopover(getAlpha, setAlpha, getAnchor, extraRows)
    local pop = CreateFrame("Frame", nil, UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
    local rowDefs = {
        {
            ["label"] = "LID_QW_BGALPHA",
            ["min"] = 0,
            ["max"] = 100,
            ["get"] = function() return getAlpha() * 100 end,
            ["set"] = function(value) setAlpha(value / 100) end,
        },
    }

    if type(extraRows) == "table" then
        for i = 1, #extraRows do
            rowDefs[#rowDefs + 1] = extraRows[i]
        end
    end

    local totalH = 16
    for i = 1, #rowDefs do
        totalH = totalH + (rowDefs[i].type == "checkbox" and 34 or 60)
    end

    pop:SetSize(220, totalH)
    pop:SetFrameStrata("DIALOG")
    pop:SetClampedToScreen(true)
    pop:EnableMouse(true)
    if pop.SetBackdrop then
        pop:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8X8",
            edgeFile = "Interface\\Buttons\\WHITE8X8",
            edgeSize = 1,
        })
        pop:SetBackdropColor(0.08, 0.09, 0.11, 0.96)
        pop:SetBackdropBorderColor(0.32, 0.34, 0.38, 1)
    else
        local bg = pop:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints()
        bg:SetColorTexture(0.08, 0.09, 0.11, 0.96)
    end

    local function BuildRow(def, top)
        local row = {
            ["def"] = def,
        }

        if def.type == "checkbox" then
            local cb = CreateFrame("CheckButton", nil, pop, "UICheckButtonTemplate")
            cb:SetSize(22, 22)
            cb:SetPoint("TOPLEFT", pop, "TOPLEFT", 10, -(top + 2))
            if cb.SetHitRectInsets then cb:SetHitRectInsets(0, -176, 0, 0) end
            row.label = pop:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            row.label:SetPoint("LEFT", cb, "RIGHT", 4, 0)
            row.label:SetPoint("RIGHT", pop, "RIGHT", -12, 0)
            row.label:SetJustifyH("LEFT")
            row.label:SetWordWrap(true)
            cb:SetScript("OnClick", function(sel)
                if pop.updating then return end
                def.set(sel:GetChecked() == true)
            end)
            if def.tooltip ~= nil then
                cb:SetScript("OnEnter", function(sel)
                    GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
                    GameTooltip:SetText(AzerothCompendium:Trans(def.label))
                    GameTooltip:AddLine(AzerothCompendium:Trans(def.tooltip), 1, 1, 1, true)
                    GameTooltip:Show()
                end)
                cb:SetScript("OnLeave", function() GameTooltip:Hide() end)
            end
            row.checkbox = cb
            row.Refresh = function()
                pop.updating = true
                row.label:SetText(AzerothCompendium:Trans(def.label))
                cb:SetChecked(def.get() == true)
                pop.updating = nil
            end

            return row
        end

        local minV, maxV = def.min or 0, def.max or 100
        local wheelStep = def.wheelStep or 5
        row.label = pop:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        row.label:SetPoint("TOPLEFT", pop, "TOPLEFT", 12, -top)
        row.label:SetJustifyH("LEFT")
        row.valueText = pop:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        row.valueText:SetPoint("TOPRIGHT", pop, "TOPRIGHT", -12, -top)
        row.valueText:SetJustifyH("RIGHT")
        local function UpdateValueText(pct)
            row.valueText:SetText(format("%d%%", floor(pct + 0.5)))
        end

        local ok, slider = pcall(CreateFrame, "Frame", nil, pop, "MinimalSliderWithSteppersTemplate")
        if ok and slider and type(slider.Init) == "function" and type(slider.RegisterCallback) == "function" and slider.Slider then
            slider:SetPoint("TOPLEFT", pop, "TOPLEFT", 10, -(top + 22))
            slider:SetPoint("TOPRIGHT", pop, "TOPRIGHT", -10, -(top + 22))
            slider:SetHeight(24)
            slider:Init(floor(def.get() + 0.5), minV, maxV, maxV - minV, {})
            slider:RegisterCallback("OnValueChanged", function(_, value)
                if pop.updating then return end
                UpdateValueText(value)
                def.set(value)
            end, pop)

            slider:EnableMouseWheel(true)
            slider:SetScript("OnMouseWheel", function(sel, delta)
                local cur = sel.Slider:GetValue() or minV
                sel.Slider:SetValue(min(maxV, max(minV, cur + delta * wheelStep)))
            end)

            row.SetPercent = function(pct)
                pop.updating = true
                if slider.SetValue then
                    slider:SetValue(pct)
                elseif slider.Slider then
                    slider.Slider:SetValue(pct)
                end

                UpdateValueText(pct)
                pop.updating = nil
            end
        else
            slider = CreateFrame("Slider", nil, pop, self:CheckTemplates("OptionsSliderTemplate") and "OptionsSliderTemplate" or nil)
            slider:SetPoint("TOPLEFT", pop, "TOPLEFT", 14, -(top + 28))
            slider:SetPoint("TOPRIGHT", pop, "TOPRIGHT", -14, -(top + 28))
            slider:SetHeight(18)
            slider:SetOrientation("HORIZONTAL")
            slider:SetMinMaxValues(minV, maxV)
            slider:SetValueStep(1)
            if slider.SetObeyStepOnDrag then slider:SetObeyStepOnDrag(true) end
            if slider.Low then slider.Low:SetText("") end
            if slider.High then slider.High:SetText("") end
            if slider.Text then slider.Text:SetText("") end
            slider:SetScript("OnValueChanged", function(_, value)
                if pop.updating then return end
                UpdateValueText(value)
                def.set(value)
            end)

            row.SetPercent = function(pct)
                pop.updating = true
                slider:SetValue(pct)
                UpdateValueText(pct)
                pop.updating = nil
            end
        end

        row.slider = slider
        row.Refresh = function()
            row.label:SetText(AzerothCompendium:Trans(def.label))
            row.SetPercent(floor(def.get() + 0.5))
        end

        return row
    end

    pop.rows = {}
    local rowTop = 12
    for i = 1, #rowDefs do
        pop.rows[i] = BuildRow(rowDefs[i], rowTop)
        rowTop = rowTop + (rowDefs[i].type == "checkbox" and 34 or 60)
    end

    pop.label = pop.rows[1].label
    pop.valueText = pop.rows[1].valueText
    pop.slider = pop.rows[1].slider
    pop.SetSliderPercent = pop.rows[1].SetPercent
    pop:SetScript("OnEvent", function(sel, event, button)
        if event == "GLOBAL_MOUSE_DOWN" and button == "LeftButton" and sel:IsShown() then
            if sel:IsMouseOver() then return end
            local anchor = getAnchor()
            if anchor and anchor:IsMouseOver() then return end
            sel:Hide()
        end
    end)

    pop:SetScript("OnShow", function(sel)
        pcall(sel.RegisterEvent, sel, "GLOBAL_MOUSE_DOWN")
    end)

    pop:SetScript("OnHide", function(sel)
        pcall(sel.UnregisterEvent, sel, "GLOBAL_MOUSE_DOWN")
    end)

    pop.Toggle = function()
        local anchor = getAnchor()
        if anchor == nil then return end
        if pop:IsShown() then
            pop:Hide()

            return
        end

        for i = 1, #pop.rows do
            pop.rows[i].Refresh()
        end

        pop:ClearAllPoints()
        pop:SetPoint("TOPRIGHT", anchor, "BOTTOMRIGHT", 0, -6)
        pop:Show()
    end

    pop:Hide()
    pop.acoTheme = {}
    if self.Theme and self.Theme.RegisterRoot then self.Theme:RegisterRoot(pop) end

    return pop
end

AzerothCompendium.SharedUI = {
    CreateScroller = CreateScroller,
    AddContentBorder = AddContentBorder,
    SetFrameTitle = SetFrameTitle,
}

local function CreateSettingsPanel()
    local panel = CreateFrame("Frame", nil, compendium)
    AddContentBorder(panel)
    panel.acoBlackNormal = true
    AzerothCompendium:AnchorContent(panel)
    panel:Hide()
    compendium.settingsPanel = panel
    local flavor = compendium.flavorControl or compendium.flavorDropdown
    if flavor ~= nil then flavor:Hide() end
    panel:HookScript("OnShow", function(sel)
        if sel.acoBuilt then return end
        sel.acoBuilt = true
        AzerothCompendium:CreateCompendiumSettings(sel, compendium)
        if AzerothCompendium.Theme and AzerothCompendium.Theme.QueueRefresh then AzerothCompendium.Theme:QueueRefresh() end
    end)
end

local function SetSpecialMode(mode)
    if compendium == nil then return end
    local enabled = mode ~= nil
    compendium.foreverNotice.active = false
    compendium.foreverNotice:Hide()
    compendium.search:SetShown(mode ~= "allitems" and mode ~= "settings")
    compendium.searchLabel:SetShown(mode ~= "allitems" and mode ~= "settings")
    if compendium.overview then compendium.overview:Hide() end
    if enabled then compendium.overviewActive = false end
    if compendium.instancePopup then compendium.instancePopup:Hide() end
    local regular = {}
    for _, key in ipairs({"instanceControl", "factionToggle", "bossTitle", "bosses", "questTree", "detailQuestTree", "mapView", "mapLevel", "loot", "spells", "model", "detailCount", "detailTitle", "classFilter", "classFilterLabel", "lootQuality", "professionFilter", "lowChanceFilter", "transmogFilter", "empty"}) do
        if compendium[key] then tinsert(regular, compendium[key]) end
    end
    for _, tab in pairs(compendium.detailTabs or {}) do
        tinsert(regular, tab)
    end

    for _, tab in pairs(compendium.middleTabs or {}) do
        tinsert(regular, tab)
    end

    if compendium.lfgTab and enabled then compendium.lfgTab:Hide() end
    if compendium.repTab and enabled then compendium.repTab:Hide() end

    for _, frame in ipairs(regular) do
        if enabled then
            frame:Hide()
        else
            frame:Show()
        end
    end

    if compendium.difficultyControl then
        if enabled then
            compendium.difficultyControl:Hide()
        else
            compendium.difficultyControl:Refresh()
        end
    end

    for id, panel in pairs(compendium.modulePanels or {}) do
        panel:SetShown(mode == id)
    end

    for id, tab in pairs(compendium.moduleTabs or {}) do
        tab:SetChecked(mode == id)
    end

    for kind, tab in pairs(compendium.specialTabs or {}) do
        tab:SetShown(mode == kind)
        tab:SetTabSelected(mode == kind)
    end

    if AzerothCompendium.ItemBrowser.panel then AzerothCompendium.ItemBrowser.panel:SetShown(mode == "allitems") end
    if compendium.dashboard then compendium.dashboard:SetShown(mode == "dashboard") end
    if compendium.settingsPanel then compendium.settingsPanel:SetShown(mode == "settings") end
    for kind, tab in pairs(compendium.wishlistTabs or {}) do
        tab:SetShown(mode == "wishlist" and (kind ~= "currencies" or AzerothCompendium:HasVisibleKindInstances(kind)))
    end

    if compendium.wishlist then
        if mode == "wishlist" then
            compendium.wishlist:Show()
            compendium.wishlistTitle:Show()
            compendium.wishlistCount:Show()
            compendium.wishlistHelp:Show()
        else
            compendium.wishlist:Hide()
            compendium.wishlistTitle:Hide()
            compendium.wishlistHelp:Hide()
            compendium.wishlistCount:Hide()
            compendium.wishlistEmpty:Hide()
        end
    end

    if compendium.worldQuestItems then
        if mode == "worldquestitems" then
            compendium.worldQuestItems:Show()
            compendium.worldQuestItemsTitle:Show()
            compendium.worldQuestItemsCount:Show()
        else
            compendium.worldQuestItems:Hide()
            compendium.worldQuestItemsTitle:Hide()
            compendium.worldQuestItemsCount:Hide()
            compendium.worldQuestItemsEmpty:Hide()
        end
    end

    if compendium.instanceControl then compendium.instanceControl:UpdateDropdownWidth() end
end

function AzerothCompendium:RefreshModuleView()
    if not compendium then return false end
    for _, entry in ipairs(self.ModuleTabs) do
        if entry.id == listKind and entry.createPanel then
            compendium.modulePanels = compendium.modulePanels or {}
            if not compendium.modulePanels[entry.id] then
                local host = CreateFrame("Frame", nil, compendium)
                AzerothCompendium:AnchorContent(host)
                host:Hide()
                compendium.modulePanels[entry.id] = host
                entry.createPanel(host)
            end

            local host = compendium.modulePanels[entry.id]
            host.searchText = searchText
            SetSpecialMode(entry.id)
            if host.OnSearchChanged then host:OnSearchChanged(searchText) end
            return true
        end
    end
    return false
end

function AzerothCompendium:CreateTrainerSpellsPlaceholder(host, label, description, downloadKey, url)
    AddContentBorder(host)
    local targetUrl = url or "https://www.curseforge.com/wow/addons/trainerspells"
    local widget = CreateFrame("Frame", nil, host)
    widget:SetPoint("TOPLEFT", host, "TOPLEFT", 24, -32)
    widget:SetPoint("TOPRIGHT", host, "TOPRIGHT", -24, -32)
    widget:SetHeight(220)
    local title = widget:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT")
    title:SetPoint("TOPRIGHT")
    title:SetJustifyH("LEFT")
    title:SetText(self:Trans(label))
    local text = widget:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    text:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -16)
    text:SetPoint("RIGHT", widget, "RIGHT")
    text:SetJustifyH("LEFT")
    text:SetText(self:Trans(description))
    local hint = widget:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    hint:SetPoint("TOPLEFT", text, "BOTTOMLEFT", 0, -24)
    hint:SetPoint("RIGHT", widget, "RIGHT")
    hint:SetJustifyH("LEFT")
    hint:SetText(self:Trans(downloadKey or "LID_TRAINERSPELLS_DOWNLOAD"))
    local link = CreateTemplated("EditBox", nil, widget, {"InputBoxTemplate"})
    link:SetPoint("TOPLEFT", hint, "BOTTOMLEFT", 6, -12)
    link:SetPoint("RIGHT", widget, "RIGHT", -6, 0)
    link:SetHeight(24)
    link:SetAutoFocus(false)
    if link:GetFontObject() == nil then link:SetFontObject(ChatFontNormal) end
    link:SetText(targetUrl)
    link:SetScript("OnEditFocusGained", function(sel) sel:HighlightText() end)
    link:SetScript("OnMouseUp", function(sel) sel:HighlightText() end)
    link:SetScript("OnEnterPressed", function(sel) sel:ClearFocus() end)
    link:SetScript("OnEscapePressed", function(sel) sel:ClearFocus() end)
    link:SetScript("OnTextChanged", function(sel)
        if sel:GetText() ~= targetUrl then sel:SetText(targetUrl) end
    end)
    host:SetScript("OnHide", function() link:ClearFocus() end)
end

function AzerothCompendium:RegisterNextInSlotPlaceholder()
    if self:IsAddOnLoaded("NextInSlot") then return end
    AzerothCompendiumAPI.RegisterTab("NextInSlot", {
        label = function() return AzerothCompendium:Trans("LID_NEXTINSLOT_TAB") end,
        icon = 135769,
        insertBefore = "wishlist",
        placeholder = true,
        createPanel = function(host) AzerothCompendium:CreateTrainerSpellsPlaceholder(host, "LID_NEXTINSLOT_TAB", "LID_NEXTINSLOT_DESC", "LID_NEXTINSLOT_DOWNLOAD", "https://www.curseforge.com/wow/addons/nextinslot") end
    })
end

function AzerothCompendium:RegisterTrainerSpellsPlaceholders()
    if self:IsAddOnLoaded("TrainerSpells") then return end
    AzerothCompendiumAPI.RegisterTab("TrainerSpells:professions", {
        label = function() return AzerothCompendium:Trans("LID_PROFESSIONS") end,
        icon = 134708,
        insertBefore = "wishlist",
        placeholder = true,
        createPanel = function(host) AzerothCompendium:CreateTrainerSpellsPlaceholder(host, "LID_PROFESSIONS", "LID_TRAINERSPELLS_PROFESSIONS") end
    })
    AzerothCompendiumAPI.RegisterTab("TrainerSpells:class", {
        label = function() return AzerothCompendium:Trans("LID_CLASSES") end,
        icon = 133743,
        insertBefore = "wishlist",
        placeholder = true,
        createPanel = function(host) AzerothCompendium:CreateTrainerSpellsPlaceholder(host, "LID_CLASSES", "LID_TRAINERSPELLS_CLASSES") end
    })
end

local function RefreshWishlistView()
    if compendium == nil then return end
    AzerothCompendium:EnsureWishlist()
    if type(ACOTABPC) == "table" and ACOTABPC.WISHLISTCATEGORY == "currencies" and not AzerothCompendium:HasVisibleKindInstances("currencies") then ACOTABPC.WISHLISTCATEGORY = "dungeon" end
    SetSpecialMode("wishlist")
    local list = GetWishlistList()
    compendium.wishlist.fullList = list
    compendium.wishlist:SetData(AzerothCompendium:GetGroupedWishlistList(list))
    local kind = type(ACOTABPC) == "table" and ACOTABPC.WISHLISTCATEGORY or "dungeon"
    local count = 0
    for _, entry in ipairs(list) do
        if entry.kind == kind then count = count + 1 end
    end

    UpdateTabs(compendium.wishlistTabs, kind)
    compendium.wishlistCount:SetText(AzerothCompendium:Trans("LID_ITEMCOUNT", nil, count))
    if count == 0 then
        compendium.wishlistEmpty:Show()
    else
        compendium.wishlistEmpty:Hide()
    end
end

function AzerothCompendium:CreateWishlistTabs()
    ACOTABPC = ACOTABPC or {}
    local pvpIcon = "Interface\\Icons\\INV_BannerPVP_02"
    if UnitFactionGroup and UnitFactionGroup("player") == "Horde" then pvpIcon = "Interface\\Icons\\INV_BannerPVP_01" end
    local categories = {{"dungeon", "LID_DUNGEONS", "Interface\\AddOns\\AzerothCompendium\\media\\ui\\dungeons"}, {"raid", "LID_RAIDS", "Interface\\Icons\\INV_Misc_Head_Dragon_01"}, {"pvp", "LID_PVP", pvpIcon}, {"faction", "LID_REPUTATION", "Interface\\Icons\\INV_Shirt_GuildTabard_01"}, {"sets", "LID_SETS", "Interface\\Icons\\INV_Chest_Plate03"}, {"worldquestitems", "LID_WORLDQUESTITEMS", "Interface\\Icons\\INV_Misc_Book_09"}, {"currencies", "LID_CURRENCIES", "Interface\\Icons\\INV_Misc_Coin_16"}}
    compendium.wishlistTabs = {}
    local previous = nil
    for _, info in ipairs(categories) do
        local kind = info[1]
        local tab = CreateTabButton(compendium, info[2], {
            texture = info[3]
        }, function()
            ACOTABPC.WISHLISTCATEGORY = kind
            RefreshWishlistView()
        end)

        AzerothCompendium:AnchorContentTab(tab, compendium.wishlist, previous)
        tab:Hide()
        compendium.wishlistTabs[kind] = tab
        previous = tab
    end

    if not compendium.wishlistTabs[ACOTABPC.WISHLISTCATEGORY] then ACOTABPC.WISHLISTCATEGORY = "dungeon" end
end

function AzerothCompendium:CreateWishlistHelp()
    local button = CreateFrame("Button", nil, compendium)
    button:SetSize(20, 20)
    AzerothCompendium:AddLayout(button, function(modern)
        button:ClearAllPoints()
        if modern then
            local layout = AzerothCompendium.ContentLayoutModern
            button:SetPoint("RIGHT", compendium.wishlist, "TOPRIGHT", -4, layout.tabOffset + layout.tabHeight / 2)
        else
            button:SetPoint("RIGHT", compendium.wishlistCount, "LEFT", -12, 0)
        end
    end)
    button.I = button:CreateTexture(nil, "BACKGROUND")
    button.I:SetTexture("Interface\\common\\help-i")
    button.I:SetSize(24, 24)
    button.I:SetPoint("CENTER", button, "CENTER", 0, 0)
    button.Ring = button:CreateTexture(nil, "BORDER")
    button.Ring:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    button.Ring:SetSize(34, 34)
    button.Ring:SetPoint("CENTER", button, "CENTER", 6, -7)
    button:SetScript("OnEnter", function(sel)
        GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
        GameTooltip:SetText(AzerothCompendium:Trans("LID_WISHLIST"))
        for index = 1, 4 do
            GameTooltip:AddLine(AzerothCompendium:Trans("LID_WISHLISTHELP" .. index), 1, 1, 1, true)
        end

        GameTooltip:Show()
    end)

    button:SetScript("OnLeave", function() AzerothCompendium:HideGameTooltip() end)
    button:SetScript("OnMouseDown", function(sel) sel.I:SetPoint("CENTER", sel, "CENTER", 1, -1) end)
    button:SetScript("OnMouseUp", function(sel) sel.I:SetPoint("CENTER", sel, "CENTER", 0, 0) end)
    button:Hide()
    compendium.wishlistHelp = button
end

local function RefreshWorldQuestItemsView()
    if compendium == nil then return end
    AzerothCompendium:EnsureWorldQuestItems()
    SetSpecialMode("worldquestitems")
    local list, total = GetWorldQuestItemList()
    local scroller = compendium.worldQuestItems
    local sameEntries = #list == #scroller.data
    if sameEntries then
        for index, entry in ipairs(list) do
            local previous = scroller.data[index]
            if entry.itemID ~= previous.itemID or entry.questID ~= previous.questID or entry.key ~= previous.key or entry.count ~= previous.count then
                sameEntries = false
                break
            end
        end
    end

    if sameEntries then
        scroller.data = list
        scroller:Refresh()
    else
        scroller:SetData(list)
    end

    compendium.worldQuestItemsCount:SetText(AzerothCompendium:Trans("LID_ITEMCOUNT", nil, total))
    local toggle = compendium.factionToggle
    toggle:ClearAllPoints()
    toggle:SetPoint("BOTTOMRIGHT", scroller, "TOPRIGHT", -2, 4)
    toggle:Show()
    toggle.classHeader:Show()
    toggle.professionHeader:Hide()
    toggle.completedFilter:Hide()
    toggle.ignoredFilter:Hide()
    toggle:LayoutButtons(false)
    for side, button in ipairs(toggle.buttons) do
        local enabled = AzerothCompendium:IsQuestSideVisible(side)
        button.ring:Show()
        button.ring:SetDesaturated(not enabled)
        button.ring:SetAlpha(enabled and 1 or 0.45)
        button.icon:SetDesaturated(not enabled)
        button.icon:SetAlpha(enabled and 1 or 0.45)
    end
    compendium.worldQuestItemsCount:ClearAllPoints()
    compendium.worldQuestItemsCount:SetPoint("RIGHT", toggle.classHeader.label, "LEFT", -12, 0)
    if total == 0 then
        compendium.worldQuestItemsEmpty:Show()
    else
        compendium.worldQuestItemsEmpty:Hide()
    end
end

function AzerothCompendium:RefreshDashboard()
    if not compendium.dashboard then
        local panel = CreateFrame("Frame", nil, compendium)
        self:AddLayout(panel, function(modern)
            local layout = modern and self.ContentLayoutModern or self.ContentLayout
            panel:ClearAllPoints()
            panel:SetPoint("TOPLEFT", compendium, "TOPLEFT", layout.left, -(layout.searchTop + layout.searchHeight + (modern and 8 or 24)))
            panel:SetPoint("BOTTOMRIGHT", compendium, "BOTTOMRIGHT", -layout.right, layout.bottom)
        end)
        compendium.dashboard = panel
        panel.grid = CreateScroller(panel, 98, function(parent)
            local row = CreateFrame("Frame", nil, parent)
            row.tiles = {}
            function row:Update(entries)
                local dashboard = compendium.dashboard
                local scale = 0.6
                local width = max(1, (dashboard.grid:GetViewport():GetWidth() - (dashboard.columns - 1) * 8) / dashboard.columns)
                for index, entry in ipairs(entries) do
                    local tile = self.tiles[index]
                    if not tile then
                        tile = CreateFrame("Button", nil, self)
                        tile.acoKeepLight = true
                        StyleRow(tile)
                        tile.icon = tile:CreateTexture(nil, "ARTWORK")
                        tile.icon:SetPoint("TOPLEFT", 16, -16)
                        tile.icon:SetSize(32, 32)
                        tile.title = tile:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
                        tile.title:SetPoint("TOPLEFT", tile.icon, "TOPRIGHT", 12, -2)
                        tile.title:SetPoint("RIGHT", -12, 0)
                        tile.title:SetJustifyH("LEFT")
                        tile.count = tile:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
                        tile.count:SetPoint("TOPLEFT", tile.icon, "BOTTOMLEFT", 0, -10)
                        tile.count:SetPoint("RIGHT", -12, 0)
                        tile.count:SetJustifyH("LEFT")
                        tile:SetScript("OnClick", function(sel)
                            compendium.search:SetText("")
                            compendium.search:ClearFocus()
                            if sel.entry.open then
                                sel.entry.open()

                                return
                            end

                            sel.entry.tab.OpenDashboardTarget()
                        end)
                        tile.background = tile:CreateTexture(nil, "BACKGROUND", nil, -7)
                        tile.background:SetAllPoints()
                        tile.background:SetColorTexture(0.08, 0.08, 0.08, 0.8)
                        TILE_STYLE.Apply(tile)
                        TILE_STYLE.Mask(tile, tile.background)
                        self.tiles[index] = tile
                    end
                    tile.entry = entry
                    tile:ClearAllPoints()
                    tile:SetPoint("TOPLEFT", (index - 1) * (width + 8), 0)
                    tile:SetSize(width, 150 * scale)
                    tile.icon:SetTexture(entry.icon)
                    tile.title:SetText(entry.label)
                    tile.count:SetText(entry.count or "")
                    tile:Show()
                end
                for index = #entries + 1, #self.tiles do self.tiles[index]:Hide() end
            end
            return row
        end, 0, 6)
        panel.grid:SetPoint("TOPLEFT")
        panel.grid:SetPoint("BOTTOMRIGHT")
        panel.grid:EnableEmptyText()
        function panel:QueueLayout()
            self:SetScript("OnUpdate", function(sel)
                sel:SetScript("OnUpdate", nil)
                if listKind == "dashboard" and sel:IsShown() then AzerothCompendium:RefreshDashboard() end
            end)
        end
        panel:SetScript("OnSizeChanged", function(sel) sel:QueueLayout() end)
        panel:SetScript("OnShow", function(sel) sel:QueueLayout() end)
        panel.grid:GetViewport():HookScript("OnSizeChanged", function() panel:QueueLayout() end)
    end
    SetSpecialMode("dashboard")
    local panel = compendium.dashboard
    local entries = {}
    local keys = {dungeon = "LID_DUNGEONS", raid = "LID_RAIDS", pvp = "LID_PVP", faction = "LID_REPUTATION", currencies = "LID_CURRENCIES", sets = "LID_SETS", worldquestitems = "LID_WORLDQUESTITEMS", allitems = "LID_ALLITEMS", wishlist = "LID_WISHLIST", settings = "LID_SETTINGS"}
    for _, kind in ipairs({"dungeon", "raid", "pvp", "faction", "currencies", "sets", "worldquestitems", "allitems", "wishlist", "settings"}) do
        local tab = compendium.kindTabs[kind]
        if self:IsKindTabShown(kind) then
            local entry = {tab = tab, label = self:Trans(keys[kind]), icon = tab.Icon:GetTexture()}
            if kind == "dungeon" or kind == "raid" then
                local seen, done, total = {}, 0, 0
                for _, inst in ipairs(self:GetInstances(kind)) do
                    if IsInstanceVisible(inst) then
                        for _, quest in ipairs(self:GetInstanceQuests(inst)) do
                            if not seen[quest[1]] then
                                seen[quest[1]] = true
                                total = total + 1
                                if self:IsQuestCompleted(quest[1]) then done = done + 1 end
                            end
                        end
                    end
                end
                entry.count = format(self:Trans("LID_QUESTSCOMPLETED"), done, total)
            end
            if Matches(entry.label) then tinsert(entries, entry) end
        end
    end
    for _, module in ipairs(self.ModuleTabs) do
        local label = type(module.label) == "function" and module.label() or module.label
        if Matches(label) then
            tinsert(entries, {tab = compendium.moduleTabs[module.id], label = label, icon = module.icon})
        end
    end
    local tabOrder = {}
    local position = 0
    for _, id in ipairs(self:GetSideTabOrder()) do
        local tab = compendium.kindTabs[id] or compendium.moduleTabs and compendium.moduleTabs[id]
        if tab and tabOrder[tab] == nil then
            position = position + 1
            tabOrder[tab] = position
        end
    end

    position = position + 1
    tabOrder[compendium.kindTabs.settings] = position
    for _, module in ipairs(self.ModuleTabs) do
        if module.insertBefore ~= "wishlist" then
            position = position + 1
            tabOrder[compendium.moduleTabs[module.id]] = position
        end
    end
    table.sort(entries, function(a, b) return (tabOrder[a.tab] or position + 1) < (tabOrder[b.tab] or position + 1) end)
    local tracker = self.DungeonTracker
    local runsLabel = self:Trans("LID_DT_RUNS")
    if tracker and Matches(runsLabel) then
        tinsert(entries, {
            label = runsLabel,
            icon = "Interface\\Icons\\INV_Misc_PocketWatch_01",
            count = format(self:Trans("LID_DT_RUNCOUNT"), #tracker:GetAllRuns()),
            open = function() tracker:ShowRuns() end
        })
    end

    local questWidget = self.QuestWidget
    local widgetLabel = self:Trans("LID_QUESTWIDGET")
    if questWidget and Matches(widgetLabel) then
        tinsert(entries, {
            label = widgetLabel,
            icon = "Interface\\Icons\\INV_Misc_Book_09",
            open = function() questWidget:Toggle() end
        })
    end

    local viewport = panel.grid:GetViewport()
    local width = viewport and viewport:GetWidth() or 0
    if width <= 0 then
        panel:QueueLayout()
        return
    end
    local scale = 0.6
    panel.columns = max(1, floor((width + 8) / (300 * scale + 8)))
    panel.grid:SetRowHeight(150 * scale + 8)
    local rows = {}
    for index, entry in ipairs(entries) do
        local row = floor((index - 1) / panel.columns) + 1
        rows[row] = rows[row] or {}
        tinsert(rows[row], entry)
    end
    panel.grid:SetData(rows)
end

local function RefreshCurrentView()
    if compendium ~= nil then compendium.viewDirty = false end
    if compendium ~= nil and compendium.kindTabs[listKind] and not AzerothCompendium:IsKindTabShown(listKind) then
        ApplyKindNavigation(AzerothCompendium:GetFirstShownKindTab())
        SaveNavigationState()
    end
    UpdateKindTabs()
    if AzerothCompendium:RefreshModuleView() then return end
    if listKind == "dashboard" then
        AzerothCompendium:RefreshDashboard()
    elseif listKind == "allitems" then
        AzerothCompendium.ItemBrowser:Create(compendium)
        SetSpecialMode("allitems")
        AzerothCompendium.ItemBrowser:Refresh()
    elseif listKind == "wishlist" then
        RefreshWishlistView()
    elseif listKind == "worldquestitems" then
        RefreshWorldQuestItemsView()
    elseif listKind == "settings" then
        SetSpecialMode("settings")
    else
        SetSpecialMode(nil)
        RefreshInstances()
    end
end

NavigateToWishlistItem = function(entry)
    if entry == nil then return end
    if entry.kind == "worldquestitems" then
        listKind = "worldquestitems"
        searchText = entry.name or ""
        compendium.search:SetText(searchText)
        SaveNavigationState()
        UpdateKindTabs()
        RefreshCurrentView()
        return
    end

    local kind, inst, boss = FindWishlistSource(entry.itemID, entry.source)
    if kind == nil or inst == nil or boss == nil then return end
    AzerothCompendium:SelectDifficultyForItem(boss, entry.itemID)
    listKind = kind
    selectedInstance = inst
    selectedBoss = boss
    detailKind = "loot"
    searchText = ""
    SaveNavigationState()
    UpdateKindTabs()
    SetSpecialMode(nil)
    if compendium.search:GetText() ~= "" then
        compendium.search:SetText("")
    else
        RefreshInstances()
    end
end

function AzerothCompendium:NavigateToCatalogItem(entry)
    if not compendium or not entry then return false end
    local kind, inst, boss = FindWishlistSource(entry.id)
    AzerothCompendium:SelectDifficultyForItem(boss, entry.id)
    local questID, worldItem
    if not inst then
        for _, item in ipairs(self.WORLDQUESTITEMS or {}) do
            if item.itemID == entry.id then worldItem = item break end
        end
    end
    if not inst and not worldItem then
        for _, instanceKind in ipairs({"dungeon", "raid"}) do
            for _, instance in ipairs(self:GetInstances(instanceKind)) do
                if IsInstanceVisible(instance) then
                    for _, node in ipairs(self:GetInstanceQuestGraph(instance)) do
                        if entry.questIDs and entry.questIDs[node.id] then
                            kind, inst, questID = instanceKind, instance, node.id
                            break
                        end
                    end
                end
                if inst then break end
            end
            if inst then break end
        end
    end
    if not inst and not worldItem then return false end
    self:HideGameTooltip()
    compendium.overviewActive = false
    if inst then
        listKind, selectedInstance, selectedBoss = kind, inst, boss
        middleKind, detailKind = questID and "quests" or "bosses", "loot"
        if kind == "dungeon" then
            ACOTABPC = ACOTABPC or {}
            ACOTABPC.ONLYRELEVANT, ACOTABPC.HIDENEWFOREVER, ACOTABPC.HIDECOMPLETED, ACOTABPC.HIDECOMPLETEDREALS = false, false, false, false
        end
        if kind == "dungeon" or kind == "raid" then
            ACOTABPC = ACOTABPC or {}
            if not self:IsMaxLevelInstance(inst) then ACOTABPC.ONLYMAXLEVEL = false end
            local continent = self:GetSelectedContinent()
            if continent ~= nil and self:GetInstanceContinent(inst) ~= continent then self:SetSelectedContinent(nil) end
        end
        self:SetConfig("CLASSFILTER", false)
        compendium.classFilter:SetChecked(false)
    else
        listKind = "worldquestitems"
    end
    searchText = ""
    UpdateKindTabs()
    compendium.search:SetText("")
    RefreshCurrentView()
    SaveNavigationState()
    local function ScrollToItem()
        if inst and selectedInstance ~= inst then return end
        if questID then
            if middleKind == "quests" and compendium.questTree then compendium.questTree:FocusQuest(questID) end
            return
        end
        local scroller = worldItem and compendium.worldQuestItems or compendium.loot
        if scroller == nil or not scroller:IsShown() then return end
        for index, item in ipairs(scroller.data or {}) do
            if (item.itemID or item[1]) == entry.id then scroller:ScrollToIndex(index) break end
        end
        if boss then
            for index, item in ipairs(compendium.bosses.data or {}) do
                if item == boss then compendium.bosses:ScrollToIndex(index) break end
            end
        end
    end
    ScrollToItem()
    self:After(0, ScrollToItem, "AzerothCompendium:CatalogItemNavigation")
    return true
end

local SearchSuggest = {
    limit = 10,
    delay = 0.15,
    rowHeight = 22,
    batch = 250,
    viewDelay = 0.3,
    viewToken = 0,
    requested = {},
    kinds = {"dungeon", "raid", "pvp", "faction", "currencies", "sets"},
    placeholders = {
        ["dashboard"] = "LID_SEARCHALL",
        ["dungeon"] = "LID_SEARCHPLACEHOLDER",
        ["raid"] = "LID_SEARCHRAIDS",
        ["pvp"] = "LID_SEARCHPVP",
        ["faction"] = "LID_SEARCHFACTIONS",
        ["currencies"] = "LID_SEARCHCURRENCIES",
        ["sets"] = "LID_SEARCHSETS",
        ["worldquestitems"] = "LID_SEARCHQUESTITEMS",
        ["wishlist"] = "LID_SEARCHWISHLIST"
    }
}

function SearchSuggest.Placeholder()
    local key = SearchSuggest.placeholders[listKind]
    if key == nil and type(SEARCH) == "string" then return SEARCH end
    return AzerothCompendium:Trans(key or "LID_SEARCH")
end

function SearchSuggest.UpdatePlaceholder(force)
    local box = compendium and compendium.search
    if box == nil or not force and SearchSuggest.scope == listKind then return end
    SearchSuggest.scope = listKind
    SearchSuggest.Hide()
    if box.Instructions then box.Instructions:SetText(SearchSuggest.Placeholder()) end
    AzerothCompendium.Theme:UpdateFrame(box)
end

function SearchSuggest.Build()
    local key = AzerothCompendium:GetFlavor() .. ":" .. tostring(AzerothCompendium:GetLanguage())
    if SearchSuggest.key == key then return end
    local instances, bosses, items, byID, seen, questInstances = {}, {}, {}, {}, {}, {}
    local function AddItem(itemID, entry)
        local seenKey = entry.kind .. ":" .. tostring(itemID)
        if itemID == nil or seen[seenKey] or IsClassicEra() and AzerothCompendium:IsForeverItem(itemID) then return end
        seen[seenKey] = true
        entry.itemID = itemID
        tinsert(items, entry)
        byID[itemID] = byID[itemID] or {}
        tinsert(byID[itemID], entry)
    end

    for _, kind in ipairs(SearchSuggest.kinds) do
        local journal = kind == "dungeon" or kind == "raid"
        for _, inst in ipairs(AzerothCompendium:GetInstances(kind)) do
            if IsInstanceVisible(inst) then
                local name = AzerothCompendium:GetInstanceName(inst) or ""
                tinsert(instances, {kind = kind, inst = inst, name = name, lower = Lower(name)})
                if journal then tinsert(questInstances, {kind, inst}) end
                for _, boss in ipairs(inst.bosses or {}) do
                    local forPlayer = AzerothCompendium:IsBossForPlayer(boss)
                    if journal and forPlayer and not boss.trash and not boss.all and not boss.recipes then
                        local bossName = AzerothCompendium:GetBossName(boss) or ""
                        tinsert(bosses, {kind = kind, inst = inst, boss = boss, name = bossName, lower = Lower(bossName), alt = boss.name and Lower(boss.name) or nil})
                    end

                    for _, loot in ipairs(forPlayer and boss.loot or {}) do
                        AddItem(loot[1], {kind = kind, inst = inst, boss = boss})
                    end
                end
            end
        end
    end

    for _, item in ipairs(AzerothCompendium.WORLDQUESTITEMS or {}) do
        if not IsClassicEra() or not item.forever then
            local fallback = type(item.itemName) == "string" and item.itemName or nil
            AddItem(item.itemID, {kind = "worldquestitems", worldItem = item, name = fallback, alt = fallback and Lower(fallback) or nil})
        end
    end

    local rewards, quests, seenQuests = AzerothCompendium.QUESTREWARDS or {}, {}, {}
    for _, info in ipairs(questInstances) do
        for _, quest in ipairs(AzerothCompendium.QUESTS and AzerothCompendium.QUESTS[info[2].id] or {}) do
            local questID, reward = quest[1], rewards[quest[1]]
            if not seenQuests[questID] and AzerothCompendium:IsQuestForFlavor(questID) and not AzerothCompendium:IsPlaceholderQuest(questID) and AzerothCompendium:IsQuestSideVisible(quest[3]) then
                seenQuests[questID] = true
                local name = AzerothCompendium:GetQuestName(quest)
                tinsert(quests, {kind = info[1], inst = info[2], questID = questID, quest = true, name = name, lower = Lower(name), alt = quest[4] and Lower(quest[4]) or nil})
                for _, list in ipairs(reward and {reward.items or {}, reward.choices or {}} or {}) do
                    for _, item in ipairs(list) do
                        AddItem(item[1], {kind = info[1], inst = info[2], questID = questID})
                    end
                end
            end
        end

        local attunement = AzerothCompendium:GetAttunement(info[2])
        if attunement ~= nil then
            local labelKey = attunement.optional == true and (attunement.summonsBoss ~= nil or attunement.unlocksBosses ~= nil) and "LID_QUESTTREEEXTRABOSS" or "LID_QUESTTREEATTUNE"
            local lastStep = attunement.steps and attunement.steps[#attunement.steps] or nil
            for _, step in ipairs(attunement.steps or {}) do
                if step.item ~= nil then
                    local fallback = type(step.fallbackName) == "string" and step.fallbackName or nil
                    AddItem(step.item, {kind = info[1], inst = info[2], attuneStepID = step.id, attuneLabelKey = labelKey, name = fallback, alt = fallback and Lower(fallback) or nil})
                end

                if step.provides ~= nil and step.provides ~= step.item then
                    AddItem(step.provides, {kind = info[1], inst = info[2], attuneStepID = step.id, attuneLabelKey = labelKey})
                end
            end

            if attunement.key ~= nil and attunement.source == nil then
                AddItem(attunement.key, {kind = info[1], inst = info[2], attune = true, attuneStepID = lastStep and lastStep.id or nil, attuneLabelKey = labelKey})
            end
        end
    end

    SearchSuggest.key, SearchSuggest.instances, SearchSuggest.bosses, SearchSuggest.quests, SearchSuggest.items, SearchSuggest.byID = key, instances, bosses, quests, items, byID
    SearchSuggest.loadIndex = 1
    SearchSuggest.LoadNames()
end

function SearchSuggest.ResumeNames()
    if SearchSuggest.loading or not SearchSuggest.namesIncomplete then return end
    SearchSuggest.namesIncomplete = false
    SearchSuggest.loadIndex = 1
    SearchSuggest.LoadNames()
end

function SearchSuggest.Refresh()
    local box = compendium and compendium.search
    if box == nil or not box:HasFocus() or strlen(strtrim(box:GetText() or "")) < 2 then return end
    SearchSuggest.Schedule()
end

function SearchSuggest.ItemReceived(itemID)
    local entries = SearchSuggest.byID and SearchSuggest.byID[itemID]
    if entries == nil or entries[1].lower ~= nil then return end
    local name = AzerothCompendium:GetCachedItemNameLower(itemID)
    if name == nil then return end
    for _, entry in ipairs(entries) do
        entry.lower = name
    end

    SearchSuggest.Refresh()
end

function SearchSuggest.LoadNames()
    if SearchSuggest.loading then return end
    local items, index = SearchSuggest.items, SearchSuggest.loadIndex
    if items == nil or index == nil then return end
    local last = min(#items, index + SearchSuggest.batch - 1)
    for position = index, last do
        local entry = items[position]
        if entry.lower == nil then
            entry.lower = AzerothCompendium:GetCachedItemNameLower(entry.itemID)
            if entry.lower == nil then SearchSuggest.loadMissing = true end
        end
    end

    if last < #items then
        SearchSuggest.loading = true
        SearchSuggest.loadIndex = last + 1
        AzerothCompendium:After(0, SearchSuggest.ContinueNames, "AzerothCompendium:SearchSuggestNames")
        return
    end

    SearchSuggest.namesIncomplete = SearchSuggest.loadMissing == true
    SearchSuggest.loadMissing, SearchSuggest.loadIndex = false, nil
    if SearchSuggest.namesIncomplete then SearchSuggest.RequestScope() end
    SearchSuggest.Refresh()
end

function SearchSuggest.RequestScope()
    if AzerothCompendium.PreloadFirst == nil or SearchSuggest.placeholders[listKind] == nil then return end
    local wishlist = listKind == "wishlist" and AzerothCompendium:GetWishlist() or nil
    local requested, first, rest = SearchSuggest.requested, {}, {}
    for _, entry in ipairs(SearchSuggest.items) do
        local itemID = entry.itemID
        local inScope
        if wishlist then
            inScope = wishlist[itemID] ~= nil or wishlist[tostring(itemID)] ~= nil
        else
            inScope = listKind == "dashboard" or entry.kind == listKind
        end

        if entry.lower == nil and inScope and not requested[itemID] then
            requested[itemID] = true
            tinsert((entry.questID or entry.attuneStepID or entry.attune or entry.worldItem) and first or rest, itemID)
        end
    end

    for _, itemID in ipairs(rest) do
        tinsert(first, itemID)
    end

    AzerothCompendium:PreloadFirst(first)
end

function SearchSuggest.ContinueNames()
    SearchSuggest.loading = false
    SearchSuggest.LoadNames()
end

function SearchSuggest.ScheduleView()
    SearchSuggest.viewToken = SearchSuggest.viewToken + 1
    SearchSuggest.viewPending = true
    local token = SearchSuggest.viewToken
    AzerothCompendium:After(SearchSuggest.viewDelay, function()
        if token == SearchSuggest.viewToken then SearchSuggest.FlushView() end
    end, "AzerothCompendium:SearchView")
end

function SearchSuggest.CancelView()
    SearchSuggest.viewToken = SearchSuggest.viewToken + 1
    SearchSuggest.viewPending = false
end

function SearchSuggest.FlushView()
    if not SearchSuggest.viewPending then return end
    SearchSuggest.viewPending = false
    RefreshCurrentView()
    SaveNavigationState()
end

function SearchSuggest.Hide()
    SearchSuggest.results, SearchSuggest.selected = nil, nil
    if SearchSuggest.popup then SearchSuggest.popup:Hide() end
end

function SearchSuggest.Schedule(delay)
    if SearchSuggest.pending then return end
    SearchSuggest.pending = true
    AzerothCompendium:After(delay or SearchSuggest.delay, SearchSuggest.Run, "AzerothCompendium:SearchSuggest")
end

function SearchSuggest.Run()
    SearchSuggest.pending = false
    local box = compendium and compendium.search
    if box == nil or not box:IsVisible() then return SearchSuggest.Hide() end
    local query = Lower(strtrim(box:GetText() or ""))
    if strlen(query) < 2 or SearchSuggest.placeholders[listKind] == nil then return SearchSuggest.Hide() end
    SearchSuggest.Build()
    local scope, wishlist, shownItems = listKind, nil, {}
    if scope == "wishlist" then
        wishlist = {}
        for itemID in pairs(AzerothCompendium:GetWishlist()) do
            if tonumber(itemID) then wishlist[tonumber(itemID)] = true end
        end
    end

    local limit, first, rest, total = SearchSuggest.limit, {}, {}, 0
    local function Add(entry, text, alt)
        if wishlist then
            if entry.itemID == nil or not wishlist[entry.itemID] then return end
        elseif scope ~= "dashboard" and entry.kind ~= scope then
            return
        end

        local pos = text and strfind(text, query, 1, true) or alt and strfind(alt, query, 1, true)
        if pos == nil then return end
        if entry.itemID then
            if shownItems[entry.itemID] or not IsItemVisible(entry.itemID) then return end
            shownItems[entry.itemID] = true
        end

        total = total + 1
        local list = pos == 1 and first or rest
        if #list < limit then tinsert(list, entry) end
    end

    for _, entry in ipairs(SearchSuggest.instances) do Add(entry, entry.lower) end
    for _, entry in ipairs(SearchSuggest.bosses) do Add(entry, entry.lower, entry.alt) end
    for _, entry in ipairs(SearchSuggest.quests) do Add(entry, entry.lower, entry.alt) end
    local queryID = tonumber(query)
    for _, entry in ipairs(SearchSuggest.items) do
        if queryID ~= nil and entry.itemID == queryID then
            Add(entry, query)
        else
            Add(entry, entry.lower, entry.alt)
        end
    end

    for _, entry in ipairs(rest) do
        if #first >= limit then break end
        tinsert(first, entry)
    end

    if #first == 0 then return SearchSuggest.Hide() end
    SearchSuggest.results = first
    SearchSuggest.selected = total == 1 and 1 or nil
    SearchSuggest.Show()
end

function SearchSuggest.UpdateSelection()
    local popup = SearchSuggest.popup
    if popup == nil then return end
    for index, row in ipairs(popup.rows) do
        row.selected:SetShown(index == SearchSuggest.selected)
    end
end

function SearchSuggest.GetRow(popup, index)
    if popup.rows[index] then return popup.rows[index] end
    local height = SearchSuggest.rowHeight
    local row = CreateFrame("Button", nil, popup)
    row:SetHeight(height)
    row:SetPoint("TOPLEFT", popup, "TOPLEFT", 4, -4 - (index - 1) * height)
    row:SetPoint("TOPRIGHT", popup, "TOPRIGHT", -4, -4 - (index - 1) * height)
    row.selected = row:CreateTexture(nil, "BACKGROUND")
    row.selected:SetAllPoints(row)
    row.selected:SetColorTexture(1, 0.82, 0, 0.18)
    row.selected:Hide()
    row:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
    row.icon = row:CreateTexture(nil, "ARTWORK")
    row.icon:SetSize(18, 18)
    row.icon:SetPoint("LEFT", row, "LEFT", 3, 0)
    row.sub = row:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    row.sub:SetPoint("RIGHT", row, "RIGHT", -6, 0)
    row.sub:SetWidth(150)
    row.sub:SetJustifyH("RIGHT")
    row.sub:SetWordWrap(false)
    row.text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.text:SetPoint("LEFT", row.icon, "RIGHT", 6, 0)
    row.text:SetPoint("RIGHT", row.sub, "LEFT", -8, 0)
    row.text:SetJustifyH("LEFT")
    row.text:SetWordWrap(false)
    row:SetScript("OnClick", function(sel) SearchSuggest.Open(sel.entry) end)
    row:SetScript("OnEnter", function(sel)
        if sel.entry == nil or sel.entry.itemID == nil then return end
        GameTooltip:SetOwner(sel, "ANCHOR_LEFT")
        GameTooltip:SetItemByID(sel.entry.itemID)
        GameTooltip:Show()
    end)

    row:SetScript("OnLeave", function() AzerothCompendium:HideGameTooltip() end)
    popup.rows[index] = row
    return row
end

function SearchSuggest.Create()
    if SearchSuggest.popup then return SearchSuggest.popup end
    local box = compendium.search
    local popup = CreateFrame("Frame", nil, compendium)
    popup:SetFrameStrata("DIALOG")
    popup:SetFrameLevel(compendium:GetFrameLevel() + 60)
    popup:SetPoint("TOPRIGHT", box, "BOTTOMRIGHT", 0, -2)
    popup:SetClampedToScreen(true)
    popup:EnableMouse(true)
    popup.background = popup:CreateTexture(nil, "BACKGROUND")
    popup.background:SetAllPoints(popup)
    popup.background:SetColorTexture(0.04, 0.04, 0.05, 0.97)
    popup.rows = {}
    popup.closeOwner = box
    popup:Hide()
    compendium.autoClosePopups = compendium.autoClosePopups or {}
    tinsert(compendium.autoClosePopups, popup)
    box:HookScript("OnHide", SearchSuggest.Hide)
    SearchSuggest.popup = popup
    return popup
end

function SearchSuggest.Show()
    local popup = SearchSuggest.Create()
    local results = SearchSuggest.results
    for index, entry in ipairs(results) do
        local row = SearchSuggest.GetRow(popup, index)
        row.entry = entry
        if entry.itemID then
            local name, _, quality = AzerothCompendium:GetItemInfo(entry.itemID)
            local color = quality and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[quality]
            row.icon:SetTexture(select(5, AzerothCompendium:GetItemInfoInstant(entry.itemID)) or 134400)
            row.text:SetText(name or entry.name or ("#" .. entry.itemID))
            row.text:SetTextColor(color and color.r or 1, color and color.g or 1, color and color.b or 1)
            if entry.worldItem then
                row.sub:SetText(type(entry.worldItem.source) == "string" and entry.worldItem.source or AzerothCompendium:Trans("LID_WORLDQUESTITEMS"))
            else
                local source = entry.questID and AzerothCompendium:GetQuestNameByID(entry.questID) or entry.attuneLabelKey and AzerothCompendium:Trans(entry.attuneLabelKey) or AzerothCompendium:GetBossName(entry.boss)
                row.sub:SetText(AzerothCompendium:GetInstanceName(entry.inst) .. " - " .. source)
            end
        elseif entry.quest or entry.boss then
            row.icon:SetTexture(entry.quest and "Interface\\GossipFrame\\AvailableQuestIcon" or "Interface\\TargetingFrame\\UI-TargetingFrame-Skull")
            row.text:SetText(entry.name)
            row.text:SetTextColor(1, 1, 1)
            row.sub:SetText(AzerothCompendium:GetInstanceName(entry.inst))
        else
            local inst = entry.inst
            row.icon:SetTexture(AzerothCompendium:GetKindTabIcon(entry.kind))
            row.text:SetText(entry.name)
            row.text:SetTextColor(1, 0.82, 0)
            row.sub:SetText(inst.minLevel and inst.maxLevel and format("%d-%d", inst.minLevel, inst.maxLevel) or "")
        end

        row:Show()
    end

    for index = #results + 1, #popup.rows do
        popup.rows[index]:Hide()
        popup.rows[index].entry = nil
    end

    popup:SetSize(max(360, compendium.search:GetWidth()), #results * SearchSuggest.rowHeight + 8)
    SearchSuggest.UpdateSelection()
    popup:Show()
end

function SearchSuggest.Move(step)
    local results = SearchSuggest.results
    if results == nil or SearchSuggest.popup == nil or not SearchSuggest.popup:IsShown() then return end
    SearchSuggest.selected = ((SearchSuggest.selected or (step > 0 and 0 or 1)) + step - 1) % #results + 1
    SearchSuggest.UpdateSelection()
end

function SearchSuggest.ScrollTo(entry)
    if entry.worldItem then
        local scroller = compendium.worldQuestItems
        if listKind ~= "worldquestitems" or scroller == nil or not scroller:IsShown() then return end
        for index, item in ipairs(scroller.data or {}) do
            if (item.itemID or item[1]) == entry.itemID then scroller:ScrollToIndex(index) break end
        end
        return
    end

    if selectedInstance ~= entry.inst then return end
    if entry.questID or entry.attuneStepID or entry.attune then
        local focusID = entry.questID or entry.attuneStepID
        if focusID and middleKind == "quests" and compendium.questTree and compendium.questTree.FocusQuest then compendium.questTree:FocusQuest(focusID) end
        return
    end

    if entry.boss then
        for index, boss in ipairs(compendium.bosses.data or {}) do
            if boss == entry.boss then compendium.bosses:ScrollToIndex(index) break end
        end
    end

    if entry.itemID and compendium.loot:IsShown() then
        for index, item in ipairs(compendium.loot.data or {}) do
            if (item.itemID or item[1]) == entry.itemID then compendium.loot:ScrollToIndex(index) break end
        end
    end
end

function SearchSuggest.OpenInstance(entry)
    local inst, kind, boss = entry.inst, entry.kind, entry.boss
    local journal = kind == "dungeon" or kind == "raid"
    AzerothCompendium:HideGameTooltip()
    compendium.overviewActive = false
    listKind, selectedInstance, selectedBoss, mapLevel = kind, inst, boss, 1
    middleKind = (entry.questID or entry.attuneStepID or entry.attune) and "quests" or (boss or not journal) and "bosses" or "map"
    if boss then
        detailKind, mapInstance = "loot", inst
        if journal then mapLevel = MapPins.GetBossLevel(boss) or 1 end
        if entry.itemID then AzerothCompendium:SelectDifficultyForItem(boss, entry.itemID) end
    end

    if entry.questID or entry.itemID then
        AzerothCompendium:SetConfig("CLASSFILTER", false)
        compendium.classFilter:SetChecked(false)
    end

    ACOTABPC = ACOTABPC or {}
    if kind == "dungeon" then ACOTABPC.ONLYRELEVANT, ACOTABPC.HIDENEWFOREVER, ACOTABPC.HIDECOMPLETED, ACOTABPC.HIDECOMPLETEDREALS = false, false, false, false end
    if journal then
        if not AzerothCompendium:IsMaxLevelInstance(inst) then ACOTABPC.ONLYMAXLEVEL = false end
        local continent = AzerothCompendium:GetSelectedContinent()
        if continent ~= nil and AzerothCompendium:GetInstanceContinent(inst) ~= continent then AzerothCompendium:SetSelectedContinent(nil) end
    end
end

function SearchSuggest.Open(entry)
    if entry == nil then return end
    SearchSuggest.Hide()
    compendium.search:ClearFocus()
    if entry.worldItem then
        AzerothCompendium:HideGameTooltip()
        compendium.overviewActive = false
        listKind = "worldquestitems"
    else
        SearchSuggest.OpenInstance(entry)
    end

    searchText = ""
    UpdateKindTabs()
    compendium.search:SetText("")
    RefreshCurrentView()
    SaveNavigationState()
    SearchSuggest.ScrollTo(entry)
    AzerothCompendium:After(0, function() SearchSuggest.ScrollTo(entry) end, "AzerothCompendium:SearchSuggestScroll")
    SearchSuggest.CancelView()
end

function SearchSuggest.OpenSelected()
    if SearchSuggest.pending then SearchSuggest.Run() end
    local results = SearchSuggest.results
    if results == nil or SearchSuggest.selected == nil or not SearchSuggest.popup:IsShown() then return false end
    SearchSuggest.Open(results[SearchSuggest.selected])
    return true
end

function SearchSuggest.Attach(box)
    box:HookScript("OnTextChanged", function(sel, userInput)
        if userInput and strlen(strtrim(sel:GetText() or "")) >= 2 then
            SearchSuggest.Schedule()
        else
            SearchSuggest.Hide()
        end
    end)

    box:HookScript("OnEditFocusGained", function(sel)
        SearchSuggest.Build()
        SearchSuggest.ResumeNames()
        if strlen(strtrim(sel:GetText() or "")) >= 2 then SearchSuggest.Schedule() end
    end)

    box:HookScript("OnArrowPressed", function(_, key)
        if key == "DOWN" then
            SearchSuggest.Move(1)
        elseif key == "UP" then
            SearchSuggest.Move(-1)
        end
    end)
end

function AzerothCompendium:RefreshWishlist()
    if compendium == nil or not compendium:IsShown() or listKind ~= "wishlist" then return end
    RefreshWishlistView()
end

function AzerothCompendium:CreateInstanceControls()
    local instances = CreateScroller(compendium, ROW_H, function(scroller)
        local row = CreateTextRow(scroller, function(entry)
            if entry.levelGroup then
                ACOTABPC.INSTANCEGROUPS[entry.key] = not ACOTABPC.INSTANCEGROUPS[entry.key]
                local listScroller = compendium.instances
                listScroller.data = AzerothCompendium:GetInstancePopupList(listScroller.fullList)
                listScroller:Refresh()
                compendium.instancePopup:UpdateHeight()
            else
                OnInstanceClick(entry)
            end
        end)

        AddLoadingScreen(row)
        row.collapseIcon = row:CreateTexture(nil, "OVERLAY")
        row.collapseIcon:SetSize(16, 16)
        row.collapseIcon:SetPoint("LEFT", row, "LEFT", 6, 0)
        row.collapseIcon:Hide()
        function row:Update(entry)
            if entry.levelGroup then
                UpdateInstanceBackground(self, entry)
                self.entry = entry
                self.loadingScreen:Hide()
                self.loadingShade:Hide()
                self.typeIcon:Hide()
                self.subText:Hide()
                self.selected:Hide()
                self.text:ClearAllPoints()
                self.info:ClearAllPoints()
                AzerothCompendium.Theme:SetCollapseIcon(self.collapseIcon, entry.collapsed)
                self.collapseIcon:Show()
                self.text:SetPoint("LEFT", self.collapseIcon, "RIGHT", 4, 0)
                self.text:SetPoint("RIGHT", self, "RIGHT", -30, 0)
                self.info:SetPoint("RIGHT", self, "RIGHT", -6, 0)
                self.text:SetText(entry.label or AzerothCompendium:Trans("LID_LEVELGROUP", nil, entry.level, entry.level + 9))
                self.text:SetTextColor(1, 0.82, 0)
                self.info:SetJustifyH("RIGHT")
                self.info:SetTextColor(0.7, 0.7, 0.7)
                self.info:SetText(entry.count)
            else
                self.collapseIcon:Hide()
                UpdateInstanceRow(self, entry)
            end
        end
        return row
    end, nil, nil, true)

    instances:SetPoint("TOPLEFT", compendium, "TOPLEFT", 14, -90)
    instances:SetPoint("BOTTOMLEFT", compendium, "BOTTOMLEFT", 12, 28)
    instances:SetWidth(INSTANCE_COL_W)
    instances:EnableEmptyText()
    compendium.instances = instances
    local instanceControl = CreateTemplated("Frame", nil, compendium, {"SettingsDropdownWithButtonsTemplate"})
    instanceControl:SetPoint("LEFT", compendium, "TOPLEFT", 169, -42)
    instanceControl:SetSize(INSTANCE_COL_W + 100, 22)
    local instanceDropdown = instanceControl.Dropdown
    if instanceDropdown == nil then
        instanceDropdown = CreateTemplated("Button", nil, instanceControl, {"UIPanelButtonTemplate"})
        instanceDropdown:SetSize(INSTANCE_COL_W + 100, 22)
    else
        instanceDropdown:SetWidth(INSTANCE_COL_W + 100)
    end
    instanceDropdown:ClearAllPoints()
    instanceDropdown:SetPoint("LEFT", instanceControl, "LEFT", 0, 0)

    local instancePopup = CreateFrame("Frame", nil, compendium)
    instancePopup:SetFrameStrata("DIALOG")
    instancePopup:SetFrameLevel(compendium:GetFrameLevel() + 50)
    instancePopup:SetPoint("TOPLEFT", instanceDropdown, "BOTTOMLEFT", 0, -4)
    instancePopup:SetSize(INSTANCE_COL_W + 110, 600)
    instancePopup:SetClampedToScreen(true)
    instancePopup:EnableMouse(true)
    instancePopup.background = instancePopup:CreateTexture(nil, "BACKGROUND")
    instancePopup.background:SetAllPoints(instancePopup)
    instancePopup.background:SetColorTexture(0.04, 0.04, 0.05, 1)
    instances:SetParent(instancePopup)
    instances:SetFrameStrata("DIALOG")
    instances:SetFrameLevel(instancePopup:GetFrameLevel() + 1)
    local popupSearch = CreateTemplated("EditBox", nil, instancePopup, {"InputBoxTemplate", "SearchBoxTemplate"})
    popupSearch.acoSearch = true
    popupSearch.acoPlaceholder = function() return AzerothCompendium:Trans("LID_SEARCH") end
    popupSearch:SetHeight(22)
    popupSearch:SetPoint("TOPLEFT", instancePopup, "TOPLEFT", 10, -5)
    popupSearch:SetPoint("TOPRIGHT", instancePopup, "TOPRIGHT", -8, -5)
    popupSearch:SetFontObject("ChatFontNormal")
    popupSearch:SetAutoFocus(false)
    popupSearch:SetScript("OnTextChanged", function(sel, userInput)
        if AzerothCompendium:HandleSearchMovementGuard(sel, userInput) then return end
        local query = Lower(strtrim(sel:GetText() or ""))
        if query == (instances.popupSearch or "") then return end
        instances.popupSearch = query
        instances.savedScroll = nil
        instances:SetData(AzerothCompendium:GetInstancePopupList(instances.fullList))
        instancePopup:UpdateHeight()
        if not userInput or query == "" then return end
        local match = nil
        for _, entry in ipairs(instances.data or {}) do
            if not entry.levelGroup then
                if match ~= nil then return end
                match = entry
            end
        end

        if match ~= nil then OnInstanceClick(match) end
    end)

    popupSearch:SetScript("OnTabPressed", function() instancePopup:Hide() end)

    popupSearch:SetScript("OnEscapePressed", function(sel)
        sel:SetText("")
        sel:ClearFocus()
    end)

    popupSearch:SetScript("OnEnterPressed", function(sel)
        local first = nil
        if (sel:GetText() or "") ~= "" then
            for _, entry in ipairs(instances.data or {}) do
                if not entry.levelGroup then
                    first = entry
                    break
                end
            end
        end

        sel:SetText("")
        sel:ClearFocus()
        if first then OnInstanceClick(first) end
    end)
    instancePopup.search = popupSearch
    instances:ClearAllPoints()
    instances:SetPoint("TOPLEFT", instancePopup, "TOPLEFT", 5, -32)
    instances:SetPoint("BOTTOMRIGHT", instancePopup, "BOTTOMRIGHT", -5, 5)
    function instancePopup:UpdateHeight()
        self:SetHeight(min(600, max(ROW_H, instances.contentHeight or 0) + instances.bannerHeight + 37))
        if self:IsShown() and instances.RenderVisibleRows then instances:RenderVisibleRows(true) end
    end

    instancePopup:Hide()
    instancePopup.closeOwner = instanceControl
    instancePopup:HookScript("OnHide", function()
        popupSearch:ClearFocus()
        instances.savedScroll = instances:GetScrollOffset()
    end)
    compendium.autoClosePopups = {instancePopup}
    function instancePopup:Open()
        self:Show()
        instances:Refresh()
        self:UpdateHeight()
        if instances.savedScroll ~= nil then
            instances:SetScrollOffset(instances.savedScroll)
        else
            instances:ScrollToTop()
            for index, inst in ipairs(instances.data) do
                if inst == selectedInstance then instances:ScrollToIndex(index) end
            end
        end

        if not AzerothCompendium:IsPlayerMovingSafe() then popupSearch:SetFocus() end
    end

    instanceDropdown:SetScript("OnClick", function()
        if instancePopup:IsShown() then
            instancePopup:Hide()
        else
            instancePopup:Open()
        end
    end)

    local tabKey = CreateFrame("Frame", nil, compendium)
    function tabKey:SetActive(active)
        self.consumed = false
        self:EnableKeyboard(active)
        if not InCombatLockdown() then self:SetPropagateKeyboardInput(true) end
    end

    if not InCombatLockdown() then tabKey:SetActive(true) end
    tabKey:RegisterEvent("PLAYER_REGEN_DISABLED")
    tabKey:RegisterEvent("PLAYER_REGEN_ENABLED")
    tabKey:SetScript("OnEvent", function(sel, event) sel:SetActive(event == "PLAYER_REGEN_ENABLED") end)
    tabKey:SetScript("OnKeyDown", function(sel, key)
        if key ~= "TAB" or InCombatLockdown() then return end
        local consume = instanceDropdown:IsVisible() and not instancePopup:IsShown() and not (GetCurrentKeyBoardFocus and GetCurrentKeyBoardFocus()) and not AzerothCompendium:IsPlayerMovingSafe()
        if consume then
            sel.consumed = true
            sel:SetPropagateKeyboardInput(false)
            instancePopup:Open()
        end
    end)

    tabKey:SetScript("OnKeyUp", function(sel)
        if sel.consumed and not InCombatLockdown() then
            sel.consumed = false
            sel:SetPropagateKeyboardInput(true)
        end
    end)

    if instanceControl.DecrementButton then instanceControl.DecrementButton:Hide() end
    if instanceControl.IncrementButton then instanceControl.IncrementButton:Hide() end
    local filterControl = CreateTemplated("Frame", nil, instanceControl, {"SettingsDropdownWithButtonsTemplate"})
    filterControl:SetSize(150, 22)
    filterControl:SetPoint("LEFT", instanceDropdown, "RIGHT", 8, 0)
    if filterControl.DecrementButton then filterControl.DecrementButton:Hide() end
    if filterControl.IncrementButton then filterControl.IncrementButton:Hide() end
    local filterDropdown = filterControl.Dropdown
    if filterDropdown == nil then
        filterDropdown = CreateTemplated("Button", nil, filterControl, {"UIPanelButtonTemplate"})
        local filterArrow = filterDropdown:CreateTexture(nil, "ARTWORK")
        filterArrow:SetSize(16, 16)
        filterArrow:SetPoint("RIGHT", filterDropdown, "RIGHT", -3, 0)
        filterArrow:SetTexture("Interface\\Buttons\\UI-ScrollBar-ScrollDownButton-Up")
    end
    filterDropdown:ClearAllPoints()
    filterDropdown:SetPoint("LEFT", filterControl, "LEFT", 0, 0)
    filterDropdown:SetSize(150, 22)
    local filterPopup = CreateFrame("Frame", nil, compendium)
    filterPopup:SetFrameStrata("DIALOG")
    filterPopup:SetFrameLevel(compendium:GetFrameLevel() + 60)
    filterPopup:SetPoint("TOPLEFT", filterDropdown, "BOTTOMLEFT", 0, -4)
    filterPopup:SetClampedToScreen(true)
    filterPopup:EnableMouse(true)
    filterPopup.background = filterPopup:CreateTexture(nil, "BACKGROUND")
    filterPopup.background:SetAllPoints(filterPopup)
    filterPopup.background:SetColorTexture(0.04, 0.04, 0.05, 1)
    filterPopup:Hide()
    filterPopup.closeOwner = filterDropdown
    tinsert(compendium.autoClosePopups, filterPopup)
    filterDropdown:SetScript("OnClick", function()
        if filterPopup:IsShown() then
            filterPopup:Hide()
        else
            instancePopup:Hide()
            filterPopup:Show()
        end
    end)
    filterDropdown:SetScript("OnHide", function() filterPopup:Hide() end)
    compendium.filterDropdown = filterDropdown
    local levelFilter = nil
    if AzerothCompendium:CheckTemplates("WowStyle1DropdownTemplate") then
        levelFilter = CreateTemplated("DropdownButton", nil, filterPopup, {"WowStyle1DropdownTemplate"})
        levelFilter:SetupMenu(function(_, rootDescription)
            if levelFilter.AcoChoices == nil then return end
            for _, mode in ipairs(levelFilter:AcoChoices()) do
                rootDescription:CreateRadio(levelFilter:AcoChoiceText(mode), function() return AzerothCompendium:GetLevelFilterMode() == mode end, function() levelFilter:AcoSelect(mode) end)
            end
        end)
    else
        levelFilter = CreateTemplated("Button", nil, filterPopup, {"UIPanelButtonTemplate"})
        levelFilter:SetScript("OnClick", function(sel)
            local entries = {}
            for _, mode in ipairs(sel:AcoChoices()) do
                tinsert(entries, {
                    text = sel:AcoChoiceText(mode),
                    checked = function() return AzerothCompendium:GetLevelFilterMode() == mode end,
                    func = function() sel:AcoSelect(mode) end
                })
            end
            AzerothCompendium:ShowContextMenu(sel, entries)
        end)
        levelFilter.arrow = levelFilter:CreateTexture(nil, "ARTWORK")
        levelFilter.arrow:SetSize(16, 16)
        levelFilter.arrow:SetPoint("RIGHT", levelFilter, "RIGHT", -3, 0)
        levelFilter.arrow:SetTexture("Interface\\Buttons\\UI-ScrollBar-ScrollDownButton-Up")
    end

    levelFilter:SetSize(180, 22)
    function levelFilter:AcoChoices()
        if listKind == "dungeon" then return {"all", "mine", "max"} end
        return {"all", "max"}
    end

    function levelFilter:AcoChoiceText(mode)
        if mode == "mine" then return AzerothCompendium:Trans("LID_ONLYRELEVANT") end
        if mode == "max" then return AzerothCompendium:Trans("LID_ONLYMAXLEVEL", nil, AzerothCompendium:GetMaxLevel()) end
        return AzerothCompendium:Trans("LID_ALLLEVELS")
    end

    function levelFilter:AcoSelect(mode)
        ACOTABPC = ACOTABPC or {}
        ACOTABPC.ONLYRELEVANT = mode == "mine"
        ACOTABPC.ONLYMAXLEVEL = mode == "max"
        RefreshInstances()
        if instancePopup:IsShown() then instancePopup:UpdateHeight() end
        filterDropdown:Refresh()
    end

    levelFilter:HookScript("OnEnter", function(sel)
        local mode = AzerothCompendium:GetLevelFilterMode()
        GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
        GameTooltip:SetText(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_LEVELFILTER")))
        if mode == "mine" then GameTooltip:AddLine(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_ONLYRELEVANTHINT")), 1, 1, 1, true) end
        if mode == "max" then GameTooltip:AddLine(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_ONLYMAXLEVELHINT", nil, AzerothCompendium:GetMaxLevel())), 1, 1, 1, true) end
        GameTooltip:Show()
    end)
    levelFilter:HookScript("OnLeave", function() GameTooltip:Hide() end)
    filterPopup.keepOpen = function()
        for _, control in ipairs({levelFilter, compendium.continentControl}) do
            if control and control.IsMenuOpen ~= nil and control:IsMenuOpen() then return true end
        end
        return false
    end
    compendium.levelFilter = levelFilter

    local hideForeverFilter = CreateTemplated("CheckButton", "AzerothCompendiumHideForeverFilter", filterPopup, {"UICheckButtonTemplate", "ChatConfigCheckButtonTemplate"})
    hideForeverFilter:SetSize(24, 24)
    hideForeverFilter:SetPoint("TOPLEFT", filterPopup, "TOPLEFT", 6, -34)
    hideForeverFilter:SetChecked(type(ACOTABPC) == "table" and ACOTABPC.HIDENEWFOREVER == true)
    local hideForeverLabel = hideForeverFilter:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    hideForeverLabel:SetPoint("LEFT", hideForeverFilter, "RIGHT", 2, 0)
    hideForeverLabel:SetText(AzerothCompendium:Trans("LID_HIDENEWFOREVER"))
    hideForeverFilter:SetScript("OnClick", function(sel)
        ACOTABPC = ACOTABPC or {}
        ACOTABPC.HIDENEWFOREVER = sel:GetChecked() == true
        RefreshInstances()
        if instancePopup:IsShown() then instancePopup:UpdateHeight() end
    end)
    hideForeverFilter:SetScript("OnEnter", function(sel)
        GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
        GameTooltip:SetText(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_HIDENEWFOREVER")))
        GameTooltip:AddLine(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_HIDENEWFOREVERHINT")), 1, 1, 1, true)
        GameTooltip:Show()
    end)
    hideForeverFilter:SetScript("OnLeave", function() GameTooltip:Hide() end)
    compendium.hideForeverFilter = hideForeverFilter
    compendium.hideForeverLabel = hideForeverLabel
    local hideCompletedFilter = CreateTemplated("CheckButton", "AzerothCompendiumHideCompletedFilter", filterPopup, {"UICheckButtonTemplate", "ChatConfigCheckButtonTemplate"})
    hideCompletedFilter:SetSize(24, 24)
    hideCompletedFilter:SetPoint("TOPLEFT", filterPopup, "TOPLEFT", 6, -34)
    hideCompletedFilter:SetChecked(type(ACOTABPC) == "table" and ACOTABPC.HIDECOMPLETED == true)
    local hideCompletedLabel = hideCompletedFilter:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    hideCompletedLabel:SetPoint("LEFT", hideCompletedFilter, "RIGHT", 2, 0)
    hideCompletedLabel:SetText(AzerothCompendium:Trans("LID_HIDECOMPLETED"))
    hideCompletedFilter:SetScript("OnClick", function(sel)
        ACOTABPC = ACOTABPC or {}
        ACOTABPC.HIDECOMPLETED = sel:GetChecked() == true
        RefreshInstances()
        if instancePopup:IsShown() then instancePopup:UpdateHeight() end
    end)
    hideCompletedFilter:SetScript("OnEnter", function(sel)
        GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
        GameTooltip:SetText(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_HIDECOMPLETED")))
        GameTooltip:AddLine(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_HIDECOMPLETEDHINT")), 1, 1, 1, true)
        GameTooltip:Show()
    end)
    hideCompletedFilter:SetScript("OnLeave", function() GameTooltip:Hide() end)
    compendium.hideCompletedFilter = hideCompletedFilter
    compendium.hideCompletedLabel = hideCompletedLabel
    compendium.hideCompletedRealsFilter = CreateTemplated("CheckButton", "AzerothCompendiumHideCompletedRealsFilter", filterPopup, {"UICheckButtonTemplate", "ChatConfigCheckButtonTemplate"})
    compendium.hideCompletedRealsFilter:SetSize(24, 24)
    compendium.hideCompletedRealsFilter:SetPoint("TOPLEFT", filterPopup, "TOPLEFT", 6, -34)
    compendium.hideCompletedRealsFilter:SetChecked(type(ACOTABPC) == "table" and ACOTABPC.HIDECOMPLETEDREALS == true)
    compendium.hideCompletedRealsLabel = compendium.hideCompletedRealsFilter:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    compendium.hideCompletedRealsLabel:SetPoint("LEFT", compendium.hideCompletedRealsFilter, "RIGHT", 2, 0)
    compendium.hideCompletedRealsLabel:SetText(AzerothCompendium:Trans("LID_HIDECOMPLETEDREALS"))
    compendium.hideCompletedRealsFilter.label = compendium.hideCompletedRealsLabel
    compendium.hideCompletedRealsFilter:SetScript("OnClick", function(sel)
        ACOTABPC = ACOTABPC or {}
        ACOTABPC.HIDECOMPLETEDREALS = sel:GetChecked() == true
        RefreshInstances()
        if instancePopup:IsShown() then instancePopup:UpdateHeight() end
    end)
    compendium.hideCompletedRealsFilter:SetScript("OnEnter", function(sel)
        GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
        GameTooltip:SetText(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_HIDECOMPLETEDREALS")))
        GameTooltip:AddLine(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_HIDECOMPLETEDREALSHINT")), 1, 1, 1, true)
        GameTooltip:Show()
    end)
    compendium.hideCompletedRealsFilter:SetScript("OnLeave", function() GameTooltip:Hide() end)
    filterPopup.spoilerFilter = CreateTemplated("CheckButton", "AzerothCompendiumSpoilerFilter", filterPopup, {"UICheckButtonTemplate", "ChatConfigCheckButtonTemplate"})
    filterPopup.spoilerFilter:SetSize(24, 24)
    filterPopup.spoilerFilter:SetChecked(type(ACOTABPC) == "table" and ACOTABPC.SPOILERFREE == true)
    filterPopup.spoilerFilter.label = filterPopup.spoilerFilter:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    filterPopup.spoilerFilter.label:SetPoint("LEFT", filterPopup.spoilerFilter, "RIGHT", 2, 0)
    filterPopup.spoilerFilter.label:SetText(AzerothCompendium:Trans("LID_SPOILERFREE"))
    filterPopup.spoilerFilter:SetScript("OnClick", function(sel)
        ACOTABPC = ACOTABPC or {}
        ACOTABPC.SPOILERFREE = sel:GetChecked() == true
        AzerothCompendium:RefreshCompendium()
    end)
    filterPopup.spoilerFilter:SetScript("OnEnter", function(sel)
        GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
        GameTooltip:SetText(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_SPOILERFREE")))
        GameTooltip:AddLine(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_SPOILERFREEHINT")), 1, 1, 1, true)
        GameTooltip:Show()
    end)
    filterPopup.spoilerFilter:SetScript("OnLeave", function() GameTooltip:Hide() end)
    compendium.spoilerFilter = filterPopup.spoilerFilter
    function filterDropdown:Refresh()
        local dungeon = listKind == "dungeon"
        local forever = dungeon and AzerothCompendium:GetFlavor() == FLAVOR_FOREVER
        local count = 0
        if type(ACOTABPC) == "table" then
            if AzerothCompendium:GetLevelFilterMode() ~= "all" then count = count + 1 end
            if forever and ACOTABPC.HIDENEWFOREVER == true then count = count + 1 end
            if dungeon and ACOTABPC.HIDECOMPLETED == true then count = count + 1 end
            if dungeon and AzerothCompendium:IsDailyRealsActive() and ACOTABPC.HIDECOMPLETEDREALS == true then count = count + 1 end
        end
        local faction = listKind == "faction"
        if (listKind == "dungeon" or listKind == "raid") and AzerothCompendium:GetSelectedContinent() ~= nil then count = count + 1 end
        if not faction and AzerothCompendium:IsClassFilterOn() == true then count = count + 1 end
        if not faction and AzerothCompendium:IsOnlyMyProfessions() == true then count = count + 1 end
        local text = AzerothCompendium:Trans("LID_FILTER")
        if count > 0 then text = "|cffffd100" .. AzerothCompendium:Trans("LID_FILTERACTIVE") .. " (" .. count .. ")|r" end
        if self.SetDefaultText then self:SetDefaultText(text) end
        if self.SetText then self:SetText(text) end
        local fontString = self.GetFontString and self:GetFontString() or self.Text
        local width = max(150, fontString and fontString:GetStringWidth() + 40 or 150)
        if AzerothCompendium.Theme:IsModern() then width = max(70, fontString and fontString:GetStringWidth() + 44 or 70) end
        self:SetWidth(width)
        filterControl:SetWidth(width)
        local inline = compendium.overviewActive == true and compendium.overview ~= nil and (listKind == "dungeon" or listKind == "raid" or faction)
        filterControl:SetShown((listKind == "dungeon" or listKind == "raid" or faction) and not inline)
        if inline then filterPopup:Hide() end
        if inline and compendium.overviewFilterBar == nil then
            compendium.overviewFilterBar = CreateFrame("Frame", nil, compendium.overview)
            compendium.overviewFilterBar:SetHeight(26)
            compendium.overviewFilterBar:SetPoint("BOTTOMLEFT", compendium.overview, "TOPLEFT", 0, 4)
        end
        hideForeverFilter:SetChecked(type(ACOTABPC) == "table" and ACOTABPC.HIDENEWFOREVER == true)
        hideCompletedFilter:SetChecked(type(ACOTABPC) == "table" and ACOTABPC.HIDECOMPLETED == true)
        compendium.hideCompletedRealsFilter:SetChecked(type(ACOTABPC) == "table" and ACOTABPC.HIDECOMPLETEDREALS == true)
        AzerothCompendium:SetDropdownText(levelFilter, levelFilter:AcoChoiceText(AzerothCompendium:GetLevelFilterMode()))
        levelFilter:SetWidth(200)
        local classFilter = compendium.factionToggle and compendium.factionToggle.classFilter
        local profFilter = compendium.factionToggle and compendium.factionToggle.professionFilter
        local continent = compendium.continentControl
        local grouped = listKind == "dungeon" or listKind == "raid"
        filterPopup.spoilerFilter:SetChecked(type(ACOTABPC) == "table" and ACOTABPC.SPOILERFREE == true)
        local rows = {}
        local visibilityButton = compendium.dungeonVisibilityButton
        if visibilityButton then
            visibilityButton:SetShown(inline and dungeon)
            if inline and dungeon then
                visibilityButton:SetText(AzerothCompendium:Trans(compendium.editDungeonVisibility and "LID_DUNGEONVISIBILITYDONE" or "LID_DUNGEONVISIBILITY"))
                visibilityButton:SetWidth(visibilityButton:GetFontString():GetStringWidth() + 24)
                tinsert(rows, visibilityButton)
            end
        end
        if continent and grouped then
            continent:SetSize(170, 22)
            tinsert(rows, continent)
        end
        if faction then
            levelFilter:Hide()
            if classFilter then classFilter:Hide() end
            if profFilter then profFilter:Hide() end
        else
            tinsert(rows, levelFilter)
        end
        if forever then tinsert(rows, hideForeverFilter) end
        if dungeon then tinsert(rows, hideCompletedFilter) end
        if dungeon and AzerothCompendium:IsDailyRealsActive() then tinsert(rows, compendium.hideCompletedRealsFilter) end
        if classFilter and not faction then
            classFilter:SetChecked(AzerothCompendium:IsClassFilterOn() == true)
            tinsert(rows, classFilter)
        end
        if profFilter and not faction then
            profFilter:SetChecked(AzerothCompendium:IsOnlyMyProfessions() == true)
            tinsert(rows, profFilter)
        end
        local popupWidth = 160
        local inlineX = 0
        for _, check in ipairs({hideForeverFilter, hideCompletedFilter, compendium.hideCompletedRealsFilter, filterPopup.spoilerFilter}) do
            check:Hide()
        end
        if continent and not grouped then continent:Hide() end
        local inlineLine, inlineRight = 1, 0
        local overviewWidth = compendium.overview and compendium.overview:GetWidth() or 0
        local toggle = compendium.factionToggle
        local firstLimit = overviewWidth - (toggle and toggle:GetWidth() + 20 or 110)
        local scaleSlider = compendium.overviewScaleSlider
        local sliderLabelWidth = scaleSlider and scaleSlider.text:GetStringWidth() or 0
        if inline and scaleSlider then firstLimit = firstLimit - scaleSlider:GetWidth() - sliderLabelWidth - 18 end
        for index, check in ipairs(rows) do
            local label = check == hideForeverFilter and hideForeverLabel or check == hideCompletedFilter and hideCompletedLabel or check.label
            local rowWidth = (check == levelFilter or check == continent or check == visibilityButton) and check:GetWidth() or label:GetStringWidth() + 28
            check:ClearAllPoints()
            if inline then
                local limit = inlineLine == 1 and firstLimit or overviewWidth
                if inlineX > 0 and overviewWidth > 0 and inlineX + rowWidth > limit then
                    inlineLine = inlineLine + 1
                    inlineX = 0
                end
                check:SetParent(compendium.overviewFilterBar)
                check:SetPoint("LEFT", compendium.overviewFilterBar, "TOPLEFT", inlineX, -13 - (inlineLine - 1) * 28)
                inlineX = inlineX + rowWidth + 12
                inlineRight = max(inlineRight, inlineX)
            else
                check:SetParent(filterPopup)
                check:SetPoint("TOPLEFT", filterPopup, "TOPLEFT", 6, -6 - (index - 1) * 28)
            end
            check:Show()
            popupWidth = max(popupWidth, rowWidth + 16)
        end
        local extraLines = inline and inlineLine - 1 or 0
        if compendium.overviewFilterBar then
            compendium.overviewFilterBar:SetWidth(max(1, inlineRight))
            compendium.overviewFilterBar:SetHeight(26 + extraLines * 28)
            compendium.overviewFilterBar:ClearAllPoints()
            compendium.overviewFilterBar:SetPoint("TOPLEFT", compendium.overview, "TOPLEFT", 0, 30 + extraLines * 28)
        end
        if scaleSlider and toggle then
            scaleSlider.text:ClearAllPoints()
            scaleSlider.text:SetPoint("LEFT", scaleSlider, "RIGHT", 6, 0)
            scaleSlider:ClearAllPoints()
            scaleSlider:SetPoint("RIGHT", toggle.factionSeparator or toggle, "LEFT", -sliderLabelWidth - 14, 0)
        end
        if inline and toggle then
            toggle:ClearAllPoints()
            toggle:SetPoint("BOTTOMRIGHT", compendium.overview, "TOPRIGHT", -2, 4 + extraLines * 28)
        end
        if compendium.overview then
            local layout = AzerothCompendium:GetContentLayout()
            compendium.overview:SetPoint("TOPLEFT", compendium, "TOPLEFT", layout.left, -layout.top - extraLines * 28)
        end
        filterPopup:SetSize(popupWidth, 8 + #rows * 28)
    end
    filterDropdown:SetScript("OnEnter", function(sel)
        GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
        GameTooltip:SetText(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_FILTER")))
        local active = false
        if type(ACOTABPC) == "table" then
            local dungeon = listKind == "dungeon"
            if AzerothCompendium:GetLevelFilterMode() ~= "all" then
                GameTooltip:AddLine(levelFilter:AcoChoiceText(AzerothCompendium:GetLevelFilterMode()), 1, 0.82, 0)
                active = true
            end
            if dungeon and ACOTABPC.HIDECOMPLETED == true then
                GameTooltip:AddLine(AzerothCompendium:Trans("LID_HIDECOMPLETED"), 1, 0.82, 0)
                active = true
            end
            if dungeon and AzerothCompendium:IsDailyRealsActive() and ACOTABPC.HIDECOMPLETEDREALS == true then
                GameTooltip:AddLine(AzerothCompendium:Trans("LID_HIDECOMPLETEDREALS"), 1, 0.82, 0)
                active = true
            end
            if dungeon and AzerothCompendium:GetFlavor() == FLAVOR_FOREVER and ACOTABPC.HIDENEWFOREVER == true then
                GameTooltip:AddLine(AzerothCompendium:Trans("LID_HIDENEWFOREVER"), 1, 0.82, 0)
                active = true
            end
        end
        if AzerothCompendium:IsClassFilterOn() == true then
            GameTooltip:AddLine(AzerothCompendium:Trans("LID_ONLYOWNCLASS"), 1, 0.82, 0)
            active = true
        end
        if AzerothCompendium:IsOnlyMyProfessions() == true then
            GameTooltip:AddLine(AzerothCompendium:Trans("LID_ONLYMYPROFESSIONS"), 1, 0.82, 0)
            active = true
        end
        if AzerothCompendium:IsSpoilerFree() then
            GameTooltip:AddLine(AzerothCompendium:Trans("LID_SPOILERFREE"), 1, 0.82, 0)
            active = true
        end
        local continent = AzerothCompendium:GetSelectedContinent()
        if continent ~= nil and (listKind == "dungeon" or listKind == "raid") then
            GameTooltip:AddLine(AzerothCompendium:Trans("LID_CONTINENT_" .. strupper(continent)), 1, 0.82, 0)
            active = true
        end
        if active then GameTooltip:AddLine(AzerothCompendium:Trans("LID_FILTERACTIVEHINT"), 1, 1, 1, true) end
        GameTooltip:Show()
    end)
    filterDropdown:SetScript("OnLeave", function() GameTooltip:Hide() end)
    hideForeverFilter:HookScript("OnClick", function() filterDropdown:Refresh() end)
    hideCompletedFilter:HookScript("OnClick", function() filterDropdown:Refresh() end)
    instanceDropdown:HookScript("OnClick", function() filterPopup:Hide() end)
    compendium:HookScript("OnHide", function() filterPopup:Hide() end)
    local function GetContinentText(continent)
        if continent == nil then return AzerothCompendium:Trans("LID_ALLCONTINENTS") end
        return AzerothCompendium:Trans("LID_CONTINENT_" .. strupper(continent))
    end

    local function SelectContinent(continent)
        AzerothCompendium:SetSelectedContinent(continent)
        RefreshInstances()
        if compendium.updateInstanceSelection then compendium.updateInstanceSelection() end
        if instancePopup:IsShown() then instancePopup:UpdateHeight() end
    end

    local function GetContinentChoices()
        local choices = {false}
        for _, continent in ipairs(AzerothCompendium:GetContinents()) do
            tinsert(choices, continent)
        end
        return choices
    end

    local continentControl = nil
    if AzerothCompendium:CheckTemplates("WowStyle1DropdownTemplate") then
        continentControl = CreateTemplated("DropdownButton", nil, instanceControl, {"WowStyle1DropdownTemplate"})
        continentControl:SetupMenu(function(_, rootDescription)
            for _, choice in ipairs(GetContinentChoices()) do
                local continent = choice or nil
                rootDescription:CreateRadio(GetContinentText(continent), function() return AzerothCompendium:GetSelectedContinent() == continent end, function() SelectContinent(continent) end)
            end
        end)
    else
        continentControl = CreateTemplated("Button", nil, instanceControl, {"UIPanelButtonTemplate"})
        continentControl:SetScript("OnClick", function(sel)
            local entries = {}
            for _, choice in ipairs(GetContinentChoices()) do
                local continent = choice or nil
                tinsert(entries, {
                    text = GetContinentText(continent),
                    checked = function() return AzerothCompendium:GetSelectedContinent() == continent end,
                    func = function() SelectContinent(continent) end
                })
            end
            AzerothCompendium:ShowContextMenu(sel, entries)
        end)
        local continentArrow = continentControl:CreateTexture(nil, "ARTWORK")
        continentArrow:SetSize(16, 16)
        continentArrow:SetPoint("RIGHT", continentControl, "RIGHT", -3, 0)
        continentArrow:SetTexture("Interface\\Buttons\\UI-ScrollBar-ScrollDownButton-Up")
    end

    continentControl:SetSize(190, 22)
    continentControl:SetPoint("LEFT", compendium, "TOPLEFT", 59, -11)
    function continentControl:Refresh()
        local border = compendium.NineSlice
        self:SetFrameLevel(max(self:GetParent():GetFrameLevel() + 1, border and border:GetFrameLevel() + 2 or 0))
        self:SetShown(listKind == "dungeon" or listKind == "raid")
        AzerothCompendium:SetDropdownText(self, GetContinentText(AzerothCompendium:GetSelectedContinent()))
    end

    continentControl:HookScript("OnEnter", function(sel)
        GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
        GameTooltip:SetText(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_CONTINENT")))
        GameTooltip:Show()
    end)
    continentControl:HookScript("OnLeave", function() GameTooltip:Hide() end)
    compendium.continentControl = continentControl
    local overviewControl = CreateTemplated("Frame", nil, instanceControl, {"SettingsDropdownWithButtonsTemplate"})
    overviewControl:SetSize(102, 22)
    if overviewControl.DecrementButton then overviewControl.DecrementButton:Hide() end
    if overviewControl.IncrementButton then overviewControl.IncrementButton:Hide() end
    local overviewButton = overviewControl.Dropdown or AzerothCompendium:CreateMenuButton(nil, overviewControl)
    overviewButton:SetSize(102, 22)
    overviewButton:ClearAllPoints()
    overviewButton:SetPoint("RIGHT", instanceDropdown, "LEFT", -8, 0)
    overviewControl:ClearAllPoints()
    overviewControl:SetAllPoints(overviewButton)
    overviewControl:EnableMouse(false)
    AzerothCompendium:SetDropdownText(overviewButton, AzerothCompendium:Trans("LID_OVERVIEW"))
    overviewButton:SetScript("OnClick", function()
        compendium.overviewActive = true
        instancePopup:Hide()
        RefreshInstances()
        compendium.overview:ScrollToTop()
        SaveNavigationState()
    end)
    compendium.overviewButton = overviewButton
    overviewButton.acoSegment = function() return compendium.overviewActive == true end
    instanceDropdown.acoSegment = function() return not compendium.overviewActive or not overviewButton:IsShown() end
    filterDropdown.acoSegment = function() return filterPopup:IsShown() end
    instanceDropdown.acoDropdown = true
    filterDropdown.acoDropdown = true
    local segmentGroup = CreateFrame("Frame", nil, instanceControl)
    segmentGroup:SetFrameLevel(instanceControl:GetFrameLevel())
    segmentGroup.acoSegmentGroup = true
    segmentGroup:Hide()
    filterPopup:HookScript("OnShow", function() AzerothCompendium.Theme:UpdateFrame(filterDropdown) end)
    filterPopup:HookScript("OnHide", function() AzerothCompendium.Theme:UpdateFrame(filterDropdown) end)
    function instanceControl:ApplyHeaderLayout()
        self:ClearAllPoints()
        overviewButton:ClearAllPoints()
        filterControl:ClearAllPoints()
        segmentGroup:ClearAllPoints()
        if not AzerothCompendium.Theme:IsModern() then
            self:SetPoint("LEFT", compendium, "TOPLEFT", 169, -42)
            overviewButton:SetSize(102, 22)
            overviewButton:SetPoint("RIGHT", instanceDropdown, "LEFT", -8, 0)
            filterControl:SetPoint("LEFT", instanceDropdown, "RIGHT", 8, 0)
            instanceDropdown:SetHeight(22)
            filterDropdown:SetHeight(22)
            segmentGroup:Hide()
            return
        end

        local layout = AzerothCompendium.ContentLayoutModern
        local grouped = AzerothCompendium:IsGroupedKind(listKind)
        local overviewText = overviewButton.Text or (overviewButton.GetFontString and overviewButton:GetFontString())
        overviewButton:SetSize(max(80, (overviewText and overviewText:GetStringWidth() or 60) + 28), layout.headerHeight - 6)
        instanceDropdown:SetHeight(layout.headerHeight - 6)
        filterDropdown:SetHeight(layout.headerHeight - 6)
        if grouped then
            overviewButton:SetPoint("LEFT", compendium, "TOPLEFT", layout.railLeft + 3, layout.headerY)
            self:SetPoint("LEFT", overviewButton, "RIGHT", 2, 0)
        else
            self:SetPoint("LEFT", compendium, "TOPLEFT", layout.railLeft + 3, layout.headerY)
        end

        filterControl:SetPoint("LEFT", instanceDropdown, "RIGHT", 2, 0)
        segmentGroup:SetPoint("LEFT", grouped and overviewButton or instanceDropdown, "LEFT", -3, 0)
        segmentGroup:SetPoint("RIGHT", filterControl:IsShown() and filterDropdown or instanceDropdown, "RIGHT", 3, 0)
        segmentGroup:SetHeight(layout.headerHeight)
        segmentGroup:Show()
        for _, segment in ipairs({overviewButton, instanceDropdown, filterDropdown}) do
            AzerothCompendium.Theme:UpdateFrame(segment)
        end
    end

    local overview = CreateScroller(compendium, 158, function(scroller)
        local row = CreateFrame("Frame", nil, scroller)
        row.tiles = {}
        row.headerIcon = row:CreateTexture(nil, "OVERLAY")
        row.headerIcon:SetSize(16, 16)
        row.headerIcon:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", 4, 8)
        row.header = row:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        row.header:SetPoint("LEFT", row.headerIcon, "RIGHT", 4, 0)
        row:SetScript("OnMouseUp", function(sel, button)
            local entries = sel.headerEntry
            if button ~= "LeftButton" or entries == nil then return end
            ACOTABPC.INSTANCEGROUPS[entries.key] = not ACOTABPC.INSTANCEGROUPS[entries.key] or nil
            compendium:RefreshOverview()
        end)
        row.header:SetJustifyH("LEFT")
        row.headerCount = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        row.headerCount:SetPoint("LEFT", row.header, "RIGHT", 8, 0)
        row.headerCount:SetTextColor(0.7, 0.7, 0.7)
        row.headerLine = row:CreateTexture(nil, "ARTWORK")
        row.headerLine:SetHeight(1)
        row.headerLine:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", 0, 2)
        row.headerLine:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", 0, 2)
        row.headerLine:SetColorTexture(1, 0.82, 0, 0.35)
        function row:Update(entries)
            local header = entries.overviewHeader == true
            self.headerEntry = header and not compendium.editDungeonVisibility and entries or nil
            self:EnableMouse(self.headerEntry ~= nil)
            self.header:SetShown(header)
            self.headerIcon:SetShown(header)
            self.headerCount:SetShown(header)
            self.headerLine:SetShown(header)
            if self.stripe then self.stripe:SetShown(not header) end
            if header then
                AzerothCompendium.Theme:SetCollapseIcon(self.headerIcon, entries.collapsed)
                self.header:SetText(entries.label)
                self.headerCount:SetText(entries.count)
                for _, tile in ipairs(self.tiles) do tile:Hide() end
                return
            end

            local width = compendium.overviewTileWidth
            local scale = compendium.overviewTileScale or 1
            for index, inst in ipairs(entries) do
                local tile = self.tiles[index]
                if tile == nil then
                    tile = CreateTextRow(self, function(entry)
                        if compendium.editDungeonVisibility then
                            ACOTABPC = ACOTABPC or {}
                            ACOTABPC.HIDDENDUNGEONS = ACOTABPC.HIDDENDUNGEONS or {}
                            ACOTABPC.HIDDENDUNGEONS[GetInstanceKey(entry)] = not IsDungeonHidden(entry) or nil
                            RefreshInstances()
                            return
                        end
                        middleKind = "map"
                        OnInstanceClick(entry)
                    end)
                    AddLoadingScreen(tile)
                    TILE_STYLE.Apply(tile)
                    tile.visibility = CreateFrame("CheckButton", nil, tile, "UICheckButtonTemplate")
                    tile.visibility:SetSize(28, 28)
                    tile.visibility:SetPoint("TOPRIGHT", tile, "TOPRIGHT", -4, -4)
                    tile.visibility:EnableMouse(false)
                    self.tiles[index] = tile
                end
                tile.entry = inst
                tile:ClearAllPoints()
                tile:SetPoint("TOPLEFT", self, "TOPLEFT", (index - 1) * (width + 8), 0)
                tile:SetSize(width, 150 * scale)
                UpdateInstanceRow(tile, inst)
                tile.visibility:SetShown(compendium.editDungeonVisibility == true)
                tile.visibility:SetChecked(not IsDungeonHidden(inst))
                tile:SetAlpha(compendium.editDungeonVisibility and IsDungeonHidden(inst) and 0.55 or 1)
                tile:Show()
            end
            for index = #entries + 1, #self.tiles do self.tiles[index]:Hide() end
        end
        return row
    end, 0, 6, true)
    AzerothCompendium:AnchorContent(overview)
    overview:EnableEmptyText()
    overview:Hide()
    overview:HookScript("OnShow", function()
        AzerothCompendium:After(0, function()
            if compendium.filterDropdown and compendium.filterDropdown.Refresh then compendium.filterDropdown:Refresh() end
        end, "AzerothCompendium:OverviewFilterBar")
    end)
    compendium.overview = overview
    compendium.dungeonVisibilityButton = CreateTemplated("Button", nil, overview, {"UIPanelButtonTemplate"})
    compendium.dungeonVisibilityButton:SetHeight(24)
    compendium.dungeonVisibilityButton:Hide()
    compendium.dungeonVisibilityButton:SetScript("OnClick", function()
        compendium.editDungeonVisibility = not compendium.editDungeonVisibility or nil
        instancePopup:Hide()
        compendium:RefreshOverview()
        filterDropdown:Refresh()
        overview:ScrollToTop()
    end)
    local scaleSlider = CreateTemplated("Slider", "AzerothCompendiumOverviewScaleSlider", overview, {"MinimalSliderTemplate", "UISliderTemplate", "OptionsSliderTemplate"})
    scaleSlider:SetOrientation("HORIZONTAL")
    scaleSlider:SetSize(110, 16)
    scaleSlider:SetPoint("RIGHT", overview, "TOPRIGHT", -108, 17)
    scaleSlider:SetMinMaxValues(50, 160)
    scaleSlider:SetValueStep(5)
    if scaleSlider.SetObeyStepOnDrag then scaleSlider:SetObeyStepOnDrag(true) end
    for _, region in ipairs({"Low", "High", "Text"}) do
        local label = scaleSlider[region] or _G["AzerothCompendiumOverviewScaleSlider" .. region]
        if label then label:Hide() end
    end
    scaleSlider.text = scaleSlider:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    scaleSlider.text:SetPoint("LEFT", scaleSlider, "RIGHT", 6, 0)
    scaleSlider:SetValue(floor(AzerothCompendium:GetOverviewTileScale() * 100 + 0.5))
    scaleSlider.text:SetText(format("%d%%", scaleSlider:GetValue()))
    scaleSlider:SetScript("OnValueChanged", function(sel, value)
        value = floor(value / 5 + 0.5) * 5
        sel.text:SetText(format("%d%%", value))
        if abs(value / 100 - AzerothCompendium:GetOverviewTileScale()) < 0.001 then return end
        AzerothCompendium:SetConfig("OVERVIEWTILESCALE", value / 100)
        compendium:RefreshOverview()
        if compendium.filterDropdown and compendium.filterDropdown.Refresh then compendium.filterDropdown:Refresh() end
    end)
    scaleSlider:EnableMouseWheel(true)
    scaleSlider:SetScript("OnMouseWheel", function(sel, delta) sel:SetValue(sel:GetValue() + delta * 5) end)
    scaleSlider:SetScript("OnEnter", function(sel)
        GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
        GameTooltip:SetText(AzerothCompendium:Trans("LID_TILESIZE"))
        GameTooltip:Show()
    end)
    scaleSlider:SetScript("OnLeave", function() GameTooltip:Hide() end)
    compendium.overviewScaleSlider = scaleSlider
    function compendium:RefreshOverview()
        local viewport = self.overview:GetViewport()
        local width = viewport and viewport:GetWidth() or 0
        if width <= 0 then
            self.overview.layoutDirty = true
            self.overview:QueueRefresh()
            return
        end

        self.overviewLayoutWidth = width
        self.overview.lastViewHeight = viewport and viewport:GetHeight() or 0
        local scale = AzerothCompendium:GetOverviewTileScale()
        self.overviewTileScale = scale
        self.overview:SetRowHeight(150 * scale + 8)
        self.overviewColumns = max(1, floor((width + 8) / (300 * scale + 8)))
        self.overviewTileWidth = max(1, (width - (self.overviewColumns - 1) * 8) / self.overviewColumns)
        local rows = {}
        local list, hidden = GetInstanceList(self.editDungeonVisibility)
        if self.editDungeonVisibility then
            self.overview:SetBanner(nil)
        else
            AzerothCompendium:UpdateInstanceFilterBanner(self.overview, hidden)
        end
        local groups = {{entries = list}}
        if #list > 0 and AzerothCompendium:HasKindCategories(listKind) then groups = AzerothCompendium:GetKindCategoryGroups(listKind, list) end
        ACOTABPC = ACOTABPC or {}
        ACOTABPC.INSTANCEGROUPS = ACOTABPC.INSTANCEGROUPS or {}
        for _, group in ipairs(groups) do
            local collapsed = false
            if group.label then
                local key = listKind .. ":" .. group.category
                collapsed = not self.editDungeonVisibility and ACOTABPC.INSTANCEGROUPS[key] == true and searchText == ""
                tinsert(rows, {
                    overviewHeader = true,
                    key = key,
                    collapsed = collapsed,
                    label = group.label,
                    count = #group.entries,
                    rowHeight = 30
                })
            end

            local first = #rows
            if not collapsed then
                for index, inst in ipairs(group.entries) do
                    local rowIndex = first + floor((index - 1) / self.overviewColumns) + 1
                    rows[rowIndex] = rows[rowIndex] or {}
                    tinsert(rows[rowIndex], inst)
                end
            end
        end
        local sameKind = self.overview.lastKind == listKind
        self.overview.lastKind = listKind
        self.overview:SetData(rows, sameKind)
        local focus = self.overviewFocus
        if focus then
            self.overviewFocus = nil
            for index, row in ipairs(rows) do
                if not row.overviewHeader then
                    for _, inst in ipairs(row) do
                        if inst == focus or (focus.id ~= nil and inst.id == focus.id) then
                            self.overview:ScrollToIndex(index)
                            return
                        end
                    end
                end
            end
        end
    end
    function overview.OnRefreshUpdate(sel)
        sel:SetScript("OnUpdate", nil)
        sel.refreshPending = nil
        if not compendium.overviewActive then return end
        local viewport = sel:GetViewport()
        local width = viewport and viewport:GetWidth() or 0
        if width <= 0 then
            sel:SetScript("OnUpdate", sel.OnRefreshUpdate)
            return
        end

        local viewH = viewport and viewport:GetHeight() or 0
        if sel.layoutDirty or width ~= compendium.overviewLayoutWidth then
            sel.layoutDirty = false
            compendium:RefreshOverview()
        elseif sel.RenderVisibleRows and viewH ~= sel.lastViewHeight then
            sel.lastViewHeight = viewH
            sel:RenderVisibleRows(true)
        end
    end

    overview:SetScript("OnSizeChanged", function(sel)
        sel.layoutDirty = true
        sel:QueueRefresh()
        if compendium.filterDropdown and compendium.filterDropdown.Refresh then compendium.filterDropdown:Refresh() end
    end)
    overview:HookScript("OnShow", function(sel) sel:QueueRefresh() end)
    compendium.instanceControl = instanceControl
    compendium.instancePopup = instancePopup
    function instanceControl:UpdateDropdownWidth()
        if listKind == "dashboard" and AzerothCompendium.Theme:IsModern() then
            local layout = AzerothCompendium:GetContentLayout()
            compendium.search:SetWidth(max(120, compendium:GetWidth() - layout.searchRight - (layout.railLeft or layout.left)))
            compendium.searchLabel:SetAlpha(0)
            return
        end
        compendium.searchLabel:SetAlpha(AzerothCompendium.Theme:IsModern() and 0 or 1)
        if AzerothCompendium.Theme:IsModern() then
            local layout = AzerothCompendium.ContentLayoutModern
            local text = instanceDropdown.Text or (instanceDropdown.GetFontString and instanceDropdown:GetFontString())
            local textWidth = text and (text.GetUnboundedStringWidth and text:GetUnboundedStringWidth() or text:GetStringWidth()) or 120
            local width = min(276, max(90, floor(textWidth + 44)))
            local grouped = AzerothCompendium:IsGroupedKind(listKind)
            local used = layout.railLeft + 3 + 3
            if grouped then used = used + overviewButton:GetWidth() + 2 end
            if filterControl:IsShown() then used = used + filterDropdown:GetWidth() + 2 end
            width = max(90, min(width, floor(compendium:GetWidth() - layout.searchRight - 120 - 16 - used)))
            used = used + width
            self:SetWidth(width)
            instanceDropdown:SetWidth(width)
            if not self:IsShown() and not AzerothCompendium:HasHeaderSlider() then
                compendium.search:SetWidth(max(120, compendium:GetWidth() - layout.railLeft - layout.searchRight))
            else
                compendium.search:SetWidth(max(120, min(layout.searchWidth, compendium:GetWidth() - layout.searchRight - used - 16)))
            end
            return
        end

        local labelWidth = compendium.searchLabel and compendium.searchLabel:GetStringWidth() or 0
        local available = compendium:GetWidth() - AzerothCompendium.ContentLayout.searchRight - labelWidth - 6 - 16
        local dropdownWidth = 300
        local searchWidth = max(110, min(300, floor(available / 2) * 2))
        if listKind == "dungeon" or listKind == "raid" then
            local filterWidth = 8 + filterDropdown:GetWidth()
            available = available - 169 - filterWidth
            dropdownWidth = max(110, min(300, floor(available / 4) * 2))
            searchWidth = dropdownWidth
        elseif listKind == "pvp" or listKind == "faction" or listKind == "currencies" or listKind == "sets" then
            searchWidth = max(110, min(300, floor((available - 169 - dropdownWidth) / 2) * 2))
        end
        self:SetWidth(dropdownWidth)
        instanceDropdown:SetWidth(dropdownWidth)
        compendium.search:SetWidth(searchWidth)
    end
    compendium:HookScript("OnSizeChanged", function() instanceControl:UpdateDropdownWidth() end)
    compendium.updateInstanceSelection = function()
        filterDropdown:Refresh()
        continentControl:Refresh()
        instanceControl:UpdateDropdownWidth()
        overviewButton:SetShown(AzerothCompendium:IsGroupedKind(listKind))
        local text = selectedInstance and AzerothCompendium:GetInstanceName(selectedInstance) or "-"
        if instanceDropdown.SetDefaultText then instanceDropdown:SetDefaultText(text) end
        if instanceDropdown.SetText then instanceDropdown:SetText(text) end
        if AzerothCompendium.Theme:IsModern() then instanceControl:UpdateDropdownWidth() end
        instanceControl:ApplyHeaderLayout()
    end

    instanceControl:HookScript("OnShow", function() compendium.updateInstanceSelection() end)
    compendium:HookScript("OnHide", function() instancePopup:Hide() end)
end

function AzerothCompendium:EnsureQuestTree()
    if compendium == nil then return nil end
    if compendium.questTree ~= nil then return compendium.questTree end
    local questTree = AzerothCompendium:CreateQuestTree(compendium)
    AddContentBorder(questTree)
    AzerothCompendium:AnchorContent(questTree)
    questTree:Hide()
    questTree.OpenInstance = function(id)
        local inst = AzerothCompendium:GetInstanceByID(id)
        if inst == nil or not IsInstanceVisible(inst) then return end
        AzerothCompendium:HideGameTooltip()
        compendium.overviewActive = false
        listKind, selectedInstance, selectedBoss, middleKind = inst.type == "raid" and "raid" or "dungeon", inst, nil, "quests"
        searchText = ""
        UpdateKindTabs()
        compendium.search:SetText("")
        RefreshCurrentView()
        SaveNavigationState()
    end

    questTree.OpenFaction = function(factionID)
        AzerothCompendium:OpenFaction(factionID)
    end

    questTree.onViewModeChanged = function()
        if compendium.factionToggle and compendium.factionToggle.UpdateLockedFilter then compendium.factionToggle:UpdateLockedFilter() end
    end

    compendium.questTree = questTree
    if AzerothCompendium.Theme and AzerothCompendium.Theme.QueueRefresh then AzerothCompendium.Theme:QueueRefresh() end
    return questTree
end

function AzerothCompendium:EnsureDetailQuestTree()
    if compendium == nil then return nil end
    if compendium.detailQuestTree ~= nil then return compendium.detailQuestTree end
    local detailQuestTree = AzerothCompendium:CreateQuestTree(compendium)
    AddContentBorder(detailQuestTree)
    detailQuestTree:SetAllPoints(compendium.loot)
    detailQuestTree:Hide()
    detailQuestTree.OpenInstance = function(id)
        local inst = AzerothCompendium:GetInstanceByID(id)
        if inst == nil or not IsInstanceVisible(inst) then return end
        AzerothCompendium:HideGameTooltip()
        compendium.overviewActive = false
        listKind, selectedInstance, selectedBoss, middleKind = inst.type == "raid" and "raid" or "dungeon", inst, nil, "quests"
        searchText = ""
        UpdateKindTabs()
        compendium.search:SetText("")
        RefreshCurrentView()
        SaveNavigationState()
    end

    detailQuestTree.onViewModeChanged = function()
        if compendium.factionToggle and compendium.factionToggle.UpdateLockedFilter then compendium.factionToggle:UpdateLockedFilter() end
    end

    compendium.detailQuestTree = detailQuestTree
    if AzerothCompendium.Theme and AzerothCompendium.Theme.QueueRefresh then AzerothCompendium.Theme:QueueRefresh() end
    return detailQuestTree
end

function AzerothCompendium:EnsureSpells()
    if compendium == nil then return nil end
    if compendium.spells ~= nil then return compendium.spells end
    local spells = AzerothCompendium:CreateAbilityView(compendium)
    AddContentBorder(spells)
    spells:SetAllPoints(compendium.loot)
    spells:Hide()
    compendium.spells = spells
    if AzerothCompendium.Theme and AzerothCompendium.Theme.QueueRefresh then AzerothCompendium.Theme:QueueRefresh() end
    return spells
end

function AzerothCompendium:EnsureModel()
    if compendium == nil then return nil end
    if compendium.model ~= nil then return compendium.model end
    if compendium.modelChecked then return nil end
    compendium.modelChecked = true
    local model = CreateModelFrame(compendium)
    if model ~= nil then
        AddContentBorder(model)
        model.acoKeepLight = true
        model:SetPoint("TOPLEFT", compendium.loot, "TOPLEFT", 0, 0)
        model:SetPoint("BOTTOMRIGHT", compendium.loot, "BOTTOMRIGHT", 0, 0)
        model:Hide()
        compendium.model = model
        if AzerothCompendium.Theme and AzerothCompendium.Theme.QueueRefresh then AzerothCompendium.Theme:QueueRefresh() end
    end
    return compendium.model
end

function AzerothCompendium:EnsureWishlist()
    if compendium == nil then return nil end
    if compendium.wishlist ~= nil then return compendium.wishlist end
    local wishlist = CreateScroller(compendium, LOOT_ROW_H + 6, CreateWishlistRow, 2)
    wishlist.rowGap = 0
    wishlist:SetRowHeight(LOOT_ROW_H + 6)
    AzerothCompendium:AnchorContent(wishlist)
    wishlist:Hide()
    compendium.wishlist = wishlist
    AzerothCompendium:CreateWishlistTabs()
    local wishlistTitle = compendium:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    wishlistTitle:SetText(AzerothCompendium:Trans("LID_WISHLIST"))
    wishlistTitle:Hide()
    compendium.wishlistTitle = wishlistTitle
    local wishlistCount = compendium:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    AzerothCompendium:AddLayout(wishlistCount, function(modern)
        wishlistCount:ClearAllPoints()
        wishlistCount:SetPoint("RIGHT", compendium, "TOPRIGHT", modern and -AzerothCompendium.ContentLayoutModern.right or -16, modern and -100 or -92)
    end)
    wishlistCount:SetJustifyH("RIGHT")
    wishlistCount:Hide()
    compendium.wishlistCount = wishlistCount
    AzerothCompendium:CreateWishlistHelp()
    wishlistTitle:SetPoint("RIGHT", compendium.wishlistHelp, "LEFT", -6, 0)
    local wishlistEmpty = compendium:CreateFontString(nil, "ARTWORK", "GameFontDisableLarge")
    wishlistEmpty:SetPoint("CENTER", wishlist, "CENTER", 0, 0)
    wishlistEmpty:SetText(AzerothCompendium:Trans("LID_NOENTRIES"))
    wishlistEmpty:Hide()
    compendium.wishlistEmpty = wishlistEmpty
    if AzerothCompendium.Theme and AzerothCompendium.Theme.QueueRefresh then AzerothCompendium.Theme:QueueRefresh() end
    return wishlist
end

function AzerothCompendium:EnsureWorldQuestItems()
    if compendium == nil then return nil end
    if compendium.worldQuestItems ~= nil then return compendium.worldQuestItems end
    local worldQuestItems = CreateScroller(compendium, WORLD_QUEST_ITEM_ROW_H, CreateWorldQuestItemRow, 2)
    worldQuestItems.rowGap = 0
    worldQuestItems:SetRowHeight(WORLD_QUEST_ITEM_ROW_H)
    AzerothCompendium:AnchorContent(worldQuestItems)
    worldQuestItems:Hide()
    compendium.worldQuestItems = worldQuestItems
    compendium.specialTabs = compendium.specialTabs or {}
    if compendium.specialTabs.worldquestitems == nil then
        local tab = CreateTabButton(compendium, "LID_WORLDQUESTITEMS", {
            texture = compendium.kindTabs.worldquestitems.Icon:GetTexture()
        }, function() RefreshCurrentView() end)

        AzerothCompendium:AnchorContentTab(tab, worldQuestItems)
        tab:Hide()
        compendium.specialTabs.worldquestitems = tab
    end

    local worldQuestItemsTitle = compendium:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    worldQuestItemsTitle:SetPoint("LEFT", compendium.specialTabs.worldquestitems, "RIGHT", 8, 0)
    worldQuestItemsTitle:SetText(AzerothCompendium:Trans("LID_WORLDQUESTITEMS"))
    worldQuestItemsTitle:Hide()
    compendium.worldQuestItemsTitle = worldQuestItemsTitle
    local worldQuestItemsCount = compendium:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    worldQuestItemsCount:SetPoint("BOTTOMRIGHT", worldQuestItems, "TOPRIGHT", 0, 6)
    worldQuestItemsCount:SetJustifyH("RIGHT")
    worldQuestItemsCount:Hide()
    compendium.worldQuestItemsCount = worldQuestItemsCount
    local worldQuestItemsEmpty = compendium:CreateFontString(nil, "ARTWORK", "GameFontDisableLarge")
    worldQuestItemsEmpty:SetPoint("CENTER", worldQuestItems, "CENTER", 0, 0)
    worldQuestItemsEmpty:SetText(AzerothCompendium:Trans("LID_NOENTRIES"))
    worldQuestItemsEmpty:Hide()
    compendium.worldQuestItemsEmpty = worldQuestItemsEmpty
    if AzerothCompendium.Theme and AzerothCompendium.Theme.QueueRefresh then AzerothCompendium.Theme:QueueRefresh() end
    return worldQuestItems
end

local function CreateJournal()
    LoadNavigationState()
    if compendium ~= nil then return compendium end
    AzerothCompendium.ProfileLap("CreateJournal.Frame")
    AzerothCompendium:PreloadItems()
    local template = nil
    compendium, template = CreateTemplated("Frame", "AzerothCompendiumFrame", UIParent, {"ButtonFrameTemplate", "PortraitFrameTemplate", "BasicFrameTemplateWithInset"})
    compendium.overviewActive = type(ACOTABPC) ~= "table" or type(ACOTABPC.NAVIGATION) ~= "table" or ACOTABPC.NAVIGATION.overview == true
    if template == nil then AddFallbackChrome(compendium) end
    if compendium.CloseButton then compendium.CloseButton:SetScript("OnClick", function() compendium:Hide() end) end
    if type(compendium.Inset) == "table" and type(compendium.Inset.Bg) == "table" then compendium.Inset.Bg:SetAlpha(0.6) end
    SetFramePortrait(compendium, AzerothCompendium:GetIcon())
    local width = tonumber(AzerothCompendium:GetConfig("COMPENDIUMWIDTH", WIDTH)) or WIDTH
    local height = tonumber(AzerothCompendium:GetConfig("COMPENDIUMHEIGHT", HEIGHT)) or HEIGHT
    compendium:SetScale(NormalizeScale(AzerothCompendium:GetConfig("COMPENDIUMSCALE", 1)))
    compendium:SetSize(max(MIN_WIDTH, width), max(MIN_HEIGHT, height))
    local savedX = tonumber(AzerothCompendium:GetConfig("COMPENDIUMX"))
    local savedY = tonumber(AzerothCompendium:GetConfig("COMPENDIUMY"))
    if savedX and savedY then
        compendium:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", savedX / compendium:GetScale(), savedY / compendium:GetScale())
    else
        compendium:SetPoint("TOPLEFT", UIParent, "CENTER", -compendium:GetWidth() / 2, compendium:GetHeight() / 2)
    end

    function compendium:SavePosition()
        local left, top = self:GetLeft(), self:GetTop()
        if left == nil or top == nil then return end
        AzerothCompendium:SetConfig("COMPENDIUMX", left * self:GetScale())
        AzerothCompendium:SetConfig("COMPENDIUMY", top * self:GetScale())
    end

    compendium:SetFrameStrata("MEDIUM")
    compendium:SetToplevel(true)
    compendium:SetMovable(true)
    compendium:EnableMouse(true)
    compendium:RegisterForDrag("LeftButton")
    compendium:SetScript("OnDragStart", function(sel) sel:StartMoving() end)
    compendium:SetScript("OnDragStop", function(sel)
        sel:StopMovingOrSizing()
        sel:SavePosition()
    end)

    MakeResizable(compendium)
    AzerothCompendium:SetClampedToScreen(compendium, true, "AzerothCompendium")
    compendium:Hide()
    SetFrameTitle(compendium, AzerothCompendium:Trans("LID_TITLE"))
    compendium.version = compendium:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    compendium.acoSubtitle = true
    compendium.version:SetTextColor(0.5, 0.5, 0.5)
    compendium.version:SetText("v" .. AzerothCompendium:GetAddonVersion())
    AzerothCompendium:AddLayout(compendium.version, function(modern)
        local version = compendium.version
        version:ClearAllPoints()
        local title = modern and AzerothCompendium.Theme:GetTitleText(compendium)
        if title then
            version:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -1)
        else
            version:SetPoint("BOTTOMRIGHT", compendium, "BOTTOMRIGHT", -24, 10)
        end

        if compendium.foreverNotice then compendium.foreverNotice:UpdatePlacement() end
    end)
    AzerothCompendium.ProfileLap("CreateJournal.Notice")
    compendium.foreverNotice = CreateFrame("Frame", nil, compendium)
    compendium.foreverNotice:SetHeight(24)
    compendium.foreverNotice:EnableMouse(false)
    for _, edge in ipairs({"TOP", "BOTTOM", "LEFT", "RIGHT"}) do
        local line = compendium.foreverNotice:CreateTexture(nil, "BORDER")
        line:SetColorTexture(1, 0.82, 0, 1)
        if edge == "TOP" or edge == "BOTTOM" then
            line:SetHeight(1)
            line:SetPoint(edge .. "LEFT")
            line:SetPoint(edge .. "RIGHT")
        else
            line:SetWidth(1)
            line:SetPoint("TOP" .. edge)
            line:SetPoint("BOTTOM" .. edge)
        end
    end
    compendium.foreverNotice.text = compendium.foreverNotice:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    compendium.foreverNotice.text:SetPoint("TOPLEFT", 3, -3)
    compendium.foreverNotice.text:SetPoint("BOTTOMRIGHT", -3, 3)
    compendium.foreverNotice.text:SetJustifyH("LEFT")
    compendium.foreverNotice.text:SetWordWrap(true)
    compendium.foreverNotice.text:SetTextColor(1, 0.82, 0)
    compendium.foreverNotice.measure = compendium.foreverNotice:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    do
        local font, size, flags = compendium.foreverNotice.text:GetFont()
        compendium.foreverNotice.text:SetFont(font, max(8, size - 2), flags)
        compendium.foreverNotice.measure:SetFont(font, max(8, size - 2), flags)
    end
    compendium.foreverNotice.measure:SetWordWrap(false)
    compendium.foreverNotice.measure:Hide()
    compendium.foreverNotice.background = compendium.foreverNotice:CreateTexture(nil, "BACKGROUND")
    compendium.foreverNotice.background:SetAllPoints()
    compendium.foreverNotice.background:SetColorTexture(0, 0, 0, 0.75)
    function compendium.foreverNotice:UpdateWidth()
        local available
        if self.onMap then
            available = max(1, compendium.mapView:GetWidth() - 16)
        else
            available = max(1, compendium:GetWidth() - 10 - 24 - compendium.version:GetStringWidth() - 12)
        end

        self:SetWidth(min(available, self.textWidth or available))
    end

    function compendium.foreverNotice:UpdatePlacement()
        local map = compendium.mapView
        self.onMap = AzerothCompendium.Theme:IsModern() and map ~= nil
        self:ClearAllPoints()
        if self.onMap then
            self:SetParent(map)
            self:SetFrameLevel(map:GetFrameLevel() + 50)
            self:SetPoint("BOTTOMLEFT", map, "BOTTOMLEFT", 8, 8)
        else
            self:SetParent(compendium)
            self:SetPoint("LEFT", compendium, "BOTTOMLEFT", 10, 10 + compendium.version:GetHeight() / 2)
        end

        self.background:SetShown(self.onMap)
        self:UpdateWidth()
        self:SetShown(self.active == true)
    end
    compendium:HookScript("OnSizeChanged", function() compendium.foreverNotice:UpdateWidth() end)
    compendium.foreverNotice:Hide()
    AzerothCompendium:OnLanguage(function()
        local text = AzerothCompendium:Trans("LID_FOREVERDAILYNOTICE")
        compendium.foreverNotice.text:SetText(text)
        compendium.foreverNotice.measure:SetText(text)
        compendium.foreverNotice.textWidth = math.ceil(compendium.foreverNotice.measure:GetStringWidth()) + 6
        compendium.foreverNotice:SetHeight(math.ceil(compendium.foreverNotice.measure:GetStringHeight()) + 6)
        compendium.foreverNotice:UpdateWidth()
    end)
    if type(UISpecialFrames) == "table" then tinsert(UISpecialFrames, "AzerothCompendiumFrame") end
    AzerothCompendium.ProfileLap("CreateJournal.Search")
    local search = CreateTemplated("EditBox", "AzerothCompendiumSearchBox", compendium, {"InputBoxTemplate", "SearchBoxTemplate"})
    search:SetWidth(180)
    search.acoSearch = true
    search.acoPlaceholderFocus = true
    search.acoPlaceholder = SearchSuggest.Placeholder
    search.acoUpdatePlaceholder = SearchSuggest.UpdatePlaceholder
    if search.Instructions then search.Instructions:SetText(search.acoPlaceholder()) end
    AzerothCompendium:OnLanguage(function() SearchSuggest.UpdatePlaceholder(true) end)

    AzerothCompendium:AddLayout(search, function(modern)
        local layout = modern and AzerothCompendium.ContentLayoutModern or AzerothCompendium.ContentLayout
        search:ClearAllPoints()
        search:SetHeight(layout.searchHeight)
        search:SetPoint("TOPRIGHT", compendium, "TOPRIGHT", -layout.searchRight, -layout.searchTop)
        if compendium.searchLabel then compendium.searchLabel:SetAlpha(modern and 0 or 1) end
    end)
    search:SetFontObject("ChatFontNormal")
    search:SetAutoFocus(false)
    search:SetText(savedSearchText)
    search.acoQuery = Lower(strtrim(savedSearchText or ""))
    search:SetScript("OnTextChanged", function(sel, userInput)
        if AzerothCompendium:HandleSearchMovementGuard(sel, userInput) then return end
        local query = Lower(strtrim(sel:GetText() or ""))
        if query == sel.acoQuery and query == searchText then return end
        sel.acoQuery = query
        searchText = query
        if userInput then return SearchSuggest.ScheduleView() end
        SearchSuggest.CancelView()
        RefreshCurrentView()
        SaveNavigationState()
    end)

    search:SetScript("OnEscapePressed", function(sel)
        sel:SetText("")
        sel:ClearFocus()
    end)

    search:SetScript("OnEnterPressed", function(sel)
        if SearchSuggest.OpenSelected() then return end
        SearchSuggest.FlushView()
        local hadText = (sel:GetText() or "") ~= ""
        if hadText then
            if listKind == "dashboard" and compendium.dashboard and compendium.dashboard.grid and compendium.dashboard.grid.data then
                local firstRow = compendium.dashboard.grid.data[1]
                local firstTile = firstRow and firstRow[1]
                if firstTile then
                    sel:SetText("")
                    sel:ClearFocus()
                    if firstTile.open then
                        firstTile.open()
                    elseif firstTile.tab and firstTile.tab.OpenDashboardTarget then
                        firstTile.tab.OpenDashboardTarget()
                    end
                    return
                end
            elseif compendium.overviewActive and AzerothCompendium:IsGroupedKind(listKind) and compendium.overview and compendium.overview.data then
                for _, rowData in ipairs(compendium.overview.data) do
                    if not rowData.overviewHeader and rowData[1] then
                        middleKind = "map"
                        OnInstanceClick(rowData[1])
                        return
                    end
                end
            end
        end

        sel:SetText("")
        sel:ClearFocus()
    end)

    compendium.search = search
    SearchSuggest.Attach(search)
    local searchLabel = compendium:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    searchLabel:SetPoint("RIGHT", search, "LEFT", -6, 0)
    searchLabel:SetText(AzerothCompendium:Trans("LID_SEARCH"))
    compendium.searchLabel = searchLabel
    AzerothCompendium.ProfileLap("CreateJournal.KindTabs")
    CreateFlavorControl(compendium)
    compendium.kindTabs = {}
    local previousTab = nil
    for _, info in ipairs({{"dashboard", "LID_OVERVIEW"}, {"dungeon", "LID_DUNGEONS"}, {"raid", "LID_RAIDS"}, {"pvp", "LID_PVP"}, {"faction", "LID_REPUTATION"}, {"currencies", "LID_CURRENCIES"}, {"sets", "LID_SETS"}, {"worldquestitems", "LID_WORLDQUESTITEMS"}, {"allitems", "LID_ALLITEMS"}, {"wishlist", "LID_WISHLIST"}, {"settings", "LID_SETTINGS"},}) do
        local kind = info[1]
        local tab = CreateSideTab(compendium, info[2], AzerothCompendium:GetKindTabIcon(kind), function()
            if kind == "wishlist" and not AzerothCompendium:IsWishlistEnabled() then return end
            if listKind == kind then
                UpdateKindTabs()
                return
            end

            SaveNavigationState()
            ApplyKindNavigation(kind)
            SaveNavigationState()
            UpdateKindTabs()
            RefreshCurrentView()
        end)

        if previousTab == nil then
            tab:SetPoint("TOPLEFT", compendium, "TOPRIGHT", -2, -SIDE_TAB_TOP)
        else
            tab:SetPoint("TOPLEFT", previousTab, "BOTTOMLEFT", 0, -SIDE_TAB_GAP)
        end

        compendium.kindTabs[kind] = tab
        previousTab = tab
    end

    compendium:HookScript("OnSizeChanged", function(sel, _, newHeight)
        local rounded = floor((newHeight or sel:GetHeight()) + 0.5)
        if sel.minimumHeightFor == rounded then return end
        sel.minimumHeightFor = rounded
        AzerothCompendium:UpdateMinimumHeight()
    end)
    AzerothCompendium:RefreshModuleTabs()
    AzerothCompendium.ProfileLap("CreateJournal.InstanceControls")
    AzerothCompendium:CreateInstanceControls()
    local bossTitle = compendium:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    bossTitle:SetWidth(MIDDLE_COL_W)
    bossTitle:SetWordWrap(false)
    bossTitle:SetJustifyH("LEFT")
    compendium.bossTitle = bossTitle
    bossTitle.repBar = AzerothCompendium:CreateReputationBar(compendium, 16)
    bossTitle.repBar:SetPoint("LEFT", bossTitle, "LEFT", 0, 0)
    bossTitle.repBar:SetWidth(MIDDLE_COL_W)
    bossTitle.repBar:Hide()
    hooksecurefunc(bossTitle, "Show", function(sel)
        local inst = selectedInstance
        local rep = listKind == "faction" and inst ~= nil and inst.factionID and AzerothCompendium:GetFactionReputation(inst.factionID)
        if rep then
            AzerothCompendium:ApplyReputationBar(sel.repBar, rep, AzerothCompendium:GetInstanceName(inst))
            sel.repBar:SetFrameLevel(compendium:GetFrameLevel() + 4)
            sel.repBar:Show()
            sel:SetAlpha(0)
        else
            sel.repBar:Hide()
            sel:SetAlpha(1)
        end
    end)
    hooksecurefunc(bossTitle, "Hide", function(sel) sel.repBar:Hide() end)
    AzerothCompendium.ProfileLap("CreateJournal.Bosses")
    local bosses = CreateScroller(compendium, ROW_H, function(scroller)
        local row = CreateTextRow(scroller, OnBossClick)
        AddBossPortrait(row)
        MapPins.AddRowButton(row)
        AzerothCompendium:AddBossUnlockButton(row)
        AzerothCompendium:AddBossRealButton(row)
        function row:Update(entry)
            UpdateBossRow(self, entry)
            MapPins.UpdateRowButton(self, entry)
        end
        return row
    end, nil, nil, true)

    AzerothCompendium:AddLayout(bosses, function(modern)
        local layout = modern and AzerothCompendium.ContentLayoutModern or AzerothCompendium.ContentLayout
        bossTitle:ClearAllPoints()
        bossTitle:SetPoint("TOPLEFT", compendium, "TOPLEFT", layout.left, -layout.top + 20)
        bosses:ClearAllPoints()
        bosses:SetPoint("TOPLEFT", compendium, "TOPLEFT", layout.left, -layout.top)
        bosses:SetPoint("BOTTOMLEFT", compendium, "BOTTOMLEFT", layout.left, layout.bottom)
    end)
    bosses:SetWidth(MIDDLE_COL_W)
    bosses:EnableEmptyText()
    compendium.bosses = bosses
    AzerothCompendium.ProfileLap("CreateJournal.MapView")
    local mapView = CreateFrame("Frame", nil, compendium)
    AddContentBorder(mapView)
    mapView.acoKeepLight = true
    AzerothCompendium:AnchorContent(mapView)
    mapView.viewport = CreateFrame("Frame", nil, mapView)
    mapView.viewport:SetPoint("TOPLEFT", mapView, "TOPLEFT", 4, -4)
    mapView.viewport:SetPoint("BOTTOMRIGHT", mapView, "BOTTOMRIGHT", -4, 4)
    mapView.borderOverlay = CreateFrame("Frame", nil, mapView)
    mapView.borderOverlay:SetAllPoints(mapView)
    mapView.borderOverlay:SetFrameLevel(mapView.viewport:GetFrameLevel() + 20)
    mapView.borderOverlay:EnableMouse(false)
    mapView.border:SetParent(mapView.borderOverlay)
    mapView.border:SetDrawLayer("OVERLAY")
    mapView.viewport:SetClipsChildren(true)
    mapView.viewport:EnableMouse(true)
    mapView.viewport:EnableMouseWheel(true)
    mapView.viewport:SetScript("OnMouseWheel", function(_, delta) MapPins.Zoom(mapView, delta) end)
    mapView.viewport:SetScript("OnMouseDown", function(_, button)
        if button ~= "LeftButton" or mapView.info == nil or (mapView.zoom or 1) <= 1 then return end
        mapView.dragX, mapView.dragY = GetCursorPosition()
        mapView.dragStartX, mapView.dragStartY = mapView.dragX, mapView.dragY
        mapView.dragMoved = false
        mapView.viewport:SetScript("OnUpdate", mapView.viewport.OnDragUpdate)
    end)

    function mapView.viewport.StopDrag()
        mapView.dragX, mapView.dragY = nil, nil
        mapView.dragStartX, mapView.dragStartY = nil, nil
        mapView.dragMoved = false
        mapView.viewport:SetScript("OnUpdate", nil)
    end

    mapView.viewport:SetScript("OnMouseUp", function(_, button)
        local dragged = mapView.dragMoved == true
        mapView.viewport.StopDrag()
        if button == "LeftButton" and MapPins.debug and not dragged and mapView.info ~= nil and AzerothCompendium.InstanceRouteDebug ~= nil and AzerothCompendium.InstanceRouteDebug:CanHandleClick() then
            local u, v = MapPins.GetCursorArtPos(mapView.art)
            if u ~= nil and AzerothCompendium.InstanceRouteDebug:HandleCanvasClick(mapView.info.id, u, v, button) then return end
        end
        if button == "LeftButton" and MapPins.debug and MapPins.selected ~= nil and mapView.info ~= nil and MapPins.selected.art == mapView.info.id then
            if MapPins.SupportsPatrol(MapPins.selected) and MapPins.patrolMode then
                if not dragged then
                    local u, v = MapPins.GetCursorArtPos(mapView.art)
                    if u ~= nil then MapPins.AddPatrolPoint(u, v) end
                end
                return
            elseif IsShiftKeyDown() then
                local u, v = MapPins.GetCursorArtPos(mapView.art)
                if u ~= nil then
                    MapPins.SetActivePos(MapPins.selected, u, v)
                    return
                end
            end
        end
        if button == "RightButton" and AzerothCompendium:IsGroupedKind(listKind) and compendium.overviewButton then
            compendium.overviewFocus = selectedInstance
            compendium.overviewButton:Click()
        end
    end)
    mapView.viewport:SetScript("OnHide", mapView.viewport.StopDrag)
    function mapView.viewport.OnDragUpdate()
        if mapView.dragX == nil or not IsMouseButtonDown("LeftButton") then
            mapView.viewport.StopDrag()
            return
        end

        local x, y = GetCursorPosition()
        if mapView.dragStartX ~= nil and (abs(x - mapView.dragStartX) > 4 or abs(y - mapView.dragStartY) > 4) then
            mapView.dragMoved = true
        end
        local scale = mapView:GetEffectiveScale()
        mapView.offsetX = (mapView.offsetX or 0) + (x - mapView.dragX) / scale
        mapView.offsetY = (mapView.offsetY or 0) + (y - mapView.dragY) / scale
        mapView.dragX, mapView.dragY = x, y
        LayoutMapArt()
    end

    mapView.art = mapView.viewport:CreateTexture(nil, "ARTWORK")
    mapView.art:SetPoint("CENTER", mapView, "CENTER", 0, 0)
    mapView.empty = mapView:CreateFontString(nil, "ARTWORK", "GameFontDisableLarge")
    mapView.empty:SetPoint("CENTER", mapView, "CENTER", 0, 0)
    mapView.empty:SetText(AzerothCompendium:Trans("LID_NOMAP"))
    mapView:SetScript("OnSizeChanged", LayoutMapArt)
    mapView:SetScript("OnUpdate", AzerothCompendium.Profile("compendium MapView OnUpdate", function(sel, elapsed)
        sel.posElapsed = (sel.posElapsed or 0) + elapsed
        if sel.posElapsed < 0.05 then return end
        sel.posElapsed = 0
        if IsInInstance ~= nil and not select(1, IsInInstance()) then
            if sel.outsideCleared then return end
            sel.outsideCleared = true
        else
            sel.outsideCleared = false
        end

        if AzerothCompendium.UpdateCompendiumPosArrow ~= nil then AzerothCompendium:UpdateCompendiumPosArrow() end
    end))
    mapView:HookScript("OnShow", function(sel) sel.outsideCleared = false end)
    mapView:HookScript("OnHide", function()
        if AzerothCompendium.ResetInstanceAutoFloor ~= nil then AzerothCompendium:ResetInstanceAutoFloor(mapView.autoFloor) end
        if AzerothCompendium.HideInstancePosArrow ~= nil then AzerothCompendium:HideInstancePosArrow(mapView.posArrow, "AC_Compendium") end
        if AzerothCompendium.HideInstanceGroupPins ~= nil then AzerothCompendium:HideInstanceGroupPins(mapView.groupLayer) end
    end)
    function AzerothCompendium:UpdateCompendiumPosArrow()
        if mapView == nil or not mapView:IsShown() or not mapView:IsVisible() or mapView.info == nil or not mapView.art:IsShown() then
            if AzerothCompendium.HideInstancePosArrow ~= nil then AzerothCompendium:HideInstancePosArrow(mapView.posArrow, "AC_Compendium") end
            if AzerothCompendium.HideInstanceGroupPins ~= nil then AzerothCompendium:HideInstanceGroupPins(mapView.groupLayer) end
            return
        end

        local maps = GetInstanceMaps()
        if maps ~= nil and #maps > 1 and AzerothCompendium.UpdateInstanceAutoFloor ~= nil then
            local enabled = AzerothCompendium.GetSharedOption == nil or AzerothCompendium:GetSharedOption("INSTANCEPLAYERPOS")
            mapView.autoFloor = mapView.autoFloor or {}
            local nextLevel = AzerothCompendium:UpdateInstanceAutoFloor(mapView.autoFloor, maps, mapLevel, "AC_Compendium", enabled)
            if nextLevel ~= nil and maps[nextLevel] ~= nil then
                SelectMapLevel(nextLevel, true)
                return
            end
        end

        if AzerothCompendium.UpdateInstancePosArrow ~= nil then
            local enabled = AzerothCompendium.GetSharedOption == nil or AzerothCompendium:GetSharedOption("INSTANCEPLAYERPOS")
            if enabled then
                if mapView.posArrow == nil then mapView.posArrow = AzerothCompendium:CreateInstancePosArrow(mapView.viewport, mapView.viewport:GetFrameLevel() + 700, 24) end
                local shown, pu, pv = AzerothCompendium:UpdateInstancePosArrow(mapView.posArrow, mapView.art, mapView.info.file, "AC_Compendium", true)
                if MapPins.routeLayer ~= nil and MapPins.routeLayer.UpdatePlayerProgress ~= nil then MapPins.routeLayer:UpdatePlayerProgress(shown and pu or nil, shown and pv or nil) end
            else
                AzerothCompendium:HideInstancePosArrow(mapView.posArrow, "AC_Compendium")
                if MapPins.routeLayer ~= nil and MapPins.routeLayer.UpdatePlayerProgress ~= nil then MapPins.routeLayer:UpdatePlayerProgress(nil, nil) end
            end
        end

        if AzerothCompendium.UpdateInstanceGroupPins ~= nil then
            local groupEnabled = AzerothCompendium.GetSharedOption == nil or AzerothCompendium:GetSharedOption("INSTANCEGROUPPOS")
            if groupEnabled then
                if mapView.groupLayer == nil then mapView.groupLayer = AzerothCompendium:CreateInstanceGroupLayer(mapView.viewport, mapView.viewport:GetFrameLevel() + 699, 24) end
                mapView.groupLayer.level = mapView.viewport:GetFrameLevel() + 699
                AzerothCompendium:UpdateInstanceGroupPins(mapView.groupLayer, mapView.art, mapView.info.file, true)
            else
                AzerothCompendium:HideInstanceGroupPins(mapView.groupLayer)
            end
        end
    end
    mapView:Hide()
    compendium.mapView = mapView
    AzerothCompendium.ProfileLap("CreateJournal.MapLevels")
    local mapLevelControl = CreateFrame("Frame", nil, mapView)
    mapLevelControl.acoKeepLight = true
    mapLevelControl:EnableMouse(true)
    mapLevelControl:EnableMouseWheel(true)
    mapLevelControl.bg = mapLevelControl:CreateTexture(nil, "BACKGROUND")
    mapLevelControl.bg:SetAllPoints(mapLevelControl)
    mapLevelControl.bg:SetColorTexture(0.05, 0.05, 0.07, 0.84)
    mapLevelControl.borders = {}
    for edge = 1, 4 do
        local tex = mapLevelControl:CreateTexture(nil, "BORDER")
        tex:SetColorTexture(0.45, 0.4, 0.28, 0.85)
        mapLevelControl.borders[edge] = tex
    end

    mapLevelControl.borders[1]:SetPoint("TOPLEFT", mapLevelControl, "TOPLEFT", 0, 0)
    mapLevelControl.borders[1]:SetPoint("TOPRIGHT", mapLevelControl, "TOPRIGHT", 0, 0)
    mapLevelControl.borders[1]:SetHeight(1)
    mapLevelControl.borders[2]:SetPoint("BOTTOMLEFT", mapLevelControl, "BOTTOMLEFT", 0, 0)
    mapLevelControl.borders[2]:SetPoint("BOTTOMRIGHT", mapLevelControl, "BOTTOMRIGHT", 0, 0)
    mapLevelControl.borders[2]:SetHeight(1)
    mapLevelControl.borders[3]:SetPoint("TOPLEFT", mapLevelControl, "TOPLEFT", 0, 0)
    mapLevelControl.borders[3]:SetPoint("BOTTOMLEFT", mapLevelControl, "BOTTOMLEFT", 0, 0)
    mapLevelControl.borders[3]:SetWidth(1)
    mapLevelControl.borders[4]:SetPoint("TOPRIGHT", mapLevelControl, "TOPRIGHT", 0, 0)
    mapLevelControl.borders[4]:SetPoint("BOTTOMRIGHT", mapLevelControl, "BOTTOMRIGHT", 0, 0)
    mapLevelControl.borders[4]:SetWidth(1)
    mapLevelControl.pad = 5
    mapLevelControl.headerH = 20
    mapLevelControl.btnH = 22
    mapLevelControl.gap = 2
    mapLevelControl.margin = 8
    local levelHeader = CreateFrame("Frame", nil, mapLevelControl)
    levelHeader:SetPoint("TOPLEFT", mapLevelControl, "TOPLEFT", 1, -1)
    levelHeader:SetPoint("TOPRIGHT", mapLevelControl, "TOPRIGHT", -1, -1)
    levelHeader:SetHeight(mapLevelControl.headerH)
    levelHeader:EnableMouse(true)
    levelHeader.bg = levelHeader:CreateTexture(nil, "BACKGROUND")
    levelHeader.bg:SetAllPoints(levelHeader)
    levelHeader.bg:SetColorTexture(0.1, 0.1, 0.13, 0.92)
    levelHeader.divider = levelHeader:CreateTexture(nil, "BORDER")
    levelHeader.divider:SetPoint("BOTTOMLEFT", levelHeader, "BOTTOMLEFT", 0, 0)
    levelHeader.divider:SetPoint("BOTTOMRIGHT", levelHeader, "BOTTOMRIGHT", 0, 0)
    levelHeader.divider:SetHeight(1)
    levelHeader.divider:SetColorTexture(0.45, 0.4, 0.28, 0.65)
    levelHeader.dots = {}
    for col = 0, 1 do
        for row = -1, 1 do
            local dot = levelHeader:CreateTexture(nil, "ARTWORK")
            dot:SetSize(2, 2)
            dot:SetPoint("LEFT", levelHeader, "LEFT", 6 + col * 4, row * 4)
            dot:SetColorTexture(0.72, 0.66, 0.52, 0.9)
            tinsert(levelHeader.dots, dot)
        end
    end

    levelHeader.title = levelHeader:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    levelHeader.title:SetPoint("LEFT", levelHeader, "LEFT", 17, 0)
    levelHeader.title:SetPoint("RIGHT", levelHeader, "RIGHT", -22, 0)
    levelHeader.title:SetJustifyH("LEFT")
    levelHeader.title:SetWordWrap(false)
    levelHeader.title:SetTextColor(1, 0.82, 0)
    AzerothCompendium:OnLanguage(function()
        levelHeader.title:SetText(AzerothCompendium:Trans("LID_MAPLEVELS"))
    end)

    local levelToggle = CreateFrame("Button", nil, levelHeader)
    levelToggle:SetSize(16, 16)
    levelToggle:SetPoint("RIGHT", levelHeader, "RIGHT", -2, 0)
    levelToggle.bg = levelToggle:CreateTexture(nil, "BACKGROUND")
    levelToggle.bg:SetAllPoints(levelToggle)
    levelToggle.bg:SetColorTexture(1, 1, 1, 0)
    levelToggle.hBar = levelToggle:CreateTexture(nil, "ARTWORK")
    levelToggle.hBar:SetSize(8, 2)
    levelToggle.hBar:SetPoint("CENTER", levelToggle, "CENTER", 0, 0)
    levelToggle.hBar:SetColorTexture(0.72, 0.66, 0.52, 0.95)
    levelToggle.vBar = levelToggle:CreateTexture(nil, "ARTWORK")
    levelToggle.vBar:SetSize(2, 8)
    levelToggle.vBar:SetPoint("CENTER", levelToggle, "CENTER", 0, 0)
    levelToggle.vBar:SetColorTexture(0.72, 0.66, 0.52, 0.95)
    levelToggle.vBar:Hide()
    levelToggle:SetScript("OnEnter", function(sel)
        sel.bg:SetColorTexture(1, 1, 1, 0.14)
        sel.hBar:SetColorTexture(1, 0.88, 0.35, 1)
        sel.vBar:SetColorTexture(1, 0.88, 0.35, 1)
        mapLevelControl:ShowCollapsedTooltip(sel)
    end)

    levelToggle:SetScript("OnLeave", function(sel)
        sel.bg:SetColorTexture(1, 1, 1, 0)
        sel.hBar:SetColorTexture(0.72, 0.66, 0.52, 0.95)
        sel.vBar:SetColorTexture(0.72, 0.66, 0.52, 0.95)
        if GameTooltip:IsOwned(sel) then AzerothCompendium:HideGameTooltip() end
    end)

    levelToggle:SetScript("OnClick", function() mapLevelControl:ToggleCollapsed() end)
    levelHeader.toggle = levelToggle
    levelHeader:SetScript("OnEnter", function(sel)
        sel.bg:SetColorTexture(0.16, 0.15, 0.18, 0.95)
        for _, dot in ipairs(sel.dots) do
            dot:SetColorTexture(1, 0.88, 0.35, 1)
        end

        mapLevelControl:ShowCollapsedTooltip(sel)
    end)

    levelHeader:SetScript("OnLeave", function(sel)
        sel.bg:SetColorTexture(0.1, 0.1, 0.13, 0.92)
        for _, dot in ipairs(sel.dots) do
            dot:SetColorTexture(0.72, 0.66, 0.52, 0.9)
        end

        if GameTooltip:IsOwned(sel) then AzerothCompendium:HideGameTooltip() end
    end)

    levelHeader:SetScript("OnMouseDown", function(_, button) mapLevelControl:StartDrag(button) end)
    levelHeader:SetScript("OnMouseUp", function(_, button)
        local moved = mapLevelControl.dragMoved
        mapLevelControl:StopDrag()
        if button == "LeftButton" and not moved then mapLevelControl:ToggleCollapsed() end
    end)

    mapLevelControl.header = levelHeader
    local levelScroll = CreateFrame("ScrollFrame", nil, mapLevelControl)
    levelScroll:SetPoint("TOPLEFT", mapLevelControl, "TOPLEFT", mapLevelControl.pad, -(mapLevelControl.headerH + mapLevelControl.pad))
    levelScroll:SetPoint("BOTTOMRIGHT", mapLevelControl, "BOTTOMRIGHT", -mapLevelControl.pad, mapLevelControl.pad)
    local levelContent = CreateFrame("Frame", nil, levelScroll)
    levelContent:SetSize(1, 1)
    levelScroll:SetScrollChild(levelContent)
    mapLevelControl.scroll = levelScroll
    mapLevelControl.content = levelContent
    mapLevelControl.measure = mapLevelControl:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    mapLevelControl.measure:Hide()
    mapLevelControl.buttons = {}
    local function ClampLevelScroll(value)
        local maxScroll = math.max(0, (levelContent:GetHeight() or 0) - (levelScroll:GetHeight() or 0))
        return math.max(0, math.min(maxScroll, value or 0))
    end

    function mapLevelControl:GetBounds()
        local viewW = mapView:GetWidth() or 0
        local viewH = mapView:GetHeight() or 0
        local boxW = self:GetWidth() or 0
        local boxH = self:GetHeight() or 0
        local m = self.margin
        local maxX = math.max(m, viewW - boxW - m)
        local maxY = math.max(m, viewH - boxH - m)
        return m, maxX, m, maxY
    end

    function mapLevelControl:LoadPosition()
        if self.posRX ~= nil and self.posRY ~= nil then return end
        local saved = type(ACOTAB) == "table" and ACOTAB.MAPLEVELPOS or nil
        if type(saved) == "table" and type(saved.rx) == "number" and type(saved.ry) == "number" then
            self.posRX = math.max(0, math.min(1, saved.rx))
            self.posRY = math.max(0, math.min(1, saved.ry))
        else
            self.posRX = 0
            self.posRY = 0.5
        end
    end

    function mapLevelControl:SavePosition()
        if self.posRX == nil or self.posRY == nil then return end
        ACOTAB = ACOTAB or {}
        ACOTAB.MAPLEVELPOS = {
            rx = self.posRX,
            ry = self.posRY,
        }
    end

    function mapLevelControl:ApplyPixelPosition(x, y, updateRatios)
        local minX, maxX, minY, maxY = self:GetBounds()
        local cx = math.max(minX, math.min(maxX, x))
        local cy = math.max(minY, math.min(maxY, y))
        self.posX = cx
        self.posY = cy
        self:ClearAllPoints()
        self:SetPoint("TOPLEFT", mapView, "TOPLEFT", cx, -cy)
        if updateRatios then
            if maxX > minX then self.posRX = (cx - minX) / (maxX - minX) end
            if maxY > minY then self.posRY = (cy - minY) / (maxY - minY) end
        end
    end

    function mapLevelControl:ApplyRatioPosition()
        self:LoadPosition()
        local minX, maxX, minY, maxY = self:GetBounds()
        local x = minX + self.posRX * (maxX - minX)
        local y = minY + self.posRY * (maxY - minY)
        self:ApplyPixelPosition(x, y, false)
    end

    function mapLevelControl:OnDragUpdate()
        if not self.dragging or not IsMouseButtonDown("LeftButton") then
            self:StopDrag()
            return
        end

        local cx, cy = GetCursorPosition()
        local scale = mapView:GetEffectiveScale()
        if scale == nil or scale <= 0 then scale = 1 end
        local dx = (cx - self.dragStartX) / scale
        local dy = (cy - self.dragStartY) / scale
        if not self.dragMoved and math.abs(dx) < 4 and math.abs(dy) < 4 then return end
        self.dragMoved = true
        self:ApplyPixelPosition(self.dragOriginX + dx, self.dragOriginY - dy, true)
    end

    function mapLevelControl:StartDrag(button)
        if button ~= "LeftButton" then return end
        self:LoadPosition()
        if self.posX == nil or self.posY == nil then self:ApplyRatioPosition() end
        local cx, cy = GetCursorPosition()
        self.dragging = true
        self.dragMoved = false
        self.suppressClick = false
        self.dragStartX = cx
        self.dragStartY = cy
        self.dragOriginX = self.posX or self.margin
        self.dragOriginY = self.posY or self.margin
        self:SetScript("OnUpdate", self.OnDragUpdate)
    end

    function mapLevelControl:StopDrag()
        if not self.dragging then return end
        self.dragging = false
        self:SetScript("OnUpdate", nil)
        if self.dragMoved then
            self.suppressClick = true
            self:SavePosition()
        end
    end

    mapLevelControl:SetScript("OnMouseDown", function(sel, button) sel:StartDrag(button) end)
    mapLevelControl:SetScript("OnMouseUp", function(sel) sel:StopDrag() end)
    mapLevelControl:SetScript("OnHide", function(sel) sel:StopDrag() end)
    mapLevelControl:SetScript("OnMouseWheel", function(_, delta)
        local step = mapLevelControl.btnH + mapLevelControl.gap
        levelScroll:SetVerticalScroll(ClampLevelScroll(levelScroll:GetVerticalScroll() - delta * step))
    end)

    function mapLevelControl:GetButton(index)
        local btn = self.buttons[index]
        if btn ~= nil then return btn end
        btn = CreateFrame("Button", nil, self.content)
        btn:SetHeight(self.btnH)
        btn.bg = btn:CreateTexture(nil, "BACKGROUND")
        btn.bg:SetAllPoints(btn)
        btn.accent = btn:CreateTexture(nil, "ARTWORK")
        btn.accent:SetPoint("TOPLEFT", btn, "TOPLEFT", 0, 0)
        btn.accent:SetPoint("BOTTOMLEFT", btn, "BOTTOMLEFT", 0, 0)
        btn.accent:SetWidth(2)
        btn.accent:SetColorTexture(1, 0.82, 0, 1)
        btn.accent:Hide()
        btn.highlight = btn:CreateTexture(nil, "HIGHLIGHT")
        btn.highlight:SetAllPoints(btn)
        btn.highlight:SetColorTexture(1, 1, 1, 0.14)
        btn.highlight:SetBlendMode("ADD")
        btn.label = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        btn.label:SetPoint("LEFT", btn, "LEFT", 8, 0)
        btn.label:SetPoint("RIGHT", btn, "RIGHT", -8, 0)
        btn.label:SetJustifyH("LEFT")
        btn.label:SetWordWrap(false)
        btn:SetScript("OnClick", function(sel)
            if sel.levelIndex then SelectMapLevel(sel.levelIndex) end
        end)

        btn:SetScript("OnEnter", function(sel)
            if sel.fullLabel and sel.label.IsTruncated and sel.label:IsTruncated() then
                GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
                GameTooltip:SetText(sel.fullLabel, 1, 0.82, 0)
                GameTooltip:Show()
            end
        end)

        btn:SetScript("OnLeave", function() AzerothCompendium:HideGameTooltip() end)
        self.buttons[index] = btn
        return btn
    end

    function mapLevelControl:ShowCollapsedTooltip(owner)
        if not self.collapsed or not self.activeLabel or self.activeLabel == "" then return end
        GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
        GameTooltip:SetText(self.activeLabel, 1, 0.82, 0)
        GameTooltip:Show()
    end

    function mapLevelControl:LoadCollapsed()
        if self.collapsed ~= nil then return end
        self.collapsed = type(ACOTAB) == "table" and ACOTAB.MAPLEVELCOLLAPSED == true or false
    end

    function mapLevelControl:SaveCollapsed()
        ACOTAB = ACOTAB or {}
        ACOTAB.MAPLEVELCOLLAPSED = self.collapsed == true
    end

    function mapLevelControl:UpdateCollapsedVisuals()
        local collapsed = self.collapsed == true
        self.header.divider:SetShown(not collapsed)
        self.header.toggle.vBar:SetShown(collapsed)
        self.scroll:SetShown(not collapsed)
        self:EnableMouseWheel(not collapsed)
    end

    function mapLevelControl:SetCollapsed(collapsed)
        self.collapsed = collapsed == true
        self:SaveCollapsed()
        self:UpdateCollapsedVisuals()
        if not self.collapsed and GameTooltip and (GameTooltip:IsOwned(self.header) or GameTooltip:IsOwned(self.header.toggle)) then AzerothCompendium:HideGameTooltip() end
        self:Layout()
    end

    function mapLevelControl:ToggleCollapsed()
        self:LoadCollapsed()
        self:SetCollapsed(not self.collapsed)
    end

    function mapLevelControl:Layout()
        local count = self.count or 0
        if count <= 0 then return end
        self:LoadCollapsed()
        self:UpdateCollapsedVisuals()
        local viewW = mapView:GetWidth() or 400
        local viewH = mapView:GetHeight() or 300
        local maxInnerW = math.max(60, viewW - self.margin * 2 - self.pad * 2)
        if self.collapsed then
            local boxW = math.min(self.collapsedWidth or 96, maxInnerW + self.pad * 2)
            self:SetSize(boxW, self.headerH + 2)
            self:ApplyRatioPosition()
            self:SetFrameLevel((mapView.pinTopLevel or (mapView.viewport:GetFrameLevel() + 20)) + 5)

            return
        end

        local step = self.btnH + self.gap
        local contentH = count * self.btnH + math.max(0, count - 1) * self.gap
        local maxScrollH = math.max(self.btnH, viewH - self.margin * 2 - self.pad * 2 - self.headerH)
        local visibleH = math.min(contentH, maxScrollH)
        local innerW = math.min(self.innerWidth or 140, maxInnerW)
        self:SetSize(innerW + self.pad * 2, visibleH + self.pad * 2 + self.headerH)
        self.content:SetSize(innerW, contentH)
        for i = 1, count do
            local btn = self.buttons[i]
            if btn then
                btn:SetWidth(innerW)
                btn:ClearAllPoints()
                btn:SetPoint("TOPLEFT", self.content, "TOPLEFT", 0, -(i - 1) * step)
            end
        end

        local active = self.activeIndex or 1
        local activeTop = (active - 1) * step
        local activeBottom = activeTop + self.btnH
        local cur = self.scroll:GetVerticalScroll() or 0
        if activeTop < cur then
            cur = activeTop
        elseif activeBottom > cur + visibleH then
            cur = activeBottom - visibleH
        end

        self.scroll:SetVerticalScroll(ClampLevelScroll(cur))
        self:ApplyRatioPosition()
        self:SetFrameLevel((mapView.pinTopLevel or (mapView.viewport:GetFrameLevel() + 20)) + 5)
    end

    function mapLevelControl:Refresh(maps, activeIndex)
        local count = maps and #maps or 0
        self.count = count
        self.activeIndex = activeIndex or 1
        self.activeLabel = nil
        local maxW = 0
        for i = 1, count do
            local btn = self:GetButton(i)
            local text = GetMapLevelLabel(maps, i)
            btn.levelIndex = i
            btn.fullLabel = text
            btn.label:SetText(text)
            self.measure:SetText(text)
            local textW = self.measure:GetStringWidth() or 0
            if textW > maxW then maxW = textW end
            local active = i == self.activeIndex
            if active then
                self.activeLabel = text
                btn.bg:SetColorTexture(0.85, 0.68, 0.2, 0.28)
                btn.accent:Show()
                btn.label:SetTextColor(1, 0.88, 0.35)
            else
                btn.bg:SetColorTexture(0.14, 0.14, 0.17, 0.65)
                btn.accent:Hide()
                btn.label:SetTextColor(0.88, 0.88, 0.9)
            end

            btn:Show()
        end

        for i = count + 1, #self.buttons do
            self.buttons[i]:Hide()
        end

        self.measure:SetText(AzerothCompendium:Trans("LID_MAPLEVELS"))
        local titleW = self.measure:GetStringWidth() or 0
        local headerW = titleW + 34
        if headerW > maxW then maxW = headerW end
        self.collapsedWidth = math.max(84, math.min(200, math.ceil(titleW) + 46))
        self.innerWidth = math.max(110, math.min(200, math.ceil(maxW) + 20))
        self:Layout()
    end

    mapLevelControl:Hide()
    compendium.mapLevel = mapLevelControl
    compendium.middleTabs = {}
    AzerothCompendium.ProfileLap("CreateJournal.MiddleTabs")
    local mapTab = CreateTabButton(compendium, "LID_MAP", TAB_ICONS["map"], function()
        middleKind = "map"
        SaveNavigationState()
        RefreshBosses()
    end)

    AzerothCompendium:AnchorContentTab(mapTab, bosses)
    local bossTab = CreateTabButton(compendium, "LID_BOSSES", TAB_ICONS["bosses"], function()
        middleKind = "bosses"
        SaveNavigationState()
        RefreshBosses()
    end)

    AzerothCompendium:AnchorContentTab(bossTab, bosses, mapTab)
    local questTab = CreateTabButton(compendium, "LID_QUESTS", TAB_ICONS["quests"], function()
        middleKind = "quests"
        SaveNavigationState()
        RefreshBosses()
    end)

    AzerothCompendium:AnchorContentTab(questTab, bosses, bossTab)
    local repTab = CreateTabButton(compendium, "LID_REPUTATION", TAB_ICONS["reputation"], function(sel)
        if sel.factionID ~= nil then AzerothCompendium:OpenFaction(sel.factionID) end
    end)
    AzerothCompendium:AnchorContentTab(repTab, bosses, questTab)
    repTab:SetScript("OnEnter", function(sel)
        local factionID = sel.factionID
        if factionID == nil then return end
        local factionName = AzerothCompendium:GetFactionName(factionID)
        local rep = AzerothCompendium:GetFactionReputation(factionID)
        GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
        GameTooltip:SetText(factionName, 1, 0.82, 0)
        if rep then
            local color = FACTION_BAR_COLORS and FACTION_BAR_COLORS[rep.standing] or {r = 0.8, g = 0.8, b = 0.8}
            GameTooltip:AddLine(AzerothCompendium:FormatReputationProgress(rep), color.r, color.g, color.b)
        end
        local attunement = AzerothCompendium:GetAttunement(selectedInstance)
        if attunement and attunement.factionID == factionID and attunement.standing ~= nil then
            local met = AzerothCompendium:HasAttunementStanding(factionID, attunement.standing)
            local keyName = attunement.key and AzerothCompendium:GetItemDisplay(attunement.key) or nil
            local reqLine = keyName and format("%s (%s) · %s", AzerothCompendium:Trans("LID_REPUTATION"), AzerothCompendium:GetStandingLabel(attunement.standing), keyName) or format("%s: %s", AzerothCompendium:Trans("LID_REPUTATION"), AzerothCompendium:GetStandingLabel(attunement.standing))
            GameTooltip:AddLine(reqLine, met and 0.25 or 1, met and 1 or 0.5, 0.25, true)
        end
        GameTooltip:AddLine(format(AzerothCompendium:Trans("LID_ATTUNEOPENFACTION"), factionName), 0.6, 0.6, 0.6, true)
        GameTooltip:Show()
    end)
    repTab:Hide()
    compendium.repTab = repTab
    local lfgTab = CreateFrame("Button", nil, compendium)
    lfgTab:SetSize(32, 32)
    lfgTab:SetFrameLevel(compendium:GetFrameLevel() + 4)
    AzerothCompendium:AddLayout(lfgTab, function(modern)
        lfgTab:ClearAllPoints()
        local anchor = repTab:IsShown() and repTab or questTab
        lfgTab:SetPoint("LEFT", anchor, "RIGHT", 10, modern and 0 or 4)
    end)
    lfgTab.ring = lfgTab:CreateTexture(nil, "BACKGROUND", nil, -1)
    lfgTab.ring:SetAllPoints()
    lfgTab.ring:SetTexture(AzerothCompendium.Theme.MEDIA .. "circle")
    AzerothCompendium.Theme:Tint(lfgTab.ring, AzerothCompendium.Theme.colors.border)
    lfgTab.background = lfgTab:CreateTexture(nil, "BACKGROUND")
    lfgTab.background:SetPoint("TOPLEFT", 1, -1)
    lfgTab.background:SetPoint("BOTTOMRIGHT", -1, 1)
    lfgTab.background:SetTexture(AzerothCompendium.Theme.MEDIA .. "circle")
    AzerothCompendium.Theme:Tint(lfgTab.background, AzerothCompendium.Theme.colors.control)
    lfgTab.icon = lfgTab:CreateTexture(nil, "ARTWORK")
    lfgTab.icon:SetPoint("TOPLEFT", -2, 2)
    lfgTab.icon:SetPoint("BOTTOMRIGHT", 2, -2)
    lfgTab.icon:SetTexture(TAB_ICONS["lfg"].texture)
    lfgTab.icon:SetTexCoord(unpack(TAB_ICONS["lfg"].texCoords))
    lfgTab.highlight = lfgTab:CreateTexture(nil, "HIGHLIGHT")
    lfgTab.highlight:SetPoint("TOPLEFT", 1, -1)
    lfgTab.highlight:SetPoint("BOTTOMRIGHT", -1, 1)
    lfgTab.highlight:SetTexture(AzerothCompendium.Theme.MEDIA .. "circle")
    lfgTab.highlight:SetVertexColor(1, 1, 1, 0.12)
    lfgTab:SetScript("OnEnter", function(sel)
        AzerothCompendium:AttachMapOpener(sel, nil, AzerothCompendium:GetLFGClickButton())
        GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
        GameTooltip:SetText(AzerothCompendium:Trans("LID_LFG"))
        GameTooltip:Show()
    end)
    lfgTab:SetScript("OnLeave", function() AzerothCompendium:HideGameTooltip() end)
    lfgTab:Hide()
    compendium.lfgTab = lfgTab
    if AzerothCompendium:CheckTemplates("WowStyle1DropdownTemplate") then
        compendium.difficultyControl = CreateTemplated("DropdownButton", nil, compendium, {"WowStyle1DropdownTemplate"})
        compendium.difficultyControl:SetupMenu(function(_, rootDescription)
            for _, heroic in ipairs({false, true}) do
                rootDescription:CreateRadio(AzerothCompendium:Trans(heroic and "LID_HEROIC" or "LID_NORMAL"), function() return AzerothCompendium:IsHeroicSelected() == heroic end, function() compendium.difficultyControl:Select(heroic) end)
            end
        end)
    else
        compendium.difficultyControl = CreateTemplated("Button", nil, compendium, {"UIPanelButtonTemplate"})
        compendium.difficultyControl:SetScript("OnClick", function(sel)
            local entries = {}
            for _, heroic in ipairs({false, true}) do
                tinsert(entries, {
                    text = AzerothCompendium:Trans(heroic and "LID_HEROIC" or "LID_NORMAL"),
                    checked = function() return AzerothCompendium:IsHeroicSelected() == heroic end,
                    func = function() sel:Select(heroic) end
                })
            end

            AzerothCompendium:ShowContextMenu(sel, entries)
        end)
        compendium.difficultyControl.arrow = compendium.difficultyControl:CreateTexture(nil, "ARTWORK")
        compendium.difficultyControl.arrow:SetSize(16, 16)
        compendium.difficultyControl.arrow:SetPoint("RIGHT", compendium.difficultyControl, "RIGHT", -3, 0)
        compendium.difficultyControl.arrow:SetTexture("Interface\\Buttons\\UI-ScrollBar-ScrollDownButton-Up")
    end

    compendium.difficultyControl:SetSize(120, 22)
    compendium.difficultyControl:SetPoint("LEFT", lfgTab, "RIGHT", 10, 0)
    compendium.difficultyControl:Hide()
    function compendium.difficultyControl:Select(heroic)
        AzerothCompendium:SetHeroicSelected(heroic)
        self:Refresh()
        RefreshBosses()
    end

    function compendium.difficultyControl:Refresh()
        local shown = (listKind == "dungeon" or listKind == "raid") and not compendium.overviewActive and AzerothCompendium:HasDifficulties(selectedInstance)
        self:SetShown(shown)
        if shown then AzerothCompendium:SetDropdownText(self, AzerothCompendium:Trans(AzerothCompendium:IsHeroicSelected() and "LID_HEROIC" or "LID_NORMAL")) end
    end

    compendium.difficultyControl:HookScript("OnEnter", function(sel)
        GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
        GameTooltip:SetText(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_DIFFICULTY")))
        GameTooltip:Show()
    end)

    compendium.difficultyControl:HookScript("OnLeave", function() GameTooltip:Hide() end)
    compendium.middleTabs["map"] = mapTab
    compendium.middleTabs["bosses"] = bossTab
    compendium.middleTabs["quests"] = questTab
    AzerothCompendium.ProfileLap("CreateJournal.FactionToggle")
    compendium.factionToggle = CreateFrame("Frame", nil, compendium)
    compendium.factionToggle:SetSize(64, 28)
    compendium.factionToggle:SetPoint("TOPRIGHT", compendium, "TOPRIGHT", -16, -90)
    compendium.factionToggle:SetFrameLevel(compendium:GetFrameLevel() + 4)
    compendium.factionToggle.buttons = {}
    for side, icon in ipairs({"Interface\\Icons\\INV_BannerPVP_02", "Interface\\Icons\\INV_BannerPVP_01"}) do
        local button = CreateFrame("Button", nil, compendium.factionToggle)
        button:SetSize(28, 28)
        button:SetPoint("LEFT", compendium.factionToggle, "LEFT", (side - 1) * 34, 0)
        button.icon = button:CreateTexture(nil, "ARTWORK")
        button.icon:SetPoint("TOPLEFT", 3, -3)
        button.icon:SetPoint("BOTTOMRIGHT", -3, 3)
        button.icon:SetTexture(icon)
        button:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
        button:GetHighlightTexture():ClearAllPoints()
        button:GetHighlightTexture():SetAllPoints(button.icon)
        if button.CreateMaskTexture and button:GetHighlightTexture().AddMaskTexture then
            local mask = button:CreateMaskTexture()
            mask:SetAllPoints(button.icon)
            mask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
            button:GetHighlightTexture():AddMaskTexture(mask)
        end
        button.ring = AddIconRing(button, button.icon, 22, true)
        button:SetScript("OnClick", function()
            AzerothCompendium:SetConfig("QUESTFACTION", side)
            AzerothCompendium:RefreshCompendium()
        end)
        button:SetScript("OnEnter", function(owner)
            GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
            GameTooltip:SetText(AzerothCompendium:GetCompendiumTooltipLabel(side == 1 and FACTION_ALLIANCE or FACTION_HORDE))
            GameTooltip:Show()
        end)
        button:SetScript("OnLeave", function() GameTooltip:Hide() end)
        compendium.factionToggle.buttons[side] = button
    end

    compendium.factionToggle.classFilter = CreateFrame("CheckButton", nil, compendium.factionToggle, "UICheckButtonTemplate")
    compendium.factionToggle.classFilter:SetSize(24, 24)
    compendium.factionToggle.classFilter:SetPoint("RIGHT", compendium.factionToggle, "LEFT", -4, 0)
    compendium.factionToggle.classFilter:SetChecked(AzerothCompendium:IsClassFilterOn() == true)
    compendium.factionToggle.classFilter.label = compendium.factionToggle.classFilter:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    compendium.factionToggle.classFilter.label:SetPoint("LEFT", compendium.factionToggle.classFilter, "RIGHT", 2, 0)
    compendium.factionToggle.classFilter.label:SetText(AzerothCompendium:Trans("LID_ONLYOWNCLASS"))
    compendium.factionToggle.classFilter:SetScript("OnClick", function(owner)
        AzerothCompendium:SetScopedClassFilter(owner:GetChecked() == true)
    end)

    compendium.factionToggle.classFilter:SetScript("OnEnter", function(owner)
        GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
        GameTooltip:SetText(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_ONLYOWNCLASS")))
        GameTooltip:AddLine(AzerothCompendium:Trans("LID_HIDEOTHERCLASSQUESTS"), 1, 1, 1, true)
        GameTooltip:Show()
    end)

    compendium.factionToggle.classFilter:SetScript("OnLeave", function() GameTooltip:Hide() end)
    compendium.factionToggle.classHeader = CreateFrame("CheckButton", nil, compendium.factionToggle, "UICheckButtonTemplate")
    compendium.factionToggle.classHeader:SetSize(26, 26)
    compendium.factionToggle.classHeader:SetPoint("RIGHT", compendium.factionToggle, "LEFT", -4, 0)
    compendium.factionToggle.classHeader:SetChecked(AzerothCompendium:IsClassFilterOn() == true)
    compendium.factionToggle.classHeader.label = compendium.factionToggle.classHeader:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    compendium.factionToggle.classHeader.label:SetPoint("RIGHT", compendium.factionToggle.classHeader, "LEFT", 0, 1)
    compendium.factionToggle.classHeader.label:SetText(AzerothCompendium:Trans("LID_ONLYOWNCLASS"))
    compendium.factionToggle.classHeader:SetScript("OnClick", function(owner) AzerothCompendium:SetScopedClassFilter(owner:GetChecked() == true) end)
    compendium.factionToggle.classHeader:SetScript("OnEnter", compendium.factionToggle.classFilter:GetScript("OnEnter"))
    compendium.factionToggle.classHeader:SetScript("OnLeave", function() GameTooltip:Hide() end)
    compendium.factionToggle.professionFilter = CreateFrame("CheckButton", nil, compendium.factionToggle, "UICheckButtonTemplate")
    compendium.factionToggle.professionFilter:SetSize(24, 24)
    compendium.factionToggle.professionFilter:SetPoint("RIGHT", compendium.factionToggle, "LEFT", -4, 0)
    compendium.factionToggle.professionFilter:SetChecked(AzerothCompendium:IsOnlyMyProfessions() == true)
    compendium.factionToggle.professionFilter.label = compendium.factionToggle.professionFilter:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    compendium.factionToggle.professionFilter.label:SetPoint("LEFT", compendium.factionToggle.professionFilter, "RIGHT", 2, 0)
    compendium.factionToggle.professionFilter.label:SetText(AzerothCompendium:Trans("LID_ONLYMYPROFESSIONS"))
    compendium.factionToggle.professionFilter:SetScript("OnClick", function(owner)
        AzerothCompendium:SetScopedProfessionFilter(owner:GetChecked() == true)
    end)

    compendium.factionToggle.professionFilter:SetScript("OnEnter", function(owner)
        GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
        GameTooltip:SetText(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_ONLYMYPROFESSIONS")))
        local professions = AzerothCompendium:GetPlayerProfessions().list
        if #professions > 0 then
            GameTooltip:AddLine(AzerothCompendium:Trans("LID_ONLYMYPROFESSIONSQUESTSHINT", nil, table.concat(professions, ", ")), 1, 1, 1, true)
        else
            GameTooltip:AddLine(AzerothCompendium:Trans("LID_NOPROFESSIONS"), 1, 0.3, 0.3, true)
        end

        GameTooltip:Show()
    end)

    compendium.factionToggle.professionFilter:SetScript("OnLeave", function() GameTooltip:Hide() end)
    compendium.factionToggle.professionFilter:Hide()
    compendium.factionToggle.professionHeader = CreateFrame("CheckButton", nil, compendium.factionToggle, "UICheckButtonTemplate")
    compendium.factionToggle.professionHeader:SetSize(26, 26)
    compendium.factionToggle.professionHeader:SetPoint("RIGHT", compendium.factionToggle, "LEFT", -4, 0)
    compendium.factionToggle.professionHeader:SetChecked(AzerothCompendium:IsOnlyMyProfessions() == true)
    compendium.factionToggle.professionHeader.label = compendium.factionToggle.professionHeader:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    compendium.factionToggle.professionHeader.label:SetPoint("RIGHT", compendium.factionToggle.professionHeader, "LEFT", 0, 1)
    compendium.factionToggle.professionHeader.label:SetText(AzerothCompendium:Trans("LID_ONLYMYPROFESSIONS"))
    compendium.factionToggle.professionHeader:SetScript("OnClick", function(owner) AzerothCompendium:SetScopedProfessionFilter(owner:GetChecked() == true) end)
    compendium.factionToggle.professionHeader:SetScript("OnEnter", compendium.factionToggle.professionFilter:GetScript("OnEnter"))
    compendium.factionToggle.professionHeader:SetScript("OnLeave", function() GameTooltip:Hide() end)
    compendium.factionToggle.professionHeader:Hide()
    compendium.factionToggle.completedFilter = CreateFrame("CheckButton", nil, compendium.factionToggle, "UICheckButtonTemplate")
    compendium.factionToggle.completedFilter:SetSize(26, 26)
    compendium.factionToggle.completedFilter:SetPoint("RIGHT", compendium.factionToggle.classHeader.label, "LEFT", -8, -1)
    compendium.factionToggle.completedFilter:SetChecked(type(ACOTABPC) ~= "table" or ACOTABPC.QUESTHIDECOMPLETED ~= false)
    compendium.factionToggle.completedFilter.label = compendium.factionToggle.completedFilter:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    compendium.factionToggle.completedFilter.label:SetPoint("RIGHT", compendium.factionToggle.completedFilter, "LEFT", 0, 1)
    compendium.factionToggle.completedFilter.label:SetText(AzerothCompendium:Trans("LID_HIDECOMPLETEDQUESTS"))
    compendium.factionToggle.completedFilter:SetScript("OnClick", function(owner)
        ACOTABPC = ACOTABPC or {}
        ACOTABPC.QUESTHIDECOMPLETED = owner:GetChecked() == true
        AzerothCompendium:RefreshCompendium()
    end)

    compendium.factionToggle.completedFilter:SetScript("OnEnter", function(owner)
        GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
        GameTooltip:SetText(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_HIDECOMPLETEDQUESTS")))
        GameTooltip:AddLine(AzerothCompendium:Trans("LID_HIDECOMPLETEDQUESTSHINT"), 1, 1, 1, true)
        GameTooltip:Show()
    end)

    compendium.factionToggle.completedFilter:SetScript("OnLeave", function() GameTooltip:Hide() end)
    compendium.factionToggle.ignoredFilter = CreateFrame("CheckButton", nil, compendium.factionToggle, "UICheckButtonTemplate")
    compendium.factionToggle.ignoredFilter:SetChecked(AzerothCompendium:IsHideIgnoredQuests())
    compendium.factionToggle.ignoredFilter:SetScript("OnClick", function(owner)
        AzerothCompendium:SetHideIgnoredQuests(owner:GetChecked() == true)
        AzerothCompendium:RefreshCompendium()
        if AzerothCompendium.QuestWidget and AzerothCompendium.QuestWidget.Refresh then AzerothCompendium.QuestWidget:Refresh() end
    end)

    compendium.factionToggle.ignoredFilter:SetScript("OnEnter", function(owner)
        GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
        GameTooltip:SetText(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_HIDEIGNOREDQUESTS")))
        GameTooltip:AddLine(AzerothCompendium:Trans("LID_HIDEIGNOREDQUESTSHINT"), 1, 1, 1, true)
        GameTooltip:Show()
    end)

    compendium.factionToggle.ignoredFilter:SetScript("OnLeave", function() GameTooltip:Hide() end)
    compendium.factionToggle.ignoredFilter:Hide()
    compendium.factionToggle.spoilerFilter = CreateFrame("CheckButton", nil, compendium.factionToggle, "UICheckButtonTemplate")
    compendium.factionToggle.spoilerFilter:SetSize(26, 26)
    compendium.factionToggle.spoilerFilter:SetPoint("RIGHT", compendium.factionToggle.completedFilter.label, "LEFT", -8, -1)
    compendium.factionToggle.spoilerFilter.label = compendium.factionToggle.spoilerFilter:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    compendium.factionToggle.spoilerFilter.label:SetPoint("RIGHT", compendium.factionToggle.spoilerFilter, "LEFT", 0, 1)
    compendium.factionToggle.spoilerFilter.label:SetText(AzerothCompendium:Trans("LID_SPOILERFREE"))
    compendium.factionToggle.spoilerFilter:SetScript("OnClick", function(owner)
        ACOTABPC = ACOTABPC or {}
        ACOTABPC.SPOILERFREE = owner:GetChecked() == true
        AzerothCompendium:RefreshCompendium()
    end)

    compendium.factionToggle.spoilerFilter:SetScript("OnEnter", function(owner)
        GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
        GameTooltip:SetText(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_SPOILERFREE")))
        GameTooltip:AddLine(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_QUESTSPOILERFREEHINT")), 1, 1, 1, true)
        GameTooltip:Show()
    end)

    compendium.factionToggle.spoilerFilter:SetScript("OnLeave", function() GameTooltip:Hide() end)
    compendium.factionToggle.lockedFilter = CreateFrame("CheckButton", nil, compendium.factionToggle, "UICheckButtonTemplate")
    compendium.factionToggle.lockedFilter:SetChecked(type(ACOTABPC) == "table" and ACOTABPC.QUESTHIDELOCKED == true)
    compendium.factionToggle.lockedFilter:SetScript("OnClick", function(owner)
        ACOTABPC = ACOTABPC or {}
        ACOTABPC.QUESTHIDELOCKED = owner:GetChecked() == true
        if compendium.questTree and compendium.questTree:IsShown() then compendium.questTree:Layout() end
        if compendium.detailQuestTree and compendium.detailQuestTree:IsShown() then compendium.detailQuestTree:Layout() end
    end)

    compendium.factionToggle.lockedFilter:SetScript("OnEnter", function(owner)
        GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
        GameTooltip:SetText(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_HIDELOCKEDQUESTS")))
        GameTooltip:AddLine(AzerothCompendium:Trans("LID_HIDELOCKEDQUESTSHINT"), 1, 1, 1, true)
        GameTooltip:Show()
    end)

    compendium.factionToggle.lockedFilter:SetScript("OnLeave", function() GameTooltip:Hide() end)
    compendium.factionToggle.lockedFilter:Hide()
    compendium.factionToggle.expandAllFilter = CreateFrame("CheckButton", nil, compendium.factionToggle, "UICheckButtonTemplate")
    compendium.factionToggle.expandAllFilter:SetChecked(type(ACOTABPC) == "table" and ACOTABPC.QUESTTREEEXPANDALL == true)
    compendium.factionToggle.expandAllFilter:SetScript("OnClick", function(owner)
        ACOTABPC = ACOTABPC or {}
        ACOTABPC.QUESTTREEEXPANDALL = owner:GetChecked() == true
        if compendium.questTree then
            compendium.questTree.collapseOverride = {}
            if compendium.questTree:IsShown() then compendium.questTree:Layout() end
        end
        if compendium.detailQuestTree and compendium.detailQuestTree:IsShown() then
            compendium.detailQuestTree.collapseOverride = {}
            compendium.detailQuestTree:Layout()
        end
    end)

    compendium.factionToggle.expandAllFilter:SetScript("OnEnter", function(owner)
        GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
        GameTooltip:SetText(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_EXPANDALLSECTIONS")))
        GameTooltip:AddLine(AzerothCompendium:Trans("LID_EXPANDALLSECTIONSHINT"), 1, 1, 1, true)
        GameTooltip:Show()
    end)

    compendium.factionToggle.expandAllFilter:SetScript("OnLeave", function() GameTooltip:Hide() end)
    compendium.factionToggle.expandAllFilter:Hide()
    compendium.factionToggle.compactTreeFilter = CreateFrame("CheckButton", nil, compendium.factionToggle, "UICheckButtonTemplate")
    compendium.factionToggle.compactTreeFilter:SetChecked(AzerothCompendium:GetConfig("QUESTTREECOMPACT", false) == true)
    compendium.factionToggle.compactTreeFilter:SetScript("OnClick", function(owner)
        AzerothCompendium:SetConfig("QUESTTREECOMPACT", owner:GetChecked() == true)
        if compendium.questTree and compendium.questTree:IsShown() then compendium.questTree:Layout() end
        if compendium.detailQuestTree and compendium.detailQuestTree:IsShown() then
            compendium.detailQuestTree:Layout()
        end
    end)

    compendium.factionToggle.compactTreeFilter:SetScript("OnEnter", function(owner)
        GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
        GameTooltip:SetText(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_COMPACTTREEVIEW")))
        GameTooltip:AddLine(AzerothCompendium:Trans("LID_COMPACTTREEVIEWHINT"), 1, 1, 1, true)
        GameTooltip:Show()
    end)

    compendium.factionToggle.compactTreeFilter:SetScript("OnLeave", function() GameTooltip:Hide() end)
    compendium.factionToggle.compactTreeFilter:Hide()
    do
        local toggle = compendium.factionToggle
        local _, playerClass = UnitClass("player")
        local classCoords = CLASS_ICON_TCOORDS and playerClass and CLASS_ICON_TCOORDS[playerClass]
        AzerothCompendium:MakeIconToggle(toggle.classHeader, classCoords and "Interface\\TargetingFrame\\UI-Classes-Circles" or "Interface\\Icons\\INV_Misc_QuestionMark", classCoords)
        AzerothCompendium:MakeIconToggle(toggle.professionHeader, "Interface\\Icons\\INV_Scroll_03")
        AzerothCompendium:MakeIconToggle(toggle.completedFilter, "Interface\\RaidFrame\\ReadyCheck-Ready")
        AzerothCompendium:MakeIconToggle(toggle.ignoredFilter, "Interface\\RaidFrame\\ReadyCheck-NotReady")
        AzerothCompendium:MakeIconToggle(toggle.spoilerFilter, "Interface\\Icons\\Ability_Stealth")
        AzerothCompendium:MakeIconToggle(toggle.lockedFilter, "Interface\\LFGFrame\\UI-LFG-ICON-LOCK")
        AzerothCompendium:MakeIconToggle(toggle.expandAllFilter, "Interface\\Buttons\\UI-PlusButton-Up", {0.14, 0.86, 0.14, 0.86})
        AzerothCompendium:MakeIconToggle(toggle.compactTreeFilter, "Interface\\Icons\\INV_Misc_Note_01")
        toggle.separator = toggle:CreateTexture(nil, "ARTWORK")
        toggle.separator:SetSize(1, 20)
        toggle.separator:SetColorTexture(1, 1, 1, 0.2)
        toggle.factionSeparator = toggle:CreateTexture(nil, "ARTWORK")
        toggle.factionSeparator:SetSize(1, 20)
        toggle.factionSeparator:SetColorTexture(1, 1, 1, 0.2)
        function toggle:GetLeftmostFilter()
            if self.lockedFilter:IsShown() then return self.lockedFilter end
            if self.compactTreeFilter:IsShown() then return self.compactTreeFilter end
            if self.expandAllFilter:IsShown() then return self.expandAllFilter end
            if self.ignoredFilter:IsShown() then return self.ignoredFilter end

            return self.completedFilter
        end

        function toggle:LayoutButtons(questMode)
            local alliance, horde = self.buttons[1], self.buttons[2]
            for _, region in ipairs({self.classHeader, self.professionHeader, self.spoilerFilter, self.separator, self.factionSeparator, self.completedFilter, self.ignoredFilter, alliance, horde}) do
                region:ClearAllPoints()
            end

            self.separator:SetShown(questMode)
            self.factionSeparator:Show()
            if not questMode then
                self.ignoredFilter:Hide()
                self.lockedFilter:Hide()
                self.expandAllFilter:Hide()
                self.compactTreeFilter:Hide()
                alliance:SetPoint("LEFT", self, "LEFT", 0, 0)
                horde:SetPoint("LEFT", self, "LEFT", 34, 0)
                self.factionSeparator:SetPoint("RIGHT", alliance, "LEFT", -8, 0)
                self.classHeader:SetPoint("RIGHT", self.factionSeparator, "LEFT", -8, 0)
                self.professionHeader:SetPoint("RIGHT", self.classHeader, "LEFT", -6, 0)
                self.spoilerFilter:SetPoint("RIGHT", self.classHeader, "LEFT", -6, 0)
                self.completedFilter:SetPoint("RIGHT", self.spoilerFilter, "LEFT", -6, 0)
                return
            end

            horde:SetPoint("RIGHT", self, "RIGHT", 0, 0)
            alliance:SetPoint("RIGHT", horde, "LEFT", -6, 0)
            self.factionSeparator:SetPoint("RIGHT", alliance, "LEFT", -8, 0)
            self.classHeader:SetPoint("RIGHT", self.factionSeparator, "LEFT", -8, 0)
            self.professionHeader:SetPoint("RIGHT", self.classHeader:IsShown() and self.classHeader or self.factionSeparator, "LEFT", self.classHeader:IsShown() and -6 or -8, 0)
            local leftAnchor = self.professionHeader:IsShown() and self.professionHeader or self.classHeader:IsShown() and self.classHeader or self.factionSeparator
            self.spoilerFilter:SetPoint("RIGHT", leftAnchor, "LEFT", -6, 0)
            self.separator:Hide()
            self.completedFilter:SetPoint("RIGHT", self.spoilerFilter:IsShown() and self.spoilerFilter or leftAnchor, "LEFT", -6, 0)
            self.ignoredFilter:SetPoint("RIGHT", self.completedFilter, "LEFT", -6, 0)
            self.lockedFilter:ClearAllPoints()
            self.lockedFilter:SetPoint("RIGHT", self.ignoredFilter, "LEFT", -6, 0)
            self.expandAllFilter:ClearAllPoints()
            self.expandAllFilter:SetPoint("RIGHT", self.ignoredFilter, "LEFT", -6, 0)
            self.compactTreeFilter:ClearAllPoints()
            self.compactTreeFilter:SetPoint("RIGHT", self.expandAllFilter, "LEFT", -6, 0)
        end

        function toggle:UpdateLockedFilter()
            local activeTree = compendium.detailQuestTree and compendium.detailQuestTree:IsShown() and compendium.detailQuestTree or compendium.questTree
            local viewMode = activeTree and activeTree.viewMode or AzerothCompendium:GetConfig("QUESTVIEW", "list")
            local visible = self:IsShown() and self.completedFilter:IsShown()
            self.ignoredFilter:SetShown(visible)
            self.ignoredFilter:SetChecked(AzerothCompendium:IsHideIgnoredQuests())
            self.lockedFilter:SetShown(viewMode == "flow" and visible)
            self.lockedFilter:SetChecked(type(ACOTABPC) == "table" and ACOTABPC.QUESTHIDELOCKED == true)
            self.expandAllFilter:SetShown(viewMode == "tree" and visible)
            self.expandAllFilter:SetChecked(type(ACOTABPC) == "table" and ACOTABPC.QUESTTREEEXPANDALL == true)
            self.compactTreeFilter:SetShown(viewMode == "tree" and visible)
            self.compactTreeFilter:SetChecked(AzerothCompendium:GetConfig("QUESTTREECOMPACT", false) == true)
            if (middleKind == "quests" and (listKind == "dungeon" or listKind == "raid") or listKind == "sets" and detailKind == "quests") and not compendium.overviewActive then
                compendium.detailCount:ClearAllPoints()
                compendium.detailCount:SetPoint("RIGHT", self:GetLeftmostFilter(), "LEFT", -12, 0)
            end
        end

        toggle:LayoutButtons(false)
    end

    compendium.factionToggle:Hide()
    AzerothCompendium.ProfileLap("CreateJournal.Lists")
    local loot = CreateScroller(compendium, LOOT_ROW_H + 6, CreateLootRow, 2, nil, true)
    loot.rowGap = 0
    loot:SetRowHeight(LOOT_ROW_H + 6)
    AzerothCompendium:AnchorContent(loot, bosses)
    compendium.loot = loot
    compendium.detailTabs = {}
    local spellTab = CreateTabButton(compendium, "LID_ABILITIES", TAB_ICONS["spells"], function()
        detailKind = "spells"
        SaveNavigationState()
        RefreshDetail()
    end)

    local lootTab = CreateTabButton(compendium, "LID_LOOT", TAB_ICONS["loot"], function()
        detailKind = "loot"
        SaveNavigationState()
        RefreshDetail()
    end)

    local detailQuestTab = CreateTabButton(compendium, "LID_QUESTS", TAB_ICONS["quests"], function()
        detailKind = "quests"
        SaveNavigationState()
        RefreshDetail()
    end)

    compendium.detailTabs["loot"] = lootTab
    compendium.detailTabs["spells"] = spellTab
    compendium.detailTabs["quests"] = detailQuestTab
    AzerothCompendium:AnchorContentTab(lootTab, loot)
    AzerothCompendium:AnchorContentTab(spellTab, loot, lootTab)
    AzerothCompendium:AnchorContentTab(detailQuestTab, loot, lootTab)
    AzerothCompendium.ProfileLap("CreateJournal.Detail")
    local modelTab = CreateTabButton(compendium, "LID_MODEL", TAB_ICONS["model"], function()
        detailKind = "model"
        SaveNavigationState()
        RefreshDetail()
    end)

    AzerothCompendium:AnchorContentTab(modelTab, loot, spellTab)
    compendium.detailTabs["model"] = modelTab
    local lastDetailTab = modelTab

    local detailCount = compendium:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    detailCount:SetPoint("BOTTOMRIGHT", loot, "TOPRIGHT", 0, 6)
    detailCount:SetJustifyH("RIGHT")
    compendium.detailCount = detailCount
    local detailTitle = compendium:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    AzerothCompendium:AddLayout(detailTitle, function(modern)
        detailTitle:ClearAllPoints()
        detailTitle:SetPoint("BOTTOMLEFT", lastDetailTab, "BOTTOMRIGHT", 8, modern and 0 or 8)
        detailTitle:SetPoint("RIGHT", detailCount, "LEFT", 0, 0)
    end)
    detailTitle:SetWordWrap(false)
    detailTitle:SetJustifyH("RIGHT")
    compendium.detailTitle = detailTitle
    local classFilter = CreateTemplated("CheckButton", "AzerothCompendiumClassFilter", compendium, {"UICheckButtonTemplate", "ChatConfigCheckButtonTemplate"})
    classFilter:SetSize(24, 24)
    AzerothCompendium:AddLayout(classFilter, function(modern)
        classFilter:ClearAllPoints()
        classFilter:SetPoint("RIGHT", loot, "TOPRIGHT", 2, modern and 18 or 20)
    end)
    classFilter:SetChecked(AzerothCompendium:IsClassFilterOn() == true)
    local classFilterLabel = compendium:CreateFontString(nil, "ARTWORK", AzerothCompendium:IsClassFilterOn() == true and "GameFontNormalSmall" or "GameFontDisableSmall")
    classFilterLabel:SetPoint("RIGHT", classFilter, "LEFT", 0, 0)
    classFilterLabel:SetText(AzerothCompendium:Trans("LID_CLASSFILTER"))
    classFilter:SetScript("OnClick", function(sel) AzerothCompendium:SetScopedClassFilter(sel:GetChecked() == true) end)
    compendium.classFilter = classFilter
    compendium.classFilterLabel = classFilterLabel
    local lootQualityButtons = nil
    compendium.lootQuality, lootQualityButtons = AzerothCompendium.DungeonTracker:CreateQualityFilters(compendium, {
        order = {1, 2, 3, 4},
        get = function(quality) return AzerothCompendium:IsLootQualityShown(quality, selectedBoss) end,
        set = function(quality, shown)
            AzerothCompendium:SetLootQualityShown(quality, shown, selectedBoss)
            RefreshDetail()
        end
    })
    compendium.lootQuality:SetPoint("RIGHT", classFilter, "LEFT", -8, 0)
    compendium.lootQualityButtons = lootQualityButtons
    compendium.lootQuality:SetScript("OnShow", function() AzerothCompendium.DungeonTracker:UpdateQualityButtons(lootQualityButtons) end)
    compendium.lootQuality:Hide()
    local professionFilter = CreateTemplated("CheckButton", "AzerothCompendiumProfessionFilter", compendium, {"UICheckButtonTemplate", "ChatConfigCheckButtonTemplate"})
    professionFilter:SetSize(24, 24)
    professionFilter:SetChecked(AzerothCompendium:IsOnlyMyProfessions())
    AzerothCompendium:MakeIconToggle(professionFilter, "Interface\\Icons\\INV_Scroll_03")
    professionFilter:SetScript("OnClick", function(sel)
        AzerothCompendium:SetScopedProfessionFilter(sel:GetChecked() == true)
    end)

    professionFilter:SetScript("OnEnter", function(sel)
        GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
        GameTooltip:SetText(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_ONLYMYPROFESSIONS")))
        local professions = AzerothCompendium:GetPlayerProfessions().list
        if #professions > 0 then
            GameTooltip:AddLine(AzerothCompendium:Trans("LID_ONLYMYPROFESSIONSQUESTSHINT", nil, table.concat(professions, ", ")), 1, 1, 1, true)
        else
            GameTooltip:AddLine(AzerothCompendium:Trans("LID_NOPROFESSIONS"), 1, 0.3, 0.3, true)
        end

        GameTooltip:Show()
    end)

    professionFilter:SetScript("OnLeave", function() GameTooltip:Hide() end)
    professionFilter:Hide()
    compendium.professionFilter = professionFilter
    local lowChanceFilter = CreateTemplated("CheckButton", "AzerothCompendiumLowChanceFilter", compendium, {"UICheckButtonTemplate", "ChatConfigCheckButtonTemplate"})
    lowChanceFilter:SetSize(24, 24)
    lowChanceFilter:SetChecked(AzerothCompendium:IsHideLowChance(selectedBoss))
    AzerothCompendium:MakeIconToggle(lowChanceFilter, "Interface\\Icons\\INV_Misc_Dice_01")
    lowChanceFilter:SetScript("OnClick", function(sel)
        AzerothCompendium:SetHideLowChance(sel:GetChecked() == true, selectedBoss)
        RefreshDetail()
    end)

    lowChanceFilter:SetScript("OnEnter", function(sel)
        GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
        GameTooltip:SetText(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_HIDELOWCHANCE")))
        GameTooltip:AddLine(AzerothCompendium:Trans("LID_HIDELOWCHANCEHINT", nil, AzerothCompendium.LOW_CHANCE_LIMIT .. "%"), 1, 1, 1, true)
        GameTooltip:Show()
    end)

    lowChanceFilter:SetScript("OnLeave", function() GameTooltip:Hide() end)
    lowChanceFilter:Hide()
    compendium.lowChanceFilter = lowChanceFilter
    local transmogFilter = CreateTemplated("CheckButton", "AzerothCompendiumTransmogFilter", compendium, {"UICheckButtonTemplate", "ChatConfigCheckButtonTemplate"})
    transmogFilter:SetSize(24, 24)
    transmogFilter:SetChecked(AzerothCompendium:IsHideCollectedTransmog())
    AzerothCompendium:MakeIconToggle(transmogFilter, "Interface\\Icons\\INV_Chest_Cloth_17")
    transmogFilter:SetScript("OnClick", function(sel)
        AzerothCompendium:SetHideCollectedTransmog(sel:GetChecked() == true)
        RefreshDetail()
    end)

    transmogFilter:SetScript("OnEnter", function(sel)
        GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
        GameTooltip:SetText(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_HIDECOLLECTEDTRANSMOG")))
        GameTooltip:AddLine(AzerothCompendium:Trans("LID_HIDECOLLECTEDTRANSMOGHINT"), 1, 1, 1, true)
        GameTooltip:Show()
    end)

    transmogFilter:SetScript("OnLeave", function() GameTooltip:Hide() end)
    transmogFilter:Hide()
    compendium.transmogFilter = transmogFilter
    compendium.spoilerLootFilter = CreateTemplated("CheckButton", "AzerothCompendiumSpoilerLootFilter", classFilter, {"UICheckButtonTemplate", "ChatConfigCheckButtonTemplate"})
    compendium.spoilerLootFilter:SetSize(24, 24)
    compendium.spoilerLootFilter:SetPoint("RIGHT", classFilterLabel, "LEFT", -12, 0)
    compendium.spoilerLootFilter.label = compendium.spoilerLootFilter:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    compendium.spoilerLootFilter.label:SetPoint("RIGHT", compendium.spoilerLootFilter, "LEFT", 0, 0)
    compendium.spoilerLootFilter.label:SetText(AzerothCompendium:Trans("LID_SPOILERFREE"))
    compendium.spoilerLootFilter:SetScript("OnClick", function(sel)
        ACOTABPC = ACOTABPC or {}
        ACOTABPC.SPOILERFREE = sel:GetChecked() == true
        AzerothCompendium:RefreshCompendium()
    end)
    compendium.spoilerLootFilter:SetScript("OnEnter", function(sel)
        GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
        GameTooltip:SetText(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_SPOILERFREE")))
        GameTooltip:AddLine(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_SPOILERFREEHINT")), 1, 1, 1, true)
        GameTooltip:Show()
    end)
    compendium.spoilerLootFilter:SetScript("OnLeave", function() GameTooltip:Hide() end)
    classFilter:SetScript("OnEnter", function(sel)
        GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
        GameTooltip:SetText(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:Trans("LID_CLASSFILTER")))
        GameTooltip:Show()
    end)
    classFilter:SetScript("OnLeave", function() GameTooltip:Hide() end)
    classFilter.label = classFilterLabel
    do
        local _, playerClass = UnitClass("player")
        local classCoords = CLASS_ICON_TCOORDS and playerClass and CLASS_ICON_TCOORDS[playerClass]
        AzerothCompendium:MakeIconToggle(classFilter, classCoords and "Interface\\TargetingFrame\\UI-Classes-Circles" or "Interface\\Icons\\INV_Misc_QuestionMark", classCoords)
        AzerothCompendium:MakeIconToggle(compendium.spoilerLootFilter, "Interface\\Icons\\Ability_Stealth")
        compendium.spoilerLootFilter:ClearAllPoints()
        compendium.spoilerLootFilter:SetPoint("RIGHT", classFilter, "LEFT", -6, 0)
    end

    AzerothCompendium.ProfileLap("CreateJournal.SpecialTabs")
    CreateSettingsPanel()
    compendium.specialTabs = {}
    local settingsTab = CreateTabButton(compendium, "LID_SETTINGS", {
        texture = compendium.kindTabs.settings.Icon:GetTexture()
    }, function() RefreshCurrentView() end)

    AzerothCompendium:AnchorContentTab(settingsTab, compendium.settingsPanel)
    settingsTab:Hide()
    compendium.specialTabs.settings = settingsTab
    AzerothCompendium:OnLanguage(function()
        searchLabel:SetText(AzerothCompendium:Trans("LID_SEARCH"))
        compendium.searchLabel = searchLabel
        AzerothCompendium:SetDropdownText(compendium.overviewButton, AzerothCompendium:Trans("LID_OVERVIEW"))
        compendium.hideForeverLabel:SetText(AzerothCompendium:Trans("LID_HIDENEWFOREVER"))
        compendium.hideCompletedLabel:SetText(AzerothCompendium:Trans("LID_HIDECOMPLETED"))
        compendium.hideCompletedRealsLabel:SetText(AzerothCompendium:Trans("LID_HIDECOMPLETEDREALS"))
        if compendium.spoilerFilter then compendium.spoilerFilter.label:SetText(AzerothCompendium:Trans("LID_SPOILERFREE")) end
        compendium.filterDropdown:Refresh()
        compendium.continentControl:Refresh()
        compendium.difficultyControl:Refresh()
        compendium.instanceControl:UpdateDropdownWidth()
        mapView.empty:SetText(AzerothCompendium:Trans("LID_NOMAP"))
        if compendium.wishlistTitle then compendium.wishlistTitle:SetText(AzerothCompendium:Trans("LID_WISHLIST")) end
        if compendium.wishlistEmpty then compendium.wishlistEmpty:SetText(AzerothCompendium:Trans("LID_NOENTRIES")) end
        if compendium.worldQuestItemsTitle then compendium.worldQuestItemsTitle:SetText(AzerothCompendium:Trans("LID_WORLDQUESTITEMS")) end
        if compendium.worldQuestItemsEmpty then compendium.worldQuestItemsEmpty:SetText(AzerothCompendium:Trans("LID_NOENTRIES")) end
        classFilterLabel:SetText(AzerothCompendium:Trans("LID_CLASSFILTER"))
        compendium.spoilerLootFilter.label:SetText(AzerothCompendium:Trans("LID_SPOILERFREE"))
        compendium.factionToggle.classFilter.label:SetText(AzerothCompendium:Trans("LID_ONLYOWNCLASS"))
        compendium.factionToggle.classHeader.label:SetText(AzerothCompendium:Trans("LID_ONLYOWNCLASS"))
        compendium.factionToggle.professionFilter.label:SetText(AzerothCompendium:Trans("LID_ONLYMYPROFESSIONS"))
        compendium.factionToggle.professionHeader.label:SetText(AzerothCompendium:Trans("LID_ONLYMYPROFESSIONS"))
        compendium.factionToggle.completedFilter.label:SetText(AzerothCompendium:Trans("LID_HIDECOMPLETEDQUESTS"))
        compendium.factionToggle.spoilerFilter.label:SetText(AzerothCompendium:Trans("LID_SPOILERFREE"))
    end)

    AzerothCompendium.ProfileLap("CreateJournal.Finish")
    local empty = compendium:CreateFontString(nil, "ARTWORK", "GameFontDisableLarge")
    empty:SetPoint("CENTER", loot, "CENTER", 0, 0)
    empty:SetText(AzerothCompendium:Trans("LID_NOENTRIES"))
    empty:Hide()
    compendium.empty = empty
    AzerothCompendium.Theme:RegisterRoot(compendium)
    AzerothCompendium.ProfileLap(nil)
    return compendium
end

function AzerothCompendium:SyncCompendiumClassFilter()
    if compendium == nil or compendium.classFilter == nil then return end
    local active = AzerothCompendium:IsClassFilterOn() == true
    compendium.classFilter:SetChecked(active)
    if compendium.factionToggle and compendium.factionToggle.classFilter then compendium.factionToggle.classFilter:SetChecked(active) end
    if compendium.factionToggle and compendium.factionToggle.classHeader then compendium.factionToggle.classHeader:SetChecked(active) end
    if compendium.classFilterLabel then compendium.classFilterLabel:SetFontObject(active and GameFontNormalSmall or GameFontDisableSmall) end
end

function AzerothCompendium:SyncCompendiumProfessionFilter()
    if compendium == nil then return end
    local active = AzerothCompendium:IsOnlyMyProfessions() == true
    if compendium.professionFilter then compendium.professionFilter:SetChecked(active) end
    if compendium.factionToggle and compendium.factionToggle.professionFilter then compendium.factionToggle.professionFilter:SetChecked(active) end
    if compendium.factionToggle and compendium.factionToggle.professionHeader then compendium.factionToggle.professionHeader:SetChecked(active) end
end

function AzerothCompendium:SyncCompendiumFlavor()
    AzerothCompendium:SyncSettingsFlavor()
    if compendium == nil or compendium.flavorDropdown == nil then return end
    AzerothCompendium:SetDropdownText(compendium.flavorDropdown, GetFlavorText())
    if compendium.updateFlavorSteppers then compendium.updateFlavorSteppers() end
end

function AzerothCompendium:RefreshCompendium()
    AzerothCompendium:InvalidateInstanceQuests()
    AzerothCompendium:SyncCompendiumClassFilter()
    AzerothCompendium:SyncCompendiumProfessionFilter()
    AzerothCompendium:SyncCompendiumFlavor()
    if AzerothCompendium.QuestWidget and AzerothCompendium.QuestWidget.Refresh then AzerothCompendium.QuestWidget:Refresh() end
    if compendium == nil then return end
    if compendium.kindTabs[listKind] and not AzerothCompendium:IsKindTabShown(listKind) then
        ApplyKindNavigation(AzerothCompendium:GetFirstShownKindTab())
        SaveNavigationState()
    end
    UpdateKindTabs()
    if not compendium:IsShown() then
        compendium.viewDirty = true
        return
    end
    RefreshCurrentView()
end

MapPins.textKeys = {"hint", "label", "tip", "pair"}
function MapPins.Round3(value)
    return max(0, min(1, floor(value * 1000 + 0.5) / 1000))
end

function MapPins.ClonePath(path)
    if type(path) ~= "table" or #path == 0 then return nil end
    local copy = {}
    for i = 1, #path do
        local pt = path[i]
        if type(pt) == "table" and tonumber(pt[1]) ~= nil and tonumber(pt[2]) ~= nil then
            tinsert(copy, {MapPins.Round3(tonumber(pt[1])), MapPins.Round3(tonumber(pt[2]))})
        end
    end
    if #copy == 0 then return nil end
    return copy
end

function MapPins.SamePath(a, b)
    local na = type(a) == "table" and #a or 0
    local nb = type(b) == "table" and #b or 0
    if na ~= nb then return false end
    for i = 1, na do
        if abs((a[i][1] or 0) - (b[i][1] or 0)) > 0.0005 or abs((a[i][2] or 0) - (b[i][2] or 0)) > 0.0005 then return false end
    end
    return true
end

function MapPins.FormatPatrol(path, loop, speed)
    if type(path) ~= "table" or #path < 2 then return nil end
    local pts = {}
    for i = 1, #path do
        tinsert(pts, format("{%.3f, %.3f}", path[i][1], path[i][2]))
    end
    local out = "path = {" .. table.concat(pts, ", ") .. "}"
    if loop == true then out = out .. ", loop = true" end
    if type(speed) == "number" and abs(speed - 0.015) > 0.0005 then out = out .. format(", speed = %.3f", speed) end
    return out
end

function MapPins.SupportsPatrol(entry)
    return entry ~= nil and (entry[1] == "boss" or entry[1] == "npc")
end

function MapPins.GetActivePos(entry)
    if MapPins.SupportsPatrol(entry) and MapPins.patrolPoint ~= nil and type(entry.path) == "table" and entry.path[MapPins.patrolPoint] ~= nil then
        return entry.path[MapPins.patrolPoint][1], entry.path[MapPins.patrolPoint][2]
    end
    return entry[2], entry[3]
end

function MapPins.SetActivePos(entry, x, y)
    local rx, ry = MapPins.Round3(x), MapPins.Round3(y)
    if MapPins.SupportsPatrol(entry) and MapPins.patrolPoint ~= nil and type(entry.path) == "table" and entry.path[MapPins.patrolPoint] ~= nil then
        entry.path[MapPins.patrolPoint][1] = rx
        entry.path[MapPins.patrolPoint][2] = ry
        if MapPins.patrolPoint == 1 then
            MapPins.Edit(entry, entry.art, rx, ry)
        else
            MapPins.Edit(entry, entry.art, entry[2], entry[3])
        end
        return
    end
    if MapPins.SupportsPatrol(entry) and type(entry.path) == "table" and entry.path[1] ~= nil then
        entry.path[1][1] = rx
        entry.path[1][2] = ry
    end
    MapPins.Edit(entry, entry.art, rx, ry)
end

function MapPins.AddPatrolPoint(u, v)
    local entry = MapPins.selected
    if not MapPins.SupportsPatrol(entry) then return end
    if type(entry.path) ~= "table" or #entry.path == 0 then
        entry.path = {{MapPins.Round3(entry[2]), MapPins.Round3(entry[3])}}
    end
    local last = entry.path[#entry.path]
    local nx = u ~= nil and MapPins.Round3(u) or MapPins.Round3(min(0.98, last[1] + 0.04))
    local ny = v ~= nil and MapPins.Round3(v) or MapPins.Round3(last[2])
    tinsert(entry.path, {nx, ny})
    MapPins.patrolPoint = #entry.path
    MapPins.Edit(entry, entry.art, entry[2], entry[3])
end

function MapPins.RemovePatrolPoint(index)
    local entry = MapPins.selected
    if not MapPins.SupportsPatrol(entry) or type(entry.path) ~= "table" or #entry.path == 0 then return end
    local idx = index or MapPins.patrolPoint or #entry.path
    if idx < 1 or idx > #entry.path then return end
    tremove(entry.path, idx)
    if #entry.path == 0 then
        entry.path = nil
        MapPins.patrolPoint = nil
        MapPins.Edit(entry, entry.art, entry[2], entry[3])
    else
        local nx, ny = entry[2], entry[3]
        if idx == 1 then
            nx, ny = entry.path[1][1], entry.path[1][2]
        end
        MapPins.patrolPoint = min(idx, #entry.path)
        MapPins.Edit(entry, entry.art, nx, ny)
    end
end

function MapPins.ClearPatrol()
    local entry = MapPins.selected
    if not MapPins.SupportsPatrol(entry) then return end
    entry.path = nil
    entry.loop = nil
    entry.speed = nil
    MapPins.patrolPoint = nil
    MapPins.patrolMode = false
    MapPins.patrolPreview = false
    MapPins.Edit(entry, entry.art, entry[2], entry[3])
end

function MapPins.GetCursorArtPos(art)
    if art == nil then return nil, nil end
    local left, top = art:GetLeft(), art:GetTop()
    local w, h = art:GetWidth(), art:GetHeight()
    local scale = art:GetEffectiveScale()
    if left == nil or top == nil or w == nil or w <= 0 or h == nil or h <= 0 or scale == nil or scale <= 0 then return nil, nil end
    local cx, cy = GetCursorPosition()
    local u = (cx / scale - left) / w
    local v = (top - cy / scale) / h
    if u < 0 or u > 1 or v < 0 or v > 1 then return nil, nil end
    return u, v
end

function MapPins.ClosePatrolLoop()
    local entry = MapPins.selected
    if not MapPins.SupportsPatrol(entry) or type(entry.path) ~= "table" or #entry.path < 3 then return false end
    entry.loop = true
    MapPins.patrolMode = false
    MapPins.patrolPoint = nil
    MapPins.Edit(entry, entry.art, entry[2], entry[3])
    return true
end

function MapPins.OnPatrolPointClick(index, button, entry)
    if not MapPins.debug or entry == nil then return end
    if MapPins.selected ~= entry then MapPins.selected = entry end
    if button == "RightButton" then
        MapPins.RemovePatrolPoint(index)
        return
    end
    if MapPins.patrolMode and index == 1 and type(entry.path) == "table" and #entry.path >= 3 then
        MapPins.ClosePatrolLoop()
        return
    end
    MapPins.patrolPoint = MapPins.patrolPoint == index and nil or index
    if compendium ~= nil and compendium.mapView ~= nil then
        MapPins.Update(compendium.mapView)
    else
        MapPins.DebugRefresh()
    end
    if AzerothCompendiumAPI ~= nil and AzerothCompendiumAPI.RefreshInstanceMap ~= nil then AzerothCompendiumAPI.RefreshInstanceMap() end
end

function MapPins.MakeReadOnly(box)
    box:SetScript("OnTextChanged", function(sel, userInput)
        if userInput and sel.roText ~= nil and sel:GetText() ~= sel.roText then
            sel:SetText(sel.roText)
            sel:ClearFocus()
        end
    end)
    box:SetScript("OnKeyDown", function(sel, key)
        if key == "C" and IsControlKeyDown() then
            C_Timer.After(0, function() sel:ClearFocus() end)
        end
    end)
end

function MapPins.SetReadOnlyText(box, text)
    box.roText = text
    box:SetText(text)
end

function MapPins.ApplyPanelStyle(frame)
    frame.bg = frame:CreateTexture(nil, "BACKGROUND")
    frame.bg:SetAllPoints(frame)
    frame.bg:SetColorTexture(0.06, 0.06, 0.08, 0.94)
    local edges = {
        {"TOPLEFT", "TOPRIGHT", 1, false},
        {"BOTTOMLEFT", "BOTTOMRIGHT", 1, false},
        {"TOPLEFT", "BOTTOMLEFT", 1, true},
        {"TOPRIGHT", "BOTTOMRIGHT", 1, true},
    }
    for _, edge in ipairs(edges) do
        local tex = frame:CreateTexture(nil, "BORDER")
        tex:SetPoint(edge[1], frame, edge[1], 0, 0)
        tex:SetPoint(edge[2], frame, edge[2], 0, 0)
        if edge[4] then tex:SetWidth(edge[3]) else tex:SetHeight(edge[3]) end
        tex:SetColorTexture(0.48, 0.41, 0.27, 0.9)
    end
    frame.headerBg = frame:CreateTexture(nil, "BACKGROUND", nil, 1)
    frame.headerBg:SetPoint("TOPLEFT", frame, "TOPLEFT", 1, -1)
    frame.headerBg:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -1, -1)
    frame.headerBg:SetHeight(24)
    frame.headerBg:SetColorTexture(0.11, 0.11, 0.14, 0.96)
    frame.headerLine = frame:CreateTexture(nil, "BORDER")
    frame.headerLine:SetPoint("TOPLEFT", frame, "TOPLEFT", 1, -25)
    frame.headerLine:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -1, -25)
    frame.headerLine:SetHeight(1)
    frame.headerLine:SetColorTexture(0.48, 0.41, 0.27, 0.65)
end
function MapPins.CopyTexts(source, target)
    for _, key in ipairs(MapPins.textKeys) do
        local value = source[key]
        target[key] = type(value) == "string" and value ~= "" and value or nil
    end
end

function MapPins.SameTexts(a, b)
    for _, key in ipairs(MapPins.textKeys) do
        if (a[key] or "") ~= (b[key] or "") then return false end
    end
    return true
end

function MapPins.Remove(list, value)
    for index, other in ipairs(list or {}) do
        if other == value then
            tremove(list, index)
            return
        end
    end
end

function MapPins.Place(entry, art, x, y)
    local data = AzerothCompendium.INSTANCEMAPPINS
    if art ~= entry.art then
        MapPins.Remove(data[entry.art], entry)
        data[art] = data[art] or {}
        tinsert(data[art], entry)
        entry.art = art
    end

    entry[2] = x
    entry[3] = y
end

function MapPins.AddUnplaced()
    local data = AzerothCompendium.INSTANCEMAPPINS
    local placed = {}
    for _, entry in ipairs(MapPins.entries) do
        if entry[1] == "boss" then placed[entry[4]] = true end
    end

    for _, inst in ipairs(AzerothCompendium.INSTANCES or {}) do
        local maps = AzerothCompendium.INSTANCEMAPS and AzerothCompendium.INSTANCEMAPS[inst.id]
        if maps ~= nil and maps[1] ~= nil then
            local count = 2
            local function Add(art, kind, arg, slot)
                local entry = {kind, 0.05 + (slot % 8) * 0.075, 0.08 + floor(slot / 8) * 0.11, arg}
                entry.art = art
                entry.orig = {art, entry[2], entry[3], arg, false}
                entry.unplaced = true
                data[art] = data[art] or {}
                tinsert(data[art], entry)
                tinsert(MapPins.entries, entry)
            end

            local hasEntrance = false
            for index, info in ipairs(maps) do
                local hasLevel = false
                for _, entry in ipairs(data[info.id] or {}) do
                    if entry[1] == "entrance" then hasEntrance = true end
                    if entry[1] == "level" then hasLevel = true end
                end

                local target = maps[index + 1] or maps[index - 1]
                if not hasLevel and target ~= nil then Add(info.id, "level", target.id, 1) end
            end

            if not hasEntrance then Add(maps[1].id, "entrance", nil, 0) end
            for _, boss in ipairs(inst.bosses or {}) do
                local found = boss.npcs == nil or boss.npcs[1] == nil
                for _, id in ipairs(boss.npcs or {}) do
                    if placed[id] then found = true end
                end

                if not found then
                    placed[boss.npcs[1]] = true
                    Add(maps[1].id, "boss", boss.npcs[1], count)
                    count = count + 1
                end
            end
        end
    end
end

function MapPins.IsHidden(entry)
    if MapPins.debug then return false end
    return entry.deleted == true or (entry.unplaced == true or entry.parked == true) and not MapPins.IsChanged(entry)
end

function MapPins.GetRouteIssue(instID)
    if instID == nil then return nil end
    local routeApi = AzerothCompendium.InstanceRoute
    local routes = routeApi ~= nil and routeApi:GetRoutes(instID) or (AzerothCompendium.INSTANCEROUTES and AzerothCompendium.INSTANCEROUTES[instID]) or nil
    if type(routes) ~= "table" or #routes == 0 then return "no route" end
    local emptyCount = 0
    for _, route in ipairs(routes) do
        if type(route) ~= "table" or type(route.points) ~= "table" or #route.points == 0 then
            emptyCount = emptyCount + 1
        end
    end
    if emptyCount > 0 then
        return emptyCount == 1 and "empty route" or format("%d empty routes", emptyCount)
    end
    return nil
end

function MapPins.GetOpen()
    local counts = {}
    for _, entry in ipairs(MapPins.entries) do
        if (entry.unplaced or entry.parked) and not MapPins.IsChanged(entry) then counts[entry.art] = (counts[entry.art] or 0) + 1 end
    end

    local lines = {}
    local seen = {}
    local seenRoute = {}
    for _, inst in ipairs(AzerothCompendium.INSTANCES or {}) do
        local maps = IsInstanceVisible(inst) and AzerothCompendium.INSTANCEMAPS and AzerothCompendium.INSTANCEMAPS[inst.id] or nil
        if maps ~= nil and maps[1] ~= nil then
            local instName = AzerothCompendium:GetInstanceName(inst)
            local routeIssue = MapPins.GetRouteIssue(inst.id)
            local routeReported = false
            for _, info in ipairs(maps) do
                if counts[info.id] and not seen[info.id] then
                    local name = info.name and (instName .. " - " .. info.name) or instName
                    seen[info.id] = true
                    local combine = #maps == 1 and routeIssue ~= nil and not seenRoute[inst.id]
                    if combine then
                        seenRoute[inst.id] = true
                        routeReported = true
                    end
                    tinsert(lines, combine and format("%s (%d): %d, %s", name, info.id, counts[info.id], routeIssue) or format("%s (%d): %d", name, info.id, counts[info.id]))
                end
            end

            if routeIssue ~= nil and not routeReported and not seenRoute[inst.id] then
                seenRoute[inst.id] = true
                tinsert(lines, format("%s (%d): %s", instName, inst.id, routeIssue))
            end
        end
    end
    return counts, lines
end

function MapPins.IsParked(x, y)
    local column = (x - 0.05) / 0.075
    local row = (y - 0.08) / 0.11
    return column > -0.01 and column < 7.01 and row > -0.01 and abs(column - floor(column + 0.5)) < 0.01 and abs(row - floor(row + 0.5)) < 0.01
end

function MapPins.Insert(save)
    local data = AzerothCompendium.INSTANCEMAPPINS
    local entry = {save.kind, save.x, save.y, save.arg, save.up == true or nil}
    entry.art = save.art
    entry.orig = {save.art, save.x, save.y, save.arg, save.up == true}
    entry.added = true
    entry.save = save
    entry.path = MapPins.ClonePath(save.path)
    entry.loop = save.loop == true or nil
    entry.speed = tonumber(save.speed)
    entry.quest = MapPins.CloneQuest(save.quest)
    entry.origPath = MapPins.ClonePath(save.path)
    entry.origLoop = save.loop == true
    entry.origSpeed = tonumber(save.speed)
    entry.origQuest = MapPins.CloneQuest(save.quest)
    MapPins.CopyTexts(save, entry)
    entry.origText = {}
    MapPins.CopyTexts(save, entry.origText)
    data[save.art] = data[save.art] or {}
    tinsert(data[save.art], entry)
    tinsert(MapPins.entries, entry)
    return entry
end

function MapPins.Init()
    if MapPins.ready then return end
    MapPins.ready = true
    MapPins.entries = {}
    local data = AzerothCompendium.INSTANCEMAPPINS
    if data == nil then return end
    ACOTAB = ACOTAB or {}
    if type(ACOTAB["MAPPINEDITS"]) ~= "table" then ACOTAB["MAPPINEDITS"] = {} end
    if type(ACOTAB["MAPPINADDS"]) ~= "table" then ACOTAB["MAPPINADDS"] = {} end
    for art, entries in pairs(data) do
        for _, entry in ipairs(entries) do
            entry.art = art
            entry.orig = {art, entry[2], entry[3], entry[4], entry[5] == true}
            entry.origPath = MapPins.ClonePath(entry.path)
            entry.origLoop = entry.loop == true
            entry.origSpeed = tonumber(entry.speed)
            entry.origQuest = MapPins.CloneQuest(entry.quest)
            entry.origText = {}
            MapPins.CopyTexts(entry, entry.origText)
            entry.parked = MapPins.IsParked(entry[2], entry[3])
            tinsert(MapPins.entries, entry)
        end
    end

    local fileEntries = {}
    for _, entry in ipairs(MapPins.entries) do
        tinsert(fileEntries, entry)
    end

    local function InFile(kind, art, x, y, arg, up, texts, path, loop, speed, quest)
        for _, entry in ipairs(fileEntries) do
            local orig = entry.orig
            if entry[1] == kind and orig[1] == art and orig[4] == arg and orig[5] == (up == true) and abs(orig[2] - x) <= 0.0005 and abs(orig[3] - y) <= 0.0005 and MapPins.SameTexts(entry.origText, texts or entry.origText) and MapPins.SamePath(entry.origPath, path) and (entry.origLoop == true) == (loop == true) and entry.origSpeed == speed and MapPins.SameQuest(entry.origQuest, quest) then return true end
        end

        return false
    end

    MapPins.AddUnplaced()
    local used = {}
    for _, entry in ipairs(MapPins.entries) do
        local key = entry[1] .. ":" .. tostring(entry[4] or "") .. ":" .. entry.orig[1]
        used[key] = (used[key] or 0) + 1
        entry.key = used[key] > 1 and key .. "#" .. used[key] or key
        local edit = ACOTAB["MAPPINEDITS"][entry.key]
        if type(edit) == "table" then
            local stale = edit.ox == nil and edit.del == true or edit.ox ~= nil and (abs(edit.ox - entry.orig[2]) > 0.0005 or abs((edit.oy or 0) - entry.orig[3]) > 0.0005)
            local editPath = edit.path == false and nil or (type(edit.path) == "table" and edit.path or entry.origPath)
            local editLoop = edit.path == false and false or (edit.path ~= nil and edit.loop == true or entry.origLoop)
            local editSpeed = edit.path == false and nil or (edit.path ~= nil and tonumber(edit.speed) or entry.origSpeed)
            local editQuest = edit.quest == false and nil or (edit.quest ~= nil and MapPins.CloneQuest(edit.quest) or entry.origQuest)
            local applied = not edit.del and tonumber(edit[1]) and InFile(entry[1], edit[1], edit[2], edit[3], edit.arg == nil and entry[4] or edit.arg, edit.up, edit.text or entry.origText, editPath, editLoop, editSpeed, editQuest)
            if stale or applied then
                ACOTAB["MAPPINEDITS"][entry.key] = nil
                edit = nil
            end
        end

        if type(edit) == "table" and tonumber(edit[1]) and tonumber(edit[2]) and tonumber(edit[3]) then
            if edit.arg ~= nil then entry[4] = edit.arg end
            if edit.up ~= nil then entry[5] = edit.up == true or nil end
            if type(edit.text) == "table" then MapPins.CopyTexts(edit.text, entry) end
            if edit.quest == false then
                entry.quest = nil
            elseif edit.quest ~= nil then
                entry.quest = MapPins.CloneQuest(edit.quest)
            end
            if edit.path == false then
                entry.path = nil
                entry.loop = nil
                entry.speed = nil
            elseif type(edit.path) == "table" then
                entry.path = MapPins.ClonePath(edit.path)
                entry.loop = edit.loop == true or nil
                entry.speed = tonumber(edit.speed)
            end
            entry.deleted = edit.del == true or nil
        end
    end

    local keys = {}
    for _, entry in ipairs(MapPins.entries) do
        keys[entry.key] = true
    end

    for key in pairs(ACOTAB["MAPPINEDITS"]) do
        if not keys[key] then ACOTAB["MAPPINEDITS"][key] = nil end
    end

    for _, entry in ipairs(MapPins.entries) do
        local edit = ACOTAB["MAPPINEDITS"][entry.key]
        if type(edit) == "table" and tonumber(edit[1]) and tonumber(edit[2]) and tonumber(edit[3]) then MapPins.Place(entry, edit[1], edit[2], edit[3]) end
    end

    for index = #ACOTAB["MAPPINADDS"], 1, -1 do
        local save = ACOTAB["MAPPINADDS"][index]
        if type(save) ~= "table" or type(save.kind) ~= "string" or not tonumber(save.art) or not tonumber(save.x) or not tonumber(save.y) or InFile(save.kind, save.art, save.x, save.y, save.arg, save.up, save, save.path, save.loop, tonumber(save.speed), MapPins.CloneQuest(save.quest)) then tremove(ACOTAB["MAPPINADDS"], index) end
    end

    for _, save in ipairs(ACOTAB["MAPPINADDS"]) do
        MapPins.Insert(save)
    end
end

function MapPins.IsChanged(entry)
    if entry.added or entry.deleted then return true end
    if entry[4] ~= entry.orig[4] or (entry[5] == true) ~= entry.orig[5] then return true end
    if not MapPins.SameTexts(entry, entry.origText or {}) then return true end
    if not MapPins.SameQuest(entry.quest, entry.origQuest) then return true end
    if not MapPins.SamePath(entry.path, entry.origPath) or (entry.loop == true) ~= (entry.origLoop == true) or tonumber(entry.speed) ~= entry.origSpeed then return true end
    return entry.art ~= entry.orig[1] or abs(entry[2] - entry.orig[2]) > 0.0005 or abs(entry[3] - entry.orig[3]) > 0.0005
end

function MapPins.Edit(entry, art, x, y)
    x = max(0, min(1, floor(x * 1000 + 0.5) / 1000))
    y = max(0, min(1, floor(y * 1000 + 0.5) / 1000))
    local oldArt, oldX, oldY = entry.art, entry[2], entry[3]
    MapPins.Place(entry, art, x, y)
    if AzerothCompendium.InstanceRouteDebug ~= nil and AzerothCompendium.InstanceRouteDebug.SyncPinMove ~= nil then
        AzerothCompendium.InstanceRouteDebug:SyncPinMove(entry[1], entry[4], oldArt, oldX, oldY, art, x, y, MapPins.GetRouteHost())
    end
    if entry[1] == "level" and AzerothCompendium.InvalidateInstanceLevelPairs ~= nil then AzerothCompendium:InvalidateInstanceLevelPairs() end
    if AzerothCompendium.InvalidateInstancePatrol ~= nil and entry.path ~= nil then AzerothCompendium:InvalidateInstancePatrol(entry.path) end
    if entry.added then
        entry.save.art = art
        entry.save.x = x
        entry.save.y = y
        entry.save.arg = entry[4]
        entry.save.up = entry[5] == true
        entry.save.path = MapPins.ClonePath(entry.path)
        entry.save.loop = entry.loop == true or nil
        entry.save.speed = tonumber(entry.speed)
        entry.save.quest = MapPins.CloneQuest(entry.quest)
        MapPins.CopyTexts(entry, entry.save)
    elseif MapPins.IsChanged(entry) then
        local text = {}
        MapPins.CopyTexts(entry, text)
        local pathChanged = not MapPins.SamePath(entry.path, entry.origPath) or (entry.loop == true) ~= (entry.origLoop == true) or tonumber(entry.speed) ~= entry.origSpeed
        local savedPath = nil
        if pathChanged then
            savedPath = (type(entry.path) == "table" and #entry.path > 0) and MapPins.ClonePath(entry.path) or false
        end
        local savedQuest = nil
        if not MapPins.SameQuest(entry.quest, entry.origQuest) then
            savedQuest = MapPins.CloneQuest(entry.quest) or false
        end
        ACOTAB["MAPPINEDITS"][entry.key] = {
            art,
            x,
            y,
            arg = entry[4],
            up = entry[5] == true,
            del = entry.deleted == true,
            text = text,
            quest = savedQuest,
            path = savedPath,
            loop = savedPath and (entry.loop == true) or nil,
            speed = savedPath and tonumber(entry.speed) or nil,
            ox = entry.orig[2],
            oy = entry.orig[3],
        }
    else
        ACOTAB["MAPPINEDITS"][entry.key] = nil
    end

    if compendium ~= nil and compendium.mapView ~= nil then
        MapPins.Update(compendium.mapView)
    else
        MapPins.DebugRefresh()
    end
    if AzerothCompendiumAPI ~= nil and AzerothCompendiumAPI.RefreshInstanceMap ~= nil then AzerothCompendiumAPI.RefreshInstanceMap() end
end

function MapPins.Reset(entry)
    entry[4] = entry.orig[4]
    entry[5] = entry.orig[5] or nil
    entry.path = MapPins.ClonePath(entry.origPath)
    entry.loop = entry.origLoop == true or nil
    entry.speed = entry.origSpeed
    entry.quest = MapPins.CloneQuest(entry.origQuest)
    MapPins.patrolPoint = nil
    MapPins.patrolMode = false
    MapPins.CopyTexts(entry.origText or {}, entry)
    entry.deleted = nil
    MapPins.Edit(entry, entry.orig[1], entry.orig[2], entry.orig[3])
end

function MapPins.SetArg(entry, value)
    local target = MapPins.GetDebugTarget()
    local targetInst = target and target.inst or selectedInstance
    local targetMaps = target and target.levels or GetInstanceMaps()
    local valid = entry[1] == "boss" and MapPins.FindBoss(value, targetInst) ~= nil or entry[1] == "level" and MapPins.FindLevel(targetMaps, value) ~= nil
    if entry[1] == "marker" or entry[1] == "objective" then valid = value ~= nil and value ~= "" end
    if entry[1] == "queststart" or entry[1] == "questend" or entry[1] == "npc" then valid = type(value) == "number" and value > 0 end
    if entry[1] == "item" then
        value = MapPins.ParseItemArg(value)
        valid = value ~= nil
    end

    if not valid then
        if entry[1] ~= "entrance" then AzerothCompendium:INFO(format("%s is not a valid %s for this map", tostring(value), (entry[1] == "boss" or entry[1] == "npc") and "NPC ID" or entry[1] == "item" and "item ID" or (entry[1] == "marker" or entry[1] == "objective") and "icon" or (entry[1] == "queststart" or entry[1] == "questend") and "quest ID" or "map ID")) end
        MapPins.DebugRefresh()
        return
    end

    entry[4] = value
    MapPins.Edit(entry, entry.art, entry[2], entry[3])
end

function MapPins.GetDebugTarget()
    local wmTarget = AzerothCompendiumAPI ~= nil and AzerothCompendiumAPI.GetWorldMapDebugTarget ~= nil and AzerothCompendiumAPI.GetWorldMapDebugTarget() or nil
    local compOnTop = compendium ~= nil and compendium:IsShown() and compendium.mapView ~= nil and compendium.mapView:IsShown() and compendium.mapView.info ~= nil and (WorldMapFrame == nil or not WorldMapFrame:IsShown() or compendium:GetFrameStrata() == "HIGH")
    if compOnTop then
        return {
            kind = "compendium",
            art = compendium.mapView.info.id,
            frame = compendium.mapView.art,
            inst = selectedInstance,
            levels = GetInstanceMaps(),
            name = compendium.mapView.info.name,
        }
    end
    if wmTarget ~= nil then return wmTarget end
    if compendium ~= nil and compendium:IsShown() and compendium.mapView ~= nil and compendium.mapView:IsShown() and compendium.mapView.info ~= nil then
        return {
            kind = "compendium",
            art = compendium.mapView.info.id,
            frame = compendium.mapView.art,
            inst = selectedInstance,
            levels = GetInstanceMaps(),
            name = compendium.mapView.info.name,
        }
    end
    return nil
end

function MapPins.HidePickers()
    if MapPins.iconPicker ~= nil then MapPins.iconPicker:Hide() end
    if MapPins.questPicker ~= nil then MapPins.questPicker:Hide() end
    if MapPins.itemPicker ~= nil then MapPins.itemPicker:Hide() end
    if MapPins.npcPicker ~= nil then MapPins.npcPicker:Hide() end
end

function MapPins.ShowIconPicker(owner, entry)
    if entry == nil then return end
    if MapPins.questPicker ~= nil then MapPins.questPicker:Hide() end
    if MapPins.itemPicker ~= nil then MapPins.itemPicker:Hide() end
    if MapPins.npcPicker ~= nil then MapPins.npcPicker:Hide() end
    if MapPins.iconPicker == nil then
        local picker = CreateFrame("Frame", "AzerothCompendiumIconPicker", UIParent)
        local cols = 6
        local btnSize = 28
        local gap = 4
        local rows = ceil(#MapPins.markerIcons / cols)
        picker:SetSize(cols * btnSize + (cols - 1) * gap + 18, rows * btnSize + (rows - 1) * gap + 36)
        picker:SetFrameStrata("FULLSCREEN_DIALOG")
        picker:SetClampedToScreen(true)
        picker:EnableMouse(true)
        MapPins.ApplyPanelStyle(picker)
        picker.title = picker:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        picker.title:SetPoint("TOPLEFT", picker, "TOPLEFT", 10, -7)
        picker.title:SetTextColor(1, 0.86, 0.4)
        picker.title:SetText("Select Icon")
        picker.close = MapPins.CreateButton(picker, "x", 20, function() picker:Hide() end)
        picker.close:SetSize(20, 18)
        picker.close:SetPoint("TOPRIGHT", picker, "TOPRIGHT", -4, -3)
        picker.buttons = {}
        for index, def in ipairs(MapPins.markerIcons) do
            local col = (index - 1) % cols
            local row = floor((index - 1) / cols)
            local btn = CreateFrame("Button", nil, picker)
            btn:SetSize(btnSize, btnSize)
            btn:SetPoint("TOPLEFT", picker, "TOPLEFT", 9 + col * (btnSize + gap), -30 - row * (btnSize + gap))
            btn.bg = btn:CreateTexture(nil, "BACKGROUND")
            btn.bg:SetAllPoints(btn)
            btn.bg:SetColorTexture(0.14, 0.14, 0.18, 0.9)
            btn.border = btn:CreateTexture(nil, "BORDER")
            btn.border:SetPoint("TOPLEFT", btn, "TOPLEFT", -1, 1)
            btn.border:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", 1, -1)
            btn.border:SetColorTexture(1, 0.82, 0.2, 1)
            btn.border:Hide()
            btn.icon = btn:CreateTexture(nil, "ARTWORK")
            btn.icon:SetPoint("TOPLEFT", btn, "TOPLEFT", 2, -2)
            btn.icon:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", -2, 2)
            MapPins.SetIcon(btn.icon, def[2])
            if MapPins.IsSquareIcon(def[2]) then pcall(btn.icon.SetTexCoord, btn.icon, 0.07, 0.93, 0.07, 0.93) end
            btn.hl = btn:CreateTexture(nil, "HIGHLIGHT")
            btn.hl:SetAllPoints(btn)
            btn.hl:SetColorTexture(1, 1, 1, 0.22)
            btn.def = def
            btn:SetScript("OnEnter", function(sel)
                GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
                GameTooltip:SetText(sel.def[1])
                GameTooltip:AddLine(tostring(sel.def[2]), 0.7, 0.7, 0.7, true)
                GameTooltip:Show()
            end)
            btn:SetScript("OnLeave", function() AzerothCompendium:HideGameTooltip() end)
            btn:SetScript("OnClick", function(sel)
                if picker.entry ~= nil then MapPins.SetArg(picker.entry, sel.def[2]) end
                picker:Hide()
            end)
            tinsert(picker.buttons, btn)
        end
        picker:Hide()
        MapPins.iconPicker = picker
    end

    local picker = MapPins.iconPicker
    if picker:IsShown() and picker.entry == entry then
        picker:Hide()
        return
    end
    picker.entry = entry
    for _, btn in ipairs(picker.buttons) do
        btn.border:SetShown(btn.def[2] == entry[4])
    end
    picker:ClearAllPoints()
    if owner ~= nil then
        picker:SetPoint("BOTTOMLEFT", owner, "TOPRIGHT", 6, 0)
    else
        picker:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    end
    picker:Show()
    picker:Raise()
end

function MapPins.GetQuestLevelBucket(level)
    local lvl = tonumber(level) or 0
    if lvl <= 0 then return "lvl:0", "Other / Unknown Level", 9999 end
    local low = floor((lvl - 1) / 5) * 5 + 1
    return "lvl:" .. low, format("Level %d-%d", low, low + 4), low
end

function MapPins.BuildQuestPickerRows(options, query, expanded)
    local rows = {}
    local cleanQuery = Lower(strtrim(query or ""))
    if cleanQuery ~= "" then
        local tokens = {}
        for token in string.gmatch(cleanQuery, "%S+") do
            tinsert(tokens, token)
        end
        local exactID = tonumber(cleanQuery)
        local hasExactID = false
        local matchCount = 0
        for _, opt in ipairs(options or {}) do
            local matched = true
            local lvlText = (opt.level or 0) > 0 and tostring(opt.level) or ""
            for _, token in ipairs(tokens) do
                local ok = string.find(opt.lower or "", token, 1, true) ~= nil or string.find(opt.idText or "", token, 1, true) ~= nil or (opt.inLog and string.find("[log]", token, 1, true) ~= nil) or (lvlText ~= "" and string.find(lvlText, token, 1, true) ~= nil)
                if not ok then
                    matched = false
                    break
                end
            end
            if matched then
                matchCount = matchCount + 1
                if exactID ~= nil and opt[2] == exactID then hasExactID = true end
                tinsert(rows, {isQuest = true, opt = opt})
            end
        end
        if exactID ~= nil and exactID > 0 and exactID == floor(exactID) and not hasExactID then
            local customName = AzerothCompendium:GetQuestNameByID(exactID)
            local customLevel = AzerothCompendium:GetQuestRecommendedLevel(exactID) or 0
            local customRow = {
                isQuest = true,
                isCustomID = true,
                opt = {
                    format("Use Quest ID %d", exactID),
                    exactID,
                    name = customName ~= nil and customName ~= "" and tostring(customName) or format("Quest %d", exactID),
                    level = customLevel,
                    inLog = false,
                },
            }
            if #rows == 0 then
                tinsert(rows, 1, customRow)
            else
                tinsert(rows, customRow)
            end
        end
        return rows, matchCount, {}
    end

    local logGroup = {}
    local buckets = {}
    local bucketList = {}
    for _, opt in ipairs(options or {}) do
        if opt.inLog then
            tinsert(logGroup, opt)
        else
            local key, title, sortKey = MapPins.GetQuestLevelBucket(opt.level)
            local bucket = buckets[key]
            if bucket == nil then
                bucket = {key = key, title = title, sortKey = sortKey, items = {}}
                buckets[key] = bucket
                tinsert(bucketList, bucket)
            end
            tinsert(bucket.items, opt)
        end
    end

    table.sort(bucketList, function(a, b) return a.sortKey < b.sortKey end)
    local groupKeys = {}
    if #logGroup > 0 then
        tinsert(groupKeys, "log")
        local open = expanded["log"] == true
        tinsert(rows, {isHeader = true, groupKey = "log", title = "Quest Log", count = #logGroup, open = open})
        if open then
            for _, opt in ipairs(logGroup) do
                tinsert(rows, {isQuest = true, opt = opt})
            end
        end
    end

    for _, bucket in ipairs(bucketList) do
        tinsert(groupKeys, bucket.key)
        local open = expanded[bucket.key] == true
        tinsert(rows, {isHeader = true, groupKey = bucket.key, title = bucket.title, count = #bucket.items, open = open})
        if open then
            for _, opt in ipairs(bucket.items) do
                tinsert(rows, {isQuest = true, opt = opt})
            end
        end
    end

    return rows, #(options or {}), groupKeys
end

function MapPins.RefreshQuestPicker(scrollToCurrent)
    local picker = MapPins.questPicker
    if picker == nil then return end
    local query = picker.search ~= nil and (picker.search:GetText() or "") or ""
    local cleanQuery = Lower(strtrim(query))
    local total = #(picker.options or {})
    local rows, matchCount, groupKeys = MapPins.BuildQuestPickerRows(picker.options, query, picker.expanded or {})
    picker.filteredRows = rows
    picker.groupKeys = groupKeys

    if picker.placeholder ~= nil then picker.placeholder:SetShown(query == "") end
    if picker.clearBtn ~= nil then picker.clearBtn:SetShown(query ~= "") end
    if cleanQuery ~= "" then
        picker.title:SetText(format("Select Quest (%d / %d)", matchCount, total))
    else
        picker.title:SetText(format("Select Quest (%d)", total))
    end

    if picker.toggleAll ~= nil then
        local showToggle = cleanQuery == "" and #groupKeys > 0
        picker.toggleAll:SetShown(showToggle)
        if showToggle then
            local allOpen = true
            for _, key in ipairs(groupKeys) do
                if not picker.expanded[key] then
                    allOpen = false
                    break
                end
            end
            picker.allOpen = allOpen
            picker.toggleAll:SetText(allOpen and "Collapse" or "Expand")
        end
    end

    local rowH = 22
    local rowW = picker.child:GetWidth()
    if rowW == nil or rowW < 100 then rowW = 316 end
    local currentRowIndex = nil
    for index, data in ipairs(rows) do
        local btn = picker.rows[index]
        if btn == nil then
            btn = CreateFrame("Button", nil, picker.child)
            btn:SetSize(rowW, rowH)
            btn.bg = btn:CreateTexture(nil, "BACKGROUND")
            btn.bg:SetAllPoints(btn)
            btn.accent = btn:CreateTexture(nil, "BORDER")
            btn.accent:SetPoint("TOPLEFT", btn, "TOPLEFT", 0, 0)
            btn.accent:SetPoint("BOTTOMLEFT", btn, "BOTTOMLEFT", 0, 0)
            btn.accent:SetWidth(2)
            btn.accent:SetColorTexture(1, 0.82, 0.2, 1)
            btn.accent:Hide()
            btn.hl = btn:CreateTexture(nil, "HIGHLIGHT")
            btn.hl:SetAllPoints(btn)
            btn.hl:SetColorTexture(1, 1, 1, 0.14)
            btn.leftText = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            btn.leftText:SetPoint("LEFT", btn, "LEFT", 6, 0)
            btn.leftText:SetJustifyH("LEFT")
            btn.leftText:SetWordWrap(false)
            btn.rightText = btn:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
            btn.rightText:SetPoint("RIGHT", btn, "RIGHT", -6, 0)
            btn.rightText:SetJustifyH("RIGHT")
            btn.rightText:SetWordWrap(false)
            btn.leftText:SetPoint("RIGHT", btn.rightText, "LEFT", -6, 0)
            btn:SetScript("OnEnter", function(sel)
                local d = sel.rowData
                if d == nil or not d.isQuest or d.opt == nil then return end
                GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
                GameTooltip:SetText(d.opt.name or tostring(d.opt[2]))
                GameTooltip:AddLine(format("Quest ID: %d", d.opt[2]), 0.8, 0.8, 0.8)
                if (d.opt.level or 0) > 0 then GameTooltip:AddLine(format("Level: %d", d.opt.level), 1, 0.86, 0.4) end
                if d.opt.inLog then GameTooltip:AddLine("Active in Quest Log", 0.4, 0.88, 1) end
                if d.isCustomID then GameTooltip:AddLine("Direct Quest ID entry", 0.4, 1, 0.5) end
                GameTooltip:Show()
            end)
            btn:SetScript("OnLeave", function() AzerothCompendium:HideGameTooltip() end)
            btn:SetScript("OnClick", function(sel)
                local d = sel.rowData
                if d == nil then return end
                if d.isHeader then
                    picker.expanded[d.groupKey] = not picker.expanded[d.groupKey]
                    MapPins.RefreshQuestPicker(false)
                elseif d.isQuest and d.opt ~= nil then
                    local cb = picker.onSelect
                    local qid = d.opt[2]
                    picker:Hide()
                    if cb ~= nil then cb(qid) end
                end
            end)
            picker.rows[index] = btn
        end
        btn.rowData = data
        btn:SetWidth(rowW)
        btn:ClearAllPoints()
        btn:SetPoint("TOPLEFT", picker.child, "TOPLEFT", 0, -((index - 1) * rowH))
        if data.isHeader then
            btn.bg:SetColorTexture(0.18, 0.15, 0.10, 0.95)
            btn.accent:Hide()
            btn.leftText:SetTextColor(1, 0.86, 0.4)
            btn.leftText:SetText(format("%s %s", data.open and "[-]" or "[+]", data.title))
            btn.rightText:SetTextColor(0.85, 0.78, 0.55)
            btn.rightText:SetText(format("(%d)", data.count))
        else
            local opt = data.opt
            local selected = picker.current ~= nil and opt[2] == picker.current
            if selected then currentRowIndex = index end
            if selected then
                btn.bg:SetColorTexture(0.24, 0.20, 0.08, 0.92)
            elseif index % 2 == 0 then
                btn.bg:SetColorTexture(0.10, 0.10, 0.13, 0.7)
            else
                btn.bg:SetColorTexture(0.08, 0.08, 0.10, 0.7)
            end
            btn.accent:SetShown(selected)
            local lvlPrefix = (opt.level or 0) > 0 and format("|cffc8b06a[%d]|r ", opt.level) or "|cff777777[--]|r "
            local logPrefix = (cleanQuery ~= "" and opt.inLog) and "|cff66e0ff[Log]|r " or ""
            if data.isCustomID then
                btn.leftText:SetTextColor(0.45, 1, 0.55)
                btn.leftText:SetText(format("Use ID %d: %s", opt[2], opt.name or ""))
            elseif selected then
                btn.leftText:SetTextColor(1, 0.9, 0.35)
                btn.leftText:SetText(logPrefix .. lvlPrefix .. (opt.name or tostring(opt[2])))
            else
                btn.leftText:SetTextColor(0.95, 0.95, 0.95)
                btn.leftText:SetText(logPrefix .. lvlPrefix .. (opt.name or tostring(opt[2])))
            end
            btn.rightText:SetTextColor(0.65, 0.65, 0.7)
            btn.rightText:SetText(tostring(opt[2]))
        end
        btn:Show()
    end

    for index = #rows + 1, #picker.rows do
        picker.rows[index]:Hide()
    end

    if picker.emptyText ~= nil then picker.emptyText:SetShown(#rows == 0) end
    local contentH = max(10, #rows * rowH)
    picker.child:SetHeight(contentH)
    if picker.scroll.UpdateScrollChildRect ~= nil then picker.scroll:UpdateScrollChildRect() end
    local viewH = picker.scroll:GetHeight() or 310
    local maxScroll = max(0, contentH - viewH)
    if scrollToCurrent and currentRowIndex ~= nil then
        local targetScroll = max(0, min(maxScroll, (currentRowIndex - 3) * rowH))
        picker.scroll:SetVerticalScroll(targetScroll)
    else
        local curScroll = picker.scroll:GetVerticalScroll() or 0
        if curScroll > maxScroll then picker.scroll:SetVerticalScroll(maxScroll) end
    end
end

function MapPins.ShowQuestPicker(owner, entry, current, onSelect)
    if entry == nil then return end
    if MapPins.iconPicker ~= nil then MapPins.iconPicker:Hide() end
    if MapPins.itemPicker ~= nil then MapPins.itemPicker:Hide() end
    if MapPins.npcPicker ~= nil then MapPins.npcPicker:Hide() end
    if MapPins.questPicker == nil then
        local picker = CreateFrame("Frame", "AzerothCompendiumQuestPicker", UIParent)
        picker:SetSize(360, 380)
        picker:SetFrameStrata("FULLSCREEN_DIALOG")
        picker:SetClampedToScreen(true)
        picker:EnableMouse(true)
        picker:SetMovable(true)
        picker:RegisterForDrag("LeftButton")
        picker:SetScript("OnDragStart", picker.StartMoving)
        picker:SetScript("OnDragStop", picker.StopMovingOrSizing)
        MapPins.ApplyPanelStyle(picker)

        picker.title = picker:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        picker.title:SetPoint("TOPLEFT", picker, "TOPLEFT", 10, -7)
        picker.title:SetTextColor(1, 0.86, 0.4)
        picker.title:SetText("Select Quest")

        picker.close = MapPins.CreateButton(picker, "x", 20, function() picker:Hide() end)
        picker.close:SetSize(20, 18)
        picker.close:SetPoint("TOPRIGHT", picker, "TOPRIGHT", -4, -3)

        picker.toggleAll = MapPins.CreateButton(picker, "Expand", 64, function()
            local expand = not picker.allOpen
            for _, key in ipairs(picker.groupKeys or {}) do
                picker.expanded[key] = expand
            end
            MapPins.RefreshQuestPicker(false)
        end)
        picker.toggleAll:SetSize(64, 18)
        picker.toggleAll:SetPoint("RIGHT", picker.close, "LEFT", -4, 0)

        picker.search = CreateTemplated("EditBox", nil, picker, {"InputBoxTemplate"})
        picker.search:SetSize(310, 20)
        picker.search:SetPoint("TOPLEFT", picker, "TOPLEFT", 14, -32)
        picker.search:SetAutoFocus(false)
        if picker.search:GetFontObject() == nil then picker.search:SetFontObject(ChatFontNormal) end

        picker.placeholder = picker.search:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
        picker.placeholder:SetPoint("LEFT", picker.search, "LEFT", 4, 0)
        picker.placeholder:SetText("Search quest name, level or ID...")

        picker.clearBtn = MapPins.CreateButton(picker, "x", 20, function()
            picker.search:SetText("")
            picker.search:SetFocus()
            picker.scroll:SetVerticalScroll(0)
            MapPins.RefreshQuestPicker(false)
        end)
        picker.clearBtn:SetSize(20, 18)
        picker.clearBtn:SetPoint("LEFT", picker.search, "RIGHT", 4, 0)
        picker.clearBtn:Hide()

        picker.search:SetScript("OnTextChanged", function(sel, userInput)
            if AzerothCompendium:HandleSearchMovementGuard(sel, userInput) then return end
            if picker.scroll ~= nil then picker.scroll:SetVerticalScroll(0) end
            MapPins.RefreshQuestPicker(false)
        end)
        picker.search:SetScript("OnEnterPressed", function(sel)
            sel:ClearFocus()
            for _, row in ipairs(picker.filteredRows or {}) do
                if row.isQuest and row.opt ~= nil then
                    local cb = picker.onSelect
                    local qid = row.opt[2]
                    picker:Hide()
                    if cb ~= nil then cb(qid) end
                    return
                end
            end
        end)
        picker.search:SetScript("OnEscapePressed", function(sel)
            if (sel:GetText() or "") ~= "" then
                sel:SetText("")
                MapPins.RefreshQuestPicker(false)
            else
                sel:ClearFocus()
                picker:Hide()
            end
        end)

        picker.scroll = CreateTemplated("ScrollFrame", nil, picker, {"UIPanelScrollFrameTemplate"})
        picker.scroll:SetPoint("TOPLEFT", picker, "TOPLEFT", 10, -58)
        picker.scroll:SetPoint("BOTTOMRIGHT", picker, "BOTTOMRIGHT", -30, 8)
        picker.scroll:EnableMouseWheel(true)
        picker.scroll:SetScript("OnMouseWheel", function(sel, delta)
            local step = 66
            local cur = sel:GetVerticalScroll() or 0
            local maxScroll = max(0, (picker.child:GetHeight() or 0) - (sel:GetHeight() or 310))
            sel:SetVerticalScroll(max(0, min(maxScroll, cur - delta * step)))
        end)

        picker.child = CreateFrame("Frame", nil, picker.scroll)
        picker.child:SetSize(316, 10)
        picker.scroll:SetScrollChild(picker.child)

        picker.emptyText = picker:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        picker.emptyText:SetPoint("CENTER", picker.scroll, "CENTER", 0, 0)
        picker.emptyText:SetText("No matching quests (type a Quest ID and press Enter)")
        picker.emptyText:Hide()

        picker.rows = {}
        picker:Hide()
        MapPins.questPicker = picker
    end

    local picker = MapPins.questPicker
    local mode = onSelect ~= nil and "arg" or "quest"
    if picker:IsShown() and picker.entry == entry and picker.mode == mode and picker.owner == owner then
        picker:Hide()
        return
    end

    local options = MapPins.GetQuestOptions()
    local selectedID = current
    if selectedID == nil and onSelect == nil then selectedID = MapPins.GetPrimaryQuestID(entry.quest) end
    picker.entry = entry
    picker.mode = mode
    picker.owner = owner
    picker.current = selectedID
    picker.options = options
    picker.onSelect = onSelect or function(value)
        entry.quest = MapPins.CloneQuest(value)
        MapPins.Edit(entry, entry.art, entry[2], entry[3])
    end

    local expanded = {}
    local nonLogCount = 0
    local currentBucket = nil
    for _, opt in ipairs(options) do
        if opt.inLog then
            expanded["log"] = true
        else
            nonLogCount = nonLogCount + 1
            if selectedID ~= nil and opt[2] == selectedID then
                currentBucket = MapPins.GetQuestLevelBucket(opt.level)
            end
        end
    end
    if nonLogCount <= 18 then
        for _, opt in ipairs(options) do
            if not opt.inLog then expanded[MapPins.GetQuestLevelBucket(opt.level)] = true end
        end
    elseif currentBucket ~= nil then
        expanded[currentBucket] = true
    end
    picker.expanded = expanded

    picker.search:SetText("")
    picker:ClearAllPoints()
    if owner ~= nil then
        picker:SetPoint("TOPLEFT", owner, "TOPRIGHT", 6, 20)
    else
        picker:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    end
    picker:Show()
    picker:Raise()
    MapPins.RefreshQuestPicker(true)
    if not AzerothCompendium:IsPlayerMovingSafe() then picker.search:SetFocus() end
end

function MapPins.GetItemAlphaBucket(name)
    local first = string.sub(Lower(strtrim(name or "")), 1, 1)
    if first >= "a" and first <= "f" then return "alpha:af", "Items A-F", 1 end
    if first >= "g" and first <= "l" then return "alpha:gl", "Items G-L", 2 end
    if first >= "m" and first <= "r" then return "alpha:mr", "Items M-R", 3 end
    if first >= "s" and first <= "z" then return "alpha:sz", "Items S-Z", 4 end
    return "alpha:other", "Items Other", 5
end

function MapPins.BuildItemPickerRows(options, query, expanded)
    local rows = {}
    local rawQuery = strtrim(query or "")
    local cleanQuery = Lower(rawQuery)
    if cleanQuery ~= "" then
        local tokens = {}
        for token in string.gmatch(cleanQuery, "%S+") do
            tinsert(tokens, token)
        end
        local parsedID = MapPins.ParseItemArg(rawQuery)
        local hasExactID = false
        local matchCount = 0
        for _, opt in ipairs(options or {}) do
            local matched = true
            for _, token in ipairs(tokens) do
                local ok = string.find(opt.lower or "", token, 1, true) ~= nil or string.find(opt.idText or "", token, 1, true) ~= nil or (opt.inLog and string.find("[log]", token, 1, true) ~= nil) or (opt.inBag and string.find("[bag]", token, 1, true) ~= nil)
                if not ok then
                    matched = false
                    break
                end
            end
            if matched then
                matchCount = matchCount + 1
                if parsedID ~= nil and opt[2] == parsedID then hasExactID = true end
                tinsert(rows, {isItem = true, opt = opt})
            end
        end
        if parsedID ~= nil and not hasExactID then
            local customName = MapPins.GetItemName(parsedID)
            local customRow = {
                isItem = true,
                isCustomID = true,
                opt = {
                    format("Use Item ID %d", parsedID),
                    parsedID,
                    MapPins.GetItemIcon(parsedID),
                    name = customName,
                    source = "Direct Item ID",
                    inLog = false,
                    inBag = false,
                },
            }
            if #rows == 0 then
                tinsert(rows, 1, customRow)
            else
                tinsert(rows, customRow)
            end
        end
        return rows, matchCount, {}
    end

    local logGroup = {}
    local bagGroup = {}
    local buckets = {}
    local bucketList = {}
    for _, opt in ipairs(options or {}) do
        if opt.inLog then
            tinsert(logGroup, opt)
        elseif opt.inBag then
            tinsert(bagGroup, opt)
        else
            local key, title, sortKey = MapPins.GetItemAlphaBucket(opt.name)
            local bucket = buckets[key]
            if bucket == nil then
                bucket = {key = key, title = title, sortKey = sortKey, items = {}}
                buckets[key] = bucket
                tinsert(bucketList, bucket)
            end
            tinsert(bucket.items, opt)
        end
    end

    table.sort(bucketList, function(a, b) return a.sortKey < b.sortKey end)
    local groupKeys = {}
    if #logGroup > 0 then
        tinsert(groupKeys, "log")
        local open = expanded["log"] == true
        tinsert(rows, {isHeader = true, groupKey = "log", title = "Quest Log Items", count = #logGroup, open = open})
        if open then
            for _, opt in ipairs(logGroup) do
                tinsert(rows, {isItem = true, opt = opt})
            end
        end
    end
    if #bagGroup > 0 then
        tinsert(groupKeys, "bag")
        local open = expanded["bag"] == true
        tinsert(rows, {isHeader = true, groupKey = "bag", title = "Bag Quest Items", count = #bagGroup, open = open})
        if open then
            for _, opt in ipairs(bagGroup) do
                tinsert(rows, {isItem = true, opt = opt})
            end
        end
    end
    for _, bucket in ipairs(bucketList) do
        tinsert(groupKeys, bucket.key)
        local open = expanded[bucket.key] == true
        tinsert(rows, {isHeader = true, groupKey = bucket.key, title = bucket.title, count = #bucket.items, open = open})
        if open then
            for _, opt in ipairs(bucket.items) do
                tinsert(rows, {isItem = true, opt = opt})
            end
        end
    end

    return rows, #(options or {}), groupKeys
end

function MapPins.RefreshItemPicker(scrollToCurrent)
    local picker = MapPins.itemPicker
    if picker == nil then return end
    local query = picker.search ~= nil and (picker.search:GetText() or "") or ""
    local cleanQuery = Lower(strtrim(query))
    local total = #(picker.options or {})
    local rows, matchCount, groupKeys = MapPins.BuildItemPickerRows(picker.options, query, picker.expanded or {})
    picker.filteredRows = rows
    picker.groupKeys = groupKeys

    if picker.placeholder ~= nil then picker.placeholder:SetShown(query == "") end
    if picker.clearBtn ~= nil then picker.clearBtn:SetShown(query ~= "") end
    if cleanQuery ~= "" then
        picker.title:SetText(format("Select Quest Item (%d / %d)", matchCount, total))
    else
        picker.title:SetText(format("Select Quest Item (%d)", total))
    end

    if picker.toggleAll ~= nil then
        local showToggle = cleanQuery == "" and #groupKeys > 0
        picker.toggleAll:SetShown(showToggle)
        if showToggle then
            local allOpen = true
            for _, key in ipairs(groupKeys) do
                if not picker.expanded[key] then
                    allOpen = false
                    break
                end
            end
            picker.allOpen = allOpen
            picker.toggleAll:SetText(allOpen and "Collapse" or "Expand")
        end
    end

    local rowH = 24
    local rowW = picker.child:GetWidth()
    if rowW == nil or rowW < 100 then rowW = 346 end
    local currentRowIndex = nil
    for index, data in ipairs(rows) do
        local btn = picker.rows[index]
        if btn == nil then
            btn = CreateFrame("Button", nil, picker.child)
            btn:SetSize(rowW, rowH)
            btn.bg = btn:CreateTexture(nil, "BACKGROUND")
            btn.bg:SetAllPoints(btn)
            btn.accent = btn:CreateTexture(nil, "BORDER")
            btn.accent:SetPoint("TOPLEFT", btn, "TOPLEFT", 0, 0)
            btn.accent:SetPoint("BOTTOMLEFT", btn, "BOTTOMLEFT", 0, 0)
            btn.accent:SetWidth(2)
            btn.accent:SetColorTexture(1, 0.82, 0.2, 1)
            btn.accent:Hide()
            btn.hl = btn:CreateTexture(nil, "HIGHLIGHT")
            btn.hl:SetAllPoints(btn)
            btn.hl:SetColorTexture(1, 1, 1, 0.14)
            btn.icon = btn:CreateTexture(nil, "ARTWORK")
            btn.icon:SetSize(18, 18)
            btn.icon:SetPoint("LEFT", btn, "LEFT", 6, 0)
            pcall(btn.icon.SetTexCoord, btn.icon, 0.07, 0.93, 0.07, 0.93)
            btn.leftText = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            btn.leftText:SetJustifyH("LEFT")
            btn.leftText:SetWordWrap(false)
            btn.rightText = btn:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
            btn.rightText:SetPoint("RIGHT", btn, "RIGHT", -6, 0)
            btn.rightText:SetJustifyH("RIGHT")
            btn.rightText:SetWordWrap(false)
            btn:SetScript("OnEnter", function(sel)
                local d = sel.rowData
                if d == nil or not d.isItem or d.opt == nil then return end
                GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
                if GameTooltip.SetItemByID ~= nil and pcall(GameTooltip.SetItemByID, GameTooltip, d.opt[2]) then
                    GameTooltip:AddLine(" ")
                else
                    GameTooltip:SetText(d.opt.name or tostring(d.opt[2]))
                end
                GameTooltip:AddLine(format("Item ID: %d", d.opt[2]), 0.8, 0.8, 0.8)
                if d.opt.source ~= nil and d.opt.source ~= "" then GameTooltip:AddLine(format("Source: %s", d.opt.source), 1, 0.86, 0.4) end
                if d.opt.inLog then GameTooltip:AddLine("Active in Quest Log", 0.4, 0.88, 1) end
                if d.opt.inBag then GameTooltip:AddLine("In Bags", 0.45, 1, 0.55) end
                GameTooltip:Show()
            end)
            btn:SetScript("OnLeave", function() AzerothCompendium:HideGameTooltip() end)
            btn:SetScript("OnClick", function(sel)
                local d = sel.rowData
                if d == nil then return end
                if d.isHeader then
                    picker.expanded[d.groupKey] = not picker.expanded[d.groupKey]
                    MapPins.RefreshItemPicker(false)
                elseif d.isItem and d.opt ~= nil then
                    local cb = picker.onSelect
                    local id = d.opt[2]
                    picker:Hide()
                    if cb ~= nil then cb(id) end
                end
            end)
            picker.rows[index] = btn
        end
        btn.rowData = data
        btn:SetWidth(rowW)
        btn:ClearAllPoints()
        btn:SetPoint("TOPLEFT", picker.child, "TOPLEFT", 0, -((index - 1) * rowH))
        btn.leftText:ClearAllPoints()
        if data.isHeader then
            btn.icon:Hide()
            btn.leftText:SetPoint("LEFT", btn, "LEFT", 6, 0)
            btn.leftText:SetPoint("RIGHT", btn.rightText, "LEFT", -6, 0)
            btn.bg:SetColorTexture(0.18, 0.15, 0.10, 0.95)
            btn.accent:Hide()
            btn.leftText:SetTextColor(1, 0.86, 0.4)
            btn.leftText:SetText(format("%s %s", data.open and "[-]" or "[+]", data.title))
            btn.rightText:SetTextColor(0.85, 0.78, 0.55)
            btn.rightText:SetText(format("(%d)", data.count))
        else
            local opt = data.opt
            local selected = picker.current ~= nil and opt[2] == picker.current
            if selected then currentRowIndex = index end
            btn.icon:SetTexture(opt[3] or 134400)
            btn.icon:Show()
            btn.leftText:SetPoint("LEFT", btn.icon, "RIGHT", 6, 0)
            btn.leftText:SetPoint("RIGHT", btn.rightText, "LEFT", -6, 0)
            if selected then
                btn.bg:SetColorTexture(0.24, 0.20, 0.08, 0.92)
            elseif index % 2 == 0 then
                btn.bg:SetColorTexture(0.10, 0.10, 0.13, 0.7)
            else
                btn.bg:SetColorTexture(0.08, 0.08, 0.10, 0.7)
            end
            btn.accent:SetShown(selected)
            local tag = ""
            if cleanQuery ~= "" and opt.inLog then
                tag = "|cff66e0ff[Log]|r "
            elseif cleanQuery ~= "" and opt.inBag then
                tag = "|cff70ff88[Bag]|r "
            end
            local srcSuffix = (opt.source ~= nil and opt.source ~= "" and opt.source ~= "Bag" and not data.isCustomID) and format(" |cff999999- %s|r", opt.source) or ""
            if data.isCustomID then
                btn.leftText:SetTextColor(0.45, 1, 0.55)
                btn.leftText:SetText(format("Use ID %d: %s", opt[2], opt.name or ""))
            elseif selected then
                btn.leftText:SetTextColor(1, 0.9, 0.35)
                btn.leftText:SetText(tag .. (opt.name or tostring(opt[2])) .. srcSuffix)
            else
                btn.leftText:SetTextColor(0.95, 0.95, 0.95)
                btn.leftText:SetText(tag .. (opt.name or tostring(opt[2])) .. srcSuffix)
            end
            btn.rightText:SetTextColor(0.65, 0.65, 0.7)
            btn.rightText:SetText(tostring(opt[2]))
        end
        btn:Show()
    end

    for index = #rows + 1, #picker.rows do
        picker.rows[index]:Hide()
    end

    if picker.emptyText ~= nil then picker.emptyText:SetShown(#rows == 0) end
    local contentH = max(10, #rows * rowH)
    picker.child:SetHeight(contentH)
    if picker.scroll.UpdateScrollChildRect ~= nil then picker.scroll:UpdateScrollChildRect() end
    local viewH = picker.scroll:GetHeight() or 310
    local maxScroll = max(0, contentH - viewH)
    if scrollToCurrent and currentRowIndex ~= nil then
        local targetScroll = max(0, min(maxScroll, (currentRowIndex - 3) * rowH))
        picker.scroll:SetVerticalScroll(targetScroll)
    else
        local curScroll = picker.scroll:GetVerticalScroll() or 0
        if curScroll > maxScroll then picker.scroll:SetVerticalScroll(maxScroll) end
    end
end

function MapPins.ShowItemPicker(owner, entry)
    if entry == nil then return end
    if MapPins.iconPicker ~= nil then MapPins.iconPicker:Hide() end
    if MapPins.questPicker ~= nil then MapPins.questPicker:Hide() end
    if MapPins.npcPicker ~= nil then MapPins.npcPicker:Hide() end
    if MapPins.itemPicker == nil then
        local picker = CreateFrame("Frame", "AzerothCompendiumItemPicker", UIParent)
        picker:SetSize(390, 380)
        picker:SetFrameStrata("FULLSCREEN_DIALOG")
        picker:SetClampedToScreen(true)
        picker:EnableMouse(true)
        picker:SetMovable(true)
        picker:RegisterForDrag("LeftButton")
        picker:SetScript("OnDragStart", picker.StartMoving)
        picker:SetScript("OnDragStop", picker.StopMovingOrSizing)
        MapPins.ApplyPanelStyle(picker)

        picker.title = picker:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        picker.title:SetPoint("TOPLEFT", picker, "TOPLEFT", 10, -7)
        picker.title:SetTextColor(1, 0.86, 0.4)
        picker.title:SetText("Select Quest Item")

        picker.close = MapPins.CreateButton(picker, "x", 20, function() picker:Hide() end)
        picker.close:SetSize(20, 18)
        picker.close:SetPoint("TOPRIGHT", picker, "TOPRIGHT", -4, -3)

        picker.toggleAll = MapPins.CreateButton(picker, "Expand", 64, function()
            local expand = not picker.allOpen
            for _, key in ipairs(picker.groupKeys or {}) do
                picker.expanded[key] = expand
            end
            MapPins.RefreshItemPicker(false)
        end)
        picker.toggleAll:SetSize(64, 18)
        picker.toggleAll:SetPoint("RIGHT", picker.close, "LEFT", -4, 0)

        picker.search = CreateTemplated("EditBox", nil, picker, {"InputBoxTemplate"})
        picker.search:SetSize(340, 20)
        picker.search:SetPoint("TOPLEFT", picker, "TOPLEFT", 14, -32)
        picker.search:SetAutoFocus(false)
        if picker.search:GetFontObject() == nil then picker.search:SetFontObject(ChatFontNormal) end

        picker.placeholder = picker.search:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
        picker.placeholder:SetPoint("LEFT", picker.search, "LEFT", 4, 0)
        picker.placeholder:SetText("Search item, quest, ID or Wowhead link...")

        picker.clearBtn = MapPins.CreateButton(picker, "x", 20, function()
            picker.search:SetText("")
            picker.search:SetFocus()
            picker.scroll:SetVerticalScroll(0)
            MapPins.RefreshItemPicker(false)
        end)
        picker.clearBtn:SetSize(20, 18)
        picker.clearBtn:SetPoint("LEFT", picker.search, "RIGHT", 4, 0)
        picker.clearBtn:Hide()

        picker.search:SetScript("OnTextChanged", function(sel, userInput)
            if AzerothCompendium:HandleSearchMovementGuard(sel, userInput) then return end
            if picker.scroll ~= nil then picker.scroll:SetVerticalScroll(0) end
            MapPins.RefreshItemPicker(false)
        end)
        picker.search:SetScript("OnEnterPressed", function(sel)
            sel:ClearFocus()
            for _, row in ipairs(picker.filteredRows or {}) do
                if row.isItem and row.opt ~= nil then
                    local cb = picker.onSelect
                    local id = row.opt[2]
                    picker:Hide()
                    if cb ~= nil then cb(id) end
                    return
                end
            end
        end)
        picker.search:SetScript("OnEscapePressed", function(sel)
            if (sel:GetText() or "") ~= "" then
                sel:SetText("")
                MapPins.RefreshItemPicker(false)
            else
                sel:ClearFocus()
                picker:Hide()
            end
        end)

        picker.scroll = CreateTemplated("ScrollFrame", nil, picker, {"UIPanelScrollFrameTemplate"})
        picker.scroll:SetPoint("TOPLEFT", picker, "TOPLEFT", 10, -58)
        picker.scroll:SetPoint("BOTTOMRIGHT", picker, "BOTTOMRIGHT", -30, 8)
        picker.scroll:EnableMouseWheel(true)
        picker.scroll:SetScript("OnMouseWheel", function(sel, delta)
            local step = 72
            local cur = sel:GetVerticalScroll() or 0
            local maxScroll = max(0, (picker.child:GetHeight() or 0) - (sel:GetHeight() or 310))
            sel:SetVerticalScroll(max(0, min(maxScroll, cur - delta * step)))
        end)

        picker.child = CreateFrame("Frame", nil, picker.scroll)
        picker.child:SetSize(346, 10)
        picker.scroll:SetScrollChild(picker.child)

        picker.emptyText = picker:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        picker.emptyText:SetPoint("CENTER", picker.scroll, "CENTER", 0, 0)
        picker.emptyText:SetText("No matching items (enter Item ID or Wowhead link)")
        picker.emptyText:Hide()

        picker.rows = {}
        picker:Hide()
        MapPins.itemPicker = picker
    end

    local picker = MapPins.itemPicker
    if picker:IsShown() and picker.entry == entry and picker.owner == owner then
        picker:Hide()
        return
    end

    local options = MapPins.GetQuestItems()
    local selectedID = type(entry[4]) == "number" and entry[4] > 0 and entry[4] or nil
    picker.entry = entry
    picker.owner = owner
    picker.current = selectedID
    picker.options = options
    picker.onSelect = function(value) MapPins.SetArg(entry, value) end

    local expanded = {}
    local otherCount = 0
    local currentBucket = nil
    for _, opt in ipairs(options) do
        if opt.inLog then
            expanded["log"] = true
        elseif opt.inBag then
            expanded["bag"] = true
        else
            otherCount = otherCount + 1
            if selectedID ~= nil and opt[2] == selectedID then
                currentBucket = MapPins.GetItemAlphaBucket(opt.name)
            end
        end
    end
    if otherCount <= 20 then
        for _, opt in ipairs(options) do
            if not opt.inLog and not opt.inBag then expanded[MapPins.GetItemAlphaBucket(opt.name)] = true end
        end
    elseif currentBucket ~= nil then
        expanded[currentBucket] = true
    end
    picker.expanded = expanded

    picker.search:SetText("")
    picker:ClearAllPoints()
    if owner ~= nil then
        picker:SetPoint("TOPLEFT", owner, "TOPRIGHT", 6, 20)
    else
        picker:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    end
    picker:Show()
    picker:Raise()
    MapPins.RefreshItemPicker(true)
    if not AzerothCompendium:IsPlayerMovingSafe() then picker.search:SetFocus() end
end

function MapPins.GetQuestNpcOptions()
    local target = MapPins.GetDebugTarget and MapPins.GetDebugTarget() or nil
    local targetInst = target and target.inst or selectedInstance
    local targetInstID = targetInst and targetInst.id or nil
    local targetParentID = targetInst and targetInst.parentID or nil
    local index = AzerothCompendium:GetQuestNpcIndex()
    local questOptions = MapPins.GetQuestOptions()
    local scopeQuests = {}
    for _, opt in ipairs(questOptions) do
        scopeQuests[opt[2]] = true
    end
    local bossNpcs = {}
    if targetInst ~= nil then
        for _, boss in ipairs(targetInst.bosses or {}) do
            for _, id in ipairs(boss.npcs or {}) do
                bossNpcs[id] = true
            end
        end
    end

    local options = {}
    local seen = {}
    local function AddNpc(rec, inInstance)
        if rec == nil or seen[rec.id] then return end
        seen[rec.id] = true
        local qParts = {}
        local qSeen = {}
        for _, qid in ipairs(rec.starts or {}) do
            if not qSeen[qid] then
                qSeen[qid] = true
                tinsert(qParts, AzerothCompendium:GetQuestNameByID(qid) or tostring(qid))
            end
        end
        for _, qid in ipairs(rec.ends or {}) do
            if not qSeen[qid] then
                qSeen[qid] = true
                tinsert(qParts, AzerothCompendium:GetQuestNameByID(qid) or tostring(qid))
            end
        end
        for _, qid in ipairs(rec.objectives or {}) do
            if not qSeen[qid] then
                qSeen[qid] = true
                tinsert(qParts, AzerothCompendium:GetQuestNameByID(qid) or tostring(qid))
            end
        end
        local questCount = #qParts
        tinsert(options, {
            format("%s (%d)", rec.name, rec.id),
            rec.id,
            name = rec.name,
            lower = Lower(rec.name .. " " .. table.concat(qParts, " ")),
            nameLower = Lower(rec.name),
            idText = tostring(rec.id),
            questCount = questCount,
            inInstance = inInstance == true,
            isBoss = bossNpcs[rec.id] == true,
        })
    end

    for _, rec in pairs(index) do
        local inInst = (targetInstID ~= nil and rec.instances[targetInstID] == true) or (targetParentID ~= nil and rec.instances[targetParentID] == true)
        if inInst then
            AddNpc(rec, true)
        else
            local matchesScope = false
            for _, qid in ipairs(rec.starts or {}) do
                if scopeQuests[qid] then
                    matchesScope = true
                    break
                end
            end
            if not matchesScope then
                for _, qid in ipairs(rec.ends or {}) do
                    if scopeQuests[qid] then
                        matchesScope = true
                        break
                    end
                end
            end
            if not matchesScope then
                for _, qid in ipairs(rec.objectives or {}) do
                    if scopeQuests[qid] then
                        matchesScope = true
                        break
                    end
                end
            end
            if matchesScope then AddNpc(rec, false) end
        end
    end

    table.sort(options, function(a, b)
        if a.inInstance ~= b.inInstance then return a.inInstance end
        if a.isBoss ~= b.isBoss then return not a.isBoss end
        if a.nameLower ~= b.nameLower then return a.nameLower < b.nameLower end
        return a[2] < b[2]
    end)
    return options
end

function MapPins.RefreshNpcPicker(scrollToCurrent)
    local picker = MapPins.npcPicker
    if picker == nil then return end
    local query = picker.search ~= nil and (picker.search:GetText() or "") or ""
    local cleanQuery = Lower(strtrim(query))
    local total = #(picker.options or {})
    local rows = {}
    if cleanQuery ~= "" then
        local tokens = {}
        for token in string.gmatch(cleanQuery, "%S+") do
            tinsert(tokens, token)
        end
        local exactID = tonumber(cleanQuery)
        local hasExactID = false
        for _, opt in ipairs(picker.options or {}) do
            local matched = true
            for _, token in ipairs(tokens) do
                if string.find(opt.lower or "", token, 1, true) == nil and string.find(opt.idText or "", token, 1, true) == nil then
                    matched = false
                    break
                end
            end
            if matched then
                if exactID ~= nil and opt[2] == exactID then hasExactID = true end
                tinsert(rows, {opt = opt})
            end
        end
        if exactID ~= nil and exactID > 0 and exactID == floor(exactID) and not hasExactID then
            local info = AzerothCompendium:GetQuestNpcInfo(exactID)
            local customRow = {
                isCustomID = true,
                opt = {
                    format("Use NPC ID %d", exactID),
                    exactID,
                    name = info and info.name or format("NPC %d", exactID),
                    questCount = info and (#info.starts + #info.ends) or 0,
                },
            }
            if #rows == 0 then tinsert(rows, 1, customRow) else tinsert(rows, customRow) end
        end
        picker.title:SetText(format("Select Quest NPC (%d / %d)", #rows, total))
    else
        for _, opt in ipairs(picker.options or {}) do
            tinsert(rows, {opt = opt})
        end
        picker.title:SetText(format("Select Quest NPC (%d)", total))
    end

    picker.filteredRows = rows
    if picker.placeholder ~= nil then picker.placeholder:SetShown(query == "") end
    if picker.clearBtn ~= nil then picker.clearBtn:SetShown(query ~= "") end

    local rowH = 24
    local rowW = picker.child:GetWidth()
    if rowW == nil or rowW < 100 then rowW = 336 end
    local currentRowIndex = nil
    for index, data in ipairs(rows) do
        local btn = picker.rows[index]
        if btn == nil then
            btn = CreateFrame("Button", nil, picker.child)
            btn:SetSize(rowW, rowH)
            btn.bg = btn:CreateTexture(nil, "BACKGROUND")
            btn.bg:SetAllPoints(btn)
            btn.accent = btn:CreateTexture(nil, "BORDER")
            btn.accent:SetPoint("TOPLEFT", btn, "TOPLEFT", 0, 0)
            btn.accent:SetPoint("BOTTOMLEFT", btn, "BOTTOMLEFT", 0, 0)
            btn.accent:SetWidth(2)
            btn.accent:SetColorTexture(1, 0.82, 0.2, 1)
            btn.accent:Hide()
            btn.hl = btn:CreateTexture(nil, "HIGHLIGHT")
            btn.hl:SetAllPoints(btn)
            btn.hl:SetColorTexture(1, 1, 1, 0.14)
            btn.leftText = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            btn.leftText:SetPoint("LEFT", btn, "LEFT", 6, 0)
            btn.leftText:SetJustifyH("LEFT")
            btn.leftText:SetWordWrap(false)
            btn.rightText = btn:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
            btn.rightText:SetPoint("RIGHT", btn, "RIGHT", -6, 0)
            btn.rightText:SetJustifyH("RIGHT")
            btn.rightText:SetWordWrap(false)
            btn.leftText:SetPoint("RIGHT", btn.rightText, "LEFT", -6, 0)
            btn:SetScript("OnEnter", function(sel)
                local d = sel.rowData
                if d == nil or d.opt == nil then return end
                GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
                AzerothCompendium:AddQuestNpcTooltip(GameTooltip, d.opt[2], d.opt.name, true, nil, nil, nil, true)
                GameTooltip:AddLine(format("NPC ID: %d", d.opt[2]), 0.65, 0.65, 0.65)
                GameTooltip:Show()
            end)
            btn:SetScript("OnLeave", function() AzerothCompendium:HideGameTooltip() end)
            btn:SetScript("OnClick", function(sel)
                local d = sel.rowData
                if d == nil or d.opt == nil then return end
                local cb = picker.onSelect
                local id = d.opt[2]
                picker:Hide()
                if cb ~= nil then cb(id) end
            end)
            picker.rows[index] = btn
        end
        btn.rowData = data
        btn:SetWidth(rowW)
        btn:ClearAllPoints()
        btn:SetPoint("TOPLEFT", picker.child, "TOPLEFT", 0, -((index - 1) * rowH))
        local opt = data.opt
        local selected = picker.current ~= nil and opt[2] == picker.current
        if selected then currentRowIndex = index end
        if selected then
            btn.bg:SetColorTexture(0.24, 0.20, 0.08, 0.92)
        elseif index % 2 == 0 then
            btn.bg:SetColorTexture(0.10, 0.10, 0.13, 0.7)
        else
            btn.bg:SetColorTexture(0.08, 0.08, 0.10, 0.7)
        end
        btn.accent:SetShown(selected)
        local tag = opt.inInstance and "|cff66e0ff[Inst]|r " or ""
        local countSuffix = (opt.questCount or 0) > 0 and format(" |cff999999(%dq)|r", opt.questCount) or ""
        if data.isCustomID then
            btn.leftText:SetTextColor(0.45, 1, 0.55)
            btn.leftText:SetText(format("Use NPC ID %d: %s", opt[2], opt.name or ""))
        elseif selected then
            btn.leftText:SetTextColor(1, 0.9, 0.35)
            btn.leftText:SetText(tag .. (opt.name or tostring(opt[2])) .. countSuffix)
        else
            btn.leftText:SetTextColor(0.95, 0.95, 0.95)
            btn.leftText:SetText(tag .. (opt.name or tostring(opt[2])) .. countSuffix)
        end
        btn.rightText:SetTextColor(0.65, 0.65, 0.7)
        btn.rightText:SetText(tostring(opt[2]))
        btn:Show()
    end

    for index = #rows + 1, #picker.rows do
        picker.rows[index]:Hide()
    end

    if picker.emptyText ~= nil then picker.emptyText:SetShown(#rows == 0) end
    local contentH = max(10, #rows * rowH)
    picker.child:SetHeight(contentH)
    if picker.scroll.UpdateScrollChildRect ~= nil then picker.scroll:UpdateScrollChildRect() end
    local viewH = picker.scroll:GetHeight() or 310
    local maxScroll = max(0, contentH - viewH)
    if scrollToCurrent and currentRowIndex ~= nil then
        picker.scroll:SetVerticalScroll(max(0, min(maxScroll, (currentRowIndex - 3) * rowH)))
    else
        local curScroll = picker.scroll:GetVerticalScroll() or 0
        if curScroll > maxScroll then picker.scroll:SetVerticalScroll(maxScroll) end
    end
end

function MapPins.ShowNpcPicker(owner, entry)
    if entry == nil then return end
    if MapPins.iconPicker ~= nil then MapPins.iconPicker:Hide() end
    if MapPins.questPicker ~= nil then MapPins.questPicker:Hide() end
    if MapPins.itemPicker ~= nil then MapPins.itemPicker:Hide() end
    if MapPins.npcPicker == nil then
        local picker = CreateFrame("Frame", "AzerothCompendiumNpcPicker", UIParent)
        picker:SetSize(380, 380)
        picker:SetFrameStrata("FULLSCREEN_DIALOG")
        picker:SetClampedToScreen(true)
        picker:EnableMouse(true)
        picker:SetMovable(true)
        picker:RegisterForDrag("LeftButton")
        picker:SetScript("OnDragStart", picker.StartMoving)
        picker:SetScript("OnDragStop", picker.StopMovingOrSizing)
        MapPins.ApplyPanelStyle(picker)

        picker.title = picker:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        picker.title:SetPoint("TOPLEFT", picker, "TOPLEFT", 10, -7)
        picker.title:SetTextColor(1, 0.86, 0.4)
        picker.title:SetText("Select Quest NPC")

        picker.close = MapPins.CreateButton(picker, "x", 20, function() picker:Hide() end)
        picker.close:SetSize(20, 18)
        picker.close:SetPoint("TOPRIGHT", picker, "TOPRIGHT", -4, -3)

        picker.search = CreateTemplated("EditBox", nil, picker, {"InputBoxTemplate"})
        picker.search:SetSize(330, 20)
        picker.search:SetPoint("TOPLEFT", picker, "TOPLEFT", 14, -32)
        picker.search:SetAutoFocus(false)
        if picker.search:GetFontObject() == nil then picker.search:SetFontObject(ChatFontNormal) end

        picker.placeholder = picker.search:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
        picker.placeholder:SetPoint("LEFT", picker.search, "LEFT", 4, 0)
        picker.placeholder:SetText("Search NPC name, quest or NPC ID...")

        picker.clearBtn = MapPins.CreateButton(picker, "x", 20, function()
            picker.search:SetText("")
            picker.search:SetFocus()
            picker.scroll:SetVerticalScroll(0)
            MapPins.RefreshNpcPicker(false)
        end)
        picker.clearBtn:SetSize(20, 18)
        picker.clearBtn:SetPoint("LEFT", picker.search, "RIGHT", 4, 0)
        picker.clearBtn:Hide()

        picker.search:SetScript("OnTextChanged", function(sel, userInput)
            if AzerothCompendium:HandleSearchMovementGuard(sel, userInput) then return end
            if picker.scroll ~= nil then picker.scroll:SetVerticalScroll(0) end
            MapPins.RefreshNpcPicker(false)
        end)
        picker.search:SetScript("OnEnterPressed", function(sel)
            sel:ClearFocus()
            local first = picker.filteredRows and picker.filteredRows[1]
            if first ~= nil and first.opt ~= nil then
                local cb = picker.onSelect
                local id = first.opt[2]
                picker:Hide()
                if cb ~= nil then cb(id) end
            end
        end)
        picker.search:SetScript("OnEscapePressed", function(sel)
            if (sel:GetText() or "") ~= "" then
                sel:SetText("")
                MapPins.RefreshNpcPicker(false)
            else
                sel:ClearFocus()
                picker:Hide()
            end
        end)

        picker.scroll = CreateTemplated("ScrollFrame", nil, picker, {"UIPanelScrollFrameTemplate"})
        picker.scroll:SetPoint("TOPLEFT", picker, "TOPLEFT", 10, -58)
        picker.scroll:SetPoint("BOTTOMRIGHT", picker, "BOTTOMRIGHT", -30, 8)
        picker.scroll:EnableMouseWheel(true)
        picker.scroll:SetScript("OnMouseWheel", function(sel, delta)
            local step = 72
            local cur = sel:GetVerticalScroll() or 0
            local maxScroll = max(0, (picker.child:GetHeight() or 0) - (sel:GetHeight() or 310))
            sel:SetVerticalScroll(max(0, min(maxScroll, cur - delta * step)))
        end)

        picker.child = CreateFrame("Frame", nil, picker.scroll)
        picker.child:SetSize(336, 10)
        picker.scroll:SetScrollChild(picker.child)

        picker.emptyText = picker:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        picker.emptyText:SetPoint("CENTER", picker.scroll, "CENTER", 0, 0)
        picker.emptyText:SetText("No matching NPCs (type an NPC ID and press Enter)")
        picker.emptyText:Hide()

        picker.rows = {}
        picker:Hide()
        MapPins.npcPicker = picker
    end

    local picker = MapPins.npcPicker
    if picker:IsShown() and picker.entry == entry and picker.owner == owner then
        picker:Hide()
        return
    end

    picker.entry = entry
    picker.owner = owner
    picker.current = type(entry[4]) == "number" and entry[4] > 0 and entry[4] or nil
    picker.options = MapPins.GetQuestNpcOptions()
    picker.onSelect = function(value) MapPins.SetArg(entry, value) end
    picker.search:SetText("")
    picker:ClearAllPoints()
    if owner ~= nil then
        picker:SetPoint("TOPLEFT", owner, "TOPRIGHT", 6, 20)
    else
        picker:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    end
    picker:Show()
    picker:Raise()
    MapPins.RefreshNpcPicker(true)
    if not AzerothCompendium:IsPlayerMovingSafe() then picker.search:SetFocus() end
end

function MapPins.ShowArgMenu(owner, entry)
    if entry[1] == "marker" or entry[1] == "objective" then
        MapPins.ShowIconPicker(owner, entry)
        return
    end
    if entry[1] == "queststart" or entry[1] == "questend" then
        MapPins.ShowQuestPicker(owner, entry, entry[4], function(value) MapPins.SetArg(entry, value) end)
        return
    end
    if entry[1] == "item" then
        MapPins.ShowItemPicker(owner, entry)
        return
    end
    if entry[1] == "npc" then
        MapPins.ShowNpcPicker(owner, entry)
        return
    end
    local target = MapPins.GetDebugTarget()
    local targetInst = target and target.inst or selectedInstance
    local targetMaps = target and target.levels or GetInstanceMaps() or {}
    local options = {}
    if entry[1] == "boss" and targetInst ~= nil then
        local selected = MapPins.FindBoss(entry[4], targetInst)
        for _, boss in ipairs(targetInst.bosses or {}) do
            if boss.npcs ~= nil and boss.npcs[1] ~= nil then
                local id = boss == selected and entry[4] or boss.npcs[1]
                tinsert(options, {format("%s (%d)", boss.name or "?", id), id})
            end
        end
    elseif entry[1] == "level" then
        for index, info in ipairs(targetMaps) do
            local id = tonumber(info.id or info.key) or info.id or info.key
            if id ~= entry.art and tostring(id) ~= tostring(entry.art) then tinsert(options, {format("%s (%s)", info.name or GetMapLevelLabel(targetMaps, index), tostring(id)), id}) end
        end
    end

    MapPins.ShowMenu(owner, options, entry[4], function(value) MapPins.SetArg(entry, value) end)
end

function MapPins.ShowPairMenu(owner, entry)
    local options = {{"Auto", ""}}
    for _, letter in ipairs({"A", "B", "C", "D", "E", "F", "G", "H", "I", "J", "K", "L"}) do
        tinsert(options, {letter, letter})
    end
    MapPins.ShowMenu(owner, options, entry.pair or "", function(value)
        entry.pair = value ~= "" and value or nil
        MapPins.Edit(entry, entry.art, entry[2], entry[3])
    end)
end

function MapPins.ShowMapMenu(owner, entry)
    local target = MapPins.GetDebugTarget()
    if target ~= nil and target.kind == "worldmap_zone" then
        if target.art ~= nil and target.art ~= entry.art then MapPins.Edit(entry, target.art, entry[2], entry[3]) end
        return
    end
    local maps = target and target.levels or GetInstanceMaps() or {}
    local options = {}
    for index, info in ipairs(maps) do
        local id = tonumber(info.id or info.key) or info.id or info.key
        tinsert(options, {format("%s (%s)", info.name or GetMapLevelLabel(maps, index), tostring(id)), id})
    end

    MapPins.ShowMenu(owner, options, entry.art, function(value)
        MapPins.Edit(entry, value, entry[2], entry[3])
        if target == nil or target.kind == "compendium" then SelectMapLevel(MapPins.FindLevel(maps, value)) end
    end)
end

function MapPins.ShowMenu(owner, options, current, onSelect)
    local entries = {}
    for _, option in ipairs(options) do
        local label = option[1]
        if option[3] ~= nil then label = format("|T%s:16:16:0:0:64:64:4:60:4:60|t %s", tostring(option[3]), label) end
        tinsert(entries, {
            text = label,
            checked = current == option[2],
            radio = true,
            func = function() onSelect(option[2]) end
        })
    end

    AzerothCompendium:ShowContextMenu(owner, entries)
end

function MapPins.Delete(entry)
    if not entry.added then
        entry.deleted = true
        MapPins.Edit(entry, entry.art, entry[2], entry[3])
        return
    end

    MapPins.Remove(ACOTAB["MAPPINADDS"], entry.save)
    MapPins.Remove(AzerothCompendium.INSTANCEMAPPINS[entry.art], entry)
    MapPins.Remove(MapPins.entries, entry)
    MapPins.selected = nil
    MapPins.HidePickers()
    if compendium ~= nil and compendium.mapView ~= nil then
        MapPins.Update(compendium.mapView)
    else
        MapPins.DebugRefresh()
    end
    if AzerothCompendiumAPI ~= nil and AzerothCompendiumAPI.RefreshInstanceMap ~= nil then AzerothCompendiumAPI.RefreshInstanceMap() end
end

function MapPins.Add(kind, up)
    MapPins.Init()
    local target = MapPins.GetDebugTarget()
    if target == nil or target.art == nil then
        AzerothCompendium:INFO("Open an instance map or a World Map zone first")
        return
    end
    local isZone = target.kind == "worldmap_zone"
    if isZone and (kind == "boss" or kind == "entrance" or kind == "level") then
        AzerothCompendium:INFO("Only Quest item, Objective, Marker, Quest start and Quest end pins can be placed on outdoor World Map zones")
        return
    end
    local targetInst = target.inst or selectedInstance
    local targetMaps = target.levels or GetInstanceMaps()
    local arg = nil
    local defaultQuest = nil
    if kind == "boss" then
        if targetInst == nil then return end
        for _, boss in ipairs(targetInst.bosses or {}) do
            if boss.npcs ~= nil and boss.npcs[1] ~= nil and (arg == nil or MapPins.GetBossLevel(boss) == nil) then
                arg = boss.npcs[1]
                if MapPins.GetBossLevel(boss) == nil then break end
            end
        end

        if arg == nil then return end
    elseif kind == "item" then
        local items = MapPins.GetQuestItems()
        arg = #items > 0 and items[1][2] or 0
    elseif kind == "queststart" or kind == "questend" then
        local quests = MapPins.GetQuestOptions()
        if #quests == 0 then
            AzerothCompendium:INFO("No quests found in quest log or current instance")
            return
        end

        arg = quests[1][2]
    elseif kind == "npc" then
        local npcs = MapPins.GetQuestNpcOptions()
        arg = #npcs > 0 and npcs[1][2] or 0
    elseif kind == "objective" then
        arg = MapPins.markerIcons[1][2]
        local quests = MapPins.GetQuestOptions()
        if #quests > 0 then defaultQuest = quests[1][2] end
    elseif kind == "marker" then
        arg = MapPins.markerIcons[5][2]
    elseif kind == "level" then
        local index = MapPins.FindLevel(targetMaps, target.art)
        local targetMap = index and (targetMaps[index + 1] or targetMaps[index - 1])
        if targetMap == nil then
            AzerothCompendium:INFO("This instance has only one map")
            return
        end

        arg = targetMap.id or targetMap.key
    end

    local save = {
        art = target.art,
        kind = kind,
        x = 0.5,
        y = 0.5,
        arg = arg,
        up = up == true,
        quest = defaultQuest,
        label = kind == "marker" and "1" or nil,
    }

    tinsert(ACOTAB["MAPPINADDS"], save)
    MapPins.selected = MapPins.Insert(save)
    if compendium ~= nil and compendium.mapView ~= nil then
        MapPins.Update(compendium.mapView)
    else
        MapPins.DebugRefresh()
    end
    if AzerothCompendiumAPI ~= nil and AzerothCompendiumAPI.RefreshInstanceMap ~= nil then AzerothCompendiumAPI.RefreshInstanceMap() end
    if kind == "item" then
        MapPins.ShowItemPicker(MapPins.editor.arg, MapPins.selected)
    elseif kind == "npc" then
        MapPins.ShowNpcPicker(MapPins.editor.arg, MapPins.selected)
    elseif kind == "queststart" or kind == "questend" then
        MapPins.ShowArgMenu(MapPins.editor.arg, MapPins.selected)
    elseif kind == "npc" then
        local npcs = MapPins.GetQuestNpcOptions()
        arg = #npcs > 0 and npcs[1][2] or 0
    elseif kind == "objective" then
        MapPins.ShowIconPicker(MapPins.editor.arg, MapPins.selected)
    end
end

function MapPins.GetNpcName(npcID)
    if MapPins.names == nil then
        MapPins.names = {}
        for _, inst in ipairs(AzerothCompendium.INSTANCES or {}) do
            for _, boss in ipairs(inst.bosses or {}) do
                for _, id in ipairs(boss.npcs or {}) do
                    if MapPins.names[id] == nil then MapPins.names[id] = boss.name end
                end
            end
        end
    end
    if MapPins.names[npcID] ~= nil then return MapPins.names[npcID] end
    local qnpc = AzerothCompendium:GetQuestNpcInfo(npcID)
    return qnpc and qnpc.name or nil
end

function MapPins.FormatEntry(entry)
    local orig = entry.orig
    local src = entry.deleted and orig or {entry.art, entry[2], entry[3], entry[4], entry[5] == true}
    local text = format("[%d] {\"%s\", %.3f, %.3f", src[1], entry[1], src[2], src[3])
    if type(src[4]) == "string" then
        text = text .. ", " .. format("%q", src[4])
    elseif src[4] ~= nil then
        text = text .. ", " .. src[4]
    end
    if src[5] == true then text = text .. ", true" end
    for _, key in ipairs(MapPins.textKeys) do
        local value = (entry.deleted and entry.origText or entry)[key]
        if value ~= nil then text = text .. format(", %s = %q", key, value) end
    end
    local questVal = entry.deleted and entry.origQuest or MapPins.CloneQuest(entry.quest)
    local questLua = MapPins.FormatQuestLua(questVal)
    if questLua ~= nil then text = text .. ", " .. questLua end
    local patrolSrc = entry.deleted and entry.origPath or entry.path
    local patrolLoop = entry.deleted and entry.origLoop or entry.loop
    local patrolSpeed = entry.deleted and entry.origSpeed or entry.speed
    local patrolStr = MapPins.FormatPatrol(patrolSrc, patrolLoop, patrolSpeed)
    if patrolStr ~= nil then text = text .. ", " .. patrolStr end
    text = text .. "},"
    local primaryQuest = MapPins.GetPrimaryQuestID(questVal)
    local name = (entry[1] == "boss" or entry[1] == "npc") and MapPins.GetNpcName(src[4]) or entry[1] == "item" and MapPins.GetItemName(src[4]) or (entry[1] == "queststart" or entry[1] == "questend") and type(src[4]) == "number" and AzerothCompendium:GetQuestNameByID(src[4]) or (entry[1] == "marker" or entry[1] == "objective") and (entry.tip or primaryQuest ~= nil and AzerothCompendium:GetQuestNameByID(primaryQuest)) or nil
    local mapInfo = C_Map ~= nil and C_Map.GetMapInfo ~= nil and C_Map.GetMapInfo(src[1]) or nil
    local zonePrefix = mapInfo ~= nil and mapInfo.name ~= nil and mapInfo.mapType ~= nil and mapInfo.mapType <= 3 and mapInfo.name or nil
    if zonePrefix and name then
        text = text .. " -- " .. zonePrefix .. " | " .. name
    elseif name then
        text = text .. " -- " .. name
    elseif zonePrefix then
        text = text .. " -- " .. zonePrefix
    end
    if entry.deleted then return text .. " (delete)" end
    if entry.added then return text .. " (add)" end
    if entry.unplaced then return text .. " (new)" end
    local was = format("[%d] %.3f, %.3f", orig[1], orig[2], orig[3])
    if src[4] ~= orig[4] or src[5] ~= orig[5] then was = was .. ", " .. tostring(orig[4]) .. (orig[5] and ", true" or "") end
    return text .. " (was " .. was .. ")"
end

function MapPins.GetEntryTitle(entry)
    local suffix = entry.deleted and " (deleted)" or entry.added and " (added)" or ""
    if entry[1] == "boss" then return format("boss: %s (%d)%s", MapPins.GetNpcName(entry[4]) or "?", entry[4], suffix) end
    if entry[1] == "npc" then return format("npc: %s (%d)%s", MapPins.GetNpcName(entry[4]) or "?", entry[4], suffix) end
    if entry[1] == "level" then return format("level change -> %d%s", entry[4], suffix) end
    if entry[1] == "item" then return format("item: %s (%d)%s", MapPins.GetItemName(entry[4]), entry[4], suffix) end
    if entry[1] == "queststart" or entry[1] == "questend" then return format("%s: %s (%d)%s", entry[1] == "queststart" and "quest start" or "quest end", AzerothCompendium:GetQuestNameByID(entry[4]), entry[4], suffix) end
    if entry[1] == "objective" then
        local qid = MapPins.GetPrimaryQuestID(entry.quest)
        local label = entry.tip or (qid ~= nil and AzerothCompendium:GetQuestNameByID(qid)) or ""
        return format("objective: %s%s", label, suffix)
    end
    if entry[1] == "marker" then return format("marker: %s%s", entry.label or entry.tip or "", suffix) end
    return "entrance" .. suffix
end

function MapPins.CreateInput(parent, label, x, y, onApply)
    local text = parent:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    text:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y - 4)
    text:SetText(label)
    local box = CreateTemplated("EditBox", nil, parent, {"InputBoxTemplate"})
    box:SetSize(56, 18)
    box:SetPoint("TOPLEFT", parent, "TOPLEFT", x + 34, y)
    box:SetAutoFocus(false)
    if box:GetFontObject() == nil then box:SetFontObject(ChatFontNormal) end
    box:SetScript("OnEnterPressed", function(sel)
        local input = sel:GetText():gsub(",", ".")
        local value = tonumber(input)
        sel:ClearFocus()
        if value ~= nil and MapPins.selected ~= nil then
            onApply(MapPins.selected, value)
        else
            MapPins.DebugRefresh()
        end
    end)

    box:SetScript("OnEscapePressed", function(sel)
        sel:ClearFocus()
        MapPins.DebugRefresh()
    end)
    return box
end

function MapPins.CreateTextInput(parent, label, y, onApply)
    local box = CreateTemplated("EditBox", nil, parent, {"InputBoxTemplate"})
    box:SetSize(206, 18)
    box:SetPoint("TOPLEFT", parent, "TOPLEFT", 66, y)
    box:SetAutoFocus(false)
    if box:GetFontObject() == nil then box:SetFontObject(ChatFontNormal) end
    box.label = parent:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    box.label:SetPoint("RIGHT", box, "LEFT", -8, 0)
    box.label:SetText(label)
    box:SetScript("OnEnterPressed", function(sel)
        sel:ClearFocus()
        if MapPins.selected ~= nil then onApply(MapPins.selected, strtrim(sel:GetText())) end
    end)

    box:SetScript("OnEscapePressed", function(sel)
        sel:ClearFocus()
        MapPins.DebugRefresh()
    end)
    return box
end

function MapPins.SetText(entry, key, value)
    entry[key] = value ~= "" and value or nil
    MapPins.Edit(entry, entry.art, entry[2], entry[3])
end

function MapPins.CreateButton(parent, label, width, onClick)
    local button = AzerothCompendium:CreateMenuButton(nil, parent)
    button:SetSize(width, 20)
    button:SetText(label)
    button:SetScript("OnClick", onClick)
    return button
end

function MapPins.RegisterWorldMapDebugHook()
    if MapPins.wmHooked or AzerothCompendiumAPI == nil or AzerothCompendiumAPI.SetInstanceMapDebugHook == nil then return end
    MapPins.wmHooked = true
    AzerothCompendiumAPI.SetInstanceMapDebugHook({
        isDebug = function() return MapPins.debug == true end,
        isCursorOverDebugUI = function()
            if MapPins.editor ~= nil and MapPins.editor:IsShown() and MapPins.editor:IsMouseOver() then return true end
            if MapPins.output ~= nil and MapPins.output:IsShown() and MapPins.output:IsMouseOver() then return true end
            if MapPins.iconPicker ~= nil and MapPins.iconPicker:IsShown() and MapPins.iconPicker:IsMouseOver() then return true end
            if MapPins.questPicker ~= nil and MapPins.questPicker:IsShown() and MapPins.questPicker:IsMouseOver() then return true end
            if MapPins.itemPicker ~= nil and MapPins.itemPicker:IsShown() and MapPins.itemPicker:IsMouseOver() then return true end
            if MapPins.npcPicker ~= nil and MapPins.npcPicker:IsShown() and MapPins.npcPicker:IsMouseOver() then return true end
            if AzerothCompendium.InstanceRouteDebug ~= nil and AzerothCompendium.InstanceRouteDebug.window ~= nil and AzerothCompendium.InstanceRouteDebug.window:IsShown() and AzerothCompendium.InstanceRouteDebug.window:IsMouseOver() then return true end
            return false
        end,
        onWorldMapChanged = function()
            if MapPins.debug then MapPins.DebugRefresh() end
        end,
        getPins = function(level)
            MapPins.Init()
            local rows = {}
            local inst = level ~= nil and level.inst or nil
            for _, entry in ipairs(AzerothCompendium.INSTANCEMAPPINS and level ~= nil and AzerothCompendium.INSTANCEMAPPINS[level.key] or {}) do
                local kind = entry[1]
                if kind == "boss" then
                    local boss = MapPins.FindBoss(entry[4], inst)
                    if boss ~= nil then
                        local npcID = boss.npcs and boss.npcs[1]
                        local rank = boss.classification or npcID and AzerothCompendium.BOSSRANKS and AzerothCompendium.BOSSRANKS[npcID] or 1
                        local row = {"boss", entry[2], entry[3], entry[4], AzerothCompendium:GetBossName(boss), boss.level, boss.model, rank}
                        if boss.side == 1 or boss.side == 2 then row.side = boss.side end
                        if entry.hint ~= nil and entry.hint ~= "" then row.hint = entry.hint end
                        if type(entry.path) == "table" and #entry.path >= 2 then
                            row.path = entry.path
                            row.loop = entry.loop == true
                            row.speed = entry.speed
                        end
                        row.debugEntry = entry
                        tinsert(rows, row)
                    end
                elseif kind == "level" then
                    local row = {"level", entry[2], entry[3], entry[4], entry[5] == true}
                    if type(entry.pair) == "string" and entry.pair ~= "" then row.pair = entry.pair end
                    row.debugEntry = entry
                    tinsert(rows, row)
                elseif kind == "item" and type(entry[4]) == "number" then
                    local row = {"item", entry[2], entry[3], entry[4]}
                    if entry.hint ~= nil and entry.hint ~= "" then row.hint = entry.hint end
                    row.debugEntry = entry
                    tinsert(rows, row)
                elseif (kind == "queststart" or kind == "questend") and type(entry[4]) == "number" then
                    local row = {kind, entry[2], entry[3], entry[4], AzerothCompendium:GetQuestNameByID(entry[4])}
                    if entry.hint ~= nil and entry.hint ~= "" then row.hint = entry.hint end
                    row.debugEntry = entry
                    tinsert(rows, row)
                elseif kind == "npc" and type(entry[4]) == "number" then
                    local row = {"npc", entry[2], entry[3], entry[4], MapPins.GetNpcName(entry[4]) or format("NPC %d", entry[4])}
                    if entry.hint ~= nil and entry.hint ~= "" then row.hint = entry.hint end
                    if type(entry.path) == "table" and #entry.path >= 2 then
                        row.path = entry.path
                        row.loop = entry.loop == true
                        row.speed = entry.speed
                    end
                    row.debugEntry = entry
                    tinsert(rows, row)
                elseif (kind == "marker" or kind == "objective") and entry[4] ~= nil and entry[4] ~= "" then
                    local row = {kind, entry[2], entry[3], entry[4]}
                    if entry.label ~= nil and entry.label ~= "" then row.label = entry.label end
                    if entry.tip ~= nil and entry.tip ~= "" then row.tip = entry.tip end
                    if entry.hint ~= nil and entry.hint ~= "" then row.hint = entry.hint end
                    if entry.quest ~= nil then row.quest = entry.quest end
                    local qid = MapPins.GetPrimaryQuestID(entry.quest)
                    if qid ~= nil then row.questName = AzerothCompendium:GetQuestNameByID(qid) end
                    row.debugEntry = entry
                    tinsert(rows, row)
                elseif kind == "entrance" then
                    local row = {"entrance", entry[2], entry[3], inst ~= nil and inst.type == "raid" and "raid" or nil}
                    row.debugEntry = entry
                    tinsert(rows, row)
                end
            end
            return rows
        end,
        onPinClick = function(pin, button)
            local entry = pin ~= nil and pin.row ~= nil and pin.row.debugEntry or nil
            if button == "LeftButton" and AzerothCompendium.InstanceRouteDebug ~= nil and AzerothCompendium.InstanceRouteDebug:CanHandleClick() and pin ~= nil and pin.row ~= nil then
                AzerothCompendium:HideGameTooltip()
                local target = MapPins.GetDebugTarget()
                if target ~= nil and target.art ~= nil then
                    local cu, cv = MapPins.GetCursorArtPos(target.frame)
                    if AzerothCompendium.InstanceRouteDebug:HandlePinClick(pin.row[1], target.art, pin.row[2], pin.row[3], pin.row[4], button, cu, cv, pin.row[1] == "level" and pin.row.pair or pin.row.label) then return true end
                end
            end
            if button == "LeftButton" and MapPins.patrolMode and MapPins.SupportsPatrol(MapPins.selected) then
                AzerothCompendium:HideGameTooltip()
                if entry == MapPins.selected then
                    if type(MapPins.selected.path) == "table" and #MapPins.selected.path >= 3 then
                        MapPins.ClosePatrolLoop()
                    end
                    return true
                end
                local target = MapPins.GetDebugTarget()
                if target ~= nil and target.art == MapPins.selected.art then
                    local u, v = MapPins.GetCursorArtPos(target.frame)
                    if u ~= nil then MapPins.AddPatrolPoint(u, v) end
                end
                return true
            end
            if button ~= "RightButton" or entry == nil then return false end
            AzerothCompendium:HideGameTooltip()
            if MapPins.selected ~= entry then
                MapPins.patrolPoint = nil
                MapPins.patrolMode = false
                MapPins.patrolPreview = false
            end
            MapPins.selected = entry
            MapPins.DebugRefresh()
            if AzerothCompendiumAPI ~= nil and AzerothCompendiumAPI.RefreshInstanceMap ~= nil then AzerothCompendiumAPI.RefreshInstanceMap() end
            return true
        end,
        onCanvasClick = function(info, u, v, button)
            if button == "LeftButton" and info ~= nil and AzerothCompendium.InstanceRouteDebug ~= nil and AzerothCompendium.InstanceRouteDebug:CanHandleClick() and AzerothCompendium.InstanceRouteDebug:HandleCanvasClick(info.key or info.id, u, v, button) then return true end
            if button ~= "LeftButton" or MapPins.selected == nil or info == nil then return false end
            local entry = MapPins.selected
            if MapPins.SupportsPatrol(entry) and MapPins.patrolMode then
                if info.key ~= nil and entry.art ~= info.key then return false end
                MapPins.AddPatrolPoint(u, v)
                return true
            end
            if not IsShiftKeyDown() then return false end
            MapPins.SetActivePos(entry, u, v)
            return true
        end,
        onZonePinClick = function(entry, button)
            if button ~= "RightButton" or entry == nil then return false end
            AzerothCompendium:HideGameTooltip()
            MapPins.patrolPoint = nil
            MapPins.patrolMode = false
            MapPins.patrolPreview = false
            MapPins.selected = entry
            MapPins.DebugRefresh()
            if AzerothCompendiumAPI ~= nil and AzerothCompendiumAPI.RefreshInstanceMap ~= nil then AzerothCompendiumAPI.RefreshInstanceMap() end
            return true
        end,
        onZoneCanvasClick = function(mapID, u, v, button)
            if button ~= "LeftButton" or not IsShiftKeyDown() or MapPins.selected == nil or mapID == nil then return false end
            local entry = MapPins.selected
            MapPins.Edit(entry, mapID, u, v)
            return true
        end,
        getPinAlpha = function(row)
            local entry = row ~= nil and row.debugEntry or nil
            if entry == nil then return 1 end
            if entry.deleted then return 0.25 end
            if MapPins.selected ~= nil and MapPins.selected ~= entry then return 0.5 end
            return 1
        end,
        getPatrolDebug = function()
            return MapPins.selected, MapPins.patrolPoint, not MapPins.patrolPreview, MapPins.patrolMode == true
        end,
        onPatrolPointClick = function(index, button, entry)
            MapPins.OnPatrolPointClick(index, button, entry)
        end,
    })
end

function MapPins.CreateDebugUI()
    MapPins.RegisterWorldMapDebugHook()
    local view = compendium ~= nil and compendium.mapView or nil
    if view ~= nil and view.debugText == nil then
        local overlay = CreateFrame("Frame", nil, view)
        overlay:SetAllPoints(view)
        overlay:SetFrameLevel(view:GetFrameLevel() + 5)
        view.debugText = overlay:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
        view.debugText:SetPoint("BOTTOMRIGHT", view, "BOTTOMRIGHT", -8, 8)
    end
    if compendium ~= nil and not compendium.debugVisibilityHooked then
        compendium.debugVisibilityHooked = true
        compendium:HookScript("OnShow", function() if MapPins.debug then MapPins.DebugRefresh() end end)
        compendium:HookScript("OnHide", function() if MapPins.debug then MapPins.DebugRefresh() end end)
    end
    if MapPins.editor ~= nil then return end
    local cursor = CreateFrame("Frame", nil, UIParent)
    cursor:SetFrameStrata("TOOLTIP")
    cursor:SetSize(1, 1)
    cursor:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", 0, 0)
    cursor.text = cursor:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    cursor.text:SetJustifyH("LEFT")
    local font, size = cursor.text:GetFont()
    if font ~= nil then cursor.text:SetFont(font, size, "OUTLINE") end
    cursor:SetScript("OnUpdate", AzerothCompendium.Profile("compendium MapPinCursor OnUpdate", function()
        if (MapPins.editor ~= nil and MapPins.editor:IsShown() and MapPins.editor:IsMouseOver()) or (MapPins.output ~= nil and MapPins.output:IsShown() and MapPins.output:IsMouseOver()) or (MapPins.iconPicker ~= nil and MapPins.iconPicker:IsShown() and MapPins.iconPicker:IsMouseOver()) or (MapPins.questPicker ~= nil and MapPins.questPicker:IsShown() and MapPins.questPicker:IsMouseOver()) or (MapPins.itemPicker ~= nil and MapPins.itemPicker:IsShown() and MapPins.itemPicker:IsMouseOver()) or (MapPins.npcPicker ~= nil and MapPins.npcPicker:IsShown() and MapPins.npcPicker:IsMouseOver()) or (AzerothCompendium.InstanceRouteDebug ~= nil and AzerothCompendium.InstanceRouteDebug:IsMouseOver()) then
            cursor.text:Hide()
            return
        end
        local target = MapPins.GetDebugTarget()
        local frame = target ~= nil and target.frame or nil
        if target == nil or target.art == nil or frame == nil or not frame:IsVisible() then
            cursor.text:Hide()
            return
        end

        local left, top = frame:GetLeft(), frame:GetTop()
        local w, h = frame:GetWidth(), frame:GetHeight()
        local scale = frame:GetEffectiveScale()
        if left == nil or top == nil or w == nil or w <= 0 or h == nil or h <= 0 or scale == nil or scale <= 0 then
            cursor.text:Hide()
            return
        end

        local cx, cy = GetCursorPosition()
        local fx, fy = cx / scale, cy / scale
        local x, y = (fx - left) / w, (top - fy) / h
        if x < 0 or x > 1 or y < 0 or y > 1 then
            cursor.text:Hide()
            return
        end

        local uiScale = UIParent:GetEffectiveScale()
        local ux, uy = cx / uiScale, cy / uiScale
        local header = target.name ~= nil and target.name ~= "" and format("Map ID: %d (%s)", target.art, target.name) or format("Map ID: %d", target.art)
        if target.stitched then header = header .. " [disable One Map stitch]" end
        local drawLine = ""
        if AzerothCompendium.InstanceRouteDebug ~= nil and AzerothCompendium.InstanceRouteDebug:IsDrawing() then
            drawLine = AzerothCompendium.InstanceRouteDebug:GetCursorHint(target.art) or ""
        elseif MapPins.patrolMode and MapPins.SupportsPatrol(MapPins.selected) and target.art == MapPins.selected.art then
            local canClose = type(MapPins.selected.path) == "table" and #MapPins.selected.path >= 3 and MapPins.selected.loop ~= true
            drawLine = canClose and "\n|cff40ff70[DRAW PATH]|r Click: add pt | Pt 1: loop" or "\n|cff40ff70[DRAW PATH]|r Left-click: add point"
        end
        cursor.text:SetText(format("%s\n%.3f, %.3f%s", header, x, y, drawLine))
        cursor.text:ClearAllPoints()
        cursor.text:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", ux + 18, uy - 8)
        cursor.text:Show()
    end))

    MapPins.cursor = cursor
    local editor = CreateFrame("Frame", "AzerothCompendiumMapPinEditor", UIParent)
    editor:SetSize(312, 348)
    editor:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", 16, 250)
    editor:SetFrameStrata("DIALOG")
    editor:SetFrameLevel(120)
    editor:EnableMouse(true)
    editor:SetMovable(true)
    editor:SetClampedToScreen(true)
    editor:RegisterForDrag("LeftButton")
    editor:SetScript("OnDragStart", editor.StartMoving)
    editor:SetScript("OnDragStop", editor.StopMovingOrSizing)
    MapPins.ApplyPanelStyle(editor)
    editor.title = editor:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    editor.title:SetPoint("TOPLEFT", editor, "TOPLEFT", 10, -7)
    editor.title:SetPoint("RIGHT", editor, "RIGHT", -28, 0)
    editor.title:SetJustifyH("LEFT")
    editor.title:SetWordWrap(false)
    editor.title:SetTextColor(1, 0.86, 0.4)
    editor.close = MapPins.CreateButton(editor, "x", 20, function()
        MapPins.selected = nil
        MapPins.patrolPoint = nil
        MapPins.patrolMode = false
        MapPins.patrolPreview = false
        MapPins.HidePickers()
        if compendium ~= nil and compendium.mapView ~= nil then
            MapPins.Update(compendium.mapView)
        else
            MapPins.DebugRefresh()
        end
        if AzerothCompendiumAPI ~= nil and AzerothCompendiumAPI.RefreshInstanceMap ~= nil then AzerothCompendiumAPI.RefreshInstanceMap() end
    end)
    editor.close:SetSize(20, 18)
    editor.close:SetPoint("TOPRIGHT", editor, "TOPRIGHT", -4, -3)
    editor.x = MapPins.CreateInput(editor, "X", 10, -34, function(entry, value)
        local _, cy = MapPins.GetActivePos(entry)
        MapPins.SetActivePos(entry, value, cy)
    end)
    editor.y = MapPins.CreateInput(editor, "Y", 156, -34, function(entry, value)
        local cx = MapPins.GetActivePos(entry)
        MapPins.SetActivePos(entry, cx, value)
    end)
    editor.map = MapPins.CreateButton(editor, "", 292, function(sel) if MapPins.selected ~= nil then MapPins.ShowMapMenu(sel, MapPins.selected) end end)
    editor.map:SetPoint("TOPLEFT", editor, "TOPLEFT", 10, -58)
    for index, step in ipairs({0.1, 0.01, 0.001}) do
        local left = 10 + (index - 1) * 98
        local label = editor:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
        label:SetPoint("TOPLEFT", editor, "TOPLEFT", left, -86)
        label:SetText(tostring(step))
        for _, def in ipairs({{"^", 28, -102, 0, -1}, {"<", 0, -124, -1, 0}, {">", 56, -124, 1, 0}, {"v", 28, -146, 0, 1}}) do
            local button = MapPins.CreateButton(editor, def[1], 26, function()
                local entry = MapPins.selected
                if entry ~= nil then
                    local cx, cy = MapPins.GetActivePos(entry)
                    MapPins.SetActivePos(entry, cx + def[4] * step, cy + def[5] * step)
                end
            end)

            button:SetPoint("TOPLEFT", editor, "TOPLEFT", left + def[2], def[3])
        end
    end

    editor.reset = MapPins.CreateButton(editor, "Reset", 64, function()
        local entry = MapPins.selected
        if entry == nil then return end
        local level = MapPins.FindLevel(GetInstanceMaps(), entry.orig[1])
        MapPins.Reset(entry)
        if level ~= nil and compendium ~= nil and compendium:IsShown() then SelectMapLevel(level) end
    end)

    editor.reset:SetPoint("TOPLEFT", editor, "TOPLEFT", 10, -172)
    editor.delete = MapPins.CreateButton(editor, "Delete", 64, function() if MapPins.selected ~= nil then MapPins.Delete(MapPins.selected) end end)
    editor.delete:SetPoint("LEFT", editor.reset, "RIGHT", 6, 0)
    editor.up = MapPins.CreateButton(editor, "Up", 64, function()
        local entry = MapPins.selected
        if entry == nil or entry[1] ~= "level" then return end
        if entry[5] == true then
            entry[5] = nil
        else
            entry[5] = true
        end

        MapPins.Edit(entry, entry.art, entry[2], entry[3])
    end)

    editor.up:SetPoint("LEFT", editor.delete, "RIGHT", 6, 0)
    editor.pair = MapPins.CreateButton(editor, "Pair: Auto", 82, function(sel)
        local entry = MapPins.selected
        if entry ~= nil and entry[1] == "level" then MapPins.ShowPairMenu(sel, entry) end
    end)
    editor.pair:SetPoint("LEFT", editor.up, "RIGHT", 6, 0)
    editor.arg = MapPins.CreateButton(editor, "", 292, function(sel) if MapPins.selected ~= nil then MapPins.ShowArgMenu(sel, MapPins.selected) end end)
    editor.arg:SetPoint("TOPLEFT", editor, "TOPLEFT", 10, -198)
    editor.texts = {
        icon = MapPins.CreateTextInput(editor, "Icon", -224, function(entry, value) MapPins.SetArg(entry, tonumber(value) or value) end),
        label = MapPins.CreateTextInput(editor, "Text", -248, function(entry, value) MapPins.SetText(entry, "label", value) end),
        tip = MapPins.CreateTextInput(editor, "Tooltip", -272, function(entry, value) MapPins.SetText(entry, "tip", value) end),
        quest = MapPins.CreateTextInput(editor, "Quest", -296, function(entry, value)
            entry.quest = MapPins.ParseQuestArg(value)
            MapPins.Edit(entry, entry.art, entry[2], entry[3])
        end),
        hint = MapPins.CreateTextInput(editor, "Hint", -224, function(entry, value) MapPins.SetText(entry, "hint", value) end),
        itemId = MapPins.CreateTextInput(editor, "Item ID", -224, function(entry, value) MapPins.SetArg(entry, value) end),
    }
    editor.texts.icon:SetWidth(180)
    editor.iconPreview = editor:CreateTexture(nil, "ARTWORK")
    editor.iconPreview:SetSize(20, 20)
    editor.iconPreview:SetPoint("LEFT", editor.texts.icon, "RIGHT", 6, 0)
    editor.iconPreview:Hide()
    editor.texts.quest:SetWidth(154)
    editor.questPick = MapPins.CreateButton(editor, "Pick", 46, function(sel)
        if MapPins.selected ~= nil then MapPins.ShowQuestPicker(sel, MapPins.selected) end
    end)
    editor.questPick:SetPoint("LEFT", editor.texts.quest, "RIGHT", 6, 0)
    editor.questPick:Hide()

    local patrol = CreateFrame("Frame", nil, editor)
    patrol:SetSize(292, 92)
    patrol:SetPoint("TOPLEFT", editor, "TOPLEFT", 10, -224)
    patrol.div = patrol:CreateTexture(nil, "ARTWORK")
    patrol.div:SetPoint("TOPLEFT", patrol, "TOPLEFT", 0, 0)
    patrol.div:SetPoint("TOPRIGHT", patrol, "TOPRIGHT", 0, 0)
    patrol.div:SetHeight(1)
    patrol.div:SetColorTexture(0.48, 0.41, 0.27, 0.55)
    patrol.status = patrol:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    patrol.status:SetPoint("TOPLEFT", patrol, "TOPLEFT", 0, -6)
    patrol.status:SetWidth(292)
    patrol.status:SetJustifyH("LEFT")
    patrol.status:SetWordWrap(false)
    patrol.editBtn = MapPins.CreateButton(patrol, "Draw Path", 84, function()
        MapPins.patrolMode = not MapPins.patrolMode
        if MapPins.patrolMode then MapPins.patrolPreview = false end
        if compendium ~= nil and compendium.mapView ~= nil then MapPins.Update(compendium.mapView) else MapPins.DebugRefresh() end
        if AzerothCompendiumAPI ~= nil and AzerothCompendiumAPI.RefreshInstanceMap ~= nil then AzerothCompendiumAPI.RefreshInstanceMap() end
    end)
    patrol.editBtn:SetPoint("TOPLEFT", patrol, "TOPLEFT", 0, -22)
    patrol.addBtn = MapPins.CreateButton(patrol, "+ Pt", 48, function() MapPins.AddPatrolPoint() end)
    patrol.addBtn:SetPoint("LEFT", patrol.editBtn, "RIGHT", 4, 0)
    patrol.delBtn = MapPins.CreateButton(patrol, "- Pt", 48, function() MapPins.RemovePatrolPoint() end)
    patrol.delBtn:SetPoint("LEFT", patrol.addBtn, "RIGHT", 4, 0)
    patrol.clearBtn = MapPins.CreateButton(patrol, "Clear", 52, MapPins.ClearPatrol)
    patrol.clearBtn:SetPoint("LEFT", patrol.delBtn, "RIGHT", 4, 0)
    patrol.pinBtn = MapPins.CreateButton(patrol, "Pin", 44, function()
        MapPins.patrolPoint = nil
        if compendium ~= nil and compendium.mapView ~= nil then MapPins.Update(compendium.mapView) else MapPins.DebugRefresh() end
        if AzerothCompendiumAPI ~= nil and AzerothCompendiumAPI.RefreshInstanceMap ~= nil then AzerothCompendiumAPI.RefreshInstanceMap() end
    end)
    patrol.pinBtn:SetPoint("LEFT", patrol.clearBtn, "RIGHT", 4, 0)
    patrol.loopBtn = MapPins.CreateButton(patrol, "Ping-Pong", 84, function()
        local entry = MapPins.selected
        if not MapPins.SupportsPatrol(entry) then return end
        entry.loop = entry.loop ~= true or nil
        MapPins.Edit(entry, entry.art, entry[2], entry[3])
    end)
    patrol.loopBtn:SetPoint("TOPLEFT", patrol, "TOPLEFT", 0, -48)
    patrol.spdLabel = patrol:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    patrol.spdLabel:SetPoint("LEFT", patrol.loopBtn, "RIGHT", 8, 0)
    patrol.spdLabel:SetText("Spd")
    patrol.speed = CreateTemplated("EditBox", nil, patrol, {"InputBoxTemplate"})
    patrol.speed:SetSize(48, 18)
    patrol.speed:SetPoint("LEFT", patrol.spdLabel, "RIGHT", 6, 0)
    patrol.speed:SetAutoFocus(false)
    if patrol.speed:GetFontObject() == nil then patrol.speed:SetFontObject(ChatFontNormal) end
    patrol.speed:SetScript("OnEnterPressed", function(sel)
        local val = tonumber(sel:GetText():gsub(",", "."))
        sel:ClearFocus()
        local entry = MapPins.selected
        if MapPins.SupportsPatrol(entry) and val ~= nil and val >= 0.002 and val <= 0.5 then
            entry.speed = floor(val * 1000 + 0.5) / 1000
            MapPins.Edit(entry, entry.art, entry[2], entry[3])
        else
            MapPins.DebugRefresh()
        end
    end)
    patrol.speed:SetScript("OnEscapePressed", function(sel)
        sel:ClearFocus()
        MapPins.DebugRefresh()
    end)
    patrol.previewBtn = MapPins.CreateButton(patrol, "Preview", 86, function()
        MapPins.patrolPreview = not MapPins.patrolPreview
        if compendium ~= nil and compendium.mapView ~= nil then MapPins.Update(compendium.mapView) else MapPins.DebugRefresh() end
        if AzerothCompendiumAPI ~= nil and AzerothCompendiumAPI.RefreshInstanceMap ~= nil then AzerothCompendiumAPI.RefreshInstanceMap() end
    end)
    patrol.previewBtn:SetPoint("LEFT", patrol.speed, "RIGHT", 8, 0)
    patrol.hint = patrol:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    patrol.hint:SetPoint("TOPLEFT", patrol, "TOPLEFT", 0, -74)
    patrol.hint:SetWidth(292)
    patrol.hint:SetJustifyH("LEFT")
    patrol.hint:SetWordWrap(false)
    patrol.hint:SetText("Draw Path: click pts | Shift+Click: move | R-Click: del")
    patrol:Hide()
    editor.patrol = patrol
    MapPins.editor = editor

    local output = CreateFrame("Frame", "AzerothCompendiumMapPinDebug", UIParent)
    output:SetSize(960, 236)
    output:SetPoint("BOTTOM", UIParent, "BOTTOM", 0, 8)
    output:SetFrameStrata("DIALOG")
    output:SetFrameLevel(110)
    output:SetClampedToScreen(true)
    output:EnableMouse(true)
    output:SetMovable(true)
    output:RegisterForDrag("LeftButton")
    output:SetScript("OnDragStart", output.StartMoving)
    output:SetScript("OnDragStop", output.StopMovingOrSizing)
    MapPins.ApplyPanelStyle(output)
    output.title = output:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    output.title:SetPoint("TOPLEFT", output, "TOPLEFT", 10, -6)
    output.title:SetTextColor(1, 0.86, 0.4)
    output.divider = output:CreateTexture(nil, "ARTWORK")
    output.divider:SetPoint("TOPRIGHT", output, "TOPRIGHT", -300, -26)
    output.divider:SetPoint("BOTTOMRIGHT", output, "BOTTOMRIGHT", -300, 62)
    output.divider:SetWidth(1)
    output.divider:SetColorTexture(0.48, 0.41, 0.27, 0.55)
    output.scroll = CreateTemplated("ScrollFrame", nil, output, {"UIPanelScrollFrameTemplate"})
    output.scroll:SetPoint("TOPLEFT", output, "TOPLEFT", 10, -32)
    output.scroll:SetPoint("BOTTOMRIGHT", output, "BOTTOMRIGHT", -326, 64)
    output.openTitle = output:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    output.openTitle:SetPoint("TOPRIGHT", output, "TOPRIGHT", -10, -6)
    output.openTitle:SetWidth(282)
    output.openTitle:SetJustifyH("LEFT")
    output.openTitle:SetTextColor(1, 0.86, 0.4)
    output.openScroll = CreateTemplated("ScrollFrame", nil, output, {"UIPanelScrollFrameTemplate"})
    output.openScroll:SetPoint("TOPLEFT", output.divider, "TOPRIGHT", 8, -6)
    output.openScroll:SetPoint("BOTTOMRIGHT", output, "BOTTOMRIGHT", -28, 64)
    output.openChild = CreateFrame("Frame", nil, output.openScroll)
    output.openChild:SetSize(256, 10)
    output.open = output.openChild:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    output.open:SetPoint("TOPLEFT", output.openChild, "TOPLEFT", 0, 0)
    output.open:SetWidth(256)
    output.open:SetJustifyH("LEFT")
    output.openScroll:SetScrollChild(output.openChild)
    output.edit = CreateFrame("EditBox", nil, output.scroll)
    output.edit:SetMultiLine(true)
    output.edit:SetAutoFocus(false)
    output.edit:SetMaxLetters(0)
    output.edit:SetFontObject(ChatFontNormal)
    output.edit:SetWidth(616)
    output.edit:SetScript("OnEscapePressed", function(sel) sel:ClearFocus() end)
    MapPins.MakeReadOnly(output.edit)
    output.scroll:SetScrollChild(output.edit)
    output.scroll:EnableMouse(true)
    output.scroll:SetScript("OnMouseDown", function() output.edit:SetFocus() end)

    output.toolbarLine = output:CreateTexture(nil, "ARTWORK")
    output.toolbarLine:SetPoint("BOTTOMLEFT", output, "BOTTOMLEFT", 1, 60)
    output.toolbarLine:SetPoint("BOTTOMRIGHT", output, "BOTTOMRIGHT", -1, 60)
    output.toolbarLine:SetHeight(1)
    output.toolbarLine:SetColorTexture(0.48, 0.41, 0.27, 0.5)

    output.addButtons = {}
    local lastAdd = nil
    for _, def in ipairs({{"+ Entrance", 82, "entrance", nil, true}, {"+ Boss", 60, "boss", nil, true}, {"+ NPC", 56, "npc", nil, false}, {"+ Quest item", 92, "item", nil, false}, {"+ Objective", 86, "objective", nil, false}, {"+ Marker", 68, "marker", nil, false}, {"+ Quest start", 92, "queststart", nil, false}, {"+ Quest end", 82, "questend", nil, false}, {"+ Level up", 80, "level", true, true}, {"+ Level down", 92, "level", nil, true}}) do
        local button = MapPins.CreateButton(output, def[1], def[2], function() MapPins.Add(def[3], def[4]) end)
        button.instanceOnly = def[5] == true
        if lastAdd == nil then
            button:SetPoint("BOTTOMLEFT", output, "BOTTOMLEFT", 10, 34)
        else
            button:SetPoint("LEFT", lastAdd, "RIGHT", 6, 0)
        end
        tinsert(output.addButtons, button)
        lastAdd = button
    end

    output.select = MapPins.CreateButton(output, "Select all", 86, function()
        output.edit:SetFocus()
        output.edit:HighlightText()
    end)
    output.select:SetPoint("BOTTOMLEFT", output, "BOTTOMLEFT", 10, 8)
    output.reset = MapPins.CreateButton(output, "Reset all", 86, function()
        for index = #MapPins.entries, 1, -1 do
            local entry = MapPins.entries[index]
            if entry.added then
                MapPins.Remove(AzerothCompendium.INSTANCEMAPPINS[entry.art], entry)
                tremove(MapPins.entries, index)
            elseif MapPins.IsChanged(entry) then
                entry[4] = entry.orig[4]
                entry[5] = entry.orig[5] or nil
                entry.path = MapPins.ClonePath(entry.origPath)
                entry.loop = entry.origLoop == true or nil
                entry.speed = entry.origSpeed
                entry.quest = MapPins.CloneQuest(entry.origQuest)
                MapPins.CopyTexts(entry.origText or {}, entry)
                entry.deleted = nil
                MapPins.Place(entry, entry.orig[1], entry.orig[2], entry.orig[3])
            end
        end

        ACOTAB["MAPPINEDITS"] = {}
        ACOTAB["MAPPINADDS"] = {}
        if AzerothCompendium.InvalidateInstanceLevelPairs ~= nil then AzerothCompendium:InvalidateInstanceLevelPairs() end
        if AzerothCompendium.InstanceRouteDebug ~= nil then AzerothCompendium.InstanceRouteDebug:ResetAll(MapPins.GetRouteHost()) end
        MapPins.selected = nil
        MapPins.patrolPoint = nil
        MapPins.patrolMode = false
        MapPins.patrolPreview = false
        MapPins.HidePickers()
        if compendium ~= nil and compendium.mapView ~= nil then
            MapPins.Update(compendium.mapView)
        else
            MapPins.DebugRefresh()
        end
        if AzerothCompendiumAPI ~= nil and AzerothCompendiumAPI.RefreshInstanceMap ~= nil then AzerothCompendiumAPI.RefreshInstanceMap() end
    end)
    output.reset:SetPoint("LEFT", output.select, "RIGHT", 6, 0)
    output.help = MapPins.CreateButton(output, "Help", 60, function() AzerothCompendium:PrintMapPinDebugHelp() end)
    output.help:SetPoint("LEFT", output.reset, "RIGHT", 6, 0)
    output.addRoute = MapPins.CreateButton(output, "Routes", 86, function()
        if AzerothCompendium.InstanceRouteDebug == nil then return end
        MapPins.patrolMode = false
        AzerothCompendium.InstanceRouteDebug:Open(MapPins.GetRouteHost(), false)
    end)
    output.addRoute:SetPoint("LEFT", output.help, "RIGHT", 6, 0)
    output.close = MapPins.CreateButton(output, "Close", 72, function() AzerothCompendium:ToggleMapPinDebug() end)
    output.close:SetPoint("BOTTOMRIGHT", output, "BOTTOMRIGHT", -10, 8)
    MapPins.output = output
end

function MapPins.GetRouteHost()
    if MapPins.routeHost == nil then
        MapPins.routeHost = {
            getTarget = function()
                local target = MapPins.GetDebugTarget()
                if target == nil or target.inst == nil then return nil end
                return {
                    instanceID = target.inst.id,
                    instanceName = AzerothCompendium:GetInstanceName(target.inst),
                    art = target.art,
                    frame = target.frame,
                    levels = target.levels,
                }
            end,
            switchFloor = function(destArt)
                local target = MapPins.GetDebugTarget()
                if target ~= nil and target.kind == "worldmap_instance" then
                    if AzerothCompendiumAPI ~= nil and AzerothCompendiumAPI.SelectWorldMapInstanceLevel ~= nil then
                        AzerothCompendiumAPI.SelectWorldMapInstanceLevel(destArt)
                    end
                    return
                end
                local level = MapPins.FindLevel(GetInstanceMaps(), destArt)
                if level ~= nil then SelectMapLevel(level) end
            end,
            getBossName = function(npcID) return MapPins.GetNpcName(npcID) or tostring(npcID) end,
            getLevelName = function(artID)
                local maps = GetInstanceMaps()
                local idx = MapPins.FindLevel(maps, artID)
                if idx ~= nil then return GetMapLevelLabel(maps, idx) end
                return tostring(artID)
            end,
            getSavedStore = function()
                ACOTAB = ACOTAB or {}
                return ACOTAB
            end,
            onChanged = function()
                if compendium ~= nil and compendium.mapView ~= nil then
                    MapPins.Update(compendium.mapView)
                else
                    MapPins.DebugRefresh()
                end
                if AzerothCompendiumAPI ~= nil and AzerothCompendiumAPI.RefreshInstanceMap ~= nil then AzerothCompendiumAPI.RefreshInstanceMap() end
            end,
        }
    end
    return MapPins.routeHost
end

function MapPins.GetVersionHeader()
    local version, build, _, toc = GetBuildInfo()
    local clientFlavor = "Retail"
    if type(toc) == "number" then
        if toc >= 50000 and toc < 60000 then
            clientFlavor = "Mists"
        elseif toc >= 40000 and toc < 50000 then
            clientFlavor = "Cataclysm"
        elseif toc >= 30000 and toc < 40000 then
            clientFlavor = "Wrath"
        elseif toc >= 20000 and toc < 30000 then
            clientFlavor = "TBC"
        elseif toc >= 16000 and toc < 20000 then
            clientFlavor = "WoW Forever"
        elseif toc >= 11000 and toc < 16000 then
            clientFlavor = "Classic Era"
        end
    end

    local client = version or ""
    if build ~= nil and build ~= "" then client = client ~= "" and (client .. "." .. tostring(build)) or tostring(build) end
    if toc ~= nil then client = client ~= "" and format("%s, toc %d", client, toc) or format("toc %d", toc) end
    local text = client ~= "" and format("-- %s (%s)", clientFlavor, client) or format("-- %s", clientFlavor)
    local selectedFlavor = AzerothCompendium.GetFlavor ~= nil and AzerothCompendium:GetFlavor() or nil
    if selectedFlavor ~= nil and selectedFlavor ~= "" then text = text .. " | view: " .. tostring(selectedFlavor) end
    local addonVer = AzerothCompendium.GetAddonVersion ~= nil and AzerothCompendium:GetAddonVersion() or nil
    if addonVer ~= nil and addonVer ~= "" then text = text .. " | AzerothCompendium v" .. tostring(addonVer) end

    return text
end

function MapPins.DebugRefresh()
    if not MapPins.debug then
        if MapPins.editor ~= nil then
            MapPins.editor:Hide()
            MapPins.output:Hide()
            MapPins.cursor:Hide()
            MapPins.HidePickers()
            if compendium ~= nil and compendium.mapView ~= nil and compendium.mapView.debugText ~= nil then compendium.mapView.debugText:Hide() end
        end
        return
    end

    MapPins.Init()
    MapPins.CreateDebugUI()
    local compShown = compendium ~= nil and compendium:IsShown()
    local wmShown = WorldMapFrame ~= nil and WorldMapFrame:IsShown()
    if not compShown and not wmShown then
        MapPins.editor:Hide()
        MapPins.output:Hide()
        MapPins.cursor:Hide()
        MapPins.HidePickers()
        return
    end

    local target = MapPins.GetDebugTarget()
    local isZoneTarget = target ~= nil and target.kind == "worldmap_zone"
    local view = compendium ~= nil and compendium.mapView or nil
    local counts, open = MapPins.GetOpen()
    if view ~= nil and view.debugText ~= nil then
        view.debugText:GetParent():SetFrameLevel((view.pinTopLevel or view:GetFrameLevel()) + 2)
        view.debugText:SetText(view.info and format("Map ID: %d (%d unplaced)", view.info.id, counts[view.info.id] or 0) or "")
        view.debugText:SetShown(compShown and view:IsShown())
    end
    MapPins.cursor:Show()
    MapPins.output.openTitle:SetText(format("Unfinished maps (%d)", #open))
    MapPins.output.open:SetText(table.concat(open, "\n"))
    MapPins.output.openChild:SetHeight(max(10, MapPins.output.open:GetStringHeight()))
    local lines = {}
    for _, entry in ipairs(MapPins.entries) do
        if MapPins.IsChanged(entry) and not (entry.unplaced and entry.deleted) then tinsert(lines, MapPins.FormatEntry(entry)) end
    end

    table.sort(lines)
    local routeLines = AzerothCompendium.InstanceRouteDebug ~= nil and AzerothCompendium.InstanceRouteDebug:FormatExportLines(MapPins.GetNpcName) or {}
    if #routeLines > 0 then
        if #lines > 0 then tinsert(lines, "") end
        tinsert(lines, "-- INSTANCEROUTES")
        for _, rline in ipairs(routeLines) do tinsert(lines, rline) end
    end
    local targetTag = target ~= nil and target.art ~= nil and format(" | Map %d%s", target.art, target.name and (" (" .. target.name .. ")") or "") or ""
    MapPins.output.title:SetText(format("Map pin corrections (%d)%s", #lines, targetTag))
    local outputText = #lines > 0 and (MapPins.GetVersionHeader() .. "\n" .. table.concat(lines, "\n")) or ""
    if not MapPins.output.edit:HasFocus() then MapPins.SetReadOnlyText(MapPins.output.edit, outputText) end
    for _, btn in ipairs(MapPins.output.addButtons or {}) do
        btn:SetEnabled(target ~= nil and (not isZoneTarget or not btn.instanceOnly))
    end
    if MapPins.output.addRoute ~= nil then
        local canRoute = target ~= nil and not isZoneTarget and target.inst ~= nil
        MapPins.output.addRoute:SetEnabled(canRoute)
        local hasExisting = canRoute and AzerothCompendium.InstanceRoute ~= nil and #(AzerothCompendium.InstanceRoute:GetRoutes(target.inst.id)) > 0
        MapPins.output.addRoute:SetText(hasExisting and "Edit Route" or "Add Route")
    end
    MapPins.output:Show()
    local entry = MapPins.selected
    if entry == nil then
        MapPins.editor:Hide()
        MapPins.HidePickers()
        return
    end
    if MapPins.questPicker ~= nil and MapPins.questPicker:IsShown() and MapPins.questPicker.entry ~= entry then
        MapPins.questPicker:Hide()
    end
    if MapPins.itemPicker ~= nil and MapPins.itemPicker:IsShown() and MapPins.itemPicker.entry ~= entry then
        MapPins.itemPicker:Hide()
    end
    if MapPins.npcPicker ~= nil and MapPins.npcPicker:IsShown() and MapPins.npcPicker.entry ~= entry then
        MapPins.npcPicker:Hide()
    end

    local isBoss = entry[1] == "boss"
    local isNpc = entry[1] == "npc"
    local canPatrol = isBoss or isNpc
    local isCustom = entry[1] == "marker" or entry[1] == "objective"
    if not canPatrol then
        MapPins.patrolPoint = nil
        MapPins.patrolMode = false
    elseif MapPins.patrolPoint ~= nil and (type(entry.path) ~= "table" or entry.path[MapPins.patrolPoint] == nil) then
        MapPins.patrolPoint = nil
    end

    local maps = target and target.levels or GetInstanceMaps() or {}
    local ptTag = (canPatrol and MapPins.patrolPoint ~= nil) and format(" [Pt %d]", MapPins.patrolPoint) or ""
    MapPins.editor.title:SetText(MapPins.GetEntryTitle(entry) .. ptTag)
    local ax, ay = MapPins.GetActivePos(entry)
    if not MapPins.editor.x:HasFocus() then MapPins.editor.x:SetText(format("%.3f", ax)) end
    if not MapPins.editor.y:HasFocus() then MapPins.editor.y:SetText(format("%.3f", ay)) end
    local levelIdx = MapPins.FindLevel(maps, entry.art)
    local mapInfo = levelIdx == nil and C_Map ~= nil and C_Map.GetMapInfo ~= nil and C_Map.GetMapInfo(entry.art) or nil
    local mapLabel = levelIdx ~= nil and GetMapLevelLabel(maps, levelIdx) or (mapInfo and mapInfo.name) or "Zone"
    MapPins.editor.map:SetText(format("Map: %s (%s)", mapLabel, tostring(entry.art)))
    MapPins.editor.arg:SetShown(entry[1] ~= "entrance")
    if isBoss then
        MapPins.editor.arg:SetText(format("Boss: %s (%d)", MapPins.GetNpcName(entry[4]) or "?", entry[4]))
    elseif isNpc then
        if type(entry[4]) == "number" and entry[4] > 0 then
            MapPins.editor.arg:SetText(format("NPC: %s (%d)", MapPins.GetNpcName(entry[4]) or "?", entry[4]))
        else
            MapPins.editor.arg:SetText("NPC: pick from list or enter ID")
        end
    elseif entry[1] == "item" then
        if type(entry[4]) == "number" and entry[4] > 0 then
            local icon = MapPins.GetItemIcon(entry[4])
            local prefix = icon ~= nil and format("|T%s:14:14:0:0:64:64:4:60:4:60|t ", tostring(icon)) or ""
            MapPins.editor.arg:SetText(format("Item: %s%s (%d)", prefix, MapPins.GetItemName(entry[4]), entry[4]))
        else
            MapPins.editor.arg:SetText("Item: pick from list or enter ID")
        end
    elseif entry[1] == "level" then
        MapPins.editor.arg:SetText(format("To: %s (%s)", GetMapLevelLabel(maps, MapPins.FindLevel(maps, entry[4])), tostring(entry[4])))
    elseif entry[1] == "queststart" or entry[1] == "questend" then
        MapPins.editor.arg:SetText(format("Quest: %s (%d)", AzerothCompendium:GetQuestNameByID(entry[4]), entry[4]))
    elseif isCustom then
        MapPins.editor.arg:SetText("Pick Icon")
    end

    local isQuest = entry[1] == "queststart" or entry[1] == "questend"
    local isItem = entry[1] == "item"
    local hintBox = MapPins.editor.texts.hint
    hintBox:ClearAllPoints()
    hintBox:SetPoint("TOPLEFT", MapPins.editor, "TOPLEFT", 66, isCustom and -320 or isItem and -248 or -224)
    for key, box in pairs(MapPins.editor.texts) do
        local shown = key == "hint" and (isBoss or isQuest or isNpc or isItem or isCustom) or key == "itemId" and isItem or (key ~= "hint" and key ~= "itemId") and isCustom
        box:SetShown(shown)
        box.label:SetShown(shown)
        if shown and not box:HasFocus() then
            local val = key == "icon" and entry[4] or key == "itemId" and (type(entry[4]) == "number" and entry[4] > 0 and entry[4] or "") or key == "quest" and MapPins.FormatQuestInput(entry.quest) or entry[key]
            box:SetText(tostring(val or ""))
        end
    end
    MapPins.editor.questPick:SetShown(isCustom)
    MapPins.editor.iconPreview:SetShown(isCustom)
    if isCustom then
        MapPins.SetIcon(MapPins.editor.iconPreview, entry[4])
        if MapPins.IsSquareIcon(entry[4]) then pcall(MapPins.editor.iconPreview.SetTexCoord, MapPins.editor.iconPreview, 0.07, 0.93, 0.07, 0.93) else pcall(MapPins.editor.iconPreview.SetTexCoord, MapPins.editor.iconPreview, 0, 1, 0, 1) end
    elseif MapPins.iconPicker ~= nil then
        MapPins.iconPicker:Hide()
    end

    local patrol = MapPins.editor.patrol
    patrol:ClearAllPoints()
    patrol:SetPoint("TOPLEFT", MapPins.editor, "TOPLEFT", 10, (isNpc or isBoss) and -248 or -224)
    patrol:SetShown(canPatrol)
    if canPatrol then
        local pts = type(entry.path) == "table" and #entry.path or 0
        local modeLabel = entry.loop == true and "Loop" or "Ping-Pong"
        local spd = tonumber(entry.speed) or 0.015
        local statusText = pts > 0 and format("Patrol: %d pts | %s | %.3f%s", pts, modeLabel, spd, MapPins.patrolPoint ~= nil and format(" | Pt %d", MapPins.patrolPoint) or "") or "Patrol: none"
        if MapPins.patrolMode then statusText = "|cff40ff70[DRAW]|r " .. statusText end
        patrol.status:SetText(statusText)
        patrol.editBtn:SetText(MapPins.patrolMode and "|cff40ff70Finish Path|r" or "Draw Path")
        patrol.hint:SetText(MapPins.patrolMode and "Click map: add pt | Click Pt 1: Loop | R-Click dot: del" or "Draw Path: click pts | Shift+Click: move | R-Click: del")
        patrol.delBtn:SetEnabled(pts > 0)
        patrol.clearBtn:SetEnabled(pts > 0)
        patrol.pinBtn:SetEnabled(MapPins.patrolPoint ~= nil)
        patrol.loopBtn:SetText(modeLabel)
        if not patrol.speed:HasFocus() then patrol.speed:SetText(format("%.3f", spd)) end
        patrol.previewBtn:SetText(MapPins.patrolPreview and "|cff40ff70Pause|r" or "Preview")
        patrol.previewBtn:SetEnabled(pts >= 2)
    end

    MapPins.editor:SetHeight(((isNpc or isBoss) and 346) or (isCustom and 348) or (isItem and 276) or (isQuest and 252) or (entry[1] == "entrance" and 202) or 226)
    MapPins.editor.up:SetShown(entry[1] == "level")
    MapPins.editor.up:SetText(entry[5] == true and "Up" or "Down")
    MapPins.editor.pair:SetShown(entry[1] == "level")
    if entry[1] == "level" then
        local autoLabel = AzerothCompendium.GetInstanceLevelPairLabel ~= nil and AzerothCompendium:GetInstanceLevelPairLabel(entry[2], entry[3]) or nil
        if type(entry.pair) == "string" and entry.pair ~= "" then
            MapPins.editor.pair:SetText("Pair: " .. entry.pair)
        elseif autoLabel ~= nil then
            MapPins.editor.pair:SetText(format("Pair: Auto (%s)", autoLabel))
        else
            MapPins.editor.pair:SetText("Pair: Auto")
        end
    end
    MapPins.editor.delete:SetEnabled(not entry.deleted)
    MapPins.editor:Show()
end

function AzerothCompendium:ToggleMapPinDebug()
    MapPins.debug = not MapPins.debug
    MapPins.selected = nil
    MapPins.patrolPoint = nil
    MapPins.patrolMode = false
    MapPins.patrolPreview = false
    MapPins.HidePickers()
    if AzerothCompendium.InstanceRouteDebug ~= nil then
        if MapPins.debug then
            AzerothCompendium.InstanceRouteDebug:LoadSaved(MapPins.GetRouteHost())
        else
            AzerothCompendium.InstanceRouteDebug:Close()
        end
    end
    AzerothCompendium:INFO(MapPins.debug and "Map pin debug enabled (/ac debug help)" or "Map pin debug disabled")
    if MapPins.debug then
        if WorldMapFrame ~= nil and WorldMapFrame:IsShown() then
            MapPins.Init()
            MapPins.CreateDebugUI()
            MapPins.DebugRefresh()
        else
            AzerothCompendium:OpenCompendium()
        end
    end
    if compendium ~= nil and compendium.mapView ~= nil then
        MapPins.Update(compendium.mapView)
    else
        MapPins.DebugRefresh()
    end
    if AzerothCompendiumAPI ~= nil and AzerothCompendiumAPI.RefreshInstanceMap ~= nil then AzerothCompendiumAPI.RefreshInstanceMap() end
end

function AzerothCompendium:PrintMapPinDebugHelp()
    for _, line in ipairs({"Map pin debug help:", "/ac debug - toggle the map pin editor (works on Compendium Map tab AND World Map — both instance overlays and normal outdoor zones), /ac debug help - show this help", "While enabled every pin is shown, including unplaced and deleted ones (deleted are faded)", "Cursor on the map: map ID, zone name and coordinates", "Right-click a pin: select it and open the editor (movable); Shift+Left-click map moves it", "Boss & NPC patrol path: select a boss or NPC -> click 'Draw Path' -> Left-click map to add waypoints; click point 1 to close as a Loop, or click 'Finish Path' when done; Right-click any dot to remove it; toggle Loop/Ping-Pong, Speed and Preview", "Dungeon routes: click 'Add Route' -> pick Run type (default 'Full Run') -> Left-click an Entrance pin to start, then Left-click map, Bosses, and Floor transitions (automatically switches floor); Right-click a dot or Undo to remove; click 'Finish Route' when done", "Editor X / Y: type a coordinate (0-1) and press Enter, Escape discards", "Editor Map button: move the pin to another map level (or current World Map zone)", "Editor arrows: move the pin (or selected patrol waypoint) by 0.1, 0.01 or 0.001", "Editor Reset: restore the shipped pin, Delete: remove the pin", "Toolbar: + Entrance / + Boss / + NPC / + Quest item / + Objective / + Marker / + Quest start / + Quest end / + Level up / + Level down (on outdoor World Map zones: NPC, Quest item, Objective, Marker, Quest start, Quest end)", "Objective & Marker pins: click 'Pick Icon' for the visual icon grid (or enter atlas, texture path or file ID), use Quest 'Pick' or enter one/multiple Quest IDs (e.g. 7029, 7041), plus Text, Tooltip and Hint", "Window below: changed pins as data rows, Select all then Ctrl+C to copy; Reset all discards saved edits, Close leaves debug mode",}) do
        AzerothCompendium:INFO(line)
    end
end

function AzerothCompendium:BringCompendiumToFront()
    local map = WorldMapFrame
    if map ~= nil and not compendium.mapHooked then
        compendium.mapHooked = true
        map:HookScript("OnHide", function() if compendium:GetFrameStrata() == "HIGH" then compendium:SetFrameStrata("MEDIUM") end end)
    end

    compendium:SetFrameStrata(map ~= nil and map:IsShown() and "HIGH" or "MEDIUM")
    compendium:Raise()
end

function AzerothCompendium:OpenCompendiumSettings()
    CreateJournal()
    listKind = "settings"
    SaveNavigationState()
    AzerothCompendium:BringCompendiumToFront()
    compendium:Show()
    UpdateKindTabs()
    RefreshCurrentView()
end

function AzerothCompendium:ResetCompendiumNavigation()
    local changed = false
    if AzerothCompendium:GetConfig("REMEMBERNAVIGATION", true) ~= true then
        ApplyKindNavigation("dashboard")
        changed = true
    end

    if compendium.kindTabs[listKind] and not AzerothCompendium:IsKindTabShown(listKind) then
        ApplyKindNavigation(AzerothCompendium:GetFirstShownKindTab())
        changed = true
    end

    if changed then SaveNavigationState() end

    return changed
end

function AzerothCompendium:ToggleCompendium()
    CreateJournal()
    if compendium:IsShown() then
        compendium:Hide()
        return
    end

    local navChanged = AzerothCompendium:ResetCompendiumNavigation()
    AzerothCompendium:BringCompendiumToFront()
    compendium:Show()
    if compendium.viewDirty ~= false or navChanged or AzerothCompendium.ModuleTabs[listKind] ~= nil then
        RefreshCurrentView()
    end
end

function AzerothCompendium:OpenCompendium()
    CreateJournal()
    if compendium:IsShown() then return end
    local navChanged = AzerothCompendium:ResetCompendiumNavigation()
    AzerothCompendium:BringCompendiumToFront()
    compendium:Show()
    if compendium.viewDirty ~= false or navChanged or AzerothCompendium.ModuleTabs[listKind] ~= nil then
        RefreshCurrentView()
    end
end

function AzerothCompendium:OpenInstanceQuests(instID, questID)
    local inst = AzerothCompendium:GetInstanceByID(instID)
    if inst == nil then return false end
    AzerothCompendium:OpenCompendium()
    compendium.overviewActive = false
    listKind, selectedInstance, selectedBoss, middleKind = inst.type == "raid" and "raid" or "dungeon", inst, nil, "quests"
    searchText = ""
    UpdateKindTabs()
    compendium.search:SetText("")
    RefreshCurrentView()
    SaveNavigationState()
    if questID and compendium.questTree and compendium.questTree.FocusQuest then compendium.questTree:FocusQuest(questID) end

    return true
end

function AzerothCompendium:OpenFaction(factionID)
    local vendor = AzerothCompendium:GetVendorByFactionID(factionID)
    if vendor == nil or not IsInstanceVisible(vendor) then return false end
    AzerothCompendium:HideGameTooltip()
    AzerothCompendium:OpenCompendium()
    compendium.overviewActive = false
    listKind, selectedInstance, selectedBoss, middleKind, detailKind = "faction", vendor, nil, "bosses", "loot"
    searchText = ""
    UpdateKindTabs()
    compendium.search:SetText("")
    RefreshCurrentView()
    SaveNavigationState()

    return true
end

function AzerothCompendium:OpenAttunementSteps(inst)
    local targetInst = inst or selectedInstance
    if targetInst == nil then return end
    local attunement = AzerothCompendium:GetAttunement(targetInst)
    AzerothCompendium:HideGameTooltip()
    middleKind = "quests"
    if searchText ~= "" then compendium.search:SetText("") end
    SaveNavigationState()
    RefreshBosses()
    if attunement and attunement.steps and #attunement.steps > 0 and compendium.questTree and compendium.questTree.FocusQuest then
        local target = attunement.steps[#attunement.steps]
        for _, step in ipairs(attunement.steps) do
            if not AzerothCompendium:IsAttunementStepDone(step) then
                target = step
                break
            end
        end
        if target then compendium.questTree:FocusQuest(target.id) end
    end
end

function MapPins.GetArt(key)
    if MapPins.artKeys == nil then
        MapPins.artKeys = {}
        for _, inst in ipairs(AzerothCompendium.INSTANCES or {}) do
            for _, info in ipairs(AzerothCompendium.INSTANCEMAPS and AzerothCompendium.INSTANCEMAPS[inst.id] or {}) do
                local name = strmatch(info.file, "([^\\]+)$")
                if name ~= nil and MapPins.artKeys[name] == nil then MapPins.artKeys[name] = {inst, info} end
            end
        end
    end

    local found = MapPins.artKeys[tostring(key)]
    if found == nil then return nil, nil end
    return found[1], found[2]
end

AzerothCompendiumAPI = AzerothCompendiumAPI or {}
AzerothCompendiumAPI.AddContentBorder = AddContentBorder
function AzerothCompendiumAPI.RegisterQuestItemProvider(key, provider)
    if key == nil or type(provider) ~= "function" then return false end
    MapPins.questItemProviders[key] = provider
    return true
end
function AzerothCompendiumAPI.ShowBossLoot(key, npcID)
    local inst = MapPins.GetArt(key)
    local boss = inst ~= nil and IsInstanceVisible(inst) and MapPins.FindBoss(npcID, inst) or nil
    if boss == nil then return false end
    AzerothCompendium:OpenCompendium()
    compendium.overviewActive = false
    if inst.type == "dungeon" and type(ACOTABPC) == "table" and ACOTABPC.ONLYRELEVANT == true then
        local level = UnitLevel("player")
        if inst.minLevel == nil or inst.maxLevel == nil or level < inst.minLevel or level > inst.maxLevel then
            ACOTABPC.ONLYRELEVANT = false
        end
    end

    if type(ACOTABPC) == "table" then
        if ACOTABPC.ONLYMAXLEVEL == true and not AzerothCompendium:IsMaxLevelInstance(inst) then ACOTABPC.ONLYMAXLEVEL = false end
        local continent = AzerothCompendium:GetSelectedContinent()
        if continent ~= nil and AzerothCompendium:GetInstanceContinent(inst) ~= continent then AzerothCompendium:SetSelectedContinent(nil) end
    end

    listKind = inst.type
    middleKind = "bosses"
    detailKind = "loot"
    selectedInstance = inst
    selectedBoss = boss
    mapInstance = inst
    mapLevel = MapPins.GetBossLevel(boss) or 1
    searchText = ""
    SaveNavigationState()
    UpdateKindTabs()
    SetSpecialMode(nil)
    if compendium.search:GetText() ~= "" then
        compendium.search:SetText("")
    else
        RefreshInstances()
    end

    for index, entry in ipairs(GetBossList()) do
        if entry == selectedBoss then compendium.bosses:ScrollToIndex(index) end
    end

    AzerothCompendium:BringCompendiumToFront()
    return true
end

function AzerothCompendium:OnHolidayEventsChanged()
    if compendium == nil then return end
    if not compendium:IsShown() then
        compendium.viewDirty = true
        return
    end

    AzerothCompendium:RefreshCompendium()
end

local loader = CreateFrame("Frame")
AzerothCompendium:RegisterEvent(loader, "PLAYER_LOGIN")
AzerothCompendium:RegisterEvent(loader, "PLAYER_LEVEL_UP")
AzerothCompendium:RegisterEvent(loader, "GET_ITEM_INFO_RECEIVED")
AzerothCompendium:RegisterEvent(loader, "QUEST_DATA_LOAD_RESULT")
AzerothCompendium:RegisterEvent(loader, "QUEST_LOG_UPDATE")
AzerothCompendium:RegisterEvent(loader, "QUEST_TURNED_IN")
AzerothCompendium:RegisterEvent(loader, "GROUP_ROSTER_UPDATE")
AzerothCompendium:RegisterEvent(loader, "UNIT_QUEST_LOG_CHANGED")
AzerothCompendium:RegisterEvent(loader, "GLOBAL_MOUSE_DOWN")
AzerothCompendium:RegisterEvent(loader, "LOOT_OPENED")
AzerothCompendium:RegisterEvent(loader, "START_LOOT_ROLL")
AzerothCompendium:RegisterEvent(loader, "CHAT_MSG_LOOT")
AzerothCompendium:RegisterEvent(loader, "PLAYER_TARGET_CHANGED")
AzerothCompendium:RegisterEvent(loader, "UPDATE_MOUSEOVER_UNIT")
AzerothCompendium:RegisterEvent(loader, "NAME_PLATE_UNIT_ADDED")
AzerothCompendium:RegisterEvent(loader, "UPDATE_FACTION")
AzerothCompendium:RegisterEvent(loader, "CURRENCY_DISPLAY_UPDATE")
AzerothCompendium:RegisterEvent(loader, "QUEST_ACCEPTED")
AzerothCompendium:RegisterEvent(loader, "QUEST_DETAIL")
AzerothCompendium:RegisterEvent(loader, "QUEST_PROGRESS")
AzerothCompendium:RegisterEvent(loader, "QUEST_COMPLETE")
AzerothCompendium:RegisterEvent(loader, "SKILL_LINES_CHANGED")
AzerothCompendium:RegisterEvent(loader, "BAG_UPDATE_DELAYED")
AzerothCompendium:RegisterEvent(loader, "BANKFRAME_OPENED")
AzerothCompendium:RegisterEvent(loader, "PLAYERBANKSLOTS_CHANGED")
AzerothCompendium:RegisterEvent(loader, "PLAYERBANKBAGSLOTS_CHANGED")
AzerothCompendium:RegisterEvent(loader, "PLAYERREAGENTBANKSLOTS_CHANGED")
AzerothCompendium:RegisterEvent(loader, "ACHIEVEMENT_EARNED")
AzerothCompendium:RegisterEvent(loader, "CRITERIA_UPDATE")
AzerothCompendium:RegisterEvent(loader, "TRANSMOG_COLLECTION_UPDATED")
AzerothCompendium:RegisterEvent(loader, "TRANSMOG_COLLECTION_SOURCE_ADDED")
AzerothCompendium:RegisterEvent(loader, "LEARNED_SPELL_IN_TAB")
AzerothCompendium:RegisterEvent(loader, "TRADE_SKILL_UPDATE")
AzerothCompendium:RegisterEvent(loader, "NEW_RECIPE_LEARNED")
loader:SetScript("OnEvent", AzerothCompendium.ProfileEvent("compendium OnEvent", function(sel, event, itemID, success)
    if event == "QUEST_ACCEPTED" then
        AzerothCompendium:MarkQuestSeen(success or itemID)
        return
    end

    if event == "QUEST_DETAIL" or event == "QUEST_PROGRESS" or event == "QUEST_COMPLETE" then
        if GetQuestID then AzerothCompendium:MarkQuestSeen(GetQuestID()) end
        return
    end

    if event == "PLAYER_TARGET_CHANGED" or event == "UPDATE_MOUSEOVER_UNIT" or event == "NAME_PLATE_UNIT_ADDED" then
        AzerothCompendium:MarkUnitSeen(event == "PLAYER_TARGET_CHANGED" and "target" or event == "UPDATE_MOUSEOVER_UNIT" and "mouseover" or itemID)
        return
    end

    if event == "LOOT_OPENED" then
        for slot = 1, GetNumLootItems and GetNumLootItems() or 0 do
            AzerothCompendium:MarkLootSeen(GetLootSlotLink(slot))
        end
        return
    end

    if event == "START_LOOT_ROLL" then
        if GetLootRollItemLink then AzerothCompendium:MarkLootSeen(GetLootRollItemLink(itemID)) end
        return
    end

    if event == "CHAT_MSG_LOOT" then
        AzerothCompendium:MarkLootMessageSeen(itemID)
        return
    end

    if event == "GET_ITEM_INFO_RECEIVED" then
        AzerothCompendium.ItemBrowser:ItemInfoReceived(itemID, success)
        SearchSuggest.ItemReceived(itemID)
        local classChanged = AzerothCompendium.ItemClassPending[itemID]
        local junkPending = AzerothCompendium.ItemJunkPending[itemID]
        local transmogPending = AzerothCompendium.ItemTransmogPending[itemID]
        AzerothCompendium.ItemClassPending[itemID] = nil
        AzerothCompendium.ItemJunkPending[itemID] = nil
        local junkResolved = false
        if junkPending then
            if not success then
                AzerothCompendium.PerfCache.junk[itemID] = false
            else
                junkResolved = AzerothCompendium:IsJunkItem(itemID)
            end
        end
        if transmogPending then AzerothCompendium:OnTransmogItemReceived(itemID, success) end
        if compendium == nil or not compendium:IsShown() then
            if compendium ~= nil and (classChanged or junkResolved or transmogPending) then compendium.viewDirty = true end
            return
        end
        if transmogPending then sel.transmogItemDirty = true end
        if junkResolved then sel.junkBossDirty = true end
        local loot = compendium.loot
        if success and loot and loot:IsShown() and loot.filterItems and loot.filterItems[itemID] then
            sel.lootItemDirty = true
            if classChanged and AzerothCompendium:IsClassFilterOn() or junkResolved or transmogPending and AzerothCompendium:IsHideCollectedTransmog() then sel.lootFilterRefreshPending = true end
        elseif listKind == "dashboard" or listKind == "allitems" or listKind == "wishlist" or listKind == "worldquestitems" then
            sel.viewItemDirty = true
        elseif (compendium.questTree and compendium.questTree:IsShown()) or (compendium.detailQuestTree and compendium.detailQuestTree:IsShown()) then
            sel.questItemDirty = true
        elseif compendium.mapView and compendium.mapView:IsShown() then
            sel.mapItemDirty = true
        elseif not transmogPending and not junkResolved then
            return
        end
    end
    if event == "GLOBAL_MOUSE_DOWN" then
        if compendium == nil or not compendium:IsShown() then return end
        if itemID == "LeftButton" then
            for _, popup in ipairs(compendium.autoClosePopups or {}) do
                if popup:IsShown() and not popup:IsMouseOver() and not popup.closeOwner:IsMouseOver() and not (popup.keepOpen and popup.keepOpen()) then popup:Hide() end
            end
        end

        local clicked = AzerothCompendium:GetMouseFocus()
        local focus = clicked
        while focus ~= nil and focus ~= compendium and focus.GetParent ~= nil and not (focus.IsForbidden and focus:IsForbidden()) do
            focus = focus:GetParent()
        end

        if focus == compendium then
            AzerothCompendium:BringCompendiumToFront()
        elseif clicked ~= nil and clicked ~= WorldFrame and compendium:GetFrameStrata() ~= "MEDIUM" and clicked.GetFrameStrata ~= nil then
            local strata = clicked:GetFrameStrata()
            if strata == "BACKGROUND" or strata == "LOW" or strata == "MEDIUM" or strata == "HIGH" then compendium:SetFrameStrata("MEDIUM") end
        end
        return
    end

    if event == "PLAYER_LEVEL_UP" then
        AzerothCompendium:InvalidateInstanceQuests()
        if compendium ~= nil and not compendium:IsShown() then
            compendium.viewDirty = true
            return
        end
        AzerothCompendium:After(0, function()
            AzerothCompendium:InvalidateInstanceQuests()
            if compendium == nil or not compendium:IsShown() then return end
            if listKind == "dungeon" then
                RefreshInstances()
                if compendium.filterDropdown and compendium.filterDropdown.Refresh then compendium.filterDropdown:Refresh() end
                if middleKind == "quests" and compendium.questTree ~= nil then compendium.questTree:SetGraph(GetQuestGraph()) end
            end
        end, "AzerothCompendium:RelevantLevel")
        return
    end

    if event == "PLAYER_LOGIN" then
        AzerothCompendium:RegisterTrainerSpellsPlaceholders()
        AzerothCompendium:RegisterNextInSlotPlaceholder()
        return
    end

    if event == "SKILL_LINES_CHANGED" then
        AzerothCompendium.professionCache = nil
        AzerothCompendium:InvalidateRecipeCache()
        AzerothCompendium:InvalidateInstanceQuests()
        if compendium ~= nil and not compendium:IsShown() then
            compendium.viewDirty = true
            return
        end
        if sel.skillRefreshPending or compendium == nil then return end
        sel.skillRefreshPending = true
        AzerothCompendium:After(0.25, function()
            sel.skillRefreshPending = false
            if compendium == nil or not compendium:IsShown() then return end
            AzerothCompendium:RefreshCompendium()
        end, "AzerothCompendium:Skills")
        return
    end

    if event == "CURRENCY_DISPLAY_UPDATE" then
        if compendium ~= nil and not compendium:IsShown() then
            compendium.viewDirty = true
            return
        end
        if sel.currencyRefreshPending or compendium == nil or listKind ~= "currencies" then return end
        sel.currencyRefreshPending = true
        AzerothCompendium:After(0.25, function()
            sel.currencyRefreshPending = false
            if compendium == nil or not compendium:IsShown() or listKind ~= "currencies" then return end
            RefreshInstances()
        end, "AzerothCompendium:Currencies")
        return
    end

    if event == "UPDATE_FACTION" then
        AzerothCompendium:InvalidateReputation()
        if compendium ~= nil and not compendium:IsShown() then
            compendium.viewDirty = true
            return
        end
        if sel.factionRefreshPending or compendium == nil or (listKind ~= "faction" and listKind ~= "dungeon" and listKind ~= "raid") then return end
        sel.factionRefreshPending = true
        AzerothCompendium:After(0.25, function()
            sel.factionRefreshPending = false
            if compendium == nil or not compendium:IsShown() then return end
            if listKind == "faction" then
                RefreshInstances()
            elseif listKind == "dungeon" or listKind == "raid" then
                RefreshBosses()
                if middleKind == "quests" and compendium.questTree ~= nil then compendium.questTree:Refresh() end
                if compendium.detailQuestTree ~= nil and compendium.detailQuestTree:IsShown() then compendium.detailQuestTree:Refresh() end
            end
        end, "AzerothCompendium:Reputation")
        return
    end

    if event == "BAG_UPDATE_DELAYED" or event == "BANKFRAME_OPENED" or event == "PLAYERBANKSLOTS_CHANGED" or event == "PLAYERBANKBAGSLOTS_CHANGED" or event == "PLAYERREAGENTBANKSLOTS_CHANGED" then
        AzerothCompendium:ScanBankItems()
        if compendium ~= nil and not compendium:IsShown() then
            if compendium.mapView ~= nil and compendium.mapView:IsShown() or middleKind == "quests" or middleKind == "bosses" then compendium.viewDirty = true end
            return
        end
        AzerothCompendium:RefreshMapPins()
        if middleKind == "quests" and compendium ~= nil and compendium.questTree ~= nil then
            compendium.questTree:SetGraph(GetQuestGraph())
        elseif middleKind == "bosses" and compendium ~= nil and (listKind == "dungeon" or listKind == "raid") and AzerothCompendium:GetAttunement(selectedInstance) ~= nil then
            RefreshBosses()
        end
        return
    end

    if event == "ACHIEVEMENT_EARNED" or event == "CRITERIA_UPDATE" or event == "TRANSMOG_COLLECTION_UPDATED" or event == "TRANSMOG_COLLECTION_SOURCE_ADDED" or event == "LEARNED_SPELL_IN_TAB" or event == "TRADE_SKILL_UPDATE" or event == "NEW_RECIPE_LEARNED" then
        if event == "TRANSMOG_COLLECTION_UPDATED" or event == "TRANSMOG_COLLECTION_SOURCE_ADDED" then
            AzerothCompendium:InvalidateTransmogCache()
        elseif event == "LEARNED_SPELL_IN_TAB" or event == "TRADE_SKILL_UPDATE" or event == "NEW_RECIPE_LEARNED" then
            AzerothCompendium:InvalidateRecipeCache()
        else
            AzerothCompendium:InvalidateAchievementState()
        end
        if compendium ~= nil and not compendium:IsShown() then
            compendium.viewDirty = true
            return
        end
        if sel.achievementRefreshPending or compendium == nil then return end
        sel.achievementRefreshPending = true
        AzerothCompendium:After(0, function()
            sel.achievementRefreshPending = false
            if compendium == nil or not compendium:IsShown() then return end
            if listKind == "dungeon" or listKind == "raid" then
                RefreshInstances()
            end
            if compendium.loot and compendium.loot:IsShown() and AzerothCompendium:IsHideCollectedTransmog() then
                RefreshDetail(true)
            end
        end, "AzerothCompendium:LegacyAchievements")
        return
    end

    if event == "QUEST_LOG_UPDATE" or event == "QUEST_TURNED_IN" or event == "GROUP_ROSTER_UPDATE" or event == "UNIT_QUEST_LOG_CHANGED" then
        if compendium ~= nil and not compendium:IsShown() then
            compendium.viewDirty = true
            return
        end
        if sel.questRefreshPending or compendium == nil then return end
        sel.questRefreshPending = true
        AzerothCompendium:After(0, function()
            sel.questRefreshPending = false
            if compendium == nil or not compendium:IsShown() then return end
            if listKind == "dashboard" then
                AzerothCompendium:RefreshDashboard()
                return
            end
            if listKind == "dungeon" then RefreshInstances() end
            if middleKind == "quests" and compendium.questTree then compendium.questTree:Refresh() end
            if compendium.detailQuestTree and compendium.detailQuestTree:IsShown() then compendium.detailQuestTree:Refresh() end
            AzerothCompendium:RefreshMapPins()
            if listKind == "worldquestitems" then RefreshWorldQuestItemsView() end
        end, "AzerothCompendium:CompletedDungeons")
        return
    end

    if event == "QUEST_DATA_LOAD_RESULT" then sel.questDataDirty = true end
    if compendium == nil or not compendium:IsShown() then
        if sel.questDataDirty then
            sel.questDataDirty = nil
            AzerothCompendium:InvalidateInstanceQuests()
            if compendium ~= nil then compendium.viewDirty = true end
        end
        return
    end
    if refreshPending then return end
    refreshPending = true
    AzerothCompendium:After(0.25, function()
        refreshPending = false
        local refreshLootFilters = sel.lootFilterRefreshPending
        local lootItemDirty = sel.lootItemDirty
        local questItemDirty = sel.questItemDirty
        local mapItemDirty = sel.mapItemDirty
        local questDataDirty = sel.questDataDirty
        local transmogItemDirty = sel.transmogItemDirty
        local junkBossDirty = sel.junkBossDirty
        sel.lootFilterRefreshPending = nil
        sel.lootItemDirty = nil
        sel.questItemDirty = nil
        sel.mapItemDirty = nil
        sel.viewItemDirty = nil
        sel.questDataDirty = nil
        sel.transmogItemDirty = nil
        sel.junkBossDirty = nil
        if questDataDirty then AzerothCompendium:InvalidateInstanceQuests() end
        if compendium ~= nil and compendium:IsShown() then
            if listKind == "dashboard" then
                AzerothCompendium:RefreshDashboard()
            elseif listKind == "allitems" then
                AzerothCompendium.ItemBrowser:Refresh()
            elseif listKind == "wishlist" then
                RefreshWishlistView()
            elseif listKind == "worldquestitems" then
                RefreshWorldQuestItemsView()
            else
                if transmogItemDirty and (listKind == "dungeon" or listKind == "raid") then
                    if compendium.overviewActive and compendium.overview and compendium.overview:IsShown() then compendium.overview:Refresh() end
                    if compendium.instancePopup and compendium.instancePopup:IsShown() then compendium.instances:Refresh() end
                    AzerothCompendium:RefreshHoveredInstanceTooltip()
                elseif questDataDirty then
                    if compendium.instancePopup and compendium.instancePopup:IsShown() then compendium.instances:Refresh() end
                    if compendium.overviewActive and compendium.overview and compendium.overview:IsShown() then compendium.overview:Refresh() end
                end
                if junkBossDirty and compendium.bosses and compendium.bosses:IsShown() then
                    if selectedInstance and selectedInstance.vendor then
                        RefreshBosses()
                    else
                        compendium.bosses:Refresh()
                    end
                end
                if compendium.loot:IsShown() and (refreshLootFilters or compendium.loot.sharedPending) then
                    RefreshDetail(true)
                elseif compendium.loot:IsShown() and lootItemDirty then
                    compendium.loot:Refresh()
                end
                if compendium.questTree and compendium.questTree:IsShown() and (questItemDirty or questDataDirty) then compendium.questTree:Refresh() end
                if compendium.detailQuestTree and compendium.detailQuestTree:IsShown() and (questItemDirty or questDataDirty) then compendium.detailQuestTree:Refresh() end
                if compendium.mapView:IsShown() and (mapItemDirty or questDataDirty) then MapPins.Update(compendium.mapView) end
            end
        end
    end, "AzerothCompendium:ItemInfo")
end))

AzerothCompendium:OnDailyRealsChanged(function()
    if AzerothCompendiumAPI ~= nil and AzerothCompendiumAPI.RefreshInstanceMap ~= nil then AzerothCompendiumAPI.RefreshInstanceMap() end
    if AzerothCompendium.DungeonMapWidget ~= nil and AzerothCompendium.DungeonMapWidget.RefreshPins ~= nil then AzerothCompendium.DungeonMapWidget:RefreshPins() end
    if compendium == nil then return end
    if not compendium:IsShown() then
        compendium.viewDirty = true
        return
    end

    if listKind == "dungeon" then
        RefreshInstances()
        if middleKind == "bosses" and compendium.bosses:IsShown() then compendium.bosses:Refresh() end
        if middleKind == "map" and compendium.mapView ~= nil and compendium.mapView:IsShown() then MapPins.Update(compendium.mapView) end
    end
end)

AzerothCompendium:OnInstanceClearedChanged(function()
    if compendium == nil then return end
    if not compendium:IsShown() then
        compendium.viewDirty = true
        return
    end

    if listKind == "dungeon" or listKind == "raid" then
        RefreshInstances()
    end
end)

AzerothCompendium:OnJunkItemsResolved(function()
    if compendium == nil or not compendium:IsShown() then return end
    if compendium.bosses and compendium.bosses:IsShown() then
        if selectedInstance and selectedInstance.vendor then
            RefreshBosses()
        else
            compendium.bosses:Refresh()
        end
    end
    if compendium.loot and compendium.loot:IsShown() then RefreshDetail(true) end
end)
