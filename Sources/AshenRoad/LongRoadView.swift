import SwiftUI
import UIKit

struct LongRoadChoice: Identifiable {
    let id = UUID()
    let title: String
    let hint: String
    let requirement: ((GameState) -> String?)?
    let effect: (inout GameState) -> Void
}

struct LongRoadEvent: Identifiable {
    let id: String
    let region: String
    let title: String
    let body: String
    let ambience: String
    let choices: [LongRoadChoice]
}

enum LongRoadEvents {
    static let all: [LongRoadEvent] = [
        LongRoadEvent(id: "wreck", region: "THE LONG ROAD · CINDER MILE", title: "The overturned coach", body: "A coach lies on its side in the cinders. Its lantern still burns inside, and someone is knocking three times from the locked luggage compartment.", ambience: "Metal ticking as it cools", choices: [
            LongRoadChoice(title: "Force the compartment", hint: "Lose 1 health; gain 4 silver and renown", requirement: nil) { $0.health = max(1, $0.health - 1); $0.silver += 4; $0.renown += 1 },
            LongRoadChoice(title: "Use a ration as bait", hint: "Spend 1 supply; keep everyone safe", requirement: { $0.supplies > 0 ? nil : "Need 1 supply" }) { $0.supplies -= 1; $0.renown += 2 },
            LongRoadChoice(title: "Mark it and move on", hint: "Gain resolve, but leave the mystery behind", requirement: nil) { $0.resolve += 1 }
        ]),
        LongRoadEvent(id: "glasswood", region: "THE LONG ROAD · GLASSWOOD", title: "A forest of bottle trees", body: "The trees here grew around old glass. Wind turns their branches into a choir. At the centre, a blue bottle contains a map that shifts whenever you breathe.", ambience: "Glass chiming in leaves", choices: [
            LongRoadChoice(title: "Break the bottle", hint: "Gain 2 supplies from the hidden cache; lose 1 renown", requirement: nil) { $0.supplies += 2; $0.renown = max(0, $0.renown - 1) },
            LongRoadChoice(title: "Copy the moving map", hint: "Gain 2 resolve and a future-friendly route", requirement: nil) { $0.resolve += 2; $0.inventory.append("Glasswood map") },
            LongRoadChoice(title: "Leave an offering", hint: "Spend 2 silver; gain 2 renown", requirement: { $0.silver >= 2 ? nil : "Need 2 silver" }) { $0.silver -= 2; $0.renown += 2 }
        ]),
        LongRoadEvent(id: "signal", region: "THE LONG ROAD · RED MARSH", title: "The signal in the reeds", body: "A shuttered lamp flashes from the marsh in a pattern you almost understand. The safe ground is narrow, and the tide is coming up through the grass.", ambience: "Reeds clicking in wet wind", choices: [
            LongRoadChoice(title: "Answer with the bronze bell", hint: "Gain a relic and 2 renown", requirement: { $0.inventory.contains("Bronze bell") ? nil : "Need the bronze bell" }) { $0.inventory.append("Marsh cipher"); $0.renown += 2 },
            LongRoadChoice(title: "Wade through the tide", hint: "Lose 1 health; gain 5 silver", requirement: nil) { $0.health = max(1, $0.health - 1); $0.silver += 5 },
            LongRoadChoice(title: "Wait for daylight", hint: "Gain 1 supply and 1 resolve", requirement: nil) { $0.supplies += 1; $0.resolve += 1 }
        ]),
        LongRoadEvent(id: "market", region: "THE LONG ROAD · NIGHT MARKET", title: "The market that moves at midnight", body: "The market has appeared in a field that was empty at sundown. A merchant offers a knife that points toward unfinished promises.", ambience: "Canvas, coins, and distant singing", choices: [
            LongRoadChoice(title: "Buy the promise knife", hint: "Spend 5 silver; a power 3 Finesse weapon", requirement: { $0.owns("Promise knife") ? "Already owned" : ($0.silver >= 5 ? nil : "Need 5 silver") }) { state in state.silver -= 5; state.acquire("Promise knife") },
            LongRoadChoice(title: "Trade a story", hint: "Gain 2 renown and 1 supply", requirement: nil) { $0.renown += 2; $0.supplies += 1 },
            LongRoadChoice(title: "Play the bone dice", hint: "Gain 3 silver, but lose 1 resolve", requirement: nil) { $0.silver += 3; $0.resolve = max(0, $0.resolve - 1) }
        ]),
        LongRoadEvent(id: "watch", region: "THE LONG ROAD · OLD WATCHTOWER", title: "A watchtower with no stairs", body: "A tower stands above the dunes with no door at ground level. A rope bell dangles from its highest window, and there are fresh footprints in the sand beneath it.", ambience: "A rope tapping stone", choices: [
            LongRoadChoice(title: "Climb the cracked wall", hint: "Lose 1 health; gain 3 resolve", requirement: nil) { $0.health = max(1, $0.health - 1); $0.resolve += 3 },
            LongRoadChoice(title: "Build a signal fire", hint: "Spend 1 supply; gain 3 renown", requirement: { $0.supplies > 0 ? nil : "Need 1 supply" }) { $0.supplies -= 1; $0.renown += 3 },
            LongRoadChoice(title: "Follow the footprints", hint: "Gain 2 silver and a clue", requirement: nil) { $0.silver += 2; $0.inventory.append("Watchtower token") }
        ]),
        LongRoadEvent(id: "ferry", region: "THE LONG ROAD · BLACK FERRY", title: "The ferryman’s second question", body: "The River Vey has found you again. The ferryman has no cup this time, only a ledger full of names you recognise and one blank line at the bottom.", ambience: "Oars under black water", choices: [
            LongRoadChoice(title: "Write your name", hint: "Gain 3 resolve; lose 1 renown", requirement: nil) { $0.resolve += 3; $0.renown = max(0, $0.renown - 1) },
            LongRoadChoice(title: "Write a promise instead", hint: "Gain 3 renown", requirement: nil) { $0.renown += 3 },
            LongRoadChoice(title: "Pay the old fare", hint: "Spend 1 supply; gain 4 silver", requirement: { $0.supplies > 0 ? nil : "Need 1 supply" }) { $0.supplies -= 1; $0.silver += 4 }
        ]),
        LongRoadEvent(id: "camp", region: "THE LONG ROAD · WAYFIRE", title: "A wayfire with one empty seat", body: "Pilgrims, a tinker, and a Warden deserter share a fire at the roadside. They have left a seat open, and a pot of something that is mostly salt.", ambience: "Fat spitting in the fire", choices: [
            LongRoadChoice(title: "Sit and rest", hint: "Spend 1 supply; restore all health", requirement: { $0.supplies > 0 ? nil : "Need 1 supply" }) { s in s.supplies -= 1; s.health = s.maxHealth },
            LongRoadChoice(title: "Spar with the deserter", hint: "Lose 2 health; gain 6 XP", requirement: nil) { s in s.hurt(2); s.gainXP(6) },
            LongRoadChoice(title: "Buy the tinker’s salves", hint: "Spend 3 silver; gain 2 field salves", requirement: { $0.silver >= 3 ? nil : "Need 3 silver" }) { s in s.silver -= 3; s.inventory.append(contentsOf: ["Field salve", "Field salve"]) }
        ])
    ]

    /// Every fourth league is a fight. Foes scale with distance travelled.
    static func isAmbush(_ steps: Int) -> Bool { steps % 4 == 3 }

    static func ambush(at steps: Int) -> Encounter {
        let foes: [(String, String, String)] = [
            ("Road wolves", "A hungry pack out of the ash", "The pack leader lowers its head."),
            ("Ash bandits", "Masked, desperate, and well armed", "The bandit chief raises a hand to signal."),
            ("A drowned knight", "Rusted plate full of river water", "The knight lifts a sword furred with weed."),
            ("A bell-hound pack", "Dogs with silent bells in their throats", "Bells that do not ring swing at their necks.")
        ]
        let foe = foes[(steps / 4) % foes.count]
        let tier = steps / 8
        let loot = ["Pilgrim’s cudgel", "Boiled leather jerkin", "Harpoon spear", "Oilskin lamellar", "Bellhammer", "Tideglass sabre", "Hollin’s ringmail", "Reaver’s khopesh", "Miner’s maul", "Deep-forged plate", "Bellbreaker maul"]
        return Encounter(
            id: "longRoadAmbush\(steps)", name: foe.0, subtitle: foe.1,
            health: 8 + tier * 3, defense: 1 + min(3, tier / 2),
            moves: [
                EnemyMove(name: "Attack", telegraph: foe.2, damage: 3 + tier, kind: .strike),
                EnemyMove(name: "All-out assault", telegraph: "They commit everything to the next blow.", damage: 6 + tier, kind: .heavy),
                EnemyMove(name: "Circle", telegraph: "They pull back and circle, looking for an opening.", damage: 0, kind: .guarded)
            ],
            rewardSilver: 3 + tier * 2, rewardItem: loot[(steps / 4) % loot.count], rewardXP: 5 + tier * 2,
            victoryDestination: "", escapeDestination: "")
    }
}

struct LongRoadView: View {
    let exitAction: () -> Void
    @State private var state: GameState
    @State private var steps = UserDefaults.standard.integer(forKey: "longRoadSteps")
    @State private var log = UserDefaults.standard.stringArray(forKey: "longRoadLog") ?? []
    @State private var showCharacter = false

    private var event: LongRoadEvent { LongRoadEvents.all[steps % LongRoadEvents.all.count] }
    private var ambush: Encounter? { LongRoadEvents.isAmbush(steps) ? LongRoadEvents.ambush(at: steps) : nil }
    private var artID: String { "long-road-\(event.id)-\(steps)" }

    init(exitAction: @escaping () -> Void) {
        self.exitAction = exitAction
        _state = State(initialValue: LongRoadPersistence.restore())
    }

    var body: some View {
        NavigationStack {
            ZStack {
                SceneBackdrop(sceneID: artID)
                ScrollView {
                    VStack(alignment: .leading, spacing: 22) {
                        Text(ambush == nil ? event.region : "THE LONG ROAD · AMBUSH").font(.caption.weight(.bold)).tracking(1.4).foregroundStyle(.gold)
                        HStack(spacing: 10) {
                            Label("\(steps) leagues", systemImage: "map.fill")
                            Label("Lv \(state.level)", systemImage: "person.fill")
                            Label("\(state.health)/\(state.maxHealth)", systemImage: "heart.fill")
                            Label("\(state.supplies)", systemImage: "bag.fill")
                            Label("\(state.silver)", systemImage: "circle.fill")
                        }
                        .font(.caption.weight(.semibold)).foregroundStyle(.cream)
                        .accessibilityElement(children: .combine)
                        if let ambush {
                            CombatView(state: $state, encounter: ambush) { _, line in finishAmbush(line) }
                                .id(steps)
                        } else {
                            eventCard
                        }
                        if let latest = log.last { Label(latest, systemImage: "checkmark.seal.fill").font(.caption).foregroundStyle(.gold) }
                    }
                    .padding(20).frame(maxWidth: 680).frame(maxWidth: .infinity)
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { Button(action: exitAction) { Image(systemName: "arrow.left") }.accessibilityLabel("Return to main menu") }
                ToolbarItem(placement: .topBarTrailing) { Button { showCharacter = true } label: { Image(systemName: "shield.lefthalf.filled") }.accessibilityLabel("Open character and inventory") }
            }
            .sheet(isPresented: $showCharacter) { CharacterSheetView(state: $state) { LongRoadPersistence.save(state) } }
        }
        .tint(.gold).preferredColorScheme(.dark)
    }

    @ViewBuilder private var eventCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(event.title).font(.system(.title, design: .serif, weight: .bold)).foregroundStyle(.cream).accessibilityAddTraits(.isHeader)
            Text(event.body).font(.body.leading(.loose)).foregroundStyle(.cream.opacity(0.94))
            Label(event.ambience, systemImage: "ear.fill").font(.footnote).foregroundStyle(.mist)
        }
        .padding(24)
        .background(.panel, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 24).stroke(.gold.opacity(0.26)))
        Text("Choose your road").font(.headline).foregroundStyle(.cream)
        ForEach(event.choices) { choice in
            Button { choose(choice) } label: {
                VStack(alignment: .leading, spacing: 5) {
                    Text(choice.title).font(.headline)
                    Text(choice.hint).font(.subheadline).foregroundStyle(.mist)
                    if let reason = choice.requirement?(state) { Label(reason, systemImage: "lock.fill").font(.caption).foregroundStyle(.ember) }
                }.frame(maxWidth: .infinity, alignment: .leading)
            }
            .buttonStyle(ChoiceButtonStyle())
            .disabled(choice.requirement?(state) != nil)
        }
    }

    private func choose(_ choice: LongRoadChoice) {
        choice.effect(&state)
        state.gainXP(1)
        advance("League \(steps + 1): \(choice.title)")
    }

    private func finishAmbush(_ line: String) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            advance("League \(steps + 1): \(line)")
        }
    }

    private func advance(_ entry: String) {
        steps += 1
        log.append(entry)
        log = Array(log.suffix(20))
        let defaults = UserDefaults.standard
        defaults.set(steps, forKey: "longRoadSteps")
        defaults.set(log, forKey: "longRoadLog")
        LongRoadPersistence.save(state)
        UIAccessibility.post(notification: .screenChanged, argument: ambush?.name ?? event.title)
    }
}

enum LongRoadPersistence {
    private static let defaults = UserDefaults.standard
    private static let key = "longRoadSaveV3"

    static func restore() -> GameState {
        if let data = defaults.data(forKey: key), let state = try? JSONDecoder().decode(GameState.self, from: data) {
            return state
        }
        var state = GameState()
        guard defaults.bool(forKey: "longRoadHasSave") else { return state }
        state.health = max(1, defaults.integer(forKey: "longRoadHealth"))
        state.resolve = defaults.integer(forKey: "longRoadResolve")
        state.supplies = defaults.integer(forKey: "longRoadSupplies")
        state.silver = defaults.integer(forKey: "longRoadSilver")
        state.renown = defaults.integer(forKey: "longRoadRenown")
        if let w = defaults.string(forKey: "longRoadWeapon"), GearBook.find(w) != nil { state.acquire(w) }
        state.inventory = defaults.stringArray(forKey: "longRoadInventory") ?? state.inventory
        return state
    }

    static func save(_ state: GameState) {
        if let data = try? JSONEncoder().encode(state) { defaults.set(data, forKey: key) }
        defaults.set(true, forKey: "longRoadHasSave")
    }
}
