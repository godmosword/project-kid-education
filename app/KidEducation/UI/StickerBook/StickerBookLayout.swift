import CoreGraphics
import Foundation

/// 貼紙簿畫面用到的固定文案與無障礙名稱。不含數量、鎖頭或「還沒拿到」。
enum StickerBookCopy {
    static let emptyHint = "玩合體，拿貼紙"
    static let closeLabel = "離開"
    static let closeHint = "回地圖"
    static let openLabel = "貼紙簿"
    static let openHint = "打開探險營地，擺放收集到的貼紙"
    static let campLabel = "探險營地"
    static let campHint = "點這裡放下拿起來的貼紙"
    static let trayLabel = "貼紙收納列"
    static let trayHint = "點貼紙拿起來，或把營地上的貼紙拖回來"
    static let placeAction = "放置"
    static let returnAction = "收回"
    static let moveLeft = "往左移"
    static let moveRight = "往右移"
    static let moveUp = "往上移"
    static let moveDown = "往下移"

    static func stickerName(_ stickerID: String) -> String {
        SummonCatalog.entry(forStickerID: stickerID)?.text ?? "貼紙"
    }

    static func trayHint(for stickerID: String) -> String {
        "\(stickerName(stickerID))。點一下拿起來，再點營地放下"
    }

    static func placedHint(for stickerID: String) -> String {
        "\(stickerName(stickerID))。可以拖曳搬動，或用動作調整位置"
    }

    /// 畫面文案裡不能出現帶壓力的說法。
    static let visibleStrings = [
        emptyHint, closeLabel, closeHint, openLabel, openHint, campLabel, campHint, trayLabel, trayHint,
        placeAction, returnAction, moveLeft, moveRight, moveUp, moveDown,
    ]
}

/// 營地座標：畫面點換成 0–1 相對位置，換螢幕尺寸也不跑掉。
enum StickerBookLayout {
    static let campStickerSize: CGFloat = 76
    static let trayStickerSize: CGFloat = 68
    static let moveStep = 0.08
    static let dragSlop: CGFloat = 10

    /// 貼紙中心離營地邊緣至少半張貼紙，整張都留在營地上。
    static func inset(campSize: CGSize, stickerSize: CGFloat = campStickerSize) -> (x: Double, y: Double) {
        let width = max(campSize.width, 1)
        let height = max(campSize.height, 1)
        let half = Double(stickerSize / 2)
        return (
            min(0.45, half / Double(width)),
            min(0.45, half / Double(height))
        )
    }

    static func relativePoint(location: CGPoint, campSize: CGSize,
                              stickerSize: CGFloat = campStickerSize) -> (x: Double, y: Double)? {
        guard campSize.width > 0, campSize.height > 0,
              location.x.isFinite, location.y.isFinite else { return nil }
        let inset = inset(campSize: campSize, stickerSize: stickerSize)
        return (
            clamp(Double(location.x / campSize.width), inset: inset.x),
            clamp(Double(location.y / campSize.height), inset: inset.y)
        )
    }

    static func displayPoint(x: Double, y: Double, campSize: CGSize) -> CGPoint {
        CGPoint(x: CGFloat(x) * campSize.width, y: CGFloat(y) * campSize.height)
    }

    static func clamp(_ value: Double, inset: Double) -> Double {
        min(1 - inset, max(inset, value))
    }

    static func nudged(x: Double, y: Double, dx: Double, dy: Double,
                       campSize: CGSize, stickerSize: CGFloat = campStickerSize) -> (x: Double, y: Double) {
        let inset = inset(campSize: campSize, stickerSize: stickerSize)
        return (clamp(x + dx, inset: inset.x), clamp(y + dy, inset: inset.y))
    }

    static func center(campSize: CGSize, stickerSize: CGFloat = campStickerSize) -> (x: Double, y: Double) {
        relativePoint(location: CGPoint(x: campSize.width / 2, y: campSize.height / 2),
                      campSize: campSize, stickerSize: stickerSize) ?? (0.5, 0.5)
    }

    /// 同一個相對點在不同營地尺寸下，換回畫面後仍落在相同比例。
    static func isInsideCamp(x: Double, y: Double, campSize: CGSize,
                             stickerSize: CGFloat = campStickerSize) -> Bool {
        guard (0...1).contains(x), (0...1).contains(y) else { return false }
        let inset = inset(campSize: campSize, stickerSize: stickerSize)
        return x >= inset.x - 0.000_1 && x <= 1 - inset.x + 0.000_1
            && y >= inset.y - 0.000_1 && y <= 1 - inset.y + 0.000_1
    }
}
