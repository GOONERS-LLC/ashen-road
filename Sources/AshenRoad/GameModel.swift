import Foundation

struct Choice: Identifiable {
    let id = UUID()
    let title: String
    let hint: String
    let destination: String
    let consequence: (inout GameState) -> Void
}

struct Scene {
    let id: String
    let chapter: String
    let title: String
    let body: String
    let ambience: String
    let choices: [Choice]
}

struct GameState {
    var resolve = 3
    var supplies = 2
    var renown = 0
    var visited: [String] = ["wake"]
    var history: [String] = []
}

enum Story {
    static let scenes: [String: Scene] = [
        "wake": Scene(
            id: "wake", chapter: "CHAPTER I · THE CINDER ROAD", title: "Where the bells went quiet",
            body: "Dawn crawls over the ash flats. Beyond the broken milestone, the road splits around a village whose windows have all been painted black. A bronze bell lies half-buried at your feet, still warm from last night’s storm.",
            ambience: "Wind over cinders", choices: [
                Choice(title: "Enter the silent village", hint: "Seek shelter and answers", destination: "village") { $0.renown += 1 },
                Choice(title: "Follow the river east", hint: "A longer, safer-looking path", destination: "river") { $0.supplies += 1 },
                Choice(title: "Ring the bronze bell", hint: "Risk calling whoever is listening", destination: "bell") { $0.resolve += 1 }
            ]),
        "village": Scene(
            id: "village", chapter: "CHAPTER I · THE CINDER ROAD", title: "The black-windowed inn",
            body: "Inside the inn, a child has chalked a map across the floorboards. It marks the old lighthouse with a circle and one word: HOME. Upstairs, someone coughs behind a locked door.",
            ambience: "Floorboards settling", choices: [
                Choice(title: "Follow the chalk map", hint: "Travel toward the lighthouse", destination: "lighthouse") { $0.supplies -= 1 },
                Choice(title: "Knock on the locked door", hint: "Offer aid to a stranger", destination: "stranger") { $0.renown += 2 },
                Choice(title: "Leave before dark", hint: "Return to the river path", destination: "river") { _ in }
            ]),
        "river": Scene(
            id: "river", chapter: "CHAPTER II · SALT AND IRON", title: "A river that remembers",
            body: "The river carries flecks of copper instead of foam. A ferryman waits beneath a red sail, rowing in place against a current that does not move. He holds out an empty cup.",
            ambience: "Slow water", choices: [
                Choice(title: "Give the ferryman a ration", hint: "Spend 1 supply to cross", destination: "lighthouse") { $0.supplies = max(0, $0.supplies - 1); $0.renown += 1 },
                Choice(title: "Ask what the river remembers", hint: "Gain resolve from its answer", destination: "memory") { $0.resolve += 1 },
                Choice(title: "Walk the bank alone", hint: "Keep your supplies", destination: "lighthouse") { _ in }
            ]),
        "bell": Scene(
            id: "bell", chapter: "CHAPTER I · THE CINDER ROAD", title: "The answering note",
            body: "The bell gives one clear note. Far away, another answers from the sea. The ash around you shivers into the shape of footprints, all leading east.",
            ambience: "A fading bell", choices: [
                Choice(title: "Follow the fresh footprints", hint: "Trust the sign", destination: "lighthouse") { $0.renown += 1 },
                Choice(title: "Hide the bell in your pack", hint: "Keep its secret close", destination: "village") { $0.supplies += 1 }
            ]),
        "stranger": Scene(
            id: "stranger", chapter: "CHAPTER II · SALT AND IRON", title: "A keeper without a flame",
            body: "The door opens onto a woman in a salt-stained coat. She was once keeper of the lighthouse. Its flame is gone, she says, but the people beyond the water still wait for it.",
            ambience: "Rain beginning", choices: [
                Choice(title: "Promise to relight the beacon", hint: "Take the keeper’s charge", destination: "lighthouse") { $0.resolve += 1 },
                Choice(title: "Ask for a safer route", hint: "Learn the river crossing", destination: "river") { _ in }
            ]),
        "memory": Scene(
            id: "memory", chapter: "CHAPTER II · SALT AND IRON", title: "The ferryman’s memory",
            body: "“It remembers every promise,” he says. “The kind that carry you, and the kind that drown you.” He points to a cliff where a dead lighthouse leans into the cloudbank.",
            ambience: "Oars against water", choices: [
                Choice(title: "Take the river crossing", hint: "Step into the ferryman’s boat", destination: "lighthouse") { $0.supplies = max(0, $0.supplies - 1) },
                Choice(title: "Keep walking east", hint: "Let the river keep its price", destination: "lighthouse") { _ in }
            ]),
        "lighthouse": Scene(
            id: "lighthouse", chapter: "CHAPTER III · A LIGHT KEPT", title: "The last beacon",
            body: "At the cliff’s edge, the lighthouse lens waits beneath a veil of soot. The keeper was right: the flame is gone. Below, a wrecked signal tower and a smuggler’s camp offer two dangerous ways to bring it back.",
            ambience: "Storm at the glass", choices: [
                Choice(title: "Search the fallen signal tower", hint: "Recover a lost relay from the cliffs", destination: "tower") { $0.resolve += 1 },
                Choice(title: "Parley with the smugglers", hint: "Trade words instead of steel", destination: "smugglers") { $0.renown += 1 },
                Choice(title: "Descend into the sea vault", hint: "Spend supplies for a sure path", destination: "vault") { $0.supplies = max(0, $0.supplies - 1) }
            ]),
        "tower": Scene(
            id: "tower", chapter: "CHAPTER III · A LIGHT KEPT", title: "The voice in the wires",
            body: "The fallen tower is still alive beneath the salt. A voice crackles from its copper throat: a cartographer trapped beyond the stormline. She can guide you to the flame chamber if you leave the relay awake.",
            ambience: "Static under rain", choices: [
                Choice(title: "Leave the relay awake", hint: "Keep the cartographer’s signal alive", destination: "flame") { $0.renown += 2 },
                Choice(title: "Take its copper heart", hint: "Carry power for the lighthouse", destination: "flame") { $0.supplies += 1 }
            ]),
        "smugglers": Scene(
            id: "smugglers", chapter: "CHAPTER III · A LIGHT KEPT", title: "The red-sailed captain",
            body: "Captain Iven listens without laughing. His crew stole lamp oil to keep refugees warm in the caves. He offers it all, but only if you promise the beam will lead no warships to their shore.",
            ambience: "Canvas snapping", choices: [
                Choice(title: "Give the captain your word", hint: "Win a difficult ally", destination: "flame") { $0.resolve += 1; $0.renown += 1 },
                Choice(title: "Demand the oil for the coast", hint: "Choose duty over trust", destination: "flame") { $0.supplies += 2 }
            ]),
        "vault": Scene(
            id: "vault", chapter: "CHAPTER III · A LIGHT KEPT", title: "A door beneath the tide",
            body: "The sea vault opens only during the pull of the moon. Inside, old beacon mirrors hang above a flooded stair. In their faces you see every road you chose not to take.",
            ambience: "Tide against stone", choices: [
                Choice(title: "Carry a mirror to the lens", hint: "Strengthen the beacon", destination: "flame") { $0.resolve += 2 },
                Choice(title: "Study the reflected roads", hint: "Learn what the Quiet has hidden", destination: "flame") { $0.renown += 1 }
            ]),
        "flame": Scene(
            id: "flame", chapter: "CHAPTER IV · THE CHOICE OF LIGHT", title: "The flame chamber",
            body: "The chamber wakes around you. One small fire is enough for one purpose. Beyond the glass: the coast, the inland roads, and far out at sea a single answering lamp.",
            ambience: "A furnace breathing", choices: [
                Choice(title: "Light the coastward beacon", hint: "Guide the ships and distant shore", destination: "coastEnd") { $0.renown += 2 },
                Choice(title: "Turn the light toward home", hint: "Guide the lost across the ash flats", destination: "homeEnd") { $0.resolve += 2 },
                Choice(title: "Send one narrow beam to the sea", hint: "Answer the unknown lamp", destination: "seaEnd") { $0.supplies = max(0, $0.supplies - 1) }
            ]),
        "coastEnd": Scene(id: "coastEnd", chapter: "EPILOGUE", title: "The coast answers", body: "The beam sweeps across black water. One by one, distant lamps wake and answer. Your road is not over, but nobody will walk it unseen tonight.", ambience: "Many bells", choices: []),
        "homeEnd": Scene(id: "homeEnd", chapter: "EPILOGUE", title: "A road made visible", body: "The beam turns inland. In the ash flats, doorways open and figures begin to move toward one another. You stay until the first family finds its way home.", ambience: "Voices in the dawn", choices: []),
        "seaEnd": Scene(id: "seaEnd", chapter: "EPILOGUE", title: "A light returned", body: "Your narrow beam crosses the water. For a long time, nothing. Then the distant lamp answers twice—the old signal for safe passage. Somewhere beyond the storm, another road is waiting.", ambience: "A far-off horn", choices: [])
    ]
}
