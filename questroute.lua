local _, AzerothCompendium = ...
local QuestRoute = {
	["active"] = nil,
	["skipped"] = {},
	["lastInstanceID"] = nil,
	["pendingTurnInInst"] = nil,
	["autoEventsInstalled"] = false,
}

AzerothCompendium.QuestRoute = QuestRoute

local ESCORT_QUESTS = {
	[155] = true,
	[648] = true,
	[660] = true,
	[836] = true,
	[863] = true,
	[898] = true,
	[945] = true,
	[976] = true,
	[994] = true,
	[995] = true,
	[1222] = true,
	[1270] = true,
	[1393] = true,
	[1440] = true,
	[1560] = true,
	[2742] = true,
	[2767] = true,
	[3525] = true,
	[4261] = true,
	[4322] = true,
	[4491] = true,
	[4770] = true,
	[4901] = true,
	[4966] = true,
	[5321] = true,
	[5821] = true,
	[5943] = true,
	[5944] = true,
	[6132] = true,
	[6523] = true,
	[9528] = true,
	[9729] = true,
	[9752] = true,
	[9868] = true,
	[10051] = true,
	[10191] = true,
	[10211] = true,
	[10218] = true,
	[10277] = true,
	[10310] = true,
	[10425] = true,
	[10898] = true,
	[10922] = true,
	[11670] = true,
}

local STEP_ICONS = {
	["accept"] = "Interface\\GossipFrame\\AvailableQuestIcon",
	["objective"] = "Interface\\Icons\\Ability_Tracking",
	["turnin"] = "Interface\\GossipFrame\\ActiveQuestIcon",
	["entrance"] = "Interface\\Icons\\INV_Misc_Map_01",
}

local LEG_ICONS = {
	["flight"] = "Interface\\Icons\\Ability_Mount_Gryphon_01",
	["ship"] = "Interface\\Icons\\INV_Misc_Map_01",
	["zeppelin"] = "Interface\\Icons\\INV_Misc_EngGizmos_20",
	["tram"] = "Interface\\Icons\\INV_Misc_Gear_01",
	["portal"] = "Interface\\Icons\\Spell_Arcane_PortalStormWind",
	["crossing"] = "Interface\\Icons\\INV_Boots_05",
	["walk"] = "Interface\\Icons\\Ability_Tracking",
}

local function IsSecret(value)
	return issecretvalue ~= nil and issecretvalue(value)
end

local function InCombat()
	return InCombatLockdown ~= nil and InCombatLockdown() == true
end

local function IsShiftPaused()
	return IsShiftKeyDown ~= nil and IsShiftKeyDown() == true
end

local function IsSolo()
	if IsInGroup ~= nil then
		local ok, inGroup = pcall(IsInGroup)
		if ok and not IsSecret(inGroup) and inGroup == true then return false end
	end

	if IsInRaid ~= nil then
		local ok, inRaid = pcall(IsInRaid)
		if ok and not IsSecret(inRaid) and inRaid == true then return false end
	end

	if GetNumGroupMembers ~= nil then
		local ok, count = pcall(GetNumGroupMembers)
		if ok and type(count) == "number" and not IsSecret(count) and count > 1 then return false end
	end

	return true
end

function QuestRoute:IsEscortQuest(questID)
	if questID == nil then return false end
	if ESCORT_QUESTS[questID] == true then return true end
	if C_QuestLog ~= nil and C_QuestLog.GetQuestTagInfo ~= nil then
		local ok, info = pcall(C_QuestLog.GetQuestTagInfo, questID)
		if ok and type(info) == "table" then
			if info.tagID == 84 then return true end
			if type(info.tagName) == "string" and not IsSecret(info.tagName) then
				local lower = strlower(info.tagName)
				if strfind(lower, "escort", 1, true) ~= nil or strfind(lower, "eskort", 1, true) ~= nil then return true end
			end
		end
	end

	return false
end

function QuestRoute:CanAutoAcceptQuest(questID)
	if AzerothCompendium:GetConfig("QUESTROUTEAUTOACCEPT", false) ~= true then return false end
	if IsShiftPaused() or InCombat() then return false end
	if not self:IsQuestInActiveRoute(questID) then return false end
	if self:IsEscortQuest(questID) and not IsSolo() then return false end

	return true
end

function QuestRoute:CanAutoTurnInQuest(questID)
	if AzerothCompendium:GetConfig("QUESTROUTEAUTOTURNIN", false) ~= true then return false end
	if IsShiftPaused() or InCombat() then return false end
	if not self:IsQuestInActiveRoute(questID) then return false end

	return true
end

function QuestRoute:IsQuestInActiveRoute(questID)
	if questID == nil or self.active == nil or self.active.questSet == nil then return false end
	if self.active.questSet[questID] == true then return true end
	if AzerothCompendium.GetQuestCanonicalID ~= nil then
		local canon = AzerothCompendium:GetQuestCanonicalID(questID)
		if canon ~= nil and self.active.questSet[canon] == true then return true end
	end

	return false
end

function QuestRoute:ResolveNativeObjectivePoint(activeID)
	if activeID == nil then return nil end
	if C_QuestLog ~= nil and C_QuestLog.GetNextWaypoint ~= nil then
		local ok, mapID, x, y = pcall(C_QuestLog.GetNextWaypoint, activeID)
		if ok and type(mapID) == "number" and type(x) == "number" and type(y) == "number" and not IsSecret(mapID) and not IsSecret(x) and not IsSecret(y) and mapID > 0 then
			return mapID, x, y
		end
	end

	local uiMapID = nil
	if GetQuestUiMapID ~= nil then
		local ok, id = pcall(GetQuestUiMapID, activeID)
		if ok and type(id) == "number" and not IsSecret(id) and id > 0 then uiMapID = id end
	end

	if uiMapID ~= nil and C_QuestLog ~= nil and C_QuestLog.GetQuestsOnMap ~= nil then
		local ok, pois = pcall(C_QuestLog.GetQuestsOnMap, uiMapID)
		if ok and type(pois) == "table" then
			for _, poi in ipairs(pois) do
				if type(poi) == "table" and poi.questID == activeID and type(poi.x) == "number" and type(poi.y) == "number" and not IsSecret(poi.x) and not IsSecret(poi.y) then
					return uiMapID, poi.x, poi.y
				end
			end
		end
	end

	return nil
end

local function GetMapName(mapID)
	if mapID == nil or C_Map == nil or C_Map.GetMapInfo == nil then return nil end
	local ok, info = pcall(C_Map.GetMapInfo, mapID)
	if ok and type(info) == "table" and type(info.name) == "string" and not IsSecret(info.name) then return info.name end

	return nil
end

local function GroupGraphNodes(graph)
	local byID = {}
	local order = {}
	for _, node in ipairs(graph) do
		if not node.step then
			local group = byID[node.id]
			if group == nil then
				group = {
					["id"] = node.id,
					["quest"] = node.quest,
					["name"] = node.name,
					["nameIndex"] = node.nameIndex,
					["level"] = node.level,
					["first"] = node,
					["last"] = node,
					["objective"] = nil,
					["section"] = node.section,
				}

				byID[node.id] = group
				tinsert(order, group)
			else
				if node.section < group.first.section then group.first = node end
				if node.section > group.last.section then group.last = node end
				if node.section < group.section then group.section = node.section end
			end

			if node.phases ~= nil and node.phases.objective then group.objective = node end
		end
	end

	return order
end

local function BuildStepFromGroup(inst, group, status, mode)
	local widget = AzerothCompendium.QuestWidget
	if widget == nil then return nil end
	local id = group.id
	local activeID = (status == "active" or status == "ready") and widget:GetActiveQuestID(id) or id
	local target = widget:ResolveTarget(inst, group, status)
	if target == nil then return nil end

	local isPost = (group.last ~= nil and group.last.section >= 4 and group.last.section % 2 == 0) or (AzerothCompendium.QUESTAFTERINSTANCE ~= nil and AzerothCompendium.QUESTAFTERINSTANCE[id] == true)
	local isDungeonQuest = (group.objective ~= nil and group.objective.section >= 3 and group.objective.section % 2 == 1) or (group.section ~= nil and group.section >= 3 and group.section % 2 == 1) or (AzerothCompendium.QUESTINSIDE ~= nil and AzerothCompendium.QUESTINSIDE[id] == true)
	if mode == "turnin" then
		if status == "ready" and target.inside then return nil end
		if status ~= "ready" and not isPost then return nil end
	else
		if status == "active" and target.inside and not target.outsideAlso then return nil end
		if status == "open" and target.inside then return nil end
		if status == "ready" and (target.inside or isDungeonQuest) then return nil end
		if status == "open" and isPost and group.first.section >= 4 and group.first.section % 2 == 0 then return nil end
	end

	local mapID, x, y = target.mapID, target.x, target.y
	local stepKind = "accept"
	if status == "ready" then
		stepKind = "turnin"
	elseif status == "active" then
		stepKind = "objective"
		local nMap, nX, nY = QuestRoute:ResolveNativeObjectivePoint(activeID)
		if nMap ~= nil and nX ~= nil and nY ~= nil then
			mapID, x, y = nMap, nX, nY
		end
	end

	if mapID == nil or x == nil or y == nil then return nil end
	local label = group.nameIndex and format("%s (%d)", group.name or "", group.nameIndex) or (group.name or tostring(id))

	return {
		["kind"] = stepKind,
		["questID"] = id,
		["activeID"] = activeID,
		["name"] = label,
		["npc"] = target.npc,
		["zone"] = GetMapName(mapID) or target.zone or "",
		["mapID"] = mapID,
		["x"] = x,
		["y"] = y,
		["status"] = status,
		["isEscort"] = QuestRoute:IsEscortQuest(id),
	}
end

local function EstimateTravelTime(fromPoint, step)
	if fromPoint == nil or step == nil then return 99999 end
	if AzerothCompendium.NavComputeRoute ~= nil then
		local route = AzerothCompendium:NavComputeRoute(fromPoint, {
			["mapID"] = step.mapID,
			["x"] = step.x,
			["y"] = step.y,
		})

		if route ~= nil and type(route.totalEta) == "number" then
			local bonus = step.kind == "turnin" and -25 or 0

			return math.max(0, route.totalEta + bonus)
		end
	end

	if fromPoint.mapID ~= nil and fromPoint.mapID == step.mapID then
		local dx = (step.x or 0) - (fromPoint.x or 0)
		local dy = (step.y or 0) - (fromPoint.y or 0)

		return math.sqrt(dx * dx + dy * dy) * 100
	end

	return 5000
end

local function OrderStepsByTravel(rawSteps, startPoint)
	if #rawSteps <= 1 then return rawSteps end
	local remaining = {}
	for i, s in ipairs(rawSteps) do
		remaining[i] = s
	end

	local ordered = {}
	local curPoint = startPoint
	while #remaining > 0 do
		local bestIdx = 1
		local bestScore = math.huge
		for i, step in ipairs(remaining) do
			local score = EstimateTravelTime(curPoint, step)
			if score < bestScore then
				bestScore = score
				bestIdx = i
			end
		end

		local chosen = tremove(remaining, bestIdx)
		tinsert(ordered, chosen)
		curPoint = {
			["mapID"] = chosen.mapID,
			["x"] = chosen.x,
			["y"] = chosen.y,
		}
	end

	return ordered
end

function QuestRoute:GetPlayerPoint()
	local mapID = C_Map ~= nil and C_Map.GetBestMapForUnit ~= nil and C_Map.GetBestMapForUnit("player") or nil
	if mapID ~= nil and not IsSecret(mapID) and C_Map.GetPlayerMapPosition ~= nil then
		local pos = C_Map.GetPlayerMapPosition(mapID, "player")
		if pos ~= nil then
			local px, py = pos:GetXY()
			if type(px) == "number" and type(py) == "number" and not IsSecret(px) and not IsSecret(py) then
				return {
					["mapID"] = mapID,
					["x"] = px,
					["y"] = py,
				}
			end
		end
	end

	return nil
end

function QuestRoute:DetectDefaultMode(inst)
	if inst == nil then return "prep" end
	local turnInSteps = self:CollectSteps(inst, "turnin")
	local prepSteps = self:CollectSteps(inst, "prep", true)
	if #turnInSteps > 0 and #prepSteps == 0 then return "turnin" end

	return "prep"
end

function QuestRoute:CollectSteps(inst, mode, skipEntrance)
	local steps = {}
	if inst == nil then return steps end
	local widget = AzerothCompendium.QuestWidget
	if widget == nil then return steps end
	local graph = AzerothCompendium:GetInstanceQuestGraph(inst, nil, nil, true, nil, nil, AzerothCompendium:IsHideIgnoredQuests())
	local groups = GroupGraphNodes(graph)
	local playerLevel = UnitLevel ~= nil and UnitLevel("player") or 0
	for _, group in ipairs(groups) do
		local id = group.id
		if not AzerothCompendium:IsQuestCompleted(id) and not self.skipped[id] then
			local status = nil
			if AzerothCompendium:IsQuestReadyForTurnIn(id) then
				status = "ready"
			elseif AzerothCompendium:IsQuestActive(id) then
				status = "active"
			elseif not widget:IsNodeLocked(group.first) and not AzerothCompendium:IsQuestOptional(id) then
				local reqLvl = AzerothCompendium:GetQuestRequiredLevel(group.quest or id)
				if not (type(reqLvl) == "number" and playerLevel > 0 and playerLevel < reqLvl) then status = "open" end
			end

			if status ~= nil then
				local step = BuildStepFromGroup(inst, group, status, mode)
				if step ~= nil then tinsert(steps, step) end
			end
		end
	end

	local startPoint = self:GetPlayerPoint()
	steps = OrderStepsByTravel(steps, startPoint)

	if mode == "prep" and not skipEntrance and AzerothCompendium:GetConfig("QUESTROUTEENTRANCE", true) == true then
		local entrance = AzerothCompendium:GetInstanceEntrance(inst)
		if entrance ~= nil and entrance[1] ~= nil and entrance[2] ~= nil and entrance[3] ~= nil then
			tinsert(steps, {
				["kind"] = "entrance",
				["questID"] = nil,
				["name"] = AzerothCompendium:GetInstanceName(inst) or inst.name or "",
				["npc"] = AzerothCompendium:Trans("LID_QR_DUNGEONENTRANCE"),
				["zone"] = GetMapName(entrance[1]) or "",
				["mapID"] = entrance[1],
				["x"] = entrance[2],
				["y"] = entrance[3],
				["status"] = "entrance",
				["isEscort"] = false,
			})
		end
	end

	return steps
end

function QuestRoute:SyncNavOptions()
	if AzerothCompendium.NavSetOption == nil then return end
	AzerothCompendium:NavSetOption("highlightTaxi", AzerothCompendium:GetConfig("QUESTROUTEHIGHLIGHTTAXI", true) == true)
	AzerothCompendium:NavSetOption("autoFly", AzerothCompendium:GetConfig("QUESTROUTEAUTOFLY", false) == true)
end

function QuestRoute:SyncCurrentStepToNav()
	local act = self.active
	if act == nil then return end
	local step = act.steps[act.stepIndex]
	if step == nil then
		if AzerothCompendium.NavStop ~= nil then AzerothCompendium:NavStop(true) end

		return
	end

	if step.kind == "objective" and step.activeID ~= nil and C_SuperTrack ~= nil and C_SuperTrack.SetSuperTrackedQuestID ~= nil then
		pcall(C_SuperTrack.SetSuperTrackedQuestID, step.activeID)
	end

	self:SyncNavOptions()
	if AzerothCompendium.NavStart ~= nil then
		AzerothCompendium:NavStart({
			["mapID"] = step.mapID,
			["x"] = step.x,
			["y"] = step.y,
			["label"] = step.npc or step.name,
		}, {
			["owner"] = "AzerothCompendium",
			["title"] = step.name,
		})
	end
end

function QuestRoute:RebuildActive()
	local act = self.active
	if act == nil or act.inst == nil then return end
	local steps = self:CollectSteps(act.inst, act.mode)
	local questSet = {}
	for _, s in ipairs(steps) do
		if s.questID ~= nil then questSet[s.questID] = true end
		if s.activeID ~= nil then questSet[s.activeID] = true end
	end

	act.steps = steps
	act.questSet = questSet
	if act.stepIndex == nil or act.stepIndex < 1 then act.stepIndex = 1 end
	if act.stepIndex > #steps then act.stepIndex = math.max(1, #steps) end
	act.completed = #steps == 0 or (#steps == 1 and steps[1].kind == "entrance" and act.entranceReached == true)
	self:SyncCurrentStepToNav()
	if AzerothCompendium.QuestWidget ~= nil then AzerothCompendium.QuestWidget:Refresh() end
end

function QuestRoute:IsEnabled()
	return AzerothCompendium:GetConfig("QUESTROUTEENABLED", false) == true
end

function QuestRoute:Start(inst, mode)
	if inst == nil or not self:IsEnabled() then return false end
	self:EnsureInitialized()
	local resolvedMode = mode
	if resolvedMode == nil or resolvedMode == "auto" then resolvedMode = self:DetectDefaultMode(inst) end
	self.skipped = {}
	self.pendingTurnInInst = nil
	self.active = {
		["inst"] = inst,
		["mode"] = resolvedMode,
		["steps"] = {},
		["questSet"] = {},
		["stepIndex"] = 1,
		["completed"] = false,
		["entranceReached"] = false,
	}

	self:RebuildActive()
	if AzerothCompendium.QuestWidget ~= nil then
		AzerothCompendium.QuestWidget:SetSelectedInstanceID(inst.id)
		AzerothCompendium.QuestWidget:SetRouteMode(true)
		if not AzerothCompendium.QuestWidget:IsEnabled() then AzerothCompendium.QuestWidget:SetEnabled(true) end
		AzerothCompendium.QuestWidget:Refresh()
	end

	return true
end

function QuestRoute:Stop()
	if self.active == nil then return end
	self.active = nil
	local navState = AzerothCompendium.NavGetState ~= nil and AzerothCompendium:NavGetState() or nil
	if navState ~= nil and navState.owner == "AzerothCompendium" and AzerothCompendium.NavStop ~= nil then
		AzerothCompendium:NavStop()
	end

	if AzerothCompendium.QuestWidget ~= nil then AzerothCompendium.QuestWidget:Refresh() end
end

function QuestRoute:SetMode(mode)
	if self.active == nil then return end
	if mode ~= "prep" and mode ~= "turnin" then return end
	if self.active.mode == mode then return end
	self.active.mode = mode
	self.active.stepIndex = 1
	self.active.entranceReached = false
	self:RebuildActive()
end

function QuestRoute:PrevStep()
	local act = self.active
	if act == nil or #act.steps == 0 then return end
	act.stepIndex = math.max(1, (act.stepIndex or 1) - 1)
	self:SyncCurrentStepToNav()
	if AzerothCompendium.QuestWidget ~= nil then AzerothCompendium.QuestWidget:Refresh() end
end

function QuestRoute:NextStep()
	local act = self.active
	if act == nil or #act.steps == 0 then return end
	act.stepIndex = math.min(#act.steps, (act.stepIndex or 1) + 1)
	self:SyncCurrentStepToNav()
	if AzerothCompendium.QuestWidget ~= nil then AzerothCompendium.QuestWidget:Refresh() end
end

function QuestRoute:SkipCurrentStep()
	local act = self.active
	if act == nil then return end
	local step = act.steps[act.stepIndex]
	if step == nil then return end
	if step.questID ~= nil then
		self.skipped[step.questID] = true
		self:RebuildActive()

		return
	end

	if step.kind == "entrance" then
		act.entranceReached = true
		act.completed = true
		if AzerothCompendium.NavStop ~= nil then AzerothCompendium:NavStop(true) end
		if AzerothCompendium.QuestWidget ~= nil then AzerothCompendium.QuestWidget:Refresh() end
	end
end

function QuestRoute:FormatStepAction(step)
	if step == nil then return "" end
	local key = "LID_QR_STEP_ACCEPT"
	if step.kind == "objective" then
		key = "LID_QR_STEP_OBJECTIVE"
	elseif step.kind == "turnin" then
		key = "LID_QR_STEP_TURNIN"
	elseif step.kind == "entrance" then
		key = "LID_QR_STEP_ENTRANCE"
	end

	return AzerothCompendium:Trans(key) .. ": " .. (step.name or "")
end

function QuestRoute:FormatLegAction(leg)
	if leg == nil then return "" end
	local key = "LID_QR_LEG_WALK"
	if leg.kind == "flight" then
		key = "LID_QR_LEG_FLIGHT"
	elseif leg.kind == "ship" then
		key = "LID_QR_LEG_SHIP"
	elseif leg.kind == "zeppelin" then
		key = "LID_QR_LEG_ZEPPELIN"
	elseif leg.kind == "tram" then
		key = "LID_QR_LEG_TRAM"
	elseif leg.kind == "portal" then
		key = "LID_QR_LEG_PORTAL"
	elseif leg.kind == "crossing" then
		key = "LID_QR_LEG_CROSSING"
	end

	return AzerothCompendium:Trans(key) .. ": " .. (leg.label or "")
end

local function SetColorTex(tex, r, g, b, a)
	if tex == nil then return end
	if tex.SetColorTexture ~= nil then
		tex:SetColorTexture(r, g, b, a or 1)
	else
		tex:SetTexture("Interface\\Buttons\\WHITE8X8")
		tex:SetVertexColor(r, g, b, a or 1)
	end
end

local function MakeSmallBtn(parent, width, text, onClick)
	local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
	b:SetSize(width, 18)
	b:SetText(text)
	b:SetScript("OnClick", onClick)

	return b
end

function QuestRoute:EnsurePane(parent)
	if self.pane ~= nil then return self.pane end
	local p = CreateFrame("Frame", nil, parent)
	p:Hide()

	p.topBar = CreateFrame("Frame", nil, p)
	p.topBar:SetPoint("TOPLEFT", p, "TOPLEFT", 0, 0)
	p.topBar:SetPoint("TOPRIGHT", p, "TOPRIGHT", 0, 0)
	p.topBar:SetHeight(20)

	p.prepBtn = MakeSmallBtn(p.topBar, 76, AzerothCompendium:Trans("LID_QR_MODEPREP"), function()
		if QuestRoute.active ~= nil then
			QuestRoute:SetMode("prep")
		elseif AzerothCompendium.QuestWidget ~= nil and AzerothCompendium.QuestWidget.selectedInstance ~= nil then
			QuestRoute:Start(AzerothCompendium.QuestWidget.selectedInstance, "prep")
		end
	end)

	p.prepBtn:SetPoint("LEFT", p.topBar, "LEFT", 0, 0)

	p.turnInBtn = MakeSmallBtn(p.topBar, 76, AzerothCompendium:Trans("LID_QR_MODETURNIN"), function()
		if QuestRoute.active ~= nil then
			QuestRoute:SetMode("turnin")
		elseif AzerothCompendium.QuestWidget ~= nil and AzerothCompendium.QuestWidget.selectedInstance ~= nil then
			QuestRoute:Start(AzerothCompendium.QuestWidget.selectedInstance, "turnin")
		end
	end)

	p.turnInBtn:SetPoint("LEFT", p.prepBtn, "RIGHT", 3, 0)

	p.stopBtn = MakeSmallBtn(p.topBar, 22, "X", function()
		QuestRoute:Stop()
	end)

	p.stopBtn:SetPoint("RIGHT", p.topBar, "RIGHT", 0, 0)

	p.skipBtn = MakeSmallBtn(p.topBar, 40, AzerothCompendium:Trans("LID_QR_SKIP"), function()
		QuestRoute:SkipCurrentStep()
	end)

	p.skipBtn:SetPoint("RIGHT", p.stopBtn, "LEFT", -3, 0)

	p.nextBtn = MakeSmallBtn(p.topBar, 20, ">", function()
		QuestRoute:NextStep()
	end)

	p.nextBtn:SetPoint("RIGHT", p.skipBtn, "LEFT", -2, 0)

	p.prevBtn = MakeSmallBtn(p.topBar, 20, "<", function()
		QuestRoute:PrevStep()
	end)

	p.prevBtn:SetPoint("RIGHT", p.nextBtn, "LEFT", -2, 0)

	p.questCard = CreateFrame("Frame", nil, p)
	p.questCard:SetPoint("TOPLEFT", p.topBar, "BOTTOMLEFT", 0, -6)
	p.questCard:SetPoint("TOPRIGHT", p.topBar, "BOTTOMRIGHT", 0, -6)
	p.questCard:SetHeight(48)
	p.questCardBg = p.questCard:CreateTexture(nil, "BACKGROUND")
	p.questCardBg:SetAllPoints(p.questCard)
	SetColorTex(p.questCardBg, 0.14, 0.15, 0.20, 0.92)

	p.questIcon = p.questCard:CreateTexture(nil, "ARTWORK")
	p.questIcon:SetSize(22, 22)
	p.questIcon:SetPoint("TOPLEFT", p.questCard, "TOPLEFT", 6, -6)
	p.questTitle = p.questCard:CreateFontString(nil, "OVERLAY", "GameFontNormal")
	p.questTitle:SetPoint("TOPLEFT", p.questIcon, "TOPRIGHT", 6, 1)
	p.questTitle:SetPoint("TOPRIGHT", p.questCard, "TOPRIGHT", -6, -5)
	p.questTitle:SetJustifyH("LEFT")
	p.questTitle:SetWordWrap(false)

	p.questMeta = p.questCard:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	p.questMeta:SetPoint("TOPLEFT", p.questTitle, "BOTTOMLEFT", 0, -2)
	p.questMeta:SetPoint("TOPRIGHT", p.questCard, "TOPRIGHT", -6, -22)
	p.questMeta:SetJustifyH("LEFT")
	p.questMeta:SetWordWrap(false)

	p.escortWarn = p.questCard:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	p.escortWarn:SetPoint("BOTTOMLEFT", p.questCard, "BOTTOMLEFT", 6, 4)
	p.escortWarn:SetPoint("BOTTOMRIGHT", p.questCard, "BOTTOMRIGHT", -6, 4)
	p.escortWarn:SetJustifyH("LEFT")
	p.escortWarn:SetTextColor(1, 0.72, 0.25)
	p.escortWarn:Hide()

	p.navCard = CreateFrame("Frame", nil, p)
	p.navCard:SetPoint("TOPLEFT", p.questCard, "BOTTOMLEFT", 0, -5)
	p.navCard:SetPoint("TOPRIGHT", p.questCard, "BOTTOMRIGHT", 0, -5)
	p.navCard:SetHeight(34)
	p.navCardBg = p.navCard:CreateTexture(nil, "BACKGROUND")
	p.navCardBg:SetAllPoints(p.navCard)
	SetColorTex(p.navCardBg, 0.10, 0.13, 0.18, 0.92)
	p.navIcon = p.navCard:CreateTexture(nil, "ARTWORK")
	p.navIcon:SetSize(18, 18)
	p.navIcon:SetPoint("LEFT", p.navCard, "LEFT", 6, 0)
	p.navIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
	p.navText = p.navCard:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	p.navText:SetPoint("LEFT", p.navIcon, "RIGHT", 6, 0)
	p.navText:SetPoint("RIGHT", p.navCard, "RIGHT", -6, 0)
	p.navText:SetJustifyH("LEFT")
	p.navText:SetWordWrap(true)

	p.hintBar = CreateFrame("Frame", nil, p)
	p.hintBar:SetPoint("TOPLEFT", p.navCard, "BOTTOMLEFT", 0, -5)
	p.hintBar:SetPoint("TOPRIGHT", p.navCard, "BOTTOMRIGHT", 0, -5)
	p.hintBar:SetHeight(24)
	p.hintBg = p.hintBar:CreateTexture(nil, "BACKGROUND")
	p.hintBg:SetAllPoints(p.hintBar)
	SetColorTex(p.hintBg, 0.32, 0.22, 0.05, 0.85)
	p.hintText = p.hintBar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	p.hintText:SetPoint("LEFT", p.hintBar, "LEFT", 6, 0)
	p.hintText:SetPoint("RIGHT", p.hintBar, "RIGHT", -6, 0)
	p.hintText:SetJustifyH("LEFT")
	p.hintText:SetTextColor(1, 0.84, 0.35)
	p.hintText:SetWordWrap(true)
	p.hintBar:Hide()

	p.upcoming = {}
	for i = 1, 4 do
		local fs = p:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
		fs:SetJustifyH("LEFT")
		fs:SetWordWrap(false)
		fs:Hide()
		p.upcoming[i] = fs
	end

	p.doneCard = CreateFrame("Frame", nil, p)
	p.doneCard:SetPoint("TOPLEFT", p.topBar, "BOTTOMLEFT", 0, -8)
	p.doneCard:SetPoint("TOPRIGHT", p.topBar, "BOTTOMRIGHT", 0, -8)
	p.doneCard:SetHeight(64)
	p.doneBg = p.doneCard:CreateTexture(nil, "BACKGROUND")
	p.doneBg:SetAllPoints(p.doneCard)
	SetColorTex(p.doneBg, 0.08, 0.24, 0.12, 0.90)
	p.doneText = p.doneCard:CreateFontString(nil, "OVERLAY", "GameFontNormal")
	p.doneText:SetPoint("CENTER", p.doneCard, "CENTER", 0, 0)
	p.doneText:SetTextColor(0.35, 1, 0.45)
	p.doneText:SetJustifyH("CENTER")
	p.doneCard:Hide()

	p.startBtn = MakeSmallBtn(p, 160, AzerothCompendium:Trans("LID_QR_START"), function()
		local inst = AzerothCompendium.QuestWidget ~= nil and AzerothCompendium.QuestWidget.selectedInstance or nil
		if inst ~= nil then QuestRoute:Start(inst, "auto") end
	end)

	p.startBtn:SetPoint("CENTER", p, "CENTER", 0, 0)
	p.startBtn:Hide()

	self.pane = p

	return p
end

local function HideRouteDetails(p)
	p.questCard:Hide()
	p.navCard:Hide()
	p.hintBar:Hide()
	p.doneCard:Hide()
	for _, fs in ipairs(p.upcoming) do
		fs:Hide()
	end
end

function QuestRoute:RenderPane(p, inst)
	if p == nil then return end
	p.prepBtn:SetText(AzerothCompendium:Trans("LID_QR_MODEPREP"))
	p.turnInBtn:SetText(AzerothCompendium:Trans("LID_QR_MODETURNIN"))
	p.skipBtn:SetText(AzerothCompendium:Trans("LID_QR_SKIP"))
	p.startBtn:SetText(AzerothCompendium:Trans("LID_QR_START"))

	if self.active == nil or (inst ~= nil and self.active.inst ~= nil and self.active.inst.id ~= inst.id) then
		HideRouteDetails(p)
		p.prevBtn:Hide()
		p.nextBtn:Hide()
		p.skipBtn:Hide()
		p.stopBtn:Hide()
		p.startBtn:SetShown(inst ~= nil)

		return
	end

	p.startBtn:Hide()
	p.prevBtn:Show()
	p.nextBtn:Show()
	p.skipBtn:Show()
	p.stopBtn:Show()

	local act = self.active
	if act.mode == "prep" then
		p.prepBtn:LockHighlight()
		p.turnInBtn:UnlockHighlight()
	else
		p.turnInBtn:LockHighlight()
		p.prepBtn:UnlockHighlight()
	end

	if act.completed or #act.steps == 0 then
		HideRouteDetails(p)
		local doneKey = act.mode == "turnin" and "LID_QR_DONETURNIN" or "LID_QR_DONEREADY"
		p.doneText:SetText(format(AzerothCompendium:Trans(doneKey), AzerothCompendium:GetInstanceName(act.inst) or ""))
		p.doneCard:Show()

		return
	end

	p.doneCard:Hide()
	local idx = act.stepIndex or 1
	local step = act.steps[idx]
	p.questIcon:SetTexture(STEP_ICONS[step.kind] or STEP_ICONS.accept)
	p.questTitle:SetText(format("[%d/%d] %s", idx, #act.steps, self:FormatStepAction(step)))
	local metaParts = {}
	if step.npc ~= nil and step.npc ~= "" then tinsert(metaParts, step.npc) end
	if step.zone ~= nil and step.zone ~= "" then tinsert(metaParts, step.zone) end
	p.questMeta:SetText(table.concat(metaParts, "  •  "))

	local showEscortWarn = step.isEscort == true and step.kind == "accept" and not IsSolo()
	if showEscortWarn then
		p.escortWarn:SetText(AzerothCompendium:Trans("LID_QR_ESCORTGROUPWARN"))
		p.escortWarn:Show()
		p.questCard:SetHeight(56)
	else
		p.escortWarn:Hide()
		p.questCard:SetHeight(44)
	end

	p.questCard:Show()

	local navState = AzerothCompendium.NavGetState ~= nil and AzerothCompendium:NavGetState() or nil
	local leg = navState ~= nil and navState.legs ~= nil and navState.legs[navState.legIndex or 1] or nil
	if leg ~= nil then
		p.navIcon:SetTexture(LEG_ICONS[leg.kind] or LEG_ICONS.walk)
		local etaStr = AzerothCompendium.NavFormatEta ~= nil and AzerothCompendium:NavFormatEta(navState.totalEta or leg.eta or 0) or ""
		p.navText:SetText(self:FormatLegAction(leg) .. (etaStr ~= "" and ("  (~" .. etaStr .. ")") or ""))
		p.navCard:Show()
	else
		p.navCard:Hide()
	end

	local anchor = p.navCard:IsShown() and p.navCard or p.questCard
	if navState ~= nil and navState.needsFlightScan == true then
		p.hintBar:ClearAllPoints()
		p.hintBar:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -5)
		p.hintBar:SetPoint("TOPRIGHT", anchor, "BOTTOMRIGHT", 0, -5)
		p.hintText:SetText(AzerothCompendium:Trans("LID_QR_FLIGHTSCANHINT"))
		p.hintBar:Show()
		anchor = p.hintBar
	else
		p.hintBar:Hide()
	end

	for i = 1, #p.upcoming do
		local nextStep = act.steps[idx + i]
		local fs = p.upcoming[i]
		if nextStep ~= nil then
			fs:ClearAllPoints()
			fs:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 4, -5 - (i - 1) * 15)
			fs:SetPoint("TOPRIGHT", anchor, "BOTTOMRIGHT", -4, -5 - (i - 1) * 15)
			fs:SetText(format("%d. %s (%s)", idx + i, self:FormatStepAction(nextStep), nextStep.zone or ""))
			fs:Show()
		else
			fs:Hide()
		end
	end
end

local function TryAutoGossip()
	if IsShiftPaused() or InCombat() or QuestRoute.active == nil then return end
	if C_GossipInfo == nil then return end
	if AzerothCompendium:GetConfig("QUESTROUTEAUTOTURNIN", false) == true and C_GossipInfo.GetActiveQuests ~= nil and C_GossipInfo.SelectActiveQuest ~= nil then
		local ok, list = pcall(C_GossipInfo.GetActiveQuests)
		if ok and type(list) == "table" then
			for _, q in ipairs(list) do
				if type(q) == "table" and q.isComplete == true and QuestRoute:CanAutoTurnInQuest(q.questID) then
					pcall(C_GossipInfo.SelectActiveQuest, q.questID)

					return
				end
			end
		end
	end

	if AzerothCompendium:GetConfig("QUESTROUTEAUTOACCEPT", false) == true and C_GossipInfo.GetAvailableQuests ~= nil and C_GossipInfo.SelectAvailableQuest ~= nil then
		local ok, list = pcall(C_GossipInfo.GetAvailableQuests)
		if ok and type(list) == "table" then
			for _, q in ipairs(list) do
				if type(q) == "table" and QuestRoute:CanAutoAcceptQuest(q.questID) then
					pcall(C_GossipInfo.SelectAvailableQuest, q.questID)

					return
				end
			end
		end
	end
end

local function OnQuestEvent(event, arg1)
	if event == "GOSSIP_SHOW" then
		TryAutoGossip()

		return
	end

	if event == "QUEST_DETAIL" then
		local qid = GetQuestID ~= nil and GetQuestID() or nil
		if qid ~= nil and not IsSecret(qid) and QuestRoute:CanAutoAcceptQuest(qid) and AcceptQuest ~= nil then
			pcall(AcceptQuest)
		end

		return
	end

	if event == "QUEST_ACCEPT_CONFIRM" then
		if AzerothCompendium:GetConfig("QUESTROUTEAUTOACCEPT", false) == true and IsSolo() and not IsShiftPaused() and not InCombat() and ConfirmAcceptQuest ~= nil then
			pcall(ConfirmAcceptQuest)
		end

		return
	end

	if event == "QUEST_PROGRESS" then
		local qid = GetQuestID ~= nil and GetQuestID() or nil
		if qid ~= nil and not IsSecret(qid) and QuestRoute:CanAutoTurnInQuest(qid) and IsQuestCompletable ~= nil and IsQuestCompletable() == true and CompleteQuest ~= nil then
			pcall(CompleteQuest)
		end

		return
	end

	if event == "QUEST_COMPLETE" then
		local qid = GetQuestID ~= nil and GetQuestID() or nil
		if qid ~= nil and not IsSecret(qid) and QuestRoute:CanAutoTurnInQuest(qid) and GetQuestReward ~= nil then
			local choices = GetNumQuestChoices ~= nil and GetNumQuestChoices() or 0
			if not IsSecret(choices) and choices <= 1 then pcall(GetQuestReward, choices == 1 and 1 or nil) end
		end

		return
	end

	if event == "PLAYER_ENTERING_WORLD" then
		local inInst, instType = false, nil
		if IsInInstance ~= nil then inInst, instType = IsInInstance() end
		local curInstID = nil
		if inInst and (instType == "party" or instType == "raid") and GetInstanceInfo ~= nil then
			curInstID = select(8, GetInstanceInfo())
			if IsSecret(curInstID) then curInstID = nil end
		end

		if curInstID == nil and QuestRoute.lastInstanceID ~= nil then
			local prevInst = AzerothCompendium.GetInstanceByID ~= nil and AzerothCompendium:GetInstanceByID(QuestRoute.lastInstanceID) or nil
			if prevInst ~= nil then
				local turnIns = QuestRoute:CollectSteps(prevInst, "turnin")
				if #turnIns > 0 then
					QuestRoute.pendingTurnInInst = prevInst
					if QuestRoute.active ~= nil and QuestRoute.active.inst ~= nil and QuestRoute.active.inst.id == prevInst.id and QuestRoute.active.mode == "prep" then
						QuestRoute:SetMode("turnin")
					end
				end
			end
		end

		QuestRoute.lastInstanceID = curInstID
		if QuestRoute.active ~= nil then QuestRoute:RebuildActive() end

		return
	end

	if QuestRoute.active ~= nil then
		if event == "QUEST_TURNED_IN" and arg1 ~= nil then QuestRoute.skipped[arg1] = nil end
		QuestRoute:RebuildActive()
	end
end

function QuestRoute:EnsureInitialized()
	if self.autoEventsInstalled then return end
	self.autoEventsInstalled = true
	if AzerothCompendium.NavRegisterDB ~= nil then
		AzerothCompendium:NavRegisterDB(function()
			ACOTABPC = ACOTABPC or {}

			return ACOTABPC
		end)
	end

	if AzerothCompendium.NavRegisterCallback ~= nil then
		AzerothCompendium:NavRegisterCallback(function(evName, payload)
			if QuestRoute.active == nil then return end
			if evName == "arrived" and payload ~= nil and payload.owner == "AzerothCompendium" then
				local step = QuestRoute.active.steps[QuestRoute.active.stepIndex]
				if step ~= nil and step.kind == "entrance" then
					QuestRoute.active.entranceReached = true
					QuestRoute.active.completed = true
				end
			end

			if AzerothCompendium.QuestWidget ~= nil then AzerothCompendium.QuestWidget:Refresh() end
		end)
	end

	if CreateFrame ~= nil then
		local f = CreateFrame("Frame")
		f:RegisterEvent("GOSSIP_SHOW")
		f:RegisterEvent("QUEST_DETAIL")
		f:RegisterEvent("QUEST_ACCEPT_CONFIRM")
		f:RegisterEvent("QUEST_PROGRESS")
		f:RegisterEvent("QUEST_COMPLETE")
		f:RegisterEvent("QUEST_ACCEPTED")
		f:RegisterEvent("QUEST_TURNED_IN")
		f:RegisterEvent("QUEST_REMOVED")
		f:RegisterEvent("QUEST_LOG_UPDATE")
		f:RegisterEvent("PLAYER_ENTERING_WORLD")
		f:SetScript("OnEvent", function(_, event, arg1)
			OnQuestEvent(event, arg1)
		end)

		self.eventFrame = f
	end

	self:SyncNavOptions()
end

local bootFrame = CreateFrame ~= nil and CreateFrame("Frame") or nil
if bootFrame ~= nil then
	bootFrame:RegisterEvent("PLAYER_LOGIN")
	bootFrame:SetScript("OnEvent", function(self)
		self:UnregisterEvent("PLAYER_LOGIN")
		QuestRoute:EnsureInitialized()
	end)
end
