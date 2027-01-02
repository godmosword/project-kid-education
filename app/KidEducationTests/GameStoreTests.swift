import Foundation
import Testing
@testable import KidEducation

@MainActor
final class ImmediateSpeaker: LineSpeaker {
    func speak(_ lines: [SpeechLine], userInitiated: Bool, progress: @escaping (SpeechProgress) -> Void) async {
        lines.indices.forEach { progress(.line($0)) }
    }

    func stop() {}
}

@MainActor
@Suite("聽聲音找注音狀態")
struct GameStoreTests {
    private func makeStore(startRound: Int = 0,
                           pronunciation: any PronunciationProvider = MockPronunciationProvider()) throws -> GameStore {
        let catalog = try RepoContent.catalog()
        let episode = try #require(try RepoContent.episodes().episode(id: "ep_06"))
        return GameStore(
            episode: episode,
            catalog: catalog,
            pronunciation: pronunciation,
            speaker: ImmediateSpeaker(),
            startRound: startRound
        )
    }

    private func waitUntilUnlocked(_ store: GameStore) async throws {
        for _ in 0..<40 where store.inputLocked {
            try await Task.sleep(for: .milliseconds(20))
        }
        #expect(!store.inputLocked)
    }

    @Test("答錯可重試，答對才能前進")
    func wrongThenRight() async throws {
        let store = try makeStore()
        store.start()
        try await waitUntilUnlocked(store)
        let answer = try #require(store.episode.answerOption(for: store.round))
        let wrong = try #require(store.round.options.first { $0 != answer })
        store.select(wrong)
        #expect(store.outcome == nil)
        #expect(store.wrongAttempts == 1)
        #expect(store.feedback == "再試一次")
        #expect(store.hintOption == answer)
        #expect(!store.canAdvance)
        try await waitUntilUnlocked(store)
        store.select(answer)
        #expect(store.outcome != nil)
        #expect(store.feedback == "答對了！")
        #expect(store.canAdvance)
        #expect(store.starsEarned == 0)
    }

    @Test("首播與答錯重唸都走發音來源，每次答錯都再提示一次")
    func symbolPromptReplaysThroughPronunciation() async throws {
        let voice = MockPronunciationProvider()
        let store = try makeStore(pronunciation: voice)
        #expect(store.promptText == "聽一聽，找注音")
        store.start()
        try await waitUntilUnlocked(store)
        for count in 1...2 {
            store.select("sym_h")
            #expect(store.hintOption == "sym_b")
            #expect(store.hintCounts["sym_b"] == count)
            try await waitUntilUnlocked(store)
            #expect(store.visibleHint == "sym_b")
        }
        #expect(voice.played == Array(repeating: .symbol("sym_b"), count: 3))
        #expect(store.learnedGlyphs == ["ㄅ", "ㄏ", "ㄔ", "ㄉ"])
        #expect(store.spokenName(of: "sym_b") == "玻")
    }

    @Test("答錯的手指等唸完、卡片可以點才出現；重唸時先收起來")
    func hintShowsOnlyWhenTappable() async throws {
        let voice = LoggingPronunciation(VoiceLog())
        let store = try makeStore(pronunciation: voice)
        store.start()
        try await waitUntilUnlocked(store)
        voice.held = true
        store.select("sym_h")
        #expect(store.hintOption == "sym_b")
        #expect(store.visibleHint == nil)
        store.pause()
        #expect(store.visibleHint == "sym_b")
        store.replay()
        #expect(store.visibleHint == nil)
        store.pause()
        #expect(store.visibleHint == "sym_b")
        store.select("sym_b")
        #expect(store.visibleHint == nil)
        store.pause()
        #expect(store.visibleHint == nil)
    }

    @Test("沒有中文語音時，題目直接寫出要找的注音")
    func showsAnswerWithoutVoice() throws {
        let voice = MockPronunciationProvider()
        voice.available = false
        let store = try makeStore(pronunciation: voice)
        #expect(store.needsVoice)
        #expect(store.promptText == "找出ㄅ")
    }

    @Test("四題都答對後進入完成頁並給 3 顆星")
    func completesWithThreeStars() async throws {
        let store = try makeStore()
        store.start()
        for _ in 0..<store.roundCount {
            try await waitUntilUnlocked(store)
            let answer = try #require(store.episode.answerOption(for: store.round))
            store.select(answer)
            store.advance()
        }
        #expect(store.phase == .celebrate)
        #expect(store.starsEarned == 3)
        #expect(store.wrongAttempts == 0)
    }

    @Test("玩合體只在第 1 題還沒點過卡片時出現")
    func untouchedOnlyBeforeFirstTap() async throws {
        let store = try makeStore()
        store.start()
        #expect(store.isUntouched)
        try await waitUntilUnlocked(store)
        let answer = try #require(store.episode.answerOption(for: store.round))
        store.select(try #require(store.round.options.first { $0 != answer }))
        #expect(!store.isUntouched)
        try await waitUntilUnlocked(store)
        store.select(answer)
        store.advance()
        #expect(store.roundIndex == 1)
        #expect(!store.isUntouched)
        #expect(try !makeStore(startRound: 1).isUntouched)
    }

    @Test("錯過仍完成至少 1 顆星")
    func starsDropAfterMisses() async throws {
        let store = try makeStore()
        store.start()
        try await waitUntilUnlocked(store)
        let answer = try #require(store.episode.answerOption(for: store.round))
        let wrong = try #require(store.round.options.first { $0 != answer })
        store.select(wrong)
        try await waitUntilUnlocked(store)
        store.select(wrong)
        try await waitUntilUnlocked(store)
        store.select(wrong)
        try await waitUntilUnlocked(store)
        store.select(answer)
        store.advance()
        for _ in 1..<store.roundCount {
            try await waitUntilUnlocked(store)
            store.select(try #require(store.episode.answerOption(for: store.round)))
            store.advance()
        }
        #expect(store.phase == .celebrate)
        #expect(store.wrongAttempts == 3)
        #expect(store.starsEarned == 1)
    }
}

/// 把念詞、停止照順序記下來，用來確認新的一局沒有被舊的一局切斷。
@MainActor
final class RecordingPronunciation: PronunciationProvider {
    enum Event: Equatable {
        case play(PronunciationItem)
        case stop
    }

    var events: [Event] = []
    var plays: [Event] { events.filter { $0 != .stop } }

    func play(_ item: PronunciationItem) async { events.append(.play(item)) }
    func stop() { events.append(.stop) }
    func canPlay(_ item: PronunciationItem) -> Bool { true }
}

@MainActor
@Suite("換新的一局會自動念第一題")
struct GameRestartTests {
    private func check(finishFirst: Bool, _ restart: (AppModel) -> Void) async throws {
        let suite = "progress.restart.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let pronunciation = RecordingPronunciation()
        let model = AppModel(progress: ProgressStore(defaults: defaults, key: "progress.v1"),
                             speaker: ImmediateSpeaker(), pronunciation: pronunciation)
        model.openStation("ep_06")
        let old = try #require(model.gameStore)
        try await settle(old)
        if finishFirst {
            for _ in 0..<old.roundCount {
                old.select(try #require(old.episode.answerOption(for: old.round)))
                old.advance()
                try await settle(old)
            }
            #expect(old.phase == .celebrate)
        }
        pronunciation.events = []

        restart(model)

        let new = try #require(model.gameStore)
        #expect(new !== old)
        #expect(new.roundIndex == 0)
        #expect(new.phase == .play)
        try await settle(new)
        #expect(pronunciation.plays == [.play(.symbol("sym_b"))])
        #expect(pronunciation.events.last == .play(.symbol("sym_b")))
    }

    private func settle(_ store: GameStore) async throws {
        for _ in 0..<100 where store.inputLocked {
            try await Task.sleep(for: .milliseconds(20))
        }
        #expect(!store.inputLocked)
    }

    @Test("完成頁按重聽不會再唸最後一題")
    func replayOnCelebrateStaysQuiet() async throws {
        let pronunciation = RecordingPronunciation()
        let catalog = try RepoContent.catalog()
        let episode = try #require(try RepoContent.episodes().episode(id: "ep_06"))
        let store = GameStore(episode: episode, catalog: catalog, pronunciation: pronunciation,
                              speaker: ImmediateSpeaker(), startRound: episode.findCar.rounds.count - 1)
        store.start()
        try await settle(store)
        store.replay()
        try await settle(store)
        #expect(pronunciation.plays.count == 2)
        store.select(try #require(episode.answerOption(for: store.round)))
        store.advance()
        try await settle(store)
        #expect(store.phase == .celebrate)
        pronunciation.events = []

        store.replay()

        #expect(!store.isPlaying)
        try await settle(store)
        #expect(pronunciation.events.isEmpty)
    }

    @Test("完成頁按再玩一次")
    func playAgain() async throws {
        try await check(finishFirst: true) { $0.replayFindCar() }
    }

    @Test("玩到一半回地圖，再進同一站")
    func reopenAfterLeaving() async throws {
        try await check(finishFirst: false) {
            $0.returnToMap()
            $0.openStation("ep_06")
        }
    }
}

@MainActor
@Suite("完成頁出現就寫入車車進度")
struct GameProgressTests {
    private func makeModel() -> (AppModel, ProgressStore, UserDefaults, String) {
        let suite = "progress.game.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        let progress = ProgressStore(defaults: defaults, key: "progress.v1")
        let model = AppModel(progress: progress)
        model.openStation("ep_06")
        return (model, progress, defaults, suite)
    }

    private func finishGame(_ model: AppModel) throws {
        let store = try #require(model.gameStore)
        for _ in 0..<store.roundCount {
            store.pause()
            store.select(try #require(store.episode.answerOption(for: store.round)))
            store.advance()
        }
        #expect(store.phase == .celebrate)
    }

    @Test("看到完成頁就記為完成，不必按離開按鈕")
    func celebratePersistsWithoutLeaving() throws {
        let (model, progress, defaults, suite) = makeModel()
        defer { defaults.removePersistentDomain(forName: suite) }
        try finishGame(model)
        #expect(!progress.isCompleted("ep_06.find_car"))
        model.persistCelebrationIfNeeded()
        #expect(progress.isCompleted("ep_06.find_car"))
        #expect(progress.stars(for: "ep_06.find_car") == 3)
        #expect(progress.item("ep_06.find_car").attempts == 1)
    }

    @Test("完成頁長按離開後進度仍在，也不重複累加 attempts")
    func holdExitKeepsProgressOnce() throws {
        let (model, progress, defaults, suite) = makeModel()
        defer { defaults.removePersistentDomain(forName: suite) }
        try finishGame(model)
        model.persistCelebrationIfNeeded()
        model.returnToMap()
        #expect(progress.isCompleted("ep_06.find_car"))
        #expect(progress.item("ep_06.find_car").attempts == 1)
        #expect(model.gameStore == nil)
    }

    @Test("還沒到完成頁就離開，這局不算完成")
    func leavingBeforeCelebrateDoesNotComplete() throws {
        let (model, progress, defaults, suite) = makeModel()
        defer { defaults.removePersistentDomain(forName: suite) }
        model.returnToMap()
        #expect(!progress.isCompleted("ep_06.find_car"))
    }
}
