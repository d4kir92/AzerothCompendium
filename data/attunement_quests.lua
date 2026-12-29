local _, AzerothCompendium = ...

AzerothCompendium.QUESTNAMES = AzerothCompendium.QUESTNAMES or {}
for questID, value in pairs({
	[544] = "Prison Break In",
	[545] = "Dalaran Patrols",
	[556] = "Stone Tokens",
	[557] = "Bracers of Binding",
	[838] = "Scholomance",
	[964] = "Skeletal Fragments",
	[5092] = "Clear the Way",
	[5096] = "Scarlet Diversions",
	[5097] = "All Along the Watchtowers",
	[5098] = "All Along the Watchtowers",
	[5505] = "The Key to Scholomance",
	[5511] = "The Key to Scholomance",
	[5514] = "Mold Rhymes With...",
	[5533] = "Scholomance",
	[5537] = "Skeletal Fragments",
	[5538] = "Mold Rhymes With...",
	[5801] = "Fire Plume Forged",
	[5802] = "Fire Plume Forged",
	[5803] = "Araj's Scarab",
	[5804] = "Araj's Scarab",
	[93680] = "Key to the City",
}) do
	AzerothCompendium.QUESTNAMES[questID] = AzerothCompendium.QUESTNAMES[questID] or value
end

AzerothCompendium.QUESTSIDES = AzerothCompendium.QUESTSIDES or {}
for questID, value in pairs({
	[544] = 2,
	[545] = 2,
	[556] = 2,
	[557] = 2,
	[838] = 2,
	[964] = 2,
	[5092] = 1,
	[5096] = 2,
	[5097] = 1,
	[5098] = 2,
	[5505] = 1,
	[5511] = 2,
	[5514] = 2,
	[5533] = 1,
	[5537] = 1,
	[5538] = 1,
	[5801] = 1,
	[5802] = 2,
	[5803] = 1,
	[5804] = 2,
	[93680] = 2,
}) do
	AzerothCompendium.QUESTSIDES[questID] = AzerothCompendium.QUESTSIDES[questID] or value
end

AzerothCompendium.QUESTREQUIREDLEVELS = AzerothCompendium.QUESTREQUIREDLEVELS or {}
for questID, value in pairs({
	[544] = 30,
	[545] = 30,
	[556] = 30,
	[557] = 30,
	[838] = 55,
	[964] = 55,
	[5092] = 50,
	[5096] = 50,
	[5097] = 50,
	[5098] = 50,
	[5505] = 55,
	[5511] = 55,
	[5514] = 55,
	[5533] = 55,
	[5537] = 55,
	[5538] = 55,
	[5801] = 55,
	[5802] = 55,
	[5803] = 55,
	[5804] = 55,
	[93680] = 30,
}) do
	AzerothCompendium.QUESTREQUIREDLEVELS[questID] = AzerothCompendium.QUESTREQUIREDLEVELS[questID] or value
end

AzerothCompendium.QUESTRECOMMENDEDLEVELS = AzerothCompendium.QUESTRECOMMENDEDLEVELS or {}
for questID, value in pairs({
	[544] = 34,
	[545] = 35,
	[556] = 32,
	[557] = 34,
	[838] = 55,
	[964] = 57,
	[5092] = 52,
	[5096] = 53,
	[5097] = 56,
	[5098] = 56,
	[5505] = 60,
	[5511] = 60,
	[5514] = 57,
	[5533] = 55,
	[5537] = 57,
	[5538] = 57,
	[5801] = 57,
	[5802] = 57,
	[5803] = 60,
	[5804] = 60,
	[93680] = 33,
}) do
	AzerothCompendium.QUESTRECOMMENDEDLEVELS[questID] = AzerothCompendium.QUESTRECOMMENDEDLEVELS[questID] or value
end

AzerothCompendium.QUESTGIVERS = AzerothCompendium.QUESTGIVERS or {}
for questID, value in pairs({
	[544] = {1424, 61.6, 20.8, 2410, "Magus Wordeen Voidglare"},
	[545] = {1424, 61.6, 20.8, 2410, "Magus Wordeen Voidglare"},
	[556] = {1424, 61.4, 20.8, 2437, "Keeper Bel'varil"},
	[557] = {1424, 61.4, 20.8, 2437, "Keeper Bel'varil"},
	[838] = {1420, 83.1, 68.9, 10837, "High Executor Derrington"},
	[964] = {1420, 83.3, 69.2, 11057, "Apothecary Dithers"},
	[5092] = {1422, 42.7, 84.0, 10838, "Commander Ashlam Valorfist"},
	[5096] = {1420, 83.1, 68.9, 10837, "High Executor Derrington"},
	[5097] = {1422, 42.7, 84.0, 10838, "Commander Ashlam Valorfist"},
	[5098] = {1420, 83.1, 68.9, 10837, "High Executor Derrington"},
	[5505] = {1422, 42.7, 83.8, 11056, "Alchemist Arbington"},
	[5511] = {1420, 83.3, 69.2, 11057, "Apothecary Dithers"},
	[5514] = {1420, 83.3, 69.2, 11057, "Apothecary Dithers"},
	[5533] = {1422, 42.7, 84.0, 10838, "Commander Ashlam Valorfist"},
	[5537] = {1422, 42.7, 83.8, 11056, "Alchemist Arbington"},
	[5538] = {1422, 42.7, 83.8, 11056, "Alchemist Arbington"},
	[5801] = {1446, 51.5, 28.8, 5411, "Krinkle Goodsteel"},
	[5802] = {1446, 51.5, 28.8, 5411, "Krinkle Goodsteel"},
	[5803] = {1422, 42.7, 83.8, 11056, "Alchemist Arbington"},
	[5804] = {1420, 83.3, 69.2, 11057, "Apothecary Dithers"},
	[92432] = {1424, 48.3, 60.1, 247264, "Emissary Jacques"},
	[93680] = {1424, 61.6, 20.8, 2410, "Magus Wordeen Voidglare"},
	[96984] = {1424, 61.6, 20.8, 2410, "Magus Wordeen Voidglare"},
}) do
	AzerothCompendium.QUESTGIVERS[questID] = AzerothCompendium.QUESTGIVERS[questID] or value
end

AzerothCompendium.QUESTENDERS = AzerothCompendium.QUESTENDERS or {}
for questID, value in pairs({
	[838] = {1420, 83.3, 69.2, 11057, "Apothecary Dithers"},
	[964] = {1420, 83.3, 69.2, 11057, "Apothecary Dithers"},
	[5092] = {1422, 42.7, 84.0, 10838, "Commander Ashlam Valorfist"},
	[5096] = {1420, 83.1, 68.9, 10837, "High Executor Derrington"},
	[5097] = {1422, 42.7, 84.0, 10838, "Commander Ashlam Valorfist"},
	[5098] = {1420, 83.1, 68.9, 10837, "High Executor Derrington"},
	[5505] = {1422, 42.7, 83.8, 11056, "Alchemist Arbington"},
	[5511] = {1420, 83.3, 69.2, 11057, "Apothecary Dithers"},
	[5514] = {1446, 51.5, 28.8, 5411, "Krinkle Goodsteel"},
	[5533] = {1422, 42.7, 83.8, 11056, "Alchemist Arbington"},
	[5537] = {1422, 42.7, 83.8, 11056, "Alchemist Arbington"},
	[5538] = {1446, 51.5, 28.8, 5411, "Krinkle Goodsteel"},
	[5801] = {1422, 42.7, 83.8, 11056, "Alchemist Arbington"},
	[5802] = {1420, 83.3, 69.2, 11057, "Apothecary Dithers"},
	[5803] = {1422, 42.7, 83.8, 11056, "Alchemist Arbington"},
	[5804] = {1420, 83.3, 69.2, 11057, "Apothecary Dithers"},
}) do
	AzerothCompendium.QUESTENDERS[questID] = AzerothCompendium.QUESTENDERS[questID] or value
end

AzerothCompendium.QUESTPREREQUISITES = AzerothCompendium.QUESTPREREQUISITES or {}
for questID, value in pairs({
	[838] = {5098},
	[964] = {838},
	[5097] = {5092},
	[5098] = {5096},
	[5505] = {5803},
	[5511] = {5804},
	[5514] = {964},
	[5533] = {5097},
	[5537] = {5533},
	[5538] = {5537},
	[5801] = {5538},
	[5802] = {5514},
	[5803] = {5801},
	[5804] = {5802},
}) do
	AzerothCompendium.QUESTPREREQUISITES[questID] = AzerothCompendium.QUESTPREREQUISITES[questID] or value
end

AzerothCompendium.QUESTFOLLOWUPS = AzerothCompendium.QUESTFOLLOWUPS or {}
for questID, value in pairs({
	[838] = {964},
	[964] = {5514},
	[5092] = {5097},
	[5096] = {5098},
	[5097] = {5533},
	[5098] = {838},
	[5514] = {5802},
	[5533] = {5537},
	[5537] = {5538},
	[5538] = {5801},
	[5801] = {5803},
	[5802] = {5804},
	[5803] = {5505},
	[5804] = {5511},
}) do
	AzerothCompendium.QUESTFOLLOWUPS[questID] = AzerothCompendium.QUESTFOLLOWUPS[questID] or value
end

AzerothCompendium.QUESTINSIDE = AzerothCompendium.QUESTINSIDE or {}
AzerothCompendium.QUESTSTARTINSIDE = AzerothCompendium.QUESTSTARTINSIDE or {}
for _, questID in ipairs({838, 964, 5092, 5096, 5097, 5098, 5505, 5511, 5514, 5533, 5537, 5538, 5801, 5802, 5803, 5804}) do
	if AzerothCompendium.QUESTINSIDE[questID] == nil then AzerothCompendium.QUESTINSIDE[questID] = false end
	if AzerothCompendium.QUESTSTARTINSIDE[questID] == nil then AzerothCompendium.QUESTSTARTINSIDE[questID] = false end
end

AzerothCompendium.QUESTREWARDS = AzerothCompendium.QUESTREWARDS or {}
for questID, value in pairs({
	[544] = {["money"] = 7000, ["xp"] = 3350, ["rep"] = {{68, 150}}},
	[545] = {["money"] = 2500, ["xp"] = 2050, ["rep"] = {{68, 75}}},
	[556] = {["money"] = 3000, ["xp"] = 2550, ["rep"] = {{68, 100}}},
	[557] = {["money"] = 3500, ["xp"] = 2700, ["rep"] = {{68, 100}}},
	[838] = {["xp"] = 560},
	[964] = {["xp"] = 4500},
	[5092] = {["xp"] = 5100, ["rep"] = {{47, 25}, {54, 25}, {69, 25}, {72, 100}, {469, 25}}},
	[5096] = {["xp"] = 5250, ["rep"] = {{67, 25}, {68, 100}, {76, 25}, {81, 25}, {530, 25}}},
	[5097] = {["xp"] = 5800, ["rep"] = {{47, 25}, {54, 25}, {69, 25}, {72, 100}, {469, 25}}},
	[5098] = {["xp"] = 5800, ["rep"] = {{67, 25}, {68, 100}, {76, 25}, {81, 25}, {530, 25}}},
	[5505] = {["items"] = {{13704, 1}}, ["xp"] = 9950, ["rep"] = {{47, 50}, {54, 50}, {69, 50}, {72, 200}, {469, 50}}},
	[5511] = {["items"] = {{13704, 1}}, ["xp"] = 9950, ["rep"] = {{67, 50}, {68, 200}, {76, 50}, {81, 50}, {530, 50}}},
	[5514] = {["xp"] = 600},
	[5533] = {["xp"] = 560},
	[5537] = {["xp"] = 4500},
	[5538] = {["xp"] = 600},
	[5801] = {["xp"] = 4500},
	[5802] = {["xp"] = 4500},
	[5803] = {["xp"] = 4950},
	[5804] = {["xp"] = 4950},
}) do
	AzerothCompendium.QUESTREWARDS[questID] = AzerothCompendium.QUESTREWARDS[questID] or value
end
