import SwiftUI

struct RootView: View {
    @AppStorage("hasSavedJourney") private var hasSavedJourney = false
    @State private var destination: Destination?
    @State private var isLaunching = true

    enum Destination: Identifiable {
        case adventure(Bool), codex, longRoad
        var id: String { switch self { case .adventure(let fresh): return fresh ? "new" : "continue"; case .codex: return "codex"; case .longRoad: return "longRoad" } }
    }

    var body: some View {
        Group {
            if isLaunching {
                LaunchView()
                    .task {
                        try? await Task.sleep(nanoseconds: 1_300_000_000)
                        isLaunching = false
                    }
            } else {
                mainMenu
            }
        }
    }

    private var mainMenu: some View {
        MainMenuView(
            hasSavedJourney: hasSavedJourney,
            onContinue: { destination = .adventure(false) },
            onNewJourney: {
                JourneyPersistence.clear()
                hasSavedJourney = true
                destination = .adventure(true)
            },
            onLongRoad: { destination = .longRoad }
        )
        .fullScreenCover(item: $destination) { destination in
            switch destination {
            case .adventure(let fresh):
                AdventureView(startFresh: fresh) { self.destination = nil }
            case .codex:
                CodexView { self.destination = nil }
            case .longRoad:
                LongRoadView { self.destination = nil }
            }
        }
    }
}

private struct LaunchView: View {
    @State private var glow = false
    var body: some View {
        ZStack {
            SceneBackdrop(sceneID: "lighthouse")
            VStack(spacing: 18) {
                Image(systemName: "light.beacon.max.fill")
                    .font(.system(size: 68, weight: .light))
                    .foregroundStyle(.gold)
                    .shadow(color: .gold.opacity(glow ? 0.95 : 0.35), radius: glow ? 34 : 12)
                    .scaleEffect(glow ? 1.08 : 0.94)
                Text("ASHEN ROAD")
                    .font(.system(.title, design: .serif, weight: .bold))
                    .tracking(5)
                    .foregroundStyle(.cream)
                Text("Every road remembers.")
                    .font(.subheadline)
                    .foregroundStyle(.mist)
            }
        }
        .onAppear { withAnimation(.easeInOut(duration: 1.1).repeatForever(autoreverses: true)) { glow = true } }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Ashen Road is loading")
    }
}

struct MainMenuView: View {
    let hasSavedJourney: Bool
    let onContinue: () -> Void
    let onNewJourney: () -> Void
    let onLongRoad: () -> Void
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
                            MenuButton(title: "Continue journey", subtitle: "Local autosave · \(JourneyPersistence.continueLabel)", icon: "arrow.right.circle.fill", action: onContinue)
                        }
                        MenuButton(title: hasSavedJourney ? "Begin new journey" : "Begin journey", subtitle: "Choose who you were, then walk the Cinder Road", icon: "flame.fill", prominent: !hasSavedJourney, action: onNewJourney)
                        MenuButton(title: "The Long Road", subtitle: "An endless local expedition with persistent leagues", icon: "infinity", action: onLongRoad)
                        MenuButton(title: "World codex", subtitle: "People, places, and discoveries", icon: "book.closed.fill") { showCodex = true }
                        MenuButton(title: "Reading settings", subtitle: "Text size and motion", icon: "textformat.size") { showSettings = true }
                    }
                    .frame(maxWidth: 440)

                    Text("Version 0.4 · Original story RPG")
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
        ("The Hollow of Names", "A quarry where the lost are remembered by paper tags and a spoken name can still open a path."),
        ("The Reed-Walker", "A masked guide of the southern marshes who carries a compass that points toward need."),
        ("The Red-Sailed Crew", "Smugglers who keep refugees warm with fuel meant for the coast."),
        ("The Lighthouse", "The coast's final beacon. Its lens can guide ships—or people."),
        ("The Quiet", "The name survivors give to the night every bell stopped answering."),
        ("Greywater", "A walled port that never went dark. Its lamps burn on oil the Tithe Wardens collect and the Ash Union steals."),
        ("The Tithe Wardens", "Grey-cloaked keepers of Greywater’s oil. They believe the Quiet only takes the unfaithful, and they decide who is faithful."),
        ("The Ash Union", "Dockers and burned-out families led by Marrow Tuck. They steal tithe oil to keep their children warm."),
        ("The Pit", "A fighting ring under the Greywater fish market, the one place Wardens and dockers bet side by side."),
        ("The Bellwright", "Rumour of a figure in a coat of bell-tongues who carries away the voices of every bell on the coast."),
        ("Attributes", "Might, Finesse, Wits, and Presence. Some choices need an attribute at a certain level. Locked choices always show what they need."),
        ("The Waymark Stone", "A standing stone above the coast road with every road in the country carved into it. From here you can travel anywhere."),
        ("Mirefen", "A stilt-town in the red marsh with nets that come up too full. Every seven years, it pays for them."),
        ("The Saltglass", "Desert sand melted to glass by the empire’s last fire. Caravans cross it. Reavers hunt them."),
        ("The Thornwood", "Old forest strangled by briar. Hunters, charcoal-burners, a white hart, and a thicket that talks."),
        ("The Highmoor Barrows", "Burial hills older than writing. The biggest belongs to the King-Under-Turf, who has started knocking."),
        ("Iron Hollow", "A mining town owned, house by house and miner by miner, by Corvane Dask."),
        ("The Abbey of the Undertow", "A half-drowned abbey on the coast rocks. Its sisters sing instead of ringing bells.")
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

/// Versioned Codable save. Older key-by-key saves are read once as a fallback.
enum JourneyPersistence {
    static let defaults = UserDefaults.standard
    private static let saveKey = "journeySaveV3"
    private static let sceneKey = "savedSceneID"

    private struct SaveFile: Codable {
        var version = 2
        var sceneID: String
        var state: GameState
    }

    static var continueLabel: String {
        let scene = defaults.string(forKey: sceneKey) ?? Story.startScene
        return Story.scenes[scene]?.title ?? "Return to your last choice"
    }

    static func save(state: GameState, sceneID: String) {
        let file = SaveFile(sceneID: sceneID, state: state)
        if let data = try? JSONEncoder().encode(file) { defaults.set(data, forKey: saveKey) }
        defaults.set(sceneID, forKey: sceneKey)
        defaults.set(Date(), forKey: "savedAt")
        defaults.set(true, forKey: "hasSavedJourney")
    }

    static func load() -> (state: GameState, sceneID: String) {
        if let data = defaults.data(forKey: saveKey), let file = try? JSONDecoder().decode(SaveFile.self, from: data), Story.scenes[file.sceneID] != nil {
            return (file.state, file.sceneID)
        }
        return loadLegacy()
    }

    private static func loadLegacy() -> (state: GameState, sceneID: String) {
        guard let scene = defaults.string(forKey: sceneKey), Story.scenes[scene] != nil else { return (GameState(), Story.startScene) }
        var s = GameState()
        if defaults.object(forKey: "savedHealth") != nil { s.health = max(1, defaults.integer(forKey: "savedHealth")) }
        if defaults.object(forKey: "savedResolve") != nil { s.resolve = defaults.integer(forKey: "savedResolve") }
        if defaults.object(forKey: "savedSupplies") != nil { s.supplies = defaults.integer(forKey: "savedSupplies") }
        if defaults.object(forKey: "savedSilver") != nil { s.silver = defaults.integer(forKey: "savedSilver") }
        s.renown = defaults.integer(forKey: "savedRenown")
        if let w = defaults.string(forKey: "savedWeapon"), GearBook.find(w) != nil { s.acquire(w) }
        if let a = defaults.string(forKey: "savedArmor"), GearBook.find(a) != nil { s.acquire(a) }
        s.inventory = defaults.stringArray(forKey: "savedInventory") ?? s.inventory
        if let companion = defaults.string(forKey: "savedCompanion") { s.recruit(companion) }
        s.history = defaults.stringArray(forKey: "savedHistory") ?? []
        s.choiceLog = defaults.stringArray(forKey: "savedChoiceLog") ?? []
        s.achievements = defaults.stringArray(forKey: "savedAchievements") ?? []
        return (s, scene)
    }

    static func clear() {
        [saveKey, sceneKey, "savedHealth", "savedResolve", "savedSupplies", "savedSilver", "savedRenown", "savedWeapon", "savedWeaponPower", "savedArmor", "savedArmorValue", "savedInventory", "savedCompanion", "savedHistory", "savedChoiceLog", "savedAchievements", "savedAt"].forEach { defaults.removeObject(forKey: $0) }
    }
}
