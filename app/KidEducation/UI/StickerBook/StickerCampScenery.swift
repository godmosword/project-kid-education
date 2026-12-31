import SwiftUI

/// 探險營地：沿用既有山丘、雲和紙紋畫法，帳篷與營火也由程式畫，不另生圖。
struct StickerCampScenery: View {
    var body: some View {
        GeometryReader { geometry in
            let size = geometry.size
            // 天空和地圖同色，白雲才不會像浮在草地上。
            PaperCutTheme.base
            hill(PaperCutTheme.hillBack, [0.42, 0.36, 0.44, 0.38], in: size)
            hill(PaperCutTheme.hillMiddle, [0.62, 0.56, 0.64, 0.58], in: size)
            hill(PaperCutTheme.hillFront, [0.82, 0.76, 0.84, 0.78], in: size)
            cloud(width: 78, x: 0.18, y: 0.16, in: size)
            cloud(width: 58, x: 0.78, y: 0.12, in: size)
            Tent()
                .frame(width: min(92, size.width * 0.28), height: min(78, size.height * 0.28))
                .position(x: size.width * 0.22, y: size.height * 0.62)
            Campfire()
                .frame(width: 36, height: 42)
                .position(x: size.width * 0.72, y: size.height * 0.70)
        }
        .accessibilityHidden(true)
        .allowsHitTesting(false)
    }

    private func hill(_ color: Color, _ crest: [CGFloat], in size: CGSize) -> some View {
        CampHill(crest: crest).fill(color)
            .shadow(color: PaperCutTheme.shadow.opacity(0.28), radius: 4, y: -2)
            .frame(width: size.width, height: size.height)
    }

    private func cloud(width: CGFloat, x: CGFloat, y: CGFloat, in size: CGSize) -> some View {
        CampCloud().fill(.white)
            .shadow(color: PaperCutTheme.shadow.opacity(0.3), radius: 3, y: 3)
            .frame(width: width, height: width * 0.46)
            .position(x: size.width * x, y: size.height * y)
    }
}

private struct CampHill: Shape {
    let crest: [CGFloat]

    func path(in rect: CGRect) -> Path {
        let step = rect.width / CGFloat(max(crest.count - 1, 1))
        let points = crest.enumerated().map { CGPoint(x: rect.minX + step * CGFloat($0.offset), y: rect.height * $0.element) }
        return Path { path in
            path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
            guard let first = points.first else { return }
            path.addLine(to: first)
            for (from, to) in zip(points, points.dropFirst()) {
                let middle = (from.x + to.x) / 2
                path.addCurve(to: to, control1: CGPoint(x: middle, y: from.y), control2: CGPoint(x: middle, y: to.y))
            }
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
            path.closeSubpath()
        }
    }
}

private struct CampCloud: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width, h = rect.height
        var path = Path()
        path.addRoundedRect(in: CGRect(x: rect.minX, y: rect.minY + h * 0.55, width: w, height: h * 0.45),
                            cornerSize: CGSize(width: h * 0.22, height: h * 0.22))
        path.addEllipse(in: CGRect(x: rect.minX + w * 0.12, y: rect.minY + h * 0.25, width: w * 0.36, height: h * 0.72))
        path.addEllipse(in: CGRect(x: rect.minX + w * 0.36, y: rect.minY, width: w * 0.44, height: h * 0.9))
        return path
    }
}

/// 三角帳篷，門口留一塊深一點的紙。
private struct Tent: View {
    var body: some View {
        ZStack {
            TentCloth().fill(PaperCutTheme.orange)
                .shadow(color: PaperCutTheme.shadow.opacity(0.4), radius: 3, y: 2)
            TentDoor().fill(PaperCutTheme.orangeEdge.opacity(0.85))
            TentCloth().stroke(PaperCutTheme.orangeEdge, lineWidth: 2)
        }
    }
}

private struct TentCloth: Shape {
    func path(in rect: CGRect) -> Path {
        Path { path in
            path.move(to: CGPoint(x: rect.midX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
            path.closeSubpath()
        }
    }
}

private struct TentDoor: Shape {
    func path(in rect: CGRect) -> Path {
        Path { path in
            path.move(to: CGPoint(x: rect.midX, y: rect.minY + rect.height * 0.38))
            path.addLine(to: CGPoint(x: rect.midX + rect.width * 0.16, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.midX - rect.width * 0.16, y: rect.maxY))
            path.closeSubpath()
        }
    }
}

/// 三片紙疊成的營火。
private struct Campfire: View {
    var body: some View {
        ZStack(alignment: .bottom) {
            Capsule().fill(PaperCutTheme.trailStitch).frame(width: 28, height: 7)
            Flame().fill(PaperCutTheme.orange).frame(width: 22, height: 30).offset(y: -4)
            Flame().fill(PaperCutTheme.yellow).frame(width: 12, height: 18).offset(y: -6)
        }
        .shadow(color: PaperCutTheme.shadow.opacity(0.35), radius: 2, y: 1)
    }
}

private struct Flame: Shape {
    func path(in rect: CGRect) -> Path {
        Path { path in
            path.move(to: CGPoint(x: rect.midX, y: rect.minY))
            path.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.maxY * 0.72),
                              control: CGPoint(x: rect.maxX, y: rect.midY))
            path.addQuadCurve(to: CGPoint(x: rect.minX, y: rect.maxY * 0.72),
                              control: CGPoint(x: rect.midX, y: rect.maxY))
            path.addQuadCurve(to: CGPoint(x: rect.midX, y: rect.minY),
                              control: CGPoint(x: rect.minX, y: rect.midY))
        }
    }
}
