local _, AzerothCompendium = ...
local hooksecurefunc, C_Timer, CreateFrame = AzerothCompendium.TraceEnv("core")
local ADDON = "AzerothCompendium"
local ICON = AzerothCompendium:GetAddonIcon()
AzerothCompendium:SetAddonOutput()
local byType = nil
local preloaded = false
local questsByID = nil
local questSidesByID = nil
local questDataByID = nil

function AzerothCompendium:GetCompendiumTooltipLabel(text, size)
    size = tonumber(size) or 14

    return format("|T%d:%d:%d:0:0|t %s", ICON, size, size, tostring(text or ""))
end

function AzerothCompendium:CreateMenuButton(name, parent)
    local button
    for _, template in ipairs({"MainMenuFrameButtonTemplate", "BigRedThreeSliceButtonTemplate", "GameMenuButtonTemplate", "UIPanelButtonTemplate"}) do
        local ok, frame = pcall(CreateFrame, "Button", name, parent, template)
        if ok and frame ~= nil then
            button = frame
            break
        end
    end

    button = button or CreateFrame("Button", name, parent)
    button:SetNormalFontObject(GameFontHighlight)
    button:SetHighlightFontObject(GameFontHighlight)
    button:SetDisabledFontObject(GameFontDisable)

    return button
end

function AzerothCompendium:IsPlayerMovingSafe()
    if type(IsPlayerMoving) == "function" then
        local moving = IsPlayerMoving()
        if type(issecretvalue) == "function" and issecretvalue(moving) then return false end
        return moving == true
    end

    if type(GetUnitSpeed) == "function" then
        local speed = GetUnitSpeed("player")
        if type(issecretvalue) == "function" and issecretvalue(speed) then return false end
        return type(speed) == "number" and speed > 0
    end

    return false
end

function AzerothCompendium:HasMovementKeySpam(text)
    if type(text) ~= "string" or #text < 3 then return false end
    local lower = string.lower(text)
    return string.find(lower, "www", 1, true) ~= nil or string.find(lower, "aaa", 1, true) ~= nil or string.find(lower, "sss", 1, true) ~= nil or string.find(lower, "ddd", 1, true) ~= nil
end

function AzerothCompendium:HandleSearchMovementGuard(box, userInput)
    if box == nil or not userInput then return false end
    local text = box.GetText and box:GetText() or ""
    if not self:HasMovementKeySpam(text) then return false end
    if box.SetText then box:SetText("") end
    if box.ClearFocus then box:ClearFocus() end
    return true
end

local function IsOpposingQuestSide(side)
    local faction = UnitFactionGroup and UnitFactionGroup("player")

    return side == 1 and faction == "Horde" or side == 2 and faction == "Alliance"
end

local FOREVER_ITEM_MIN = 200000
local FLAVOR_FOREVER = "forever"
local FLAVOR_CLASSIC_ERA = "classic_era"
local ARMOR_MISC = 0
local ARMOR_CLOTH = 1
local ARMOR_LEATHER = 2
local ARMOR_MAIL = 3
local ARMOR_PLATE = 4
local ARMOR_SHIELD = 6
local ARMOR_LIBRAM = 7
local ARMOR_IDOL = 8
local ARMOR_TOTEM = 9
local ALWAYS_USABLE_SLOTS = {
    ["INVTYPE_CLOAK"] = true,
    ["INVTYPE_NECK"] = true,
    ["INVTYPE_FINGER"] = true,
    ["INVTYPE_TRINKET"] = true,
    ["INVTYPE_BAG"] = true,
}

local PROFICIENCY = {
    ["WARRIOR"] = {
        ["armor"] = {
            [ARMOR_CLOTH] = true,
            [ARMOR_LEATHER] = true,
            [ARMOR_MAIL] = true,
            [ARMOR_PLATE] = true,
            [ARMOR_SHIELD] = true
        },
        ["weapon"] = {
            [0] = true,
            [1] = true,
            [2] = true,
            [3] = true,
            [4] = true,
            [5] = true,
            [6] = true,
            [7] = true,
            [8] = true,
            [10] = true,
            [13] = true,
            [15] = true,
            [16] = true,
            [18] = true
        }
    },
    ["PALADIN"] = {
        ["armor"] = {
            [ARMOR_CLOTH] = true,
            [ARMOR_LEATHER] = true,
            [ARMOR_MAIL] = true,
            [ARMOR_PLATE] = true,
            [ARMOR_SHIELD] = true,
            [ARMOR_LIBRAM] = true
        },
        ["weapon"] = {
            [0] = true,
            [1] = true,
            [4] = true,
            [5] = true,
            [6] = true,
            [7] = true,
            [8] = true
        }
    },
    ["HUNTER"] = {
        ["armor"] = {
            [ARMOR_CLOTH] = true,
            [ARMOR_LEATHER] = true,
            [ARMOR_MAIL] = true
        },
        ["weapon"] = {
            [0] = true,
            [1] = true,
            [2] = true,
            [3] = true,
            [6] = true,
            [7] = true,
            [8] = true,
            [10] = true,
            [13] = true,
            [15] = true,
            [16] = true,
            [18] = true
        }
    },
    ["ROGUE"] = {
        ["armor"] = {
            [ARMOR_CLOTH] = true,
            [ARMOR_LEATHER] = true
        },
        ["weapon"] = {
            [0] = true,
            [2] = true,
            [3] = true,
            [4] = true,
            [7] = true,
            [13] = true,
            [15] = true,
            [16] = true,
            [18] = true
        }
    },
    ["PRIEST"] = {
        ["armor"] = {
            [ARMOR_CLOTH] = true
        },
        ["weapon"] = {
            [4] = true,
            [10] = true,
            [15] = true,
            [19] = true
        }
    },
    ["SHAMAN"] = {
        ["armor"] = {
            [ARMOR_CLOTH] = true,
            [ARMOR_LEATHER] = true,
            [ARMOR_MAIL] = true,
            [ARMOR_SHIELD] = true,
            [ARMOR_TOTEM] = true
        },
        ["weapon"] = {
            [0] = true,
            [1] = true,
            [4] = true,
            [5] = true,
            [10] = true,
            [13] = true,
            [15] = true
        }
    },
    ["MAGE"] = {
        ["armor"] = {
            [ARMOR_CLOTH] = true
        },
        ["weapon"] = {
            [7] = true,
            [10] = true,
            [15] = true,
            [19] = true
        }
    },
    ["WARLOCK"] = {
        ["armor"] = {
            [ARMOR_CLOTH] = true
        },
        ["weapon"] = {
            [7] = true,
            [10] = true,
            [15] = true,
            [19] = true
        }
    },
    ["DEATHKNIGHT"] = {
        ["armor"] = {
            [ARMOR_CLOTH] = true,
            [ARMOR_LEATHER] = true,
            [ARMOR_MAIL] = true,
            [ARMOR_PLATE] = true
        },
        ["weapon"] = {
            [0] = true,
            [1] = true,
            [4] = true,
            [5] = true,
            [6] = true,
            [7] = true,
            [8] = true
        }
    },
    ["MONK"] = {
        ["armor"] = {
            [ARMOR_CLOTH] = true,
            [ARMOR_LEATHER] = true
        },
        ["weapon"] = {
            [0] = true,
            [4] = true,
            [6] = true,
            [7] = true,
            [10] = true,
            [13] = true
        }
    },
    ["DRUID"] = {
        ["armor"] = {
            [ARMOR_CLOTH] = true,
            [ARMOR_LEATHER] = true,
            [ARMOR_IDOL] = true
        },
        ["weapon"] = {
            [4] = true,
            [5] = true,
            [6] = true,
            [10] = true,
            [13] = true,
            [15] = true
        }
    },
}

AzerothCompendium.PerfCache = {
    clientLocale = GetLocale(),
    interface = select(4, GetBuildInfo()),
    junk = {},
    junkRevision = 0,
    junkProbeTime = 0,
    junkProbeCount = 0,
    junkDeferred = {},
    junkDeferredSet = {},
    junkDeferredPending = false,
    junkListeners = {},
    itemNames = {},
    atlas = {},
    questDiffLevel = {},
    qCompleted = {},
    qActive = {},
    qReady = {},
    questStatusTime = 0,
    questCompletedTime = 0,
}
do
    local c = AzerothCompendium.PerfCache
    local iface = c.interface
    c.isClassicEraClient = type(iface) == "number" and iface < 16000
    c.isTBCClient = type(iface) == "number" and iface >= 20000 and iface < 30000
    if type(iface) == "number" then
        if iface >= 20000 and iface < 30000 then
            c.expansionClientFlavor = "tbc"
        elseif iface >= 30000 and iface < 40000 then
            c.expansionClientFlavor = "wrath"
        elseif iface >= 40000 and iface < 50000 then
            c.expansionClientFlavor = "cata"
        elseif iface >= 50000 and iface < 60000 then
            c.expansionClientFlavor = "mists"
        end
    end

    local origAtlasExists = AzerothCompendium.AtlasExists
    if type(origAtlasExists) == "function" then
        function AzerothCompendium:AtlasExists(atlas)
            if type(atlas) ~= "string" or atlas == "" then return false end
            local cached = c.atlas[atlas]
            if cached ~= nil then return cached end
            local result = origAtlasExists(self, atlas) == true
            c.atlas[atlas] = result
            return result
        end
    end
end

function AzerothCompendium:GetConfig(key, value)
    if ACOTAB == nil then ACOTAB = {} end
    local current = ACOTAB[key]
    if current == nil then
        ACOTAB[key] = value
        return value
    end

    return current
end

function AzerothCompendium:SetConfig(key, value)
    if ACOTAB == nil then ACOTAB = {} end
    AzerothCompendium:SV(ACOTAB, key, value)
end

AzerothCompendium.LANGUAGES = {{"English", "enUS"}, {"Deutsch", "deDE"}, {"Español (España)", "esES"}, {"Español (México)", "esMX"}, {"Français", "frFR"}, {"Italiano", "itIT"}, {"한국어", "koKR"}, {"Polski", "plPL"}, {"Português (Brasil)", "ptBR"}, {"Русский", "ruRU"}, {"Türkçe", "trTR"}, {"Українська", "ukUA"}, {"简体中文", "zhCN"}, {"繁體中文", "zhTW"}}
local LANGUAGE_NAMES = {}
for _, info in ipairs(AzerothCompendium.LANGUAGES) do
    LANGUAGE_NAMES[info[2]] = info[1]
end

function AzerothCompendium:GetLanguage()
    local lang = type(ACOTAB) == "table" and ACOTAB["LANGUAGE"] or nil
    if lang ~= nil and LANGUAGE_NAMES[lang] ~= nil then return lang end

    return AzerothCompendium.PerfCache.clientLocale
end

function AzerothCompendium:GetLanguageName()
    local lang = AzerothCompendium:GetLanguage()

    return LANGUAGE_NAMES[lang] or lang
end

local languageCallbacks = {}
function AzerothCompendium:OnLanguage(callback)
    tinsert(languageCallbacks, callback)
    callback()
end

function AzerothCompendium:SetLanguage(lang)
    if LANGUAGE_NAMES[lang] == nil or lang == AzerothCompendium:GetLanguage() then return end
    ACOTAB = ACOTAB or {}
    if lang == GetLocale() then
        ACOTAB["LANGUAGE"] = nil
    else
        ACOTAB["LANGUAGE"] = lang
    end

    for _, callback in ipairs(languageCallbacks) do
        callback()
    end

    if AzerothCompendium.WhatsNew and AzerothCompendium.WhatsNew.RefreshLanguage then AzerothCompendium.WhatsNew:RefreshLanguage() end
    if AzerothCompendium.RefreshCompendium then AzerothCompendium:RefreshCompendium() end
end

local LibTrans = AzerothCompendium.Trans
function AzerothCompendium:Trans(key, lang, ...)
    return LibTrans(self, key, lang or AzerothCompendium:GetLanguage(), ...)
end

function AzerothCompendium:GetChatLanguage()
    local lang = self:GetConfig("DUNGEONTRACKER_CHATLANG", "enUS")
    if type(lang) == "string" and lang ~= "" then return lang end

    return "enUS"
end

function AzerothCompendium:SetChatLanguage(value)
    if type(value) ~= "string" or value == "" then value = "enUS" end
    self:SV(ACOTAB, "DUNGEONTRACKER_CHATLANG", value)
    if self.DungeonTracker and self.DungeonTracker.RefreshPostPrompt then self.DungeonTracker:RefreshPostPrompt() end
    if self.Abilities and self.Abilities.RefreshAll then self.Abilities:RefreshAll() end
end

function AzerothCompendium:SetClassFilter(value)
    AzerothCompendium:SetConfig("CLASSFILTER", value == true)
    if AzerothCompendium.SyncCompendiumClassFilter then AzerothCompendium:SyncCompendiumClassFilter() end
    if AzerothCompendium.RefreshCompendium then AzerothCompendium:RefreshCompendium() end
end

function AzerothCompendium:MarkLootSeen(link)
    local itemID = tonumber(strmatch(link or "", "item:(%d+)"))
    if itemID == nil then return end
    ACOTAB = ACOTAB or {}
    ACOTAB.SEENLOOT = ACOTAB.SEENLOOT or {}
    ACOTAB.SEENLOOT[itemID] = true
end

function AzerothCompendium:MarkUnitSeen(unit)
    local guid = unit and UnitGUID and UnitGUID(unit)
    if type(guid) ~= "string" or (AzerothCompendium.IsSecret and AzerothCompendium:IsSecret(guid)) then return end
    local unitType, _, _, _, _, npcID = strsplit("-", guid)
    if unitType ~= "Creature" and unitType ~= "Vehicle" then return end
    self:MarkNpcSeen(npcID)
end

function AzerothCompendium:GetOwnDrops()
    ACOTAB = ACOTAB or {}
    ACOTAB.OWNDROPS = ACOTAB.OWNDROPS or {}
    local own = ACOTAB.OWNDROPS
    own.kills = own.kills or {}
    own.drops = own.drops or {}

    return own
end

function AzerothCompendium:RecordOwnKill(npcID)
    npcID = tonumber(npcID)
    if npcID == nil then return end
    local own = self:GetOwnDrops()
    own.kills[npcID] = (own.kills[npcID] or 0) + 1
end

function AzerothCompendium:RecordOwnDrop(npcID, itemID)
    npcID, itemID = tonumber(npcID), tonumber(itemID)
    if npcID == nil or itemID == nil then return end
    local own = self:GetOwnDrops()
    own.drops[npcID] = own.drops[npcID] or {}
    own.drops[npcID][itemID] = (own.drops[npcID][itemID] or 0) + 1
end

function AzerothCompendium:GetOwnDropChance(boss, itemID)
    if type(boss) ~= "table" or type(boss.npcs) ~= "table" or itemID == nil then return nil end
    local own = self:GetOwnDrops()
    local kills, drops = 0, 0
    for _, npcID in ipairs(boss.npcs) do
        kills = max(kills, own.kills[npcID] or 0)
        drops = drops + (own.drops[npcID] and own.drops[npcID][itemID] or 0)
    end

    if kills == 0 then return nil end

    return min(100, drops / kills * 100)
end

function AzerothCompendium:MarkNpcSeen(npcID)
    npcID = tonumber(npcID)
    if npcID == nil then return end
    ACOTAB = ACOTAB or {}
    ACOTAB.SEENNPCS = ACOTAB.SEENNPCS or {}
    if ACOTAB.SEENNPCS[npcID] then return end
    ACOTAB.SEENNPCS[npcID] = true
    if type(ACOTABPC) ~= "table" or ACOTABPC.SPOILERFREE ~= true or self.seenRefreshPending or C_Timer == nil then return end
    self.seenRefreshPending = true
    C_Timer.After(1, function()
        AzerothCompendium.seenRefreshPending = nil
        if AzerothCompendium.RefreshCompendium then AzerothCompendium:RefreshCompendium() end
        if AzerothCompendium.DungeonTracker and AzerothCompendium.DungeonTracker.Refresh then AzerothCompendium.DungeonTracker:Refresh() end
    end)
end

function AzerothCompendium:IsBossFound(boss)
    if boss == nil or boss.trash or boss.all or type(boss.npcs) ~= "table" or #boss.npcs == 0 then return true end
    local seen = type(ACOTAB) == "table" and ACOTAB.SEENNPCS
    if type(seen) ~= "table" then return false end
    for _, npcID in ipairs(boss.npcs) do
        if seen[npcID] then return true end
    end
    return false
end

function AzerothCompendium:IsLootSeen(itemID)
    return type(ACOTAB) == "table" and type(ACOTAB.SEENLOOT) == "table" and ACOTAB.SEENLOOT[itemID] == true
end

function AzerothCompendium:MarkQuestSeen(questID)
    questID = tonumber(questID)
    if questID == nil or questID <= 0 then return end
    ACOTAB = ACOTAB or {}
    ACOTAB.SEENQUESTS = ACOTAB.SEENQUESTS or {}
    for _, id in ipairs(self:GetQuestVariants(questID)) do
        ACOTAB.SEENQUESTS[id] = true
    end
    ACOTAB.SEENQUESTS[questID] = true
end

function AzerothCompendium:IsQuestKnown(questID)
    if self:IsQuestCompleted(questID) or self:IsQuestActive(questID) then return true end
    local seen = type(ACOTAB) == "table" and ACOTAB.SEENQUESTS
    if type(seen) ~= "table" then return false end
    for _, id in ipairs(self:GetQuestVariants(questID)) do
        if seen[id] then return true end
    end
    return seen[questID] == true
end

function AzerothCompendium:MarkLootMessageSeen(message)
    if type(message) ~= "string" then return end
    if self.lootPatterns == nil then
        self.lootPatterns = {}
        for _, key in ipairs({"LOOT_ITEM", "LOOT_ITEM_MULTIPLE", "LOOT_ITEM_SELF", "LOOT_ITEM_SELF_MULTIPLE"}) do
            local text = _G[key]
            if type(text) == "string" then
                text = gsub(text, "%%%d?%$?[sd]", "\001")
                text = gsub(text, "([%(%)%.%[%]%*%+%-%?%^%$%%])", "%%%1")
                text = gsub(text, "\001", ".+")
                tinsert(self.lootPatterns, "^" .. text .. "$")
            end
        end
    end

    for _, pattern in ipairs(self.lootPatterns) do
        if strfind(message, pattern) then
            for link in gmatch(message, "|Hitem:[^|]+|h") do
                self:MarkLootSeen(link)
            end
            return
        end
    end
end

function AzerothCompendium:IsClassicEraClient()
    return AzerothCompendium.PerfCache.isClassicEraClient
end

function AzerothCompendium:IsTBCClient()
    return AzerothCompendium.PerfCache.isTBCClient
end

function AzerothCompendium:GetExpansionClientFlavor()
    return AzerothCompendium.PerfCache.expansionClientFlavor
end

function AzerothCompendium:IsFixedFlavorClient()
    local c = AzerothCompendium.PerfCache
    return c.isClassicEraClient or c.expansionClientFlavor ~= nil
end

AzerothCompendium.FlavorOrder = {"classic_era", "tbc", "wrath", "cata", "mists"}
AzerothCompendium.FlavorLabels = {
    classic_era = "Classic Era",
    tbc = "TBC",
    wrath = "Wrath (WotLK)",
    cata = "Cataclysm",
    mists = "Mists of Pandaria"
}

function AzerothCompendium:IsFlavorLocked()
    return #AzerothCompendium:GetFlavorChoices() < 2
end

AzerothCompendium.FlavorMaxLevels = {
    forever = 60,
    classic_era = 60,
    tbc = 70,
    wrath = 80,
    cata = 85,
    mists = 90
}

function AzerothCompendium:GetFlavorMaxLevel(flavor)
    flavor = flavor or AzerothCompendium:GetFlavor()
    return AzerothCompendium.FlavorMaxLevels[flavor] or AzerothCompendium.FlavorMaxLevels.classic_era
end

function AzerothCompendium:IsInstanceInFlavor(inst)
    if inst == nil or AzerothCompendium:GetExpansionClientFlavor() == nil then return true end
    local flavor = AzerothCompendium:GetFlavor()
    local minLevel = 0
    for _, value in ipairs(AzerothCompendium.FlavorOrder) do
        if value == flavor then break end
        minLevel = AzerothCompendium.FlavorMaxLevels[value]
    end

    local level = inst.maxLevel or AzerothCompendium.FlavorMaxLevels.classic_era
    return level > minLevel and level <= AzerothCompendium.FlavorMaxLevels[flavor]
end

function AzerothCompendium:GetFlavorChoices()
    local c = AzerothCompendium.PerfCache
    if c.flavorChoices then return c.flavorChoices end
    local flavor = c.expansionClientFlavor
    if flavor then
        local choices = {}
        for _, value in ipairs(AzerothCompendium.FlavorOrder) do
            tinsert(choices, {
                label = AzerothCompendium.FlavorLabels[value],
                value = value
            })

            if value == flavor then break end
        end
        c.flavorChoices = choices
        return choices
    end

    if c.isClassicEraClient then
        c.flavorChoices = {
            {
                label = "Classic Era",
                value = FLAVOR_CLASSIC_ERA
            }
        }
        return c.flavorChoices
    end
    c.flavorChoices = {
        {
            label = "Classic Era",
            value = FLAVOR_CLASSIC_ERA
        },
        {
            label = "Forever",
            value = FLAVOR_FOREVER
        }
    }
    return c.flavorChoices
end

function AzerothCompendium:GetFlavorText()
    for _, choice in ipairs(AzerothCompendium:GetFlavorChoices()) do
        if choice.value == AzerothCompendium:GetFlavor() then return choice.label end
    end
    return "Forever"
end

function AzerothCompendium:GetWowheadBranch()
    local flavor = AzerothCompendium:GetExpansionClientFlavor() or AzerothCompendium:GetFlavor()
    if flavor == FLAVOR_FOREVER then return "forever" end
    if flavor == "tbc" or flavor == "cata" then return flavor end
    if flavor == "wrath" then return "wotlk" end
    if flavor == "mists" then return "mop-classic" end
    return "classic"
end

function AzerothCompendium:GetMaxLevel()
    local flavor = AzerothCompendium:GetFlavor()
    if flavor == "tbc" then return 70 end
    if flavor == "wrath" then return 80 end
    if flavor == "cata" then return 85 end
    if flavor == "mists" then return 90 end
    return 60
end

AzerothCompendium.RAIDSIZES = {
    [249] = 40,
    [309] = 20,
    [409] = 40,
    [469] = 40,
    [509] = 20,
    [531] = 40,
    [533] = 40,
    [532] = 10,
    [568] = 10,
    [534] = 25,
    [544] = 25,
    [548] = 25,
    [550] = 25,
    [564] = 25,
    [565] = 25,
    [580] = 25,
    [2981] = 20,
    [3052] = 10,
}

AzerothCompendium.FOREVER_HIDDEN_INSTANCES = {
    [1] = true,
    [309] = true,
    [409] = true,
    [469] = true,
    [509] = true,
    [531] = true,
    [533] = true,
    [901001] = true,
    [901002] = true,
    [901003] = true,
    [901004] = true,
    [901005] = true,
    [901006] = true,
    [901007] = true,
    [901008] = true,
    [901009] = true,
    [901010] = true,
    [901011] = true,
    [901012] = true,
}

function AzerothCompendium:IsForeverHiddenInstance(inst)
    if inst == nil or AzerothCompendium:GetFlavor() ~= FLAVOR_FOREVER then return false end
    local id = inst.parentID or inst.id
    return AzerothCompendium.FOREVER_HIDDEN_INSTANCES[id] == true
end

function AzerothCompendium:GetRaidSize(inst)
    if inst == nil or inst.type ~= "raid" then return nil end
    local id = inst.parentID or inst.id
    local flavor = AzerothCompendium:GetFlavor()
    local modern = flavor == "wrath" or flavor == "cata" or flavor == "mists"
    if modern and (id == 249 or id == 533) then return "10/25" end
    return AzerothCompendium.RAIDSIZES[id] or modern and "10/25" or nil
end

function AzerothCompendium:PrepareHeroicBosses()
    for _, inst in ipairs(AzerothCompendium.INSTANCES or {}) do
        if inst.heroic then
            for _, boss in ipairs(inst.bosses or {}) do
                if boss.heroicLoot and boss.normalLoot == nil then
                    boss.normalLoot = boss.loot or {}
                    local union, seen = {}, {}
                    for _, list in ipairs({boss.normalLoot, boss.heroicLoot}) do
                        for _, entry in ipairs(list) do
                            if not seen[entry[1]] then
                                seen[entry[1]] = true
                                tinsert(union, entry)
                            end
                        end
                    end

                    boss.loot = union
                end

                if boss.minLevel and boss.maxLevel and boss.minLevel < boss.maxLevel then
                    boss.normalLevel = boss.minLevel
                    boss.heroicLevel = boss.maxLevel
                end
            end
        end
    end
end

AzerothCompendium:PrepareHeroicBosses()
function AzerothCompendium:HasDifficulties(inst)
    return inst ~= nil and inst.heroic == true and AzerothCompendium:GetFlavor() == "tbc"
end

function AzerothCompendium:IsHeroicSelected()
    return type(ACOTABPC) == "table" and ACOTABPC.DIFFICULTY == "heroic"
end

function AzerothCompendium:SetHeroicSelected(heroic)
    ACOTABPC = ACOTABPC or {}
    ACOTABPC.DIFFICULTY = heroic and "heroic" or "normal"
end

function AzerothCompendium:GetBossLoot(boss)
    if boss.normalLoot == nil or AzerothCompendium:GetFlavor() ~= "tbc" then return boss.loot or {} end
    return AzerothCompendium:IsHeroicSelected() and boss.heroicLoot or boss.normalLoot
end

function AzerothCompendium:GetBossLevel(boss)
    if boss.learnedLevel or boss.heroicLevel == nil or AzerothCompendium:GetFlavor() ~= "tbc" then return boss.level end
    return AzerothCompendium:IsHeroicSelected() and boss.heroicLevel or boss.normalLevel
end

function AzerothCompendium:FormatBossLevel(level)
    if type(level) ~= "number" then return nil end
    if level >= 999 or level <= 0 then return AzerothCompendium:Trans("LID_LEVELFILTER") .. " ??" end
    return AzerothCompendium:Trans("LID_LEVEL", nil, level)
end

function AzerothCompendium:SelectDifficultyForItem(boss, itemID)
    if boss == nil or boss.normalLoot == nil or AzerothCompendium:GetFlavor() ~= "tbc" then return end
    for _, entry in ipairs(AzerothCompendium:GetBossLoot(boss)) do
        if entry[1] == itemID then return end
    end

    local other = AzerothCompendium:IsHeroicSelected() and boss.normalLoot or boss.heroicLoot
    for _, entry in ipairs(other) do
        if entry[1] == itemID then
            AzerothCompendium:SetHeroicSelected(not AzerothCompendium:IsHeroicSelected())
            return
        end
    end
end

function AzerothCompendium:GetContinents()
    local flavor = AzerothCompendium:GetFlavor()
    if flavor == "mists" then return {"kalimdor", "easternkingdoms", "outland", "northrend", "maelstrom", "pandaria"} end
    if flavor == "cata" then return {"kalimdor", "easternkingdoms", "outland", "northrend", "maelstrom"} end
    if flavor == "wrath" then return {"kalimdor", "easternkingdoms", "outland", "northrend"} end
    if flavor == "tbc" then return {"kalimdor", "easternkingdoms", "outland"} end
    return {"kalimdor", "easternkingdoms"}
end

function AzerothCompendium:GetInstanceContinent(inst)
    local continents = AzerothCompendium.INSTANCECONTINENTS
    if inst == nil or continents == nil then return nil end
    return continents[inst.id] or inst.parentID and continents[inst.parentID] or nil
end

function AzerothCompendium:GetSelectedContinent()
    local continent = type(ACOTABPC) == "table" and ACOTABPC.CONTINENT or nil
    local continents = AzerothCompendium:GetContinents()
    if continent == nil or #continents < 2 then return nil end
    for _, value in ipairs(continents) do
        if value == continent then return continent end
    end
    return nil
end

function AzerothCompendium:SetSelectedContinent(continent)
    ACOTABPC = ACOTABPC or {}
    ACOTABPC.CONTINENT = continent
end

function AzerothCompendium:IsMaxLevelInstance(inst)
    return inst ~= nil and (inst.heroic == true or (inst.maxLevel or 0) >= AzerothCompendium:GetMaxLevel())
end

function AzerothCompendium:GetFlavor()
    local c = AzerothCompendium.PerfCache
    if c.isClassicEraClient and not c.expansionClientFlavor then return FLAVOR_CLASSIC_ERA end
    local raw = type(ACOTAB) == "table" and ACOTAB["FLAVOR"] or nil
    if c.flavor ~= nil and raw == c.rawFlavor then return c.flavor end
    local clientFlavor = c.expansionClientFlavor
    if clientFlavor then
        local selected = AzerothCompendium:GetConfig("FLAVOR", clientFlavor)
        for _, choice in ipairs(AzerothCompendium:GetFlavorChoices()) do
            if choice.value == selected then
                c.rawFlavor = ACOTAB["FLAVOR"]
                c.flavor = selected
                return selected
            end
        end

        AzerothCompendium:SetConfig("FLAVOR", clientFlavor)
        c.rawFlavor = ACOTAB["FLAVOR"]
        c.flavor = clientFlavor
        return clientFlavor
    end

    local flavor = AzerothCompendium:GetConfig("FLAVOR", FLAVOR_FOREVER)
    if flavor ~= FLAVOR_FOREVER and flavor ~= FLAVOR_CLASSIC_ERA then
        flavor = FLAVOR_FOREVER
        AzerothCompendium:SetConfig("FLAVOR", flavor)
    end

    c.rawFlavor = ACOTAB["FLAVOR"]
    c.flavor = flavor
    return flavor
end

function AzerothCompendium:SetFlavor(value)
    local valid = false
    for _, choice in ipairs(AzerothCompendium:GetFlavorChoices()) do
        if choice.value == value then valid = true end
    end

    if valid and not AzerothCompendium:IsFlavorLocked() then
        AzerothCompendium:SetConfig("FLAVOR", value)
        AzerothCompendium.PerfCache.flavor = nil
        AzerothCompendium.PerfCache.rawFlavor = nil
    end
    if AzerothCompendium.Library then AzerothCompendium.Library:SyncTab() end
    if AzerothCompendium.SyncCompendiumFlavor then AzerothCompendium:SyncCompendiumFlavor() end
    if AzerothCompendium.RefreshCompendium then AzerothCompendium:RefreshCompendium() end
end

function AzerothCompendium:IsWishlistEnabled()
    if ACOTAB == nil then ACOTAB = {} end
    local c = AzerothCompendium.PerfCache
    if not c.wishlistMigrated then
        c.wishlistMigrated = true
        if ACOTAB["WISHLISTENABLED"] ~= nil then
            if ACOTAB["WISHLISTENABLED"] == false and ACOTAB["SHOWTAB_WISHLIST"] == nil then ACOTAB["SHOWTAB_WISHLIST"] = false end
            ACOTAB["WISHLISTENABLED"] = nil
        end
    end
    if ACOTAB["SHOWTAB_WISHLIST"] == nil then ACOTAB["SHOWTAB_WISHLIST"] = true end
    return ACOTAB["SHOWTAB_WISHLIST"] ~= false
end

function AzerothCompendium:GetWishlist()
    ACOTAB = ACOTAB or {}
    ACOTABPC = ACOTABPC or {}
    if type(ACOTABPC["WISHLIST"]) ~= "table" then
        ACOTABPC["WISHLIST"] = type(ACOTAB["WISHLIST"]) == "table" and ACOTAB["WISHLIST"] or {}
        ACOTAB["WISHLIST"] = nil
    end

    return ACOTABPC["WISHLIST"]
end

function AzerothCompendium:IsWishlisted(itemID)
    if not AzerothCompendium:IsWishlistEnabled() then return false end
    return AzerothCompendium:GetWishlist()[itemID] ~= nil
end

function AzerothCompendium:GetWishlistTexture(itemID)
    if not AzerothCompendium:IsWishlistEnabled() then return nil end
    local source = AzerothCompendium:GetWishlist()[itemID]
    if source == nil then return nil end
    if type(source) == "table" and source.wishlistMark == "nice" then
        return "Interface\\AddOns\\AzerothCompendium\\media\\hearth"
    end
    return "Interface\\AddOns\\AzerothCompendium\\media\\star"
end
function AzerothCompendium:SetWishlistItem(itemID, source, mark)
    if not AzerothCompendium:IsWishlistEnabled() then return end
    if type(itemID) ~= "number" then return end
    if type(source) == "table" then
        local saved = {}
        for key, value in pairs(source) do saved[key] = value end
        saved.wishlistMark = mark or source.wishlistMark or "favorite"
        source = saved
    end
    AzerothCompendium:GetWishlist()[itemID] = source
    if AzerothCompendium.WishlistStars then
        AzerothCompendium.WishlistStars:Refresh()
        AzerothCompendium.WishlistStars:RefreshBaganator()
    end
    if AzerothCompendium.RefreshWishlist then AzerothCompendium:RefreshWishlist() end
end

AzerothCompendium.reputationCache = nil
function AzerothCompendium:InvalidateReputation()
    AzerothCompendium.reputationCache = nil
end

function AzerothCompendium:ReadReputationEntry(index)
    if C_Reputation and C_Reputation.GetFactionDataByIndex then
        local ok, data = pcall(C_Reputation.GetFactionDataByIndex, index)
        if ok and type(data) == "table" then
            local hasRep = not data.isHeader or data.isHeaderWithRep
            return data.factionID, data.name, data.reaction, data.currentReactionThreshold, data.nextReactionThreshold, data.currentStanding, hasRep, data.isCollapsed
        end
    end

    if GetFactionInfo then
        local ok, name, _, standing, barMin, barMax, value, _, _, isHeader, isCollapsed, hasRep, _, _, factionID = pcall(GetFactionInfo, index)
        if ok then return factionID, name, standing, barMin, barMax, value, not isHeader or hasRep, isCollapsed end
    end

    return nil
end

function AzerothCompendium:ReadReputationByID(factionID)
    if C_Reputation and C_Reputation.GetFactionDataByID then
        local ok, data = pcall(C_Reputation.GetFactionDataByID, factionID)
        if ok and type(data) == "table" then return data.name, data.reaction, data.currentReactionThreshold, data.nextReactionThreshold, data.currentStanding end
    end

    if GetFactionInfoByID then
        local ok, name, _, standing, barMin, barMax, value = pcall(GetFactionInfoByID, factionID)
        if ok then return name, standing, barMin, barMax, value end
    end

    return nil
end

function AzerothCompendium:GetFactionReputation(factionID)
    if factionID == nil then return nil end
    local cache = AzerothCompendium.reputationCache
    if cache == nil then
        cache = {
            known = {},
            collapsed = false
        }

        local count = 0
        if C_Reputation and C_Reputation.GetNumFactions then
            count = C_Reputation.GetNumFactions() or 0
        elseif GetNumFactions then
            count = GetNumFactions() or 0
        end

        for index = 1, count do
            local id, name, standing, barMin, barMax, value, hasRep, isCollapsed = AzerothCompendium:ReadReputationEntry(index)
            if isCollapsed then cache.collapsed = true end
            if id and id ~= 0 and hasRep and type(name) == "string" and type(standing) == "number" and type(barMin) == "number" and type(barMax) == "number" and type(value) == "number" then
                cache.known[id] = {
                    name = name,
                    standing = standing,
                    barMin = barMin,
                    barMax = barMax,
                    value = value
                }
            end
        end

        AzerothCompendium.reputationCache = cache
    end

    if cache.known[factionID] then return cache.known[factionID] end
    if not cache.collapsed then return nil end
    local name, standing, barMin, barMax, value = AzerothCompendium:ReadReputationByID(factionID)
    if type(name) ~= "string" or type(standing) ~= "number" or type(barMin) ~= "number" or type(barMax) ~= "number" or type(value) ~= "number" then return nil end
    if value == 0 and standing == 4 then return nil end

    return {
        name = name,
        standing = standing,
        barMin = barMin,
        barMax = barMax,
        value = value
    }
end

function AzerothCompendium:GetInstanceWingName(inst)
    if inst == nil or inst.wing == nil then return nil end

    return AzerothCompendium:Trans(inst.wing)
end

function AzerothCompendium:GetInstanceName(inst)
    local base = AzerothCompendium:GetInstanceBaseName(inst)
    local wing = AzerothCompendium:GetInstanceWingName(inst)
    if wing then return wing .. " - " .. base end

    return base
end

function AzerothCompendium:GetLabelText(entry)
    if entry.labelInstance then
        for _, inst in ipairs(AzerothCompendium.INSTANCES or {}) do
            if inst.id == entry.labelInstance and not inst.parentID then return AzerothCompendium:GetInstanceName(inst) end
        end

        return entry.name
    end

    local arg = entry.labelArg
    if entry.labelArgKey then arg = AzerothCompendium:Trans(entry.labelArgKey) end
    return AzerothCompendium:Trans(entry.labelKey, nil, arg) .. (entry.labelSuffix or "")
end

function AzerothCompendium:GetItemSetName(setID)
    local getter = C_Item and C_Item.GetItemSetInfo or GetItemSetInfo
    if getter == nil then return nil end
    local ok, name = pcall(getter, setID)
    if ok and type(name) == "string" and name ~= "" then return name end
    return nil
end

function AzerothCompendium:GetInstanceBaseName(inst)
    if inst == nil then return "" end
    if inst.honor then return AzerothCompendium:Trans("LID_HONORRANKS") end
    if inst.labelKey or inst.labelInstance then return AzerothCompendium:GetLabelText(inst) end
    if inst.factionID then
        if C_Reputation and C_Reputation.GetFactionDataByID then
            local data = C_Reputation.GetFactionDataByID(inst.factionID)
            if type(data) == "table" and type(data.name) == "string" and data.name ~= "" then return data.name end
        end

        if GetFactionInfoByID then
            local name = GetFactionInfoByID(inst.factionID)
            if type(name) == "string" and name ~= "" then return name end
        end

        return inst.name
    end

    if inst.areaID and C_Map and C_Map.GetAreaInfo then
        local name = C_Map.GetAreaInfo(inst.areaID)
        if type(name) == "string" and name ~= "" then return name end
    end

    if inst.uiMapID and C_Map and C_Map.GetMapInfo then
        local info = C_Map.GetMapInfo(inst.uiMapID)
        if info and info.name and info.name ~= "" then return info.name end
    end

    if not inst.vendor and not inst.factionID and type(inst.id) == "number" and inst.id < 10000 and GetRealZoneText then
        local name = GetRealZoneText(inst.id)
        if type(name) == "string" and name ~= "" then return name end
    end

    return inst.name
end

local creatureNames = {cache = {}, tries = {}, waiting = {}, scheduled = false}

function AzerothCompendium:GetSavedCreatureNames()
    local flavor = AzerothCompendium:GetFlavor()
    if creatureNames.saved ~= nil and creatureNames.cacheFlavor == flavor and type(ACOTAB) == "table" and type(ACOTAB["CREATURENAMES"]) == "table" then return creatureNames.saved end
    ACOTAB = ACOTAB or {}
    if type(ACOTAB["CREATURENAMES"]) ~= "table" then ACOTAB["CREATURENAMES"] = {} end
    local key = flavor .. ":" .. AzerothCompendium.PerfCache.clientLocale
    if creatureNames.cacheKey ~= key then
        creatureNames.cacheKey = key
        creatureNames.cache = {}
        creatureNames.tries = {}
    end

    if type(ACOTAB["CREATURENAMES"][key]) ~= "table" then ACOTAB["CREATURENAMES"][key] = {} end
    if type(ACOTAB["CREATURENAMESMISS"]) ~= "table" then ACOTAB["CREATURENAMESMISS"] = {} end
    if type(ACOTAB["CREATURENAMESMISS"][key]) ~= "table" then ACOTAB["CREATURENAMESMISS"][key] = {} end
    creatureNames.cacheFlavor = flavor
    creatureNames.saved = ACOTAB["CREATURENAMES"][key]
    creatureNames.missed = ACOTAB["CREATURENAMESMISS"][key]

    return creatureNames.saved
end

function AzerothCompendium:ReadCreatureName(npcID)
    if IsInInstance() then return nil end
    local link = "unit:Creature-0-0-0-0-" .. npcID .. "-0000000000"
    local text = nil
    if C_TooltipInfo and C_TooltipInfo.GetHyperlink then
        local ok, data = pcall(C_TooltipInfo.GetHyperlink, link)
        local line = ok and type(data) == "table" and data.lines and data.lines[1] or nil
        text = line and line.leftText
    else
        local tooltip = creatureNames.tooltip
        if tooltip == nil then
            tooltip = CreateFrame("GameTooltip", "AzerothCompendiumScanTooltip", UIParent, "GameTooltipTemplate")
            creatureNames.tooltip = tooltip
        end

        tooltip:SetOwner(UIParent, "ANCHOR_NONE")
        tooltip:ClearLines()
        pcall(tooltip.SetHyperlink, tooltip, link)
        local region = _G["AzerothCompendiumScanTooltipTextLeft1"]
        text = region and region:GetText()
        tooltip:Hide()
    end

    if issecretvalue and issecretvalue(text) then return nil end
    if type(text) ~= "string" or text == "" or text == RETRIEVING_DATA or text == RETRIEVING_ITEM_INFO then return nil end

    return text
end

function AzerothCompendium:RetryCreatureNames()
    creatureNames.scheduled = false
    local waiting = creatureNames.waiting
    creatureNames.waiting = {}
    local found = false
    for npcID in pairs(waiting) do
        if AzerothCompendium:GetCreatureName(npcID) then found = true end
    end

    if found and AzerothCompendium.RefreshCompendium then AzerothCompendium:RefreshCompendium() end
end

function AzerothCompendium:GetCreatureName(npcID)
    if type(npcID) ~= "number" then return nil end
    local saved = AzerothCompendium:GetSavedCreatureNames()
    local cached = creatureNames.cache[npcID]
    if cached then return cached end
    if saved[npcID] and not creatureNames.stale then
        creatureNames.cache[npcID] = saved[npcID]

        return saved[npcID]
    end

    if IsInInstance() then return saved[npcID] end
    local name = AzerothCompendium:ReadCreatureName(npcID)
    if name then
        creatureNames.cache[npcID] = name
        saved[npcID] = name
        if creatureNames.missed then creatureNames.missed[npcID] = nil end

        return name
    end

    local tries = creatureNames.tries[npcID] or 0
    if tries < 5 then
        creatureNames.tries[npcID] = tries + 1
        creatureNames.waiting[npcID] = true
        if not creatureNames.scheduled then
            creatureNames.scheduled = true
            AzerothCompendium:After(1, function() AzerothCompendium:RetryCreatureNames() end, "AzerothCompendium:CreatureNames")
        end
    end

    return saved[npcID]
end

function AzerothCompendium:PreloadCreatureNames()
    if IsInInstance() or creatureNames.queue ~= nil then return end
    creatureNames.preloadPending = false
    creatureNames.preloadScheduled = false
    creatureNames.cache = {}
    creatureNames.tries = {}
    local saved = AzerothCompendium:GetSavedCreatureNames()
    local missed = creatureNames.missed
    ACOTAB["CREATURENAMESBUILD"] = type(ACOTAB["CREATURENAMESBUILD"]) == "table" and ACOTAB["CREATURENAMESBUILD"] or {}
    local build = tostring(select(2, GetBuildInfo()) or "")
    creatureNames.stale = ACOTAB["CREATURENAMESBUILD"][creatureNames.cacheKey] ~= build
    if creatureNames.stale and missed then wipe(missed) end
    local queue, seen = {}, {}
    for _, inst in ipairs(AzerothCompendium.INSTANCES or {}) do
        for _, boss in ipairs(inst.bosses or {}) do
            for _, npcID in ipairs(boss.npcs or {}) do
                if not seen[npcID] then
                    seen[npcID] = true
                    if creatureNames.stale or (saved[npcID] == nil and (missed == nil or not missed[npcID])) then tinsert(queue, npcID) end
                end
            end
        end
    end

    if #queue == 0 then
        creatureNames.stale = false
        ACOTAB["CREATURENAMESBUILD"][creatureNames.cacheKey] = build

        return
    end

    creatureNames.queue = queue
    creatureNames.queuePos = 1
    creatureNames.queueChanged = false
    creatureNames.queueBuild = build
    creatureNames.queueRound = 0
    creatureNames.failed = {}
    AzerothCompendium:PreloadCreatureNamesStep()
end

function AzerothCompendium:PreloadCreatureNamesStep()
    local queue = creatureNames.queue
    if queue == nil then return end
    if IsInInstance() then
        creatureNames.queue = nil
        creatureNames.preloadPending = true

        return
    end

    if InCombatLockdown and InCombatLockdown() then
        C_Timer.After(1, AzerothCompendium.PreloadCreatureNamesTick)

        return
    end

    local saved = AzerothCompendium:GetSavedCreatureNames()
    local missed = creatureNames.missed
    local last = min(#queue, creatureNames.queuePos + 1)
    for index = creatureNames.queuePos, last do
        local npcID = queue[index]
        local name = AzerothCompendium:ReadCreatureName(npcID)
        if name then
            if saved[npcID] ~= name then creatureNames.queueChanged = true end
            creatureNames.cache[npcID] = name
            saved[npcID] = name
            if missed then missed[npcID] = nil end
        else
            tinsert(creatureNames.failed, npcID)
        end
    end

    creatureNames.queuePos = last + 1
    if creatureNames.queuePos <= #queue then
        C_Timer.After(0.08, AzerothCompendium.PreloadCreatureNamesTick)

        return
    end

    if #creatureNames.failed > 0 and creatureNames.queueRound < 2 then
        creatureNames.queue = creatureNames.failed
        creatureNames.failed = {}
        creatureNames.queuePos = 1
        creatureNames.queueRound = creatureNames.queueRound + 1
        C_Timer.After(2, AzerothCompendium.PreloadCreatureNamesTick)

        return
    end

    if missed and #creatureNames.failed > 0 then
        for _, npcID in ipairs(creatureNames.failed) do
            if saved[npcID] == nil then missed[npcID] = true end
        end
    end

    creatureNames.queue = nil
    creatureNames.stale = false
    ACOTAB["CREATURENAMESBUILD"][creatureNames.cacheKey] = creatureNames.queueBuild
    if creatureNames.queueChanged and AzerothCompendium.RefreshCompendium then AzerothCompendium:RefreshCompendium() end
end

AzerothCompendium.PreloadCreatureNamesTick = AzerothCompendium.Profile("core CreatureNames Step", function()
    AzerothCompendium:PreloadCreatureNamesStep()
end)

AzerothCompendium.PreloadCreatureNamesStart = AzerothCompendium.Profile("core CreatureNames Start", function()
    creatureNames.preloadScheduled = false
    if creatureNames.preloadPending then AzerothCompendium:PreloadCreatureNames() end
end)

creatureNames.preloadPending = true
creatureNames.frame = CreateFrame("Frame")
creatureNames.frame:RegisterEvent("PLAYER_ENTERING_WORLD")
creatureNames.frame:SetScript("OnEvent", AzerothCompendium.ProfileEvent("core CreatureNames", function()
    if creatureNames.preloadPending and not creatureNames.preloadScheduled then
        creatureNames.preloadScheduled = true
        C_Timer.After(5, AzerothCompendium.PreloadCreatureNamesStart)
    end
end))

function AzerothCompendium:GetBossCreatureName(boss)
    if type(boss.name) ~= "string" or not boss.name:find(" / ", 1, true) then
        if boss.npcs and #boss.npcs > 1 then return nil end

        return AzerothCompendium:GetCreatureName(boss.npcs[1])
    end
    creatureNames.joinNames = creatureNames.joinNames or {}
    creatureNames.joinSeen = creatureNames.joinSeen or {}
    local names, seen = creatureNames.joinNames, creatureNames.joinSeen
    wipe(names)
    wipe(seen)
    for _, npcID in ipairs(boss.npcs) do
        local name = AzerothCompendium:GetCreatureName(npcID)
        if name == nil then return nil end
        if not seen[name] then
            seen[name] = true
            tinsert(names, name)
        end
    end

    return table.concat(names, " / ")
end

local learnedBossLevels = {bosses = nil}

function AzerothCompendium:GetUnlevelledBosses()
    if learnedBossLevels.bosses then return learnedBossLevels.bosses end
    local bosses = {}
    for _, inst in ipairs(AzerothCompendium.INSTANCES or {}) do
        for _, boss in ipairs(inst.bosses or {}) do
            if boss.level == nil or boss.learnedLevel then
                for _, npcID in ipairs(boss.npcs or {}) do
                    bosses[npcID] = bosses[npcID] or {}
                    tinsert(bosses[npcID], boss)
                end
            end
        end
    end

    learnedBossLevels.bosses = bosses

    return bosses
end

function AzerothCompendium:ApplyLearnedBossLevels()
    ACOTAB = ACOTAB or {}
    if type(ACOTAB["BOSSLEVELS"]) ~= "table" then ACOTAB["BOSSLEVELS"] = {} end
    local bosses = AzerothCompendium:GetUnlevelledBosses()
    for npcID, level in pairs(ACOTAB["BOSSLEVELS"]) do
        for _, boss in ipairs(bosses[npcID] or {}) do
            if boss.npcs[1] == npcID then
                boss.level = level
                boss.learnedLevel = true
            end
        end
    end
end

function AzerothCompendium:LearnBossLevel(unit)
    if not UnitExists(unit) or UnitIsPlayer(unit) then return end
    local guid = UnitGUID(unit)
    if issecretvalue and issecretvalue(guid) then return end
    if type(guid) ~= "string" then return end
    local unitType, _, _, _, _, npcID = strsplit("-", guid)
    if unitType ~= "Creature" then return end
    npcID = tonumber(npcID)
    local bosses = npcID and AzerothCompendium:GetUnlevelledBosses()[npcID]
    if bosses == nil then return end
    local level = UnitLevel(unit)
    if issecretvalue and issecretvalue(level) then return end
    if type(level) ~= "number" or level <= 0 then return end
    ACOTAB = ACOTAB or {}
    if type(ACOTAB["BOSSLEVELS"]) ~= "table" then ACOTAB["BOSSLEVELS"] = {} end
    if ACOTAB["BOSSLEVELS"][npcID] == level then return end
    ACOTAB["BOSSLEVELS"][npcID] = level
    AzerothCompendium:ApplyLearnedBossLevels()
    if AzerothCompendium.RefreshCompendium then AzerothCompendium:RefreshCompendium() end
end

learnedBossLevels.frame = CreateFrame("Frame")
learnedBossLevels.frame:RegisterEvent("PLAYER_LOGIN")
learnedBossLevels.frame:RegisterEvent("PLAYER_TARGET_CHANGED")
learnedBossLevels.frame:RegisterEvent("UPDATE_MOUSEOVER_UNIT")
learnedBossLevels.frame:RegisterEvent("NAME_PLATE_UNIT_ADDED")
learnedBossLevels.frame:SetScript("OnEvent", AzerothCompendium.ProfileEvent("core BossLevels", function(_, event, unit)
    if event == "PLAYER_LOGIN" then
        AzerothCompendium:ApplyLearnedBossLevels()
    elseif event == "PLAYER_TARGET_CHANGED" then
        AzerothCompendium:LearnBossLevel("target")
    elseif event == "UPDATE_MOUSEOVER_UNIT" then
        AzerothCompendium:LearnBossLevel("mouseover")
    elseif unit then
        AzerothCompendium:LearnBossLevel(unit)
    end
end))

function AzerothCompendium:GetBossName(boss, lang)
    if boss == nil then return "" end
    local targetLang = lang or AzerothCompendium:GetLanguage()
    if boss.recipes then return AzerothCompendium:Trans("LID_RECIPES", targetLang) end
    if boss.all then return AzerothCompendium:Trans("LID_ALLLOOT", targetLang) end
    if boss.trash then return AzerothCompendium:Trans("LID_TRASH", targetLang) end
    if boss.standing ~= nil then
        local label = _G["FACTION_STANDING_LABEL" .. (boss.standing + 1)]
        if type(label) == "string" and label ~= "" then return label end

        return boss.name
    end

    if boss.rank ~= nil then return AzerothCompendium:Trans("LID_RANK", targetLang, boss.rank) end
    if boss.setID ~= nil then
        local name = AzerothCompendium:GetItemSetName(boss.setID) or boss.name
        local variant = boss.variantKey and AzerothCompendium:Trans(boss.variantKey, targetLang) or boss.variant
        if variant ~= nil and variant ~= "" then return name .. " (" .. variant .. ")" end
        return name
    end
    if boss.skillLine ~= nil then
        local name = AzerothCompendium:GetProfessionName(boss.skillLine)
        if type(name) == "string" and name ~= "" then return name end
    end
    if boss.labelKey or boss.labelInstance then return AzerothCompendium:GetLabelText(boss) end
    if boss.npcs and boss.npcs[1] then
        local entry = AzerothCompendium.BOSSABILITIES and AzerothCompendium.BOSSABILITIES[boss.npcs[1]]
        if entry and entry.nameKey then
            local locTable = AzerothCompendium.BOSSABILITYTEXT and AzerothCompendium.BOSSABILITYTEXT[targetLang]
            if locTable and type(locTable[entry.nameKey]) == "string" and locTable[entry.nameKey] ~= "" then
                return locTable[entry.nameKey]
            end
        end
    end
    if boss.npcs and boss.npcs[1] and targetLang == GetLocale() then
        local live = AzerothCompendium:GetBossCreatureName(boss)
        if live then return live end
    end

    local names = targetLang == "deDE" and AzerothCompendium.BOSSNAMES or nil
    if names then
        local localized = boss.npcs and boss.npcs[1] and names[boss.npcs[1]] or boss.name and names[boss.name]
        if localized then return localized end
    end

    return boss.name
end

function AzerothCompendium:IsQuestForFlavor(questID)
    return AzerothCompendium:GetFlavor() == FLAVOR_FOREVER or not (AzerothCompendium.QUESTFOREVER and AzerothCompendium.QUESTFOREVER[questID])
end

function AzerothCompendium:IsQuestSideVisible(side)
    if side ~= 1 and side ~= 2 then return true end
    local default = IsOpposingQuestSide(1) and 2 or 1
    if type(ACOTAB) == "table" then
        if ACOTAB.SHOWALLIANCEQUESTS == true and ACOTAB.SHOWHORDEQUESTS == false then default = 1 end
        if ACOTAB.SHOWHORDEQUESTS == true and ACOTAB.SHOWALLIANCEQUESTS == false then default = 2 end
    end
    return self:GetConfig("QUESTFACTION", default) == side
end

AzerothCompendium.ITEMGATEDQUESTS = {
    [7938] = 19424,
    [7944] = 19443,
}

AzerothCompendium.HOLIDAYS = {
    winterveil = {
        ids = {[141] = true},
        fixed = {startMonth = 12, startDay = 15, endMonth = 1, endDay = 2},
        titles = {"Winter Veil", "Winterhauch"},
    },
    lunar = {
        ids = {[327] = true},
        fixed = {startMonth = 1, startDay = 15, endMonth = 3, endDay = 6},
        titles = {"Lunar Festival", "Mondfest"},
    },
    love = {
        ids = {[335] = true, [423] = true},
        fixed = {startMonth = 2, startDay = 1, endMonth = 2, endDay = 28},
        titles = {"Love is in the Air", "Liebe liegt in der Luft"},
    },
    midsummer = {
        ids = {[341] = true},
        fixed = {startMonth = 6, startDay = 21, endMonth = 7, endDay = 5},
        titles = {"Midsummer", "Sonnenwendfest"},
    },
    brewfest = {
        ids = {[372] = true},
        fixed = {startMonth = 9, startDay = 20, endMonth = 10, endDay = 6},
        titles = {"Brewfest", "Braufest"},
    },
    hallows = {
        ids = {[324] = true},
        fixed = {startMonth = 10, startDay = 18, endMonth = 11, endDay = 1},
        titles = {"Hallow's End", "Schlotternächte"},
    },
}

AzerothCompendium.EVENTQUESTS = {
    [8619] = "lunar",
    [8635] = "lunar",
    [8644] = "lunar",
    [8676] = "lunar",
    [8713] = "lunar",
    [8727] = "lunar",
    [13017] = "lunar",
    [13021] = "lunar",
    [13022] = "lunar",
    [13023] = "lunar",
    [13065] = "lunar",
    [13066] = "lunar",
    [13067] = "lunar",
    [11135] = "hallows",
    [11220] = "hallows",
    [11242] = "hallows",
    [11392] = "hallows",
    [11401] = "hallows",
    [11403] = "hallows",
    [11404] = "hallows",
    [11405] = "hallows",
    [11691] = "midsummer",
    [11696] = "midsummer",
    [11886] = "midsummer",
    [11891] = "midsummer",
    [11955] = "midsummer",
    [11972] = "midsummer",
    [11976] = "midsummer",
    [12012] = "midsummer",
    [11441] = "brewfest",
    [11442] = "brewfest",
    [11446] = "brewfest",
    [11447] = "brewfest",
    [12062] = "brewfest",
    [12318] = "brewfest",
    [12491] = "brewfest",
    [12492] = "brewfest",
    [14483] = "love",
    [14488] = "love",
    [24536] = "love",
    [24541] = "love",
    [24576] = "love",
    [24655] = "love",
    [24656] = "love",
    [24657] = "love",
    [24745] = "love",
    [24792] = "love",
    [24793] = "love",
    [24804] = "love",
    [24805] = "love",
    [24848] = "love",
    [24849] = "love",
    [24850] = "love",
    [24851] = "love",
    [29054] = "love",
    [29144] = "love",
}

AzerothCompendium.HolidayEvents = {
    active = nil,
    lastCalendarActive = nil,
    lastCalendarDay = nil,
    calendarReady = false,
    checkedAt = nil,
    CACHE_SECONDS = 30,
    order = {"winterveil", "lunar", "love", "midsummer", "brewfest", "hallows"},
    frame = CreateFrame("Frame"),
}

function AzerothCompendium.HolidayEvents.CanRead(...)
    local isSecret = issecretvalue
    local canAccess = canaccessvalue
    local isSecretTable = issecrettable
    local canAccessTable = canaccesstable
    if isSecret == nil and isSecretTable == nil then return true end
    for i = 1, select("#", ...) do
        local value = select(i, ...)
        if value ~= nil then
            if type(value) == "table" and isSecretTable ~= nil then
                local ok, secret = pcall(isSecretTable, value)
                if not ok or secret == true then
                    if canAccessTable == nil then return false end
                    local okAccess, accessible = pcall(canAccessTable, value)
                    if not okAccess or accessible ~= true then return false end
                end
            end

            if isSecret ~= nil then
                local ok, secret = pcall(isSecret, value)
                if not ok or secret == true then
                    if canAccess == nil then return false end
                    local okAccess, accessible = pcall(canAccess, value)
                    if not okAccess or accessible ~= true then return false end
                end
            end
        end
    end

    return true
end

function AzerothCompendium.HolidayEvents.DayKey(info)
    local he = AzerothCompendium.HolidayEvents
    if type(info) ~= "table" or not he.CanRead(info) then return nil end
    local rawYear, rawMonth, rawDay = info.year, info.month, info.monthDay
    if not he.CanRead(rawYear, rawMonth, rawDay) then return nil end
    local year, month, day = tonumber(rawYear), tonumber(rawMonth), tonumber(rawDay)
    if not year or not month or not day then return nil end

    return year * 10000 + month * 100 + day
end

function AzerothCompendium.HolidayEvents.TimeValue(info)
    local he = AzerothCompendium.HolidayEvents
    if type(info) ~= "table" or not he.CanRead(info) then return nil end
    local rawYear, rawMonth, rawDay, rawHour, rawMinute = info.year, info.month, info.monthDay, info.hour, info.minute
    if not he.CanRead(rawYear, rawMonth, rawDay, rawHour, rawMinute) then return nil end
    local year, month, day = tonumber(rawYear), tonumber(rawMonth), tonumber(rawDay)
    if not year or not month or not day then return nil end

    return ((year * 100 + month) * 100 + day) * 10000 + (tonumber(rawHour) or 0) * 100 + (tonumber(rawMinute) or 0)
end

function AzerothCompendium.HolidayEvents.GetNow()
    local he = AzerothCompendium.HolidayEvents
    if C_DateAndTime and C_DateAndTime.GetCurrentCalendarTime then
        local ok, now = pcall(C_DateAndTime.GetCurrentCalendarTime)
        if ok and type(now) == "table" and he.CanRead(now) and he.CanRead(now.year, now.month, now.monthDay, now.hour, now.minute) and now.year then return now end
    end

    if date then
        local stamp = date("*t")
        if type(stamp) == "table" then
            return {year = stamp.year, month = stamp.month, monthDay = stamp.day, hour = stamp.hour, minute = stamp.min}
        end
    end

    return nil
end

function AzerothCompendium.HolidayEvents.MatchHoliday(event)
    local he = AzerothCompendium.HolidayEvents
    if type(event) ~= "table" or not he.CanRead(event) then return nil end
    local rawID, rawTitle = event.eventID, event.title
    local eventID = he.CanRead(rawID) and tonumber(rawID) or nil
    local title = he.CanRead(rawTitle) and type(rawTitle) == "string" and rawTitle or nil
    for _, key in ipairs(he.order) do
        local holiday = AzerothCompendium.HOLIDAYS[key]
        if holiday then
            if eventID and holiday.ids and holiday.ids[eventID] then return key end
            if title and holiday.titles then
                for _, needle in ipairs(holiday.titles) do
                    if title:find(needle, 1, true) then return key end
                end
            end
        end
    end

    return nil
end

function AzerothCompendium.HolidayEvents.IsInFixedWindow(fixed, now)
    local he = AzerothCompendium.HolidayEvents
    if not fixed or type(now) ~= "table" or not he.CanRead(now) then return false end
    local month, day = now.month, now.monthDay
    if not he.CanRead(month, day) or not month or not day then return false end
    local value = month * 100 + day
    local startValue = fixed.startMonth * 100 + fixed.startDay
    local endValue = fixed.endMonth * 100 + fixed.endDay
    if startValue <= endValue then return value >= startValue and value <= endValue end

    return value >= startValue or value <= endValue
end

function AzerothCompendium.HolidayEvents.ReadEvent(event, nowValue)
    local he = AzerothCompendium.HolidayEvents
    if type(event) ~= "table" then return nil, nil end
    if not he.CanRead(event) then return false, nil end
    local seqType, calType, evType = event.sequenceType, event.calendarType, event.eventType
    if not he.CanRead(seqType, calType, evType) then return false, nil end
    if seqType == "INFO" then return true, nil end
    local isHoliday = calType == "HOLIDAY" or (Enum and Enum.CalendarEventType and evType == Enum.CalendarEventType.Holiday)
    if not isHoliday then return true, nil end
    if not he.CanRead(event.eventID) and not he.CanRead(event.title) then return false, nil end
    local key = he.MatchHoliday(event)
    if not key then return true, nil end
    local startValue = he.TimeValue(event.startTime)
    local endValue = he.TimeValue(event.endTime)
    if (not startValue or nowValue >= startValue) and (not endValue or nowValue <= endValue) then return true, key end

    return true, nil
end

function AzerothCompendium.HolidayEvents.ScanCalendar(now)
    local he = AzerothCompendium.HolidayEvents
    if type(now) ~= "table" or not he.CanRead(now) then return nil end
    local nowYear, nowMonth, nowDay = now.year, now.month, now.monthDay
    if not he.CanRead(nowYear, nowMonth, nowDay) or not nowYear or not nowMonth or not nowDay then return nil end
    if not (C_Calendar and C_Calendar.GetMonthInfo and C_Calendar.GetNumDayEvents and C_Calendar.GetDayEvent) then return nil end
    local okInfo, info = pcall(C_Calendar.GetMonthInfo, 0)
    if not okInfo or type(info) ~= "table" or not he.CanRead(info) then return nil end
    local infoYear, infoMonth = info.year, info.month
    if not he.CanRead(infoYear, infoMonth) or not infoYear or not infoMonth then return nil end
    local offset = (nowYear - infoYear) * 12 + (nowMonth - infoMonth)
    local okCount, count = pcall(C_Calendar.GetNumDayEvents, offset, nowDay)
    if not okCount or not he.CanRead(count) or type(count) ~= "number" then return nil end
    if count == 0 and not he.calendarReady then return nil end

    local active = {}
    for _, key in ipairs(he.order) do
        active[key] = false
    end

    local nowValue = he.TimeValue(now)
    if not nowValue then return nil end
    local sawSecret = false
    local readableCount = 0
    for index = 1, count do
        local okEvent, event = pcall(C_Calendar.GetDayEvent, offset, nowDay, index)
        if okEvent then
            local readable, key = he.ReadEvent(event, nowValue)
            if readable == false then
                sawSecret = true
            elseif readable == true then
                readableCount = readableCount + 1
                if key then active[key] = true end
            end
        end
    end

    if sawSecret and readableCount == 0 then return nil end

    return active, sawSecret
end

function AzerothCompendium.HolidayEvents.Evaluate()
    local he = AzerothCompendium.HolidayEvents
    local now = he.GetNow()
    local dayKey = he.DayKey(now)
    local active, sawSecret = he.ScanCalendar(now)
    if active ~= nil then
        if not sawSecret and dayKey ~= nil then
            he.lastCalendarActive = active
            he.lastCalendarDay = dayKey
        end

        return active
    end

    if he.lastCalendarActive ~= nil and dayKey ~= nil and he.lastCalendarDay == dayKey then return he.lastCalendarActive end
    active = {}
    for _, key in ipairs(he.order) do
        local holiday = AzerothCompendium.HOLIDAYS[key]
        active[key] = holiday and holiday.fixed and he.IsInFixedWindow(holiday.fixed, now) or false
    end

    return active
end

function AzerothCompendium.HolidayEvents.GetActive()
    local he = AzerothCompendium.HolidayEvents
    local stamp = GetTime and GetTime() or 0
    if he.active == nil or he.checkedAt == nil or stamp - he.checkedAt >= he.CACHE_SECONDS then
        he.active = he.Evaluate()
        he.checkedAt = stamp
    end

    return he.active
end

function AzerothCompendium.HolidayEvents.StatesDiffer(a, b)
    for _, key in ipairs(AzerothCompendium.HolidayEvents.order) do
        if (a and a[key]) ~= (b and b[key]) then return true end
    end

    return false
end

function AzerothCompendium:RefreshHolidayEvents(calendarReady)
    local he = AzerothCompendium.HolidayEvents
    if calendarReady then he.calendarReady = true end
    local previous = he.active
    he.active = he.Evaluate()
    he.checkedAt = GetTime and GetTime() or 0
    if not he.StatesDiffer(previous, he.active) then return false end
    AzerothCompendium:InvalidateInstanceQuests()
    if AzerothCompendium.OnHolidayEventsChanged then AzerothCompendium:OnHolidayEventsChanged() end

    return true
end

function AzerothCompendium:GetQuestEventKey(questID)
    return questID and AzerothCompendium.EVENTQUESTS and AzerothCompendium.EVENTQUESTS[questID] or nil
end

function AzerothCompendium:IsHolidayActive(key)
    if key == nil or AzerothCompendium.HOLIDAYS[key] == nil then return true end

    return AzerothCompendium.HolidayEvents.GetActive()[key] == true
end

for _, event in ipairs({"PLAYER_LOGIN", "CALENDAR_UPDATE_EVENT_LIST"}) do
    pcall(AzerothCompendium.HolidayEvents.frame.RegisterEvent, AzerothCompendium.HolidayEvents.frame, event)
end

AzerothCompendium.HolidayEvents.frame:SetScript("OnEvent", AzerothCompendium.ProfileEvent("core HolidayEvents", function(_, event)
    if event == "PLAYER_LOGIN" then
        if C_Calendar and C_Calendar.OpenCalendar then pcall(C_Calendar.OpenCalendar) end
        AzerothCompendium:RefreshHolidayEvents(false)
    else
        AzerothCompendium:RefreshHolidayEvents(true)
    end
end))

AzerothCompendium.QUESTREQUIREDITEMS = AzerothCompendium.QUESTREQUIREDITEMS or {}
AzerothCompendium.QUESTREQUIREDREP = AzerothCompendium.QUESTREQUIREDREP or {}

AzerothCompendium.QUESTNOTES = {
    [959] = "LID_QUESTOUTSIDESOLO",
    [2418] = "LID_QUESTLOWDROPNOTWORTH",
    [7029] = "LID_QUESTVYLETONGUE",
    [7041] = "LID_QUESTVYLETONGUE",
    [7067] = "LID_PARIAHSUMMARY",
    [7068] = "LID_QUESTOUTSIDEPOORGROUP",
    [7070] = "LID_QUESTOUTSIDEPOORGROUP",
    [93404] = "LID_QUESTROTANDREGRET",
    [93604] = "LID_QUESTAGAMAGGANSBLOOD",
    [96335] = "LID_QUESTMANIRONCHAINS",
}

AzerothCompendium.QUESTSPLITOBJECTIVES = {
    [7029] = {
        outsideItems = {
            {id = 17696, hintKey = "LID_VYLETONGUEPOOL"},
        },
        insideItems = {},
        outsideNote = "LID_VYLETONGUEOUTSIDE",
        insideNote = "LID_VYLETONGUEINSIDE",
        outsideShort = "LID_VYLETONGUEOUTSIDESHORT",
        insideShort = "LID_VYLETONGUEINSIDESHORT",
        summaryNote = "LID_QUESTVYLETONGUE",
    },
    [7041] = {
        outsideItems = {
            {id = 17696, hintKey = "LID_VYLETONGUEPOOL"},
        },
        insideItems = {},
        outsideNote = "LID_VYLETONGUEOUTSIDE",
        insideNote = "LID_VYLETONGUEINSIDE",
        outsideShort = "LID_VYLETONGUEOUTSIDESHORT",
        insideShort = "LID_VYLETONGUEINSIDESHORT",
        summaryNote = "LID_QUESTVYLETONGUE",
    },
    [7067] = {
        outsideItems = {
            {id = 17757, npc = "The Nameless Prophet", hintKey = "LID_PARIAHNAMELESS"},
            {id = 17761, npc = "Spirit of Kolk", hintKey = "LID_PARIAHKOLK"},
            {id = 17762, npc = "Spirit of Gelk", hintKey = "LID_PARIAHGELK"},
            {id = 17763, npc = "Spirit of Magra", hintKey = "LID_PARIAHMAGRA"},
        },
        insideItems = {
            {id = 17764, npc = "Spirit of Maraudos", hintKey = "LID_PARIAHMARAUDOS"},
            {id = 17765, npc = "Spirit of Veng", hintKey = "LID_PARIAHVENG"},
        },
        doneItems = {17758},
        outsideNote = "LID_PARIAHOUTSIDE",
        insideNote = "LID_PARIAHINSIDE",
        summaryNote = "LID_PARIAHSUMMARY",
    },
    [93404] = {
        insideItems = {
            {id = 258296, hintKey = "LID_ROTANDREGRETGEYSER"},
        },
        insideNote = "LID_ROTANDREGRETINSIDE",
        insideShort = "LID_ROTANDREGRETINSIDESHORT",
        afterNote = "LID_ROTANDREGRETAFTER",
        afterShort = "LID_ROTANDREGRETAFTERSHORT",
        summaryNote = "LID_QUESTROTANDREGRET",
    },
}

function AzerothCompendium:GetQuestSplitObjectives(questID)
    return AzerothCompendium.QUESTSPLITOBJECTIVES and AzerothCompendium.QUESTSPLITOBJECTIVES[questID] or nil
end

function AzerothCompendium:GetQuestSplitProgress(questID, part)
    local split = AzerothCompendium:GetQuestSplitObjectives(questID)
    if split == nil then return 0, 0, false, nil end
    local items = part == "inside" and split.insideItems or split.outsideItems
    local total = items and #items or 0
    if total == 0 then return 0, 0, false, items end
    local allDone = AzerothCompendium:IsQuestCompleted(questID) or AzerothCompendium:IsQuestReadyForTurnIn(questID)
    if not allDone then
        for _, itemID in ipairs(split.doneItems or {}) do
            if AzerothCompendium:HasAttunementKey(itemID) then
                allDone = true
                break
            end
        end
    end

    if allDone then return total, total, true, items, true end
    local owned = 0
    for _, entry in ipairs(items) do
        if AzerothCompendium:HasAttunementKey(entry.id) then owned = owned + 1 end
    end

    return owned, total, owned >= total, items, false
end

function AzerothCompendium:IsQuestSplitPartDone(questID, part)
    local _, total, done = AzerothCompendium:GetQuestSplitProgress(questID, part)

    return total > 0 and done
end

function AzerothCompendium:GetQuestSplitNote(questID, part)
    local split = AzerothCompendium:GetQuestSplitObjectives(questID)
    if split == nil then return nil end
    local key = part == "outside" and split.outsideNote or part == "inside" and split.insideNote or part == "after" and split.afterNote or split.summaryNote
    if key == nil then return nil end
    local text = AzerothCompendium:Trans(key)
    if part == "outside" or part == "inside" then
        local owned, total = AzerothCompendium:GetQuestSplitProgress(questID, part)
        if total > 0 and (AzerothCompendium:IsQuestActive(questID) or owned > 0) then
            return format("%s (%d/%d)", text, owned, total)
        end
    end

    return text
end

function AzerothCompendium:AddQuestSplitTooltipLines(questID)
    local split = AzerothCompendium:GetQuestSplitObjectives(questID)
    if split == nil then return end
    local allDone = AzerothCompendium:IsQuestCompleted(questID) or AzerothCompendium:IsQuestReadyForTurnIn(questID)
    if not allDone then
        for _, itemID in ipairs(split.doneItems or {}) do
            if AzerothCompendium:HasAttunementKey(itemID) then
                allDone = true
                break
            end
        end
    end

    for _, partInfo in ipairs({
        {"outside", "LID_QUESTTREEOUTSIDE"},
        {"inside", "LID_QUESTTREEINSTANCE"},
    }) do
        local owned, total, done, items = AzerothCompendium:GetQuestSplitProgress(questID, partInfo[1])
        if total > 0 then
            local header = format("%s (%d/%d)", AzerothCompendium:Trans(partInfo[2]), owned, total)
            GameTooltip:AddLine(header, done and 0.25 or 1, done and 1 or 0.82, done and 0.25 or 0)
            for _, entry in ipairs(items) do
                local hasItem = allDone or AzerothCompendium:HasAttunementKey(entry.id)
                local name = AzerothCompendium:GetItemDisplay(entry.id)
                if name == nil and C_Item and C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(entry.id) end
                local icon = hasItem and "Interface\\RaidFrame\\ReadyCheck-Ready" or "Interface\\RaidFrame\\ReadyCheck-NotReady"
                local left = format("|T%s:12:12:0:0|t %s", icon, name or ("#" .. entry.id))
                local right = entry.hintKey and AzerothCompendium:Trans(entry.hintKey) or entry.npc or ""
                if hasItem then
                    GameTooltip:AddDoubleLine(left, right, 0.25, 1, 0.25, 0.55, 0.85, 0.55)
                else
                    GameTooltip:AddDoubleLine(left, right, 0.92, 0.92, 0.92, 0.72, 0.72, 0.72)
                end
            end
        end
    end

    if split.afterNote ~= nil then
        GameTooltip:AddLine(AzerothCompendium:Trans("LID_QUESTTREEAFTER"), allDone and 0.25 or 1, allDone and 1 or 0.82, allDone and 0.25 or 0)
        GameTooltip:AddLine(AzerothCompendium:Trans(split.afterNote), allDone and 0.55 or 0.92, allDone and 0.85 or 0.92, allDone and 0.55 or 0.92, true)
    end
end

function AzerothCompendium:GetQuestNote(questID)
    local key = AzerothCompendium.QUESTNOTES and AzerothCompendium.QUESTNOTES[questID]
    if key == nil then return nil end

    return AzerothCompendium:Trans(key)
end

function AzerothCompendium:GetQuestObjectiveLocation(questID)
    local entry = questID and AzerothCompendium.QUESTOBJECTIVES and AzerothCompendium.QUESTOBJECTIVES[questID]
    if entry == nil or entry[1] == nil then return nil end

    return entry[1], entry[2], entry[3], entry[4]
end

function AzerothCompendium:IsQuestIgnored(questID)
    if type(ACOTABPC) ~= "table" or type(ACOTABPC.IGNOREDQUESTS) ~= "table" or questID == nil then return false end
    local ignored = ACOTABPC.IGNOREDQUESTS
    if ignored[questID] == true then return true end
    local excl = AzerothCompendium.QUESTEXCLUSIVE
    if excl ~= nil and excl[questID] ~= nil then
        for _, id in ipairs(AzerothCompendium:GetQuestVariants(questID)) do
            if ignored[id] == true then return true end
        end
    end

    return false
end

function AzerothCompendium:SetQuestIgnored(questID, state)
    if questID == nil then return end
    ACOTABPC = ACOTABPC or {}
    if type(ACOTABPC.IGNOREDQUESTS) ~= "table" then ACOTABPC.IGNOREDQUESTS = {} end
    local ignored = ACOTABPC.IGNOREDQUESTS
    local canonical = AzerothCompendium:GetQuestCanonicalID(questID)
    if state == true then
        ignored[canonical] = true
    else
        ignored[questID] = nil
        ignored[canonical] = nil
        local excl = AzerothCompendium.QUESTEXCLUSIVE
        if excl ~= nil and excl[questID] ~= nil then
            for _, id in ipairs(AzerothCompendium:GetQuestVariants(questID)) do
                ignored[id] = nil
            end
        end
    end

    AzerothCompendium:InvalidateInstanceQuests()
end

function AzerothCompendium:ToggleQuestIgnored(questID)
    local nextState = not AzerothCompendium:IsQuestIgnored(questID)
    AzerothCompendium:SetQuestIgnored(questID, nextState)

    return nextState
end

function AzerothCompendium:IsHideIgnoredQuests()
    return type(ACOTABPC) ~= "table" or ACOTABPC.QUESTHIDEIGNORED ~= false
end

function AzerothCompendium:SetHideIgnoredQuests(value)
    ACOTABPC = ACOTABPC or {}
    ACOTABPC.QUESTHIDEIGNORED = value == true
end

function AzerothCompendium:IsQuestUnavailable(questID)
    if AzerothCompendium.UNAVAILABLEQUESTS and AzerothCompendium.UNAVAILABLEQUESTS[questID] then return true end
    local holidayKey = AzerothCompendium.EVENTQUESTS and AzerothCompendium.EVENTQUESTS[questID]
    if holidayKey ~= nil and not AzerothCompendium:IsHolidayActive(holidayKey) and not AzerothCompendium:IsQuestActive(questID) then return true end
    local itemID = AzerothCompendium.ITEMGATEDQUESTS[questID]
    if itemID == nil or AzerothCompendium:IsQuestActive(questID) then return false end
    return not AzerothCompendium:HasAttunementKey(itemID)
end

function AzerothCompendium:GetItemGatedQuestState()
    local c = AzerothCompendium.PerfCache
    local now = GetTime and GetTime() or 0
    if c.gatedState ~= nil and (now - (c.gatedTime or 0)) < 0.25 then return c.gatedState end
    local mask = 0
    local bitVal = 1
    for questID in pairs(AzerothCompendium.ITEMGATEDQUESTS) do
        if not AzerothCompendium:IsQuestUnavailable(questID) then mask = mask + bitVal end
        bitVal = bitVal * 2
    end

    c.gatedState = mask
    c.gatedTime = now
    return mask
end

function AzerothCompendium:GetHolidayQuestState()
    local c = AzerothCompendium.PerfCache
    local now = GetTime and GetTime() or 0
    if c.holidayState ~= nil and (now - (c.holidayTime or 0)) < 0.25 then return c.holidayState end
    local active = AzerothCompendium.HolidayEvents.GetActive()
    local mask = 0
    local bitVal = 1
    for _, key in ipairs(AzerothCompendium.HolidayEvents.order) do
        if active[key] == true then mask = mask + bitVal end
        bitVal = bitVal * 2
    end

    local activeExtra = nil
    for questID, holidayKey in pairs(AzerothCompendium.EVENTQUESTS) do
        if active[holidayKey] ~= true and AzerothCompendium:IsQuestActive(questID) then
            activeExtra = activeExtra or {}
            tinsert(activeExtra, questID)
        end
    end

    local state = tostring(mask)
    if activeExtra then
        table.sort(activeExtra)
        state = state .. ":" .. table.concat(activeExtra, ",")
    end

    c.holidayState = state
    c.holidayTime = now
    return state
end

local instanceQuestCache = {lists = {}}
function AzerothCompendium:InvalidateInstanceQuests()
    instanceQuestCache.key = nil
    if instanceQuestCache.player then instanceQuestCache.player.key = nil end
    local c = AzerothCompendium.PerfCache
    c.gatedState = nil
    c.holidayState = nil
    c.questStatusTime = 0
    c.questCompletedTime = 0
    c.prerequisiteInstancesByQuestID = nil
    c.questInstancesByQuestID = nil
end

function AzerothCompendium:IsMaxLevelDungeonQuestLocked(inst, quest)
    if inst == nil or inst.type ~= "dungeon" or quest == nil then return false end
    local maxLevel = AzerothCompendium:GetFlavorMaxLevel()
    local playerLevel = UnitLevel and UnitLevel("player") or 0
    if playerLevel <= 0 or playerLevel >= maxLevel then return false end
    local questID = type(quest) == "table" and quest[1] or quest
    if AzerothCompendium:IsQuestActive(questID) then return false end
    local recLevel = AzerothCompendium:GetQuestRecommendedLevel(quest)
    local reqLevel = AzerothCompendium:GetQuestRequiredLevel(quest)

    return recLevel >= maxLevel and reqLevel >= maxLevel - 3 and playerLevel < reqLevel
end

function AzerothCompendium:GetInstanceQuests(inst, playerOnly)
    if inst == nil or inst.id == nil then return {} end
    local cache = instanceQuestCache
    if playerOnly then
        instanceQuestCache.player = instanceQuestCache.player or {lists = {}}
        cache = instanceQuestCache.player
    end

    local onlyOwnClass = playerOnly == true or AzerothCompendium:IsClassFilterOn() == true
    local onlyOwnProfession = playerOnly == true or AzerothCompendium:IsOnlyMyProfessions() == true
    local profKey = onlyOwnProfession and AzerothCompendium:GetPlayerProfessions().key or ""
    local alliance = playerOnly and not IsOpposingQuestSide(1) or not playerOnly and AzerothCompendium:IsQuestSideVisible(1)
    local horde = playerOnly and not IsOpposingQuestSide(2) or not playerOnly and AzerothCompendium:IsQuestSideVisible(2)
    local flavor = AzerothCompendium:GetFlavor()
    local gated = AzerothCompendium:GetItemGatedQuestState()
    local holidayState = AzerothCompendium:GetHolidayQuestState()
    local playerLevel = UnitLevel and UnitLevel("player") or 0
    local maxLevel = AzerothCompendium:GetFlavorMaxLevel(flavor)
    local levelBucket = (playerLevel <= 0 or playerLevel >= maxLevel) and maxLevel or (playerLevel >= maxLevel - 3 and playerLevel or 0)
    if cache.key ~= true or cache.flavor ~= flavor or cache.alliance ~= alliance or cache.horde ~= horde or cache.onlyOwnClass ~= onlyOwnClass or cache.onlyOwnProfession ~= onlyOwnProfession or cache.profKey ~= profKey or cache.gated ~= gated or cache.holidayState ~= holidayState or cache.levelBucket ~= levelBucket then
        wipe(cache.lists)
        cache.key = true
        cache.gated = gated
        cache.holidayState = holidayState
        cache.levelBucket = levelBucket
        cache.flavor = flavor
        cache.alliance = alliance
        cache.horde = horde
        cache.onlyOwnClass = onlyOwnClass
        cache.onlyOwnProfession = onlyOwnProfession
        cache.profKey = profKey
    end

    local cached = cache.lists[inst.id]
    if cached then return cached end
    local quests = AzerothCompendium.QUESTS and AzerothCompendium.QUESTS[inst.id] or {}
    local available = {}
    for _, quest in ipairs(quests) do
        local sideVisible = playerOnly and not IsOpposingQuestSide(quest[3]) or not playerOnly and AzerothCompendium:IsQuestSideVisible(quest[3])
        if AzerothCompendium:IsQuestForFlavor(quest[1]) and not AzerothCompendium:IsQuestUnavailable(quest[1]) and not AzerothCompendium:IsMaxLevelDungeonQuestLocked(inst, quest) and sideVisible and not AzerothCompendium:IsPlaceholderQuest(quest[1]) and (not onlyOwnClass or AzerothCompendium:IsQuestForPlayerClass(quest[1])) and (not onlyOwnProfession or AzerothCompendium:IsQuestForPlayerProfession(quest[1])) then
            tinsert(available, quest)
        end
    end

    local listed = {}
    for _, quest in ipairs(available) do
        listed[quest[1]] = true
    end

    for index = #available, 1, -1 do
        local canonical = AzerothCompendium:GetQuestCanonicalID(available[index][1], playerOnly)
        if canonical ~= available[index][1] and listed[canonical] then tremove(available, index) end
    end

    if #available > 1 then
        local levels, names = {}, {}
        for _, quest in ipairs(available) do
            levels[quest] = AzerothCompendium:GetQuestRecommendedLevel(quest)
            names[quest] = AzerothCompendium:GetQuestName(quest)
        end

        table.sort(available, function(a, b)
            local levelA, levelB = levels[a], levels[b]
            if levelA ~= levelB then return levelA < levelB end
            local nameA, nameB = names[a], names[b]
            if nameA ~= nameB then return nameA < nameB end

            return a[1] < b[1]
        end)
    end
    cache.lists[inst.id] = available

    return available
end

function AzerothCompendium:GetQuestRecommendedLevel(quest)
    if quest == nil then return 0 end
    local questID = type(quest) == "table" and quest[1] or quest
    local diffCache = AzerothCompendium.PerfCache.questDiffLevel
    local cached = diffCache[questID]
    if cached ~= nil then return cached end
    if C_QuestLog and C_QuestLog.GetQuestDifficultyLevel then
        local ok, level = pcall(C_QuestLog.GetQuestDifficultyLevel, questID)
        if ok and type(level) == "number" and level > 0 then
            diffCache[questID] = level
            return level
        end
    end
    if type(quest) == "table" and type(quest[2]) == "number" then return quest[2] end
    local data = AzerothCompendium:GetQuestDataByID(questID)
    if data and type(data[2]) == "number" then return data[2] end

    return AzerothCompendium.QUESTRECOMMENDEDLEVELS and AzerothCompendium.QUESTRECOMMENDEDLEVELS[questID] or 0
end

function AzerothCompendium:GetQuestRequiredLevel(quest)
    if quest == nil then return 0 end
    if type(quest) == "table" and type(quest[5]) == "number" then return quest[5] end
    local questID = type(quest) == "table" and quest[1] or quest
    local data = AzerothCompendium:GetQuestDataByID(questID)
    if data and type(data[5]) == "number" then return data[5] end

    return AzerothCompendium.QUESTREQUIREDLEVELS and AzerothCompendium.QUESTREQUIREDLEVELS[questID] or 0
end

AzerothCompendium.PLACEHOLDER_QUEST_PATTERNS = {"^%s*<", "<UNUSED>", "<NYI>", "<TXT>", "<DEPRECATED>", "%[UNUSED%]", "%[NYI%]", "%[PH%]", "%[DEPRECATED%]", "^zzOLD", "^ZZOLD", "^REUSE"}
local placeholderQuests = {}
local function MatchesPlaceholderPattern(name)
    if name == nil then return false end
    for _, pattern in ipairs(AzerothCompendium.PLACEHOLDER_QUEST_PATTERNS) do
        if string.find(name, pattern) then return true end
    end

    return false
end

function AzerothCompendium:IsPlaceholderQuest(questID)
    local cached = placeholderQuests[questID]
    if cached ~= nil then return cached end
    local data = AzerothCompendium:GetQuestDataByID(questID)
    local result = MatchesPlaceholderPattern(AzerothCompendium.QUESTNAMES and AzerothCompendium.QUESTNAMES[questID]) or MatchesPlaceholderPattern(data and data[4])
    placeholderQuests[questID] = result

    return result
end

function AzerothCompendium:GetQuestClasses(questID)
    local mask = AzerothCompendium.QUESTCLASSES and AzerothCompendium.QUESTCLASSES[questID]
    if type(mask) ~= "number" or mask <= 0 or bit == nil or GetClassInfo == nil then return nil end
    local classes = {}
    for classID = 1, 13 do
        if bit.band(mask, 2 ^ (classID - 1)) ~= 0 then
            local name, file = GetClassInfo(classID)
            if name and file then tinsert(classes, {name, file}) end
        end
    end

    return #classes > 0 and classes or nil
end

function AzerothCompendium:IsQuestForPlayerClass(questID)
    local mask = AzerothCompendium.QUESTCLASSES and AzerothCompendium.QUESTCLASSES[questID]
    if type(mask) ~= "number" or mask <= 0 or bit == nil then return true end
    local _, _, classID = UnitClass("player")
    if type(classID) ~= "number" then return true end

    return bit.band(mask, 2 ^ (classID - 1)) ~= 0
end

function AzerothCompendium:GetQuestClassText(questID)
    local classes = AzerothCompendium:GetQuestClasses(questID)
    if classes == nil then return nil end
    local own = AzerothCompendium:IsQuestForPlayerClass(questID)
    local names = {}
    for _, class in ipairs(classes) do
        local color = RAID_CLASS_COLORS and RAID_CLASS_COLORS[class[2]]
        if own and color and color.colorStr then
            tinsert(names, "|c" .. color.colorStr .. class[1] .. "|r")
        elseif own then
            tinsert(names, class[1])
        else
            tinsert(names, "|cffff4040" .. class[1] .. "|r")
        end
    end

    return table.concat(names, ", ")
end

function AzerothCompendium:GetQuestProfession(questID)
    local entry = AzerothCompendium.QUESTPROFESSIONS and AzerothCompendium.QUESTPROFESSIONS[questID]
    if type(entry) == "table" then return entry[1], entry[2] or 0 end
    if type(entry) == "number" and entry > 0 then return entry, 0 end

    return nil, nil
end

function AzerothCompendium:IsQuestForPlayerProfession(questID)
    local skillLine = AzerothCompendium:GetQuestProfession(questID)
    if skillLine == nil then return true end

    return AzerothCompendium:GetPlayerProfessions().lines[skillLine] == true
end

function AzerothCompendium:GetQuestProfessionText(questID)
    local skillLine, minSkill = AzerothCompendium:GetQuestProfession(questID)
    if skillLine == nil then return nil end
    local name = AzerothCompendium:GetProfessionName(skillLine)
    if name == nil then return nil end
    local label = minSkill and minSkill > 0 and format("%s (%d)", name, minSkill) or name
    local profs = AzerothCompendium:GetPlayerProfessions()
    if profs.lines[skillLine] ~= true then return "|cffff4040" .. label .. "|r" end
    local rank = profs.ranks and profs.ranks[skillLine] or 0
    if minSkill and minSkill > 0 and rank > 0 and rank < minSkill then return "|cffff9933" .. label .. "|r" end

    return "|cff66ccff" .. label .. "|r"
end

function AzerothCompendium:GetQuestRequiredItem(questID)
    local entry = AzerothCompendium.QUESTREQUIREDITEMS and AzerothCompendium.QUESTREQUIREDITEMS[questID]
    if type(entry) == "table" and type(entry[1]) == "number" and entry[1] > 0 then return entry[1], entry[2] end
    if type(entry) == "number" and entry > 0 then return entry, nil end

    return nil, nil
end

function AzerothCompendium:GetStandingIDForValue(value)
    if type(value) ~= "number" then return 4 end
    if value >= 42000 then return 8 end
    if value >= 21000 then return 7 end
    if value >= 9000 then return 6 end
    if value >= 3000 then return 5 end
    if value >= 0 then return 4 end
    if value >= -3000 then return 3 end
    if value >= -6000 then return 2 end

    return 1
end

function AzerothCompendium:GetQuestRequiredReputation(questID)
    local entry = AzerothCompendium.QUESTREQUIREDREP and AzerothCompendium.QUESTREQUIREDREP[questID]
    if type(entry) == "table" and type(entry[1]) == "number" and entry[1] > 0 then return entry[1], entry[2] or 0 end

    return nil, nil
end

function AzerothCompendium:MeetsQuestRequiredReputation(questID)
    local factionID, minValue = AzerothCompendium:GetQuestRequiredReputation(questID)
    if factionID == nil then return true, nil, nil end
    local _, _, _, _, value = AzerothCompendium:ReadReputationByID(factionID)
    if type(value) ~= "number" or (AzerothCompendium.IsSecret and AzerothCompendium:IsSecret(value)) then
        local rep = AzerothCompendium:GetFactionReputation(factionID)
        value = rep and rep.value or nil
    end

    if type(value) ~= "number" or (AzerothCompendium.IsSecret and AzerothCompendium:IsSecret(value)) then return false, factionID, minValue end

    return value >= minValue, factionID, minValue
end

function AzerothCompendium:GetQuestRequiredReputationText(questID)
    local met, factionID, minValue = AzerothCompendium:MeetsQuestRequiredReputation(questID)
    if factionID == nil then return nil, true end
    local factionName = AzerothCompendium:GetFactionName(factionID)
    local standingLabel = AzerothCompendium:GetStandingLabel(AzerothCompendium:GetStandingIDForValue(minValue))

    return format("%s - %s", factionName, standingLabel), met
end

function AzerothCompendium:GetQuestRequiredItemText(questID)
    local itemID, fallbackName = AzerothCompendium:GetQuestRequiredItem(questID)
    if itemID == nil then return nil, false end
    local name, _, quality, _, icon = AzerothCompendium:GetItemDisplay(itemID)
    if name == nil and C_Item and C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(itemID) end
    local displayName = name or fallbackName or ("Item " .. itemID)
    local owned = AzerothCompendium:HasAttunementKey(itemID)
    local colorHex
    if owned or AzerothCompendium:IsQuestActive(questID) or AzerothCompendium:IsQuestCompleted(questID) then
        local itemColor = quality and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[quality]
        colorHex = itemColor and itemColor.hex or "|cff1eff00"
    else
        colorHex = "|cffff4040"
    end
    local iconTag = icon and format("|T%s:14:14:0:0:64:64:5:59:5:59|t ", tostring(icon)) or ""

    return iconTag .. colorHex .. displayName .. "|r", owned
end

function AzerothCompendium:GetQuestName(quest)
    if quest == nil then return "" end
    local questID = quest[1]
    if C_QuestLog and C_QuestLog.GetTitleForQuestID then
        local title = C_QuestLog.GetTitleForQuestID(questID)
        if type(title) == "string" and title ~= "" then return title end
    end
    if QuestUtils_GetQuestName then
        local title = QuestUtils_GetQuestName(questID)
        if type(title) == "string" and title ~= "" then return title end
    end

    return quest[4] or ("Quest " .. questID)
end

function AzerothCompendium:GetQuestNameByID(questID)
    if C_QuestLog and C_QuestLog.GetTitleForQuestID then
        local title = C_QuestLog.GetTitleForQuestID(questID)
        if type(title) == "string" and title ~= "" then return title end
    end
    if QuestUtils_GetQuestName then
        local title = QuestUtils_GetQuestName(questID)
        if type(title) == "string" and title ~= "" then return title end
    end
    if questsByID == nil then
        questsByID = {}
        for _, quests in pairs(AzerothCompendium.QUESTS or {}) do
            for _, quest in ipairs(quests) do questsByID[quest[1]] = quest[4] end
        end
    end

    return questsByID[questID] or AzerothCompendium.QUESTNAMES and AzerothCompendium.QUESTNAMES[questID] or ("Quest " .. questID)
end

function AzerothCompendium:GetQuestDataByID(questID)
    if questDataByID == nil then
        questDataByID = {}
        for _, quests in pairs(AzerothCompendium.QUESTS or {}) do
            for _, quest in ipairs(quests) do questDataByID[quest[1]] = quest end
        end
    end

    return questDataByID[questID]
end

local function IsQuestForOpposingFaction(questID)
    if questSidesByID == nil then
        questSidesByID = {}
        for _, quests in pairs(AzerothCompendium.QUESTS or {}) do
            for _, quest in ipairs(quests) do questSidesByID[quest[1]] = quest[3] end
        end
    end
    local side = questSidesByID[questID] or AzerothCompendium.QUESTSIDES and AzerothCompendium.QUESTSIDES[questID]

    return IsOpposingQuestSide(side)
end

local questVariants = {}
local exclusivePreAnyPeers = nil
local preAnySiblings = nil
local wingToParentCache = nil

local function BuildPreAnyCaches()
    if exclusivePreAnyPeers ~= nil then return exclusivePreAnyPeers, preAnySiblings end
    exclusivePreAnyPeers = {}
    preAnySiblings = {}
    local excl = AzerothCompendium.QUESTEXCLUSIVE or {}
    local exclMap = {}
    for qid, others in pairs(excl) do
        exclMap[qid] = exclMap[qid] or {}
        for _, other in ipairs(others) do
            exclMap[qid][other] = true
            exclMap[other] = exclMap[other] or {}
            exclMap[other][qid] = true
        end
    end

    for _, list in pairs(AzerothCompendium.QUESTPREANY or {}) do
        for i = 1, #list do
            local a = list[i]
            for j = i + 1, #list do
                local b = list[j]
                preAnySiblings[a] = preAnySiblings[a] or {}
                preAnySiblings[a][b] = true
                preAnySiblings[b] = preAnySiblings[b] or {}
                preAnySiblings[b][a] = true
                if exclMap[a] and exclMap[a][b] then
                    exclusivePreAnyPeers[a] = exclusivePreAnyPeers[a] or {}
                    exclusivePreAnyPeers[a][b] = true
                    exclusivePreAnyPeers[b] = exclusivePreAnyPeers[b] or {}
                    exclusivePreAnyPeers[b][a] = true
                end
            end
        end
    end

    return exclusivePreAnyPeers, preAnySiblings
end

local function AreQuestSiblingAlternatives(a, b)
    if a == b then return true end
    local excl = AzerothCompendium.QUESTEXCLUSIVE
    if excl then
        if excl[a] then
            for _, other in ipairs(excl[a]) do
                if other == b then return true end
            end
        end
        if excl[b] then
            for _, other in ipairs(excl[b]) do
                if other == a then return true end
            end
        end
    end

    local _, siblings = BuildPreAnyCaches()
    if siblings[a] and siblings[a][b] then return true end
    local classes = AzerothCompendium.QUESTCLASSES
    if classes and bit then
        local ca, cb = classes[a], classes[b]
        if ca and cb and ca > 0 and cb > 0 and bit.band(ca, cb) == 0 then return true end
    end

    return false
end

local function IsSameInstanceID(inst, targetInstID)
    if inst == nil or targetInstID == nil then return false end
    local rootID = inst.parentID or inst.id
    if targetInstID == inst.id or targetInstID == rootID then return true end
    if wingToParentCache == nil then
        wingToParentCache = {}
        for parentID, data in pairs(AzerothCompendium.INSTANCEWINGS or {}) do
            if type(data) == "table" and type(data.wings) == "table" then
                for _, wing in ipairs(data.wings) do
                    if wing and wing.id then wingToParentCache[wing.id] = parentID end
                end
            end
        end
    end

    return wingToParentCache[targetInstID] ~= nil and wingToParentCache[targetInstID] == rootID
end

function AzerothCompendium:GetQuestBreadcrumbTarget(questID)
    return AzerothCompendium.QUESTBREADCRUMBS and AzerothCompendium.QUESTBREADCRUMBS[questID] or nil
end

function AzerothCompendium:IsQuestOptional(questID)
    return AzerothCompendium:GetQuestBreadcrumbTarget(questID) ~= nil
end

function AzerothCompendium:IsQuestBreadcrumbSkipped(questID, node)
    local targetID = AzerothCompendium:GetQuestBreadcrumbTarget(questID)
    if targetID == nil then return false end
    if AzerothCompendium:IsQuestCompleted(questID) or AzerothCompendium:IsQuestActive(questID) then return false end
    if AzerothCompendium:IsQuestCompleted(targetID) or AzerothCompendium:IsQuestActive(targetID) then return true end
    if node ~= nil and node.children then
        local seen, stack = {[node] = true}, {}
        for _, child in ipairs(node.children) do
            if not seen[child] then
                seen[child] = true
                tinsert(stack, child)
            end
        end
        while #stack > 0 do
            local cur = tremove(stack)
            if cur.id ~= questID and not cur.step and (AzerothCompendium:IsQuestCompleted(cur.id) or AzerothCompendium:IsQuestActive(cur.id)) then return true end
            for _, child in ipairs(cur.children or {}) do
                if not seen[child] then
                    seen[child] = true
                    tinsert(stack, child)
                end
            end
        end
    end

    return false
end

function AzerothCompendium:GetQuestVariants(questID)
    local variants = questVariants[questID]
    if variants then return variants end
    local excl = AzerothCompendium.QUESTEXCLUSIVE
    if excl == nil or excl[questID] == nil then
        variants = {questID}
        questVariants[questID] = variants
        return variants
    end

    local names = AzerothCompendium.QUESTNAMES or {}
    local peers = BuildPreAnyCaches()
    local seen = {[questID] = true}
    local queue = {questID}
    variants = {questID}
    while #queue > 0 do
        local cur = tremove(queue)
        local curName = names[cur]
        for _, other in ipairs(excl[cur] or {}) do
            if not seen[other] and ((curName ~= nil and names[other] == curName) or (peers[cur] and peers[cur][other])) then
                seen[other] = true
                tinsert(variants, other)
                tinsert(queue, other)
            end
        end
    end

    table.sort(variants)
    for _, id in ipairs(variants) do
        questVariants[id] = variants
    end

    return variants
end

function AzerothCompendium:IsQuestFlaggedDone(questID)
    if C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted then
        local ok, completed = pcall(C_QuestLog.IsQuestFlaggedCompleted, questID)
        if ok then return completed == true end
    end
    if IsQuestFlaggedCompleted then
        local ok, completed = pcall(IsQuestFlaggedCompleted, questID)
        if ok then return completed == true end
    end

    return false
end

function AzerothCompendium:IsQuestTurnedInBefore(questID)
    local turnedIn = type(ACOTABPC) == "table" and ACOTABPC["QUESTSTURNEDIN"]
    return type(turnedIn) == "table" and turnedIn[questID] == true
end

local function IsSingleQuestCompleted(questID)
    if IsQuestForOpposingFaction(questID) then return false end
    return AzerothCompendium:IsQuestFlaggedDone(questID) or AzerothCompendium:IsQuestTurnedInBefore(questID)
end

AzerothCompendium.QuestTurnIns = {
    frame = CreateFrame("Frame"),
}

AzerothCompendium:RegisterEvent(AzerothCompendium.QuestTurnIns.frame, "PLAYER_LOGIN")
AzerothCompendium:RegisterEvent(AzerothCompendium.QuestTurnIns.frame, "PLAYER_ENTERING_WORLD")
AzerothCompendium:RegisterEvent(AzerothCompendium.QuestTurnIns.frame, "QUEST_TURNED_IN")
AzerothCompendium:RegisterEvent(AzerothCompendium.QuestTurnIns.frame, "QUEST_LOG_UPDATE")
AzerothCompendium:RegisterEvent(AzerothCompendium.QuestTurnIns.frame, "QUEST_ACCEPTED")
AzerothCompendium:RegisterEvent(AzerothCompendium.QuestTurnIns.frame, "QUEST_REMOVED")
AzerothCompendium:RegisterEvent(AzerothCompendium.QuestTurnIns.frame, "UNIT_QUEST_LOG_CHANGED", "player")
AzerothCompendium.QuestTurnIns.frame:SetScript("OnEvent", AzerothCompendium.ProfileEvent("core QuestTurnIns", function(_, event, questID)
    local c = AzerothCompendium.PerfCache
    if event == "PLAYER_ENTERING_WORLD" then
        c.questStatusTime = 0
        c.questCompletedTime = 0
        return
    end

    if event == "QUEST_LOG_UPDATE" or event == "QUEST_ACCEPTED" or event == "QUEST_REMOVED" or event == "UNIT_QUEST_LOG_CHANGED" then
        c.questStatusTime = 0
        return
    end

    ACOTABPC = ACOTABPC or {}
    if type(ACOTABPC["QUESTSTURNEDIN"]) ~= "table" then ACOTABPC["QUESTSTURNEDIN"] = {} end
    local turnedIn = ACOTABPC["QUESTSTURNEDIN"]
    if event == "PLAYER_LOGIN" then
        c.questStatusTime = 0
        c.questCompletedTime = 0
        for id in pairs(turnedIn) do
            if AzerothCompendium:IsQuestFlaggedDone(id) then turnedIn[id] = nil end
        end

        return
    end

    c.questStatusTime = 0
    questID = tonumber(questID)
    if questID == nil or questID <= 0 then return end
    turnedIn[questID] = true
    c.qCompleted[questID] = nil
    local excl = AzerothCompendium.QUESTEXCLUSIVE
    if excl ~= nil and excl[questID] ~= nil then
        for _, id in ipairs(AzerothCompendium:GetQuestVariants(questID)) do
            c.qCompleted[id] = nil
        end
    end
end))

function AzerothCompendium:IsQuestCompleted(questID)
    local c = AzerothCompendium.PerfCache
    local now = GetTime and GetTime() or 0
    if c.questCompletedTime == 0 or (now - c.questCompletedTime) >= 15 then
        wipe(c.qCompleted)
        c.questCompletedTime = now
    end

    local cached = c.qCompleted[questID]
    if cached ~= nil then return cached end
    local result = false
    local excl = AzerothCompendium.QUESTEXCLUSIVE
    if excl == nil or excl[questID] == nil then
        result = IsSingleQuestCompleted(questID)
    else
        for _, id in ipairs(AzerothCompendium:GetQuestVariants(questID)) do
            if IsSingleQuestCompleted(id) then
                result = true
                break
            end
        end
    end

    c.qCompleted[questID] = result
    return result
end

local function IsSingleQuestActive(questID)
    if IsQuestForOpposingFaction(questID) then return false end
    if C_QuestLog and C_QuestLog.IsOnQuest then
        local ok, active = pcall(C_QuestLog.IsOnQuest, questID)
        if ok then return active == true end
    end
    if GetQuestLogIndexByID then
        local ok, index = pcall(GetQuestLogIndexByID, questID)
        if ok then return type(index) == "number" and index > 0 end
    end

    return false
end

function AzerothCompendium:IsQuestActive(questID)
    local c = AzerothCompendium.PerfCache
    local now = GetTime and GetTime() or 0
    if c.questStatusTime == 0 or (now - c.questStatusTime) >= 2 then
        wipe(c.qActive)
        wipe(c.qReady)
        c.questStatusTime = now
    end

    local cached = c.qActive[questID]
    if cached ~= nil then return cached end
    local result = false
    local excl = AzerothCompendium.QUESTEXCLUSIVE
    if excl == nil or excl[questID] == nil then
        result = IsSingleQuestActive(questID)
    else
        for _, id in ipairs(AzerothCompendium:GetQuestVariants(questID)) do
            if IsSingleQuestActive(id) then
                result = true
                break
            end
        end
    end

    c.qActive[questID] = result
    return result
end

function AzerothCompendium:GetActiveQuestID(questID)
    if IsSingleQuestActive(questID) then return questID end
    local excl = AzerothCompendium.QUESTEXCLUSIVE
    if excl ~= nil and excl[questID] ~= nil then
        for _, id in ipairs(AzerothCompendium:GetQuestVariants(questID)) do
            if IsSingleQuestActive(id) then return id end
        end
    end

    return nil
end

local function IsSingleQuestReadyForTurnIn(questID)
    if not IsSingleQuestActive(questID) then return false end
    if C_QuestLog then
        for _, name in ipairs({"ReadyForTurnIn", "IsComplete"}) do
            local fn = C_QuestLog[name]
            if type(fn) == "function" then
                local ok, done = pcall(fn, questID)
                if ok and done ~= nil then return done == true end
            end
        end
    end

    if GetQuestLogIndexByID and GetQuestLogTitle then
        local ok, index = pcall(GetQuestLogIndexByID, questID)
        if ok and type(index) == "number" and index > 0 then
            local isComplete = select(6, GetQuestLogTitle(index))

            return isComplete == 1 or isComplete == true
        end
    end

    return false
end

function AzerothCompendium:IsQuestReadyForTurnIn(questID)
    local c = AzerothCompendium.PerfCache
    local now = GetTime and GetTime() or 0
    if c.questStatusTime == 0 or (now - c.questStatusTime) >= 2 then
        wipe(c.qActive)
        wipe(c.qReady)
        c.questStatusTime = now
    end

    local cached = c.qReady[questID]
    if cached ~= nil then return cached end
    local result = false
    local excl = AzerothCompendium.QUESTEXCLUSIVE
    if excl == nil or excl[questID] == nil then
        result = IsSingleQuestReadyForTurnIn(questID)
    else
        for _, id in ipairs(AzerothCompendium:GetQuestVariants(questID)) do
            if IsSingleQuestReadyForTurnIn(id) then
                result = true
                break
            end
        end
    end

    c.qReady[questID] = result
    return result
end

function AzerothCompendium:GetQuestChain(questID)
    local quests = {}
    local seen = {}
    local visiting = {}
    local function AddQuest(id, depth, prerequisiteChain)
        if not AzerothCompendium:IsQuestForFlavor(id) then return end
        if AzerothCompendium:IsQuestUnavailable(id) then return end
        if seen[id] or visiting[id] then return end
        visiting[id] = true
        local prerequisites = AzerothCompendium.QUESTPREREQUISITES and AzerothCompendium.QUESTPREREQUISITES[id]
        for _, prerequisiteID in ipairs(prerequisites or {}) do
            AddQuest(prerequisiteID, prerequisiteChain and depth or depth + 1, true)
        end
        local nested = AzerothCompendium.QUESTCHAINS and AzerothCompendium.QUESTCHAINS[id]
        for _, nestedID in ipairs(nested or {}) do
            if nestedID ~= id then AddQuest(nestedID, depth, prerequisiteChain) end
        end
        if seen[id] then return end
        seen[id] = true
        local startItem = AzerothCompendium.QUESTSTARTITEMS and AzerothCompendium.QUESTSTARTITEMS[id]
        tinsert(quests, {id, AzerothCompendium:GetQuestNameByID(id), #quests + 1, startItem and startItem[1], depth})
    end
    local ids = AzerothCompendium.QUESTCHAINS and AzerothCompendium.QUESTCHAINS[questID] or {questID}
    for _, id in ipairs(ids) do
        AddQuest(id, 0)
    end
    local maxDepth = 0
    for _, quest in ipairs(quests) do
        if quest[5] > maxDepth then maxDepth = quest[5] end
    end
    for _, quest in ipairs(quests) do
        quest[6] = quest[5]
        quest[5] = maxDepth - quest[5]
    end

    return quests
end

function AzerothCompendium:GetQuestRewards(questID)
    return AzerothCompendium.QUESTREWARDS and AzerothCompendium.QUESTREWARDS[questID]
end

function AzerothCompendium:GetQuestRewardXP(questID)
    local rewards = AzerothCompendium:GetQuestRewards(questID)
    local baseXP = rewards and rewards.xp or 0
    if AzerothCompendium:GetFlavor() ~= FLAVOR_FOREVER then return baseXP end

    local tunedXP = AzerothCompendium.QUESTXPFOREVERTUNING and AzerothCompendium.QUESTXPFOREVERTUNING[questID]
    if type(GetQuestLogRewardXP) == "function" then
        local ok, liveXP = pcall(GetQuestLogRewardXP, questID)
        if ok and type(liveXP) == "number" and not AzerothCompendium:IsSecret(liveXP) and liveXP > 0 then
            if tunedXP and liveXP == baseXP then return tunedXP end

            return liveXP
        end
    end

    return tunedXP or baseXP
end

local function IsQuestHidden(questID, playerOnly)
    if not AzerothCompendium:IsQuestForFlavor(questID) then return true end
    if AzerothCompendium:IsQuestUnavailable(questID) then return true end
    if AzerothCompendium:IsPlaceholderQuest(questID) then return true end

    local quest = AzerothCompendium:GetQuestDataByID(questID)
    if quest == nil and not (AzerothCompendium.QUESTNAMES and AzerothCompendium.QUESTNAMES[questID]) then return true end

    local side = quest and quest[3] or AzerothCompendium.QUESTSIDES and AzerothCompendium.QUESTSIDES[questID]
    if playerOnly then return IsOpposingQuestSide(side) end

    return not AzerothCompendium:IsQuestSideVisible(side)
end

function AzerothCompendium:GetQuestCanonicalID(questID, playerOnly)
    local excl = AzerothCompendium.QUESTEXCLUSIVE
    if excl == nil or excl[questID] == nil then return questID end
    local variants = AzerothCompendium:GetQuestVariants(questID)
    if #variants == 1 then return questID end
    local activeFallback = nil
    local classFallback = nil
    local fallback = nil
    for _, id in ipairs(variants) do
        if not IsQuestHidden(id, playerOnly) then
            local forClass = AzerothCompendium:IsQuestForPlayerClass(id)
            if IsSingleQuestCompleted(id) or IsSingleQuestActive(id) then
                if forClass then return id end
                activeFallback = activeFallback or id
            end
            if forClass and classFallback == nil then classFallback = id end
            fallback = fallback or id
        end
    end

    return activeFallback or classFallback or fallback or questID
end

local questFollowUps = nil
local function GetQuestFollowUps()
    if questFollowUps then return questFollowUps end
    questFollowUps = {}
    local seen = {}
    local function Add(parentID, childID)
        if parentID == childID then return end
        seen[parentID] = seen[parentID] or {}
        if seen[parentID][childID] then return end
        seen[parentID][childID] = true
        questFollowUps[parentID] = questFollowUps[parentID] or {}
        tinsert(questFollowUps[parentID], childID)
    end

    local function AddParents(parents, childID)
        for _, parentID in ipairs(parents) do
            if not AreQuestSiblingAlternatives(parentID, childID) then Add(parentID, childID) end
        end
    end

    for _, chain in pairs(AzerothCompendium.QUESTCHAINS or {}) do
        local prevPrev = nil
        local prevGroup = {}
        for _, chainID in ipairs(chain) do
            if #prevGroup > 0 and AreQuestSiblingAlternatives(prevGroup[1], chainID) then
                if prevPrev then AddParents(prevPrev, chainID) end
                tinsert(prevGroup, chainID)
            else
                AddParents(prevGroup, chainID)
                prevPrev = prevGroup
                prevGroup = {chainID}
            end
        end
    end

    for childID, prerequisites in pairs(AzerothCompendium.QUESTPREREQUISITES or {}) do
        for _, parentID in ipairs(prerequisites) do
            Add(parentID, childID)
        end
    end

    for parentID, children in pairs(AzerothCompendium.QUESTFOLLOWUPS or {}) do
        for _, childID in ipairs(children) do
            Add(parentID, childID)
        end
    end

    return questFollowUps
end

function AzerothCompendium:GetInstanceByID(id)
    for _, inst in ipairs(AzerothCompendium.INSTANCES or {}) do
        if inst.id == id then return inst end
    end

    return nil
end

function AzerothCompendium:GetVendorByFactionID(factionID)
    if factionID == nil then return nil end
    for _, inst in ipairs(AzerothCompendium.VENDORS or {}) do
        if inst.factionID == factionID then return inst end
    end

    return nil
end

AzerothCompendium.STANDING_LABELS = {"Hated", "Hostile", "Unfriendly", "Neutral", "Friendly", "Honored", "Revered", "Exalted"}

function AzerothCompendium:GetStandingLabel(standing)
    if type(standing) ~= "number" then return "" end
    if UnitSex and UnitSex("player") == 3 then
        local female = _G["FACTION_STANDING_LABEL" .. standing .. "_FEMALE"]
        if type(female) == "string" and female ~= "" then return female end
    end

    local label = _G["FACTION_STANDING_LABEL" .. standing]
    if type(label) == "string" and label ~= "" then return label end

    return AzerothCompendium.STANDING_LABELS[standing] or tostring(standing)
end

function AzerothCompendium:GetFactionName(factionID)
    if factionID == nil then return "" end
    local rep = AzerothCompendium:GetFactionReputation(factionID)
    if rep and type(rep.name) == "string" and rep.name ~= "" then return rep.name end
    local name = AzerothCompendium:ReadReputationByID(factionID)
    if type(name) == "string" and name ~= "" then return name end
    local vendor = AzerothCompendium:GetVendorByFactionID(factionID)

    return vendor and vendor.name or ("Faction " .. tostring(factionID))
end

function AzerothCompendium:HasAttunementStanding(factionID, standing)
    if factionID == nil or standing == nil then return true, nil end
    local rep = AzerothCompendium:GetFactionReputation(factionID)
    if rep == nil or type(rep.standing) ~= "number" then return false, rep end

    return rep.standing >= standing, rep
end

function AzerothCompendium:GetInstanceFaction(inst)
    if inst == nil then return nil end
    if inst.factionID ~= nil then return inst.factionID end
    local attunement = AzerothCompendium:GetAttunement(inst)

    return attunement and attunement.factionID or nil
end

function AzerothCompendium:GetBossUnlock(inst, boss)
    if inst == nil or boss == nil or boss.all or boss.trash then return nil end
    local attunement = AzerothCompendium:GetAttunement(inst)
    if attunement == nil then return nil end
    if attunement.summonsBoss ~= nil then
        for _, npcID in ipairs(boss.npcs or {}) do
            if npcID == attunement.summonsBoss then return attunement end
        end
    end

    if attunement.unlocksBosses ~= nil then
        for _, targetID in ipairs(attunement.unlocksBosses) do
            for _, npcID in ipairs(boss.npcs or {}) do
                if npcID == targetID then return attunement end
            end
        end
    end

    return nil
end

function AzerothCompendium:CountAttunementShards(shards)
    local owned, total = 0, 0
    for _, itemID in ipairs(shards or {}) do
        total = total + 1
        if AzerothCompendium:HasAttunementKey(itemID) then owned = owned + 1 end
    end

    return owned, total
end

function AzerothCompendium:GetAttunement(inst)
    if inst == nil or inst.id == nil then return nil end

    return AzerothCompendium.ATTUNEMENTS and AzerothCompendium.ATTUNEMENTS[inst.id]
end

function AzerothCompendium:RequiresAttunement(inst)
    local attunement = AzerothCompendium:GetAttunement(inst)

    return attunement ~= nil and attunement.opens == nil and attunement.optional ~= true
end

function AzerothCompendium:IsAttunementStepDone(step)
    if step == nil then return false end
    for _, itemID in ipairs(step.doneItems or {}) do
        if AzerothCompendium:HasAttunementKey(itemID) then return true end
    end

    for _, questID in ipairs(step.doneQuests or {}) do
        if AzerothCompendium:IsQuestCompleted(questID) then return true end
    end

    if step.item == nil and step.factionID ~= nil and step.standing ~= nil then
        return AzerothCompendium:HasAttunementStanding(step.factionID, step.standing)
    end

    return false
end

function AzerothCompendium:GetAttunementStepName(step)
    if step == nil then return "" end
    if step.item ~= nil then
        local name = AzerothCompendium:GetItemDisplay(step.item)
        if name == nil and C_Item and C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(step.item) end
        if type(name) == "string" and name ~= "" then return name end
    end

    if step.factionID ~= nil then
        local factionName = AzerothCompendium:GetFactionName(step.factionID)
        if step.standing ~= nil then return format("%s (%s)", factionName, AzerothCompendium:GetStandingLabel(step.standing)) end

        return factionName
    end

    if step.titleKey then return AzerothCompendium:Trans(step.titleKey) end

    return step.fallbackName or ""
end

AzerothCompendium.BankItems = {
    open = false,
    frame = CreateFrame("Frame"),
}

function AzerothCompendium:GetOwnedItemCount(itemID, includeBank)
    if itemID == nil then return 0 end
    local getCount = C_Item and C_Item.GetItemCount or GetItemCount
    if getCount == nil then return 0 end
    local ok, count
    if includeBank then
        ok, count = pcall(getCount, itemID, true, false, true)
        if not ok then ok, count = pcall(getCount, itemID, true) end
    else
        ok, count = pcall(getCount, itemID)
    end
    if not ok or type(count) ~= "number" or (issecretvalue ~= nil and issecretvalue(count)) then return 0 end

    return count
end

function AzerothCompendium:HasKeyringItem(itemID)
    if itemID == nil then return false end
    local container = KEYRING_CONTAINER or -2
    local getSlots = C_Container and C_Container.GetContainerNumSlots or GetContainerNumSlots
    local getItemID = C_Container and C_Container.GetContainerItemID or GetContainerItemID
    if getSlots == nil or getItemID == nil then return false end
    local ok, slots = pcall(getSlots, container)
    if not ok or type(slots) ~= "number" then return false end
    for slot = 1, slots do
        local okItem, id = pcall(getItemID, container, slot)
        if okItem and id == itemID then return true end
    end

    return false
end

function AzerothCompendium:ScanBankItems()
    if AzerothCompendium.BankItems.open ~= true then return false end
    local getSlots = C_Container and C_Container.GetContainerNumSlots or GetContainerNumSlots
    local getItemID = C_Container and C_Container.GetContainerItemID or GetContainerItemID
    if getSlots == nil or getItemID == nil then return false end
    local items = {}
    local scannedAny = false
    local seenBags = {}
    local function ScanContainer(bag)
        if type(bag) ~= "number" or seenBags[bag] then return end
        seenBags[bag] = true
        local ok, slots = pcall(getSlots, bag)
        if not ok or type(slots) ~= "number" or slots <= 0 then return end
        scannedAny = true
        for slot = 1, slots do
            local okItem, id = pcall(getItemID, bag, slot)
            if okItem and type(id) == "number" then items[id] = true end
        end
    end

    ScanContainer(BANK_CONTAINER or -1)
    if type(REAGENTBANK_CONTAINER) == "number" then ScanContainer(REAGENTBANK_CONTAINER) end
    local firstBankBag = (NUM_BAG_SLOTS or 4) + (NUM_REAGENTBAG_SLOTS or 0) + 1
    local numBankBags = NUM_BANKBAGSLOTS or 7
    for bag = firstBankBag, firstBankBag + numBankBags - 1 do
        ScanContainer(bag)
    end
    if Enum and Enum.BagIndex then
        for i = 1, 6 do
            local tabBag = Enum.BagIndex["CharacterBankTab_" .. i]
            if type(tabBag) == "number" then ScanContainer(tabBag) end
        end
    end

    if not scannedAny then return false end
    ACOTABPC = ACOTABPC or {}
    ACOTABPC.BANKITEMS = items

    return true
end

function AzerothCompendium:HasCachedBankItem(itemID)
    if itemID == nil or type(ACOTABPC) ~= "table" then return false end
    if type(ACOTABPC.BANKITEMS) == "table" then return ACOTABPC.BANKITEMS[itemID] == true end
    if type(ACOTABPC.LIBRARYBOOKS) == "table" and type(ACOTABPC.LIBRARYBOOKS.bank) == "table" then
        return ACOTABPC.LIBRARYBOOKS.bank[itemID] == true
    end

    return false
end

for _, bankEvent in ipairs({"BANKFRAME_OPENED", "BANKFRAME_CLOSED", "PLAYERBANKSLOTS_CHANGED", "PLAYERBANKBAGSLOTS_CHANGED", "PLAYERREAGENTBANKSLOTS_CHANGED", "BAG_UPDATE_DELAYED"}) do
    pcall(AzerothCompendium.BankItems.frame.RegisterEvent, AzerothCompendium.BankItems.frame, bankEvent)
end

AzerothCompendium.BankItems.frame:SetScript("OnEvent", AzerothCompendium.ProfileEvent("core BankItems", function(_, event)
    if event == "BANKFRAME_OPENED" then
        AzerothCompendium.BankItems.open = true
        AzerothCompendium:ScanBankItems()
    elseif event == "BANKFRAME_CLOSED" then
        AzerothCompendium.BankItems.open = false
    elseif AzerothCompendium.BankItems.open == true then
        AzerothCompendium:ScanBankItems()
    end
end))

function AzerothCompendium:HasAttunementKey(itemID)
    if itemID == nil then return false, false end
    if AzerothCompendium:GetOwnedItemCount(itemID, false) > 0 then return true, false end
    if AzerothCompendium:HasKeyringItem(itemID) then return true, false end
    if AzerothCompendium:GetOwnedItemCount(itemID, true) > 0 then return true, true end
    if AzerothCompendium:HasCachedBankItem(itemID) then return true, true end

    return false, false
end

function AzerothCompendium:FormatAttunementKeyStatus(hasKey, inBank)
    if not hasKey then return AzerothCompendium:Trans("LID_ATTUNENOKEY") end
    local text = AzerothCompendium:Trans("LID_ATTUNEHASKEY")
    if inBank then
        local bankText = AzerothCompendium:Trans("LID_LIBRARY_bank")
        if type(bankText) == "string" and bankText ~= "" and bankText ~= "LID_LIBRARY_bank" then
            return format("%s (%s)", text, bankText)
        end
    end

    return text
end

function AzerothCompendium:IsAttuned(inst)
    if not AzerothCompendium:RequiresAttunement(inst) then return true end
    local attunement = AzerothCompendium:GetAttunement(inst)
    if attunement.key ~= nil and AzerothCompendium:HasAttunementKey(attunement.key) then return true end
    for _, questID in ipairs(attunement.done or {}) do
        if AzerothCompendium:IsQuestCompleted(questID) then return true end
    end

    return attunement.key == nil
end

function AzerothCompendium:GetSetItemQuestID(itemID, boss)
    local raw = AzerothCompendium.SETITEMQUESTS and AzerothCompendium.SETITEMQUESTS[itemID]
    if raw == nil then return nil end
    local list = type(raw) == "table" and raw or {raw}
    local mask = boss and boss.classMask or nil
    local fallback = nil
    for _, qid in ipairs(list) do
        if AzerothCompendium:IsQuestForFlavor(qid) and not AzerothCompendium:IsQuestUnavailable(qid) then
            local side = AzerothCompendium.QUESTSIDES and AzerothCompendium.QUESTSIDES[qid]
            if AzerothCompendium:IsQuestSideVisible(side) then
                local qClass = AzerothCompendium.QUESTCLASSES and AzerothCompendium.QUESTCLASSES[qid]
                local classOK = true
                if qClass and mask and bit then
                    classOK = bit.band(mask, qClass) ~= 0
                elseif qClass then
                    classOK = AzerothCompendium:IsQuestForPlayerClass(qid)
                end

                if classOK then return qid end
                if fallback == nil then fallback = qid end
            end
        end
    end

    return fallback
end

function AzerothCompendium:GetSetItemDropSource(itemID)
    local flavor = AzerothCompendium:GetFlavor()
    local c = AzerothCompendium.PerfCache
    if c.setItemDrops == nil or c.setItemDropsFlavor ~= flavor then
        local map = {}
        for _, inst in ipairs(AzerothCompendium.INSTANCES or {}) do
            local ok = not AzerothCompendium:IsForeverHiddenInstance(inst) and AzerothCompendium:IsInstanceInFlavor(inst) and (flavor == FLAVOR_FOREVER or not inst.forever)
            if ok and not inst.vendor then
                local instName = AzerothCompendium:GetInstanceName(inst)
                for _, boss in ipairs(inst.bosses or {}) do
                    local bossName = AzerothCompendium:GetBossName(boss)
                    for _, entry in ipairs(boss.loot or {}) do
                        local id = entry[1]
                        if id and (map[id] == nil or map[id].trash and not boss.trash) then
                            map[id] = {
                                text = bossName .. " · " .. instName,
                                trash = boss.trash == true,
                            }
                        end
                    end
                end
            end
        end

        c.setItemDrops = map
        c.setItemDropsFlavor = flavor
    end

    local hit = c.setItemDrops[itemID]
    return hit and hit.text or nil
end

function AzerothCompendium:GetSetItemSourceText(itemID, boss)
    local questID = AzerothCompendium:GetSetItemQuestID(itemID, boss)
    if questID ~= nil then
        local name = AzerothCompendium:GetQuestNameByID(questID)
        return format("|TInterface\\GossipFrame\\ActiveQuestIcon:13:13:0:0|t %s", name), questID, name
    end

    local drop = AzerothCompendium:GetSetItemDropSource(itemID)
    if drop ~= nil then return drop, nil, drop end
    return nil, nil, nil
end

function AzerothCompendium:GetSetQuests(inst, boss)
    if inst == nil or inst.type ~= "sets" then return {} end
    local ids, seen = {}, {}
    local function Add(qid)
        if type(qid) ~= "number" or seen[qid] then return end
        seen[qid] = true
        tinsert(ids, qid)
    end

    if boss then
        for _, entry in ipairs(boss.loot or {}) do
            local raw = AzerothCompendium.SETITEMQUESTS and AzerothCompendium.SETITEMQUESTS[entry[1]]
            if type(raw) == "table" then
                for _, qid in ipairs(raw) do Add(qid) end
            elseif type(raw) == "number" then
                Add(raw)
            end
        end
    else
        for _, qid in ipairs(AzerothCompendium.SETQUESTS and AzerothCompendium.SETQUESTS[inst.id] or {}) do
            Add(qid)
        end

        for _, entryBoss in ipairs(inst.bosses or {}) do
            for _, entry in ipairs(entryBoss.loot or {}) do
                local raw = AzerothCompendium.SETITEMQUESTS and AzerothCompendium.SETITEMQUESTS[entry[1]]
                if type(raw) == "table" then
                    for _, qid in ipairs(raw) do Add(qid) end
                elseif type(raw) == "number" then
                    Add(raw)
                end
            end
        end
    end

    local mask = boss and boss.classMask or nil
    local onlyOwnClass = mask == nil and AzerothCompendium:IsClassFilterOn() == true
    local onlyOwnProfession = AzerothCompendium:IsOnlyMyProfessions() == true
    local available = {}
    for _, qid in ipairs(ids) do
        local side = AzerothCompendium.QUESTSIDES and AzerothCompendium.QUESTSIDES[qid] or 3
        local qClass = AzerothCompendium.QUESTCLASSES and AzerothCompendium.QUESTCLASSES[qid]
        local classOK = true
        if qClass and mask and bit then
            classOK = bit.band(mask, qClass) ~= 0
        elseif onlyOwnClass then
            classOK = AzerothCompendium:IsQuestForPlayerClass(qid)
        end

        if AzerothCompendium:IsQuestForFlavor(qid) and not AzerothCompendium:IsQuestUnavailable(qid) and AzerothCompendium:IsQuestSideVisible(side) and classOK and (not onlyOwnProfession or AzerothCompendium:IsQuestForPlayerProfession(qid)) then
            local data = AzerothCompendium:GetQuestDataByID(qid) or {
                qid,
                AzerothCompendium.QUESTRECOMMENDEDLEVELS and AzerothCompendium.QUESTRECOMMENDEDLEVELS[qid] or 60,
                side,
                AzerothCompendium:GetQuestNameByID(qid),
                AzerothCompendium.QUESTREQUIREDLEVELS and AzerothCompendium.QUESTREQUIREDLEVELS[qid] or 58
            }
            tinsert(available, data)
        end
    end

    return available
end

function AzerothCompendium:HasSetQuests(inst, boss)
    return inst ~= nil and inst.type == "sets" and #AzerothCompendium:GetSetQuests(inst, boss) > 0
end

function AzerothCompendium:GetSetQuestGraph(inst, boss, filter, hideCompleted, hideIgnored)
    local quests = AzerothCompendium:GetSetQuests(inst, boss)
    local mask = boss and boss.classMask or nil
    if mask == nil and bit then
        local derived = 0
        for _, quest in ipairs(quests) do
            local qClass = AzerothCompendium.QUESTCLASSES and AzerothCompendium.QUESTCLASSES[quest[1]]
            if qClass then derived = bit.bor(derived, qClass) end
        end

        if derived > 0 then mask = derived end
    end

    return AzerothCompendium:GetInstanceQuestGraph(inst, filter, hideCompleted, false, quests, mask, hideIgnored)
end

function AzerothCompendium:GetInstanceQuestGraph(inst, filter, hideCompleted, playerOnly, customQuests, classMask, hideIgnored)
    local nodes = {}
    local list = {}
    local inInstance = {}
    local onlyOwnClass = customQuests == nil and (playerOnly == true or AzerothCompendium:IsClassFilterOn() == true)
    local onlyOwnProfession = playerOnly == true or AzerothCompendium:IsOnlyMyProfessions() == true
    local hiddenByInst = AzerothCompendium.HIDDENINSTANCEQUESTS
    local instHidden = hiddenByInst and inst and (hiddenByInst[inst.id] or (inst.parentID and hiddenByInst[inst.parentID])) or nil
    local hiddenCache = {}
    local function IsHidden(questID)
        local cached = hiddenCache[questID]
        if cached ~= nil then return cached end
        if instHidden and instHidden[questID] then
            hiddenCache[questID] = true
            return true
        end

        local classHidden = false
        if classMask and bit then
            local qClass = AzerothCompendium.QUESTCLASSES and AzerothCompendium.QUESTCLASSES[questID]
            if qClass and bit.band(classMask, qClass) == 0 then classHidden = true end
        elseif onlyOwnClass then
            classHidden = not AzerothCompendium:IsQuestForPlayerClass(questID)
        end

        local profHidden = onlyOwnProfession and not AzerothCompendium:IsQuestForPlayerProfession(questID)
        local maxLevelHidden = customQuests == nil and AzerothCompendium:IsMaxLevelDungeonQuestLocked(inst, questID)
        local hidden = IsQuestHidden(questID, playerOnly) or classHidden or profHidden or maxLevelHidden
        hiddenCache[questID] = hidden
        return hidden
    end

    local excl = AzerothCompendium.QUESTEXCLUSIVE
    local canonicalCache = {}
    local function Canonical(id)
        if excl == nil or excl[id] == nil then return id end
        local cached = canonicalCache[id]
        if cached ~= nil then return cached end
        cached = AzerothCompendium:GetQuestCanonicalID(id, playerOnly)
        canonicalCache[id] = cached
        return cached
    end

    for _, quest in ipairs(customQuests or AzerothCompendium:GetInstanceQuests(inst, playerOnly)) do
        inInstance[quest[1]] = quest
    end

    local function GetNode(id)
        id = Canonical(id)
        local node = nodes[id]
        if node == nil then
            node = {
                id = id,
                quest = inInstance[id] or AzerothCompendium:GetQuestDataByID(id),
                instance = inInstance[id] ~= nil,
                parents = {},
                children = {},
                parentSet = {}
            }

            nodes[id] = node
            tinsert(list, node)
        end

        return node
    end

    local function Link(parentID, childID)
        parentID = Canonical(parentID)
        childID = Canonical(childID)
        if parentID == childID then return end
        local child = GetNode(childID)
        if child.parentSet[parentID] then return end
        local parent = GetNode(parentID)
        child.parentSet[parentID] = true
        tinsert(child.parents, parent)
        tinsert(parent.children, child)
    end

    local function LinkParents(parents, childID)
        if parents == nil then return end
        for _, parentID in ipairs(parents) do
            if not AreQuestSiblingAlternatives(parentID, childID) then Link(parentID, childID) end
        end
    end

    local visited = {}
    local function Visit(id)
        id = Canonical(id)
        if visited[id] then return end
        visited[id] = true
        GetNode(id)
        local chain = AzerothCompendium.QUESTCHAINS and AzerothCompendium.QUESTCHAINS[id]
        if chain then
            local prevPrev = nil
            local prevGroup = {}
            for _, chainID in ipairs(chain) do
                if not IsHidden(chainID) then
                    if #prevGroup > 0 and AreQuestSiblingAlternatives(prevGroup[1], chainID) then
                        LinkParents(prevPrev, chainID)
                        tinsert(prevGroup, chainID)
                    else
                        LinkParents(prevGroup, chainID)
                        prevPrev = prevGroup
                        prevGroup = {chainID}
                    end
                end

                if chainID == id then break end
            end

            for _, chainID in ipairs(chain) do
                if chainID == id then break end
                if not IsHidden(chainID) then Visit(chainID) end
            end
        end

        for _, variantID in ipairs(AzerothCompendium:GetQuestVariants(id)) do
            for _, prerequisiteID in ipairs(AzerothCompendium.QUESTPREREQUISITES and AzerothCompendium.QUESTPREREQUISITES[variantID] or {}) do
                if not IsHidden(prerequisiteID) then
                    Link(prerequisiteID, id)
                    Visit(prerequisiteID)
                end
            end
        end
    end

    for id in pairs(inInstance) do
        Visit(id)
    end

    local attunement = AzerothCompendium:GetAttunement(inst)
    local attuneSet = {}
    for _, quest in ipairs(attunement and attunement.quests or {}) do
        local sideVisible = playerOnly and not IsOpposingQuestSide(quest[2]) or not playerOnly and AzerothCompendium:IsQuestSideVisible(quest[2])
        if (not quest[3] or AzerothCompendium:GetFlavor() == FLAVOR_FOREVER) and AzerothCompendium:IsQuestForFlavor(quest[1]) and sideVisible and (not onlyOwnClass or AzerothCompendium:IsQuestForPlayerClass(quest[1])) and (not onlyOwnProfession or AzerothCompendium:IsQuestForPlayerProfession(quest[1])) then
            attuneSet[Canonical(quest[1])] = true
            Visit(quest[1])
        end
    end

    for _, link in ipairs(attunement and attunement.links or {}) do
        local parentID, childID = Canonical(link[1]), Canonical(link[2])
        if (attuneSet[parentID] or nodes[parentID] ~= nil) and (attuneSet[childID] or nodes[childID] ~= nil) then Link(parentID, childID) end
    end

    local prevStepID = nil
    for _, step in ipairs(attunement and attunement.steps or {}) do
        local stepNode = {
            id = step.id,
            step = step,
            instance = false,
            parents = {},
            children = {},
            parentSet = {},
            childSet = {}
        }

        nodes[step.id] = stepNode
        attuneSet[step.id] = true
        tinsert(list, stepNode)
        if prevStepID ~= nil then Link(prevStepID, step.id) end
        prevStepID = step.id
    end

    local followUps = GetQuestFollowUps()
    local expanded = {}
    local queue = {}
    for id in pairs(inInstance) do
        tinsert(queue, id)
    end

    while #queue > 0 do
        local id = tremove(queue)
        if not expanded[id] then
            expanded[id] = true
            for _, variantID in ipairs(AzerothCompendium:GetQuestVariants(id)) do
                for _, childID in ipairs(followUps[variantID] or {}) do
                    if not IsHidden(childID) then
                        Visit(childID)
                        Link(id, childID)
                        tinsert(queue, AzerothCompendium:GetQuestCanonicalID(childID, playerOnly))
                    end
                end
            end
        end
    end

    local function Prune(keep)
        local filtered = {}
        for _, node in ipairs(list) do
            if keep[node] then
                local parents = {}
                local children = {}
                for _, parent in ipairs(node.parents) do
                    if keep[parent] then tinsert(parents, parent) end
                end

                for _, child in ipairs(node.children) do
                    if keep[child] then tinsert(children, child) end
                end

                node.parents = parents
                node.children = children
                tinsert(filtered, node)
            end
        end

        list = filtered
    end

    if filter ~= nil then
        local matched = {}
        local function AncestorMatches(node, seen)
            if matched[node] ~= nil then return matched[node] end
            if seen[node] then return false end
            seen[node] = true
            local result = filter(node) == true
            for _, parent in ipairs(node.parents) do
                if not result and AncestorMatches(parent, seen) then result = true end
            end

            matched[node] = result

            return result
        end

        local keep = {}
        local function Keep(node)
            if keep[node] then return end
            keep[node] = true
            for _, parent in ipairs(node.parents) do
                Keep(parent)
            end
        end

        for _, node in ipairs(list) do
            if (node.instance or attuneSet[node.id]) and AncestorMatches(node, {}) then Keep(node) end
        end

        Prune(keep)
    end

    local function IsBottom(node, stack)
        if node.bottom ~= nil then return node.bottom end
        if node.instance then
            node.bottom = true

            return true
        end

        if stack[node] then return false end
        stack[node] = true
        local bottom = false
        for _, parent in ipairs(node.parents) do
            if IsBottom(parent, stack) then bottom = true end
        end

        stack[node] = nil
        node.bottom = bottom

        return bottom
    end

    local inside = AzerothCompendium.QUESTINSIDE or {}
    local startInside = AzerothCompendium.QUESTSTARTINSIDE or {}
    local afterInstance = AzerothCompendium.QUESTAFTERINSTANCE or {}
    local givers = AzerothCompendium.QUESTGIVERS or {}
    local enders = AzerothCompendium.QUESTENDERS or {}
    local function IsStartInThisInstance(id)
        if startInside[id] ~= true then return false end
        local giver = givers[id]
        if giver ~= nil and giver[7] ~= nil then return IsSameInstanceID(inst, giver[7]) end

        return inInstance[id] ~= nil
    end

    local function IsEndInThisInstance(id, fallback)
        local ender = enders[id]
        if ender ~= nil then return ender[7] ~= nil and IsSameInstanceID(inst, ender[7]) end

        return fallback
    end

    local function HasInstanceAncestor(node, cache, stack)
        if cache[node] ~= nil then return cache[node] end
        if stack[node] then return false end
        stack[node] = true
        local result = false
        for _, parent in ipairs(node.parents) do
            local id = parent.id
            local endInside = IsEndInThisInstance(id, false)
            local hasInstanceStep = parent.instance and (inside[id] ~= false or IsStartInThisInstance(id) or endInside or afterInstance[id])
            if hasInstanceStep or HasInstanceAncestor(parent, cache, stack) then result = true end
        end

        stack[node] = nil
        cache[node] = result

        return result
    end

    local instanceAncestors = {}
    local splitObjectives = AzerothCompendium.QUESTSPLITOBJECTIVES or {}
    local phaseKeys = {"accept", "objective", "turnin"}
    local function GetPhaseGroups(node)
        local id = node.id
        local split = splitObjectives[id]
        local doInside = split ~= nil or inside[id]
        if doInside == nil then doInside = not HasInstanceAncestor(node, instanceAncestors, {}) end
        local endInside = IsEndInThisInstance(id, doInside)
        local groups = {}
        local seenInside = false
        for index, phaseInside in ipairs({IsStartInThisInstance(id), doInside, endInside}) do
            local section = phaseInside and 3 or seenInside and 4 or 2
            if phaseInside then seenInside = true end
            local group = groups[#groups]
            if group == nil or group.section ~= section then
                group = {section = section}
                tinsert(groups, group)
            end

            group[phaseKeys[index]] = true
        end

        if split ~= nil then
            local hasBeforeOutside = (split.outsideItems ~= nil and #split.outsideItems > 0) or split.outsideNote ~= nil
            local hasAfterOutside = split.afterNote ~= nil
            for _, group in ipairs(groups) do
                if hasBeforeOutside and group.section == 2 and group.accept then group.outsideObjective = true end
                if group.section == 3 and group.objective then group.splitInside = true end
                if hasAfterOutside and group.section == 4 and group.turnin then group.afterObjective = true end
            end
        end

        if not seenInside and HasInstanceAncestor(node, instanceAncestors, {}) then groups[1].section = 4 end
        if attuneSet[id] then
            if groups[1].section == 2 then
                groups[1].section = 1
            else
                tinsert(groups, 1, {section = 1, accept = true})
            end
        end

        return groups
    end

    local leadsToInstance = {}
    local function LeadsToInstance(node, stack)
        if leadsToInstance[node] ~= nil then return leadsToInstance[node] end
        if stack[node] then return false end
        stack[node] = true
        local result = false
        for _, child in ipairs(node.children) do
            if child.instance or LeadsToInstance(child, stack) then result = true end
        end

        stack[node] = nil
        leadsToInstance[node] = result

        return result
    end

    local isSet = inst ~= nil and inst.type == "sets"
    local baseInfo = {}
    for _, node in ipairs(list) do
        IsBottom(node, {})
        node.outside = nil
        node.run = 1
        node.unlocksNextRun = nil
        if isSet then
            baseInfo[node] = {kind = "set", touchesIn = false, endsOut = false}
        elseif attuneSet[node.id] and not node.instance then
            baseInfo[node] = {kind = "attune", touchesIn = false, endsOut = false}
        elseif node.instance and afterInstance[node.id] then
            baseInfo[node] = {kind = "after", touchesIn = false, endsOut = true}
        elseif node.instance then
            local groups = GetPhaseGroups(node)
            local touchesIn = false
            for _, group in ipairs(groups) do
                if group.section == 3 then touchesIn = true end
            end
            local endsOut = groups[#groups].section == 4
            baseInfo[node] = {kind = "instance", groups = groups, touchesIn = touchesIn, endsOut = endsOut}
        elseif IsStartInThisInstance(node.id) then
            baseInfo[node] = {kind = "startInside", touchesIn = true, endsOut = not IsEndInThisInstance(node.id, false)}
        elseif HasInstanceAncestor(node, instanceAncestors, {}) then
            baseInfo[node] = {kind = "after", touchesIn = false, endsOut = true}
        elseif node.bottom and not LeadsToInstance(node, {}) then
            baseInfo[node] = {kind = "after", touchesIn = false, endsOut = true}
        else
            baseInfo[node] = {kind = "before", touchesIn = false, endsOut = false}
        end

        if node.step then
            node.name = AzerothCompendium:GetAttunementStepName(node.step)
            node.level = node.step.level or 0
        else
            node.name = node.quest and AzerothCompendium:GetQuestName(node.quest) or AzerothCompendium:GetQuestNameByID(node.id)
            node.level = AzerothCompendium:GetQuestRecommendedLevel(node.quest or node.id)
        end
    end

    local function FirstNonAttuneSection(groups)
        for _, group in ipairs(groups) do
            if group.section >= 2 then return group.section end
        end

        return nil
    end

    local function ShiftGroups(groups, offset, fixedSection)
        for _, group in ipairs(groups) do
            if group.section >= 2 then
                group.section = fixedSection or (group.section + offset)
            end
        end
    end

    local secMemo = {}
    local function CalcNodeLayout(node, stack)
        local cached = secMemo[node]
        if cached ~= nil then return cached end
        if stack[node] then return {run = 1, section = 2, endSec = 2} end
        stack[node] = true
        local parentEnd = 2
        for _, parent in ipairs(node.parents) do
            local pInfo = baseInfo[parent]
            if pInfo == nil or pInfo.kind ~= "attune" then
                local pLayout = CalcNodeLayout(parent, stack)
                if pLayout.endSec > parentEnd then parentEnd = pLayout.endSec end
            end
        end

        local info = baseInfo[node]
        local layout
        if isSet then
            layout = {run = 1, section = 2, endSec = 2}
        elseif info.kind == "attune" then
            layout = {run = 1, section = 1, endSec = 1}
        elseif info.kind == "before" or info.kind == "after" then
            local minSec = info.kind == "after" and math.max(4, parentEnd) or parentEnd
            local sec = (minSec % 2 == 1) and (minSec + 1) or minSec
            local run = sec <= 2 and 1 or math.floor((sec - 2) / 2)
            layout = {run = run, section = sec, endSec = sec}
        elseif info.kind == "startInside" then
            local minSec = math.max(3, parentEnd)
            local sec = (minSec % 2 == 0) and (minSec + 1) or minSec
            layout = {run = math.floor((sec - 1) / 2), section = sec, endSec = sec}
        else
            local groups = info.groups
            local firstSec = FirstNonAttuneSection(groups)
            if firstSec == nil then
                layout = {run = 1, section = 1, endSec = 1, groups = groups}
            elseif not info.touchesIn then
                local minSec = math.max(firstSec, parentEnd)
                local sec = (minSec % 2 == 1) and (minSec + 1) or minSec
                local run = sec <= 2 and 1 or math.floor((sec - 2) / 2)
                ShiftGroups(groups, 0, sec)
                layout = {run = run, section = sec, endSec = sec, groups = groups}
            else
                local run = parentEnd > firstSec and (math.ceil((parentEnd - firstSec) / 2) + 1) or 1
                local offset = (run - 1) * 2
                if offset > 0 then ShiftGroups(groups, offset) end
                local endSec = groups[#groups].section
                layout = {run = run, section = endSec, endSec = endSec, groups = groups}
            end
        end

        stack[node] = nil
        secMemo[node] = layout

        return layout
    end

    local maxDescRunMemo = {}
    local function MaxDescendantInsideRun(node, stack)
        local cached = maxDescRunMemo[node]
        if cached ~= nil then return cached end
        if stack[node] then return 0 end
        stack[node] = true
        local best = 0
        for _, child in ipairs(node.children) do
            local cInfo = baseInfo[child]
            if cInfo and cInfo.touchesIn and (child.run or 1) > best then best = child.run or 1 end
            local sub = MaxDescendantInsideRun(child, stack)
            if sub > best then best = sub end
        end

        stack[node] = nil
        maxDescRunMemo[node] = best

        return best
    end

    for _, node in ipairs(list) do
        local layout = CalcNodeLayout(node, {})
        node.run = layout.run
        node.section = layout.section
        if layout.groups and #layout.groups > 1 then
            node.groups = layout.groups
            node.phases = layout.groups[#layout.groups]
        end
    end

    if not isSet then
        for _, node in ipairs(list) do
            local info = baseInfo[node]
            if info and info.touchesIn and MaxDescendantInsideRun(node, {}) > (node.run or 1) then
                node.unlocksNextRun = (node.run or 1) + 1
            end
        end
    end

    local function ChainDepth(node, stack)
        if node.chainDepth ~= nil then return node.chainDepth end
        if stack[node] then return 0 end
        stack[node] = true
        local depth = 0
        for _, parent in ipairs(node.parents) do
            depth = math.max(depth, ChainDepth(parent, stack) + 1)
        end

        stack[node] = nil
        node.chainDepth = depth

        return depth
    end

    local sameNames = {}
    for _, node in ipairs(list) do
        node.nameIndex = nil
        if node.name then
            sameNames[node.name] = sameNames[node.name] or {}
            tinsert(sameNames[node.name], node)
        end
    end

    for _, group in pairs(sameNames) do
        if #group > 1 then
            table.sort(group, function(a, b)
                local depthA, depthB = ChainDepth(a, {}), ChainDepth(b, {})
                if depthA ~= depthB then return depthA < depthB end

                return a.id < b.id
            end)

            for index, node in ipairs(group) do
                node.nameIndex = index
            end
        end
    end

    if hideCompleted then
        local keep = {}
        for _, node in ipairs(list) do
            if node.step then
                keep[node] = not AzerothCompendium:IsAttunementStepDone(node.step)
            else
                keep[node] = not AzerothCompendium:IsQuestCompleted(node.id)
            end
        end

        Prune(keep)
    end

    if hideIgnored then
        local keep = {}
        for _, node in ipairs(list) do
            keep[node] = not AzerothCompendium:IsQuestIgnored(node.id)
        end

        Prune(keep)
    end

    local copies = {}
    for _, node in ipairs(list) do
        if node.groups then
            local previous = nil
            for index = 1, #node.groups - 1 do
                local copy = {
                    id = node.id,
                    quest = node.quest,
                    instance = false,
                    bottom = false,
                    section = node.groups[index].section,
                    phases = node.groups[index],
                    run = node.run,
                    unlocksNextRun = node.unlocksNextRun,
                    name = node.name,
                    nameIndex = node.nameIndex,
                    level = node.level,
                    parents = previous and {previous} or node.parents,
                    children = {},
                    parentSet = previous and {[node.id] = true} or node.parentSet
                }

                if previous then
                    previous.children = {copy}
                else
                    for _, parent in ipairs(node.parents) do
                        for childIndex, child in ipairs(parent.children) do
                            if child == node then parent.children[childIndex] = copy end
                        end
                    end
                end

                tinsert(copies, copy)
                previous = copy
            end

            previous.children = {node}
            node.parents = {previous}
            node.parentSet = {[node.id] = true}
            node.groups = nil
        end
    end

    for _, copy in ipairs(copies) do
        tinsert(list, copy)
    end

    local maxRun = 1
    local sectionCount = 4
    for _, node in ipairs(list) do
        local sec = node.section or 2
        if sec > sectionCount then sectionCount = sec end
        if sec >= 3 and sec % 2 == 1 then
            local run = math.floor((sec - 1) / 2)
            if run > maxRun then maxRun = run end
        end
    end

    list.maxRun = maxRun
    list.sectionCount = sectionCount
    list.attunement = attunement

    return list
end

local function GetPrerequisiteInstancesByQuestID()
    local c = AzerothCompendium.PerfCache
    if c.prerequisiteInstancesByQuestID ~= nil then return c.prerequisiteInstancesByQuestID end
    local map = {}
    c.prerequisiteInstancesByQuestID = map
    local prereqsMap = AzerothCompendium.QUESTPREREQUISITES or {}
    local chainsMap = AzerothCompendium.QUESTCHAINS or {}
    local eligible = {}
    local function IsEligible(id)
        local ok = eligible[id]
        if ok ~= nil then return ok end
        ok = AzerothCompendium:IsQuestForFlavor(id) and not AzerothCompendium:IsQuestUnavailable(id)
        eligible[id] = ok
        return ok
    end

    local seen = {}
    local visited = {}
    local function Collect(id, rootID, inst)
        if visited[id] or not IsEligible(id) then return end
        visited[id] = true
        if id ~= rootID then
            local list = map[id]
            if list == nil then
                list = {}
                map[id] = list
                seen[id] = {}
            end
            if not seen[id][inst.id] then
                seen[id][inst.id] = true
                tinsert(list, inst)
            end
        end

        local prereqs = prereqsMap[id]
        if prereqs then
            for _, prereqID in ipairs(prereqs) do
                Collect(prereqID, rootID, inst)
            end
        end

        local nested = chainsMap[id]
        if nested then
            for _, nestedID in ipairs(nested) do
                if nestedID ~= id then Collect(nestedID, rootID, inst) end
            end
        end
    end

    for _, inst in ipairs(AzerothCompendium.INSTANCES or {}) do
        for _, quest in ipairs(AzerothCompendium:GetInstanceQuests(inst)) do
            local rootID = quest[1]
            wipe(visited)
            local chain = chainsMap[rootID]
            if chain then
                for _, cid in ipairs(chain) do
                    Collect(cid, rootID, inst)
                end
            else
                Collect(rootID, rootID, inst)
            end
        end
    end

    return map
end

local function GetTooltipQuestTitle(tooltip)
    local name = tooltip.GetName and tooltip:GetName()
    local line = name and _G[name .. "TextLeft1"]

    return line and line:GetText()
end

local function TooltipContainsLine(tooltip, text)
    local name = tooltip.GetName and tooltip:GetName()
    if name == nil or tooltip.NumLines == nil then return false end
    for index = 1, tooltip:NumLines() do
        local line = _G[name .. "TextLeft" .. index]
        if line and line:GetText() == text then return true end
    end

    return false
end

local function GetQuestInstancesByQuestID()
    local c = AzerothCompendium.PerfCache
    if c.questInstancesByQuestID ~= nil then return c.questInstancesByQuestID end
    local map = {}
    c.questInstancesByQuestID = map
    for _, inst in ipairs(AzerothCompendium.INSTANCES or {}) do
        for _, quest in ipairs(AzerothCompendium:GetInstanceQuests(inst)) do
            map[quest[1]] = map[quest[1]] or {}
            tinsert(map[quest[1]], inst)
        end
    end

    return map
end

local function FindTooltipQuestInstances(tooltip, destinations, questID)
    local instances = questID and destinations[questID]
    if instances ~= nil then return instances end
    if questID ~= nil and (AzerothCompendium.QUESTNAMES and AzerothCompendium.QUESTNAMES[questID] or AzerothCompendium:GetQuestDataByID(questID)) then return {} end
    local title = GetTooltipQuestTitle(tooltip)
    if type(title) ~= "string" or title == "" then return {} end
    local matched = {}
    instances = {}
    for id, destinationList in pairs(destinations) do
        if AzerothCompendium:GetQuestNameByID(id) == title then
            for _, inst in ipairs(destinationList) do
                if not matched[inst.id] then
                    matched[inst.id] = true
                    tinsert(instances, inst)
                end
            end
        end
    end

    return instances
end

local function AddQuestPrerequisiteTooltip(tooltip, questID)
    local lines = {}
    for _, inst in ipairs(FindTooltipQuestInstances(tooltip, GetQuestInstancesByQuestID(), questID)) do
        tinsert(lines, {AzerothCompendium:Trans(inst.type == "raid" and "LID_RAIDQUESTFOR" or "LID_DUNGEONQUESTFOR", nil, AzerothCompendium:GetInstanceName(inst)), inst.type == "raid"})
    end

    for _, inst in ipairs(FindTooltipQuestInstances(tooltip, GetPrerequisiteInstancesByQuestID(), questID)) do
        tinsert(lines, {AzerothCompendium:Trans("LID_PREREQUISITEFOR", nil, AzerothCompendium:GetInstanceName(inst)), inst.type == "raid"})
    end

    local added = false
    for _, line in ipairs(lines) do
        local text = AzerothCompendium:GetCompendiumTooltipLabel(line[1])
        if not TooltipContainsLine(tooltip, text) then
            if line[2] then
                tooltip:AddLine(text, 0.3, 0.85, 0.21, true)
            else
                tooltip:AddLine(text, 0.4, 0.88, 1, true)
            end
            added = true
        end
    end
    if added then tooltip:Show() end
end

local function InstallLegacyQuestTooltipHook(tooltip)
    if type(tooltip) ~= "table" or tooltip.AzerothCompendiumQuestHook then return end
    local hooked = pcall(tooltip.HookScript, tooltip, "OnTooltipSetQuest", AzerothCompendium.Profile("core QuestTooltip Legacy", function(owner)
        AddQuestPrerequisiteTooltip(owner, tonumber(owner.AzerothCompendiumQuestID or owner.questID))
    end))
    if not hooked then return end
    tooltip.AzerothCompendiumQuestHook = true
    pcall(tooltip.HookScript, tooltip, "OnTooltipCleared", function(owner)
        owner.AzerothCompendiumQuestID = nil
    end)
    if hooksecurefunc then
        hooksecurefunc(tooltip, "SetHyperlink", AzerothCompendium.Profile("core QuestTooltip SetHyperlink", function(owner, link)
            local questID = type(link) == "string" and tonumber(string.match(link, "^quest:(%d+)"))
            owner.AzerothCompendiumQuestID = questID
            if questID then AddQuestPrerequisiteTooltip(owner, questID) end
        end))
    end
end

local function InstallQuestTooltipHooks()
    if EventRegistry and EventRegistry.RegisterCallback then
        local OnManualQuestTooltip = AzerothCompendium.Profile("core QuestTooltip Manual", function(_, _, questID)
            AddQuestPrerequisiteTooltip(GameTooltip, tonumber(questID))
        end)
        pcall(EventRegistry.RegisterCallback, EventRegistry, "QuestMapLogTitleButton.OnEnter", OnManualQuestTooltip, AzerothCompendium)
        pcall(EventRegistry.RegisterCallback, EventRegistry, "MapCanvas.QuestPin.OnEnter", OnManualQuestTooltip, AzerothCompendium)
    end
    local tooltipType = Enum and Enum.TooltipDataType and Enum.TooltipDataType.Quest
    if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and tooltipType then
        local installed = pcall(TooltipDataProcessor.AddTooltipPostCall, tooltipType, AzerothCompendium.Profile("core QuestTooltip PostCall", function(tooltip, data)
            local questID = data and tonumber(data.id or data.questID)
            if questID == nil and data and type(data.hyperlink) == "string" then
                questID = tonumber(string.match(data.hyperlink, "^quest:(%d+)"))
            end
            AddQuestPrerequisiteTooltip(tooltip, questID)
        end))
        if installed then return end
    end
    InstallLegacyQuestTooltipHook(GameTooltip)
    InstallLegacyQuestTooltipHook(ItemRefTooltip)
end

InstallQuestTooltipHooks()

function AzerothCompendium:IsQuestStartInInstance(questID)
    local giver = AzerothCompendium.QUESTGIVERS and AzerothCompendium.QUESTGIVERS[questID]

    return giver ~= nil and giver[6] == true
end

function AzerothCompendium:GetQuestGiverLocation(questID)
    local giver = AzerothCompendium.QUESTGIVERS and AzerothCompendium.QUESTGIVERS[questID]
    if giver == nil then return nil end
    if giver[7] == nil then return giver[1], giver[2], giver[3] end
    local entrance = AzerothCompendium.INSTANCEENTRANCES and AzerothCompendium.INSTANCEENTRANCES[giver[7]]
    if entrance == nil then return nil end

    return entrance[1], entrance[2], entrance[3], entrance[4] or giver[7]
end

function AzerothCompendium:GetQuestGiverInstanceName(instanceID)
    if instanceID == nil then return nil end
    for _, inst in ipairs(AzerothCompendium.INSTANCES or {}) do
        if inst.id == instanceID or inst.parentID == instanceID then return AzerothCompendium:GetInstanceBaseName(inst) end
    end

    return nil
end

function AzerothCompendium:SetQuestWaypoint(questID)
    local giver = AzerothCompendium.QUESTGIVERS and AzerothCompendium.QUESTGIVERS[questID]
    if giver == nil then return false end
    if giver[6] == true then return false end
    local mapID, x, y = AzerothCompendium:GetQuestGiverLocation(questID)

    return AzerothCompendium:SetMapWaypoint(mapID, x, y)
end

local function GetQuestLogIndex(questID)
    if C_QuestLog and C_QuestLog.GetLogIndexForQuestID then
        local ok, index = pcall(C_QuestLog.GetLogIndexForQuestID, questID)
        if ok and type(index) == "number" and index > 0 then return index end
    end

    if GetQuestLogIndexByID then
        local ok, index = pcall(GetQuestLogIndexByID, questID)
        if ok and type(index) == "number" and index > 0 then return index end
    end

    return nil
end

local function IsPlayerInGroup()
    if IsInGroup then return IsInGroup() end
    if GetNumGroupMembers then return GetNumGroupMembers() > 0 end

    return false
end

function AzerothCompendium:ShareQuest(questID)
    if QuestLogPushQuest == nil then return false, "unsupported" end
    if not IsPlayerInGroup() then return false, "nogroup" end
    local index = GetQuestLogIndex(questID)
    if index == nil then return false, "notinlog" end
    if C_QuestLog and C_QuestLog.IsPushableQuest and C_QuestLog.SetSelectedQuest then
        if not C_QuestLog.IsPushableQuest(questID) then return false, "notshareable" end
        C_QuestLog.SetSelectedQuest(questID)
        QuestLogPushQuest()

        return true
    end

    if SelectQuestLogEntry == nil or GetQuestLogPushable == nil then return false, "unsupported" end
    local previous = GetQuestLogSelection and GetQuestLogSelection()
    SelectQuestLogEntry(index)
    local pushable = GetQuestLogPushable()
    if pushable then QuestLogPushQuest() end
    if previous and previous > 0 then SelectQuestLogEntry(previous) end
    if not pushable then return false, "notshareable" end

    return true
end

function AzerothCompendium:GetQuestHyperlink(questID)
    if type(questID) ~= "number" or GetQuestLink == nil then return nil end
    local ok, link = pcall(GetQuestLink, questID)
    if ok and type(link) == "string" and link ~= "" then return link end
    local logIndex = GetQuestLogIndex(questID)
    if logIndex ~= nil then
        local okIdx, idxLink = pcall(GetQuestLink, logIndex)
        if okIdx and type(idxLink) == "string" and idxLink ~= "" and string.find(idxLink, "|Hquest:" .. questID .. ":", 1, true) then return idxLink end
    end

    return nil
end

function AzerothCompendium:GetQuestChatText(questID, level, name)
    if type(questID) == "number" then
        local link = AzerothCompendium:GetQuestHyperlink(questID)
        if link then return link end
        local excl = AzerothCompendium.QUESTEXCLUSIVE
        if excl ~= nil and excl[questID] ~= nil then
            for _, variantID in ipairs(AzerothCompendium:GetQuestVariants(questID)) do
                if variantID ~= questID then
                    link = AzerothCompendium:GetQuestHyperlink(variantID)
                    if link then return link end
                end
            end
        end
    end

    local questName = name
    if (type(questName) ~= "string" or questName == "") and type(questID) == "number" then questName = AzerothCompendium:GetQuestNameByID(questID) end
    if type(questName) ~= "string" or questName == "" then return nil end
    local questLevel = tonumber(level)
    if (questLevel == nil or questLevel <= 0) and type(questID) == "number" then questLevel = AzerothCompendium:GetQuestRecommendedLevel(questID) end
    if type(questLevel) == "number" and questLevel > 0 then return format("[%d] %s", questLevel, questName) end

    return questName
end

function AzerothCompendium:InsertChatTextIfOpen(text)
    if type(text) ~= "string" or text == "" then return false end
    local editBox = ChatEdit_GetActiveWindow and ChatEdit_GetActiveWindow() or nil
    if editBox == nil then return false end
    if ChatEdit_InsertLink and ChatEdit_InsertLink(text) then return true end
    if editBox.Insert then
        editBox:Insert(text)

        return true
    end

    return false
end

function AzerothCompendium:TryInsertQuestChatLink(questID, level, name)
    if IsShiftKeyDown == nil or not IsShiftKeyDown() then return false end
    if ChatEdit_GetActiveWindow == nil or ChatEdit_GetActiveWindow() == nil then return false end

    return AzerothCompendium:InsertChatTextIfOpen(AzerothCompendium:GetQuestChatText(questID, level, name))
end

local function EnsureQuestWatched(questID, logIndex)
    if C_QuestLog and C_QuestLog.AddQuestWatch then
        local watched = false
        if C_QuestLog.GetQuestWatchType then
            local ok, watchType = pcall(C_QuestLog.GetQuestWatchType, questID)
            watched = ok and watchType ~= nil
        elseif QuestUtils_IsQuestWatched then
            local ok, value = pcall(QuestUtils_IsQuestWatched, questID)
            watched = ok and value == true
        end

        if not watched then pcall(C_QuestLog.AddQuestWatch, questID) end
    elseif AddQuestWatch and logIndex then
        local watched = false
        if IsQuestWatched then
            local ok, value = pcall(IsQuestWatched, logIndex)
            watched = ok and value == true
        end

        if not watched then
            pcall(AddQuestWatch, logIndex)
            if QuestWatch_Update then pcall(QuestWatch_Update) end
        end
    end

    if C_SuperTrack and C_SuperTrack.SetSuperTrackedQuestID then pcall(C_SuperTrack.SetSuperTrackedQuestID, questID) end
end

local function GetQuestObjectiveMapID(questID)
    if GetQuestUiMapID then
        local ok, mapID = pcall(GetQuestUiMapID, questID)
        if ok and type(mapID) == "number" and mapID > 0 then return mapID end
    end

    if C_QuestLog and C_QuestLog.GetNextWaypoint then
        local ok, mapID = pcall(C_QuestLog.GetNextWaypoint, questID)
        if ok and type(mapID) == "number" and mapID > 0 then return mapID end
    end

    return nil
end

function AzerothCompendium:ShowActiveQuestOnMap(questID, fallbackMapID)
    local activeID = AzerothCompendium:GetActiveQuestID(questID)
    if activeID == nil then return false, "notinlog" end
    local logIndex = GetQuestLogIndex(activeID)
    EnsureQuestWatched(activeID, logIndex)
    if InCombatLockdown and InCombatLockdown() then return false, "combat" end
    local objMapID, objX, objY
    if not AzerothCompendium:IsQuestReadyForTurnIn(activeID) then
        objMapID, objX, objY = AzerothCompendium:GetQuestObjectiveLocation(activeID)
    end
    local mapID = objMapID or GetQuestObjectiveMapID(activeID)
    local targetMapID = mapID or fallbackMapID
    if objMapID and objX and objY then AzerothCompendium:SetMapWaypoint(objMapID, objX, objY) end
    if C_QuestLog and C_QuestLog.SetSelectedQuest then
        pcall(C_QuestLog.SetSelectedQuest, activeID)
    elseif logIndex then
        if QuestLog_SetSelection then
            pcall(QuestLog_SetSelection, logIndex)
        elseif SelectQuestLogEntry then
            pcall(SelectQuestLogEntry, logIndex)
        end
    end

    if AzerothCompendium:CanOpenWorldMapTo() then
        local openMapID = targetMapID or (C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player"))
        if openMapID then
            AzerothCompendium:OpenWorldMapTo(openMapID)
        else
            C_Map.OpenWorldMap()
        end

        return true
    end

    if QuestLogFrame and ShowUIPanel then
        if not QuestLogFrame:IsShown() then pcall(ShowUIPanel, QuestLogFrame) end
        if logIndex and QuestLog_SetSelection then pcall(QuestLog_SetSelection, logIndex) end
        if QuestLog_Update then pcall(QuestLog_Update) end
        if targetMapID and WorldMapFrame and WorldMapFrame:IsShown() and WorldMapFrame.SetMapID then pcall(WorldMapFrame.SetMapID, WorldMapFrame, targetMapID) end

        return true
    end

    if ToggleQuestLog then
        pcall(ToggleQuestLog)

        return true
    end

    return false, "unsupported"
end

local function GetInstanceLocation(locations, inst)
    if inst == nil or locations == nil or inst.vendor then return nil end

    return locations[inst.id] or (inst.parentID and locations[inst.parentID]) or locations[inst.id * 1000 + 1]
end

local function GetLocationZoneName(location)
    local info = location and C_Map and C_Map.GetMapInfo and C_Map.GetMapInfo(location[1])

    return info and info.name
end

local function SetLocationWaypoint(location)
    if location == nil then return false end

    return AzerothCompendium:SetMapWaypoint(location[1], location[2], location[3])
end

function AzerothCompendium:GetInstanceEntrance(inst)
    return GetInstanceLocation(AzerothCompendium.INSTANCEENTRANCES, inst)
end

function AzerothCompendium:InvalidateAchievementState()
    AzerothCompendium.achievementCriteriaState = nil
    if AzerothCompendium.InstanceCleared ~= nil then
        AzerothCompendium.InstanceCleared.cache = nil
        AzerothCompendium.InstanceCleared.cacheTime = 0
    end
end

function AzerothCompendium:GetAchievementCriteriaState()
    local now = GetTime()
    local state = AzerothCompendium.achievementCriteriaState
    if state and now - state.time < 2 then return state end
    state = {time = now, known = {}, done = {}, meta = {}, achievements = {}}
    AzerothCompendium.achievementCriteriaState = state
    if type(GetAchievementNumCriteria) ~= "function" or type(GetAchievementCriteriaInfo) ~= "function" then return state end
    local hasInfo = type(GetAchievementInfo) == "function"
    local hasValid = C_AchievementInfo ~= nil and type(C_AchievementInfo.IsValidAchievement) == "function"
    local function RecordCriteriaKey(key, achievementID, achName, critName, itemDone, isValid)
        if key == nil or key == "" or key == 0 then return end
        state.known[key] = true
        if itemDone then state.done[key] = true end
        local prev = state.meta[key]
        if prev == nil or (itemDone and not prev.done) or (itemDone == prev.done and isValid and not prev.valid) then
            state.meta[key] = {
                achievementID = achievementID,
                achievementName = achName,
                criterionName = critName,
                done = itemDone,
                valid = isValid
            }
        end
    end

    for _, achievementID in ipairs(AzerothCompendium.INSTANCEACHIEVEMENTIDS or {}) do
        local achName, achCompleted, achKnown = nil, false, not hasInfo
        if hasInfo then
            local okInfo, id, name, _, completed = pcall(GetAchievementInfo, achievementID)
            if okInfo and id ~= nil then
                achKnown = true
                achName = name
                achCompleted = completed == true
            end
        end

        if achKnown then
            local isValid = true
            if hasValid then
                local okValid, valid = pcall(C_AchievementInfo.IsValidAchievement, achievementID)
                if okValid then isValid = valid == true end
            end

            local okCount, rawCount = pcall(GetAchievementNumCriteria, achievementID)
            local count = okCount and tonumber(rawCount) or 0
            local critDone = 0
            for index = 1, count do
                local ok, name, _, completed, _, _, _, _, assetID, _, criteriaID = pcall(GetAchievementCriteriaInfo, achievementID, index)
                if ok then
                    local itemDone = achCompleted or completed == true
                    if itemDone then critDone = critDone + 1 end
                    RecordCriteriaKey(criteriaID, achievementID, achName, name, itemDone, isValid)
                    RecordCriteriaKey(assetID, achievementID, achName, name, itemDone, isValid)
                    RecordCriteriaKey(name, achievementID, achName, name, itemDone, isValid)
                end
            end

            state.achievements[achievementID] = {
                id = achievementID,
                name = achName,
                completed = achCompleted,
                done = achCompleted and count or critDone,
                total = count,
                valid = isValid
            }
        end
    end

    return state
end

function AzerothCompendium:GetInstanceAchievementInfo(inst)
    if inst == nil or AzerothCompendium:GetFlavor() ~= FLAVOR_FOREVER then return nil end
    local raidIDs = AzerothCompendium.INSTANCERAIDACHIEVEMENTS and AzerothCompendium.INSTANCERAIDACHIEVEMENTS[inst.id]
    if raidIDs ~= nil then
        local state = AzerothCompendium:GetAchievementCriteriaState()
        local best = nil
        for _, achievementID in ipairs(raidIDs) do
            local entry = state.achievements[achievementID]
            if entry ~= nil and (best == nil or (entry.completed and not best.completed) or (entry.completed == best.completed and entry.valid and not best.valid)) then best = entry end
        end

        if best == nil then return nil end
        return {
            done = best.completed == true,
            achievementID = best.id,
            achievementName = best.name,
            criterionName = nil,
            progressDone = best.done,
            progressTotal = best.total,
            parentCompleted = best.completed == true
        }
    end

    local requirements = AzerothCompendium.INSTANCEACHIEVEMENTS and AzerothCompendium.INSTANCEACHIEVEMENTS[inst.id]
    if requirements == nil then return nil end
    local state = AzerothCompendium:GetAchievementCriteriaState()
    local result = nil
    local bestMeta = nil
    for _, requirement in ipairs(requirements) do
        local npcID, name, ids = requirement[1], requirement[2], requirement[3]
        local reqKnown = false
        local reqDone = false
        local reqMeta = nil
        local function CheckKey(key)
            if key == nil or key == "" or key == 0 then return end
            if state.known[key] then reqKnown = true end
            if state.done[key] then reqDone = true end
            local meta = state.meta[key]
            if meta ~= nil and (reqMeta == nil or (meta.done and not reqMeta.done) or (meta.done == reqMeta.done and meta.valid and not reqMeta.valid)) then reqMeta = meta end
        end

        if type(ids) == "table" then
            for _, critID in ipairs(ids) do
                CheckKey(critID)
            end
        end

        CheckKey(npcID)
        CheckKey(name)
        if not reqKnown then return nil end
        result = (result ~= false) and reqDone == true
        if reqMeta ~= nil and (bestMeta == nil or (reqMeta.done and not bestMeta.done)) then bestMeta = reqMeta end
    end

    local ach = bestMeta and state.achievements[bestMeta.achievementID]
    return {
        done = result == true,
        achievementID = bestMeta and bestMeta.achievementID,
        achievementName = bestMeta and bestMeta.achievementName,
        criterionName = bestMeta and bestMeta.criterionName,
        progressDone = ach and ach.done,
        progressTotal = ach and ach.total,
        parentCompleted = ach and ach.completed == true
    }
end

function AzerothCompendium:IsInstanceAchievementDone(inst)
    local info = AzerothCompendium:GetInstanceAchievementInfo(inst)
    if info == nil then return nil end

    return info.done == true
end

function AzerothCompendium:GetInstanceCompletion(inst)
    local quests = AzerothCompendium:GetInstanceQuests(inst)
    local done = 0
    local total = 0
    for _, quest in ipairs(quests) do
        if not AzerothCompendium:IsQuestIgnored(quest[1]) and not AzerothCompendium:IsQuestOptional(quest[1]) then
            total = total + 1
            if AzerothCompendium:IsQuestCompleted(quest[1]) then done = done + 1 end
        end
    end

    local achievementInfo = AzerothCompendium:GetInstanceAchievementInfo(inst)
    local achievement = achievementInfo and achievementInfo.done
    local completed = done == total and achievement ~= false

    return completed, done, total, achievement, achievementInfo
end

AzerothCompendium.InstanceCleared = {
    listeners = {},
    cache = nil,
    cacheTime = 0,
    transmogCache = nil,
    transmogCacheKey = nil,
    appearanceCollectedCache = nil,
    recipeKnownCache = nil,
    recipeProgressCache = nil,
    recipeProgressKey = nil,
    syncedHistory = false,
    ENDBOSSES = {
        [389] = {11519},
        [16919] = {261319},
        [43] = {3654},
        [36] = {639},
        [33] = {4275},
        [16611] = {250657},
        [34] = {1716},
        [16732] = {260326},
        [48] = {4829},
        [16544] = {246020},
        [90] = {7800},
        [47] = {4421},
        [189001] = {4543},
        [189002] = {6487},
        [189003] = {3975},
        [189004] = {3976, 3977},
        [900001] = {260243},
        [900002] = {258968},
        [129] = {7358},
        [70] = {2748},
        [209] = {7267},
        [349] = {12201},
        [900003] = {255702},
        [109] = {5709},
        [230] = {9019},
        [900004] = {247234},
        [229001] = {9568},
        [229002] = {10363},
        [289] = {1853},
        [329001] = {10813},
        [329002] = {10440},
        [429001] = {11501},
        [429002] = {11496},
        [429003] = {11492},
        [900005] = {261809},
        [249] = {10184},
        [2981] = {250079},
        [3052] = {259912},
        [409] = {11502, 228438},
        [469] = {11583},
        [309] = {14834},
        [509] = {15339},
        [531] = {15727},
        [533] = {15990},
        [543] = {17537, 18434, 17536, 18432},
        [542] = {17377, 18607},
        [540] = {16808, 20597},
        [557] = {18344, 20266},
        [558] = {18373, 20306},
        [556] = {18473, 20706},
        [555] = {18708, 20657},
        [547] = {17942, 19894},
        [546] = {17882, 20184},
        [545] = {17798, 20633},
        [560] = {18096, 20531},
        [269] = {17881, 20737},
        [552] = {20912, 21599},
        [553] = {17977, 21582},
        [554] = {19220, 21537},
        [585] = {24664, 24857},
        [532] = {15690},
        [568] = {23863},
        [544] = {17257},
        [565] = {19044},
        [548] = {21212},
        [550] = {19622},
        [534] = {17968},
        [564] = {22917},
        [580] = {25315},
    },
    ACHIEVEMENTS = {
        [389] = {629},
        [36] = {628, 5083},
        [43] = {630},
        [33] = {631, 5093},
        [48] = {632},
        [34] = {633},
        [90] = {634},
        [47] = {635},
        [129] = {636},
        [189004] = {637},
        [70] = {638},
        [209] = {639},
        [349] = {640},
        [109] = {641},
        [230] = {642},
        [229001] = {643},
        [229002] = {1307},
        [429] = {644},
        [429001] = {644},
        [429002] = {644},
        [429003] = {644},
        [289] = {645},
        [329] = {646},
        [409] = {686},
        [469] = {685},
        [509] = {689},
        [531] = {687},
        [543] = {647, 667},
        [542] = {648, 668},
        [547] = {649, 669},
        [546] = {650, 670},
        [557] = {651, 671},
        [558] = {666, 672},
        [560] = {652, 673},
        [556] = {653, 674},
        [555] = {654, 675},
        [269] = {655, 676},
        [545] = {656, 677},
        [540] = {657, 678},
        [554] = {658, 679},
        [553] = {659, 680},
        [552] = {660, 681},
        [585] = {661, 682},
        [532] = {690},
        [565] = {692},
        [544] = {693},
        [548] = {694},
        [534] = {695},
        [550] = {696},
        [564] = {697},
        [580] = {698},
        [574] = {477, 489},
        [576] = {478, 490},
        [595] = {479, 500},
        [601] = {480, 491},
        [619] = {481, 492},
        [600] = {482, 493},
        [608] = {483, 494},
        [604] = {484, 495},
        [599] = {485, 496},
        [602] = {486, 497},
        [578] = {487, 498},
        [575] = {488, 499},
        [650] = {3778, 4296, 4297, 4298},
        [632] = {4516, 4519},
        [658] = {4517, 4520},
        [668] = {4518, 4521},
        [533] = {576, 577},
        [616] = {622, 623},
        [615] = {1876, 625},
        [603] = {2894, 2895},
        [649] = {3917, 3916},
        [249] = {4396, 4397},
        [631] = {4532, 4608},
        [724] = {4817, 4815},
        [624] = {1722, 1721, 3136, 3137, 3836, 3837, 4585, 4586},
        [645] = {4833, 5060},
        [643] = {4839, 5061},
        [670] = {4840, 5062},
        [644] = {4841, 5065},
        [725] = {4846, 5063},
        [657] = {4847, 5064},
        [755] = {4848, 5066},
        [859] = {5768},
        [568] = {5769},
        [938] = {6117},
        [939] = {6118},
        [940] = {6119},
        [669] = {4842},
        [671] = {4850},
        [754] = {4851},
        [720] = {5802},
        [967] = {6107, 6177},
        [757] = {5416, 6045, 6108},
        [961] = {6457, 6456},
        [959] = {6469, 6470},
        [994] = {6755, 6756},
        [960] = {6757, 6758},
        [962] = {6759},
        [1001] = {7413, 6760},
        [1004] = {637, 6761},
        [1007] = {645, 6762},
        [1011] = {6763},
        [1008] = {6844},
        [1009] = {6845},
        [996] = {6689},
        [1098] = {8072},
        [1136] = {8462},
    },
}

function AzerothCompendium:OnInstanceClearedChanged(callback)
    local ic = AzerothCompendium.InstanceCleared
    if type(callback) == "function" then
        tinsert(ic.listeners, callback)

        return
    end

    for _, listener in ipairs(ic.listeners) do
        pcall(listener)
    end
end

function AzerothCompendium:InvalidateInstanceClearedCache()
    local ic = AzerothCompendium.InstanceCleared
    ic.cache = nil
    ic.cacheTime = 0
end

function AzerothCompendium:IsInstanceEndBoss(instID, npcID)
    if instID == nil or npcID == nil then return false end
    local list = AzerothCompendium.InstanceCleared.ENDBOSSES[instID]
    if type(list) ~= "table" then return false end
    for _, bossNpcID in ipairs(list) do
        if bossNpcID == npcID then return true end
    end

    return false
end

function AzerothCompendium:MarkInstanceCleared(instID, silent, timestamp)
    if instID == nil then return false end
    ACOTABPC = ACOTABPC or {}
    if type(ACOTABPC.DUNGEONCLEARED) ~= "table" then ACOTABPC.DUNGEONCLEARED = {} end
    local already = ACOTABPC.DUNGEONCLEARED[instID] ~= nil
    if not already then
        ACOTABPC.DUNGEONCLEARED[instID] = timestamp or (time and time()) or true
        AzerothCompendium:InvalidateInstanceClearedCache()
        if not silent then AzerothCompendium:OnInstanceClearedChanged() end

        return true
    end

    return false
end

function AzerothCompendium:SyncClearedFromHistory()
    local ic = AzerothCompendium.InstanceCleared
    if ic.syncedHistory then return end
    if type(ACOTABPC) ~= "table" then return end
    ic.syncedHistory = true
    local runs = {}
    if type(ACOTABPC.DUNGEONRUN) == "table" then tinsert(runs, ACOTABPC.DUNGEONRUN) end
    if type(ACOTABPC.DUNGEONRUNS) == "table" then
        for _, run in ipairs(ACOTABPC.DUNGEONRUNS) do
            if type(run) == "table" then tinsert(runs, run) end
        end
    end

    if #runs == 0 then return end
    local instances = AzerothCompendium.INSTANCES or {}
    local instanceMaps = AzerothCompendium.WorldMap and AzerothCompendium.WorldMap.instanceMaps
    for _, run in ipairs(runs) do
        local ts = run.finished or run.left or run.start
        local candidates = {}
        local mapped = run.instanceID ~= nil and instanceMaps and instanceMaps[run.instanceID]
        local wanted = nil
        if mapped ~= nil then
            wanted = {}
            for _, id in ipairs(mapped) do
                wanted[id] = true
            end
        end

        for _, inst in ipairs(instances) do
            if inst.id == run.instanceID or inst.parentID == run.instanceID or (wanted ~= nil and wanted[inst.id]) then tinsert(candidates, inst) end
        end

        if #candidates == 0 and type(run.name) == "string" then
            for _, inst in ipairs(instances) do
                if inst.name == run.name or AzerothCompendium:GetInstanceBaseName(inst) == run.name then tinsert(candidates, inst) end
            end
        end

        if run.finished ~= nil then
            if run.wing ~= nil then
                AzerothCompendium:MarkInstanceCleared(run.wing, true, ts)
            elseif #candidates == 1 then
                AzerothCompendium:MarkInstanceCleared(candidates[1].id, true, ts)
            elseif run.instanceID ~= nil and #candidates == 0 then
                AzerothCompendium:MarkInstanceCleared(run.instanceID, true, ts)
            end
        end

        if type(run.killed) == "table" then
            for _, inst in ipairs(candidates) do
                for _, npcID in ipairs(ic.ENDBOSSES[inst.id] or {}) do
                    if run.killed[npcID] then
                        AzerothCompendium:MarkInstanceCleared(inst.id, true, ts)
                        break
                    end
                end
            end
        end
    end
end

function AzerothCompendium:ParseStatisticCount(raw)
    if raw == nil or (type(issecretvalue) == "function" and issecretvalue(raw)) then return 0 end
    if type(raw) == "number" then return raw > 0 and raw or 0 end
    if type(raw) ~= "string" then return 0 end
    local cleaned = raw:gsub("[%s,%.]", "")
    if cleaned == "" or cleaned:find("%D") then return 0 end

    return tonumber(cleaned) or 0
end

function AzerothCompendium:GetInstanceClearedInfo(inst)
    if inst == nil or (inst.type ~= "dungeon" and inst.type ~= "raid") then return nil end
    AzerothCompendium:SyncClearedFromHistory()
    local ic = AzerothCompendium.InstanceCleared
    local now = GetTime()
    if ic.cache == nil or now - ic.cacheTime >= 2 then
        ic.cache = {}
        ic.cacheTime = now
    end

    local cached = ic.cache[inst.id]
    if cached ~= nil then return cached ~= false and cached or nil end
    local result = nil
    local flavor = AzerothCompendium:GetFlavor()
    if flavor == FLAVOR_FOREVER and type(GetStatistic) == "function" then
        local statIDs = AzerothCompendium.FOREVERBOSSKILLSTATS and AzerothCompendium.FOREVERBOSSKILLSTATS[inst.id]
        if type(statIDs) == "table" then
            local bestKills = 0
            for _, statID in ipairs(statIDs) do
                local ok, raw = pcall(GetStatistic, statID)
                if ok then
                    local kills = AzerothCompendium:ParseStatisticCount(raw)
                    if kills > bestKills then bestKills = kills end
                end
            end

            if bestKills > 0 then
                result = {
                    cleared = true,
                    source = "stat",
                    kills = bestKills
                }
            end
        end
    end

    if result == nil and flavor ~= FLAVOR_FOREVER and type(GetAchievementInfo) == "function" then
        local achIDs = ic.ACHIEVEMENTS[inst.id]
        if type(achIDs) == "table" then
            local hasSecret = type(issecretvalue) == "function"
            for _, achID in ipairs(achIDs) do
                local ok, id, name, _, completed, _, _, _, _, _, _, _, _, wasEarnedByMe = pcall(GetAchievementInfo, achID)
                if ok and id ~= nil and (not hasSecret or (not issecretvalue(completed) and not issecretvalue(wasEarnedByMe))) then
                    local doneByMe = (wasEarnedByMe ~= nil and wasEarnedByMe == true) or (wasEarnedByMe == nil and completed == true)
                    if doneByMe then
                        local safeName = (not hasSecret or not issecretvalue(name)) and type(name) == "string" and name or nil
                        result = {
                            cleared = true,
                            source = "achievement",
                            achievementID = id,
                            achievementName = safeName
                        }
                        break
                    end
                end
            end
        end
    end

    if result == nil and type(ACOTABPC) == "table" and type(ACOTABPC.DUNGEONCLEARED) == "table" and ACOTABPC.DUNGEONCLEARED[inst.id] then
        result = {
            cleared = true,
            source = "saved",
            timestamp = tonumber(ACOTABPC.DUNGEONCLEARED[inst.id])
        }
    end

    ic.cache[inst.id] = result or false

    return result
end

function AzerothCompendium:InvalidateTransmogCache()
    if AzerothCompendium.InstanceCleared ~= nil then
        AzerothCompendium.InstanceCleared.transmogCache = nil
        AzerothCompendium.InstanceCleared.transmogCacheKey = nil
        AzerothCompendium.InstanceCleared.transmogItemCache = nil
        AzerothCompendium.InstanceCleared.appearanceCollectedCache = nil
    end
end

function AzerothCompendium:OnTransmogItemReceived(itemID, success)
    if itemID == nil then return end
    AzerothCompendium.ItemTransmogPending[itemID] = nil
    if not success then AzerothCompendium.ItemTransmogFailed[itemID] = true end
    local ic = AzerothCompendium.InstanceCleared
    if ic ~= nil then
        if ic.transmogItemCache ~= nil then ic.transmogItemCache[itemID] = nil end
        local insts = AzerothCompendium.ItemTransmogPendingInstances[itemID]
        if insts ~= nil and ic.transmogCache ~= nil then
            for instID in pairs(insts) do
                ic.transmogCache[instID] = nil
            end
        end
    end
    AzerothCompendium.ItemTransmogPendingInstances[itemID] = nil
end

function AzerothCompendium:HasTransmogCollectionAPI()
    return C_TransmogCollection ~= nil and type(C_TransmogCollection.GetItemInfo) == "function"
end

function AzerothCompendium:IsAppearanceCollected(itemID, appearanceID, sourceID)
    if C_TransmogCollection == nil then return false end
    local ic = AzerothCompendium.InstanceCleared
    if appearanceID ~= nil and ic ~= nil and ic.appearanceCollectedCache ~= nil then
        local cached = ic.appearanceCollectedCache[appearanceID]
        if cached ~= nil then return cached end
    end

    local hasSecret = type(issecretvalue) == "function"
    local result = false
    local checkedAllSources = false
    if type(C_TransmogCollection.PlayerHasTransmog) == "function" then
        local ok, has = pcall(C_TransmogCollection.PlayerHasTransmog, itemID)
        if ok and (not hasSecret or not issecretvalue(has)) and has == true then result = true end
    end

    if not result and sourceID ~= nil and type(C_TransmogCollection.PlayerHasTransmogItemModifiedAppearance) == "function" then
        local ok, has = pcall(C_TransmogCollection.PlayerHasTransmogItemModifiedAppearance, sourceID)
        if ok and (not hasSecret or not issecretvalue(has)) and has == true then result = true end
    end

    if not result and appearanceID ~= nil and type(C_TransmogCollection.GetAllAppearanceSources) == "function" and type(C_TransmogCollection.PlayerHasTransmogItemModifiedAppearance) == "function" then
        local ok, sources = pcall(C_TransmogCollection.GetAllAppearanceSources, appearanceID)
        if ok and type(sources) == "table" then
            checkedAllSources = true
            for _, altSourceID in ipairs(sources) do
                local okHas, has = pcall(C_TransmogCollection.PlayerHasTransmogItemModifiedAppearance, altSourceID)
                if not okHas or (hasSecret and issecretvalue(has)) then
                    checkedAllSources = false
                elseif has == true then
                    result = true
                    break
                end
            end
        end
    elseif not result and appearanceID ~= nil and type(C_TransmogCollection.GetAppearanceSources) == "function" then
        local ok, sources = pcall(C_TransmogCollection.GetAppearanceSources, appearanceID)
        if ok and type(sources) == "table" then
            checkedAllSources = true
            for _, src in ipairs(sources) do
                if type(src) == "table" then
                    if hasSecret and issecretvalue(src.isCollected) then
                        checkedAllSources = false
                    elseif src.isCollected == true then
                        result = true
                        break
                    end
                end
            end
        end
    end

    if appearanceID ~= nil and ic ~= nil and (result or checkedAllSources) then
        ic.appearanceCollectedCache = ic.appearanceCollectedCache or {}
        ic.appearanceCollectedCache[appearanceID] = result
    end

    return result
end

AzerothCompendium.ItemBindTypes = {}
AzerothCompendium.ItemTransmogPending = {}
AzerothCompendium.ItemTransmogPendingInstances = {}
AzerothCompendium.ItemTransmogRequested = {}
AzerothCompendium.ItemTransmogFailed = {}
AzerothCompendium.NON_TRANSMOG_INVTYPES = {
    [""] = true,
    INVTYPE_NON_EQUIP = true,
    INVTYPE_NON_EQUIP_IGNORE = true,
    INVTYPE_NECK = true,
    INVTYPE_FINGER = true,
    INVTYPE_TRINKET = true,
    INVTYPE_BAG = true,
    INVTYPE_QUIVER = true,
    INVTYPE_RELIC = true,
    INVTYPE_AMMO = true
}

function AzerothCompendium:GetItemBindType(itemID)
    if itemID == nil then return nil end
    local cached = AzerothCompendium.ItemBindTypes[itemID]
    if cached ~= nil then return cached end
    local isCached = C_Item and C_Item.IsItemDataCachedByID
    if isCached ~= nil and not isCached(itemID) then return nil end
    local bindType = select(14, AzerothCompendium:GetItemInfo(itemID))
    if bindType == nil or (type(issecretvalue) == "function" and issecretvalue(bindType)) then return nil end
    if type(bindType) == "number" then
        AzerothCompendium.ItemBindTypes[itemID] = bindType
        return bindType
    end
    return nil
end

function AzerothCompendium:IsItemBoE(itemID)
    local bindType = AzerothCompendium:GetItemBindType(itemID)
    if bindType == nil then return nil end
    local boe = Enum and Enum.ItemBind and Enum.ItemBind.OnEquip or LE_ITEM_BIND_ON_EQUIP or 2
    return bindType == boe
end

function AzerothCompendium:IsItemTransmogCollected(itemID)
    if itemID == nil or not AzerothCompendium:HasTransmogCollectionAPI() then return false, false end
    local ic = AzerothCompendium.InstanceCleared
    if ic ~= nil and ic.transmogItemCache ~= nil then
        local cached = ic.transmogItemCache[itemID]
        if cached ~= nil then return cached, false end
    end

    local hasSecret = type(issecretvalue) == "function"
    local _, _, _, invType, _, classID = AzerothCompendium:GetItemInfoInstant(itemID)
    if classID ~= nil and classID ~= 2 and classID ~= 4 then
        if ic ~= nil then
            ic.transmogItemCache = ic.transmogItemCache or {}
            ic.transmogItemCache[itemID] = false
        end
        return false, false
    end

    if invType ~= nil and AzerothCompendium.NON_TRANSMOG_INVTYPES[invType] then
        if ic ~= nil then
            ic.transmogItemCache = ic.transmogItemCache or {}
            ic.transmogItemCache[itemID] = false
        end
        return false, false
    end

    local ok, appearanceID, sourceID = pcall(C_TransmogCollection.GetItemInfo, itemID)
    if hasSecret and issecretvalue(sourceID) then sourceID = nil end
    if not ok or appearanceID == nil or appearanceID == 0 or (hasSecret and issecretvalue(appearanceID)) then
        local isCached = C_Item and C_Item.IsItemDataCachedByID
        local existsByID = C_Item and C_Item.DoesItemExistByID
        if isCached ~= nil and not isCached(itemID) and (existsByID == nil or existsByID(itemID)) and not AzerothCompendium.ItemTransmogFailed[itemID] then
            AzerothCompendium.ItemTransmogPending[itemID] = true
            local request = C_Item and C_Item.RequestLoadItemDataByID
            if request ~= nil and not AzerothCompendium.ItemTransmogRequested[itemID] then
                AzerothCompendium.ItemTransmogRequested[itemID] = true
                request(itemID)
            end
            return false, true
        end

        if ic ~= nil then
            ic.transmogItemCache = ic.transmogItemCache or {}
            ic.transmogItemCache[itemID] = false
        end
        return false, false
    end

    local collected = AzerothCompendium:IsAppearanceCollected(itemID, appearanceID, sourceID) == true
    if ic ~= nil then
        ic.transmogItemCache = ic.transmogItemCache or {}
        ic.transmogItemCache[itemID] = collected
    end
    return collected, false
end

function AzerothCompendium:GetInstanceTransmogCacheKey()
    local flavor = AzerothCompendium:GetFlavor()
    local alliance = AzerothCompendium:IsQuestSideVisible(1) and "1" or "0"
    local horde = AzerothCompendium:IsQuestSideVisible(2) and "1" or "0"
    local classFilter = AzerothCompendium.IsClassFilterOn and AzerothCompendium:IsClassFilterOn() == true and "1" or "0"
    local heroic = flavor == "tbc" and AzerothCompendium:IsHeroicSelected() and "1" or "0"
    return flavor .. ":" .. alliance .. horde .. ":" .. classFilter .. ":" .. heroic
end

function AzerothCompendium:GetInstanceTransmogProgress(inst)
    if inst == nil or (inst.type ~= "dungeon" and inst.type ~= "raid") then return nil end
    if not AzerothCompendium:HasTransmogCollectionAPI() then return nil end
    local ic = AzerothCompendium.InstanceCleared
    local cacheKey = AzerothCompendium:GetInstanceTransmogCacheKey()
    if ic.transmogCache == nil or ic.transmogCacheKey ~= cacheKey then
        ic.transmogCache = {}
        ic.transmogCacheKey = cacheKey
    end
    local now = GetTime and GetTime() or 0
    local cached = ic.transmogCache[inst.id]
    if cached ~= nil then
        if cached == false then return nil end
        if not cached.pending or (now - (cached.time or 0)) < 10 then return cached.total > 0 and cached or nil end
    end
    local hasSecret = type(issecretvalue) == "function"
    local isCached = C_Item and C_Item.IsItemDataCachedByID
    local existsByID = C_Item and C_Item.DoesItemExistByID
    local request = C_Item and C_Item.RequestLoadItemDataByID
    local pending = AzerothCompendium.ItemTransmogPending
    local pendingInsts = AzerothCompendium.ItemTransmogPendingInstances
    local requested = AzerothCompendium.ItemTransmogRequested
    local failed = AzerothCompendium.ItemTransmogFailed
    local nonTmogSlots = AzerothCompendium.NON_TRANSMOG_INVTYPES
    local hasPending = false
    local pendingBatch = nil
    local seenItems = {}
    local seenAppearances = {}
    local total = 0
    local collected = 0
    local function MarkPending(itemID)
        if failed[itemID] then return end
        hasPending = true
        pending[itemID] = true
        if inst.id ~= nil then
            local map = pendingInsts[itemID]
            if map == nil then
                map = {}
                pendingInsts[itemID] = map
            end
            map[inst.id] = true
        end
        if not requested[itemID] then
            requested[itemID] = true
            if AzerothCompendium.PreloadFirst ~= nil then
                pendingBatch = pendingBatch or {}
                pendingBatch[#pendingBatch + 1] = itemID
            elseif request ~= nil then
                request(itemID)
            end
        end
    end

    local function CheckItem(entry)
        local itemID = entry[1]
        if itemID == nil or seenItems[itemID] then return end
        seenItems[itemID] = true
        local itemSide = AzerothCompendium.ITEMSIDES and AzerothCompendium.ITEMSIDES[itemID]
        if itemSide ~= nil and not AzerothCompendium:IsQuestSideVisible(itemSide) then return end
        if existsByID ~= nil and not existsByID(itemID) then return end
        local _, _, _, invType, _, classID = AzerothCompendium:GetItemInfoInstant(itemID)
        if classID ~= nil and classID ~= 2 and classID ~= 4 then return end
        if invType ~= nil and nonTmogSlots[invType] then return end
        local ok, appearanceID, sourceID = pcall(C_TransmogCollection.GetItemInfo, itemID)
        if not ok or appearanceID == nil or appearanceID == 0 or (hasSecret and issecretvalue(appearanceID)) then
            if isCached ~= nil and not isCached(itemID) then MarkPending(itemID) end
            return
        end

        local isBoE = AzerothCompendium:IsItemBoE(itemID)
        if isBoE == nil then
            if isCached == nil or not isCached(itemID) then
                MarkPending(itemID)
                return
            end
            isBoE = false
        end

        if isBoE or AzerothCompendium:IsJunkItem(itemID) then return end
        if seenAppearances[appearanceID] then return end
        seenAppearances[appearanceID] = true
        total = total + 1
        if AzerothCompendium:IsAppearanceCollected(itemID, appearanceID, sourceID) then collected = collected + 1 end
    end

    for _, boss in ipairs(inst.bosses or {}) do
        if not boss.trash and not boss.all and not boss.recipes and AzerothCompendium:IsBossForPlayer(boss) then
            for _, entry in ipairs(AzerothCompendium:GetBossLoot(boss) or {}) do
                CheckItem(entry)
            end
        end
    end

    if pendingBatch ~= nil and AzerothCompendium.PreloadFirst ~= nil then AzerothCompendium:PreloadFirst(pendingBatch) end

    if total == 0 then
        if hasPending then
            ic.transmogCache[inst.id] = {
                collected = 0,
                total = 0,
                complete = false,
                pending = true,
                time = now
            }
        else
            ic.transmogCache[inst.id] = false
        end

        return nil
    end

    local result = {
        collected = collected,
        total = total,
        complete = not hasPending and collected >= total,
        pending = hasPending,
        time = now
    }
    ic.transmogCache[inst.id] = result

    return result
end

function AzerothCompendium:InvalidateRecipeCache()
    if AzerothCompendium.InstanceCleared ~= nil then
        AzerothCompendium.InstanceCleared.recipeKnownCache = nil
        AzerothCompendium.InstanceCleared.recipeProgressCache = nil
        AzerothCompendium.InstanceCleared.recipeProgressKey = nil
    end
end

function AzerothCompendium:IsRecipeItemLearned(itemID)
    if itemID == nil then return false end
    local ic = AzerothCompendium.InstanceCleared
    if ic.recipeKnownCache == nil then ic.recipeKnownCache = {} end
    local cached = ic.recipeKnownCache[itemID]
    if cached ~= nil then return cached end
    local knownText = type(ITEM_SPELL_KNOWN) == "string" and ITEM_SPELL_KNOWN or nil
    if knownText == nil or knownText == "" then return false end
    local texts = AzerothCompendium:ReadItemTooltipLines(itemID)
    if #texts == 0 or texts[1] == RETRIEVING_ITEM_INFO or texts[1] == RETRIEVING_DATA then return false end
    local hasSecret = type(issecretvalue) == "function"
    local learned = false
    for _, text in ipairs(texts) do
        if type(text) == "string" and (not hasSecret or not issecretvalue(text)) and (text == knownText or text:find(knownText, 1, true) ~= nil) then
            learned = true
            break
        end
    end

    if #texts >= 2 or learned then ic.recipeKnownCache[itemID] = learned end

    return learned
end

function AzerothCompendium:GetInstanceRecipeCacheKey()
    return AzerothCompendium:GetInstanceTransmogCacheKey() .. ":" .. (AzerothCompendium:GetPlayerProfessions().key or "")
end

function AzerothCompendium:GetInstanceRecipeProgress(inst)
    if inst == nil or (inst.type ~= "dungeon" and inst.type ~= "raid") then return nil end
    local ic = AzerothCompendium.InstanceCleared
    local cacheKey = AzerothCompendium:GetInstanceRecipeCacheKey()
    if ic.recipeProgressCache == nil or ic.recipeProgressKey ~= cacheKey then
        ic.recipeProgressCache = {}
        ic.recipeProgressKey = cacheKey
    end
    local now = GetTime and GetTime() or 0
    local cached = ic.recipeProgressCache[inst.id]
    if cached ~= nil then
        if cached == false then return nil end
        if not cached.pending or (now - (cached.time or 0)) < 2 then return cached end
    end

    local seen = {}
    local learned = 0
    local total = 0
    local hasPending = false
    local function CheckRecipe(entry)
        local itemID = entry[1]
        if itemID == nil or seen[itemID] then return end
        local chance = tonumber(entry[2])
        for _, mob in ipairs(entry.mobs or {}) do
            local mobChance = tonumber(mob.chance)
            if mobChance ~= nil and (chance == nil or mobChance > chance) then chance = mobChance end
        end

        if chance ~= nil and chance > 0 and chance < AzerothCompendium.LOW_CHANCE_LIMIT then return end
        local _, _, _, _, _, infoClassID, subClassID = AzerothCompendium:GetItemInfoInstant(itemID)
        local classID = entry.itemClass or infoClassID
        if classID ~= 9 then return end
        if subClassID == nil or AzerothCompendium.RecipeSkillLines[subClassID] == nil then return end
        if not AzerothCompendium:IsRecipeForMyProfessions(subClassID) then return end
        seen[itemID] = true
        local itemSide = AzerothCompendium.ITEMSIDES and AzerothCompendium.ITEMSIDES[itemID]
        if itemSide ~= nil and not AzerothCompendium:IsQuestSideVisible(itemSide) then return end
        total = total + 1
        if AzerothCompendium:IsRecipeItemLearned(itemID) then
            learned = learned + 1
        elseif ic.recipeKnownCache == nil or ic.recipeKnownCache[itemID] == nil then
            hasPending = true
        end
    end

    for _, boss in ipairs(inst.bosses or {}) do
        if AzerothCompendium:IsBossForPlayer(boss) then
            for _, entry in ipairs(AzerothCompendium:GetBossLoot(boss) or {}) do
                CheckRecipe(entry)
            end
        end
    end

    if total == 0 then
        ic.recipeProgressCache[inst.id] = false
        return nil
    end

    local result = {
        learned = learned,
        total = total,
        pending = hasPending,
        time = now
    }
    ic.recipeProgressCache[inst.id] = result
    return result
end

function AzerothCompendium:IsInstanceGoldComplete(inst, cacheOnly)
    if inst == nil or (inst.type ~= "dungeon" and inst.type ~= "raid") then return false, nil, nil end
    local ic = AzerothCompendium.InstanceCleared
    local tmog = nil
    local tmogPending = false
    if AzerothCompendium:HasTransmogCollectionAPI() then
        local cachedTmog = nil
        if cacheOnly then
            if ic.transmogCache == nil or ic.transmogCacheKey ~= AzerothCompendium:GetInstanceTransmogCacheKey() then return nil end
            cachedTmog = ic.transmogCache[inst.id]
            if cachedTmog == nil then return nil end
            if cachedTmog ~= false then
                local now = GetTime and GetTime() or 0
                if cachedTmog.pending and (now - (cachedTmog.time or 0)) >= 10 then return nil end
                tmog = cachedTmog.total > 0 and cachedTmog or nil
                tmogPending = cachedTmog.pending == true
            end
        else
            tmog = AzerothCompendium:GetInstanceTransmogProgress(inst)
            cachedTmog = ic.transmogCache and ic.transmogCache[inst.id]
            tmogPending = type(cachedTmog) == "table" and cachedTmog.pending == true
        end
    end

    if tmogPending then return false, tmog, nil end

    local hasAny = false
    if tmog ~= nil and tmog.total > 0 then
        hasAny = true
        if not tmog.complete then return false, tmog, nil end
    end

    local recipes = nil
    if cacheOnly then
        if ic.recipeProgressCache == nil or ic.recipeProgressKey ~= AzerothCompendium:GetInstanceRecipeCacheKey() then return nil end
        local cachedRecipes = ic.recipeProgressCache[inst.id]
        if cachedRecipes == nil then return nil end
        if cachedRecipes ~= false then
            local now = GetTime and GetTime() or 0
            if cachedRecipes.pending and (now - (cachedRecipes.time or 0)) >= 2 then return nil end
            recipes = cachedRecipes
        end
    else
        recipes = AzerothCompendium:GetInstanceRecipeProgress(inst)
    end

    if recipes ~= nil and recipes.total > 0 then
        hasAny = true
        if recipes.learned < recipes.total then return false, tmog, recipes end
    end

    return hasAny, tmog, recipes
end

function AzerothCompendium:GetInstanceKeyStatus(inst)
    local attunement = AzerothCompendium:GetAttunement(inst)
    if attunement == nil or attunement.key == nil or attunement.opens ~= nil then return nil end
    local owned = AzerothCompendium:HasAttunementKey(attunement.key)
    if not owned then
        for _, questID in ipairs(attunement.done or {}) do
            if AzerothCompendium:IsQuestCompleted(questID) then
                owned = true
                break
            end
        end
    end

    return owned and 1 or 0, 1, attunement.key
end

function AzerothCompendium:GetInstanceBossCount(inst)
    if inst == nil or (inst.type ~= "dungeon" and inst.type ~= "raid") then return 0 end
    local count = 0
    for _, boss in ipairs(inst.bosses or {}) do
        if not boss.trash and not boss.all and not boss.recipes and AzerothCompendium:IsBossForPlayer(boss) then count = count + 1 end
    end

    return count
end

function AzerothCompendium:FormatRunDuration(seconds)
    seconds = max(0, floor(tonumber(seconds) or 0))
    local hours = floor(seconds / 3600)
    local minutes = floor(seconds % 3600 / 60)
    if hours > 0 then return format("%d:%02d:%02d", hours, minutes, seconds % 60) end

    return format("%d:%02d", minutes, seconds % 60)
end

function AzerothCompendium:GetInstanceBestRunTime(inst)
    if inst == nil or inst.id == nil or type(ACOTABPC) ~= "table" or type(ACOTABPC.DUNGEONBESTS) ~= "table" then return nil end
    local bests = ACOTABPC.DUNGEONBESTS
    local ids = {tostring(inst.id)}
    local instanceMaps = AzerothCompendium.WorldMap and AzerothCompendium.WorldMap.instanceMaps
    if type(instanceMaps) == "table" then
        for mapID, mapped in pairs(instanceMaps) do
            if type(mapped) == "table" and #mapped == 1 and mapped[1] == inst.id and tostring(mapID) ~= ids[1] then
                tinsert(ids, tostring(mapID))
            end
        end
    end

    local bestTime = nil
    local function Consider(entry)
        if type(entry) ~= "table" then return end
        local t = tonumber(entry.time)
        if t ~= nil and t > 0 and (bestTime == nil or t < bestTime) then bestTime = t end
    end

    for _, idStr in ipairs(ids) do
        Consider(bests["ranked:" .. idStr])
        Consider(bests[idStr])
    end

    if bestTime == nil then
        for _, idStr in ipairs(ids) do
            local rankedPrefix = "ranked:" .. idStr .. ":"
            local plainPrefix = idStr .. ":"
            for key, entry in pairs(bests) do
                if type(key) == "string" and (key:sub(1, #rankedPrefix) == rankedPrefix or key:sub(1, #plainPrefix) == plainPrefix) then Consider(entry) end
            end
        end
    end

    return bestTime
end

function AzerothCompendium:GetInstanceEntranceZoneName(inst)
    return GetLocationZoneName(AzerothCompendium:GetInstanceEntrance(inst))
end

function AzerothCompendium:SetInstanceEntranceWaypoint(inst)
    return SetLocationWaypoint(AzerothCompendium:GetInstanceEntrance(inst))
end

function AzerothCompendium:GetInstancePath(inst)
    return GetInstanceLocation(AzerothCompendium.INSTANCEPATHS, inst)
end

function AzerothCompendium:GetInstancePathZoneName(inst)
    return GetLocationZoneName(AzerothCompendium:GetInstancePath(inst))
end

function AzerothCompendium:SetInstancePathWaypoint(inst)
    return SetLocationWaypoint(AzerothCompendium:GetInstancePath(inst))
end

function AzerothCompendium:GetInstanceMeetingStone(inst)
    return GetInstanceLocation(AzerothCompendium.MEETINGSTONES, inst)
end

function AzerothCompendium:GetInstanceMeetingStoneZoneName(inst)
    return GetLocationZoneName(AzerothCompendium:GetInstanceMeetingStone(inst))
end

function AzerothCompendium:SetInstanceMeetingStoneWaypoint(inst)
    return SetLocationWaypoint(AzerothCompendium:GetInstanceMeetingStone(inst))
end

function AzerothCompendium:GetVendorLocation(inst)
    local location = inst and inst.vendor and AzerothCompendium.VENDORLOCATIONS and AzerothCompendium.VENDORLOCATIONS[inst.id]
    if location and type(location[1]) == "table" then location = location[AzerothCompendium:IsQuestSideVisible(2) and 2 or 1] end
    if location == nil or location[2] == nil or location[3] == nil then return nil end

    return location
end

function AzerothCompendium:GetVendorZoneName(inst)
    return GetLocationZoneName(AzerothCompendium:GetVendorLocation(inst))
end

function AzerothCompendium:SetVendorWaypoint(inst)
    return SetLocationWaypoint(AzerothCompendium:GetVendorLocation(inst))
end

function AzerothCompendium:SetMapWaypoint(mapID, x, y)
    if mapID == nil then return false end
    if InCombatLockdown and InCombatLockdown() then return false, "combat" end

    return AzerothCompendium:SetTrackedWaypoint(mapID, x / 100, y / 100)
end

function AzerothCompendium:HasNativeWaypoints()
    return C_Map ~= nil and C_Map.SetUserWaypoint ~= nil
end

function AzerothCompendium:CanOpenWorldMapTo()
    return C_Map ~= nil and C_Map.OpenWorldMap ~= nil
end

function AzerothCompendium:OpenWorldMapTo(mapID)
    if mapID == nil or not AzerothCompendium:CanOpenWorldMapTo() then return false end
    if InCombatLockdown and InCombatLockdown() then return false end
    C_Map.OpenWorldMap(mapID)

    return true
end

function AzerothCompendium:ShowWaypointMapDeferred()
    local waypoint = AzerothCompendium:GetUserWaypoint()
    local mapID = waypoint and waypoint.uiMapID
    if mapID == nil or C_Timer == nil then return end
    C_Timer.After(0, function()
        if InCombatLockdown and InCombatLockdown() then return end
        if not (WorldMapFrame and WorldMapFrame:IsShown()) then return end
        if WorldMapFrame.GetMapID and WorldMapFrame:GetMapID() == mapID then return end
        if AzerothCompendium:CanOpenWorldMapTo() then
            AzerothCompendium:OpenWorldMapTo(mapID)
        elseif WorldMapFrame.SetMapID then
            WorldMapFrame:SetMapID(mapID)
        end
    end)
end

local mapOpener

local WORLD_MAP_CLICK_BUTTONS = {"MiniMapWorldMapButton", "QuestLogMicroButton"}

local function GetWorldMapClickButton()
    for _, name in ipairs(WORLD_MAP_CLICK_BUTTONS) do
        local button = _G[name]
        if type(button) == "table" and button.Click ~= nil and not (button.IsForbidden and button:IsForbidden()) then return button end
    end

    return nil
end

local function IsMapOpenerLocked()
    return InCombatLockdown ~= nil and InCombatLockdown()
end

local function ReleaseMapOpener()
    if mapOpener == nil or IsMapOpenerLocked() then return end
    local owner = mapOpener.owner
    mapOpener.owner = nil
    mapOpener.onClick = nil
    mapOpener.clickButton = nil
    mapOpener:Hide()
    if owner and owner.UnlockHighlight then owner:UnlockHighlight() end
end

local function CreateMapOpener()
    local opener = CreateFrame("Button", nil, UIParent, "SecureActionButtonTemplate")
    opener:SetFrameStrata("FULLSCREEN_DIALOG")
    if SecureActionButton_ShouldUseOnKeyDown then
        opener:RegisterForClicks("LeftButtonUp", "LeftButtonDown")
    else
        opener:RegisterForClicks("LeftButtonUp")
    end
    opener:Hide()
    opener:SetScript("PreClick", function(sel, _, down)
        if SecureActionButton_ShouldUseOnKeyDown and (down == true) ~= (SecureActionButton_ShouldUseOnKeyDown(sel) == true) then return end
        if sel.clickButton then
            sel:SetAttribute("type1", "click")
            sel:SetAttribute("clickbutton1", sel.clickButton)
            return
        end

        local opened = false
        if sel.owner and sel.onClick then opened = sel.onClick(sel.owner) == true end
        if opened then AzerothCompendium:ShowWaypointMapDeferred() end
        if WorldMapFrame and WorldMapFrame:IsShown() then opened = false end
        sel:SetAttribute("type1", opened and "click" or nil)
        sel:SetAttribute("clickbutton1", opened and GetWorldMapClickButton() or nil)
    end)

    opener:SetScript("OnEnter", function(sel)
        local owner = sel.owner
        if owner == nil then return end
        if owner.LockHighlight then owner:LockHighlight() end
        local onEnter = owner:GetScript("OnEnter")
        if onEnter then onEnter(owner) end
    end)

    opener:SetScript("OnLeave", function(sel)
        local owner = sel.owner
        ReleaseMapOpener()
        local onLeave = owner and owner:GetScript("OnLeave")
        if onLeave then onLeave(owner) end
    end)

    opener:SetScript("OnUpdate", AzerothCompendium.Profile("core MapOpener OnUpdate", function(sel)
        local owner = sel.owner
        if owner == nil or not owner:IsVisible() or not owner:IsMouseOver() then
            local onLeave = owner and owner:GetScript("OnLeave")
            ReleaseMapOpener()
            if onLeave then onLeave(owner) end
        end
    end))

    opener:RegisterEvent("PLAYER_REGEN_DISABLED")
    opener:SetScript("OnEvent", ReleaseMapOpener)

    return opener
end

local LFG_CLICK_BUTTONS = {"LFDMicroButton", "LFGMicroButton"}

function AzerothCompendium:GetLFGClickButton()
    for _, name in ipairs(LFG_CLICK_BUTTONS) do
        local button = _G[name]
        if type(button) == "table" and button.Click ~= nil and not (button.IsForbidden and button:IsForbidden()) then return button end
    end

    return nil
end

function AzerothCompendium:AttachMapOpener(owner, onClick, clickButton)
    if owner == nil or IsMapOpenerLocked() or (clickButton or GetWorldMapClickButton()) == nil then return false end
    if mapOpener == nil then mapOpener = CreateMapOpener() end
    if mapOpener.owner == owner then return true end
    local left, bottom, width, height = owner:GetRect()
    if left == nil then return false end
    local ratio = owner:GetEffectiveScale() / UIParent:GetEffectiveScale()
    mapOpener.owner = owner
    mapOpener.onClick = onClick
    mapOpener.clickButton = clickButton
    mapOpener:ClearAllPoints()
    mapOpener:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", left * ratio, bottom * ratio)
    mapOpener:SetSize(width * ratio, height * ratio)
    mapOpener:Show()

    return true
end

function AzerothCompendium:IsForeverItem(itemID)
    return type(itemID) == "number" and itemID >= FOREVER_ITEM_MIN
end

local FOREVER_ACTIVITY_IDS = {
    [189001] = 805,
    [189002] = 829,
    [189003] = 827,
    [189004] = 828,
    [429003] = 813,
    [429002] = 814,
    [429001] = 815,
    [329001] = 816,
    [329002] = 1603,
}

function AzerothCompendium:UpdateInstanceLevelRanges()
    self.instanceLevelRanges = self.instanceLevelRanges or {defaults = {}}
    local state = self.instanceLevelRanges
    if state.activities == nil and self:GetFlavor() == FLAVOR_FOREVER and C_LFGList and C_LFGList.GetActivityInfoTable then
        local byMap = {}
        local byActivity = {}
        for id = 1, 2500 do
            local info = C_LFGList.GetActivityInfoTable(id)
            if info and (info.categoryID == 2 or info.categoryID == 3) and type(info.mapID) == "number" and info.mapID > 0 then
                local minLevel = type(info.minLevelSuggestion) == "number" and info.minLevelSuggestion > 0 and info.minLevelSuggestion or info.minLevel
                local maxLevel = info.maxLevelSuggestion
                if type(minLevel) == "number" and type(maxLevel) == "number" and minLevel > 0 and maxLevel >= minLevel then
                    byActivity[id] = {minLevel = minLevel, maxLevel = maxLevel}
                    local previous = byMap[info.mapID]
                    if previous == nil then
                        byMap[info.mapID] = {minLevel = minLevel, maxLevel = maxLevel}
                    elseif previous.minLevel ~= minLevel or previous.maxLevel ~= maxLevel then
                        previous.ambiguous = true
                    end
                end
            end
        end
        if next(byActivity) then state.activities = {byMap = byMap, byActivity = byActivity} end
    end

    local changed = false
    local entranceMaps = self.WorldMap and self.WorldMap.entranceMaps
    for _, inst in ipairs(self.INSTANCES or {}) do
        if state.defaults[inst] == nil then
            state.defaults[inst] = {minLevel = inst.minLevel, maxLevel = inst.maxLevel}
        end

        local range = nil
        if self:GetFlavor() == FLAVOR_FOREVER and state.activities then
            local activityID = FOREVER_ACTIVITY_IDS[inst.id]
            if activityID then
                range = state.activities.byActivity[activityID]
            elseif not inst.parentID then
                local mapID = entranceMaps and entranceMaps[inst.id] or inst.id
                local found = state.activities.byMap[mapID]
                if found and not found.ambiguous then range = found end
            end
        end

        if not range then range = state.defaults[inst] end
        if inst.minLevel ~= range.minLevel or inst.maxLevel ~= range.maxLevel then
            inst.minLevel = range.minLevel
            inst.maxLevel = range.maxLevel
            changed = true
        end
    end
    if changed then byType = nil end
end

function AzerothCompendium:GetInstances(kind)
    self:UpdateInstanceLevelRanges()
    if byType == nil then
        byType = {
            ["dungeon"] = {},
            ["raid"] = {},
            ["pvp"] = {},
            ["faction"] = {},
            ["currencies"] = {},
            ["sets"] = {}
        }

        for _, inst in ipairs(AzerothCompendium.INSTANCES or {}) do
            local list = byType[inst.type]
            if list then tinsert(list, inst) end
        end

        for _, inst in ipairs(AzerothCompendium.VENDORS or {}) do
            local list = byType[inst.type]
            if list then tinsert(list, inst) end
        end

        local function ByName(a, b)
            if (a.honor == true) ~= (b.honor == true) then return a.honor == true end

            return AzerothCompendium:GetInstanceName(a) < AzerothCompendium:GetInstanceName(b)
        end

        for _, levelKind in ipairs({"dungeon", "raid"}) do
            local order = {}
            for index, inst in ipairs(byType[levelKind]) do
                order[inst] = index
            end

            table.sort(byType[levelKind], function(a, b)
                local aMin, bMin = a.minLevel or math.huge, b.minLevel or math.huge
                if aMin ~= bMin then return aMin < bMin end
                local aMax, bMax = a.maxLevel or math.huge, b.maxLevel or math.huge
                if aMax ~= bMax then return aMax < bMax end

                return order[a] < order[b]
            end)
        end

        table.sort(byType["faction"], ByName)
        table.sort(byType["currencies"], ByName)
        table.sort(byType["pvp"], ByName)
        local setOrder = {}
        for index, inst in ipairs(byType["sets"]) do
            setOrder[inst] = index
        end
        table.sort(byType["sets"], function(a, b)
            if (a.maxLevel or 0) ~= (b.maxLevel or 0) then return (a.maxLevel or 0) < (b.maxLevel or 0) end
            return setOrder[a] < setOrder[b]
        end)
    end

    return byType[kind] or {}
end

AzerothCompendium.FactionCategoryOrder = {"shattrath", "tabard", "dungeon", "world", "sholazar", "argent", "daily", "steamwheedle", "warfront", "other"}
AzerothCompendium.FactionCategoryMaps = {
    shattrath = 111,
    sholazar = 119
}

AzerothCompendium.FactionCategoryFactions = {
    steamwheedle = 169
}

function AzerothCompendium:GetFactionCategoryName(category)
    if AzerothCompendium:GetLanguage() == GetLocale() then
        local mapID = AzerothCompendium.FactionCategoryMaps[category]
        if mapID and C_Map and C_Map.GetMapInfo then
            local info = C_Map.GetMapInfo(mapID)
            if info and type(info.name) == "string" and info.name ~= "" then return info.name end
        end

        local factionID = AzerothCompendium.FactionCategoryFactions[category]
        if factionID then
            local name = AzerothCompendium:ReadReputationByID(factionID)
            if type(name) == "string" and name ~= "" then return name end
        end
    end
    return AzerothCompendium:Trans("LID_FACTIONCAT_" .. string.upper(category or "other"))
end

AzerothCompendium.SetCategoryOrder = {"tier", "raid", "dungeon", "arena", "pvp", "world", "other"}
function AzerothCompendium:GetSetCategoryName(category)
    return AzerothCompendium:Trans("LID_SETCAT_" .. string.upper(category or "other"))
end

function AzerothCompendium:HasKindCategories(kind)
    return kind == "faction" or kind == "sets"
end

AzerothCompendium.CostCurrencyGameIDs = {
    [1901] = 392,
    [1900] = 390
}

function AzerothCompendium:GetGameCurrencyInfo(id)
    if C_CurrencyInfo == nil or C_CurrencyInfo.GetCurrencyInfo == nil then return nil end
    for _, gameID in ipairs({id, AzerothCompendium.CostCurrencyGameIDs[id]}) do
        local ok, info = pcall(C_CurrencyInfo.GetCurrencyInfo, gameID)
        if ok and type(info) == "table" and type(info.name) == "string" and info.name ~= "" then return info end
    end
    return nil
end

function AzerothCompendium:GetCostCurrencyIcon(id)
    local info = AzerothCompendium:GetGameCurrencyInfo(id)
    if info and info.iconFileID and info.iconFileID ~= 0 then return info.iconFileID end

    if id == 1901 then return "Interface\\PVPFrame\\PVP-Currency-" .. (UnitFactionGroup("player") == "Horde" and "Horde" or "Alliance") end
    if id == 1900 then return "Interface\\PVPFrame\\PVP-ArenaPoints-Icon" end
    local data = AzerothCompendium.COSTCURRENCIES and AzerothCompendium.COSTCURRENCIES[id]
    if data and data[2] ~= "" then return "Interface\\Icons\\" .. data[2] end
    return 134400
end

function AzerothCompendium:GetCostCurrencyName(id)
    local info = AzerothCompendium:GetGameCurrencyInfo(id)
    if info then return info.name end

    if id == 1901 and type(HONOR_POINTS) == "string" then return HONOR_POINTS end
    if id == 1900 and type(ARENA_POINTS) == "string" then return ARENA_POINTS end
    local data = AzerothCompendium.COSTCURRENCIES and AzerothCompendium.COSTCURRENCIES[id]
    return data and data[1] or ""
end

function AzerothCompendium:GetItemCostText(itemID)
    local cost = AzerothCompendium.ITEMCOSTS and AzerothCompendium.ITEMCOSTS[itemID]
    if cost == nil then return nil end
    local parts = {}
    for index = 1, #(cost[2] or {}), 2 do
        tinsert(parts, BreakUpLargeNumbers and BreakUpLargeNumbers(cost[2][index + 1]) or tostring(cost[2][index + 1]))
        parts[#parts] = parts[#parts] .. " |T" .. AzerothCompendium:GetCostCurrencyIcon(cost[2][index]) .. ":14:14:0:0|t"
    end

    for index = 1, #(cost[3] or {}), 2 do
        local icon = (C_Item and C_Item.GetItemIconByID and C_Item.GetItemIconByID(cost[3][index])) or (GetItemIcon and GetItemIcon(cost[3][index])) or 134400
        tinsert(parts, cost[3][index + 1] .. " |T" .. icon .. ":14:14:0:0|t")
    end

    if (cost[1] or 0) > 0 then
        if GetCoinTextureString then
            tinsert(parts, GetCoinTextureString(cost[1]))
        else
            tinsert(parts, format("%dg", floor(cost[1] / 10000)))
        end
    end
    return #parts > 0 and table.concat(parts, "  ") or nil
end

function AzerothCompendium:AddItemCostToTooltip(tooltip, itemID)
    local cost = AzerothCompendium.ITEMCOSTS and AzerothCompendium.ITEMCOSTS[itemID]
    if cost == nil then return end
    for index = 1, #(cost[2] or {}), 2 do
        tooltip:AddDoubleLine(AzerothCompendium:GetCompendiumTooltipLabel(AzerothCompendium:GetCostCurrencyName(cost[2][index])), cost[2][index + 1] .. " |T" .. AzerothCompendium:GetCostCurrencyIcon(cost[2][index]) .. ":14:14:0:0|t", 0.9, 0.9, 0.9, 1, 1, 1)
    end

    for index = 1, #(cost[3] or {}), 2 do
        local name = AzerothCompendium:GetItemDisplay(cost[3][index])
        tooltip:AddDoubleLine(AzerothCompendium:GetCompendiumTooltipLabel(name or ("item:" .. cost[3][index])), tostring(cost[3][index + 1]), 0.9, 0.9, 0.9, 1, 1, 1)
    end

    if (cost[1] or 0) > 0 and GetCoinTextureString then tooltip:AddDoubleLine(AzerothCompendium:GetCompendiumTooltipLabel(_G.MONEY or "Money"), GetCoinTextureString(cost[1]), 0.9, 0.9, 0.9, 1, 1, 1) end
end

function AzerothCompendium:GetCurrencySubText(currencyID)
    if currencyID == nil then return nil end
    local name = AzerothCompendium:GetCostCurrencyName(currencyID)
    if name == "" then return nil end
    local icon = AzerothCompendium:GetCostCurrencyIcon(currencyID)
    local info = AzerothCompendium:GetGameCurrencyInfo(currencyID)
    if info and type(info.quantity) == "number" then
        local count = BreakUpLargeNumbers and BreakUpLargeNumbers(info.quantity) or tostring(info.quantity)
        return format("|T%s:14:14:0:0|t %s (%s)", icon, name, count)
    end
    return format("|T%s:14:14:0:0|t %s", icon, name)
end

function AzerothCompendium:IsPlayerSide(side)
    if side ~= 1 and side ~= 2 then return true end

    return not IsOpposingQuestSide(side)
end

function AzerothCompendium:IsBossForPlayer(boss)
    if boss.side then
        if boss.npcs ~= nil then
            if not AzerothCompendium:IsPlayerSide(boss.side) then return false end
        elseif not AzerothCompendium:IsQuestSideVisible(boss.side) then
            return false
        end
    end
    if boss.classMask and bit and AzerothCompendium:IsClassFilterOn() == true then
        local classID = select(3, UnitClass("player"))
        if type(classID) == "number" and bit.band(boss.classMask, 2 ^ (classID - 1)) == 0 then return false end
    end
    return true
end

function AzerothCompendium:IsGroupedKind(kind)
    return kind == "dungeon" or kind == "raid" or kind == "pvp" or kind == "faction" or kind == "currencies" or kind == "sets"
end

function AzerothCompendium:GetCategoryGroups(list, order, getName)
    local byCategory, groups = {}, {}
    for _, inst in ipairs(list) do
        local category = inst.category or "other"
        byCategory[category] = byCategory[category] or {}
        tinsert(byCategory[category], inst)
    end

    for _, category in ipairs(order) do
        if byCategory[category] then
            tinsert(groups, {
                category = category,
                label = getName(AzerothCompendium, category),
                entries = byCategory[category]
            })
            byCategory[category] = nil
        end
    end

    for category, entries in pairs(byCategory) do
        tinsert(groups, {
            category = category,
            label = getName(AzerothCompendium, "other"),
            entries = entries
        })
    end
    return groups
end

function AzerothCompendium:GetKindCategoryGroups(kind, list)
    if kind == "sets" then return AzerothCompendium:GetCategoryGroups(list, AzerothCompendium.SetCategoryOrder, AzerothCompendium.GetSetCategoryName) end
    return AzerothCompendium:GetCategoryGroups(list, AzerothCompendium.FactionCategoryOrder, AzerothCompendium.GetFactionCategoryName)
end

function AzerothCompendium:GetItemDisplay(itemID)
    local name, link, quality, _, _, _, _, _, equipLoc, icon = AzerothCompendium:GetItemInfo(itemID)
    if icon == nil then
        local _, _, _, invType, texture = AzerothCompendium:GetItemInfoInstant(itemID)
        icon = texture
        equipLoc = equipLoc or invType
    end

    return name, link, quality, equipLoc, icon
end

function AzerothCompendium:GetCachedItemNameLower(itemID)
    local names = self.PerfCache.itemNames
    local name = names[itemID]
    if name ~= nil then return name end
    local isCached = C_Item and C_Item.IsItemDataCachedByID
    if isCached and not isCached(itemID) then return nil end
    name = self:GetItemInfo(itemID)
    if name == nil then return nil end
    name = strlower(name)
    names[itemID] = name
    return name
end

AzerothCompendium.LOW_CHANCE_LIMIT = 1

function AzerothCompendium:GetLowChanceKey(boss)
    if boss and boss.recipes then return "HIDELOWCHANCE_RECIPES", false end
    if boss and boss.trash then return "HIDELOWCHANCE_TRASH", false end
    return "HIDELOWCHANCE", true
end

function AzerothCompendium:IsHideLowChance(boss)
    local key, default = AzerothCompendium:GetLowChanceKey(boss)
    return AzerothCompendium:GetConfig(key, default) == true
end

function AzerothCompendium:SetHideLowChance(value, boss)
    AzerothCompendium:SetConfig(AzerothCompendium:GetLowChanceKey(boss), value == true)
end

function AzerothCompendium:IsHideCollectedTransmog()
    if not AzerothCompendium:HasTransmogCollectionAPI() then return false end
    return AzerothCompendium:GetConfig("HIDECOLLECTEDTRANSMOG", false) == true
end

function AzerothCompendium:SetHideCollectedTransmog(value)
    AzerothCompendium:SetConfig("HIDECOLLECTEDTRANSMOG", value == true)
end

function AzerothCompendium:IsLootQualityShown(quality, boss)
    if quality == nil or quality < 1 or quality > 4 then return true end
    local recipes = boss ~= nil and boss.recipes == true
    local filter = AzerothCompendium:GetConfig(recipes and "LOOTQUALITIES_RECIPES" or "LOOTQUALITIES", nil)
    if type(filter) == "table" and filter[quality] ~= nil then return filter[quality] == true end
    return recipes or quality ~= 2
end

function AzerothCompendium:SetLootQualityShown(quality, shown, boss)
    local key = boss ~= nil and boss.recipes == true and "LOOTQUALITIES_RECIPES" or "LOOTQUALITIES"
    local filter = AzerothCompendium:GetConfig(key, nil)
    if type(filter) ~= "table" then
        filter = {}
        for q = 1, 4 do
            filter[q] = AzerothCompendium:IsLootQualityShown(q, boss)
        end
    end

    filter[quality] = shown == true
    AzerothCompendium:SetConfig(key, filter)
end
AzerothCompendium.RecipeSkillLines = {
    [1] = 165,
    [2] = 197,
    [3] = 202,
    [4] = 164,
    [5] = 185,
    [6] = 171,
    [7] = 129,
    [8] = 333,
    [9] = 356,
    [10] = 755,
    [11] = 773
}

AzerothCompendium.ProfessionSpells = {
    [129] = 3273,
    [164] = 2018,
    [165] = 2108,
    [171] = 2259,
    [182] = 2366,
    [185] = 2550,
    [186] = 2575,
    [197] = 3908,
    [202] = 4036,
    [333] = 7411,
    [356] = 7620,
    [393] = 8613,
    [755] = 25229,
    [773] = 45357
}

function AzerothCompendium:IsOnlyMyProfessions()
    return AzerothCompendium:GetConfig("ONLYMYPROFESSIONS", true) ~= false
end

function AzerothCompendium:SetOnlyMyProfessions(value)
    AzerothCompendium:SetConfig("ONLYMYPROFESSIONS", value == true)
    AzerothCompendium:InvalidateInstanceQuests()
    if AzerothCompendium.SyncCompendiumProfessionFilter then AzerothCompendium:SyncCompendiumProfessionFilter() end
end

function AzerothCompendium:GetRecipeSubClassName(subClassID)
    local getSubClassInfo = C_Item and C_Item.GetItemSubClassInfo or GetItemSubClassInfo
    return getSubClassInfo and getSubClassInfo(9, subClassID) or nil
end

function AzerothCompendium:GetProfessionName(skillLine)
    local spellID = skillLine and AzerothCompendium.ProfessionSpells[skillLine]
    if spellID then
        local name = C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(spellID) or GetSpellInfo and GetSpellInfo(spellID)
        if type(name) == "string" and name ~= "" then return name end
    end

    for subClassID, line in pairs(AzerothCompendium.RecipeSkillLines) do
        if line == skillLine then
            local name = AzerothCompendium:GetRecipeSubClassName(subClassID)
            if type(name) == "string" and name ~= "" then return name end
        end
    end

    return nil
end

function AzerothCompendium:GetPlayerProfessions()
    local cache = AzerothCompendium.professionCache
    local now = GetTime()
    if cache and now - cache.time < 1 then return cache end
    cache = {
        time = now,
        names = {},
        lines = {},
        ranks = {},
        list = {},
        key = ""
    }

    if GetProfessions and GetProfessionInfo then
        for _, index in pairs({GetProfessions()}) do
            local name, _, rank, _, _, _, skillLine = GetProfessionInfo(index)
            if name then
                local low = strlower(name)
                cache.names[low] = math.max(cache.names[low] or 0, rank or 0)
            end
            if skillLine then
                cache.lines[skillLine] = true
                cache.ranks[skillLine] = math.max(cache.ranks[skillLine] or 0, rank or 0)
            end
        end
    end

    if GetNumSkillLines and GetSkillLineInfo then
        for index = 1, GetNumSkillLines() do
            local name, isHeader, _, rank = GetSkillLineInfo(index)
            if name and not isHeader then
                local low = strlower(name)
                cache.names[low] = math.max(cache.names[low] or 0, rank or 0)
            end
        end
    end

    local seenList = {}
    local lineKeys = {}
    for subClassID, skillLine in pairs(AzerothCompendium.RecipeSkillLines) do
        local name = AzerothCompendium:GetRecipeSubClassName(subClassID)
        local low = name and strlower(name)
        if low and cache.names[low] ~= nil then
            cache.lines[skillLine] = true
            cache.ranks[skillLine] = math.max(cache.ranks[skillLine] or 0, cache.names[low] or 0)
        end
    end

    for skillLine in pairs(AzerothCompendium.ProfessionSpells) do
        local name = AzerothCompendium:GetProfessionName(skillLine)
        local low = name and strlower(name)
        if cache.lines[skillLine] or low and cache.names[low] ~= nil then
            cache.lines[skillLine] = true
            if low and cache.names[low] ~= nil then cache.ranks[skillLine] = math.max(cache.ranks[skillLine] or 0, cache.names[low] or 0) end
            tinsert(lineKeys, skillLine)
            if name and not seenList[name] then
                seenList[name] = true
                tinsert(cache.list, name)
            end
        end
    end

    table.sort(cache.list)
    table.sort(lineKeys)
    cache.key = table.concat(lineKeys, ",")
    AzerothCompendium.professionCache = cache
    return cache
end

function AzerothCompendium:IsRecipeForMyProfessions(subClassID)
    local skillLine = subClassID and AzerothCompendium.RecipeSkillLines[subClassID]
    if skillLine == nil then return true end
    return AzerothCompendium:GetPlayerProfessions().lines[skillLine] == true
end

function AzerothCompendium:OnJunkItemsResolved(callback)
    local listeners = AzerothCompendium.PerfCache.junkListeners
    if type(callback) == "function" then
        tinsert(listeners, callback)
        return
    end

    for _, listener in ipairs(listeners) do
        pcall(listener)
    end
end

function AzerothCompendium:ProbeJunkQuality(itemID)
    if C_Item and C_Item.GetItemQualityByID then return C_Item.GetItemQualityByID(itemID) end
    return select(3, AzerothCompendium:GetItemInfo(itemID))
end

function AzerothCompendium:DrainDeferredJunk()
    local c = AzerothCompendium.PerfCache
    c.junkDeferredPending = false
    local queue = c.junkDeferred
    local queuedSet = c.junkDeferredSet
    local junkCache = c.junk
    local pending = AzerothCompendium.ItemJunkPending
    local total = #queue
    if total == 0 then return end
    local now = GetTime and GetTime() or 0
    if now ~= c.junkProbeTime then
        c.junkProbeTime = now
        c.junkProbeCount = 0
    end
    local getMs = debugprofilestop
    local deadline = getMs and (getMs() + 6) or 0
    local foundJunk = false
    local probed = 0
    local startIdx = c.junkDeferredIndex or 1
    while startIdx <= total and c.junkProbeCount < 150 do
        local itemID = queue[startIdx]
        startIdx = startIdx + 1
        if itemID ~= nil then
            queuedSet[itemID] = nil
            if junkCache[itemID] == nil and not pending[itemID] then
                c.junkProbeCount = c.junkProbeCount + 1
                probed = probed + 1
                local quality = AzerothCompendium:ProbeJunkQuality(itemID)
                if quality == nil then
                    pending[itemID] = true
                else
                    local isJunk = quality == 0
                    junkCache[itemID] = isJunk
                    if isJunk then foundJunk = true end
                end
                if probed >= 1 and getMs ~= nil and getMs() >= deadline then break end
            end
        end
    end

    if startIdx > total then
        wipe(queue)
        c.junkDeferredIndex = 1
    else
        c.junkDeferredIndex = startIdx
        c.junkDeferredPending = true
        AzerothCompendium:After(0, function() AzerothCompendium:DrainDeferredJunk() end, "AzerothCompendium:JunkCheck")
    end

    if foundJunk then
        c.junkRevision = (c.junkRevision or 0) + 1
        AzerothCompendium:OnJunkItemsResolved()
    end
end

function AzerothCompendium:IsJunkItem(itemID)
    if itemID == nil then return false end
    local c = AzerothCompendium.PerfCache
    local junkCache = c.junk
    local cached = junkCache[itemID]
    if cached ~= nil then return cached end
    if AzerothCompendium.ItemJunkPending[itemID] then return false end
    local now = GetTime and GetTime() or 0
    if now ~= c.junkProbeTime then
        c.junkProbeTime = now
        c.junkProbeCount = 0
    end
    if c.junkProbeCount >= 150 then
        if not c.junkDeferredSet[itemID] then
            c.junkDeferredSet[itemID] = true
            c.junkDeferred[#c.junkDeferred + 1] = itemID
            if not c.junkDeferredPending then
                c.junkDeferredPending = true
                AzerothCompendium:After(0, function() AzerothCompendium:DrainDeferredJunk() end, "AzerothCompendium:JunkCheck")
            end
        end
        return false
    end

    c.junkProbeCount = c.junkProbeCount + 1
    local quality = AzerothCompendium:ProbeJunkQuality(itemID)
    if quality == nil then
        AzerothCompendium.ItemJunkPending[itemID] = true
        return false
    end

    local isJunk = quality == 0
    junkCache[itemID] = isJunk
    if isJunk then c.junkRevision = (c.junkRevision or 0) + 1 end
    return isJunk
end

local SET_TOKEN_META = {
    slots = {
        HEAD = {global = "INVTYPE_HEAD", inv = {INVTYPE_HEAD = true}},
        SHOULDER = {global = "INVTYPE_SHOULDER", inv = {INVTYPE_SHOULDER = true}},
        CHEST = {global = "INVTYPE_CHEST", inv = {INVTYPE_CHEST = true, INVTYPE_ROBE = true}},
        HAND = {global = "INVTYPE_HAND", inv = {INVTYPE_HAND = true}},
        LEGS = {global = "INVTYPE_LEGS", inv = {INVTYPE_LEGS = true}},
        FEET = {global = "INVTYPE_FEET", inv = {INVTYPE_FEET = true}},
        WRIST = {global = "INVTYPE_WRIST", inv = {INVTYPE_WRIST = true}},
        WAIST = {global = "INVTYPE_WAIST", inv = {INVTYPE_WAIST = true}},
    },
    classBit = {
        WARRIOR = 1,
        PALADIN = 2,
        HUNTER = 4,
        ROGUE = 8,
        PRIEST = 16,
        DEATHKNIGHT = 32,
        SHAMAN = 64,
        MAGE = 128,
        WARLOCK = 256,
        MONK = 512,
        DRUID = 1024,
        DEMONHUNTER = 2048,
        EVOKER = 4096,
    },
    classFile = {"WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "DEATHKNIGHT", "SHAMAN", "MAGE", "WARLOCK", "MONK", "DRUID", "DEMONHUNTER", "EVOKER"},
    groups = nil,
}

local function MasksOverlap(a, b)
    if type(a) ~= "number" or type(b) ~= "number" or a <= 0 or b <= 0 then return true end
    if bit and bit.band then return bit.band(a, b) ~= 0 end
    local x, y = a, b
    while x > 0 and y > 0 do
        if x % 2 == 1 and y % 2 == 1 then return true end
        x = math.floor(x / 2)
        y = math.floor(y / 2)
    end

    return false
end

function AzerothCompendium:GetSetTokenInfo(itemID)
    return itemID ~= nil and AzerothCompendium.SETTOKENS and AzerothCompendium.SETTOKENS[itemID] or nil
end

function AzerothCompendium:GetClassColorForMask(mask)
    if type(mask) ~= "number" or mask <= 0 then return nil end
    for classID = 1, #SET_TOKEN_META.classFile do
        if MasksOverlap(mask, 2 ^ (classID - 1)) then
            local file = GetClassInfo and select(2, GetClassInfo(classID)) or SET_TOKEN_META.classFile[classID]
            local color = file and RAID_CLASS_COLORS and RAID_CLASS_COLORS[file]
            if color then return color.r, color.g, color.b end
        end
    end

    return nil
end

function AzerothCompendium:GetSetTokenItems(tokenID, onlyClass, classFile)
    local info = AzerothCompendium:GetSetTokenInfo(tokenID)
    if info == nil then return nil end
    local setGroupID, slotKey, tokenClassMask = info[1], info[2], info[3]
    local slotDef = SET_TOKEN_META.slots[slotKey]
    if slotDef == nil then return {} end
    if SET_TOKEN_META.groups == nil then
        SET_TOKEN_META.groups = {}
        for _, inst in ipairs(AzerothCompendium.VENDORS or {}) do
            if inst.type == "sets" and inst.id then SET_TOKEN_META.groups[inst.id] = inst end
        end
    end

    local setInst = SET_TOKEN_META.groups[setGroupID]
    if setInst == nil then return {} end
    local playerBit = nil
    if onlyClass then
        local file = classFile or select(2, UnitClass("player"))
        playerBit = file and SET_TOKEN_META.classBit[file] or nil
        if playerBit == nil then
            local classID = select(3, UnitClass("player"))
            if type(classID) == "number" then playerBit = 2 ^ (classID - 1) end
        end
    end

    local result, seen = {}, {}
    for _, set in ipairs(setInst.bosses or {}) do
        local setMask = set.classMask
        local maskOK = setMask == nil or MasksOverlap(setMask, tokenClassMask)
        if maskOK and playerBit ~= nil and setMask ~= nil and not MasksOverlap(setMask, playerBit) then maskOK = false end
        if maskOK then
            for _, entry in ipairs(set.loot or {}) do
                local itemID = entry[1]
                if itemID and not seen[itemID] then
                    local _, _, _, invType = AzerothCompendium:GetItemInfoInstant(itemID)
                    if invType and slotDef.inv[invType] and (not onlyClass or AzerothCompendium:IsUsableByClass(itemID, classFile)) then
                        seen[itemID] = true
                        tinsert(result, {
                            itemID,
                            setName = set.name,
                            setID = set.setID,
                            classMask = setMask,
                            tokenID = tokenID,
                        })
                    end
                end
            end
        end
    end

    return result
end

function AzerothCompendium:GetItemSlotText(itemID)
    local token = AzerothCompendium:GetSetTokenInfo(itemID)
    if token then
        local slotDef = SET_TOKEN_META.slots[token[2]]
        local slot = slotDef and _G[slotDef.global]
        local label = AzerothCompendium:Trans("LID_SETTOKEN")
        if type(slot) == "string" and slot ~= "" then return label .. ", " .. slot end

        return label
    end

    local _, itemType, itemSubType, invType = AzerothCompendium:GetItemInfoInstant(itemID)
    local slot = nil
    if type(invType) == "string" and invType ~= "" then
        local global = _G[invType]
        if type(global) == "string" and global ~= "" then slot = global end
    end

    if slot and itemSubType and itemSubType ~= "" and itemSubType ~= slot then return slot .. ", " .. itemSubType end
    if slot then return slot end
    if itemSubType and itemSubType ~= "" then return itemSubType end

    return itemType or ""
end

AzerothCompendium.ItemClassRestrictions = {}
AzerothCompendium.ItemClassPending = {}
AzerothCompendium.ItemJunkPending = {}
function AzerothCompendium:ReadItemTooltipLines(itemID)
    local texts = {}
    if C_TooltipInfo and C_TooltipInfo.GetItemByID then
        local ok, data = pcall(C_TooltipInfo.GetItemByID, itemID)
        if ok and type(data) == "table" and type(data.lines) == "table" then
            for _, line in ipairs(data.lines) do
                if TooltipUtil and TooltipUtil.SurfaceArgs and line.leftText == nil then pcall(TooltipUtil.SurfaceArgs, line) end
                if type(line.leftText) == "string" and (type(issecretvalue) ~= "function" or not issecretvalue(line.leftText)) then tinsert(texts, line.leftText) end
            end
            if #texts > 0 then return texts end
        end
    end

    local tooltip = _G["AzerothCompendiumScanTooltip"] or CreateFrame("GameTooltip", "AzerothCompendiumScanTooltip", UIParent, "GameTooltipTemplate")
    tooltip:SetOwner(UIParent, "ANCHOR_NONE")
    tooltip:ClearLines()
    pcall(tooltip.SetHyperlink, tooltip, "item:" .. itemID)
    for index = 1, tooltip:NumLines() do
        local region = _G["AzerothCompendiumScanTooltipTextLeft" .. index]
        local text = region and region:GetText()
        if type(text) == "string" then tinsert(texts, text) end
    end
    tooltip:Hide()
    return texts
end

function AzerothCompendium:GetItemClassRestriction(itemID)
    local cached = AzerothCompendium.ItemClassRestrictions[itemID]
    if cached ~= nil then return cached end
    if type(ITEM_CLASSES_ALLOWED) ~= "string" then return false end
    local getInfo = C_Item and C_Item.GetItemInfo or GetItemInfo
    if getInfo == nil or getInfo(itemID) == nil or C_Item and C_Item.IsItemDataCachedByID and not C_Item.IsItemDataCachedByID(itemID) then
        AzerothCompendium.ItemClassPending[itemID] = true
        return nil
    end
    local prefix = ITEM_CLASSES_ALLOWED:match("^(.-)%%s")
    if prefix == nil or prefix == "" then return false end
    local texts = AzerothCompendium:ReadItemTooltipLines(itemID)
    if #texts < 2 or texts[1] == RETRIEVING_ITEM_INFO or texts[1] == RETRIEVING_DATA then return nil end
    local result = false
    for _, text in ipairs(texts) do
        if issecretvalue and issecretvalue(text) then return nil end
        if text:sub(1, #prefix) == prefix then
            result = text:sub(#prefix + 1)
            break
        end
    end

    AzerothCompendium.ItemClassRestrictions[itemID] = result
    return result
end

function AzerothCompendium:IsClassAllowedByRestriction(restriction, class)
    if type(restriction) ~= "string" then return true end
    for _, names in ipairs({LOCALIZED_CLASS_NAMES_MALE, LOCALIZED_CLASS_NAMES_FEMALE}) do
        local name = type(names) == "table" and names[class or ""]
        if type(name) == "string" and name ~= "" and restriction:find(name, 1, true) then return true end
    end
    return false
end

function AzerothCompendium:IsUsableByClass(itemID, class)
    if itemID == nil then return true end
    local token = AzerothCompendium:GetSetTokenInfo(itemID)
    if token and token[3] then
        local classBit = class and SET_TOKEN_META.classBit[class]
        if classBit then return MasksOverlap(token[3], classBit) end
    end

    if not AzerothCompendium:IsClassAllowedByRestriction(AzerothCompendium:GetItemClassRestriction(itemID), class) then return false end
    local _, _, _, invType, _, classID, subClassID = AzerothCompendium:GetItemInfoInstant(itemID)
    if classID == nil then return true end
    if ALWAYS_USABLE_SLOTS[invType or ""] then return true end
    local prof = PROFICIENCY[class or ""]
    if prof == nil then return true end
    if classID == 4 then
        if subClassID == ARMOR_MISC then return true end

        return prof.armor[subClassID] == true
    end

    if classID == 2 then
        if subClassID == 20 then return true end

        return prof.weapon[subClassID] == true
    end

    return true
end

function AzerothCompendium:HasWidgetSet(tooltip)
    if type(tooltip) ~= "table" then return false end
    local container = tooltip.widgetContainer
    if type(container) ~= "table" then return false end
    if type(container.IsRegisteredForWidgetSet) ~= "function" then return false end
    if not container:IsRegisteredForWidgetSet() then return false end
    local frames = container.widgetFrames
    if type(frames) ~= "table" then return false end
    for _ in pairs(frames) do
        return true
    end

    return false
end

function AzerothCompendium:HideGameTooltip()
    if type(GameTooltip) ~= "table" then return end
    if not GameTooltip:IsShown() then return end
    if AzerothCompendium:HasWidgetSet(GameTooltip) then return end
    GameTooltip:Hide()
end

function AzerothCompendium:PreloadItems()
    if preloaded then return end
    preloaded = true
    local request = C_Item and C_Item.RequestLoadItemDataByID
    if request == nil then return end
    local isCached = C_Item and C_Item.IsItemDataCachedByID
    local loadQuest = C_QuestLog and C_QuestLog.RequestLoadQuestByID
    local queue = {}
    local seen = {}
    local function Enqueue(id)
        if type(id) ~= "number" or seen[id] then return end
        seen[id] = true
        if isCached and isCached(id) then return end
        queue[#queue + 1] = id
    end

    local function ScanInstance(inst)
        for _, boss in ipairs(inst.bosses or {}) do
            for _, entry in ipairs(boss.loot or {}) do
                Enqueue(entry[1])
            end
        end
    end

    local function ScanRewards(rewards)
        for _, entry in ipairs(rewards.items or {}) do
            Enqueue(entry[1])
        end

        for _, entry in ipairs(rewards.choices or {}) do
            Enqueue(entry[1])
        end
    end

    local function ScanWorldQuest(entry)
        Enqueue(entry.itemID)
        if loadQuest then loadQuest(entry.questID) end
    end

    local function ScanAttunement(entry)
        Enqueue(entry.key)
        Enqueue(entry.repItem)
        for _, step in ipairs(entry.steps or {}) do
            Enqueue(step.item)
            Enqueue(step.provides)
            for _, shardID in ipairs(step.shards or {}) do
                Enqueue(shardID)
            end
        end
    end

    local function ScanSplitObjectives(entry)
        for _, list in ipairs({entry.outsideItems, entry.insideItems}) do
            for _, item in ipairs(list or {}) do
                Enqueue(item.id)
            end
        end

        for _, itemID in ipairs(entry.doneItems or {}) do
            Enqueue(itemID)
        end
    end

    local sources = {{AzerothCompendium.INSTANCES or {}, ScanInstance}, {AzerothCompendium.VENDORS or {}, ScanInstance}, {AzerothCompendium.QUESTSTARTITEMS or {}, function(entry) Enqueue(entry[1]) end, true}, {AzerothCompendium.QUESTREQUIREDITEMS or {}, function(entry) Enqueue(entry[1]) end, true}, {AzerothCompendium.QUESTSPLITOBJECTIVES or {}, ScanSplitObjectives, true}, {AzerothCompendium.ATTUNEMENTS or {}, ScanAttunement, true}, {AzerothCompendium.WORLDQUESTITEMS or {}, ScanWorldQuest}, {AzerothCompendium.QUESTREWARDS or {}, ScanRewards, true}}
    local sourceIndex, cursor, index = 1, nil, 1
    local function Scan(budget)
        local deadline = debugprofilestop() + budget
        while sourceIndex <= #sources do
            local source = sources[sourceIndex]
            local list, scan = source[1], source[2]
            local value = nil
            if source[3] then
                cursor, value = next(list, cursor)
            else
                cursor = (cursor or 0) + 1
                value = list[cursor]
            end

            if value == nil then
                sourceIndex, cursor = sourceIndex + 1, nil
            elseif type(value) == "table" then
                scan(value)
            end

            if debugprofilestop() >= deadline then return false end
        end
        return true
    end

    local priority, priorityIndex, running = {}, 1, true
    local function Step()
        local scanned = Scan(1)
        local budget = 20
        while budget > 0 and priorityIndex <= #priority do
            local id = priority[priorityIndex]
            priorityIndex = priorityIndex + 1
            if not isCached or not isCached(id) then
                request(id)
                budget = budget - 1
            end
        end

        if priorityIndex > #priority then
            wipe(priority)
            priorityIndex = 1
        end

        local last = math.min(index + budget - 1, #queue)
        for i = index, last do
            request(queue[i])
        end

        index = math.max(index, last + 1)
        running = not scanned or index <= #queue or priorityIndex <= #priority
        if running then AzerothCompendium:After(0.25, Step, "AzerothCompendium:PreloadItems") end
    end

    function AzerothCompendium:PreloadFirst(ids)
        for _, id in ipairs(ids) do
            priority[#priority + 1] = id
        end

        if running or #priority == 0 then return end
        running = true
        AzerothCompendium:After(0, Step, "AzerothCompendium:PreloadItems")
    end

    AzerothCompendium:After(0, Step, "AzerothCompendium:PreloadItems")
end

function AzerothCompendium:GetAddonName()
    return ADDON
end

function AzerothCompendium:GetIcon()
    return ICON
end

function AzerothCompendium:CreateInfoButton(parent, getTitle, getText)
    local button = CreateFrame("Button", nil, parent)
    button:SetSize(16, 16)
    button.icon = button:CreateTexture(nil, "ARTWORK")
    button.icon:SetTexture("Interface\\common\\help-i")
    button.icon:SetSize(20, 20)
    button.icon:SetPoint("CENTER", button, "CENTER", 0, 0)
    button:SetHighlightTexture("Interface\\common\\help-i", "ADD")
    local highlight = button:GetHighlightTexture()
    if highlight then
        highlight:ClearAllPoints()
        highlight:SetSize(20, 20)
        highlight:SetPoint("CENTER", button, "CENTER", 0, 0)
        highlight:SetAlpha(0.4)
    end

    button:SetScript("OnEnter", function(sel)
        GameTooltip:SetOwner(sel, "ANCHOR_RIGHT")
        GameTooltip:SetText(getTitle(sel) or "")
        GameTooltip:AddLine(getText(sel) or "", 1, 1, 1, true)
        GameTooltip:Show()
    end)

    button:SetScript("OnLeave", function(sel) if GameTooltip:IsOwned(sel) then GameTooltip:Hide() end end)

    return button
end

AzerothCompendium.DailyReals = {
    CURRENCY_ID = 3469,
    ITEM_ID = 226404,
    CAP = 165,
    ICON = "Interface\\Icons\\INV_Misc_Coin_16",
    CONFIG = {
        [109] = {
            skip = {
                [5712] = true,
                [5713] = true,
                [5714] = true,
                [5715] = true,
                [5716] = true,
                [5717] = true,
            },
            group = {
                [5711] = 5710,
            },
        },
        [230] = {
            skip = {
                [9025] = true,
                [9319] = true,
                [9018] = true,
                [9031] = true,
                [9024] = true,
                [9041] = true,
                [9543] = true,
                [9499] = true,
                [8929] = true,
            },
            worth = {
                [9019] = 2,
            },
        },
        [900004] = {},
        [229001] = {
            skip = {
                [9736] = true,
                [10220] = true,
                [16080] = true,
            },
            worth = {
                [9568] = 3,
            },
        },
        [229002] = {
            skip = {
                [10264] = true,
                [10899] = true,
                [10339] = true,
                [16042] = true,
            },
        },
        [429003] = {
            skip = {
                [16097] = true,
            },
        },
        [429002] = {
            skip = {
                [11467] = true,
                [14506] = true,
            },
        },
        [429001] = {
            skip = {
                [14321] = true,
                [14322] = true,
                [14323] = true,
                [14324] = true,
                [14325] = true,
                [14326] = true,
            },
        },
        [289] = {
            skip = {
                [14861] = true,
            },
        },
        [329001] = {
            skip = {
                [11120] = true,
                [11058] = true,
            },
        },
        [329002] = {
            skip = {
                [11121] = true,
            },
            worth = {
                [10440] = 2,
            },
        },
        [900005] = {
            skip = {
                [261974] = true,
                [262081] = true,
                [262297] = true,
                [272561] = true,
            },
        },
    },
    entriesCache = {},
    npcIndex = nil,
    candidate = nil,
    pendingLoot = nil,
    lastWallet = nil,
    listeners = {},
}

function AzerothCompendium:IsDailyRealsActive()
    return AzerothCompendium:GetFlavor() == FLAVOR_FOREVER
end

function AzerothCompendium:GetDailyRealWallet()
    local dr = AzerothCompendium.DailyReals
    if C_CurrencyInfo and C_CurrencyInfo.GetCurrencyInfo then
        local ok, info = pcall(C_CurrencyInfo.GetCurrencyInfo, dr.CURRENCY_ID)
        if ok and type(info) == "table" then
            local secret = type(issecretvalue) == "function"
            local qty = (not secret or not issecretvalue(info.quantity)) and tonumber(info.quantity) or 0
            local cap = (not secret or not issecretvalue(info.maxQuantity)) and tonumber(info.maxQuantity) or 0
            return qty, cap > 0 and cap or dr.CAP, info
        end
    end

    return 0, dr.CAP, nil
end

function AzerothCompendium:GetDailyRealName()
    local dr = AzerothCompendium.DailyReals
    local _, _, info = AzerothCompendium:GetDailyRealWallet()
    if info and type(info.name) == "string" and info.name ~= "" and (type(issecretvalue) ~= "function" or not issecretvalue(info.name)) then
        return info.name
    end

    local name = AzerothCompendium:GetItemDisplay(dr.ITEM_ID)
    if type(name) == "string" and name ~= "" then return name end

    return AzerothCompendium:Trans("LID_UNDERMINEREALS")
end

function AzerothCompendium:GetDailyRealIcon()
    local dr = AzerothCompendium.DailyReals
    local _, _, info = AzerothCompendium:GetDailyRealWallet()
    if info and info.iconFileID and (type(issecretvalue) ~= "function" or not issecretvalue(info.iconFileID)) then
        return info.iconFileID
    end

    return dr.ICON
end

function AzerothCompendium:GetDailyResetSeconds()
    local left = nil
    if C_DateAndTime and type(C_DateAndTime.GetSecondsUntilDailyReset) == "function" then
        local ok, value = pcall(C_DateAndTime.GetSecondsUntilDailyReset)
        if ok and (type(issecretvalue) ~= "function" or not issecretvalue(value)) then left = tonumber(value) end
    end

    if (left == nil or left <= 0 or left > 86400) and type(GetQuestResetTime) == "function" then
        local ok, value = pcall(GetQuestResetTime)
        if ok and (type(issecretvalue) ~= "function" or not issecretvalue(value)) then left = tonumber(value) end
    end

    if left ~= nil and left > 0 and left <= 86400 then return left end

    local now = (GetServerTime and GetServerTime()) or time()

    return 86400 - (now % 86400)
end

function AzerothCompendium:GetDailyResetStart()
    local now = (GetServerTime and GetServerTime()) or time()
    local left = AzerothCompendium:GetDailyResetSeconds()

    return now + left - 86400
end

function AzerothCompendium:FormatDailyResetRemaining()
    local left = AzerothCompendium:GetDailyResetSeconds()
    local hours = floor(left / 3600)
    local minutes = floor((left % 3600) / 60)

    return format("%dh %02dm", hours, minutes)
end

function AzerothCompendium:GetInstanceDailyRealBosses(inst)
    if inst == nil or inst.id == nil or inst.type ~= "dungeon" then return nil end
    local dr = AzerothCompendium.DailyReals
    local cfg = dr.CONFIG[inst.id]
    if cfg == nil then return nil end
    local side = UnitFactionGroup and UnitFactionGroup("player") or ""
    local cacheKey = tostring(inst.id) .. ":" .. tostring(side)
    if dr.entriesCache[cacheKey] ~= nil then return dr.entriesCache[cacheKey] end
    local list, groups = {}, {}
    local skip = cfg.skip or {}
    local worthMap = cfg.worth or {}
    local groupMap = cfg.group or {}
    local ranks = AzerothCompendium.BOSSRANKS or {}
    for _, boss in ipairs(inst.bosses or {}) do
        local npcID = boss.npcs and boss.npcs[1] or nil
        if npcID and not boss.trash and not boss.all and not boss.recipes and AzerothCompendium:IsBossForPlayer(boss) then
            local rank = boss.classification or ranks[npcID] or 1
            if rank ~= 2 and not skip[npcID] then
                local canonical = groupMap[npcID] or npcID
                local worth = worthMap[npcID] or worthMap[canonical] or 1
                local entry = groups[canonical]
                if entry == nil then
                    entry = {
                        key = canonical,
                        boss = boss,
                        bosses = {boss},
                        npcs = {},
                        worth = worth,
                    }
                    groups[canonical] = entry
                    tinsert(list, entry)
                else
                    tinsert(entry.bosses, boss)
                    if worth > entry.worth then entry.worth = worth end
                end

                for _, id in ipairs(boss.npcs or {}) do
                    entry.npcs[id] = true
                end
            end
        end
    end

    dr.entriesCache[cacheKey] = list

    return list
end

function AzerothCompendium:GetBossDailyRealEntry(inst, boss)
    if inst == nil or boss == nil or boss.all or boss.trash or boss.recipes then return nil end
    local entries = AzerothCompendium:GetInstanceDailyRealBosses(inst)
    if entries == nil then return nil end
    for _, entry in ipairs(entries) do
        for _, b in ipairs(entry.bosses) do
            if b == boss then return entry end
        end

        for _, npcID in ipairs(boss.npcs or {}) do
            if entry.npcs[npcID] then return entry end
        end
    end

    return nil
end

function AzerothCompendium:IsDailyRealCollected(instID, bossKey)
    if instID == nil or bossKey == nil or type(ACOTABPC) ~= "table" or type(ACOTABPC.DAILYREALS) ~= "table" then return false end
    local instStore = ACOTABPC.DAILYREALS[instID]
    if type(instStore) ~= "table" then return false end
    local ts = tonumber(instStore[bossKey])
    if ts == nil then return false end

    return ts >= AzerothCompendium:GetDailyResetStart()
end

function AzerothCompendium:OnDailyRealsChanged(callback)
    if type(callback) == "function" then
        tinsert(AzerothCompendium.DailyReals.listeners, callback)
        return
    end

    for _, listener in ipairs(AzerothCompendium.DailyReals.listeners) do
        pcall(listener)
    end
end

function AzerothCompendium:SetDailyRealCollected(instID, bossKey, collected)
    if instID == nil or bossKey == nil then return false end
    ACOTABPC = ACOTABPC or {}
    ACOTABPC.DAILYREALS = ACOTABPC.DAILYREALS or {}
    local since = AzerothCompendium:GetDailyResetStart()
    for id, bucket in pairs(ACOTABPC.DAILYREALS) do
        if type(bucket) == "table" then
            local empty = true
            for k, ts in pairs(bucket) do
                if (tonumber(ts) or 0) < since then
                    bucket[k] = nil
                else
                    empty = false
                end
            end

            if empty then ACOTABPC.DAILYREALS[id] = nil end
        end
    end

    if collected then
        ACOTABPC.DAILYREALS[instID] = ACOTABPC.DAILYREALS[instID] or {}
        ACOTABPC.DAILYREALS[instID][bossKey] = (GetServerTime and GetServerTime()) or time()
    elseif type(ACOTABPC.DAILYREALS[instID]) == "table" then
        ACOTABPC.DAILYREALS[instID][bossKey] = nil
    end

    AzerothCompendium:OnDailyRealsChanged()

    return true
end

function AzerothCompendium:ResolveDailyRealNpc(npcID, preferredInstID)
    if npcID == nil then return nil, nil end
    local dr = AzerothCompendium.DailyReals
    if preferredInstID ~= nil and dr.CONFIG[preferredInstID] ~= nil then
        local inst = AzerothCompendium:GetInstanceByID(preferredInstID)
        for _, entry in ipairs(inst and AzerothCompendium:GetInstanceDailyRealBosses(inst) or {}) do
            if entry.npcs[npcID] then return preferredInstID, entry.key end
        end
    end

    if dr.npcIndex == nil then
        local idx = {}
        for instID in pairs(dr.CONFIG) do
            local inst = AzerothCompendium:GetInstanceByID(instID)
            for _, entry in ipairs(inst and AzerothCompendium:GetInstanceDailyRealBosses(inst) or {}) do
                for id in pairs(entry.npcs) do
                    idx[id] = {instID, entry.key}
                end
            end
        end

        dr.npcIndex = idx
    end

    local hit = dr.npcIndex[npcID]
    if hit then return hit[1], hit[2] end

    return nil, nil
end

function AzerothCompendium:GetBossDailyRealStatus(npcOrBoss, inst)
    if not AzerothCompendium:IsDailyRealsActive() or npcOrBoss == nil then return nil end
    local instID, bossKey, worth
    if type(inst) == "table" and type(npcOrBoss) == "table" then
        local entry = AzerothCompendium:GetBossDailyRealEntry(inst, npcOrBoss)
        if entry == nil then return nil end
        instID, bossKey, worth = inst.id, entry.key, entry.worth or 1
    else
        local npcID = type(npcOrBoss) == "table" and (npcOrBoss.npcs and npcOrBoss.npcs[1]) or tonumber(npcOrBoss)
        if npcID == nil then return nil end
        local prefInstID = type(inst) == "table" and inst.id or (type(inst) == "number" and inst or nil)
        instID, bossKey = AzerothCompendium:ResolveDailyRealNpc(npcID, prefInstID)
        if instID == nil or bossKey == nil then return nil end
        local resolvedInst = AzerothCompendium:GetInstanceByID(instID)
        for _, entry in ipairs(resolvedInst and AzerothCompendium:GetInstanceDailyRealBosses(resolvedInst) or {}) do
            if entry.key == bossKey then
                worth = entry.worth or 1
                break
            end
        end
    end

    return {
        instID = instID,
        key = bossKey,
        worth = worth or 1,
        collected = AzerothCompendium:IsDailyRealCollected(instID, bossKey),
        icon = AzerothCompendium:GetDailyRealIcon(),
    }
end

function AzerothCompendium:AddBossDailyRealTooltipLine(tooltip, realInfo)
    if tooltip == nil or realInfo == nil then return end
    local realName = AzerothCompendium:GetDailyRealName()
    if (realInfo.worth or 1) > 1 then realName = format("%s (%dx)", realName, realInfo.worth) end
    local collected = realInfo.collected == true
    local iconStr = collected and "|TInterface\\RaidFrame\\ReadyCheck-Ready:14:14|t " or format("|T%s:14:14:0:0:64:64:5:59:5:59|t ", tostring(realInfo.icon or AzerothCompendium:GetDailyRealIcon()))
    local status = AzerothCompendium:Trans(collected and "LID_DAILYREALSCOLLECTED" or "LID_DAILYREALSAVAILABLE")
    tooltip:AddLine(iconStr .. realName .. " - " .. status, collected and 0.25 or 1, collected and 1 or 0.82, collected and 0.25 or 0)
end

function AzerothCompendium:InvalidateQuestNpcIndex()
    AzerothCompendium.questNpcIndex = nil
end

function AzerothCompendium:GetQuestNpcIndex()
    local flavor = AzerothCompendium:GetFlavor()
    local cache = AzerothCompendium.questNpcIndex
    if cache ~= nil and cache.flavor == flavor then return cache.npcs end
    local npcs = {}
    local function EnsureNpc(npcID, name, instID)
        if type(npcID) ~= "number" or npcID <= 0 then return nil end
        local rec = npcs[npcID]
        if rec == nil then
            rec = {
                id = npcID,
                name = name ~= nil and name ~= "" and tostring(name) or tostring(npcID),
                starts = {},
                ends = {},
                objectives = {},
                startSet = {},
                endSet = {},
                objectiveSet = {},
                instances = {},
            }
            npcs[npcID] = rec
        elseif (rec.name == tostring(npcID) or rec.name == "") and name ~= nil and name ~= "" then
            rec.name = tostring(name)
        end
        if type(instID) == "number" and instID > 0 then rec.instances[instID] = true end
        return rec
    end

    local function AddQuestToNpc(rec, qid, mode)
        if rec == nil or type(qid) ~= "number" or qid <= 0 then return end
        if not AzerothCompendium:IsQuestForFlavor(qid) or AzerothCompendium:IsQuestUnavailable(qid) then return end
        if mode == "objective" then
            if not rec.objectiveSet[qid] then
                rec.objectiveSet[qid] = true
                tinsert(rec.objectives, qid)
            end
        elseif mode then
            if not rec.endSet[qid] then
                rec.endSet[qid] = true
                tinsert(rec.ends, qid)
            end
        else
            if not rec.startSet[qid] then
                rec.startSet[qid] = true
                tinsert(rec.starts, qid)
            end
        end
    end

    for qid, info in pairs(AzerothCompendium.QUESTGIVERS or {}) do
        if type(info) == "table" and type(info[4]) == "number" and info[4] > 0 then
            local rec = EnsureNpc(info[4], info[5], info[7])
            AddQuestToNpc(rec, qid, false)
        end
    end

    for qid, info in pairs(AzerothCompendium.QUESTENDERS or {}) do
        if type(info) == "table" and type(info[4]) == "number" and info[4] > 0 then
            local rec = EnsureNpc(info[4], info[5], info[7])
            AddQuestToNpc(rec, qid, true)
        end
    end

    local pinNpcs = AzerothCompendium.INSTANCEPININFO and AzerothCompendium.INSTANCEPININFO.npcs
    for npcID, info in pairs(pinNpcs or {}) do
        if type(npcID) == "number" and type(info) == "table" then
            local rec = EnsureNpc(npcID, info[1], nil)
            for _, qid in ipairs(type(info[2]) == "table" and info[2] or {}) do
                AddQuestToNpc(rec, qid, false)
            end
            for _, qid in ipairs(type(info[3]) == "table" and info[3] or {}) do
                AddQuestToNpc(rec, qid, true)
            end
        end
    end

    for npcID, questList in pairs(AzerothCompendium.NPC_OBJECTIVE_QUESTS or {}) do
        if type(npcID) == "number" and type(questList) == "table" then
            local rec = EnsureNpc(npcID, nil, nil)
            for _, qid in ipairs(questList) do
                AddQuestToNpc(rec, qid, "objective")
            end
        end
    end

    for _, rec in pairs(npcs) do
        table.sort(rec.starts)
        table.sort(rec.ends)
        table.sort(rec.objectives)
    end

    AzerothCompendium.questNpcIndex = {
        flavor = flavor,
        npcs = npcs,
    }
    return npcs
end

function AzerothCompendium:GetQuestNpcInfo(npcID)
    if type(npcID) ~= "number" or npcID <= 0 then return nil end
    return AzerothCompendium:GetQuestNpcIndex()[npcID]
end

local function ResolveQuestSide(qid)
    if type(qid) ~= "number" or qid <= 0 then return nil end
    local data = AzerothCompendium:GetQuestDataByID(qid)
    local side = data ~= nil and data[3] or (AzerothCompendium.QUESTSIDES and AzerothCompendium.QUESTSIDES[qid])
    if side == 1 or side == 2 then return side end
    return nil
end

local function CombineQuestSides(questIDs)
    local result = nil
    for _, qid in ipairs(questIDs or {}) do
        if type(qid) == "number" and qid > 0 and AzerothCompendium:IsQuestForFlavor(qid) and not AzerothCompendium:IsQuestUnavailable(qid) then
            local s = ResolveQuestSide(qid)
            if s == nil then return nil end
            if result == nil then
                result = s
            elseif result ~= s then
                return nil
            end
        end
    end
    return result
end

local function ResolveBossSide(npcID)
    local bossSides = AzerothCompendium.INSTANCEPININFO and AzerothCompendium.INSTANCEPININFO.bossSides
    if bossSides ~= nil and (bossSides[npcID] == 1 or bossSides[npcID] == 2) then return bossSides[npcID] end
    for _, inst in ipairs(AzerothCompendium.INSTANCES or {}) do
        for _, boss in ipairs(inst.bosses or {}) do
            if (boss.side == 1 or boss.side == 2) and type(boss.npcs) == "table" then
                for _, id in ipairs(boss.npcs) do
                    if id == npcID then return boss.side end
                end
            end
        end
    end
    return nil
end

function AzerothCompendium:GetMapPinFactionSide(kind, arg, questArg)
    if kind == "boss" and type(arg) == "number" then return ResolveBossSide(arg) end
    if (kind == "queststart" or kind == "questend") and type(arg) == "number" then
        return ResolveQuestSide(arg)
    end
    if kind == "npc" and type(arg) == "number" then
        local info = AzerothCompendium:GetQuestNpcInfo(arg)
        if info == nil then return nil end
        local all = {}
        for _, qid in ipairs(info.starts or {}) do tinsert(all, qid) end
        for _, qid in ipairs(info.ends or {}) do tinsert(all, qid) end
        for _, qid in ipairs(info.objectives or {}) do tinsert(all, qid) end
        return CombineQuestSides(all)
    end
    if kind == "item" and type(arg) == "number" then
        local qids = {}
        for qid, req in pairs(AzerothCompendium.QUESTREQUIREDITEMS or {}) do
            local id = type(req) == "table" and req[1] or req
            if id == arg then tinsert(qids, qid) end
        end
        for qid, startItem in pairs(AzerothCompendium.QUESTSTARTITEMS or {}) do
            local id = type(startItem) == "table" and startItem[1] or startItem
            if id == arg then tinsert(qids, qid) end
        end
        if #qids > 0 then return CombineQuestSides(qids) end
        return nil
    end
    if (kind == "objective" or kind == "marker") and questArg ~= nil then
        if type(questArg) == "number" then return ResolveQuestSide(questArg) end
        if type(questArg) == "table" then return CombineQuestSides(questArg) end
    end
    return nil
end

function AzerothCompendium:IsQuestStartAcceptable(qid)
    if type(qid) ~= "number" or qid <= 0 then return false end
    if not AzerothCompendium:IsQuestForFlavor(qid) or AzerothCompendium:IsQuestUnavailable(qid) then return false end
    if AzerothCompendium.IsQuestEventActive ~= nil and not AzerothCompendium:IsQuestEventActive(qid) then return false end
    local data = AzerothCompendium:GetQuestDataByID(qid)
    local side = data ~= nil and data[3] or (AzerothCompendium.QUESTSIDES and AzerothCompendium.QUESTSIDES[qid])
    if side ~= nil and not AzerothCompendium:IsQuestSideVisible(side) then return false end
    if AzerothCompendium:IsQuestCompleted(qid) or AzerothCompendium:IsQuestActive(qid) or AzerothCompendium:IsQuestBreadcrumbSkipped(qid) then return false end
    if not AzerothCompendium:IsQuestForPlayerClass(qid) then return false end
    if not AzerothCompendium:IsQuestForPlayerProfession(qid) then return false end
    local reqLevel = AzerothCompendium:GetQuestRequiredLevel(qid)
    local playerLevel = UnitLevel and UnitLevel("player") or 0
    if type(reqLevel) == "number" and reqLevel > 0 and type(playerLevel) == "number" and playerLevel > 0 and playerLevel < reqLevel then return false end
    for _, otherID in ipairs(AzerothCompendium.QUESTEXCLUSIVE and AzerothCompendium.QUESTEXCLUSIVE[qid] or {}) do
        if otherID ~= qid and (AzerothCompendium:IsQuestCompleted(otherID) or AzerothCompendium:IsQuestActive(otherID)) then return false end
    end
    local anySet = nil
    local hasAny = false
    for _, variantID in ipairs(AzerothCompendium:GetQuestVariants(qid)) do
        local anyList = AzerothCompendium.QUESTPREANY and AzerothCompendium.QUESTPREANY[variantID]
        if type(anyList) == "table" and #anyList > 0 then
            anySet = anySet or {}
            hasAny = true
            for _, anyID in ipairs(anyList) do
                anySet[anyID] = true
            end
        end
    end
    for _, prereqID in ipairs(AzerothCompendium.QUESTPREREQUISITES and AzerothCompendium.QUESTPREREQUISITES[qid] or {}) do
        if (anySet == nil or not anySet[prereqID]) and not AzerothCompendium:IsQuestOptional(prereqID) and not AzerothCompendium:IsQuestCompleted(prereqID) then return false end
    end
    if hasAny then
        local anyDone = false
        for anyID in pairs(anySet) do
            if AzerothCompendium:IsQuestCompleted(anyID) then
                anyDone = true
                break
            end
        end
        if not anyDone then return false end
    end
    return true
end

function AzerothCompendium:IsQuestEndReady(qid)
    if type(qid) ~= "number" or qid <= 0 then return false end
    if not AzerothCompendium:IsQuestForFlavor(qid) or AzerothCompendium:IsQuestUnavailable(qid) then return false end
    local data = AzerothCompendium:GetQuestDataByID(qid)
    local side = data ~= nil and data[3] or (AzerothCompendium.QUESTSIDES and AzerothCompendium.QUESTSIDES[qid])
    if side ~= nil and not AzerothCompendium:IsQuestSideVisible(side) then return false end
    if AzerothCompendium:IsQuestCompleted(qid) then return false end
    return AzerothCompendium:IsQuestActive(qid) and AzerothCompendium:IsQuestReadyForTurnIn(qid)
end

function AzerothCompendium:IsQuestObjectiveActive(qid)
    if type(qid) ~= "number" or qid <= 0 then return false end
    if not AzerothCompendium:IsQuestForFlavor(qid) or AzerothCompendium:IsQuestUnavailable(qid) then return false end
    local data = AzerothCompendium:GetQuestDataByID(qid)
    local side = data ~= nil and data[3] or (AzerothCompendium.QUESTSIDES and AzerothCompendium.QUESTSIDES[qid])
    if side ~= nil and not AzerothCompendium:IsQuestSideVisible(side) then return false end
    if AzerothCompendium:IsQuestCompleted(qid) then return false end
    return AzerothCompendium:IsQuestActive(qid) and not AzerothCompendium:IsQuestReadyForTurnIn(qid)
end

function AzerothCompendium:EvaluateQuestNpcPin(npcID, debugMode, manualStarts, manualEnds, showAll)
    local info = AzerothCompendium:GetQuestNpcInfo(npcID)
    local starts = type(manualStarts) == "table" and manualStarts or (info and info.starts) or {}
    local ends = type(manualEnds) == "table" and manualEnds or (info and info.ends) or {}
    local objectives = info and info.objectives or {}
    local byQuest = {}
    local order = {}
    local seenStartCanon = {}
    local function GetLevel(qid)
        local level = AzerothCompendium:GetQuestRecommendedLevel(qid)
        if type(level) == "number" and level > 0 then return level end
        level = AzerothCompendium:GetQuestRequiredLevel(qid)
        return type(level) == "number" and level > 0 and level or 0
    end

    local function EnsureEntry(qid)
        local item = byQuest[qid]
        if item == nil then
            item = {
                id = qid,
                name = AzerothCompendium:GetQuestNameByID(qid),
                level = GetLevel(qid),
                hasStart = false,
                hasEnd = false,
                hasObjective = false,
                ready = false,
                priority = 9,
            }
            byQuest[qid] = item
            tinsert(order, item)
        end
        return item
    end

    local hasReadyEnd = false
    local hasAvailableStart = false
    local hasActiveObjective = false

    for _, qid in ipairs(ends) do
        if showAll then
            if type(qid) == "number" and qid > 0 then
                local item = EnsureEntry(qid)
                item.hasEnd = true
                if item.priority > 1 then item.priority = 1 end
            end
        elseif AzerothCompendium:IsQuestEndReady(qid) then
            local item = EnsureEntry(qid)
            item.hasEnd = true
            item.ready = true
            hasReadyEnd = true
            item.priority = 1
        end
    end

    for _, qid in ipairs(starts) do
        if showAll then
            if type(qid) == "number" and qid > 0 then
                local item = EnsureEntry(qid)
                item.hasStart = true
                if item.priority > 2 then item.priority = 2 end
            end
        elseif AzerothCompendium:IsQuestStartAcceptable(qid) then
            local canonID = AzerothCompendium:GetQuestCanonicalID(qid, true)
            if not seenStartCanon[canonID] then
                seenStartCanon[canonID] = true
                hasAvailableStart = true
                local item = EnsureEntry(qid)
                item.hasStart = true
                if item.priority > 2 then item.priority = 2 end
            end
        end
    end

    for _, qid in ipairs(objectives) do
        if showAll then
            if type(qid) == "number" and qid > 0 then
                local item = EnsureEntry(qid)
                item.hasObjective = true
                if item.priority > 3 then item.priority = 3 end
            end
        elseif AzerothCompendium:IsQuestObjectiveActive(qid) then
            local item = EnsureEntry(qid)
            item.hasObjective = true
            hasActiveObjective = true
            if item.priority > 3 then item.priority = 3 end
        end
    end

    table.sort(order, function(a, b)
        if a.priority ~= b.priority then return a.priority < b.priority end
        if a.level ~= b.level then return a.level < b.level end
        return a.id < b.id
    end)

    if showAll then
        local iconKind = (#starts > 0 and #ends == 0) and "queststart" or (#ends > 0 and "questend") or (#objectives > 0 and "questobjective") or "questend"
        return true, iconKind, false, order
    end

    if hasReadyEnd then return true, "questend", false, order end
    if hasAvailableStart then return true, "queststart", false, order end
    if hasActiveObjective then return true, "questobjective", false, order end
    if debugMode then
        local iconKind = (#starts > 0 and #ends == 0) and "queststart" or (#ends > 0 and "questend") or (#objectives > 0 and "questobjective") or "questend"
        return true, iconKind, true, order
    end
    return false, "queststart", false, order
end

function AzerothCompendium:AddQuestNpcTooltip(tooltip, npcID, nameOverride, debugMode, hint, manualStarts, manualEnds, showAll)
    if tooltip == nil then return end
    local info = AzerothCompendium:GetQuestNpcInfo(npcID)
    local npcName = nameOverride ~= nil and nameOverride ~= "" and nameOverride or (info and info.name) or format("NPC %s", tostring(npcID or "?"))
    tooltip:SetText(npcName, 1, 0.82, 0)
    local showDetails = debugMode == true or showAll == true
    local _, _, _, entries = AzerothCompendium:EvaluateQuestNpcPin(npcID, debugMode, manualStarts, manualEnds, showDetails)
    local turnInLabel = AzerothCompendium:Trans("LID_QUESTENDER")
    local objectiveLabel = AzerothCompendium:Trans("LID_QUESTOBJECTIVE")
    local isGerman = GetLocale ~= nil and GetLocale() == "deDE"
    local function FormatDebugTags(qid)
        if not showDetails then return "" end
        local tags = {}
        local side = AzerothCompendium.QUESTSIDES and AzerothCompendium.QUESTSIDES[qid]
        if side == 1 then
            tinsert(tags, "|cff4da6ff" .. (FACTION_ALLIANCE or "Alliance") .. "|r")
        elseif side == 2 then
            tinsert(tags, "|cffff4d4d" .. (FACTION_HORDE or "Horde") .. "|r")
        end
        local classText = AzerothCompendium:GetQuestClassText(qid)
        if classText ~= nil and classText ~= "" then tinsert(tags, classText) end
        local profText = AzerothCompendium:GetQuestProfessionText(qid)
        if profText ~= nil and profText ~= "" then tinsert(tags, profText) end
        local holidayKey = AzerothCompendium.EVENTQUESTS and AzerothCompendium.EVENTQUESTS[qid]
        local holiday = holidayKey and AzerothCompendium.HOLIDAYS and AzerothCompendium.HOLIDAYS[holidayKey]
        if holiday and holiday.titles then
            local hName = isGerman and holiday.titles[2] or holiday.titles[1]
            if hName ~= nil and hName ~= "" then tinsert(tags, "|cffffcc00" .. hName .. "|r") end
        end
        tinsert(tags, "#" .. tostring(qid))
        return " |cffaaaaaa(" .. table.concat(tags, ", ") .. ")|r"
    end
    local shown = 0
    for _, item in ipairs(entries or {}) do
        local name = item.name or tostring(item.id)
        local level = type(item.level) == "number" and item.level or 0
        local titleText = (level > 0 and format("[%d] %s", level, name) or name) .. FormatDebugTags(item.id)
        if item.hasEnd then
            if shown > 0 then tooltip:AddLine(" ") end
            tooltip:AddLine(format("  %s: %s", turnInLabel, titleText), 0.25, 1, 0.25, true)
            shown = shown + 1
        end
        if item.hasStart then
            if shown > 0 then tooltip:AddLine(" ") end
            local r, g, b = 1, 0.82, 0
            if level > 0 and GetQuestDifficultyColor then
                local color = GetQuestDifficultyColor(level)
                if color then r, g, b = color.r, color.g, color.b end
            end
            tooltip:AddLine("  " .. titleText, r, g, b, true)
            shown = shown + 1
        end
        if item.hasObjective then
            if shown > 0 then tooltip:AddLine(" ") end
            tooltip:AddLine(format("  %s: %s", objectiveLabel, titleText), 0.6, 0.9, 1, true)
            shown = shown + 1
        end
        if C_QuestLog and C_QuestLog.RequestLoadQuestByID then pcall(C_QuestLog.RequestLoadQuestByID, item.id) end
    end
    if hint ~= nil and hint ~= "" then
        if shown > 0 then tooltip:AddLine(" ") end
        tooltip:AddLine(hint, 0.6, 0.9, 1, true)
    end
end

function AzerothCompendium:NotifyDailyRealCandidate(npcID, instID)
    if not AzerothCompendium:IsDailyRealsActive() or npcID == nil then return end
    local resolvedInst, bossKey = AzerothCompendium:ResolveDailyRealNpc(npcID, instID)
    if resolvedInst == nil or bossKey == nil then return end
    AzerothCompendium.DailyReals.candidate = {
        instID = resolvedInst,
        bossKey = bossKey,
        time = GetTime and GetTime() or 0,
    }
end

function AzerothCompendium:RecordDailyRealPending()
    local dr = AzerothCompendium.DailyReals
    local now = GetTime and GetTime() or 0
    local pick = nil
    if dr.pendingLoot and now - dr.pendingLoot.time <= 15 then
        pick = dr.pendingLoot
        dr.pendingLoot = nil
    elseif dr.candidate and now - dr.candidate.time <= 120 then
        pick = dr.candidate
    end

    if pick ~= nil then
        AzerothCompendium:SetDailyRealCollected(pick.instID, pick.bossKey, true)
    end
end

function AzerothCompendium:GetInstanceDailyRealProgress(inst)
    local entries = AzerothCompendium:GetInstanceDailyRealBosses(inst)
    if entries == nil or #entries == 0 then return 0, 0, nil end
    local done, total = 0, 0
    for _, entry in ipairs(entries) do
        total = total + entry.worth
        if AzerothCompendium:IsDailyRealCollected(inst.id, entry.key) then done = done + entry.worth end
    end

    return done, total, entries
end

function AzerothCompendium:IsInstanceDailyRealsDone(inst)
    local done, total = AzerothCompendium:GetInstanceDailyRealProgress(inst)

    return total > 0 and done >= total
end

do
    local dr = AzerothCompendium.DailyReals
    local frame = CreateFrame("Frame")
    dr.frame = frame
    for _, event in ipairs({"PLAYER_ENTERING_WORLD", "CURRENCY_DISPLAY_UPDATE", "LOOT_OPENED", "CHAT_MSG_CURRENCY"}) do
        pcall(frame.RegisterEvent, frame, event)
    end

    local function ExtractNpcFromGUID(guid)
        if type(guid) ~= "string" or (type(issecretvalue) == "function" and issecretvalue(guid)) then return nil end
        local unitType, _, _, _, _, npcID = strsplit("-", guid)
        if unitType ~= "Creature" and unitType ~= "Vehicle" then return nil end

        return tonumber(npcID)
    end

    local function FindLootSourceNpc(slot)
        if GetLootSourceInfo == nil then return nil end
        local sources = {pcall(GetLootSourceInfo, slot)}
        if not sources[1] then return nil end
        for index = 2, #sources, 2 do
            local npcID = ExtractNpcFromGUID(sources[index])
            if npcID then return npcID end
        end

        return nil
    end

    frame:SetScript("OnEvent", function(_, event, arg1, arg2, arg3)
        if not AzerothCompendium:IsDailyRealsActive() then return end
        if event == "PLAYER_ENTERING_WORLD" then
            local qty = AzerothCompendium:GetDailyRealWallet()
            dr.lastWallet = qty
            return
        end

        if event == "LOOT_OPENED" then
            if GetNumLootItems == nil then return end
            local hasReal = false
            local foundNpc = nil
            local secret = type(issecretvalue) == "function"
            for slot = 1, GetNumLootItems() do
                local link = GetLootSlotLink and GetLootSlotLink(slot)
                local validLink = type(link) == "string" and (not secret or not issecretvalue(link))
                if validLink and (tonumber(strmatch(link, "currency:(%d+)")) == dr.CURRENCY_ID or tonumber(strmatch(link, "item:(%d+)")) == dr.ITEM_ID) then
                    hasReal = true
                    foundNpc = foundNpc or FindLootSourceNpc(slot)
                end
            end

            if hasReal then
                if foundNpc == nil and UnitExists and UnitExists("target") and UnitIsDead and UnitIsDead("target") then
                    foundNpc = ExtractNpcFromGUID(UnitGUID and UnitGUID("target"))
                end

                local instID, bossKey
                if foundNpc then instID, bossKey = AzerothCompendium:ResolveDailyRealNpc(foundNpc) end
                if instID ~= nil and bossKey ~= nil then
                    dr.pendingLoot = {
                        instID = instID,
                        bossKey = bossKey,
                        time = GetTime and GetTime() or 0,
                    }
                elseif dr.candidate ~= nil then
                    dr.pendingLoot = {
                        instID = dr.candidate.instID,
                        bossKey = dr.candidate.bossKey,
                        time = GetTime and GetTime() or 0,
                    }
                end
            end

            return
        end

        if event == "CURRENCY_DISPLAY_UPDATE" then
            local secret = type(issecretvalue) == "function"
            local curID = (not secret or not issecretvalue(arg1)) and tonumber(arg1) or nil
            local delta = (not secret or not issecretvalue(arg3)) and tonumber(arg3) or nil
            local qty = AzerothCompendium:GetDailyRealWallet()
            local gained = false
            if curID == dr.CURRENCY_ID and delta ~= nil and delta > 0 then
                gained = true
            elseif dr.lastWallet ~= nil and qty > dr.lastWallet then
                gained = true
            end

            dr.lastWallet = qty
            if gained then AzerothCompendium:RecordDailyRealPending() end
            return
        end

        if event == "CHAT_MSG_CURRENCY" then
            if type(arg1) ~= "string" or (type(issecretvalue) == "function" and issecretvalue(arg1)) then return end
            local gained = tonumber(strmatch(arg1, "currency:(%d+)")) == dr.CURRENCY_ID or tonumber(strmatch(arg1, "item:(%d+)")) == dr.ITEM_ID
            if gained then AzerothCompendium:RecordDailyRealPending() end
        end
    end)
end
