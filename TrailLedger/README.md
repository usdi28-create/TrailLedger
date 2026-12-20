# Trail Ledger 3.0.0-alpha6

Personal English-language WoW Forever build for interface 16001. No required addons. Data is included. Auctionator, if present, can supply cached prices. This is an offline-tested alpha. A real-client test is still needed.

## Installation

1. Close WoW Forever and [download TrailLedger-3.0.0-alpha6.zip](https://github.com/usdi28-create/TrailLedger/raw/main/TrailLedger-3.0.0-alpha6.zip).
2. Extract the ZIP directly into `_forever_/Interface/AddOns/`. If prompted, merge the existing TrailLedger folder and replace its files. Turn off any option to create an extra folder named after the ZIP.
3. Start the game, enable Trail Ledger and type `/trailledger options`.

The file should be at `_forever_/Interface/AddOns/TrailLedger/TrailLedger.toc`. No installer is required. GitHub’s **Code → Download ZIP** contains the whole development project, so use the addon download above.

## Character settings and tracking in Alpha 6

**Options → Character profiles** or `/trail profiles` shows the active character and the latest settings saved for each character used with Alpha 6. Log into a character to edit their settings. Profiles are identified by character GUID and labeled with name and realm. The existing per-character settings and route history stay in place. The account-wide list stores summaries locally and updates on logout or reload.

**Trades** shows learned professions, recipes, materials and gathering guides. Learning or dropping a profession refreshes the list. The journal header displays gold, silver, copper and open / total equipped bag slots. A second count excludes specialty bags when present.

**Plan run** starts the selected dungeon immediately. The tracker appears and the compass guides you to reachable pickups followed by the outdoor entrance. The minimap line respects your display preference. A new plan replaces previous run stops and keeps manual waypoints afterward. If there is no mapped connection, the tracker shows the entrance coordinates until guidance becomes available. Use `/trail route` to switch back to leveling.

## Terrain navigation

Use `/trailledger terrain` outside combat to show the tracker and enable the turquoise minimap route. In **Options**, **Terrain routing** controls how directions are calculated and **Minimap line** controls drawing. The compass uses the same directions. The minimap overlay stays off until enabled. `/trailledger direct` switches to straight lines and `/trailledger line` toggles visibility.

Trail Ledger plans a walking path to the current target or the next travel connection. It splits searches across frames, penalizes deep water, rejects long continuous swims and replans when you stray over 32 yards. Distance is for the current leg. The ochre dot marks the visible end of the route. Without minimap zoom data, the line points toward the next turn.

- **Planning** means a new route is being calculated.
- **Terrain** and **Swim** indicate a grid route and a route including deep water, respectively. **Estimated** indicates uncertain endpoint access.
- **Direct** indicates straight-line guidance. This applies in instances, on unsupported maps such as Zephras Isle, when terrain mode is off, or when a search fails. A direct line can cross obstacles.

Coverage is outdoor Kalimdor and Eastern Kingdoms. The grid uses cells about 17 yards wide. It cannot reliably distinguish floors, doors, caves, narrow bridges, moving objects or enemies. Check actual conditions in game. Road preferences and hostile-area avoidance are not included.

The standalone terrain solver and grids in `Terrain/RouteTerrain*.lua` come from the MapWise adaptations of Lodestar (MIT, see `Credits/LICENSE-Lodestar.txt`). Neither addon needs to be installed. Keep those files when rebuilding the separate quest and item datasets.

## Addon compatibility

Open **Options** with `/trailledger options` outside combat. If another addon already uses `/trail`, use `/trailledger` for every command below. The journal, tracker and compass use a warm cedar and clay palette with sand text, turquoise highlights and ochre markers.

- With EllesmereUI Minimap loaded, the launcher starts off. Enable **Minimap button** in Options if desired. It follows the map independently of the button flyout. Drag it clear of other icons.
- Gear tooltips, minimap line, world map markers, Auctionator prices and the flight timer start off unless previously configured. Turn on only the features you need. Party sharing stays opt-in.
- `/trailledger safe` hides the tracker, journal and launcher and switches off shared features. Use `/reload` to remove previously registered tooltip and taxi hooks. Your route and positions are preserved.
- If chat commands fail across addons, disable only Trail Ledger on the character screen and compare after logging in again. To collect the first error use `/console scriptErrors 1` followed by `/reload`, then restore the setting with `/console scriptErrors 0` if it was off.

## Guide

When enabled, left-click the **map icon** on the lower-left minimap rim to open Options, even with the tracker hidden. Drag it around the rim to reposition it. Lock positions prevents dragging. Reset positions or `/trail center` restores the default.

Open the main journal with **Journal** on the tracker or `/trail journal`. The seven tabs cover Journey, Dungeons, Equipment, Character, Trades, Travel and Options. Choose a section, search with Enter, then select a result on the left. Scroll the detail pane for long entries. Press Escape to close. The tracker keeps guiding you while you browse.

Select **Track** to follow an entry, **Add stop** to queue its location, or **Plan run** to start dungeon navigation. Opening a dungeon selects it for preparation. Back or Next from a single tracked entry returns to your route. Use `/trail options` to adjust journal size, tracker visibility, compact mode, navigation, tooltips, zone hints and Smart priorities. Journal size is capped to fit the screen. `/trail` toggles only the tracker.

Prefix the following commands with `/trail`. Reference searches open in the journal. Route, smart and queue control the tracker directly.

- **route, here, 1–60, next, prev, sync** use the authored itinerary. Accepts, completed objectives and turn-ins advance from game state. Verify travel, use-item and manual stops yourself. A level jump begins at a chapter, so check the quest log beforehand.
- **smart, log, find <name, ID or zone>, chain <ID>, sweep [zone or all]** show live recommendations, tracked quests, prerequisites and remaining records. Pin a quest to pause reranking. Use skip or restore followed by an ID to change a persistent exclusion.
- **mode** accepts balanced, speed, equipment, dungeon, completionist, economic, exploration or custom. Example `/trail weights 1 3 2 1 1 1 2` selects custom weights for base XP, gear, chain unlocks, group content, vendor value, unexplored zones and proximity. Values range from 0 to 10. Recommendations estimate suitability, not exact XP per hour.
- **near, leave, ledger, resume** show local stops, departure checks, history and the previous session. Visited zones, recorded flight masters, runs and boss history start when observed. No missing history is inferred.
- **dungeons wailing**, then **prep, quests, bosses, diagram, drops** open that wing's records. **plan** starts a run ahead of manual waypoints. Rebuild after completing prerequisites. **run** records another run of the selected dungeon. **attune** shows key and attunement chains.
- **add, queue, clear** append the displayed coordinates, follow stops or clear the queue. **flights** shows masters. Use **learned** at a flight page if the visit was missed. **caves** accepts a name. Travel uses mapped crossings, transports and recorded direct flights. Paths are suggestions, not obstacle avoidance. Flight times are estimates. If disconnected, the destination is displayed without an arrow.
- **class, trainers, spec Beast Mastery, profile hunter** show class information or change stat weights. **pets, rare, abilities Bite** show beasts, diets and training sources. A missing detected rank may already be learned. Check Beast Training.
- **gear, upgrades, hunt 6469, wish 6469, wish, bis, loot** compare items and plan goals. The wish command with an ID toggles that item. Upgrades shortlists up to 60 candidates using available cached stats and level bands. Bis uses class guide lists. Compare procs, sets and actual weapon damage in game.
- **prof Mining, gather, recipes Alchemy, shopping Tailoring, economy, budget 100** show training, gathering, craft requirements, materials and savings. Amounts are estimates. No automatic purchases, sales, equipment changes or quest interactions.
- **group on** enables an opt-in addon message every 20 seconds to the current non-raid party. It includes level, route step, selected quest, last dungeon, up to four missing quest IDs, three wishlist IDs and 25 visible quest IDs. **group** displays recent participants. **group off** stops sending and receiving. This setting persists per character.

## Scope and validation

The local catalog is an English snapshot, not a live server database. Records can include obsolete, event, unavailable or alternative quests. Special conditions and dynamic spawns may be missing. Only basic prerequisite and availability rules are evaluated. Some quest chains need manual decisions. Group suggestions depend on participating members and visible quests. Role assignments may be absent. XP, equipment, routing and economic rankings are heuristics. Flight discovery, manual dungeon tracking, profession steps and the travel graph are partial. Boss notes vary in detail. This build does not provide real-time encounter warnings, a narration player, full economic forecasting, a complete terrain graph or automatic route optimization across every profession, dungeon and quest. Dungeon diagrams are schematic. Cave sheets use client file IDs. No actual game session was run.

For a smoke test, enable only Trail Ledger. Check for zero read errors after indexing. Verify faction and class filtering, accepting and turning in a quest, changing zones, navigating a dungeon, item rewards, reloading and saved positions. Check group mode with a consenting second player. Validate data against the live Forever build before relying on it.
