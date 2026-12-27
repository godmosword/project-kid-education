import Foundation
import Observation

enum GamePhase: Equatable {
    case play
    case celebrate
}

/// 一局「聽聲音找注音」：聽題、點卡、答錯可重試，打完進完成頁。
/// `stageID` 維持 `find_car`，孩子原本的星星才會留著。
@MainActor
@Observable
final class GameStore {
    let episode: Episode
    let catalog: ZhuyinCatalog
    let stageID = "find_car"
    private(set) var roundIndex = 0
    private(set) var phase: GamePhase = .play
    private(set) var selected: String?
    private(set) var outcome: AnswerOutcome?
    private(set) var wrongAttempts = 0
    private(set) var feedback: String?
    /// 答錯後提示的正解選項。
    private(set) var hintOption: String?
    /// 每張卡被提示的次數；數字變了就輕晃一次。只增不減，換題時才不會多晃。
    private(set) var hintCounts: [String: Int] = [:]
    private(set) var isPlaying = false
    private(set) var inputLocked = false
    private(set) var starsEarned = 0

    private let pronunciation: (any PronunciationProvider)?
    private let speaker: any LineSpeaker
    private var playToken = 0
    private var started = false
    private var closed = false
    private var tapped = false

    init(episode: Episode, catalog: ZhuyinCatalog,
         pronunciation: (any PronunciationProvider)?, speaker: any LineSpeaker,
         startRound: Int = 0) {
        self.episode = episode
        self.catalog = catalog
        self.pronunciation = pronunciation
        self.speaker = speaker
        self.roundIndex = min(max(0, startRound), max(0, episode.findCar.rounds.count - 1))
    }

    var rounds: [FindCarRound] { episode.findCar.rounds }
    var roundCount: Int { rounds.count }
    var round: FindCarRound { rounds[roundIndex] }
    var progressID: String { "\(episode.episodeID).\(stageID)" }

    /// 作答畫面的「玩合體」只在第 1 題還沒點過車時出現，避免玩到一半誤觸。
    var isUntouched: Bool { phase == .play && roundIndex == 0 && !tapped }

    var canAdvance: Bool { phase == .play && outcome != nil }

    var promptText: String {
        switch round.prompt {
        case .word:
            return "聽一聽，找出\(episode.word(id: round.target)?.text ?? "車車")"
        case .initial:
            let glyph = catalog.symbol(id: episode.word(id: round.target)?.initial ?? "")?.symbol ?? ""
            return "聽一聽，\(round.spokenPrefix ?? "")\(glyph)"
        case .symbol:
            return needsVoice ? "找出\(glyph(of: round.target))" : "聽一聽，找注音"
        }
    }

    /// 這支手機唸不出題目的注音（沒有中文語音）。題目改用寫的，並請大人安裝語音。
    var needsVoice: Bool {
        round.prompt == .symbol && pronunciation?.canPlay(.symbol(round.target)) != true
    }

    /// 這一局學到的注音，照題目順序；不是找注音就是空的。
    var learnedGlyphs: [String] {
        rounds.filter { $0.prompt == .symbol }.map { glyph(of: $0.target) }
    }

    func glyph(of symbolID: String) -> String {
        catalog.symbol(id: symbolID)?.symbol ?? ""
    }

    /// 給 VoiceOver 唸的字，不直接唸注音字形。
    func spokenName(of symbolID: String) -> String {
        catalog.symbol(id: symbolID)?.ttsText ?? ""
    }

    var spokenPrompt: String {
        switch round.prompt {
        case .word:
            return episode.word(id: round.target)?.ttsText ?? ""
        case .initial:
            let spoken = catalog.symbol(id: episode.word(id: round.target)?.initial ?? "")?.ttsText ?? ""
            return "\(round.spokenPrefix ?? "")\(spoken)"
        case .symbol:
            return spokenName(of: round.target)
        }
    }

    /// 每一局只生效一次：進站或換局時由 `AppModel` 呼叫，用啟動參數打開時由畫面出現呼叫。
    func start() {
        guard !started, !closed else { return }
        started = true
        enterRound(playAudio: true)
    }

    /// 完成頁沒有題目，不重唸最後一題（和二階一樣）。
    func replay() {
        if phase == .play { playPrompt() }
    }

    func select(_ id: String) {
        guard phase == .play, outcome == nil, !inputLocked else { return }
        tapped = true
        selected = id
        if id == episode.answerOption(for: round) {
            outcome = .success(selected: id)
            hintOption = nil
            feedback = "答對了！"
            playFeedback(success: true)
        } else {
            wrongAttempts += 1
            hintOption = episode.answerOption(for: round)
            if let hintOption { hintCounts[hintOption, default: 0] += 1 }
            feedback = "再試一次"
            playRetry()
        }
    }

    func advance() {
        guard canAdvance else { return }
        if roundIndex + 1 < rounds.count {
            roundIndex += 1
            enterRound(playAudio: true)
        } else {
            finish()
        }
    }

    /// 換到別的局：停語音一次，之後這局不再碰共用的語音。舊畫面可能比新畫面晚消失。
    func close() {
        pause()
        closed = true
    }

    func pause() {
        guard !closed else { return }
        playToken += 1
        pronunciation?.stop()
        speaker.stop()
        isPlaying = false
        inputLocked = false
    }

    func resume() {
        if !closed, phase != .celebrate { playPrompt() }
    }

    private func enterRound(playAudio: Bool) {
        selected = nil
        outcome = nil
        feedback = nil
        hintOption = nil
        phase = .play
        if playAudio { playPrompt() }
    }

    private func finish() {
        phase = .celebrate
        starsEarned = ProgressStars.award(wrongAttempts: wrongAttempts)
        feedback = "這一局完成了"
        playSpoken("這一局完成了，你真棒")
    }

    private func playPrompt() {
        playToken += 1
        let token = playToken
        speaker.stop()
        pronunciation?.stop()
        isPlaying = true
        inputLocked = true
        Task {
            guard token == playToken else { return }
            await speakPrompt()
            guard token == playToken else { return }
            isPlaying = false
            inputLocked = false
        }
    }

    /// 首播與答錯重唸走同一個發音來源，之後換預錄音才不會變成兩種聲音。
    private func speakPrompt() async {
        switch round.prompt {
        case .symbol:
            await pronunciation?.play(.symbol(round.target))
        case .word:
            await pronunciation?.play(.word(episode.word(id: round.target)?.audioKey ?? ""))
        case .initial:
            await speaker.speak([SpeechLine(text: spokenPrompt, role: .pronunciation)], userInitiated: true) { _ in }
        }
    }

    private func playFeedback(success: Bool) {
        playSpoken(success ? "答對了" : "再試一次")
    }

    private func playRetry() {
        playToken += 1
        let token = playToken
        pronunciation?.stop()
        speaker.stop()
        isPlaying = true
        inputLocked = true
        Task {
            guard token == playToken else { return }
            await speaker.speak([SpeechLine(text: "再試一次", role: .narrator)], userInitiated: false) { _ in }
            guard token == playToken else { return }
            await speakPrompt()
            guard token == playToken else { return }
            isPlaying = false
            inputLocked = false
        }
    }

    private func playSpoken(_ text: String) {
        playToken += 1
        let token = playToken
        pronunciation?.stop()
        speaker.stop()
        isPlaying = true
        inputLocked = true
        Task {
            guard token == playToken else { return }
            await speaker.speak([SpeechLine(text: text, role: .narrator)], userInitiated: false) { _ in }
            guard token == playToken else { return }
            isPlaying = false
            inputLocked = false
        }
    }
}
