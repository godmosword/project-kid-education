import SwiftUI

/// 二階的角色：聲母一定是狐狸、韻母一定是小熊，從左右兩邊來。
enum MergeAnimal {
    case initial, final

    /// 選卡上的坐姿，和找注音同一套圖。
    var sitting: String { self == .initial ? "char_fox_sit" : "char_bear_sit" }
    /// 拿著空白紙卡奔跑，狐狸向右、小熊向左。
    var running: String { self == .initial ? "char_fox_run" : "char_bear_run" }

    /// 奔跑圖的寬高比，以及紙卡上兩隻手中間的位置（佔圖寬、圖高的比例）。換圖時要重新量。
    var aspect: CGFloat { self == .initial ? 1.15 : 0.89 }
    var tileCenter: UnitPoint { self == .initial ? UnitPoint(x: 0.82, y: 0.57) : UnitPoint(x: 0.22, y: 0.59) }
}

/// 二階的選卡內容：上面動物、下面注音。正解和干擾的小熊完全一樣，圖不會透露答案。
struct MergeAnimalFace: View {
    let animal: MergeAnimal
    let glyph: String
    var animalHeight: CGFloat = 64

    var body: some View {
        VStack(spacing: 4) {
            Image(animal.sitting)
                .resizable()
                .scaledToFit()
                .frame(height: animalHeight)
                .accessibilityIgnoresInvertColors()
            // 注音字級固定：跟著系統放大的話，「ㄨㄚ」會超出卡片。
            Text(glyph)
                .font(PaperCutTheme.fixedFont(size: 48))
                .foregroundStyle(Theme.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .frame(height: 52)
        }
        .accessibilityHidden(true)
    }
}

/// 合體：狐狸和小熊拿著注音卡從左右跑來碰在一起，後面彈出「碰！」的放射紙片。減少動態效果時直接顯示結果。
struct MergedAnimalsView: View {
    let initial: String
    let final: String
    /// 375pt 寬的小螢幕兩隻並排剛好放得下；召喚貼紙時再縮小，才不會擠到按鈕。
    var height: CGFloat = 150
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var joined = false
    private var settled: Bool { joined || reduceMotion }

    var body: some View {
        // 圖的邊緣有一點透明，間距用負的，兩隻手才會碰在一起。
        HStack(spacing: -7) {
            runner(.initial, glyph: initial)
                .offset(x: settled ? 0 : -72)
            runner(.final, glyph: final)
                .offset(x: settled ? 0 : 72)
        }
        .animation(reduceMotion ? nil : .spring(duration: 0.4, bounce: 0.35), value: joined)
        .background {
            // 上下只比動物多一點，不蓋到大喇叭。
            Burst().fill(PaperCutTheme.yellow)
                .frame(width: 330, height: height + 16)
                .scaleEffect(settled ? 1 : 0.4)
                .opacity(settled ? 1 : 0)
                // 等兩張卡碰到才彈出來。
                .animation(reduceMotion ? nil : .spring(duration: 0.3, bounce: 0.4).delay(0.16), value: joined)
        }
        .onAppear { joined = true }
        .accessibilityHidden(true)
    }

    private func runner(_ animal: MergeAnimal, glyph: String) -> some View {
        let width = height * animal.aspect
        return Image(animal.running)
            .resizable()
            .scaledToFit()
            .frame(width: width, height: height)
            .overlay {
                // 小熊兩隻手中間只有 34pt，「ㄨㄚ」橫排會很小，所以兩個注音照課本的直排寫法上下排。
                VStack(spacing: 0) {
                    ForEach(Array(glyph.enumerated()), id: \.offset) { _, symbol in
                        Text(String(symbol))
                            .font(PaperCutTheme.fixedFont(size: glyph.count > 1 ? 27 : 34))
                            .lineLimit(1)
                            .frame(height: glyph.count > 1 ? 27 : 42)
                    }
                }
                .foregroundStyle(Theme.ink)
                .position(x: width * animal.tileCenter.x, y: height * animal.tileCenter.y)
            }
            // 放在 overlay 後面，紙卡上的字才會一起保持原色。
            .accessibilityIgnoresInvertColors()
    }
}
