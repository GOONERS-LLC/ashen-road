import SwiftUI

struct CharacterSheetView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var state: GameState
    let onSave: () -> Void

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
        NavigationStack {
            List {
                Section("Level \(state.level) · \(originLabel)") {
                    VStack(alignment: .leading, spacing: 6) {
                        ProgressView(value: Double(state.xp), total: Double(state.xpToNext))
                            .tint(Color.gold)
                        Text("\(state.xp) / \(state.xpToNext) XP to level \(state.level + 1)")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                    .accessibilityElement(children: .combine)
                    if state.statPoints > 0 {
                        Label("\(state.statPoints) attribute point\(state.statPoints == 1 ? "" : "s") to spend", systemImage: "arrow.up.circle.fill")
                            .foregroundStyle(Color.gold)
                    }
                }
                Section("Attributes") {
                    ForEach(Stat.allCases) { stat in
                        attributeRow(stat)
                    }
                }
                Section("Condition") {
                    LabeledContent("Health", value: "\(state.health) / \(state.maxHealth)")
                    LabeledContent("Resolve", value: "\(state.resolve)")
                    LabeledContent("Supplies", value: "\(state.supplies)")
                    LabeledContent("Silver", value: "\(state.silver)")
                    LabeledContent("Renown", value: "\(state.renown)")
                    LabeledContent("Fights won", value: "\(state.victories)")
                }
                Section("Equipped") {
                    LabeledContent("Weapon", value: "\(state.weapon) · \(state.weaponGear.summary)")
                    LabeledContent("Armour", value: "\(state.armor) · Guard \(state.armorValue)")
                    LabeledContent("Trinket", value: state.trinketGear.map { "\($0.name) · \($0.summary)" } ?? "None")
                }
                ForEach(GearSlot.allCases, id: \.self) { slot in
                    let owned = state.gear.compactMap { GearBook.find($0) }.filter { $0.slot == slot }
                    if !owned.isEmpty {
                        Section("Armoury · \(slot.label)") {
                            ForEach(owned) { item in gearRow(item) }
                        }
                    }
                }
                if !state.companions.isEmpty {
                    Section("Travelling with you") {
                        ForEach(state.companions, id: \.self) { name in
                            VStack(alignment: .leading, spacing: 2) {
                                Label(name, systemImage: "person.fill")
                                Text(companionPerk(name)).font(.footnote).foregroundStyle(.secondary)
                            }
                            .accessibilityElement(children: .combine)
                        }
                    }
                }
                Section("Quests") {
                    let started = QuestBook.all.filter { $0.isStarted(state) }
                    if started.isEmpty {
                        Text("No quests yet. People on the open road will ask for help.").foregroundStyle(.secondary)
                    }
                    ForEach(started) { quest in
                        let done = quest.isDone(state)
                        VStack(alignment: .leading, spacing: 3) {
                            Label(quest.title, systemImage: done ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(done ? Color.secondary : Color.primary)
                            Text(quest.detail).font(.footnote).foregroundStyle(.secondary)
                        }
                        .accessibilityElement(children: .combine)
                        .accessibilityLabel("\(quest.title). \(done ? "Complete" : "Active"). \(quest.detail)")
                    }
                }
                Section("Achievements") {
                    ForEach(AchievementBook.all) { achievement in
                        let unlocked = state.achievements.contains(achievement.id)
                        Label {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(achievement.title)
                                Text(achievement.detail).font(.footnote).foregroundStyle(.secondary)
                            }
                        } icon: {
                            Image(systemName: unlocked ? "medal.fill" : "lock.fill")
                                .foregroundStyle(unlocked ? Color.gold : Color.secondary)
                        }
                        .accessibilityElement(children: .combine)
                        .accessibilityLabel("\(achievement.title). \(unlocked ? "Unlocked" : "Locked"). \(achievement.detail)")
                    }
                }
                Section("Pack") {
                    if state.inventory.isEmpty {
                        Text("Your pack is empty.").foregroundStyle(.secondary)
                    } else {
                        ForEach(Array(state.inventory.enumerated()), id: \.offset) { _, item in
                            Label(item, systemImage: item == "Field salve" ? "cross.case.fill" : "shippingbox.fill")
                        }
                    }
                    Button {
                        useSalve()
                    } label: {
                        Label("Use field salve", systemImage: "cross.case.fill")
                    }
                    .disabled(!state.inventory.contains("Field salve") || state.health >= state.maxHealth)
                    .accessibilityHint("Restores 4 health")
                }
            }
            .navigationTitle("Character")
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } } }
        }
    }

    private func attributeRow(_ stat: Stat) -> some View {
        let total = state.stat(stat)
        let base = state.baseStat(stat)
        return HStack(spacing: 12) {
            Image(systemName: stat.icon).frame(width: 24).foregroundStyle(Color.gold)
            VStack(alignment: .leading, spacing: 2) {
                Text(total == base ? "\(stat.label) \(total)" : "\(stat.label) \(total) (base \(base))").font(.headline)
                Text(stat.detail).font(.footnote).foregroundStyle(.secondary)
            }
            Spacer()
            if state.statPoints > 0 {
                Button {
                    state.raise(stat)
                    state.statPoints -= 1
                    onSave()
                } label: {
                    Image(systemName: "plus.circle.fill").font(.title2)
                }
                .buttonStyle(.borderless)
                .accessibilityLabel("Raise \(stat.label)")
            }
        }
        .accessibilityElement(children: .contain)
    }

    private func gearRow(_ item: Gear) -> some View {
        let equipped = item.name == state.weapon || item.name == state.armor || item.name == state.trinket
        return HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(item.name).font(.headline)
                Text(item.summary).font(.subheadline).foregroundStyle(Color.gold)
                Text(item.detail).font(.footnote).foregroundStyle(.secondary)
            }
            Spacer()
            if equipped {
                Text("Equipped").font(.caption.weight(.bold)).foregroundStyle(.secondary)
            } else {
                Button("Equip") {
                    state.equip(item)
                    onSave()
                }
                .buttonStyle(.borderless)
                .accessibilityLabel("Equip \(item.name)")
            }
        }
        .accessibilityElement(children: .contain)
    }

    private func companionPerk(_ name: String) -> String {
        switch name {
        case "Nessa": return "Calls your openings: +1 guard, +2 ember art damage. Can change what is possible at the lighthouse."
        case "Corwin": return "Warden-trained duellist: +1 damage on every strike."
        case "Kesh": return "Thornwood huntress: +1 damage and +1 guard."
        default: return "Travels with you."
        }
    }

    private func useSalve() {
        state.removeItem("Field salve")
        state.heal(4)
        onSave()
    }
}
