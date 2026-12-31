import CoreText
import Foundation
import Testing
import UIKit
@testable import KidEducation

@MainActor
@Suite("貼紙簿畫面邏輯")
struct StickerBookTests {
    private func makeStore() throws -> (StickerStore, UserDefaults, String) {
        let suite = "stickers.book.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        return (StickerStore(defaults: defaults, key: StickerStore.storageKey), defaults, suite)
    }

    @Test("點營地角落時，貼紙中心會留在營地內")
    func tapNearEdgeStaysInsideCamp() throws {
        let camp = CGSize(width: 320, height: 420)
        let corner = try #require(StickerBookLayout.relativePoint(location: CGPoint(x: 0, y: 0), campSize: camp))
        #expect(StickerBookLayout.isInsideCamp(x: corner.x, y: corner.y, campSize: camp))
        #expect(corner.x > 0)
        #expect(corner.y > 0)

        let far = try #require(StickerBookLayout.relativePoint(location: CGPoint(x: 320, y: 420), campSize: camp))
        #expect(StickerBookLayout.isInsideCamp(x: far.x, y: far.y, campSize: camp))
        #expect(far.x < 1)
        #expect(far.y < 1)
    }

    @Test("同一個相對位置換營地尺寸仍落在相同比例")
    func relativePointSurvivesResize() throws {
        let small = CGSize(width: 320, height: 400)
        let large = CGSize(width: 390, height: 520)
        let tap = CGPoint(x: 160, y: 180)
        let point = try #require(StickerBookLayout.relativePoint(location: tap, campSize: small))
        let again = StickerBookLayout.displayPoint(x: point.x, y: point.y, campSize: large)
        #expect(abs(again.x / large.width - point.x) < 0.000_1)
        #expect(abs(again.y / large.height - point.y) < 0.000_1)
        let restored = StickerBookLayout.displayPoint(x: point.x, y: point.y, campSize: small)
        #expect(abs(restored.x - tap.x) < 1)
        #expect(abs(restored.y - tap.y) < 1)
    }

    @Test("擺放後重開仍在原位，收回也不刪貼紙")
    func placeAndReloadKeepsSticker() throws {
        let (store, defaults, suite) = try makeStore()
        defer { defaults.removePersistentDomain(forName: suite) }
        #expect(store.collect("sticker_bashi"))
        let camp = CGSize(width: 300, height: 360)
        let point = try #require(StickerBookLayout.relativePoint(location: CGPoint(x: 150, y: 140), campSize: camp))
        #expect(store.place("sticker_bashi", x: point.x, y: point.y))
        let reloaded = StickerStore(defaults: defaults, key: "stickers.v1")
        #expect(reloaded.placement(for: "sticker_bashi")?.x == point.x)
        #expect(reloaded.placement(for: "sticker_bashi")?.y == point.y)
        #expect(reloaded.returnToTray("sticker_bashi"))
        #expect(reloaded.isCollected("sticker_bashi"))
        #expect(reloaded.tray == ["sticker_bashi"])
    }

    @Test("調整動作不會把貼紙移出營地")
    func nudgeStaysInsideCamp() {
        let camp = CGSize(width: 320, height: 420)
        var point = StickerBookLayout.center(campSize: camp)
        for _ in 0..<20 {
            point = StickerBookLayout.nudged(x: point.x, y: point.y, dx: -0.2, dy: -0.2, campSize: camp)
        }
        #expect(StickerBookLayout.isInsideCamp(x: point.x, y: point.y, campSize: camp))
        for _ in 0..<20 {
            point = StickerBookLayout.nudged(x: point.x, y: point.y, dx: 0.2, dy: 0.2, campSize: camp)
        }
        #expect(StickerBookLayout.isInsideCamp(x: point.x, y: point.y, campSize: camp))
    }

    @Test("收納列要捲動時，橫滑留給捲動，往上才拿起貼紙")
    func trayPanLeavesSidewaysSwipesToScrolling() {
        #expect(StickerTrayPan.picksUp(velocity: CGPoint(x: 20, y: -300), trayScrolls: true))
        #expect(!StickerTrayPan.picksUp(velocity: CGPoint(x: -300, y: -20), trayScrolls: true))
        #expect(!StickerTrayPan.picksUp(velocity: CGPoint(x: 300, y: 0), trayScrolls: true))
        #expect(!StickerTrayPan.picksUp(velocity: CGPoint(x: 0, y: 300), trayScrolls: true), "往下不是要放到營地")
    }

    @Test("收納列放得下時，偏橫的方向也能拿起貼紙")
    func trayPanPicksUpAnyDirectionWhenTrayFits() {
        #expect(StickerTrayPan.picksUp(velocity: CGPoint(x: 300, y: -20), trayScrolls: false))
        #expect(StickerTrayPan.picksUp(velocity: CGPoint(x: 0, y: -300), trayScrolls: false))
    }

    @Test("VoiceOver 唸貼紙名字，並提供放置與收回")
    func voiceOverCopyUsesStickerNames() {
        #expect(StickerBookCopy.stickerName("sticker_bashi") == "巴士")
        #expect(StickerBookCopy.stickerName("sticker_huayuan") == "花園")
        #expect(StickerBookCopy.placeAction == "放置")
        #expect(StickerBookCopy.returnAction == "收回")
        #expect(StickerBookCopy.trayHint(for: "sticker_bashi").contains("巴士"))
        #expect(StickerBookCopy.placedHint(for: "sticker_bashi").contains("巴士"))
        #expect(StickerBookCopy.openLabel == "貼紙簿")
    }

    @Test("空狀態與畫面文字不含帶壓力的說法")
    func copyHasNoPressureLanguage() {
        let banned = ["還沒", "鎖", "還差", "未收集", "排名", "分數", "倒數"]
        let text = StickerBookCopy.visibleStrings.joined()
            + StickerBookCopy.trayHint(for: "sticker_bashi")
            + StickerBookCopy.placedHint(for: "sticker_huayuan")
        for word in banned {
            #expect(!text.contains(word), "不該出現「\(word)」")
        }
        #expect(StickerBookCopy.emptyHint == "玩合體，拿貼紙")
    }

    @Test("貼紙簿畫面用到的字粉圓都有")
    func glyphsExist() throws {
        let font = try #require(UIFont(name: PaperCutTheme.fontName, size: 20))
        let names = SummonCatalog.available.compactMap { SummonCatalog.entry(forStickerID: $0)?.text }.joined()
        let text = StickerBookCopy.visibleStrings.joined() + names
        let missing = text.filter { character in
            let units = Array(String(character).utf16)
            var glyphs = [CGGlyph](repeating: 0, count: units.count)
            return !CTFontGetGlyphsForCharacters(font as CTFont, units, &glyphs, units.count)
        }
        #expect(missing.isEmpty, "\(missing)")
    }

    @Test("從地圖打開貼紙簿，關掉後回到地圖；沒有家長閘")
    func opensAndClosesWithoutParentGate() throws {
        let suite = "progress.stickerbook.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let model = AppModel(progress: ProgressStore(defaults: defaults, key: "progress.v1"),
                             speaker: ImmediateSpeaker(), pronunciation: RecordingPronunciation(),
                             stickers: StickerStore(defaults: defaults, key: "stickers.v1"))
        #expect(!model.showsStickerBook)
        #expect(!model.showsParentGuide)
        model.openStickerBook()
        #expect(model.showsStickerBook)
        #expect(!model.showsParentGuide)
        #expect(model.gameStore == nil && model.mergeStore == nil)
        model.closeStickerBook()
        #expect(!model.showsStickerBook)
        model.openParentGuide()
        #expect(model.showsParentGuide)
        #expect(!model.showsStickerBook)
        model.openStickerBook()
        #expect(model.showsStickerBook)
        #expect(!model.showsParentGuide)
    }

    @Test("Debug 啟動參數可以準備已收集的貼紙")
    func debugCollectArgumentSeedsTray() throws {
        let (store, defaults, suite) = try makeStore()
        defer { defaults.removePersistentDomain(forName: suite) }
        #expect(store.collect("sticker_bashi"))
        #expect(store.tray == ["sticker_bashi"])
        #expect(store.data.placements.isEmpty)
    }
}
