import SwiftUI

/// 紙底上的剪紙風景，全部用程式畫，不動、不吃點擊、VoiceOver 也不唸。
enum PaperScene {
    /// 地圖：三層山丘、兩朵雲和燈塔。
    case map
    /// 遊戲與完成頁：只在下方放很淡的山丘和一朵雲。顏色夠淡，按鈕和卡片的外框才有 3:1。
    case game
}

struct PaperScenery: View {
    let scene: PaperScene

    var body: some View {
        GeometryReader { geometry in
            let size = geometry.size
            switch scene {
            case .map:
                cloud(width: 92, x: 0.15, y: 0.13, in: size)
                cloud(width: 70, x: 0.84, y: 0.10, in: size)
                Lighthouse()
                    .frame(width: 34, height: 96)
                    .position(x: size.width * 0.87, y: size.height * 0.31 - 48)
                hill(PaperCutTheme.hillBack, [0.32, 0.26, 0.34, 0.28])
                hill(PaperCutTheme.hillMiddle, [0.55, 0.49, 0.56, 0.50])
                hill(PaperCutTheme.hillFront, [0.80, 0.74, 0.81, 0.76])
            case .game:
                cloud(width: 84, x: 0.80, y: 0.66, in: size)
                hill(PaperCutTheme.hillPale, [0.77, 0.72, 0.79, 0.74])
                hill(PaperCutTheme.hillPaleFront, [0.88, 0.84, 0.89, 0.85])
            }
        }
        .accessibilityHidden(true)
        .allowsHitTesting(false)
    }

    private func hill(_ color: Color, _ crest: [CGFloat]) -> some View {
        Hill(crest: crest).fill(color)
            .shadow(color: PaperCutTheme.shadow.opacity(0.35), radius: 4, y: -2)
    }

    private func cloud(width: CGFloat, x: CGFloat, y: CGFloat, in size: CGSize) -> some View {
        Cloud().fill(.white)
            .shadow(color: PaperCutTheme.shadow.opacity(0.35), radius: 3, y: 3)
            .frame(width: width, height: width * 0.46)
            .position(x: size.width * x, y: size.height * y)
    }
}

/// 山丘：稜線經過四個等距的點（佔畫面高度的比例），往下填滿。
private struct Hill: Shape {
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

private struct Cloud: Shape {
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

/// 紅白條紋燈塔。
private struct Lighthouse: View {
    var body: some View {
        VStack(spacing: 0) {
            Roof().fill(PaperCutTheme.lighthouse).frame(height: 18)
            VStack(spacing: 0) {
                ForEach(0..<5, id: \.self) { index in
                    Rectangle().fill(index.isMultiple(of: 2) ? Color.white : PaperCutTheme.lighthouse)
                }
            }
            .clipShape(Tower())
        }
        .compositingGroup()
        .shadow(color: PaperCutTheme.shadow.opacity(0.5), radius: 3, y: 2)
    }

    private struct Roof: Shape {
        func path(in rect: CGRect) -> Path {
            Path { path in
                path.move(to: CGPoint(x: rect.midX, y: rect.minY))
                path.addLine(to: CGPoint(x: rect.minX + rect.width * 0.88, y: rect.maxY))
                path.addLine(to: CGPoint(x: rect.minX + rect.width * 0.12, y: rect.maxY))
                path.closeSubpath()
            }
        }
    }

    /// 上窄下寬。
    private struct Tower: Shape {
        func path(in rect: CGRect) -> Path {
            Path { path in
                path.move(to: CGPoint(x: rect.minX + rect.width * 0.2, y: rect.minY))
                path.addLine(to: CGPoint(x: rect.minX + rect.width * 0.8, y: rect.minY))
                path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
                path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
                path.closeSubpath()
            }
        }
    }
}

/// 一串彩旗：完成頁和全部玩完的地圖。
struct Bunting: View {
    private let colors = [PaperCutTheme.orange, PaperCutTheme.yellow, PaperCutTheme.green]

    var body: some View {
        HStack(spacing: 8) {
            ForEach(0..<7, id: \.self) { index in
                Flag().fill(colors[index % colors.count]).frame(width: 30, height: 34)
            }
        }
        .overlay(alignment: .top) { Rectangle().fill(PaperCutTheme.trailStitch).frame(height: 3) }
        .accessibilityHidden(true)
    }

    private struct Flag: Shape {
        func path(in rect: CGRect) -> Path {
            Path { path in
                path.move(to: rect.origin)
                path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
                path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
                path.closeSubpath()
            }
        }
    }
}

/// 「碰！」的放射紙片：兩台車接上時從後面彈出來。
struct Burst: Shape {
    var points = 14

    func path(in rect: CGRect) -> Path {
        Path { path in
            for index in 0..<(points * 2) {
                let angle = CGFloat(index) * .pi / CGFloat(points) - .pi / 2
                let scale: CGFloat = index.isMultiple(of: 2) ? 1 : 0.78
                let point = CGPoint(x: rect.midX + cos(angle) * rect.width / 2 * scale,
                                    y: rect.midY + sin(angle) * rect.height / 2 * scale)
                if index == 0 { path.move(to: point) } else { path.addLine(to: point) }
            }
            path.closeSubpath()
        }
    }
}
