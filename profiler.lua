local addonName, AzerothCompendium = ...
if AzerothCompendium.LoadMark then AzerothCompendium.LoadMark("code start") end

local Profiler = {
	active = false,
	internal = false,
	stats = {},
	child = {},
	childMem = {},
	spikes = {},
	spikeMax = 40,
	spikeLast = nil,
	depth = 0,
	frameTotal = 0,
	frames = 0,
	frameSum = 0,
	framePeak = 0,
	startedAt = nil,
	elapsed = 0,
	startAddonMem = nil,
	endAddonMem = nil,
	startAddonCpu = nil,
	endAddonCpu = nil,
	originals = {},
	scriptOriginals = {},
	sortKey = "self",
	maxRows = 40,
	rowHeight = 16,
	refreshInterval = 0.5,
	skip = {
		Profile = true,
		ProfileEvent = true,
		ProfileTable = true,
		Profiler = true,
		ToggleProfiler = true,
		StartProfiler = true,
		StopProfiler = true,
		ResetProfiler = true,
		ShowProfilerReport = true,
		LoadMark = true,
		TraceEnv = true,
	},
	skipTables = {
		Profiler = true,
		LoadTrace = true,
		PerfCache = true,
		UI = true,
		INSTANCES = true,
		TRASH = true,
		QUESTS = true,
		QUESTREWARDS = true,
		QUESTTAGS = true,
		QUESTINSIDE = true,
		QUESTSTARTINSIDE = true,
		QUESTAFTERINSTANCE = true,
		QUESTCHAINS = true,
		QUESTPREREQUISITES = true,
		QUESTFOLLOWUPS = true,
		QUESTSIDES = true,
		QUESTNAMES = true,
		QUESTGIVERS = true,
		QUESTLEVELS = true,
		QUESTSTARTITEMS = true,
		QUESTCLASSES = true,
		QUESTFOREVER = true,
		QUESTOBJECTIVES = true,
		UNAVAILABLEQUESTS = true,
		QUESTLOCATIONOVERRIDES = true,
		QUESTXP = true,
		ATTUNEMENTS = true,
		VENDORS = true,
		VENDORLOCATIONS = true,
		SETS = true,
		COSTS = true,
		PVPSIDES = true,
		WORLDQUESTITEMS = true,
		LIBRARYBOOKS = true,
		INSTANCEMAPS = true,
		INSTANCEMAPPINS = true,
		INSTANCEENTRANCES = true,
		INSTANCEPOS = true,
		MEETINGSTONES = true,
		LOADINGSCREENS = true,
		LOADINGSCREENS_WIDE = true,
		BOSSNAMES = true,
		BOSSRANKS = true,
		INSTANCECONTINENTS = true,
		RAIDSIZES = true,
		LANGUAGES = true,
		KindTabOrder = true,
		FlavorOrder = true,
		FlavorLabels = true,
		FlavorMaxLevels = true,
		FactionCategoryOrder = true,
		FactionCategoryMaps = true,
		FactionCategoryFactions = true,
		SetCategoryOrder = true,
		CostCurrencyGameIDs = true,
		ItemClassRestrictions = true,
		ItemClassPending = true,
		ItemJunkPending = true,
		ITEMGATEDQUESTS = true,
		PLACEHOLDER_QUEST_PATTERNS = true,
		LayoutEntries = true,
		ModuleTabs = true,
		HeaderSliders = true,
		TrainerSpellsTabSettings = true,
		WidgetLayers = true,
		ContentLayout = true,
		ContentLayoutModern = true,
	},
	tables = {},
	frameSelf = {},
	history = {},
	historyIndex = 0,
	historyCount = 0,
	historySize = 141,
	historyTop = 4,
	barWidth = 4,
	graphHeight = 80,
	graphTop = 94,
	headerTop = 182,
	rowsTop = 202,
	graphInterval = 0.1,
	graphScales = {1, 2, 5, 10, 20, 50, 100, 200, 500},
	budget = 1000 / 60,
	states = {},
	worstFrames = {},
	worstMax = 10,
	lastKey = nil,
	lastMemory = nil,
	reportMaxMethods = 60,
	reportMaxTotal = 20,
	reportMaxCalls = 20,
}

AzerothCompendium.Profiler = Profiler

function Profiler.Record(label, kind, total, own, memTotal, memOwn, collected)
	local stat = Profiler.stats[label]
	if stat == nil then
		stat = {label = label, kind = kind, calls = 0, total = 0, self = 0, peak = 0, selfPeak = 0, kb = 0, kbTotal = 0, kbPeak = 0, gcCalls = 0}
		Profiler.stats[label] = stat
	end

	stat.calls = stat.calls + 1
	stat.total = stat.total + total
	stat.self = stat.self + own
	if total > stat.peak then stat.peak = total end
	if own > stat.selfPeak then stat.selfPeak = own end
	if collected then
		stat.gcCalls = stat.gcCalls + 1
	else
		stat.kb = stat.kb + memOwn
		stat.kbTotal = stat.kbTotal + memTotal
		if memOwn > stat.kbPeak then stat.kbPeak = memOwn end
	end
end

function Profiler.Begin()
	local prevDepth = Profiler.depth
	local depth = prevDepth + 1
	Profiler.depth = depth
	Profiler.child[depth] = 0
	Profiler.childMem[depth] = 0

	return prevDepth, collectgarbage("count"), debugprofilestop()
end

function Profiler.Finish(label, kind, prevDepth, startMem, start, ...)
	local elapsed = debugprofilestop() - start
	local memGrown = collectgarbage("count") - startMem
	local collected = memGrown < 0
	if collected then memGrown = 0 end
	local depth = prevDepth + 1
	local child = Profiler.child[depth] or 0
	local childMem = Profiler.childMem[depth] or 0
	Profiler.child[depth] = 0
	Profiler.childMem[depth] = 0
	local own = elapsed - child
	if own < 0 then own = 0 end
	local memOwn = memGrown - childMem
	if memOwn < 0 then memOwn = 0 end
	Profiler.depth = prevDepth
	if prevDepth > 0 then
		Profiler.child[prevDepth] = (Profiler.child[prevDepth] or 0) + elapsed
		Profiler.childMem[prevDepth] = (Profiler.childMem[prevDepth] or 0) + memGrown
	else
		Profiler.frameTotal = Profiler.frameTotal + elapsed
	end

	Profiler.Record(label, kind, elapsed, own, memGrown, memOwn, collected)
	Profiler.frameSelf[label] = (Profiler.frameSelf[label] or 0) + own

	return ...
end

function Profiler.Wrap(label, kind, fn)
	return function(...)
		if not Profiler.active or Profiler.internal then return fn(...) end
		local prevDepth, startMem, start = Profiler.Begin()

		return Profiler.Finish(label, kind, prevDepth, startMem, start, fn(...))
	end
end

Profiler.entryWrappers = setmetatable({}, {__mode = "k"})

function AzerothCompendium.Profile(label, fn)
	if type(fn) ~= "function" or Profiler.entryWrappers[fn] then return fn end
	local wrapped = Profiler.Wrap(label, "entry", fn)
	Profiler.entryWrappers[wrapped] = true

	return wrapped
end

function AzerothCompendium.ProfileEvent(prefix, fn)
	if type(fn) ~= "function" or Profiler.entryWrappers[fn] then return fn end
	local wrapped = function(sel, event, ...)
		if not Profiler.active or Profiler.internal then return fn(sel, event, ...) end
		local label = prefix .. ":" .. tostring(event or "?")
		local prevDepth, startMem, start = Profiler.Begin()

		return Profiler.Finish(label, "entry", prevDepth, startMem, start, fn(sel, event, ...))
	end
	Profiler.entryWrappers[wrapped] = true

	return wrapped
end

Profiler.trace = {enabled = true, frames = setmetatable({}, {__mode = "k"}), scripts = setmetatable({}, {__mode = "k"}), cache = setmetatable({}, {__mode = "k"}), realCreateFrame = CreateFrame, realHook = hooksecurefunc, realTimer = C_Timer}

function Profiler.TraceLabel(tag, frame, script)
	local name = nil
	if frame.GetName then
		local ok, value = pcall(frame.GetName, frame)
		if ok and type(value) == "string" then name = value end
	end

	if name == nil and frame.GetObjectType then
		local ok, value = pcall(frame.GetObjectType, frame)
		name = ok and type(value) == "string" and value or "?"
	end

	return tag .. " " .. tostring(name) .. " " .. tostring(script)
end

function Profiler.TraceHandler(tag, frame, script, fn)
	if type(fn) ~= "function" or Profiler.entryWrappers[fn] then return fn end
	local label = Profiler.TraceLabel(tag, frame, script)
	local cached = Profiler.trace.cache[fn]
	if cached and cached[1] == label then return cached[2] end
	local wrapped = script == "OnEvent" and AzerothCompendium.ProfileEvent(label, fn) or AzerothCompendium.Profile(label, fn)
	Profiler.trace.cache[fn] = {label, wrapped}

	return wrapped
end

function Profiler.TraceSetScript(frame, script, fn, ...)
	local tag = Profiler.trace.frames[frame]
	if tag == nil or not Profiler.trace.enabled then return getmetatable(frame).__index.SetScript(frame, script, fn, ...) end
	local wrapped = Profiler.TraceHandler(tag, frame, script, fn)
	if wrapped ~= fn then
		local scripts = Profiler.trace.scripts[frame]
		if scripts == nil then
			scripts = {}
			Profiler.trace.scripts[frame] = scripts
		end

		scripts[script] = {fn, wrapped}
	end

	return getmetatable(frame).__index.SetScript(frame, script, wrapped, ...)
end

function Profiler.TraceHookScript(frame, script, fn, ...)
	local tag = Profiler.trace.frames[frame]
	if tag == nil or not Profiler.trace.enabled then return getmetatable(frame).__index.HookScript(frame, script, fn, ...) end

	return getmetatable(frame).__index.HookScript(frame, script, Profiler.TraceHandler(tag, frame, script, fn), ...)
end

function Profiler.TraceFrame(tag, frame, template)
	if type(frame) ~= "table" or not Profiler.trace.enabled then return frame end
	if type(template) == "string" and (template:find("Secure", 1, true) or template:find("Tooltip", 1, true)) then return frame end
	local meta = getmetatable(frame)
	if type(meta) ~= "table" or type(meta.__index) ~= "table" or type(meta.__index.SetScript) ~= "function" then return frame end
	Profiler.trace.frames[frame] = tag
	rawset(frame, "SetScript", Profiler.TraceSetScript)
	if type(meta.__index.HookScript) == "function" then rawset(frame, "HookScript", Profiler.TraceHookScript) end

	return frame
end

function Profiler.UntraceFrames()
	Profiler.trace.enabled = false
	for frame in pairs(Profiler.trace.frames) do
		if rawget(frame, "SetScript") == Profiler.TraceSetScript then rawset(frame, "SetScript", nil) end
		if rawget(frame, "HookScript") == Profiler.TraceHookScript then rawset(frame, "HookScript", nil) end
	end

	for frame, scripts in pairs(Profiler.trace.scripts) do
		for script, entry in pairs(scripts) do
			if not (InCombatLockdown and InCombatLockdown() and frame.IsProtected and frame:IsProtected()) and frame:GetScript(script) == entry[2] then frame:SetScript(script, entry[1]) end
		end
	end

	wipe(Profiler.trace.scripts)
	wipe(Profiler.trace.frames)
end

function AzerothCompendium.TraceEnv(tag)
	local trace = Profiler.trace
	local function TracedCreateFrame(frameType, name, parent, template, ...)
		local frame = trace.realCreateFrame(frameType, name, parent, template, ...)

		return Profiler.TraceFrame(tag, frame, template)
	end

	local function TracedHook(target, method, fn)
		if not trace.enabled then
			if fn == nil then return trace.realHook(target, method) end

			return trace.realHook(target, method, fn)
		end

		if fn == nil then return trace.realHook(target, AzerothCompendium.Profile(tag .. " hook " .. tostring(target), method)) end

		return trace.realHook(target, method, AzerothCompendium.Profile(tag .. " hook " .. tostring(method), fn))
	end

	local timer = setmetatable({
		After = function(delay, fn)
			if trace.enabled then fn = AzerothCompendium.Profile(format("%s timer After %.2gs", tag, tonumber(delay) or 0), fn) end

			return trace.realTimer.After(delay, fn)
		end,
		NewTicker = function(interval, fn, ...)
			if trace.enabled then fn = AzerothCompendium.Profile(format("%s timer Ticker %.2gs", tag, tonumber(interval) or 0), fn) end

			return trace.realTimer.NewTicker(interval, fn, ...)
		end,
		NewTimer = function(delay, fn)
			if trace.enabled then fn = AzerothCompendium.Profile(format("%s timer Timer %.2gs", tag, tonumber(delay) or 0), fn) end

			return trace.realTimer.NewTimer(delay, fn)
		end,
	}, {__index = trace.realTimer})

	return TracedHook, trace.realTimer and timer or nil, TracedCreateFrame
end

function AzerothCompendium.ProfileTable(name, tab)
	if type(name) ~= "string" or type(tab) ~= "table" then return end
	Profiler.tables[name] = tab
	if Profiler.active then Profiler.WrapTable(tab, name .. ".", {}, 1) end
end

function Profiler.IsPlainTable(value)
	if type(value) ~= "table" or value == Profiler or value == AzerothCompendium then return false end
	if getmetatable(value) ~= nil then return false end
	if type(rawget(value, 0)) == "userdata" then return false end

	return true
end

function Profiler.HasFunctions(tab)
	local checked = 0
	for key, value in pairs(tab) do
		if type(key) == "string" and type(value) == "function" then return true end
		checked = checked + 1
		if checked >= 64 then return false end
	end

	return false
end

function Profiler.WrapAfter(label, origAfter)
	return function(self, delay, callback, from, ...)
		if Profiler.active and not Profiler.internal and type(callback) == "function" then
			callback = Profiler.Wrap("After:" .. tostring(from or "?"), "entry", callback)
		end

		if not Profiler.active or Profiler.internal then return origAfter(self, delay, callback, from, ...) end
		local prevDepth, startMem, start = Profiler.Begin()

		return Profiler.Finish(label, "method", prevDepth, startMem, start, origAfter(self, delay, callback, from, ...))
	end
end

function Profiler.WrapTable(tab, prefix, seen, depth)
	if seen[tab] then return end
	seen[tab] = true
	for key, value in pairs(tab) do
		if type(key) == "string" and not Profiler.skip[key] then
			if type(value) == "function" then
				local wrapped = (tab == AzerothCompendium and key == "After") and Profiler.WrapAfter(prefix .. key, value) or Profiler.Wrap(prefix .. key, "method", value)
				tab[key] = wrapped
				tinsert(Profiler.originals, {tab, key, value, wrapped})
			elseif depth > 0 and not (tab == AzerothCompendium and Profiler.skipTables[key]) and Profiler.IsPlainTable(value) and Profiler.HasFunctions(value) then
				Profiler.WrapTable(value, (tab == AzerothCompendium and "" or prefix) .. key .. ".", seen, depth - 1)
			end
		end
	end
end

function Profiler.WrapFrameScript(frame, scriptName, label, isEvent)
	if type(frame) ~= "table" or type(frame.GetScript) ~= "function" or type(frame.SetScript) ~= "function" then return end
	local orig = frame:GetScript(scriptName)
	if type(orig) ~= "function" then return end
	local wrapped = isEvent and AzerothCompendium.ProfileEvent(label, orig) or Profiler.Wrap(label, "entry", orig)
	frame:SetScript(scriptName, wrapped)
	tinsert(Profiler.scriptOriginals, {frame, scriptName, orig, wrapped})
end

function Profiler.WrapMethods()
	if #Profiler.originals > 0 or #Profiler.scriptOriginals > 0 then return end
	local seen = {}
	Profiler.WrapTable(AzerothCompendium, "AC:", seen, 2)
	for name, tab in pairs(Profiler.tables) do
		if type(tab) == "table" and not seen[tab] then
			Profiler.WrapTable(tab, name .. ".", seen, 1)
		end
	end

	local reg = _G["D4_InstancePos"]
	if type(reg) == "table" then
		Profiler.WrapFrameScript(reg.driver, "OnUpdate", "instpos Driver OnUpdate", false)
		Profiler.WrapFrameScript(reg.groupTicker, "OnUpdate", "instpos GroupTicker OnUpdate", false)
		Profiler.WrapFrameScript(reg.groupFrame, "OnEvent", "instpos Group OnEvent", true)
		Profiler.WrapFrameScript(reg.motionFrame, "OnEvent", "instpos Motion OnEvent", true)
	end
end

function Profiler.UnwrapMethods()
	for i = #Profiler.scriptOriginals, 1, -1 do
		local entry = Profiler.scriptOriginals[i]
		if entry[1]:GetScript(entry[2]) == entry[4] then entry[1]:SetScript(entry[2], entry[3]) end
	end

	wipe(Profiler.scriptOriginals)

	for i = #Profiler.originals, 1, -1 do
		local entry = Profiler.originals[i]
		if entry[1][entry[2]] == entry[4] then entry[1][entry[2]] = entry[3] end
	end

	wipe(Profiler.originals)
end

function Profiler.GetAddonMemoryKB()
	if UpdateAddOnMemoryUsage == nil or GetAddOnMemoryUsage == nil then return nil end
	local ok = pcall(UpdateAddOnMemoryUsage)
	if not ok then return nil end
	local ok2, mem = pcall(GetAddOnMemoryUsage, addonName)
	if ok2 and type(mem) == "number" then return mem end

	return nil
end

function Profiler.GetAddonCpuMs()
	if GetCVar == nil or GetCVar("scriptProfile") ~= "1" then return nil end
	if UpdateAddOnCPUUsage == nil or GetAddOnCPUUsage == nil then return nil end
	local ok = pcall(UpdateAddOnCPUUsage)
	if not ok then return nil end
	local ok2, cpu = pcall(GetAddOnCPUUsage, addonName)
	if ok2 and type(cpu) == "number" then return cpu end

	return nil
end

Profiler.BLIZZARD_COUNTS = {"CountTimeOver1Ms", "CountTimeOver5Ms", "CountTimeOver10Ms", "CountTimeOver50Ms"}

function Profiler.CaptureBlizzardBase()
	local base = {}
	for _, name in ipairs(Profiler.BLIZZARD_COUNTS) do
		base[name] = Profiler.GetBlizzardMetric(name) or 0
	end

	Profiler.blizzardBase = base
end

function Profiler.GetBlizzardDelta(name)
	local value = Profiler.GetBlizzardMetric(name) or 0
	local base = Profiler.blizzardBase and Profiler.blizzardBase[name] or 0
	if value < base then return value end

	return value - base
end

function Profiler.GetBlizzardMetric(name)
	if C_AddOnProfiler == nil or C_AddOnProfiler.GetAddOnMetric == nil or Enum == nil or Enum.AddOnProfilerMetric == nil then return nil end
	local metric = Enum.AddOnProfilerMetric[name]
	if metric == nil then return nil end
	local ok, value = pcall(C_AddOnProfiler.GetAddOnMetric, addonName, metric)
	if ok and type(value) == "number" then return value end

	return nil
end

function Profiler.GetStateKey()
	local combat = InCombatLockdown ~= nil and InCombatLockdown() and "combat" or "idle"
	local inInst = IsInInstance ~= nil and select(1, IsInInstance())
	local place = inInst and "inst" or "world"
	local flags = {}
	if _G["AzerothCompendiumFrame"] ~= nil and _G["AzerothCompendiumFrame"]:IsShown() then tinsert(flags, "AC") end
	if WorldMapFrame ~= nil and WorldMapFrame:IsShown() then tinsert(flags, "Map") end
	if AzerothCompendium.QuestWidget ~= nil and AzerothCompendium.QuestWidget.frame ~= nil and AzerothCompendium.QuestWidget.frame:IsShown() then tinsert(flags, "QW") end
	if AzerothCompendium.DungeonTracker ~= nil and AzerothCompendium.DungeonTracker.frame ~= nil and AzerothCompendium.DungeonTracker.frame:IsShown() then tinsert(flags, "DT") end
	if AzerothCompendium.DungeonMapWidget ~= nil and AzerothCompendium.DungeonMapWidget.frame ~= nil and AzerothCompendium.DungeonMapWidget.frame:IsShown() then tinsert(flags, "MW") end
	local open = #flags > 0 and table.concat(flags, "+") or "none"

	return format("%-6s %-5s ui:%s", combat, place, open)
end

function Profiler.SortTop(a, b)
	return a[2] > b[2]
end

function Profiler.SortWorst(a, b)
	return a.lua > b.lua
end

function Profiler.AddWorstFrame(entry)
	local list = Profiler.worstFrames
	if #list >= Profiler.worstMax and entry.lua <= list[#list].lua then return end
	tinsert(list, entry)
	table.sort(list, Profiler.SortWorst)
	if #list > Profiler.worstMax then list[#list] = nil end
end

function Profiler.PushHistory(total)
	local top = {}
	local limit = Profiler.historyTop
	for label, value in pairs(Profiler.frameSelf) do
		if #top < limit or value > top[#top][2] then
			tinsert(top, {label, value})
			table.sort(top, Profiler.SortTop)
			if #top > limit then top[#top] = nil end
		end
	end

	wipe(Profiler.frameSelf)
	Profiler.historyIndex = Profiler.historyIndex % Profiler.historySize + 1
	Profiler.history[Profiler.historyIndex] = {total = total, top = top}
	Profiler.historyCount = math.min(Profiler.historyCount + 1, Profiler.historySize)

	return top
end

function Profiler.GetHistory(age)
	if age < 0 or age >= Profiler.historyCount then return nil end
	local index = (Profiler.historyIndex - 1 - age) % Profiler.historySize + 1

	return Profiler.history[index]
end

function Profiler.FormatTop(top)
	if top == nil or #top == 0 then return "-" end
	local parts = {}
	for i = 1, math.min(4, #top) do
		tinsert(parts, format("%s %.2f", top[i][1], top[i][2]))
	end

	return table.concat(parts, ", ")
end

function Profiler.ReadSpikeCounters()
	return Profiler.GetBlizzardMetric("CountTimeOver1Ms"), Profiler.GetBlizzardMetric("CountTimeOver5Ms") or 0, Profiler.GetBlizzardMetric("CountTimeOver50Ms") or 0, Profiler.GetBlizzardMetric("PeakTime") or 0
end

function Profiler.CheckSpikes(key, dt, lua, top, prevHistory, gc)
	local over1 = Profiler.GetBlizzardMetric("CountTimeOver1Ms")
	if over1 == nil then return end
	local last = Profiler.spikeLast
	if last == nil then
		local _, over5, over50, peak = Profiler.ReadSpikeCounters()
		Profiler.spikeLast = {over1 = over1, over5 = over5, over50 = over50, peak = peak}

		return
	end

	if over1 == last.over1 then return end
	local _, over5, over50, peak = Profiler.ReadSpikeCounters()
	local level = ">1ms"
	if over50 > last.over50 then
		level = ">50ms"
	elseif over5 > last.over5 then
		level = ">5ms"
	end

	local prevLua = prevHistory and prevHistory.total or 0
	local measured = math.max(lua, prevLua)
	local now = GetTime()
	local spikes = Profiler.spikes
	if #spikes >= Profiler.spikeMax then table.remove(spikes, 1) end
	tinsert(spikes, {
		at = now - (Profiler.startedAt or now) + Profiler.elapsed,
		key = key,
		level = level,
		ms = dt * 1000,
		lua = lua,
		prevLua = prevLua,
		newPeak = peak > last.peak and peak or nil,
		unmeasured = measured < 0.5,
		gc = gc,
		top = Profiler.FormatTop(top),
		prevTop = Profiler.FormatTop(prevHistory and prevHistory.top),
	})
	Profiler.spikeTotal = (Profiler.spikeTotal or 0) + 1
	if measured < 0.5 then Profiler.spikeUnmeasured = (Profiler.spikeUnmeasured or 0) + 1 end
	last.over1, last.over5, last.over50, last.peak = over1, over5, over50, peak
end

function Profiler.OnUpdate(_, delta)
	if not Profiler.active then return end
	Profiler.internal = true
	Profiler.depth = 0
	local lua = Profiler.frameTotal
	Profiler.frameTotal = 0
	Profiler.frames = Profiler.frames + 1
	Profiler.frameSum = Profiler.frameSum + lua
	if lua > Profiler.framePeak then Profiler.framePeak = lua end

	local key = Profiler.GetStateKey()
	local state = Profiler.states[key]
	if state == nil then
		state = {key = key, frames = 0, time = 0, lua = 0, worst = 0, luaWorst = 0, alloc = 0, gc = 0}
		Profiler.states[key] = state
	end

	local memory = collectgarbage("count")
	local grown = Profiler.lastMemory and (memory - Profiler.lastMemory) or 0
	local collected = grown < 0
	Profiler.lastMemory = memory
	if grown > 0 then state.alloc = state.alloc + grown end
	if collected then state.gc = state.gc + 1 end
	local dt = delta or 0
	state.frames = state.frames + 1
	state.time = state.time + dt
	state.lua = state.lua + lua
	if dt > state.worst then state.worst = dt end
	if lua > state.luaWorst then state.luaWorst = lua end

	local prevHistory = Profiler.GetHistory(0)
	local top = Profiler.PushHistory(lua)
	if lua >= 0.5 or #Profiler.worstFrames < Profiler.worstMax then
		local now = GetTime()
		Profiler.AddWorstFrame({
			at = now - (Profiler.startedAt or now) + Profiler.elapsed,
			key = key,
			ms = dt * 1000,
			lua = lua,
			gc = collected and format("gc %.0fKB", -grown) or format("+%.0fKB", grown),
			top = Profiler.FormatTop(top),
			prevLua = prevHistory and prevHistory.total or 0,
		})
	end

	Profiler.CheckSpikes(key, dt, lua, top, prevHistory, collected and format("gc -%.0fKB", -grown) or format("+%.0fKB", grown))
	Profiler.lastKey = key
	Profiler.internal = false
end

function Profiler.GetDuration()
	local duration = Profiler.elapsed
	if Profiler.startedAt ~= nil then duration = duration + GetTime() - Profiler.startedAt end

	return duration
end

function Profiler.Reset()
	Profiler.internal = true
	wipe(Profiler.stats)
	wipe(Profiler.frameSelf)
	wipe(Profiler.history)
	Profiler.historyIndex = 0
	Profiler.historyCount = 0
	Profiler.frames = 0
	Profiler.frameSum = 0
	Profiler.framePeak = 0
	Profiler.frameTotal = 0
	Profiler.elapsed = 0
	wipe(Profiler.states)
	wipe(Profiler.worstFrames)
	wipe(Profiler.spikes)
	Profiler.spikeLast = nil
	Profiler.spikeTotal = 0
	Profiler.spikeUnmeasured = 0
	Profiler.lastKey = nil
	Profiler.lastMemory = collectgarbage("count")
	Profiler.startAddonMem = Profiler.GetAddonMemoryKB()
	Profiler.endAddonMem = Profiler.startAddonMem
	Profiler.startAddonCpu = Profiler.GetAddonCpuMs()
	Profiler.endAddonCpu = Profiler.startAddonCpu
	Profiler.CaptureBlizzardBase()
	if Profiler.active then Profiler.startedAt = GetTime() end
	Profiler.internal = false
	Profiler.Refresh()
end

function Profiler.Start()
	if type(ACOTAB) == "table" then ACOTAB["PROFILERACTIVE"] = true end
	if Profiler.active then return end
	Profiler.internal = true
	Profiler.trace.enabled = true
	Profiler.WrapMethods()
	wipe(Profiler.frameSelf)
	Profiler.depth = 0
	Profiler.frameTotal = 0
	Profiler.spikeLast = nil
	Profiler.lastMemory = collectgarbage("count")
	if Profiler.startAddonMem == nil then Profiler.startAddonMem = Profiler.GetAddonMemoryKB() end
	if Profiler.startAddonCpu == nil then Profiler.startAddonCpu = Profiler.GetAddonCpuMs() end
	if Profiler.blizzardBase == nil then Profiler.CaptureBlizzardBase() end
	Profiler.startedAt = GetTime()
	Profiler.active = true
	if Profiler.ticker == nil then
		Profiler.ticker = CreateFrame("Frame")
		Profiler.ticker:SetScript("OnUpdate", Profiler.OnUpdate)
	end

	Profiler.ticker:Show()
	Profiler.internal = false
	Profiler.Refresh()
end

function Profiler.Stop()
	if type(ACOTAB) == "table" then ACOTAB["PROFILERACTIVE"] = nil end
	if not Profiler.active then return end
	Profiler.internal = true
	Profiler.active = false
	Profiler.elapsed = Profiler.elapsed + GetTime() - (Profiler.startedAt or GetTime())
	Profiler.startedAt = nil
	Profiler.depth = 0
	Profiler.endAddonMem = Profiler.GetAddonMemoryKB()
	Profiler.endAddonCpu = Profiler.GetAddonCpuMs()
	if Profiler.ticker ~= nil then Profiler.ticker:Hide() end
	Profiler.UnwrapMethods()
	Profiler.UntraceFrames()
	Profiler.internal = false
	Profiler.Refresh()
end

function Profiler.GetSorted(sortKey)
	local list = {}
	local sum = 0
	for _, stat in pairs(Profiler.stats) do
		tinsert(list, stat)
		sum = sum + stat.self
	end

	local key = sortKey or Profiler.sortKey
	table.sort(
		list,
		function(a, b)
			local va, vb
			if key == "avg" then
				va, vb = a.total / a.calls, b.total / b.calls
			elseif key == "label" then
				return a.label < b.label
			else
				va, vb = a[key], b[key]
			end

			if va == vb then return a.label < b.label end

			return va > vb
		end
	)

	return list, sum
end

function Profiler.GetMetadata(name, field)
	if C_AddOns and C_AddOns.GetAddOnMetadata then return C_AddOns.GetAddOnMetadata(name, field) end
	if GetAddOnMetadata then return GetAddOnMetadata(name, field) end
end

function Profiler.FormatMs(value)
	if value >= 100 then return format("%.0f", value) end
	if value >= 10 then return format("%.1f", value) end

	return format("%.3f", value)
end

function Profiler.SettingsLines(lines)
	local keys = {}
	for key, value in pairs(type(ACOTAB) == "table" and ACOTAB or {}) do
		local kind = type(value)
		if type(key) == "string" and key ~= "PROFILEREPORT" and (kind == "boolean" or kind == "number" or (kind == "string" and #value <= 32)) then tinsert(keys, key) end
	end

	table.sort(keys)
	local line = {}
	for _, key in ipairs(keys) do
		tinsert(line, key .. "=" .. tostring(ACOTAB[key]))
		if #line == 6 then
			tinsert(lines, "  " .. table.concat(line, ", "))
			line = {}
		end
	end

	if #line > 0 then tinsert(lines, "  " .. table.concat(line, ", ")) end
	if type(ACOTABPC) == "table" then
		local pc = {}
		for _, key in ipairs({"SPOILERFREE", "CONTINENT", "QUESTVIEW", "ONLYRELEVANT", "HIDECOMPLETED", "QUESTWIDGETDUNGEON", "QUESTWIDGETSCOPE"}) do
			if ACOTABPC[key] ~= nil then tinsert(pc, key .. "=" .. tostring(ACOTABPC[key])) end
		end

		if #pc > 0 then tinsert(lines, "  PC: " .. table.concat(pc, ", ")) end
	end
end

function Profiler.AddonSummary()
	local count = C_AddOns and C_AddOns.GetNumAddOns and C_AddOns.GetNumAddOns() or GetNumAddOns and GetNumAddOns() or 0
	local isLoaded = C_AddOns and C_AddOns.IsAddOnLoaded or IsAddOnLoaded
	local getInfo = C_AddOns and C_AddOns.GetAddOnInfo or GetAddOnInfo
	local notableSet = {
		MapUtils = true,
		Baganator = true,
		TrainerSpells = true,
		OpenMap = true,
		MoveAny = true,
		Plater = true,
		ElvUI = true,
		Details = true,
		WeakAuras = true,
		Questie = true,
		DaylightUI = true,
	}
	local notable = {}
	local loaded = 0
	for index = 1, count do
		local name = getInfo and getInfo(index)
		if name ~= nil and isLoaded and isLoaded(index) then
			loaded = loaded + 1
			if notableSet[name] then
				local ver = Profiler.GetMetadata(name, "Version")
				tinsert(notable, ver and ver ~= "" and (name .. " " .. ver) or name)
			end
		end
	end

	table.sort(notable)

	return loaded, #notable > 0 and table.concat(notable, ", ") or "none"
end

function Profiler.FormatStatRow(stat, duration, selfSum)
	local cps = duration > 0 and (stat.calls / duration) or 0
	local mps = duration > 0 and (stat.self / duration) or 0
	local pct = selfSum > 0 and (stat.self / selfSum * 100) or 0
	local tag = stat.kind == "entry" and "*" or " "

	local kbs = duration > 0 and ((stat.kb or 0) / duration) or 0

	return format("%s %-38s %7d %6.1f/s %9.2f %9.2f %6.2fms/s %7.3f %7.2f %5.1f%% %9.1f %7.2f", tag, stat.label, stat.calls, cps, stat.total, stat.self, mps, stat.total / stat.calls, stat.peak, pct, stat.kb or 0, kbs)
end

function Profiler.LoadTraceLines(lines)
	local trace = AzerothCompendium.LoadTrace
	if type(trace) ~= "table" or #trace.marks == 0 then return end
	tinsert(lines, "")
	tinsert(lines, "Load phase (since this reload/login; ms since previous mark | KB since previous mark | Blizzard peak / >1ms / >5ms / >50ms at mark):")
	local prev = nil
	for _, mark in ipairs(trace.marks) do
		local b = mark.blizzard or {}
		local delta = prev and (mark.time - prev.time) or 0
		local kb = prev and (mark.mem - prev.mem) or 0
		tinsert(lines, format("  %-24s %9.1f ms %+9.0f KB   peak %6.2f  >1:%d >5:%d >50:%d", mark.name, delta, kb, b.PeakTime or 0, b.CountTimeOver1Ms or 0, b.CountTimeOver5Ms or 0, b.CountTimeOver50Ms or 0))
		prev = mark
	end

	local first, last = trace.marks[1], nil
	for _, mark in ipairs(trace.marks) do
		if mark.name == "ADDON_LOADED" then last = mark end
	end

	if last then tinsert(lines, format("  File execution total (boot -> ADDON_LOADED): %.1f ms, %+.0f KB", last.time - first.time, last.mem - first.mem)) end
	if trace.segments and #trace.segments > 0 then
		tinsert(lines, format("Slowest load segments (between new addon-table keys, %d keys, top %d; covers the files that ran until the key was set):", trace.keyCount or 0, #trace.segments))
		for _, seg in ipairs(trace.segments) do
			tinsert(lines, format("  %8.2f ms %+8.0f KB   %s -> %s", seg.ms, seg.kb, seg.from, seg.to))
		end
	end
end

function Profiler.SpikeLines(lines)
	if Profiler.spikeTotal == nil or Profiler.spikeTotal == 0 then return end
	tinsert(lines, "")
	tinsert(lines, format("Blizzard spike frames during this run (%d total, %d with < 0.5 ms measured AC Lua = unwrapped code/libs/XML/C side; last %d):", Profiler.spikeTotal, Profiler.spikeUnmeasured or 0, #Profiler.spikes))
	tinsert(lines, "  time | level | frame ms | AC lua this/prev frame | Lua heap change (gc = collection ran) | top this frame || top prev frame")
	for _, spike in ipairs(Profiler.spikes) do
		local peak = spike.newPeak and format(" NEW PEAK %.2f", spike.newPeak) or ""
		local flag = spike.unmeasured and " UNMEASURED" or ""
		tinsert(lines, format("  %6.1fs %-5s %-24s %6.1fms  lua %5.2f/%5.2f %s%s%s  %s || %s", spike.at, spike.level, spike.key, spike.ms, spike.lua, spike.prevLua, spike.gc or "", flag, peak, spike.top, spike.prevTop))
	end
end

function Profiler.BuildReport()
	Profiler.internal = true
	local duration = Profiler.GetDuration()
	local list, selfSum = Profiler.GetSorted("self")
	local width, height = 0, 0
	if GetPhysicalScreenSize then width, height = GetPhysicalScreenSize() end
	local uiScale = UIParent and UIParent:GetEffectiveScale() or 1
	local flavor = AzerothCompendium.GetFlavor and AzerothCompendium:GetFlavor() or "?"
	local design = AzerothCompendium.GetDesign and AzerothCompendium:GetDesign() or "?"
	local build, buildNum = "?", "?"
	if GetBuildInfo then build, buildNum = GetBuildInfo() end
	local taintLog = GetCVar and GetCVar("taintLog") or "?"
	local scriptProf = GetCVar and GetCVar("scriptProfile") or "?"
	local loadedCount, notableAddons = Profiler.AddonSummary()
	local curAddonMem = Profiler.active and Profiler.GetAddonMemoryKB() or Profiler.endAddonMem
	local curAddonCpu = Profiler.active and Profiler.GetAddonCpuMs() or Profiler.endAddonCpu
	local lines = {
		"AzerothCompendium Profiler Report " .. (date and date("%Y-%m-%d %H:%M:%S") or ""),
		format("Version: %s | Flavor: %s | Design: %s | Build: %s (%s) | Screen: %dx%d (scale %.2f)", tostring(Profiler.GetMetadata(addonName, "Version") or "?"), tostring(flavor), tostring(design), tostring(build), tostring(buildNum), width or 0, height or 0, uiScale),
		format("CVars: taintLog=%s, scriptProfile=%s | Loaded addons: %d (notable: %s)", tostring(taintLog), tostring(scriptProf), loadedCount, notableAddons),
	}

	local msPerSec = duration > 0 and (selfSum / duration) or 0
	local cpuPct = msPerSec / 10
	local avgFrame = Profiler.frames > 0 and (Profiler.frameSum / Profiler.frames) or 0
	local avgFps = duration > 0 and (Profiler.frames / duration) or 0
	tinsert(lines, format("Duration: %.1f s | Frames: %d (%.1f fps) | Measured Lua: %.2f ms (%.2f ms/s = ~%.2f%% CPU) | Per frame: avg %.3f ms, peak %.2f ms", duration, Profiler.frames, avgFps, selfSum, msPerSec, cpuPct, avgFrame, Profiler.framePeak))

	local memLine = format("Lua total mem: %.1f MB", collectgarbage("count") / 1024)
	if curAddonMem ~= nil then
		local delta = Profiler.startAddonMem ~= nil and (curAddonMem - Profiler.startAddonMem) or 0
		local rate = duration > 0 and (delta / duration) or 0
		memLine = memLine .. format(" | AC mem: %.0f KB (delta %+.0f KB, %+.1f KB/s)", curAddonMem, delta, rate)
	end

	if curAddonCpu ~= nil and Profiler.startAddonCpu ~= nil then
		local cpuDelta = curAddonCpu - Profiler.startAddonCpu
		local cpuRate = duration > 0 and (cpuDelta / duration) or 0
		memLine = memLine .. format(" | GetAddOnCPUUsage: %.1f ms (%.2f ms/s = %.2f%%)", cpuDelta, cpuRate, cpuRate / 10)
	end

	tinsert(lines, memLine)

	local bRecent = Profiler.GetBlizzardMetric("RecentAverageTime")
	local bSession = Profiler.GetBlizzardMetric("SessionAverageTime")
	local bEnc = Profiler.GetBlizzardMetric("EncounterAverageTime")
	local bPeak = Profiler.GetBlizzardMetric("PeakTime")
	if bRecent ~= nil or bSession ~= nil then
		local over1 = Profiler.GetBlizzardMetric("CountTimeOver1Ms") or 0
		local over5 = Profiler.GetBlizzardMetric("CountTimeOver5Ms") or 0
		local over10 = Profiler.GetBlizzardMetric("CountTimeOver10Ms") or 0
		local over50 = Profiler.GetBlizzardMetric("CountTimeOver50Ms") or 0
		tinsert(lines, format("Blizzard C_AddOnProfiler: session %.3f ms, recent %.3f ms, encounter %.3f ms, peak %.2f ms | session totals >1ms:%d >5ms:%d >10ms:%d >50ms:%d", bSession or 0, bRecent or 0, bEnc or 0, bPeak or 0, over1, over5, over10, over50))
		tinsert(lines, format("Blizzard frames over threshold during this run: >1ms:%d >5ms:%d >10ms:%d >50ms:%d", Profiler.GetBlizzardDelta("CountTimeOver1Ms"), Profiler.GetBlizzardDelta("CountTimeOver5Ms"), Profiler.GetBlizzardDelta("CountTimeOver10Ms"), Profiler.GetBlizzardDelta("CountTimeOver50Ms")))
	end

	tinsert(lines, "")
	tinsert(lines, "States (frames / fps / frame ms / AC lua avg ms / AC lua peak ms / AC CPU% / KB/frame / gc):")
	local stateList = {}
	for _, state in pairs(Profiler.states) do
		tinsert(stateList, state)
	end

	table.sort(stateList, function(a, b) return a.time > b.time end)
	for _, state in ipairs(stateList) do
		local avgMs = state.frames > 0 and (state.time / state.frames * 1000) or 0
		local fps = avgMs > 0 and (1000 / avgMs) or 0
		local luaAvg = state.frames > 0 and (state.lua / state.frames) or 0
		local stateCpu = state.time > 0 and (state.lua / (state.time * 10)) or 0
		local kbFrame = state.frames > 0 and (state.alloc / state.frames) or 0
		tinsert(lines, format("  %-26s %6d %5.0f %6.2f %7.3f %7.2f %5.2f%% %7.1f %4d", state.key, state.frames, fps, avgMs, luaAvg, state.luaWorst, stateCpu, kbFrame, state.gc))
	end

	local entries = {}
	local methods = {}
	for _, stat in ipairs(list) do
		if stat.kind == "entry" then
			tinsert(entries, stat)
		else
			tinsert(methods, stat)
		end
	end

	local colHeader = "  Label                                    Calls   Calls/s   Total ms   Self ms    Self/s   Avg ms Peak ms  Self%   Self KB    KB/s"
	tinsert(lines, "")
	tinsert(lines, format("Entry points (* = OnUpdate/OnEvent/Ticker/Hook/After, %d total, sorted by Self ms):", #entries))
	tinsert(lines, colHeader)
	for i = 1, math.min(Profiler.reportMaxMethods, #entries) do
		tinsert(lines, Profiler.FormatStatRow(entries[i], duration, selfSum))
	end

	tinsert(lines, "")
	tinsert(lines, format("Methods (%d measured, top %d by Self ms):", #methods, math.min(Profiler.reportMaxMethods, #methods)))
	tinsert(lines, colHeader)
	for i = 1, math.min(Profiler.reportMaxMethods, #methods) do
		tinsert(lines, Profiler.FormatStatRow(methods[i], duration, selfSum))
	end

	local byTotal = Profiler.GetSorted("total")
	tinsert(lines, "")
	tinsert(lines, format("Top %d by Total (inclusive) ms:", math.min(Profiler.reportMaxTotal, #byTotal)))
	tinsert(lines, colHeader)
	for i = 1, math.min(Profiler.reportMaxTotal, #byTotal) do
		tinsert(lines, Profiler.FormatStatRow(byTotal[i], duration, selfSum))
	end

	local byCalls = Profiler.GetSorted("calls")
	tinsert(lines, "")
	tinsert(lines, format("Top %d by Call count:", math.min(Profiler.reportMaxCalls, #byCalls)))
	tinsert(lines, colHeader)
	for i = 1, math.min(Profiler.reportMaxCalls, #byCalls) do
		tinsert(lines, Profiler.FormatStatRow(byCalls[i], duration, selfSum))
	end

	local byKb = Profiler.GetSorted("kb")
	tinsert(lines, "")
	tinsert(lines, format("Top %d by allocated memory (Self KB, excludes calls during which a GC step ran):", math.min(Profiler.reportMaxTotal, #byKb)))
	tinsert(lines, colHeader)
	for i = 1, math.min(Profiler.reportMaxTotal, #byKb) do
		if (byKb[i].kb or 0) <= 0 then break end
		tinsert(lines, Profiler.FormatStatRow(byKb[i], duration, selfSum))
	end

	Profiler.SpikeLines(lines)
	if #Profiler.worstFrames > 0 then
		tinsert(lines, "")
		tinsert(lines, format("Worst AC Lua frames (top %d): time | state | frame ms | AC lua ms | mem | top self ms", #Profiler.worstFrames))
		for _, entry in ipairs(Profiler.worstFrames) do
			tinsert(lines, format("  %6.1fs %-26s %6.1fms  lua %6.2fms  %-9s  %s", entry.at, entry.key, entry.ms, entry.lua, entry.gc or "", entry.top ~= "" and entry.top or "-"))
		end
	end

	Profiler.LoadTraceLines(lines)
	tinsert(lines, "")
	tinsert(lines, "AzerothCompendium settings:")
	Profiler.SettingsLines(lines)
	Profiler.internal = false

	return table.concat(lines, "\n"), lines
end

function Profiler.RestorePosition(window, key)
	window.positionKey = key
	local saved = type(ACOTAB) == "table" and type(ACOTAB["PROFILERPOS"]) == "table" and ACOTAB["PROFILERPOS"][key]
	if type(saved) ~= "table" or saved[1] == nil then return end
	window:ClearAllPoints()
	window:SetPoint(saved[1], UIParent, saved[2], saved[3], saved[4])
end

function Profiler.SavePosition(window)
	if type(ACOTAB) ~= "table" or window.positionKey == nil then return end
	local point, _, relativePoint, x, y = window:GetPoint(1)
	if point == nil then return end
	ACOTAB["PROFILERPOS"] = type(ACOTAB["PROFILERPOS"]) == "table" and ACOTAB["PROFILERPOS"] or {}
	local saved = ACOTAB["PROFILERPOS"][window.positionKey]
	if saved and saved[1] == point and saved[2] == relativePoint and saved[3] == x and saved[4] == y then return end
	ACOTAB["PROFILERPOS"][window.positionKey] = {point, relativePoint, x, y}
end

Profiler.columns = {
	{key = "label", title = "Function", width = 230, justify = "LEFT"},
	{key = "calls", title = "Calls", width = 54},
	{key = "total", title = "Total ms", width = 64},
	{key = "self", title = "Self ms", width = 64},
	{key = "avg", title = "Avg ms", width = 56},
	{key = "peak", title = "Peak ms", width = 56},
	{key = "pct", title = "Self %", width = 50},
}

function Profiler.CreateButton(parent, label, width, onClick)
	local button = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
	button:SetSize(width, 22)
	button:SetText(label)
	button:SetScript("OnClick", onClick)

	return button
end

function Profiler.CreateRow(parent, index)
	local row = CreateFrame("Frame", nil, parent)
	row:SetHeight(Profiler.rowHeight)
	row:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, -Profiler.rowsTop - (index - 1) * Profiler.rowHeight)
	row:SetPoint("RIGHT", parent, "RIGHT", 0, 0)
	if index % 2 == 0 then
		row.bg = row:CreateTexture(nil, "BACKGROUND")
		row.bg:SetAllPoints()
		row.bg:SetColorTexture(1, 1, 1, 0.05)
	end

	row.bar = row:CreateTexture(nil, "BORDER")
	row.bar:SetPoint("TOPLEFT", row, "TOPLEFT", 0, -1)
	row.bar:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", 0, 1)
	row.bar:SetWidth(1)

	row.cells = {}
	local x = 0
	for i, column in ipairs(Profiler.columns) do
		local cell = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
		cell:SetPoint("LEFT", row, "LEFT", x + 2, 0)
		cell:SetWidth(column.width - 4)
		cell:SetJustifyH(column.justify or "RIGHT")
		cell:SetWordWrap(false)
		row.cells[i] = cell
		x = x + column.width
	end

	return row
end

function Profiler.GetFrameColor(total)
	if total < 1 then return 0.25, 0.8, 0.25 end
	if total < 5 then return 1, 0.82, 0 end
	if total < Profiler.budget then return 1, 0.5, 0 end

	return 1, 0.15, 0.15
end

function Profiler.GetGraphScale()
	local highest = 0
	for age = 0, Profiler.historyCount - 1 do
		local entry = Profiler.GetHistory(age)
		if entry ~= nil and entry.total > highest then highest = entry.total end
	end

	for _, scale in ipairs(Profiler.graphScales) do
		if highest <= scale then return scale end
	end

	return Profiler.graphScales[#Profiler.graphScales]
end

function Profiler.GetHoverIndex(graph)
	local left = graph:GetLeft()
	if left == nil then return nil end
	local x = GetCursorPosition() / graph:GetEffectiveScale() - left
	local index = math.floor(x / Profiler.barWidth) + 1
	if index < 1 or index > Profiler.historySize then return nil end

	return index
end

function Profiler.UpdateGraphHover(graph)
	if not graph.hovering then return end
	local index = Profiler.GetHoverIndex(graph)
	graph.hoverIndex = index
	if index == nil then return end
	local age = Profiler.historySize - index
	local entry = Profiler.GetHistory(age)
	graph.highlight:ClearAllPoints()
	graph.highlight:SetPoint("TOPLEFT", graph, "TOPLEFT", (index - 1) * Profiler.barWidth, 0)
	graph.highlight:SetPoint("BOTTOMLEFT", graph, "BOTTOMLEFT", (index - 1) * Profiler.barWidth, 0)
	graph.highlight:Show()
	GameTooltip:SetOwner(graph, "ANCHOR_CURSOR")
	GameTooltip:ClearLines()
	if entry == nil then
		GameTooltip:AddLine("No data")
	else
		local r, g, b = Profiler.GetFrameColor(entry.total)
		GameTooltip:AddLine(format("%s ms in this frame", Profiler.FormatMs(entry.total)), r, g, b)
		GameTooltip:AddLine(age == 0 and "newest frame" or format("%d frames ago", age), 0.6, 0.6, 0.6)
		for _, item in ipairs(entry.top) do
			GameTooltip:AddDoubleLine(item[1], Profiler.FormatMs(item[2]) .. " ms self", 1, 1, 1, 1, 0.82, 0)
		end
	end

	GameTooltip:Show()
end

function Profiler.OnGraphUpdate(graph)
	if graph.hovering and Profiler.GetHoverIndex(graph) ~= graph.hoverIndex then Profiler.UpdateGraphHover(graph) end
end

function Profiler.CreateGraph(parent)
	local graph = CreateFrame("Frame", nil, parent)
	graph:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, -Profiler.graphTop)
	graph:SetSize(Profiler.historySize * Profiler.barWidth, Profiler.graphHeight)
	graph.bg = graph:CreateTexture(nil, "BACKGROUND")
	graph.bg:SetAllPoints()
	graph.bg:SetColorTexture(0, 0, 0, 0.45)
	graph.bars = {}
	for i = 1, Profiler.historySize do
		local bar = graph:CreateTexture(nil, "ARTWORK")
		bar:SetWidth(Profiler.barWidth - 1)
		bar:SetPoint("BOTTOMLEFT", graph, "BOTTOMLEFT", (i - 1) * Profiler.barWidth, 0)
		bar:Hide()
		graph.bars[i] = bar
	end

	graph.budget = graph:CreateTexture(nil, "OVERLAY")
	graph.budget:SetHeight(1)
	graph.budget:SetColorTexture(1, 0.15, 0.15, 0.7)
	graph.budget:SetPoint("LEFT", graph, "LEFT", 0, 0)
	graph.budget:SetPoint("RIGHT", graph, "RIGHT", 0, 0)
	graph.budgetText = graph:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
	graph.budgetText:SetPoint("BOTTOMLEFT", graph.budget, "TOPLEFT", 2, 1)
	graph.budgetText:SetText("60 FPS budget")
	graph.scaleText = graph:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	graph.scaleText:SetPoint("TOPRIGHT", graph, "TOPRIGHT", -3, -3)
	graph.hint = graph:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
	graph.hint:SetPoint("TOPLEFT", graph, "TOPLEFT", 3, -3)
	graph.hint:SetText("ms per frame (newest right), hover a bar for details")
	graph.highlight = graph:CreateTexture(nil, "OVERLAY")
	graph.highlight:SetWidth(Profiler.barWidth)
	graph.highlight:SetPoint("TOP", graph, "TOP", 0, 0)
	graph.highlight:SetPoint("BOTTOM", graph, "BOTTOM", 0, 0)
	graph.highlight:SetColorTexture(1, 1, 1, 0.25)
	graph.highlight:Hide()
	graph:EnableMouse(true)
	graph:SetScript("OnEnter", function(self) self.hovering = true end)
	graph:SetScript("OnUpdate", Profiler.OnGraphUpdate)
	graph:SetScript("OnLeave", function(self)
		self.hovering = false
		self.hoverIndex = nil
		self.highlight:Hide()
		if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
	end)

	return graph
end

function Profiler.RefreshGraph()
	local window = Profiler.window
	if window == nil or not window:IsShown() then return end
	local graph = window.graph
	local scale = Profiler.GetGraphScale()
	graph.scaleText:SetText(format("scale %s ms", scale))
	local size = Profiler.historySize
	for i, bar in ipairs(graph.bars) do
		local entry = Profiler.GetHistory(size - i)
		if entry == nil then
			bar:Hide()
		else
			bar:SetHeight(math.max(1, math.min(entry.total / scale, 1) * Profiler.graphHeight))
			bar:SetColorTexture(Profiler.GetFrameColor(entry.total))
			bar:Show()
		end
	end

	if Profiler.budget <= scale then
		graph.budget:SetPoint("LEFT", graph, "BOTTOMLEFT", 0, Profiler.budget / scale * Profiler.graphHeight)
		graph.budget:SetPoint("RIGHT", graph, "BOTTOMRIGHT", 0, Profiler.budget / scale * Profiler.graphHeight)
		graph.budget:Show()
		graph.budgetText:Show()
	else
		graph.budget:Hide()
		graph.budgetText:Hide()
	end

	Profiler.UpdateGraphHover(graph)
end

function Profiler.ShowReportText(text)
	Profiler.internal = true
	local window = Profiler.reportWindow
	if window == nil then
		window = AzerothCompendium:CreateUIWindow({
			name = "AzerothCompendiumProfilerReport",
			width = 740,
			height = 500,
			title = "AzerothCompendium Profiler Report",
			resizable = false,
		})
		window:ClearAllPoints()
		window:SetPoint("CENTER")
		window:SetFrameStrata("DIALOG")
		local content = window.content
		content:SetWidth(math.max(window.contentWidth or 0, 680))
		local selectBtn = Profiler.CreateButton(content, "Select All", 90, function()
			window.edit:SetFocus()
			window.edit:HighlightText()
		end)
		selectBtn:SetPoint("TOPLEFT", content, "TOPLEFT", 0, -4)
		local hint = content:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
		hint:SetPoint("LEFT", selectBtn, "RIGHT", 8, 0)
		hint:SetText("Press Ctrl+C to copy (also saved to ACOTAB.PROFILEREPORT after /reload)")
		window.edit = CreateFrame("EditBox", nil, content)
		window.edit:SetMultiLine(true)
		window.edit:SetAutoFocus(false)
		window.edit:SetFontObject(ChatFontNormal)
		window.edit:SetPoint("TOPLEFT", content, "TOPLEFT", 0, -32)
		window.edit:SetWidth(680)
		window.edit:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
		window.edit:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
		window:HookScript("OnHide", Profiler.SavePosition)
		Profiler.RestorePosition(window, "report")
		Profiler.reportWindow = window
	end

	window.edit:SetText(text)
	window.edit:SetCursorPosition(0)
	local _, lineCount = text:gsub("\n", "")
	window.content:SetHeight(50 + (lineCount + 2) * 15)
	window.edit:SetHeight((lineCount + 2) * 15)
	window:Show()
	if window.UpdateScroll ~= nil then window:UpdateScroll() end
	window.edit:SetFocus()
	window.edit:HighlightText()
	Profiler.internal = false
end

function Profiler.CreateUI()
	if Profiler.window ~= nil then return Profiler.window end
	Profiler.internal = true
	local window = AzerothCompendium:CreateUIWindow({
		name = "AzerothCompendiumProfiler",
		width = 660,
		height = 610,
		title = "AzerothCompendium Profiler",
		resizable = false,
	})
	window:ClearAllPoints()
	window:SetPoint("CENTER")
	window:SetFrameStrata("DIALOG")
	local content = window.content
	content:SetWidth(math.max(window.contentWidth or 0, 576))
	window.toggle = Profiler.CreateButton(content, "Start", 90, function()
		if Profiler.active then
			Profiler.Stop()
		else
			Profiler.Start()
		end
	end)
	window.toggle:SetPoint("TOPLEFT", content, "TOPLEFT", 0, -4)
	window.reset = Profiler.CreateButton(content, "Reset", 90, Profiler.Reset)
	window.reset:SetPoint("LEFT", window.toggle, "RIGHT", 6, 0)
	window.report = Profiler.CreateButton(content, "Copy Report", 110, function() AzerothCompendium:ShowProfilerReport() end)
	window.report:SetPoint("LEFT", window.reset, "RIGHT", 6, 0)
	window.summary = content:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	window.summary:SetPoint("TOPLEFT", content, "TOPLEFT", 0, -32)
	window.summary:SetPoint("RIGHT", content, "RIGHT", 0, 0)
	window.summary:SetJustifyH("LEFT")
	window.summary:SetSpacing(2)
	window.graph = Profiler.CreateGraph(content)
	window.headers = {}
	local x = 0
	for _, column in ipairs(Profiler.columns) do
		local header = CreateFrame("Button", nil, content)
		header:SetSize(column.width, 18)
		header:SetPoint("TOPLEFT", content, "TOPLEFT", x, -Profiler.headerTop)
		header.text = header:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
		header.text:SetPoint("LEFT", 2, 0)
		header.text:SetPoint("RIGHT", -2, 0)
		header.text:SetJustifyH(column.justify or "RIGHT")
		header.column = column
		header:SetScript("OnClick", function()
			Profiler.sortKey = column.key == "pct" and "self" or column.key
			Profiler.Refresh()
		end)
		tinsert(window.headers, header)
		x = x + column.width
	end

	window.rows = {}
	for i = 1, Profiler.maxRows do
		window.rows[i] = Profiler.CreateRow(content, i)
	end

	content:SetHeight(Profiler.rowsTop + Profiler.maxRows * Profiler.rowHeight + 8)
	local elapsed = 0
	local graphElapsed = 0
	window:HookScript("OnUpdate", function(_, delta)
		graphElapsed = graphElapsed + delta
		if graphElapsed >= Profiler.graphInterval then
			graphElapsed = 0
			if Profiler.active then Profiler.RefreshGraph() end
		end

		elapsed = elapsed + delta
		if elapsed < Profiler.refreshInterval then return end
		elapsed = 0
		Profiler.SavePosition(window)
		Profiler.Refresh()
	end)
	window:HookScript("OnShow", function()
		if window.UpdateScroll ~= nil then window:UpdateScroll() end
		Profiler.Refresh()
	end)
	window:HookScript("OnHide", Profiler.SavePosition)
	Profiler.RestorePosition(window, "main")
	Profiler.window = window
	Profiler.internal = false

	return window
end

function Profiler.Refresh()
	local window = Profiler.window
	if window == nil or not window:IsShown() then return end
	Profiler.internal = true
	window.toggle:SetText(Profiler.active and "Stop" or "Start")
	local duration = Profiler.GetDuration()
	local list, sum = Profiler.GetSorted()
	local frames = Profiler.frames
	local msPerSec = duration > 0 and (sum / duration) or 0
	local lines = {}
	tinsert(lines, format("%s  |  %.1f s  |  %d frames  |  %s ms (%s ms/s = ~%.2f%% CPU)", Profiler.active and "|cff40ff40Running|r" or "|cffff6060Stopped|r", duration, frames, Profiler.FormatMs(sum), Profiler.FormatMs(msPerSec), msPerSec / 10))
	tinsert(lines, format("Per frame: avg %s ms, peak %s ms  |  |cffffd100yellow|r = entry (OnUpdate/event/hook), white = method", Profiler.FormatMs(frames > 0 and Profiler.frameSum / frames or 0), Profiler.FormatMs(Profiler.framePeak)))
	local recent = Profiler.GetBlizzardMetric("RecentAverageTime")
	local peak = Profiler.GetBlizzardMetric("PeakTime")
	if recent ~= nil then
		tinsert(lines, format("Blizzard C_AddOnProfiler: recent avg %s ms/frame, peak %s ms (includes libs/unwrapped)", Profiler.FormatMs(recent), Profiler.FormatMs(peak or 0)))
	else
		tinsert(lines, "Total ms includes nested calls, Self ms excludes them. Click a column to sort.")
	end

	window.summary:SetText(table.concat(lines, "\n"))
	for _, header in ipairs(window.headers) do
		local key = header.column.key
		local active = Profiler.sortKey == key or (key == "pct" and Profiler.sortKey == "self")
		header.text:SetText(active and ("|cffffffff" .. header.column.title .. "|r") or header.column.title)
	end

	local maxSelf = 0
	for _, stat in ipairs(list) do
		if stat.self > maxSelf then maxSelf = stat.self end
	end

	local rowWidth = window.rows[1]:GetWidth()
	if rowWidth == nil or rowWidth <= 0 then rowWidth = 576 end
	for i, row in ipairs(window.rows) do
		local stat = list[i]
		if stat == nil then
			row:Hide()
		else
			row:Show()
			local cells = row.cells
			cells[1]:SetText(stat.label)
			local share = maxSelf > 0 and stat.self / maxSelf or 0
			row.bar:SetWidth(math.max(1, rowWidth * share))
			if stat.kind == "entry" then
				cells[1]:SetTextColor(1, 0.82, 0)
				row.bar:SetColorTexture(1, 0.82, 0, 0.22)
			else
				cells[1]:SetTextColor(1, 1, 1)
				row.bar:SetColorTexture(0.4, 0.7, 1, 0.22)
			end

			cells[2]:SetText(stat.calls)
			cells[3]:SetText(Profiler.FormatMs(stat.total))
			cells[4]:SetText(Profiler.FormatMs(stat.self))
			cells[5]:SetText(Profiler.FormatMs(stat.total / stat.calls))
			cells[6]:SetText(Profiler.FormatMs(stat.peak))
			cells[7]:SetText(format("%.1f", sum > 0 and stat.self / sum * 100 or 0))
		end
	end

	Profiler.RefreshGraph()
	Profiler.internal = false
end

function AzerothCompendium:ShowProfilerReport()
	local text, lines = Profiler.BuildReport()
	if type(ACOTAB) == "table" then ACOTAB["PROFILEREPORT"] = lines end
	Profiler.ShowReportText(text)
end

function AzerothCompendium:StartProfiler()
	Profiler.Reset()
	Profiler.Start()
	AzerothCompendium:INFO("Profiler started. Use /ac profile stop to finish and copy the report.")
end

function AzerothCompendium:StopProfiler()
	Profiler.Stop()
	AzerothCompendium:ShowProfilerReport()
end

function AzerothCompendium:ResetProfiler()
	Profiler.Reset()
	AzerothCompendium:INFO("Profiler reset.")
end

function AzerothCompendium:ToggleProfiler()
	local window = Profiler.CreateUI()
	if window:IsShown() then
		window:Hide()
	else
		window:Show()
	end
end

Profiler.autoFrame = CreateFrame("Frame")
Profiler.autoFrame:RegisterEvent("ADDON_LOADED")
Profiler.autoFrame:RegisterEvent("PLAYER_LOGIN")
Profiler.autoFrame:SetScript("OnEvent", function(sel, event, loadedName)
	if event == "ADDON_LOADED" then
		if loadedName ~= addonName then return end
		sel:UnregisterEvent("ADDON_LOADED")
		if type(ACOTAB) == "table" and ACOTAB["PROFILERACTIVE"] == true then
			Profiler.autoStarted = true
			Profiler.Start()
		else
			Profiler.UntraceFrames()
		end
	elseif event == "PLAYER_LOGIN" then
		sel:UnregisterEvent("PLAYER_LOGIN")
		if Profiler.autoStarted then
			Profiler.autoStarted = nil
			AzerothCompendium:INFO("Profiler auto-started after reload. Use /ac profile stop to finish and copy the report.")
		end
	end
end)
