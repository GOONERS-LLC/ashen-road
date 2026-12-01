# Ashen Road

An original, choice-driven dark-fantasy iOS text adventure. It is inspired only by the broad *format* of premium narrative RPGs; it does not reuse Eldrum characters, plot, text, names, art, or other protected content.

## The game

Ashen Road is a premium-feeling, one-handed story RPG about carrying a stolen signal through a country where roads have stopped leading home. Its visual language is original: rendered storm coasts, cinder flats, river mist, a lighthouse silhouette, warm-gold actions, and a deliberately quiet reading surface.

The current playable story contains four chapters, multiple approaches to the lighthouse, tracked Resolve / Supplies / Renown, a decision journal, persistent Continue data, and three distinct endings. The narrative system is intentionally data-driven, so new chapters, consequences, companions, codex entries, and save slots can be added without rebuilding the UI.

## Open it in Xcode

1. On a Mac, install [XcodeGen](https://github.com/yonaskolb/XcodeGen) if needed: `brew install xcodegen`.
2. From this directory run `xcodegen generate`.
3. Open `AshenRoad.xcodeproj`, select an iPhone simulator, and Run.

## GitHub Actions and IPA delivery

The included workflow at `.github/workflows/ios.yml` always builds an unsigned simulator app on pull requests and pushes. It produces a signed installable IPA after a push to `main` when these GitHub settings are configured:

- Repository variable: `APPLE_TEAM_ID`
- Repository secrets: `BUILD_CERTIFICATE_BASE64`, `P12_PASSWORD`, `PROVISION_PROFILE_BASE64`, `KEYCHAIN_PASSWORD`, and `EXPORT_OPTIONS_PLIST_BASE64`

The certificate and provisioning profile must belong to the team that owns `com.aarya.AshenRoad`. The IPA is published as the `AshenRoad-ipa` workflow artifact.

## Accessibility included

- VoiceOver-specific labels, hints, headings, and scene-change announcements.
- Dynamic Type layouts, plus an in-game extra-large-text option.
- Clear 44pt+ touch targets and high-contrast text/buttons.
- Respects the system Reduce Motion setting, with an in-game override.
- No essential information is communicated only by colour, animation, or sound.

## Design

The UI is deliberately calm and legible: warm gold action borders, an ash-blue reading surface, serif story headings, and system symbols rather than inaccessible decorative imagery.
