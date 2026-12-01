import SwiftUI
import UIKit

struct AdventureView: View {
    @State private var state: GameState
    @State private var sceneID: String
    @State private var showSettings = false
    @State private var showCharacter = false
    @AppStorage("reduceMotionOverride") private var reduceMotionOverride = false
    @AppStorage("largeText") private var largeText = false
    @Environment(\.accessibilityReduceMotion) private var systemReduceMotion
    private let exitAction: () -> Void

    init(startFresh: Bool = false, exitAction: @escaping () -> Void = {}) {
        self.exitAction = exitAction
        if startFresh {
            _state = State(initialValue: GameState())
            _sceneID = State(initialValue: Story.startScene)
        } else {
            let saved = JourneyPersistence.load()
            _state = State(initialValue: saved.state)
            _sceneID = State(initialValue: saved.sceneID)
        }
    }

    private var scene: StoryScene { Story.scenes[sceneID] ?? Story.scenes[Story.startScene]! }
    private var encounter: Encounter? { Story.encounters[sceneID] }
    private var reduceMotion: Bool { systemReduceMotion || reduceMotionOverride }

    var body: some View {
        NavigationStack {
            ZStack {
                SceneBackdrop(sceneID: sceneID)

                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        header
                        if state.statPoints > 0 { levelUpBanner }
                        storyCard
                        choices
                        journal
                        footer
                    }
                    .padding(20)
                    .frame(maxWidth: 680, alignment: .leading)
                    .frame(maxWidth: .infinity, alignment: .center)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(action: exitAction) { Image(systemName: "arrow.left") }
                        .accessibilityLabel("Return to main menu")
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showCharacter = true } label: { Image(systemName: "shield.lefthalf.filled") }
                        .accessibilityLabel("Open character and inventory")
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: "textformat.size")
                    }
                    .accessibilityLabel("Reading and accessibility settings")
                    .accessibilityHint("Change text size and motion settings")
                }
            }
            .sheet(isPresented: $showSettings) { SettingsView() }
            .sheet(isPresented: $showCharacter) { CharacterSheetView(state: $state, onSave: save) }
        }
        .tint(.gold)
        .preferredColorScheme(.dark)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(scene.chapter)
                .font(.caption.weight(.bold))
                .tracking(1.5)
                .foregroundStyle(.gold)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    StatPill(icon: "person.fill", text: "Lv \(state.level)")
                    StatPill(icon: "heart.fill", text: "\(state.health)/\(state.maxHealth)")
                    StatPill(icon: "flame.fill", text: "\(state.resolve)")
                    StatPill(icon: "bag.fill", text: "\(state.supplies)")
                    StatPill(icon: "circle.fill", text: "\(state.silver)")
                    StatPill(icon: "star.fill", text: "\(state.renown)")
                }
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Your condition: level \(state.level), health \(state.health) of \(state.maxHealth), resolve \(state.resolve), supplies \(state.supplies), silver \(state.silver), renown \(state.renown)")
        }
    }

    private var levelUpBanner: some View {
        Button { showCharacter = true } label: {
            Label("Level \(state.level) · \(state.statPoints) attribute point\(state.statPoints == 1 ? "" : "s") to spend", systemImage: "arrow.up.circle.fill")
                .font(.subheadline.weight(.semibold))
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .buttonStyle(PrimaryButtonStyle())
        .accessibilityHint("Opens the character sheet")
    }

    private var storyCard: some View {
        VStack(alignment: .leading, spacing: 18) {
            Image(systemName: encounter == nil ? "sparkles" : "exclamationmark.shield.fill")
                .font(.title2)
                .foregroundStyle(.ember)
                .accessibilityHidden(true)
            Text(scene.title)
                .font(.system(.title, design: .serif, weight: .bold))
                .foregroundStyle(.cream)
                .accessibilityAddTraits(.isHeader)
            Text(scene.body)
                .font(.body.leading(.loose))
                .foregroundStyle(.cream.opacity(0.94))
                .fixedSize(horizontal: false, vertical: true)
            Label(scene.ambience, systemImage: "ear.fill")
                .font(.footnote)
                .foregroundStyle(.mist)
                .accessibilityLabel("Atmosphere: \(scene.ambience)")
        }
        .padding(24)
        .background(.panel, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).stroke(.gold.opacity(0.26), lineWidth: 1))
        .accessibilityElement(children: .contain)
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.35), value: sceneID)
    }

    @ViewBuilder private var choices: some View {
        if let encounter {
            CombatView(state: $state, encounter: encounter) { outcome, line in
                finishCombat(encounter, outcome: outcome, line: line)
            }
            .id(sceneID)
        } else if scene.choices.isEmpty {
            VStack(alignment: .leading, spacing: 14) {
                if scene.chapter == "EPILOGUE" { epilogue }
                Button(action: restart) {
                    Label("Begin a new journey", systemImage: "arrow.counterclockwise")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(PrimaryButtonStyle())
                .accessibilityHint("Restarts the story from the beginning")
            }
        } else {
            VStack(alignment: .leading, spacing: 12) {
                Text("What will you do?")
                    .font(.headline)
                    .foregroundStyle(.cream)
                    .accessibilityAddTraits(.isHeader)
                ForEach(scene.choices) { choice in
                    let lock = choice.lockReason(state)
                    Button { choose(choice) } label: {
                        VStack(alignment: .leading, spacing: 5) {
                            Text(choice.title).font(.headline)
                            Text(choice.hint).font(.subheadline).foregroundStyle(.mist)
                            if let check = choice.check, check.passes(state) {
                                Label(check.label(for: state), systemImage: check.stat.icon)
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(.gold)
                            }
                            if let lock = lock {
                                Label(lock, systemImage: "lock.fill")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(.ember)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .buttonStyle(ChoiceButtonStyle())
                    .disabled(lock != nil)
                    .accessibilityLabel(choice.title)
                    .accessibilityHint(lock ?? choice.hint)
                }
            }
        }
    }

    private var epilogue: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Journey complete", systemImage: "medal.fill")
                .font(.headline)
                .foregroundStyle(.gold)
            Text("Level \(state.level) · \(state.history.count) decisions · \(state.victories) fights won · \(state.renown) renown")
                .font(.subheadline)
                .foregroundStyle(.mist)
            Divider().overlay(.mist.opacity(0.25))
            Text("What became of them")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.cream)
                .accessibilityAddTraits(.isHeader)
            ForEach(Fates.lines(for: state), id: \.self) { line in
                Text(line)
                    .font(.subheadline)
                    .foregroundStyle(.cream.opacity(0.92))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.gold.opacity(0.12), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private var footer: some View {
        HStack {
            Text("ASHEN ROAD")
                .font(.caption2.weight(.bold)).tracking(2)
            Spacer()
            Text("Original accessible story RPG")
                .font(.caption2)
        }
        .foregroundStyle(.mist.opacity(0.75))
        .padding(.top, 8)
    }

    private var journal: some View {
        Group {
            if !state.history.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    Label("Journey so far", systemImage: "book.closed.fill")
                        .font(.headline)
                    Text("\(state.history.count) decisions made · Your choices shape the ending.")
                        .font(.subheadline)
                        .foregroundStyle(.mist)
                    Divider().overlay(.mist.opacity(0.25))
                    ForEach(Array(state.history.suffix(3).reversed().enumerated()), id: \.offset) { _, id in
                        Label(Story.scenes[id]?.title ?? "Unknown road", systemImage: "chevron.right")
                            .font(.caption)
                            .foregroundStyle(.cream.opacity(0.88))
                    }
                    if let latestChoice = state.choiceLog.last {
                        Divider().overlay(.mist.opacity(0.25))
                        Label(latestChoice, systemImage: "checkmark.seal.fill")
                            .font(.caption)
                            .foregroundStyle(.gold)
                    }
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.black.opacity(0.34), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .accessibilityElement(children: .combine)
            }
        }
    }

    private func choose(_ choice: Choice) {
        guard choice.lockReason(state) == nil else { return }
        let destination = choice.destination
        let entry = choice.journalEntry ?? choice.title
        if choice.check != nil {
            state.checksPassed += 1
            state.gainXP(3)
        } else {
            state.gainXP(1)
        }
        choice.consequence(&state)

        state.history.append(sceneID)
        state.visited.append(destination)
        state.choiceLog.append(entry)
        AchievementBook.update(&state)
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.28)) { sceneID = destination }
        save()
        UIAccessibility.post(notification: .screenChanged, argument: scene.title)
    }

    private func finishCombat(_ encounter: Encounter, outcome: CombatOutcome, line: String) {
        let destination: String
        switch outcome {
        case .victory: destination = encounter.victoryDestination
        case .fled, .defeated: destination = encounter.escapeDestination
        }
        state.history.append(sceneID)
        state.visited.append(destination)
        state.choiceLog.append(line)
        AchievementBook.update(&state)
        save()
        // Leave the final combat line on screen briefly before moving on.
        DispatchQueue.main.asyncAfter(deadline: .now() + (reduceMotion ? 0.4 : 1.2)) {
            withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.28)) { sceneID = destination }
            save()
            UIAccessibility.post(notification: .screenChanged, argument: scene.title)
        }
    }

    private func restart() {
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.28)) { state = GameState(); sceneID = Story.startScene }
        save()
        UIAccessibility.post(notification: .announcement, argument: "A new journey begins.")
    }

    private func save() {
        JourneyPersistence.save(state: state, sceneID: sceneID)
    }
}

private struct StatPill: View {
    let icon: String; let text: String
    var body: some View {
        Label(text, systemImage: icon)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.cream)
            .padding(.horizontal, 10).padding(.vertical, 7)
            .background(.white.opacity(0.09), in: Capsule())
    }
}

struct ChoiceButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.padding(18).foregroundStyle(Color.cream)
            .background(configuration.isPressed ? Color.ember.opacity(0.32) : Color.panel, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Color.gold.opacity(configuration.isPressed ? 0.9 : 0.42), lineWidth: 1.5))
            .opacity(isEnabled ? 1 : 0.62)
            .scaleEffect(configuration.isPressed ? 0.985 : 1)
    }
}

struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.padding(18).font(.headline).foregroundStyle(Color.ink)
            .background(Color.gold, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("largeText") private var largeText = false
    @AppStorage("reduceMotionOverride") private var reduceMotion = false
    var body: some View {
        NavigationStack {
            Form {
                Section("Reading") { Toggle("Use extra-large text", isOn: $largeText) }
                Section("Motion") { Toggle("Reduce transitions", isOn: $reduceMotion) }
                Section { Text("Ashen Road supports VoiceOver, Dynamic Type, high-contrast controls, and screen-change announcements.").font(.footnote) }
            }
            .navigationTitle("Accessibility")
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } } }
        }
    }
}

// Declared on ShapeStyle so `.gold` works in foregroundStyle and as Color.gold.
extension ShapeStyle where Self == Color {
    static var ink: Color { Color(red: 0.045, green: 0.055, blue: 0.075) }
    static var panel: Color { Color(red: 0.105, green: 0.12, blue: 0.15) }
    static var cream: Color { Color(red: 0.97, green: 0.93, blue: 0.84) }
    static var mist: Color { Color(red: 0.74, green: 0.78, blue: 0.80) }
    static var gold: Color { Color(red: 0.98, green: 0.72, blue: 0.28) }
    static var ember: Color { Color(red: 0.90, green: 0.28, blue: 0.18) }
}
