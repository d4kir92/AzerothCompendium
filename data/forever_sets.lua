local _, AzerothCompendium = ...

AzerothCompendium.VENDORS = AzerothCompendium.VENDORS or {}
AzerothCompendium.SETQUESTS = AzerothCompendium.SETQUESTS or {}
AzerothCompendium.SETITEMQUESTS = AzerothCompendium.SETITEMQUESTS or {}
AzerothCompendium.QUESTCLASSES = AzerothCompendium.QUESTCLASSES or {}

for _, inst in ipairs({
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
				["name"] = "Battlegear of Heroism",
				["setID"] = 1778,
				["classMask"] = 1,
				["itemLevel"] = 66,
				["loot"] = {{226879}, {226880}, {226878}, {226877}, {226876}, {226875}, {226874}, {226873}},
			},
			{
				["name"] = "Soulforge Armor",
				["setID"] = 1673,
				["classMask"] = 2,
				["itemLevel"] = 66,
				["loot"] = {{226999}, {227000}, {226998}, {226997}, {226996}, {226995}, {226994}, {226993}},
			},
			{
				["name"] = "Beastmaster Armor",
				["setID"] = 1669,
				["classMask"] = 4,
				["itemLevel"] = 66,
				["loot"] = {{226903}, {226904}, {226902}, {226901}, {226900}, {226899}, {226898}, {226897}},
			},
			{
				["name"] = "Darkmantle Armor",
				["setID"] = 1676,
				["classMask"] = 8,
				["itemLevel"] = 66,
				["loot"] = {{226851}, {226852}, {226850}, {226849}, {226848}, {226847}, {226846}, {226845}},
			},
			{
				["name"] = "Vestments of the Virtuous",
				["setID"] = 1675,
				["classMask"] = 16,
				["itemLevel"] = 66,
				["loot"] = {{226967}, {226968}, {226966}, {226965}, {226964}, {226963}, {226961}, {226962}},
			},
			{
				["name"] = "The Five Thunders",
				["setID"] = 1679,
				["classMask"] = 64,
				["itemLevel"] = 66,
				["loot"] = {{227039}, {227040}, {227038}, {227037}, {227036}, {227035}, {227034}, {227033}},
			},
			{
				["name"] = "Sorcerer's Regalia",
				["setID"] = 1671,
				["classMask"] = 128,
				["itemLevel"] = 66,
				["loot"] = {{226943}, {226944}, {226942}, {226941}, {226940}, {226939}, {226938}, {226937}},
			},
			{
				["name"] = "Deathmist Raiment",
				["setID"] = 1681,
				["classMask"] = 256,
				["itemLevel"] = 66,
				["loot"] = {{226927}, {226928}, {226926}, {226925}, {226924}, {226923}, {226922}, {226921}},
			},
			{
				["name"] = "Feralheart Raiment",
				["setID"] = 1667,
				["classMask"] = 1024,
				["itemLevel"] = 66,
				["loot"] = {{226821}, {226822}, {226820}, {226819}, {226818}, {226817}, {226816}, {226815}},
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
				["loot"] = {{272708}, {272704}, {272728}, {272726}},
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
				["loot"] = {{272478}, {272477}, {272481}, {272479}},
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
				["loot"] = {{272495}, {272496}, {272492}, {272490}},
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
				["loot"] = {{272643}, {272549}, {272630}, {272552}},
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
				["loot"] = {{272763}, {272755}, {272765}, {272762}},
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
				["loot"] = {{272513}, {272510}, {272508}, {272506}},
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
				["loot"] = {{272536}, {272534}, {272532}, {272530}},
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
}) do
	tinsert(AzerothCompendium.VENDORS, inst)
end

AzerothCompendium.SETQUESTS[950001] = {8905, 8906, 8907, 8908, 8909, 8910, 8911, 8912, 8913, 8914, 8915, 8916, 8917, 8918, 8919, 8920, 8926, 8927, 8931, 8932, 8933, 8934, 8935, 8936, 8937, 8938, 8939, 8940, 8941, 8942, 8943, 8944, 8951, 8952, 8953, 8954, 8955, 8956, 8957, 8958, 8959, 8999, 9000, 9001, 9002, 9003, 9004, 9005, 9006, 9007, 9008, 9009, 9010, 9011, 9012, 9013, 9014, 9016, 9017, 9018, 9019, 9020, 9021, 9022}

AzerothCompendium.SETITEMQUESTS[21326] = {8481}
AzerothCompendium.SETITEMQUESTS[226815] = {8905, 8913}
AzerothCompendium.SETITEMQUESTS[226816] = {8926, 8927}
AzerothCompendium.SETITEMQUESTS[226817] = {8951, 9016}
AzerothCompendium.SETITEMQUESTS[226818] = {8951, 9016}
AzerothCompendium.SETITEMQUESTS[226819] = {8999, 9007}
AzerothCompendium.SETITEMQUESTS[226820] = {8926, 8927}
AzerothCompendium.SETITEMQUESTS[226821] = {8951, 9016}
AzerothCompendium.SETITEMQUESTS[226822] = {8999, 9007}
AzerothCompendium.SETITEMQUESTS[226845] = {8910, 8917}
AzerothCompendium.SETITEMQUESTS[226846] = {8935, 8941}
AzerothCompendium.SETITEMQUESTS[226847] = {8956, 9020}
AzerothCompendium.SETITEMQUESTS[226848] = {8956, 9020}
AzerothCompendium.SETITEMQUESTS[226849] = {9004, 9010}
AzerothCompendium.SETITEMQUESTS[226850] = {8935, 8941}
AzerothCompendium.SETITEMQUESTS[226851] = {8956, 9020}
AzerothCompendium.SETITEMQUESTS[226852] = {9004, 9010}
AzerothCompendium.SETITEMQUESTS[226873] = {8912, 8920}
AzerothCompendium.SETITEMQUESTS[226874] = {8937, 8944}
AzerothCompendium.SETITEMQUESTS[226875] = {8959, 9022}
AzerothCompendium.SETITEMQUESTS[226876] = {8959, 9022}
AzerothCompendium.SETITEMQUESTS[226877] = {9006, 9013}
AzerothCompendium.SETITEMQUESTS[226878] = {8937, 8944}
AzerothCompendium.SETITEMQUESTS[226879] = {8959, 9022}
AzerothCompendium.SETITEMQUESTS[226880] = {9006, 9013}
AzerothCompendium.SETITEMQUESTS[226897] = {8906, 8914}
AzerothCompendium.SETITEMQUESTS[226898] = {8931, 8938}
AzerothCompendium.SETITEMQUESTS[226899] = {8952, 9017}
AzerothCompendium.SETITEMQUESTS[226900] = {8952, 9017}
AzerothCompendium.SETITEMQUESTS[226901] = {9000, 9008}
AzerothCompendium.SETITEMQUESTS[226902] = {8931, 8938}
AzerothCompendium.SETITEMQUESTS[226903] = {8952, 9017}
AzerothCompendium.SETITEMQUESTS[226904] = {9000, 9008}
AzerothCompendium.SETITEMQUESTS[226921] = {8911, 8919}
AzerothCompendium.SETITEMQUESTS[226922] = {8936, 8943}
AzerothCompendium.SETITEMQUESTS[226923] = {8958, 9021}
AzerothCompendium.SETITEMQUESTS[226924] = {8958, 9021}
AzerothCompendium.SETITEMQUESTS[226925] = {9005, 9012}
AzerothCompendium.SETITEMQUESTS[226926] = {8936, 8943}
AzerothCompendium.SETITEMQUESTS[226927] = {8958, 9021}
AzerothCompendium.SETITEMQUESTS[226928] = {9005, 9012}
AzerothCompendium.SETITEMQUESTS[226937] = {8907, 8915}
AzerothCompendium.SETITEMQUESTS[226938] = {8932, 8939}
AzerothCompendium.SETITEMQUESTS[226939] = {8953, 9018}
AzerothCompendium.SETITEMQUESTS[226940] = {8953, 9018}
AzerothCompendium.SETITEMQUESTS[226941] = {9001, 9014}
AzerothCompendium.SETITEMQUESTS[226942] = {8932, 8939}
AzerothCompendium.SETITEMQUESTS[226943] = {8953, 9018}
AzerothCompendium.SETITEMQUESTS[226944] = {9001, 9014}
AzerothCompendium.SETITEMQUESTS[226961] = {8909, 8916}
AzerothCompendium.SETITEMQUESTS[226962] = {8934, 8940}
AzerothCompendium.SETITEMQUESTS[226963] = {8955, 9019}
AzerothCompendium.SETITEMQUESTS[226964] = {8955, 9019}
AzerothCompendium.SETITEMQUESTS[226965] = {9003, 9009}
AzerothCompendium.SETITEMQUESTS[226966] = {8934, 8940}
AzerothCompendium.SETITEMQUESTS[226967] = {8955, 9019}
AzerothCompendium.SETITEMQUESTS[226968] = {9003, 9009}
AzerothCompendium.SETITEMQUESTS[226993] = {8908}
AzerothCompendium.SETITEMQUESTS[226994] = {8933}
AzerothCompendium.SETITEMQUESTS[226995] = {8954}
AzerothCompendium.SETITEMQUESTS[226996] = {8954}
AzerothCompendium.SETITEMQUESTS[226997] = {9002}
AzerothCompendium.SETITEMQUESTS[226998] = {8933}
AzerothCompendium.SETITEMQUESTS[226999] = {8954}
AzerothCompendium.SETITEMQUESTS[227000] = {9002}
AzerothCompendium.SETITEMQUESTS[227033] = {8918}
AzerothCompendium.SETITEMQUESTS[227034] = {8942}
AzerothCompendium.SETITEMQUESTS[227035] = {8957}
AzerothCompendium.SETITEMQUESTS[227036] = {8957}
AzerothCompendium.SETITEMQUESTS[227037] = {9011}
AzerothCompendium.SETITEMQUESTS[227038] = {8942}
AzerothCompendium.SETITEMQUESTS[227039] = {8957}
AzerothCompendium.SETITEMQUESTS[227040] = {9011}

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
