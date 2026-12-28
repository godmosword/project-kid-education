import CoreText
import Foundation
import Testing
import UIKit
@testable import KidEducation

@MainActor
@Suite("給大人的說明頁")
struct ParentGuideTests {
    private static let policyURL = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        .appendingPathComponent("docs/release/privacy-policy.md")

    @Test("從地圖打開，關掉後回到地圖")
    func opensAndCloses() throws {
        let suite = "progress.parent.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let model = AppModel(progress: ProgressStore(defaults: defaults, key: "progress.v1"),
                             speaker: ImmediateSpeaker(), pronunciation: RecordingPronunciation())
        #expect(!model.showsParentGuide)
        model.openParentGuide()
        #expect(model.showsParentGuide)
        #expect(model.gameStore == nil && model.mergeStore == nil)
        model.closeParentGuide()
        #expect(!model.showsParentGuide)
    }

    @Test("App 內的隱私文字和隱私權政策文件逐句相同")
    func privacyMatchesPolicy() throws {
        let policy = try String(contentsOf: Self.policyURL, encoding: .utf8)
        let chinese = try #require(policy.components(separatedBy: "\n---\n").first).replacingOccurrences(of: "**", with: "")
        for section in ParentGuide.privacy {
            #expect(chinese.contains("## \(section.title)\n"), "\(section.title)")
            for paragraph in section.paragraphs {
                #expect(chinese.contains(paragraph), "\(paragraph)")
            }
        }
        // 文件多了一段時也要抓到；「聯絡我們」等信箱定了再放進 App。
        let titles = chinese.components(separatedBy: "\n").filter { $0.hasPrefix("## ") }.map { String($0.dropFirst(3)) }
        #expect(titles == ParentGuide.privacy.map(\.title) + ["聯絡我們"])
    }

    @Test("說明頁的字粉圓都有")
    func glyphsExist() throws {
        let font = try #require(UIFont(name: PaperCutTheme.fontName, size: 17))
        let sections = ParentGuide.howTo + [ParentGuide.noSound, ParentGuide.credits] + ParentGuide.privacy
        let text = sections.flatMap { [$0.title] + $0.paragraphs }.joined() + "給大人回地圖隱私權政策每站學什麼第站：0123456789"
        let missing = Set(text).filter { character in
            let units = Array(String(character).utf16)
            var glyphs = [CGGlyph](repeating: 0, count: units.count)
            return !CTFontGetGlyphsForCharacters(font as CTFont, units, &glyphs, units.count)
        }
        #expect(missing.isEmpty, "\(missing)")
    }
}
