# AzerothCompendium

AzerothCompendium is a searchable dungeon and raid journal with loot, quests, maps, and an in-dungeon
tracker, plus PvP, reputation, and set rewards.

## Features

### Compendium

*   Browse dungeons and raids by instance and encounter, with loading-screen tiles, level ranges, and raid sizes.
*   View boss loot, drop chances, abilities, 3D models, boss levels, and rank borders.
*   Filter loot by quality, category, recipes, professions, low drop chances, and items usable by the current class.
*   Switch TBC dungeons between Normal and Heroic loot.
*   Navigate between quests, bosses, loot, maps, and their rewards.
*   Browse PvP honor rewards, battleground and reputation rewards grouped by faction and standing, and item sets,
    with faction side filters, vendor costs, and vendor waypoints.
*   Browse world-drop quest-starting items with their quest and known source; verified sources have
    a world-map waypoint button.
*   Search the entire item database in the **All Items** tab and see each item's sources, including
    bosses, dungeons, quests, reputation, and PvP.
*   Save items to an account-wide wishlist, mark them with a star on item buttons, and jump back to their source.
*   Search instances, bosses, factions, and items.
*   Use the spoiler-free mode to hide bosses, boss locations, loot, and quest steps you have not reached yet.
*   Browse WoW Forever library books and show them on the world map.
*   Show TrainerSpells class and profession tabs inside the compendium to see trainers, available
    spells, and training information in one place (requires the TrainerSpells addon).

### Quests

*   Switch each dungeon and raid between boss and quest lists, filtered by faction and sorted by
    quest level, with minimum acceptance levels and standard quest-difficulty colors.
*   Show dungeon quests as a list, as chains with prerequisites, or as a flow view that marks
    where each step happens (outside, inside, or after the instance).
*   Click a quest to see its locations, objectives, and rewards, and share it with your group.
*   Place world-map waypoints on quest givers and quest objectives when coordinates are available.
*   Use the **Quest Widget** to see the quests for your current zone or dungeon with objectives,
    usable quest items, and toggleable map pins.

### Maps

*   View interactive, zoomable dungeon and raid maps with boss, quest, and marker pins; killed bosses are crossed out.
*   Show only the current wing of split instances such as Scarlet Monastery, Dire Maul, and Stratholme.
*   Show instance entrances, meeting stones, and dungeon quest pins on the world map.
*   Open the dungeon map on the world map, switch floors, and right-click to return to the zone map.
*   Use the movable **Dungeon Map Widget** with a floor dropdown, a group list, separate pin size
    sliders, and a follow-player button.
*   See your own position inside dungeons and share it with group members who also use AzerothCompendium,
    MapUtils, or GuildHelper.

### Dungeon tracker

*   Track bosses, loot value, experience, and reputation for each dungeon run.
*   Filter tracked loot by quality and quest items, and see the run history.
*   Share boss kills with your group.
*   Get a **Rare Alert** window with target and mark buttons when a rare enemy is spotted.

### Interface

*   Choose between the **Modern**, **Material Dark**, **Material Light**, and **Forever** designs.
*   Switch the data flavor: WoW Forever clients can show the Forever or the Classic Era data, and
    expansion clients can show their own expansion or an older one.
*   Resize the compendium with the grip in its bottom-right corner and scale it from 50% to 150%;
    both values are remembered.
*   Open the compendium from a minimap button or slash command.
*   Use localized interface text for all supported game languages.

## Usage

*   Left-click the minimap button to open the compendium.
*   Right-click the minimap button to open the settings; shift-right-click hides the button.
*   Right-click an item to add it to or remove it from the wishlist.
*   Open the Wishlist tab and left-click an item to jump to its category, instance, and boss.
*   Right-click an item in the Wishlist tab to remove it.
*   Open **World Drop Quest Items** and click a map icon to mark a verified item source.
*   Use the **Flavor** dropdown in the settings to choose the data set. On Classic Era clients the
    flavor is fixed.
*   Use the **Design** dropdown in the settings to switch the design.

The **Only my class** option is shared between the compendium and the settings window. Changing it in either place updates the other checkbox immediately.

### Slash commands

| Command | Action |
| --- | --- |
| `/ac` or `/azerothcompendium` | Open the compendium |
| `/ac settings` | Open the settings |
| `/ac tracker` | Toggle the dungeon tracker |
| `/ac map` | Toggle the Dungeon Map Widget |
| `/ac quests` | Toggle the Quest Widget |

## Data

The addon ships with a static database and does not record loot while playing.

*   Classic instance, encounter, loot, and ability data is based on the CMaNGOS Classic database.
*   Curated dungeon trash loot is based on AtlasLootClassic data.
*   Dungeon quest IDs, levels, factions, and fallback names are based on Wowhead Classic and Forever zone pages;
    Classic minimum acceptance levels are supplemented by QuestieDB.
*   World of Warcraft: Forever additions are based on publicly available Forever data.
*   Classic world-drop quest-item sources and coordinates are based on Wowhead Classic. Forever
    entries without a published source are explicitly marked as undocumented and do not show a pin.
*   Item names, icons, faction names, standing labels, and instance names are localized by the game client whenever possible.

Forever content can change during development. New or changed encounters may therefore have incomplete loot or ability data until reliable information becomes available.

## Supported clients

- World of Warcraft: Forever / Camelot (Interface `16001`)
- World of Warcraft Classic Era (Interface `11509`)
- Burning Crusade Classic (Interface `20506`)
- Wrath of the Lich King Classic (Interface `38002`, `30403`)
- Cataclysm Classic (Interface `40402`)
- Mists of Pandaria Classic (Interface `50504`)

## Installation

Place the `AzerothCompendium` folder in your World of Warcraft `Interface\AddOns` directory and restart the game.

## License

See [LICENSE](LICENSE).
