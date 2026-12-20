local _, AzerothCompendium = ...
if AzerothCompendium.LoadMark then AzerothCompendium.LoadMark("code start") end
AzerothCompendium:SetupProfiler({
	title = "AzerothCompendium",
	prefix = "AC",
	command = "/ac profile",
	db = function()
		ACOTAB = ACOTAB or {}

		return ACOTAB
	end,
	headerInfo = function()
		local flavor = AzerothCompendium.GetFlavor and AzerothCompendium:GetFlavor() or "?"
		local design = AzerothCompendium.GetDesign and AzerothCompendium:GetDesign() or "?"

		return "Flavor: " .. tostring(flavor) .. " | Design: " .. tostring(design)
	end,
	stateFlags = function(flags)
		local main = _G["AzerothCompendiumFrame"]
		if main ~= nil and main:IsShown() then tinsert(flags, 1, "AC") end
		for _, entry in ipairs({{"QuestWidget", "QW"}, {"DungeonTracker", "DT"}, {"DungeonMapWidget", "MW"}}) do
			local module = AzerothCompendium[entry[1]]
			if module ~= nil and module.frame ~= nil and module.frame:IsShown() then tinsert(flags, entry[2]) end
		end
	end,
	settingsLines = function(lines)
		if type(ACOTABPC) ~= "table" then return end
		local pc = {}
		for _, key in ipairs({"SPOILERFREE", "CONTINENT", "QUESTVIEW", "ONLYRELEVANT", "HIDECOMPLETED", "QUESTWIDGETDUNGEON", "QUESTWIDGETSCOPE"}) do
			if ACOTABPC[key] ~= nil then tinsert(pc, key .. "=" .. tostring(ACOTABPC[key])) end
		end

		if #pc > 0 then tinsert(lines, "  PC: " .. table.concat(pc, ", ")) end
	end,
	skipTables = {"PerfCache", "UI", "INSTANCES", "TRASH", "QUESTS", "QUESTREWARDS", "QUESTTAGS", "QUESTINSIDE", "QUESTSTARTINSIDE", "QUESTAFTERINSTANCE", "QUESTCHAINS", "QUESTPREREQUISITES", "QUESTFOLLOWUPS", "QUESTSIDES", "QUESTNAMES", "QUESTGIVERS", "QUESTLEVELS", "QUESTSTARTITEMS", "QUESTREQUIREDITEMS", "QUESTREQUIREDREP", "QUESTCLASSES", "QUESTPROFESSIONS", "QUESTFOREVER", "QUESTOBJECTIVES", "UNAVAILABLEQUESTS", "QUESTLOCATIONOVERRIDES", "QUESTXP", "ATTUNEMENTS", "VENDORS", "VENDORLOCATIONS", "SETS", "COSTS", "PVPSIDES", "WORLDQUESTITEMS", "LIBRARYBOOKS", "INSTANCEMAPS", "INSTANCEMAPPINS", "INSTANCEENTRANCES", "INSTANCEPOS", "MEETINGSTONES", "LOADINGSCREENS", "LOADINGSCREENS_WIDE", "BOSSNAMES", "BOSSRANKS", "BOSSABILITIES", "BOSSABILITYTEXT", "INSTANCECONTINENTS", "RAIDSIZES", "LANGUAGES", "KindTabOrder", "FlavorOrder", "FlavorLabels", "FlavorMaxLevels", "FactionCategoryOrder", "FactionCategoryMaps", "FactionCategoryFactions", "SetCategoryOrder", "CostCurrencyGameIDs", "ItemClassRestrictions", "ItemClassPending", "ItemJunkPending", "ITEMGATEDQUESTS", "HOLIDAYS", "EVENTQUESTS", "HolidayEvents", "BankItems", "PLACEHOLDER_QUEST_PATTERNS", "LayoutEntries", "ModuleTabs", "HeaderSliders", "TrainerSpellsTabSettings", "WidgetLayers", "ContentLayout", "ContentLayoutModern"},
})
