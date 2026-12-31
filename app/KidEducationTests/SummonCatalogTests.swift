import Foundation
import Testing
@testable import KidEducation

@Suite("合體貼紙對照")
struct SummonCatalogTests {
    @Test("詞 id 推導成貼紙圖名，保留數字與原拼字")
    func derivesStickerIDs() {
        #expect(SummonCatalog.stickerID(forWordID: "w_bashi") == "sticker_bashi")
        #expect(SummonCatalog.stickerID(forWordID: "w_xing1xing5") == "sticker_xing1xing5")
        #expect(SummonCatalog.stickerID(forWordID: "w_mama") == "sticker_mama")
    }

    @Test("不合法的詞 id 與貼紙 id 都拒絕")
    func rejectsInvalidIDs() {
        let invalidWords = ["", "w_", "bashi", "W_bashi", "w_Bashi", "w__bashi", "w_bashi_", "w_ba-shi", "w_bashi\n"]
        for wordID in invalidWords {
            #expect(SummonCatalog.stickerID(forWordID: wordID) == nil, "\(wordID.debugDescription)")
        }
        #expect(SummonCatalog.isValidStickerID("sticker_bashi"))
        #expect(SummonCatalog.isValidStickerID("sticker_xing1xing5"))
        let invalidStickers = ["", "sticker_", "bashi", "Sticker_bashi", "sticker_Bashi", "sticker__bashi",
                               "sticker_bashi_", "sticker_ba-shi", "sticker_bashi\n", "w_bashi"]
        for stickerID in invalidStickers {
            #expect(!SummonCatalog.isValidStickerID(stickerID), "\(stickerID.debugDescription)")
        }
    }

    @Test("清單有 36 筆，前 11 筆是第 1–3 站")
    func catalogHasThirtySixUniqueEntries() {
        #expect(SummonCatalog.entries.count == 36)
        #expect(Set(SummonCatalog.entries.map(\.stickerID)).count == 36)
        #expect(Set(SummonCatalog.entries.map(\.wordID)).count == 36)
        #expect(SummonCatalog.entries.prefix(11).map(\.stickerID) == [
            "sticker_bashi", "sticker_huayuan", "sticker_chedeng", "sticker_laba", "sticker_heshui",
            "sticker_shuidi", "sticker_chufa", "sticker_mama", "sticker_tiqiu", "sticker_gege", "sticker_shubao",
        ])
    }

    @Test("正式課程有詞的合體題都能對到清單")
    func matchesRepoMergeWords() throws {
        let catalog = try RepoContent.episodes()
        var foundStickers: Set<String> = []
        var roundsWithWords = 0
        for episodeID in catalog.index.episodes {
            let episode = try #require(catalog.episode(id: episodeID))
            for round in episode.mergeCars?.rounds ?? [] {
                guard let wordID = round.word else { continue }
                roundsWithWords += 1
                let word = try #require(episode.word(id: wordID))
                let entry = try #require(SummonCatalog.entry(for: round, in: episode))
                #expect(entry.text == word.text)
                #expect(entry.stickerID == SummonCatalog.stickerID(forWordID: wordID))
                foundStickers.insert(entry.stickerID)
            }
        }
        #expect(roundsWithWords == 39)
        #expect(foundStickers == SummonCatalog.knownStickerIDs)
    }

    @Test("書包、高山、西瓜跨站共用同一張貼紙")
    func sharedWordsKeepSameSticker() throws {
        let catalog = try RepoContent.episodes()
        func sticker(episodeID: String, wordID: String) throws -> String {
            let episode = try #require(catalog.episode(id: episodeID))
            let round = try #require(episode.mergeCars?.rounds.first { $0.word == wordID })
            return try #require(SummonCatalog.entry(for: round, in: episode)?.stickerID)
        }
        #expect(try sticker(episodeID: "st_03", wordID: "w_shubao") == "sticker_shubao")
        #expect(try sticker(episodeID: "st_04", wordID: "w_shubao") == "sticker_shubao")
        #expect(try sticker(episodeID: "st_04", wordID: "w_gaoshan") == "sticker_gaoshan")
        #expect(try sticker(episodeID: "st_05", wordID: "w_gaoshan") == "sticker_gaoshan")
        #expect(try sticker(episodeID: "st_07", wordID: "w_xigua") == "sticker_xigua")
        #expect(try sticker(episodeID: "st_10", wordID: "w_xigua") == "sticker_xigua")
    }

    @Test("第 1 站第 2 題沒有例詞，即使圖都入庫也不收集")
    func missingWordNeverSummons() throws {
        let episode = try #require(try RepoContent.episodes().episode(id: "ep_06"))
        let round = try #require(episode.mergeCars?.rounds.first { $0.id == "m2" })
        #expect(round.word == nil)
        #expect(SummonCatalog.entry(for: round, in: episode) == nil)
        #expect(SummonCatalog.availableSticker(for: round, in: episode, available: SummonCatalog.knownStickerIDs) == nil)
    }

    @Test("只有入庫的圖能演出；舊的內容圖 key 不影響對照")
    func availableStickerRequiresRegisteredArt() throws {
        let episode = try #require(try RepoContent.episodes().episode(id: "ep_06"))
        let first = try #require(episode.mergeCars?.rounds.first { $0.id == "m1" })
        let garden = try #require(episode.mergeCars?.rounds.first { $0.id == "m3" })
        #expect(episode.word(id: "w_bashi")?.image == "car_bus_blue")
        #expect(SummonCatalog.availableSticker(for: first, in: episode, available: ["sticker_bashi"]) == "sticker_bashi")
        #expect(SummonCatalog.availableSticker(for: garden, in: episode, available: ["sticker_bashi"]) == nil)
    }

    @Test("第 1–3 站的演出類型符合清單")
    func firstStationsUseExpectedMotions() {
        let expected: [(String, SummonMotion)] = [
            ("sticker_bashi", .drive),
            ("sticker_huayuan", .pop),
            ("sticker_chedeng", .pop),
            ("sticker_laba", .bounce),
            ("sticker_heshui", .bounce),
            ("sticker_shuidi", .bounce),
            ("sticker_chufa", .drive),
            ("sticker_mama", .pop),
            ("sticker_tiqiu", .bounce),
            ("sticker_gege", .pop),
            ("sticker_shubao", .bounce),
        ]
        for (stickerID, motion) in expected {
            #expect(SummonCatalog.entry(forStickerID: stickerID)?.motion == motion)
        }
        #expect(SummonCatalog.entry(forStickerID: "sticker_feiji")?.motion == .fly)
    }

    @Test("素材目錄裡的 sticker_* 圖剛好等於已登錄清單")
    func assetCatalogMatchesAvailable() throws {
        let repo = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        let assets = repo.appendingPathComponent("app/KidEducation/Assets.xcassets")
        let enumerator = FileManager.default.enumerator(at: assets, includingPropertiesForKeys: [.isDirectoryKey])
        var names: Set<String> = []
        while let url = enumerator?.nextObject() as? URL {
            let name = url.lastPathComponent
            if name.hasPrefix("sticker_"), name.hasSuffix(".imageset") {
                names.insert(url.deletingPathExtension().lastPathComponent)
            }
        }
        #expect(names == SummonCatalog.available)
        for stickerID in SummonCatalog.available {
            #expect(ArtResources.image(named: stickerID) != nil)
            #expect(ArtResources.runtime.contains(stickerID))
        }
    }

    @Test("已登錄貼紙是已知清單的子集，且不跟內容圖 key 重疊")
    func availableIsKnownAndSeparateFromContent() {
        #expect(SummonCatalog.available.isSubset(of: SummonCatalog.knownStickerIDs))
        #expect(SummonCatalog.available.isDisjoint(with: ArtResources.Content.all))
    }
}

@MainActor
@Suite("合體狀態上的貼紙對照")
struct MergeStoreSummonTests {
    private func makeStore(startRound: Int) throws -> MergeStore {
        let episode = try #require(try RepoContent.episodes().episode(id: "ep_06"))
        return try #require(MergeStore(episode: episode, catalog: try RepoContent.catalog(),
                                       pronunciation: RecordingPronunciation(), speaker: ImmediateSpeaker(),
                                       startRound: startRound))
    }

    @Test("合體狀態看得到對照與已入庫貼紙；有圖時結果句加上變出")
    func mergeStoreExposesLookupWithoutChangingPlay() throws {
        let first = try makeStore(startRound: 0)
        #expect(first.summonEntry?.stickerID == "sticker_bashi")
        #expect(first.summonStickerID == "sticker_bashi")
        #expect(first.resultLabel == "合起來，巴。巴士。變出巴士")

        let second = try makeStore(startRound: 1)
        #expect(second.summonEntry == nil)
        #expect(second.summonStickerID == nil)
        #expect(second.resultLabel == "合起來，車")
    }

    @Test("第 4 站還沒有圖，結果句不加變出")
    func laterStationsStayWithoutSummonLabel() throws {
        let episode = try #require(try RepoContent.episodes().episode(id: "st_04"))
        let store = try #require(MergeStore(episode: episode, catalog: try RepoContent.catalog(),
                                            pronunciation: RecordingPronunciation(), speaker: ImmediateSpeaker()))
        #expect(store.summonEntry?.stickerID == "sticker_paishou")
        #expect(store.summonStickerID == nil)
        #expect(store.resultLabel == "合起來，拍。拍手")
    }
}
