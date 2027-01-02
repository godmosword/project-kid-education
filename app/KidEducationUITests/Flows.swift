import XCTest

/// 冷啟動看到地圖，點第 1 站進入聽聲音找注音。
final class FlowFindCarLaunch: FlowTestCase {
    @MainActor
    func testFlow() {
        let app = Flow.launch()
        Flow.waitHittable(Flow.element(app, "station.ep_06"))
        Frames.begin()
        Flow.openFirstStation(app)
        Frames.until("看到注音卡") { Flow.element(app, "option.sym_b").exists }
        Frames.end()
    }
}

/// 點錯有溫和回饋，再點對可以前進。
final class FlowFindCarWrongThenRight: FlowTestCase {
    @MainActor
    func testFlow() {
        let app = Flow.launch(round: 0)
        let play = Flow.element(app, "listen.play")
        Flow.waitHittable(play)
        Frames.begin()
        Frames.tap(Flow.element(app, "option.sym_h"), until: "看到再試一次") {
            Flow.element(app, "feedback").exists
        }
        // 手指唸完才出現；多截一格，影片裡才有沒畫橘框的提示畫面。
        Frames.until("唸完後正解出現手指") {
            Flow.element(app, "option.sym_b").value as? String == "點這個"
        }
        Frames.snap()
        Frames.tap(Flow.element(app, "option.sym_b"), until: "看到下一步") {
            Flow.element(app, "unit.next").exists
        }
        Frames.end()
    }
}

/// 從地圖進第 1 站，在一階第 1 題按「玩合體」，合起第一題。
final class FlowMergeCarsFromFindCar: FlowTestCase {
    @MainActor
    func testFlow() {
        let app = Flow.launch()
        Flow.waitHittable(Flow.element(app, "station.ep_06"))
        Frames.begin()
        Flow.openFirstStation(app)
        Frames.tap(Flow.element(app, "game.toMerge"), until: "進入合體") {
            Flow.element(app, "merge.initial.sym_b").exists
        }
        MergeFlow.merge(app, initial: "sym_b", final: "sym_a")
        XCTAssertTrue(Flow.element(app, "merge.result").label.contains("巴士"), "VoiceOver 要唸出合體後的詞")
        XCTAssertTrue(Flow.element(app, "merge.result").label.contains("變出巴士"), "VoiceOver 要唸出召喚到的詞")
        XCTAssertTrue(Flow.element(app, "merge.summon").exists, "合體成功後要出現貼紙")
        Frames.end()
    }
}

/// 第 1 站合體成功後召喚巴士，下一步立刻可按，再進入下一題。
final class FlowMergeSummon: FlowTestCase {
    @MainActor
    func testFlow() {
        let app = Flow.launch()
        Flow.waitHittable(Flow.element(app, "station.ep_06"))
        Frames.begin()
        Flow.openFirstStation(app)
        Frames.tap(Flow.element(app, "game.toMerge"), until: "進入合體") {
            Flow.element(app, "merge.initial.sym_b").exists
        }
        MergeFlow.merge(app, initial: "sym_b", final: "sym_a")
        Frames.until("看到召喚貼紙") { Flow.element(app, "merge.summon").exists }
        XCTAssertTrue(Flow.element(app, "merge.result").label.contains("變出巴士"))
        let next = Flow.element(app, "unit.next")
        XCTAssertTrue(Flow.hittable(next), "下一步要立刻可以按，不必等演出結束")
        Frames.tap(next, until: "進入下一題") { Flow.element(app, "merge.initial.sym_ch").exists }
        Frames.end()
    }
}

/// 第 1 站第 2 題ㄔㄜ沒有例詞，合體後不出現貼紙。
final class FlowMergeSummonChe: FlowTestCase {
    @MainActor
    func testFlow() {
        let app = Flow.launch(stage: "merge_cars", round: 1)
        Flow.waitHittable(Flow.element(app, "merge.initial.sym_ch"))
        Frames.begin()
        MergeFlow.merge(app, initial: "sym_ch", final: "sym_e")
        XCTAssertEqual(Flow.element(app, "merge.result").label, "合起來，車")
        XCTAssertFalse(Flow.element(app, "merge.summon").exists, "ㄔㄜ不該召喚貼紙")
        XCTAssertTrue(Flow.hittable(Flow.element(app, "unit.next")))
        Frames.end()
    }
}

/// 減少動態效果時仍看得到貼紙，下一步立刻可按。
final class FlowMergeSummonReduceMotion: FlowTestCase {
    @MainActor
    func testFlow() {
        let app = Flow.launch(stage: "merge_cars", reduceMotion: true)
        Flow.waitHittable(Flow.element(app, "merge.initial.sym_b"))
        Frames.begin()
        MergeFlow.merge(app, initial: "sym_b", final: "sym_a")
        Frames.until("看到召喚貼紙") { Flow.element(app, "merge.summon").exists }
        XCTAssertTrue(Flow.element(app, "merge.result").label.contains("變出巴士"))
        XCTAssertTrue(Flow.hittable(Flow.element(app, "unit.next")))
        Frames.end()
    }
}

/// 從第 2 題開始：先點韻母車只提示順序；點干擾車「再試一次」；再點對就合體。
final class FlowMergeCarsWrongThenRight: FlowTestCase {
    @MainActor
    func testFlow() {
        let app = Flow.launch(stage: "merge_cars", round: 1)
        let head = Flow.element(app, "merge.initial.sym_ch")
        Flow.waitHittable(head)
        // 題目換成回饋時卡片不能上下跳；大字級的題目是兩行，回饋只有一行。
        let top = head.frame.minY
        Frames.begin()
        Frames.tap(Flow.element(app, "merge.final.sym_e"), until: "看到先點左邊這張") {
            MergeFlow.feedback(app, is: "先點左邊這張")
        }
        XCTAssertEqual(head.frame.minY, top, accuracy: 0.5, "順序點反後卡片移動了")
        Frames.tap(head, until: "聲母車已選") { head.isSelected }
        XCTAssertEqual(head.frame.minY, top, accuracy: 0.5, "選了聲母後卡片移動了")
        Frames.tap(Flow.element(app, "merge.final.sym_a"), until: "看到再試一次") {
            // 模擬器沒有中文語音時，後面會多寫要找的注音。
            MergeFlow.feedback(app, is: "再試一次") || MergeFlow.feedback(app, is: "再試一次，找鵝")
        }
        XCTAssertEqual(head.frame.minY, top, accuracy: 0.5, "點錯後卡片移動了")
        Frames.tap(Flow.element(app, "merge.final.sym_e"), until: "合體") { Flow.element(app, "merge.result").exists }
        Frames.end()
    }
}

/// 手機沒有中文語音：從第 1 站進合體，第 1、2 題都寫出題目；點錯寫出要找的注音，再點對。
final class FlowMergeCarsNoVoice: FlowTestCase {
    @MainActor
    func testFlow() {
        let app = Flow.launch(noChineseVoice: true)
        Flow.waitHittable(Flow.element(app, "station.ep_06"))
        Frames.begin()
        Flow.openFirstStation(app)
        Frames.tap(Flow.element(app, "game.toMerge"), until: "第 1 題寫出題目") {
            MergeFlow.prompt(app, is: "把玻和阿合起來")
        }
        XCTAssertTrue(Flow.element(app, "voice.hint").exists, "要請大人安裝語音")
        XCTAssertFalse(Flow.element(app, "listen.play").exists, "沒有語音時不顯示大喇叭")
        MergeFlow.merge(app, initial: "sym_b", final: "sym_a")
        XCTAssertFalse(Flow.element(app, "voice.hint").exists, "合體後不顯示提示")
        Frames.tap(Flow.element(app, "unit.next"), until: "第 2 題寫出題目") {
            MergeFlow.prompt(app, is: "把吃和鵝合起來")
        }
        let head = Flow.element(app, "merge.initial.sym_ch")
        Frames.tap(head, until: "聲母車已選") { head.isSelected }
        // 兩張韻母卡都要不用捲動就點得到。
        XCTAssertTrue(Flow.hittable(Flow.element(app, "merge.final.sym_e")))
        Frames.tap(Flow.element(app, "merge.final.sym_a"), until: "點錯寫出要找的注音") {
            MergeFlow.feedback(app, is: "再試一次，找鵝")
        }
        Frames.tap(Flow.element(app, "merge.final.sym_e"), until: "合體") { Flow.element(app, "merge.result").exists }
        Frames.end()
    }
}

/// 打完二階 4 題到完成頁，長按 X 回到地圖。
final class FlowMergeCarsCompleteHoldExit: FlowTestCase {
    @MainActor
    func testFlow() {
        let app = Flow.launch(stage: "merge_cars")
        Flow.waitHittable(Flow.element(app, "merge.initial.sym_b"))
        Frames.begin()
        for (initial, final) in [("sym_b", "sym_a"), ("sym_ch", "sym_e"), ("sym_h", "cmp_ua"), ("sym_d", "sym_eng")] {
            MergeFlow.merge(app, initial: initial, final: final)
            Frames.tap(Flow.element(app, "unit.next"))
        }
        Frames.until("看到二階完成頁") {
            Flow.element(app, "lesson.celebrate").exists && Flow.element(app, "merge.playAgain").exists
        }
        Frames.press(Flow.element(app, "unit.exit"), forDuration: 1.6)
        Frames.until("長按離開後回到地圖") { Flow.element(app, "station.ep_06").exists }
        Frames.end()
    }
}

/// 打完第 1 站二階最後一題，按「下一站」進入第 2 站的找注音。
final class FlowMergeCarsNext: FlowTestCase {
    @MainActor
    func testFlow() {
        // 從最後一題開始準備前置狀態；要證明的是「完成 → 下一站 → 第 2 站第 1 題」。
        let app = Flow.launch(stage: "merge_cars", round: 3)
        Flow.waitHittable(Flow.element(app, "merge.initial.sym_d"))
        Frames.begin()
        MergeFlow.merge(app, initial: "sym_d", final: "sym_eng")
        Frames.tap(Flow.element(app, "unit.next"))
        Frames.tap(Flow.element(app, "merge.next"), until: "進入第 2 站") { Flow.element(app, "option.sym_a").exists }
        Frames.end()
    }
}

/// 在地圖點第 2 站，打完找注音 4 題，再進合體合起第一題。
final class FlowStationTwo: FlowTestCase {
    @MainActor
    func testFlow() {
        let app = Flow.launch()
        Flow.waitHittable(Flow.element(app, "station.st_02"))
        Frames.begin()
        Frames.tap(Flow.element(app, "station.st_02"), until: "進入第 2 站") { Flow.element(app, "option.sym_a").exists }
        for answer in ["sym_a", "sym_e", "sym_i", "sym_u"] { playRound(app, answer: answer) }
        Frames.tap(Flow.element(app, "game.toMerge"), until: "進入第 2 站的合體") {
            Flow.element(app, "merge.initial.sym_b").exists
        }
        MergeFlow.merge(app, initial: "sym_b", final: "sym_a")
        Frames.end()
    }
}

/// 從地圖往下捲到第 4 站，打完找注音 4 題，再進合體合起第一題。
final class FlowStationFour: FlowTestCase {
    @MainActor
    func testFlow() {
        let app = Flow.launch()
        Flow.waitHittable(Flow.element(app, "station.ep_06"))
        Frames.begin()
        let sign = Flow.element(app, "station.st_04")
        Flow.scroll(app, to: sign)
        Frames.tap(sign, until: "進入第 4 站") { Flow.element(app, "option.sym_p").exists }
        for answer in ["sym_p", "sym_ao", "sym_k", "sym_ai"] { playRound(app, answer: answer) }
        Frames.tap(Flow.element(app, "game.toMerge"), until: "進入第 4 站的合體") {
            Flow.element(app, "merge.initial.sym_p").exists
        }
        MergeFlow.merge(app, initial: "sym_p", final: "sym_ai")
        Frames.end()
    }
}

/// 在第 9 站的合體長按 X：地圖自動停在「玩這站」的第 9 站，不用自己捲，再點就接回合體。
final class FlowStationResume: FlowTestCase {
    @MainActor
    func testFlow() {
        let app = Flow.launch(episode: "st_09", stage: "merge_cars", completeOthers: true)
        Flow.waitHittable(Flow.element(app, "merge.initial.sym_r"))
        Frames.begin()
        Frames.press(Flow.element(app, "unit.exit"), forDuration: 1.6)
        let sign = Flow.element(app, "station.st_09")
        Frames.until("地圖自動停在第 9 站") { Flow.hittable(sign) && sign.value as? String == "玩這站" }
        Frames.tap(sign, until: "接回第 9 站的合體") { Flow.element(app, "merge.initial.sym_r").exists }
        Frames.end()
    }
}

/// 打完第 9 站合體最後一題，按「下一站」進入第 10 站的找注音。
final class FlowStationNineNext: FlowTestCase {
    @MainActor
    func testFlow() {
        // 從最後一題開始準備前置狀態；要證明的是「完成 → 下一站 → 第 10 站第 1 題」。
        let app = Flow.launch(episode: "st_09", stage: "merge_cars", round: 3)
        Flow.waitHittable(Flow.element(app, "merge.initial.sym_x"))
        Frames.begin()
        MergeFlow.merge(app, initial: "sym_x", final: "cmp_iue")
        Frames.tap(Flow.element(app, "unit.next"))
        Frames.tap(Flow.element(app, "merge.next"), until: "進入第 10 站") { Flow.element(app, "option.sym_s").exists }
        Frames.end()
    }
}

/// 打完最後一站的合體 4 題，按「回地圖」，再捲到最後一站看完成標記。
final class FlowStationLast: FlowTestCase {
    @MainActor
    func testFlow() {
        let app = Flow.launch(episode: "st_10", stage: "merge_cars", completeOthers: true)
        Flow.waitHittable(Flow.element(app, "merge.initial.sym_s"))
        Frames.begin()
        for (initial, final) in [("sym_s", "sym_an"), ("sym_s", "cmp_ueng"), ("sym_g", "cmp_ua"), ("sym_x", "cmp_ing")] {
            MergeFlow.merge(app, initial: initial, final: final)
            Frames.tap(Flow.element(app, "unit.next"))
        }
        let sign = Flow.element(app, "station.st_10")
        Frames.tap(Flow.element(app, "merge.next"), until: "回到地圖，全部完成") {
            let title = Flow.element(app, "stationmap.title")
            return sign.exists && sign.label.contains("合體已完成") && title.exists && title.label == "全部完成了"
        }
        Flow.scroll(app, to: sign)
        Frames.end()
    }
}

@MainActor
private enum MergeFlow {
    /// 還沒有回饋時元素不存在，直接讀 label 會讓測試失敗。
    static func feedback(_ app: XCUIApplication, is text: String) -> Bool {
        let element = Flow.element(app, "feedback")
        return element.exists && element.label == text
    }

    /// 無障礙標籤用發音字，不是注音字形。
    static func prompt(_ app: XCUIApplication, is text: String) -> Bool {
        let element = Flow.element(app, "merge.prompt")
        return element.exists && element.label == text
    }

    static func merge(_ app: XCUIApplication, initial: String, final: String) {
        let head = Flow.element(app, "merge.initial.\(initial)")
        Frames.tap(head, until: "聲母車已選") { head.isSelected }
        Frames.tap(Flow.element(app, "merge.final.\(final)"), until: "合體") { Flow.element(app, "merge.result").exists }
    }
}

/// 打完一局到完成頁，長按 X 回到地圖；再點同一站會接到合體，證明進度已在完成頁寫入。
final class FlowFindCarCompleteHoldExit: FlowTestCase {
    @MainActor
    func testFlow() {
        let app = Flow.launch(round: 0)
        Flow.waitHittable(Flow.element(app, "listen.play"))
        Frames.begin()
        playRound(app, answer: "sym_b")
        playRound(app, answer: "sym_h")
        playRound(app, answer: "sym_ch")
        playRound(app, answer: "sym_d")
        let celebrate = Flow.element(app, "lesson.celebrate")
        Frames.until("看到完成頁") { celebrate.exists && Flow.element(app, "game.playAgain").exists }
        XCTAssertFalse(Flow.element(app, "unit.replay").exists, "完成頁沒有題目可念，不該有喇叭")
        Frames.press(Flow.element(app, "unit.exit"), forDuration: 1.6)
        Frames.tap(Flow.element(app, "station.ep_06"), until: "同一站接到合體") { Flow.element(app, "merge.home").exists }
        Frames.end()
    }
}

/// 打完一局按「再玩一次」，回到第 1 題。
final class FlowFindCarPlayAgain: FlowTestCase {
    @MainActor
    func testFlow() {
        // 從最後一題開始準備前置狀態；要證明的是「完成 → 再玩一次 → 第 1 題」。
        let app = Flow.launch(round: 3)
        Flow.waitHittable(Flow.element(app, "listen.play"))
        Frames.begin()
        playRound(app, answer: "sym_d")
        Frames.tap(Flow.element(app, "game.playAgain"), until: "回到第 1 題") {
            // 第 1 題只有ㄏ和ㄅ兩張卡
            Flow.element(app, "option.sym_b").exists && !Flow.element(app, "option.sym_d").exists
        }
        Frames.end()
    }
}

@MainActor
private func playRound(_ app: XCUIApplication, answer: String) {
    let option = Flow.element(app, "option.\(answer)")
    Frames.tap(option, until: "答對後可以前進") { Flow.element(app, "unit.next").exists }
    Frames.tap(Flow.element(app, "unit.next"))
}

/// 在地圖點「給大人」，捲到隱私權政策，再回到地圖。
final class FlowParentGuide: FlowTestCase {
    @MainActor
    func testFlow() {
        let app = Flow.launch()
        Flow.waitHittable(Flow.element(app, "parent.open"))
        Frames.begin()
        Frames.tap(Flow.element(app, "parent.open"), until: "看到說明頁") { Flow.element(app, "parent.home").exists }
        Flow.scroll(app, to: app.staticTexts["隱私權政策"])
        Frames.tap(Flow.element(app, "parent.close"), until: "回到地圖") { Flow.element(app, "station.ep_06").exists }
        Frames.end()
    }
}

/// 冷啟動打開貼紙簿：還沒有貼紙時看到溫和引導，點 X 離開回到地圖。
final class FlowStickerBookEmpty: FlowTestCase {
    @MainActor
    func testFlow() {
        let app = Flow.launch()
        Flow.waitHittable(Flow.element(app, "stickerbook.open"))
        Frames.begin()
        Frames.tap(Flow.element(app, "stickerbook.open"), until: "看到貼紙簿") {
            Flow.element(app, "stickerbook.home").exists && Flow.element(app, "stickerbook.empty").exists
        }
        XCTAssertEqual(Flow.element(app, "stickerbook.empty").label, "玩合體，拿貼紙")
        XCTAssertFalse(Flow.element(app, "sticker.tray.sticker_bashi").exists, "還沒收集的貼紙不該出現")
        XCTAssertFalse(app.staticTexts["給大人"].exists, "貼紙簿不套家長閘")
        Frames.tap(Flow.element(app, "stickerbook.close"), until: "回到地圖") {
            Flow.element(app, "stickerbook.open").exists
        }
        Frames.end()
    }
}

/// 地圖 → 貼紙簿 → 點選放置 → 拖曳搬動 → 返回 → 再開仍在。
final class FlowStickerBookPlace: FlowTestCase {
    @MainActor
    func testFlow() {
        let app = Flow.launch(collectStickers: ["sticker_bashi"])
        Flow.waitHittable(Flow.element(app, "stickerbook.open"))
        Frames.begin()
        Frames.tap(Flow.element(app, "stickerbook.open"), until: "看到貼紙簿") {
            Flow.element(app, "stickerbook.home").exists
        }
        let traySticker = Flow.element(app, "sticker.tray.sticker_bashi")
        XCTAssertEqual(traySticker.label, "巴士")
        Frames.tap(traySticker, until: "拿起巴士") { traySticker.exists }
        Frames.tap(Flow.element(app, "stickerbook.camp"), at: CGVector(dx: 0.62, dy: 0.42), until: "放到營地") {
            Flow.element(app, "sticker.placed.sticker_bashi").exists
        }
        XCTAssertFalse(Flow.element(app, "sticker.tray.sticker_bashi").exists)
        Frames.drag(Flow.element(app, "sticker.placed.sticker_bashi"),
                    to: Flow.element(app, "stickerbook.camp"),
                    destOffset: CGVector(dx: 0.38, dy: 0.55))
        Frames.until("拖曳後仍在營地") { Flow.element(app, "sticker.placed.sticker_bashi").exists }
        Frames.tap(Flow.element(app, "stickerbook.close"), until: "回到地圖") {
            Flow.element(app, "stickerbook.open").exists
        }
        Frames.tap(Flow.element(app, "stickerbook.open"), until: "再開貼紙簿") {
            Flow.element(app, "sticker.placed.sticker_bashi").exists
        }
        Frames.end()
    }
}

/// 拖曳放到營地，再拖回收納列；貼紙不會被刪掉。
final class FlowStickerBookMove: FlowTestCase {
    @MainActor
    func testFlow() {
        let app = Flow.launch(collectStickers: ["sticker_bashi", "sticker_huayuan"])
        Flow.waitHittable(Flow.element(app, "stickerbook.open"))
        Frames.begin()
        Frames.tap(Flow.element(app, "stickerbook.open"), until: "看到貼紙簿") {
            Flow.element(app, "sticker.tray.sticker_bashi").exists
        }
        XCTAssertEqual(Flow.element(app, "sticker.tray.sticker_huayuan").label, "花園")
        Frames.drag(Flow.element(app, "sticker.tray.sticker_bashi"),
                    to: Flow.element(app, "stickerbook.camp"),
                    destOffset: CGVector(dx: 0.55, dy: 0.48))
        Frames.until("巴士放到營地") { Flow.element(app, "sticker.placed.sticker_bashi").exists }
        Frames.drag(Flow.element(app, "sticker.placed.sticker_bashi"),
                    to: Flow.element(app, "stickerbook.tray"))
        Frames.until("巴士收回托盤") {
            Flow.element(app, "sticker.tray.sticker_bashi").exists
                && !Flow.element(app, "sticker.placed.sticker_bashi").exists
        }
        Frames.end()
    }
}

/// 關掉 App 再開，擺好的貼紙還在原來的營地上。
final class FlowStickerBookRelaunch: FlowTestCase {
    @MainActor
    func testFlow() {
        var app = Flow.launch(collectStickers: ["sticker_bashi"])
        Flow.waitHittable(Flow.element(app, "stickerbook.open"))
        Frames.begin()
        Frames.tap(Flow.element(app, "stickerbook.open"), until: "看到貼紙簿") {
            Flow.element(app, "sticker.tray.sticker_bashi").exists
        }
        Frames.tap(Flow.element(app, "sticker.tray.sticker_bashi"))
        Frames.tap(Flow.element(app, "stickerbook.camp"), at: CGVector(dx: 0.58, dy: 0.4), until: "放到營地") {
            Flow.element(app, "sticker.placed.sticker_bashi").exists
        }
        app.terminate()
        app = Flow.launch(resetProgress: false)
        Flow.waitHittable(Flow.element(app, "stickerbook.open"))
        Frames.tap(Flow.element(app, "stickerbook.open"), until: "重開後貼紙仍在營地") {
            Flow.element(app, "sticker.placed.sticker_bashi").exists
        }
        Frames.end()
    }
}

/// 貼紙多到一列放不下：從貼紙上橫滑看到最後一張，往上拖進營地；點收納列的貼紙不會動到營地上的。
final class FlowStickerBookTray: FlowTestCase {
    private static let stickers = [
        "sticker_shuidi", "sticker_heshui", "sticker_bashi", "sticker_shubao", "sticker_mama", "sticker_chedeng",
        "sticker_huayuan", "sticker_laba", "sticker_gege", "sticker_chufa", "sticker_tiqiu",
    ]

    @MainActor
    func testFlow() {
        let app = Flow.launch(collectStickers: Self.stickers)
        Flow.waitHittable(Flow.element(app, "stickerbook.open"))
        Frames.begin()
        Frames.tap(Flow.element(app, "stickerbook.open"), until: "看到貼紙簿") {
            Flow.element(app, "sticker.tray.sticker_shuidi").exists
        }
        let last = Flow.element(app, "sticker.tray.sticker_tiqiu")
        XCTAssertFalse(Flow.hittable(last), "一開始最後一張要在畫面外，這支流程才有意義")
        for _ in 0..<6 where !Flow.hittable(last) {
            Frames.swipeLeft(Flow.element(app, "stickerbook.tray"))
        }
        XCTAssertTrue(Flow.hittable(last), "橫滑收納列要看得到最後一張貼紙")
        XCTAssertFalse(Flow.first(app, prefix: "sticker.placed.").exists, "橫滑不能把貼紙放到營地")

        let camp = Flow.element(app, "stickerbook.camp")
        Frames.drag(last, to: camp, destOffset: CGVector(dx: 0.6, dy: 0.3))
        let placed = Flow.element(app, "sticker.placed.sticker_tiqiu")
        Frames.until("最後一張放到營地") { placed.exists }
        XCTAssertEqual(placed.frame.midX, camp.frame.minX + camp.frame.width * 0.6, accuracy: 24, "要放在手指放開的地方")
        XCTAssertEqual(placed.frame.midY, camp.frame.minY + camp.frame.height * 0.3, accuracy: 24, "要放在手指放開的地方")

        Frames.tap(placed)
        Frames.tap(Flow.element(app, "sticker.tray.sticker_chufa"))
        Frames.tap(camp, at: CGVector(dx: 0.25, dy: 0.3), until: "點選的貼紙放到營地") {
            Flow.element(app, "sticker.placed.sticker_chufa").exists
        }
        XCTAssertTrue(placed.exists, "點收納列的貼紙，不能把營地上的貼紙收回")
        Frames.end()
    }
}

/// 收納列不用捲動時，偏橫的方向也能把貼紙拖出來（孩子不一定往正上方拖）。
final class StickerBookSideDrag: XCTestCase {
    @MainActor
    func testSidewaysDragStillPicksUpSticker() {
        let app = Flow.launch(collectStickers: ["sticker_bashi"])
        Frames.tap(Flow.element(app, "stickerbook.open"), until: "看到貼紙簿") {
            Flow.element(app, "sticker.tray.sticker_bashi").exists
        }
        Frames.drag(Flow.element(app, "sticker.tray.sticker_bashi"),
                    to: Flow.element(app, "stickerbook.camp"),
                    destOffset: CGVector(dx: 0.85, dy: 0.88))
        Frames.until("巴士放到營地") { Flow.element(app, "sticker.placed.sticker_bashi").exists }
    }
}

/// `control-kideducation snapshot`：把目前畫面的無障礙元素樹寫到握手資料夾（tree.txt）。
final class SnapshotTree: FlowTestCase {
    @MainActor
    func testSnapshot() {
        let app = XCUIApplication()
        app.launchArguments = ["-resetProgress"]
        app.launch()
        // 地圖上等站牌，遊戲裡等頂列的 X。
        let ready = NSPredicate(format: "identifier == 'unit.exit' OR identifier BEGINSWITH 'station.'")
        Flow.waitHittable(app.descendants(matching: .any).matching(ready).firstMatch)
        guard let directory = Handshake.directory else { return }
        try? app.debugDescription.write(to: directory.appendingPathComponent("tree.txt"), atomically: true, encoding: .utf8)
    }
}
