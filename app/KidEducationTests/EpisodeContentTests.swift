import Foundation
import Testing
@testable import KidEducation

@Suite("車車小遊戲內容")
struct EpisodeContentTests {
    @Test("repo 裡的 ep-6 能嚴格載入，一階有 4 題")
    func loadsFindCarEpisode() throws {
        let catalog = try RepoContent.episodes()
        #expect(catalog.index.episodes == [
            "ep_06", "st_02", "st_03", "st_04", "st_05", "st_06", "st_07", "st_08", "st_09", "st_10",
        ])
        let episode = try #require(catalog.episode(id: "ep_06"))
        #expect(episode.title == "安安救護車")
        #expect(episode.sourceSlug == "ep-6")
        #expect(episode.findCar.rounds.count == 4)
        #expect(episode.characters.count == 5)
        for round in episode.findCar.rounds {
            #expect((2...3).contains(round.options.count))
            let answer = try #require(episode.answerOption(for: round))
            #expect(round.options.contains(answer))
        }
    }

    @Test("App 內打包的 episodes 和 repo 一致")
    func bundledMatchesRepo() throws {
        let course = try ContentLoader.bundledCourse()
        #expect(try ContentLoader.bundledEpisodes(catalog: course.catalog) == RepoContent.episodes())
    }

    @Test("一階四題是二階會用到的聲母；有ㄏ的題目，ㄏ都在第一張")
    func findSymbolRounds() throws {
        let episode = try #require(try RepoContent.episodes().episode(id: "ep_06"))
        let rounds = episode.findCar.rounds
        #expect(rounds.allSatisfy { $0.prompt == .symbol })
        #expect(rounds.map(\.target) == ["sym_b", "sym_h", "sym_ch", "sym_d"])
        let mergeInitials = try #require(episode.mergeCars).rounds.map(\.initialCar)
        #expect(Set(rounds.map(\.target)) == Set(mergeInitials))
        // 第一張之後會放狐狸，「狐」是ㄏ開頭；ㄏ放在別張會把孩子引到錯的卡。
        for round in rounds where round.options.contains("sym_h") {
            #expect(round.options.first == "sym_h")
        }
    }

    @Test("動物和注音不打架：ㄏ在狐狸那張，ㄒ在小熊那張，三張卡時ㄇ在貓頭鷹那張")
    func animalPositions() throws {
        let episodes = try RepoContent.episodes()
        for id in episodes.index.episodes {
            let episode = try #require(episodes.episode(id: id))
            for round in episode.findCar.rounds {
                let options = round.options
                if options.contains("sym_h") { #expect(options.first == "sym_h", "\(id) \(round.id)") }
                if options.contains("sym_x") { #expect(options[1] == "sym_x", "\(id) \(round.id)") }
                if options.count == 3, options.contains("sym_m") { #expect(options.last == "sym_m", "\(id) \(round.id)") }
            }
        }
    }

    @Test("全部的站合起來，37 個注音都找過")
    func everySymbolIsTaught() throws {
        let catalog = try RepoContent.course().catalog
        let taught = Set(try RepoContent.episodes().episodes.flatMap { $0.findCar.rounds.map(\.target) })
        #expect(taught == Set(catalog.symbols.map(\.id)))
        #expect(taught.count == 37)
    }

    @Test("第 2 站起，合體只用這站或前面找過的注音")
    func mergeUsesTaughtSymbols() throws {
        let catalog = try RepoContent.course().catalog
        let episodes = try RepoContent.episodes()
        var taught: Set<String> = []
        for (index, id) in episodes.index.episodes.enumerated() {
            let episode = try #require(episodes.episode(id: id))
            taught.formUnion(episode.findCar.rounds.map(\.target))
            guard index > 0 else { continue }
            for round in try #require(episode.mergeCars).rounds {
                for car in [round.initialCar, round.finalCar] + round.distractors {
                    let symbols = catalog.compound(id: car)?.parts ?? [car]
                    #expect(taught.isSuperset(of: symbols), "\(id) \(round.id)")
                }
            }
        }
    }

    @Test("不同站共用同一個 audio_key 時，要唸的字也相同")
    func sharedAudioKeysAgree() throws {
        var spoken: [String: String] = [:]
        for episode in try RepoContent.episodes().episodes {
            for (key, text) in episode.syllableSpeech.merging(episode.wordSpeech, uniquingKeysWith: { first, _ in first }) {
                #expect(spoken[key] == nil || spoken[key] == text, "\(key)")
                spoken[key] = text
            }
        }
    }

    @Test("找注音的內容不合規則就載入失敗", arguments: [
        (#""options": ["sym_h", "sym_b"]"#, #""options": ["sym_missing", "sym_b"]"#),
        (#""options": ["sym_h", "sym_b"]"#, #""options": ["sym_b", "sym_b"]"#),
        (#""options": ["sym_h", "sym_b"]"#, #""options": ["sym_h", "sym_d"]"#),
        (#""options": ["sym_h", "sym_b"]"#, #""spoken_prefix": "巴士的", "options": ["sym_h", "sym_b"]"#),
    ])
    func rejectsBadSymbolRound(original: String, replacement: String) throws {
        let catalog = try RepoContent.course().catalog
        #expect(throws: (any Error).self) {
            try Self.load(catalog: catalog) { $0.replacingOccurrences(of: original, with: replacement) }
        }
    }

    @Test("舊的找車車題型仍能載入；干擾車和正解同一個開頭音就失敗")
    func wordRoundsStillLoad() throws {
        let catalog = try RepoContent.course().catalog
        func load(lastOptions: [String]) throws -> EpisodeCatalog {
            try Self.load(catalog: catalog) { json in
                var root = try #require(try JSONSerialization.jsonObject(with: Data(json.utf8)) as? [String: Any])
                var stages = try #require(root["stages"] as? [String: Any])
                stages["find_car"] = ["rounds": [
                    ["id": "r1", "prompt": "word", "target": "w_jiuhuche", "options": ["car_ambulance_anan", "car_bus_blue"]],
                    ["id": "r2", "prompt": "initial", "target": "w_sanlunche", "spoken_prefix": "三輪車的", "options": lastOptions],
                ] as [[String: Any]]]
                root["stages"] = stages
                return String(decoding: try JSONSerialization.data(withJSONObject: root), as: UTF8.self)
            }
        }
        let episode = try #require(try load(lastOptions: ["car_tricycle", "car_bus_blue"]).episodes.first)
        #expect(episode.answerOption(for: episode.findCar.rounds[1]) == "car_tricycle")
        #expect(throws: ContentError.self) { try load(lastOptions: ["car_tricycle", "car_racer_red"]) }
    }

    @Test("二階有 4 題，第 1 題沒有干擾車，之後各一台")
    func loadsMergeStage() throws {
        let episode = try #require(try RepoContent.episodes().episode(id: "ep_06"))
        let rounds = try #require(episode.mergeCars?.rounds)
        #expect(rounds.map(\.distractors.count) == [0, 1, 1, 1])
        #expect(rounds.map { episode.syllable(id: $0.syllable)?.zhuyin } == ["ㄅㄚ", "ㄔㄜ", "ㄏㄨㄚ", "ㄉㄥ"])
    }

    @Test("二階內容不合規則就載入失敗", arguments: [
        (#""syllable": "syl_ba""#, #""syllable": "syl_missing""#),
        (#""initial_car": "sym_b""#, #""initial_car": "sym_o""#),
        (#""initial_car": "sym_b""#, #""initial_car": "sym_p""#),
        (#""final_car": "cmp_ua""#, #""final_car": "sym_p""#),
        (#""zhuyin": "ㄅㄚ","#, #""zhuyin": "ㄅㄜ","#),
        (#""tts_text": "巴","#, #""tts_text": "ㄅㄚ","#),
        (#""id": "m2""#, #""id": "m1""#),
        (#""distractors": ["sym_e"]"#, #""distractors": []"#),
        (#""distractors": ["sym_e"]"#, #""distractors": ["cmp_ua"]"#),
        (#""distractors": ["sym_e"]"#, #""distractors": ["sym_missing"]"#),
        (#""distractors": ["sym_e"]"#, #""distractors": ["sym_p"]"#),
    ])
    func rejectsBadMerge(original: String, replacement: String) throws {
        let catalog = try RepoContent.course().catalog
        #expect(throws: ContentError.self) {
            try Self.load(catalog: catalog) { $0.replacingOccurrences(of: original, with: replacement) }
        }
    }

    @Test("沒有二階的單集仍能載入")
    func loadsWithoutMerge() throws {
        let catalog = try RepoContent.course().catalog
        let episodes = try Self.load(catalog: catalog) { json in
            var root = try #require(try JSONSerialization.jsonObject(with: Data(json.utf8)) as? [String: Any])
            var stages = try #require(root["stages"] as? [String: Any])
            stages["merge_cars"] = nil
            root["stages"] = stages
            root["syllables"] = nil
            return String(decoding: try JSONSerialization.data(withJSONObject: root), as: UTF8.self)
        }
        #expect(episodes.episodes.first?.mergeCars == nil)
    }

    /// 把 repo 的 ep-6 改過之後，放進暫存資料夾載入。改了卻沒有變化就算測試寫錯。
    private static func load(catalog: ZhuyinCatalog, change: (String) throws -> String) throws -> EpisodeCatalog {
        let source = RepoContent.episodesDirectory
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent("ep-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let index = #"{"kind": "episode_index", "schema_version": "1.0.0", "episodes": ["ep_06"]}"#
        try Data(index.utf8).write(to: directory.appendingPathComponent("index.json"))
        let json = try String(contentsOf: source.appendingPathComponent("ep-06.json"), encoding: .utf8)
        let changed = try change(json)
        try #require(changed != json)
        try Data(changed.utf8).write(to: directory.appendingPathComponent("ep-06.json"))
        return try ContentLoader.loadEpisodes(directory: directory, catalog: catalog)
    }

    @Test("未知欄位會解碼失敗")
    func rejectsUnknownField() {
        let json = """
        {"kind":"episode_index","schema_version":"1.0.0","episodes":["ep_06"],"extra":true}
        """
        #expect(throws: (any Error).self) {
            try JSONDecoder().decode(EpisodeIndex.self, from: Data(json.utf8))
        }
    }
}
