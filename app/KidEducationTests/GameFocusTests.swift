import Testing
@testable import KidEducation

@Suite("VoiceOver 焦點")
struct GameFocusTests {
    @Test("進場和換題後移到題目；同一題重聽或答錯不動")
    func promptOnlyAfterRoundChange() {
        #expect(GameFocus.afterSpeech(phase: .play, round: 0, handledRound: -1) == .prompt)
        #expect(GameFocus.afterSpeech(phase: .play, round: 1, handledRound: 0) == .prompt)
        #expect(GameFocus.afterSpeech(phase: .play, round: 1, handledRound: 1) == nil)
        // 再玩一次：從最後一題回到第 1 題。
        #expect(GameFocus.afterSpeech(phase: .play, round: 0, handledRound: 3) == .prompt)
    }

    @Test("合體後移到結果，換題後的第一次合體也一樣")
    func resultWhenMerged() {
        #expect(GameFocus.afterSpeech(phase: .play, round: 1, handledRound: 1, isMerged: true) == .result)
        #expect(GameFocus.afterSpeech(phase: .play, round: 1, handledRound: 0, isMerged: true) == .result)
    }

    @Test("完成頁一律移到標題")
    func celebrationWins() {
        #expect(GameFocus.afterSpeech(phase: .celebrate, round: 3, handledRound: 3) == .celebration)
        #expect(GameFocus.afterSpeech(phase: .celebrate, round: 3, handledRound: 3, isMerged: true) == .celebration)
    }
}
