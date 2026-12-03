import SwiftUI
import UIKit

enum CombatOutcome {
    case victory, fled, defeated
}

/// Turn-based combat with no dice. Every number is shown before you act.
/// The enemy telegraphs its next move and cycles through its moves in order.
/// Health never drops below 1: a lethal blow ends the fight as a defeat with penalties instead of a game over.
enum CombatRules {
    static func companionDamage(_ state: GameState) -> Int {
        (state.travelsWith("Corwin") ? 1 : 0) + (state.travelsWith("Kesh") ? 1 : 0)
    }

    static func strikeDamage(_ state: GameState, against encounter: Encounter) -> Int {
        let scaling = max(0, state.stat(state.weaponGear.scaling) - 2)
        return max(1, state.weaponPower + scaling + companionDamage(state) - encounter.defense)
    }

    static func emberDamage(_ state: GameState) -> Int {
        state.weaponPower + state.stat(.wits) * 2 + (state.travelsWith("Nessa") ? 2 : 0)
    }

    static func guardValue(_ state: GameState) -> Int {
        state.armorValue + (state.travelsWith("Nessa") ? 1 : 0) + (state.travelsWith("Kesh") ? 1 : 0)
    }

    static func incoming(_ move: EnemyMove, _ state: GameState, braced: Bool) -> Int {
        guard move.kind != .guarded else { return 0 }
        if braced { return max(0, move.damage / 2 - guardValue(state)) }
        return max(1, move.damage - guardValue(state))
    }

    static func fleeThreshold(_ encounter: Encounter) -> Int { encounter.defense + 3 }

    static func applyVictory(_ state: inout GameState, _ encounter: Encounter) -> String {
        state.silver += encounter.rewardSilver
        if let item = encounter.rewardItem, !state.inventory.contains(item), !state.owns(item) { state.acquire(item) }
        if let flag = encounter.victoryFlag { state.mark(flag) }
        state.victories += 1
        let leveled = state.gainXP(encounter.rewardXP)
        var line = "You defeated \(encounter.name). +\(encounter.rewardSilver) silver, +\(encounter.rewardXP) XP"
        if let item = encounter.rewardItem { line += ", \(item)" }
        if leveled { line += ". You reached level \(state.level)." }
        return line
    }

    static func applyDefeat(_ state: inout GameState, _ encounter: Encounter) -> String {
        let lost = state.silver / 2
        state.silver -= lost
        state.spendSupplies(1)
        state.health = max(2, state.maxHealth / 3)
        state.mark("fell_\(encounter.id)")
        state.gainXP(2)
        return "\(encounter.name) beat you. You came to later with \(lost) silver gone."
    }
}

/// The fight screen. The enemy sits in the middle with its health and its next move.
/// You sit at the bottom: resolve pips, health bar, guard badge, a large Strike button
/// with two smaller arts beside it, and Brace and Flee underneath.
struct CombatView: View {
    @Binding var state: GameState
    let encounter: Encounter
    var intro: String? = nil
    let onEnd: (CombatOutcome, String) -> Void

    @State private var enemyHealth: Int
    @State private var moveIndex = 0
    @State private var log: [String] = []
    @State private var round = 1
    @State private var finished = false

    init(state: Binding<GameState>, encounter: Encounter, intro: String? = nil, onEnd: @escaping (CombatOutcome, String) -> Void) {
        _state = state
        self.encounter = encounter
        self.intro = intro
        self.onEnd = onEnd
        _enemyHealth = State(initialValue: encounter.health)
    }

    private var nextMove: EnemyMove {
        guard !encounter.moves.isEmpty else { return EnemyMove(name: "Strike", telegraph: "It attacks.", damage: 3, kind: .strike) }
        return encounter.moves[moveIndex % encounter.moves.count]
    }

    var body: some View {
        VStack(spacing: 22) {
            if let intro, log.isEmpty {
                Text(intro)
                    .font(.subheadline)
                    .foregroundStyle(.cream.opacity(0.6))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            enemyBlock
            combatLog
            playerBlock
            actions
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: Enemy

    private var enemyBlock: some View {
        VStack(spacing: 10) {
            Text("ROUND \(round)").font(.caption.weight(.semibold)).tracking(2).foregroundStyle(.mist)
            Text(encounter.name)
                .font(.title3)
                .foregroundStyle(.cream)
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)
            Text(encounter.subtitle).font(.footnote).foregroundStyle(.mist)
            HStack(spacing: 10) {
                badge(icon: "shield.fill", value: encounter.defense)
                    .accessibilityLabel("Defence \(encounter.defense)")
                ThinBar(value: Double(max(0, enemyHealth)), total: Double(encounter.health), tint: .ember, height: 5)
                    .frame(width: 110)
                    .accessibilityLabel("\(encounter.name) health")
                    .accessibilityValue("\(max(0, enemyHealth)) of \(encounter.health)")
                Text("\(max(0, enemyHealth))").font(.footnote.monospacedDigit()).foregroundStyle(.cream)
                    .accessibilityHidden(true)
            }
            VStack(spacing: 4) {
                Label(nextMove.name, systemImage: intentIcon(nextMove.kind))
                    .font(.headline).foregroundStyle(nextMove.kind == .heavy ? Color.ember : Color.cream)
                Text(nextMove.telegraph).font(.subheadline).foregroundStyle(.cream.opacity(0.85))
                Text(intentHint(nextMove)).font(.caption).foregroundStyle(.mist)
            }
            .multilineTextAlignment(.center)
            .padding(14)
            .frame(maxWidth: .infinity)
            .background(Color.ink.opacity(0.7), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Color.ember.opacity(nextMove.kind == .heavy ? 0.7 : 0.25), lineWidth: 1))
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Next enemy move: \(nextMove.name). \(nextMove.telegraph) \(intentHint(nextMove))")
        }
    }

    private var combatLog: some View {
        VStack(spacing: 4) {
            ForEach(Array(log.suffix(3).enumerated()), id: \.offset) { index, line in
                Text(line)
                    .font(.footnote)
                    .foregroundStyle(.cream.opacity(index == min(2, log.count - 1) ? 0.95 : 0.45))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(minHeight: 44)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(log.last ?? "The fight begins")
    }

    // MARK: Player

    private var playerBlock: some View {
        VStack(spacing: 12) {
            HStack(spacing: 8) {
                ForEach(0..<min(max(state.resolve, 1), 8), id: \.self) { i in
                    Image(systemName: "diamond.fill")
                        .font(.body)
                        .foregroundStyle(i < state.resolve ? Color.gold : Color.mist.opacity(0.3))
                }
                if state.resolve > 8 {
                    Text("+\(state.resolve - 8)").font(.subheadline.monospacedDigit()).foregroundStyle(.gold)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Resolve \(state.resolve)")
            HStack(spacing: 10) {
                ThinBar(value: Double(state.health), total: Double(state.maxHealth), tint: .ember, height: 10)
                    .accessibilityLabel("Your health")
                    .accessibilityValue("\(state.health) of \(state.maxHealth)")
                badge(icon: "shield.fill", value: CombatRules.guardValue(state))
                    .accessibilityLabel("Guard \(CombatRules.guardValue(state))")
            }
            Text("\(state.health) / \(state.maxHealth) · \(state.weapon)")
                .font(.subheadline).foregroundStyle(.cream.opacity(0.85))
                .accessibilityHidden(true)
        }
    }

    @ViewBuilder private var actions: some View {
        let salves = state.inventory.filter { $0 == "Field salve" }.count
        let guarded = nextMove.kind == .guarded
        let strike = CombatRules.strikeDamage(state, against: encounter)
        let ember = CombatRules.emberDamage(state)
        let flee = CombatRules.fleeThreshold(encounter)
        let canFlee = state.stat(.finesse) >= flee
        VStack(spacing: 18) {
            HStack(alignment: .center, spacing: 22) {
                roundAction("Ember", value: "\(guarded ? max(1, ember / 2) : ember)", icon: "flame.fill", size: 48,
                            hint: "Spend 2 resolve. Deals \(guarded ? max(1, ember / 2) : ember), ignores defence.",
                            locked: state.resolve < 2 ? "Need 2 resolve" : nil) { emberAction() }
                roundAction("Attack", value: "\(guarded ? max(1, strike / 2) : strike)", icon: nil, size: 80,
                            hint: "Deals \(guarded ? max(1, strike / 2) : strike), then you take \(CombatRules.incoming(nextMove, state, braced: false)).",
                            locked: nil) { strikeAction() }
                roundAction("Salve", value: "\(salves)", icon: "cross.vial.fill", size: 48,
                            hint: "Restore 4 health. \(salves) left.",
                            locked: salves == 0 ? "No field salves" : nil) { salveAction() }
            }
            HStack(spacing: 14) {
                pill("BRACE", icon: "shield.lefthalf.filled",
                     hint: "Take \(CombatRules.incoming(nextMove, state, braced: true)) instead and recover 1 resolve.",
                     locked: nil) { braceAction() }
                pill("FLEE", icon: "figure.run",
                     hint: canFlee ? "Run from the fight." : "Too dangerous to run. Needs Finesse \(flee), you have \(state.stat(.finesse)).",
                     locked: canFlee ? nil : "Finesse \(flee)") { fleeAction() }
            }
        }
        .disabled(finished)
        .opacity(finished ? 0.5 : 1)
    }

    private func roundAction(_ title: String, value: String, icon: String?, size: CGFloat, hint: String, locked: String?, action: @escaping () -> Void) -> some View {
        VStack(spacing: 6) {
            Button(action: action) {
                VStack(spacing: 2) {
                    if let icon { Image(systemName: icon).font(.title3) } else { Text(title).font(.headline) }
                    Text(value).font((icon == nil ? Font.title3 : .caption).monospacedDigit().weight(.semibold))
                        .foregroundStyle(icon == nil ? Color.mist : Color.cream)
                }
                .foregroundStyle(.cream)
                .frame(width: size, height: size)
                .background(Color.ink.opacity(0.92), in: Circle())
                .overlay(Circle().stroke(icon == nil ? Color.cream : Color.gold.opacity(0.45), lineWidth: icon == nil ? 4 : 1.5))
            }
            .buttonStyle(.plain)
            .disabled(locked != nil)
            .opacity(locked != nil ? 0.4 : 1)
            .accessibilityLabel(title)
            .accessibilityHint(locked ?? hint)
            if icon != nil {
                Text(locked ?? title).font(.caption).foregroundStyle(locked != nil ? Color.ember : Color.mist)
                    .accessibilityHidden(true)
            }
        }
    }

    private func pill(_ title: String, icon: String, hint: String, locked: String?, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Text(title).font(.subheadline.weight(.semibold)).tracking(1)
                Image(systemName: locked == nil ? icon : "lock.fill").font(.footnote)
            }
            .foregroundStyle(.cream)
            .padding(.horizontal, 26).padding(.vertical, 9)
            .frame(minHeight: 44)
            .background(Color.ink.opacity(0.92), in: Capsule())
            .overlay(Capsule().stroke(Color.gold.opacity(0.3), lineWidth: 1))
        }
        .buttonStyle(.plain)
        .disabled(locked != nil)
        .opacity(locked != nil ? 0.45 : 1)
        .accessibilityLabel(title.capitalized)
        .accessibilityHint(hint)
    }

    private func badge(icon: String, value: Int) -> some View {
        ZStack {
            Image(systemName: icon).font(.title2).foregroundStyle(Color.ink)
                .overlay(Image(systemName: "shield").font(.title2).foregroundStyle(Color.mist.opacity(0.6)))
            Text("\(value)").font(.caption2.weight(.bold).monospacedDigit()).foregroundStyle(.cream)
        }
    }

    // MARK: Actions

    private func strikeAction() {
        var damage = CombatRules.strikeDamage(state, against: encounter)
        if nextMove.kind == .guarded { damage = max(1, damage / 2) }
        enemyHealth -= damage
        record("You strike with your \(state.weapon.lowercased()) for \(damage).")
        enemyTurn(braced: false)
    }

    private func emberAction() {
        state.resolve -= 2
        var damage = CombatRules.emberDamage(state)
        if nextMove.kind == .guarded { damage = max(1, damage / 2) }
        enemyHealth -= damage
        record("Your ember art burns for \(damage).")
        enemyTurn(braced: false)
    }

    private func braceAction() {
        state.resolve += 1
        record("You brace and steady your breath. +1 resolve.")
        enemyTurn(braced: true)
    }

    private func salveAction() {
        state.removeItem("Field salve")
        state.heal(4)
        record("You apply a field salve. Health \(state.health).")
        enemyTurn(braced: false)
    }

    private func fleeAction() {
        finished = true
        record("You break away and run.")
        onEnd(.fled, "You fled from \(encounter.name).")
    }

    private func enemyTurn(braced: Bool) {
        if enemyHealth <= 0 {
            finished = true
            let line = CombatRules.applyVictory(&state, encounter)
            record(line)
            onEnd(.victory, line)
            return
        }
        let move = nextMove
        if move.kind == .guarded {
            record("\(encounter.name): \(move.name).")
        } else {
            let damage = CombatRules.incoming(move, state, braced: braced)
            if move.kind == .drain && state.resolve > 0 {
                state.resolve -= 1
            }
            if damage >= state.health {
                finished = true
                let line = CombatRules.applyDefeat(&state, encounter)
                record("\(move.name) lands for \(damage). You go down.")
                onEnd(.defeated, line)
                return
            }
            state.health -= damage
            record("\(move.name) hits you for \(damage)\(move.kind == .drain ? " and drains 1 resolve" : "").")
        }
        moveIndex += 1
        round += 1
    }

    private func record(_ line: String) {
        log.append(line)
        UIAccessibility.post(notification: .announcement, argument: line)
    }

    private func intentIcon(_ kind: EnemyMoveKind) -> String {
        switch kind {
        case .strike: return "exclamationmark.triangle.fill"
        case .heavy: return "exclamationmark.octagon.fill"
        case .guarded: return "shield.fill"
        case .drain: return "drop.fill"
        }
    }

    private func intentHint(_ move: EnemyMove) -> String {
        switch move.kind {
        case .strike: return "Attack: \(CombatRules.incoming(move, state, braced: false)) damage after your guard."
        case .heavy: return "Heavy blow: \(CombatRules.incoming(move, state, braced: false)) damage after your guard, or \(CombatRules.incoming(move, state, braced: true)) if you brace."
        case .guarded: return "Guarding: your damage is halved this round. A good time to heal."
        case .drain: return "Attack: \(CombatRules.incoming(move, state, braced: false)) damage after your guard, and it drains 1 resolve."
        }
    }
}
