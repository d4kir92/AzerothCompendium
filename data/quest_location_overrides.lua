local _, AzerothCompendium = ...
local OVERRIDES = {
	inside = {2418, 7028, 7067, 92456, 92457, 92458, 92489, 96984, 96986, 96987, 96988},
	outside = {93604},
	startInside = {96987, 94973, 94980},
	endInside = {
		[92459] = 16544,
	},
	sides = {
		[79358] = 1,
	},
	removeFromInstance = {
		[129] = {93604},
	},
}

AzerothCompendium.QUESTSIDES = AzerothCompendium.QUESTSIDES or {}
for questID, side in pairs(OVERRIDES.sides) do
	AzerothCompendium.QUESTSIDES[questID] = side
end

if AzerothCompendium.QUESTS then
	for instanceID, questIDs in pairs(OVERRIDES.removeFromInstance) do
		local list = AzerothCompendium.QUESTS[instanceID]
		if list then
			local drop = {}
			for _, questID in ipairs(questIDs) do
				drop[questID] = true
			end

			for index = #list, 1, -1 do
				if list[index] and drop[list[index][1]] then table.remove(list, index) end
			end
		end
	end
end

AzerothCompendium.QUESTINSIDE = AzerothCompendium.QUESTINSIDE or {}
for _, questID in ipairs(OVERRIDES.inside) do
	AzerothCompendium.QUESTINSIDE[questID] = true
end
for _, questID in ipairs(OVERRIDES.outside) do
	AzerothCompendium.QUESTINSIDE[questID] = false
end

AzerothCompendium.QUESTSTARTINSIDE = AzerothCompendium.QUESTSTARTINSIDE or {}
for _, questID in ipairs(OVERRIDES.startInside) do
	AzerothCompendium.QUESTSTARTINSIDE[questID] = true
end

AzerothCompendium.QUESTENDERS = AzerothCompendium.QUESTENDERS or {}
for questID, instanceID in pairs(OVERRIDES.endInside) do
	local ender = AzerothCompendium.QUESTENDERS[questID]
	if ender then ender[7] = instanceID end
end

AzerothCompendium.QUESTGIVERS = AzerothCompendium.QUESTGIVERS or {}
if not AzerothCompendium.QUESTGIVERS[93314] then
	AzerothCompendium.QUESTGIVERS[93314] = {2482, 41.3, 45.3, 0, "Jereman"}
end
if not AzerothCompendium.QUESTENDERS[93314] then
	AzerothCompendium.QUESTENDERS[93314] = {2482, 41.3, 45.3, 0, "Jereman"}
end
if not AzerothCompendium.QUESTENDERS[96265] then
	AzerothCompendium.QUESTENDERS[96265] = {1452, 52.8, 40.4, 0, "Thera Duskwhisper"}
end
if not AzerothCompendium.QUESTENDERS[97267] then
	AzerothCompendium.QUESTENDERS[97267] = {1452, 52.8, 40.4, 0, "The Watchers"}
end

AzerothCompendium.QUESTREWARDS = AzerothCompendium.QUESTREWARDS or {}
if not AzerothCompendium.QUESTREWARDS[96265] then
	AzerothCompendium.QUESTREWARDS[96265] = {
		["money"] = 24300,
		["xp"] = 725,
	}
end
if not AzerothCompendium.QUESTREWARDS[97267] then
	AzerothCompendium.QUESTREWARDS[97267] = {
		["money"] = 4500,
		["rep"] = {{2819, 1500}},
	}
end

AzerothCompendium.QUESTSTARTITEMS = AzerothCompendium.QUESTSTARTITEMS or {}
if not AzerothCompendium.QUESTSTARTITEMS[96265] then
	AzerothCompendium.QUESTSTARTITEMS[96265] = {277154}
end
if not AzerothCompendium.QUESTSTARTITEMS[97267] then
	AzerothCompendium.QUESTSTARTITEMS[97267] = {275985}
end
AzerothCompendium.QUESTSTARTINSIDE[96265] = true
AzerothCompendium.QUESTSTARTINSIDE[97267] = true

AzerothCompendium.QUESTFOREVER = AzerothCompendium.QUESTFOREVER or {}
AzerothCompendium.QUESTFOREVER[93314] = true
AzerothCompendium.QUESTFOREVER[96265] = true
AzerothCompendium.QUESTFOREVER[97267] = true

AzerothCompendium.QUESTOBJECTIVES = AzerothCompendium.QUESTOBJECTIVES or {}
AzerothCompendium.QUESTOBJECTIVES[93604] = {1413, 49.1, 93.4, "Cauldron of Agamaggan's Blood"}
