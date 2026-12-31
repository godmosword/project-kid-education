import Foundation
import Observation

/// 貼紙中心在營地內的相對位置。
struct StickerPlacement: Codable, Equatable, Sendable {
    var stickerID: String
    /// 0 是左／上，1 是右／下。
    var x: Double
    var y: Double
}

/// 本機貼紙簿快照。只存貼紙 id 與擺放位置，不含個資或時間。
struct StickerBookData: Codable, Equatable, Sendable {
    var schemaVersion: Int = 1
    var collected: [String] = []
    var placements: [StickerPlacement] = []
}

/// 本機離線貼紙收藏：只寫這台裝置的 UserDefaults，零網路、零外傳。
@MainActor
@Observable
final class StickerStore {
    static let storageKey = "stickers.v1"

    private(set) var data: StickerBookData
    private let defaults: UserDefaults
    private let key: String

    init(defaults: UserDefaults = .standard, key: String = StickerStore.storageKey) {
        self.defaults = defaults
        self.key = key
        self.data = Self.load(from: defaults, key: key)
    }

    /// 已收集但尚未擺到營地上的貼紙，保持收集順序。
    var tray: [String] {
        let placed = Set(data.placements.map(\.stickerID))
        return data.collected.filter { !placed.contains($0) }
    }

    func isCollected(_ stickerID: String) -> Bool {
        data.collected.contains(stickerID)
    }

    func placement(for stickerID: String) -> StickerPlacement? {
        data.placements.first { $0.stickerID == stickerID }
    }

    /// 新收集回傳 true；已收集、未知或格式錯誤回傳 false。
    @discardableResult
    func collect(_ stickerID: String) -> Bool {
        guard SummonCatalog.knownStickerIDs.contains(stickerID) else { return false }
        guard !data.collected.contains(stickerID) else { return false }
        data.collected.append(stickerID)
        persist()
        return true
    }

    /// 從一回合合體結果收集。呼叫端必須只在合體成功後呼叫；PR 2 負責接上。
    /// 回傳這次新收集的貼紙 id；沒有新收集回傳 nil。
    @discardableResult
    func collect(round: MergeRound, in episode: Episode,
                 available: Set<String> = SummonCatalog.available) -> String? {
        guard let stickerID = SummonCatalog.availableSticker(for: round, in: episode, available: available) else {
            return nil
        }
        return collect(stickerID) ? stickerID : nil
    }

    /// 放置尚未擺放的貼紙。
    @discardableResult
    func place(_ stickerID: String, x: Double, y: Double) -> Bool {
        guard let point = clampedPoint(x: x, y: y) else { return false }
        guard isCollected(stickerID), placement(for: stickerID) == nil else { return false }
        data.placements.append(StickerPlacement(stickerID: stickerID, x: point.x, y: point.y))
        persist()
        return true
    }

    /// 移動已擺放的貼紙。位置相同仍會移到最上層；資料沒變就不寫入。
    @discardableResult
    func move(_ stickerID: String, x: Double, y: Double) -> Bool {
        guard let point = clampedPoint(x: x, y: y) else { return false }
        guard let index = data.placements.firstIndex(where: { $0.stickerID == stickerID }) else { return false }
        var next = data.placements
        next.remove(at: index)
        next.append(StickerPlacement(stickerID: stickerID, x: point.x, y: point.y))
        if next == data.placements { return true }
        data.placements = next
        persist()
        return true
    }

    /// 收回到托盤，仍保留在 collected。
    @discardableResult
    func returnToTray(_ stickerID: String) -> Bool {
        guard let index = data.placements.firstIndex(where: { $0.stickerID == stickerID }) else { return false }
        data.placements.remove(at: index)
        persist()
        return true
    }

    func reset() {
        data = StickerBookData()
        defaults.removeObject(forKey: key)
    }

    private func persist() {
        do {
            let encoded = try JSONEncoder().encode(data)
            defaults.set(encoded, forKey: key)
        } catch {
            // 寫入失敗時保留記憶體狀態，不讓課堂中斷。
        }
    }

    private static func load(from defaults: UserDefaults, key: String) -> StickerBookData {
        guard defaults.object(forKey: key) != nil else { return StickerBookData() }
        guard let raw = defaults.data(forKey: key) else { return StickerBookData() }
        do {
            let decoded = try JSONDecoder().decode(StickerBookData.self, from: raw)
            guard decoded.schemaVersion == 1 else { return StickerBookData() }
            return cleaned(decoded)
        } catch {
            // 壞資料先留在磁碟，避免解碼問題直接造成遺失；之後成功寫入或 reset 才覆寫。
            return StickerBookData()
        }
    }

    /// 讀取時清理記憶體資料，但不回寫。
    private static func cleaned(_ decoded: StickerBookData) -> StickerBookData {
        var seenCollected: Set<String> = []
        var collected: [String] = []
        for stickerID in decoded.collected {
            guard SummonCatalog.isValidStickerID(stickerID), seenCollected.insert(stickerID).inserted else {
                continue
            }
            collected.append(stickerID)
        }
        let collectedIDs = Set(collected)
        var seenPlaced: Set<String> = []
        var placements: [StickerPlacement] = []
        for placement in decoded.placements {
            guard collectedIDs.contains(placement.stickerID), seenPlaced.insert(placement.stickerID).inserted else {
                continue
            }
            guard placement.x.isFinite, placement.y.isFinite else { continue }
            placements.append(
                StickerPlacement(
                    stickerID: placement.stickerID,
                    x: min(1, max(0, placement.x)),
                    y: min(1, max(0, placement.y))
                )
            )
        }
        return StickerBookData(schemaVersion: 1, collected: collected, placements: placements)
    }

    private func clampedPoint(x: Double, y: Double) -> (x: Double, y: Double)? {
        guard x.isFinite, y.isFinite else { return nil }
        return (min(1, max(0, x)), min(1, max(0, y)))
    }
}
