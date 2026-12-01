import Foundation

// MARK: - Attributes and stat checks

enum Stat: String, Codable, CaseIterable, Identifiable {
    case might, finesse, wits, presence

    var id: String { rawValue }
    var label: String { rawValue.capitalized }
    var icon: String {
        switch self {
        case .might: return "hammer.fill"
        case .finesse: return "wind"
        case .wits: return "brain.head.profile"
        case .presence: return "person.wave.2.fill"
        }
    }
    var detail: String {
        switch self {
        case .might: return "Damage with heavy weapons. Breaking, lifting, enduring."
        case .finesse: return "Damage with light weapons. Climbing, locks, escaping fights."
        case .wits: return "Ember art damage and staves. Lore, riddles, reading people."
        case .presence: return "Persuading, commanding, swearing oaths, leading others."
        }
    }
}

/// A plain attribute gate. No dice: if your attribute meets the threshold, the option is open.
struct StatCheck {
    let stat: Stat
    let threshold: Int

    init(_ stat: Stat, _ threshold: Int) {
        self.stat = stat
        self.threshold = threshold
    }

    func passes(_ state: GameState) -> Bool { state.stat(stat) >= threshold }

    func label(for state: GameState) -> String {
        passes(state) ? "\(stat.label) \(threshold)" : "Needs \(stat.label) \(threshold) · you have \(state.stat(stat))"
    }
}

struct Choice: Identifiable {
    let id = UUID()
    let title: String
    let hint: String
    let destination: String
    let requirement: ((GameState) -> String?)?
    let check: StatCheck?
    let journalEntry: String?
    let consequence: (inout GameState) -> Void

    init(title: String, hint: String, destination: String, requirement: ((GameState) -> String?)? = nil, check: StatCheck? = nil, journalEntry: String? = nil, consequence: @escaping (inout GameState) -> Void) {
        self.title = title
        self.hint = hint
        self.destination = destination
        self.requirement = requirement
        self.check = check
        self.journalEntry = journalEntry
        self.consequence = consequence
    }

    func lockReason(_ state: GameState) -> String? {
        if let reason = requirement?(state) { return reason }
        if let check = check, !check.passes(state) { return check.label(for: state) }
        return nil
    }
}

/// Reusable requirement closures. A locked choice stays visible and shows its reason.
enum Need {
    static func supplies(_ n: Int) -> (GameState) -> String? { { $0.supplies >= n ? nil : "Need \(n) \(n == 1 ? "supply" : "supplies")" } }
    static func silver(_ n: Int) -> (GameState) -> String? { { $0.silver >= n ? nil : "Need \(n) silver" } }
    static func resolve(_ n: Int) -> (GameState) -> String? { { $0.resolve >= n ? nil : "Need \(n) resolve" } }
    static func item(_ name: String) -> (GameState) -> String? { { $0.inventory.contains(name) || $0.owns(name) ? nil : "Need \(name)" } }
    static func flag(_ flag: String, _ reason: String) -> (GameState) -> String? { { $0.has(flag) ? nil : reason } }
    static func notFlag(_ flag: String, _ reason: String) -> (GameState) -> String? { { $0.has(flag) ? reason : nil } }
    static func noneOf(_ flags: [String], _ reason: String) -> (GameState) -> String? {
        { s in
            for f in flags where s.has(f) { return reason }
            return nil
        }
    }
    static func origin(_ origin: String, _ label: String) -> (GameState) -> String? { { $0.origin == origin ? nil : "\(label) origin only" } }
}

struct StoryScene {
    let id: String
    let chapter: String
    let title: String
    let body: String
    let ambience: String
    let choices: [Choice]
}

// MARK: - Player state

struct GameState: Codable {
    var health = 10
    var maxHealth = 10
    var resolve = 3
    var supplies = 2
    var silver = 8
    var renown = 0
    var weapon = "Ash knife"
    var armor = "Road-worn coat"
    var trinket: String? = nil
    var gear: [String] = ["Ash knife", "Road-worn coat"]
    var inventory = ["Bronze bell", "Field salve"]
    var companions: [String] = []
    var visited: [String] = ["origin"]
    var history: [String] = []
    var choiceLog: [String] = []
    var achievements: [String] = []
    var stats: [String: Int] = ["might": 3, "finesse": 3, "wits": 3, "presence": 3]
    var level = 1
    var xp = 0
    var statPoints = 0
    var flags: [String] = []
    var victories = 0
    var checksPassed = 0
    var origin: String? = nil

    var companion: String? { companions.first }
    var xpToNext: Int { 8 + level * 6 }

    var weaponGear: Gear { GearBook.find(weapon) ?? GearBook.fallbackWeapon }
    var armorGear: Gear? { GearBook.find(armor) }
    var trinketGear: Gear? {
        guard let trinket = trinket else { return nil }
        return GearBook.find(trinket)
    }
    var weaponPower: Int { weaponGear.power }
    var armorValue: Int { armorGear?.power ?? 0 }

    func baseStat(_ s: Stat) -> Int { stats[s.rawValue] ?? 0 }

    /// Base attribute plus bonuses from every equipped item.
    func stat(_ s: Stat) -> Int {
        var total = baseStat(s)
        let equipped: [Gear] = [weaponGear, armorGear, trinketGear].compactMap { $0 }
        for item in equipped {
            if let bonus = item.bonus, bonus.stat == s { total += bonus.amount }
        }
        return max(0, total)
    }

    mutating func raise(_ s: Stat, by n: Int = 1) { stats[s.rawValue, default: 0] += n }
    func has(_ flag: String) -> Bool { flags.contains(flag) }
    mutating func mark(_ flag: String) { if !flags.contains(flag) { flags.append(flag) } }
    func travelsWith(_ name: String) -> Bool { companions.contains(name) }
    mutating func recruit(_ name: String) { if !companions.contains(name) { companions.append(name) } }
    mutating func hurt(_ n: Int) { health = max(1, health - n) }
    mutating func heal(_ n: Int) { health = min(maxHealth, health + n) }
    mutating func spendSupplies(_ n: Int) { supplies = max(0, supplies - n) }
    mutating func removeItem(_ name: String) { if let i = inventory.firstIndex(of: name) { inventory.remove(at: i) } }
    func owns(_ name: String) -> Bool { gear.contains(name) }

    /// Catalog gear goes to the armoury and is equipped if it beats what you carry. Anything else goes in the pack.
    mutating func acquire(_ name: String) {
        guard let item = GearBook.find(name) else {
            inventory.append(name)
            return
        }
        if !gear.contains(name) { gear.append(name) }
        switch item.slot {
        case .weapon:
            if item.power > weaponPower { weapon = name }
        case .armor:
            if item.power > armorValue { armor = name }
        case .trinket:
            if trinket == nil { trinket = name }
        }
    }

    mutating func equip(_ item: Gear) {
        guard gear.contains(item.name) else { return }
        switch item.slot {
        case .weapon: weapon = item.name
        case .armor: armor = item.name
        case .trinket: trinket = item.name
        }
    }

    @discardableResult
    mutating func gainXP(_ n: Int) -> Bool {
        xp += n
        var leveled = false
        while xp >= xpToNext {
            xp -= xpToNext
            level += 1
            maxHealth += 2
            health = min(maxHealth, health + 2)
            statPoints += 1
            leveled = true
        }
        return leveled
    }
}

// MARK: - Combat data

enum EnemyMoveKind {
    case strike, heavy, guarded, drain
}

struct EnemyMove {
    let name: String
    let telegraph: String
    let damage: Int
    let kind: EnemyMoveKind
}

struct Encounter: Identifiable {
    let id: String
    let name: String
    let subtitle: String
    let health: Int
    let defense: Int
    let moves: [EnemyMove]
    let rewardSilver: Int
    let rewardItem: String?
    let rewardXP: Int
    let victoryDestination: String
    let escapeDestination: String
    let victoryFlag: String?

    init(id: String, name: String, subtitle: String, health: Int, defense: Int, moves: [EnemyMove], rewardSilver: Int, rewardItem: String?, rewardXP: Int, victoryDestination: String, escapeDestination: String, victoryFlag: String? = nil) {
        self.id = id
        self.name = name
        self.subtitle = subtitle
        self.health = health
        self.defense = defense
        self.moves = moves
        self.rewardSilver = rewardSilver
        self.rewardItem = rewardItem
        self.rewardXP = rewardXP
        self.victoryDestination = victoryDestination
        self.escapeDestination = escapeDestination
        self.victoryFlag = victoryFlag
    }
}

// MARK: - Quests

struct Quest: Identifiable {
    let id: String
    let title: String
    let detail: String
    let startFlags: [String]
    let doneFlags: [String]

    func isDone(_ s: GameState) -> Bool {
        for f in doneFlags where s.has(f) { return true }
        return false
    }

    func isStarted(_ s: GameState) -> Bool {
        for f in startFlags where s.has(f) { return true }
        return false
    }

    func isActive(_ s: GameState) -> Bool { isStarted(s) && !isDone(s) }
}

enum QuestBook {
    static let all: [Quest] = [
        Quest(id: "beacon", title: "The Last Beacon", detail: "Relight the lighthouse on the coast cliffs, and choose who the light is for.", startFlags: ["main_open"], doneFlags: ["game_over"]),
        Quest(id: "oil", title: "Oil and Tithe", detail: "Someone in Greywater is stealing the Wardens’ oil. Decide who deserves the light.", startFlags: ["tithe_quest", "rumor_oil"], doneFlags: ["sided_wardens", "sided_union", "both_cheated", "feud_burned"]),
        Quest(id: "eelwife", title: "The Eel-Wife’s Due", detail: "Headman Osk of Mirefen wants his daughter Wenna back from the deep pool.", startFlags: ["q_eelwife"], doneFlags: ["eelwife_slain", "eelwife_bargain", "wenna_freed"]),
        Quest(id: "caravan", title: "Across the Glass", detail: "Caravan master Sefa Imrah needs her salt caravan brought through reaver country.", startFlags: ["q_caravan"], doneFlags: ["caravan_done"]),
        Quest(id: "hart", title: "The White Hart", detail: "Kesh of the Thornwood lodge wants the white hart for the winter larder.", startFlags: ["q_hart"], doneFlags: ["hart_slain", "hart_spared"]),
        Quest(id: "burners", title: "Smoke over the Burners", detail: "Deserters are raiding the charcoal-burners of Thornwood.", startFlags: ["q_burners"], doneFlags: ["burners_saved", "burners_fought"]),
        Quest(id: "barrow", title: "The King-Under-Turf", detail: "Something in the Highmoor barrows is waking. The old warden cannot hold it.", startFlags: ["q_barrow"], doneFlags: ["barrow_slain", "crown_herald", "barrow_rested"]),
        Quest(id: "strike", title: "The Hollow Strike", detail: "Iron Hollow’s miners plan to down tools against Corvane Dask.", startFlags: ["q_strike"], doneFlags: ["miners_free", "sided_dask"]),
        Quest(id: "psalter", title: "The Abbess’s Psalter", detail: "Sister Maud wants the drowned abbess’s book of names brought up from the crypt.", startFlags: ["q_psalter"], doneFlags: ["psalter_kept", "psalter_burned", "psalter_taken"])
    ]
}

// MARK: - Achievements

struct Achievement: Identifiable {
    let id: String
    let title: String
    let detail: String
}

enum AchievementBook {
    static let regionHubs = ["greywater", "mirefen", "dunes", "thornwood", "barrows", "ironHollow", "abbey"]

    static let all = [
        Achievement(id: "roadkeeper", title: "Roadkeeper", detail: "Reach 8 renown by helping people on the road."),
        Achievement(id: "ironhand", title: "Iron Hand", detail: "Wield a weapon with power 5."),
        Achievement(id: "keeper", title: "Keeper’s Echo", detail: "Recover the keeper’s bell."),
        Achievement(id: "company", title: "Two at the Wheel", detail: "Travel with Nessa."),
        Achievement(id: "wellProvisioned", title: "Well Provisioned", detail: "Hold 4 supplies at once."),
        Achievement(id: "network", title: "A Thousand Small Lights", detail: "Build the network ending."),
        Achievement(id: "bloodied", title: "Bloodied", detail: "Win 5 fights."),
        Achievement(id: "pitChampion", title: "Champion of the Gutter", detail: "Beat the champion of the Greywater pit."),
        Achievement(id: "silverTongue", title: "Every Lock Has a Key", detail: "Take 10 attribute-gated choices in one journey."),
        Achievement(id: "turncoat", title: "Both Sides of the Coin", detail: "Cheat both the Wardens and the Union."),
        Achievement(id: "bellbreaker", title: "The Bells Ring Again", detail: "End the Bellwright’s silence, by any means."),
        Achievement(id: "seasoned", title: "Seasoned", detail: "Reach level 5."),
        Achievement(id: "wanderer", title: "Every Road Walked", detail: "Visit all 7 regions of the open road."),
        Achievement(id: "armoury", title: "Armed to the Teeth", detail: "Own 12 pieces of gear."),
        Achievement(id: "questor", title: "Loose Ends", detail: "Finish 6 side quests.")
    ]

    static func update(_ state: inout GameState) {
        var unlocked = Set(state.achievements)
        if state.renown >= 8 { unlocked.insert("roadkeeper") }
        if state.weaponPower >= 5 { unlocked.insert("ironhand") }
        if state.inventory.contains("Keeper’s bell") { unlocked.insert("keeper") }
        if state.travelsWith("Nessa") { unlocked.insert("company") }
        if state.supplies >= 4 { unlocked.insert("wellProvisioned") }
        if state.visited.contains("networkEnd") { unlocked.insert("network") }
        if state.victories >= 5 { unlocked.insert("bloodied") }
        if state.has("pit_champion") { unlocked.insert("pitChampion") }
        if state.checksPassed >= 10 { unlocked.insert("silverTongue") }
        if state.has("both_cheated") { unlocked.insert("turncoat") }
        if state.has("bellwright_slain") || state.has("bellwright_freed") || state.has("bellwright_ally") { unlocked.insert("bellbreaker") }
        if state.level >= 5 { unlocked.insert("seasoned") }
        var allRegions = true
        for hub in regionHubs where !state.visited.contains(hub) { allRegions = false }
        if allRegions { unlocked.insert("wanderer") }
        if state.gear.count >= 12 { unlocked.insert("armoury") }
        var finished = 0
        for quest in QuestBook.all where quest.id != "beacon" && quest.isDone(state) { finished += 1 }
        if finished >= 6 { unlocked.insert("questor") }
        state.achievements = AchievementBook.all.map(\.id).filter(unlocked.contains)
    }
}

// MARK: - Story assembly

enum Story {
    static let startScene = "origin"

    static let scenes: [String: StoryScene] = {
        var all: [String: StoryScene] = [:]
        let parts: [[StoryScene]] = [chapterOne, chapterTwo, chapterThree, greywater, finale, endings, openRoad, mirefen, dunes, thornwood, barrows, ironHollow, abbey]
        for part in parts {
            for scene in part { all[scene.id] = scene }
        }
        return all
    }()

    static let encounters: [String: Encounter] = {
        var map: [String: Encounter] = [:]
        for e in mainEncounters + worldEncounters { map[e.id] = e }
        return map
    }()
}
