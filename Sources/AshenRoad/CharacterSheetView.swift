import SwiftUI

/// The three journey panels behind the bottom tab bar.
enum JourneyTab: String, CaseIterable, Identifiable {
    case character, inventory, quests
    var id: String { rawValue }
    var label: String { rawValue.uppercased() }
}

/// Character, Inventory and Quests in one sheet, switched by a tab bar along the bottom.
struct CharacterSheetView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var state: GameState
    var startTab: JourneyTab = .character
    let onSave: () -> Void

    @State private var tab: JourneyTab = .character

    init(state: Binding<GameState>, startTab: JourneyTab = .character, onSave: @escaping () -> Void) {
        _state = state
        self.startTab = startTab
        self.onSave = onSave
        _tab = State(initialValue: startTab)
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Spacer()
                Button { dismiss() } label: {
                    Image(systemName: "xmark").font(.headline).foregroundStyle(.mist)
                        .frame(width: 44, height: 44)
                }
                .accessibilityLabel("Close")
            }
            .padding(.horizontal, 8)

            Group {
                switch tab {
                case .character: CharacterTab(state: $state, onSave: onSave, openInventory: { tab = .inventory })
                case .inventory: InventoryTab(state: $state, onSave: onSave)
                case .quests: QuestsTab(state: state)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            JourneyTabBar(state: state, selected: tab) { tab = $0 }
        }
        .background(Color.panel.ignoresSafeArea())
        .preferredColorScheme(.dark)
        .presentationDragIndicator(.visible)
    }
}

// MARK: - Tab bar

/// The CHARACTER · INVENTORY · QUESTS bar. Used on the journey screen and inside the sheet.
struct JourneyTabBar: View {
    let state: GameState
    let selected: JourneyTab?
    let onSelect: (JourneyTab) -> Void

    var body: some View {
        HStack(spacing: 0) {
            ForEach(JourneyTab.allCases) { tab in
                Button { onSelect(tab) } label: {
                    VStack(spacing: 8) {
                        Rectangle()
                            .fill(selected == tab ? Color.cream : .clear)
                            .frame(height: 1.5)
                        HStack(spacing: 4) {
                            Text(tab.label)
                                .font(.subheadline.weight(.medium))
                                .tracking(1.6)
                                .foregroundStyle(selected == tab ? Color.cream : Color.mist)
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                            if badge(for: tab) {
                                Circle().fill(Color.gold).frame(width: 7, height: 7)
                                    .accessibilityHidden(true)
                            }
                        }
                        .padding(.bottom, 10)
                    }
                    .frame(maxWidth: .infinity)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(tab.rawValue.capitalized)
                .accessibilityAddTraits(selected == tab ? .isSelected : [])
                .accessibilityHint(badge(for: tab) && tab == .character ? "You have attribute points to spend" : "")
            }
        }
        .background(Color.ink.opacity(0.92))
        .overlay(alignment: .top) { Divider().overlay(Color.mist.opacity(0.2)) }
    }

    private func badge(for tab: JourneyTab) -> Bool {
        switch tab {
        case .character: return state.statPoints > 0
        case .inventory: return false
        case .quests: return QuestBook.all.contains { $0.isActive(state) }
        }
    }
}

// MARK: - Character

private struct CharacterTab: View {
    @Binding var state: GameState
    let onSave: () -> Void
    let openInventory: () -> Void
    @State private var section = 0

    private var originLabel: String {
        switch state.origin {
        case "sellsword": return "Sellsword"
        case "cutpurse": return "Cutpurse"
        case "scholar": return "Hedge-scholar"
        case "oathspeaker": return "Oathspeaker"
        default: return "Wanderer"
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                switch section {
                case 0: overview
                case 1: companions
                default: feats
                }
            }
            SubTabBar(titles: ["OVERVIEW", "COMPANIONS", "FEATS"], selected: $section)
        }
    }

    private var overview: some View {
        VStack(alignment: .leading, spacing: 22) {
            VStack(spacing: 10) {
                Text("Level \(state.level) \(originLabel)")
                    .font(.system(.title, design: .serif, weight: .semibold))
                    .foregroundStyle(.cream)
                    .accessibilityAddTraits(.isHeader)
                if state.statPoints > 0 {
                    Text("You have **\(state.statPoints)** unspent stat point\(state.statPoints == 1 ? "" : "s")")
                        .font(.body)
                        .foregroundStyle(.gold)
                }
                ThinBar(value: Double(state.xp), total: Double(state.xpToNext), tint: .mist)
                    .accessibilityLabel("Experience")
                    .accessibilityValue("\(state.xp) of \(state.xpToNext) to level \(state.level + 1)")
            }
            .frame(maxWidth: .infinity)

            Divider().overlay(Color.mist.opacity(0.2))

            ViewThatFits(in: .horizontal) {
                HStack(alignment: .top, spacing: 24) { attributes; derivatives }
                VStack(alignment: .leading, spacing: 24) { attributes; derivatives }
            }

            Divider().overlay(Color.mist.opacity(0.2))

            VStack(alignment: .leading, spacing: 14) {
                SectionHeading("LOADOUT")
                loadoutRow("Weapon", state.weapon)
                loadoutRow("Armour", state.armorGear?.name ?? "None")
                loadoutRow("Trinket", state.trinket ?? "None")
            }
        }
        .padding(20)
    }

    private var attributes: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeading("ATTRIBUTES")
            ForEach(Stat.allCases) { stat in
                let total = state.stat(stat)
                let bonus = total - state.baseStat(stat)
                HStack(spacing: 12) {
                    Text(stat.label).font(.body).foregroundStyle(.cream)
                    Spacer(minLength: 8)
                    if state.statPoints > 0 {
                        Button {
                            state.raise(stat)
                            state.statPoints -= 1
                            onSave()
                        } label: {
                            Image(systemName: "plus").font(.headline)
                                .foregroundStyle(Color.ink)
                                .frame(width: 30, height: 30)
                                .background(Color.gold, in: Circle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Raise \(stat.label)")
                    }
                    Text("\(total)").font(.body.monospacedDigit()).foregroundStyle(.cream)
                        .frame(minWidth: 22, alignment: .trailing)
                        .overlay(alignment: .topTrailing) {
                            if bonus != 0 {
                                Text(bonus > 0 ? "+\(bonus)" : "\(bonus)")
                                    .font(.caption2).foregroundStyle(.mist)
                                    .offset(x: 16, y: -6)
                            }
                        }
                }
                .padding(.trailing, bonus != 0 ? 14 : 0)
                .accessibilityElement(children: .combine)
                .accessibilityLabel("\(stat.label) \(total)\(bonus != 0 ? ", including \(bonus) from gear" : ""). \(stat.detail)")
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var derivatives: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeading("DERIVATIVES")
            derived("Health", "\(state.health) / \(state.maxHealth)")
            derived("Guard", "\(CombatRules.guardValue(state))")
            derived("Strike", "\(CombatRules.strikeDamage(state, against: .dummy))")
            derived("Ember art", "\(CombatRules.emberDamage(state))")
            derived("Resolve", "\(state.resolve)")
            derived("Supplies", "\(state.supplies)")
            derived("Renown", "\(state.renown)")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func derived(_ name: String, _ value: String) -> some View {
        HStack {
            Text(name).font(.body).foregroundStyle(.mist)
            Spacer()
            Text(value).font(.body.monospacedDigit()).foregroundStyle(.cream)
        }
        .accessibilityElement(children: .combine)
    }

    private func loadoutRow(_ slot: String, _ name: String) -> some View {
        HStack(spacing: 16) {
            Text(slot).font(.body).foregroundStyle(.mist).frame(width: 80, alignment: .leading)
            Button(action: openInventory) {
                Text(name.uppercased())
                    .font(.footnote.weight(.semibold)).tracking(0.8)
                    .foregroundStyle(.cream)
                    .lineLimit(1).minimumScaleFactor(0.7)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 11)
                    .background(Color.ink, in: Capsule())
                    .overlay(Capsule().stroke(Color.gold.opacity(0.35), lineWidth: 1))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("\(slot): \(name)")
            .accessibilityHint("Opens the inventory")
        }
    }

    private var companions: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeading("TRAVELLING WITH YOU")
            if state.companions.isEmpty {
                Text("You walk alone. Some people on the road will come with you if you ask the right way.")
                    .foregroundStyle(.mist)
            }
            ForEach(state.companions, id: \.self) { name in
                VStack(alignment: .leading, spacing: 4) {
                    Text(name == "Corwin" ? "Corwin Hale" : name)
                        .font(.system(.title3, design: .serif, weight: .semibold)).foregroundStyle(.cream)
                    Text(companionPerk(name)).foregroundStyle(.mist)
                    Text("Trust: \(trustWord(state.loyalty(name)))")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(state.loyalty(name) < 0 ? Color.ember : Color.gold)
                }
                .accessibilityElement(children: .combine)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
    }

    private var feats: some View {
        let unlocked = AchievementBook.all.filter { state.achievements.contains($0.id) }.count
        return VStack(spacing: 14) {
            ZStack {
                Circle().stroke(Color.mist.opacity(0.25), lineWidth: 6)
                Circle().trim(from: 0, to: CGFloat(unlocked) / CGFloat(max(1, AchievementBook.all.count)))
                    .stroke(Color.gold, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Text("\(unlocked * 100 / max(1, AchievementBook.all.count))%")
                    .font(.system(.title, design: .serif))
                    .foregroundStyle(.cream)
            }
            .frame(width: 110, height: 110)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(unlocked) of \(AchievementBook.all.count) feats unlocked")
            ForEach(AchievementBook.all) { achievement in
                let done = state.achievements.contains(achievement.id)
                HStack(spacing: 14) {
                    Circle().fill(done ? Color.gold : Color.mist.opacity(0.25)).frame(width: 26, height: 26)
                        .overlay { if done { Image(systemName: "checkmark").font(.caption.weight(.bold)).foregroundStyle(Color.ink) } }
                    VStack(alignment: .leading, spacing: 3) {
                        Text(achievement.title).font(.headline).foregroundStyle(.cream)
                        Text(achievement.detail).font(.subheadline).foregroundStyle(.mist)
                    }
                    Spacer()
                }
                .padding(14)
                .background(Color.ink.opacity(0.5), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .accessibilityElement(children: .combine)
                .accessibilityLabel("\(achievement.title). \(done ? "Unlocked" : "Locked"). \(achievement.detail)")
            }
        }
        .padding(20)
    }

    private func trustWord(_ n: Int) -> String {
        switch n {
        case ...(-2): return "close to leaving"
        case -1: return "doubtful"
        case 0...1: return "steady"
        default: return "loyal"
        }
    }

    private func companionPerk(_ name: String) -> String {
        switch name {
        case "Nessa": return "Ysolde’s apprentice. Calls your openings: +1 guard, +2 ember art damage. Changes what is possible in the lamp room."
        case "Corwin": return "Warden-trained duellist: +1 damage on every strike."
        case "Kesh": return "Thornwood huntress: +1 damage and +1 guard."
        default: return "Travels with you."
        }
    }
}

// MARK: - Inventory

private struct InventoryTab: View {
    @Binding var state: GameState
    let onSave: () -> Void

    enum Category: Int, CaseIterable, Identifiable {
        case weapons, armour, trinkets, salves, keepsakes
        var id: Int { rawValue }
        var icon: String {
            switch self {
            case .weapons: return "bolt.horizontal.fill"
            case .armour: return "shield.lefthalf.filled"
            case .trinkets: return "sparkles"
            case .salves: return "cross.vial.fill"
            case .keepsakes: return "key.fill"
            }
        }
        var label: String {
            switch self {
            case .weapons: return "Weapons"
            case .armour: return "Armour"
            case .trinkets: return "Trinkets"
            case .salves: return "Salves"
            case .keepsakes: return "Keepsakes"
            }
        }
    }

    @State private var category: Category = .weapons
    @State private var selected: String?

    private func gear(_ slot: GearSlot) -> [Gear] {
        state.gear.compactMap { GearBook.find($0) }.filter { $0.slot == slot }.sorted { $0.name < $1.name }
    }

    private var keepsakes: [String] {
        var seen: [String] = []
        for item in state.inventory where item != "Field salve" && !seen.contains(item) { seen.append(item) }
        return seen
    }

    private var salveCount: Int { state.inventory.filter { $0 == "Field salve" }.count }

    private func names(_ c: Category) -> [String] {
        switch c {
        case .weapons: return gear(.weapon).map(\.name)
        case .armour: return gear(.armor).map(\.name)
        case .trinkets: return gear(.trinket).map(\.name)
        case .salves: return salveCount > 0 ? ["Field salve"] : []
        case .keepsakes: return keepsakes
        }
    }

    private func isEquipped(_ name: String) -> Bool {
        name == state.weapon || name == state.armor || name == state.trinket
    }

    var body: some View {
        let items = names(category)
        let current = selected.flatMap { items.contains($0) ? $0 : nil } ?? items.first
        VStack(spacing: 0) {
            detail(current)
                .frame(maxWidth: .infinity)
                .frame(minHeight: 230, alignment: .top)
                .padding(20)
            Divider().overlay(Color.mist.opacity(0.2))
            ScrollView {
                VStack(alignment: .leading, spacing: 4) {
                    if items.isEmpty {
                        Text("Nothing here yet.").foregroundStyle(.mist).padding(.vertical, 12)
                    }
                    ForEach(items, id: \.self) { name in
                        Button { selected = name } label: {
                            HStack(spacing: 6) {
                                Text(category == .salves ? "\(name) (\(salveCount))" : name)
                                    .font(.title3)
                                    .underline(name == current)
                                    .foregroundStyle(name == current ? Color.cream : Color.cream.opacity(0.8))
                                if isEquipped(name) { Text("•").foregroundStyle(.gold) }
                                Spacer()
                            }
                            .padding(.vertical, 9)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(name + (isEquipped(name) ? ", equipped" : ""))
                        .accessibilityAddTraits(name == current ? .isSelected : [])
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
            }
            categoryBar
        }
    }

    @ViewBuilder private func detail(_ name: String?) -> some View {
        if let name {
            VStack(spacing: 12) {
                Text(name).font(.system(.title, design: .serif, weight: .semibold)).foregroundStyle(.cream)
                    .multilineTextAlignment(.center)
                    .accessibilityAddTraits(.isHeader)
                if let item = GearBook.find(name) {
                    Text(item.detail).font(.body.italic()).foregroundStyle(.mist).multilineTextAlignment(.center)
                    Text(gearStats(item))
                        .font(.headline).foregroundStyle(.cream)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(Color.ink.opacity(0.55), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                    HStack {
                        Text(item.slot.label.dropLast(item.slot == .armor ? 0 : 1)).foregroundStyle(.mist)
                        Spacer()
                        if isEquipped(name) {
                            if item.slot == .trinket {
                                pillButton("Unequip") { state.trinket = nil; onSave() }
                            } else {
                                Text("Equipped").font(.headline).foregroundStyle(.gold)
                            }
                        } else {
                            pillButton("Equip") { state.equip(item); onSave() }
                        }
                    }
                } else if name == "Field salve" {
                    Text("Clean linen and bitter paste. Restores 4 health.").font(.body.italic()).foregroundStyle(.mist)
                    HStack {
                        Text("\(salveCount) carried").foregroundStyle(.mist)
                        Spacer()
                        pillButton("Use") {
                            state.removeItem("Field salve"); state.heal(4); onSave()
                        }
                        .disabled(state.health >= state.maxHealth)
                        .opacity(state.health >= state.maxHealth ? 0.5 : 1)
                    }
                } else {
                    Text("A keepsake from the road. Some doors only open for the people who carry the right thing.")
                        .font(.body.italic()).foregroundStyle(.mist).multilineTextAlignment(.center)
                }
            }
        } else {
            Text("No \(category.label.lowercased()) yet.").foregroundStyle(.mist).padding(.top, 40)
        }
    }

    private func gearStats(_ item: Gear) -> String {
        switch item.slot {
        case .weapon:
            var line = "Power \(item.power) · scales with \(item.scaling.label)"
            if let bonus = item.bonus { line += "\n\(bonus.amount > 0 ? "+" : "")\(bonus.amount) \(bonus.stat.label)" }
            return line
        case .armor:
            var line = "Guard \(item.power)"
            if let bonus = item.bonus { line += "\n\(bonus.amount > 0 ? "+" : "")\(bonus.amount) \(bonus.stat.label)" }
            return line
        case .trinket:
            return item.bonus.map { "\($0.amount > 0 ? "+" : "")\($0.amount) \($0.stat.label)" } ?? "No bonus"
        }
    }

    private func pillButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).font(.headline).foregroundStyle(.cream)
                .padding(.horizontal, 44).padding(.vertical, 12)
                .background(Color.ink, in: Capsule())
                .overlay(Capsule().stroke(Color.gold.opacity(0.45), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private var categoryBar: some View {
        HStack(spacing: 0) {
            ForEach(Category.allCases) { c in
                Button { category = c; selected = nil } label: {
                    VStack(spacing: 4) {
                        Image(systemName: c.icon).font(.title2)
                        Text("\(c == .salves ? salveCount : names(c).count)").font(.caption.monospacedDigit())
                    }
                    .foregroundStyle(category == c ? Color.cream : Color.mist.opacity(0.7))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background {
                        if category == c {
                            RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Color.cream, lineWidth: 2).padding(.horizontal, 6)
                        }
                    }
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(c.label), \(c == .salves ? salveCount : names(c).count)")
                .accessibilityAddTraits(category == c ? .isSelected : [])
            }
        }
        .padding(.vertical, 6)
        .overlay(alignment: .top) { Divider().overlay(Color.mist.opacity(0.2)) }
    }
}

// MARK: - Quests

private struct QuestsTab: View {
    let state: GameState

    var body: some View {
        let started = QuestBook.all.filter { $0.isStarted(state) }
        let active = started.filter { !$0.isDone(state) }
        let done = started.filter { $0.isDone(state) }
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                if started.isEmpty {
                    Text("No quests yet. People on the road will ask for help.").foregroundStyle(.mist)
                }
                ForEach(active) { quest in
                    VStack(alignment: .leading, spacing: 5) {
                        HStack(alignment: .firstTextBaseline) {
                            Text(quest.title).font(.title3).foregroundStyle(.cream)
                            Spacer()
                            if quest.id == "beacon" { Text("MAIN").font(.caption.weight(.bold)).foregroundStyle(.gold) }
                        }
                        Text(quest.detail).font(.subheadline).foregroundStyle(.mist)
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel("\(quest.title). Active. \(quest.detail)")
                }
                if !done.isEmpty { Divider().overlay(Color.mist.opacity(0.2)) }
                ForEach(done) { quest in
                    HStack(spacing: 8) {
                        Text(quest.title).font(.title3).strikethrough().foregroundStyle(.mist)
                        Text("COMPLETED").font(.caption.weight(.bold)).foregroundStyle(.gold)
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel("\(quest.title). Completed.")
                }
                Divider().overlay(Color.mist.opacity(0.2))
                SectionHeading("STANDING")
                ForEach(Faction.allCases) { faction in
                    let value = state.rep(faction)
                    HStack {
                        Text(faction.label).foregroundStyle(.cream)
                        Spacer()
                        Text(standingWord(value)).foregroundStyle(value > 0 ? Color.gold : value < 0 ? Color.ember : Color.mist)
                        Text(value > 0 ? "+\(value)" : "\(value)").font(.body.monospacedDigit()).foregroundStyle(.mist)
                    }
                    .accessibilityElement(children: .combine)
                }
                HStack {
                    Text("Nights since the Cinder Road").foregroundStyle(.cream)
                    Spacer()
                    Text("\(state.nights)").font(.body.monospacedDigit()).foregroundStyle(state.houndThreat >= 2 ? Color.ember : Color.mist)
                }
                .accessibilityElement(children: .combine)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(20)
        }
    }

    private func standingWord(_ n: Int) -> String {
        switch n {
        case ...(-3): return "Hostile"
        case -2...(-1): return "Wary"
        case 0: return "Unknown"
        case 1...2: return "Friendly"
        default: return "Trusted"
        }
    }
}

// MARK: - Shared pieces

struct SubTabBar: View {
    let titles: [String]
    @Binding var selected: Int

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Array(titles.enumerated()), id: \.offset) { index, title in
                Button { selected = index } label: {
                    Text(title)
                        .font(.footnote.weight(.medium)).tracking(1.4)
                        .foregroundStyle(selected == index ? Color.cream : Color.mist.opacity(0.7))
                        .lineLimit(1).minimumScaleFactor(0.7)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .overlay(alignment: .bottom) {
                            Rectangle().fill(selected == index ? Color.cream : .clear).frame(height: 1.5)
                        }
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selected == index ? .isSelected : [])
            }
        }
        .background(Color.ink.opacity(0.5))
        .overlay(alignment: .top) { Divider().overlay(Color.mist.opacity(0.2)) }
    }
}

struct SectionHeading: View {
    let text: String
    init(_ text: String) { self.text = text }
    var body: some View {
        Text(text).font(.headline).tracking(1.2).foregroundStyle(.cream)
            .accessibilityAddTraits(.isHeader)
    }
}

/// A flat rounded bar used for health, experience and enemy health.
struct ThinBar: View {
    let value: Double
    let total: Double
    var tint: Color = .ember
    var height: CGFloat = 10

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.white.opacity(0.12))
                Capsule().fill(tint)
                    .frame(width: geo.size.width * CGFloat(max(0, min(1, total > 0 ? value / total : 0))))
            }
        }
        .frame(height: height)
    }
}

extension Encounter {
    /// A target with no defence, for showing base strike damage on the character sheet.
    static let dummy = Encounter(id: "dummy", name: "", subtitle: "", health: 1, defense: 0, moves: [], rewardSilver: 0, rewardItem: nil, rewardXP: 0, victoryDestination: "", escapeDestination: "")
}
