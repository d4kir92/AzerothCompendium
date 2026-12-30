local _, AzerothCompendium = ...
local _, _, CreateFrame = AzerothCompendium.TraceEnv("settings")
local ICON = AzerothCompendium:GetAddonIcon()
local acoset = nil
local whatsNewChecked = false
if AzerothCompendium.RegisterInstancePinScale ~= nil then AzerothCompendium:RegisterInstancePinScale(function() return ACOTAB end) end
function AzerothCompendium:ToggleSettings()
    AzerothCompendium:OpenCompendiumSettings()
end

local function GetCollapsed(key)
    if key == nil then return nil end
    if type(ACOTAB) ~= "table" then return nil end
    if type(ACOTAB["COLLAPSED"]) ~= "table" then return nil end
    return ACOTAB["COLLAPSED"][key]
end

local function SetCollapsed(key, collapsed)
    if key == nil then return end
    if type(ACOTAB) ~= "table" then return end
    if type(ACOTAB["COLLAPSED"]) ~= "table" then ACOTAB["COLLAPSED"] = {} end
    if collapsed then
        ACOTAB["COLLAPSED"][key] = true
    else
        ACOTAB["COLLAPSED"][key] = nil
    end
end

local labels = {}
local minimapTooltip = {}
local function AddCategory(key, level, added, navIcon, navSection)
    local header = acoset:AddCategory({
        ["label"] = "LID_" .. key,
        ["key"] = key,
        ["search"] = key,
        ["level"] = level or 1,
        ["added"] = added,
        ["navIcon"] = navIcon,
        ["navSection"] = navSection
    })

    tinsert(labels, {header.Label, header.element, "LID_" .. key})
    return header
end

local function GetIconLabel(key, icon)
    local text = AzerothCompendium:Trans(key)
    if icon == nil then return text end

    return format("|T%s:16:16|t %s", tostring(icon), text)
end

local function AddCheckbox(key, default, func, label, added, icon)
    local labelKey = label or ("LID_" .. key)
    local checkbox = acoset:AddCheckbox({
        ["label"] = labelKey,
        ["search"] = key,
        ["value"] = AzerothCompendium:GetConfig(key, default),
        ["added"] = added,
        ["textFunc"] = icon ~= nil and function() return GetIconLabel(labelKey, icon) end or nil,
        ["func"] = function(value)
            AzerothCompendium:SV(ACOTAB, key, value)
            if func then func(value) end
        end
    })

    tinsert(labels, {checkbox.Label, checkbox.uiElement, labelKey, icon})
    return checkbox
end

local TabRows = {
    rows = {},
    movable = {},
    arrowSize = 18,
    arrowGap = 2,
}

function TabRows.CreateArrow(parent, direction, onClick)
    local prefix = "Interface\\Buttons\\UI-ScrollBar-Scroll" .. direction .. "Button-"
    local button = CreateFrame("Button", nil, parent)
    button:SetSize(TabRows.arrowSize, TabRows.arrowSize)
    button:SetNormalTexture(prefix .. "Up")
    button:SetPushedTexture(prefix .. "Down")
    button:SetDisabledTexture(prefix .. "Disabled")
    button:SetHighlightTexture(prefix .. "Highlight", "ADD")
    for _, texture in ipairs({button:GetNormalTexture(), button:GetPushedTexture(), button:GetDisabledTexture(), button:GetHighlightTexture()}) do
        texture:SetTexCoord(0.2, 0.8, 0.25, 0.75)
    end

    button:SetScript("OnClick", onClick)
    local Theme = AzerothCompendium.Theme
    if Theme ~= nil then
        Theme:SkinStepper(button, direction == "Up" and math.pi or 0)
        if button.acoTheme then Theme:ApplyRecord(button.acoTheme, Theme:IsModern()) end
    end

    return button
end

function TabRows.Sort()
    local order = {}
    for index, id in ipairs(AzerothCompendium:GetSideTabOrder()) do
        order[id] = index
    end

    local rows, slots = {}, {}
    for id, checkbox in pairs(TabRows.rows) do
        if TabRows.movable[id] then
            tinsert(rows, {id = id, checkbox = checkbox})
            for index, element in ipairs(acoset.elements) do
                if element == checkbox.uiElement then tinsert(slots, index) end
            end
        end
    end

    table.sort(slots)
    table.sort(rows, function(a, b) return (order[a.id] or 0) < (order[b.id] or 0) end)
    for index, row in ipairs(rows) do
        acoset.elements[slots[index]] = row.checkbox.uiElement
        row.checkbox.up:SetEnabled(index > 1)
        row.checkbox.down:SetEnabled(index < #rows)
    end

    acoset:Layout()
end

function TabRows.Add(id, checkbox)
    TabRows.rows[id] = checkbox
    checkbox:ClearAllPoints()
    checkbox:SetPoint("TOPLEFT", checkbox.holder, "TOPLEFT", 2 * TabRows.arrowSize + TabRows.arrowGap + 6, 0)
    if id == "dashboard" then return end
    TabRows.movable[id] = true
    local function Move(delta)
        if AzerothCompendium:MoveSideTab(id, delta, TabRows.movable) then
            TabRows.Sort()
            AzerothCompendium:RefreshCompendium()
        end
    end

    checkbox.up = TabRows.CreateArrow(checkbox.holder, "Up", function() Move(-1) end)
    checkbox.up:SetPoint("LEFT", checkbox.holder, "LEFT", 0, 0)
    checkbox.down = TabRows.CreateArrow(checkbox.holder, "Down", function() Move(1) end)
    checkbox.down:SetPoint("LEFT", checkbox.up, "RIGHT", TabRows.arrowGap, 0)
end

local function AddTooltip(widget, titleKey, descKey)
    if widget == nil then return widget end
    if acoset ~= nil and acoset.AddTooltip ~= nil then return acoset:AddTooltip(widget, titleKey, descKey) end
    widget:HookScript("OnEnter", function(sel)
        if GameTooltip == nil then return end
        GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
        GameTooltip:SetText(AzerothCompendium:Trans(titleKey), 1, 0.82, 0)
        GameTooltip:AddLine(AzerothCompendium:Trans(descKey), 1, 1, 1, true)
        GameTooltip:Show()
    end)

    widget:HookScript("OnLeave", function(sel)
        if GameTooltip ~= nil and GameTooltip:IsOwned(sel) then GameTooltip:Hide() end
    end)

    return widget
end

local function AddSharedCheckbox(key, label, added)
    local checkbox = acoset:AddCheckbox({
        ["label"] = label,
        ["search"] = key,
        ["value"] = AzerothCompendium:GetSharedOption(key),
        ["added"] = added,
        ["func"] = function(value) AzerothCompendium:SetSharedOption(key, value) end
    })

    tinsert(labels, {checkbox.Label, checkbox.uiElement, label})
    AzerothCompendium.WorldMap.checkboxes[key] = checkbox
    return checkbox
end

function AzerothCompendium:RefreshSettingsLanguage()
    minimapTooltip[1] = {AzerothCompendium:GetCompendiumTooltipLabel("AzerothCompendium", 16), "v" .. AzerothCompendium:GetAddonVersion()}
    minimapTooltip[2] = {AzerothCompendium:Trans("LID_LEFTCLICK"), AzerothCompendium:Trans("LID_OPENCOMPENDIUM")}
    minimapTooltip[3] = {AzerothCompendium:Trans("LID_RIGHTCLICK"), AzerothCompendium:Trans("LID_OPENSETTINGS")}
    minimapTooltip[4] = {AzerothCompendium:Trans("LID_SHIFTRIGHTCLICK"), AzerothCompendium:Trans("LID_HIDEMINIMAPBUTTON")}
    if acoset and acoset.RefreshLanguage then acoset:RefreshLanguage() end
    for _, info in ipairs(labels) do
        local text = AzerothCompendium:Trans(info[3])
        info[1]:SetText(GetIconLabel(info[3], info[4]))
        AzerothCompendium.UI:SetLabel(info[2], text)
    end

    if acoset and acoset.search and acoset.search.Hint then acoset.search.Hint:SetText(AzerothCompendium:Trans("LID_SEARCH")) end
    if acoset and acoset.language then acoset.language:SetValue(AzerothCompendium:GetLanguage()) end
    if acoset and acoset.design then acoset.design:SetValue(AzerothCompendium:GetDesign()) end
    if acoset and acoset.scale then acoset.scale.Label:SetText(format("%s: %d%%", AzerothCompendium:Trans("LID_SCALE"), acoset.scale.value)) end
end

function AzerothCompendium:SyncSettingsScale()
    if acoset and acoset.scale then acoset.scale.slider:SetValue(floor(AzerothCompendium:GetConfig("COMPENDIUMSCALE", 1) * 100 + 0.5)) end
end

function AzerothCompendium:SyncSettingsFlavor()
    if acoset and acoset.flavor then acoset.flavor:SetValue(AzerothCompendium:GetFlavor()) end
end

function AzerothCompendium:SyncSettingsAppearance()
    if acoset == nil then return end
    local design = AzerothCompendium:GetDesign()
    if acoset.SetDesign then acoset:SetDesign(design) end
    if acoset.SyncDesignControl then acoset:SyncDesignControl(design) end
    if acoset.language then acoset.language:SetValue(AzerothCompendium:GetLanguage()) end
    if acoset.design then acoset.design:SetValue(design) end
end

function AzerothCompendium:SyncSettingsQuestWidget()
    if acoset == nil or acoset.questWidget == nil then return end
    acoset.questWidget:SetChecked(AzerothCompendium:GetConfig("QUESTWIDGET", false) == true)
end

local function HandleSlash(args)
    local sub = strlower(strtrim(args or "")):gsub("%s+", " ")
    if sub == "settings" or sub == "options" or sub == "config" then
        AzerothCompendium:ToggleSettings()
    elseif sub == "debug help" then
        AzerothCompendium:PrintMapPinDebugHelp()
    elseif sub == "debug" then
        AzerothCompendium:ToggleMapPinDebug()
    elseif sub == "tracker" and AzerothCompendium.DungeonTracker then
        AzerothCompendium.DungeonTracker:Toggle()
    elseif (sub == "map" or sub == "mapwidget") and AzerothCompendium.DungeonMapWidget then
        AzerothCompendium.DungeonMapWidget:Toggle()
    elseif (sub == "quests" or sub == "questwidget" or sub == "widget") and AzerothCompendium.QuestWidget then
        AzerothCompendium.QuestWidget:Toggle()
    elseif sub == "instpos" and AzerothCompendium.PrintInstancePositionStatus ~= nil then
        AzerothCompendium:PrintInstancePositionStatus()
    elseif sub == "instcal" and AzerothCompendium.ToggleInstanceCalibration ~= nil then
        if type(ACOTAB) ~= "table" then ACOTAB = {} end
        AzerothCompendium:ToggleInstanceCalibration(ACOTAB)
    elseif (sub == "profile" or sub == "profiler" or sub == "perf") and AzerothCompendium.ToggleProfiler ~= nil then
        AzerothCompendium:ToggleProfiler()
    elseif (sub == "profile start" or sub == "profiler start" or sub == "perf start") and AzerothCompendium.StartProfiler ~= nil then
        AzerothCompendium:StartProfiler()
    elseif (sub == "profile stop" or sub == "profiler stop" or sub == "perf stop") and AzerothCompendium.StopProfiler ~= nil then
        AzerothCompendium:StopProfiler()
    elseif (sub == "profile report" or sub == "profiler report" or sub == "perf report") and AzerothCompendium.ShowProfilerReport ~= nil then
        AzerothCompendium:ShowProfilerReport()
    elseif (sub == "profile reset" or sub == "profiler reset" or sub == "perf reset") and AzerothCompendium.ResetProfiler ~= nil then
        AzerothCompendium:ResetProfiler()
    else
        AzerothCompendium:ToggleCompendium()
    end
end

function AzerothCompendium:CreateCompendiumSettings(parent, target)
    if acoset ~= nil then return acoset end
    ACOTAB = ACOTAB or {}
    acoset = CreateFrame("Frame", "AzerothCompendiumSettings", parent)
    acoset:SetAllPoints(parent)
    AzerothCompendium.UI:ApplyWindow(acoset)
    acoset.leftInset = 8
    acoset.contentTrim = 44
    acoset.headerHeight = 0
    acoset.footerHeight = 0
    acoset.elements = {}
    acoset.count = 0
    acoset.categoryStack = {}
    acoset.searching = false
    acoset.layoutSuspended = false
    acoset.pages = true
    acoset.navWidth = 192
    acoset.design = AzerothCompendium:GetDesign()
    acoset.getCollapsed = GetCollapsed
    acoset.setCollapsed = SetCollapsed
    function acoset:SetDesign(design)
        if type(design) ~= "string" or AzerothCompendium.UI.PALETTES[design] == nil then design = "forever" end
        self.design = design
        self:ApplyThemeToElements()
    end

    function acoset:UpdateBodyLayout()
        if self.header ~= nil then
            self.header:ClearAllPoints()
            self.header:SetPoint("TOPLEFT", self, "TOPLEFT", 8, -8)
            self.header:SetPoint("TOPRIGHT", self, "TOPRIGHT", -24, -8)
            self.header:SetHeight(self.headerHeight)
        end

        local bottomExtra = self.footerHeight > 0 and (self.footerHeight + 6) or 0
        if self.footer ~= nil then
            self.footer:ClearAllPoints()
            self.footer:SetPoint("BOTTOMLEFT", self, "BOTTOMLEFT", 8, 4)
            self.footer:SetPoint("BOTTOMRIGHT", self, "BOTTOMRIGHT", -24, 4)
            self.footer:SetHeight(self.footerHeight)
        end

        local navWidth = self.GetNavWidth and self:GetNavWidth() or 0
        local topY = -(12 + self.headerHeight)
        local bottomY = (self.scrollInset and self.scrollInset.bottom or 7) + bottomExtra
        if self.nav ~= nil then
            self.nav:SetShown(navWidth > 0)
            self.nav:ClearAllPoints()
            self.nav:SetPoint("TOPLEFT", self, "TOPLEFT", self.leftInset, topY)
            self.nav:SetPoint("BOTTOMLEFT", self, "BOTTOMLEFT", self.leftInset, bottomY)
            self.nav:SetWidth(max(1, navWidth - 8))
        end

        if self.scrollFrame ~= nil and self.scrollInset ~= nil then
            self.scrollFrame:ClearAllPoints()
            self.scrollFrame:SetPoint("TOPLEFT", self, "TOPLEFT", self.scrollInset.left + navWidth, topY)
            self.scrollFrame:SetPoint("BOTTOMRIGHT", self, "BOTTOMRIGHT", self.scrollInset.right, bottomY)
        end

        self.contentWidth = max(1, self:GetWidth() - self.contentTrim - navWidth)
    end

    acoset.content = AzerothCompendium:CreateUIWindowScroll(acoset, "AzerothCompendiumSettings")
    acoset:EnableNavigation()
    acoset:HookScript("OnSizeChanged", function(sel)
        local navWidth = sel.GetNavWidth and sel:GetNavWidth() or 0
        sel.contentWidth = max(1, sel:GetWidth() - sel.contentTrim - navWidth)
        sel:Layout()
    end)

    acoset:HookScript("OnHide", function() AzerothCompendium.UI:CloseDropdowns() end)

    acoset:SuspendLayout()
    acoset:AddSearch()
    acoset:AddDiscordFooter("https://discord.gg/k35hthYBAj")
    acoset.search.acoSearch = true
    acoset.search.acoPlaceholder = function() return AzerothCompendium:Trans("LID_SEARCH") end
    acoset.search:HookScript("OnTextChanged", function(sel, userInput)
        AzerothCompendium:HandleSearchMovementGuard(sel, userInput)
    end)
    acoset.baseHeaderHeight = acoset.headerHeight
    acoset.baseSearchHeight = acoset.search:GetHeight()
    AzerothCompendium:AddLayout(acoset.search, function(modern)
        local search = acoset.search
        local layout = AzerothCompendium.ContentLayoutModern
        search:ClearAllPoints()
        search.Hint:SetAlpha(modern and 0 or 1)
        if modern then
            search:SetParent(parent)
            search:SetHeight(layout.searchHeight)
            search:SetPoint("TOPLEFT", target, "TOPLEFT", layout.railLeft, -layout.searchTop)
            search:SetPoint("TOPRIGHT", target, "TOPRIGHT", -layout.searchRight, -layout.searchTop)
        else
            search:SetParent(acoset.header)
            search:SetHeight(acoset.baseSearchHeight)
            search:SetPoint("LEFT", acoset.header, "LEFT", 9, 1)
            search:SetPoint("RIGHT", acoset.header, "RIGHT", -3, 1)
        end

        acoset.header:SetShown(not modern)
        acoset.headerHeight = modern and 0 or acoset.baseHeaderHeight
        acoset:UpdateBodyLayout()
    end)

    local languageChoices = {}
    for _, info in ipairs(AzerothCompendium.LANGUAGES) do
        tinsert(languageChoices, {label = info[1], value = info[2]})
    end

    AddCategory("SIDETABS", 1, "2026-10-27", "Interface\\Icons\\INV_Misc_Book_09", "LID_NAV_INTERFACE")
    for _, info in ipairs({{"dashboard", "LID_OVERVIEW"}, {"dungeon", "LID_DUNGEONS"}, {"raid", "LID_RAIDS"}, {"pvp", "LID_PVP"}, {"faction", "LID_REPUTATION"}, {"currencies", "LID_CURRENCIES", "2026-12-02"}, {"sets", "LID_SETS"}, {"worldquestitems", "LID_WORLDQUESTITEMS"}, {"allitems", "LID_ALLITEMS"}, {"wishlist", "LID_WISHLIST"}}) do
        if info[1] == "allitems" and AzerothCompendium.Library then TabRows.Add("LibraryBooks", AddCheckbox("LIBRARYBOOKS_TAB", true, function() if AzerothCompendium.Library then AzerothCompendium.Library:SyncTab() end end, nil, "2026-11-04", AzerothCompendium.Library.icon)) end
        if info[1] == "allitems" then
            AzerothCompendium.TrainerSpellsTabCheckboxes = {}
            for _, entry in ipairs({{"TrainerSpells:professions", "TRAINERSPELLS_COMPENDIUM_PROFESSIONS", 134708, "2026-10-07"}, {"TrainerSpells:class", "TRAINERSPELLS_COMPENDIUM_CLASS", 133743, "2026-10-07"}, {"NextInSlot", "NEXTINSLOT_COMPENDIUM_TAB", 132761, "2026-12-29"}}) do
                local key = entry[2]
                local checkbox = AddCheckbox(key, true, function(value) AzerothCompendium:SetTrainerSpellsTabSetting(key, value) end, nil, entry[4], entry[3])
                AzerothCompendium.TrainerSpellsTabCheckboxes[key] = checkbox
                TabRows.Add(entry[1], checkbox)
            end
        end

        if info[1] ~= "currencies" or #AzerothCompendium:GetInstances("currencies") > 0 then
            local checked = info[1] == "currencies" and AzerothCompendium:GetConfig("SHOWTAB_CURRENCIES", true) ~= false or AzerothCompendium:IsKindTabShown(info[1])
            TabRows.Add(info[1], AddCheckbox("SHOWTAB_" .. strupper(info[1]), checked, function()
                if info[1] == "wishlist" and AzerothCompendium.WishlistStars then
                    AzerothCompendium.WishlistStars.discover = true
                    AzerothCompendium.WishlistStars:Refresh()
                    AzerothCompendium.WishlistStars:RefreshBaganator()
                end

                AzerothCompendium:RefreshCompendium()
            end, info[2], info[3] or "2026-10-27", AzerothCompendium:GetKindTabIcon(info[1])))
        end
    end

    TabRows.Sort()

    AddCategory("LOOTSETTINGS", 1, "2026-10-07", "Interface\\Icons\\INV_Box_01", "LID_NAV_DISPLAY")
    AddCheckbox("SHOWCHANCE", true, function() AzerothCompendium:RefreshCompendium() end)

    AddCategory("DUNGEONTRACKER", 1, "2026-11-14", "Interface\\Icons\\INV_Misc_PocketWatch_01", "LID_NAV_TRACKING")
    local trackerEnabled = AddCheckbox("DUNGEONTRACKER", true, function()
        if AzerothCompendium.DungeonTracker then
            AzerothCompendium.DungeonTracker:UpdateVisibility()
            AzerothCompendium.DungeonTracker:NotifyMapChange()
        end
        acoset:UpdateDependencies()
    end, "LID_DUNGEONTRACKER_ENABLED", "2026-11-14")
    local trackerAutoPost = AddTooltip(AddCheckbox("DUNGEONTRACKER_AUTOPOST", false, nil, "LID_DUNGEONTRACKER_AUTOPOST", "2026-12-10"), "LID_DUNGEONTRACKER_AUTOPOST", "LID_DUNGEONTRACKER_AUTOPOSTDESC")
    acoset:AddDependency(trackerAutoPost, function() return AzerothCompendium:GetConfig("DUNGEONTRACKER", true) end)
    acoset:AddRequirement(trackerAutoPost, trackerEnabled)

    acoset.trackerChatLang = acoset:AddDropdown({
        ["label"] = "LID_DUNGEONTRACKER_CHATLANG",
        ["search"] = "DUNGEONTRACKER_CHATLANG",
        ["choices"] = languageChoices,
        ["value"] = AzerothCompendium:GetConfig("DUNGEONTRACKER_CHATLANG", "enUS"),
        ["added"] = "2026-12-10",
        ["func"] = function(value)
            AzerothCompendium:SetChatLanguage(value)
        end,
    })
    acoset.trackerChatLang:EnableMouse(true)
    AddTooltip(acoset.trackerChatLang, "LID_DUNGEONTRACKER_CHATLANG", "LID_DUNGEONTRACKER_CHATLANGDESC")
    if acoset.trackerChatLang.control then AddTooltip(acoset.trackerChatLang.control, "LID_DUNGEONTRACKER_CHATLANG", "LID_DUNGEONTRACKER_CHATLANGDESC") end
    tinsert(labels, {acoset.trackerChatLang.Label, acoset.trackerChatLang.uiElement, "LID_DUNGEONTRACKER_CHATLANG"})
    acoset:AddDependency(acoset.trackerChatLang, function() return AzerothCompendium:GetConfig("DUNGEONTRACKER", true) end)
    acoset:AddRequirement(acoset.trackerChatLang, trackerEnabled)

    AddCategory("DUNGEONMAPWIDGET", 1, "2026-11-24", "Interface\\Icons\\INV_Misc_Map_01", "LID_NAV_FRAMES")
    AddCheckbox("DUNGEONMAPWIDGET", true, function() if AzerothCompendium.DungeonMapWidget then AzerothCompendium.DungeonMapWidget:UpdateVisibility() end end, "LID_DUNGEONMAPWIDGET_ENABLED", "2026-11-24")

    AddCategory("QUESTWIDGET", 1, "2026-11-23", "Interface\\Icons\\INV_Misc_Note_02", "LID_NAV_FRAMES")
    acoset.questWidget = AddCheckbox("QUESTWIDGET", false, function() if AzerothCompendium.QuestWidget then AzerothCompendium.QuestWidget:UpdateVisibility() end end, "LID_QUESTWIDGET_ENABLED", "2026-11-23")
    AddCategory("QUESTROUTE", 2, "2026-12-29")
    if acoset.AddWarningBanner ~= nil then
        acoset:AddWarningBanner({
            ["title"] = "LID_QR_IMMERSION_TITLE",
            ["text"] = "LID_QR_IMMERSION_WARN",
        })
    end
    local syncRoute = function()
        if AzerothCompendium.QuestRoute ~= nil then
            AzerothCompendium.QuestRoute:SyncNavOptions()
            if not AzerothCompendium.QuestRoute:IsEnabled() then
                AzerothCompendium.QuestRoute:Stop()
            elseif AzerothCompendium.QuestRoute.active ~= nil then
                AzerothCompendium.QuestRoute:RebuildActive()
            end
        end
        if AzerothCompendium.QuestWidget ~= nil then AzerothCompendium.QuestWidget:Refresh() end
        if AzerothCompendium.UpdateQuestRouteButtons ~= nil then AzerothCompendium:UpdateQuestRouteButtons() end
    end
    local routeEnabled = AddCheckbox("QUESTROUTEENABLED", false, syncRoute, "LID_QUESTROUTEENABLED", "2026-12-29")
    AddTooltip(routeEnabled, "LID_QUESTROUTEENABLED", "LID_QUESTROUTEENABLEDDESC")
    local isRouteOn = function() return AzerothCompendium:GetConfig("QUESTROUTEENABLED", false) == true end
    local qrEntrance = AddCheckbox("QUESTROUTEENTRANCE", true, syncRoute, "LID_QUESTROUTEENTRANCE", "2026-12-29")
    AddTooltip(qrEntrance, "LID_QUESTROUTEENTRANCE", "LID_QUESTROUTEENTRANCEDESC")
    acoset:AddDependency(qrEntrance, isRouteOn)
    acoset:AddRequirement(qrEntrance, routeEnabled)
    local qrHighlight = AddCheckbox("QUESTROUTEHIGHLIGHTTAXI", true, syncRoute, "LID_QUESTROUTEHIGHLIGHTTAXI", "2026-12-29")
    AddTooltip(qrHighlight, "LID_QUESTROUTEHIGHLIGHTTAXI", "LID_QUESTROUTEHIGHLIGHTTAXIDESC")
    acoset:AddDependency(qrHighlight, isRouteOn)
    acoset:AddRequirement(qrHighlight, routeEnabled)
    local qrAutoFly = AddCheckbox("QUESTROUTEAUTOFLY", false, syncRoute, "LID_QUESTROUTEAUTOFLY", "2026-12-29")
    AddTooltip(qrAutoFly, "LID_QUESTROUTEAUTOFLY", "LID_QUESTROUTEAUTOFLYDESC")
    acoset:AddDependency(qrAutoFly, isRouteOn)
    acoset:AddRequirement(qrAutoFly, routeEnabled)
    local qrAutoAccept = AddCheckbox("QUESTROUTEAUTOACCEPT", false, syncRoute, "LID_QUESTROUTEAUTOACCEPT", "2026-12-29")
    AddTooltip(qrAutoAccept, "LID_QUESTROUTEAUTOACCEPT", "LID_QUESTROUTEAUTOACCEPTDESC")
    acoset:AddDependency(qrAutoAccept, isRouteOn)
    acoset:AddRequirement(qrAutoAccept, routeEnabled)
    local qrAutoTurnIn = AddCheckbox("QUESTROUTEAUTOTURNIN", false, syncRoute, "LID_QUESTROUTEAUTOTURNIN", "2026-12-29")
    AddTooltip(qrAutoTurnIn, "LID_QUESTROUTEAUTOTURNIN", "LID_QUESTROUTEAUTOTURNINDESC")
    acoset:AddDependency(qrAutoTurnIn, isRouteOn)
    acoset:AddRequirement(qrAutoTurnIn, routeEnabled)

    AddCategory("RAREALERTS", 1, "2026-12-02", "Interface\\Icons\\INV_Misc_Bell_01", "LID_NAV_ALERTS")
    AddSharedCheckbox("RAREALERT_DUNGEON", "LID_RAREALERT_DUNGEON", "2026-12-02")
    AddSharedCheckbox("RAREALERT_WORLD", "LID_RAREALERT_WORLD", "2026-12-02")

    AddCategory("MAPICONS", 1, "2026-10-04", "Interface\\Icons\\INV_Misc_Map02", "LID_NAV_WORLD")
    AddCategory("INSTANCEENTRANCES", 2, "2026-10-04")
    AddSharedCheckbox("DUNGEONWORLDMAPPINS", "LID_WORLDMAPPINS", "2026-10-04")
    AddSharedCheckbox("DUNGEONMINIMAPPINS", "LID_MINIMAPPINS", "2026-10-04")
    AddCategory("MEETINGSTONES", 2, "2026-10-04")
    AddSharedCheckbox("MEETINGSTONEWORLDMAPPINS", "LID_WORLDMAPPINS", "2026-10-04")
    AddSharedCheckbox("MEETINGSTONEMINIMAPPINS", "LID_MINIMAPPINS", "2026-10-04")
    if AzerothCompendium.Library and AzerothCompendium:GetFlavor() == "forever" then
        AddCategory("LIBRARYBOOKMAPPINS", 2, "2026-11-13")
        AddSharedCheckbox("LIBRARYBOOKWORLDMAPPINS", "LID_WORLDMAPPINS", "2026-11-13")
    end
    AddCategory("INSTANCEMAPS", 2, "2026-10-04")
    if AzerothCompendium.IsInstancePositionAvailable ~= nil and AzerothCompendium:IsInstancePositionAvailable() then
        AddTooltip(AddSharedCheckbox("INSTANCEPLAYERPOS", "LID_INSTANCEPLAYERPOS", "2026-11-26"), "LID_INSTANCEPLAYERPOS", "LID_INSTANCEPLAYERPOSDESC")
        AddTooltip(AddSharedCheckbox("INSTANCEGROUPPOS", "LID_INSTANCEGROUPPOS", "2026-11-28"), "LID_INSTANCEGROUPPOS", "LID_INSTANCEGROUPPOSDESC")
    end
    if AzerothCompendium.GetInstancePinScale ~= nil then
        acoset:AddSlider({
            ["label"] = "LID_INSTANCEPINSCALE",
            ["search"] = "INSTANCEPINSCALE",
            ["added"] = "2026-11-30",
            ["value"] = floor(AzerothCompendium:GetInstancePinScale() * 100 + 0.5),
            ["min"] = 50,
            ["max"] = 250,
            ["step"] = 5,
            ["decimals"] = 0,
            ["func"] = function(value) AzerothCompendium:SetInstancePinScale(value / 100) end,
        })
    end
    AddTooltip(AddSharedCheckbox("INSTANCEMAPTOOLBAR", "LID_INSTANCEMAPTOOLBAR", "2026-12-17"), "LID_INSTANCEMAPTOOLBAR", "LID_INSTANCEMAPTOOLBARDESC")
    AddTooltip(AddSharedCheckbox("INSTANCEMAPGROUPLIST", "LID_INSTANCEMAPGROUPLIST", "2026-12-17"), "LID_INSTANCEMAPGROUPLIST", "LID_INSTANCEMAPGROUPLISTDESC")
    AddSharedCheckbox("INSTANCEPINS_BOSS", "LID_SHOWBOSSPINS", "2026-10-04")
    AddTooltip(AddSharedCheckbox("INSTANCEPINS_PATROL", "LID_ANIMATEPATROLBOSSES", "2026-12-11"), "LID_ANIMATEPATROLBOSSES", "LID_ANIMATEPATROLBOSSESDESC")
    AddTooltip(AddSharedCheckbox("INSTANCEPINS_ROUTE", "LID_SHOWINSTANCEROUTE", "2026-12-17"), "LID_SHOWINSTANCEROUTE", "LID_SHOWINSTANCEROUTEDESC")
    AddTooltip(AddSharedCheckbox("BOSSDRAGONS", "LID_BOSSDRAGONS", "2026-11-30"), "LID_BOSSDRAGONS", "LID_BOSSDRAGONSDESC")
    AddTooltip(AddSharedCheckbox("BOSSRAREDRAGONS", "LID_BOSSRAREDRAGONS", "2026-11-30"), "LID_BOSSRAREDRAGONS", "LID_BOSSRAREDRAGONSDESC")
    AddSharedCheckbox("INSTANCEPINS_ITEM", "LID_SHOWQUESTITEMPINS", "2026-10-04")
    AddSharedCheckbox("INSTANCEPINS_QUEST", "LID_SHOWQUESTPINS", "2026-11-15")
    AddSharedCheckbox("INSTANCEPINS_ENTRANCE", "LID_SHOWENTRANCEPINS", "2026-10-04")
    AddSharedCheckbox("INSTANCEPINS_LEVEL", "LID_SHOWLEVELPINS", "2026-10-04")

    AddCategory("GENERAL", 1, nil, "Interface\\Icons\\Trade_Engineering", "LID_NAV_ADDON")
    acoset:AddAddonGeneralSettings({
        ["getDB"] = function() return ACOTAB end,
        ["getDesign"] = function() return AzerothCompendium:GetDesign() end,
        ["setDesign"] = function(value) AzerothCompendium:SetDesign(value) end,
        ["designAdded"] = "2026-10-09",
        ["mmBtnName"] = "AzerothCompendium",
        ["mmBtnKey"] = "MMBTN",
        ["mmBtnDefault"] = true,
        ["compKey"] = "ADDONCOMPARTMENT",
        ["compAdded"] = "2026-12-28",
        ["whatsNew"] = AzerothCompendium.WhatsNew,
        ["whatsNewAdded"] = "2026-12-28"
    })
    acoset.design = acoset.designDropdown
    if acoset.design then tinsert(labels, {acoset.design.Label, acoset.design.uiElement, "LID_DESIGN"}) end

    acoset.language = acoset:AddDropdown({
        ["label"] = "LID_LANGUAGE",
        ["search"] = "LANGUAGE",
        ["choices"] = languageChoices,
        ["value"] = AzerothCompendium:GetLanguage(),
        ["func"] = function(value) AzerothCompendium:SetLanguage(value) end,
    })
    tinsert(labels, {acoset.language.Label, acoset.language.uiElement, "LID_LANGUAGE"})

    acoset.flavor = acoset:AddDropdown({
        ["label"] = "LID_FLAVOR",
        ["search"] = "FLAVOR",
        ["choices"] = AzerothCompendium:GetFlavorChoices(),
        ["value"] = AzerothCompendium:GetFlavor(),
        ["func"] = function(value) AzerothCompendium:SetFlavor(value) end,
    })
    acoset.flavor:SetEnabled(not AzerothCompendium:IsFlavorLocked())
    tinsert(labels, {acoset.flavor.Label, acoset.flavor.uiElement, "LID_FLAVOR"})
    acoset.scale = acoset:AddSlider({
        ["label"] = AzerothCompendium:Trans("LID_SCALE") .. ": %d%%",
        ["search"] = "SCALE",
        ["commitOnRelease"] = true,
        ["min"] = 50,
        ["max"] = 150,
        ["step"] = 1,
        ["value"] = min(150, max(50, floor((tonumber(AzerothCompendium:GetConfig("COMPENDIUMSCALE", 1)) or 1) * 100 + 0.5))),
        ["func"] = function(value)
            local scale = AzerothCompendium:ApplyCompendiumScale(target, value / 100)
            local actual = floor(scale * 100 + 0.5)
            if actual < 50 then acoset.scale.slider:SetMinMaxValues(actual, 150) end
            if actual ~= value then acoset.scale.slider:SetValue(actual) end
            acoset.scale.Label:SetText(format("%s: %d%%", AzerothCompendium:Trans("LID_SCALE"), actual))
        end,
    })
    AddCheckbox("REMEMBERNAVIGATION", true, nil, nil, "2026-10-20")
    local spoilerSetting = acoset:AddCheckbox({
        ["label"] = "LID_SPOILERFREE",
        ["search"] = "SPOILERFREE",
        ["value"] = type(ACOTABPC) == "table" and ACOTABPC.SPOILERFREE == true,
        ["added"] = "2026-11-26",
        ["func"] = function(value)
            ACOTABPC = ACOTABPC or {}
            ACOTABPC.SPOILERFREE = value == true
            AzerothCompendium:RefreshCompendium()
        end
    })
    tinsert(labels, {spoilerSetting.Label, spoilerSetting.uiElement, "LID_SPOILERFREE"})

    acoset:UpdateDependencies()
    acoset:ResumeLayout()
    AzerothCompendium:RefreshSettingsLanguage()
    if not whatsNewChecked then
        whatsNewChecked = true
        if C_Timer and C_Timer.After then
            C_Timer.After(0.5, function()
                if not InCombatLockdown() and AzerothCompendium.WhatsNew then AzerothCompendium.WhatsNew:ShowIfNew() end
            end)
        elseif not InCombatLockdown() and AzerothCompendium.WhatsNew then
            AzerothCompendium.WhatsNew:ShowIfNew()
        end
    end
    return acoset
end

function AzerothCompendium:InitSetting()
    if AzerothCompendium.settingsInitialized then return end
    AzerothCompendium.settingsInitialized = true
    ACOTAB = ACOTAB or {}
    AzerothCompendium:SetVersion()
    AzerothCompendium:SetAppendTab(ACOTAB)
    if AzerothCompendium.SetUIDesign ~= nil then AzerothCompendium:SetUIDesign(AzerothCompendium:GetDesign()) end
    ACOTAB["WHATSNEW"] = ACOTAB["WHATSNEW"] or {}
    AzerothCompendium.WhatsNew = AzerothCompendium:CreateUIWhatsNew({
        ["name"] = "AzerothCompendiumWhatsNew",
        ["title"] = format("|T%s:16:16:0:0|t AzerothCompendium v%s", ICON, AzerothCompendium:GetAddonVersion()),
        ["db"] = ACOTAB["WHATSNEW"],
        ["since"] = "2026-12-28",
        ["getSettings"] = function() return acoset end
    })
    if AzerothCompendium.SetInstanceGroupPosEnabled ~= nil then
        AzerothCompendium:SetInstanceGroupPosEnabled(AzerothCompendium:GetSharedOption("INSTANCEGROUPPOS"))
    end
    AzerothCompendium:RefreshSettingsLanguage()
    AzerothCompendium:OnLanguage(function() AzerothCompendium:RefreshSettingsLanguage() end)
    AzerothCompendium:CreateMinimapButton({
        ["name"] = "AzerothCompendium",
        ["icon"] = ICON,
        ["noalpha"] = type(LeaPlusDB) ~= "table",
        ["dbtab"] = ACOTAB,
        ["addoncompEnabled"] = AzerothCompendium:GetConfig("ADDONCOMPARTMENT", true),
        ["vTT"] = minimapTooltip,
        ["funcL"] = function() AzerothCompendium:ToggleCompendium() end,
        ["funcR"] = function() AzerothCompendium:ToggleSettings() end,
        ["funcSR"] = function()
            AzerothCompendium:SV(ACOTAB, "MMBTN", false)
            AzerothCompendium:HideMMBtn("AzerothCompendium")
            if acoset then acoset:SyncMMBtn("AzerothCompendium", false) end
        end,
        ["dbkey"] = "MMBTN"
    })

    if AzerothCompendium:GetConfig("MMBTN", true) then AzerothCompendium:ShowMMBtn("AzerothCompendium") end
    AzerothCompendium:AddSlash("azerothcompendium", HandleSlash)
    AzerothCompendium:AddSlash("ac", HandleSlash)
end

local loader = CreateFrame("FRAME")
AzerothCompendium:RegisterEvent(loader, "PLAYER_LOGIN")
loader:SetScript("OnEvent", function() AzerothCompendium:InitSetting() end)
