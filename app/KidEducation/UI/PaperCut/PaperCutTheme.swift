import SwiftUI

/// 紙雕改版的色票與字型，對應 design/tokens/kideducation.tokens.json 的 `paper`（改值時兩邊一起改）。
/// 文字與圖示一律用 `Theme.ink`：白字在亮橘、草綠上只有約 2.9:1。
enum PaperCutTheme {
    /// 整頁的暖米色紙底，比卡片深一點，卡片才浮得起來。
    static let base = Color(hex: 0xFCF1DC)
    /// 厚卡紙的正面。
    static let card = Color(hex: 0xFFFAF0)
    /// 對話框等寫字的紙牌。
    static let plate = Color(hex: 0xF7EEDA)
    /// 厚卡紙的側面。
    static let edge = Color(hex: 0xD9CBAE)
    static let shadow = Color(hex: 0xC9B28C)
    static let orange = Color(hex: 0xF27336)
    /// 按鈕側面與外框：對底色 3.5:1，亮橘本身不到 3:1。
    static let orangeEdge = Color(hex: 0xD85A22)
    static let green = Color(hex: 0x76A43E)
    static let greenEdge = Color(hex: 0x5C8A2E)
    /// 完成標記和彩旗。
    static let yellow = Color(hex: 0xF6C431)
    /// 地圖上的小路和縫線。
    static let trail = Color(hex: 0xE8C48A)
    static let trailStitch = Color(hex: 0xB08968)

    static let cardDepth: CGFloat = 4
    static let buttonDepth: CGFloat = 5

    /// jf open 粉圓 2.1 的 PostScript 名稱（含版本號，換版本時會變），只寫在這裡。
    static let fontName = "jf-openhuninn-2.1"

    /// 介面文字：字級和系統同名樣式相同，跟著 Dynamic Type 縮放。粉圓只有一個字重，不要加粗。
    static func font(_ style: Font.TextStyle) -> Font {
        .custom(fontName, size: baseSize(style), relativeTo: style)
    }

    /// 固定字級：車牌、合體結果等放不下放大字的地方。
    static func fixedFont(size: CGFloat) -> Font {
        .custom(fontName, fixedSize: size)
    }

    /// 系統樣式在預設字級（Large）的大小。
    private static func baseSize(_ style: Font.TextStyle) -> CGFloat {
        switch style {
        case .largeTitle: 34
        case .title: 28
        case .title2: 22
        case .title3: 20
        default: 17
        }
    }
}
