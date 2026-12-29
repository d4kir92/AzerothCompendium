local _, AzerothCompendium = ...
local _, C_Timer, CreateFrame = AzerothCompendium.TraceEnv("tracker")
local Tracker = {}
AzerothCompendium.DungeonTracker = Tracker
Tracker.config = {
    width = 340,
    minWidth = 260,
    lootExtra = 110,
    side = 12,
    top = 38,
    bottom = 24,
    gap = 8,
    stats = 66,
    label = 18,
    panelPad = 8,
    portrait = 25,
    iconLayout = {
        gap = 12,
        left = 4,
        right = 14,
        up = 3,
        down = 8
    },
    badge = 14,
    badgeFont = 8,
    skullLevel = 63,
    lootRow = 20,
    lootMin = 64,
    collapsed = 30,
    collapsedModern = 40,
    scaleMin = 0.5,
    scaleMax = 1.5,
    scaleStep = 0.01,
    restartDelay = 1800,
    historyMax = 50,
    runRow = 38,
    runGroupRow = 24,
    runsToolbar = 22,
    runsHeight = 260,
    minQuality = 2,
    defaultQuality = 3,
    media = "Interface\\AddOns\\AzerothCompendium\\media\\",
    fallback = "Interface\\Icons\\INV_Misc_QuestionMark",
    deadMark = "Interface\\RaidFrame\\ReadyCheck-NotReady",
    ownedMark = "Interface\\RaidFrame\\ReadyCheck-Ready",
    mask = "Interface\\CharacterFrame\\TempPortraitAlphaMask",
    optionalRing = {0.45, 0.78, 0.95},
}

Tracker.ranks = {
    [0] = {
        ring = {0.55, 0.5, 0.4}
    },
    [1] = {
        dragon = "BossDragon-Elite",
        ring = {0.95, 0.75, 0.25}
    },
    [2] = {
        dragon = "BossDragon-Rare-Elite",
        ring = {0.85, 0.87, 0.95},
        rare = true
    },
    [3] = {
        dragon = "BossDragon-Elite",
        ring = {0.95, 0.75, 0.25}
    },
    [4] = {
        dragon = "BossDragon-Rare",
        ring = {0.85, 0.87, 0.95},
        rare = true
    },
}

Tracker.qualities = {
    ["9d9d9d"] = 0,
    ["ffffff"] = 1,
    ["1eff00"] = 2,
    ["0070dd"] = 3,
    ["a335ee"] = 4,
    ["ff8000"] = 5,
    ["e6cc80"] = 6,
}

Tracker.qualityOrder = {1, 2, 3, 4, 5}
Tracker.qualityFallbacks = {
    [2] = {0.12, 1, 0},
    [3] = {0, 0.44, 0.87},
    [4] = {0.64, 0.21, 0.93},
    [5] = {1, 0.5, 0},
}

Tracker.qualityNames = {
    [2] = "Uncommon",
    [3] = "Rare",
    [4] = "Epic",
    [5] = "Legendary",
}

Tracker.moneySymbols = {
    ["enUS"] = {"g", "s", "c"},
    ["deDE"] = {"g", "s", "k"},
    ["esES"] = {"o", "p", "c"},
    ["esMX"] = {"o", "p", "c"},
    ["frFR"] = {"o", "a", "c"},
    ["itIT"] = {"o", "a", "r"},
    ["koKR"] = {"g", "s", "c"},
    ["ptBR"] = {"o", "p", "c"},
    ["ruRU"] = {"з", "с", "м"},
    ["zhCN"] = {"金", "银", "铜"},
    ["zhTW"] = {"金", "銀", "銅"},
}

Tracker.icons = {}
Tracker.collapsedRunGroups = {}
Tracker.runSortOptions = {
    {
        key = "date",
        label = "LID_DT_SORT_DATE",
        defaultDir = "desc"
    },
    {
        key = "dungeon",
        label = "LID_DT_SORT_DUNGEON",
        defaultDir = "asc"
    },
    {
        key = "timer",
        label = "LID_DT_TIME",
        defaultDir = "asc"
    },
    {
        key = "gold",
        label = "LID_DT_SORT_GOLD",
        defaultDir = "desc"
    },
    {
        key = "goldh",
        label = "LID_DT_GOLDPERHOUR",
        defaultDir = "desc"
    },
    {
        key = "xp",
        label = "LID_DT_XP",
        defaultDir = "desc"
    },
    {
        key = "xph",
        label = "LID_DT_XPPERHOUR",
        defaultDir = "desc"
    },
    {
        key = "rep",
        label = "LID_REPUTATION",
        defaultDir = "desc"
    },
    {
        key = "bosses",
        label = "LID_BOSSES",
        defaultDir = "desc"
    },
    {
        key = "loot",
        label = "LID_LOOT",
        defaultDir = "desc"
    },
}

Tracker.runGroupOptions = {
    {
        key = "none",
        label = "LID_DT_GROUP_NONE"
    },
    {
        key = "dungeon",
        label = "LID_DT_SORT_DUNGEON"
    },
    {
        key = "route",
        label = "LID_DT_GROUP_ROUTE"
    },
    {
        key = "date",
        label = "LID_DT_SORT_DATE"
    },
    {
        key = "timer",
        label = "LID_DT_TIME"
    },
    {
        key = "gold",
        label = "LID_DT_SORT_GOLD"
    },
    {
        key = "xp",
        label = "LID_DT_XP"
    },
    {
        key = "mode",
        label = "LID_DT_GROUP_MODE"
    },
    {
        key = "status",
        label = "LID_DT_GROUP_STATUS"
    },
}
Tracker.elapsed = 0

local function ExtractRouteBosses(route)
    if type(route) ~= "table" then return nil, nil, nil end
    local points = route.points
    if type(points) == "table" and #points > 0 then
        local faction = UnitFactionGroup and UnitFactionGroup("player")
        local playerSide = faction == "Alliance" and 1 or faction == "Horde" and 2 or nil
        local set = nil
        local opt = nil
        local order = nil
        local step = 0
        for _, pt in ipairs(points) do
            if type(pt) == "table" and pt.boss ~= nil and (pt.side == nil or playerSide == nil or pt.side == playerSide) then
                set = set or {}
                set[pt.boss] = true
                order = order or {}
                if order[pt.boss] == nil then
                    step = step + 1
                    order[pt.boss] = step
                end
                if type(pt.optional) == "boolean" then
                    opt = opt or {}
                    opt[pt.boss] = pt.optional
                end
            end
        end
        if set ~= nil then return set, opt, order end
    end
    if type(route.bosses) == "table" and #route.bosses > 0 then
        local set = {}
        local order = {}
        local step = 0
        for _, npcID in ipairs(route.bosses) do
            set[npcID] = true
            if order[npcID] == nil then
                step = step + 1
                order[npcID] = step
            end
        end
        return set, nil, order
    end

    return nil, nil, nil
end

function Tracker:GetRouteInstanceID(run)
    if type(run) ~= "table" then return nil end
    local instRoute = AzerothCompendium.InstanceRoute
    local resolvedID = self:GetRunInstanceID(run)
    if instRoute ~= nil and instRoute.GetRoutes ~= nil then
        if resolvedID ~= nil and #instRoute:GetRoutes(resolvedID) > 0 then return resolvedID end
        if run.instanceID ~= nil and run.instanceID ~= resolvedID and #instRoute:GetRoutes(run.instanceID) > 0 then return run.instanceID end
    end

    return resolvedID or run.instanceID
end

function Tracker:GetInstanceRoutes(run)
    if type(run) ~= "table" or run.instanceID == nil then return nil end
    local instID = self:GetRouteInstanceID(run)
    local list = {}
    local byKey = {}
    local instRoute = AzerothCompendium.InstanceRoute
    local mapRoutes = instRoute ~= nil and instRoute.GetRoutes ~= nil and instRoute:GetRoutes(instID) or nil
    if type(mapRoutes) == "table" then
        for _, mr in ipairs(mapRoutes) do
            if type(mr) == "table" and mr.key ~= nil and byKey[mr.key] == nil then
                local routeBosses, routeOptional, routeOrder = ExtractRouteBosses(mr)
                local item = {
                    key = mr.key,
                    label = instRoute.GetDisplayLabel ~= nil and instRoute:GetDisplayLabel(mr) or nil,
                    name = instRoute:GetDisplayName(mr),
                    bosses = routeBosses,
                    optionalBosses = routeOptional,
                    bossOrder = routeOrder,
                }
                tinsert(list, item)
                byKey[mr.key] = item
            end
        end
    end

    if byKey["full"] == nil then
        local fullEntry = {
            key = "full",
            label = "LID_DT_ROUTE_FULL",
        }
        tinsert(list, 1, fullEntry)
        byKey["full"] = fullEntry
    end

    return {
        default = "full",
        list = list,
    }
end

function Tracker:GetRunRoute(run)
    local cfg = self:GetInstanceRoutes(run)
    if cfg == nil or type(cfg.list) ~= "table" then return nil, nil end
    local wanted = run.route or cfg.default
    local fallback = nil
    for _, entry in ipairs(cfg.list) do
        if entry.key == wanted then return entry, cfg end
        if entry.key == cfg.default then fallback = entry end
    end

    return fallback or cfg.list[1], cfg
end

function Tracker:GetRouteLabel(run, lang, alwaysShow)
    if type(run) ~= "table" then return nil end
    local route, cfg = self:GetRunRoute(run)
    if not alwaysShow and (route == nil or cfg == nil or type(cfg.list) ~= "table" or #cfg.list <= 1) then return nil end
    if run.route ~= nil and (route == nil or route.key ~= run.route) then
        return run.routeName or run.route
    end
    if route ~= nil then
        if route.label ~= nil then return AzerothCompendium:Trans(route.label, lang) end

        return route.name or route.key
    end

    return run.routeName or AzerothCompendium:Trans("LID_DT_ROUTE_FULL", lang)
end

function Tracker:BossMatchesRoute(boss, allowed)
    if allowed == nil then return true end
    if type(boss) ~= "table" or type(boss.npcs) ~= "table" then return false end
    for _, npcID in ipairs(boss.npcs) do
        if allowed[npcID] then return true end
    end

    return false
end

function Tracker:GetBossRouteOrder(boss, routeOrder)
    if routeOrder == nil or type(boss) ~= "table" or type(boss.npcs) ~= "table" then return nil end
    local best = nil
    for _, npcID in ipairs(boss.npcs) do
        local pos = routeOrder[npcID]
        if pos ~= nil and (best == nil or pos < best) then best = pos end
    end

    return best
end

function Tracker:IsBossOptional(boss, routeOptional)
    if type(boss) ~= "table" then return false end
    if type(boss.npcs) == "table" and routeOptional ~= nil then
        for _, npcID in ipairs(boss.npcs) do
            if routeOptional[npcID] == true then return true end
            if routeOptional[npcID] == false then return false end
        end
    end
    if boss.optional == true then return true end
    local globalOpt = AzerothCompendium.OPTIONALBOSSES
    if type(boss.npcs) == "table" and globalOpt ~= nil then
        for _, npcID in ipairs(boss.npcs) do
            if globalOpt[npcID] == true then return true end
        end
    end

    return false
end

function Tracker:SetRunRoute(routeKey)
    if self.viewRun ~= nil then return end
    local run = self:GetRun()
    if run == nil or run.ended or (run.finished and run.mode ~= "unranked") then return end
    local cfg = self:GetInstanceRoutes(run)
    if cfg == nil or type(cfg.list) ~= "table" then return end
    local chosen = nil
    for _, entry in ipairs(cfg.list) do
        if entry.key == routeKey then
            chosen = entry
            break
        end
    end

    if chosen == nil then return end
    if (run.route or cfg.default) == routeKey then return end
    run.route = routeKey
    run.routeName = chosen.label == nil and chosen.name or nil
    if AzerothCompendium.InstanceRoute ~= nil and AzerothCompendium.InstanceRoute.SetSelectedKey ~= nil then
        AzerothCompendium.InstanceRoute:SetSelectedKey(self:GetRouteInstanceID(run), routeKey)
    end
    if AzerothCompendium.WorldMap ~= nil and AzerothCompendium.WorldMap.map ~= nil and AzerothCompendium.WorldMap.map.Invalidate ~= nil then
        AzerothCompendium.WorldMap.map:Invalidate()
    end
    if AzerothCompendium.DungeonMapWidget ~= nil and AzerothCompendium.DungeonMapWidget.Refresh ~= nil then
        AzerothCompendium.DungeonMapWidget:Refresh()
    end
    if run.start ~= nil then self:CheckFinished(run) end
    self:Refresh()
end
local function IsSecret(value)
    return issecretvalue ~= nil and issecretvalue(value)
end

function Tracker:IsEnabled()
    return AzerothCompendium:GetConfig("DUNGEONTRACKER", true) == true
end

function Tracker:IsAutoPostEnabled()
    return AzerothCompendium:GetConfig("DUNGEONTRACKER_AUTOPOST", false) == true
end

function Tracker:GetChatLanguage()
    return AzerothCompendium:GetChatLanguage()
end

function Tracker:GetRun()
    if type(ACOTABPC) ~= "table" then return nil end
    local run = ACOTABPC.DUNGEONRUN
    if type(run) ~= "table" then return nil end

    return run
end

function Tracker:BuildPattern(fmt, full)
    if type(fmt) ~= "string" or fmt == "" then return nil end
    fmt = fmt:gsub("%%%d%$", "%%")
    fmt = fmt:gsub("([%(%)%.%+%-%*%?%[%]%^%$])", "%%%1")
    fmt = fmt:gsub("%%s", "(.-)"):gsub("%%d", "(%%d+)"):gsub("%%%%%.%d*f", "[%%d%%.%%,]+"):gsub("%%f", "[%%d%%.%%,]+")

    return "^" .. fmt .. (full and "$" or "")
end

function Tracker:GetPatterns()
    if self.patterns then return self.patterns end
    local patterns = {
        loot = {},
        rep = {},
        death = {},
        xp = self:BuildPattern(COMBATLOG_XPGAIN_FIRSTPERSON),
        reset = self:BuildPattern(INSTANCE_RESET_SUCCESS)
    }

    for _, fmt in ipairs({UNITDIESOTHER, SELFKILLOTHER}) do
        local pattern = self:BuildPattern(fmt, true)
        if pattern then tinsert(patterns.death, pattern) end
    end

    for _, fmt in ipairs({FACTION_STANDING_INCREASED_DOUBLE_BONUS, FACTION_STANDING_INCREASED_ACH_BONUS, FACTION_STANDING_INCREASED_BONUS, FACTION_STANDING_INCREASED_ACCOUNT_WIDE_ACH_BONUS, FACTION_STANDING_INCREASED_ACCOUNT_WIDE, FACTION_STANDING_INCREASED}) do
        local pattern = self:BuildPattern(fmt)
        if pattern then tinsert(patterns.rep, pattern) end
    end

    for _, info in ipairs({{LOOT_ITEM_SELF_MULTIPLE, true}, {LOOT_ITEM_SELF, true}, {LOOT_ITEM_PUSHED_SELF_MULTIPLE, true, true}, {LOOT_ITEM_PUSHED_SELF, true, true}, {LOOT_ITEM_MULTIPLE, false}, {LOOT_ITEM, false}}) do
        local pattern = self:BuildPattern(info[1], true)
        if pattern then
            tinsert(patterns.loot, {
                pattern = pattern,
                self = info[2],
                pushed = info[3]
            })
        end
    end

    self.patterns = patterns

    return patterns
end

function Tracker:GetCurrentInstance()
    if IsInInstance == nil or GetInstanceInfo == nil then return nil end
    local inInstance, instanceType = IsInInstance()
    if not inInstance or (instanceType ~= "party" and instanceType ~= "raid") then return nil end
    local name, _, _, _, _, _, _, instanceID = GetInstanceInfo()
    if IsSecret(name) or IsSecret(instanceID) or instanceID == nil then return nil end

    return instanceID, name
end

function Tracker:FindCandidates(instanceID, name, historic)
    local list = {}
    local instances = AzerothCompendium.INSTANCES or {}
    local mapped = AzerothCompendium.WorldMap and AzerothCompendium.WorldMap.instanceMaps and AzerothCompendium.WorldMap.instanceMaps[instanceID]
    local wanted = nil
    if mapped ~= nil then
        wanted = {}
        for _, id in ipairs(mapped) do
            wanted[id] = true
        end
    end

    for _, inst in ipairs(instances) do
        if inst.id == instanceID or inst.parentID == instanceID or (wanted ~= nil and wanted[inst.id]) then tinsert(list, inst) end
    end

    if #list > 0 or type(name) ~= "string" then return list end
    for _, inst in ipairs(instances) do
        if inst.name == name or AzerothCompendium:GetInstanceBaseName(inst) == name then tinsert(list, inst) end
    end

    if #list > 0 or historic or C_Map == nil or C_Map.GetBestMapForUnit == nil then return list end
    local mapID = C_Map.GetBestMapForUnit("player")
    if mapID == nil or IsSecret(mapID) then return list end
    for _, inst in ipairs(instances) do
        if inst.uiMapID == mapID then tinsert(list, inst) end
    end

    return list
end

function Tracker:IndexCandidates()
    self.npcWing = {}
    for _, inst in ipairs(self.candidates or {}) do
        for _, boss in ipairs(inst.bosses or {}) do
            if not boss.trash and not boss.all and type(boss.npcs) == "table" and AzerothCompendium:IsBossForPlayer(boss) then
                for _, npcID in ipairs(boss.npcs) do
                    local known = self.npcWing[npcID]
                    if known == nil then
                        self.npcWing[npcID] = inst.id
                    elseif known ~= inst.id then
                        self.npcWing[npcID] = 0
                    end
                end
            end
        end
    end
end

function Tracker:GetBossRank(boss)
    local npcID = boss.npcs[1]

    return boss.classification or AzerothCompendium.BOSSRANKS and AzerothCompendium.BOSSRANKS[npcID] or 1
end

function Tracker:GetRunCandidates(run)
    if run == self:GetRun() then
        if self.candidates == nil then
            self.candidates = self:FindCandidates(run.instanceID, run.name)
            self:IndexCandidates()
        end

        return self.candidates
    end

    self.runCandidates = self.runCandidates or setmetatable({}, {
        __mode = "k"
    })

    local list = self.runCandidates[run]
    if list == nil then
        list = self:FindCandidates(run.instanceID, run.name, true)
        self.runCandidates[run] = list
    end

    return list
end

function Tracker:GetRunTitle(run, includeRoute, alwaysRoute)
    local candidates = self:GetRunCandidates(run)
    local inst = candidates[1]
    if run.wing then
        for _, candidate in ipairs(candidates) do
            if candidate.id == run.wing then inst = candidate end
        end
    end

    local title = (inst and (run.wing or #candidates == 1)) and AzerothCompendium:GetInstanceName(inst) or (run.name or "")
    if includeRoute then
        local routeLabel = self:GetRouteLabel(run, nil, alwaysRoute)
        if routeLabel ~= nil and routeLabel ~= "" then title = format("%s (%s)", title, routeLabel) end
    end

    return title
end

function Tracker:GetHistory()
    ACOTABPC = ACOTABPC or {}
    if type(ACOTABPC.DUNGEONRUNS) ~= "table" then ACOTABPC.DUNGEONRUNS = {} end

    return ACOTABPC.DUNGEONRUNS
end

function Tracker:ArchiveRun(run)
    if type(run) ~= "table" or not run.start or type(run.killed) ~= "table" or type(run.loot) ~= "table" then return end
    if not run.mode and next(run.killed) == nil and #run.loot == 0 and (run.xp or 0) <= 0 and (run.rep or 0) <= 0 and (run.gold or 0) <= 0 and (run.itemGold or 0) <= 0 then return end
    local history = self:GetHistory()
    for _, entry in ipairs(history) do
        if entry == run then return end
    end

    local activeRoute = self:GetRunRoute(run)
    if activeRoute ~= nil then
        run.route = run.route or activeRoute.key
        if activeRoute.label == nil and activeRoute.name ~= nil and activeRoute.name ~= "" then
            run.routeName = activeRoute.name
        end
    end
    run.active = nil
    run.closed = nil
    run.reset = nil
    run.wingManual = nil
    run.left = run.left or time()
    tinsert(history, 1, run)
    for index = #history, self.config.historyMax + 1, -1 do
        tremove(history, index)
    end
end

function Tracker:DeleteRun(run)
    if type(run) ~= "table" then return end
    local history = self:GetHistory()
    for index = #history, 1, -1 do
        if history[index] == run then
            tremove(history, index)
            break
        end
    end

    if ACOTABPC ~= nil and ACOTABPC.DUNGEONRUN == run then
        ACOTABPC.DUNGEONRUN = nil
        self.away = nil
    end
    if self.viewRun == run then self.viewRun = nil end
    if self.lastViewed == run then self.lastViewed = nil end
    if self.pendingDeleteRun == run then self.pendingDeleteRun = nil end
    if self.frame ~= nil and self.frame:IsShown() then
        self:Refresh()
    else
        self:UpdateVisibility()
    end
end

function Tracker:GetAllRuns()
    local list = {}
    local current = self:GetRun()
    if current and current.start then tinsert(list, current) end
    for _, run in ipairs(self:GetHistory()) do
        if run ~= current then tinsert(list, run) end
    end

    return list
end

function Tracker:GetShownRun()
    return self.viewRun or self:GetRun()
end

function Tracker:GetBosses(run)
    local bosses, rares, optionals, seen = {}, {}, {}, {}
    local route = self:GetRunRoute(run)
    local allowed = route and route.bosses or nil
    local routeOptional = route and route.optionalBosses or nil
    local routeOrder = route and route.bossOrder or nil
    for _, inst in ipairs(self:GetRunCandidates(run)) do
        if run.wing == nil or run.wing == inst.id then
            for index, boss in ipairs(inst.bosses or {}) do
                local npcID = not boss.trash and not boss.all and type(boss.npcs) == "table" and AzerothCompendium:IsBossForPlayer(boss) and self:BossMatchesRoute(boss, allowed) and boss.npcs[1]
                if npcID and not seen[npcID] then
                    seen[npcID] = true
                    local rank = self:GetBossRank(boss)
                    local style = self.ranks[rank]
                    local isRare = style and style.rare == true
                    local isOptional = not isRare and self:IsBossOptional(boss, routeOptional)
                    local target = isRare and rares or isOptional and optionals or bosses
                    tinsert(target, {
                        boss = boss,
                        inst = inst,
                        rank = rank,
                        order = index,
                        routeOrder = self:GetBossRouteOrder(boss, routeOrder),
                        level = AzerothCompendium:GetBossLevel(boss) or 1000,
                        optional = isOptional or nil
                    })
                end
            end
        end
    end

    local function Compare(a, b)
        if a.routeOrder ~= b.routeOrder then
            if a.routeOrder == nil then return false end
            if b.routeOrder == nil then return true end

            return a.routeOrder < b.routeOrder
        end
        if a.level ~= b.level then return a.level < b.level end

        return a.order < b.order
    end

    sort(bosses, Compare)
    sort(optionals, Compare)
    sort(rares, Compare)

    return bosses, rares, optionals
end

function Tracker:IsKilled(run, boss)
    for _, npcID in ipairs(boss.npcs) do
        if run.killed[npcID] then return true end
    end

    return false
end

function Tracker:IsBossKilled(target)
    if target == nil or not self:IsEnabled() then return false end
    local run = self:GetRun()
    if run == nil or type(run.killed) ~= "table" then return false end
    if not self:IsCurrentInstance(run) and not (self.away and run.active) then return false end
    if type(target) == "table" and type(target.npcs) == "table" then return self:IsKilled(run, target) end
    if run.killed[target] then return true end
    for _, inst in ipairs(self:GetRunCandidates(run)) do
        for _, boss in ipairs(inst.bosses or {}) do
            if not boss.trash and not boss.all and type(boss.npcs) == "table" and AzerothCompendium:IsBossForPlayer(boss) then
                for _, npcID in ipairs(boss.npcs) do
                    if npcID == target and self:IsKilled(run, boss) then return true end
                end
            end
        end
    end

    return false
end

function Tracker:NotifyMapChange()
    if AzerothCompendium.RefreshMapPins ~= nil then AzerothCompendium:RefreshMapPins() end
    if AzerothCompendium.WorldMap ~= nil and AzerothCompendium.WorldMap.map ~= nil and AzerothCompendium.WorldMap.map.Invalidate ~= nil then AzerothCompendium.WorldMap.map:Invalidate() end
    if AzerothCompendium.DungeonMapWidget ~= nil and AzerothCompendium.DungeonMapWidget.RefreshPins ~= nil then AzerothCompendium.DungeonMapWidget:RefreshPins() end
end

function Tracker:CountKilled(run, list)
    local count = 0
    for _, entry in ipairs(list) do
        if self:IsKilled(run, entry.boss) then count = count + 1 end
    end

    return count
end

function Tracker:PrepareRun(instanceID, name)
    local run = {
        instanceID = instanceID,
        name = name,
        route = "full",
        xp = 0,
        rep = 0,
        factions = {},
        gold = 0,
        killed = {},
        loot = {},
        active = true
    }

    ACOTABPC = ACOTABPC or {}
    self:ArchiveRun(ACOTABPC.DUNGEONRUN)
    ACOTABPC.DUNGEONRUN = run

    return run
end

function Tracker:CheckZone()
    local instanceID, name = self:GetCurrentInstance()
    local run = self:GetRun()
    local now = time()
    if instanceID == nil then
        local wasInside = self.instanceID ~= nil
        local dead = UnitIsDeadOrGhost("player")
        local isGhost = not IsSecret(dead) and dead == true
        self.instanceID = nil
        local lock = self:GetRankedLock()
        if lock and not lock.left then lock.left = now end
        if run and run.active and run.start and not run.ended and (not run.finished or run.mode == "unranked") and (wasInside or self.away or isGhost) and self:ShouldStayAway() then
            self.away = true
        else
            self:EndRun(run)
            self.forced = false
        end

        self:UpdateVisibility()
        self:NotifyMapChange()

        return
    end

    local wasAway = self.away
    self.away = false
    local lock = self:GetRankedLock()
    if lock and lock.id == instanceID then
        if lock.left and now - lock.left > self.config.restartDelay then
            ACOTABPC.DUNGEONRANKEDLOCK = nil
        else
            lock.left = nil
        end
    end

    local entering = self.instanceID ~= instanceID
    local left = run ~= nil and (not run.active or wasAway)
    local done = run ~= nil and (run.ended or (run.finished and run.mode ~= "unranked"))
    if run == nil or run.instanceID ~= instanceID or run.reset or (left and done) or (not run.active and run.left and now - run.left > self.config.restartDelay) then
        run = self:PrepareRun(instanceID, name)
        entering = true
    end

    if entering and self:IsEnabled() then
        run.closed = nil
        self.listMode = nil
        self.viewRun = nil
        self.forced = false
    end

    run.active = true
    run.left = nil
    self.instanceID = instanceID
    self.encounterFailed = false
    self.candidates = self:FindCandidates(instanceID, name)
    self:IndexCandidates()
    self:NarrowWingByMap(run)
    if GetMoney then self.money = GetMoney() end
    self.repSnapshot = self:SnapshotReputation()
    local inCombat = UnitAffectingCombat("player")
    if not IsSecret(inCombat) and inCombat then self:StartRankedRun() end
    self:UpdateVisibility()
    self:NotifyMapChange()
end

function Tracker:GetRankedLock()
    local lock = ACOTABPC and ACOTABPC.DUNGEONRANKEDLOCK
    if type(lock) ~= "table" then return nil end

    return lock
end

function Tracker:IsRankedLocked(run)
    local lock = self:GetRankedLock()

    return lock ~= nil and run ~= nil and lock.id == run.instanceID
end

function Tracker:LockRanked(run)
    if run == nil or run.reset or not run.instanceID or not (run.start or next(run.killed or {}) ~= nil) then return end
    ACOTABPC = ACOTABPC or {}
    ACOTABPC.DUNGEONRANKEDLOCK = {
        id = run.instanceID
    }
end

function Tracker:CreateUnrankedPrompt()
    if self.unrankedPrompt ~= nil then return self.unrankedPrompt end
    local frame = AzerothCompendium:CreateCompendiumDialog("AzerothCompendiumDungeonUnrankedPrompt", AzerothCompendium:Trans("LID_TITLE"))
    if ButtonFrameTemplate_HidePortrait then pcall(ButtonFrameTemplate_HidePortrait, frame) end
    if type(frame.Inset) == "table" then frame.Inset:Hide() end
    frame:SetFrameStrata("DIALOG")
    frame:SetSize(360, 118)
    frame:ClearAllPoints()
    frame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    frame.titleText = self:GetTitleRegion(frame)
    frame.message = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    frame.message:SetPoint("TOPLEFT", frame, "TOPLEFT", 16, -34)
    frame.message:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -16, -34)
    frame.message:SetJustifyH("CENTER")
    frame.message:SetWordWrap(true)
    frame.confirm = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    frame.confirm:SetSize(110, 24)
    frame.confirm:SetPoint("BOTTOMRIGHT", frame, "BOTTOM", -6, 14)
    frame.confirm:SetScript("OnClick", function()
        frame:Hide()
        Tracker:ControlRun("start")
    end)
    frame.cancel = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    frame.cancel:SetSize(110, 24)
    frame.cancel:SetPoint("BOTTOMLEFT", frame, "BOTTOM", 6, 14)
    frame.cancel:SetScript("OnClick", function() frame:Hide() end)
    frame:Hide()
    self.unrankedPrompt = frame
    AzerothCompendium:OnLanguage(function() Tracker:RefreshUnrankedPrompt() end)

    return frame
end

function Tracker:RefreshUnrankedPrompt()
    local frame = self.unrankedPrompt
    if frame == nil or not frame:IsShown() then return end
    if frame.titleText then frame.titleText:SetText(AzerothCompendium:Trans("LID_TITLE")) end
    frame.message:SetText(AzerothCompendium:Trans("LID_DT_CONFIRMUNRANKED"))
    frame.confirm:SetText(YES or OKAY or "Yes")
    frame.cancel:SetText(NO or CANCEL or "No")
    local textHeight = frame.message.GetStringHeight and frame.message:GetStringHeight() or 14
    frame:SetHeight(max(112, ceil(textHeight) + 86))
end

function Tracker:ShowUnrankedPrompt()
    local frame = self:CreateUnrankedPrompt()
    frame:ClearAllPoints()
    frame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    frame:Show()
    frame:Raise()
    self:RefreshUnrankedPrompt()
end

function Tracker:CreateDeletePrompt()
    if self.deletePrompt ~= nil then return self.deletePrompt end
    local frame = AzerothCompendium:CreateCompendiumDialog("AzerothCompendiumDungeonDeletePrompt", AzerothCompendium:Trans("LID_DT_DELETERUN"))
    if ButtonFrameTemplate_HidePortrait then pcall(ButtonFrameTemplate_HidePortrait, frame) end
    if type(frame.Inset) == "table" then frame.Inset:Hide() end
    frame:SetFrameStrata("DIALOG")
    frame:SetSize(360, 118)
    frame:ClearAllPoints()
    frame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    frame.titleText = self:GetTitleRegion(frame)
    frame.message = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    frame.message:SetPoint("TOPLEFT", frame, "TOPLEFT", 16, -34)
    frame.message:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -16, -34)
    frame.message:SetJustifyH("CENTER")
    frame.message:SetWordWrap(true)
    frame.confirm = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    frame.confirm:SetSize(110, 24)
    frame.confirm:SetPoint("BOTTOMRIGHT", frame, "BOTTOM", -6, 14)
    frame.confirm:SetScript("OnClick", function()
        local target = Tracker.pendingDeleteRun
        Tracker.pendingDeleteRun = nil
        frame:Hide()
        if target ~= nil then Tracker:DeleteRun(target) end
    end)
    frame.cancel = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    frame.cancel:SetSize(110, 24)
    frame.cancel:SetPoint("BOTTOMLEFT", frame, "BOTTOM", 6, 14)
    frame.cancel:SetScript("OnClick", function()
        Tracker.pendingDeleteRun = nil
        frame:Hide()
    end)
    frame:SetScript("OnHide", function() Tracker.pendingDeleteRun = nil end)
    frame:Hide()
    self.deletePrompt = frame
    AzerothCompendium:OnLanguage(function() Tracker:RefreshDeletePrompt() end)

    return frame
end

function Tracker:RefreshDeletePrompt()
    local frame = self.deletePrompt
    local run = self.pendingDeleteRun
    if frame == nil or not frame:IsShown() or run == nil then return end
    if frame.titleText then frame.titleText:SetText(AzerothCompendium:Trans("LID_DT_DELETERUN")) end
    local dateText = run == self:GetRun() and AzerothCompendium:Trans("LID_DT_CURRENT") or date("%d.%m.%y %H:%M", run.start or 0)
    local summary = format("%s - %s", self:GetRunTitle(run, true, true), dateText)
    frame.message:SetText(AzerothCompendium:Trans("LID_DT_CONFIRMDELETE", nil, summary))
    frame.confirm:SetText(DELETE or YES or "Delete")
    frame.cancel:SetText(CANCEL or NO or "Cancel")
    local textHeight = frame.message.GetStringHeight and frame.message:GetStringHeight() or 14
    frame:SetHeight(max(112, ceil(textHeight) + 86))
end

function Tracker:RequestDeleteRun(run)
    if type(run) ~= "table" then return end
    local frame = self:CreateDeletePrompt()
    self.pendingDeleteRun = run
    frame:ClearAllPoints()
    frame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    frame:Show()
    frame:Raise()
    self:RefreshDeletePrompt()
end

function Tracker:RequestControl(action)
    local run = self:GetRun()
    if action ~= "start" or run == nil or run.mode == "unranked" or self:IsRankedLocked(run) then
        self:ControlRun(action)

        return
    end

    self:ShowUnrankedPrompt()
end

function Tracker:StartRankedRun()
    local run = self:GetRun()
    if not run or run.start or run.mode or not self:IsCurrentInstance(run) then return end
    run.start = time()
    run.mode = self:IsRankedLocked(run) and "unranked" or "ranked"
    if GetMoney then self.money = GetMoney() end
    self.repSnapshot = self:SnapshotReputation()
end

function Tracker:IsCurrentInstance(run)
    return run.active == true and self.instanceID ~= nil and run.instanceID == self.instanceID
end

function Tracker:ControlRun(action)
    local run = self:GetRun()
    if not run or not self:IsCurrentInstance(run) or run.ended or (run.finished and run.mode ~= "unranked") then return end

    local now = time()
    if action == "start" then
        if run.mode == "unranked" and not run.paused then return end
        run.mode = "unranked"
        run.start = run.start or now
        if run.paused then
            run.pauseTime = (run.pauseTime or 0) + now - run.paused
            run.paused = nil
        end
        if GetMoney then self.money = GetMoney() end
        self.repSnapshot = self:SnapshotReputation()
    elseif run.mode == "unranked" then
        if action == "pause" then
            run.paused = run.paused or now
        elseif action == "end" then
            run.ended = now
            self:OnRunEnded(run, true)
        end
    end

    self:Refresh()
end

function Tracker:GetModeLabel(run)
    local key = "LID_DT_LEGACY"
    if run.mode == "unranked" or (not run.mode and self:IsRankedLocked(run)) then
        key = "LID_DT_UNRANKED"
    elseif run.mode == "ranked" or not run.start then
        key = "LID_DT_RANKED"
    end

    return AzerothCompendium:Trans(key)
end

function Tracker:ShouldStayAway()
    if IsInGroup and IsInGroup() then return true end
    if GetNumGroupMembers and GetNumGroupMembers() > 0 then return true end
    local dead = UnitIsDeadOrGhost("player")

    return not IsSecret(dead) and dead == true
end

function Tracker:EndRun(run)
    self.away = false
    if run == nil or not run.active then return end
    if run.mode == "unranked" and not run.ended then run.paused = run.paused or time() end
    run.active = false
    run.left = time()
end

function Tracker:ResetRun()
    local run = self:GetRun()
    local inside = self.instanceID ~= nil
    self:LockRanked(run)
    self:EndRun(run)
    self:ArchiveRun(run)
    self:HidePostPrompt()
    self.pendingPostRun = nil
    ACOTABPC = ACOTABPC or {}
    ACOTABPC.DUNGEONRUN = nil
    self.viewRun = nil
    self.listMode = nil
    self.instanceID = nil
    if inside then
        self:CheckZone()
    else
        self.forced = false
        self:UpdateVisibility()
        self:NotifyMapChange()
    end
end

function Tracker:CheckAway()
    if not self.away or self.instanceID ~= nil then return end
    if self:ShouldStayAway() then return end
    self:EndRun(self:GetRun())
    self.forced = false
    self:UpdateVisibility()
end

function Tracker:IsTracking()
    local run = self:GetRun()

    return run ~= nil and run.start ~= nil and not run.paused and not run.ended and self:IsCurrentInstance(run)
end

function Tracker:HasKilledWingLock(run, excludeNpcID)
    if type(run) ~= "table" or type(run.killed) ~= "table" or self.npcWing == nil then return false end
    for npcID in pairs(run.killed) do
        if npcID ~= excludeNpcID then
            local wing = self.npcWing[npcID]
            if wing ~= nil and wing ~= 0 then return true end
        end
    end

    return false
end

function Tracker:SetRunWing(wingID)
    if self.viewRun ~= nil then return end
    local run = self:GetRun()
    if run == nil or run.ended or (run.finished and run.mode ~= "unranked") then return end
    if self:HasKilledWingLock(run) then return end
    local valid = false
    for _, inst in ipairs(self:GetRunCandidates(run)) do
        if inst.id == wingID then
            valid = true
            break
        end
    end

    if not valid then return end
    if run.wing == wingID and run.wingManual == true then return end
    local changed = run.wing ~= wingID
    run.wing = wingID
    run.wingManual = true
    if changed then
        run.route = nil
        run.routeName = nil
    end
    self:Refresh()
    self:NotifyMapChange()
    if AzerothCompendium.DungeonMapWidget ~= nil and AzerothCompendium.DungeonMapWidget.CheckWing ~= nil then
        AzerothCompendium.DungeonMapWidget.wingCheckAt = nil
        AzerothCompendium.DungeonMapWidget:CheckWing()
    end
end

function Tracker:NarrowWing(npcID)
    local run = self:GetRun()
    if run == nil or self.candidates == nil or #self.candidates < 2 then return end
    local wing = self.npcWing and self.npcWing[npcID]
    if wing == nil or wing == 0 then return end
    if run.wing == wing then return end
    if run.wing ~= nil and self:HasKilledWingLock(run, npcID) then return end
    run.wing = wing
    run.wingManual = nil
    run.route = nil
    run.routeName = nil
end

function Tracker:NarrowWingByMap(run)
    if run == nil or self.candidates == nil or #self.candidates < 2 or AzerothCompendium.GetCurrentWingID == nil then return false end
    local wing = AzerothCompendium:GetCurrentWingID(run.instanceID, true)
    if wing == nil or run.wing == wing then return false end
    if run.wing ~= nil and (run.wingManual == true or self:HasKilledWingLock(run)) then return false end
    for _, inst in ipairs(self.candidates) do
        if inst.id == wing then
            run.wing = wing
            run.route = nil
            run.routeName = nil
            self:NotifyMapChange()

            return true
        end
    end

    return false
end

function Tracker:GetRunInstanceID(run)
    if run == nil then return nil end
    if run.wing ~= nil then return run.wing end
    local candidates = self:GetRunCandidates(run)
    if #candidates == 1 then return candidates[1].id end

    return run.instanceID
end

function Tracker:CheckFinished(run)
    if run.finished then return end
    local bosses = self:GetBosses(run)
    if #bosses > 0 and self:CountKilled(run, bosses) == #bosses then
        run.finished = time()
        AzerothCompendium:MarkInstanceCleared(self:GetRunInstanceID(run))
        self:UpdateBest(run)
        if run.mode ~= "unranked" then self:OnRunEnded(run, false) end
    end
end

function Tracker:GetBest(run)
    ACOTABPC = ACOTABPC or {}
    if type(ACOTABPC.DUNGEONBESTS) ~= "table" then ACOTABPC.DUNGEONBESTS = {} end
    local key = tostring(run.wing or run.instanceID)
    local route, cfg = self:GetRunRoute(run)
    if route ~= nil and cfg ~= nil and route.key ~= cfg.default then key = key .. ":" .. route.key end
    if run.mode or not run.start then key = "ranked:" .. key end
    local best = ACOTABPC.DUNGEONBESTS[key]
    if type(best) ~= "table" then
        best = {}
        ACOTABPC.DUNGEONBESTS[key] = best
    end

    return best
end

function Tracker:UpdateBest(run)
    if run.mode ~= "ranked" or not run.finished then return end
    local best = self:GetBest(run)
    if (run.xp or 0) > (best.xp or 0) then best.xp = run.xp end
    if (run.rep or 0) > (best.rep or 0) then best.rep = run.rep end
    local total = self:GetTotalGold(run)
    if total > (best.gold or 0) then best.gold = total end
    local duration = self:GetElapsed(run)
    if best.time == nil or duration < best.time then best.time = duration end
end

Tracker.syncPrefix = "ACDTKill"
Tracker.syncQueue = {}

function Tracker:GetSyncChannel()
    if LE_PARTY_CATEGORY_INSTANCE ~= nil and IsInGroup ~= nil and IsInGroup(LE_PARTY_CATEGORY_INSTANCE) then return "INSTANCE_CHAT" end
    if IsInRaid ~= nil and IsInRaid() then return "RAID" end
    if IsInGroup ~= nil and IsInGroup() then return "PARTY" end

    return nil
end

function Tracker:FlushKillSync()
    if #self.syncQueue == 0 or C_ChatInfo == nil or C_ChatInfo.SendAddonMessage == nil then return end
    local channel = self:GetSyncChannel()
    if channel == nil then
        wipe(self.syncQueue)

        return
    end

    if C_ChatInfo.InChatMessagingLockdown ~= nil then
        local locked = C_ChatInfo.InChatMessagingLockdown()
        if IsSecret(locked) or locked then return end
    end

    while #self.syncQueue > 0 do
        local ok = pcall(C_ChatInfo.SendAddonMessage, self.syncPrefix, self.syncQueue[1], channel)
        if not ok then return end
        tremove(self.syncQueue, 1)
    end
end

function Tracker:QueueKillSync(npcID)
    local instanceID = self:GetCurrentInstance()
    if instanceID == nil or self:GetSyncChannel() == nil then return end
    tinsert(self.syncQueue, format("K:%d:%d", instanceID, npcID))
    self:FlushKillSync()
end

function Tracker:OnAddonMessage(prefix, msg)
    if IsSecret(prefix) or prefix ~= self.syncPrefix or IsSecret(msg) or type(msg) ~= "string" then return end
    local instanceID, npcID = strmatch(msg, "^K:(%d+):(%d+)$")
    instanceID, npcID = tonumber(instanceID), tonumber(npcID)
    if instanceID == nil or npcID == nil or instanceID ~= self:GetCurrentInstance() then return end
    self:MarkKilled(npcID, true)
end

function Tracker:MarkKilled(npcID, remote)
    if npcID == nil or not self:IsTracking() then return end
    if self.npcWing == nil or self.npcWing[npcID] == nil then return end
    AzerothCompendium:MarkNpcSeen(npcID)
    local run = self:GetRun()
    if run.killed[npcID] then return end
    run.killed[npcID] = true
    AzerothCompendium:NotifyDailyRealCandidate(npcID, self.npcWing[npcID])
    if not remote then
        AzerothCompendium:RecordOwnKill(npcID)
        self:QueueKillSync(npcID)
    end

    self:NarrowWing(npcID)
    local clearInstID = self.npcWing[npcID]
    if clearInstID == nil or clearInstID == 0 then clearInstID = self:GetRunInstanceID(run) end
    if clearInstID ~= nil and clearInstID ~= 0 and AzerothCompendium:IsInstanceEndBoss(clearInstID, npcID) then AzerothCompendium:MarkInstanceCleared(clearInstID) end
    self:CheckFinished(run)
    self:Refresh()
    self:NotifyMapChange()
end

function Tracker:GetNpcID(guid)
    if type(guid) ~= "string" or IsSecret(guid) then return nil end
    local unitType, _, _, _, _, npcID = strsplit("-", guid)
    if unitType ~= "Creature" and unitType ~= "Vehicle" then return nil end

    return tonumber(npcID)
end

function Tracker:OnUnit(unit)
    if not self:IsTracking() or unit == nil or not UnitExists(unit) then return end
    local npcID = self:GetNpcID(UnitGUID(unit))
    if npcID == nil or self.npcWing == nil or self.npcWing[npcID] == nil then return end
    AzerothCompendium:MarkNpcSeen(npcID)
    local dead = UnitIsDead(unit)
    if IsSecret(dead) then return end
    if dead then
        self:MarkKilled(npcID)
    elseif self:GetRun().wing == nil then
        self:NarrowWing(npcID)
        if self:GetRun().wing ~= nil then
            self:Refresh()
            self:NotifyMapChange()
        end
    end
end

function Tracker:ScanUnits()
    if not self:IsTracking() then return end
    self:OnUnit("target")
    self:OnUnit("mouseover")
    self:OnUnit("focus")
    for index = 1, 5 do
        self:OnUnit("boss" .. index)
    end
    for index = 1, 40 do
        self:OnUnit("nameplate" .. index)
    end
    if IsInRaid ~= nil and IsInRaid() then
        for index = 1, 40 do
            self:OnUnit("raid" .. index .. "target")
        end
    elseif IsInGroup ~= nil and IsInGroup() then
        for index = 1, 4 do
            self:OnUnit("party" .. index .. "target")
        end
    end
end

function Tracker:OnUnitHealth(unit)
    if type(unit) ~= "string" or not self:IsTracking() then return end
    if strfind(unit, "^nameplate") or strfind(unit, "^boss") or strfind(unit, "^party%d+target$") or strfind(unit, "^raid%d+target$") or unit == "target" or unit == "mouseover" or unit == "focus" then self:OnUnit(unit) end
end

function Tracker:OnUnitTarget(unit)
    if type(unit) ~= "string" or not self:IsTracking() then return end
    if strfind(unit, "^party%d+$") or strfind(unit, "^raid%d+$") then self:OnUnit(unit .. "target") end
end

function Tracker:MarkKilledByName(name)
    if not self:IsTracking() or IsSecret(name) or type(name) ~= "string" then return false end
    local target = strlower(strtrim(name))
    if target == "" then return false end
    for _, inst in ipairs(self.candidates or {}) do
        for _, boss in ipairs(inst.bosses or {}) do
            if not boss.trash and not boss.all and type(boss.npcs) == "table" and #boss.npcs > 0 then
                local names = {boss.name, AzerothCompendium:GetBossName(boss)}
                for _, bossName in ipairs(names) do
                    if type(bossName) == "string" and strlower(strtrim(bossName)) == target then
                        self:MarkKilled(boss.npcs[1])

                        return true
                    end
                end
            end
        end
    end

    return false
end

function Tracker:IsGroupWiped()
    if GetNumGroupMembers == nil then return false end
    local count = GetNumGroupMembers()
    if IsSecret(count) or type(count) ~= "number" or count <= 1 then return false end
    local prefix = IsInRaid ~= nil and IsInRaid() and "raid" or "party"
    local dead = 0
    for index = 1, count do
        local isDead = UnitIsDeadOrGhost(prefix .. index)
        if not IsSecret(isDead) and isDead == true then dead = dead + 1 end
    end

    return dead * 2 >= count - 1
end

function Tracker:ScanDamageMeter()
    local failed = self.encounterFailed == true
    self.encounterFailed = false
    if failed or not self:IsTracking() then return end
    if C_DamageMeter == nil or C_DamageMeter.GetCombatSessionFromType == nil or Enum == nil or Enum.DamageMeterSessionType == nil or Enum.DamageMeterType == nil then return end
    if C_InstanceEncounter ~= nil and C_InstanceEncounter.IsEncounterInProgress ~= nil then
        local okEnc, inEnc = pcall(C_InstanceEncounter.IsEncounterInProgress)
        if okEnc and not IsSecret(inEnc) and inEnc then return end
    end

    local playerDead = UnitIsDeadOrGhost("player")
    if not IsSecret(playerDead) and playerDead == true then return end
    if UnitIsFeignDeath ~= nil then
        local feign = UnitIsFeignDeath("player")
        if not IsSecret(feign) and feign == true then return end
    end

    if IsStealthed ~= nil then
        local stealthed = IsStealthed()
        if not IsSecret(stealthed) and stealthed == true then return end
    end

    if self:IsGroupWiped() then return end
    local ok, session = pcall(C_DamageMeter.GetCombatSessionFromType, Enum.DamageMeterSessionType.Current, Enum.DamageMeterType.EnemyDamageTaken)
    if not ok or IsSecret(session) or type(session) ~= "table" or IsSecret(session.combatSources) or type(session.combatSources) ~= "table" then return end
    for _, source in ipairs(session.combatSources) do
        if type(source) == "table" and not IsSecret(source) then
            local npcID = source.sourceCreatureID
            if not IsSecret(npcID) and type(npcID) == "number" and self.npcWing ~= nil and self.npcWing[npcID] ~= nil then self:MarkKilled(npcID) end
        end
    end
end

function Tracker:OnEncounterEnd(encounterName, success, units)
    if not self:IsTracking() or IsSecret(success) then return end
    if success ~= 1 and success ~= true then
        self.encounterFailed = true

        return
    end

    self.encounterFailed = false
    if not IsSecret(units) and type(units) == "table" then
        for _, entry in ipairs(units) do
            if type(entry) == "table" and not IsSecret(entry) then
                local npcID = entry.creatureID
                if not IsSecret(npcID) and type(npcID) == "number" then self:MarkKilled(npcID) end
            end
        end
    end

    self:MarkKilledByName(encounterName)
end

function Tracker:OnHostileDeath(msg)
    if not self:IsTracking() or type(msg) ~= "string" or IsSecret(msg) then return end
    for _, pattern in ipairs(self:GetPatterns().death or {}) do
        local mobName = strmatch(msg, pattern)
        if type(mobName) == "string" and mobName ~= "" and self:MarkKilledByName(mobName) then return end
    end
end

function Tracker:OnLootOpened()
    if not self:IsTracking() or GetLootSourceInfo == nil or GetNumLootItems == nil then return end
    local count = GetNumLootItems()
    if IsSecret(count) or type(count) ~= "number" or count <= 0 then return end
    local stealthed = IsStealthed ~= nil and IsStealthed()
    if IsSecret(stealthed) then stealthed = false end
    local run = self:GetRun()
    run.lootCounted = run.lootCounted or {}
    for slot = 1, count do
        local sources = {pcall(GetLootSourceInfo, slot)}
        local link = GetLootSlotLink and GetLootSlotLink(slot)
        local itemID = type(link) == "string" and not IsSecret(link) and tonumber(strmatch(link, "item:(%d+)"))
        if sources[1] then
            for index = 2, #sources, 2 do
                local guid = sources[index]
                local npcID = self:GetNpcID(guid)
                if not stealthed then self:MarkKilled(npcID) end
                if npcID and not stealthed then AzerothCompendium:NotifyDailyRealCandidate(npcID, self.npcWing and self.npcWing[npcID]) end
                if itemID and npcID and self.npcWing and self.npcWing[npcID] then
                    local key = guid .. ":" .. itemID
                    if not run.lootCounted[key] then
                        run.lootCounted[key] = true
                        AzerothCompendium:RecordOwnDrop(npcID, itemID)
                    end
                end
            end
        end
    end
end

function Tracker:OnXP(msg)
    if not self:IsTracking() or type(msg) ~= "string" or IsSecret(msg) then return end
    local pattern = self:GetPatterns().xp
    if pattern == nil then return end
    local captures = {strmatch(msg, pattern)}
    local mobName = nil
    local amount = nil
    for index = 1, #captures do
        local value = captures[index]
        local num = tonumber(value)
        if num ~= nil then
            amount = num
        elseif mobName == nil and type(value) == "string" and value ~= "" then
            mobName = value
        end
    end

    if mobName ~= nil then self:MarkKilledByName(mobName) end
    if amount then
        local run = self:GetRun()
        run.xp = (run.xp or 0) + amount
        self:UpdateBest(run)
        self:UpdateStats()
    end
end

function Tracker:SnapshotReputation()
    local snapshot = {}
    local count = 0
    if C_Reputation and C_Reputation.GetNumFactions then
        count = C_Reputation.GetNumFactions() or 0
    elseif GetNumFactions then
        count = GetNumFactions() or 0
    end

    if IsSecret(count) or type(count) ~= "number" then return snapshot end
    for index = 1, count do
        local id, name, _, _, _, value, hasRep = AzerothCompendium:ReadReputationEntry(index)
        if id and id ~= 0 and hasRep and not IsSecret(id) and not IsSecret(name) and not IsSecret(value) and type(name) == "string" and type(value) == "number" then
            snapshot[id] = {
                name = name,
                value = value
            }
        end
    end

    return snapshot
end

function Tracker:AddReputation(faction, amount)
    if type(amount) ~= "number" or amount <= 0 or not self:IsTracking() then return end
    local run = self:GetRun()
    run.rep = (run.rep or 0) + amount
    if type(faction) == "string" and faction ~= "" then
        run.factions = type(run.factions) == "table" and run.factions or {}
        run.factions[faction] = (run.factions[faction] or 0) + amount
    end

    self:UpdateBest(run)
    self:UpdateStats()
end

function Tracker:OnReputation(msg)
    if not self:IsTracking() then return end
    if IsSecret(msg) then
        self.repSecret = true

        return
    end

    if type(msg) ~= "string" then return end
    for _, pattern in ipairs(self:GetPatterns().rep) do
        local first, second = strmatch(msg, pattern)
        if first then
            local faction, amount = nil, nil
            if tonumber(first) then
                amount = tonumber(first)
                faction = second
            elseif tonumber(second) then
                faction = first
                amount = tonumber(second)
            end

            if amount and amount > 0 then
                self:AddReputation(faction, amount)

                return
            end
        end
    end
end

function Tracker:OnUpdateFaction()
    if not self:IsTracking() then return end
    local current = self:SnapshotReputation()
    local previous = self.repSnapshot
    self.repSnapshot = current
    if not self.repSecret or previous == nil or not self:IsTracking() then return end
    for id, data in pairs(current) do
        local old = previous[id]
        if old and data.value > old.value then self:AddReputation(data.name, data.value - old.value) end
    end
end

function Tracker:OnMoney()
    if GetMoney == nil then return end
    local money = GetMoney()
    if IsSecret(money) then return end
    local delta = self.money and money - self.money or 0
    self.money = money
    if delta <= 0 or not self:IsTracking() then return end
    local run = self:GetRun()
    run.gold = (run.gold or 0) + delta
    self:UpdateBest(run)
    self:UpdateStats()
end

function Tracker:OnSystem(msg)
    if type(msg) ~= "string" or IsSecret(msg) then return end
    local pattern = self:GetPatterns().reset
    if pattern == nil or not strmatch(msg, pattern) then return end
    if ACOTABPC then ACOTABPC.DUNGEONRANKEDLOCK = nil end
    local run = self:GetRun()
    if run and not run.active then run.reset = true end
end

function Tracker:GetLinkQuality(link)
    local hex = strmatch(link, "|c%x%x(%x%x%x%x%x%x)")
    if hex then return self.qualities[strlower(hex)] end
    local quality = strmatch(link, "|cnIQ(%d)")

    return tonumber(quality)
end

function Tracker:ShortName(name)
    if type(name) ~= "string" or IsSecret(name) then return nil end
    name = strmatch(name, "|h%[?([^%]|]+)%]?|h") or name
    name = gsub(gsub(gsub(name, "|c%x%x%x%x%x%x%x%x", ""), "|r", ""), "[%[%]]", "")
    name = strmatch(name, "^%s*([^%-]-)%s*$") or strmatch(name, "^%s*([^%-]-)%s*%-")
    if name == "" then return nil end

    return name
end

function Tracker:GetUnitClass(name, guid)
    if guid and not IsSecret(guid) and GetPlayerInfoByGUID then
        local ok, _, class = pcall(GetPlayerInfoByGUID, guid)
        if ok and class and not IsSecret(class) then return class end
    end

    name = self:ShortName(name)
    if name == nil then return nil end
    self.classCache = self.classCache or {}
    if self.classCache[name] then return self.classCache[name] end
    local units = {"player"}
    if IsInRaid and IsInRaid() then
        for index = 1, 40 do
            tinsert(units, "raid" .. index)
        end
    else
        for index = 1, 4 do
            tinsert(units, "party" .. index)
        end
    end

    for _, unit in ipairs(units) do
        if UnitExists(unit) then
            local unitName = UnitName(unit)
            local _, class = UnitClass(unit)
            if unitName ~= nil and class ~= nil and not IsSecret(unitName) and not IsSecret(class) then self.classCache[unitName] = class end
            if unitName == name and class ~= nil then return class end
        end
    end

    local ok, _, class = pcall(UnitClass, name)
    if ok and class and not IsSecret(class) then
        self.classCache[name] = class

        return class
    end

    return nil
end

function Tracker:OnLoot(msg, ...)
    local guid = select(11, ...)
    if not self:IsTracking() or type(msg) ~= "string" or IsSecret(msg) then return end
    for _, info in ipairs(self:GetPatterns().loot) do
        local captures = {strmatch(msg, info.pattern)}
        if #captures > 0 then
            local link, winner, count = nil, nil, 1
            for _, capture in ipairs(captures) do
                local itemLink = strmatch(capture, "|c.-|Hitem:.-|h|r")
                if itemLink then
                    link = itemLink
                elseif tonumber(capture) == nil then
                    winner = capture
                else
                    count = tonumber(capture)
                end
            end

            if link then
                if info.pushed and not self:IsQuestItem(link) then return end
                if info.self then
                    winner = UnitName("player")
                    if not info.pushed then self:AddItemGold(self:GetRun(), link, count) end
                end

                local quality = self:GetLinkQuality(link)
                if self:IsAcceptedLoot(quality, link) then
                    local loot = self:GetRun().loot
                    local addCount = max(1, count or 1)
                    local class = self:GetUnitClass(winner, guid)
                    if not self:MergeLoot(loot, link, winner, class, addCount) then
                        tinsert(loot, 1, {
                            link = link,
                            winner = winner,
                            class = class,
                            quality = quality,
                            count = addCount > 1 and addCount or nil
                        })
                    end

                    self:Refresh()
                end

                return
            end
        end
    end
end

function Tracker:GetSellPrice(link)
    local price = select(11, AzerothCompendium:GetItemInfo(link))
    if type(price) == "number" and not IsSecret(price) then return price end

    return nil
end

function Tracker:AddItemGold(run, link, count)
    local function apply(price)
        if price <= 0 then return end
        run.itemGold = (run.itemGold or 0) + price * max(1, count or 1)
        self:UpdateBest(run)
        self:UpdateStats()
    end

    local price = self:GetSellPrice(link)
    if price then
        apply(price)
    elseif Item and Item.CreateFromItemLink then
        local item = Item:CreateFromItemLink(link)
        if item and item.ContinueOnItemLoad then
            item:ContinueOnItemLoad(function()
                local loaded = Tracker:GetSellPrice(link)
                if loaded then apply(loaded) end
            end)
        end
    end
end

function Tracker:GetTotalGold(run)
    return (run.gold or 0) + (run.itemGold or 0)
end

function Tracker:GetPerHour(amount, run)
    if type(amount) ~= "number" or amount <= 0 or type(run) ~= "table" then return 0 end
    local elapsed = self:GetElapsed(run)
    if elapsed <= 0 then return 0 end

    return floor((amount * 3600) / elapsed + 0.5)
end

function Tracker:ShowGoldTooltip(owner)
    local run = self:GetShownRun()
    if run == nil then return end
    GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
    GameTooltip:SetText(AzerothCompendium:Trans("LID_LOOT"))
    GameTooltip:AddDoubleLine(AzerothCompendium:Trans("LID_DT_RAWGOLD"), self:FormatMoney(run.gold or 0), 0.9, 0.9, 0.9, 1, 1, 1)
    GameTooltip:AddDoubleLine(AzerothCompendium:Trans("LID_DT_ITEMGOLD"), self:FormatMoney(run.itemGold or 0), 0.9, 0.9, 0.9, 1, 1, 1)
    GameTooltip:AddDoubleLine(AzerothCompendium:Trans("LID_DT_GOLDPERHOUR"), self:FormatMoney(self:GetPerHour(self:GetTotalGold(run), run)), 0.9, 0.9, 0.9, 1, 1, 1)
    GameTooltip:Show()
end

function Tracker:IsAcceptedLoot(quality, link)
    if quality == nil or quality >= self.config.minQuality then return true end
    if quality ~= 1 then return false end

    return self:IsQuestItem(link)
end

function Tracker:IsQuestItem(link)
    if type(link) ~= "string" then return false end
    local itemID = tonumber(strmatch(link, "item:(%d+)"))
    local classID = itemID and select(6, AzerothCompendium:GetItemInfoInstant(itemID))

    return classID == 12
end

function Tracker:GetLootKey(link, winner)
    local itemID = type(link) == "string" and tonumber(strmatch(link, "item:(%d+)")) or nil
    local name = type(link) == "string" and strmatch(link, "|h%[(.-)%]|h") or ""
    local who = self:ShortName(winner) or winner or ""

    return format("%s|%s|%s", tostring(itemID or link or ""), name, who)
end

function Tracker:MergeLoot(loot, link, winner, class, addCount)
    local key = self:GetLootKey(link, winner)
    for index, existing in ipairs(loot) do
        if self:GetLootKey(existing.link, existing.winner) == key then
            existing.count = (existing.count or 1) + addCount
            if existing.class == nil and class ~= nil then existing.class = class end
            if index > 1 then
                tremove(loot, index)
                tinsert(loot, 1, existing)
            end

            return true
        end
    end

    return false
end

function Tracker:FormatTime(seconds)
    seconds = max(0, floor(seconds))
    local hours = floor(seconds / 3600)
    local minutes = floor(seconds % 3600 / 60)
    if hours > 0 then return format("%d:%02d:%02d", hours, minutes, seconds % 60) end

    return format("%d:%02d", minutes, seconds % 60)
end

function Tracker:GetElapsed(run)
    if not run.start then return 0 end
    local finished = run.mode ~= "unranked" and run.finished
    local stop = run.paused or run.ended or finished or (run.active and time()) or run.left or time()

    return max(0, stop - run.start - (run.pauseTime or 0))
end

function Tracker:FormatMoney(amount)
    amount = max(0, floor(amount or 0))
    local formatters = {}
    if C_CurrencyInfo and C_CurrencyInfo.GetCoinTextureString then formatters[#formatters + 1] = C_CurrencyInfo.GetCoinTextureString end
    if GetMoneyString then formatters[#formatters + 1] = GetMoneyString end
    if GetCoinTextureString then formatters[#formatters + 1] = GetCoinTextureString end
    for _, formatter in ipairs(formatters) do
        local ok, text = pcall(formatter, amount, true)
        if ok and type(text) == "string" and text ~= "" then return text end
    end

    if amount == 0 and GetCoinTextureString then
        local ok, text = pcall(GetCoinTextureString, 1)
        if ok and type(text) == "string" and text ~= "" then return (gsub(text, "1", "0", 1)) end
    end

    return format("%dg %ds %dc", floor(amount / 10000), floor(amount % 10000 / 100), amount % 100)
end

function Tracker:FormatPlainMoney(amount, lang)
    amount = max(0, floor(amount or 0))
    local symbols = self.moneySymbols[lang or self:GetChatLanguage()] or self.moneySymbols.enUS
    local parts = {}
    local units = {{floor(amount / 10000), symbols[1]}, {floor(amount % 10000 / 100), symbols[2]}, {amount % 100, symbols[3]}}
    for _, unit in ipairs(units) do
        if unit[1] > 0 or #parts > 0 then tinsert(parts, unit[1] .. unit[2]) end
    end

    if #parts == 0 then return "0" .. symbols[3] end

    return table.concat(parts, " ")
end

function Tracker:FormatChatMessage(run, richMoney)
    local lang = self:GetChatLanguage()
    local secondText = self:ShowsXP() and format(" %s: %s", AzerothCompendium:Trans("LID_DT_XP", lang), self:FormatNumber(run.xp or 0)) or format(" %s: %s", AzerothCompendium:Trans("LID_REPUTATION", lang), self:FormatNumber(run.rep or 0))
    local moneyText = richMoney and self:FormatMoney(self:GetTotalGold(run)) or self:FormatPlainMoney(self:GetTotalGold(run), lang)
    local routeLabel = self:GetRouteLabel(run, lang)
    local routePrefix = routeLabel ~= nil and routeLabel ~= "" and (routeLabel .. " - ") or ""

    return format("[%s] %s%s: %s%s %s: %s", AzerothCompendium:Trans("LID_TITLE", lang), routePrefix, AzerothCompendium:Trans("LID_DT_TIME", lang), self:FormatTime(self:GetElapsed(run)), secondText, AzerothCompendium:Trans("LID_LOOT", lang), moneyText)
end

function Tracker:GetPostChannel()
    if IsInGroup and LE_PARTY_CATEGORY_INSTANCE and IsInGroup(LE_PARTY_CATEGORY_INSTANCE) then return "INSTANCE_CHAT" end
    if IsInRaid and IsInRaid() then return "RAID" end
    if (IsInGroup and IsInGroup()) or (GetNumPartyMembers and GetNumPartyMembers() > 0) then return "PARTY" end

    return nil
end

function Tracker:IsChatLocked()
    return (InCombatLockdown and InCombatLockdown()) or (C_ChatInfo and C_ChatInfo.InChatMessagingLockdown and C_ChatInfo.InChatMessagingLockdown()) == true
end

function Tracker:NeedsChatHardwareInput(channel)
    if channel == nil then return false end
    local interface = GetBuildInfo and select(4, GetBuildInfo()) or 0

    return type(interface) == "number" and interface >= 120000
end

function Tracker:CreatePostPrompt()
    if self.postPrompt ~= nil then return self.postPrompt end
    local frame = AzerothCompendium:CreateCompendiumDialog("AzerothCompendiumDungeonPostPrompt", AzerothCompendium:Trans("LID_TITLE"))
    if ButtonFrameTemplate_HidePortrait then pcall(ButtonFrameTemplate_HidePortrait, frame) end
    if type(frame.Inset) == "table" then frame.Inset:Hide() end
    frame:SetFrameStrata("DIALOG")
    frame:SetSize(360, 112)
    frame:ClearAllPoints()
    frame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    frame.titleText = self:GetTitleRegion(frame)
    frame.preview = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    frame.preview:SetPoint("TOPLEFT", frame, "TOPLEFT", 16, -34)
    frame.preview:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -16, -34)
    frame.preview:SetJustifyH("CENTER")
    frame.preview:SetWordWrap(true)
    frame.send = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    frame.send:SetSize(180, 26)
    frame.send:SetPoint("BOTTOM", frame, "BOTTOM", 0, 14)
    frame.send:SetScript("OnClick", function() Tracker:PostToChat(frame.run, true) end)
    frame:Hide()
    self.postPrompt = frame
    AzerothCompendium:OnLanguage(function() Tracker:RefreshPostPrompt() end)

    return frame
end

function Tracker:RefreshPostPrompt()
    local frame = self.postPrompt
    if frame == nil or not frame:IsShown() or frame.run == nil then return end
    if frame.titleText then frame.titleText:SetText(AzerothCompendium:Trans("LID_TITLE")) end
    frame.preview:SetText(self:FormatChatMessage(frame.run, false))
    frame.send:SetText(AzerothCompendium:Trans("LID_DT_POSTCHAT"))
    local textHeight = frame.preview.GetStringHeight and frame.preview:GetStringHeight() or 14
    frame:SetHeight(max(106, ceil(textHeight) + 86))
end

function Tracker:ShowPostPrompt(run)
    run = run or self:GetShownRun()
    if run == nil then return end
    local frame = self:CreatePostPrompt()
    frame.run = run
    frame:ClearAllPoints()
    frame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    frame:Show()
    frame:Raise()
    self:RefreshPostPrompt()
end

function Tracker:HidePostPrompt()
    if self.postPrompt ~= nil then
        self.postPrompt.run = nil
        self.postPrompt:Hide()
    end
end

function Tracker:SchedulePendingPostRetry()
    if self.pendingPostTimer or C_Timer == nil or C_Timer.After == nil then return end
    self.pendingPostTimer = true
    C_Timer.After(1, function()
        Tracker.pendingPostTimer = nil
        Tracker:FlushPendingPost()
    end)
end

function Tracker:FlushPendingPost()
    local run = self.pendingPostRun
    if run == nil then return end
    if self:IsChatLocked() then
        self:SchedulePendingPostRetry()

        return
    end

    self.pendingPostRun = nil
    self:PostToChat(run, false)
end

function Tracker:OnRunEnded(run, fromHardware)
    if run == nil or run.autoPosted or not self:IsAutoPostEnabled() then return end
    run.autoPosted = true
    self:PostToChat(run, fromHardware == true)
end

function Tracker:PostToChat(run, fromHardware)
    run = run or self:GetShownRun()
    if run == nil then return end
    local channel = self:GetPostChannel()
    if channel == nil then
        DEFAULT_CHAT_FRAME:AddMessage(self:FormatChatMessage(run, true))
        self:HidePostPrompt()

        return
    end

    if self:IsChatLocked() then
        self.pendingPostRun = run
        self:SchedulePendingPostRetry()

        return
    end

    self.pendingPostRun = nil
    if not fromHardware and self:NeedsChatHardwareInput(channel) then
        self:ShowPostPrompt(run)

        return
    end

    local msg = self:FormatChatMessage(run, false)
    local send = C_ChatInfo and C_ChatInfo.SendChatMessage or SendChatMessage
    if send == nil then return end
    self.autoPostBlocked = false
    self.tryingAutoPost = not fromHardware
    local ok = pcall(send, msg, channel)
    self.tryingAutoPost = nil
    if not ok or self.autoPostBlocked then
        if not fromHardware then self:ShowPostPrompt(run) end

        return
    end

    self:HidePostPrompt()
end

function Tracker:FormatNumber(value)
    if BreakUpLargeNumbers then return BreakUpLargeNumbers(value) end

    return tostring(value)
end

function Tracker:SavePosition()
    local frame = self.frame
    local left, top = frame:GetLeft(), frame:GetTop()
    if left == nil or top == nil then return end
    AzerothCompendium:SetConfig("DUNGEONTRACKERPOS", {left, top})
end

function Tracker:RestorePosition()
    local frame = self.frame
    local pos = AzerothCompendium:GetConfig("DUNGEONTRACKERPOS", nil)
    frame:ClearAllPoints()
    if type(pos) == "table" and pos[1] and pos[2] then
        frame:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", pos[1], pos[2])
    else
        frame:SetPoint("TOPLEFT", UIParent, "TOPRIGHT", -self.config.width - 80, -240)
    end
end

function Tracker:ApplyScale(value)
    local frame = self.frame
    local c = self.config
    value = min(c.scaleMax, max(c.scaleMin, value))
    local left, top = frame:GetLeft(), frame:GetTop()
    local oldScale = frame:GetEffectiveScale()
    frame:SetScale(value)
    if left ~= nil and top ~= nil then
        local scale = frame:GetEffectiveScale()
        frame:ClearAllPoints()
        frame:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", left * oldScale / scale, top * oldScale / scale)
    end
end

function Tracker:IsCollapsed()
    return AzerothCompendium:GetConfig("DUNGEONTRACKERCOLLAPSED", false) == true
end

function Tracker:SetCollapsed(collapsed)
    AzerothCompendium:SetConfig("DUNGEONTRACKERCOLLAPSED", collapsed == true)
    self:Layout()
end

function Tracker:IsBossesCollapsed()
    return AzerothCompendium:GetConfig("DUNGEONTRACKERBOSSESCOLLAPSED", false) == true
end

function Tracker:SetBossesCollapsed(collapsed)
    AzerothCompendium:SetConfig("DUNGEONTRACKERBOSSESCOLLAPSED", collapsed == true)
    self:Layout()
end

function Tracker:GetBossHeaderText(run, bosses, rares, optionals)
    local parts = {}
    if #bosses > 0 then tinsert(parts, format("%s (%d/%d)", AzerothCompendium:Trans("LID_BOSSES"), self:CountKilled(run, bosses), #bosses)) end
    if type(optionals) == "table" and #optionals > 0 then tinsert(parts, format("%s (%d/%d)", AzerothCompendium:Trans("LID_OPTIONAL"), self:CountKilled(run, optionals), #optionals)) end
    if #rares > 0 then tinsert(parts, format("%s (%d/%d)", AzerothCompendium:Trans("LID_DT_RAREBOSSES"), self:CountKilled(run, rares), #rares)) end

    return table.concat(parts, " / ")
end

function Tracker:IsLootCollapsed()
    return AzerothCompendium:GetConfig("DUNGEONTRACKERLOOTCOLLAPSED", false) == true
end

function Tracker:SetLootCollapsed(collapsed)
    AzerothCompendium:SetConfig("DUNGEONTRACKERLOOTCOLLAPSED", collapsed == true)
    self:Layout()
end

function Tracker:IsQualityEnabled(quality)
    if quality < 1 then return false end
    if quality == 1 then return AzerothCompendium:GetConfig("DUNGEONTRACKERQUESTITEMS", true) ~= false end
    local filter = AzerothCompendium:GetConfig("DUNGEONTRACKERQUALITIES", nil)
    if type(filter) == "table" and filter[quality] ~= nil then return filter[quality] == true end

    return quality >= self.config.defaultQuality
end

function Tracker:SetQualityEnabled(quality, enabled)
    if quality == 1 then
        AzerothCompendium:SetConfig("DUNGEONTRACKERQUESTITEMS", enabled == true)
        self:Refresh()

        return
    end

    local filter = AzerothCompendium:GetConfig("DUNGEONTRACKERQUALITIES", nil)
    if type(filter) ~= "table" then
        filter = {}
        for _, q in ipairs(self.qualityOrder) do
            if q > 1 then filter[q] = q >= self.config.defaultQuality end
        end
    end

    filter[quality] = enabled == true
    AzerothCompendium:SetConfig("DUNGEONTRACKERQUALITIES", filter)
    self:Refresh()
end

function Tracker:GetQualityColor(quality)
    local color = ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[quality]
    if color then return color.r, color.g, color.b end
    local fallback = self.qualityFallbacks[quality]
    if fallback then return fallback[1], fallback[2], fallback[3] end

    return 1, 1, 1
end

function Tracker:GetQualityName(quality)
    return _G["ITEM_QUALITY" .. quality .. "_DESC"] or self.qualityNames[quality] or tostring(quality)
end

function Tracker:GetEntryQuality(entry)
    if type(entry) ~= "table" then return nil end
    if type(entry.quality) == "number" then return entry.quality end
    if type(entry.link) == "string" then
        local quality = self:GetLinkQuality(entry.link)
        if quality ~= nil then entry.quality = quality end

        return quality
    end

    return nil
end

function Tracker:AppendFilteredLoot(list, groups, entry, quality)
    local key = self:GetLootKey(entry.link, entry.winner)
    local grouped = groups[key]
    if grouped then
        grouped.count = grouped.count + max(1, entry.count or 1)
        if grouped.class == nil and entry.class ~= nil then grouped.class = entry.class end

        return
    end

    grouped = {
        link = entry.link,
        winner = entry.winner,
        class = entry.class,
        quality = quality,
        count = max(1, entry.count or 1)
    }
    groups[key] = grouped
    tinsert(list, grouped)
end

function Tracker:GetFilteredLoot(run)
    local list = {}
    local total = 0
    local groups = {}
    if type(run) ~= "table" or type(run.loot) ~= "table" then return list, total end
    for _, entry in ipairs(run.loot) do
        local quality = self:GetEntryQuality(entry)
        if self:IsAcceptedLoot(quality, entry.link) then
            total = total + 1
            if quality == nil or self:IsQualityEnabled(min(5, quality)) then self:AppendFilteredLoot(list, groups, entry, quality) end
        end
    end

    return list, total
end

function Tracker:GetSavedSize()
    local size = AzerothCompendium:GetConfig("DUNGEONTRACKERSIZE", nil)
    if type(size) ~= "table" then return self.config.width, nil end

    return size[1] or self.config.width, size[2]
end

function Tracker:SaveSize()
    local frame = self.frame
    AzerothCompendium:SetConfig("DUNGEONTRACKERSIZE", {floor(frame:GetWidth() + 0.5), floor(frame:GetHeight() + 0.5)})
    AzerothCompendium:SetConfig("DUNGEONTRACKERSCALE", frame:GetScale())
    self:SavePosition()
end

function Tracker:GetTitleRegion(frame)
    if type(frame.GetTitleText) == "function" then
        local ok, title = pcall(frame.GetTitleText, frame)
        if ok and title then return title end
    end

    if type(frame.TitleContainer) == "table" and frame.TitleContainer.TitleText then return frame.TitleContainer.TitleText end
    if frame.TitleText then return frame.TitleText end

    return _G[frame:GetName() .. "TitleText"]
end

function Tracker:CreateStat(parent)
    local stat = {}
    stat.label = parent:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    stat.label:SetJustifyH("CENTER")
    stat.value = parent:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
    stat.value:SetPoint("TOP", stat.label, "BOTTOM", 0, -4)
    stat.value:SetJustifyH("CENTER")
    stat.value:SetWordWrap(false)
    stat.best = parent:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    stat.best:SetPoint("TOP", stat.value, "BOTTOM", 0, -4)
    stat.best:SetJustifyH("CENTER")
    stat.best:SetWordWrap(false)

    return stat
end

function Tracker:ShowXPTooltip(owner)
    local run = self:GetShownRun()
    if run == nil then return end
    GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
    GameTooltip:SetText(AzerothCompendium:Trans("LID_DT_MOBXP"))
    GameTooltip:AddDoubleLine(AzerothCompendium:Trans("LID_DT_XPPERHOUR"), self:FormatNumber(self:GetPerHour(run.xp or 0, run)), 0.9, 0.9, 0.9, 1, 1, 1)
    GameTooltip:Show()
end

function Tracker:ShowSecondStatTooltip(owner)
    if self:ShowsXP() then
        self:ShowXPTooltip(owner)

        return
    end

    self:ShowReputationTooltip(owner)
end

function Tracker:ShowReputationTooltip(owner)
    if self:ShowsXP() then return end
    local run = self:GetShownRun()
    if run == nil or type(run.factions) ~= "table" or next(run.factions) == nil then return end
    local list = {}
    for faction, amount in pairs(run.factions) do
        if type(amount) == "number" and amount > 0 then
            tinsert(list, {
                name = faction,
                amount = amount
            })
        end
    end

    if #list == 0 then return end
    sort(list, function(a, b)
        if a.amount ~= b.amount then return a.amount > b.amount end

        return a.name < b.name
    end)

    GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
    GameTooltip:SetText(AzerothCompendium:Trans("LID_REPUTATION"))
    for _, entry in ipairs(list) do
        GameTooltip:AddDoubleLine(entry.name, "+" .. self:FormatNumber(entry.amount), 0.9, 0.9, 0.9, 0.3, 0.8, 1)
    end

    GameTooltip:Show()
end

function Tracker:ShowsXP()
    if type(IsPlayerAtEffectiveMaxLevel) == "function" then
        local ok, atMax = pcall(IsPlayerAtEffectiveMaxLevel)
        if ok and not IsSecret(atMax) and type(atMax) == "boolean" then return not atMax end
    end

    local maxLevel = type(GetMaxPlayerLevel) == "function" and GetMaxPlayerLevel() or AzerothCompendium:GetMaxLevel()
    local level = UnitLevel("player")
    if IsSecret(level) or IsSecret(maxLevel) or type(level) ~= "number" or type(maxLevel) ~= "number" then return true end

    return level < maxLevel
end

Tracker.collapsedNineSliceKeys = {"LeftEdge", "RightEdge", "BottomEdge", "BottomLeftCorner", "BottomRightCorner", "Center"}
Tracker.collapsedTopCornerKeys = {"TopLeftCorner", "TopRightCorner"}
Tracker.collapsedFrameKeys = {"Bg", "LeftBorder", "RightBorder", "BottomBorder", "BotLeftCorner", "BotRightCorner", "BottomLeftCorner", "BottomRightCorner", "BtnCornerLeft", "BtnCornerRight", "ButtonBottomBorder"}

function Tracker:SyncCollapsedCorners(frame, crop)
    local ns = frame and frame.NineSlice
    if ns == nil then return end
    frame.savedTopCorners = frame.savedTopCorners or {}
    local needsRetry = false
    for _, key in ipairs(self.collapsedTopCornerKeys) do
        local corner = ns[key]
        if corner and corner.GetTexCoord and corner.SetTexCoord and corner.GetHeight and corner.SetHeight then
            local saved = frame.savedTopCorners[key]
            if crop then
                if saved == nil then
                    local origH = corner:GetHeight()
                    if origH and origH > 0 then
                        saved = {h = origH, tc = {corner:GetTexCoord()}}
                        frame.savedTopCorners[key] = saved
                    end
                end

                if saved ~= nil then
                    local topY = corner:GetTop()
                    local botY = frame:GetBottom()
                    if topY == nil or botY == nil then needsRetry = true end
                    local cropH = (topY ~= nil and botY ~= nil and topY > botY) and (topY - botY) or self.config.collapsed
                    if cropH > 0 and cropH < saved.h then
                        local frac = cropH / saved.h
                        local tc = saved.tc
                        corner:SetTexCoord(tc[1], tc[2], tc[1] + (tc[3] - tc[1]) * frac, tc[2] + (tc[4] - tc[2]) * frac, tc[5], tc[6], tc[5] + (tc[7] - tc[5]) * frac, tc[6] + (tc[8] - tc[6]) * frac)
                        corner:SetHeight(cropH)
                    end
                end
            elseif saved ~= nil then
                local tc = saved.tc
                corner:SetTexCoord(tc[1], tc[2], tc[3], tc[4], tc[5], tc[6], tc[7], tc[8])
                corner:SetHeight(saved.h)
            end
        end
    end

    if crop and needsRetry and not frame.cornerCropRetry and C_Timer ~= nil and C_Timer.After ~= nil then
        frame.cornerCropRetry = true
        C_Timer.After(0, function()
            frame.cornerCropRetry = nil
            if frame:IsShown() and Tracker:IsCollapsed() and not Tracker.listMode then
                Tracker:SyncCollapsedCorners(frame, not AzerothCompendium.Theme:IsModern())
            end
        end)
    end
end

function Tracker:SyncCollapsedChrome(frame, collapsed)
    if frame == nil then return end
    local hideBody = collapsed == true and not AzerothCompendium.Theme:IsModern()
    if not hideBody and not frame.collapsedChromeHidden then return end
    local ns = frame.NineSlice
    if ns then
        for _, key in ipairs(self.collapsedNineSliceKeys) do
            local region = ns[key]
            if region and region.SetShown then region:SetShown(not hideBody) end
        end
    end

    self:SyncCollapsedCorners(frame, hideBody)
    for _, key in ipairs(self.collapsedFrameKeys) do
        local region = frame[key]
        if region and region.SetShown then
            if hideBody then
                region:Hide()
            elseif not AzerothCompendium.Theme:IsModern() then
                region:Show()
            end
        end
    end

    frame.collapsedChromeHidden = hideBody
end

function Tracker:LayoutHeaderTitle(frame, collapsed)
    if frame == nil or frame.titleText == nil or frame.headerOverlay == nil then return end
    local title = frame.titleText
    local rightAnchor = (collapsed and not self.listMode and frame.headerTime) or frame.runsButton
    local leftPad = AzerothCompendium.Theme:IsModern() and 44 or 12
    title:ClearAllPoints()
    title:SetPoint("LEFT", frame.headerOverlay, "LEFT", leftPad, 0)
    if rightAnchor then title:SetPoint("RIGHT", rightAnchor, "LEFT", -6, 0) end
    title:SetJustifyH("LEFT")
    title:SetWordWrap(false)
end

function Tracker:GetChromeLevel(frame)
    local level = frame:GetFrameLevel() + 30
    if frame.NineSlice then level = max(level, frame.NineSlice:GetFrameLevel() + 10) end
    if frame.CloseButton then level = max(level, frame.CloseButton:GetFrameLevel() + 2) end

    return level
end

function Tracker:SyncChromeLevels(frame)
    if frame == nil then return end
    local level = self:GetChromeLevel(frame)
    for _, child in ipairs({frame.toggle, frame.settingsButton, frame.post, frame.reset, frame.runsButton, frame.headerOverlay, frame.grip}) do
        if child then child:SetFrameLevel(level) end
    end
end

function Tracker:CreateResizeGrip(frame)
    local grip = CreateFrame("Button", nil, frame)
    grip:SetSize(16, 16)
    grip:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -4, 4)
    grip:SetFrameLevel(self:GetChromeLevel(frame))
    grip:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
    grip:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
    grip:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")
    grip:SetScript("OnEnter", function(sel)
        GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
        GameTooltip:ClearLines()
        GameTooltip:AddDoubleLine(AzerothCompendium:Trans("LID_LEFTCLICK"), AzerothCompendium:Trans("LID_RESIZEWINDOW"), 1, 0.82, 0, 1, 1, 1)
        GameTooltip:AddDoubleLine((SHIFT_KEY_TEXT or "Shift") .. " + " .. AzerothCompendium:Trans("LID_LEFTCLICK"), AzerothCompendium:Trans("LID_SCALE"), 1, 0.82, 0, 1, 1, 1)
        GameTooltip:AddDoubleLine(AzerothCompendium:Trans("LID_RIGHTCLICK"), AzerothCompendium:Trans("LID_RESETSIZEANDSCALE"), 1, 0.82, 0, 1, 1, 1)
        GameTooltip:Show()
    end)

    grip:SetScript("OnLeave", function() AzerothCompendium:HideGameTooltip() end)
    grip:SetScript("OnMouseDown", function(sel, button)
        if button == "RightButton" then
            sel.sizing = nil
            Tracker:ApplyScale(1)
            frame:SetWidth(Tracker.config.width)
            frame.userHeight = nil
            AzerothCompendium:SetConfig("DUNGEONTRACKERSIZE", nil)
            AzerothCompendium:SetConfig("DUNGEONTRACKERSCALE", 1)
            Tracker:Layout()
            Tracker:SavePosition()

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
            effectiveScale = scale
        }

        sel:SetScript("OnUpdate", sel.OnSizingUpdate)
    end)

    local function StopSizing(sel)
        sel:SetScript("OnUpdate", nil)
        if sel.sizing == nil then return end
        sel.sizing = nil
        Tracker:SaveSize()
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
        local c = Tracker.config
        if sizing.scaling then
            local w, h = sizing.w * sizing.effectiveScale, sizing.h * sizing.effectiveScale
            local dx, dy = x - sizing.x * sizing.effectiveScale, y - sizing.y * sizing.effectiveScale
            local value = sizing.startScale * (1 + (dx * w - dy * h) / (w * w + h * h))
            value = floor(value / c.scaleStep + 0.5) * c.scaleStep
            if value ~= frame:GetScale() then Tracker:ApplyScale(value) end

            return
        end

        local scale = frame:GetEffectiveScale()
        frame:SetWidth(floor(max(c.minWidth, sizing.w + x / scale - sizing.x) + 0.5))
        frame.userHeight = floor(sizing.h + sizing.y - y / scale + 0.5)
        Tracker:Layout()
    end

    return grip
end

function Tracker:CreateSectionHeader(parent, onClick)
    local header = CreateFrame("Button", nil, parent)
    header:SetHeight(self.config.label)
    header.icon = header:CreateTexture(nil, "ARTWORK")
    header.icon:SetSize(14, 14)
    header.icon:SetPoint("LEFT", header, "LEFT", 0, 0)
    header.label = header:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    header.label:SetPoint("LEFT", header.icon, "RIGHT", 4, 0)
    header:SetScript("OnClick", onClick)

    return header
end

function Tracker:ShowQualityTooltip(button)
    local quality = button.quality
    local r, g, b = self:GetQualityColor(quality)
    local enabled = button.options.get(quality)
    GameTooltip:SetOwner(button, "ANCHOR_RIGHT")
    GameTooltip:ClearLines()
    GameTooltip:AddLine(button.options.getName and button.options.getName(quality) or self:GetQualityName(quality), r, g, b)
    if enabled then
        GameTooltip:AddLine(AzerothCompendium:Trans("LID_DT_QUALITYSHOWN"), 0.25, 1, 0.25)
    else
        GameTooltip:AddLine(AzerothCompendium:Trans("LID_DT_QUALITYHIDDEN"), 0.65, 0.65, 0.65)
    end

    GameTooltip:Show()
end

function Tracker:GetQualityFilterOptions()
    if self.qualityFilterOptions == nil then
        self.qualityFilterOptions = {
            order = self.qualityOrder,
            getName = function(quality)
                if quality == 1 then return ITEM_BIND_QUEST or "Quest Item" end

                return Tracker:GetQualityName(quality)
            end,
            get = function(quality) return Tracker:IsQualityEnabled(quality) end,
            set = function(quality, enabled) Tracker:SetQualityEnabled(quality, enabled) end
        }
    end

    return self.qualityFilterOptions
end

function Tracker:CreateQualityFilters(parent, options)
    options = options or self:GetQualityFilterOptions()
    local order = options.order or self.qualityOrder
    local size = 14
    local gap = 3
    local circle = AzerothCompendium.Theme.MEDIA .. "circle"
    local container = CreateFrame("Frame", nil, parent)
    container:SetSize(#order * size + (#order - 1) * gap, self.config.label)
    local buttons = {}
    for index, quality in ipairs(order) do
        local button = CreateFrame("Button", nil, container)
        button:SetSize(size, size)
        button:SetPoint("LEFT", container, "LEFT", (index - 1) * (size + gap), 0)
        button.quality = quality
        button.options = options
        button.outline = button:CreateTexture(nil, "BACKGROUND")
        button.outline:SetAllPoints()
        button.outline:SetTexture(circle)
        button.outline:SetVertexColor(0, 0, 0, 0.65)
        button.fill = button:CreateTexture(nil, "BORDER")
        button.fill:SetSize(size - 2, size - 2)
        button.fill:SetPoint("CENTER", button, "CENTER", 0, 0)
        button.fill:SetTexture(circle)
        button.hole = button:CreateTexture(nil, "ARTWORK")
        button.hole:SetSize(size - 6, size - 6)
        button.hole:SetPoint("CENTER", button, "CENTER", 0, 0)
        button.hole:SetTexture(circle)
        button.hole:SetVertexColor(0.08, 0.09, 0.11, 0.95)
        button.highlight = button:CreateTexture(nil, "HIGHLIGHT")
        button.highlight:SetAllPoints()
        button.highlight:SetTexture(circle)
        button.highlight:SetBlendMode("ADD")
        button.highlight:SetVertexColor(1, 1, 1, 0.25)
        button:SetScript("OnClick", function(sel)
            sel.options.set(sel.quality, not sel.options.get(sel.quality))
            Tracker:UpdateQualityButtons(buttons)
            if GameTooltip:IsOwned(sel) then Tracker:ShowQualityTooltip(sel) end
        end)

        button:SetScript("OnEnter", function(sel) Tracker:ShowQualityTooltip(sel) end)
        button:SetScript("OnLeave", function() AzerothCompendium:HideGameTooltip() end)
        buttons[index] = button
    end

    return container, buttons
end

function Tracker:UpdateQualityFilters()
    local frame = self.frame
    if frame == nil or frame.qualityButtons == nil then return end
    self:UpdateQualityButtons(frame.qualityButtons)
end

function Tracker:UpdateQualityButtons(buttons)
    for _, button in ipairs(buttons or {}) do
        local r, g, b = self:GetQualityColor(button.quality)
        local enabled = button.options.get(button.quality)
        button.fill:SetVertexColor(r, g, b, enabled and 1 or 0.55)
        button.hole:SetShown(not enabled)
    end
end

function Tracker:CreateFrame()
    if self.frame then return self.frame end
    local c = self.config
    local ui = AzerothCompendium.SharedUI
    local frame = AzerothCompendium:CreateCompendiumDialog("AzerothCompendiumDungeonTracker", "")
    self.frame = frame
    if ButtonFrameTemplate_HidePortrait then pcall(ButtonFrameTemplate_HidePortrait, frame) end
    if type(frame.Inset) == "table" then frame.Inset:Hide() end
    AzerothCompendium:ApplyWidgetLayer(frame, "tracker")
    frame:SetToplevel(false)
    frame:SetMovable(true)
    frame:SetResizable(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", function(sel)
        sel:StopMovingOrSizing()
        Tracker:SavePosition()
        Tracker:RestorePosition()
    end)

    local width, height = self:GetSavedSize()
    frame:SetWidth(max(c.minWidth, width))
    frame.userHeight = height
    frame:SetScale(AzerothCompendium:GetConfig("DUNGEONTRACKERSCALE", 1) or 1)
    self:RestorePosition()
    frame.titleText = self:GetTitleRegion(frame)
    if frame.CloseButton then frame.CloseButton:SetScript("OnClick", function() Tracker:Close() end) end
    frame.toggle = CreateFrame("Button", nil, frame)
    frame.toggle:SetSize(16, 16)
    if frame.CloseButton then
        frame.toggle:SetPoint("RIGHT", frame.CloseButton, "LEFT", -2, 0)
    else
        frame.toggle:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -30, -4)
    end

    frame.toggle:SetFrameLevel(frame:GetFrameLevel() + 30)
    frame.toggle.icon = frame.toggle:CreateTexture(nil, "ARTWORK")
    frame.toggle.icon:SetAllPoints()
    frame.toggle:SetHighlightTexture("Interface\\Buttons\\UI-PlusButton-Hilight", "ADD")
    frame.toggle:SetScript("OnClick", function() Tracker:SetCollapsed(not Tracker:IsCollapsed()) end)
    frame.settingsButton = AzerothCompendium:CreateWidgetSettingsButton(frame, function() Tracker:ToggleSettingsPopover() end)
    frame.settingsButton:SetPoint("RIGHT", frame.toggle, "LEFT", -4, 0)
    frame.post = CreateFrame("Button", nil, frame)
    frame.post:SetSize(18, 18)
    frame.post:SetPoint("RIGHT", frame.settingsButton, "LEFT", -2, 0)
    frame.post:SetFrameLevel(frame:GetFrameLevel() + 30)
    frame.post:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIcon-Chat-Up")
    frame.post:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIcon-Chat-Down")
    frame.post:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
    frame.post:SetScript("OnClick", function() Tracker:PostToChat(nil, true) end)
    frame.post:SetScript("OnEnter", function(sel)
        GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
        GameTooltip:SetText(AzerothCompendium:Trans("LID_DT_POSTCHAT"))
        GameTooltip:Show()
    end)

    frame.post:SetScript("OnLeave", function() AzerothCompendium:HideGameTooltip() end)
    frame.reset = CreateFrame("Button", nil, frame)
    frame.reset:SetSize(18, 18)
    frame.reset:SetPoint("RIGHT", frame.post, "LEFT", -2, 0)
    frame.reset:SetFrameLevel(frame:GetFrameLevel() + 30)
    frame.reset:SetNormalTexture("Interface\\Buttons\\UI-RotationLeft-Button-Up")
    frame.reset:SetPushedTexture("Interface\\Buttons\\UI-RotationLeft-Button-Down")
    frame.reset:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
    frame.reset:SetScript("OnClick", function() Tracker:ResetRun() end)
    frame.reset:SetScript("OnEnter", function(sel)
        GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
        GameTooltip:SetText(AzerothCompendium:Trans("LID_DT_RESET"))
        GameTooltip:Show()
    end)

    frame.reset:SetScript("OnLeave", function() AzerothCompendium:HideGameTooltip() end)
    frame.runsButton = CreateFrame("Button", nil, frame)
    frame.runsButton:SetSize(16, 16)
    frame.runsButton:SetPoint("RIGHT", frame.reset, "LEFT", -2, 0)
    frame.runsButton:SetFrameLevel(frame:GetFrameLevel() + 30)
    frame.runsButton:SetNormalTexture("Interface\\Icons\\INV_Misc_PocketWatch_01")
    frame.runsButton:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
    frame.runsButton:SetScript("OnClick", function()
        if Tracker.listMode then
            Tracker:ShowRun(Tracker.lastViewed)
        else
            Tracker:ShowRuns()
        end
    end)

    frame.runsButton:SetScript("OnEnter", function(sel)
        GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
        GameTooltip:SetText(AzerothCompendium:Trans("LID_DT_RUNS"))
        GameTooltip:Show()
    end)

    frame.runsButton:SetScript("OnLeave", function() AzerothCompendium:HideGameTooltip() end)
    frame.headerOverlay = CreateFrame("Frame", nil, frame)
    frame.headerOverlay:SetPoint("TOP", frame.runsButton, "TOP", 0, 2)
    frame.headerOverlay:SetPoint("BOTTOM", frame.runsButton, "BOTTOM", 0, -2)
    frame.headerOverlay:SetPoint("LEFT", frame, "LEFT", 0, 0)
    frame.headerOverlay:SetPoint("RIGHT", frame, "RIGHT", 0, 0)
    frame.headerOverlay:EnableMouse(false)
    frame.headerTime = frame.headerOverlay:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    frame.headerTime:SetPoint("RIGHT", frame.runsButton, "LEFT", -6, 0)
    frame.runsToolbar = self:CreateRunsToolbar(frame)
    frame.runsToolbar:SetPoint("TOPLEFT", frame, "TOPLEFT", c.side, -c.top)
    frame.runsToolbar:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -c.side, -c.top)
    frame.runsToolbar:SetHeight(c.runsToolbar)
    frame.runsToolbar:Hide()
    frame.runList = ui.CreateScroller(frame, c.runRow, function(parent) return Tracker:CreateRunRow(parent) end, 0, 4)
    frame.runList:SetPoint("TOPLEFT", frame.runsToolbar, "BOTTOMLEFT", 0, -4)
    frame.runList:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -c.side, c.bottom)
    frame.runList:Hide()
    frame.runsEmpty = frame.runList:CreateFontString(nil, "OVERLAY", "GameFontDisable")
    frame.runsEmpty:SetPoint("CENTER", frame.runList, "CENTER", 0, 0)
    frame.content = CreateFrame("Frame", nil, frame)
    frame.content:SetPoint("TOPLEFT", frame, "TOPLEFT", c.side, -c.top)
    frame.content:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -c.side, c.bottom)
    frame.stats = CreateFrame("Frame", nil, frame.content)
    ui.AddContentBorder(frame.stats)
    frame.stats:SetPoint("TOPLEFT", frame.content, "TOPLEFT", 0, 0)
    frame.stats:SetPoint("TOPRIGHT", frame.content, "TOPRIGHT", 0, 0)
    frame.stats:SetHeight(c.stats)
    frame.statColumns = {}
    for index = 1, 3 do
        frame.statColumns[index] = self:CreateStat(frame.stats)
    end

    for index, onEnter in pairs({
        [2] = function(sel) Tracker:ShowSecondStatTooltip(sel) end,
        [3] = function(sel) Tracker:ShowGoldTooltip(sel) end
    }) do
        local hit = CreateFrame("Frame", nil, frame.stats)
        hit:EnableMouse(true)
        hit:RegisterForDrag("LeftButton")
        hit:SetScript("OnDragStart", function() frame:StartMoving() end)
        hit:SetScript("OnDragStop", function()
            frame:StopMovingOrSizing()
            Tracker:SavePosition()
            Tracker:RestorePosition()
        end)
        hit:SetScript("OnEnter", onEnter)
        hit:SetScript("OnLeave", function() AzerothCompendium:HideGameTooltip() end)
        frame.statColumns[index].hit = hit
    end

    frame.wingGroup = CreateFrame("Frame", nil, frame.content)
    frame.wingGroup.acoSegmentGroup = true
    frame.wingGroup.acoSegmentColor = AzerothCompendium.Theme.colors.control
    frame.wingGroup:SetPoint("TOPLEFT", frame.stats, "BOTTOMLEFT", 0, -c.gap)
    frame.wingGroup:SetPoint("TOPRIGHT", frame.stats, "BOTTOMRIGHT", 0, -c.gap)
    frame.wingGroup:SetHeight(22)
    frame.wingGroup:Hide()
    frame.wingButtons = {}
    frame.routeGroup = CreateFrame("Frame", nil, frame.content)
    frame.routeGroup.acoSegmentGroup = true
    frame.routeGroup.acoSegmentColor = AzerothCompendium.Theme.colors.control
    frame.routeGroup:SetPoint("TOPLEFT", frame.stats, "BOTTOMLEFT", 0, -c.gap)
    frame.routeGroup:SetPoint("TOPRIGHT", frame.stats, "BOTTOMRIGHT", 0, -c.gap)
    frame.routeGroup:SetHeight(22)
    frame.routeGroup:Hide()
    frame.routeButtons = {}
    frame.controls = CreateFrame("Frame", nil, frame.content)
    frame.controls:SetPoint("TOPLEFT", frame.stats, "BOTTOMLEFT", 0, -c.gap)
    frame.controls:SetPoint("TOPRIGHT", frame.stats, "BOTTOMRIGHT", 0, -c.gap)
    frame.controls:SetHeight(22)
    for index, action in ipairs({"start", "pause", "end"}) do
        local button = CreateFrame("Button", nil, frame.controls, "UIPanelButtonTemplate")
        button:SetHeight(22)
        button:SetScript("OnClick", function() Tracker:RequestControl(action) end)
        frame.controls[index] = button
    end

    frame.bosses = CreateFrame("Frame", nil, frame.content)
    ui.AddContentBorder(frame.bosses)
    frame.bossHeader = self:CreateSectionHeader(frame.content, function() Tracker:SetBossesCollapsed(not Tracker:IsBossesCollapsed()) end)
    frame.bossLabel = frame.bossHeader.label
    frame.bossLabel:SetPoint("RIGHT", frame.bossHeader, "RIGHT", 0, 0)
    frame.bossLabel:SetJustifyH("LEFT")
    frame.bossLabel:SetWordWrap(false)
    frame.lootHeader = self:CreateSectionHeader(frame.content, function() Tracker:SetLootCollapsed(not Tracker:IsLootCollapsed()) end)
    frame.lootLabel = frame.lootHeader.label
    frame.lootLabel:SetPoint("RIGHT", frame.lootHeader, "RIGHT", 0, 0)
    frame.lootLabel:SetJustifyH("LEFT")
    frame.lootLabel:SetWordWrap(false)
    frame.lootFilters, frame.qualityButtons = self:CreateQualityFilters(frame.content)
    frame.loot = ui.CreateScroller(frame.content, c.lootRow, function(parent) return Tracker:CreateLootRow(parent) end, 0, 4)
    frame.loot:SetPoint("BOTTOMRIGHT", frame.content, "BOTTOMRIGHT", 0, 0)
    frame.lootEmpty = frame.loot:CreateFontString(nil, "OVERLAY", "GameFontDisable")
    frame.lootEmpty:SetPoint("CENTER", frame.loot, "CENTER", 0, 0)
    frame.grip = self:CreateResizeGrip(frame)
    self:SyncChromeLevels(frame)
    frame:HookScript("OnShow", function(sel) Tracker:SyncChromeLevels(sel) end)
    frame:SetScript("OnUpdate", AzerothCompendium.Profile("tracker Frame OnUpdate", function(_, elapsed)
        Tracker.elapsed = Tracker.elapsed + elapsed
        if Tracker.elapsed < 0.5 then return end
        Tracker.elapsed = 0
        if Tracker:NarrowWingByMap(Tracker:GetRun()) then Tracker:Refresh() end
        Tracker:UpdateStats()
    end))

    frame:HookScript("OnShow", function() Tracker:ApplyBackgroundAlpha() end)
    frame:HookScript("OnHide", function()
        if Tracker.settingsPopover then Tracker.settingsPopover:Hide() end
    end)

    frame:Hide()
    self:ApplyBackgroundAlpha()
    AzerothCompendium:OnLanguage(function() Tracker:Refresh() end)

    return frame
end

function Tracker:GetBackgroundAlpha()
    return AzerothCompendium:GetWidgetAlpha("DUNGEONTRACKERALPHA", 1)
end

function Tracker:SetBackgroundAlpha(value)
    AzerothCompendium:SetWidgetAlpha("DUNGEONTRACKERALPHA", value, 1)
    self:ApplyBackgroundAlpha()
end

function Tracker:ApplyBackgroundAlpha()
    AzerothCompendium:ApplyWindowBackgroundAlpha(self.frame, self:GetBackgroundAlpha())
end

function Tracker:ToggleSettingsPopover()
    if self.frame == nil or self.frame.settingsButton == nil then return end
    if self.settingsPopover == nil then self.settingsPopover = AzerothCompendium:CreateAlphaPopover(function() return Tracker:GetBackgroundAlpha() end, function(value) Tracker:SetBackgroundAlpha(value) end, function() return Tracker.frame and Tracker.frame.settingsButton end) end
    self.settingsPopover.Toggle()
end

function Tracker:AcquireIcon(index)
    local icon = self.icons[index]
    if icon then return icon end
    local c = self.config
    local size = c.portrait
    local scale = size / 64
    icon = CreateFrame("Frame", nil, self.frame.bosses)
    icon:SetSize(size, size)
    icon:EnableMouse(true)
    icon.portrait = icon:CreateTexture(nil, "ARTWORK")
    icon.portrait:SetAllPoints(icon)
    if icon.CreateMaskTexture and icon.portrait.AddMaskTexture then
        local mask = icon:CreateMaskTexture()
        mask:SetAllPoints(icon)
        mask:SetTexture(c.mask, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        icon.portrait:AddMaskTexture(mask)
    elseif icon.portrait.SetMask then
        icon.portrait:SetMask(c.mask)
    end

    icon.ring = icon:CreateTexture(nil, "BACKGROUND", nil, 1)
    icon.ring:SetTexture(c.mask)
    icon.ring:SetSize(size + 3, size + 3)
    icon.ring:SetPoint("CENTER", icon, "CENTER", 0, 0)
    icon.dragon = icon:CreateTexture(nil, "OVERLAY", nil, 2)
    icon.dragon:SetSize(256 * scale, 128 * scale)
    icon.dragon:SetPoint("CENTER", icon, "CENTER", -54 * scale, -20 * scale)
    icon.dead = icon:CreateTexture(nil, "OVERLAY", nil, 4)
    icon.dead:SetTexture(c.deadMark)
    icon.dead:SetSize(size * 0.95, size * 0.95)
    icon.dead:SetPoint("CENTER", icon, "CENTER", 0, 0)
    icon.badge = CreateFrame("Frame", nil, icon)
    icon.badge:SetSize(c.badge, c.badge)
    icon.badge:SetPoint("CENTER", icon, "CENTER", 19.5 * scale, -22 * scale)
    icon.badge:SetFrameLevel(icon:GetFrameLevel() + 2)
    icon.badgeRing = icon.badge:CreateTexture(nil, "BORDER")
    icon.badgeRing:SetAllPoints()
    icon.badgeFill = icon.badge:CreateTexture(nil, "ARTWORK")
    icon.badgeFill:SetPoint("TOPLEFT", icon.badge, "TOPLEFT", 1.5, -1.5)
    icon.badgeFill:SetPoint("BOTTOMRIGHT", icon.badge, "BOTTOMRIGHT", -1.5, 1.5)
    icon.badgeFill:SetColorTexture(0.05, 0.04, 0.03, 0.95)
    if icon.badge.CreateMaskTexture and icon.badgeRing.AddMaskTexture then
        for _, texture in ipairs({icon.badgeRing, icon.badgeFill}) do
            local mask = icon.badge:CreateMaskTexture()
            mask:SetAllPoints(texture)
            mask:SetTexture(c.mask, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
            texture:AddMaskTexture(mask)
        end
    end

    icon.badgeText = icon.badge:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    icon.badgeText:SetPoint("CENTER", icon.badge, "CENTER", 0.5, 0)
    local fontFile, _, fontFlags = icon.badgeText:GetFont()
    if fontFile then icon.badgeText:SetFont(fontFile, c.badgeFont, fontFlags) end
    icon.badgeSkull = icon.badge:CreateTexture(nil, "OVERLAY")
    icon.badgeSkull:SetSize(c.badge - 5, c.badge - 5)
    icon.badgeSkull:SetPoint("CENTER", icon.badge, "CENTER", 0, 0)
    icon.badgeSkull:SetTexture("Interface\\TargetingFrame\\UI-TargetingFrame-Skull")
    icon.realBadge = CreateFrame("Frame", nil, icon)
    icon.realBadge:SetSize(c.badge, c.badge)
    icon.realBadge:SetPoint("CENTER", icon, "CENTER", 19.5 * scale, 22 * scale)
    icon.realBadge:SetFrameLevel(icon:GetFrameLevel() + 2)
    icon.realRing = icon.realBadge:CreateTexture(nil, "BORDER")
    icon.realRing:SetAllPoints()
    icon.realFill = icon.realBadge:CreateTexture(nil, "ARTWORK", nil, 0)
    icon.realFill:SetPoint("TOPLEFT", icon.realBadge, "TOPLEFT", 1.5, -1.5)
    icon.realFill:SetPoint("BOTTOMRIGHT", icon.realBadge, "BOTTOMRIGHT", -1.5, 1.5)
    icon.realFill:SetColorTexture(0.05, 0.04, 0.03, 0.95)
    icon.realIcon = icon.realBadge:CreateTexture(nil, "ARTWORK", nil, 1)
    icon.realIcon:SetPoint("TOPLEFT", icon.realBadge, "TOPLEFT", 2, -2)
    icon.realIcon:SetPoint("BOTTOMRIGHT", icon.realBadge, "BOTTOMRIGHT", -2, 2)
    pcall(icon.realIcon.SetTexCoord, icon.realIcon, 0.08, 0.92, 0.08, 0.92)
    icon.realCount = icon.realBadge:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    pcall(icon.realCount.SetDrawLayer, icon.realCount, "ARTWORK", 3)
    icon.realCount:SetAllPoints(icon.realBadge)
    icon.realCount:SetJustifyH("CENTER")
    icon.realCount:SetJustifyV("MIDDLE")
    icon.realCount:SetWordWrap(false)
    if fontFile then icon.realCount:SetFont(fontFile, c.badgeFont, "THICKOUTLINE") end
    icon.realCount:SetTextColor(1, 0.96, 0.72)
    icon.realCount:Hide()
    icon.realCheck = icon.realBadge:CreateTexture(nil, "OVERLAY", nil, 2)
    icon.realCheck:SetSize(c.badge - 2, c.badge - 2)
    icon.realCheck:SetPoint("CENTER", icon.realBadge, "CENTER", 0, 0)
    icon.realCheck:SetTexture(c.ownedMark)
    icon.realCheck:Hide()
    if icon.realBadge.CreateMaskTexture and icon.realRing.AddMaskTexture then
        for _, texture in ipairs({icon.realRing, icon.realFill, icon.realIcon}) do
            local mask = icon.realBadge:CreateMaskTexture()
            mask:SetAllPoints(texture)
            mask:SetTexture(c.mask, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
            texture:AddMaskTexture(mask)
        end
    elseif icon.realRing.SetMask then
        for _, texture in ipairs({icon.realRing, icon.realFill, icon.realIcon}) do
            texture:SetMask(c.mask)
        end
    end

    icon.realBadge:Hide()
    icon:SetScript("OnEnter", function(sel) Tracker:ShowBossTooltip(sel) end)
    icon:SetScript("OnLeave", function() AzerothCompendium:HideGameTooltip() end)
    self.icons[index] = icon

    return icon
end

function Tracker:ShowBossTooltip(icon)
    local entry = icon.entry
    if entry == nil then return end
    GameTooltip:SetOwner(icon, "ANCHOR_RIGHT")
    if icon.concealed then
        GameTooltip:AddLine("???", 1, 0.82, 0)
        GameTooltip:AddLine(AzerothCompendium:Trans("LID_SPOILERFREE"), 0.7, 0.7, 0.7)
        GameTooltip:Show()

        return
    end

    GameTooltip:AddLine(AzerothCompendium:GetBossName(entry.boss), 1, 0.82, 0)
    local levelText = AzerothCompendium:FormatBossLevel(AzerothCompendium:GetBossLevel(entry.boss))
    if levelText ~= nil then GameTooltip:AddLine(levelText, 1, 1, 1) end
    if entry.optional then
        local c = self.config.optionalRing
        GameTooltip:AddLine(AzerothCompendium:Trans("LID_OPTIONAL"), c[1], c[2], c[3])
    end
    if icon.realInfo ~= nil and AzerothCompendium.AddBossDailyRealTooltipLine ~= nil then
        AzerothCompendium:AddBossDailyRealTooltipLine(GameTooltip, icon.realInfo)
    end
    if icon.killed then GameTooltip:AddLine(DEAD or "Dead", 1, 0.25, 0.25) end
    GameTooltip:Show()
end

function Tracker:UpdateBadge(icon, entry)
    local style = self.ranks[entry.rank] or self.ranks[0]
    local level = AzerothCompendium:GetBossLevel(entry.boss)
    local skull = entry.rank == 3 or (level ~= nil and level >= self.config.skullLevel)
    if level == nil and not skull then
        icon.badge:Hide()

        return
    end

    local ringColor = entry.optional and self.config.optionalRing or style.ring
    icon.badgeRing:SetColorTexture(ringColor[1], ringColor[2], ringColor[3], 1)
    icon.badgeSkull:SetShown(skull)
    icon.badgeText:SetShown(not skull)
    if not skull then
        icon.badgeText:SetText(level)
        icon.badgeText:SetTextColor(AzerothCompendium:GetLevelDifficultyColor(level))
    end

    icon.badge:Show()
end

function Tracker:UpdateRealBadge(icon, entry)
    local realInfo = AzerothCompendium.GetBossDailyRealStatus ~= nil and AzerothCompendium:GetBossDailyRealStatus(entry.boss, entry.inst) or nil
    icon.realInfo = realInfo
    if realInfo == nil then
        icon.realBadge:Hide()

        return
    end

    local collected = realInfo.collected == true
    if collected then
        icon.realRing:SetColorTexture(0.28, 0.85, 0.38, 1)
    else
        icon.realRing:SetColorTexture(0.95, 0.78, 0.28, 1)
    end

    icon.realIcon:SetTexture(realInfo.icon or "Interface\\Icons\\INV_Misc_Coin_16")
    icon.realIcon:SetDesaturated(collected)
    icon.realIcon:SetAlpha(collected and 0.55 or 1)
    local worth = tonumber(realInfo.worth) or 1
    if worth > 1 then
        icon.realCount:SetText(tostring(worth))
        icon.realCount:SetAlpha(collected and 0.65 or 1)
        icon.realCount:Show()
    else
        icon.realCount:Hide()
    end

    icon.realCheck:SetShown(collected)
    icon.realBadge:Show()
end

function Tracker:IsBossConcealed(entry, killed)
    return not killed and type(ACOTABPC) == "table" and ACOTABPC.SPOILERFREE == true and not AzerothCompendium:IsBossFound(entry.boss)
end

function Tracker:UpdateIcon(icon, entry, killed)
    icon.entry = entry
    icon.killed = killed
    icon.concealed = self:IsBossConcealed(entry, killed)
    if icon.concealed then
        icon.portrait:SetTexture(self.config.fallback)
        icon.portrait:SetDesaturated(true)
        icon.portrait:SetVertexColor(0.5, 0.5, 0.5)
        icon.ring:SetVertexColor(0.55, 0.5, 0.4, 1)
        icon.ring:SetDesaturated(true)
        icon.dragon:Hide()
        icon.badge:Hide()
        icon.realInfo = nil
        icon.realBadge:Hide()
        icon.dead:Hide()
        icon:Show()

        return
    end

    local applied = false
    if entry.boss.model ~= nil and SetPortraitTextureFromCreatureDisplayID then applied = pcall(SetPortraitTextureFromCreatureDisplayID, icon.portrait, entry.boss.model) end
    if not applied then icon.portrait:SetTexture(self.config.fallback) end
    icon.portrait:SetDesaturated(killed)
    local shade = killed and 0.6 or 1
    icon.portrait:SetVertexColor(shade, shade, shade)
    local style = self.ranks[entry.rank]
    local ringColor = entry.optional and self.config.optionalRing or (style or self.ranks[0]).ring
    icon.ring:SetVertexColor(ringColor[1], ringColor[2], ringColor[3], 1)
    icon.ring:SetDesaturated(killed)
    if style and style.dragon and AzerothCompendium:IsBossDragonShown(entry.rank) then
        icon.dragon:SetTexture(self.config.media .. style.dragon)
        icon.dragon:Show()
    else
        icon.dragon:Hide()
    end

    self:UpdateBadge(icon, entry)
    self:UpdateRealBadge(icon, entry)
    icon.dead:SetShown(killed)
    icon:Show()
end

function Tracker:PlaceIcons(run, list, index, top, width)
    local c = self.config
    local layout = c.iconLayout
    local lines, line = {}, nil
    for _, entry in ipairs(list) do
        local killed = self:IsKilled(run, entry.boss)
        local style = self.ranks[entry.rank]
        local wide = style ~= nil and style.dragon ~= nil and not self:IsBossConcealed(entry, killed) and AzerothCompendium:IsBossDragonShown(entry.rank)
        local cell = c.portrait + layout.gap + (wide and layout.left + layout.right or 0)
        if line == nil or (line.width > 0 and line.width + cell > width) then
            line = {
                items = {},
                width = 0,
                height = c.portrait + layout.gap,
                up = 0
            }

            tinsert(lines, line)
        end

        tinsert(line.items, {
            entry = entry,
            killed = killed,
            wide = wide
        })

        line.width = line.width + cell
        if wide then
            line.height = c.portrait + layout.gap + layout.up + layout.down
            line.up = layout.up
        end
    end

    for _, current in ipairs(lines) do
        local x = c.panelPad + (width - current.width) / 2
        for _, item in ipairs(current.items) do
            index = index + 1
            local icon = self:AcquireIcon(index)
            icon:ClearAllPoints()
            icon:SetPoint("CENTER", self.frame.bosses, "TOPLEFT", x + layout.gap / 2 + (item.wide and layout.left or 0) + c.portrait / 2, top - layout.gap / 2 - current.up - c.portrait / 2)
            self:UpdateIcon(icon, item.entry, item.killed)
            x = x + c.portrait + layout.gap + (item.wide and layout.left + layout.right or 0)
        end

        top = top - current.height
    end

    return top, index
end

function Tracker:GetItemTexture(link)
    if type(link) ~= "string" then return nil end
    local itemID = tonumber(strmatch(link, "item:(%d+)"))
    local item = C_Item or {}
    local lookups = {{item.GetItemIconByID, itemID}, {GetItemIcon, itemID}, {item.GetItemInfoInstant, link, 5}, {GetItemInfoInstant, link, 5}}
    for _, lookup in ipairs(lookups) do
        if lookup[1] and lookup[2] then
            local result = {pcall(lookup[1], lookup[2])}
            local texture = result[1] and result[(lookup[3] or 1) + 1]
            if texture then return texture end
        end
    end

    return nil
end

function Tracker:CreateLootRow(parent)
    local c = self.config
    local row = CreateFrame("Button", nil, parent)
    row:SetHeight(c.lootRow)
    row:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
    row.icon = row:CreateTexture(nil, "ARTWORK")
    row.icon:SetSize(c.lootRow - 4, c.lootRow - 4)
    row.icon:SetPoint("LEFT", row, "LEFT", 4, 0)
    row.winner = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.winner:SetPoint("RIGHT", row, "RIGHT", -6, 0)
    row.winner:SetJustifyH("RIGHT")
    row.winner:SetWordWrap(false)
    row.winner:SetWidth(90)
    row.text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.text:SetPoint("LEFT", row.icon, "RIGHT", 6, 0)
    row.text:SetPoint("RIGHT", row.winner, "LEFT", -6, 0)
    row.text:SetJustifyH("LEFT")
    row.text:SetWordWrap(false)
    row:SetScript("OnEnter", function(sel)
        if sel.link == nil then return end
        GameTooltip:SetOwner(sel, "ANCHOR_LEFT")
        GameTooltip:SetHyperlink(sel.link)
        GameTooltip:Show()
    end)

    row:SetScript("OnLeave", function() AzerothCompendium:HideGameTooltip() end)
    row:SetScript("OnClick", function(sel)
        if sel.link and HandleModifiedItemClick then HandleModifiedItemClick(sel.link) end
    end)

    function row:Update(entry)
        self.link = entry.link
        self.icon:SetTexture(Tracker:GetItemTexture(entry.link) or Tracker.config.fallback)
        local count = entry.count or 1
        self.text:SetText(count > 1 and format("%dx %s", count, entry.link) or entry.link)
        if entry.class == nil then entry.class = Tracker:GetUnitClass(entry.winner) end
        self.winner:SetText(Tracker:ShortName(entry.winner) or "")
        local color = entry.class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[entry.class]
        if color then
            self.winner:SetTextColor(color.r, color.g, color.b)
        else
            self.winner:SetTextColor(0.9, 0.9, 0.9)
        end
    end

    return row
end

function Tracker:FormatPerHour(valueText)
    return AzerothCompendium:Trans("LID_DT_PERHOUR", nil, valueText)
end

function Tracker:FormatRunInfo(run, bosses)
    local secondText
    if self:ShowsXP() then
        local xp = run.xp or 0
        local xpPerHour = self:FormatPerHour(self:FormatNumber(self:GetPerHour(xp, run)))
        secondText = format("%s %s (%s)   ", self:FormatNumber(xp), AzerothCompendium:Trans("LID_DT_XP"), xpPerHour)
    else
        secondText = format("%s %s   ", self:FormatNumber(run.rep or 0), AzerothCompendium:Trans("LID_REPUTATION"))
    end

    local totalGold = self:GetTotalGold(run)
    local goldPerHour = self:FormatPerHour(self:FormatMoney(self:GetPerHour(totalGold, run)))
    local goldText = format("%s (%s)", self:FormatMoney(totalGold), goldPerHour)

    return format("%s   %s   %s %d/%d   %s%s", self:GetModeLabel(run), self:FormatTime(self:GetElapsed(run)), AzerothCompendium:Trans("LID_BOSSES"), self:CountKilled(run, bosses), #bosses, secondText, goldText)
end

function Tracker:GetRunSortOption(key)
    for _, option in ipairs(self.runSortOptions) do
        if option.key == key then return option end
    end

    return self.runSortOptions[1]
end

function Tracker:GetRunGroupOption(key)
    for _, option in ipairs(self.runGroupOptions) do
        if option.key == key then return option end
    end

    return self.runGroupOptions[1]
end

function Tracker:GetRunsSort()
    return self:GetRunSortOption(AzerothCompendium:GetConfig("DUNGEONRUNS_SORT", "date")).key
end

function Tracker:GetRunsSortDir()
    local dir = AzerothCompendium:GetConfig("DUNGEONRUNS_SORTDIR", nil)
    if dir == "asc" or dir == "desc" then return dir end

    return self:GetRunSortOption(self:GetRunsSort()).defaultDir or "desc"
end

function Tracker:SetRunsSort(key)
    local option = self:GetRunSortOption(key)
    if option.key == self:GetRunsSort() then
        self:ToggleRunsSortDir()

        return
    end

    AzerothCompendium:SetConfig("DUNGEONRUNS_SORT", option.key)
    AzerothCompendium:SetConfig("DUNGEONRUNS_SORTDIR", option.defaultDir or "desc")
    if self.listMode and self.frame ~= nil and self.frame:IsShown() then self:RefreshRuns() end
end

function Tracker:ToggleRunsSortDir()
    local nextDir = self:GetRunsSortDir() == "asc" and "desc" or "asc"
    AzerothCompendium:SetConfig("DUNGEONRUNS_SORTDIR", nextDir)
    if self.listMode and self.frame ~= nil and self.frame:IsShown() then self:RefreshRuns() end
end

function Tracker:GetRunsGroup()
    return self:GetRunGroupOption(AzerothCompendium:GetConfig("DUNGEONRUNS_GROUP", "none")).key
end

function Tracker:SetRunsGroup(key)
    local option = self:GetRunGroupOption(key)
    AzerothCompendium:SetConfig("DUNGEONRUNS_GROUP", option.key)
    if self.listMode and self.frame ~= nil and self.frame:IsShown() then self:RefreshRuns() end
end

function Tracker:IsRunGroupCollapsed(groupMode, groupKey)
    return self.collapsedRunGroups[format("%s:%s", tostring(groupMode), tostring(groupKey))] == true
end

function Tracker:ToggleRunGroup(groupMode, groupKey)
    local key = format("%s:%s", tostring(groupMode), tostring(groupKey))
    self.collapsedRunGroups[key] = not self.collapsedRunGroups[key]
    if self.listMode and self.frame ~= nil and self.frame:IsShown() then self:RefreshRuns() end
end

function Tracker:BuildRunMeta(run, index)
    local bosses = self:GetBosses(run)
    local killed = self:CountKilled(run, bosses)
    local totalBosses = #bosses
    local xp = run.xp or 0
    local totalGold = self:GetTotalGold(run)
    local dungeon = self:GetRunTitle(run, false, false)
    local fullTitle = self:GetRunTitle(run, true, true)

    return {
        run = run,
        index = index,
        current = run == self:GetRun(),
        start = run.start or 0,
        elapsed = self:GetElapsed(run),
        xp = xp,
        xph = self:GetPerHour(xp, run),
        rep = run.rep or 0,
        gold = totalGold,
        goldh = self:GetPerHour(totalGold, run),
        bosses = bosses,
        killed = killed,
        totalBosses = totalBosses,
        bossRatio = totalBosses > 0 and (killed / totalBosses) or 0,
        lootCount = type(run.loot) == "table" and #run.loot or 0,
        dungeon = dungeon,
        dungeonLower = strlower(dungeon),
        fullTitle = fullTitle,
        fullTitleLower = strlower(fullTitle)
    }
end

function Tracker:GetRunSortValue(meta, sortKey)
    if sortKey == "dungeon" then return meta.dungeonLower end
    if sortKey == "timer" then return meta.elapsed end
    if sortKey == "gold" then return meta.gold end
    if sortKey == "goldh" then return meta.goldh end
    if sortKey == "xp" then return meta.xp end
    if sortKey == "xph" then return meta.xph end
    if sortKey == "rep" then return meta.rep end
    if sortKey == "bosses" then return meta.killed end
    if sortKey == "loot" then return meta.lootCount end

    return meta.start
end

function Tracker:CompareRunMeta(a, b, sortKey, descending)
    local av = self:GetRunSortValue(a, sortKey)
    local bv = self:GetRunSortValue(b, sortKey)
    if av ~= bv then
        if descending then return av > bv end

        return av < bv
    end

    if sortKey == "dungeon" and a.fullTitleLower ~= b.fullTitleLower then
        if descending then return a.fullTitleLower > b.fullTitleLower end

        return a.fullTitleLower < b.fullTitleLower
    end

    if sortKey == "bosses" and a.bossRatio ~= b.bossRatio then
        if descending then return a.bossRatio > b.bossRatio end

        return a.bossRatio < b.bossRatio
    end

    if a.start ~= b.start then return a.start > b.start end
    if a.fullTitleLower ~= b.fullTitleLower then return a.fullTitleLower < b.fullTitleLower end

    return a.index < b.index
end

function Tracker:GetRunGroupInfo(meta, groupMode, todayKey, yesterdayKey)
    if groupMode == "dungeon" then return meta.dungeonLower, meta.dungeon, meta.dungeonLower, false end
    if groupMode == "route" then return meta.fullTitleLower, meta.fullTitle, meta.fullTitleLower, false end
    if groupMode == "date" then
        local dayKey = meta.start > 0 and date("%Y-%m-%d", meta.start) or "0000-00-00"
        local label = "?"
        if dayKey == todayKey then
            label = AzerothCompendium:Trans("LID_DT_TODAY")
        elseif dayKey == yesterdayKey then
            label = AzerothCompendium:Trans("LID_DT_YESTERDAY")
        elseif meta.start > 0 then
            label = date("%d.%m.%y", meta.start)
        end

        return dayKey, label, dayKey, true
    end

    if groupMode == "timer" then
        local minLabel = AzerothCompendium:Trans("LID_DT_MIN")
        if meta.elapsed < 900 then return "1", format("< 15 %s", minLabel), 1, false end
        if meta.elapsed < 1800 then return "2", format("15-30 %s", minLabel), 2, false end
        if meta.elapsed < 3600 then return "3", format("30-60 %s", minLabel), 3, false end

        return "4", format("60+ %s", minLabel), 4, false
    end

    if groupMode == "gold" then
        if meta.gold >= 200000 then return "1", format("%s+", self:FormatMoney(200000)), 1, false end
        if meta.gold >= 50000 then return "2", format("%s - %s", self:FormatMoney(50000), self:FormatMoney(200000)), 2, false end
        if meta.gold >= 10000 then return "3", format("%s - %s", self:FormatMoney(10000), self:FormatMoney(50000)), 3, false end
        if meta.gold > 0 then return "4", format("< %s", self:FormatMoney(10000)), 4, false end

        return "5", self:FormatMoney(0), 5, false
    end

    if groupMode == "xp" then
        local xpLabel = AzerothCompendium:Trans("LID_DT_XP")
        if meta.xp >= 30000 then return "1", format("%s+ %s", self:FormatNumber(30000), xpLabel), 1, false end
        if meta.xp >= 15000 then return "2", format("%s - %s %s", self:FormatNumber(15000), self:FormatNumber(30000), xpLabel), 2, false end
        if meta.xp >= 5000 then return "3", format("%s - %s %s", self:FormatNumber(5000), self:FormatNumber(15000), xpLabel), 3, false end
        if meta.xp > 0 then return "4", format("< %s %s", self:FormatNumber(5000), xpLabel), 4, false end

        return "5", format("0 %s", xpLabel), 5, false
    end

    if groupMode == "mode" then
        local run = meta.run
        if run.mode == "unranked" or (not run.mode and self:IsRankedLocked(run)) then return "unranked", AzerothCompendium:Trans("LID_DT_UNRANKED"), 2, false end
        if run.mode == "ranked" or not run.start then return "ranked", AzerothCompendium:Trans("LID_DT_RANKED"), 1, false end

        return "legacy", AzerothCompendium:Trans("LID_DT_LEGACY"), 3, false
    end

    if groupMode == "status" then
        if meta.current then return "current", AzerothCompendium:Trans("LID_DT_CURRENT"), 1, false end
        if meta.run.finished or meta.run.ended then return "done", AzerothCompendium:Trans("LID_DT_STATUS_DONE"), 2, false end

        return "incomplete", AzerothCompendium:Trans("LID_DT_STATUS_INCOMPLETE"), 3, false
    end

    return "", "", 0, false
end

function Tracker:BuildRunListEntries(runs)
    local metas = {}
    for index, run in ipairs(runs) do
        tinsert(metas, self:BuildRunMeta(run, index))
    end

    local sortKey = self:GetRunsSort()
    local descending = self:GetRunsSortDir() == "desc"
    sort(metas, function(a, b) return Tracker:CompareRunMeta(a, b, sortKey, descending) end)

    local groupMode = self:GetRunsGroup()
    if groupMode == "none" then
        local entries = {}
        for _, meta in ipairs(metas) do
            tinsert(entries, meta.run)
        end

        return entries
    end

    local now = time()
    local todayKey = date("%Y-%m-%d", now)
    local yesterdayKey = date("%Y-%m-%d", now - 86400)
    local groups, byKey = {}, {}
    for _, meta in ipairs(metas) do
        local groupKey, label, orderKey, orderDesc = self:GetRunGroupInfo(meta, groupMode, todayKey, yesterdayKey)
        local group = byKey[groupKey]
        if group == nil then
            group = {
                key = groupKey,
                title = label,
                orderKey = orderKey,
                orderDesc = orderDesc,
                items = {},
                totalTime = 0,
                totalXP = 0,
                totalRep = 0,
                totalGold = 0
            }
            byKey[groupKey] = group
            tinsert(groups, group)
        end

        tinsert(group.items, meta)
        group.totalTime = group.totalTime + meta.elapsed
        group.totalXP = group.totalXP + meta.xp
        group.totalRep = group.totalRep + meta.rep
        group.totalGold = group.totalGold + meta.gold
    end

    local reverseGroupOrder = false
    if groupMode == "date" and sortKey == "date" then
        reverseGroupOrder = not descending
    elseif (groupMode == "dungeon" or groupMode == "route") and sortKey == "dungeon" then
        reverseGroupOrder = descending
    elseif groupMode == "timer" and sortKey == "timer" then
        reverseGroupOrder = descending
    elseif groupMode == "gold" and (sortKey == "gold" or sortKey == "goldh") then
        reverseGroupOrder = not descending
    elseif groupMode == "xp" and (sortKey == "xp" or sortKey == "xph") then
        reverseGroupOrder = not descending
    end

    sort(groups, function(a, b)
        if a.orderKey ~= b.orderKey then
            local desc = a.orderDesc
            if reverseGroupOrder then desc = not desc end
            if desc then return a.orderKey > b.orderKey end

            return a.orderKey < b.orderKey
        end

        return a.title < b.title
    end)

    local entries = {}
    local c = self.config
    for _, group in ipairs(groups) do
        local collapsed = self:IsRunGroupCollapsed(groupMode, group.key)
        tinsert(entries, {
            isHeader = true,
            groupMode = groupMode,
            groupKey = group.key,
            title = group.title,
            count = #group.items,
            collapsed = collapsed,
            totalTime = group.totalTime,
            totalXP = group.totalXP,
            totalRep = group.totalRep,
            totalGold = group.totalGold,
            rowHeight = c.runGroupRow
        })

        if not collapsed then
            for _, meta in ipairs(group.items) do
                tinsert(entries, meta.run)
            end
        end
    end

    return entries
end

function Tracker:ShowRunGroupTooltip(owner, entry)
    if entry == nil or not entry.isHeader then return end
    local count = max(1, entry.count or 1)
    local totalTime = entry.totalTime or 0
    local avgTime = floor(totalTime / count + 0.5)
    GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
    GameTooltip:SetText(format("%s (%d)", entry.title or "", entry.count or 0))
    GameTooltip:AddDoubleLine(AzerothCompendium:Trans("LID_DT_AVGTIME"), self:FormatTime(avgTime), 0.9, 0.9, 0.9, 1, 1, 1)
    GameTooltip:AddDoubleLine(format("%s %s", AzerothCompendium:Trans("LID_DT_TOTAL"), AzerothCompendium:Trans("LID_DT_TIME")), self:FormatTime(totalTime), 0.9, 0.9, 0.9, 1, 1, 1)
    if self:ShowsXP() then
        local totalXP = entry.totalXP or 0
        local avgXP = floor(totalXP / count + 0.5)
        local xpPerHour = totalTime > 0 and floor((totalXP * 3600) / totalTime + 0.5) or 0
        GameTooltip:AddDoubleLine(AzerothCompendium:Trans("LID_DT_XP"), format("%s (%s)", self:FormatNumber(totalXP), self:FormatPerHour(self:FormatNumber(xpPerHour))), 0.9, 0.9, 0.9, 1, 1, 1)
        GameTooltip:AddDoubleLine(format("%s %s", AzerothCompendium:Trans("LID_DT_AVERAGE"), AzerothCompendium:Trans("LID_DT_XP")), self:FormatNumber(avgXP), 0.9, 0.9, 0.9, 1, 1, 1)
    else
        local totalRep = entry.totalRep or 0
        local avgRep = floor(totalRep / count + 0.5)
        GameTooltip:AddDoubleLine(AzerothCompendium:Trans("LID_REPUTATION"), self:FormatNumber(totalRep), 0.9, 0.9, 0.9, 1, 1, 1)
        GameTooltip:AddDoubleLine(format("%s %s", AzerothCompendium:Trans("LID_DT_AVERAGE"), AzerothCompendium:Trans("LID_REPUTATION")), self:FormatNumber(avgRep), 0.9, 0.9, 0.9, 1, 1, 1)
    end

    local totalGold = entry.totalGold or 0
    local avgGold = floor(totalGold / count + 0.5)
    local goldPerHour = totalTime > 0 and floor((totalGold * 3600) / totalTime + 0.5) or 0
    GameTooltip:AddDoubleLine(AzerothCompendium:Trans("LID_DT_SORT_GOLD"), format("%s (%s)", self:FormatMoney(totalGold), self:FormatPerHour(self:FormatMoney(goldPerHour))), 0.9, 0.9, 0.9, 1, 1, 1)
    GameTooltip:AddDoubleLine(format("%s %s", AzerothCompendium:Trans("LID_DT_AVERAGE"), AzerothCompendium:Trans("LID_DT_SORT_GOLD")), self:FormatMoney(avgGold), 0.9, 0.9, 0.9, 1, 1, 1)
    GameTooltip:Show()
end

function Tracker:BuildRunsMenuEntries(kind)
    local entries = {}
    local list = kind == "group" and self.runGroupOptions or self.runSortOptions
    local active = kind == "group" and self:GetRunsGroup() or self:GetRunsSort()
    for _, option in ipairs(list) do
        local key = option.key
        tinsert(entries, {
            text = AzerothCompendium:Trans(option.label),
            checked = function() return (kind == "group" and Tracker:GetRunsGroup() or Tracker:GetRunsSort()) == key end,
            func = function()
                if kind == "group" then
                    Tracker:SetRunsGroup(key)
                else
                    Tracker:SetRunsSort(key)
                end
            end
        })
    end

    return entries, active
end

function Tracker:CreateRunsDropdown(parent, kind)
    local modern = AzerothCompendium:CheckTemplates("WowStyle1DropdownTemplate")
    local dropdown = CreateFrame(modern and "DropdownButton" or "Button", nil, parent, modern and "WowStyle1DropdownTemplate" or "UIPanelButtonTemplate")
    dropdown:SetHeight(self.config.runsToolbar)
    if modern and dropdown.SetupMenu then
        dropdown:SetupMenu(function(_, root)
            local entries = Tracker:BuildRunsMenuEntries(kind)
            for _, entry in ipairs(entries) do
                root:CreateRadio(entry.text, entry.checked, entry.func)
            end
        end)
    else
        dropdown:SetScript("OnClick", function(sel)
            local entries = Tracker:BuildRunsMenuEntries(kind)
            AzerothCompendium:ShowContextMenu(sel, entries)
        end)
        dropdown.arrow = dropdown:CreateTexture(nil, "ARTWORK")
        dropdown.arrow:SetSize(14, 14)
        dropdown.arrow:SetPoint("RIGHT", dropdown, "RIGHT", -3, 0)
        dropdown.arrow:SetTexture("Interface\\Buttons\\UI-ScrollBar-ScrollDownButton-Up")
    end

    dropdown:HookScript("OnEnter", function(sel)
        GameTooltip:SetOwner(sel, "ANCHOR_BOTTOM")
        if kind == "group" then
            local opt = Tracker:GetRunGroupOption(Tracker:GetRunsGroup())
            GameTooltip:SetText(AzerothCompendium:Trans("LID_DT_GROUPBY"), 1, 0.82, 0)
            GameTooltip:AddLine(AzerothCompendium:Trans(opt.label), 1, 1, 1)
        else
            local opt = Tracker:GetRunSortOption(Tracker:GetRunsSort())
            local dirKey = Tracker:GetRunsSortDir() == "asc" and "LID_SORTASCENDING" or "LID_SORTDESCENDING"
            GameTooltip:SetText(AzerothCompendium:Trans("LID_DT_SORTBY"), 1, 0.82, 0)
            GameTooltip:AddLine(format("%s (%s)", AzerothCompendium:Trans(opt.label), AzerothCompendium:Trans(dirKey)), 1, 1, 1)
        end

        GameTooltip:Show()
    end)

    dropdown:HookScript("OnLeave", function() AzerothCompendium:HideGameTooltip() end)

    return dropdown
end

function Tracker:CreateRunsToolbar(parent)
    local bar = CreateFrame("Frame", nil, parent)
    bar.groupBtn = self:CreateRunsDropdown(bar, "group")
    bar.sortBtn = self:CreateRunsDropdown(bar, "sort")
    bar.dirBtn = CreateFrame("Button", nil, bar, "UIPanelButtonTemplate")
    bar.dirBtn:SetSize(24, self.config.runsToolbar)
    bar.dirBtn.icon = bar.dirBtn:CreateTexture(nil, "ARTWORK")
    bar.dirBtn.icon:SetSize(18, 18)
    bar.dirBtn.icon:SetPoint("CENTER", bar.dirBtn, "CENTER", 0, 0)
    bar.dirBtn:SetScript("OnClick", function() Tracker:ToggleRunsSortDir() end)
    bar.dirBtn:SetScript("OnEnter", function(sel)
        GameTooltip:SetOwner(sel, "ANCHOR_BOTTOM")
        local dirKey = Tracker:GetRunsSortDir() == "asc" and "LID_SORTASCENDING" or "LID_SORTDESCENDING"
        GameTooltip:SetText(AzerothCompendium:Trans(dirKey), 1, 0.82, 0)
        GameTooltip:Show()
    end)

    bar.dirBtn:SetScript("OnLeave", function() AzerothCompendium:HideGameTooltip() end)

    return bar
end

function Tracker:LayoutRunsToolbar(frame)
    local bar = frame.runsToolbar
    if bar == nil then return end
    local c = self.config
    local innerWidth = max(120, frame:GetWidth() - c.side * 2)
    local dirW = 24
    local gap = 4
    local groupW = max(48, floor((innerWidth - dirW - gap * 2) / 2))
    local sortW = max(48, innerWidth - groupW - dirW - gap * 2)
    bar.groupBtn:ClearAllPoints()
    bar.groupBtn:SetPoint("TOPLEFT", bar, "TOPLEFT", 0, 0)
    bar.groupBtn:SetSize(groupW, c.runsToolbar)
    bar.sortBtn:ClearAllPoints()
    bar.sortBtn:SetPoint("TOPLEFT", bar.groupBtn, "TOPRIGHT", gap, 0)
    bar.sortBtn:SetSize(sortW, c.runsToolbar)
    bar.dirBtn:ClearAllPoints()
    bar.dirBtn:SetPoint("TOPRIGHT", bar, "TOPRIGHT", 0, 0)
    bar.dirBtn:SetSize(dirW, c.runsToolbar)
    local groupOpt = self:GetRunGroupOption(self:GetRunsGroup())
    local sortOpt = self:GetRunSortOption(self:GetRunsSort())
    local groupLabel = format("%s: %s", AzerothCompendium:Trans("LID_DT_GROUP"), AzerothCompendium:Trans(groupOpt.label))
    local sortLabel = format("%s: %s", AzerothCompendium:Trans("LID_DT_SORT"), AzerothCompendium:Trans(sortOpt.label))
    if bar.groupBtn.OverrideText then
        bar.groupBtn:OverrideText(groupLabel)
    else
        bar.groupBtn:SetText(groupLabel)
    end

    if bar.sortBtn.OverrideText then
        bar.sortBtn:OverrideText(sortLabel)
    else
        bar.sortBtn:SetText(sortLabel)
    end

    local dir = self:GetRunsSortDir() == "asc" and "Up" or "Down"
    bar.dirBtn.icon:SetTexture("Interface\\Buttons\\UI-ScrollBar-Scroll" .. dir .. "Button-Up")
    local theme = AzerothCompendium.Theme
    if theme ~= nil and theme:IsModern() and theme.Scan ~= nil and theme.ApplyRecord ~= nil and (bar.groupBtn.acoTheme == nil or bar.sortBtn.acoTheme == nil or bar.dirBtn.acoTheme == nil) then
        local prev = #theme.records
        theme:Scan(bar)
        for i = prev + 1, #theme.records do
            theme:ApplyRecord(theme.records[i], true)
        end
    end
end

function Tracker:CreateRunRow(parent)
    local row = CreateFrame("Button", nil, parent)
    row:SetHeight(self.config.runRow)
    row:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
    row.headerBg = row:CreateTexture(nil, "BACKGROUND", nil, -6)
    row.headerBg:SetAllPoints(row)
    row.headerBg:SetColorTexture(0.12, 0.12, 0.16, 0.55)
    row.headerBg:Hide()
    row.headerIcon = row:CreateTexture(nil, "ARTWORK")
    row.headerIcon:SetSize(12, 12)
    row.headerIcon:SetPoint("LEFT", row, "LEFT", 4, 0)
    row.headerIcon:Hide()
    row.headerText = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    row.headerText:SetPoint("LEFT", row.headerIcon, "RIGHT", 4, 0)
    row.headerText:SetPoint("RIGHT", row, "RIGHT", -6, 0)
    row.headerText:SetJustifyH("LEFT")
    row.headerText:SetWordWrap(false)
    row.headerText:SetTextColor(0.94, 0.80, 0.56)
    row.headerText:Hide()
    row.icon = row:CreateTexture(nil, "ARTWORK")
    row.icon:SetSize(16, 16)
    row.icon:SetPoint("TOPLEFT", row, "TOPLEFT", 4, -3)
    row.delete = CreateFrame("Button", nil, row)
    row.delete:SetSize(16, 16)
    row.delete:SetPoint("TOPRIGHT", row, "TOPRIGHT", -4, -3)
    row.delete:SetHitRectInsets(-3, -3, -3, -3)
    row.delete:SetNormalTexture("Interface\\Buttons\\UI-GroupLoot-Pass-Up")
    row.delete:SetPushedTexture("Interface\\Buttons\\UI-GroupLoot-Pass-Down")
    row.delete:SetHighlightTexture("Interface\\Buttons\\UI-GroupLoot-Pass-Highlight", "ADD")
    row.delete:SetScript("OnClick", function()
        if row.run ~= nil then Tracker:RequestDeleteRun(row.run) end
    end)
    row.delete:SetScript("OnEnter", function(sel)
        GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
        GameTooltip:SetText(AzerothCompendium:Trans("LID_DT_DELETERUN"))
        GameTooltip:Show()
    end)
    row.delete:SetScript("OnLeave", function() AzerothCompendium:HideGameTooltip() end)
    row.date = row:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    row.date:SetPoint("RIGHT", row.delete, "LEFT", -6, 0)
    row.date:SetJustifyH("RIGHT")
    row.date:SetWordWrap(false)
    row.title = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    row.title:SetPoint("LEFT", row.icon, "RIGHT", 4, 0)
    row.title:SetPoint("RIGHT", row.date, "LEFT", -6, 0)
    row.title:SetJustifyH("LEFT")
    row.title:SetWordWrap(false)
    row.info = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.info:SetPoint("TOPLEFT", row.icon, "BOTTOMLEFT", 2, -4)
    row.info:SetPoint("RIGHT", row, "RIGHT", -6, 0)
    row.info:SetJustifyH("LEFT")
    row.info:SetWordWrap(false)
    row:SetScript("OnClick", function(sel)
        if sel.entry ~= nil and sel.entry.isHeader then
            Tracker:ToggleRunGroup(sel.entry.groupMode, sel.entry.groupKey)

            return
        end

        if sel.run ~= nil then Tracker:ShowRun(sel.run) end
    end)
    row:SetScript("OnEnter", function(sel)
        if sel.entry ~= nil and sel.entry.isHeader then Tracker:ShowRunGroupTooltip(sel, sel.entry) end
    end)
    row:SetScript("OnLeave", function(sel)
        if sel.entry ~= nil and sel.entry.isHeader then AzerothCompendium:HideGameTooltip() end
    end)
    function row:Update(entry)
        self.entry = entry
        if type(entry) == "table" and entry.isHeader then
            self.run = nil
            self.icon:Hide()
            self.delete:Hide()
            self.date:Hide()
            self.title:Hide()
            self.info:Hide()
            self.headerBg:Show()
            AzerothCompendium.Theme:SetCollapseIcon(self.headerIcon, entry.collapsed == true)
            self.headerIcon:Show()
            self.headerText:SetText(format("%s (%d)", entry.title or "", entry.count or 0))
            self.headerText:Show()
            if self.stripe then self.stripe:Hide() end

            return
        end

        self.run = entry
        self.headerBg:Hide()
        self.headerIcon:Hide()
        self.headerText:Hide()
        if self.stripe then self.stripe:Show() end
        self.icon:Show()
        self.delete:Show()
        self.date:Show()
        self.title:Show()
        self.info:Show()
        local current = entry == Tracker:GetRun()
        local bosses = Tracker:GetBosses(entry)
        self.icon:SetTexture((entry.finished or entry.ended) and "Interface\\RaidFrame\\ReadyCheck-Ready" or "Interface\\RaidFrame\\ReadyCheck-Waiting")
        self.title:SetText(Tracker:GetRunTitle(entry, true, true))
        self.date:SetText(current and AzerothCompendium:Trans("LID_DT_CURRENT") or date("%d.%m.%y %H:%M", entry.start or 0))
        self.info:SetText(Tracker:FormatRunInfo(entry, bosses))
    end

    return row
end

function Tracker:ShowRuns()
    self.listMode = true
    self.forced = true
    local frame = self:CreateFrame()
    frame:Show()
    frame:Raise()
    self:Refresh()
end

function Tracker:ShowRun(run)
    self.listMode = nil
    self.viewRun = run ~= self:GetRun() and run or nil
    self.lastViewed = run
    self.forced = true
    self:UpdateVisibility()
    if self.frame then self.frame:Raise() end
end

function Tracker:RefreshRuns()
    local frame = self.frame
    local c = self.config
    local runs = self:GetAllRuns()
    if frame.titleText then frame.titleText:SetText(format("%s (%d)", AzerothCompendium:Trans("LID_DT_RUNS"), #runs)) end
    self:SyncCollapsedChrome(frame, false)
    self:LayoutHeaderTitle(frame, false)
    frame.content:Hide()
    frame.headerTime:Hide()
    frame.post:Hide()
    frame.reset:Hide()
    frame.toggle:Hide()
    frame.grip:Show()
    if frame.runsToolbar ~= nil then
        frame.runsToolbar:Show()
        self:LayoutRunsToolbar(frame)
    end

    frame.runList:Show()
    frame.runsEmpty:SetText(AzerothCompendium:Trans("LID_DT_NORUNS"))
    frame.runsEmpty:SetShown(#runs == 0)
    local minHeight = c.top + c.runsToolbar + 4 + c.bottom + c.runRow * 2
    if frame.SetResizeBounds then
        frame:SetResizeBounds(c.minWidth, minHeight, 0, 0)
    elseif frame.SetMinResize then
        frame:SetMinResize(c.minWidth, minHeight)
    end

    frame:SetHeight(max(minHeight, frame.userHeight or c.runsHeight))
    frame.runList.data = self:BuildRunListEntries(runs)
    frame.runList:Refresh()
end

function Tracker:UpdateStats()
    local frame = self.frame
    local run = self:GetShownRun()
    if frame == nil or run == nil or not frame:IsShown() or self.listMode then return end
    local columns = frame.statColumns
    local best = run.mode == "unranked" and {} or self:GetBest(run)
    local elapsed = self:FormatTime(self:GetElapsed(run))
    local showXP = self:ShowsXP()
    local secondValue = showXP and (run.xp or 0) or (run.rep or 0)
    local secondBest = showXP and best.xp or best.rep
    columns[1].value:SetText(elapsed)
    columns[2].value:SetText(self:FormatNumber(secondValue))
    columns[3].value:SetText(self:FormatMoney(self:GetTotalGold(run)))
    columns[1].best:SetText(AzerothCompendium:Trans("LID_DT_BEST", nil, best.time and self:FormatTime(best.time) or "-"))
    columns[2].best:SetText(AzerothCompendium:Trans("LID_DT_BEST", nil, secondBest and self:FormatNumber(secondBest) or "-"))
    columns[3].best:SetText(AzerothCompendium:Trans("LID_DT_BEST", nil, best.gold and self:FormatMoney(best.gold) or "-"))
    frame.headerTime:SetText(format("%s · %s", self:GetModeLabel(run), elapsed))
    if run.ended or (run.finished and run.mode ~= "unranked") then
        columns[1].value:SetTextColor(0.25, 1, 0.25)
    else
        columns[1].value:SetTextColor(1, 1, 1)
    end

    if GameTooltip and GameTooltip.IsShown and GameTooltip:IsShown() and GameTooltip.GetOwner then
        local owner = GameTooltip:GetOwner()
        if owner ~= nil and (owner.IsMouseOver == nil or owner:IsMouseOver()) then
            if owner == columns[2].hit then
                self:ShowSecondStatTooltip(owner)
            elseif owner == columns[3].hit then
                self:ShowGoldTooltip(owner)
            end
        end
    end
end

function Tracker:LayoutWingButtons(frame, candidates, run, editable, innerWidth)
    local count = #candidates
    local gap = 2
    local btnWidth = max(40, (innerWidth - gap * (count - 1)) / count)
    local modern = AzerothCompendium.Theme:IsModern()
    local created = false
    for index, inst in ipairs(candidates) do
        local button = frame.wingButtons[index]
        if button == nil then
            button = CreateFrame("Button", nil, frame.wingGroup, "UIPanelButtonTemplate")
            button:SetHeight(22)
            button.acoSegment = function() return button.wingActive == true end
            button:SetScript("OnClick", function(sel) Tracker:SetRunWing(sel.wingID) end)
            frame.wingButtons[index] = button
            created = true
        end

        local active = run.wing == inst.id
        button.wingID = inst.id
        button.wingActive = active
        button:ClearAllPoints()
        button:SetPoint("TOPLEFT", frame.wingGroup, "TOPLEFT", (index - 1) * (btnWidth + gap), 0)
        button:SetWidth(btnWidth)
        button:SetText(AzerothCompendium:GetInstanceWingName(inst) or AzerothCompendium:GetInstanceName(inst) or "")
        button:SetEnabled(editable)
        if active then
            button:LockHighlight()
            button:SetNormalFontObject("GameFontHighlightSmall")
        else
            button:UnlockHighlight()
            button:SetNormalFontObject(modern and "GameFontDisableSmall" or "GameFontNormalSmall")
        end

        button:Show()
    end

    for index = count + 1, #frame.wingButtons do
        frame.wingButtons[index]:Hide()
    end

    if modern then
        local theme = AzerothCompendium.Theme
        local needsScan = created or frame.wingGroup.acoTheme == nil
        if not needsScan then
            for index = 1, count do
                if frame.wingButtons[index].acoTheme == nil then
                    needsScan = true
                    break
                end
            end
        end
        if needsScan and theme.Scan ~= nil and theme.ApplyRecord ~= nil then
            local prev = #theme.records
            theme:Scan(frame.wingGroup)
            for i = prev + 1, #theme.records do
                theme:ApplyRecord(theme.records[i], true)
            end
        end
    end
    for index = 1, count do
        AzerothCompendium.Theme:UpdateFrame(frame.wingButtons[index])
    end
end

function Tracker:LayoutRouteButtons(frame, routeCfg, activeRoute, editable, innerWidth)
    local list = routeCfg.list
    local count = #list
    local gap = 2
    local btnWidth = max(40, (innerWidth - gap * (count - 1)) / count)
    local modern = AzerothCompendium.Theme:IsModern()
    local created = false
    for index, entry in ipairs(list) do
        local button = frame.routeButtons[index]
        if button == nil then
            button = CreateFrame("Button", nil, frame.routeGroup, "UIPanelButtonTemplate")
            button:SetHeight(22)
            button.acoSegment = function() return button.routeActive == true end
            button:SetScript("OnClick", function(sel) Tracker:SetRunRoute(sel.routeKey) end)
            frame.routeButtons[index] = button
            created = true
        end

        local active = activeRoute ~= nil and activeRoute.key == entry.key
        button.routeKey = entry.key
        button.routeActive = active
        button:ClearAllPoints()
        button:SetPoint("TOPLEFT", frame.routeGroup, "TOPLEFT", (index - 1) * (btnWidth + gap), 0)
        button:SetWidth(btnWidth)
        button:SetText(entry.label ~= nil and AzerothCompendium:Trans(entry.label) or entry.name or entry.key or "")
        button:SetEnabled(editable)
        if active then
            button:LockHighlight()
            button:SetNormalFontObject("GameFontHighlightSmall")
        else
            button:UnlockHighlight()
            button:SetNormalFontObject(modern and "GameFontDisableSmall" or "GameFontNormalSmall")
        end

        button:Show()
    end

    for index = count + 1, #frame.routeButtons do
        frame.routeButtons[index]:Hide()
    end

    if modern then
        local theme = AzerothCompendium.Theme
        local needsScan = created or frame.routeGroup.acoTheme == nil
        if not needsScan then
            for index = 1, count do
                if frame.routeButtons[index].acoTheme == nil then
                    needsScan = true
                    break
                end
            end
        end
        if needsScan and theme.Scan ~= nil and theme.ApplyRecord ~= nil then
            local prev = #theme.records
            theme:Scan(frame.routeGroup)
            for i = prev + 1, #theme.records do
                theme:ApplyRecord(theme.records[i], true)
            end
        end
    end
    for index = 1, count do
        AzerothCompendium.Theme:UpdateFrame(frame.routeButtons[index])
    end
end

function Tracker:Layout()
    local frame = self.frame
    if frame == nil or frame.layingOut then return end
    if self.listMode then
        self:RefreshRuns()

        return
    end

    frame.layingOut = true
    local c = self.config
    local collapsed = self:IsCollapsed()
    if frame.runsToolbar ~= nil then frame.runsToolbar:Hide() end
    frame.runList:Hide()
    frame.post:Show()
    frame.reset:SetShown(self.viewRun == nil)
    frame.toggle:Show()
    AzerothCompendium.Theme:SetCollapseIcon(frame.toggle.icon, collapsed)
    frame.content:SetShown(not collapsed)
    frame.grip:SetShown(not collapsed)
    frame.headerTime:SetShown(collapsed)
    if collapsed then
        frame:SetHeight(AzerothCompendium.Theme:IsModern() and c.collapsedModern or c.collapsed)
        self:SyncCollapsedChrome(frame, true)
        self:LayoutHeaderTitle(frame, true)
        frame.layingOut = false

        return
    end

    self:SyncCollapsedChrome(frame, false)
    self:LayoutHeaderTitle(frame, false)

    local innerWidth = frame:GetWidth() - c.side * 2
    local columnWidth = innerWidth / 3
    for index, column in ipairs(frame.statColumns) do
        column.label:Show()
        column.value:Show()
        column.best:Show()
        column.label:ClearAllPoints()
        column.label:SetPoint("TOP", frame.stats, "TOPLEFT", columnWidth * (index - 0.5), -8)
        column.label:SetWidth(columnWidth - 8)
        column.value:SetWidth(columnWidth - 8)
        column.best:SetWidth(columnWidth - 8)
        if column.hit then
            column.hit:ClearAllPoints()
            column.hit:SetPoint("TOPLEFT", frame.stats, "TOPLEFT", columnWidth * (index - 1), 0)
            column.hit:SetPoint("BOTTOMLEFT", frame.stats, "BOTTOMLEFT", columnWidth * (index - 1), 0)
            column.hit:SetWidth(columnWidth)
        end
    end

    local run = self:GetShownRun()
    local candidates = self:GetRunCandidates(run)
    local hasWings = run.instanceID == 229 and type(candidates) == "table" and #candidates > 1
    local wingEditable = hasWings and not self.viewRun and not run.ended and (run.mode == "unranked" or not run.finished) and not self:HasKilledWingLock(run)
    local anchor = frame.stats
    if frame.wingGroup ~= nil then
        frame.wingGroup:SetShown(hasWings)
        if hasWings then
            frame.wingGroup:ClearAllPoints()
            frame.wingGroup:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -c.gap)
            frame.wingGroup:SetPoint("TOPRIGHT", anchor, "BOTTOMRIGHT", 0, -c.gap)
            self:LayoutWingButtons(frame, candidates, run, wingEditable, innerWidth)
            anchor = frame.wingGroup
        end
    end

    local route, routeCfg = self:GetRunRoute(run)
    local hasRoutes = routeCfg ~= nil and type(routeCfg.list) == "table" and #routeCfg.list > 1
    local routeEditable = hasRoutes and not self.viewRun and not run.ended and (run.mode == "unranked" or not run.finished)
    frame.routeGroup:SetShown(hasRoutes)
    if hasRoutes then
        frame.routeGroup:ClearAllPoints()
        frame.routeGroup:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -c.gap)
        frame.routeGroup:SetPoint("TOPRIGHT", anchor, "BOTTOMRIGHT", 0, -c.gap)
        self:LayoutRouteButtons(frame, routeCfg, route, routeEditable, innerWidth)
        anchor = frame.routeGroup
    end
    local unranked = run.mode == "unranked"
    local controls = not self.viewRun and self:IsCurrentInstance(run) and not run.ended and (unranked or not run.finished)
    frame.controls:SetShown(controls)
    if controls then
        frame.controls:ClearAllPoints()
        frame.controls:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -c.gap)
        frame.controls:SetPoint("TOPRIGHT", anchor, "BOTTOMRIGHT", 0, -c.gap)
        anchor = frame.controls
        for index, button in ipairs(frame.controls) do
            button:SetWidth(columnWidth - 2)
            button:SetPoint("TOPLEFT", frame.controls, "TOPLEFT", (index - 1) * columnWidth + 1, 0)
        end
        frame.controls[1]:SetWidth(unranked and columnWidth - 2 or innerWidth - 2)
        frame.controls[1]:SetText(AzerothCompendium:Trans(unranked and "LID_DT_RESUME" or "LID_DT_STARTUNRANKED"))
        frame.controls[2]:SetShown(unranked)
        frame.controls[3]:SetShown(unranked)
        frame.controls[1]:SetEnabled(not unranked or run.paused ~= nil)
        frame.controls[2]:SetText(AzerothCompendium:Trans("LID_DT_PAUSE"))
        frame.controls[2]:SetEnabled(unranked and not run.paused)
        frame.controls[3]:SetText(AzerothCompendium:Trans("LID_DT_END"))
        frame.controls[3]:SetEnabled(unranked)
    end
    local bosses, optionals, rares = self.bossList or {}, self.optionalList or {}, self.rareList or {}
    local bossesCollapsed = self:IsBossesCollapsed()
    local iconWidth = innerWidth - c.panelPad * 2
    local index = 0
    local combined = {}
    for _, list in ipairs({bosses, optionals, rares}) do
        for _, entry in ipairs(list) do
            tinsert(combined, entry)
        end
    end

    local hasBosses = #combined > 0
    local bossBlock = 0
    local lootAnchor = anchor
    local lootOffset = 0
    frame.bossHeader:SetShown(hasBosses)
    if hasBosses then
        AzerothCompendium.Theme:SetCollapseIcon(frame.bossHeader.icon, bossesCollapsed)
        frame.bossHeader:ClearAllPoints()
        frame.bossHeader:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 2, -c.gap - 2)
        frame.bossHeader:SetPoint("TOPRIGHT", anchor, "BOTTOMRIGHT", 0, -c.gap - 2)
        if bossesCollapsed then
            bossBlock = c.gap + c.label + 2
            lootOffset = bossBlock
        else
            frame.bosses:ClearAllPoints()
            frame.bosses:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -c.gap - c.label - 4)
            frame.bosses:SetPoint("TOPRIGHT", anchor, "BOTTOMRIGHT", 0, -c.gap - c.label - 4)
            local top
            top, index = self:PlaceIcons(run, combined, index, -2, iconWidth)
            local boxHeight = -top + 2
            frame.bosses:SetHeight(boxHeight)
            bossBlock = c.gap + c.label + 4 + boxHeight
            lootAnchor = frame.bosses
        end
    end

    frame.bosses:SetShown(hasBosses and not bossesCollapsed)
    for i = index + 1, #self.icons do
        self.icons[i]:Hide()
    end

    local lootCollapsed = self:IsLootCollapsed()
    AzerothCompendium.Theme:SetCollapseIcon(frame.lootHeader.icon, lootCollapsed)
    frame.lootFilters:ClearAllPoints()
    frame.lootFilters:SetPoint("TOPRIGHT", lootAnchor, "BOTTOMRIGHT", 0, -lootOffset - c.gap - 2)
    frame.lootHeader:ClearAllPoints()
    frame.lootHeader:SetPoint("TOPLEFT", lootAnchor, "BOTTOMLEFT", 2, -lootOffset - c.gap - 2)
    frame.lootHeader:SetPoint("RIGHT", frame.lootFilters, "LEFT", -6, 0)
    self:UpdateQualityFilters()
    frame.loot:ClearAllPoints()
    frame.loot:SetPoint("TOPLEFT", lootAnchor, "BOTTOMLEFT", 0, -lootOffset - c.gap - c.label - 4)
    frame.loot:SetPoint("BOTTOMRIGHT", frame.content, "BOTTOMRIGHT", 0, 0)
    frame.loot:SetShown(not lootCollapsed)
    local fixed = c.top + c.stats + (hasRoutes and frame.routeGroup:GetHeight() + c.gap or 0) + (controls and frame.controls:GetHeight() + c.gap or 0) + bossBlock + c.gap + c.label + 4 + c.bottom
    local minHeight = lootCollapsed and fixed or fixed + c.lootMin
    if frame.SetResizeBounds then
        frame:SetResizeBounds(c.minWidth, minHeight, 0, 0)
    elseif frame.SetMinResize then
        frame:SetMinResize(c.minWidth, minHeight)
    end

    if lootCollapsed then
        frame:SetHeight(fixed)
    else
        frame:SetHeight(max(minHeight, frame.userHeight or fixed + c.lootExtra))
    end
    frame.layingOut = false
    frame.loot:Refresh()
    AzerothCompendium.Theme.PageText:Refresh(frame.stats)
    AzerothCompendium.Theme.PageText:Refresh(frame.bosses)
end

function Tracker:Refresh()
    local frame = self.frame
    if frame == nil or not frame:IsShown() then return end
    if self.listMode then
        self:RefreshRuns()

        return
    end

    local run = self:GetShownRun()
    if run == nil then return end
    local title = self:GetRunTitle(run, self.viewRun ~= nil, true)
    if self.viewRun then title = format("%s - %s", title, date("%d.%m.%y", run.start or 0)) end
    if frame.titleText then frame.titleText:SetText(title) end
    self:SyncChromeLevels(frame)
    local showXP = self:ShowsXP()
    frame.statColumns[1].label:SetText(self:GetModeLabel(run))
    frame.statColumns[2].label:SetText(AzerothCompendium:Trans(showXP and "LID_DT_MOBXP" or "LID_REPUTATION"))
    frame.statColumns[3].label:SetText(AzerothCompendium:Trans("LID_LOOT"))
    self.bossList, self.rareList, self.optionalList = self:GetBosses(run)
    frame.bossLabel:SetText(self:GetBossHeaderText(run, self.bossList, self.rareList, self.optionalList))
    local loot, total = self:GetFilteredLoot(run)
    frame.lootLabel:SetText(format("%s (%d)", AzerothCompendium:Trans("LID_LOOT"), #loot))
    frame.lootEmpty:SetText(AzerothCompendium:Trans(total == 0 and "LID_DT_NOLOOT" or "LID_DT_NOLOOTFILTERED"))
    frame.lootEmpty:SetShown(#loot == 0)
    frame.loot.data = loot
    self:Layout()
    self:UpdateStats()
end

function Tracker:UpdateVisibility()
    local run = self:GetRun()
    local show = self.listMode or self.viewRun ~= nil or (run ~= nil and (self.forced or (self:IsEnabled() and (self:IsCurrentInstance(run) or (self.away and run.active)) and not run.closed)))
    if not show then
        if self.frame then self.frame:Hide() end

        return
    end

    self:CreateFrame():Show()
    self:Refresh()
end

function Tracker:Close()
    if self.listMode or self.viewRun then
        self.listMode = nil
        self.viewRun = nil
        self.forced = false
        self:UpdateVisibility()
        self:NotifyMapChange()

        return
    end

    local run = self:GetRun()
    if run and (self:IsCurrentInstance(run) or self.away) then run.closed = true end
    self.forced = false
    if self.frame then self.frame:Hide() end
end

function Tracker:Toggle()
    if self.frame and self.frame:IsShown() then
        self:Close()

        return
    end

    local run = self:GetRun()
    if run == nil then
        self:ShowRuns()

        return
    end

    run.closed = nil
    self.forced = true
    self:UpdateVisibility()
end

function Tracker:OnEvent(event, ...)
    if event == "PLAYER_ENTERING_WORLD" or event == "ZONE_CHANGED_NEW_AREA" then
        self:CheckZone()
        if C_Timer and C_Timer.After then C_Timer.After(2, function() Tracker:CheckZone() end) end
    elseif event == "PLAYER_REGEN_ENABLED" then
        self:FlushPendingPost()
        self:FlushKillSync()
        self:ScanDamageMeter()
        self:ScanUnits()
        if C_Timer and C_Timer.After then C_Timer.After(0.5, function() Tracker:ScanUnits() end) end
    elseif event == "ADDON_ACTION_BLOCKED" then
        if self.tryingAutoPost then
            local addonName = ...
            if addonName == nil or addonName == "AzerothCompendium" then self.autoPostBlocked = true end
        end
    elseif event == "CHAT_MSG_ADDON" then
        self:OnAddonMessage(...)
    elseif event == "PLAYER_REGEN_DISABLED" then
        self.encounterFailed = false
        local currentID = self:GetCurrentInstance()
        if currentID ~= nil and currentID == self.instanceID then
            self:StartRankedRun()
            self:Refresh()
        end
    elseif event == "UNIT_HEALTH" then
        self:OnUnitHealth(...)
    elseif event == "ENCOUNTER_END" then
        local _, encounterName, _, _, success, units = ...
        self:OnEncounterEnd(encounterName, success, units)
    elseif event == "BOSS_KILL" then
        local _, encounterName = ...
        self:OnEncounterEnd(encounterName, true)
    elseif event == "CHAT_MSG_COMBAT_XP_GAIN" then
        self:OnXP(...)
    elseif event == "CHAT_MSG_COMBAT_HOSTILE_DEATH" then
        self:OnHostileDeath(...)
    elseif event == "CHAT_MSG_COMBAT_FACTION_CHANGE" then
        self:OnReputation(...)
    elseif event == "UPDATE_FACTION" then
        self:OnUpdateFaction()
    elseif event == "PLAYER_MONEY" then
        self:OnMoney()
    elseif event == "CHAT_MSG_LOOT" then
        self:OnLoot(...)
    elseif event == "CHAT_MSG_SYSTEM" then
        self:OnSystem(...)
    elseif event == "LOOT_OPENED" or event == "LOOT_READY" then
        self:OnLootOpened()
    elseif event == "PLAYER_TARGET_CHANGED" then
        self:OnUnit("target")
    elseif event == "UNIT_TARGET" then
        self:OnUnitTarget(...)
    elseif event == "UPDATE_MOUSEOVER_UNIT" then
        self:OnUnit("mouseover")
    elseif event == "NAME_PLATE_UNIT_ADDED" then
        self:OnUnit(...)
    elseif event == "GROUP_ROSTER_UPDATE" or event == "PLAYER_ALIVE" or event == "PLAYER_UNGHOST" then
        self:CheckAway()
    elseif event == "PLAYER_LEVEL_UP" then
        if C_Timer and C_Timer.After then C_Timer.After(0, function() Tracker:Refresh() end) else self:Refresh() end
    end
end

Tracker.eventFrame = CreateFrame("Frame")
for _, event in ipairs({"PLAYER_ENTERING_WORLD", "ZONE_CHANGED_NEW_AREA", "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED", "UNIT_HEALTH", "UNIT_TARGET", "ENCOUNTER_END", "BOSS_KILL", "CHAT_MSG_COMBAT_XP_GAIN", "CHAT_MSG_COMBAT_HOSTILE_DEATH", "CHAT_MSG_COMBAT_FACTION_CHANGE", "UPDATE_FACTION", "PLAYER_MONEY", "CHAT_MSG_LOOT", "CHAT_MSG_SYSTEM", "LOOT_OPENED", "LOOT_READY", "PLAYER_TARGET_CHANGED", "UPDATE_MOUSEOVER_UNIT", "NAME_PLATE_UNIT_ADDED", "GROUP_ROSTER_UPDATE", "PLAYER_ALIVE", "PLAYER_UNGHOST", "PLAYER_LEVEL_UP", "CHAT_MSG_ADDON", "ADDON_ACTION_BLOCKED"}) do
    pcall(Tracker.eventFrame.RegisterEvent, Tracker.eventFrame, event)
end

if C_ChatInfo ~= nil and C_ChatInfo.RegisterAddonMessagePrefix ~= nil then C_ChatInfo.RegisterAddonMessagePrefix(Tracker.syncPrefix) end

Tracker.eventFrame:SetScript("OnEvent", AzerothCompendium.ProfileEvent("tracker OnEvent", function(_, event, ...) Tracker:OnEvent(event, ...) end))
if AzerothCompendium.OnDailyRealsChanged ~= nil then
    AzerothCompendium:OnDailyRealsChanged(function()
        if Tracker.frame ~= nil and Tracker.frame:IsShown() then Tracker:Refresh() end
    end)
end
