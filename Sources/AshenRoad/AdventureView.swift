import SwiftUI
import UIKit

/// The journey screen: a status bar on top, the story in the middle, choices under it,
/// and the CHARACTER · INVENTORY · QUESTS bar along the bottom.
struct AdventureView: View {
    @State private var state: GameState
    @State private var sceneID: String
    @State private var lastEntry: String?
    @State private var showSettings = false
    @State private var showMenu = false
    @State private var panel: JourneyTab?
    @State private var checkpoints: [JourneyPersistence.Checkpoint] = JourneyPersistence.loadCheckpoints()
    @State private var showRewind = false
    @AppStorage("reduceMotionOverride") private var reduceMotionOverride = false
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
    private var encounter: Encounter? { Story.encounter(sceneID, for: state) }
    private var isDeath: Bool { scene.chapter == "DEATH" }
    private var reduceMotion: Bool { systemReduceMotion || reduceMotionOverride }

    var body: some View {
        ZStack {
            SceneBackdrop(sceneID: sceneID)
            LinearGradient(colors: [.black.opacity(0.55), .black.opacity(0.35), .black.opacity(0.7)], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
                .accessibilityHidden(true)

            VStack(spacing: 0) {
                StatusBar(state: state) { showMenu = true }
                ScrollView {
                    VStack(spacing: 26) {
                        if let encounter {
                            CombatView(state: $state, encounter: encounter, intro: scene.body) { outcome, line in
                                finishCombat(encounter, outcome: outcome, line: line)
                            }
                            .id(sceneID)
                        } else {
                            passage
                            choices
                        }
                    }
                    .padding(.horizontal, 22)
                    .padding(.vertical, 24)
                    .frame(maxWidth: 640)
                    .frame(maxWidth: .infinity)
                }
                .scrollIndicators(.hidden)
                if encounter == nil && !isDeath {
                    JourneyTabBar(state: state, selected: nil) { panel = $0 }
                }
            }
        }
        .preferredColorScheme(.dark)
        .tint(.gold)
        .sheet(item: $panel) { tab in
            CharacterSheetView(state: $state, startTab: tab, onSave: save)
                .presentationDetents([.fraction(0.9), .large])
        }
        .sheet(isPresented: $showSettings) { SettingsView() }
        .sheet(isPresented: $showRewind) { rewindSheet }
        .onAppear { recordEndingIfNeeded() }
        .confirmationDialog("Journey", isPresented: $showMenu, titleVisibility: .hidden) {
            Button("Reading settings") { showSettings = true }
            Button("Save and return to menu") { save(); exitAction() }
            Button("Cancel", role: .cancel) {}
        }
    }

    // MARK: Story

    private var passage: some View {
        VStack(spacing: 18) {
            if let lastEntry {
                Text(lastEntry)
                    .font(.subheadline)
                    .foregroundStyle(.cream.opacity(0.42))
                    .multilineTextAlignment(.center)
                    .accessibilityLabel("Previously: \(lastEntry)")
            }
            VStack(spacing: 6) {
                Text(scene.chapter)
                    .font(.caption.weight(.semibold)).tracking(2)
                    .foregroundStyle(.gold.opacity(0.85))
                Text(scene.title)
                    .font(.system(.title2, design: .serif, weight: .semibold))
                    .foregroundStyle(.cream)
                    .accessibilityAddTraits(.isHeader)
            }
            .multilineTextAlignment(.center)
            Text(scene.body)
                .font(.title3.leading(.loose))
                .foregroundStyle(.cream)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .shadow(color: .black.opacity(0.6), radius: 6)
            ForEach(Reactions.lines(for: sceneID, state), id: \.self) { line in
                Text(line)
                    .font(.body.leading(.loose).italic())
                    .foregroundStyle(.cream.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Text(scene.ambience)
                .font(.footnote.italic())
                .foregroundStyle(.mist.opacity(0.8))
                .accessibilityLabel("Atmosphere: \(scene.ambience)")
        }
        .frame(maxWidth: .infinity)
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.35), value: sceneID)
    }

    @ViewBuilder private var choices: some View {
        VStack(spacing: 12) {
            if state.statPoints > 0 {
                Button { panel = .character } label: {
                    Text("You have **\(state.statPoints)** unspent stat point\(state.statPoints == 1 ? "" : "s")")
                        .font(.subheadline).foregroundStyle(.gold)
                }
                .buttonStyle(.plain)
                .accessibilityHint("Opens the character sheet")
            }
            if isDeath {
                deathControls
            } else if scene.choices.isEmpty {
                if scene.chapter == "EPILOGUE" { epilogue }
                if scene.chapter == "EPILOGUE" && ActTwo.leadsOn.contains(sceneID) && !state.has("act2") {
                    Button(action: beginActTwo) {
                        VStack(spacing: 4) {
                            Text("Continue: Act II · The Waking").font(.headline)
                            Text("Forty nights later, the sea goes out").font(.caption).foregroundStyle(.mist)
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(ChoiceButtonStyle())
                }
                Button(action: restart) {
                    Text("Begin a new journey").frame(maxWidth: .infinity)
                }
                .buttonStyle(ChoiceButtonStyle())
                .accessibilityHint("Restarts the story from the beginning")
            } else {
                ForEach(scene.choices) { choice in
                    let lock = choice.lockReason(state)
                    Button { choose(choice) } label: {
                        VStack(spacing: 4) {
                            Text(choice.title).font(.headline)
                            Text(choice.hint).font(.caption).foregroundStyle(.mist)
                            if let check = choice.check, lock == nil {
                                Label(check.label(for: state), systemImage: check.stat.icon)
                                    .font(.caption.weight(.semibold)).foregroundStyle(.gold)
                            }
                            if let lock {
                                Label(lock, systemImage: "lock.fill")
                                    .font(.caption.weight(.semibold)).foregroundStyle(.ember)
                            }
                        }
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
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
        VStack(spacing: 12) {
            Text("JOURNEY COMPLETE").font(.caption.weight(.bold)).tracking(2).foregroundStyle(.gold)
            Text("Level \(state.level) · \(state.history.count) decisions · \(state.victories) fights won · \(state.renown) renown")
                .font(.subheadline).foregroundStyle(.mist).multilineTextAlignment(.center)
            Divider().overlay(Color.mist.opacity(0.25))
            Text("What became of them")
                .font(.system(.title3, design: .serif, weight: .semibold)).foregroundStyle(.cream)
                .accessibilityAddTraits(.isHeader)
            ForEach(Fates.lines(for: state), id: \.self) { line in
                Text(line)
                    .font(.body).foregroundStyle(.cream.opacity(0.92))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .background(Color.panel.opacity(0.85), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

    // MARK: Flow

    private func choose(_ choice: Choice) {
        guard choice.lockReason(state) == nil else { return }
        pushCheckpoint()
        let destination = choice.destination
        var entry = choice.journalEntry ?? choice.title
        if sceneID == "waymark" { state.passNight() }
        if choice.check != nil {
            state.checksPassed += 1
            state.gainXP(3)
        } else {
            state.gainXP(1)
        }
        choice.consequence(&state)
        if let departure = CompanionBook.departures(&state) { entry = departure }

        state.history.append(sceneID)
        state.visited.append(destination)
        state.choiceLog.append(entry)
        AchievementBook.update(&state)
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.28)) {
            lastEntry = entry
            sceneID = destination
        }
        recordEndingIfNeeded()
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
        DispatchQueue.main.asyncAfter(deadline: .now() + (reduceMotion ? 0.4 : 1.4)) {
            withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.28)) {
                lastEntry = line
                sceneID = destination
            }
            recordEndingIfNeeded()
            save()
            UIAccessibility.post(notification: .screenChanged, argument: scene.title)
        }
    }

    private func restart() {
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.28)) {
            state = GameState(); sceneID = Story.startScene; lastEntry = nil
        }
        checkpoints = []
        JourneyPersistence.saveCheckpoints([])
        save()
        UIAccessibility.post(notification: .announcement, argument: "A new journey begins.")
    }

    // MARK: Checkpoints, deaths, Act II

    private func pushCheckpoint() {
        guard !isDeath else { return }
        checkpoints.append(JourneyPersistence.Checkpoint(sceneID: sceneID, state: state))
        if checkpoints.count > JourneyPersistence.checkpointLimit { checkpoints.removeFirst(checkpoints.count - JourneyPersistence.checkpointLimit) }
        JourneyPersistence.saveCheckpoints(checkpoints)
    }

    private func restore(_ checkpoint: JourneyPersistence.Checkpoint) {
        if let index = checkpoints.firstIndex(where: { $0.id == checkpoint.id }) {
            checkpoints.removeSubrange(index...)
            JourneyPersistence.saveCheckpoints(checkpoints)
        }
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.28)) {
            state = checkpoint.state
            sceneID = checkpoint.sceneID
            lastEntry = nil
        }
        save()
        UIAccessibility.post(notification: .screenChanged, argument: scene.title)
    }

    @ViewBuilder private var deathControls: some View {
        VStack(spacing: 14) {
            if let last = checkpoints.last {
                Button { restore(last) } label: {
                    Text("Try again").font(.title3).frame(maxWidth: .infinity)
                }
                .buttonStyle(ChoiceButtonStyle())
                .accessibilityHint("Go back to just before this choice")
                Text("Latest save: \(last.title), \(last.savedAt.formatted(.relative(presentation: .named)))")
                    .font(.footnote.italic()).foregroundStyle(.mist)
                    .multilineTextAlignment(.center)
                if checkpoints.count > 1 {
                    Text("or").foregroundStyle(.cream)
                    Button { showRewind = true } label: {
                        Text("REWIND TO AN OLDER SAVE").font(.footnote.weight(.semibold)).tracking(0.8)
                            .padding(.horizontal, 22).padding(.vertical, 10)
                            .frame(minHeight: 44)
                            .foregroundStyle(.cream)
                            .background(Color.ink.opacity(0.9), in: Capsule())
                    }
                    .buttonStyle(.plain)
                }
            } else {
                Button(action: restart) {
                    Text("Begin a new journey").frame(maxWidth: .infinity)
                }
                .buttonStyle(ChoiceButtonStyle())
            }
        }
    }

    private var rewindSheet: some View {
        NavigationStack {
            List(checkpoints.reversed()) { checkpoint in
                Button {
                    showRewind = false
                    restore(checkpoint)
                } label: {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Level \(checkpoint.state.level) · \(checkpoint.title)").font(.headline).foregroundStyle(.cream)
                        Text(String((Story.scenes[checkpoint.sceneID]?.body ?? "").prefix(90)) + "…")
                            .font(.subheadline).foregroundStyle(.mist)
                        Text(checkpoint.savedAt.formatted(.relative(presentation: .named)))
                            .font(.caption).foregroundStyle(.mist.opacity(0.7))
                    }
                }
                .listRowBackground(Color.ink.opacity(0.6))
            }
            .scrollContentBackground(.hidden)
            .background(Color.panel.ignoresSafeArea())
            .navigationTitle("Rewind")
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Back") { showRewind = false } } }
        }
        .preferredColorScheme(.dark)
    }

    private func recordEndingIfNeeded() {
        guard scene.chapter == "EPILOGUE" else { return }
        JourneyPersistence.recordEnding(sceneID)
        if state.has("act2") && !state.has("act2_done") {
            state.mark("act2_done")
            save()
        }
    }

    private func beginActTwo() {
        pushCheckpoint()
        state.mark("act2")
        for _ in 0..<5 { state.passNight() }
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.28)) {
            lastEntry = "The beacon burned for forty nights."
            sceneID = "a2Start"
        }
        save()
        UIAccessibility.post(notification: .screenChanged, argument: scene.title)
    }
    private func save() {
        JourneyPersistence.save(state: state, sceneID: sceneID)
    }
}

/// The strip along the top: health bar, level, silver, resolve, supplies, and the menu button.
struct StatusBar: View {
    let state: GameState
    let onMenu: () -> Void

    var body: some View {
        HStack(spacing: 14) {
            HStack(spacing: 8) {
                caption("HP")
                ThinBar(value: Double(state.health), total: Double(state.maxHealth), tint: healthTint, height: 10)
                    .frame(width: 48)
            }
            stat("LVL", "\(state.level)")
            stat("SILVER", "\(state.silver)")
            HStack(spacing: 10) {
                Label("\(state.resolve)", systemImage: "flame.fill")
                Label("\(state.supplies)", systemImage: "bag.fill")
            }
            .font(.footnote.weight(.semibold).monospacedDigit())
            .foregroundStyle(.mist)
            .labelStyle(.titleAndIcon)
            Spacer(minLength: 0)
            Button(action: onMenu) {
                Image(systemName: "gearshape.fill").font(.title2).foregroundStyle(.mist)
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel("Menu")
            .accessibilityHint("Reading settings and return to the main menu")
        }
        .lineLimit(1)
        .minimumScaleFactor(0.75)
        .padding(.leading, 18).padding(.trailing, 8)
        .padding(.vertical, 4)
        .background(Color.ink.opacity(0.55))
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Level \(state.level), health \(state.health) of \(state.maxHealth), silver \(state.silver), resolve \(state.resolve), supplies \(state.supplies)")
    }

    private var healthTint: Color {
        let ratio = Double(state.health) / Double(max(1, state.maxHealth))
        if ratio > 0.6 { return Color(red: 0.25, green: 0.62, blue: 0.24) }
        if ratio > 0.3 { return Color(red: 0.6, green: 0.62, blue: 0.22) }
        return .ember
    }

    private func caption(_ text: String) -> some View {
        Text(text).font(.caption).tracking(1).foregroundStyle(.mist)
    }

    private func stat(_ label: String, _ value: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            caption(label)
            Text(value).font(.body.monospacedDigit()).foregroundStyle(.cream)
        }
    }
}

/// Wide dark capsule used for story choices and most buttons.
struct ChoiceButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.horizontal, 22).padding(.vertical, 11)
            .frame(minHeight: 44)
            .foregroundStyle(Color.cream)
            .background(configuration.isPressed ? Color.ember.opacity(0.35) : Color.ink.opacity(0.88), in: RoundedRectangle(cornerRadius: 30, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 30, style: .continuous).stroke(Color.gold.opacity(configuration.isPressed ? 0.9 : 0.3), lineWidth: 1))
            .opacity(isEnabled ? 1 : 0.55)
            .scaleEffect(configuration.isPressed ? 0.985 : 1)
    }
}

struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.padding(18).font(.headline).foregroundStyle(Color.ink)
            .background(Color.gold, in: RoundedRectangle(cornerRadius: 30, style: .continuous))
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
