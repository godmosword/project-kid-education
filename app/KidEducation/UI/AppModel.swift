import Foundation
import Observation
import SwiftUI

/// App 狀態：載入注音字典與每一站的小遊戲，管地圖和遊戲之間的切換；進度由 ProgressStore 存在本機。
@MainActor
@Observable
final class AppModel {
    private(set) var catalog: ZhuyinCatalog?
    private(set) var episodes: EpisodeCatalog?
    private(set) var loadError: String?
    let progress: ProgressStore
    let stickers: StickerStore
    /// 一階與二階同時最多一個有值；都沒有就是在地圖上。
    var gameStore: GameStore?
    var mergeStore: MergeStore?
    /// 「給大人」說明頁，只能從地圖打開。
    private(set) var showsParentGuide = false
    /// 貼紙簿，只能從地圖打開；沒有家長閘。
    private(set) var showsStickerBook = false
    let narrator: any LineSpeaker
    private(set) var pronunciation: (any PronunciationProvider)?
    /// 這次完成頁是否已寫入進度，避免按鈕離開時再寫一次。
    private var didPersistCelebration = false

    /// `speaker`、`pronunciation` 只給測試換成假的；沒給就用裝置端系統語音。
    init(progress: ProgressStore = ProgressStore(), speaker: (any LineSpeaker)? = nil,
         pronunciation injected: (any PronunciationProvider)? = nil,
         stickers: StickerStore = StickerStore()) {
        self.progress = progress
        self.stickers = stickers
        // 旁白和發音用同一種來源，才不會一半真人、一半系統語音。
        let voice = ChineseVoice(lookup: Self.voiceLookup)
        narrator = speaker ?? Narrator(files: PronunciationSettings.provider == .bundledAudio ? BundledAudioFiles() : nil,
                                       voice: voice)
        do {
            let loaded = try ContentLoader.bundledCatalog()
            catalog = loaded
            let loadedEpisodes = try ContentLoader.bundledEpisodes(catalog: loaded)
            episodes = loadedEpisodes
            pronunciation = injected ?? PronunciationFactory.make(catalog: loaded, words: loadedEpisodes.wordSpeech,
                                                                     syllables: loadedEpisodes.syllableSpeech, voice: voice)
            if loadedEpisodes.index.episodes.isEmpty { loadError = "找不到可以玩的站" }
        } catch {
            loadError = "\(error)"
        }
        #if DEBUG
        openFromLaunchArguments()
        #endif
    }

    /// 驗證用：`-noChineseVoice` 當成手機沒有中文語音，只在 Debug 生效。
    private static var voiceLookup: @MainActor () -> Bool {
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("-noChineseVoice") { return { false } }
        #endif
        return ChineseVoice.systemLookup
    }

    #if DEBUG
    /// 驗證用啟動參數：`-resetProgress`、`-openEpisode`、`-openStage`、`-round`、`-completeOthers`、`-collectStickers`。
    /// `-resetProgress` 清除進度與貼紙簿，仍停在地圖；其他參數才會跳進某一站或準備貼紙。
    /// `-collectStickers` 後面接待收集的貼紙 id（逗號分隔），只用來準備前置狀態。
    /// `-openStage merge_cars` 直接開二階，`-round` 是該階的題號（0 起算）。
    /// `-completeOthers` 把要打開的那一階以外都標成完成，用來準備「差最後一步就全部玩完」。
    /// 驗證 skill 用 `-openEpisode` 這個字串辨識 Debug build，改名要兩邊一起改。
    private func openFromLaunchArguments() {
        let arguments = ProcessInfo.processInfo.arguments
        if arguments.contains("-resetProgress") { resetLocalDataForDebug() }
        func value(_ name: String) -> String? {
            arguments.firstIndex(of: name).flatMap { arguments.indices.contains($0 + 1) ? arguments[$0 + 1] : nil }
        }
        func intValue(_ name: String) -> Int? {
            value(name).flatMap(Int.init)
        }
        if let raw = value("-collectStickers") {
            for stickerID in raw.split(separator: ",") {
                stickers.collect(String(stickerID))
            }
        }
        let episodeID = value("-openEpisode") ?? episodes?.index.episodes.first ?? "ep_06"
        let round = intValue("-round") ?? 0
        let opensMerge = value("-openStage") == "merge_cars"
        if arguments.contains("-completeOthers") {
            completeStages(except: "\(episodeID).\(opensMerge ? "merge_cars" : "find_car")")
        }
        if opensMerge {
            startMergeCars(episodeID: episodeID, startRound: round)
        } else if arguments.contains("-openEpisode") || arguments.contains("-round") {
            startFindCar(episodeID: episodeID, startRound: round)
        }
    }

    /// 測試用：同時清掉進度與貼紙簿。
    func resetLocalDataForDebug() {
        progress.reset()
        stickers.reset()
    }

    private func completeStages(except openID: String) {
        for station in stations {
            for stage in ["find_car", "merge_cars"] where stage == "find_car" || station.mergeCarsDone != nil {
                let id = "\(station.id).\(stage)"
                if id != openID { progress.completeStage(id, stars: 3) }
            }
        }
    }
    #endif

    /// 地圖上的站，照 `content/episodes/index.json` 的順序。
    var stations: [Station] {
        guard let catalog, let episodes else { return [] }
        return episodes.index.episodes.compactMap { episodes.episode(id: $0) }.enumerated().map { index, episode in
            Station(
                id: episode.episodeID,
                number: index + 1,
                glyphs: episode.findCar.rounds.filter { $0.prompt == .symbol }
                    .compactMap { catalog.symbol(id: $0.target)?.symbol },
                findCarDone: progress.isCompleted("\(episode.episodeID).find_car"),
                mergeCarsDone: episode.mergeCars == nil ? nil : progress.isCompleted("\(episode.episodeID).merge_cars")
            )
        }
    }

    /// 正在玩的那一站；在地圖上是 nil。
    private var currentEpisodeID: String? { gameStore?.episode.episodeID ?? mergeStore?.episode.episodeID }

    /// 正在玩的站名；在地圖上是空字串。
    var stationTitle: String {
        stations.first { $0.id == currentEpisodeID }.map { "第 \($0.number) 站" } ?? ""
    }

    /// 下一站；最後一站是 nil。
    var nextStationID: String? { currentEpisodeID.flatMap(stationID(after:)) }

    private func stationID(after id: String) -> String? {
        let ids = stations.map(\.id)
        guard let index = ids.firstIndex(of: id), index + 1 < ids.count else { return nil }
        return ids[index + 1]
    }

    /// 說明頁沒有語音，先停掉地圖正在唸的句子。
    func openParentGuide() {
        narrator.stop()
        showsStickerBook = false
        showsParentGuide = true
    }

    func closeParentGuide() { showsParentGuide = false }

    /// 貼紙簿沒有語音，先停掉地圖正在唸的句子。孩子可以直接打開，不必經過家長閘。
    func openStickerBook() {
        narrator.stop()
        showsParentGuide = false
        showsStickerBook = true
    }

    func closeStickerBook() { showsStickerBook = false }

    /// 點站牌：接到這站第一個還沒完成的玩法；都完成就從找注音開始。
    func openStation(_ id: String) {
        guard let station = stations.first(where: { $0.id == id }) else { return }
        if station.findCarDone, station.mergeCarsDone == false {
            startMergeCars(episodeID: id)
            mergeStore?.start()
        } else {
            startFindCar(episodeID: id)
            gameStore?.start()
        }
    }

    private func startFindCar(episodeID id: String, startRound: Int = 0) {
        guard let catalog, let episode = episodes?.episode(id: id) else { return }
        didPersistCelebration = false
        closeGames()
        gameStore = GameStore(
            episode: episode,
            catalog: catalog,
            pronunciation: pronunciation,
            speaker: narrator,
            startRound: startRound
        )
    }

    /// 這一集有沒有二階；沒有就不顯示「玩合體」。
    var canPlayMergeCars: Bool { (gameStore?.episode ?? mergeStore?.episode)?.mergeCars != nil }

    private func startMergeCars(episodeID: String? = nil, startRound: Int = 0) {
        guard let catalog, let id = episodeID ?? currentEpisodeID,
              let episode = episodes?.episode(id: id),
              let store = MergeStore(episode: episode, catalog: catalog, pronunciation: pronunciation,
                                     speaker: narrator, startRound: startRound,
                                     hasNextStation: stationID(after: id) != nil,
                                     stickers: stickers) else { return }
        didPersistCelebration = false
        closeGames()
        mergeStore = store
    }

    private func closeGames() {
        gameStore?.close()
        mergeStore?.close()
        gameStore = nil
        mergeStore = nil
    }

    /// 完成頁一出現就寫入進度。同一局這次只寫一次。
    func persistCelebrationIfNeeded() {
        if !didPersistCelebration, let store = mergeStore, store.phase == .celebrate {
            progress.completeStage(store.progressID, stars: store.starsEarned)
            didPersistCelebration = true
            return
        }
        if !didPersistCelebration, let store = gameStore, store.phase == .celebrate {
            progress.completeStage(store.progressID, stars: store.starsEarned)
            didPersistCelebration = true
        }
    }

    /// 長按 X，或最後一站完成後：回地圖。
    func returnToMap() {
        persistCelebrationIfNeeded()
        closeGames()
    }

    /// 二階完成頁的主按鈕：走到下一站，沒有下一站就回地圖。
    func goToNextStation() {
        persistCelebrationIfNeeded()
        if let next = nextStationID { openStation(next) } else { closeGames() }
    }

    /// 一階完成頁「再玩一次」。換新的一局時畫面可能是同一個，`onAppear` 不會再跑，
    /// 所以在這裡開始念第一題（`start()` 重複呼叫無妨）。
    /// 兩局共用語音，`startFindCar` 會先關掉舊的，新的第一句才不會被切斷。
    func replayFindCar() {
        persistCelebrationIfNeeded()
        guard let id = currentEpisodeID else { return }
        startFindCar(episodeID: id)
        gameStore?.start()
    }

    /// 進二階，或從二階完成頁再玩一次。
    func playMergeCars() {
        persistCelebrationIfNeeded()
        startMergeCars()
        mergeStore?.start()
    }
}
