local _, AzerothCompendium = ...
local _, C_Timer, CreateFrame = AzerothCompendium.TraceEnv("worldmap")
local MEDIA_PATH = "Interface\\AddOns\\AzerothCompendium\\media\\"
local DEFAULT_BOSS_RANK = 1
local MAX_WORLD_MAP_TYPE = 2
local NATIVE_CHECK_MAX_ID = 1000
local ENTRANCE_SIZE = 32
local MEETING_STONE_SIZE = 20
local MEETING_STONE_INSET = 3
local CUSTOM_PIN_SIZE = 24
local CUSTOM_PIN_RING_SCALE = 1.55
local PIN_LEVEL = 2000
local POI_START_SCALE = 1
local POI_END_SCALE = 1.2
local UPDATE_INTERVAL = 0.05
local GROUP_DISTANCE = 0.5
local OPENMAP_CLICK_DISTANCE = 6
local WorldMap = {
    instanceMaps = {
        [2959] = {16544},
        [2970] = {900001},
        [2974] = {900004},
        [2994] = {900003},
        [2998] = {16732},
        [2999] = {16611},
        [3001] = {900005},
        [3039] = {900002},
        [3065] = {16919},
        [189] = {189001, 189002, 189003, 189004},
        [429] = {429003, 429002, 429001},
        [329] = {329001, 329002},
        [229] = {229001, 229002},
    },
    entranceMaps = {
        [16544] = 2959,
        [16732] = 2998,
        [16611] = 2999,
        [16919] = 3065,
        [900001] = 2970,
        [900002] = 3039,
        [900003] = 2994,
        [900004] = 2974,
        [900005] = 3001,
    },
    entranceLevels = {
        [429001] = 235,
        [429002] = 236,
        [429003] = 239,
        [329001] = 317,
        [329002] = 318,
        [229001] = 253,
        [229002] = 253,
    },
    dungeonIcon = {{"Dungeon", "DungeonSkull", "Dungeon-Normal"}, "Interface\\Icons\\INV_Misc_Bone_Skull_02"},
    raidIcon = {{"Raid", "Dungeon", "DungeonSkull", "Dungeon-Normal"}, "Interface\\Icons\\INV_Misc_Bone_Skull_02"},
    meetingStoneIcon = MEDIA_PATH .. "meetingstone",
    sharedKeys = {
        ["DUNGEONWORLDMAPPINS"] = "DUNGEONWORLDMAPPINS",
        ["DUNGEONMINIMAPPINS"] = "DUNGEONMINIMAPPINS",
        ["MEETINGSTONEWORLDMAPPINS"] = "MEETINGSTONEWORLDMAPPINS",
        ["MEETINGSTONEMINIMAPPINS"] = "MEETINGSTONEMINIMAPPINS",
        ["INSTANCEMAPTOOLBAR"] = "WORLDMAPTOOLBAR",
        ["INSTANCEMAPGROUPLIST"] = "WORLDMAPGROUPLIST",
        ["INSTANCEPINS_BOSS"] = "MAPPINS_BOSS",
        ["INSTANCEPINS_PATROL"] = "INSTANCEPINS_PATROL",
        ["INSTANCEPINS_ROUTE"] = "INSTANCEPINS_ROUTE",
        ["INSTANCEPINS_ROUTEFULL"] = "INSTANCEPINS_ROUTEFULL",
        ["INSTANCEPINS_ITEM"] = "MAPPINS_ITEM",
        ["INSTANCEPINS_QUEST"] = "MAPPINS_QUEST",
        ["INSTANCEPINS_ENTRANCE"] = "MAPPINS_ENTRANCE",
        ["INSTANCEPINS_LEVEL"] = "MAPPINS_LEVEL",
        ["INSTANCEPLAYERPOS"] = "INSTANCEPLAYERPOS",
        ["INSTANCEGROUPPOS"] = "INSTANCEGROUPPOS",
        ["LIBRARYBOOKWORLDMAPPINS"] = "LIBRARYBOOKWORLDMAPPINS",
        ["BOSSDRAGONS"] = "BOSSDRAGONS",
        ["BOSSRAREDRAGONS"] = "BOSSRAREDRAGONS",
        ["RAREALERT_DUNGEON"] = "RAREALERT_DUNGEON",
        ["RAREALERT_WORLD"] = "RAREALERT_WORLD",
        ["DESIGN"] = "DESIGN",
    },
    checkboxes = {},
    instances = {},
    pinCache = {},
    pins = {},
    minimapPins = {},
    waypointPositions = {},
    locationState = {poiScale = 0},
    trackingAtlas = {"UI-QuestPoi-QuestNumber-SuperTracked"},
    minimapYards = {
        outdoor = {[0] = 466.66666, 400, 333.33333, 266.66666, 200, 133.33333},
        indoor = {[0] = 300, 240, 180, 120, 80, 50},
    },
}
AzerothCompendium.WorldMap = WorldMap
function AzerothCompendium:GetSharedOption(key)
    if key == "DESIGN" then return AzerothCompendium:GetDesign() end
    local own = WorldMap.sharedKeys[key]
    local default = key ~= "BOSSDRAGONS" and key ~= "BOSSRAREDRAGONS" and key ~= "RAREALERT_WORLD" and key ~= "INSTANCEPINS_ROUTEFULL"
    if strfind(own, "^MAPPINS_") then default = AzerothCompendium:GetConfig("MAPPINS", true) end
    return AzerothCompendium:GetConfig(own, default) ~= false
end

function AzerothCompendium:IsBossDragonShown(rank)
    return AzerothCompendium:GetSharedOption((rank == 2 or rank == 4) and "BOSSRAREDRAGONS" or "BOSSDRAGONS")
end

function AzerothCompendium:OnSharedOptionChanged(key, value)
    if key == "DESIGN" then
        if AzerothCompendium.SetDesign ~= nil then AzerothCompendium:SetDesign(value, true) end
        if AzerothCompendium.SyncSettingsControls ~= nil then AzerothCompendium:SyncSettingsControls() end
        return
    end

    if WorldMap.checkboxes[key] ~= nil then WorldMap.checkboxes[key]:SetChecked(value) end
    if key == "RAREALERT_DUNGEON" or key == "RAREALERT_WORLD" then
        if AzerothCompendium.RareAlert ~= nil then
            if AzerothCompendium.RareAlert.SyncEvents ~= nil then AzerothCompendium.RareAlert:SyncEvents() end
            if not AzerothCompendium.RareAlert:IsEnabledHere() and AzerothCompendium.RareAlert.frame ~= nil and AzerothCompendium.RareAlert.frame:IsShown() then AzerothCompendium.RareAlert:Hide() end
        end

        return
    end
    if key == "INSTANCEGROUPPOS" and AzerothCompendium.SetInstanceGroupPosEnabled ~= nil then
        AzerothCompendium:SetInstanceGroupPosEnabled(value ~= false)
    end
    if key == "BOSSDRAGONS" or key == "BOSSRAREDRAGONS" then
        if AzerothCompendium.RefreshCompendium ~= nil then AzerothCompendium:RefreshCompendium() end
        if AzerothCompendium.DungeonTracker ~= nil and AzerothCompendium.DungeonTracker.frame ~= nil then AzerothCompendium.DungeonTracker:Refresh() end
    end

    WorldMap.locationKey = nil
    if WorldMap.UpdateMinimapState ~= nil and WorldMap.UpdateMinimapState() then WorldMap.RedrawMinimap() end
    if WorldMap.map ~= nil then WorldMap.map:Invalidate() end
    if AzerothCompendium.RefreshMapPins ~= nil then AzerothCompendium:RefreshMapPins() end
    if AzerothCompendium.UpdateCompendiumPosArrow ~= nil then AzerothCompendium:UpdateCompendiumPosArrow() end
    if AzerothCompendium.DungeonMapWidget ~= nil then
        if AzerothCompendium.DungeonMapWidget.RefreshPins ~= nil then AzerothCompendium.DungeonMapWidget:RefreshPins() end
        if AzerothCompendium.DungeonMapWidget.UpdatePlayerArrow ~= nil then AzerothCompendium.DungeonMapWidget:UpdatePlayerArrow() end
    end
end

function AzerothCompendium:SetSharedOption(key, value)
    AzerothCompendium:SetConfig(WorldMap.sharedKeys[key], value)
    AzerothCompendium:SetSharedSetting(key, value)
    AzerothCompendium:OnSharedOptionChanged(key, value)
end

AzerothCompendium:RegisterSharedSettings({
    ["keys"] = {"DUNGEONWORLDMAPPINS", "MEETINGSTONEWORLDMAPPINS", "DUNGEONMINIMAPPINS", "MEETINGSTONEMINIMAPPINS", "INSTANCEMAPTOOLBAR", "INSTANCEMAPGROUPLIST", "INSTANCEPINS_BOSS", "INSTANCEPINS_PATROL", "INSTANCEPINS_ROUTE", "INSTANCEPINS_ROUTEFULL", "INSTANCEPINS_ITEM", "INSTANCEPINS_QUEST", "INSTANCEPINS_ENTRANCE", "INSTANCEPINS_LEVEL", "INSTANCEPLAYERPOS", "INSTANCEGROUPPOS", "LIBRARYBOOKWORLDMAPPINS", "BOSSDRAGONS", "BOSSRAREDRAGONS", "RAREALERT_DUNGEON", "RAREALERT_WORLD"},
    ["rawKeys"] = {"DESIGN"},
    ["getDB"] = function() return ACOTAB end,
    ["get"] = function(key) return AzerothCompendium:GetSharedOption(key) end,
    ["set"] = function(key, value) AzerothCompendium:SetConfig(WorldMap.sharedKeys[key], value) end,
    ["onChange"] = function(key, value) AzerothCompendium:OnSharedOptionChanged(key, value) end,
})
function WorldMap.GetInstances(id)
    if WorldMap.instances[id] == nil then
        local list = {}
        for _, inst in ipairs(AzerothCompendium.INSTANCES or {}) do
            if inst.id == id or inst.parentID == id then tinsert(list, inst) end
        end

        WorldMap.instances[id] = list
    end

    return WorldMap.instances[id]
end

function WorldMap.IsNative()
    if WorldMap.native ~= nil then return WorldMap.native end
    WorldMap.native = false
    local iface = AzerothCompendium.PerfCache ~= nil and AzerothCompendium.PerfCache.interface or nil
    if type(iface) == "number" and iface < 20000 then return false end
    if C_Map == nil or C_Map.GetMapInfo == nil then return false end
    if C_Map.GetMapInfo(947) == nil then
        WorldMap.native = true
        return true
    end

    for _, maps in pairs(AzerothCompendium.INSTANCEMAPS or {}) do
        for _, info in ipairs(maps) do
            local mapInfo = type(info.id) == "number" and info.id < NATIVE_CHECK_MAX_ID and C_Map.GetMapInfo(info.id) or nil
            if mapInfo ~= nil and mapInfo.mapType ~= nil and mapInfo.mapType > MAX_WORLD_MAP_TYPE then
                WorldMap.native = true
                return true
            end
        end
    end

    return false
end

function WorldMap.GetLevels(instanceMapID)
    local levels = {}
    for _, id in ipairs(WorldMap.instanceMaps[instanceMapID] or {instanceMapID}) do
        local inst = WorldMap.GetInstances(id)[1]
        for _, info in ipairs(AzerothCompendium.INSTANCEMAPS and AzerothCompendium.INSTANCEMAPS[id] or {}) do
            tinsert(levels, {
                ["file"] = info.file,
                ["key"] = info.id,
                ["name"] = info.name,
                ["width"] = info.width,
                ["height"] = info.height,
                ["fileWidth"] = info.fileWidth,
                ["fileHeight"] = info.fileHeight,
                ["source"] = info.source,
                ["minimap"] = info.minimap,
                ["inst"] = inst,
            })
        end
    end

    if #levels == 0 then return nil end
    return levels
end

function WorldMap.GetLabel(levels, level)
    local base = level.inst ~= nil and AzerothCompendium:GetInstanceName(level.inst) or ""
    if level.name == nil then return base end
    for _, other in ipairs(levels) do
        if other.inst ~= level.inst then return base .. " - " .. level.name end
    end

    return level.name
end

function WorldMap.GetPins(level)
    local inst = level.inst
    local cacheKey = (inst and inst.id or 0) .. ":" .. tostring(level.key)
    local spoiler = type(ACOTABPC) == "table" and ACOTABPC.SPOILERFREE == true and not (inst ~= nil and inst.vendor)
    local cached = WorldMap.pinCache[cacheKey]
    if cached ~= nil and cached.spoiler == spoiler then
        local revealed = false
        for _, boss in ipairs(cached.hidden) do
            if AzerothCompendium:IsBossFound(boss) then revealed = true end
        end

        if not revealed then return cached.rows end
    end

    local MapPins = AzerothCompendium.MapPins
    MapPins.Init()
    local rows = {}
    local hidden = {}
    for _, entry in ipairs(AzerothCompendium.INSTANCEMAPPINS and AzerothCompendium.INSTANCEMAPPINS[level.key] or {}) do
        if not MapPins.IsHidden(entry) then
            local prevCount = #rows
            local kind = entry[1]
            if kind == "boss" then
                local boss = MapPins.FindBoss(entry[4], inst)
                if boss ~= nil and not AzerothCompendium:IsBossForPlayer(boss) then
                    boss = nil
                elseif boss ~= nil and spoiler and not AzerothCompendium:IsBossFound(boss) then
                    tinsert(hidden, boss)
                elseif boss ~= nil then
                    local npcID = boss.npcs and boss.npcs[1]
                    local rank = boss.classification or npcID and AzerothCompendium.BOSSRANKS and AzerothCompendium.BOSSRANKS[npcID] or DEFAULT_BOSS_RANK
                    local row = {"boss", entry[2], entry[3], entry[4], AzerothCompendium:GetBossName(boss), boss.level, boss.model, rank}
                    if entry.hint ~= nil and entry.hint ~= "" then row.hint = entry.hint end
                    if type(entry.path) == "table" and #entry.path >= 2 then
                        row.path = entry.path
                        row.loop = entry.loop == true
                        row.speed = entry.speed
                    end
                    tinsert(rows, row)
                end
            elseif kind == "level" then
                tinsert(rows, {"level", entry[2], entry[3], entry[4], entry[5] == true})
            elseif kind == "item" then
                if type(entry[4]) == "number" then
                    local row = {"item", entry[2], entry[3], entry[4]}
                    if entry.hint ~= nil and entry.hint ~= "" then row.hint = entry.hint end
                    tinsert(rows, row)
                end
            elseif kind == "queststart" or kind == "questend" then
                if type(entry[4]) == "number" then
                    local row = {kind, entry[2], entry[3], entry[4], AzerothCompendium:GetQuestNameByID(entry[4])}
                    if entry.hint ~= nil and entry.hint ~= "" then row.hint = entry.hint end
                    tinsert(rows, row)
                end
            elseif kind == "npc" then
                if type(entry[4]) == "number" then
                    local npcInfo = AzerothCompendium:GetQuestNpcInfo(entry[4])
                    local row = {"npc", entry[2], entry[3], entry[4], npcInfo and npcInfo.name or format("NPC %d", entry[4])}
                    if entry.hint ~= nil and entry.hint ~= "" then row.hint = entry.hint end
                    if type(entry.path) == "table" and #entry.path >= 2 then
                        row.path = entry.path
                        row.loop = entry.loop == true
                        row.speed = entry.speed
                    end
                    tinsert(rows, row)
                end
            elseif (kind == "marker" or kind == "objective") and entry[4] ~= nil and entry[4] ~= "" then
                local row = {kind, entry[2], entry[3], entry[4]}
                if entry.label ~= nil and entry.label ~= "" then row.label = entry.label end
                if entry.tip ~= nil and entry.tip ~= "" then row.tip = entry.tip end
                if entry.hint ~= nil and entry.hint ~= "" then row.hint = entry.hint end
                local qid = type(entry.quest) == "number" and entry.quest or (type(entry.quest) == "table" and entry.quest[1] or nil)
                if entry.quest ~= nil then row.quest = entry.quest end
                if type(qid) == "number" and qid > 0 then row.questName = AzerothCompendium:GetQuestNameByID(qid) end
                tinsert(rows, row)
            elseif kind == "entrance" then
                tinsert(rows, {"entrance", entry[2], entry[3], inst ~= nil and inst.type == "raid" and "raid" or nil})
            end
            if #rows > prevCount and type(entry.minimap) == "table" then
                rows[#rows].minimap = entry.minimap
            end
        end
    end

    WorldMap.pinCache[cacheKey] = {
        ["rows"] = rows,
        ["hidden"] = hidden,
        ["spoiler"] = spoiler,
    }
    return rows
end

function WorldMap.GetPinType(kind)
    for _, def in ipairs(AzerothCompendium.MapPins.types) do
        if def[1] == kind then return def end
    end

    return nil
end

WorldMap.map = AzerothCompendium:CreateInstanceMap({
    ["media"] = MEDIA_PATH,
    ["isDisabled"] = WorldMap.IsNative,
    ["keepShown"] = function() return OpenMapAPI ~= nil end,
    ["onReturn"] = function()
        local view = WorldMap.openMapReturnView
        WorldMap.openMapReturnView = nil
        if view == nil or OpenMapAPI == nil or OpenMapAPI.ShowWorld == nil then return end
        C_Timer.After(0, function() OpenMapAPI.ShowWorld(view[1], view[2], view[3]) end)
    end,
    ["getLevels"] = WorldMap.GetLevels,
    ["getWing"] = function(instanceMapID) return AzerothCompendium:GetCurrentWingID(instanceMapID) end,
    ["getLabel"] = WorldMap.GetLabel,
    ["getLevelsTitle"] = function() return AzerothCompendium:Trans("LID_MAPLEVELS") end,
    ["getLevelPanelPos"] = function() return AzerothCompendium:GetConfig("WORLDMAPLEVELPOS", nil) end,
    ["setLevelPanelPos"] = function(pos) AzerothCompendium:SetConfig("WORLDMAPLEVELPOS", pos) end,
    ["getLevelPanelCollapsed"] = function() return AzerothCompendium:GetConfig("WORLDMAPLEVELCOLLAPSED", false) end,
    ["setLevelPanelCollapsed"] = function(collapsed) AzerothCompendium:SetConfig("WORLDMAPLEVELCOLLAPSED", collapsed) end,
    ["getToolbarPos"] = function() return AzerothCompendium:GetConfig("WORLDMAPTOOLBARPOS", nil) end,
    ["setToolbarPos"] = function(pos) AzerothCompendium:SetConfig("WORLDMAPTOOLBARPOS", pos) end,
    ["isToolbarEnabled"] = function() return AzerothCompendium:GetSharedOption("INSTANCEMAPTOOLBAR") end,
    ["setToolbarEnabled"] = function(enabled) AzerothCompendium:SetSharedOption("INSTANCEMAPTOOLBAR", enabled) end,
    ["isGroupListEnabled"] = function() return AzerothCompendium:GetSharedOption("INSTANCEMAPGROUPLIST") end,
    ["setGroupListEnabled"] = function(enabled) AzerothCompendium:SetSharedOption("INSTANCEMAPGROUPLIST", enabled) end,
    ["hasExternalMenuButton"] = function() return AzerothCompendium:IsAddOnLoaded("MapUtils") end,
    ["onOpenSettings"] = function() if AzerothCompendium.ToggleSettings ~= nil then AzerothCompendium:ToggleSettings() end end,
    ["getPins"] = function(level)
        local hook = WorldMap.debugHook
        if hook ~= nil and hook.isDebug ~= nil and hook.isDebug() and hook.getPins ~= nil then return hook.getPins(level) end
        return WorldMap.GetPins(level)
    end,
    ["onPinClick"] = function(pin, button)
        local hook = WorldMap.debugHook
        if hook ~= nil and hook.isDebug ~= nil and hook.isDebug() and hook.onPinClick ~= nil then return hook.onPinClick(pin, button) end
        local row = pin ~= nil and pin.row or nil
        if button == "LeftButton" and row ~= nil then
            local qid
            if row[1] == "queststart" or row[1] == "questend" then
                qid = row[4]
            elseif row[1] == "objective" then
                qid = type(row.quest) == "table" and row.quest[1] or row.quest
            elseif row[1] == "npc" then
                local _, _, _, entries = AzerothCompendium:EvaluateQuestNpcPin(row[4], false)
                qid = entries and entries[1] and entries[1].id or nil
            end
            if qid ~= nil then
                if AzerothCompendium:TryInsertQuestChatLink(qid) then return true end
                if AzerothCompendium.ShowQuestWowheadLink and AzerothCompendium:ShowQuestWowheadLink(qid) then return true end
            end
        end
        return false
    end,
    ["onCanvasClick"] = function(info, u, v, button)
        local hook = WorldMap.debugHook
        if hook ~= nil and hook.isDebug ~= nil and hook.isDebug() and hook.onCanvasClick ~= nil then return hook.onCanvasClick(info, u, v, button) end
        return false
    end,
    ["getPinAlpha"] = function(row)
        local hook = WorldMap.debugHook
        if hook ~= nil and hook.isDebug ~= nil and hook.isDebug() and hook.getPinAlpha ~= nil then return hook.getPinAlpha(row) end
        return nil
    end,
    ["getPatrolDebug"] = function()
        local hook = WorldMap.debugHook
        if hook ~= nil and hook.isDebug ~= nil and hook.isDebug() and hook.getPatrolDebug ~= nil then return hook.getPatrolDebug() end
        return nil
    end,
    ["onPatrolPointClick"] = function(index, button, entry)
        local hook = WorldMap.debugHook
        if hook ~= nil and hook.isDebug ~= nil and hook.isDebug() and hook.onPatrolPointClick ~= nil then hook.onPatrolPointClick(index, button, entry) end
    end,
    ["getBossHint"] = function() return AzerothCompendium:Trans("LID_MAPPINBOSSHINT") end,
    ["getLevelHint"] = function() return AzerothCompendium:Trans("LID_MAPPINLEVELHINT") end,
    ["getCredit"] = function(level) return level.source and format(AzerothCompendium:Trans("LID_MAPSOURCE"), level.source) or nil end,
    ["getEntranceText"] = function() return AzerothCompendium:Trans("LID_ENTRANCE") end,
    ["getEntranceHint"] = function() return AzerothCompendium:Trans("LID_RIGHTCLICK") .. ": " .. AzerothCompendium:Trans("LID_SHOWENTRANCEMAP") end,
    ["getReturnMapID"] = function(level)
        local inst = level ~= nil and level.inst or nil
        if inst ~= nil then
            local location = AzerothCompendium.INSTANCEENTRANCES[inst.id] or (inst.parentID ~= nil and AzerothCompendium.INSTANCEENTRANCES[inst.parentID])
            if type(location) == "table" then return location[1] end
            for id, entry in pairs(AzerothCompendium.INSTANCEENTRANCES) do
                if (entry[4] or id) == inst.id or (entry[4] or id) == inst.parentID then return entry[1] end
            end
        end

        return WorldMap.returnMapID
    end,
    ["onBossClick"] = function(level, row) AzerothCompendiumAPI.ShowBossLoot(strmatch(level.file, "([^\\]+)$"), row[4]) end,
    ["getBossScale"] = function() return tonumber(AzerothCompendium:GetConfig("MAPPINS_BOSSSCALE", 1)) or 1 end,
    ["setBossScale"] = function(value) AzerothCompendium:SetConfig("MAPPINS_BOSSSCALE", value) end,
    ["getBossScaleText"] = function(percent) return format(AzerothCompendium:Trans("LID_BOSSPINSCALE"), percent) end,
    ["isPinEnabled"] = function(kind)
        if AzerothCompendium.MapPins ~= nil and AzerothCompendium.MapPins.debug then return true end
        if AzerothCompendium.InstanceRouteDebug ~= nil and AzerothCompendium.InstanceRouteDebug:IsEditing() then return true end
        return AzerothCompendium.MapPins.IsEnabled(kind)
    end,
    ["isPatrolEnabled"] = function() return AzerothCompendium:GetSharedOption("INSTANCEPINS_PATROL") end,
    ["isRouteEnabled"] = function() return AzerothCompendium:GetSharedOption("INSTANCEPINS_ROUTE") end,
    ["isRouteFullEnabled"] = function() return AzerothCompendium:GetSharedOption("INSTANCEPINS_ROUTEFULL") end,
    ["getRouteBossName"] = function(npcID)
        if AzerothCompendium.MapPins ~= nil and AzerothCompendium.MapPins.GetNpcName ~= nil then return AzerothCompendium.MapPins.GetNpcName(npcID) end
        return tostring(npcID)
    end,
    ["isPlayerPosEnabled"] = function() return AzerothCompendium:GetSharedOption("INSTANCEPLAYERPOS") end,
    ["isGroupPosEnabled"] = function() return AzerothCompendium:GetSharedOption("INSTANCEGROUPPOS") end,
    ["isQuestPinVisible"] = function(row) return AzerothCompendium.MapPins.IsQuestPinVisible(row) end,
    ["isItemPinVisible"] = function(row) return AzerothCompendium.MapPins.IsItemPinVisible(row) end,
    ["isMarkerPinVisible"] = function(row) return AzerothCompendium.MapPins.IsMarkerPinVisible(row) end,
    ["getQuestName"] = function(row)
        local qid = (row[1] == "marker" or row[1] == "objective") and (type(row.quest) == "number" and row.quest or type(row.quest) == "table" and row.quest[1]) or row[4]
        return type(qid) == "number" and qid > 0 and AzerothCompendium:GetQuestNameByID(qid) or row.questName or row[5] or ""
    end,
    ["isBossKilled"] = function(row) return AzerothCompendium.DungeonTracker ~= nil and AzerothCompendium.DungeonTracker:IsBossKilled(row[4]) end,
    ["getBossReal"] = function(row) return AzerothCompendium:GetBossDailyRealStatus(row[4]) end,
    ["addBossTooltipLines"] = function(tooltip, row) AzerothCompendium:AddBossDailyRealTooltipLine(tooltip, AzerothCompendium:GetBossDailyRealStatus(row[4])) end,
    ["showNpcTooltip"] = function(tooltip, row) AzerothCompendium:AddQuestNpcTooltip(tooltip, row[4], row[5], row.debugEntry ~= nil, row.hint) end,
    ["getQuestKindText"] = function(row) return AzerothCompendium:Trans(row[1] == "queststart" and "LID_MAPPINQUESTSTART" or "LID_MAPPINQUESTEND") end,
    ["setPinEnabled"] = function(kind, enabled) AzerothCompendium:SetSharedOption("INSTANCEPINS_" .. strupper(kind), enabled) end,
    ["setPatrolEnabled"] = function(enabled) AzerothCompendium:SetSharedOption("INSTANCEPINS_PATROL", enabled) end,
    ["setRouteEnabled"] = function(enabled) AzerothCompendium:SetSharedOption("INSTANCEPINS_ROUTE", enabled) end,
    ["setRouteFullEnabled"] = function(enabled) AzerothCompendium:SetSharedOption("INSTANCEPINS_ROUTEFULL", enabled) end,
    ["getToggleText"] = function(kind, enabled)
        local def = WorldMap.GetPinType(kind)
        return def ~= nil and AzerothCompendium:Trans((enabled and "LID_HIDE" or "LID_SHOW") .. def[3]) or ""
    end,
    ["getPatrolToggleText"] = function(enabled)
        return AzerothCompendium:Trans(enabled and "LID_PAUSEPATROLBOSSES" or "LID_PLAYPATROLBOSSES")
    end,
    ["getRouteToggleText"] = function(enabled)
        return AzerothCompendium:Trans(enabled and "LID_HIDEINSTANCEROUTE" or "LID_SHOWINSTANCEROUTE"), AzerothCompendium:Trans("LID_RIGHTCLICK") .. ": " .. AzerothCompendium:Trans("LID_SELECTINSTANCEROUTE")
    end,
})

function WorldMap.AddLocation(groups, kind, id, location)
    local insts = WorldMap.GetInstances(id)
    if #insts == 0 then insts = WorldMap.GetInstances(location[4] or id) end
    if #insts == 0 then return end
    if insts[1].forever and AzerothCompendium:IsFixedFlavorClient() then return end
    if AzerothCompendium:IsForeverHiddenInstance(insts[1]) then return end
    if not AzerothCompendium:IsInstanceInFlavor(insts[1]) then return end
    local mapID = location[1]
    groups[mapID] = groups[mapID] or {}
    local group = nil
    for _, other in ipairs(groups[mapID]) do
        if other.kind == kind and abs(other.x - location[2]) < GROUP_DISTANCE and abs(other.y - location[3]) < GROUP_DISTANCE then group = other end
    end

    if group == nil then
        group = {
            ["kind"] = kind,
            ["mapID"] = mapID,
            ["x"] = location[2],
            ["y"] = location[3],
            ["raid"] = true,
            ["entries"] = {},
        }

        tinsert(groups[mapID], group)
    end

    local minLevel, maxLevel = nil, nil
    for _, inst in ipairs(insts) do
        if inst.minLevel ~= nil and (minLevel == nil or inst.minLevel < minLevel) then minLevel = inst.minLevel end
        if inst.maxLevel ~= nil and (maxLevel == nil or inst.maxLevel > maxLevel) then maxLevel = inst.maxLevel end
        if inst.type ~= "raid" then group.raid = false end
    end

    tinsert(group.entries, {
        ["id"] = id,
        ["inst"] = insts[1],
        ["minLevel"] = minLevel,
        ["maxLevel"] = maxLevel,
        ["instanceMapID"] = WorldMap.entranceMaps[id] or location[4] or id,
        ["level"] = WorldMap.entranceLevels[id],
    })
end

function WorldMap.GetLocations(mapID)
    if WorldMap.locations == nil or WorldMap.locationsFlavor ~= AzerothCompendium:GetFlavor() then
        WorldMap.locationsFlavor = AzerothCompendium:GetFlavor()
        local groups = {}
        for id, location in pairs(AzerothCompendium.INSTANCEENTRANCES or {}) do
            WorldMap.AddLocation(groups, "entrance", id, location)
        end

        for id, location in pairs(AzerothCompendium.MEETINGSTONES or {}) do
            WorldMap.AddLocation(groups, "meetingstone", id, location)
        end

        for _, list in pairs(groups) do
            for _, group in ipairs(list) do
                table.sort(group.entries, function(a, b)
                    if (a.minLevel or 0) ~= (b.minLevel or 0) then return (a.minLevel or 0) < (b.minLevel or 0) end
                    return a.id < b.id
                end)
            end
        end

        WorldMap.locations = groups
    end

    return WorldMap.locations[mapID]
end

function WorldMap.GetLevelIndex(entry)
    if entry.level == nil then return nil end
    for index, level in ipairs(WorldMap.GetLevels(entry.instanceMapID) or {}) do
        if level.key == entry.level then return index end
    end

    return nil
end

function WorldMap.GetEntryName(entry)
    local name = AzerothCompendium:GetInstanceBaseName(entry.inst)
    local index = WorldMap.GetLevelIndex(entry)
    local level = index ~= nil and WorldMap.GetLevels(entry.instanceMapID)[index] or nil
    if level ~= nil and level.name ~= nil then name = name .. " - " .. level.name end
    if entry.minLevel == nil then return name end
    local maxLevel = max(entry.maxLevel or entry.minLevel, entry.minLevel)
    local range = maxLevel > entry.minLevel and format("%d-%d", entry.minLevel, maxLevel) or tostring(entry.minLevel)
    return format("%s %s(%s)|r", name, WorldMap.GetLevelColorCode(entry.minLevel, maxLevel), range)
end

function WorldMap.GetLevelColorCode(minLevel, maxLevel)
    local playerLevel = UnitLevel("player")
    if playerLevel < minLevel then return AzerothCompendium:GetColorCode(AzerothCompendium:GetLevelDifficultyColor(minLevel)) end
    if playerLevel > maxLevel then return AzerothCompendium:GetColorCode(AzerothCompendium:GetLevelDifficultyColor(maxLevel - 2)) end
    local color = QuestDifficultyColors and QuestDifficultyColors["difficult"]
    if color == nil then return AzerothCompendium:GetColorCode(1, 0.82, 0) end
    return AzerothCompendium:GetColorCode(color.r, color.g, color.b)
end

function WorldMap.CanShowInstanceMap(group)
    if group.kind ~= "entrance" or WorldMap.IsNative() then return false end
    for _, entry in ipairs(group.entries) do
        if WorldMap.GetLevels(entry.instanceMapID) ~= nil then return true end
    end

    return false
end

function WorldMap.OnPinEnter(pin)
    local group = pin.group
    if group == nil then return end
    local meetingStone = group.kind == "meetingstone"
    GameTooltip:SetOwner(pin, "ANCHOR_RIGHT")
    for _, entry in ipairs(group.entries) do
        GameTooltip:AddLine(WorldMap.GetEntryName(entry), 1, 1, 1)
    end

    GameTooltip:AddLine(AzerothCompendium:Trans(meetingStone and "LID_MEETINGSTONE" or "LID_ENTRANCE"), 0.6, 0.6, 0.6)
    GameTooltip:AddLine(" ")
    GameTooltip:AddDoubleLine(AzerothCompendium:Trans("LID_LEFTCLICK"), AzerothCompendium:Trans(meetingStone and "LID_SETMEETINGSTONEWAYPOINT" or "LID_SETENTRANCEWAYPOINT"), 1, 0.82, 0, 1, 1, 1)
    if WorldMap.CanShowInstanceMap(group) then GameTooltip:AddDoubleLine(AzerothCompendium:Trans("LID_RIGHTCLICK"), AzerothCompendium:Trans("LID_SHOWINSTANCEMAP"), 1, 0.82, 0, 1, 1, 1) end
    GameTooltip:Show()
end

function WorldMap.OnPinLeave(pin)
    if GameTooltip:IsOwned(pin) then GameTooltip:Hide() end
end

function WorldMap.OnPinClick(pin, button)
    local group = pin.group
    if group == nil then return end
    if button == "RightButton" then
        if not WorldMap.CanShowInstanceMap(group) then return end
        local ids = {}
        for _, entry in ipairs(group.entries) do
            tinsert(ids, entry.instanceMapID)
        end

        if WorldMapFrame == nil then return end
        local level = #group.entries == 1 and WorldMap.GetLevelIndex(group.entries[1]) or nil
        local needOpen = not WorldMapFrame:IsShown() or WorldMapFrame.GetMapID ~= nil and WorldMapFrame:GetMapID() ~= group.mapID
        if needOpen then
            if InCombatLockdown ~= nil and InCombatLockdown() then return end
            if AzerothCompendium:CanOpenWorldMapTo() then
                AzerothCompendium:OpenWorldMapTo(group.mapID)
            else
                if not WorldMapFrame:IsShown() then ShowUIPanel(WorldMapFrame) end
                if WorldMapFrame.SetMapID ~= nil then WorldMapFrame:SetMapID(group.mapID) end
            end
        end
        WorldMap.returnMapID = group.mapID
        WorldMap.OnPinLeave(pin)
        if WorldMapFrame:IsShown() and (WorldMapFrame.GetMapID == nil or WorldMapFrame:GetMapID() == group.mapID) then
            WorldMap.map:Show(ids, level)
        elseif C_Timer ~= nil and C_Timer.After ~= nil then
            C_Timer.After(0, function() WorldMap.map:Show(ids, level) end)
        end
        return
    end

    if button ~= "LeftButton" then return end
    local _, reason = AzerothCompendium:SetMapWaypoint(group.mapID, group.x, group.y)
    if reason == "combat" then AzerothCompendium:INFO(AzerothCompendium:Trans("LID_WAYPOINTCOMBAT")) end
end

function WorldMap.CreatePin(parent)
    local pin = CreateFrame("Button", nil, parent)
    pin.circle = pin:CreateTexture(nil, "ARTWORK")
    pin.circle:SetAllPoints(pin)
    pin.circle:Hide()
    pin.icon = pin:CreateTexture(nil, "OVERLAY")
    pin.highlight = pin:CreateTexture(nil, "HIGHLIGHT")
    pin.highlight:SetBlendMode("ADD")
    pin.highlight:SetAlpha(0.5)
    pin.textures = {pin.icon, pin.highlight}
    pin:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    pin:SetScript("OnClick", WorldMap.OnPinClick)
    pin:SetScript("OnEnter", WorldMap.OnPinEnter)
    pin:SetScript("OnLeave", WorldMap.OnPinLeave)
    return pin
end

function WorldMap.ApplyIcon(pin, group, size)
    local meetingStone = group.kind == "meetingstone"
    local icon = WorldMap.meetingStoneIcon
    local inset = 0
    if meetingStone then
        inset = MEETING_STONE_INSET * size / MEETING_STONE_SIZE
    else
        local def = group.raid and WorldMap.raidIcon or WorldMap.dungeonIcon
        if def.resolved == nil then def.resolved = AzerothCompendium:FindAtlas(def[1]) or def[2] end
        icon = def.resolved
    end

    for _, texture in ipairs(pin.textures) do
        texture:ClearAllPoints()
        texture:SetPoint("TOPLEFT", pin, "TOPLEFT", inset, -inset)
        texture:SetPoint("BOTTOMRIGHT", pin, "BOTTOMRIGHT", -inset, inset)
        AzerothCompendium:SetIconTexture(texture, icon, meetingStone)
    end
end

function WorldMap.GetEntranceSize(group)
    local def = group.raid and WorldMap.raidIcon or WorldMap.dungeonIcon
    if def.resolved == nil then def.resolved = AzerothCompendium:FindAtlas(def[1]) or def[2] end
    if def.size == nil then
        local info = C_Texture ~= nil and C_Texture.GetAtlasInfo ~= nil and def.resolved ~= def[2] and C_Texture.GetAtlasInfo(def.resolved) or nil
        def.size = info ~= nil and info.width ~= nil and info.width > 0 and min(ENTRANCE_SIZE, info.width) or ENTRANCE_SIZE
    end

    return def.size
end

function WorldMap.UpdatePinStyle(pin)
    if pin.group == nil then return end
    local tracked = false
    if AzerothCompendium:IsWaypointTracked() then
        local pos = WorldMap.waypointPositions[pin.group.mapID]
        if pos == nil then
            pos = AzerothCompendium:GetUserWaypointPositionForMap(pin.group.mapID) or false
            WorldMap.waypointPositions[pin.group.mapID] = pos
        end
        if pos ~= false then
            local x, y = pos:GetXY()
            if not WorldMap.IsSecret(x) and not WorldMap.IsSecret(y) and x ~= nil and y ~= nil then
                tracked = abs(x - pin.group.x / 100) < 0.001 and abs(y - pin.group.y / 100) < 0.001
            end
        end
    end

    local size = pin:GetWidth()
    if pin.styleGroup == pin.group and pin.styleSize == size and pin.styleTracked == tracked then return end
    pin.styleGroup = pin.group
    pin.styleSize = size
    pin.styleTracked = tracked
    if tracked and WorldMap.trackingAtlas.resolved == nil then
        WorldMap.trackingAtlas.resolved = AzerothCompendium:FindAtlas(WorldMap.trackingAtlas) or false
        if not WorldMap.trackingAtlas.resolved and AzerothCompendium:HasAtlasOrFallback(WorldMap.trackingAtlas[1]) then WorldMap.trackingAtlas.resolved = WorldMap.trackingAtlas[1] end
    end

    local atlas = tracked and WorldMap.trackingAtlas.resolved or nil
    if atlas then
        AzerothCompendium:SetAtlasOrFallback(pin.circle, atlas)
        pin.circle:Show()
    else
        pin.circle:Hide()
    end

    WorldMap.ApplyIcon(pin, pin.group, size)
    if atlas then
        local inset = size * 0.14
        if pin.group.kind == "meetingstone" then inset = size * 0.21 end
        for _, texture in ipairs(pin.textures) do
            texture:ClearAllPoints()
            texture:SetPoint("TOPLEFT", pin, "TOPLEFT", inset, -inset)
            texture:SetPoint("BOTTOMRIGHT", pin, "BOTTOMRIGHT", -inset, inset)
        end
    end
end

function WorldMap.RefreshWaypoint()
    wipe(WorldMap.waypointPositions)
    for _, pin in ipairs(WorldMap.pins) do
        if pin:IsShown() then WorldMap.UpdatePinStyle(pin) end
    end

    for _, pin in ipairs(WorldMap.minimapPins) do
        if pin:IsShown() then WorldMap.UpdatePinStyle(pin) end
    end
end

AzerothCompendium:EnableWaypointFallback(function() return ACOTABPC end)
AzerothCompendium:RegisterWaypointCallback(WorldMap.RefreshWaypoint)
AzerothCompendium:RegisterWaypointMarker(function(mapID, x, y)
    for _, pin in ipairs(WorldMap.pins) do
        local group = pin.group
        if pin:IsShown() and group ~= nil and group.mapID == mapID and abs(group.x / 100 - x) < 0.001 and abs(group.y / 100 - y) < 0.001 then return true end
    end

    return false
end)

function WorldMap.IsSecret(value)
    return issecretvalue ~= nil and issecretvalue(value)
end

function WorldMap.GetMinimapOffset(group, wx, wy, scale, radius, cosF, sinF)
    if group.worldPos == nil then
        local _, pos = C_Map.GetWorldPosFromMapPos(group.mapID, CreateVector2D(group.x / 100, group.y / 100))
        if pos ~= nil then group.worldPos = pos end
    end

    if group.worldPos == nil then return nil end
    local x, y = group.worldPos:GetXY()
    if x == nil or y == nil or WorldMap.IsSecret(x) or WorldMap.IsSecret(y) then return nil end
    local dx, dy = x - wx, y - wy
    local sx = -(dy * cosF - dx * sinF) * scale
    local sy = (dx * cosF + dy * sinF) * scale
    if sx * sx + sy * sy > radius * radius then return nil end
    return sx, sy
end

WorldMap.minimapLast = {time = 0}
function WorldMap.UpdateMinimap()
    local last = WorldMap.minimapLast
    local mapID = C_Map ~= nil and C_Map.GetBestMapForUnit ~= nil and C_Map.GetBestMapForUnit("player") or nil
    local wx, wy
    if UnitPosition ~= nil then wx, wy = UnitPosition("player") end
    local facing = GetPlayerFacing ~= nil and GetPlayerFacing() or 0
    local zoom = Minimap:GetZoom()
    local now = GetTime()
    if not (WorldMap.IsSecret(mapID) or WorldMap.IsSecret(wx) or WorldMap.IsSecret(wy) or WorldMap.IsSecret(facing) or WorldMap.IsSecret(zoom)) then
        if last.mapID == mapID and last.x == wx and last.y == wy and last.facing == facing and last.zoom == zoom and now - last.time < 1 then return end
        local mapChanged = last.mapID ~= mapID
        last.mapID, last.x, last.y, last.facing, last.zoom, last.time = mapID, wx, wy, facing, zoom, now
        if mapChanged and not WorldMap.UpdateMinimapState() then return end
    end

    WorldMap.RedrawMinimap()
end

function WorldMap.HideMinimapPins(from)
    for index = from or 1, #WorldMap.minimapPins do
        WorldMap.minimapPins[index]:Hide()
    end
end

function WorldMap.UpdateMinimapState()
    local updater = WorldMap.minimapUpdater
    if updater == nil or not updater.ready then return false end
    local active = false
    if WorldMap.IsLocationOwner() and C_Map ~= nil and C_Map.GetBestMapForUnit ~= nil and (AzerothCompendium:GetSharedOption("DUNGEONMINIMAPPINS") or AzerothCompendium:GetSharedOption("MEETINGSTONEMINIMAPPINS")) then
        local mapID = C_Map.GetBestMapForUnit("player")
        active = WorldMap.IsSecret(mapID) or mapID ~= nil and WorldMap.GetLocations(mapID) ~= nil
    end

    if active then
        if not updater:IsShown() then
            WorldMap.minimapLast.time = 0
            WorldMap.minimapLast.mapID = nil
            updater:Show()
        end
    else
        updater:Hide()
        WorldMap.HideMinimapPins()
    end

    return active
end

function WorldMap.RedrawMinimap()
    WorldMap.HideMinimapPins(WorldMap.PlaceMinimapPins() + 1)
end

function WorldMap.PlaceMinimapPins()
    if not WorldMap.IsLocationOwner() or C_Map == nil or C_Map.GetBestMapForUnit == nil or C_Map.GetWorldPosFromMapPos == nil or UnitPosition == nil then return 0 end
    local mapID = C_Map.GetBestMapForUnit("player")
    local groups = mapID ~= nil and WorldMap.GetLocations(mapID) or nil
    if groups == nil then return 0 end
    local wx, wy = UnitPosition("player")
    if wx == nil or wy == nil or WorldMap.IsSecret(wx) or WorldMap.IsSecret(wy) then return 0 end
    local zoom = Minimap:GetZoom()
    if zoom == nil then return 0 end
    local inside = tonumber(AzerothCompendium:GetCVar("minimapInsideZoom") or "")
    local outside = tonumber(AzerothCompendium:GetCVar("minimapZoom") or "")
    local yards = (inside == zoom and outside ~= zoom and WorldMap.minimapYards.indoor or WorldMap.minimapYards.outdoor)[zoom]
    if yards == nil or yards <= 0 then return 0 end
    local width = Minimap:GetWidth()
    local scale = width / yards
    local radius = width / 2
    local facing = 0
    if AzerothCompendium:GetCVar("rotateMinimap") == "1" then facing = GetPlayerFacing() or 0 end
    if WorldMap.IsSecret(facing) then return 0 end
    local cosF, sinF = math.cos(facing), math.sin(facing)
    local dungeonsOn = AzerothCompendium:GetSharedOption("DUNGEONMINIMAPPINS")
    local meetingStonesOn = AzerothCompendium:GetSharedOption("MEETINGSTONEMINIMAPPINS")
    local count = 0
    for _, group in ipairs(groups) do
        local enabled
        if group.kind == "meetingstone" then
            enabled = meetingStonesOn
        else
            enabled = dungeonsOn
        end

        if enabled then
            local sx, sy = WorldMap.GetMinimapOffset(group, wx, wy, scale, radius, cosF, sinF)
            if sx ~= nil then
                count = count + 1
                local pin = WorldMap.minimapPins[count]
                if pin == nil then
                    pin = WorldMap.CreatePin(Minimap)
                    WorldMap.minimapPins[count] = pin
                end

                pin.group = group
                pin:SetSize(MEETING_STONE_SIZE, MEETING_STONE_SIZE)
                pin:SetFrameLevel(Minimap:GetFrameLevel() + 10)
                WorldMap.UpdatePinStyle(pin)
                pin:ClearAllPoints()
                pin:SetPoint("CENTER", Minimap, "CENTER", sx, sy)
                pin:Show()
            end
        end
    end

    return count
end

if Minimap ~= nil then
    WorldMap.minimapUpdater = CreateFrame("FRAME", nil, Minimap)
    WorldMap.minimapUpdater.elapsed = 0
    WorldMap.minimapUpdater:Hide()
    WorldMap.minimapUpdater:SetScript("OnUpdate", AzerothCompendium.Profile("worldmap Minimap OnUpdate", function(sel, elapsed)
        sel.elapsed = sel.elapsed + elapsed
        if sel.elapsed < UPDATE_INTERVAL then return end
        sel.elapsed = 0
        WorldMap.UpdateMinimap()
    end))
    WorldMap.minimapZoneWatcher = CreateFrame("FRAME")
    for _, event in ipairs({"PLAYER_ENTERING_WORLD", "ZONE_CHANGED", "ZONE_CHANGED_INDOORS", "ZONE_CHANGED_NEW_AREA"}) do
        pcall(WorldMap.minimapZoneWatcher.RegisterEvent, WorldMap.minimapZoneWatcher, event)
    end
    WorldMap.minimapZoneWatcher:SetScript("OnEvent", AzerothCompendium.ProfileEvent("worldmap MinimapZone", function()
        WorldMap.minimapUpdater.ready = true
        WorldMap.UpdateMinimapState()
    end))
end

function WorldMap.GetCanvas()
    if WorldMapFrame == nil then return nil end
    if WorldMapFrame.GetCanvas ~= nil then return WorldMapFrame:GetCanvas() end
    if WorldMapFrame.ScrollContainer == nil then return nil end
    return WorldMapFrame.ScrollContainer.Child
end

function WorldMap.GetPoiScale()
    local zoom = 0
    if WorldMapFrame.GetCanvasZoomPercent ~= nil then zoom = WorldMapFrame:GetCanvasZoomPercent() or 0 end
    zoom = min(max(zoom, 0), 1)
    local scale = POI_START_SCALE + (POI_END_SCALE - POI_START_SCALE) * zoom
    if WorldMapFrame.GetGlobalPinScale ~= nil then scale = scale * (WorldMapFrame:GetGlobalPinScale() or 1) end
    return scale
end

function WorldMap.IsLocationOwner()
    if WorldMap.locationOwner == nil then WorldMap.locationOwner = not AzerothCompendium:IsAddOnLoaded("MapUtils") end
    return WorldMap.locationOwner
end

WorldMap.customPins = {}
WorldMap.customState = {}

function WorldMap.IsCustomSquareIcon(icon)
    if type(icon) == "number" then return true end
    if type(icon) ~= "string" then return false end
    return strfind(strlower(icon), "^interface\\icons\\") ~= nil
end

function WorldMap.CreateCustomPin(parent)
    local pin = CreateFrame("Button", nil, parent)
    pin:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    pin.icon = pin:CreateTexture(nil, "ARTWORK")
    pin.icon:SetAllPoints(pin)
    pin.portrait = pin:CreateTexture(nil, "ARTWORK")
    pin.portrait:SetPoint("TOPLEFT", pin, "TOPLEFT", 2, -2)
    pin.portrait:SetPoint("BOTTOMRIGHT", pin, "BOTTOMRIGHT", -2, 2)
    if pin.CreateMaskTexture ~= nil and pin.portrait.AddMaskTexture ~= nil then
        pin.mask = pin:CreateMaskTexture()
        pin.mask:SetAllPoints(pin.portrait)
        pin.mask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        pin.portrait:AddMaskTexture(pin.mask)
    end
    pin.ring = pin:CreateTexture(nil, "OVERLAY")
    pin.ring:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    pin.ring:SetTexCoord(0, 0.6, 0, 0.6)
    pin.ring:SetPoint("CENTER", pin, "CENTER", 0, 0)
    pin.owned = pin:CreateTexture(nil, "OVERLAY", nil, 2)
    pin.owned:SetTexture("Interface\\RaidFrame\\ReadyCheck-Ready")
    pin.owned:SetSize(12, 12)
    pin.owned:SetPoint("BOTTOMRIGHT", pin, "BOTTOMRIGHT", 2, -2)
    pin.label = pin:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    pin.label:SetPoint("CENTER", pin, "CENTER", 0, 0)
    local font, size = pin.label:GetFont()
    if font ~= nil then pin.label:SetFont(font, size, "OUTLINE") end
    pin:SetScript("OnEnter", function(sel)
        local entry = sel.entry
        if entry == nil then return end
        GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
        local kind = entry[1]
        if kind == "item" and type(entry[4]) == "number" then
            if GameTooltip.SetItemByID ~= nil then
                GameTooltip:SetItemByID(entry[4])
            else
                GameTooltip:SetHyperlink("item:" .. entry[4])
            end
            if entry.hint ~= nil and entry.hint ~= "" then GameTooltip:AddLine(entry.hint, 0.6, 0.9, 1, true) end
        elseif kind == "queststart" or kind == "questend" then
            GameTooltip:SetText(type(entry[4]) == "number" and AzerothCompendium:GetQuestNameByID(entry[4]) or "")
            GameTooltip:AddLine(AzerothCompendium:Trans(kind == "queststart" and "LID_MAPPINQUESTSTART" or "LID_MAPPINQUESTEND"), 1, 0.82, 0)
            if entry.hint ~= nil and entry.hint ~= "" then GameTooltip:AddLine(entry.hint, 0.6, 0.9, 1, true) end
        elseif kind == "marker" or kind == "objective" then
            local qid = type(entry.quest) == "number" and entry.quest or (type(entry.quest) == "table" and entry.quest[1] or nil)
            local qName = type(qid) == "number" and qid > 0 and AzerothCompendium:GetQuestNameByID(qid) or nil
            if entry.label ~= nil and entry.label ~= "" then
                GameTooltip:SetText(entry.label)
                if entry.tip ~= nil and entry.tip ~= "" then GameTooltip:AddLine(entry.tip, 1, 1, 1, true) end
            elseif entry.tip ~= nil and entry.tip ~= "" then
                GameTooltip:SetText(entry.tip)
            else
                GameTooltip:SetText(qName or " ")
            end
            if qName ~= nil and qName ~= "" and qName ~= entry.tip then GameTooltip:AddLine(qName, 1, 0.82, 0, true) end
            if entry.hint ~= nil and entry.hint ~= "" then GameTooltip:AddLine(entry.hint, 0.6, 0.9, 1, true) end
        end

        GameTooltip:Show()
    end)
    pin:SetScript("OnLeave", function(sel)
        if GameTooltip:IsOwned(sel) then GameTooltip:Hide() end
    end)
    pin:SetScript("OnClick", function(sel, button)
        local hook = WorldMap.debugHook
        if hook ~= nil and hook.isDebug ~= nil and hook.isDebug() and hook.onZonePinClick ~= nil and sel.entry ~= nil then
            hook.onZonePinClick(sel.entry, button)
        end
    end)
    return pin
end

function WorldMap.StyleCustomPin(pin, entry, size, isDebug)
    local kind = entry[1]
    pin.owned:Hide()
    pin.label:Hide()
    if kind == "item" then
        local _, _, _, _, tex = AzerothCompendium:GetItemDisplay(entry[4])
        pin.icon:Hide()
        pin.portrait:SetTexture(tex or 134400)
        pcall(pin.portrait.SetTexCoord, pin.portrait, 0.07, 0.93, 0.07, 0.93)
        pin.portrait:Show()
        pin.ring:SetSize((size - 4) * CUSTOM_PIN_RING_SCALE, (size - 4) * CUSTOM_PIN_RING_SCALE)
        pin.ring:SetVertexColor(1, 1, 1, 1)
        pin.ring:Show()
        local owned = not isDebug and AzerothCompendium.IsInstanceItemOwned ~= nil and AzerothCompendium:IsInstanceItemOwned(entry[4])
        pin.portrait:SetVertexColor(owned and 0.65 or 1, owned and 0.65 or 1, owned and 0.65 or 1)
        if owned then pin.owned:Show() end
        return
    end

    if kind == "marker" or kind == "objective" then
        local icon = entry[4] or 134400
        if WorldMap.IsCustomSquareIcon(icon) then
            pin.icon:Hide()
            pin.portrait:SetTexture(icon)
            pcall(pin.portrait.SetTexCoord, pin.portrait, 0.07, 0.93, 0.07, 0.93)
            pin.portrait:SetVertexColor(1, 1, 1)
            pin.portrait:Show()
            pin.ring:SetSize((size - 4) * CUSTOM_PIN_RING_SCALE, (size - 4) * CUSTOM_PIN_RING_SCALE)
            local gold = kind == "objective" or entry.quest ~= nil
            pin.ring:SetVertexColor(1, gold and 0.82 or 1, gold and 0.2 or 1, 1)
            pin.ring:Show()
        else
            pin.portrait:Hide()
            pin.ring:Hide()
            pin.icon:Show()
            if type(icon) == "string" and C_Texture ~= nil and C_Texture.GetAtlasInfo ~= nil and C_Texture.GetAtlasInfo(icon) ~= nil then
                pin.icon:SetAtlas(icon)
            else
                pin.icon:SetTexture(tonumber(icon) or icon)
            end
        end
        if entry.label ~= nil and entry.label ~= "" then
            pin.label:SetText(entry.label)
            pin.label:Show()
        end
        return
    end

    pin.portrait:Hide()
    pin.ring:Hide()
    pin.icon:Show()
    pin.icon:SetTexture(kind == "queststart" and "Interface\\GossipFrame\\AvailableQuestIcon" or "Interface\\GossipFrame\\ActiveQuestIcon")
end

function WorldMap.IsCustomPinVisible(MapPins, entry, isDebug)
    local kind = entry[1]
    if kind ~= "item" and kind ~= "objective" and kind ~= "marker" and kind ~= "queststart" and kind ~= "questend" then return false end
    if MapPins.IsHidden(entry) then return false end
    if isDebug then return true end
    if kind == "item" then return type(entry[4]) == "number" and MapPins.IsItemPinVisible(entry) end
    if kind == "queststart" or kind == "questend" then return MapPins.IsQuestPinVisible(entry) end
    return MapPins.IsMarkerPinVisible(entry)
end

function WorldMap.TryZoneDebugClick(button)
    local hook = WorldMap.debugHook
    if not IsShiftKeyDown() or not WorldMapFrame:IsShown() or (WorldMap.map ~= nil and WorldMap.map:IsShown()) then return false end
    if hook == nil or hook.isDebug == nil or not hook.isDebug() or hook.onZoneCanvasClick == nil then return false end
    local stitched = OpenMapAPI ~= nil and OpenMapAPI.IsStitched ~= nil and OpenMapAPI.IsStitched() or false
    if stitched or (hook.isCursorOverDebugUI ~= nil and hook.isCursorOverDebugUI()) then return false end
    local child = WorldMap.GetCanvas()
    local mapID = WorldMapFrame.GetMapID ~= nil and WorldMapFrame:GetMapID() or nil
    if child == nil or mapID == nil then return false end
    local left, top = child:GetLeft(), child:GetTop()
    local w, h = child:GetWidth(), child:GetHeight()
    local scale = child:GetEffectiveScale()
    if left == nil or top == nil or w == nil or w <= 0 or h == nil or h <= 0 or scale == nil or scale <= 0 then return false end
    local cx, cy = GetCursorPosition()
    local u = (cx / scale - left) / w
    local v = (top - cy / scale) / h
    if u < 0 or u > 1 or v < 0 or v > 1 then return false end
    return hook.onZoneCanvasClick(mapID, u, v, button) == true
end

function WorldMap.UpdateCustomPins(force)
    local child = WorldMap.GetCanvas()
    if child == nil or WorldMapFrame == nil or WorldMapFrame.GetMapID == nil then return end
    local mapID = WorldMapFrame:GetMapID()
    local scale = child:GetScale()
    local poiScale = WorldMap.GetPoiScale()
    local isInstShown = WorldMap.map ~= nil and WorldMap.map:IsShown() == true
    local hook = WorldMap.debugHook
    local isDebug = hook ~= nil and hook.isDebug ~= nil and hook.isDebug() == true
    local stitched = OpenMapAPI ~= nil and OpenMapAPI.IsStitched ~= nil and OpenMapAPI.IsStitched() or false
    local last = WorldMap.customState
    if not force and WorldMap.customKey == true and last.mapID == mapID and abs((last.scale or 0) - (scale or 0)) < 0.00005 and abs((last.poiScale or 0) - poiScale) < 0.00005 and last.isInstShown == isInstShown and last.isDebug == isDebug and last.stitched == stitched then return end
    WorldMap.customKey = true
    last.mapID, last.scale, last.poiScale, last.isInstShown, last.isDebug, last.stitched = mapID, scale, poiScale, isInstShown, isDebug, stitched
    for _, pin in ipairs(WorldMap.customPins) do
        pin:Hide()
    end

    if isInstShown or stitched or mapID == nil or scale == nil or scale <= 0 then return end
    local MapPins = AzerothCompendium.MapPins
    if MapPins == nil then return end
    local list = AzerothCompendium.INSTANCEMAPPINS and AzerothCompendium.INSTANCEMAPPINS[mapID]
    local hasAdded = not MapPins.ready and type(ACOTAB) == "table" and type(ACOTAB["MAPPINADDS"]) == "table" and next(ACOTAB["MAPPINADDS"]) ~= nil
    if (list == nil or #list == 0) and not isDebug and not hasAdded then return end
    if not MapPins.ready then
        MapPins.Init()
        list = AzerothCompendium.INSTANCEMAPPINS and AzerothCompendium.INSTANCEMAPPINS[mapID]
    end
    if list == nil or #list == 0 then return end
    local w, h = child:GetWidth(), child:GetHeight()
    if w == nil or w <= 0 or h == nil or h <= 0 then return end
    local count = 0
    for _, entry in ipairs(list) do
        if WorldMap.IsCustomPinVisible(MapPins, entry, isDebug) then
            count = count + 1
            local pin = WorldMap.customPins[count]
            if pin == nil then
                pin = WorldMap.CreateCustomPin(child)
                WorldMap.customPins[count] = pin
            end

            local pinScale = poiScale / scale
            if pinScale <= 0 then pinScale = 1 end
            pin.entry = entry
            pin:SetSize(CUSTOM_PIN_SIZE, CUSTOM_PIN_SIZE)
            pin:SetScale(pinScale)
            pin:SetFrameLevel(child:GetFrameLevel() + PIN_LEVEL + 5)
            WorldMap.StyleCustomPin(pin, entry, CUSTOM_PIN_SIZE, isDebug)
            local alpha = 1
            if isDebug and hook.getPinAlpha ~= nil then
                alpha = hook.getPinAlpha({debugEntry = entry}) or 1
            elseif not isDebug and entry[1] == "item" and AzerothCompendium.IsInstanceItemQuestCompleted ~= nil and AzerothCompendium:IsInstanceItemQuestCompleted(entry[4]) then
                alpha = 0.5
            end
            pin:SetAlpha(alpha)
            pin:ClearAllPoints()
            pin:SetPoint("CENTER", child, "TOPLEFT", w * entry[2] / pinScale, -h * entry[3] / pinScale)
            pin:Show()
        end
    end
end

function WorldMap.UpdateLocations()
    local child = WorldMap.GetCanvas()
    if child == nil or WorldMapFrame.GetMapID == nil then return end
    local mapID = WorldMapFrame:GetMapID()
    local scale = child:GetScale()
    local poiScale = WorldMap.GetPoiScale()
    local entrancesOn = AzerothCompendium:GetSharedOption("DUNGEONWORLDMAPPINS")
    local meetingStonesOn = AzerothCompendium:GetSharedOption("MEETINGSTONEWORLDMAPPINS")
    local stitched = OpenMapAPI ~= nil and OpenMapAPI.IsStitched ~= nil and OpenMapAPI.IsStitched() or false
    local last = WorldMap.locationState
    local prevMapID = last.mapID
    WorldMap.UpdateCustomPins(false)
    if WorldMap.debugHook ~= nil and WorldMap.debugHook.isDebug ~= nil and WorldMap.debugHook.isDebug() and WorldMap.debugHook.onWorldMapChanged ~= nil and prevMapID ~= mapID then
        WorldMap.debugHook.onWorldMapChanged()
    end
    if WorldMap.locationKey == true and last.mapID == mapID and abs((last.scale or 0) - (scale or 0)) < 0.00005 and abs(last.poiScale - poiScale) < 0.00005 and last.entrancesOn == entrancesOn and last.meetingStonesOn == meetingStonesOn and last.stitched == stitched then return end
    WorldMap.locationKey = true
    last.mapID, last.scale, last.poiScale, last.entrancesOn, last.meetingStonesOn, last.stitched = mapID, scale, poiScale, entrancesOn, meetingStonesOn, stitched
    for _, pin in ipairs(WorldMap.pins) do
        pin:Hide()
    end

    local groups = WorldMap.IsLocationOwner() and not stitched and WorldMap.GetLocations(mapID) or nil
    if groups == nil or scale == nil or scale <= 0 then return end
    local w = child:GetWidth()
    local h = child:GetHeight()
    local count = 0
    for _, group in ipairs(groups) do
        local meetingStone = group.kind == "meetingstone"
        if meetingStone and meetingStonesOn or not meetingStone and entrancesOn then
            count = count + 1
            local pin = WorldMap.pins[count]
            if pin == nil then
                pin = WorldMap.CreatePin(child)
                WorldMap.pins[count] = pin
            end

            local size = (meetingStone and MEETING_STONE_SIZE or WorldMap.GetEntranceSize(group)) * poiScale / scale
            pin.group = group
            pin:SetSize(size, size)
            pin:SetFrameLevel(child:GetFrameLevel() + PIN_LEVEL)
            WorldMap.UpdatePinStyle(pin)
            pin:ClearAllPoints()
            pin:SetPoint("CENTER", child, "TOPLEFT", w * group.x / 100, -h * group.y / 100)
            pin:Show()
        end
    end
end

if WorldMapFrame ~= nil then
    WorldMapFrame:HookScript("OnShow", AzerothCompendium.Profile("worldmap WorldMap OnShow", function()
        WorldMap.openMapReturnView = nil
        wipe(WorldMap.pinCache)
        WorldMap.customKey = nil
        WorldMap.map:Invalidate()
        if WorldMap.debugHook ~= nil and WorldMap.debugHook.onWorldMapChanged ~= nil then WorldMap.debugHook.onWorldMapChanged() end
    end))
    WorldMapFrame:HookScript("OnHide", AzerothCompendium.Profile("worldmap WorldMap OnHide", function()
        if WorldMap.debugHook ~= nil and WorldMap.debugHook.onWorldMapChanged ~= nil then WorldMap.debugHook.onWorldMapChanged() end
    end))

    local updater = CreateFrame("FRAME", nil, WorldMapFrame)
    updater.elapsed = 0
    updater:SetScript("OnUpdate", AzerothCompendium.Profile("worldmap Updater OnUpdate", function(sel, elapsed)
        sel.elapsed = sel.elapsed + elapsed
        if sel.elapsed < UPDATE_INTERVAL then return end
        sel.elapsed = 0
        WorldMap.UpdateLocations()
        local openMapView = OpenMapAPI ~= nil and _G["OpenMapDungeonView"] or nil
        if openMapView ~= nil and openMapView:IsShown() and WorldMap.map:IsShown() then openMapView:Hide() end
    end))

    local clicks = CreateFrame("FRAME")
    clicks:RegisterEvent("GLOBAL_MOUSE_DOWN")
    clicks:RegisterEvent("GLOBAL_MOUSE_UP")
    clicks:SetScript("OnEvent", AzerothCompendium.ProfileEvent("worldmap Click", function(_, event, button)
        if button ~= "LeftButton" then return end
        if event == "GLOBAL_MOUSE_DOWN" then
            if WorldMap.TryZoneDebugClick(button) then return end
            local insts, focus = WorldMap.GetOpenMapEntrance()
            local x, y = GetCursorPosition()
            local view = insts ~= nil and OpenMapAPI.GetView ~= nil and {OpenMapAPI.GetView()} or nil
            WorldMap.openMapDown = insts ~= nil and {insts, x, y, focus, view} or nil
            return
        end

        local down = WorldMap.openMapDown
        WorldMap.openMapDown = nil
        if down == nil or select(2, WorldMap.GetOpenMapEntrance()) ~= down[4] then return end
        local x, y = GetCursorPosition()
        if abs(x - down[2]) > OPENMAP_CLICK_DISTANCE or abs(y - down[3]) > OPENMAP_CLICK_DISTANCE then return end
        C_Timer.After(0, function() WorldMap.ShowOpenMapEntrance(down[1], down[5]) end)
    end))
end

function WorldMap.IsOpenMapMapsOff()
    if OpenMapAPI == nil or type(OpenMapDB) ~= "table" or type(OpenMapDB.worldmap) ~= "table" then return false end
    return OpenMapDB.worldmap.dungeonMaps == false
end

function WorldMap.GetOpenMapEntrance()
    if WorldMapFrame == nil or not WorldMapFrame:IsShown() or not WorldMap.IsOpenMapMapsOff() then return nil end
    local focus = nil
    if GetMouseFoci ~= nil then
        focus = GetMouseFoci()[1]
    elseif GetMouseFocus ~= nil then
        focus = GetMouseFocus()
    end

    if type(focus) ~= "table" or focus.IsForbidden ~= nil and focus:IsForbidden() then return nil end
    if type(focus.instances) == "table" and focus.OnClick ~= nil then
        if #focus.instances == 1 then return focus.instances, focus end
        return nil
    end

    local parent = focus.GetParent ~= nil and focus:GetParent() or nil
    if type(focus.inst) == "table" and type(parent) == "table" and type(parent.pin) == "table" and type(parent.pin.instances) == "table" then return {focus.inst}, focus end
    return nil
end

function WorldMap.ShowOpenMapEntrance(insts, view)
    local ids = {}
    for _, inst in ipairs(insts) do
        if type(inst[1]) == "number" and WorldMap.GetLevels(inst[1]) ~= nil then tinsert(ids, inst[1]) end
    end

    if #ids == 0 then return end
    local level = nil
    local wanted = #ids == 1 and type(insts[1][2]) == "string" and strlower(insts[1][2]) or nil
    for index, info in ipairs(wanted ~= nil and WorldMap.GetLevels(ids[1]) or {}) do
        local wing = info.inst ~= nil and info.inst.wing or nil
        local wingName = wing ~= nil and AzerothCompendium:Trans(wing, "enUS") or nil
        if level == nil and type(wingName) == "string" and wingName ~= "" and strfind(wanted, strlower(wingName), 1, true) then level = index end
    end

    WorldMap.returnMapID = WorldMapFrame:GetMapID()
    if WorldMap.map:Show(ids, level) then WorldMap.openMapReturnView = view ~= nil and view[1] ~= nil and view or nil end
end

AzerothCompendiumAPI = AzerothCompendiumAPI or {}
function AzerothCompendiumAPI.ShowInstanceMap(instances, level)
    return WorldMap.map:Show(instances, level)
end

function AzerothCompendiumAPI.IsInstanceMapShown()
    return WorldMap.map:IsShown()
end

function AzerothCompendiumAPI.ToggleInstanceMap()
    return WorldMap.map:Toggle()
end

function AzerothCompendiumAPI.GetInstanceMapMenuEntries()
    return WorldMap.map:GetMenuEntries()
end

function AzerothCompendiumAPI.SetInstanceMapDebugHook(hook)
    WorldMap.debugHook = hook
end

function AzerothCompendiumAPI.RefreshInstanceMap()
    wipe(WorldMap.pinCache)
    WorldMap.customKey = nil
    if WorldMap.map ~= nil then WorldMap.map:Invalidate() end
    if WorldMapFrame ~= nil and WorldMapFrame:IsShown() then WorldMap.UpdateCustomPins(true) end
end

function AzerothCompendiumAPI.SelectWorldMapInstanceLevel(artKey)
    if WorldMap.map ~= nil and WorldMap.map.SelectLevelByKey ~= nil then
        return WorldMap.map:SelectLevelByKey(artKey)
    end
    return false
end

function AzerothCompendiumAPI.GetWorldMapDebugTarget()
    if WorldMapFrame == nil or not WorldMapFrame:IsShown() then return nil end
    if WorldMap.map ~= nil and WorldMap.map:IsShown() and WorldMap.map.GetCurrentLevel ~= nil then
        local level, artFrame, levels = WorldMap.map:GetCurrentLevel()
        if level ~= nil and artFrame ~= nil then
            return {
                kind = "worldmap_instance",
                art = level.key,
                frame = artFrame,
                level = level,
                levels = levels,
                inst = level.inst,
                name = level.name,
            }
        end
    end

    local mapID = WorldMapFrame.GetMapID ~= nil and WorldMapFrame:GetMapID() or nil
    local canvas = WorldMap.GetCanvas()
    if mapID == nil or canvas == nil then return nil end
    local stitched = OpenMapAPI ~= nil and OpenMapAPI.IsStitched ~= nil and OpenMapAPI.IsStitched() or false
    local info = C_Map ~= nil and C_Map.GetMapInfo ~= nil and C_Map.GetMapInfo(mapID) or nil
    return {
        kind = "worldmap_zone",
        art = mapID,
        frame = canvas,
        name = info and info.name or nil,
        stitched = stitched,
    }
end
