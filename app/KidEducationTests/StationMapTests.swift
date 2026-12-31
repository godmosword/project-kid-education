import Foundation
import Testing
@testable import KidEducation

@MainActor
@Suite("冒險島地圖")
struct StationMapTests {
    private func withModel(_ body: @MainActor (AppModel, ProgressStore) throws -> Void) throws {
        let suite = "progress.map.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let progress = ProgressStore(defaults: defaults, key: "progress.v1")
        try body(AppModel(progress: progress, speaker: ImmediateSpeaker(), pronunciation: RecordingPronunciation()), progress)
    }

    @Test("打開 App 停在地圖，站牌寫這站的四個注音")
    func startsOnMap() throws {
        try withModel { model, _ in
            #expect(model.loadError == nil)
            #expect(model.gameStore == nil)
            #expect(model.mergeStore == nil)
            #expect(!model.showsStickerBook)
            #expect(!model.showsParentGuide)
            let first = try #require(model.stations.first)
            #expect(first.id == "ep_06")
            #expect(first.number == 1)
            #expect(first.glyphs == ["ㄅ", "ㄏ", "ㄔ", "ㄉ"])
            #expect(!first.isDone)
            #expect(model.stations.map { $0.glyphs.joined() } == [
                "ㄅㄏㄔㄉ", "ㄚㄜㄧㄨ", "ㄇㄊㄍㄕ", "ㄆㄠㄎㄞ", "ㄈㄟㄌㄢ",
                "ㄐㄡㄋㄝ", "ㄑㄤㄒㄣ", "ㄓㄛㄗㄥ", "ㄖㄩㄘㄑ", "ㄙㄦㄓㄢ",
            ])
        }
    }

    @Test("點站牌接到第一個還沒完成的玩法，都完成就從找注音開始")
    func opensFirstUnfinishedStage() throws {
        try withModel { model, progress in
            model.openStation("ep_06")
            #expect(model.gameStore != nil)
            model.returnToMap()

            progress.completeStage("ep_06.find_car", stars: 2)
            model.openStation("ep_06")
            #expect(model.mergeStore != nil)
            #expect(model.gameStore == nil)
            model.returnToMap()

            progress.completeStage("ep_06.merge_cars", stars: 3)
            #expect(model.stations.first?.isDone == true)
            model.openStation("ep_06")
            #expect(model.gameStore != nil)
            #expect(model.mergeStore == nil)
        }
    }

    @Test("下一站依內容順序走，最後一站回地圖")
    func nextStationFollowsOrder() throws {
        try withModel { model, _ in
            let ids = model.stations.map(\.id)
            #expect(ids.count == 10)
            for (index, id) in ids.enumerated() {
                model.openStation(id)
                #expect(model.stationTitle == "第 \(index + 1) 站")
                #expect(model.nextStationID == (index + 1 < ids.count ? ids[index + 1] : nil))
                model.goToNextStation()
                #expect(model.gameStore?.episode.episodeID == (index + 1 < ids.count ? ids[index + 1] : nil))
            }
            #expect(model.mergeStore == nil)
        }
    }

    @Test("不存在的站不會離開地圖")
    func unknownStationStaysOnMap() throws {
        try withModel { model, _ in
            model.openStation("ep_99")
            #expect(model.gameStore == nil)
            #expect(model.loadError == nil)
        }
    }

    @Test("VoiceOver 唸完成狀態，不唸注音字形")
    func spokenLabel() {
        let station = Station(id: "x", number: 2, glyphs: ["ㄚ"], findCarDone: true, mergeCarsDone: false)
        #expect(station.spokenLabel == "第 2 站，找注音已完成，合體還沒玩")
        #expect(!station.isDone)
        #expect(Station(id: "y", number: 3, glyphs: [], findCarDone: true, mergeCarsDone: nil).isDone)
    }
}
