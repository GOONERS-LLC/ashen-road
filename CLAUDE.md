# Ashen Road — implementation handoff

Last updated: 2026-12-01

## What exists today

Ashen Road is an original SwiftUI iOS narrative RPG. It is not an Eldrum clone and does not contain Eldrum text, story, characters, locations, art, or names.

The playable game includes:

- A full-screen main menu with Continue, New Journey, World Codex, and Reading Settings.
- Persistent local Continue data using UserDefaults: current scene, Resolve, Supplies, Renown, and scene history.
- Four story chapters, eleven middle scenes, three distinct endings, and routes through the village, river, tower, smugglers, and sea vault.
- Data-driven scenes and choices in Sources/AshenRoad/GameModel.swift.
- Original code-rendered background art in Sources/AshenRoad/SceneBackdrop.swift. The visual layers are hidden from VoiceOver because the prose contains the scene information.
- Accessibility support: Dynamic Type, extra-large-text option, Reduce Motion support, VoiceOver headings/labels/hints, screen-change announcements, high contrast, and large touch targets.
- A GitHub Actions workflow at .github/workflows/ios.yml: simulator build validation on PRs/pushes and a credential-gated signed IPA job.

## File map

| File | Purpose |
| --- | --- |
| AshenRoadApp.swift | App entry point and Dynamic Type override |
| MainMenuView.swift | Main menu, codex, settings, and save routing |
| AdventureView.swift | Gameplay screen, choices, save writes, styles |
| GameModel.swift | Narrative graph and player state |
| SceneBackdrop.swift | Decorative SwiftUI scene art and colour palette |
| project.yml | XcodeGen project definition |
| .github/workflows/ios.yml | CI build and IPA export |

## How to run

On a Mac:

1. Install Xcode and XcodeGen.
2. Run xcodegen generate.
3. Open AshenRoad.xcodeproj.
4. Run the AshenRoad scheme on an iPhone simulator.

## How to add a story scene

1. Add a Scene entry to Story.scenes.
2. Use a unique id; a choice destination must match another scene ID.
3. Keep every decision understandable from its title and hint; do not make colour or art the only source of information.
4. If visual treatment should change, add the scene ID to the SceneBackdrop palette switch.
5. Run VoiceOver through the new branch and verify focus moves to the new scene title after a choice.

## Publishing and IPA signing

Repository: https://github.com/GOONERS-LLC/ashen-road

The repo is initialized on main. To enable signed IPA artifacts, configure APPLE_TEAM_ID as a repository variable and the signing secrets listed in README.md. The workflow does not include or generate Apple credentials.

## Recommended next work

- Replace UserDefaults saves with versioned Codable save slots.
- Add audio with a silent-by-default, independently controllable ambience setting.
- Add achievements and a chapter select after a player completes an ending.
- Add automated unit tests for every narrative destination and resource mutation.
- Generate original raster key art only with licensed/owned assets; keep a text-only mode available.
