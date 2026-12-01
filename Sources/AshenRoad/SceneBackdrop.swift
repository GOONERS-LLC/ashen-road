import SwiftUI

/// Decorative, rendered scene art. It is always hidden from assistive technology:
/// every story detail is available in the written scene description.
struct SceneBackdrop: View {
    let sceneID: String
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    /// Stable scene-specific seed: every story and Long Road scene receives its own composition.
    private var sceneSeed: Int {
        sceneID.utf8.reduce(5_381) { ($0 &* 33) &+ Int($1) } & 0x7fff_ffff
    }

    private var palette: [Color] {
        switch sceneID {
        case "river", "memory": return [.midnightBlue, .riverBlue, .steel]
        case "lighthouse", "tower", "flame", "coastEnd", "seaEnd", "networkEnd", "watchEnd", "seaCaves", "stair", "bellwright", "bellwrightBattle", "bellwrightSpared", "bellEnd": return [.storm, .duskIndigo, .ink]
        case "smugglers", "greywater", "tavern", "docks", "alleyBattle", "pit", "pitBattle": return [.wine, .charcoal, .ink]
        case "vault", "titheHall", "wardenReward", "titheEnd": return [.midnightBlue, .steel, .ink]
        case "homeEnd", "origin", "forge": return [.dawn, .ember, .ink]
        case "village", "stranger": return [.charcoal, .wine, .ink]
        default: return [.charcoal, .ember.opacity(0.6), .ink]
        }
    }

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                LinearGradient(colors: palette, startPoint: .top, endPoint: .bottom)
                starField(size: proxy.size)
                sceneSignature(size: proxy.size)
                weather(size: proxy.size)
                horizon(size: proxy.size)
                vignette
            }
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }

    private func starField(size: CGSize) -> some View {
        Canvas { context, size in
            let dots: [(CGFloat, CGFloat, CGFloat)] = [
                (0.08,0.13,1.4),(0.19,0.25,0.8),(0.29,0.10,1.1),(0.43,0.19,1.2),
                (0.58,0.09,0.9),(0.72,0.22,1.2),(0.84,0.12,0.8),(0.92,0.29,1.4),
                (0.12,0.40,0.7),(0.37,0.34,0.9),(0.66,0.38,1.2),(0.79,0.43,0.8)
            ]
            for (index, dot) in dots.enumerated() {
                let nudge = CGFloat((sceneSeed >> (index % 12)) & 15) / 320
                context.fill(Path(ellipseIn: CGRect(x: size.width * (dot.0 + nudge), y: size.height * (dot.1 + nudge), width: dot.2, height: dot.2)), with: .color(.cream.opacity(0.65)))
            }
        }
        .opacity(reduceTransparency ? 0.4 : 1)
    }

    private func sceneSignature(size: CGSize) -> some View {
        Canvas { context, size in
            let hue = Double(sceneSeed % 360) / 360
            let accent = Color(hue: hue, saturation: 0.52, brightness: 0.95)
            for index in 0..<5 {
                let x = CGFloat((sceneSeed &+ index * 97) % 91 + 4) / 100 * size.width
                let y = CGFloat((sceneSeed &+ index * 53) % 47 + 8) / 100 * size.height
                let radius = CGFloat(24 + ((sceneSeed >> (index + 2)) & 31))
                context.stroke(Path(ellipseIn: CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2)), with: .color(accent.opacity(0.075)), lineWidth: 1.4)
            }
        }
        .opacity(reduceTransparency ? 0.35 : 1)
    }

    private func weather(size: CGSize) -> some View {
        Canvas { context, size in
            let stormScenes = ["lighthouse", "tower", "flame", "coastEnd", "seaEnd", "networkEnd", "watchEnd", "seaCaves", "vault"]
            guard stormScenes.contains(sceneID) else { return }
            for index in 0..<34 {
                let x = CGFloat((index * 73) % 100) / 100 * size.width
                let y = CGFloat((index * 41) % 100) / 100 * size.height
                var streak = Path()
                streak.move(to: CGPoint(x: x, y: y))
                streak.addLine(to: CGPoint(x: x - 13, y: y + 42))
                context.stroke(streak, with: .color(.mist.opacity(0.13)), lineWidth: 1)
            }
        }
        .opacity(reduceTransparency ? 0.35 : 1)
    }

    private func horizon(size: CGSize) -> some View {
        ZStack(alignment: .bottom) {
            Path { path in
                path.move(to: .zero)
                let shift = CGFloat(sceneSeed % 15) / 100
                path.addLine(to: CGPoint(x: size.width * 0.18, y: size.height * (0.50 + shift)))
                path.addLine(to: CGPoint(x: size.width * 0.36, y: size.height * (0.37 + shift)))
                path.addLine(to: CGPoint(x: size.width * 0.58, y: size.height * (0.56 + shift)))
                path.addLine(to: CGPoint(x: size.width * 0.77, y: size.height * (0.33 + shift)))
                path.addLine(to: CGPoint(x: size.width, y: size.height * 0.56))
                path.addLine(to: CGPoint(x: size.width, y: size.height))
                path.addLine(to: CGPoint(x: 0, y: size.height))
                path.closeSubpath()
            }
            .fill(.black.opacity(0.45))

            if ["lighthouse", "tower", "flame", "coastEnd", "homeEnd", "seaEnd", "networkEnd", "watchEnd", "titheEnd", "bellEnd"].contains(sceneID) {
                ZStack {
                    if ["flame", "coastEnd", "homeEnd", "seaEnd", "networkEnd", "watchEnd", "titheEnd", "bellEnd"].contains(sceneID) {
                        BeaconRays()
                            .fill(.gold.opacity(reduceTransparency ? 0.10 : 0.24))
                            .frame(width: size.width * 0.85, height: size.height * 0.30)
                            .offset(x: size.width * 0.18, y: -size.height * 0.27)
                    }
                    Lighthouse()
                        .fill(.black.opacity(0.65))
                        .frame(width: 90, height: 200)
                }
                .offset(x: size.width * 0.27, y: -size.height * 0.22)
            } else if ["river", "memory"].contains(sceneID) {
                River()
                    .stroke(.riverBlue.opacity(0.65), style: StrokeStyle(lineWidth: 18, lineCap: .round))
                    .frame(width: size.width * 0.8, height: size.height * 0.35)
                    .offset(y: -size.height * 0.06)
            }
        }
    }

    private var vignette: some View {
        RadialGradient(colors: [.clear, .ink.opacity(0.88)], center: .center, startRadius: 90, endRadius: 600)
    }
}

private struct Lighthouse: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.addRect(CGRect(x: rect.midX - rect.width * 0.18, y: rect.height * 0.20, width: rect.width * 0.36, height: rect.height * 0.75))
        p.addRect(CGRect(x: rect.midX - rect.width * 0.28, y: rect.height * 0.12, width: rect.width * 0.56, height: rect.height * 0.12))
        p.move(to: CGPoint(x: rect.midX - rect.width * 0.38, y: rect.height * 0.12))
        p.addLine(to: CGPoint(x: rect.midX, y: 0))
        p.addLine(to: CGPoint(x: rect.midX + rect.width * 0.38, y: rect.height * 0.12))
        p.closeSubpath()
        return p
    }
}

private struct River: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.width * 0.18, y: 0))
        p.addCurve(to: CGPoint(x: rect.width * 0.8, y: rect.height), control1: CGPoint(x: rect.width * 0.75, y: rect.height * 0.25), control2: CGPoint(x: rect.width * 0.12, y: rect.height * 0.72))
        return p
    }
}

private struct BeaconRays: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let origin = CGPoint(x: rect.width * 0.14, y: rect.height * 0.72)
        p.move(to: origin)
        p.addLine(to: CGPoint(x: rect.width, y: rect.height * 0.08))
        p.addLine(to: CGPoint(x: rect.width, y: rect.height * 0.36))
        p.closeSubpath()
        p.move(to: origin)
        p.addLine(to: CGPoint(x: rect.width * 0.90, y: rect.height * 0.90))
        p.addLine(to: CGPoint(x: rect.width * 0.72, y: rect.height))
        p.closeSubpath()
        return p
    }
}

// Declared on ShapeStyle so `.gold` works in foregroundStyle and as Color.gold.
extension ShapeStyle where Self == Color {
    static var charcoal: Color { Color(red: 0.10, green: 0.07, blue: 0.09) }
    static var midnightBlue: Color { Color(red: 0.035, green: 0.10, blue: 0.19) }
    static var riverBlue: Color { Color(red: 0.10, green: 0.39, blue: 0.52) }
    static var steel: Color { Color(red: 0.24, green: 0.34, blue: 0.41) }
    static var storm: Color { Color(red: 0.12, green: 0.13, blue: 0.23) }
    static var duskIndigo: Color { Color(red: 0.19, green: 0.13, blue: 0.33) }
    static var wine: Color { Color(red: 0.26, green: 0.06, blue: 0.10) }
    static var dawn: Color { Color(red: 0.49, green: 0.16, blue: 0.15) }
}
