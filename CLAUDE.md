# Ashen Road — implementation handoff

Last updated: 2026-12-01 (version 0.4.0)

## What exists today

Ashen Road is an original SwiftUI narrative RPG for iPhone, iPad, and Mac (Mac Catalyst, Apple silicon and Intel). It shares genre mechanics with text RPGs like Eldrum (attributes, gear, turn-based fights, factions, an open map) but contains no Eldrum text, story, characters, locations, art, or names. Keep it that way.

Design rule from the owner: no dice. Every outcome is decided by the text, the player's attributes, items, flags, and gear. Locked choices stay visible and say what they need.

- Prologue origin (Sellsword, Cutpurse, Hedge-scholar, Oathspeaker): attribute bonus, starting kit, origin-only choices later.
- Attributes Might, Finesse, Wits, Presence (base 3). `StatCheck(.stat, n)` gates a choice: open if the attribute (including gear bonuses) is at least n.
- XP from every choice (+1), gated choices (+3), fights, and quests. Each level: +2 max health and 1 attribute point.
- Gear catalog (Gear.swift): 22 weapons, 12 armours, 14 trinkets. Weapons scale with one attribute; armour gives guard; trinkets give attribute bonuses. Equip from the Character sheet armoury. Shops are built with `Shop.buy`, `Shop.salves`, `Shop.supplies`.
- Deterministic combat (CombatView.swift): the enemy cycles its moves in order and telegraphs each one with exact damage. Strike, Ember art (2 resolve), Brace, Field salve, Flee (needs Finesse = defence + 3). Health never drops below 1: a lethal blow is a defeat that costs half your silver and 1 supply.
- Companions: Nessa (+1 guard, +2 ember), Corwin Hale (+1 damage), Kesh (+1 damage, +1 guard).
- Open world: the Waymark Stone (reached from the coast road) travels to 7 regions: Greywater, Mirefen, the Saltglass, the Thornwood, the Highmoor barrows, Iron Hollow, the Abbey of the Undertow, plus the Lantern Market and the lighthouse.
- 9 quests tracked in the Character sheet, driven by start/done flags in `QuestBook`.
- 115 scenes, 17 fights, 11 endings at the flame chamber. "Keep one flame" and "Leave it dark" are always available. The epilogue shows fates built from flags (`Fates.lines`).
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
| CombatView.swift | Combat UI and CombatRules |
| AdventureView.swift | Gameplay screen, shared button styles and colours |
| CharacterSheetView.swift | Level, attributes, armoury, companions, quests, achievements |
| LongRoadView.swift | Endless mode |
| MainMenuView.swift | Menu, codex, settings, JourneyPersistence |
| SceneBackdrop.swift | Decorative scene art |
| project.yml | XcodeGen project (iOS + Mac Catalyst) |
| .github/workflows/ios.yml | CI: simulator build, unsigned IPA, Mac zips built natively on Apple silicon (macos-15) and Intel (macos-15-intel) runners, optional signed IPA |

Colours are declared on `ShapeStyle where Self == Color`. Do not add colour names SwiftUI already has (for example `indigo`).

## How to add a scene

1. Add a `StoryScene` to the right array. Every `destination`, `returnTo`, and encounter destination must match a scene ID.
2. Locks: `requirement:` with `Need.*`, and `check: StatCheck(.stat, n)` for attribute gates. Never add random outcomes.
3. Use GameState helpers (`hurt`, `heal`, `mark`, `recruit`, `acquire`, `gainXP`). Catalog gear goes through `acquire`; anything else is a pack item.
4. A choice must change a resource, item, companion, flag, quest, ending eligibility, or a later scene. Never set Health below 1.
5. For a fight, add a StoryScene with no choices and an Encounter with the same id. Give heavy moves a clear telegraph.
6. New flags that should pay off at the end get a line in `Fates.lines`. New quests go in `QuestBook`.

## Releases

CI artifacts: `AshenRoad-ipa-unsigned`, `AshenRoad-mac-apple-silicon`, and `AshenRoad-mac-intel`. Downloads are published on the public site repo GOONERS-LLC/goonersLLC under `downloads/ashenroad/` with a card in `index.html` and a page `ashenroad.html`. The Mac builds are ad-hoc signed; players open them with right-click, Open the first time.

Repository: https://github.com/GOONERS-LLC/ashen-road (private).

## Recommended next work

- Unit tests for every destination, gear name, and encounter.
- More companions with personal quests, and a second act on the open road after the beacon.
- Audio with a silent-by-default ambience setting.
- Chapter select and an endings gallery.
