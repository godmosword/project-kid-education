import Foundation
import Observation

/// 單一玩法的本機進度。不含姓名、年齡或其他個資。
struct ItemProgress: Codable, Equatable, Sendable {
    var stars: Int = 0
    var completed: Bool = false
    var attempts: Int = 0
    var lastPlayedAt: Date? = nil
}

/// 裝置端進度快照。只存每一站玩法的 id、星星與完成狀態。
/// `unlockedLevel`、`lastPlayedLevelID` 是舊課程留下的欄位，現在不再更新；留著才讀得到已經存在裝置上的進度。
struct ProgressData: Codable, Equatable, Sendable {
    var schemaVersion: Int = 1
    var items: [String: ItemProgress] = [:]
    var unlockedLevel: Int = 1
    var lastPlayedLevelID: String? = nil
}

/// 本機離線進度：只寫這台裝置的 UserDefaults，零網路、零外傳。
@MainActor
@Observable
final class ProgressStore {
    static let storageKey = "progress.v1"

    private(set) var data: ProgressData
    private let defaults: UserDefaults
    private let key: String

    init(defaults: UserDefaults = .standard, key: String = ProgressStore.storageKey) {
        self.defaults = defaults
        self.key = key
        self.data = Self.load(from: defaults, key: key)
    }

    func item(_ id: String) -> ItemProgress {
        data.items[id] ?? ItemProgress()
    }

    func stars(for id: String) -> Int { item(id).stars }

    func isCompleted(_ id: String) -> Bool { item(id).completed }

    /// 完成一局車車小遊戲：星星只升不降。id 例如 `ep_06.find_car`。
    func completeStage(_ id: String, stars: Int, at date: Date = Date()) {
        var next = item(id)
        next.completed = true
        next.stars = max(next.stars, min(3, max(0, stars)))
        next.attempts += 1
        next.lastPlayedAt = date
        data.items[id] = next
        persist()
    }

    /// 測試與 Debug 用：清掉本機進度，回到剛開始的狀態。
    func reset() {
        data = ProgressData()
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

    private static func load(from defaults: UserDefaults, key: String) -> ProgressData {
        guard let raw = defaults.data(forKey: key) else { return ProgressData() }
        do {
            let decoded = try JSONDecoder().decode(ProgressData.self, from: raw)
            guard decoded.schemaVersion == 1 else { return ProgressData() }
            var cleaned = decoded
            cleaned.unlockedLevel = min(4, max(1, decoded.unlockedLevel))
            cleaned.items = decoded.items.mapValues { item in
                var next = item
                next.stars = min(3, max(0, item.stars))
                next.attempts = max(0, item.attempts)
                return next
            }
            return cleaned
        } catch {
            defaults.removeObject(forKey: key)
            return ProgressData()
        }
    }
}

enum ProgressStars {
    /// 答錯次數換成星星：全對 3 顆，錯過仍完成至少 1 顆。
    static func award(wrongAttempts: Int) -> Int {
        if wrongAttempts <= 0 { return 3 }
        if wrongAttempts <= 2 { return 2 }
        return 1
    }
}
