import Foundation
import Observation
import SwiftUI

/// App 狀態：載入注音字典與每一站的小遊戲，管地圖和遊戲之間的切換；進度由 ProgressStore 存在本機。
@MainActor
@Observable
final class AppModel {
    private(set) var course: ZhuyinCourse?
    private(set) var episodes: EpisodeCatalog?
    private(set) var loadError: String?
    let progress: ProgressStore
    #if DEBUG
    private var unlockAll = false
    #endif
    var activeLevel: ZhuyinLevel?
    var activeLesson: ZhuyinLesson?
    var startActivity = 0
    var lessonStore: LessonStore?
    /// 一階與二階同時最多一個有值；都沒有就是在地圖上。
    var gameStore: GameStore?
    var mergeStore: MergeStore?
    let narrator: any LineSpeaker
    private(set) var pronunciation: (any PronunciationProvider)?
    /// 這次完成頁是否已寫入進度，避免按鈕離開時再寫一次。
    private var didPersistCelebration = false

    /// `speaker`、`pronunciation` 只給測試換成假的；沒給就用裝置端系統語音。
    init(progress: ProgressStore = ProgressStore(), speaker: (any LineSpeaker)? = nil,
         pronunciation injected: (any PronunciationProvider)? = nil) {
        self.progress = progress
        narrator = speaker ?? Narrator()
        do {
            let loaded = try ContentLoader.bundledCourse()
            course = loaded
            let loadedEpisodes = try ContentLoader.bundledEpisodes(catalog: loaded.catalog)
            episodes = loadedEpisodes
            pronunciation = injected ?? PronunciationFactory.make(catalog: loaded.catalog, words: loadedEpisodes.wordSpeech,
                                                                     syllables: loadedEpisodes.syllableSpeech)
            progress.refreshLevels(course: loaded)
            if loadedEpisodes.index.episodes.isEmpty { loadError = "找不到可以玩的站" }
        } catch {
            loadError = "\(error)"
        }
        #if DEBUG
        openFromLaunchArguments()
        #endif
    }

    #if DEBUG
    /// 驗證用啟動參數：`-resetProgress`、`-openEpisode`、`-openStage`、`-round`、`-completeOthers`。
    /// `-resetProgress` 只清進度，仍停在地圖；其他三個才會跳進某一站。
    /// `-openStage merge_cars` 直接開二階，`-round` 是該階的題號（0 起算）。
    /// `-completeOthers` 把要打開的那一階以外都標成完成，用來準備「差最後一步就全部玩完」。
    /// 舊的 `-openUnit`／`-openLesson`／`-beat`／`-unlockAll` 仍留在 Debug binary，但入口已改成車車流程。
    private func openFromLaunchArguments() {
        let arguments = ProcessInfo.processInfo.arguments
        if arguments.contains("-resetProgress") { progress.reset() }
        unlockAll = arguments.contains("-unlockAll")
        func value(_ name: String) -> String? {
            arguments.firstIndex(of: name).flatMap { arguments.indices.contains($0 + 1) ? arguments[$0 + 1] : nil }
        }
        func intValue(_ name: String) -> Int? {
            value(name).flatMap(Int.init)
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
        // 保留舊參數名稱，讓驗證 skill 仍能辨識 Debug build。
        _ = intValue("-openUnit")
        _ = intValue("-openLesson")
        _ = intValue("-beat")
        _ = unlockAll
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

    var levels: [ZhuyinLevel] { course?.levels ?? [] }

    /// 地圖上的站，照 `content/episodes/index.json` 的順序。
    var stations: [Station] {
        guard let course, let episodes else { return [] }
        return episodes.index.episodes.compactMap { episodes.episode(id: $0) }.enumerated().map { index, episode in
            Station(
                id: episode.episodeID,
                number: index + 1,
                glyphs: episode.findCar.rounds.filter { $0.prompt == .symbol }
                    .compactMap { course.catalog.symbol(id: $0.target)?.symbol },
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
    var nextStationID: String? {
        let ids = stations.map(\.id)
        guard let current = currentEpisodeID, let index = ids.firstIndex(of: current), index + 1 < ids.count else { return nil }
        return ids[index + 1]
    }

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
        guard let course, let episode = episodes?.episode(id: id) else { return }
        lessonStore = nil
        activeLesson = nil
        activeLevel = nil
        didPersistCelebration = false
        closeGames()
        gameStore = GameStore(
            episode: episode,
            catalog: course.catalog,
            pronunciation: pronunciation,
            speaker: narrator,
            startRound: startRound
        )
    }

    /// 這一集有沒有二階；沒有就不顯示「玩合體」。
    var canPlayMergeCars: Bool { (gameStore?.episode ?? mergeStore?.episode)?.mergeCars != nil }

    private func startMergeCars(episodeID: String? = nil, startRound: Int = 0) {
        guard let course, let id = episodeID ?? currentEpisodeID,
              let episode = episodes?.episode(id: id),
              let store = MergeStore(episode: episode, catalog: course.catalog, pronunciation: pronunciation,
                                     speaker: narrator, startRound: startRound) else { return }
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
            return
        }
        guard !didPersistCelebration,
              let course, let lesson = activeLesson, let store = lessonStore,
              store.phase == .celebrate else { return }
        progress.completeLesson(lesson, stars: store.starsEarned, course: course)
        didPersistCelebration = true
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

    func isPlayable(_ level: ZhuyinLevel) -> Bool {
        #if DEBUG
        if unlockAll { return true }
        #endif
        return progress.isLevelUnlocked(level)
    }

    func open(_ level: ZhuyinLevel) {
        guard isPlayable(level) else { return }
        activeLevel = level
        activeLesson = nil
        lessonStore = nil
        startActivity = 0
        progress.markPlayed(levelID: level.levelID)
    }

    func openLesson(_ lesson: ZhuyinLesson) {
        guard let course, let level = activeLevel else { return }
        activeLesson = lesson
        didPersistCelebration = false
        lessonStore = LessonStore(
            course: course,
            level: level,
            lesson: lesson,
            pronunciation: pronunciation,
            speaker: narrator,
            startActivity: startActivity
        )
    }

    func closeLesson() {
        persistCelebrationIfNeeded()
        activeLesson = nil
        lessonStore = nil
        startActivity = 0
        didPersistCelebration = false
    }

    func closeLevel() {
        persistCelebrationIfNeeded()
        activeLesson = nil
        lessonStore = nil
        activeLevel = nil
        startActivity = 0
        didPersistCelebration = false
    }

    func finishLesson() {
        closeLesson()
    }
}
