import Foundation
import Testing
@testable import KidEducation

@MainActor
@Suite("本機進度保存")
struct ProgressStoreTests {
    private func makeStore() -> (ProgressStore, UserDefaults, String) {
        let suite = "progress.tests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        let key = "progress.v1"
        return (ProgressStore(defaults: defaults, key: key), defaults, suite)
    }

    @Test("寫入後重開仍看得到完成與星星")
    func persistsAcrossReload() {
        let (store, defaults, suite) = makeStore()
        defer { defaults.removePersistentDomain(forName: suite) }
        store.completeStage("ep_06.find_car", stars: 3)
        let reloaded = ProgressStore(defaults: defaults, key: "progress.v1")
        #expect(reloaded.isCompleted("ep_06.find_car"))
        #expect(reloaded.stars(for: "ep_06.find_car") == 3)
        #expect(!reloaded.isCompleted("ep_06.merge_cars"))
    }

    @Test("再玩一次星星只升不降，次數照算")
    func starsOnlyGoUp() {
        let (store, defaults, suite) = makeStore()
        defer { defaults.removePersistentDomain(forName: suite) }
        store.completeStage("ep_06.find_car", stars: 2)
        store.completeStage("ep_06.find_car", stars: 1)
        #expect(store.stars(for: "ep_06.find_car") == 2)
        store.completeStage("ep_06.find_car", stars: 3)
        #expect(store.stars(for: "ep_06.find_car") == 3)
        #expect(store.item("ep_06.find_car").attempts == 3)
    }

    @Test("裝置上舊版存的進度仍讀得到，包括舊課程的紀錄")
    func readsProgressFromOlderBuilds() throws {
        let (_, defaults, suite) = makeStore()
        defer { defaults.removePersistentDomain(forName: suite) }
        let json = #"""
        {"schemaVersion":1,"unlockedLevel":2,"lastPlayedLevelID":"lvl1_symbols","items":{
        "lvl1_symbols":{"stars":3,"completed":true,"attempts":0,"lastPlayedAt":790000000},
        "ep_06.find_car":{"stars":2,"completed":true,"attempts":1,"lastPlayedAt":790000000}}}
        """#
        defaults.set(Data(json.utf8), forKey: "progress.v1")
        let store = ProgressStore(defaults: defaults, key: "progress.v1")
        #expect(store.isCompleted("ep_06.find_car"))
        #expect(store.stars(for: "ep_06.find_car") == 2)
        #expect(store.isCompleted("lvl1_symbols"))
    }

    @Test("reset 清掉進度")
    func resetClearsProgress() {
        let (store, defaults, suite) = makeStore()
        defer { defaults.removePersistentDomain(forName: suite) }
        store.completeStage("ep_06.find_car", stars: 3)
        store.reset()
        #expect(!store.isCompleted("ep_06.find_car"))
        #expect(defaults.data(forKey: "progress.v1") == nil)
    }

    @Test("壞資料回到空白進度，不讓 App 當掉")
    func corruptDataFallsBack() {
        let suite = "progress.corrupt.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.set(Data("not-json".utf8), forKey: "progress.v1")
        let store = ProgressStore(defaults: defaults, key: "progress.v1")
        #expect(store.data == ProgressData())
        defaults.removePersistentDomain(forName: suite)
    }

    @Test("進度資料不含姓名或年齡欄位")
    func storesNoPersonalFields() throws {
        let encoded = try JSONEncoder().encode(ProgressData())
        let json = String(decoding: encoded, as: UTF8.self)
        #expect(!json.contains("name"))
        #expect(!json.contains("age"))
        #expect(!json.contains("birthday"))
    }

    @Test("星星依答錯次數計算")
    func starAwards() {
        #expect(ProgressStars.award(wrongAttempts: 0) == 3)
        #expect(ProgressStars.award(wrongAttempts: 2) == 2)
        #expect(ProgressStars.award(wrongAttempts: 5) == 1)
    }
}
