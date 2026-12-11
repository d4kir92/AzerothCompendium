local _, AzerothCompendium = ...
local MEDIA_PATH = "Interface\\AddOns\\AzerothCompendium\\media\\"
local ART_WIDTH = 1024
local ART_HEIGHT = 683
local FILE_SIZE = 1024
AzerothCompendium.INSTANCEMAPS = {}
local function AddMaps(id, levels)
    local maps = {}
    for i, level in ipairs(levels) do
        local mm = level[6]
        maps[i] = {
            ["id"] = level[4] or level[1],
            ["file"] = MEDIA_PATH .. level[1],
            ["name"] = level[2],
            ["width"] = mm ~= nil and mm.w or ART_WIDTH,
            ["height"] = mm ~= nil and mm.h or (level[3] or ART_HEIGHT),
            ["fileWidth"] = mm ~= nil and mm.w or FILE_SIZE,
            ["fileHeight"] = mm ~= nil and mm.h or FILE_SIZE,
            ["source"] = level[5],
            ["minimap"] = mm,
        }
    end

    AzerothCompendium.INSTANCEMAPS[id] = maps
end

AddMaps(16544, {{2959, "City of Dalaran", 684, nil, "Santiago Reyes - Atlas de Azeroth: Forever"}, {"2959_2", "Dalaran Sewers", 689, 2959002, "Santiago Reyes - Atlas de Azeroth: Forever"}})
AddMaps(16732, {{2998, nil, nil, nil, "Santiago Reyes - Atlas de Azeroth: Forever"}})
AddMaps(16611, {{2999, nil, nil, nil, "Santiago Reyes - Atlas de Azeroth: Forever"}})
AddMaps(16919, {{3065, nil, nil, nil, "Santiago Reyes - Atlas de Azeroth: Forever"}})
AddMaps(900001, {{900001, "The Drowned City", nil, nil, "Santiago Reyes - Atlas de Azeroth: Forever"}, {"900001_2", "Atal'Byzal", nil, 900001002, "Santiago Reyes - Atlas de Azeroth: Forever"}})
AddMaps(900002, {{900002, nil, nil, nil, "Santiago Reyes - Atlas de Azeroth: Forever"}})
AddMaps(900003, {{900003, "Main Unit", nil, nil, "Santiago Reyes - Atlas de Azeroth: Forever"}, {"900003_2", "Maximum Security Unit", nil, 900003002, "Santiago Reyes - Atlas de Azeroth: Forever"}})
AddMaps(900004, {{900004, "Blackmaw Grove", nil, nil, "Santiago Reyes - Atlas de Azeroth: Forever"}, {"900004_2", "Festering Grotto", nil, 900004002, "Santiago Reyes - Atlas de Azeroth: Forever"}, {"900004_3", "Depths of the Fallen Grove", nil, 900004003, "Santiago Reyes - Atlas de Azeroth: Forever"}, {"900004_4", "Depths of the Elders", nil, 900004004, "Santiago Reyes - Atlas de Azeroth: Forever"}, {"900004_5", "Depths of the Burrow", nil, 900004005, "Santiago Reyes - Atlas de Azeroth: Forever"}, {"900004_6", "Depths of Forbidden Magic", nil, 900004006, "Santiago Reyes - Atlas de Azeroth: Forever"}})
AddMaps(900005, {{900005, nil, nil, nil, "Santiago Reyes - Atlas de Azeroth: Forever"}})
AddMaps(2981, {
    {2981, "Hyjal Summit", nil, nil, nil, {["w"] = 1280, ["h"] = 1024, ["kind"] = "adt", ["tiles"] = "7268890:0:0:256:256:0,7268892:256:0:256:256:0,7268950:512:0:256:256:0,7268952:768:0:256:256:0,7268954:1024:0:256:256:0,7268898:0:256:256:256:0,7268900:256:256:256:256:0,7268956:512:256:256:256:0,7268958:768:256:256:256:0,7268960:1024:256:256:256:0,7268906:0:512:256:256:0,7268908:256:512:256:256:0,7268962:512:512:256:256:0,7268964:768:512:256:256:0,7268966:1024:512:256:256:0,7268914:0:768:256:256:0,7268916:256:768:256:256:0,7268968:512:768:256:256:0,7268970:768:768:256:256:0,7268972:1024:768:256:256:0"}},
    {"2981_3", "Hyjal Caverns", nil, 2981003, nil, {["w"] = 2752, ["h"] = 1230, ["kind"] = "adt", ["tiles"] = "8415710:0:768:256:256:0,8415714:256:768:256:256:0,8415717:512:768:256:256:0,8415719:768:768:256:256:0,8415721:1024:768:256:256:0,8415723:0:512:256:256:0,8415725:256:512:256:256:0,8415727:512:512:256:256:0,8415729:768:512:256:256:0,8415731:1024:512:256:256:0,8415733:0:256:256:256:0,8415735:256:256:256:256:0,8415737:512:256:256:256:0,8415739:768:256:256:256:0,8415741:1024:256:256:256:0,8415743:0:0:256:256:0,8415745:256:0:256:256:0,8415747:512:0:256:256:0,8415749:768:0:256:256:0,8415751:1024:0:256:256:0,8111052:1933:973:256:256:0,8415656:2189:973:256:256:0,8111054:1677:717:256:256:0,8111056:1933:717:256:256:0,8415667:2189:717:256:256:0,8415673:2445:717:256:256:0,8415676:1677:461:256:256:0,8415680:1933:461:256:256:0,8415684:2189:461:256:256:0,8415693:1677:205:256:256:0,8415698:1933:205:256:256:0,8415701:2189:205:256:256:0,8111042:2240:531:256:256:0,8111044:2496:531:256:256:0,8111046:2240:275:256:256:0,8111048:2496:275:256:256:0,8111122:1213:539:256:256:0,8111124:1469:539:256:256:0,8111132:1213:283:256:256:0,8111134:1469:283:256:256:0"}},
    {"2981_4", "Emerald Antechamber", nil, 2981004, nil, {["w"] = 843, ["h"] = 768, ["kind"] = "adt180", ["tiles"] = "8112652:512:0:256:256:0,8112657:256:0:256:256:0,8415383:0:0:256:256:0,8112660:512:256:256:256:0,8112665:256:256:256:256:0,8415385:0:256:256:256:0,8415387:512:512:256:256:0,8415389:256:512:256:256:0,8112669:586:159:256:256:0"}},
    {"2981_2", "Dreambound Pinnacle", nil, 2981002, nil, {["w"] = 1280, ["h"] = 1280, ["kind"] = "adt", ["tiles"] = "7303510:0:0:256:256:0,7303512:256:0:256:256:0,7303570:512:0:256:256:0,7303572:768:0:256:256:0,7303574:1024:0:256:256:0,7303518:0:256:256:256:0,7303520:256:256:256:256:0,7303578:512:256:256:256:0,7303580:768:256:256:256:0,7303582:1024:256:256:256:0,7303622:0:512:256:256:0,7303624:256:512:256:256:0,7303682:512:512:256:256:0,7303684:768:512:256:256:0,7303686:1024:512:256:256:0,7303630:0:768:256:256:0,7303632:256:768:256:256:0,7303690:512:768:256:256:0,7303692:768:768:256:256:0,7303694:1024:768:256:256:0,7303638:0:1024:256:256:0,7303640:256:1024:256:256:0,7303698:512:1024:256:256:0,7303700:768:1024:256:256:0,7303702:1024:1024:256:256:0"}},
})
AddMaps(3052, {
    {3052, nil, nil, nil, nil, {["w"] = 1024, ["h"] = 768, ["kind"] = "adt", ["tiles"] = "7642971:0:0:256:256:0,7642973:256:0:256:256:0,7643021:512:0:256:256:0,7643023:768:0:256:256:0,7642977:0:256:256:256:0,7642979:256:256:256:256:0,7643025:512:256:256:256:0,7643027:768:256:256:256:0,7643055:0:512:256:256:0,7643057:256:512:256:256:0,7643089:512:512:256:256:0,7643091:768:512:256:256:0"}},
})
AddMaps(389, {{213}})
AddMaps(36, {{291, "The Deadmines"}, {292, "Ironclad Cove"}})
AddMaps(43, {{279}})
AddMaps(33, {{310, "The Courtyard"}, {311, "Dining Hall"}, {316, "The Wall Walk"}, {312, "The Vacant Den"}, {313, "Lower Observatory"}, {314, "Upper Observatory"}, {315, "Lord Godfrey's Chamber"}})
AddMaps(34, {{225, nil, 670}})
AddMaps(48, {{221, "The Pool of Ask'Ar"}, {222, "Moonshrine Sanctum"}, {223, "The Forgotten Pool"}})
AddMaps(90, {{226, "The Hall of Gears"}, {227, "The Dormitory"}, {228, "Launch Bay"}, {229, "Tinkers' Court"}})
AddMaps(47, {{301}})
AddMaps(189001, {{302}})
AddMaps(189002, {{303}})
AddMaps(189003, {{304}})
AddMaps(189004, {{305}})
AddMaps(129, {{300}})
AddMaps(70, {{230, "Hall of the Keepers"}, {231, "Khaz'Goroth's Seat"}})
AddMaps(209, {{219}})
AddMaps(349, {{280, "Caverns of Maraudon"}, {281, "Zaetar's Grave"}})
AddMaps(109, {{220, "The Temple of Atal'Hakkar"}, {"220_2", "Entrance", nil, 220002, "Santiago Reyes - sreyesmaps.com"}, {"220_3", "Hall of the Cursed", nil, 220003, "Santiago Reyes - sreyesmaps.com"}, {"220_4", "The Pit of Refuse", nil, 220004, "Santiago Reyes - sreyesmaps.com"}, {"220_5", "Hall of Serpents", nil, 220005, "Santiago Reyes - sreyesmaps.com"}})
AddMaps(230, {{242, "Detention Block"}, {243, "Shadowforge City"}})
AddMaps(229, {{250, "Tazz'Alor"}, {251, "Skitterweb Tunnels"}, {252, "Hordemar City"}, {253, "Hall of Blackhand"}, {254, "Halycon's Lair"}, {255, "Chamber of Battle"}})
AddMaps(229001, {{250, "Tazz'Alor"}, {251, "Skitterweb Tunnels"}, {252, "Hordemar City"}, {253, "Hall of Blackhand"}, {254, "Halycon's Lair"}, {255, "Chamber of Battle"}})
AddMaps(229002, {{250, "Tazz'Alor"}})
AddMaps(409, {{232}})
AddMaps(469, {{287, "Dragonmaw Garrison"}, {288, "Halls of Strife"}, {289, "Crimson Laboratories"}, {290, "Nefarian's Lair"}})
AddMaps(429, {{239, "Warpwood Quarter"}, {240, "The Shrine of Eldretharr"}, {236, "Capital Gardens"}, {237, "Court of the Highborne"}, {238, "Prison of Immol'Thar"}, {235, "Gordok Commons"}})
AddMaps(429003, {{239, "Warpwood Quarter"}, {240, "The Shrine of Eldretharr"}})
AddMaps(429002, {{236, "Capital Gardens"}, {237, "Court of the Highborne"}, {238, "Prison of Immol'Thar"}})
AddMaps(429001, {{235, "Gordok Commons"}})
AddMaps(289, {{306, "The Reliquary"}, {307, "Chamber of Summoning"}, {308, "The Upper Study"}, {309, "Headmaster's Study"}})
AddMaps(329, {{317, "Crusader's Square"}, {318, "The Gauntlet"}})
AddMaps(329001, {{317, "Crusader's Square"}})
AddMaps(329002, {{318, "The Gauntlet"}})
AddMaps(309, {{233}})
AddMaps(249, {{248}})
AddMaps(509, {{247}})
AddMaps(531, {{319, "The Hive Undergrounds"}, {320, "The Temple Gates"}, {321, "Vault of C'Thun"}})
AddMaps(533, {{162, "The Construct Quarter"}, {163, "The Arachnid Quarter"}, {164, "The Military Quarter"}, {165, "The Plague Quarter"}, {166, "The Lower Necropolis"}, {167, "The Upper Necropolis"}})
AddMaps(540, {{246}})
AddMaps(542, {{261}})
AddMaps(543, {{347}})
AddMaps(545, {{263, "The Steamvault"}, {264, "The Cooling Pools"}})
AddMaps(546, {{262}})
AddMaps(547, {{265}})
AddMaps(552, {{269, "Stasis Block: Trion"}, {270, "Stasis Block: Maximus"}, {271, "Containment Core"}})
AddMaps(553, {{266}})
AddMaps(554, {{267, "The Mechanar"}, {268, "Calculation Chamber"}})
AddMaps(555, {{260}})
AddMaps(556, {{258, "Veil Sethekk"}, {259, "Halls of Mourning"}})
AddMaps(557, {{272}})
AddMaps(558, {{256, "Halls of the Hereafter"}, {257, "Bridge of Souls"}})
AddMaps(269, {{273}})
AddMaps(560, {{274}})
AddMaps(585, {{348, "Grand Magister's Asylum"}, {349, "Observation Grounds"}})
AddMaps(532, {{350, "Servant's Quarters"}, {351, "Upper Livery Stables"}, {352, "The Banquet Hall"}, {353, "The Guest Chambers"}, {354, "Opera Hall Balcony"}, {355, "Master's Terrace"}, {356, "Lower Broken Stair"}, {357, "Upper Broken Stair"}, {358, "The Menagerie"}, {359, "Guardian's Library"}, {360, "The Repository"}, {361, "Upper Library"}, {362, "The Celestial Watch"}, {363, "Gamesman's Hall"}, {364, "Medivh's Chambers"}, {365, "The Power Station"}, {366, "Netherspace"}})
AddMaps(568, {{333}})
AddMaps(544, {{331}})
AddMaps(565, {{330}})
AddMaps(548, {{332}})
AddMaps(550, {{334}})
AddMaps(534, {{329}})
AddMaps(564, {{339, "Black Temple"}, {340, "Karabor Sewers"}, {341, "Sanctuary of Shadows"}, {342, "Halls of Anguish"}, {343, "Gorefiend's Vigil"}, {344, "Den of Mortal Delights"}, {345, "Chamber of Command"}, {346, "Temple Summit"}})
AddMaps(580, {{335, "Sunwell Plateau"}, {336, "Shrine of the Eclipse"}})
