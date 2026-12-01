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
            body: "At the cliff’s edge, the lighthouse lens waits beneath a veil of soot. You have enough to make one choice: light it for the coast, or turn its beam inland and guide the lost home.",
            ambience: "Storm at the glass", choices: [
                Choice(title: "Light the coastward beacon", hint: "End the journey with hope beyond the water", destination: "coastEnd") { $0.renown += 2 },
                Choice(title: "Turn the light toward home", hint: "End the journey guiding the lost", destination: "homeEnd") { $0.resolve += 2 }
            ]),
        "coastEnd": Scene(id: "coastEnd", chapter: "EPILOGUE", title: "The coast answers", body: "The beam sweeps across black water. One by one, distant lamps wake and answer. Your road is not over, but nobody will walk it unseen tonight.", ambience: "Many bells", choices: []),
        "homeEnd": Scene(id: "homeEnd", chapter: "EPILOGUE", title: "A road made visible", body: "The beam turns inland. In the ash flats, doorways open and figures begin to move toward one another. You stay until the first family finds its way home.", ambience: "Voices in the dawn", choices: [])
    ]
}
