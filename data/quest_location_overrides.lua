local _, AzerothCompendium = ...
local OVERRIDES = {
	inside = {92456, 92457, 92458, 92489, 96984, 96986, 96987, 96988},
	startInside = {96987, 94973, 94980},
	insideToo = {2418},
	endInside = {
		[92459] = 16544,
	},
	sides = {
		[79358] = 1,
	},
}

AzerothCompendium.QUESTSIDES = AzerothCompendium.QUESTSIDES or {}
for questID, side in pairs(OVERRIDES.sides) do
	AzerothCompendium.QUESTSIDES[questID] = side
end

AzerothCompendium.QUESTINSIDE = AzerothCompendium.QUESTINSIDE or {}
for _, questID in ipairs(OVERRIDES.inside) do
	AzerothCompendium.QUESTINSIDE[questID] = true
end

AzerothCompendium.QUESTSTARTINSIDE = AzerothCompendium.QUESTSTARTINSIDE or {}
for _, questID in ipairs(OVERRIDES.startInside) do
	AzerothCompendium.QUESTSTARTINSIDE[questID] = true
end

AzerothCompendium.QUESTINSIDETOO = AzerothCompendium.QUESTINSIDETOO or {}
for _, questID in ipairs(OVERRIDES.insideToo) do
	AzerothCompendium.QUESTINSIDETOO[questID] = true
end

AzerothCompendium.QUESTENDERS = AzerothCompendium.QUESTENDERS or {}
for questID, instanceID in pairs(OVERRIDES.endInside) do
	local ender = AzerothCompendium.QUESTENDERS[questID]
	if ender then ender[7] = instanceID end
end
