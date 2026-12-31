import SwiftUI

/// 「給大人」頁的文字。只有說明，沒有連結、購買或設定，所以不需要家長閘。
enum ParentGuide {
    struct Section: Identifiable {
        let title: String
        let paragraphs: [String]
        var id: String { title }
    }

    static let howTo = [
        Section(title: "怎麼玩", paragraphs: [
            "每站先玩「找注音」：聽聲音，點出聽到的注音。",
            "再玩「合體」：先點左邊的聲母，再點右邊的韻母，拼成一個音。",
        ]),
        Section(title: "怎麼陪玩", paragraphs: [
            "請把音量調高，調到聽得清楚。",
            "孩子答錯沒關係，App 會再唸一次。",
            "想離開時，按住左上角的 X 約 1.5 秒。",
        ]),
        Section(title: "星星的意思", paragraphs: [
            "全部一次答對是 3 顆，錯 1 到 2 次是 2 顆，錯更多次是 1 顆。",
            "再玩一次時，星星只會增加，不會減少。",
        ]),
    ]

    static let noSound = Section(title: "沒有聲音時", paragraphs: [
        "發音用裝置內建的台灣中文語音。先把音量調高，再到系統的「設定」確認有中文（台灣）語音。",
    ])

    static let credits = Section(title: "圖片來源", paragraphs: ["插圖：Created with Grok"])

    /// 和 `docs/release/privacy-policy.md` 的中文版逐句相同，由 `ParentGuideTests` 比對；改一邊要改另一邊。
    /// 開發者名稱、生效日期和聯絡信箱還沒定，正式上架前要補上。
    static let privacy = [
        Section(title: "我們收集什麼", paragraphs: [
            "App 本身不收集個人資料。 ㄅㄆㄇ冒險島 不收集、不分享孩子或家長的姓名、年齡、聲音、照片、位置、聯絡資訊或裝置識別碼。",
        ]),
        Section(title: "App 怎麼運作", paragraphs: [
            "不連網。 所有關卡、文字和發音都在裝置上完成，App 不會連到網路，也不會把任何東西傳出裝置。",
            "學習進度只存在這台裝置。 完成了哪些關卡、得到幾顆星、玩過幾次、上次什麼時候玩，只寫在這台裝置的本機儲存（UserDefaults）裡，用來讓孩子下次接著玩。這些紀錄沒有姓名或年齡。刪除 App 時，這些進度會一起從裝置移除。",
            "貼紙簿只存在這台裝置。 合體成功後收集到的紙雕貼紙，以及在貼紙簿營地上擺放的位置，只寫在這台裝置的本機儲存（UserDefaults）裡。這些紀錄沒有姓名或年齡，也不會連網。刪除 App 時，貼紙和擺放位置會一起從裝置移除。",
            "發音是裝置內建的語音。 注音與旁白由 Apple 裝置內建的語音合成在裝置上念出來（不是真人錄音），不需要網路。之後若改用 App 內預錄音檔，也同樣不連網。",
            "不會聽孩子說話。 App 不使用麥克風、相機、照片、定位或通訊錄，所以不會要求這些權限。",
        ]),
        Section(title: "沒有其他公司的程式", paragraphs: [
            "ㄅㄆㄇ冒險島 沒有廣告，沒有分析或追蹤工具，沒有當機回報工具，也沒有其他公司的程式（第三方套件）。App 裡沒有通往外部網站或其他 App 的連結，也沒有 App 內購買。",
        ]),
        Section(title: "Apple 提供給我們的統計", paragraphs: [
            "Apple 會提供我們 App Store 下載次數等彙總統計。如果家長在裝置的「設定＞隱私權與安全性＞分析與改進」打開「與 App 開發者分享」，Apple 也可能提供我們匿名的當機報告和使用次數統計。這些資料不含姓名或裝置識別碼，我們無法知道它們來自哪個孩子或哪台裝置，只用來修正問題。Apple 如何處理這些資訊，依 Apple 的隱私權政策。",
        ]),
        Section(title: "兒童隱私", paragraphs: [
            "ㄅㄆㄇ冒險島 是為兒童設計的 App。App 不收集孩子的個人資料，因此沒有可供查閱、更正或匯出的個人檔案。家長若要清除學習進度或貼紙簿，刪除 App 即可。",
        ]),
        Section(title: "政策變更", paragraphs: [
            "如果之後的版本會用到任何資料，我們會在推出前更新這份政策和生效日期，並在更新說明寫明改了什麼；涉及孩子的資料時，會依法律要求先取得家長同意才開始使用。",
        ]),
    ]
}

/// 「給大人」：怎麼玩、怎麼陪、每站學什麼、隱私權政策。底色和字的顏色與孩子的畫面不同，沒有語音。
struct ParentGuideView: View {
    let stations: [Station]
    let onClose: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button(action: onClose) {
                    Label { Text("回地圖").font(PaperCutTheme.font(.body)) } icon: { Image(systemName: "map.fill") }
                        .padding(.horizontal, 16)
                        .frame(minHeight: Theme.touch)
                }
                .buttonStyle(PaperButtonStyle(shape: Capsule(), face: PaperCutTheme.card, edge: Theme.parent, depth: 3))
                .accessibilityIdentifier("parent.close")
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    heading("給大人", style: .title)
                    ForEach(ParentGuide.howTo) { section($0) }
                    stationList
                    section(ParentGuide.noSound)
                    VStack(alignment: .leading, spacing: 20) {
                        heading("隱私權政策", style: .title2)
                        ForEach(ParentGuide.privacy) { section($0) }
                    }
                    .accessibilityElement(children: .contain)
                    .accessibilityIdentifier("parent.privacy")
                    section(ParentGuide.credits)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .frame(maxWidth: 700, alignment: .leading)
                .frame(maxWidth: .infinity)
            }
        }
        .background(Theme.bg.ignoresSafeArea())
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("parent.home")
    }

    private var stationList: some View {
        VStack(alignment: .leading, spacing: 8) {
            heading("每站學什麼", style: .title3)
            ForEach(stations) { station in
                paragraph("第 \(station.number) 站：\(station.glyphs.joined(separator: " "))")
            }
        }
    }

    private func section(_ section: ParentGuide.Section) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            heading(section.title, style: .title3)
            ForEach(section.paragraphs, id: \.self) { paragraph($0) }
        }
    }

    private func heading(_ text: String, style: Font.TextStyle) -> some View {
        Text(text)
            .font(PaperCutTheme.font(style))
            .foregroundStyle(Theme.parent)
            .accessibilityAddTraits(.isHeader)
    }

    private func paragraph(_ text: String) -> some View {
        Text(text)
            .font(PaperCutTheme.font(.body))
            .foregroundStyle(Theme.ink)
            .lineSpacing(4)
            .fixedSize(horizontal: false, vertical: true)
    }
}
