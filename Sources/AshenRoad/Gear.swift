import Foundation

enum GearSlot: String, Codable, CaseIterable {
    case weapon, armor, trinket

    var label: String {
        switch self {
        case .weapon: return "Weapons"
        case .armor: return "Armour"
        case .trinket: return "Trinkets"
        }
    }
}

struct StatBonus {
    let stat: Stat
    let amount: Int
}

/// One piece of equipment. Weapons use `power` for damage and add the `scaling` attribute above 2.
/// Armour uses `power` as guard. Trinkets give an attribute bonus.
struct Gear: Identifiable {
    let name: String
    let slot: GearSlot
    let power: Int
    let scaling: Stat
    let bonus: StatBonus?
    let price: Int
    let detail: String

    var id: String { name }

    init(_ name: String, _ slot: GearSlot, power: Int = 0, scaling: Stat = .might, bonus: StatBonus? = nil, price: Int, _ detail: String) {
        self.name = name
        self.slot = slot
        self.power = power
        self.scaling = scaling
        self.bonus = bonus
        self.price = price
        self.detail = detail
    }

    var summary: String {
        var parts: [String] = []
        switch slot {
        case .weapon: parts.append("Power \(power), scales with \(scaling.label)")
        case .armor: parts.append("Guard \(power)")
        case .trinket: break
        }
        if let bonus = bonus { parts.append("\(bonus.amount >= 0 ? "+" : "")\(bonus.amount) \(bonus.stat.label)") }
        return parts.joined(separator: " · ")
    }
}

enum GearBook {
    static let fallbackWeapon = Gear("Bare hands", .weapon, power: 0, price: 0, "Nothing at all.")

    static let all: [Gear] = [
        // Weapons
        Gear("Ash knife", .weapon, power: 1, scaling: .finesse, price: 0, "A short knife black with old ash. Better than nothing, barely."),
        Gear("Notched falchion", .weapon, power: 2, price: 0, "A company blade with more notches than kills, they say."),
        Gear("Pilgrim’s cudgel", .weapon, power: 2, price: 4, "Ash-wood, iron-shod, blessed by nobody in particular."),
        Gear("Promise knife", .weapon, power: 3, scaling: .finesse, price: 5, "It points toward unfinished promises. It also cuts."),
        Gear("Marsh-steel hook", .weapon, power: 3, scaling: .finesse, price: 0, "Torn from a mire-stalker. Still wet, somehow."),
        Gear("Harpoon spear", .weapon, power: 3, scaling: .finesse, price: 6, "Long reach and a barbed head. Built for things bigger than you."),
        Gear("Bellhammer", .weapon, power: 3, price: 7, "A bell-founder’s hammer. It rings when it lands."),
        Gear("Wenna’s fish-knife", .weapon, power: 3, scaling: .finesse, price: 0, "A gutting blade given in thanks. Wickedly sharp."),
        Gear("Bog-iron mace", .weapon, power: 4, price: 0, "Pulled from a drowned shrine. Heavy with peat and old prayers."),
        Gear("Tideglass sabre", .weapon, power: 4, scaling: .finesse, price: 12, "Green glass folded into steel. Light as a breath."),
        Gear("Bell-bronze longsword", .weapon, power: 4, price: 12, "Cast by Hollin from a village bell. It hums in the scabbard."),
        Gear("Glass-edge scimitar", .weapon, power: 4, scaling: .finesse, price: 0, "A caravan blade with an edge of fused desert glass."),
        Gear("Reaver’s khopesh", .weapon, power: 4, price: 11, "A hooked sword of the dune reavers, meant for pulling riders down."),
        Gear("Briarwood staff", .weapon, power: 4, scaling: .wits, price: 0, "A living staff from the Briar Mother. Thorns grow back when cut."),
        Gear("Hart-horn spear", .weapon, power: 5, scaling: .finesse, price: 0, "Tipped with the white hart’s horn. Some say it is unlucky."),
        Gear("Rook’s pick", .weapon, power: 5, price: 0, "Abel Rook’s mining pick, given to whoever freed the Hollow."),
        Gear("Miner’s maul", .weapon, power: 5, price: 18, "A two-handed ore-breaker from the Dask foundry."),
        Gear("Ember-glass rod", .weapon, power: 5, scaling: .wits, price: 16, "A fire-mage’s focus from the old empire. Warm to the touch."),
        Gear("Sunsteel glaive", .weapon, power: 6, price: 0, "From the Temple of the Hours. The blade holds a little daylight."),
        Gear("Grave-iron greatsword", .weapon, power: 6, price: 0, "The King-Under-Turf’s own sword. Cold enough to burn."),
        Gear("Bellbreaker maul", .weapon, power: 6, price: 22, "Hollin’s masterwork. It rings loud enough to wake the dead."),
        Gear("Undertow trident", .weapon, power: 6, scaling: .finesse, price: 0, "The drowned abbess’s trident. The tide pulls where it points."),

        // Armour
        Gear("Road-worn coat", .armor, power: 1, price: 0, "Wool and ash. It has kept out worse weather than this."),
        Gear("Boiled leather jerkin", .armor, power: 2, price: 4, "Stiff, ugly, and surprisingly hard to cut."),
        Gear("Company lamellar", .armor, power: 2, price: 0, "Your old free company’s plates, laced with fresh cord."),
        Gear("Oilskin lamellar", .armor, power: 3, price: 7, "Waxed plates that shed rain and knives equally well."),
        Gear("Reed-weave cuirass", .armor, power: 3, bonus: StatBonus(stat: .finesse, amount: 1), price: 8, "Mirefen reeds woven tight as iron, and much lighter."),
        Gear("Glassweave robe", .armor, power: 3, bonus: StatBonus(stat: .wits, amount: 1), price: 10, "Nomad cloth spun with glass thread. It keeps the mind cool."),
        Gear("Barrow-raider’s mail", .armor, power: 4, price: 0, "Taken from a grave-robber who did not get out."),
        Gear("Hollin’s ringmail", .armor, power: 4, price: 12, "Bronze rings that chime softly when you move."),
        Gear("Undertow mail", .armor, power: 4, bonus: StatBonus(stat: .presence, amount: 1), price: 14, "Abbey mail, sea-green and blessed against drowning."),
        Gear("Bellwright’s coat", .armor, power: 5, bonus: StatBonus(stat: .presence, amount: 1), price: 0, "A coat of bell-tongues, sewn edge to edge. Nothing about it is quiet now."),
        Gear("Deep-forged plate", .armor, power: 6, bonus: StatBonus(stat: .finesse, amount: -1), price: 24, "Iron Hollow plate, thick as a door. Slow, but almost nothing gets through."),
        Gear("Barrow-king’s mail", .armor, power: 6, price: 0, "The old king’s burial mail, given freely by the dead."),

        // Trinkets
        Gear("Hound’s throat-bell", .trinket, bonus: StatBonus(stat: .finesse, amount: 1), price: 0, "A silent bell from a cinder hound’s throat."),
        Gear("Saltback tusk", .trinket, bonus: StatBonus(stat: .might, amount: 1), price: 0, "A barnacled tusk worn on a cord. Dune folk say it gives a strong back."),
        Gear("Pack-mother’s fang", .trinket, bonus: StatBonus(stat: .wits, amount: 1), price: 0, "A yellow fang on a cord. Wren says hunters who wear one dream of where the hounds go."),
        Gear("Champion’s belt", .trinket, bonus: StatBonus(stat: .might, amount: 1), price: 0, "The Greywater pit’s prize. Everybody in Greywater knows it."),
        Gear("Pell’s bitterroot charm", .trinket, bonus: StatBonus(stat: .might, amount: 1), price: 6, "A knot of bitter root. Chew it before a fight."),
        Gear("Eel-Wife’s pearl", .trinket, bonus: StatBonus(stat: .wits, amount: 1), price: 0, "Black, cold, and the size of an eye."),
        Gear("Sand-wind wraps", .trinket, bonus: StatBonus(stat: .finesse, amount: 1), price: 8, "Nomad hand-wraps that never slip."),
        Gear("Ember-glass lens", .trinket, bonus: StatBonus(stat: .wits, amount: 1), price: 0, "A hermit’s lens of fused sand. The world looks sharper through it."),
        Gear("Thorn circlet", .trinket, bonus: StatBonus(stat: .presence, amount: 1), price: 0, "A ring of living thorn. People find it hard to look away."),
        Gear("Barrow-warden’s lantern", .trinket, bonus: StatBonus(stat: .wits, amount: 1), price: 9, "Its light shows writing other lights miss."),
        Gear("Slag-iron gauntlets", .trinket, bonus: StatBonus(stat: .might, amount: 1), price: 0, "Torn from the Slag Engine’s fists."),
        Gear("Abbess’s rosary", .trinket, bonus: StatBonus(stat: .presence, amount: 1), price: 0, "Sea-glass beads. The sisters bow when they see it."),
        Gear("Hart’s blessing", .trinket, bonus: StatBonus(stat: .presence, amount: 1), price: 0, "A white hair from the hart, braided into a ring."),
        Gear("Crown of the Turf", .trinket, bonus: StatBonus(stat: .presence, amount: 2), price: 0, "An iron crown from under the hill. The dead kneel to it.")
    ]

    static let byName: [String: Gear] = {
        var map: [String: Gear] = [:]
        for g in all { map[g.name] = g }
        return map
    }()

    static func find(_ name: String) -> Gear? { byName[name] }
}

/// Shop helpers turn catalog entries into ordinary story choices.
enum Shop {
    static func buy(_ name: String, returnTo destination: String) -> Choice {
        let item = GearBook.find(name) ?? Gear(name, .trinket, price: 0, "")
        return Choice(title: "Buy \(item.name)", hint: "\(item.price) silver · \(item.summary). \(item.detail)", destination: destination, requirement: { s in
            if s.owns(item.name) { return "Already owned" }
            return s.silver >= item.price ? nil : "Need \(item.price) silver"
        }, journalEntry: "You bought \(item.name).") { s in
            s.silver -= item.price
            s.acquire(item.name)
        }
    }

    static func salves(_ count: Int, price: Int, returnTo destination: String) -> Choice {
        Choice(title: count == 1 ? "Buy a field salve" : "Buy \(count) field salves", hint: "\(price) silver · each restores 4 health", destination: destination, requirement: Need.silver(price)) { s in
            s.silver -= price
            for _ in 0..<count { s.inventory.append("Field salve") }
        }
    }

    static func supplies(_ count: Int, price: Int, returnTo destination: String) -> Choice {
        Choice(title: "Buy \(count) supplies", hint: "\(price) silver · food, rope, lamp oil", destination: destination, requirement: Need.silver(price)) { s in
            s.silver -= price
            s.supplies += count
        }
    }
}
