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

    func makeBody(configuration: Configuration) -> some View {
        PaperButtonBody(configuration: configuration, shape: shape, face: face, edge: edge, depth: depth,
                        stitched: stitched)
    }
}

private struct PaperButtonBody<S: InsettableShape>: View {
    let configuration: ButtonStyleConfiguration
    let shape: S
    let face: Color
    let edge: Color
    let depth: CGFloat
    let stitched: Bool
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
            .contentShape(shape)
            .compositingGroup()
            .opacity(isEnabled ? 1 : 0.5)
            .animation(reduceMotion ? nil : .easeOut(duration: 0.12), value: configuration.isPressed)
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
