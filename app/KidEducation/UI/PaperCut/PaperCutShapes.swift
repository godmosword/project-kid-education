import SwiftUI

/// 厚卡紙：同一形狀往下偏移當側面，加上柔和投影。側面畫在版面外，不改變元件高度。
struct PaperSheet<S: InsettableShape>: View {
    let shape: S
    var face: Color = PaperCutTheme.card
    var edge: Color = PaperCutTheme.edge
    var depth: CGFloat = PaperCutTheme.cardDepth
    /// 內縮的裝飾縫線。卡片不要開：虛線在二階和拖曳代表狀態。
    var stitched = false

    var body: some View {
        ZStack {
            shape.fill(edge)
                .offset(y: depth)
                .shadow(color: PaperCutTheme.shadow.opacity(0.35), radius: 5, y: 3)
            shape.fill(face)
            if stitched {
                shape.inset(by: 5)
                    .stroke(Theme.ink.opacity(0.35), style: StrokeStyle(lineWidth: 1.5, dash: [6, 5]))
            }
        }
        .accessibilityHidden(true)
    }
}

/// 立體厚紙按鈕：按下去往下沉。外框用側面色，按鈕輪廓對底色才有 3:1。
struct PaperButtonStyle<S: InsettableShape>: ButtonStyle {
    let shape: S
    var face: Color = PaperCutTheme.orange
    var edge: Color = PaperCutTheme.orangeEdge
    var depth: CGFloat = PaperCutTheme.buttonDepth
    var stitched = false
    /// 標籤凸出按鈕外時，把可點範圍往上和左右擴大。
    var touchOutset = CGSize.zero

    func makeBody(configuration: Configuration) -> some View {
        PaperButtonBody(configuration: configuration, shape: shape, face: face, edge: edge, depth: depth,
                        stitched: stitched, touchOutset: touchOutset)
    }
}

private struct PaperButtonBody<S: InsettableShape>: View {
    let configuration: ButtonStyleConfiguration
    let shape: S
    let face: Color
    let edge: Color
    let depth: CGFloat
    let stitched: Bool
    let touchOutset: CGSize
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let sink = configuration.isPressed ? depth * 0.6 : 0
        configuration.label
            .foregroundStyle(Theme.ink)
            .background {
                PaperSheet(shape: shape, face: face, edge: edge, depth: depth - sink, stitched: stitched)
                    .overlay(shape.strokeBorder(edge, lineWidth: 2))
            }
            .offset(y: sink)
            .contentShape(TouchArea(shape: shape, outset: touchOutset))
            .compositingGroup()
            .opacity(isEnabled ? 1 : 0.5)
            .animation(reduceMotion ? nil : .easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

/// 按鈕的可點範圍：形狀本身，需要時再往上和左右擴大。
private struct TouchArea<S: Shape>: Shape {
    let shape: S
    let outset: CGSize

    func path(in rect: CGRect) -> Path {
        guard outset != .zero else { return shape.path(in: rect) }
        return Path(CGRect(x: rect.minX - outset.width, y: rect.minY - outset.height,
                           width: rect.width + outset.width * 2, height: rect.height + outset.height))
    }
}

/// 大喇叭「再聽一次」。播放中加一圈粗深色框。
struct PaperListenButton: View {
    var isPlaying = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "speaker.wave.2.fill")
                .font(.system(size: 36, weight: .bold))
                .frame(width: 88, height: 88)
        }
        .buttonStyle(PaperButtonStyle(shape: Circle(), stitched: true))
        .overlay(Circle().strokeBorder(Theme.ink, lineWidth: isPlaying ? 4 : 0))
        .accessibilityLabel("再聽一次")
        .accessibilityIdentifier("listen.play")
    }
}
