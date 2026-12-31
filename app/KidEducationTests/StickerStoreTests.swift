import Foundation
import Testing
@testable import KidEducation

@MainActor
@Suite("本機貼紙收藏")
struct StickerStoreTests {
    private func makeStore() throws -> (StickerStore, UserDefaults, String) {
        let suite = "stickers.tests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        return (StickerStore(defaults: defaults, key: StickerStore.storageKey), defaults, suite)
    }

    private func episode(_ id: String) throws -> Episode {
        try #require(try RepoContent.episodes().episode(id: id))
    }

    private func round(in episode: Episode, id: String) throws -> MergeRound {
        try #require(episode.mergeCars?.rounds.first { $0.id == id })
    }

    @Test("新儲存是空的，初始化不寫入")
    func startsEmptyWithoutWriting() throws {
        let (store, defaults, suite) = try makeStore()
        defer { defaults.removePersistentDomain(forName: suite) }
        #expect(StickerStore.storageKey == "stickers.v1")
        #expect(store.data == StickerBookData())
        #expect(store.tray.isEmpty)
        #expect(defaults.object(forKey: "stickers.v1") == nil)
    }

    @Test("收集後重開仍在，順序不變")
    func persistsCollectionOrder() throws {
        let (store, defaults, suite) = try makeStore()
        defer { defaults.removePersistentDomain(forName: suite) }
        #expect(store.collect("sticker_bashi"))
        #expect(store.collect("sticker_huayuan"))
        let reloaded = StickerStore(defaults: defaults, key: "stickers.v1")
        #expect(reloaded.data.collected == ["sticker_bashi", "sticker_huayuan"])
    }

    @Test("同一張貼紙只收一次")
    func duplicateCollectIsIgnored() throws {
        let (store, defaults, suite) = try makeStore()
        defer { defaults.removePersistentDomain(forName: suite) }
        #expect(store.collect("sticker_bashi"))
        #expect(!store.collect("sticker_bashi"))
        #expect(store.data.collected == ["sticker_bashi"])
    }

    @Test("跨站同一個詞只收一張")
    func sharedWordsCollectOnce() throws {
        let (store, defaults, suite) = try makeStore()
        defer { defaults.removePersistentDomain(forName: suite) }
        let available = SummonCatalog.knownStickerIDs
        let station3 = try episode("st_03")
        let station4 = try episode("st_04")
        let station5 = try episode("st_05")
        let station7 = try episode("st_07")
        let station10 = try episode("st_10")
        #expect(store.collect(round: try round(in: station3, id: "m4"), in: station3, available: available) == "sticker_shubao")
        #expect(store.collect(round: try round(in: station4, id: "m3"), in: station4, available: available) == nil)
        #expect(store.collect(round: try round(in: station4, id: "m4"), in: station4, available: available) == "sticker_gaoshan")
        #expect(store.collect(round: try round(in: station5, id: "m4"), in: station5, available: available) == nil)
        #expect(store.collect(round: try round(in: station7, id: "m2"), in: station7, available: available) == "sticker_xigua")
        #expect(store.collect(round: try round(in: station10, id: "m3"), in: station10, available: available) == nil)
        #expect(store.data.collected == ["sticker_shubao", "sticker_gaoshan", "sticker_xigua"])
    }

    @Test("第 1 站ㄔㄜ沒有例詞，即使圖都入庫也不收集")
    func missingWordDoesNotCollect() throws {
        let (store, defaults, suite) = try makeStore()
        defer { defaults.removePersistentDomain(forName: suite) }
        let episode = try episode("ep_06")
        #expect(store.collect(round: try round(in: episode, id: "m2"), in: episode,
                              available: SummonCatalog.knownStickerIDs) == nil)
        #expect(store.data.collected.isEmpty)
        #expect(defaults.object(forKey: "stickers.v1") == nil)
    }

    @Test("沒有可用圖時，回合收集不寫入")
    func emptyAvailableDoesNotCollect() throws {
        let (store, defaults, suite) = try makeStore()
        defer { defaults.removePersistentDomain(forName: suite) }
        let episode = try episode("ep_06")
        #expect(store.collect(round: try round(in: episode, id: "m1"), in: episode, available: []) == nil)
        #expect(store.data.collected.isEmpty)
        #expect(defaults.object(forKey: "stickers.v1") == nil)
    }

    @Test("未知或不合法的貼紙 id 不能直接收集")
    func rejectsUnknownAndInvalidIDs() throws {
        let (store, defaults, suite) = try makeStore()
        defer { defaults.removePersistentDomain(forName: suite) }
        #expect(!store.collect("sticker_unknown"))
        #expect(!store.collect("sticker_bashi_"))
        #expect(!store.collect("bashi"))
        #expect(store.data.collected.isEmpty)
    }

    @Test("放置後離開托盤，重開位置相同")
    func placeMovesOutOfTrayAndPersists() throws {
        let (store, defaults, suite) = try makeStore()
        defer { defaults.removePersistentDomain(forName: suite) }
        #expect(store.collect("sticker_bashi"))
        #expect(store.place("sticker_bashi", x: 0.5, y: 0.4))
        #expect(store.tray.isEmpty)
        #expect(store.isCollected("sticker_bashi"))
        let reloaded = StickerStore(defaults: defaults, key: "stickers.v1")
        #expect(reloaded.placement(for: "sticker_bashi") == StickerPlacement(stickerID: "sticker_bashi", x: 0.5, y: 0.4))
    }

    @Test("未收集或已放置的貼紙不能再放置")
    func placeRequiresUnplacedCollectedSticker() throws {
        let (store, defaults, suite) = try makeStore()
        defer { defaults.removePersistentDomain(forName: suite) }
        #expect(!store.place("sticker_bashi", x: 0.2, y: 0.2))
        #expect(store.collect("sticker_bashi"))
        #expect(store.place("sticker_bashi", x: 0.2, y: 0.2))
        #expect(!store.place("sticker_bashi", x: 0.8, y: 0.8))
    }

    @Test("移動會更新位置並放到最上層")
    func moveUpdatesAndRaises() throws {
        let (store, defaults, suite) = try makeStore()
        defer { defaults.removePersistentDomain(forName: suite) }
        #expect(store.collect("sticker_bashi"))
        #expect(store.collect("sticker_huayuan"))
        #expect(store.place("sticker_bashi", x: 0.2, y: 0.2))
        #expect(store.place("sticker_huayuan", x: 0.3, y: 0.3))
        #expect(store.move("sticker_bashi", x: 0.7, y: 0.6))
        #expect(store.data.placements.map(\.stickerID) == ["sticker_huayuan", "sticker_bashi"])
        #expect(store.placement(for: "sticker_bashi") == StickerPlacement(stickerID: "sticker_bashi", x: 0.7, y: 0.6))
        #expect(!store.move("sticker_chedeng", x: 0.1, y: 0.1))
    }

    @Test("收回後回到托盤，仍算已收集")
    func returnToTrayKeepsCollection() throws {
        let (store, defaults, suite) = try makeStore()
        defer { defaults.removePersistentDomain(forName: suite) }
        #expect(store.collect("sticker_bashi"))
        #expect(store.collect("sticker_huayuan"))
        #expect(store.place("sticker_bashi", x: 0.5, y: 0.5))
        #expect(store.returnToTray("sticker_bashi"))
        #expect(store.placement(for: "sticker_bashi") == nil)
        #expect(store.tray == ["sticker_bashi", "sticker_huayuan"])
        #expect(store.isCollected("sticker_bashi"))
        #expect(!store.returnToTray("sticker_huayuan"))
    }

    @Test("座標會限制在 0...1；非有限值不改資料")
    func coordinatesClampAndRejectNonFinite() throws {
        let (store, defaults, suite) = try makeStore()
        defer { defaults.removePersistentDomain(forName: suite) }
        #expect(store.collect("sticker_bashi"))
        #expect(store.place("sticker_bashi", x: -0.2, y: 1.4))
        #expect(store.placement(for: "sticker_bashi") == StickerPlacement(stickerID: "sticker_bashi", x: 0, y: 1))
        #expect(!store.move("sticker_bashi", x: .nan, y: 0.5))
        #expect(!store.move("sticker_bashi", x: 0.5, y: .infinity))
        #expect(store.placement(for: "sticker_bashi") == StickerPlacement(stickerID: "sticker_bashi", x: 0, y: 1))
    }

    @Test("讀取時清理重複、未收集擺放與超界座標")
    func loadCleansStoredData() throws {
        let (_, defaults, suite) = try makeStore()
        defer { defaults.removePersistentDomain(forName: suite) }
        let json = """
        {"schemaVersion":1,"collected":["sticker_bashi","sticker_bashi","sticker_huayuan","sticker_BAD"],
         "placements":[
            {"stickerID":"sticker_bashi","x":-0.2,"y":1.4},
            {"stickerID":"sticker_bashi","x":0.1,"y":0.1},
            {"stickerID":"sticker_chedeng","x":0.5,"y":0.5}
         ]}
        """
        defaults.set(Data(json.utf8), forKey: "stickers.v1")
        let store = StickerStore(defaults: defaults, key: "stickers.v1")
        #expect(store.data.collected == ["sticker_bashi", "sticker_huayuan"])
        #expect(store.data.placements == [StickerPlacement(stickerID: "sticker_bashi", x: 0, y: 1)])
        #expect(defaults.data(forKey: "stickers.v1") != nil)
    }

    @Test("壞資料讀成空貼紙簿，但不在初始化時刪除")
    func corruptDataFallsBackWithoutDeleting() throws {
        let suite = "stickers.tests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }

        defaults.set(Data("not-json".utf8), forKey: "stickers.v1")
        #expect(StickerStore(defaults: defaults, key: "stickers.v1").data == StickerBookData())
        #expect(defaults.data(forKey: "stickers.v1") == Data("not-json".utf8))

        defaults.set("not-data", forKey: "stickers.v1")
        #expect(StickerStore(defaults: defaults, key: "stickers.v1").data == StickerBookData())
        #expect(defaults.string(forKey: "stickers.v1") == "not-data")

        let future = Data(#"{"schemaVersion":2,"collected":["sticker_bashi"],"placements":[]}"#.utf8)
        defaults.set(future, forKey: "stickers.v1")
        #expect(StickerStore(defaults: defaults, key: "stickers.v1").data == StickerBookData())
        #expect(defaults.data(forKey: "stickers.v1") == future)
    }

    @Test("reset 只清貼紙，不影響進度；進度 reset 也不清貼紙")
    func resetDoesNotTouchProgress() throws {
        let suite = "stickers.tests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let progress = ProgressStore(defaults: defaults, key: "progress.v1")
        progress.completeStage("ep_06.find_car", stars: 3)
        let store = StickerStore(defaults: defaults, key: "stickers.v1")
        #expect(store.collect("sticker_bashi"))
        store.reset()
        #expect(store.data == StickerBookData())
        #expect(defaults.object(forKey: "stickers.v1") == nil)
        #expect(progress.isCompleted("ep_06.find_car"))

        #expect(store.collect("sticker_huayuan"))
        progress.reset()
        #expect(store.isCollected("sticker_huayuan"))
        #expect(defaults.data(forKey: "stickers.v1") != nil)
        #expect(!progress.isCompleted("ep_06.find_car"))
    }

    @Test("已玩過的站不會補發貼紙")
    func doesNotBackfillFromProgress() throws {
        let suite = "stickers.tests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let progress = ProgressStore(defaults: defaults, key: "progress.v1")
        progress.completeStage("ep_06.merge_cars", stars: 3)
        progress.completeStage("st_02.merge_cars", stars: 3)
        let stickers = StickerStore(defaults: defaults, key: "stickers.v1")
        let model = AppModel(progress: progress, speaker: ImmediateSpeaker(),
                             pronunciation: RecordingPronunciation(), stickers: stickers)
        #expect(stickers.data.collected.isEmpty)
        #expect(model.stickers.data.collected.isEmpty)
        #expect(defaults.object(forKey: "stickers.v1") == nil)
    }

    @Test("儲存內容只有貼紙 id 與座標")
    func storesNoPersonalFields() throws {
        let (store, defaults, suite) = try makeStore()
        defer { defaults.removePersistentDomain(forName: suite) }
        #expect(store.collect("sticker_bashi"))
        #expect(store.place("sticker_bashi", x: 0.5, y: 0.4))
        let raw = try #require(defaults.data(forKey: "stickers.v1"))
        let object = try #require(JSONSerialization.jsonObject(with: raw) as? [String: Any])
        #expect(Set(object.keys) == ["schemaVersion", "collected", "placements"])
        let placements = try #require(object["placements"] as? [[String: Any]])
        #expect(Set(try #require(placements.first).keys) == ["stickerID", "x", "y"])
    }

    @Test("合體成功就收集對應貼紙")
    func playingMergeCollectsSticker() async throws {
        let suite = "stickers.tests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let stickers = StickerStore(defaults: defaults, key: "stickers.v1")
        let model = AppModel(progress: ProgressStore(defaults: defaults, key: "progress.v1"),
                             speaker: ImmediateSpeaker(), pronunciation: RecordingPronunciation(),
                             stickers: stickers)
        model.openStation("ep_06")
        model.playMergeCars()
        let store = try #require(model.mergeStore)
        store.start()
        try await settle(store)
        store.selectInitial()
        try await settle(store)
        store.selectFinal(store.round.finalCar)
        #expect(store.isMerged)
        try await settle(store)
        #expect(stickers.data.collected == ["sticker_bashi"])
    }

    @Test("第 1 站ㄔㄜ合體成功也不收集")
    func playingCheRoundDoesNotCollect() async throws {
        let suite = "stickers.tests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let stickers = StickerStore(defaults: defaults, key: "stickers.v1")
        let model = AppModel(progress: ProgressStore(defaults: defaults, key: "progress.v1"),
                             speaker: ImmediateSpeaker(), pronunciation: RecordingPronunciation(),
                             stickers: stickers)
        model.openStation("ep_06")
        model.playMergeCars()
        let store = try #require(model.mergeStore)
        store.start()
        try await settle(store)
        try await mergeCurrent(store)
        store.advance()
        try await settle(store)
        #expect(store.round.word == nil)
        try await mergeCurrent(store)
        #expect(stickers.data.collected == ["sticker_bashi"])
    }

    @Test("同一題再玩一次不重複收集")
    func replayingMergedRoundDoesNotCollectAgain() async throws {
        let suite = "stickers.tests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let stickers = StickerStore(defaults: defaults, key: "stickers.v1")
        let model = AppModel(progress: ProgressStore(defaults: defaults, key: "progress.v1"),
                             speaker: ImmediateSpeaker(), pronunciation: RecordingPronunciation(),
                             stickers: stickers)
        model.openStation("ep_06")
        model.playMergeCars()
        var store = try #require(model.mergeStore)
        store.start()
        try await settle(store)
        try await mergeCurrent(store)
        #expect(stickers.data.collected == ["sticker_bashi"])

        model.playMergeCars()
        store = try #require(model.mergeStore)
        store.start()
        try await settle(store)
        try await mergeCurrent(store)
        #expect(stickers.data.collected == ["sticker_bashi"])
    }

    @Test("第 4 站還沒有圖，合體成功也不收集")
    func laterStationWithoutArtDoesNotCollect() async throws {
        let suite = "stickers.tests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let stickers = StickerStore(defaults: defaults, key: "stickers.v1")
        let model = AppModel(progress: ProgressStore(defaults: defaults, key: "progress.v1"),
                             speaker: ImmediateSpeaker(), pronunciation: RecordingPronunciation(),
                             stickers: stickers)
        model.openStation("st_04")
        model.playMergeCars()
        let store = try #require(model.mergeStore)
        store.start()
        try await settle(store)
        try await mergeCurrent(store)
        #expect(store.word?.text == "拍手")
        #expect(stickers.data.collected.isEmpty)
        #expect(defaults.object(forKey: "stickers.v1") == nil)
    }

    @Test("Debug 重設會同時清進度與貼紙")
    func debugResetClearsProgressAndStickers() throws {
        let suite = "stickers.tests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let progress = ProgressStore(defaults: defaults, key: "progress.v1")
        let stickers = StickerStore(defaults: defaults, key: "stickers.v1")
        progress.completeStage("ep_06.find_car", stars: 2)
        #expect(stickers.collect("sticker_bashi"))
        let model = AppModel(progress: progress, speaker: ImmediateSpeaker(),
                             pronunciation: RecordingPronunciation(), stickers: stickers)
        #if DEBUG
        model.resetLocalDataForDebug()
        #expect(!progress.isCompleted("ep_06.find_car"))
        #expect(stickers.data.collected.isEmpty)
        #endif
    }
}

@MainActor
private func settle(_ store: MergeStore) async throws {
    for _ in 0..<100 where store.isPlaying {
        try await Task.sleep(for: .milliseconds(20))
    }
    #expect(!store.isPlaying)
}

@MainActor
private func mergeCurrent(_ store: MergeStore) async throws {
    store.selectInitial()
    try await settle(store)
    store.selectFinal(store.round.finalCar)
    #expect(store.isMerged)
    try await settle(store)
}
