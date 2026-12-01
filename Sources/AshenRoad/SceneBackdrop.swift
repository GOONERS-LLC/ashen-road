import SwiftUI

/// Decorative, rendered scene art. It is always hidden from assistive technology:
/// every story detail is available in the written scene description.
struct SceneBackdrop: View {
    let sceneID: String
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    private var palette: [Color] {
        switch sceneID {
        case "river", "memory": return [.midnightBlue, .riverBlue, .steel]
        case "lighthouse", "tower", "flame", "coastEnd", "seaEnd": return [.storm, .indigo, .ink]
        case "smugglers": return [.wine, .charcoal, .ink]
        case "vault": return [.midnightBlue, .steel, .ink]
        case "homeEnd": return [.dawn, .ember, .ink]
        case "village", "stranger": return [.charcoal, .wine, .ink]
        default: return [.charcoal, .ember.opacity(0.6), .ink]
        }
    }

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                LinearGradient(colors: palette, startPoint: .top, endPoint: .bottom)
                starField(size: proxy.size)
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
            for dot in dots {
                context.fill(Path(ellipseIn: CGRect(x: size.width * dot.0, y: size.height * dot.1, width: dot.2, height: dot.2)), with: .color(.cream.opacity(0.65)))
            }
        }
        .opacity(reduceTransparency ? 0.4 : 1)
    }

    private func horizon(size: CGSize) -> some View {
        ZStack(alignment: .bottom) {
            Path { path in
                path.move(to: .zero)
                path.addLine(to: CGPoint(x: size.width * 0.18, y: size.height * 0.54))
                path.addLine(to: CGPoint(x: size.width * 0.36, y: size.height * 0.42))
                path.addLine(to: CGPoint(x: size.width * 0.58, y: size.height * 0.60))
                path.addLine(to: CGPoint(x: size.width * 0.77, y: size.height * 0.38))
                path.addLine(to: CGPoint(x: size.width, y: size.height * 0.56))
                path.addLine(to: CGPoint(x: size.width, y: size.height))
                path.addLine(to: CGPoint(x: 0, y: size.height))
                path.closeSubpath()
            }
            .fill(.black.opacity(0.45))

            if ["lighthouse", "coastEnd", "homeEnd"].contains(sceneID) {
                Lighthouse()
                    .fill(.black.opacity(0.65))
                    .frame(width: 90, height: 200)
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

extension Color {
    static let charcoal = Color(red: 0.10, green: 0.07, blue: 0.09)
    static let midnightBlue = Color(red: 0.035, green: 0.10, blue: 0.19)
    static let riverBlue = Color(red: 0.10, green: 0.39, blue: 0.52)
    static let steel = Color(red: 0.24, green: 0.34, blue: 0.41)
    static let storm = Color(red: 0.12, green: 0.13, blue: 0.23)
    static let indigo = Color(red: 0.19, green: 0.13, blue: 0.33)
    static let wine = Color(red: 0.26, green: 0.06, blue: 0.10)
    static let dawn = Color(red: 0.49, green: 0.16, blue: 0.15)
}
