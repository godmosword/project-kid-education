import SwiftUI

/// 合體成功後從結果區冒出的紙雕貼紙。白色描邊由程式畫，不畫進圖裡。
struct SummonView: View {
    let stickerID: String
    let motion: SummonMotion
    var height: CGFloat = 120
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.forceReduceMotion) private var forceReduceMotion
    @State private var play = false

    var body: some View {
        sticker
            .frame(height: height)
            .modifier(SummonAnimator(
                animation: SummonAnimation.kind(reduceMotion: reduceMotion || forceReduceMotion, motion: motion),
                play: play
            ))
            .onAppear { play = true }
            .accessibilityIdentifier("merge.summon")
            .accessibilityHidden(true)
    }

    private var sticker: some View {
        Image(stickerID)
            .resizable()
            .scaledToFit()
            .accessibilityIgnoresInvertColors()
            .shadow(color: .white, radius: 0, x: 1.5, y: 0)
            .shadow(color: .white, radius: 0, x: -1.5, y: 0)
            .shadow(color: .white, radius: 0, x: 0, y: 1.5)
            .shadow(color: .white, radius: 0, x: 0, y: -1.5)
            .shadow(color: .black.opacity(0.12), radius: 3, y: 2)
    }
}
