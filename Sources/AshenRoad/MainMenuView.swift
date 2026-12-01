import SwiftUI

struct RootView: View {
    @AppStorage("hasSavedJourney") private var hasSavedJourney = false
    @State private var destination: Destination?

    enum Destination: Identifiable {
        case adventure(Bool), codex
        var id: String { switch self { case .adventure(let fresh): return fresh ? "new" : "continue"; case .codex: return "codex" } }
    }

    var body: some View {
        MainMenuView(
            hasSavedJourney: hasSavedJourney,
            onContinue: { destination = .adventure(false) },
            onNewJourney: {
                JourneyPersistence.clear()
                hasSavedJourney = true
                destination = .adventure(true)
            }
        )
        .fullScreenCover(item: $destination) { destination in
            switch destination {
            case .adventure(let fresh):
                AdventureView(startFresh: fresh) { self.destination = nil }
            case .codex:
                CodexView { self.destination = nil }
            }
        }
    }
}

struct MainMenuView: View {
    let hasSavedJourney: Bool
    let onContinue: () -> Void
    let onNewJourney: () -> Void
    @State private var showCodex = false
    @State private var showSettings = false

    var body: some View {
        ZStack {
            SceneBackdrop(sceneID: "lighthouse")
            ScrollView {
                VStack(spacing: 24) {
                    Spacer(minLength: 66)
                    Image(systemName: "light.beacon.max.fill")
                        .font(.system(size: 54, weight: .light))
                        .foregroundStyle(.gold)
                        .shadow(color: .gold.opacity(0.55), radius: 18)
                        .accessibilityHidden(true)
                    VStack(spacing: 8) {
                        Text("ASHEN")
                            .font(.system(size: 46, weight: .bold, design: .serif))
                            .tracking(7)
                        Text("ROAD")
                            .font(.system(size: 46, weight: .bold, design: .serif))
                            .tracking(10)
                    }
                    .foregroundStyle(.cream)
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel("Ashen Road")

                    Text("A dark-fantasy tale of promises, lost roads, and the last light on the coast.")
                        .font(.body.leading(.loose))
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.mist)
                        .frame(maxWidth: 410)
                        .padding(.bottom, 8)

                    VStack(spacing: 12) {
                        if hasSavedJourney {
                            MenuButton(title: "Continue journey", subtitle: JourneyPersistence.continueLabel, icon: "arrow.right.circle.fill", action: onContinue)
                        }
                        MenuButton(title: hasSavedJourney ? "Begin new journey" : "Begin journey", subtitle: "Start at the Cinder Road", icon: "flame.fill", prominent: !hasSavedJourney, action: onNewJourney)
                        MenuButton(title: "World codex", subtitle: "People, places, and discoveries", icon: "book.closed.fill") { showCodex = true }
                        MenuButton(title: "Reading settings", subtitle: "Text size and motion", icon: "textformat.size") { showSettings = true }
                    }
                    .frame(maxWidth: 440)

                    Text("Version 0.2 · Original story RPG")
                        .font(.caption)
                        .foregroundStyle(.mist.opacity(0.72))
                    Spacer(minLength: 30)
                }
                .padding(.horizontal, 24)
            }
        }
        .preferredColorScheme(.dark)
        .sheet(isPresented: $showCodex) { CodexView { showCodex = false } }
        .sheet(isPresented: $showSettings) { SettingsView() }
    }
}

private struct MenuButton: View {
    let title: String
    let subtitle: String
    let icon: String
    var prominent = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: icon).font(.title3).frame(width: 26)
                VStack(alignment: .leading, spacing: 3) {
                    Text(title).font(.headline)
                    Text(subtitle).font(.subheadline).opacity(0.8)
                }
                Spacer()
                Image(systemName: "chevron.right").font(.footnote.weight(.bold))
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .buttonStyle(MenuButtonStyle(prominent: prominent))
        .accessibilityHint(subtitle)
    }
}

private struct MenuButtonStyle: ButtonStyle {
    let prominent: Bool
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(prominent ? Color.ink : Color.cream)
            .background(prominent ? Color.gold : Color.panel.opacity(0.88), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Color.gold.opacity(prominent ? 0 : 0.35), lineWidth: 1))
            .scaleEffect(configuration.isPressed ? 0.985 : 1)
    }
}

struct CodexView: View {
    let dismissAction: () -> Void
    private let entries = [
        ("The Cinder Road", "A dead imperial road where ash gathers in drifts, even during rain."),
        ("The River Vey", "It carries memory, not water alone. Ferrymen ask for truth before coin."),
        ("The Lighthouse", "The coast's final beacon. Its lens can guide ships—or people."),
        ("The Quiet", "The name survivors give to the night every bell stopped answering.")
    ]
    var body: some View {
        NavigationStack {
            List(entries, id: \.0) { entry in
                VStack(alignment: .leading, spacing: 6) {
                    Text(entry.0).font(.headline)
                    Text(entry.1).foregroundStyle(.secondary)
                }
                .padding(.vertical, 4)
            }
            .navigationTitle("World codex")
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done", action: dismissAction) } }
        }
    }
}

enum JourneyPersistence {
    static let defaults = UserDefaults.standard
    static var continueLabel: String {
        let scene = defaults.string(forKey: "savedSceneID") ?? "wake"
        return Story.scenes[scene]?.title ?? "Return to your last choice"
    }
    static func clear() {
        ["savedSceneID", "savedResolve", "savedSupplies", "savedRenown", "savedHistory"].forEach { defaults.removeObject(forKey: $0) }
    }
}
