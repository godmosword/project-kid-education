import Foundation
import Observation

/// 一局「注音合體」：聽音節，先點聲母、再點韻母。
@MainActor
@Observable
final class MergeStore {
    let episode: Episode
    let catalog: ZhuyinCatalog
    let stageID = "merge_cars"
    let rounds: [MergeRound]
    /// 完成頁的主按鈕是「下一站」還是「回地圖」。
    let hasNextStation: Bool
    private(set) var roundIndex = 0
    private(set) var phase: GamePhase = .play
    private(set) var initialSelected = false
    private(set) var isMerged = false
    /// 只計點到干擾車的次數；順序點反只提示，不扣星。
    private(set) var wrongAttempts = 0
    private(set) var feedback: String?
    private(set) var isPlaying = false
    private(set) var starsEarned = 0
    /// 每張卡輕晃的次數；數字變了畫面就晃一次。
    private(set) var wobbles: [String: Int] = [:]

    private let pronunciation: (any PronunciationProvider)?
    private let speaker: any LineSpeaker
    private let stickers: StickerStore?
    private var playToken = 0
    private var started = false
    private var closed = false
    /// 第 1 題要先念玩法。念完才清掉：念到一半進背景，回來會從玩法重新開始。
    private var introPending = false

    /// 這一集沒有二階內容時回傳 nil。
    init?(episode: Episode, catalog: ZhuyinCatalog,
          pronunciation: (any PronunciationProvider)?, speaker: any LineSpeaker,
          startRound: Int = 0, hasNextStation: Bool = false, stickers: StickerStore? = nil) {
        guard let rounds = episode.mergeCars?.rounds, !rounds.isEmpty else { return nil }
        self.episode = episode
        self.catalog = catalog
        self.rounds = rounds
        self.pronunciation = pronunciation
        self.speaker = speaker
        self.hasNextStation = hasNextStation
        self.stickers = stickers
        roundIndex = min(max(0, startRound), rounds.count - 1)
    }

    var roundCount: Int { rounds.count }
    var round: MergeRound { rounds[roundIndex] }
    var progressID: String { "\(episode.episodeID).\(stageID)" }
    var syllable: EpisodeSyllable? { episode.syllable(id: round.syllable) }
    var word: EpisodeWord? { round.word.flatMap { episode.word(id: $0) } }
    /// 這題對應的貼紙資料；沒有例詞就是 nil。
    var summonEntry: SummonEntry? {
        SummonCatalog.entry(for: round, in: episode)
    }

    /// 這題可以演出並收集的貼紙；沒有詞或圖未入庫就是 nil。
    var summonStickerID: String? {
        SummonCatalog.availableSticker(for: round, in: episode)
    }
    var promptText: String { GuideLine.mergeIntro.text }
    /// 合體結果給 VoiceOver 唸的句子；這題有詞就接著唸詞，有入庫貼紙再唸「變出○○」。
    var resultLabel: String {
        let merged = "合起來，\(syllable?.ttsText ?? "")"
        guard let word else { return merged }
        let base = "\(merged)。\(word.text)"
        guard summonStickerID != nil else { return base }
        return "\(base)。變出\(word.text)"
    }

    /// 右邊的車由上到下。正解的位置每題輪流換，不能每次都點同一個位置。
    var finals: [String] {
        roundIndex.isMultiple(of: 2) ? [round.finalCar] + round.distractors : round.distractors + [round.finalCar]
    }

    var canAdvance: Bool { phase == .play && isMerged }
    /// 語音還在唸時先不收韻母車，免得孩子沒聽完就猜。聲母車不是作答，隨時可以選。
    var finalsLocked: Bool { isPlaying }
    /// 右邊的卡真的可以點時，才標「輪到我」。
    var finalsAreNext: Bool { initialSelected && !finalsLocked }

    func glyph(of car: String) -> String {
        catalog.symbol(id: car)?.symbol ?? catalog.compound(id: car)?.text ?? ""
    }

    /// 給 VoiceOver 唸的字，不直接唸注音字形。
    func spokenName(of car: String) -> String {
        catalog.symbol(id: car)?.ttsText ?? catalog.compound(id: car)?.ttsText ?? ""
    }

    func start() {
        guard !started, !closed else { return }
        started = true
        introPending = roundIndex == 0
        enterRound()
    }

    /// 玩法還在唸時不理：每按一次就從頭唸，右邊的卡會一直不能點。
    func replay() {
        if phase == .play, !(introPending && isPlaying) { playSyllable() }
    }

    func selectInitial() {
        guard phase == .play, !isMerged, !initialSelected else { return }
        initialSelected = true
        feedback = nil
    }

    func selectFinal(_ car: String) {
        guard phase == .play, !isMerged, !finalsLocked, finals.contains(car) else { return }
        guard initialSelected else {
            feedback = GuideLine.leftFirst.text
            wobbles[round.initialCar, default: 0] += 1
            perform { [weak self] _ in await self?.speaker.say(.leftFirst) }
            return
        }
        if car == round.finalCar {
            isMerged = true
            feedback = "碰！"
            collectSummonIfNeeded()
            playSyllable()
        } else {
            wrongAttempts += 1
            feedback = GuideLine.tryAgain.text
            wobbles[car, default: 0] += 1
            perform { [weak self] token in
                await self?.speaker.say(.tryAgain)
                guard token == self?.playToken else { return }
                await self?.speakSyllable()
            }
        }
    }

    func advance() {
        guard canAdvance else { return }
        if roundIndex + 1 < rounds.count {
            roundIndex += 1
            enterRound()
        } else {
            phase = .celebrate
            starsEarned = ProgressStars.award(wrongAttempts: wrongAttempts)
            perform { [weak self, nextStep] _ in await self?.speaker.say(.gameDone, nextStep) }
        }
    }

    /// 短按 X：念「按住不放」。打斷了題目或完成頁的下一步就接著重念，孩子才知道要做什麼。
    func sayExitHint() {
        let interrupted = isPlaying && (phase == .celebrate || !isMerged)
        perform { [weak self] token in
            await self?.speaker.say(.holdToExit, userInitiated: true)
            guard interrupted, let self, token == playToken else { return }
            if phase == .celebrate { await speaker.say(nextStep) } else { await speakPrompt(token) }
        }
    }

    /// 完成頁的主按鈕。
    private var nextStep: GuideLine { hasNextStation ? .nextStation : .nextMap }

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
    }

    func resume() {
        if !closed, phase != .celebrate { playSyllable() }
    }

    /// 合體成功當下就收集，孩子提早按下一步或離開也不會漏收。同一張只收一次。
    private func collectSummonIfNeeded() {
        guard let stickerID = summonStickerID else { return }
        stickers?.collect(stickerID)
    }

    private func enterRound() {
        initialSelected = false
        isMerged = false
        feedback = nil
        wobbles = [:]
        playSyllable()
    }

    private func playSyllable() {
        perform { [weak self] token in await self?.speakPrompt(token) }
    }

    private func speakPrompt(_ token: Int) async {
        if introPending {
            await speaker.say(.mergeIntro)
            guard token == playToken else { return }
            introPending = false
        }
        await speakSyllable()
    }

    private func speakSyllable() async {
        guard let syllable else { return }
        await pronunciation?.play(.syllable(syllable.audioKey))
    }

    /// 先停掉前一段再開始；被後來的聲音或暫停取代時，不再改狀態。
    private func perform(_ work: @escaping @MainActor (Int) async -> Void) {
        guard !closed else { return }
        playToken += 1
        let token = playToken
        speaker.stop()
        pronunciation?.stop()
        isPlaying = true
        Task {
            guard token == playToken else { return }
            await work(token)
            guard token == playToken else { return }
            isPlaying = false
        }
    }
}
