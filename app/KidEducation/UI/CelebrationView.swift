import SwiftUI

/// 完成一局：三隻動物歡呼、這局的注音、星星與正向鼓勵。點點不再出現。
struct CelebrationView: View {
    let stars: Int
    let title: String
    var cheerText = "這一局完成了"
    /// 這一局的注音，放在動物下面。
    var learnedGlyphs: [String] = []
    let focus: AccessibilityFocusState<GameFocus?>.Binding
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var appeared = false

    /// 輔助使用字級的文字比較高，動物縮小一點，375×667 才不用捲動。
    private var animalHeight: CGFloat { typeSize.isAccessibilitySize ? 64 : 100 }

    var body: some View {
        VStack(spacing: 12) {
            VStack(spacing: 4) {
                HStack(spacing: 8) {
                    ForEach(ArtResources.cheerAnimals, id: \.self) { animal in
                        Image(animal).resizable().scaledToFit().frame(height: animalHeight)
                            .accessibilityIgnoresInvertColors()
                    }
                }
                if !learnedGlyphs.isEmpty { glyphCards }
            }
            .scaleEffect(appeared || reduceMotion ? 1 : 0.85)
            .animation(reduceMotion ? nil : .spring(duration: 0.45), value: appeared)
            .accessibilityHidden(true)
            Text("太棒了")
                .font(PaperCutTheme.font(.largeTitle))
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
                .accessibilityFocused(focus, equals: .celebration)
            HStack(spacing: 12) {
                ForEach(0..<3, id: \.self) { index in
                    star(earned: index < stars)
                        .scaleEffect(appeared || reduceMotion ? 1 : 0.6)
                        .animation(reduceMotion ? nil : .spring(duration: 0.45).delay(Double(index) * 0.08), value: appeared)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("得到 \(stars) 顆星")
            .accessibilityIdentifier("lesson.stars")
            Text(title)
                .font(PaperCutTheme.font(.title2))
                .foregroundStyle(Theme.ink)
            SpeechBubble(text: cheerText, showMascot: false)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        // 掛在上緣的空白處，不佔高度，小螢幕才不用捲動。
        .background(alignment: .top) { Bunting().offset(y: -8) }
        .accessibilityIdentifier("lesson.celebrate")
        .onAppear { appeared = true }
    }

    private var glyphCards: some View {
        HStack(spacing: 12) {
            ForEach(learnedGlyphs, id: \.self) { glyph in
                Text(glyph)
                    .font(PaperCutTheme.fixedFont(size: 40))
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    // 「ㄧㄝ」這種兩個注音的卡，左右留白才不會貼到邊框。
                    .padding(.horizontal, 8)
                    .frame(maxWidth: 68, minHeight: 52, maxHeight: 52)
                    .modifier(CardChrome())
            }
        }
    }

    /// 得到的星星是明黃紙片加橘邊；沒得到的只有外框。
    private func star(earned: Bool) -> some View {
        ZStack {
            Image(systemName: earned ? "star.fill" : "star")
                .font(.system(size: 44))
                .foregroundStyle(earned ? PaperCutTheme.orangeEdge : Theme.cardStroke)
            if earned {
                Image(systemName: "star.fill")
                    .font(.system(size: 30))
                    .foregroundStyle(PaperCutTheme.yellow)
            }
        }
    }
}
