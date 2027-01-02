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
    /// 第 1 題要先念玩法。念完才清掉：念到一半進背景，回來會從玩法重新開始。
    private var introPending = false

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

    /// 現在要框起來、加手指的卡。還在唸時卡片不能點，先收起來，唸完才出現（和二階一樣）。
    var visibleHint: String? { inputLocked ? nil : hintOption }

    var canAdvance: Bool { phase == .play && outcome != nil }

    var promptText: String {
        switch round.prompt {
        case .word:
            return "聽一聽，找出\(episode.word(id: round.target)?.text ?? "車車")"
        case .initial:
            let glyph = catalog.symbol(id: episode.word(id: round.target)?.initial ?? "")?.symbol ?? ""
            return "聽一聽，\(round.spokenPrefix ?? "")\(glyph)"
        case .symbol:
            return needsVoice ? "找出\(glyph(of: round.target))" : GuideLine.findIntro.text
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
        introPending = roundIndex == 0 && round.prompt == .symbol
        enterRound()
    }

    /// 完成頁沒有題目，不重唸最後一題（和二階一樣）。玩法還在唸時也不理：每按一次就從頭唸，卡片會一直不能點。
    func replay() {
        if phase == .play, !(introPending && isPlaying) { playPrompt() }
    }

    func select(_ id: String) {
        guard phase == .play, outcome == nil, !inputLocked else { return }
        tapped = true
        selected = id
        if id == episode.answerOption(for: round) {
            outcome = .success(selected: id)
            hintOption = nil
            feedback = "答對了！"
            perform { [weak self] _ in await self?.speaker.say(.correct) }
        } else {
            wrongAttempts += 1
            hintOption = episode.answerOption(for: round)
            if let hintOption { hintCounts[hintOption, default: 0] += 1 }
            feedback = GuideLine.tryAgain.text
            perform { [weak self] token in
                await self?.speaker.say(.tryAgain)
                guard token == self?.playToken else { return }
                await self?.speakTarget()
            }
        }
    }

    func advance() {
        guard canAdvance else { return }
        if roundIndex + 1 < rounds.count {
            roundIndex += 1
            enterRound()
        } else {
            finish()
        }
    }

    /// 短按 X：念「按住不放」。打斷了題目或完成頁的下一步就接著重念，孩子才知道要做什麼。
    func sayExitHint() {
        let interrupted = isPlaying && (phase == .celebrate || outcome == nil)
        perform { [weak self] token in
            await self?.speaker.say(.holdToExit, userInitiated: true)
            guard interrupted, let self, token == playToken else { return }
            if phase == .celebrate { await speaker.say(nextStep) } else { await speakPrompt(token) }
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

    private func enterRound() {
        selected = nil
        outcome = nil
        feedback = nil
        hintOption = nil
        phase = .play
        playPrompt()
    }

    private func finish() {
        phase = .celebrate
        starsEarned = ProgressStars.award(wrongAttempts: wrongAttempts)
        feedback = "這一局完成了"
        perform { [weak self, nextStep] _ in await self?.speaker.say(.gameDone, nextStep) }
    }

    /// 完成頁的主按鈕；這一集沒有合體時只有「再玩一次」。
    private var nextStep: GuideLine { episode.mergeCars == nil ? .nextAgain : .nextMerge }

    private func playPrompt() {
        perform { [weak self] token in await self?.speakPrompt(token) }
    }

    private func speakPrompt(_ token: Int) async {
        if introPending {
            await speaker.say(.findIntro)
            guard token == playToken else { return }
            introPending = false
        }
        await speakTarget()
    }

    /// 首播與答錯重唸走同一個發音來源，之後換預錄音才不會變成兩種聲音。
    private func speakTarget() async {
        switch round.prompt {
        case .symbol:
            await pronunciation?.play(.symbol(round.target))
        case .word:
            await pronunciation?.play(.word(episode.word(id: round.target)?.audioKey ?? ""))
        case .initial:
            await speaker.speak([SpeechLine(text: spokenPrompt, role: .pronunciation)], userInitiated: true) { _ in }
        }
    }

    /// 先停掉前一段再開始，念完才收作答；被後來的聲音或暫停取代時，不再改狀態。
    private func perform(_ work: @escaping @MainActor (Int) async -> Void) {
        guard !closed else { return }
        playToken += 1
        let token = playToken
        pronunciation?.stop()
        speaker.stop()
        isPlaying = true
        inputLocked = true
        Task {
            guard token == playToken else { return }
            await work(token)
            guard token == playToken else { return }
            isPlaying = false
            inputLocked = false
        }
    }
}
