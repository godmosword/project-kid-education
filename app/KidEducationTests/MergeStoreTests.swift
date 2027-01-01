import Foundation
import Testing
@testable import KidEducation

/// 唸到一半停住的語音，用來測「還在唸」時的狀態。
@MainActor
private final class HeldPronunciation: PronunciationProvider {
    private var waiting: [CheckedContinuation<Void, Never>] = []

    func play(_ item: PronunciationItem) async {
        await withCheckedContinuation { waiting.append($0) }
    }

    func stop() {
        waiting.forEach { $0.resume() }
        waiting = []
    }

    func canPlay(_ item: PronunciationItem) -> Bool { true }
}

@MainActor
private func settle(_ store: MergeStore) async throws {
    for _ in 0..<100 where store.isPlaying {
        try await Task.sleep(for: .milliseconds(20))
    }
    #expect(!store.isPlaying)
}

@MainActor
private func mergeRound(_ store: MergeStore) async throws {
    store.selectInitial()
    try await settle(store)
    store.selectFinal(store.round.finalCar)
    #expect(store.isMerged)
    try await settle(store)
    store.advance()
}

@MainActor
@Suite("兩台車車合體狀態")
struct MergeStoreTests {
    private func makeStore(startRound: Int = 0, pronunciation: any PronunciationProvider = RecordingPronunciation()) throws -> MergeStore {
        let episode = try #require(try RepoContent.episodes().episode(id: "ep_06"))
        return try #require(MergeStore(episode: episode, catalog: try RepoContent.catalog(),
                                       pronunciation: pronunciation, speaker: ImmediateSpeaker(), startRound: startRound))
    }

    @Test("先聲母車、再正確韻母車就合體，音節只唸一次")
    func mergesInOrder() async throws {
        let voice = RecordingPronunciation()
        let store = try makeStore(pronunciation: voice)
        store.start()
        try await settle(store)
        #expect(voice.plays == [.play(.syllable("syllable_ba1"))])
        voice.events = []
        store.selectInitial()
        #expect(store.initialSelected)
        #expect(voice.plays.isEmpty)
        store.selectInitial()
        #expect(store.initialSelected)
        store.selectFinal("sym_a")
        #expect(store.isMerged)
        #expect(store.canAdvance)
        #expect(store.feedback == "碰！")
        try await settle(store)
        #expect(voice.plays == [.play(.syllable("syllable_ba1"))])
        #expect(store.wrongAttempts == 0)
    }

    @Test("先點韻母車只提示順序，不算答錯")
    func finalFirstOnlyHints() async throws {
        let store = try makeStore(startRound: 1)
        store.start()
        for car in store.finals {
            try await settle(store)
            store.selectFinal(car)
            #expect(store.feedback == "先點左邊這張")
            #expect(!store.isMerged)
        }
        #expect(store.wobbles[store.round.initialCar] == 2)
        #expect(store.wrongAttempts == 0)
    }

    @Test("合體結果唸音節，有詞就接著唸詞")
    func resultLabelIncludesWord() throws {
        #expect(try makeStore(startRound: 0).resultLabel == "合起來，巴。巴士。變出巴士")
        #expect(try makeStore(startRound: 1).resultLabel == "合起來，車", "ㄔㄜ這題沒有詞")
    }

    @Test("點到干擾車算答錯，聲母車維持已選，並重唸音節")
    func distractorKeepsInitial() async throws {
        let voice = RecordingPronunciation()
        let store = try makeStore(startRound: 1, pronunciation: voice)
        store.start()
        try await settle(store)
        voice.events = []
        store.selectInitial()
        store.selectFinal(try #require(store.round.distractors.first))
        #expect(store.wrongAttempts == 1)
        #expect(store.feedback == "再試一次")
        #expect(store.initialSelected)
        #expect(!store.isMerged)
        try await settle(store)
        #expect(voice.plays == [.play(.syllable("syllable_che1"))])
        store.selectFinal(store.round.finalCar)
        #expect(store.isMerged)
    }

    @Test("沒有中文語音時寫出題目，點錯寫出要找的注音；有語音就換回來")
    func writesQuestionWithoutVoice() async throws {
        let voice = MockPronunciationProvider()
        voice.available = false
        let store = try makeStore(startRound: 1, pronunciation: voice)
        store.start()
        try await settle(store)
        #expect(store.needsVoice)
        #expect(store.promptText == "把ㄔ和ㄜ合起來")
        #expect(store.spokenPrompt == "把吃和鵝合起來")
        store.selectInitial()
        store.selectFinal(try #require(store.round.distractors.first))
        #expect(store.feedback == "再試一次，找ㄜ")
        #expect(store.spokenFeedback == "再試一次，找鵝")
        try await settle(store)
        // 答錯後才裝好語音：寫出來的答案不能留著。
        voice.available = true
        #expect(!store.needsVoice)
        #expect(store.feedback == "再試一次")
        #expect(store.promptText == GuideLine.mergeIntro.text)
    }

    @Test("每一站都寫得出合體題目")
    func everyRoundHasWrittenQuestion() throws {
        let voice = MockPronunciationProvider()
        voice.available = false
        let episodes = try RepoContent.episodes()
        let catalog = try RepoContent.catalog()
        for id in episodes.index.episodes {
            let episode = try #require(episodes.episode(id: id))
            for index in try #require(episode.mergeCars).rounds.indices {
                let store = try #require(MergeStore(episode: episode, catalog: catalog, pronunciation: voice,
                                                    speaker: ImmediateSpeaker(), startRound: index))
                let initial = store.glyph(of: store.round.initialCar), final = store.glyph(of: store.round.finalCar)
                #expect(!initial.isEmpty && !final.isEmpty)
                #expect(store.promptText == "把\(initial)和\(final)合起來")
                #expect(initial + final == store.syllable?.zhuyin)
            }
        }
    }

    @Test("語音還在唸時可以選聲母車，韻母車先鎖住")
    func finalsLockedWhilePlaying() async throws {
        let store = try makeStore(startRound: 1, pronunciation: HeldPronunciation())
        store.start()
        #expect(store.finalsLocked)
        store.selectInitial()
        #expect(store.initialSelected)
        store.selectFinal(store.round.finalCar)
        #expect(!store.isMerged)
        store.pause()
        #expect(!store.finalsLocked)
    }

    @Test("輪到韻母車：選了聲母車而且唸完才算，點錯重唸時先收起來")
    func finalsAreNextOnlyWhenTappable() async throws {
        let store = try makeStore(startRound: 1, pronunciation: HeldPronunciation())
        store.start()
        store.selectInitial()
        #expect(!store.finalsAreNext)
        store.pause()
        #expect(store.finalsAreNext)
        store.selectFinal(try #require(store.round.distractors.first))
        #expect(!store.finalsAreNext)
        store.pause()
        #expect(store.finalsAreNext)
    }

    @Test("還沒選聲母車時，不會輪到韻母車")
    func finalsAreNotNextBeforeInitial() async throws {
        let store = try makeStore()
        store.start()
        try await settle(store)
        #expect(!store.finalsAreNext)
    }

    @Test("點到干擾車的次數換成星星", arguments: [(0, 3), (1, 2), (3, 1)])
    func stars(misses: Int, stars: Int) async throws {
        let store = try makeStore()
        store.start()
        try await mergeRound(store)
        for _ in 0..<misses {
            store.selectInitial()
            try await settle(store)
            store.selectFinal(try #require(store.round.distractors.first))
        }
        for _ in 1..<store.roundCount { try await mergeRound(store) }
        #expect(store.phase == .celebrate)
        #expect(store.starsEarned == stars)
    }

    @Test("每題都先左、再點右上，拿不到 3 顆星")
    func alwaysTopIsNotPerfect() async throws {
        let store = try makeStore()
        store.start()
        while store.phase == .play {
            store.selectInitial()
            for car in store.finals where !store.isMerged {
                try await settle(store)
                store.selectFinal(car)
            }
            try await settle(store)
            store.advance()
        }
        #expect(store.starsEarned < 3)
    }

    @Test("換題後重新開始，車子和提示都清掉")
    func nextRoundResets() async throws {
        let store = try makeStore()
        store.start()
        try await mergeRound(store)
        #expect(store.roundIndex == 1)
        #expect(!store.initialSelected)
        #expect(!store.isMerged)
        #expect(store.feedback == nil)
    }
}

@MainActor
@Suite("一階與二階切換")
struct StageSwitchTests {
    private func withModel(_ body: @MainActor (AppModel, ProgressStore, RecordingPronunciation) async throws -> Void) async throws {
        let suite = "progress.merge.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let progress = ProgressStore(defaults: defaults, key: "progress.v1")
        let voice = RecordingPronunciation()
        let model = AppModel(progress: progress, speaker: ImmediateSpeaker(), pronunciation: voice)
        model.openStation("ep_06")
        try await body(model, progress, voice)
    }

    @Test("不必先玩一階；換階後第一句剛好唸一次，舊的一局遲來的暫停不會切斷")
    func switchingPlaysFirstPromptOnce() async throws {
        try await withModel { model, _, voice in
            #expect(model.canPlayMergeCars)
            let oldGame = try #require(model.gameStore)
            voice.events = []

            model.playMergeCars()
            let merge = try #require(model.mergeStore)
            #expect(model.gameStore == nil)
            merge.start()
            try await settle(merge)
            oldGame.pause()
            oldGame.resume()
            #expect(voice.plays == [.play(.syllable("syllable_ba1"))])
            #expect(voice.events.last == .play(.syllable("syllable_ba1")))

            voice.events = []
            model.playMergeCars()
            let again = try #require(model.mergeStore)
            #expect(again !== merge)
            try await settle(again)
            merge.pause()
            #expect(voice.events.last == .play(.syllable("syllable_ba1")))
            #expect(voice.plays.count == 1)

            voice.events = []
            model.returnToMap()
            #expect(model.mergeStore == nil)
            #expect(model.gameStore == nil)
            again.pause()
            again.resume()
            #expect(voice.plays.isEmpty)
        }
    }

    @Test("二階完成頁寫入一次進度，不影響一階")
    func persistsOnce() async throws {
        try await withModel { model, progress, _ in
            model.playMergeCars()
            let store = try #require(model.mergeStore)
            for _ in 0..<store.roundCount { try await mergeRound(store) }
            #expect(store.phase == .celebrate)
            model.persistCelebrationIfNeeded()
            model.persistCelebrationIfNeeded()
            model.returnToMap()
            #expect(progress.isCompleted("ep_06.merge_cars"))
            #expect(progress.stars(for: "ep_06.merge_cars") == 3)
            #expect(progress.item("ep_06.merge_cars").attempts == 1)
            #expect(!progress.isCompleted("ep_06.find_car"))
        }
    }

    @Test("二階玩到一半離開不算完成")
    func leavingEarlyDoesNotComplete() async throws {
        try await withModel { model, progress, _ in
            model.playMergeCars()
            try await mergeRound(try #require(model.mergeStore))
            model.returnToMap()
            #expect(!progress.isCompleted("ep_06.merge_cars"))
        }
    }
}
