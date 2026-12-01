import SwiftUI
import UIKit

struct AdventureView: View {
    @State private var state: GameState
    @State private var sceneID: String
    @State private var showSettings = false
    @AppStorage("reduceMotionOverride") private var reduceMotionOverride = false
    @AppStorage("largeText") private var largeText = false
    @Environment(\.accessibilityReduceMotion) private var systemReduceMotion
    private let exitAction: () -> Void

    init(startFresh: Bool = false, exitAction: @escaping () -> Void = {}) {
        self.exitAction = exitAction
        let defaults = JourneyPersistence.defaults
        if startFresh {
            _state = State(initialValue: GameState())
            _sceneID = State(initialValue: "wake")
        } else {
            let resolve = defaults.object(forKey: "savedResolve") == nil ? 3 : defaults.integer(forKey: "savedResolve")
            let supplies = defaults.object(forKey: "savedSupplies") == nil ? 2 : defaults.integer(forKey: "savedSupplies")
            _state = State(initialValue: GameState(resolve: resolve, supplies: supplies, renown: defaults.integer(forKey: "savedRenown"), visited: ["wake"], history: defaults.stringArray(forKey: "savedHistory") ?? []))
            _sceneID = State(initialValue: defaults.string(forKey: "savedSceneID") ?? "wake")
        }
    }

    private var scene: Scene { Story.scenes[sceneID] ?? Story.scenes["wake"]! }
    private var reduceMotion: Bool { systemReduceMotion || reduceMotionOverride }

    var body: some View {
        NavigationStack {
            ZStack {
                SceneBackdrop(sceneID: sceneID)

                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        header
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
                    Button { showSettings = true } label: {
                        Image(systemName: "textformat.size")
                    }
                    .accessibilityLabel("Reading and accessibility settings")
                    .accessibilityHint("Change text size and motion settings")
                }
            }
            .sheet(isPresented: $showSettings) { SettingsView() }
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
            HStack(spacing: 10) {
                StatPill(icon: "flame.fill", label: "Resolve", value: state.resolve)
                StatPill(icon: "bag.fill", label: "Supplies", value: state.supplies)
                StatPill(icon: "star.fill", label: "Renown", value: state.renown)
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Your condition: resolve \(state.resolve), supplies \(state.supplies), renown \(state.renown)")
        }
    }

    private var storyCard: some View {
        VStack(alignment: .leading, spacing: 18) {
            Image(systemName: "sparkles")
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
        if scene.choices.isEmpty {
            Button(action: restart) {
                Label("Begin a new journey", systemImage: "arrow.counterclockwise")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(PrimaryButtonStyle())
            .accessibilityHint("Restarts the story from the beginning")
        } else {
            VStack(alignment: .leading, spacing: 12) {
                Text("What will you do?")
                    .font(.headline)
                    .foregroundStyle(.cream)
                    .accessibilityAddTraits(.isHeader)
                ForEach(scene.choices) { choice in
                    Button { choose(choice) } label: {
                        VStack(alignment: .leading, spacing: 5) {
                            Text(choice.title).font(.headline)
                            Text(choice.hint).font(.subheadline).foregroundStyle(.mist)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .buttonStyle(ChoiceButtonStyle())
                    .accessibilityLabel(choice.title)
                    .accessibilityHint(choice.hint)
                }
            }
        }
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
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.black.opacity(0.34), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .accessibilityElement(children: .combine)
            }
        }
    }

    private func choose(_ choice: Choice) {
        state.history.append(sceneID)
        choice.consequence(&state)
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.28)) { sceneID = choice.destination }
        save()
        UIAccessibility.post(notification: .screenChanged, argument: scene.title)
    }

    private func restart() {
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.28)) { state = GameState(); sceneID = "wake" }
        save()
        UIAccessibility.post(notification: .announcement, argument: "A new journey begins.")
    }

    private func save() {
        let defaults = JourneyPersistence.defaults
        defaults.set(sceneID, forKey: "savedSceneID")
        defaults.set(state.resolve, forKey: "savedResolve")
        defaults.set(state.supplies, forKey: "savedSupplies")
        defaults.set(state.renown, forKey: "savedRenown")
        defaults.set(state.history, forKey: "savedHistory")
        defaults.set(true, forKey: "hasSavedJourney")
    }
}

private struct StatPill: View {
    let icon: String; let label: String; let value: Int
    var body: some View {
        Label("\(value)", systemImage: icon)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.cream)
            .padding(.horizontal, 10).padding(.vertical, 7)
            .background(.white.opacity(0.09), in: Capsule())
    }
}

private struct ChoiceButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.padding(18).foregroundStyle(Color.cream)
            .background(configuration.isPressed ? Color.ember.opacity(0.32) : Color.panel, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Color.gold.opacity(configuration.isPressed ? 0.9 : 0.42), lineWidth: 1.5))
            .scaleEffect(configuration.isPressed ? 0.985 : 1)
    }
}

private struct PrimaryButtonStyle: ButtonStyle {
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

extension Color {
    static let ink = Color(red: 0.045, green: 0.055, blue: 0.075)
    static let panel = Color(red: 0.105, green: 0.12, blue: 0.15)
    static let cream = Color(red: 0.97, green: 0.93, blue: 0.84)
    static let mist = Color(red: 0.74, green: 0.78, blue: 0.80)
    static let gold = Color(red: 0.98, green: 0.72, blue: 0.28)
    static let ember = Color(red: 0.90, green: 0.28, blue: 0.18)
}
