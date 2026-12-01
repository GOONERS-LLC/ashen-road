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

struct CombatView: View {
    @Binding var state: GameState
    let encounter: Encounter
    let onEnd: (CombatOutcome, String) -> Void

    @State private var enemyHealth: Int
    @State private var moveIndex = 0
    @State private var log: [String] = []
    @State private var round = 1
    @State private var finished = false

    init(state: Binding<GameState>, encounter: Encounter, onEnd: @escaping (CombatOutcome, String) -> Void) {
        _state = state
        self.encounter = encounter
        self.onEnd = onEnd
        _enemyHealth = State(initialValue: encounter.health)
    }

    private var nextMove: EnemyMove {
        guard !encounter.moves.isEmpty else { return EnemyMove(name: "Strike", telegraph: "It attacks.", damage: 3, kind: .strike) }
        return encounter.moves[moveIndex % encounter.moves.count]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            enemyCard
            playerStrip
            actions
            if !log.isEmpty { combatLog }
        }
    }

    private var enemyCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(encounter.name).font(.system(.title3, design: .serif, weight: .bold)).foregroundStyle(.cream)
                    Text(encounter.subtitle).font(.footnote).foregroundStyle(.mist)
                }
                Spacer()
                Text("Round \(round)").font(.caption.weight(.bold)).foregroundStyle(.gold)
            }
            ProgressView(value: Double(max(0, enemyHealth)), total: Double(encounter.health))
                .tint(Color.ember)
                .accessibilityLabel("\(encounter.name) health")
                .accessibilityValue("\(max(0, enemyHealth)) of \(encounter.health)")
            Text("Health \(max(0, enemyHealth)) / \(encounter.health) · Defence \(encounter.defense)")
                .font(.caption).foregroundStyle(.mist)
            Label {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Next: \(nextMove.name)").font(.subheadline.weight(.semibold))
                    Text(nextMove.telegraph).font(.subheadline)
                    Text(intentHint(nextMove)).font(.caption).foregroundStyle(.mist)
                }
            } icon: {
                Image(systemName: intentIcon(nextMove.kind)).foregroundStyle(.ember)
            }
            .foregroundStyle(.cream)
            .accessibilityElement(children: .combine)
        }
        .padding(18)
        .background(Color.ember.opacity(0.12), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Color.ember.opacity(0.45), lineWidth: 1))
    }

    private var playerStrip: some View {
        HStack(spacing: 14) {
            Label("\(state.health)/\(state.maxHealth)", systemImage: "heart.fill")
            Label("\(state.resolve)", systemImage: "flame.fill")
            Label("\(state.weapon)", systemImage: "bolt.fill")
            Label("Guard \(CombatRules.guardValue(state))", systemImage: "shield.fill")
        }
        .font(.caption.weight(.semibold))
        .foregroundStyle(.cream)
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("You: health \(state.health) of \(state.maxHealth), resolve \(state.resolve), wielding \(state.weapon), guard \(CombatRules.guardValue(state))")
    }

    @ViewBuilder private var actions: some View {
        let salves = state.inventory.filter { $0 == "Field salve" }.count
        let guarded = nextMove.kind == .guarded
        let strike = CombatRules.strikeDamage(state, against: encounter)
        let ember = CombatRules.emberDamage(state)
        let flee = CombatRules.fleeThreshold(encounter)
        VStack(spacing: 10) {
            actionButton("Strike with \(state.weapon)", detail: "Deals \(guarded ? max(1, strike / 2) : strike) · then you take \(CombatRules.incoming(nextMove, state, braced: false))", icon: "bolt.fill") { strikeAction() }
            actionButton("Ember art", detail: "Spend 2 resolve · deals \(guarded ? max(1, ember / 2) : ember), ignores defence · Wits adds damage", icon: "flame.fill", locked: state.resolve < 2 ? "Need 2 resolve" : nil) { emberAction() }
            actionButton("Brace", detail: "Take \(CombatRules.incoming(nextMove, state, braced: true)) instead · recover 1 resolve", icon: "shield.lefthalf.filled") { braceAction() }
            actionButton("Field salve", detail: "Restore 4 health · \(salves) left", icon: "cross.case.fill", locked: salves == 0 ? "No field salves" : nil) { salveAction() }
            actionButton("Flee", detail: "Needs Finesse \(flee) · you have \(state.stat(.finesse))", icon: "figure.run", locked: state.stat(.finesse) < flee ? "Too dangerous to run · needs Finesse \(flee)" : nil) { fleeAction() }
        }
        .disabled(finished)
    }

    private func actionButton(_ title: String, detail: String, icon: String, locked: String? = nil, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: icon).font(.title3).frame(width: 26).foregroundStyle(.gold)
                VStack(alignment: .leading, spacing: 3) {
                    Text(title).font(.headline)
                    Text(detail).font(.caption).foregroundStyle(.mist)
                    if let locked = locked { Label(locked, systemImage: "lock.fill").font(.caption.weight(.semibold)).foregroundStyle(.ember) }
                }
                Spacer()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .buttonStyle(ChoiceButtonStyle())
        .disabled(locked != nil)
        .accessibilityHint(locked ?? detail)
    }

    private var combatLog: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label("Fight log", systemImage: "list.bullet").font(.subheadline.weight(.semibold)).foregroundStyle(.cream)
            ForEach(Array(log.suffix(6).enumerated()), id: \.offset) { _, line in
                Text(line).font(.caption).foregroundStyle(.cream.opacity(0.88)).fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.black.opacity(0.34), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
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
