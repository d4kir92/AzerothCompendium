local _, AzerothCompendium = ...
local OVERRIDES = {
	inside = {1445, 2418, 7028, 7067, 92456, 92457, 92458, 92489, 96984, 96986, 96987, 96988, 97327},
	outside = {155, 870, 1149, 1448, 1651, 1950, 2203, 2501, 2926, 2954, 2989, 2992, 3441, 3453, 3702, 3801, 4121, 4185, 4941, 5126, 5742, 5944, 6566, 6627, 6628, 7628, 7630, 8286, 8412, 8419, 8519, 8728, 8743, 9051, 92742, 92749, 92819, 93016, 93546, 93604, 95125, 95602, 96204, 96376, 96377, 96379},
	startInside = {3374, 7490, 7495, 82062, 84555, 92067, 94973, 94980, 95263, 95454, 96335, 96337, 96369, 96395, 96987},
	startOutside = {8598, 8952, 8954, 8955, 8956, 8958, 8959, 8970, 8997, 8998, 9000, 9012, 9014, 9016, 9017, 9018, 9019, 9020, 9021, 9022, 9032},
	endInside = {
		[92459] = 16544,
	},
	sides = {
		[4003] = 2,
		[4004] = 2,
		[79358] = 1,
		[93606] = 3,
	},
	unavailable = {3911, 8869, 96246, 98338, 98830},
	removeFromInstance = {
		[129] = {93604},
	},
	hideInInstance = {
		[109] = {5065, 4788, 8181, 8182},
	},
	giverWing = {
		[1193] = 429001,
		[5518] = 429001,
		[5519] = 429001,
		[5525] = 429001,
		[5528] = 429001,
		[7429] = 429001,
		[7703] = 429001,
		[7461] = 429002,
		[7463] = 429002,
		[7483] = 429002,
		[7484] = 429002,
		[7485] = 429002,
		[7509] = 429002,
		[7644] = 429002,
		[7877] = 429002,
		[8949] = 429002,
		[8950] = 429002,
		[9015] = 429002,
		[5122] = 329001,
		[5262] = 329001,
		[8727] = 329001,
		[84318] = 329001,
		[84319] = 329001,
		[84330] = 329001,
		[5125] = 329002,
		[5464] = 329002,
		[8946] = 329002,
	},
}

AzerothCompendium.UNAVAILABLEQUESTS = AzerothCompendium.UNAVAILABLEQUESTS or {}
for _, questID in ipairs(OVERRIDES.unavailable) do
	AzerothCompendium.UNAVAILABLEQUESTS[questID] = true
end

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

AzerothCompendium.HIDDENINSTANCEQUESTS = AzerothCompendium.HIDDENINSTANCEQUESTS or {}
for instanceID, questIDs in pairs(OVERRIDES.hideInInstance) do
	local hidden = AzerothCompendium.HIDDENINSTANCEQUESTS[instanceID]
	if hidden == nil then
		hidden = {}
		AzerothCompendium.HIDDENINSTANCEQUESTS[instanceID] = hidden
	end

	for _, questID in ipairs(questIDs) do
		hidden[questID] = true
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
for _, questID in ipairs(OVERRIDES.startOutside) do
	AzerothCompendium.QUESTSTARTINSIDE[questID] = false
end

AzerothCompendium.QUESTENDERS = AzerothCompendium.QUESTENDERS or {}
for questID, instanceID in pairs(OVERRIDES.endInside) do
	local ender = AzerothCompendium.QUESTENDERS[questID]
	if ender then ender[7] = instanceID end
end

AzerothCompendium.QUESTGIVERS = AzerothCompendium.QUESTGIVERS or {}
for questID, wingID in pairs(OVERRIDES.giverWing) do
	local giver = AzerothCompendium.QUESTGIVERS[questID]
	if giver then giver[7] = wingID end
end

for _, questID in ipairs({95795, 95809}) do
	local giver = AzerothCompendium.QUESTGIVERS[questID]
	if giver then giver[6] = nil end
end

AzerothCompendium.QUESTGIVERS[96395] = {0, 0, 0, 0, "Ghostly Attendant", nil, 16919}

local MISSING_QUESTGIVERS = {
	[1649] = {1453, 50.6, 47.4, 6171, "Duthorian Rall"},
	[3374] = {0, 0, 0, 148512, "Essence Font", nil, 109},
	[7490] = {0, 0, 0, 10184, "Onyxia", nil, 249},
	[7495] = {0, 0, 0, 10184, "Onyxia", nil, 249},
	[8598] = {1446, 54.0, 95.0, 180652, "Freshly Dug Dirt"},
	[8952] = {1423, 26.1, 11.3, 16016, "Anthion Harmon"},
	[8954] = {1423, 26.1, 11.3, 16016, "Anthion Harmon"},
	[8955] = {1423, 26.1, 11.3, 16016, "Anthion Harmon"},
	[8956] = {1423, 26.1, 11.3, 16016, "Anthion Harmon"},
	[8958] = {1423, 26.1, 11.3, 16016, "Anthion Harmon"},
	[8959] = {1423, 26.1, 11.3, 16016, "Anthion Harmon"},
	[8970] = {1428, 29.4, 38.3, 16033, "Bodley"},
	[8997] = {1428, 29.4, 38.3, 16033, "Bodley"},
	[8998] = {1428, 29.4, 38.3, 16033, "Bodley"},
	[9000] = {1455, 43.4, 52.2, 16013, "Deliana"},
	[9012] = {1454, 34.8, 38.0, 16012, "Mokvar"},
	[9014] = {1454, 34.8, 38.0, 16012, "Mokvar"},
	[9016] = {1423, 26.1, 11.3, 16016, "Anthion Harmon"},
	[9017] = {1423, 26.1, 11.3, 16016, "Anthion Harmon"},
	[9018] = {1423, 26.1, 11.3, 16016, "Anthion Harmon"},
	[9019] = {1423, 26.1, 11.3, 16016, "Anthion Harmon"},
	[9020] = {1423, 26.1, 11.3, 16016, "Anthion Harmon"},
	[9021] = {1423, 26.1, 11.3, 16016, "Anthion Harmon"},
	[9022] = {1423, 26.1, 11.3, 16016, "Anthion Harmon"},
	[9032] = {1454, 34.8, 38.0, 16012, "Mokvar"},
	[79945] = {1426, 18.0, 74.5, 215468, "Orders from the Grand Crusader"},
	[82062] = {0, 0, 0, 222530, "Rugged Traveler", nil, 230},
	[84555] = {0, 0, 0, 11487, "Magister Kalendris", nil, 429002},
	[92067] = {0, 0, 0, 0, "Blackmaw Hold", nil, 900004},
	[92070] = {1447, 36.3, 27.5, 249698, "Feathered Charm Necklace"},
	[93314] = {2482, 41.3, 45.3, 0, "Jereman"},
	[93606] = {2652, 72.7, 31.2, 253527, "Kog'thug the Brave"},
	[95263] = {0, 0, 0, 0, "Alcaz Prison", nil, 900003},
	[95454] = {0, 0, 0, 0, "Commander Folkar", nil, 900003},
	[95483] = {1445, 70.4, 19.1, 264663, "Dead Orc"},
	[96265] = {0, 0, 0, 0, "The Barrow Deeps", nil, 3052},
	[96335] = {0, 0, 0, 0, "Mason Connery", nil, 900003},
	[96337] = {0, 0, 0, 0, "Mason Connery", nil, 900003},
	[96369] = {0, 0, 0, 0, "Perfumed Note", nil, 900003},
	[96379] = {1434, 28.5, 75.8, 214954, "Rix Xizzix"},
	[96987] = {0, 0, 0, 0, "Rexxie Copperclutch", nil, 16544},
	[97267] = {0, 0, 0, 0, "The Barrow Deeps", nil, 3052},
	[97412] = {1454, 35.0, 38.3, 230317, "Mokvar"},
}
for questID, giver in pairs(MISSING_QUESTGIVERS) do
	if not AzerothCompendium.QUESTGIVERS[questID] then
		AzerothCompendium.QUESTGIVERS[questID] = giver
	end
end

if not AzerothCompendium.QUESTENDERS[93314] then
	AzerothCompendium.QUESTENDERS[93314] = {2482, 41.3, 45.3, 0, "Jereman"}
end
if not AzerothCompendium.QUESTENDERS[96265] then
	AzerothCompendium.QUESTENDERS[96265] = {1452, 52.8, 40.4, 0, "Thera Duskwhisper"}
end
if not AzerothCompendium.QUESTENDERS[96335] then
	AzerothCompendium.QUESTENDERS[96335] = {0, 0, 0, 0, "Mason Connery", nil, 900003}
end
if not AzerothCompendium.QUESTENDERS[96379] then
	AzerothCompendium.QUESTENDERS[96379] = {1434, 28.5, 75.8, 214954, "Rix Xizzix"}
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
local MISSING_STARTITEMS = {
	[1649] = {6776, "Tome of Valor"},
	[3374] = {10589, "Oathstone of Ysera's Dragonflight"},
	[7490] = {18422, "Head of Onyxia"},
	[7495] = {18423, "Head of Onyxia"},
	[79945] = {215468, "Orders from the Grand Crusader"},
	[84555] = {18401, "Nostro's Compendium of Dragon Slaying"},
	[92070] = {249698, "Feathered Charm Necklace"},
	[96265] = {277154, "Corrupted Gemstone"},
	[97267] = {275985, "Unsullied Owl Statuette"},
}
for questID, items in pairs(MISSING_STARTITEMS) do
	if not AzerothCompendium.QUESTSTARTITEMS[questID] then
		AzerothCompendium.QUESTSTARTITEMS[questID] = items
	end
end
AzerothCompendium.QUESTSTARTINSIDE[96265] = true
AzerothCompendium.QUESTSTARTINSIDE[97267] = true

AzerothCompendium.QUESTFOREVER = AzerothCompendium.QUESTFOREVER or {}
AzerothCompendium.QUESTFOREVER[93314] = true
AzerothCompendium.QUESTFOREVER[96265] = true
AzerothCompendium.QUESTFOREVER[97267] = true

AzerothCompendium.QUESTOBJECTIVES = AzerothCompendium.QUESTOBJECTIVES or {}
AzerothCompendium.QUESTOBJECTIVES[93604] = {1413, 49.1, 93.4, "Cauldron of Agamaggan's Blood"}
