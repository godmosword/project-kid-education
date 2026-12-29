import XCTest

/// GitHub 代跑試玩（`.github/workflows/playthrough.yml`）用的流程：從地圖走進一站，把找注音和合體都打完。
/// 題目直接讀 `content/episodes/`，換題目不用改這裡。路徑和截圖資料夾由 workflow 用環境變數傳入；沒設定就略過。
@MainActor
private enum Tour {
    struct Round: Decodable {
        let target: String
    }

    struct Merge: Decodable {
        let initialCar: String
        let finalCar: String
        let distractors: [String]?
    }

    struct Episode: Decodable {
        struct Stages: Decodable {
            struct FindCar: Decodable { let rounds: [Round] }
            struct MergeCars: Decodable { let rounds: [Merge] }
            let findCar: FindCar
            let mergeCars: MergeCars
        }

        let stages: Stages
    }

    static func setting(_ name: String) throws -> String {
        guard let value = ProcessInfo.processInfo.environment[name], !value.isEmpty else {
            throw XCTSkip("沒有設定 \(name)，只在 GitHub 代跑試玩時執行")
        }
        return value
    }

    static func episode(_ id: String) throws -> Episode {
        // 第 1 站的檔名是 ep-06.json，其他是 st-02.json 這樣。
        let file = id.replacingOccurrences(of: "_", with: "-") + ".json"
        let url = URL(fileURLWithPath: try setting("KIDEDUCATION_EPISODES"), isDirectory: true).appendingPathComponent(file)
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return try decoder.decode(Episode.self, from: Data(contentsOf: url))
    }

    /// 存一張有名字的截圖。
    static func shoot(_ name: String) throws {
        let folder = URL(fileURLWithPath: try setting("KIDEDUCATION_SHOTS"), isDirectory: true)
        try XCUIScreen.main.screenshot().pngRepresentation.write(to: folder.appendingPathComponent("\(name).png"))
    }

    /// 等動畫停下來再截圖；只影響截圖好不好看，不當作通過的依據。
    static func settle() { Thread.sleep(forTimeInterval: 1) }
}

/// 從地圖點進 `KIDEDUCATION_STATION` 這一站，打完找注音和合體，再按完成頁的主按鈕離開。
final class TourStation: FlowTestCase {
    @MainActor
    func testFlow() throws {
        let id = try Tour.setting("KIDEDUCATION_STATION")
        let episode = try Tour.episode(id)
        let app = Flow.launch()
        Flow.waitHittable(Flow.element(app, "station.ep_06"))

        let findCar = episode.stages.findCar.rounds
        let first = try XCTUnwrap(findCar.first)
        let sign = Flow.element(app, "station.\(id)")
        Flow.scroll(app, to: sign)
        Tour.settle()
        try Tour.shoot("\(id)-1-map")
        Frames.tap(sign, until: "進入 \(id)") { Flow.element(app, "option.\(first.target)").exists }
        Tour.settle()
        try Tour.shoot("\(id)-2-find")
        for round in findCar {
            Frames.tap(Flow.element(app, "option.\(round.target)"), until: "答對 \(round.target)") {
                Flow.element(app, "unit.next").exists
            }
            Frames.tap(Flow.element(app, "unit.next"))
        }
        Frames.until("找注音完成頁") { Flow.element(app, "game.playAgain").exists }
        Tour.settle()
        try Tour.shoot("\(id)-3-find-done")

        let merges = episode.stages.mergeCars.rounds
        let firstMerge = try XCTUnwrap(merges.first)
        Frames.tap(Flow.element(app, "game.toMerge"), until: "進入合體") {
            Flow.element(app, "merge.initial.\(firstMerge.initialCar)").exists
        }
        for (index, round) in merges.enumerated() {
            let head = Flow.element(app, "merge.initial.\(round.initialCar)")
            // 有干擾卡的題目才看得出排版擠不擠，所以每題都截。
            Flow.waitHittable(head)
            Tour.settle()
            try Tour.shoot("\(id)-4-merge-\(index + 1)a")
            Frames.tap(head, until: "選了左邊的 \(round.initialCar)") { head.isSelected }
            Frames.tap(Flow.element(app, "merge.final.\(round.finalCar)"), until: "合體 \(round.finalCar)") {
                Flow.element(app, "merge.result").exists
            }
            Tour.settle()
            try Tour.shoot("\(id)-4-merge-\(index + 1)b")
            Frames.tap(Flow.element(app, "unit.next"))
        }
        Frames.until("合體完成頁") { Flow.element(app, "merge.playAgain").exists }
        Tour.settle()
        try Tour.shoot("\(id)-5-merge-done")
        Frames.tap(Flow.element(app, "merge.next"), until: "離開這一站") {
            // 下一站的找注音，或最後一站回到地圖。
            Flow.element(app, "findcar.home").exists || Flow.element(app, "stationmap.title").exists
        }
        Tour.settle()
    }
}

/// 從主畫面點 App 圖示打開地圖，再看完「給大人」說明頁，回到地圖。
final class TourIconAndParentGuide: FlowTestCase {
    @MainActor
    func testFlow() throws {
        let app = Flow.launch()
        Flow.waitHittable(Flow.element(app, "parent.open"))
        app.terminate()
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        XCUIDevice.shared.press(.home)
        let icon = springboard.icons["ㄅㄆㄇ冒險島"].firstMatch
        for _ in 0..<4 where !Flow.hittable(icon) {
            springboard.swipeLeft()
            Tour.settle()
        }
        Flow.waitHittable(icon)
        Tour.settle()
        try Tour.shoot("icon-home-screen")
        icon.tap()

        let open = Flow.element(app, "parent.open")
        Flow.waitHittable(open)
        Tour.settle()
        try Tour.shoot("map-cold-launch")
        Frames.tap(open, until: "看到說明頁") { Flow.element(app, "parent.home").exists }
        Tour.settle()
        try Tour.shoot("parent-guide-1")
        let privacy = app.staticTexts["隱私權政策"]
        for page in 2...12 where !Flow.hittable(privacy) {
            app.swipeUp(velocity: .slow)
            Tour.settle()
            try Tour.shoot(String(format: "parent-guide-%d", page))
        }
        XCTAssertTrue(Flow.hittable(privacy), "捲到底還是看不到隱私權政策")
        for page in 1...4 {
            app.swipeUp(velocity: .slow)
            Tour.settle()
            try Tour.shoot("parent-guide-privacy-\(page)")
        }
        Frames.tap(Flow.element(app, "parent.close"), until: "回到地圖") { Flow.element(app, "station.ep_06").exists }
        Tour.settle()
    }
}
