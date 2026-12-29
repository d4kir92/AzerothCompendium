local _, AzerothCompendium = ...
local _, C_Timer, CreateFrame = AzerothCompendium.TraceEnv("mapwidget")
local MapWidget = {}
AzerothCompendium.DungeonMapWidget = MapWidget
MapWidget.config = {
    width = 360,
    height = 310,
    minWidth = 240,
    minHeight = 220,
    side = 10,
    top = 34,
    dropdownH = 24,
    dropdownGap = 6,
    bottom = 12,
    scaleMin = 0.5,
    scaleMax = 1.5,
    zoomMax = 4,
    zoomFactor = 1.25,
    media = "Interface\\AddOns\\AzerothCompendium\\media\\",
}

MapWidget.view = {
    zoom = 1,
    x = 0,
    y = 0,
    baseWidth = 0,
    baseHeight = 0,
}

MapWidget.selected = {}
local function IsSecret(value)
    return issecretvalue ~= nil and issecretvalue(value)
end

function MapWidget:IsEnabled()
    return AzerothCompendium:GetConfig("DUNGEONMAPWIDGET", true) == true
end

function MapWidget:GetLastInstanceID()
    if type(ACOTABPC) == "table" and ACOTABPC.DUNGEONMAPWIDGETLAST ~= nil then return ACOTABPC.DUNGEONMAPWIDGETLAST end

    return AzerothCompendium:GetConfig("DUNGEONMAPWIDGETLAST", nil)
end

function MapWidget:SetLastInstanceID(id)
    if id == nil then return end
    ACOTABPC = ACOTABPC or {}
    ACOTABPC.DUNGEONMAPWIDGETLAST = id
    AzerothCompendium:SetConfig("DUNGEONMAPWIDGETLAST", id)
end

function MapWidget:GetCurrentInstance()
    if IsInInstance == nil or GetInstanceInfo == nil then return nil end
    local inInstance, instanceType = IsInInstance()
    if not inInstance or (instanceType ~= "party" and instanceType ~= "raid") then return nil end
    local name, _, _, _, _, _, _, instanceID = GetInstanceInfo()
    if IsSecret(name) or IsSecret(instanceID) or instanceID == nil then return nil end

    return instanceID, name
end

function MapWidget:GetAvailableInstances()
    local dungeons = {}
    local raids = {}
    local maps = AzerothCompendium.INSTANCEMAPS or {}
    for _, inst in ipairs(AzerothCompendium:GetInstances("dungeon")) do
        if maps[inst.id] ~= nil and #maps[inst.id] > 0 and AzerothCompendium:IsInstanceInFlavor(inst) then tinsert(dungeons, inst) end
    end

    for _, inst in ipairs(AzerothCompendium:GetInstances("raid")) do
        if maps[inst.id] ~= nil and #maps[inst.id] > 0 and AzerothCompendium:IsInstanceInFlavor(inst) then tinsert(raids, inst) end
    end

    return dungeons, raids
end

function MapWidget:FindInstanceByID(id)
    if id == nil then return nil end
    local dungeons, raids = self:GetAvailableInstances()
    for _, list in ipairs({dungeons, raids}) do
        for _, inst in ipairs(list) do
            if inst.id == id then return inst end
        end
    end

    local wm = AzerothCompendium.WorldMap
    local mapped = wm and wm.instanceMaps and wm.instanceMaps[id]
    if mapped ~= nil then
        for _, targetID in ipairs(mapped) do
            local inst = self:FindInstanceByID(targetID)
            if inst ~= nil then return inst end
        end
    end

    for _, list in ipairs({dungeons, raids}) do
        for _, inst in ipairs(list) do
            if inst.parentID == id then return inst end
        end
    end

    return nil
end

function MapWidget:GetLevelsForInstance(inst)
    if inst == nil then return nil end
    local list = AzerothCompendium.INSTANCEMAPS and AzerothCompendium.INSTANCEMAPS[inst.id]
    if list == nil or #list == 0 then return nil end
    local levels = {}
    for _, info in ipairs(list) do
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

    return levels
end

function MapWidget:GetLevels(instanceID)
    if instanceID == nil then return nil end
    local wm = AzerothCompendium.WorldMap
    if wm ~= nil and wm.GetLevels ~= nil then
        local levels = wm.GetLevels(instanceID)
        if levels ~= nil and #levels > 0 then return levels end
    end

    local inst = self:FindInstanceByID(instanceID)

    return self:GetLevelsForInstance(inst)
end

function MapWidget:FormatInstanceLabel(inst)
    if inst == nil then return "" end
    local name = AzerothCompendium:GetInstanceName(inst)
    if inst.minLevel and inst.maxLevel and inst.minLevel > 0 then return format("%s (%d-%d)", name, inst.minLevel, inst.maxLevel) end

    return name
end

local BRS_SUBZONE_WINGS = {
    ["hall of binding"] = 229002,
    ["halle der bindung"] = 229002,
    ["the rookery"] = 229002,
    ["die brutstätte"] = 229002,
    ["brutstätte"] = 229002,
    ["dragonspire hall"] = 229002,
    ["drachenspitzenhalle"] = 229002,
    ["blackrock stadium"] = 229002,
    ["schwarzfelsstadion"] = 229002,
    ["the furnace"] = 229002,
    ["der schmelzofen"] = 229002,
    ["schmelzofen"] = 229002,
    ["spire throne"] = 229002,
    ["spitzenthron"] = 229002,
    ["the beast's lair"] = 229002,
    ["höhle der bestie"] = 229002,
    ["tazz'alaor"] = 229001,
    ["tazz'alor"] = 229001,
    ["skitterweb tunnels"] = 229001,
    ["spinnwebentunnel"] = 229001,
    ["hordemar city"] = 229001,
    ["hordemar"] = 229001,
    ["mok'doom"] = 229001,
    ["halycon's lair"] = 229001,
    ["halycons hort"] = 229001,
    ["the storehouse"] = 229001,
    ["das lagerhaus"] = 229001,
    ["lagerhaus"] = 229001,
    ["chamber of battle"] = 229001,
    ["kammer der schlacht"] = 229001,
    ["the burning shrine"] = 229001,
}

local function GetBlackrockSpireWing(self, ignoreTracker)
    local wx, wy, wz = nil, nil, nil
    if UnitPosition ~= nil then
        local nx, ny, nz = UnitPosition("player")
        if not IsSecret(nx) and not IsSecret(ny) and type(nx) == "number" and type(ny) == "number" then
            wx, wy = nx, ny
            if not IsSecret(nz) and type(nz) == "number" then wz = nz end
        end
    end

    if wx == nil and self.GetInstancePosition ~= nil then
        local gx, gy, gz = self:GetInstancePosition()
        if type(gx) == "number" and type(gy) == "number" then
            wx, wy = gx, gy
            if type(gz) == "number" then wz = gz end
        end
    end

    if wz ~= nil then
        if wz >= 95 then return 229002 end
        if wz >= 78 and wx ~= nil and wy ~= nil and wx >= 30 and wy >= -370 then return 229002 end
        if wz < 42 then return 229001 end
    end

    if wx ~= nil and wy ~= nil and (wx < 15 or wy < -385) then return 229001 end

    for _, getter in ipairs({GetSubZoneText, GetMinimapZoneText}) do
        if type(getter) == "function" then
            local ok, text = pcall(getter)
            if ok and not IsSecret(text) and type(text) == "string" and text ~= "" then
                local wing = BRS_SUBZONE_WINGS[strlower(strtrim(text))]
                if wing ~= nil then return wing end
            end
        end
    end

    if not ignoreTracker and self.DungeonTracker ~= nil and self.DungeonTracker.GetRun ~= nil then
        local run = self.DungeonTracker:GetRun()
        if type(run) == "table" and run.instanceID == 229 and run.wing ~= nil then return run.wing end
    end

    return nil
end

function AzerothCompendium:GetCurrentWingID(instanceID, ignoreTracker)
    local wm = self.WorldMap
    local ids = instanceID and wm and wm.instanceMaps and wm.instanceMaps[instanceID]
    if ids == nil or #ids < 2 then return nil end
    if instanceID == 229 then return GetBlackrockSpireWing(self, ignoreTracker) end
    local maps = self.INSTANCEMAPS or {}
    local keyWing = {}
    local keyShared = {}
    for _, id in ipairs(ids) do
        for _, info in ipairs(maps[id] or {}) do
            if keyWing[info.id] == nil then
                keyWing[info.id] = id
            elseif keyWing[info.id] ~= id then
                keyShared[info.id] = true
            end
        end
    end

    local uiMapID = C_Map ~= nil and C_Map.GetBestMapForUnit ~= nil and C_Map.GetBestMapForUnit("player") or nil
    if uiMapID ~= nil and not IsSecret(uiMapID) and not keyShared[uiMapID] and keyWing[uiMapID] ~= nil then
        return keyWing[uiMapID]
    end

    if self.FindBestInstanceLevelForPosition ~= nil then
        local candidates = {}
        local wingByIdx = {}
        for _, id in ipairs(ids) do
            for _, info in ipairs(maps[id] or {}) do
                tinsert(candidates, info)
                wingByIdx[#candidates] = id
            end
        end

        local best, idx = self:FindBestInstanceLevelForPosition(candidates, 0.02)
        if idx ~= nil and (best == nil or not keyShared[best.id]) then return wingByIdx[idx] end
    elseif self.IsInstancePositionInArt ~= nil then
        for _, id in ipairs(ids) do
            for _, info in ipairs(maps[id] or {}) do
                if not keyShared[info.id] and self:IsInstancePositionInArt(info.file, 0.02) then return id end
            end
        end
    end

    return nil
end

function MapWidget:GetCurrentWing(instanceID)
    return AzerothCompendium:GetCurrentWingID(instanceID)
end

function MapWidget:IsShowingInstance(instanceID)
    if self.activeID == instanceID then return true end
    local wm = AzerothCompendium.WorldMap
    for _, id in ipairs(wm and wm.instanceMaps and wm.instanceMaps[instanceID] or {}) do
        if self.activeID == id then return true end
    end

    return false
end

function MapWidget:CheckWing()
    local now = GetTime()
    if self.wingCheckAt ~= nil and now - self.wingCheckAt < 1 then return end
    self.wingCheckAt = now
    local instanceID = self.instanceID
    if instanceID == nil or self.forced or not self:IsShowingInstance(instanceID) then return end
    local wing = self:GetCurrentWing(instanceID)
    if wing == nil or wing == self.wingID then return end
    self.wingID = wing
    self:SelectInstanceByID(instanceID, true, self.zoneName)
end

function MapWidget:SelectInstanceByID(id, fromZone, fallbackName)
    if fromZone then id = self:GetCurrentWing(id) or id end
    local levels = fromZone and self:GetLevels(id) or nil
    local inst = self:FindInstanceByID(id)
    if levels == nil and inst ~= nil then levels = self:GetLevelsForInstance(inst) end
    if levels == nil or #levels == 0 then return false end
    local key = inst and inst.id or id
    self.activeID = key
    self.selectedInst = inst or (levels[1] and levels[1].inst)
    if fromZone and fallbackName ~= nil and (inst == nil or inst.id ~= id) then
        self.instanceName = fallbackName
    else
        self.instanceName = self.selectedInst and AzerothCompendium:GetInstanceName(self.selectedInst) or fallbackName
    end

    self.levels = levels
    local defaultIdx = AzerothCompendium.GetDefaultInstanceFloorIndex ~= nil and AzerothCompendium:GetDefaultInstanceFloorIndex(levels) or 1
    self.levelIndex = self.selected[key] or defaultIdx
    if self.levelIndex > #levels then self.levelIndex = defaultIdx end
    self.autoFloor = self.autoFloor or {}
    if AzerothCompendium.ResetInstanceAutoFloor ~= nil then AzerothCompendium:ResetInstanceAutoFloor(self.autoFloor) end
    self:SetLastInstanceID(key)
    self:ResetView()
    self:Refresh()

    return true
end

function MapWidget:EnsureInstanceLoaded()
    if self.levels ~= nil and #self.levels > 0 then return true end
    local instanceID, name = self:GetCurrentInstance()
    if instanceID ~= nil and self:SelectInstanceByID(instanceID, true, name) then return true end
    local lastID = self:GetLastInstanceID()
    if lastID ~= nil and self:SelectInstanceByID(lastID, false) then return true end
    local dungeons, raids = self:GetAvailableInstances()
    local fallback = dungeons[1] or raids[1]
    if fallback ~= nil then return self:SelectInstanceByID(fallback.id, false) end

    return false
end

function MapWidget:ResetView()
    self.view.zoom = 1
    self.view.x = 0
    self.view.y = 0
    self.view.drag = nil
    if self.followMember ~= nil then self.followWantZoom = true end
end

function MapWidget:GetCursorOffset()
    local viewport = self.frame and self.frame.viewport
    if viewport == nil then return nil end
    local scale = viewport:GetEffectiveScale()
    local centerX, centerY = viewport:GetCenter()
    if scale == nil or scale <= 0 or centerX == nil then return nil end
    local cursorX, cursorY = GetCursorPosition()

    return cursorX / scale - centerX, cursorY / scale - centerY
end

function MapWidget:ApplyView()
    local frame = self.frame
    if frame == nil or frame.art == nil or frame.viewport == nil then return end
    local view = self.view
    local vw = frame.viewport:GetWidth() or 0
    local vh = frame.viewport:GetHeight() or 0
    if vw <= 0 or vh <= 0 or view.baseWidth <= 0 or view.baseHeight <= 0 then return end
    local width = view.baseWidth * view.zoom
    local height = view.baseHeight * view.zoom
    local maxX = max(0, (width - vw) / 2)
    local maxY = max(0, (height - vh) / 2)
    view.x = min(maxX, max(-maxX, view.x))
    view.y = min(maxY, max(-maxY, view.y))
    frame.art:SetSize(width, height)
    frame.art:ClearAllPoints()
    frame.art:SetPoint("CENTER", frame.viewport, "CENTER", view.x, view.y)
    AzerothCompendium:LayoutInstanceMapArt(frame.art, width)
    self:RefreshPins()
    self:UpdatePlayerArrow()
end

function MapWidget:UpdatePlayerArrow()
    local frame = self.frame
    if frame == nil or not frame:IsShown() or frame.art == nil or not frame.art:IsShown() then
        if AzerothCompendium.HideInstancePosArrow ~= nil then AzerothCompendium:HideInstancePosArrow(self.posArrow, "AC_MapWidget") end
        if AzerothCompendium.HideInstanceGroupPins ~= nil then AzerothCompendium:HideInstanceGroupPins(self.groupLayer) end
        return
    end

    self:CheckWing()
    if self.levels ~= nil and #self.levels > 1 and AzerothCompendium.UpdateInstanceAutoFloor ~= nil then
        local enabled = AzerothCompendium.GetSharedOption == nil or AzerothCompendium:GetSharedOption("INSTANCEPLAYERPOS")
        self.autoFloor = self.autoFloor or {}
        local nextIndex = AzerothCompendium:UpdateInstanceAutoFloor(self.autoFloor, self.levels, self.levelIndex or 1, "AC_MapWidget", enabled)
        if nextIndex ~= nil and self.levels[nextIndex] ~= nil then
            self:SelectLevel(nextIndex, true)
            return
        end
    end

    local info = self.levels and self.levels[self.levelIndex or 1]
    if info == nil then
        if AzerothCompendium.HideInstancePosArrow ~= nil then AzerothCompendium:HideInstancePosArrow(self.posArrow, "AC_MapWidget") end
        if AzerothCompendium.HideInstanceGroupPins ~= nil then AzerothCompendium:HideInstanceGroupPins(self.groupLayer) end
        return
    end

    if AzerothCompendium.UpdateInstancePosArrow ~= nil then
        local enabled = AzerothCompendium.GetSharedOption == nil or AzerothCompendium:GetSharedOption("INSTANCEPLAYERPOS")
        if enabled then
            if self.posArrow == nil then
                self.posArrow = AzerothCompendium:CreateInstancePosArrow(frame.viewport, frame.viewport:GetFrameLevel() + 700, 20)
                if AzerothCompendium.SetInstancePinScaleGetter ~= nil then AzerothCompendium:SetInstancePinScaleGetter(self.posArrow, function() return MapWidget:GetPartyPinScale() end) end
            end

            local shown, pu, pv = AzerothCompendium:UpdateInstancePosArrow(self.posArrow, frame.art, info.file, "AC_MapWidget", true)
            if self.pinSet ~= nil and self.pinSet.UpdateRouteProgress ~= nil then self.pinSet:UpdateRouteProgress(shown and pu or nil, shown and pv or nil) end
        else
            AzerothCompendium:HideInstancePosArrow(self.posArrow, "AC_MapWidget")
            if self.pinSet ~= nil and self.pinSet.UpdateRouteProgress ~= nil then self.pinSet:UpdateRouteProgress(nil, nil) end
        end
    end

    if AzerothCompendium.UpdateInstanceGroupPins ~= nil then
        local groupEnabled = AzerothCompendium.GetSharedOption == nil or AzerothCompendium:GetSharedOption("INSTANCEGROUPPOS")
        if groupEnabled then
            if self.groupLayer == nil then
                self.groupLayer = AzerothCompendium:CreateInstanceGroupLayer(frame.viewport, frame.viewport:GetFrameLevel() + 699, 20)
                if AzerothCompendium.SetInstancePinScaleGetter ~= nil then AzerothCompendium:SetInstancePinScaleGetter(self.groupLayer, function() return MapWidget:GetPartyPinScale() end) end
            end

            self.groupLayer.level = frame.viewport:GetFrameLevel() + 699
            AzerothCompendium:UpdateInstanceGroupPins(self.groupLayer, frame.art, info.file, true)
        else
            AzerothCompendium:HideInstanceGroupPins(self.groupLayer)
        end
    end

    self:FollowTarget()
    self:UpdateGroupList()
end

function MapWidget:LayoutArt()
    local frame = self.frame
    local info = self.levels and self.levels[self.levelIndex or 1]
    if frame == nil or frame.viewport == nil or info == nil then return end
    local vw = frame.viewport:GetWidth() or 0
    local vh = frame.viewport:GetHeight() or 0
    if vw <= 0 or vh <= 0 then return end
    local aw = info.width or 1024
    local ah = info.height or 683
    local ratio = ah / aw
    local width = vw
    local height = vw * ratio
    if height > vh then
        height = vh
        width = vh / ratio
    end

    self.view.baseWidth = width
    self.view.baseHeight = height
    self:ApplyView()
end

function MapWidget:FindLevelIndex(key)
    for index, level in ipairs(self.levels or {}) do
        if level.key == key then return index end
    end

    return nil
end

function MapWidget:SelectLevel(index, isAuto)
    if self.levels == nil or index == nil or index < 1 or index > #self.levels then return end
    if not isAuto and AzerothCompendium.MarkInstanceFloorManual ~= nil then
        self.autoFloor = self.autoFloor or {}
        AzerothCompendium:MarkInstanceFloorManual(self.autoFloor)
    end

    self.levelIndex = index
    if self.activeID ~= nil then self.selected[self.activeID] = index end
    if not isAuto or not self:IsFollowing() then self:ResetView() end
    self:Refresh()
end

function MapWidget:SavePosition()
    local frame = self.frame
    if frame == nil then return end
    local left, top = frame:GetLeft(), frame:GetTop()
    if left == nil or top == nil then return end
    AzerothCompendium:SetConfig("DUNGEONMAPWIDGETPOS", {left, top})
end

function MapWidget:RestorePosition()
    local frame = self.frame
    local pos = AzerothCompendium:GetConfig("DUNGEONMAPWIDGETPOS", nil)
    frame:ClearAllPoints()
    if type(pos) == "table" and pos[1] and pos[2] then
        frame:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", pos[1], pos[2])
    else
        frame:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", -80, -320)
    end
end

function MapWidget:SaveSize()
    local frame = self.frame
    if frame == nil then return end
    AzerothCompendium:SetConfig("DUNGEONMAPWIDGETSIZE", {floor(frame:GetWidth() + 0.5), floor(frame:GetHeight() + 0.5)})
    AzerothCompendium:SetConfig("DUNGEONMAPWIDGETSCALE", frame:GetScale())
    self:SavePosition()
end

function MapWidget:GetSavedSize()
    local size = AzerothCompendium:GetConfig("DUNGEONMAPWIDGETSIZE", nil)
    if type(size) == "table" and size[1] and size[2] then return size[1], size[2] end

    return self.config.width, self.config.height
end

function MapWidget:ApplyScale(value)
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

function MapWidget:OnPinEnter(pin)
    local row = pin.row
    if row == nil then return end
    GameTooltip:SetOwner(pin, "ANCHOR_RIGHT")
    if row[1] == "boss" then
        GameTooltip:SetText(row[5] or "")
        local levelText = AzerothCompendium:FormatBossLevel(row[6])
        if levelText ~= nil then GameTooltip:AddLine(levelText, 1, 1, 1) end
        AzerothCompendium:AddBossDailyRealTooltipLine(GameTooltip, AzerothCompendium:GetBossDailyRealStatus(row[4]))
        if row.hint ~= nil and row.hint ~= "" then GameTooltip:AddLine(row.hint, 0.6, 0.9, 1, true) end
        GameTooltip:AddLine(AzerothCompendium:Trans("LID_MAPPINBOSSHINT"), 0.6, 0.6, 0.6)
    elseif row[1] == "item" then
        if GameTooltip.SetItemByID ~= nil then
            GameTooltip:SetItemByID(row[4])
        else
            GameTooltip:SetHyperlink("item:" .. row[4])
        end
        if row.hint ~= nil and row.hint ~= "" then GameTooltip:AddLine(row.hint, 0.6, 0.9, 1, true) end
    elseif row[1] == "npc" then
        AzerothCompendium:AddQuestNpcTooltip(GameTooltip, row[4], row[5], row.debugEntry ~= nil, row.hint)
    elseif row[1] == "queststart" or row[1] == "questend" then
        GameTooltip:SetText(row[5] or "")
        GameTooltip:AddLine(AzerothCompendium:Trans(row[1] == "queststart" and "LID_MAPPINQUESTSTART" or "LID_MAPPINQUESTEND"), 1, 0.82, 0)
        if row.hint ~= nil and row.hint ~= "" then GameTooltip:AddLine(row.hint, 0.6, 0.9, 1, true) end
    elseif row[1] == "marker" or row[1] == "objective" then
        if row.label ~= nil and row.label ~= "" then
            GameTooltip:SetText(row.label)
            if row.tip ~= nil and row.tip ~= "" then GameTooltip:AddLine(row.tip, 1, 1, 1, true) end
        elseif row.tip ~= nil and row.tip ~= "" then
            GameTooltip:SetText(row.tip)
        else
            local fallbackTitle = row[1] == "objective" and row.questName or " "
            GameTooltip:SetText(fallbackTitle ~= "" and fallbackTitle or " ")
        end
        if row.quest ~= nil then
            local qid = type(row.quest) == "number" and row.quest or (type(row.quest) == "table" and row.quest[1] or nil)
            local questName = type(qid) == "number" and qid > 0 and AzerothCompendium:GetQuestNameByID(qid) or row.questName
            if questName ~= nil and questName ~= "" then GameTooltip:AddLine(questName, 1, 0.82, 0, true) end
        end
        if row.hint ~= nil and row.hint ~= "" then GameTooltip:AddLine(row.hint, 0.6, 0.9, 1, true) end
    elseif row[1] == "level" then
        local target = self.levels and self.levels[pin.level]
        local wm = AzerothCompendium.WorldMap
        GameTooltip:SetText(wm and wm.GetLabel and wm.GetLabel(self.levels, target) or (target and target.name) or "")
        GameTooltip:AddLine(AzerothCompendium:Trans("LID_MAPPINLEVELHINT"), 0.6, 0.6, 0.6)
    else
        GameTooltip:SetText(AzerothCompendium:Trans("LID_ENTRANCE"))
    end

    GameTooltip:Show()
end

function MapWidget:OnPinLeave(pin)
    if GameTooltip:IsOwned(pin) then GameTooltip:Hide() end
end

function MapWidget:OnPinMouseUp(pin, button)
    if not pin:IsMouseOver() then return end
    if button == "RightButton" then
        self:ResetView()
        self:ApplyView()

        return
    end

    local row = pin.row
    if button ~= "LeftButton" or row == nil then return end
    if row[1] == "level" and pin.level ~= nil then
        self:OnPinLeave(pin)
        self:SelectLevel(pin.level)
    elseif row[1] == "boss" and AzerothCompendiumAPI ~= nil and AzerothCompendiumAPI.ShowBossLoot ~= nil then
        local info = self.levels and self.levels[self.levelIndex or 1]
        if info == nil or info.file == nil then return end
        self:OnPinLeave(pin)
        AzerothCompendiumAPI.ShowBossLoot(strmatch(info.file, "([^\\]+)$"), row[4])
    elseif row[1] == "queststart" or row[1] == "questend" or row[1] == "objective" or row[1] == "npc" then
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
            if AzerothCompendium:TryInsertQuestChatLink(qid) then return end
            if AzerothCompendium.ShowQuestWowheadLink and AzerothCompendium:ShowQuestWowheadLink(qid) then return end
        end
    end
end

function MapWidget:RefreshPins()
    local frame = self.frame
    if frame == nil or not frame:IsShown() then return end
    local info = self.levels and self.levels[self.levelIndex or 1]
    if info == nil then
        if self.pinSet ~= nil then self.pinSet:Hide() end

        return
    end

    local wm = AzerothCompendium.WorldMap
    local rows = wm and wm.GetPins and wm.GetPins(info) or nil
    if rows == nil then
        if self.pinSet ~= nil then self.pinSet:Hide() end

        return
    end

    if self.pinSet == nil then
        self.pinSet = AzerothCompendium:CreateInstancePins(frame.viewport, {
            ["media"] = self.config.media,
            ["onEnter"] = function(pin) self:OnPinEnter(pin) end,
            ["onLeave"] = function(pin) self:OnPinLeave(pin) end,
            ["onMouseUp"] = function(pin, button) self:OnPinMouseUp(pin, button) end,
            ["getLevel"] = function(row) return self:FindLevelIndex(row[4]) end,
            ["isEnabled"] = function(kind) return AzerothCompendium.MapPins ~= nil and AzerothCompendium.MapPins.IsEnabled(kind) end,
            ["isPatrolEnabled"] = function() return AzerothCompendium:GetSharedOption("INSTANCEPINS_PATROL") end,
            ["isRouteEnabled"] = function() return AzerothCompendium:GetSharedOption("INSTANCEPINS_ROUTE") end,
            ["isRouteFullEnabled"] = function() return AzerothCompendium:GetSharedOption("INSTANCEPINS_ROUTEFULL") end,
            ["getRouteBossName"] = function(npcID)
                if AzerothCompendium.MapPins ~= nil and AzerothCompendium.MapPins.GetNpcName ~= nil then return AzerothCompendium.MapPins.GetNpcName(npcID) end
                return tostring(npcID)
            end,
            ["isQuestVisible"] = function(row) return AzerothCompendium.MapPins == nil or AzerothCompendium.MapPins.IsQuestPinVisible(row) end,
            ["isItemVisible"] = function(row) return AzerothCompendium.MapPins == nil or AzerothCompendium.MapPins.IsItemPinVisible(row) end,
            ["isMarkerVisible"] = function(row) return AzerothCompendium.MapPins == nil or AzerothCompendium.MapPins.IsMarkerPinVisible(row) end,
            ["isBossKilled"] = function(row) return AzerothCompendium.DungeonTracker ~= nil and AzerothCompendium.DungeonTracker:IsBossKilled(row[4]) end,
            ["getBossReal"] = function(row) return AzerothCompendium:GetBossDailyRealStatus(row[4]) end,
            ["getBossScale"] = function() return MapWidget:GetBossPinScale() end,
        })
    end

    local artScale = AzerothCompendium.GetInstancePinArtScale ~= nil and AzerothCompendium:GetInstancePinArtScale(self.view.baseWidth, self.view.baseHeight) or 1
    local routeInst = info.inst ~= nil and info.inst.id or (self.instance ~= nil and self.instance.id) or nil
    local routeArt = info.key or info.id or nil
    self.pinSet:Update(rows, frame.art, 1, nil, artScale, routeInst ~= nil and routeArt ~= nil and {instanceID = routeInst, artID = routeArt} or nil)
end

function MapWidget:GetTitleRegion(frame)
    if type(frame.GetTitleText) == "function" then
        local ok, title = pcall(frame.GetTitleText, frame)
        if ok and title then return title end
    end

    if type(frame.TitleContainer) == "table" and frame.TitleContainer.TitleText then return frame.TitleContainer.TitleText end
    if frame.TitleText then return frame.TitleText end

    return _G[frame:GetName() .. "TitleText"]
end

function MapWidget:BuildDropdownSections()
    local dungeons, raids = self:GetAvailableInstances()
    local sections = {}
    if #dungeons > 0 then
        local items = {}
        for _, inst in ipairs(dungeons) do
            tinsert(items, {
                text = self:FormatInstanceLabel(inst),
                id = inst.id,
            })
        end

        tinsert(sections, {
            title = AzerothCompendium:Trans("LID_DUNGEONS"),
            items = items,
        })
    end

    if #raids > 0 then
        local items = {}
        for _, inst in ipairs(raids) do
            tinsert(items, {
                text = self:FormatInstanceLabel(inst),
                id = inst.id,
            })
        end

        tinsert(sections, {
            title = AzerothCompendium:Trans("LID_RAIDS"),
            items = items,
        })
    end

    return sections
end

function MapWidget:CreateDungeonDropdown(parent)
    local modern = AzerothCompendium:CheckTemplates("WowStyle1DropdownTemplate")
    local dropdown = CreateFrame(modern and "DropdownButton" or "Button", nil, parent, modern and "WowStyle1DropdownTemplate" or "UIPanelButtonTemplate")
    dropdown:SetHeight(self.config.dropdownH)
    if modern and dropdown.SetupMenu then
        dropdown:SetupMenu(function(_, root)
            if root.SetScrollMode then root:SetScrollMode(320) end
            for _, section in ipairs(MapWidget:BuildDropdownSections()) do
                if section.title then root:CreateTitle(section.title) end
                for _, item in ipairs(section.items) do
                    local id = item.id
                    root:CreateRadio(item.text, function() return MapWidget.activeID == id end, function() MapWidget:SelectInstanceByID(id, false) end)
                end
            end
        end)
    else
        dropdown:SetScript("OnClick", function(sel)
            local entries = {}
            for _, section in ipairs(MapWidget:BuildDropdownSections()) do
                if section.title then
                    tinsert(entries, {
                        text = section.title,
                        isTitle = true,
                    })
                end

                for _, item in ipairs(section.items) do
                    local id = item.id
                    tinsert(entries, {
                        text = item.text,
                        checked = function() return MapWidget.activeID == id end,
                        func = function() MapWidget:SelectInstanceByID(id, false) end,
                    })
                end
            end

            AzerothCompendium:ShowContextMenu(sel, entries)
        end)
    end

    return dropdown
end

function MapWidget:GetLevelLabel(levels, level)
    if level == nil then return "" end
    local wm = AzerothCompendium.WorldMap

    return wm and wm.GetLabel and wm.GetLabel(levels, level) or level.name or ""
end

function MapWidget:IsLevelsPinned()
    return AzerothCompendium:GetConfig("DUNGEONMAPWIDGETLEVELPINNED", false) == true
end

function MapWidget:SetLevelsPinned(pinned)
    AzerothCompendium:SetConfig("DUNGEONMAPWIDGETLEVELPINNED", pinned == true)
    AzerothCompendium:HideGameTooltip()
    self:Refresh()
end

function MapWidget:BuildLevelEntries()
    local levels = self.levels or {}
    local entries = {}
    for index, level in ipairs(levels) do
        tinsert(entries, {
            text = self:GetLevelLabel(levels, level),
            checked = function() return MapWidget.levelIndex == index end,
            func = function() MapWidget:SelectLevel(index) end,
        })
    end

    tinsert(entries, {
        divider = true,
    })

    tinsert(entries, {
        text = AzerothCompendium:Trans("LID_MAPLEVELSPIN"),
        func = function() MapWidget:SetLevelsPinned(true) end,
    })

    return entries
end

function MapWidget:CreateLevelDropdown(parent)
    local modern = AzerothCompendium:CheckTemplates("WowStyle1DropdownTemplate")
    local dropdown = CreateFrame(modern and "DropdownButton" or "Button", nil, parent, modern and "WowStyle1DropdownTemplate" or "UIPanelButtonTemplate")
    dropdown:SetHeight(self.config.dropdownH)
    if modern and dropdown.SetupMenu then
        dropdown:SetupMenu(function(_, root)
            if root.SetScrollMode then root:SetScrollMode(320) end
            for _, entry in ipairs(MapWidget:BuildLevelEntries()) do
                if entry.divider then
                    root:CreateDivider()
                elseif entry.checked ~= nil then
                    root:CreateRadio(entry.text, entry.checked, entry.func)
                else
                    root:CreateButton(entry.text, entry.func)
                end
            end
        end)
    else
        dropdown:SetScript("OnClick", function(sel) AzerothCompendium:ShowContextMenu(sel, MapWidget:BuildLevelEntries()) end)
    end

    dropdown:HookScript("OnEnter", function(sel)
        GameTooltip:SetOwner(sel, "ANCHOR_BOTTOM")
        GameTooltip:SetText(AzerothCompendium:Trans("LID_MAPLEVELS"), 1, 0.82, 0)
        if MapWidget.levelLabel then GameTooltip:AddLine(MapWidget.levelLabel, 1, 1, 1, true) end
        GameTooltip:Show()
    end)

    dropdown:HookScript("OnLeave", function() AzerothCompendium:HideGameTooltip() end)

    return dropdown
end

function MapWidget:CreateFrame()
    if self.frame ~= nil then return self.frame end
    local c = self.config
    local frame = AzerothCompendium:CreateCompendiumDialog("AzerothCompendiumDungeonMapWidget", AzerothCompendium:Trans("LID_DUNGEONMAPWIDGET"))
    frame.titleText = self:GetTitleRegion(frame)
    AzerothCompendium:ApplyWidgetLayer(frame, "map")
    frame:SetToplevel(false)
    local width, height = self:GetSavedSize()
    frame:SetSize(width, height)
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    frame:SetResizable(true)
    if frame.SetResizeBounds then
        frame:SetResizeBounds(c.minWidth, c.minHeight, 0, 0)
    elseif frame.SetMinResize then
        frame:SetMinResize(c.minWidth, c.minHeight)
    end

    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", function(sel) sel:StartMoving() end)
    frame:SetScript("OnDragStop", function(sel)
        sel:StopMovingOrSizing()
        self:SavePosition()
    end)

    frame:SetScale(AzerothCompendium:GetConfig("DUNGEONMAPWIDGETSCALE", 1) or 1)
    if frame.CloseButton then frame.CloseButton:SetScript("OnClick", function() self:Close() end) end
    frame.settingsButton = AzerothCompendium:CreateWidgetSettingsButton(frame, function() self:ToggleSettingsPopover() end)
    if frame.CloseButton then
        frame.settingsButton:SetPoint("RIGHT", frame.CloseButton, "LEFT", -2, 0)
        frame.settingsButton:SetFrameLevel(max(frame.settingsButton:GetFrameLevel(), frame.CloseButton:GetFrameLevel() + 2))
    else
        frame.settingsButton:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -30, -4)
    end

    local dropdown = self:CreateDungeonDropdown(frame)
    dropdown:SetHeight(c.dropdownH)
    if frame.titleText then
        frame.titleText:SetAlpha(0)
        dropdown:SetPoint("LEFT", frame.titleText, "LEFT", -2, 0)
    else
        dropdown:SetPoint("TOPLEFT", frame, "TOPLEFT", 60, -2)
    end

    dropdown:SetWidth(120)
    dropdown:SetFrameLevel(max(frame:GetFrameLevel() + 10, frame.NineSlice and frame.NineSlice:GetFrameLevel() + 2 or 0, frame.CloseButton and frame.CloseButton:GetFrameLevel() + 1 or 0))
    frame.dropdown = dropdown
    local levelDropdown = self:CreateLevelDropdown(frame)
    levelDropdown:SetPoint("RIGHT", frame.settingsButton, "LEFT", -4, 0)
    levelDropdown:SetWidth(90)
    levelDropdown:SetFrameLevel(dropdown:GetFrameLevel())
    levelDropdown:Hide()
    frame.levelDropdown = levelDropdown
    local viewport = CreateFrame("Frame", nil, frame)
    viewport:SetClipsChildren(true)
    viewport:EnableMouse(true)
    viewport:EnableMouseWheel(true)
    viewport:SetPoint("TOPLEFT", frame, "TOPLEFT", c.side, -c.top)
    viewport:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -c.side, c.bottom)
    viewport.bg = viewport:CreateTexture(nil, "BACKGROUND")
    viewport.bg:SetAllPoints(viewport)
    viewport.bg:SetColorTexture(0.05, 0.05, 0.06, 0.85)
    local art = viewport:CreateTexture(nil, "ARTWORK")
    art:SetPoint("CENTER", viewport, "CENTER", 0, 0)
    frame.levelPanel = AzerothCompendium:CreateInstanceLevelPanel(viewport, {
        ["getTitle"] = function() return AzerothCompendium:Trans("LID_MAPLEVELS") end,
        ["getLabel"] = function(levels, level) return self:GetLevelLabel(levels, level) end,
        ["onSelect"] = function(index) self:SelectLevel(index) end,
        ["onSwitchToNav"] = function() self:SetLevelsPinned(false) end,
        ["getSwitchToNavTooltip"] = function() return AzerothCompendium:Trans("LID_MAPLEVELSTOHEADER") end,
        ["getPos"] = function() return AzerothCompendium:GetConfig("DUNGEONMAPWIDGETLEVELPOS", nil) end,
        ["setPos"] = function(pos) AzerothCompendium:SetConfig("DUNGEONMAPWIDGETLEVELPOS", pos) end,
        ["getCollapsed"] = function() return AzerothCompendium:GetConfig("DUNGEONMAPWIDGETLEVELCOLLAPSED", false) end,
        ["setCollapsed"] = function(collapsed) AzerothCompendium:SetConfig("DUNGEONMAPWIDGETLEVELCOLLAPSED", collapsed) end,
        ["getFrameLevel"] = function() return viewport:GetFrameLevel() + 1000 end,
    })

    viewport:SetScript("OnMouseWheel", function(_, delta)
        local view = self.view
        local zoom = min(c.zoomMax, max(1, view.zoom * c.zoomFactor ^ delta))
        if zoom == view.zoom then return end
        local dx, dy
        if self:IsFollowing() then
            dx, dy = self:GetFollowOffset()
        else
            dx, dy = self:GetCursorOffset()
        end

        if dx ~= nil then
            local factor = zoom / view.zoom
            view.x = dx - (dx - view.x) * factor
            view.y = dy - (dy - view.y) * factor
        end

        view.zoom = zoom
        self:ApplyView()
    end)

    viewport:SetScript("OnMouseDown", function(_, button)
        if button == "RightButton" then
            self:ResetView()
            self:ApplyView()

            return
        end

        if button ~= "LeftButton" or self.view.zoom <= 1 then return end
        local dx, dy = self:GetCursorOffset()
        if dx == nil then return end
        self.view.drag = {dx, dy, self.view.x, self.view.y}
    end)

    viewport:SetScript("OnUpdate", AzerothCompendium.Profile("mapwidget Viewport OnUpdate", function(sel, elapsed)
        local drag = self.view.drag
        if drag ~= nil then
            if not IsMouseButtonDown("LeftButton") then
                self.view.drag = nil
            else
                local dx, dy = self:GetCursorOffset()
                if dx ~= nil then
                    if self:IsFollowing() and abs(dx - drag[1]) + abs(dy - drag[2]) > 3 then self:SetFollowing(nil) end
                    self.view.x = drag[3] + dx - drag[1]
                    self.view.y = drag[4] + dy - drag[2]
                    self:ApplyView()
                end
            end
        end

        sel.posElapsed = (sel.posElapsed or 0) + elapsed
        if sel.posElapsed < 0.05 then return end
        sel.posElapsed = 0
        self:UpdatePlayerArrow()
    end))

    frame:HookScript("OnShow", function() self:ApplyBackgroundAlpha() end)
    frame:HookScript("OnHide", function()
        if self.settingsPopover then self.settingsPopover:Hide() end
        if AzerothCompendium.HideInstancePosArrow ~= nil then AzerothCompendium:HideInstancePosArrow(self.posArrow, "AC_MapWidget") end
        if AzerothCompendium.HideInstanceGroupPins ~= nil then AzerothCompendium:HideInstanceGroupPins(self.groupLayer) end
    end)

    frame.viewport = viewport
    frame.art = art
    local grip = CreateFrame("Button", nil, frame)
    grip:SetSize(16, 16)
    grip:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -3, 3)
    grip:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
    grip:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
    grip:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")
    grip:SetScript("OnMouseDown", function(sel, button)
        if button == "RightButton" then
            if IsShiftKeyDown() then
                self:ApplyScale(1)
            else
                frame:SetSize(c.width, c.height)
            end

            self:SaveSize()
            self:LayoutArt()

            return
        end

        if button ~= "LeftButton" then return end
        if IsShiftKeyDown() then
            local startX = GetCursorPosition()
            local startScale = frame:GetScale()
            sel:SetScript("OnUpdate", function()
                local x = GetCursorPosition()
                self:ApplyScale(startScale * (1 + (x - startX) / 240))
            end)
        else
            frame:StartSizing("BOTTOMRIGHT")
        end
    end)

    grip:SetScript("OnMouseUp", function(sel)
        sel:SetScript("OnUpdate", nil)
        frame:StopMovingOrSizing()
        self:SaveSize()
        self:LayoutArt()
    end)

    frame.grip = grip
    grip:SetFrameLevel(max(frame:GetFrameLevel() + 10, frame.NineSlice and frame.NineSlice:GetFrameLevel() + 2 or 0))
    frame:SetScript("OnSizeChanged", function()
        self:FitDropdown()
        self:LayoutArt()
        if frame.levelPanel ~= nil and frame.levelPanel:IsShown() then frame.levelPanel:Layout() end
    end)

    self.frame = frame
    self:RestorePosition()
    self:ApplyBackgroundAlpha()

    return frame
end

function MapWidget:GetBackgroundAlpha()
    return AzerothCompendium:GetWidgetAlpha("DUNGEONMAPWIDGETALPHA", 1)
end

function MapWidget:SetBackgroundAlpha(value)
    AzerothCompendium:SetWidgetAlpha("DUNGEONMAPWIDGETALPHA", value, 1)
    self:ApplyBackgroundAlpha()
end

MapWidget.pinSize = {
    ["party"] = {
        ["key"] = "DUNGEONMAPWIDGETPARTYPINSIZE",
        ["base"] = 2,
        ["min"] = 0.5,
        ["max"] = 2,
    },
    ["boss"] = {
        ["key"] = "DUNGEONMAPWIDGETBOSSPINSIZE",
        ["base"] = 1.3,
        ["min"] = 0.5,
        ["max"] = 2,
    },
}

function MapWidget:GetPinSize(kind)
    local def = self.pinSize[kind]
    local value = tonumber(AzerothCompendium:GetConfig(def.key, 1)) or 1

    return min(def.max, max(def.min, value))
end

function MapWidget:SetPinSize(kind, value)
    local def = self.pinSize[kind]
    AzerothCompendium:SetConfig(def.key, floor(min(def.max, max(def.min, tonumber(value) or 1)) * 100 + 0.5) / 100)
end

function MapWidget:GetPartyPinScale()
    return self:GetPinSize("party") * self.pinSize.party.base
end

function MapWidget:SetPartyPinSize(value)
    self:SetPinSize("party", value)
    if AzerothCompendium.SetInstancePinScaleGetter == nil then return end
    local getter = function() return MapWidget:GetPartyPinScale() end
    if self.posArrow ~= nil then AzerothCompendium:SetInstancePinScaleGetter(self.posArrow, getter) end
    if self.groupLayer ~= nil then AzerothCompendium:SetInstancePinScaleGetter(self.groupLayer, getter) end
end

function MapWidget:GetBossPinScale()
    return self:GetPinSize("boss") * self.pinSize.boss.base
end

function MapWidget:SetBossPinSize(value)
    self:SetPinSize("boss", value)
    if self.frame ~= nil and self.frame:IsShown() then self:RefreshPins() end
end

function MapWidget:ApplyBackgroundAlpha()
    local frame = self.frame
    if frame == nil then return end
    AzerothCompendium:ApplyWindowBackgroundAlpha(frame, self:GetBackgroundAlpha(), {frame.viewport and frame.viewport.bg})
    if frame.titleText then frame.titleText:SetAlpha(0) end
end

function MapWidget:IsFollowing()
    return self.followMember ~= nil
end

function MapWidget:IsFollowingMember(member)
    local followed = self.followMember
    if followed == nil or member == nil then return false end
    if AzerothCompendium.IsSameInstanceMember ~= nil then return AzerothCompendium:IsSameInstanceMember(followed, member) end
    if followed.isPlayer or member.isPlayer then return followed.isPlayer == member.isPlayer end

    return followed.name == member.name
end

function MapWidget:SetFollowing(member)
    self.followMember = member and {
        isPlayer = member.isPlayer,
        name = member.name
    } or nil
    self.followWantZoom = member ~= nil

    self.groupListAt = nil
    if member == nil then
        self:UpdateGroupList()

        return
    end

    if self:FindMemberPoint(self.followMember) ~= nil then
        self.followWantZoom = false
        if self.view.zoom <= 1 then
            self.view.zoom = min(self.config.zoomMax, 2)
            self:ApplyView()
        else
            self:UpdatePlayerArrow()
        end
    else
        self:UpdateGroupList()
    end
end

function MapWidget:GetFollowOffset()
    local frame = self.frame
    local ax, ay = nil, nil
    if self.followMember then ax, ay = self:FindMemberPoint(self.followMember) end
    if frame == nil or frame.art == nil or ax == nil then return 0, 0 end
    local width, height = frame.art:GetWidth() or 0, frame.art:GetHeight() or 0

    return self.view.x - width / 2 + ax, self.view.y + height / 2 + ay
end

function MapWidget:CenterOnArtPoint(ax, ay)
    local frame = self.frame
    if frame == nil or frame.art == nil or ax == nil or ay == nil then return end
    local width, height = frame.art:GetWidth() or 0, frame.art:GetHeight() or 0
    if width <= 0 or height <= 0 then return end
    local maxX = max(0, (width - (frame.viewport:GetWidth() or 0)) / 2)
    local maxY = max(0, (height - (frame.viewport:GetHeight() or 0)) / 2)
    local x = min(maxX, max(-maxX, width / 2 - ax))
    local y = min(maxY, max(-maxY, -height / 2 - ay))
    if abs(x - self.view.x) < 0.5 and abs(y - self.view.y) < 0.5 then return end
    self.view.x = x
    self.view.y = y
    self.centering = true
    self:ApplyView()
    self.centering = nil
end

function MapWidget:FollowTarget()
    if self.centering or self.followMember == nil or self.view.drag ~= nil then return end
    local ax, ay = self:FindMemberPoint(self.followMember)
    if ax ~= nil then
        if self.followWantZoom then
            self.followWantZoom = false
            if self.view.zoom <= 1 then
                self.view.zoom = min(self.config.zoomMax, 2)
                self.centering = true
                self:ApplyView()
                self.centering = nil
                ax, ay = self:FindMemberPoint(self.followMember)
            end
        end
        if ax ~= nil then self:CenterOnArtPoint(ax, ay) end
    end
end

function MapWidget:FindMemberPoint(member)
    return AzerothCompendium:FindInstanceMemberPoint(self.posArrow, self.groupLayer, member)
end

function MapWidget:CenterOnMember(member)
    if member == nil then return end
    if self:IsFollowing() then self:SetFollowing(nil) end
    if self:FindMemberPoint(member) == nil then return end
    if self.view.zoom <= 1 then
        self.view.zoom = min(self.config.zoomMax, 2)
        self:ApplyView()
    end

    self:CenterOnArtPoint(self:FindMemberPoint(member))
end

function MapWidget:IsGroupListEnabled()
    return AzerothCompendium:GetConfig("DUNGEONMAPWIDGETGROUPLIST", true) == true
end

function MapWidget:SetGroupListEnabled(enabled)
    AzerothCompendium:SetConfig("DUNGEONMAPWIDGETGROUPLIST", enabled == true)
    self.groupListAt = nil
    self:UpdateGroupList()
end

function MapWidget:UpdateGroupList()
    local frame = self.frame
    if frame == nil or frame.viewport == nil or AzerothCompendium.CreateInstanceGroupList == nil then return end
    if not self:IsGroupListEnabled() then
        if frame.groupList ~= nil then frame.groupList:Hide() end

        return
    end
    if frame.groupList == nil then
        frame.groupList = AzerothCompendium:CreateInstanceGroupList(frame.viewport, frame.viewport:GetFrameLevel() + 800, {
            ["findPoint"] = function(member) return MapWidget:FindMemberPoint(member) end,
            ["isFollowing"] = function(member) return MapWidget:IsFollowingMember(member) end,
            ["setFollowing"] = function(member) MapWidget:SetFollowing(member) end,
            ["centerOn"] = function(member) MapWidget:CenterOnMember(member) end,
        })
    end

    frame.groupList:Update(self.groupListAt == nil)
    self.groupListAt = GetTime()
end

function MapWidget:ToggleSettingsPopover()
    if self.frame == nil or self.frame.settingsButton == nil then return end
    if self.settingsPopover == nil then
        self.settingsPopover = AzerothCompendium:CreateAlphaPopover(
            function() return MapWidget:GetBackgroundAlpha() end, function(value) MapWidget:SetBackgroundAlpha(value) end, function() return MapWidget.frame and MapWidget.frame.settingsButton end,
            {
                {
                    ["label"] = "LID_MAPWIDGETPARTYPINSIZE",
                    ["min"] = 50,
                    ["max"] = 200,
                    ["get"] = function() return MapWidget:GetPinSize("party") * 100 end,
                    ["set"] = function(value) MapWidget:SetPartyPinSize(value / 100) end,
                },
                {
                    ["label"] = "LID_MAPWIDGETBOSSPINSIZE",
                    ["min"] = 50,
                    ["max"] = 200,
                    ["get"] = function() return MapWidget:GetPinSize("boss") * 100 end,
                    ["set"] = function(value) MapWidget:SetBossPinSize(value / 100) end,
                },
                {
                    ["type"] = "checkbox",
                    ["label"] = "LID_ANIMATEPATROLBOSSES",
                    ["tooltip"] = "LID_ANIMATEPATROLBOSSESDESC",
                    ["get"] = function() return AzerothCompendium:GetSharedOption("INSTANCEPINS_PATROL") end,
                    ["set"] = function(value) AzerothCompendium:SetSharedOption("INSTANCEPINS_PATROL", value) end,
                },
                {
                    ["type"] = "checkbox",
                    ["label"] = "LID_SHOWINSTANCEROUTE",
                    ["tooltip"] = "LID_SHOWINSTANCEROUTEDESC",
                    ["get"] = function() return AzerothCompendium:GetSharedOption("INSTANCEPINS_ROUTE") end,
                    ["set"] = function(value) AzerothCompendium:SetSharedOption("INSTANCEPINS_ROUTE", value) end,
                },
                {
                    ["type"] = "checkbox",
                    ["label"] = "LID_MAPWIDGETGROUPLIST",
                    ["tooltip"] = "LID_MAPWIDGETGROUPLISTDESC",
                    ["get"] = function() return MapWidget:IsGroupListEnabled() end,
                    ["set"] = function(value) MapWidget:SetGroupListEnabled(value) end,
                },
            }
        )
    end

    self.settingsPopover.Toggle()
end

function MapWidget:SetDropdownLabel(text)
    local frame = self.frame
    if frame == nil or frame.dropdown == nil then return end
    self.dropdownLabel = text
    AzerothCompendium:SetDropdownText(frame.dropdown, text)
    self:FitDropdown()
    if C_Timer and C_Timer.After then C_Timer.After(0, function() MapWidget:FitDropdown() end) end
end

function MapWidget:SetLevelDropdownLabel(text)
    local frame = self.frame
    if frame == nil or frame.levelDropdown == nil then return end
    self.levelDropdownLabel = text
    AzerothCompendium:SetDropdownText(frame.levelDropdown, text)
end

function MapWidget:MeasureDropdownText(dropdown, fallback)
    local frame = self.frame
    if frame.dropdownMeasure == nil then
        frame.dropdownMeasure = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        frame.dropdownMeasure:Hide()
    end

    local source = dropdown.Text or (dropdown.GetFontString and dropdown:GetFontString())
    local fontObject = source and source.GetFontObject and source:GetFontObject()
    local fontFile, fontSize, fontFlags = nil, nil, nil
    if source then fontFile, fontSize, fontFlags = source:GetFont() end
    if fontObject then
        frame.dropdownMeasure:SetFontObject(fontObject)
    elseif type(fontFile) == "string" and type(fontSize) == "number" and fontSize > 0 then
        frame.dropdownMeasure:SetFont(fontFile, fontSize, fontFlags or "")
    end
    local shown = source and source.GetText and source:GetText()
    if IsSecret(shown) or type(shown) ~= "string" or shown == "" then shown = fallback or "" end
    frame.dropdownMeasure:SetText(shown)
    local textWidth = frame.dropdownMeasure.GetUnboundedStringWidth and frame.dropdownMeasure:GetUnboundedStringWidth() or frame.dropdownMeasure:GetStringWidth()
    local padding = dropdown.Text and 44 or 24

    return ceil(textWidth + padding)
end

function MapWidget:FitDropdown()
    local frame = self.frame
    local dropdown = frame and frame.dropdown
    if dropdown == nil then return end
    local levelDropdown = frame.levelDropdown
    local limitFrame = frame.settingsButton
    if levelDropdown ~= nil and levelDropdown:IsShown() then
        local cap = max(70, floor((frame:GetWidth() or 0) * 0.4))
        levelDropdown:SetWidth(max(70, min(self:MeasureDropdownText(levelDropdown, self.levelDropdownLabel), cap)))
        limitFrame = levelDropdown
    end

    local wanted = self:MeasureDropdownText(dropdown, self.dropdownLabel)
    local left, limit = dropdown:GetLeft(), limitFrame and limitFrame:GetLeft()
    local available = (left and limit) and (limit - left - 6) or (frame:GetWidth() - 110)
    dropdown:SetWidth(max(60, min(wanted, available)))
end

function MapWidget:Refresh()
    local frame = self.frame
    if frame == nil or not frame:IsShown() then return end
    local levels = self.levels
    if levels == nil or #levels == 0 then
        if frame.titleText then frame.titleText:SetText(AzerothCompendium:Trans("LID_DUNGEONMAPWIDGET")) end
        frame.levelDropdown:Hide()
        self.levelLabel = nil
        self:SetDropdownLabel(AzerothCompendium:Trans("LID_QW_SELECTDUNGEON"))
        frame.levelPanel:Hide()
        AzerothCompendium:HideInstanceMapArt(frame.art)
        if self.pinSet ~= nil then self.pinSet:Hide() end
        if AzerothCompendium.HideInstancePosArrow ~= nil then AzerothCompendium:HideInstancePosArrow(self.posArrow, "AC_MapWidget") end
        if AzerothCompendium.HideInstanceGroupPins ~= nil then AzerothCompendium:HideInstanceGroupPins(self.groupLayer) end
        if frame.groupList ~= nil then frame.groupList:Hide() end

        return
    end

    local index = self.levelIndex or 1
    if index < 1 or index > #levels then index = 1 end
    self.levelIndex = index
    local info = levels[index]
    local title = self.instanceName or (info.inst and AzerothCompendium:GetInstanceName(info.inst)) or AzerothCompendium:Trans("LID_DUNGEONMAPWIDGET")
    if frame.titleText then frame.titleText:SetText(AzerothCompendium:Trans("LID_DUNGEONMAPWIDGET")) end
    local multi = #levels > 1
    local pinned = multi and self:IsLevelsPinned()
    self.levelLabel = multi and self:GetLevelLabel(levels, info) or nil
    if multi and not pinned then
        self:SetLevelDropdownLabel(info.name or self.levelLabel)
        frame.levelDropdown:Show()
    else
        frame.levelDropdown:Hide()
    end

    self:SetDropdownLabel(title)
    if pinned then
        frame.levelPanel:Refresh(levels, index)
        frame.levelPanel:Show()
    else
        frame.levelPanel:Hide()
    end

    AzerothCompendium:ApplyInstanceMapArt(frame.viewport, frame.art, info)
    self:LayoutArt()
end

function MapWidget:UpdateVisibility()
    local hasLevels = self.levels ~= nil and #self.levels > 0
    local show = hasLevels and (self.forced or (self:IsEnabled() and self.instanceID ~= nil and self.closedFor ~= self.instanceID))
    if not show then
        if self.frame ~= nil then self.frame:Hide() end

        return
    end

    self:CreateFrame():Show()
    self:Refresh()
end

function MapWidget:CheckZone()
    local instanceID, name = self:GetCurrentInstance()
    if instanceID == nil then
        self.instanceID = nil
        self.wingID = nil
        self.closedFor = nil
        if AzerothCompendium.ResetInstanceAutoFloor ~= nil then AzerothCompendium:ResetInstanceAutoFloor(self.autoFloor) end
        if not self.forced then
            self.levels = nil
            self:ResetView()
        end

        self:UpdateVisibility()

        return
    end

    self.zoneName = name
    local wing = self:GetCurrentWing(instanceID)
    local changed = self.instanceID ~= instanceID
    local wingChanged = wing ~= nil and self.wingID ~= wing
    self.instanceID = instanceID
    if changed or wing ~= nil then self.wingID = wing end
    if changed then
        self.closedFor = nil
        self.forced = false
        if not self:SelectInstanceByID(instanceID, true, name) then
            self.levels = nil
            self:ResetView()
        end
    elseif wingChanged and not self.forced then
        self:SelectInstanceByID(instanceID, true, name)
    end

    self:UpdateVisibility()
end

function MapWidget:Close()
    if self.instanceID ~= nil then self.closedFor = self.instanceID end
    self.forced = false
    if self.frame ~= nil then self.frame:Hide() end
end

function MapWidget:Toggle()
    if self.frame ~= nil and self.frame:IsShown() then
        self:Close()

        return
    end

    if self:EnsureInstanceLoaded() then
        self.closedFor = nil
        self.forced = true
        self:UpdateVisibility()
    end
end

MapWidget.eventFrame = CreateFrame("Frame")
for _, event in ipairs({"PLAYER_ENTERING_WORLD", "ZONE_CHANGED_NEW_AREA", "QUEST_LOG_UPDATE", "QUEST_TURNED_IN", "BAG_UPDATE_DELAYED"}) do
    pcall(MapWidget.eventFrame.RegisterEvent, MapWidget.eventFrame, event)
end

MapWidget.eventFrame:SetScript("OnEvent", AzerothCompendium.ProfileEvent("mapwidget OnEvent", function(_, event)
    if event == "QUEST_LOG_UPDATE" or event == "QUEST_TURNED_IN" or event == "BAG_UPDATE_DELAYED" then
        MapWidget:RefreshPins()
    else
        MapWidget:CheckZone()
        if C_Timer and C_Timer.After then C_Timer.After(2, function() MapWidget:CheckZone() end) end
    end
end))
