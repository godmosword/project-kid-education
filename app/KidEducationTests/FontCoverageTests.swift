import CoreText
import Testing
import UIKit
@testable import KidEducation

@Suite("內嵌粉圓字型")
struct FontCoverageTests {
    private static let zhuyin = "ㄅㄆㄇㄈㄉㄊㄋㄌㄍㄎㄏㄐㄑㄒㄓㄔㄕㄖㄗㄘㄙㄧㄨㄩㄚㄛㄜㄝㄞㄟㄠㄡㄢㄣㄤㄥㄦ"
    private static let tones = "ˊˇˋ˙"

    /// 字型沒註冊時 iOS 會默默退回系統字，畫面不會壞，只能靠測試抓。
    private func embeddedFont() throws -> UIFont {
        let font = try #require(UIFont(name: PaperCutTheme.fontName, size: 40))
        #expect(font.fontName == PaperCutTheme.fontName)
        return font
    }

    private func missing(in text: String, font: UIFont) -> [Character] {
        text.filter { character in
            let units = Array(String(character).utf16)
            var glyphs = [CGGlyph](repeating: 0, count: units.count)
            return !CTFontGetGlyphsForCharacters(font as CTFont, units, &glyphs, units.count)
        }.map { $0 }
    }

    @Test("37 個注音與 4 個聲調符號都有字形")
    func zhuyinGlyphsExist() throws {
        #expect(Self.zhuyin.count == 37)
        #expect(missing(in: Self.zhuyin + Self.tones, font: try embeddedFont()).isEmpty)
    }

    @Test("每一站的卡片與題目用到的字都有字形")
    func episodeTextGlyphsExist() throws {
        let font = try embeddedFont()
        let urls = try #require(Bundle.main.urls(forResourcesWithExtension: "json", subdirectory: "episodes"))
        #expect(urls.count >= 4)
        for url in urls {
            let text = strings(in: try JSONSerialization.jsonObject(with: Data(contentsOf: url)))
                .filter { !$0.isASCII }
            #expect(missing(in: text, font: font).isEmpty, "\(url.lastPathComponent)")
        }
    }

    /// 把 JSON 裡所有字串接起來。
    private func strings(in value: Any) -> String {
        switch value {
        case let text as String: text
        case let list as [Any]: list.map(strings(in:)).joined()
        case let object as [String: Any]: object.values.map(strings(in:)).joined()
        default: ""
        }
    }

    @Test("併入字型設定後，App 名稱與直向鎖定沒有被蓋掉")
    func generatedInfoPlistKeysSurvive() {
        let info = Bundle.main.infoDictionary ?? [:]
        #expect(info["UIAppFonts"] as? [String] == ["jf-openhuninn-2.1.ttf"])
        #expect(info["CFBundleDisplayName"] as? String == "ㄅㄆㄇ冒險島")
        #expect(Bundle.main.object(forInfoDictionaryKey: "UISupportedInterfaceOrientations") as? [String]
            == ["UIInterfaceOrientationPortrait"])
    }
}
