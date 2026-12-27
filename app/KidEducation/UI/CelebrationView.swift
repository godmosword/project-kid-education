import SwiftUI

/// 完成一局：這局的注音或車車、星星與正向鼓勵。點點不再出現。
struct CelebrationView: View {
    let stars: Int
    let title: String
    var cheerText = "這一局完成了"
    var carID: String = "car_ambulance_anan"
    var plate: String = "救護車"
    /// 有值時改放合體的車（車頭、車廂的注音），不放 `carID`。
    var mergedPlates: (initial: String, final: String)?
    /// 有值時改放這一局學到的注音。
    var learnedGlyphs: [String] = []
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var appeared = false

    var body: some View {
        VStack(spacing: 12) {
            Group {
                if let mergedPlates {
                    MergedCarsView(initial: mergedPlates.initial, final: mergedPlates.final, burst: false)
                } else if !learnedGlyphs.isEmpty {
                    HStack(spacing: 12) {
                        ForEach(learnedGlyphs, id: \.self) { glyph in
                            Text(glyph)
                                .font(PaperCutTheme.fixedFont(size: 48))
                                .foregroundStyle(Theme.ink)
                                .frame(maxWidth: 68, minHeight: 88, maxHeight: 88)
                                .modifier(CardChrome())
                        }
                    }
                } else {
                    CarPlaceholderView(characterID: carID, plate: plate, highlighted: true)
                }
            }
                .frame(height: 140)
                .scaleEffect(appeared || reduceMotion ? 1 : 0.85)
                .animation(reduceMotion ? nil : .spring(duration: 0.45), value: appeared)
                .accessibilityHidden(true)
            Text("太棒了")
                .font(PaperCutTheme.font(.largeTitle))
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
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
