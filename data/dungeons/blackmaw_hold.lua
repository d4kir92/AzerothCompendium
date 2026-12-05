local _, AzerothCompendium = ...
local instance = {
	["id"] = 900004,
	["name"] = "Blackmaw Hold",
	["type"] = "dungeon",
	["minLevel"] = 55,
	["maxLevel"] = 60,
	["forever"] = true,
	["bosses"] = {
		{
			["name"] = "Withermaw",
			["npcs"] = {247195},
			["level"] = 58,
			["loot"] = {{280062}, {280063}, {280064},},
		},
		{
			["name"] = "Impaan the Imprisoner",
			["npcs"] = {247206},
			["level"] = 57,
			["loot"] = {{280056}, {280057}, {280058},},
		},
		{
			["name"] = "Elder Shaman Bloodmane",
			["npcs"] = {247209},
			["level"] = 59,
			["loot"] = {{280068}, {280069}, {280070},},
		},
		{
			["name"] = "Bonesnout the Unbroken",
			["npcs"] = {247198},
			["level"] = 58,
			["loot"] = {{280059}, {280060}, {280061},},
		},
		{
			["name"] = "Varrox Bleakhoof",
			["npcs"] = {247234},
			["level"] = 60,
			["loot"] = {{280074}, {280075}, {280076},},
		},
		{
			["name"] = "Blackmaw Behemoth",
			["npcs"] = {247207},
			["level"] = 59,
			["loot"] = {{280065}, {280066}, {280067},},
		},
		{
			["name"] = "Unbound Spirit",
			["npcs"] = {247231},
			["level"] = 59,
			["loot"] = {{280071}, {280072}, {280073},},
		},
		{
			["name"] = "Gortek the Apprentice",
			["npcs"] = {269111},
			["level"] = 55,
			["loot"] = {{280077}, {280078},},
		},
		{
			["name"] = "Moontouched Wanderer",
			["npcs"] = {269104},
			["level"] = 55,
			["loot"] = {{280079}, {280080},},
		},
		{
			["name"] = "Mopes",
			["npcs"] = {247412},
			["loot"] = {{280081}, {280082},},
		},
		{
			["name"] = "Tunnelweb Matriarch",
			["npcs"] = {250034},
			["level"] = 55,
			["loot"] = {{280085}, {280086},},
		},
	},
	["areaID"] = 16554,
}
local trash = {}
tinsert(AzerothCompendium.INSTANCES, instance)
AzerothCompendium.TRASH[instance.name] = trash
