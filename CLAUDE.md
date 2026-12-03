# Ashen Road — implementation handoff

Last updated: 2026-12-03 (version 0.5.0)

## What exists today

Ashen Road is an original SwiftUI narrative RPG for iPhone and iPad. Mac builds are paused for now. It shares genre mechanics with text RPGs like Eldrum (attributes, gear, turn-based fights, factions, an open map) but contains no Eldrum story text, characters, locations, art, logos, or names. UI labels and screen dimensions may follow Eldrum screenshots.

Design rule from the owner: no dice. Every outcome is decided by the text, the player's attributes, items, flags, and gear. Locked choices stay visible and say what they need.

- Main quest spine (keep every scene consistent with it): eighty nights ago every bell on the Ashen coast went mute and the Cape Sorrow lighthouse went dark. Cinder hounds came out of the ash flats the same night; the bells had kept them off. Keeper Ysolde Marr did it on purpose: abbey records convinced her the bells and the beacon were waking something asleep under the Teeth reef. The player guards a bell she ordered before the Quiet. Clues set `knows_ysolde` and `knows_quiet`. Twist: the bronze bell the player carries is the cure. Ysolde ordered it tuned to the abbey's sleeping hymn; the Wardens' bronze tithe made it nine days late, so she silenced the coast instead. Hollin (forge) or the casting order in Ysolde's study sets `knows_lullaby`, which unlocks "Show Ysolde the bell" and the best ending `sleepEnd`. Talk scenes (bramTalk, orlaBell, nessaPast) use `heard_*` flags so each topic is asked once. Named cast: Ham Tully (dead carter), Bram Hesk (Emberwick innkeeper), Orla Fenn (under-keeper), Pip and Mara Venn, Nessa (Ysolde's apprentice), Wren Calloway (hound-hunter), Garran (ferryman), Ada Thorne (Gull Isle teacher), Yarrow and Elder Mott (stilt village), Dagny (armorer), Coll Brennick (signalman), Captain Iven, Grandmother Iles.
- Layout: a status bar on top (HP bar, LVL, SILVER, resolve, supplies, menu), the story centred with the last choice faded above it, choices as wide dark capsules, and a CHARACTER · INVENTORY · QUESTS tab bar at the bottom that opens one sheet (CharacterSheetView.swift). Character has OVERVIEW / COMPANIONS / FEATS sub-tabs; Inventory has a category icon strip (weapons, armour, trinkets, salves, keepsakes) with an item detail panel. Combat: enemy and its telegraphed move in the middle, resolve pips, health bar and guard badge below, a large Strike circle between Ember and Salve, Brace and Flee pills underneath. The owner allows matching Eldrum UI wording and screen measurements (for example "unspent stat points", ATTRIBUTES / DERIVATIVES, Attack, the HUD and tab sizes). Story, character and place names, art and logos stay original.
- Prologue origin (Sellsword, Cutpurse, Hedge-scholar, Oathspeaker): attribute bonus, starting kit, and 5 origin-only scenes each (`originScenes` in Narrative.swift), reached by choices gated with `Need.origin`.
- Attributes Might, Finesse, Wits, Presence (base 3). `StatCheck(.stat, n)` gates a choice: open if the attribute (including gear bonuses) is at least n.
- XP from every choice (+1), gated choices (+3), fights, and quests. Each level: +2 max health and 1 attribute point.
- Gear catalog (Gear.swift): 22 weapons, 12 armours, 14 trinkets. Weapons scale with one attribute; armour gives guard; trinkets give attribute bonuses. Equip from the Character sheet armoury. Shops are built with `Shop.buy`, `Shop.salves`, `Shop.supplies`.
- Deterministic combat (CombatView.swift): the enemy cycles its moves in order and telegraphs each one with exact damage. Strike, Ember art (2 resolve), Brace, Field salve, Flee (needs Finesse = defence + 3). Health never drops below 1 in combat: a lethal blow is a defeat that costs half your silver and 1 supply. Story choices can kill: a scene with chapter "DEATH" and no choices shows Try again (checkpoint before the last choice) and Rewind (last 15 checkpoints, `journeyCheckpointsV1`). Every death choice must be readable as dangerous from its title or hint.
- Companions: Nessa (+1 guard, +2 ember), Corwin Hale (+1 damage), Kesh (+1 damage, +1 guard).
- Open world: the Waymark Stone (reached from the coast road) travels to 7 regions: Greywater, Mirefen, the Saltglass, the Thornwood, the Highmoor barrows, Iron Hollow, the Abbey of the Undertow, plus the Lantern Market and the lighthouse.
- Systems added in 0.5 (GameModel.swift, Narrative.swift): companion loyalty (`bond`, `Need.loyal`; at -3 a companion leaves via `CompanionBook`); faction standing for wardens, union, crew, abbey (`rep`, `Need.rep`), computed from flags plus `shiftRep`; a night clock (`passNight`, every Waymark trip, inn sleep and some travel) that raises `houndThreat` every 8 nights and scales hound fights via `Story.encounter(_:for:)`; `Reactions` adds italic lines under a scene from state (callbacks, banter, origin lines, hound pressure). New state fields are optional so 0.4 saves decode. Quests show in the Character sheet, driven by start/done flags in `QuestBook`.
- 193 scenes, 24 fights, 16 endings: 12 in Act I at the flame chamber, 4 in Act II. Act II (Narrative.swift `actTwo`, StoryActTwo.swift) has 40 scenes including its 4 endings: council errands (hymn via the causeway, bell, muster in Greywater, the cove, Iron Hollow and the fire line), the Tidebound cult and Brother Cail, Emberwick under siege, the bared reef, an eve with companion scenes, then breach, cracked lens, saboteur and the lamp. `ActTwo.allies` counts helpers from flags; the muster needs 3. "Keep one flame" and "Leave it dark" are always available. The epilogue shows fates built from flags (`Fates.lines`).
- 15 achievements. The Long Road endless mode has events and a scaling ambush every fourth league that drops catalog gear.
- Versioned Codable saves (`journeySaveV3`, `longRoadSaveV3`) with a fallback read of the old per-key saves.
- Accessibility: Dynamic Type, extra-large text, Reduce Motion, VoiceOver headings/labels/hints, announcements for every combat round.

## File map

| File | Purpose |
| --- | --- |
| GameModel.swift | Stats, StatCheck, Choice, Need, GameState, encounters, quests, achievements, story assembly |
| Gear.swift | Gear catalog and shop helpers |
| StoryMain.swift | Main quest chapters, Greywater, finale, endings, main fights, epilogue fates |
| StoryWorld.swift | Waymark Stone, the six other regions, and their fights |
| Narrative.swift | Deaths, companion quests, origin scenes, Act II first half, `ActTwo`, `Reactions` |
| StoryActTwo.swift | Act II second half, its ending and fights |
| CombatView.swift | Combat UI and CombatRules |
| AdventureView.swift | Journey screen, StatusBar, shared button styles and colours |
| CharacterSheetView.swift | Journey sheet: tab bar, Character (attributes, derived, loadout, companions, feats), Inventory, Quests; shared ThinBar |
| LongRoadView.swift | Endless mode |
| MainMenuView.swift | Menu, codex, settings, JourneyPersistence |
| SceneBackdrop.swift | Decorative scene art |
| project.yml | XcodeGen project (iOS) |
| .github/workflows/ios.yml | CI: the iOS build runs on Apple silicon (macos-26) and Intel (macos-26-intel) at once; each uploads the unsigned IPA. Optional signed IPA job |

Colours are declared on `ShapeStyle where Self == Color`. Do not add colour names SwiftUI already has (for example `indigo`).

## How to add a scene

1. Add a `StoryScene` to the right array. Every `destination`, `returnTo`, and encounter destination must match a scene ID.
2. Locks: `requirement:` with `Need.*`, and `check: StatCheck(.stat, n)` for attribute gates. Never add random outcomes.
3. Use GameState helpers (`hurt`, `heal`, `mark`, `recruit`, `acquire`, `gainXP`). Catalog gear goes through `acquire`; anything else is a pack item.
4. A choice must change a resource, item, companion, flag, quest, ending eligibility, or a later scene. Never set Health below 1.
5. For a fight, add a StoryScene with no choices and an Encounter with the same id. Give heavy moves a clear telegraph.
6. New flags that should pay off at the end get a line in `Fates.lines`. New quests go in `QuestBook`.

## Releases

CI artifacts: `AshenRoad-ipa-unsigned-apple-silicon` and `AshenRoad-ipa-unsigned-intel` (identical; use whichever finishes first). Downloads are published on the public site repo GOONERS-LLC/goonersLLC under `downloads/ashenroad/` with a card in `index.html` and a page `ashenroad.html`.

Repository: https://github.com/GOONERS-LLC/ashen-road (public).

## Recommended next work

- Unit tests for every destination, gear name, and encounter.
- More companions with personal quests, and a second act on the open road after the beacon.
- Audio with a silent-by-default ambience setting.
- Chapter select and an endings gallery.
