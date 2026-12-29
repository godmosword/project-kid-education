import Foundation

/// VoiceOver 焦點要移到哪裡。一律等語音念完才移，兩個聲音才不會疊在一起。
enum GameFocus: Hashable {
    /// 換題後回到題目。
    case prompt
    /// 合體的結果。
    case result
    /// 完成頁的標題。
    case celebration

    /// `handledRound` 是焦點已經處理過的題號；同一題重聽或答錯重念時不搶焦點。
    static func afterSpeech(phase: GamePhase, round: Int, handledRound: Int, isMerged: Bool = false) -> GameFocus? {
        if phase == .celebrate { return .celebration }
        if isMerged { return .result }
        return round == handledRound ? nil : .prompt
    }
}
