local _, AzerothCompendium = ...

AzerothCompendium.VENDORS = AzerothCompendium.VENDORS or {}
AzerothCompendium.SETQUESTS = AzerothCompendium.SETQUESTS or {}
AzerothCompendium.SETITEMQUESTS = AzerothCompendium.SETITEMQUESTS or {}
AzerothCompendium.QUESTCLASSES = AzerothCompendium.QUESTCLASSES or {}

for _, inst in ipairs({
	{
		["id"] = 950000,
		["name"] = "Tier 0",
		["type"] = "sets",
		["vendor"] = true,
		["forever"] = true,
		["category"] = "dungeon",
		["order"] = 1,
		["maxLevel"] = 60,
		["labelKey"] = "LID_SETTAG_TIER",
		["labelArg"] = "0",
		["bosses"] = {
			{
				["name"] = "Battlegear of Valor",
				["setID"] = 189,
				["classMask"] = 1,
				["itemLevel"] = 60,
				["loot"] = {{16731}, {16733}, {16730}, {16735}, {16737}, {16736}, {16732}, {16734}},
			},
			{
				["name"] = "Lightforge Armor",
				["setID"] = 188,
				["classMask"] = 2,
				["itemLevel"] = 60,
				["loot"] = {{16727}, {16729}, {16726}, {16722}, {16724}, {16723}, {16728}, {16725}},
			},
			{
				["name"] = "Beaststalker Armor",
				["setID"] = 186,
				["classMask"] = 4,
				["itemLevel"] = 60,
				["loot"] = {{16677}, {16679}, {16674}, {16681}, {16676}, {16680}, {16678}, {16675}},
			},
			{
				["name"] = "Shadowcraft Armor",
				["setID"] = 184,
				["classMask"] = 8,
				["itemLevel"] = 60,
				["loot"] = {{16707}, {16708}, {16721}, {16710}, {16712}, {16713}, {16709}, {16711}},
			},
			{
				["name"] = "Vestments of the Devout",
				["setID"] = 182,
				["classMask"] = 16,
				["itemLevel"] = 60,
				["loot"] = {{16693}, {16695}, {16690}, {16697}, {16692}, {16696}, {16694}, {16691}},
			},
			{
				["name"] = "The Elements",
				["setID"] = 187,
				["classMask"] = 64,
				["itemLevel"] = 60,
				["loot"] = {{16667}, {16669}, {16666}, {16671}, {16672}, {16673}, {16668}, {16670}},
			},
			{
				["name"] = "Magister's Regalia",
				["setID"] = 181,
				["classMask"] = 128,
				["itemLevel"] = 60,
				["loot"] = {{16686}, {16689}, {16688}, {16683}, {16684}, {16685}, {16687}, {16682}},
			},
			{
				["name"] = "Dreadmist Raiment",
				["setID"] = 183,
				["classMask"] = 256,
				["itemLevel"] = 60,
				["loot"] = {{16698}, {16701}, {16700}, {16703}, {16705}, {16702}, {16699}, {16704}},
			},
			{
				["name"] = "Wildheart Raiment",
				["setID"] = 185,
				["classMask"] = 1024,
				["itemLevel"] = 60,
				["loot"] = {{16720}, {16718}, {16706}, {16714}, {16717}, {16716}, {16719}, {16715}},
			},
		},
	},
	{
		["id"] = 950001,
		["name"] = "Tier 0.5",
		["type"] = "sets",
		["vendor"] = true,
		["forever"] = true,
		["category"] = "dungeon",
		["order"] = 2,
		["maxLevel"] = 60,
		["labelKey"] = "LID_SETTAG_TIER",
		["labelArg"] = "0.5",
		["bosses"] = {
			{
				["name"] = "Battlegear of Heroism (Melee)",
				["setID"] = 1778,
				["variantKey"] = "LID_SETVARIANT_MELEE",
				["classMask"] = 1,
				["itemLevel"] = 66,
				["loot"] = {{226860}, {226858}, {226862}, {226863}, {226861}, {226864}, {226859}, {226857}},
			},
			{
				["name"] = "Battlegear of Heroism (Tank)",
				["setID"] = 1778,
				["variantKey"] = "LID_SETVARIANT_TANK",
				["classMask"] = 1,
				["itemLevel"] = 66,
				["loot"] = {{226869}, {226867}, {226872}, {226865}, {226870}, {226866}, {226868}, {226871}},
			},
			{
				["name"] = "Soulforge Armor (Melee)",
				["setID"] = 1673,
				["variantKey"] = "LID_SETVARIANT_MELEE",
				["classMask"] = 2,
				["itemLevel"] = 66,
				["loot"] = {{226976}, {226969}, {226973}, {226970}, {226975}, {226971}, {226972}, {226974}},
			},
			{
				["name"] = "Soulforge Armor (Healer)",
				["setID"] = 1673,
				["variantKey"] = "LID_SETVARIANT_HEALER",
				["classMask"] = 2,
				["itemLevel"] = 66,
				["loot"] = {{226981}, {226979}, {226984}, {226977}, {226982}, {226978}, {226980}, {226983}},
			},
			{
				["name"] = "Soulforge Armor (Tank)",
				["setID"] = 1673,
				["variantKey"] = "LID_SETVARIANT_TANK",
				["classMask"] = 2,
				["itemLevel"] = 66,
				["loot"] = {{226989}, {226987}, {226992}, {226985}, {226990}, {226986}, {226988}, {226991}},
			},
			{
				["name"] = "Beastmaster Armor",
				["setID"] = 1669,
				["classMask"] = 4,
				["itemLevel"] = 66,
				["loot"] = {{226887}, {226884}, {226886}, {226885}, {226883}, {226888}, {226882}, {226881}},
			},
			{
				["name"] = "Darkmantle Armor",
				["setID"] = 1676,
				["classMask"] = 8,
				["itemLevel"] = 66,
				["loot"] = {{226829}, {226826}, {226825}, {226830}, {226828}, {226832}, {226827}, {226831}},
			},
			{
				["name"] = "Vestments of the Virtuous (Healer)",
				["setID"] = 1675,
				["variantKey"] = "LID_SETVARIANT_HEALER",
				["classMask"] = 16,
				["itemLevel"] = 66,
				["loot"] = {{226947}, {226951}, {226945}, {226949}, {226950}, {226948}, {226946}, {226952}},
			},
			{
				["name"] = "Vestments of the Virtuous (Caster)",
				["setID"] = 1675,
				["variantKey"] = "LID_SETVARIANT_CASTER",
				["classMask"] = 16,
				["itemLevel"] = 66,
				["loot"] = {{226957}, {226955}, {226960}, {226953}, {226958}, {226954}, {226956}, {226959}},
			},
			{
				["name"] = "The Five Thunders (Caster)",
				["setID"] = 1679,
				["variantKey"] = "LID_SETVARIANT_CASTER",
				["classMask"] = 64,
				["itemLevel"] = 66,
				["loot"] = {{227002}, {227003}, {227004}, {227001}, {227006}, {227008}, {227005}, {227007}},
			},
			{
				["name"] = "The Five Thunders (Healer)",
				["setID"] = 1679,
				["variantKey"] = "LID_SETVARIANT_HEALER",
				["classMask"] = 64,
				["itemLevel"] = 66,
				["loot"] = {{227013}, {227011}, {227016}, {227009}, {227014}, {227010}, {227012}, {227015}},
			},
			{
				["name"] = "The Five Thunders (Melee)",
				["setID"] = 1679,
				["variantKey"] = "LID_SETVARIANT_MELEE",
				["classMask"] = 64,
				["itemLevel"] = 66,
				["loot"] = {{227021}, {227019}, {227024}, {227017}, {227022}, {227018}, {227020}, {227023}},
			},
			{
				["name"] = "Sorcerer's Regalia",
				["setID"] = 1671,
				["classMask"] = 128,
				["itemLevel"] = 66,
				["loot"] = {{226935}, {226936}, {226932}, {226929}, {226930}, {226934}, {226933}, {226931}},
			},
			{
				["name"] = "Deathmist Raiment",
				["setID"] = 1681,
				["classMask"] = 256,
				["itemLevel"] = 66,
				["loot"] = {{226909}, {226912}, {226906}, {226907}, {226911}, {226905}, {226910}, {226908}},
			},
			{
				["name"] = "Feralheart Raiment (Caster)",
				["setID"] = 1667,
				["variantKey"] = "LID_SETVARIANT_CASTER",
				["classMask"] = 1024,
				["itemLevel"] = 66,
				["loot"] = {{226773}, {226778}, {226776}, {226775}, {226777}, {226772}, {226779}, {226774}},
			},
			{
				["name"] = "Feralheart Raiment (Healer)",
				["setID"] = 1667,
				["variantKey"] = "LID_SETVARIANT_HEALER",
				["classMask"] = 1024,
				["itemLevel"] = 66,
				["loot"] = {{226786}, {226785}, {226783}, {226782}, {226784}, {226780}, {226787}, {226781}},
			},
			{
				["name"] = "Feralheart Raiment (Melee)",
				["setID"] = 1667,
				["variantKey"] = "LID_SETVARIANT_MELEE",
				["classMask"] = 1024,
				["itemLevel"] = 66,
				["loot"] = {{226792}, {226790}, {226795}, {226788}, {226793}, {226789}, {226791}, {226794}},
			},
			{
				["name"] = "Feralheart Raiment (Tank)",
				["setID"] = 1667,
				["variantKey"] = "LID_SETVARIANT_TANK",
				["classMask"] = 1024,
				["itemLevel"] = 66,
				["loot"] = {{226801}, {226798}, {226804}, {226796}, {226802}, {226797}, {226799}, {226803}},
			},
		},
	},
	{
		["id"] = 950002,
		["name"] = "Forever Dungeons",
		["type"] = "sets",
		["vendor"] = true,
		["forever"] = true,
		["category"] = "dungeon",
		["order"] = 3,
		["maxLevel"] = 60,
		["bosses"] = {
			{
				["name"] = "Rotmender's Raiment",
				["setID"] = 2133,
				["itemLevel"] = 24,
				["loot"] = {{286978}, {286980}, {271207}, {271214}, {286979}},
			},
			{
				["name"] = "Violet Sorcerer's Vestments",
				["setID"] = 2134,
				["itemLevel"] = 35,
				["loot"] = {{273051}, {286988}, {286987}, {286989}, {273044}},
			},
			{
				["name"] = "Krol'dok Battlegear",
				["setID"] = 2135,
				["itemLevel"] = 46,
				["loot"] = {{275006}, {287014}, {275005}, {287013}, {287012}},
			},
			{
				["name"] = "Defias Enforcer's Garb",
				["setID"] = 2136,
				["itemLevel"] = 55,
				["loot"] = {{287019}, {276741}, {287020}, {276746}, {287021}},
			},
		},
	},
	{
		["id"] = 950003,
		["name"] = "Rare PvP Sets",
		["type"] = "sets",
		["vendor"] = true,
		["forever"] = true,
		["category"] = "pvp",
		["order"] = 1,
		["maxLevel"] = 60,
		["labelKey"] = "LID_SETTAG_PVPRARE",
		["bosses"] = {
			{
				["name"] = "Lieutenant Commander's Battlegear",
				["setID"] = 282,
				["classMask"] = 1,
				["itemLevel"] = 60,
				["side"] = 1,
				["loot"] = {{272717}, {272716}, {272740}, {272739}, {272741}, {272738}},
			},
			{
				["name"] = "Lieutenant Commander's Aegis",
				["setID"] = 401,
				["classMask"] = 2,
				["itemLevel"] = 60,
				["side"] = 1,
				["loot"] = {{273363}, {273365}, {272853}, {272852}, {272855}, {272854}},
			},
			{
				["name"] = "Lieutenant Commander's Vindication",
				["setID"] = 2086,
				["classMask"] = 2,
				["itemLevel"] = 60,
				["side"] = 1,
				["loot"] = {{272719}, {272718}, {272744}, {272742}, {272745}, {272743}},
			},
			{
				["name"] = "Lieutenant Commander's Pursuit",
				["setID"] = 362,
				["classMask"] = 4,
				["itemLevel"] = 60,
				["side"] = 1,
				["loot"] = {{272715}, {272713}, {272735}, {272734}, {272736}, {272737}},
			},
			{
				["name"] = "Lieutenant Commander's Vestments",
				["setID"] = 348,
				["classMask"] = 8,
				["itemLevel"] = 60,
				["side"] = 1,
				["loot"] = {{272708}, {272704}, {272728}, {272726}, {272729}, {272727}},
			},
			{
				["name"] = "Lieutenant Commander's Raiment",
				["setID"] = 344,
				["classMask"] = 16,
				["itemLevel"] = 60,
				["side"] = 1,
				["loot"] = {{272816}, {272812}, {272810}, {272815}, {272817}, {272814}},
			},
			{
				["name"] = "Lieutenant Commander's Investiture",
				["setID"] = 2075,
				["classMask"] = 16,
				["itemLevel"] = 60,
				["side"] = 1,
				["loot"] = {{273448}, {273445}, {273443}, {273447}, {272678}, {272677}},
			},
			{
				["name"] = "Lieutenant Commander's Earthshaker",
				["setID"] = 2088,
				["classMask"] = 64,
				["itemLevel"] = 60,
				["side"] = 1,
				["loot"] = {{274177}, {274192}, {274180}, {274194}, {274181}, {274196}},
			},
			{
				["name"] = "Lieutenant Commander's Wartide",
				["setID"] = 2092,
				["classMask"] = 64,
				["itemLevel"] = 60,
				["side"] = 1,
				["loot"] = {{274220}, {274217}, {274221}, {274219}, {274222}, {274218}},
			},
			{
				["name"] = "Lieutenant Commander's Thunderfist",
				["setID"] = 2096,
				["classMask"] = 64,
				["itemLevel"] = 60,
				["side"] = 1,
				["loot"] = {{274193}, {274176}, {274195}, {274179}, {274197}, {274178}},
			},
			{
				["name"] = "Lieutenant Commander's Regalia",
				["setID"] = 343,
				["classMask"] = 128,
				["itemLevel"] = 60,
				["side"] = 1,
				["loot"] = {{272722}, {272703}, {272701}, {272723}, {272724}, {272725}},
			},
			{
				["name"] = "Lieutenant Commander's Threads",
				["setID"] = 346,
				["classMask"] = 256,
				["itemLevel"] = 60,
				["side"] = 1,
				["loot"] = {{272800}, {272796}, {272794}, {272657}, {272801}, {272671}},
			},
			{
				["name"] = "Lieutenant Commander's Sanctuary",
				["setID"] = 381,
				["classMask"] = 1024,
				["itemLevel"] = 60,
				["side"] = 1,
				["loot"] = {{272709}, {272705}, {272731}, {272730}, {272732}, {272733}},
			},
			{
				["name"] = "Lieutenant Commander's Refuge",
				["setID"] = 551,
				["classMask"] = 1024,
				["itemLevel"] = 60,
				["side"] = 1,
				["loot"] = {{273377}, {273379}, {273373}, {273380}, {273375}, {273374}},
			},
			{
				["name"] = "Lieutenant Commander's Wildhide",
				["setID"] = 2081,
				["classMask"] = 1024,
				["itemLevel"] = 60,
				["side"] = 1,
				["loot"] = {{273368}, {273370}, {272656}, {273371}, {272670}, {272669}},
			},
			{
				["name"] = "Champion's Battlegear",
				["setID"] = 281,
				["classMask"] = 1,
				["itemLevel"] = 60,
				["side"] = 2,
				["loot"] = {{272478}, {272477}, {272481}, {272479}, {272637}, {272480}},
			},
			{
				["name"] = "Champion's Aegis",
				["setID"] = 2082,
				["classMask"] = 2,
				["itemLevel"] = 60,
				["side"] = 2,
				["loot"] = {{274256}, {274258}, {274245}, {274244}, {274247}, {274246}},
			},
			{
				["name"] = "Champion's Vindication",
				["setID"] = 2084,
				["classMask"] = 2,
				["itemLevel"] = 60,
				["side"] = 2,
				["loot"] = {{274227}, {274226}, {274232}, {274230}, {274233}, {274231}},
			},
			{
				["name"] = "Champion's Pursuit",
				["setID"] = 361,
				["classMask"] = 4,
				["itemLevel"] = 60,
				["side"] = 2,
				["loot"] = {{272495}, {272496}, {272492}, {272490}, {272640}, {272491}},
			},
			{
				["name"] = "Champion's Vestments",
				["setID"] = 522,
				["classMask"] = 8,
				["itemLevel"] = 60,
				["side"] = 2,
				["loot"] = {{272467}, {272608}, {272476}, {272473}, {272475}, {272474}},
			},
			{
				["name"] = "Champion's Raiment",
				["setID"] = 549,
				["classMask"] = 16,
				["itemLevel"] = 60,
				["side"] = 2,
				["loot"] = {{272564}, {272569}, {272568}, {272563}, {272565}, {272562}},
			},
			{
				["name"] = "Champion's Investiture",
				["setID"] = 2072,
				["classMask"] = 16,
				["itemLevel"] = 60,
				["side"] = 2,
				["loot"] = {{272634}, {272619}, {272611}, {272663}, {272650}, {272649}},
			},
			{
				["name"] = "Champion's Earthshaker",
				["setID"] = 301,
				["classMask"] = 64,
				["itemLevel"] = 60,
				["side"] = 2,
				["loot"] = {{272485}, {272609}, {272488}, {272625}, {272489}, {272647}},
			},
			{
				["name"] = "Champion's Wartide",
				["setID"] = 2090,
				["classMask"] = 64,
				["itemLevel"] = 60,
				["side"] = 2,
				["loot"] = {{273358}, {273355}, {273359}, {273357}, {273360}, {273356}},
			},
			{
				["name"] = "Champion's Thunderfist",
				["setID"] = 2094,
				["classMask"] = 64,
				["itemLevel"] = 60,
				["side"] = 2,
				["loot"] = {{272617}, {272484}, {272636}, {272487}, {272648}, {272486}},
			},
			{
				["name"] = "Champion's Regalia",
				["setID"] = 546,
				["classMask"] = 128,
				["itemLevel"] = 60,
				["side"] = 2,
				["loot"] = {{272459}, {272455}, {272453}, {272458}, {272680}, {272457}},
			},
			{
				["name"] = "Champion's Threads",
				["setID"] = 345,
				["classMask"] = 256,
				["itemLevel"] = 60,
				["side"] = 2,
				["loot"] = {{272643}, {272549}, {272630}, {272552}, {272553}, {272548}},
			},
			{
				["name"] = "Champion's Sanctuary",
				["setID"] = 382,
				["classMask"] = 1024,
				["itemLevel"] = 60,
				["side"] = 2,
				["loot"] = {{272614}, {272462}, {272470}, {272472}, {272469}, {272471}},
			},
			{
				["name"] = "Champion's Refuge",
				["setID"] = 539,
				["classMask"] = 1024,
				["itemLevel"] = 60,
				["side"] = 2,
				["loot"] = {{272464}, {272606}, {272627}, {272626}, {272642}, {272641}},
			},
			{
				["name"] = "Champion's Wildhide",
				["setID"] = 2080,
				["classMask"] = 1024,
				["itemLevel"] = 60,
				["side"] = 2,
				["loot"] = {{273382}, {273383}, {273385}, {273384}, {273387}, {273386}},
			},
		},
	},
	{
		["id"] = 950004,
		["name"] = "Epic PvP Sets",
		["type"] = "sets",
		["vendor"] = true,
		["forever"] = true,
		["category"] = "pvp",
		["order"] = 2,
		["maxLevel"] = 60,
		["labelKey"] = "LID_SETTAG_PVPEPIC",
		["bosses"] = {
			{
				["name"] = "Field Marshal's Battlegear",
				["setID"] = 384,
				["classMask"] = 1,
				["itemLevel"] = 65,
				["side"] = 1,
				["loot"] = {{272793}, {272792}, {272788}, {272786}, {272789}, {272787}},
			},
			{
				["name"] = "Field Marshal's Aegis",
				["setID"] = 402,
				["classMask"] = 2,
				["itemLevel"] = 65,
				["side"] = 1,
				["loot"] = {{273329}, {273330}, {273333}, {273331}, {273334}, {273332}},
			},
			{
				["name"] = "Field Marshal's Vindication",
				["setID"] = 2087,
				["classMask"] = 2,
				["itemLevel"] = 65,
				["side"] = 1,
				["loot"] = {{272780}, {272781}, {272784}, {272782}, {272785}, {272783}},
			},
			{
				["name"] = "Field Marshal's Pursuit",
				["setID"] = 395,
				["classMask"] = 4,
				["itemLevel"] = 65,
				["side"] = 1,
				["loot"] = {{272772}, {272771}, {272776}, {272775}, {272777}, {272774}},
			},
			{
				["name"] = "Field Marshal's Vestments",
				["setID"] = 394,
				["classMask"] = 8,
				["itemLevel"] = 65,
				["side"] = 1,
				["loot"] = {{272763}, {272755}, {272765}, {272762}, {272766}, {272764}},
			},
			{
				["name"] = "Field Marshal's Raiment",
				["setID"] = 389,
				["classMask"] = 16,
				["itemLevel"] = 65,
				["side"] = 1,
				["loot"] = {{272821}, {272824}, {272823}, {272819}, {272820}, {272818}},
			},
			{
				["name"] = "Field Marshal's Investiture",
				["setID"] = 2074,
				["classMask"] = 16,
				["itemLevel"] = 65,
				["side"] = 1,
				["loot"] = {{273424}, {273427}, {273426}, {273422}, {273423}, {273421}},
			},
			{
				["name"] = "Field Marshal's Earthshaker",
				["setID"] = 2089,
				["classMask"] = 64,
				["itemLevel"] = 65,
				["side"] = 1,
				["loot"] = {{274184}, {274183}, {274189}, {274187}, {274190}, {274188}},
			},
			{
				["name"] = "Field Marshal's Wartide",
				["setID"] = 2093,
				["classMask"] = 64,
				["itemLevel"] = 65,
				["side"] = 1,
				["loot"] = {{274207}, {274206}, {274212}, {274210}, {274213}, {274211}},
			},
			{
				["name"] = "Field Marshal's Thunderfist",
				["setID"] = 2097,
				["classMask"] = 64,
				["itemLevel"] = 65,
				["side"] = 1,
				["loot"] = {{274199}, {274198}, {274204}, {274202}, {274205}, {274203}},
			},
			{
				["name"] = "Field Marshal's Regalia",
				["setID"] = 388,
				["classMask"] = 128,
				["itemLevel"] = 65,
				["side"] = 1,
				["loot"] = {{272752}, {272749}, {272746}, {272751}, {272753}, {272750}},
			},
			{
				["name"] = "Field Marshal's Threads",
				["setID"] = 392,
				["classMask"] = 256,
				["itemLevel"] = 65,
				["side"] = 1,
				["loot"] = {{272805}, {272808}, {272807}, {272803}, {272804}, {272802}},
			},
			{
				["name"] = "Field Marshal's Sanctuary",
				["setID"] = 397,
				["classMask"] = 1024,
				["itemLevel"] = 65,
				["side"] = 1,
				["loot"] = {{272757}, {272768}, {272759}, {272761}, {272758}, {272760}},
			},
			{
				["name"] = "Field Marshal's Refuge",
				["setID"] = 2077,
				["classMask"] = 1024,
				["itemLevel"] = 65,
				["side"] = 1,
				["loot"] = {{273399}, {273404}, {273401}, {273403}, {273400}, {273402}},
			},
			{
				["name"] = "Field Marshal's Wildhide",
				["setID"] = 2078,
				["classMask"] = 1024,
				["itemLevel"] = 65,
				["side"] = 1,
				["loot"] = {{273391}, {273396}, {273393}, {273395}, {273392}, {273394}},
			},
			{
				["name"] = "Warlord's Battlegear",
				["setID"] = 383,
				["classMask"] = 1,
				["itemLevel"] = 65,
				["side"] = 2,
				["loot"] = {{272513}, {272510}, {272508}, {272506}, {272509}, {272507}},
			},
			{
				["name"] = "Warlord's Aegis",
				["setID"] = 2083,
				["classMask"] = 2,
				["itemLevel"] = 65,
				["side"] = 2,
				["loot"] = {{274250}, {274251}, {274254}, {274252}, {274255}, {274253}},
			},
			{
				["name"] = "Warlord's Vindication",
				["setID"] = 2085,
				["classMask"] = 2,
				["itemLevel"] = 65,
				["side"] = 2,
				["loot"] = {{274236}, {274237}, {274240}, {274238}, {274241}, {274239}},
			},
			{
				["name"] = "Warlord's Pursuit",
				["setID"] = 396,
				["classMask"] = 4,
				["itemLevel"] = 65,
				["side"] = 2,
				["loot"] = {{272536}, {272534}, {272532}, {272530}, {272533}, {272531}},
			},
			{
				["name"] = "Warlord's Vestments",
				["setID"] = 393,
				["classMask"] = 8,
				["itemLevel"] = 65,
				["side"] = 2,
				["loot"] = {{272525}, {272523}, {272529}, {272528}, {272527}, {272526}},
			},
			{
				["name"] = "Warlord's Raiment",
				["setID"] = 390,
				["classMask"] = 16,
				["itemLevel"] = 65,
				["side"] = 2,
				["loot"] = {{272576}, {272572}, {272570}, {272577}, {272574}, {272575}},
			},
			{
				["name"] = "Warlord's Investiture",
				["setID"] = 2073,
				["classMask"] = 16,
				["itemLevel"] = 65,
				["side"] = 2,
				["loot"] = {{273435}, {273431}, {273429}, {273436}, {273433}, {273434}},
			},
			{
				["name"] = "Warlord's Earthshaker",
				["setID"] = 386,
				["classMask"] = 64,
				["itemLevel"] = 65,
				["side"] = 2,
				["loot"] = {{272539}, {272538}, {272544}, {272542}, {272545}, {272543}},
			},
			{
				["name"] = "Warlord's Wartide",
				["setID"] = 2091,
				["classMask"] = 64,
				["itemLevel"] = 65,
				["side"] = 2,
				["loot"] = {{273345}, {273344}, {273350}, {273348}, {273351}, {273349}},
			},
			{
				["name"] = "Warlord's Thunderfist",
				["setID"] = 2095,
				["classMask"] = 64,
				["itemLevel"] = 65,
				["side"] = 2,
				["loot"] = {{273337}, {273336}, {273342}, {273340}, {273343}, {273341}},
			},
			{
				["name"] = "Warlord's Regalia",
				["setID"] = 387,
				["classMask"] = 128,
				["itemLevel"] = 65,
				["side"] = 2,
				["loot"] = {{272500}, {272505}, {272504}, {272499}, {272501}, {272498}},
			},
			{
				["name"] = "Warlord's Threads",
				["setID"] = 391,
				["classMask"] = 256,
				["itemLevel"] = 65,
				["side"] = 2,
				["loot"] = {{272560}, {272556}, {272554}, {272561}, {272558}, {272559}},
			},
			{
				["name"] = "Warlord's Sanctuary",
				["setID"] = 398,
				["classMask"] = 1024,
				["itemLevel"] = 65,
				["side"] = 2,
				["loot"] = {{272520}, {272519}, {272517}, {272514}, {272516}, {272515}},
			},
			{
				["name"] = "Warlord's Refuge",
				["setID"] = 2076,
				["classMask"] = 1024,
				["itemLevel"] = 65,
				["side"] = 2,
				["loot"] = {{273419}, {273418}, {273416}, {273413}, {273415}, {273414}},
			},
			{
				["name"] = "Warlord's Wildhide",
				["setID"] = 2079,
				["classMask"] = 1024,
				["itemLevel"] = 65,
				["side"] = 2,
				["loot"] = {{273411}, {273410}, {273408}, {273405}, {273407}, {273406}},
			},
		},
	},
	{
		["id"] = 950005,
		["name"] = "Forever Sets",
		["type"] = "sets",
		["vendor"] = true,
		["forever"] = true,
		["category"] = "other",
		["order"] = 20,
		["maxLevel"] = 60,
		["bosses"] = {
			{
				["name"] = "Blessed Plate",
				["setID"] = 1968,
				["itemLevel"] = 61,
				["loot"] = {{250594}, {250593}, {250592}, {250591}, {250590}, {250588}, {250587}, {250586}},
			},
			{
				["name"] = "Stormcloth Regalia",
				["setID"] = 1972,
				["itemLevel"] = 50,
				["loot"] = {{10010}, {10011}, {10020}, {10032}, {10038}, {10039}},
			},
			{
				["name"] = "Teachings of the Furbolgs",
				["setID"] = 2071,
				["itemLevel"] = 62,
				["loot"] = {{21326}, {268873}},
			},
			{
				["name"] = "Rider of the Plaguelands",
				["setID"] = 2130,
				["itemLevel"] = 62,
				["loot"] = {{284102}, {284101}, {284100}},
			},
			{
				["name"] = "Partners in Crime",
				["setID"] = 2131,
				["itemLevel"] = 70,
				["loot"] = {{284715}, {284716}},
			},
			{
				["name"] = "Blessing of Kalimdor",
				["setID"] = 2132,
				["itemLevel"] = 25,
				["loot"] = {{285331}, {285330}, {285329}},
			},
		},
	},
	{
		["id"] = 950006,
		["name"] = "Tier 1",
		["type"] = "sets",
		["vendor"] = true,
		["forever"] = true,
		["category"] = "tier",
		["order"] = 1,
		["maxLevel"] = 60,
		["labelKey"] = "LID_SETTAG_TIER",
		["labelArg"] = "1",
		["loadingInstance"] = 2981,
		["bosses"] = {
			{
				["name"] = "Battlegear of Glory",
				["setID"] = 2102,
				["classMask"] = 1,
				["itemLevel"] = 65,
				["loot"] = {{280904}, {280903}, {280902}, {280899}, {280901}, {280900}},
			},
			{
				["name"] = "Battleplate of Glory",
				["setID"] = 2103,
				["classMask"] = 1,
				["itemLevel"] = 65,
				["loot"] = {{280910}, {280909}, {280908}, {280905}, {280907}, {280906}},
			},
			{
				["name"] = "Justice Battlegear",
				["setID"] = 2106,
				["classMask"] = 2,
				["itemLevel"] = 65,
				["loot"] = {{280930}, {280929}, {280928}, {280925}, {280927}, {280926}},
			},
			{
				["name"] = "Justice Armor",
				["setID"] = 2107,
				["classMask"] = 2,
				["itemLevel"] = 65,
				["loot"] = {{280936}, {280935}, {280934}, {280931}, {280933}, {280932}},
			},
			{
				["name"] = "Justice Battleplate",
				["setID"] = 2108,
				["classMask"] = 2,
				["itemLevel"] = 65,
				["loot"] = {{280937}, {280942}, {280941}, {280938}, {280940}, {280939}},
			},
			{
				["name"] = "Wildstalker Armor",
				["setID"] = 2101,
				["classMask"] = 4,
				["itemLevel"] = 65,
				["loot"] = {{280898}, {280897}, {280896}, {280893}, {280895}, {280894}},
			},
			{
				["name"] = "Grimstitch Armor",
				["setID"] = 2099,
				["classMask"] = 8,
				["itemLevel"] = 65,
				["loot"] = {{280877}, {280876}, {280879}, {280875}, {280872}, {280878}},
			},
			{
				["name"] = "Vestments of Conviction",
				["setID"] = 2104,
				["classMask"] = 16,
				["itemLevel"] = 65,
				["loot"] = {{280918}, {280917}, {280912}, {280913}, {280915}, {280914}},
			},
			{
				["name"] = "Raiments of Conviction",
				["setID"] = 2105,
				["classMask"] = 16,
				["itemLevel"] = 65,
				["loot"] = {{280924}, {280923}, {280919}, {280920}, {280922}, {280921}},
			},
			{
				["name"] = "The Spiritcaller",
				["setID"] = 2109,
				["classMask"] = 64,
				["itemLevel"] = 65,
				["loot"] = {{280951}, {280944}, {280950}, {280949}, {280947}, {280945}},
			},
			{
				["name"] = "The Spiritcaller's Rage",
				["setID"] = 2110,
				["classMask"] = 64,
				["itemLevel"] = 65,
				["loot"] = {{280957}, {280956}, {280955}, {280952}, {280954}, {280953}},
			},
			{
				["name"] = "The Spiritcaller's Storm",
				["setID"] = 2111,
				["classMask"] = 64,
				["itemLevel"] = 65,
				["loot"] = {{280963}, {280962}, {280961}, {280958}, {280960}, {280959}},
			},
			{
				["name"] = "Manaflare Regalia",
				["setID"] = 2098,
				["classMask"] = 128,
				["itemLevel"] = 65,
				["loot"] = {{280455}, {280454}, {280450}, {280451}, {280453}, {280452}},
			},
			{
				["name"] = "Demonheart Raiment",
				["setID"] = 2100,
				["classMask"] = 256,
				["itemLevel"] = 65,
				["loot"] = {{280887}, {280882}, {280883}, {280888}, {280886}, {280889}},
			},
			{
				["name"] = "Grovekeeper Raiment",
				["setID"] = 2112,
				["classMask"] = 1024,
				["itemLevel"] = 65,
				["loot"] = {{280977}, {280976}, {280974}, {280965}, {280971}, {280967}},
			},
			{
				["name"] = "Grovekeeper Rage",
				["setID"] = 2113,
				["classMask"] = 1024,
				["itemLevel"] = 65,
				["loot"] = {{280986}, {280987}, {280988}, {280991}, {280989}, {280990}},
			},
			{
				["name"] = "Grovekeeper Eclipse",
				["setID"] = 2114,
				["classMask"] = 1024,
				["itemLevel"] = 65,
				["loot"] = {{280998}, {280999}, {281000}, {281003}, {281001}, {281002}},
			},
			{
				["name"] = "Grovekeeper Ferocity",
				["setID"] = 2115,
				["classMask"] = 1024,
				["itemLevel"] = 65,
				["loot"] = {{280992}, {280993}, {280994}, {280997}, {280995}, {280996}},
			},
		},
	},
}) do
	tinsert(AzerothCompendium.VENDORS, inst)
end

AzerothCompendium.SETQUESTS[950001] = {8905, 8906, 8907, 8908, 8909, 8910, 8911, 8912, 8913, 8914, 8915, 8916, 8917, 8918, 8919, 8920, 8926, 8927, 8931, 8932, 8933, 8934, 8935, 8936, 8937, 8938, 8939, 8940, 8941, 8942, 8943, 8944, 8951, 8952, 8953, 8954, 8955, 8956, 8957, 8958, 8959, 8999, 9000, 9001, 9002, 9003, 9004, 9005, 9006, 9007, 9008, 9009, 9010, 9011, 9012, 9013, 9014, 9016, 9017, 9018, 9019, 9020, 9021, 9022}

AzerothCompendium.SETITEMQUESTS[21326] = {8481}
AzerothCompendium.SETITEMQUESTS[226772] = {8926, 8927}
AzerothCompendium.SETITEMQUESTS[226773] = {8999, 9007}
AzerothCompendium.SETITEMQUESTS[226774] = {8951, 9016}
AzerothCompendium.SETITEMQUESTS[226775] = {8905, 8913}
AzerothCompendium.SETITEMQUESTS[226776] = {8999, 9007}
AzerothCompendium.SETITEMQUESTS[226777] = {8926, 8927}
AzerothCompendium.SETITEMQUESTS[226778] = {8951, 9016}
AzerothCompendium.SETITEMQUESTS[226779] = {8951, 9016}
AzerothCompendium.SETITEMQUESTS[226780] = {8926, 8927}
AzerothCompendium.SETITEMQUESTS[226781] = {8951, 9016}
AzerothCompendium.SETITEMQUESTS[226782] = {8905, 8913}
AzerothCompendium.SETITEMQUESTS[226783] = {8999, 9007}
AzerothCompendium.SETITEMQUESTS[226784] = {8926, 8927}
AzerothCompendium.SETITEMQUESTS[226785] = {8951, 9016}
AzerothCompendium.SETITEMQUESTS[226786] = {8999, 9007}
AzerothCompendium.SETITEMQUESTS[226787] = {8951, 9016}
AzerothCompendium.SETITEMQUESTS[226788] = {8905, 8913}
AzerothCompendium.SETITEMQUESTS[226789] = {8926, 8927}
AzerothCompendium.SETITEMQUESTS[226790] = {8951, 9016}
AzerothCompendium.SETITEMQUESTS[226791] = {8951, 9016}
AzerothCompendium.SETITEMQUESTS[226792] = {8999, 9007}
AzerothCompendium.SETITEMQUESTS[226793] = {8926, 8927}
AzerothCompendium.SETITEMQUESTS[226794] = {8951, 9016}
AzerothCompendium.SETITEMQUESTS[226795] = {8999, 9007}
AzerothCompendium.SETITEMQUESTS[226796] = {8905, 8913}
AzerothCompendium.SETITEMQUESTS[226797] = {8926, 8927}
AzerothCompendium.SETITEMQUESTS[226798] = {8951, 9016}
AzerothCompendium.SETITEMQUESTS[226799] = {8951, 9016}
AzerothCompendium.SETITEMQUESTS[226801] = {8999, 9007}
AzerothCompendium.SETITEMQUESTS[226802] = {8926, 8927}
AzerothCompendium.SETITEMQUESTS[226803] = {8951, 9016}
AzerothCompendium.SETITEMQUESTS[226804] = {8999, 9007}
AzerothCompendium.SETITEMQUESTS[226825] = {9004, 9010}
AzerothCompendium.SETITEMQUESTS[226826] = {8956, 9020}
AzerothCompendium.SETITEMQUESTS[226827] = {8956, 9020}
AzerothCompendium.SETITEMQUESTS[226828] = {8935, 8941}
AzerothCompendium.SETITEMQUESTS[226829] = {9004, 9010}
AzerothCompendium.SETITEMQUESTS[226830] = {8910, 8917}
AzerothCompendium.SETITEMQUESTS[226831] = {8956, 9020}
AzerothCompendium.SETITEMQUESTS[226832] = {8935, 8941}
AzerothCompendium.SETITEMQUESTS[226857] = {8959, 9022}
AzerothCompendium.SETITEMQUESTS[226858] = {8959, 9022}
AzerothCompendium.SETITEMQUESTS[226859] = {8959, 9022}
AzerothCompendium.SETITEMQUESTS[226860] = {9006, 9013}
AzerothCompendium.SETITEMQUESTS[226861] = {8937, 8944}
AzerothCompendium.SETITEMQUESTS[226862] = {9006, 9013}
AzerothCompendium.SETITEMQUESTS[226863] = {8912, 8920}
AzerothCompendium.SETITEMQUESTS[226864] = {8937, 8944}
AzerothCompendium.SETITEMQUESTS[226865] = {8912, 8920}
AzerothCompendium.SETITEMQUESTS[226866] = {8937, 8944}
AzerothCompendium.SETITEMQUESTS[226867] = {8959, 9022}
AzerothCompendium.SETITEMQUESTS[226868] = {8959, 9022}
AzerothCompendium.SETITEMQUESTS[226869] = {9006, 9013}
AzerothCompendium.SETITEMQUESTS[226870] = {8937, 8944}
AzerothCompendium.SETITEMQUESTS[226871] = {8959, 9022}
AzerothCompendium.SETITEMQUESTS[226872] = {9006, 9013}
AzerothCompendium.SETITEMQUESTS[226881] = {8952, 9017}
AzerothCompendium.SETITEMQUESTS[226882] = {8952, 9017}
AzerothCompendium.SETITEMQUESTS[226883] = {8931, 8938}
AzerothCompendium.SETITEMQUESTS[226884] = {8952, 9017}
AzerothCompendium.SETITEMQUESTS[226885] = {8906, 8914}
AzerothCompendium.SETITEMQUESTS[226886] = {9000, 9008}
AzerothCompendium.SETITEMQUESTS[226887] = {9000, 9008}
AzerothCompendium.SETITEMQUESTS[226888] = {8931, 8938}
AzerothCompendium.SETITEMQUESTS[226905] = {8936, 8943}
AzerothCompendium.SETITEMQUESTS[226906] = {9005, 9012}
AzerothCompendium.SETITEMQUESTS[226907] = {8911, 8919}
AzerothCompendium.SETITEMQUESTS[226908] = {8958, 9021}
AzerothCompendium.SETITEMQUESTS[226909] = {9005, 9012}
AzerothCompendium.SETITEMQUESTS[226910] = {8958, 9021}
AzerothCompendium.SETITEMQUESTS[226911] = {8936, 8943}
AzerothCompendium.SETITEMQUESTS[226912] = {8958, 9021}
AzerothCompendium.SETITEMQUESTS[226929] = {8907, 8915}
AzerothCompendium.SETITEMQUESTS[226930] = {8932, 8939}
AzerothCompendium.SETITEMQUESTS[226931] = {8953, 9018}
AzerothCompendium.SETITEMQUESTS[226932] = {9001, 9014}
AzerothCompendium.SETITEMQUESTS[226933] = {8953, 9018}
AzerothCompendium.SETITEMQUESTS[226934] = {8932, 8939}
AzerothCompendium.SETITEMQUESTS[226935] = {9001, 9014}
AzerothCompendium.SETITEMQUESTS[226936] = {8953, 9018}
AzerothCompendium.SETITEMQUESTS[226945] = {9003, 9009}
AzerothCompendium.SETITEMQUESTS[226946] = {8955, 9019}
AzerothCompendium.SETITEMQUESTS[226947] = {9003, 9009}
AzerothCompendium.SETITEMQUESTS[226948] = {8934, 8940}
AzerothCompendium.SETITEMQUESTS[226949] = {8909, 8916}
AzerothCompendium.SETITEMQUESTS[226950] = {8934, 8940}
AzerothCompendium.SETITEMQUESTS[226951] = {8955, 9019}
AzerothCompendium.SETITEMQUESTS[226952] = {8955, 9019}
AzerothCompendium.SETITEMQUESTS[226953] = {8909, 8916}
AzerothCompendium.SETITEMQUESTS[226954] = {8934, 8940}
AzerothCompendium.SETITEMQUESTS[226955] = {8955, 9019}
AzerothCompendium.SETITEMQUESTS[226956] = {8955, 9019}
AzerothCompendium.SETITEMQUESTS[226957] = {9003, 9009}
AzerothCompendium.SETITEMQUESTS[226958] = {8934, 8940}
AzerothCompendium.SETITEMQUESTS[226959] = {8955, 9019}
AzerothCompendium.SETITEMQUESTS[226960] = {9003, 9009}
AzerothCompendium.SETITEMQUESTS[226969] = {8954}
AzerothCompendium.SETITEMQUESTS[226970] = {8908}
AzerothCompendium.SETITEMQUESTS[226971] = {8933}
AzerothCompendium.SETITEMQUESTS[226972] = {8954}
AzerothCompendium.SETITEMQUESTS[226973] = {9002}
AzerothCompendium.SETITEMQUESTS[226974] = {8954}
AzerothCompendium.SETITEMQUESTS[226975] = {8933}
AzerothCompendium.SETITEMQUESTS[226976] = {9002}
AzerothCompendium.SETITEMQUESTS[226977] = {8908}
AzerothCompendium.SETITEMQUESTS[226978] = {8933}
AzerothCompendium.SETITEMQUESTS[226979] = {8954}
AzerothCompendium.SETITEMQUESTS[226980] = {8954}
AzerothCompendium.SETITEMQUESTS[226981] = {9002}
AzerothCompendium.SETITEMQUESTS[226982] = {8933}
AzerothCompendium.SETITEMQUESTS[226983] = {8954}
AzerothCompendium.SETITEMQUESTS[226984] = {9002}
AzerothCompendium.SETITEMQUESTS[226985] = {8908}
AzerothCompendium.SETITEMQUESTS[226986] = {8933}
AzerothCompendium.SETITEMQUESTS[226987] = {8954}
AzerothCompendium.SETITEMQUESTS[226988] = {8954}
AzerothCompendium.SETITEMQUESTS[226989] = {9002}
AzerothCompendium.SETITEMQUESTS[226990] = {8933}
AzerothCompendium.SETITEMQUESTS[226991] = {8954}
AzerothCompendium.SETITEMQUESTS[226992] = {9002}
AzerothCompendium.SETITEMQUESTS[227001] = {8918}
AzerothCompendium.SETITEMQUESTS[227002] = {9011}
AzerothCompendium.SETITEMQUESTS[227003] = {8957}
AzerothCompendium.SETITEMQUESTS[227004] = {9011}
AzerothCompendium.SETITEMQUESTS[227005] = {8957}
AzerothCompendium.SETITEMQUESTS[227006] = {8942}
AzerothCompendium.SETITEMQUESTS[227007] = {8957}
AzerothCompendium.SETITEMQUESTS[227008] = {8942}
AzerothCompendium.SETITEMQUESTS[227009] = {8918}
AzerothCompendium.SETITEMQUESTS[227010] = {8942}
AzerothCompendium.SETITEMQUESTS[227011] = {8957}
AzerothCompendium.SETITEMQUESTS[227012] = {8957}
AzerothCompendium.SETITEMQUESTS[227013] = {9011}
AzerothCompendium.SETITEMQUESTS[227014] = {8942}
AzerothCompendium.SETITEMQUESTS[227015] = {8957}
AzerothCompendium.SETITEMQUESTS[227016] = {9011}
AzerothCompendium.SETITEMQUESTS[227017] = {8918}
AzerothCompendium.SETITEMQUESTS[227018] = {8942}
AzerothCompendium.SETITEMQUESTS[227019] = {8957}
AzerothCompendium.SETITEMQUESTS[227020] = {8957}
AzerothCompendium.SETITEMQUESTS[227021] = {9011}
AzerothCompendium.SETITEMQUESTS[227022] = {8942}
AzerothCompendium.SETITEMQUESTS[227023] = {8957}
AzerothCompendium.SETITEMQUESTS[227024] = {9011}

AzerothCompendium.QUESTCLASSES[8905] = AzerothCompendium.QUESTCLASSES[8905] or 1024
AzerothCompendium.QUESTCLASSES[8906] = AzerothCompendium.QUESTCLASSES[8906] or 4
AzerothCompendium.QUESTCLASSES[8907] = AzerothCompendium.QUESTCLASSES[8907] or 128
AzerothCompendium.QUESTCLASSES[8908] = AzerothCompendium.QUESTCLASSES[8908] or 2
AzerothCompendium.QUESTCLASSES[8909] = AzerothCompendium.QUESTCLASSES[8909] or 16
AzerothCompendium.QUESTCLASSES[8910] = AzerothCompendium.QUESTCLASSES[8910] or 8
AzerothCompendium.QUESTCLASSES[8911] = AzerothCompendium.QUESTCLASSES[8911] or 256
AzerothCompendium.QUESTCLASSES[8912] = AzerothCompendium.QUESTCLASSES[8912] or 1
AzerothCompendium.QUESTCLASSES[8913] = AzerothCompendium.QUESTCLASSES[8913] or 1024
AzerothCompendium.QUESTCLASSES[8914] = AzerothCompendium.QUESTCLASSES[8914] or 4
AzerothCompendium.QUESTCLASSES[8915] = AzerothCompendium.QUESTCLASSES[8915] or 128
AzerothCompendium.QUESTCLASSES[8916] = AzerothCompendium.QUESTCLASSES[8916] or 16
AzerothCompendium.QUESTCLASSES[8917] = AzerothCompendium.QUESTCLASSES[8917] or 8
AzerothCompendium.QUESTCLASSES[8918] = AzerothCompendium.QUESTCLASSES[8918] or 64
AzerothCompendium.QUESTCLASSES[8919] = AzerothCompendium.QUESTCLASSES[8919] or 256
AzerothCompendium.QUESTCLASSES[8920] = AzerothCompendium.QUESTCLASSES[8920] or 1
AzerothCompendium.QUESTCLASSES[8926] = AzerothCompendium.QUESTCLASSES[8926] or 1024
AzerothCompendium.QUESTCLASSES[8927] = AzerothCompendium.QUESTCLASSES[8927] or 1024
AzerothCompendium.QUESTCLASSES[8931] = AzerothCompendium.QUESTCLASSES[8931] or 4
AzerothCompendium.QUESTCLASSES[8932] = AzerothCompendium.QUESTCLASSES[8932] or 128
AzerothCompendium.QUESTCLASSES[8933] = AzerothCompendium.QUESTCLASSES[8933] or 2
AzerothCompendium.QUESTCLASSES[8934] = AzerothCompendium.QUESTCLASSES[8934] or 16
AzerothCompendium.QUESTCLASSES[8935] = AzerothCompendium.QUESTCLASSES[8935] or 8
AzerothCompendium.QUESTCLASSES[8936] = AzerothCompendium.QUESTCLASSES[8936] or 256
AzerothCompendium.QUESTCLASSES[8937] = AzerothCompendium.QUESTCLASSES[8937] or 1
AzerothCompendium.QUESTCLASSES[8938] = AzerothCompendium.QUESTCLASSES[8938] or 4
AzerothCompendium.QUESTCLASSES[8939] = AzerothCompendium.QUESTCLASSES[8939] or 128
AzerothCompendium.QUESTCLASSES[8940] = AzerothCompendium.QUESTCLASSES[8940] or 16
AzerothCompendium.QUESTCLASSES[8941] = AzerothCompendium.QUESTCLASSES[8941] or 8
AzerothCompendium.QUESTCLASSES[8942] = AzerothCompendium.QUESTCLASSES[8942] or 64
AzerothCompendium.QUESTCLASSES[8943] = AzerothCompendium.QUESTCLASSES[8943] or 256
AzerothCompendium.QUESTCLASSES[8944] = AzerothCompendium.QUESTCLASSES[8944] or 1
AzerothCompendium.QUESTCLASSES[8951] = AzerothCompendium.QUESTCLASSES[8951] or 1024
AzerothCompendium.QUESTCLASSES[8952] = AzerothCompendium.QUESTCLASSES[8952] or 4
AzerothCompendium.QUESTCLASSES[8953] = AzerothCompendium.QUESTCLASSES[8953] or 128
AzerothCompendium.QUESTCLASSES[8954] = AzerothCompendium.QUESTCLASSES[8954] or 2
AzerothCompendium.QUESTCLASSES[8955] = AzerothCompendium.QUESTCLASSES[8955] or 16
AzerothCompendium.QUESTCLASSES[8956] = AzerothCompendium.QUESTCLASSES[8956] or 8
AzerothCompendium.QUESTCLASSES[8957] = AzerothCompendium.QUESTCLASSES[8957] or 64
AzerothCompendium.QUESTCLASSES[8958] = AzerothCompendium.QUESTCLASSES[8958] or 256
AzerothCompendium.QUESTCLASSES[8959] = AzerothCompendium.QUESTCLASSES[8959] or 1
AzerothCompendium.QUESTCLASSES[8999] = AzerothCompendium.QUESTCLASSES[8999] or 1024
AzerothCompendium.QUESTCLASSES[9000] = AzerothCompendium.QUESTCLASSES[9000] or 4
AzerothCompendium.QUESTCLASSES[9001] = AzerothCompendium.QUESTCLASSES[9001] or 128
AzerothCompendium.QUESTCLASSES[9002] = AzerothCompendium.QUESTCLASSES[9002] or 2
AzerothCompendium.QUESTCLASSES[9003] = AzerothCompendium.QUESTCLASSES[9003] or 16
AzerothCompendium.QUESTCLASSES[9004] = AzerothCompendium.QUESTCLASSES[9004] or 8
AzerothCompendium.QUESTCLASSES[9005] = AzerothCompendium.QUESTCLASSES[9005] or 256
AzerothCompendium.QUESTCLASSES[9006] = AzerothCompendium.QUESTCLASSES[9006] or 1
AzerothCompendium.QUESTCLASSES[9007] = AzerothCompendium.QUESTCLASSES[9007] or 1024
AzerothCompendium.QUESTCLASSES[9008] = AzerothCompendium.QUESTCLASSES[9008] or 4
AzerothCompendium.QUESTCLASSES[9009] = AzerothCompendium.QUESTCLASSES[9009] or 16
AzerothCompendium.QUESTCLASSES[9010] = AzerothCompendium.QUESTCLASSES[9010] or 8
AzerothCompendium.QUESTCLASSES[9011] = AzerothCompendium.QUESTCLASSES[9011] or 64
AzerothCompendium.QUESTCLASSES[9012] = AzerothCompendium.QUESTCLASSES[9012] or 256
AzerothCompendium.QUESTCLASSES[9013] = AzerothCompendium.QUESTCLASSES[9013] or 1
AzerothCompendium.QUESTCLASSES[9014] = AzerothCompendium.QUESTCLASSES[9014] or 128
AzerothCompendium.QUESTCLASSES[9016] = AzerothCompendium.QUESTCLASSES[9016] or 1024
AzerothCompendium.QUESTCLASSES[9017] = AzerothCompendium.QUESTCLASSES[9017] or 4
AzerothCompendium.QUESTCLASSES[9018] = AzerothCompendium.QUESTCLASSES[9018] or 128
AzerothCompendium.QUESTCLASSES[9019] = AzerothCompendium.QUESTCLASSES[9019] or 16
AzerothCompendium.QUESTCLASSES[9020] = AzerothCompendium.QUESTCLASSES[9020] or 8
AzerothCompendium.QUESTCLASSES[9021] = AzerothCompendium.QUESTCLASSES[9021] or 256
AzerothCompendium.QUESTCLASSES[9022] = AzerothCompendium.QUESTCLASSES[9022] or 1

AzerothCompendium.SETTOKENS = AzerothCompendium.SETTOKENS or {}
for id, info in pairs({
	[279024] = {950006, "CHEST", 1156},
	[279025] = {950006, "CHEST", 26},
	[279026] = {950006, "CHEST", 321},
	[279028] = {950006, "SHOULDER", 1156},
	[279029] = {950006, "SHOULDER", 26},
	[279030] = {950006, "SHOULDER", 321},
	[279031] = {950006, "HEAD", 1156},
	[279032] = {950006, "HEAD", 26},
	[279033] = {950006, "HEAD", 321},
	[279034] = {950006, "HAND", 1156},
	[279035] = {950006, "HAND", 26},
	[279036] = {950006, "HAND", 321},
	[279037] = {950006, "LEGS", 1156},
	[279038] = {950006, "LEGS", 26},
	[279039] = {950006, "LEGS", 321},
	[279040] = {950006, "FEET", 1156},
	[279041] = {950006, "FEET", 26},
	[279042] = {950006, "FEET", 321},
}) do
	AzerothCompendium.SETTOKENS[id] = info
end
