import CoreText
import Foundation
import Testing
import UIKit
@testable import KidEducation

@MainActor
@Suite("用聽的就知道怎麼玩")
struct SpokenGuidanceTests {
    private let log = VoiceLog()
    private let speaker: LoggingSpeaker
    private let voice: LoggingPronunciation

    init() {
        speaker = LoggingSpeaker(log)
        voice = LoggingPronunciation(log)
    }

    private func findStore(startRound: Int = 0) throws -> GameStore {
        let episode = try #require(try RepoContent.episodes().episode(id: "ep_06"))
        return GameStore(episode: episode, catalog: try RepoContent.catalog(), pronunciation: voice,
                         speaker: speaker, startRound: startRound)
    }

    private func mergeStore(startRound: Int = 0, hasNextStation: Bool = true) throws -> MergeStore {
        let episode = try #require(try RepoContent.episodes().episode(id: "ep_06"))
        return try #require(MergeStore(episode: episode, catalog: try RepoContent.catalog(), pronunciation: voice,
                                       speaker: speaker, startRound: startRound, hasNextStation: hasNextStation))
    }

    private func wait(_ what: String, until condition: () -> Bool) async throws {
        for _ in 0..<100 where !condition() { try await Task.sleep(for: .milliseconds(20)) }
        #expect(condition(), "\(what)")
    }

    private func quiet(_ store: GameStore) async throws { try await wait("念完") { !store.isPlaying } }
    private func quiet(_ store: MergeStore) async throws { try await wait("念完") { !store.isPlaying } }

    @Test("找注音：第 1 題先念玩法，第 2 題起只念題目")
    func findIntroOnlyOnFirstRound() async throws {
        let store = try findStore()
        store.start()
        #expect(store.inputLocked)
        try await quiet(store)
        #expect(log.entries == VoiceLog.lines(.findIntro) + [.sound(.symbol("sym_b"))])
        #expect(store.promptText == GuideLine.findIntro.text)

        store.select("sym_b")
        try await quiet(store)
        log.entries = []
        store.advance()
        try await quiet(store)
        #expect(log.entries == [.sound(.symbol("sym_h"))])
    }

    @Test("合體：第 1 題先念玩法，第 2 題起只念題目")
    func mergeIntroOnlyOnFirstRound() async throws {
        let store = try mergeStore()
        store.start()
        try await quiet(store)
        #expect(log.entries == VoiceLog.lines(.mergeIntro) + [.sound(.syllable("syllable_ba1"))])
        #expect(store.promptText == GuideLine.mergeIntro.text)

        store.selectInitial()
        store.selectFinal(store.round.finalCar)
        try await quiet(store)
        log.entries = []
        store.advance()
        try await quiet(store)
        #expect(log.entries == [.sound(.syllable("syllable_che1"))])
    }

    @Test("按重聽只念題目，不重念玩法")
    func replaySkipsIntro() async throws {
        let find = try findStore()
        find.start()
        try await quiet(find)
        log.entries = []
        find.replay()
        try await quiet(find)
        #expect(log.entries == [.sound(.symbol("sym_b"))])

        let merge = try mergeStore()
        merge.start()
        try await quiet(merge)
        log.entries = []
        merge.replay()
        try await quiet(merge)
        #expect(log.entries == [.sound(.syllable("syllable_ba1"))])
    }

    @Test("玩法還在念時按重聽，不會從頭再念一次")
    func replayDuringIntroIsIgnored() async throws {
        speaker.held = true
        let find = try findStore()
        find.start()
        try await wait("開始念玩法") { !log.entries.isEmpty }
        find.replay()
        try await Task.sleep(for: .milliseconds(40))
        #expect(log.entries == VoiceLog.lines(.findIntro))
        find.close()

        log.entries = []
        let merge = try mergeStore()
        merge.start()
        try await wait("開始念玩法") { !log.entries.isEmpty }
        merge.replay()
        try await Task.sleep(for: .milliseconds(40))
        #expect(log.entries == VoiceLog.lines(.mergeIntro))
        merge.close()
    }

    @Test("完成頁的下一步被短按 X 打斷時，念完提示再說一次")
    func exitHintRepeatsInterruptedNextStep() async throws {
        let find = try findStore(startRound: 3)
        find.start()
        try await quiet(find)
        find.select("sym_d")
        try await quiet(find)
        speaker.held = true
        find.advance()
        log.entries = []
        try await wait("開始念完成頁") { !log.entries.isEmpty }
        log.entries = []
        speaker.held = false
        find.sayExitHint()
        try await quiet(find)
        #expect(log.entries == VoiceLog.lines(.holdToExit, .nextMerge))
        log.entries = []
        find.sayExitHint()
        try await quiet(find)
        #expect(log.entries == VoiceLog.lines(.holdToExit))

        let merge = try mergeStore(startRound: 3)
        merge.start()
        try await quiet(merge)
        merge.selectInitial()
        merge.selectFinal(merge.round.finalCar)
        try await quiet(merge)
        speaker.held = true
        merge.advance()
        log.entries = []
        try await wait("開始念完成頁") { !log.entries.isEmpty }
        log.entries = []
        speaker.held = false
        merge.sayExitHint()
        try await quiet(merge)
        #expect(log.entries == VoiceLog.lines(.holdToExit, .nextStation))
    }

    @Test("玩法念到一半進背景，回來從玩法重新開始")
    func resumeRestartsInterruptedIntro() async throws {
        speaker.held = true
        let store = try findStore()
        store.start()
        try await wait("開始念玩法") { !log.entries.isEmpty }
        store.pause()
        #expect(!store.inputLocked)
        speaker.held = false
        store.resume()
        try await quiet(store)
        #expect(log.entries == VoiceLog.lines(.findIntro, .findIntro) + [.sound(.symbol("sym_b"))])
    }

    @Test("找注音完成頁念出要按哪一顆")
    func findCelebrationNamesNextButton() async throws {
        let store = try findStore(startRound: 3)
        store.start()
        try await quiet(store)
        #expect(log.entries == [.sound(.symbol("sym_d"))])
        store.select("sym_d")
        log.entries = []
        store.advance()
        #expect(store.phase == .celebrate)
        try await quiet(store)
        #expect(log.entries == VoiceLog.lines(.gameDone, .nextMerge))
    }

    @Test("合體完成頁：有下一站就念下一站，最後一站念回地圖", arguments: [true, false])
    func mergeCelebrationNamesNextButton(hasNextStation: Bool) async throws {
        let store = try mergeStore(startRound: 3, hasNextStation: hasNextStation)
        store.start()
        try await quiet(store)
        store.selectInitial()
        store.selectFinal(store.round.finalCar)
        log.entries = []
        store.advance()
        #expect(store.phase == .celebrate)
        try await quiet(store)
        #expect(log.entries == VoiceLog.lines(.gameDone, hasNextStation ? .nextStation : .nextMap))
    }

    @Test("地圖上只有最後一站沒有下一站")
    func onlyLastStationHasNoNext() throws {
        let suite = "progress.guide.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let model = AppModel(progress: ProgressStore(defaults: defaults, key: "progress.v1"),
                             speaker: ImmediateSpeaker(), pronunciation: RecordingPronunciation())
        for station in model.stations {
            model.openStation(station.id)
            model.playMergeCars()
            #expect(try #require(model.mergeStore).hasNextStation == (station.id != model.stations.last?.id))
            model.returnToMap()
        }
    }

    @Test("短按 X 念按住不放；沒有打斷題目時不重念題目")
    func exitHintWhenIdle() async throws {
        let find = try findStore()
        find.start()
        try await quiet(find)
        log.entries = []
        find.sayExitHint()
        try await quiet(find)
        #expect(log.entries == VoiceLog.lines(.holdToExit))

        let merge = try mergeStore()
        merge.start()
        try await quiet(merge)
        log.entries = []
        merge.sayExitHint()
        try await quiet(merge)
        #expect(log.entries == VoiceLog.lines(.holdToExit))
    }

    @Test("短按 X 打斷題目時，念完提示會重念題目")
    func exitHintRepeatsInterruptedPrompt() async throws {
        voice.held = true
        let find = try findStore(startRound: 1)
        find.start()
        try await wait("開始念題目") { !log.entries.isEmpty }
        log.entries = []
        find.sayExitHint()
        voice.held = false
        try await quiet(find)
        #expect(log.entries == VoiceLog.lines(.holdToExit) + [.sound(.symbol("sym_h"))])

        voice.held = true
        let merge = try mergeStore(startRound: 1)
        merge.start()
        try await wait("開始念音節") { log.entries.last == .sound(.syllable("syllable_che1")) }
        log.entries = []
        merge.sayExitHint()
        voice.held = false
        try await quiet(merge)
        #expect(log.entries == VoiceLog.lines(.holdToExit) + [.sound(.syllable("syllable_che1"))])
    }

    @Test("離開後短按提示不再出聲")
    func exitHintAfterCloseStaysQuiet() async throws {
        let store = try findStore()
        store.close()
        store.sayExitHint()
        #expect(!store.isPlaying)
        #expect(log.entries.isEmpty)
    }

    @Test("畫面上會出現的旁白，粉圓都有字形")
    func glyphsExist() throws {
        let font = try #require(UIFont(name: PaperCutTheme.fontName, size: 40))
        let missing = Set(GuideLine.allCases.map(\.text).joined()).filter { character in
            let units = Array(String(character).utf16)
            var glyphs = [CGGlyph](repeating: 0, count: units.count)
            return !CTFontGetGlyphsForCharacters(font as CTFont, units, &glyphs, units.count)
        }
        #expect(missing.isEmpty, "\(missing)")
    }
}

@MainActor
@Suite("VoiceOver 念完才接下一段")
struct VoiceOverAnnouncerTests {
    private let center = NotificationCenter()

    private func finish(_ value: Any?) {
        center.post(name: UIAccessibility.announcementDidFinishNotification, object: nil,
                    userInfo: value.map { [UIAccessibility.announcementStringValueUserInfoKey: $0] })
    }

    /// 開始念一句，回傳「念完了沒」。
    private func start(_ announcer: VoiceOverAnnouncer, _ text: String) async throws -> Flag {
        let flag = Flag()
        Task {
            await announcer.announce(text)
            flag.value = true
        }
        try await Task.sleep(for: .milliseconds(50))
        return flag
    }

    @MainActor private final class Flag { var value = false }

    private func settled(_ flag: Flag) async throws -> Bool {
        for _ in 0..<20 where !flag.value { try await Task.sleep(for: .milliseconds(10)) }
        return flag.value
    }

    @Test("等到系統說念完才返回；上一句的遲來通知不算")
    func waitsForMatchingNotification() async throws {
        var posted: [String] = []
        let announcer = VoiceOverAnnouncer(center: center, post: { posted.append($0.string) }, timeout: { _ in .seconds(30) })
        let done = try await start(announcer, "再試一次")
        #expect(posted == ["再試一次"])
        finish("答對了")
        #expect(try await !settled(done))
        finish("再試一次")
        #expect(try await settled(done))
    }

    @Test("通知裡是帶屬性的字串，或沒有文字，都算念完", arguments: [true, false])
    func acceptsOtherPayloads(attributed: Bool) async throws {
        let announcer = VoiceOverAnnouncer(center: center, post: { _ in }, timeout: { _ in .seconds(30) })
        let done = try await start(announcer, "再試一次")
        finish(attributed ? NSAttributedString(string: "再試一次") : nil)
        #expect(try await settled(done))
    }

    @Test("同一句重念時，被換掉那次的遲來通知不算", arguments: [true, false])
    func ignoresLateNotificationOfSameText(hasText: Bool) async throws {
        let announcer = VoiceOverAnnouncer(center: center, post: { _ in }, timeout: { _ in .seconds(30) })
        let first = try await start(announcer, "聽一聽，找注音")
        let second = try await start(announcer, "聽一聽，找注音")
        #expect(try await settled(first))
        finish(hasText ? "聽一聽，找注音" : nil)
        #expect(try await !settled(second))
        finish("聽一聽，找注音")
        #expect(try await settled(second))
    }

    @Test("被換掉的句子一直沒有通知時，過了期限就不再等它")
    func forgetsAbandonedAfterDeadline() async throws {
        let announcer = VoiceOverAnnouncer(center: center, post: { _ in },
                                           timeout: { $0 == "再試一次" ? .milliseconds(60) : .seconds(30) })
        _ = try await start(announcer, "再試一次")
        announcer.cancel()
        try await Task.sleep(for: .milliseconds(80))
        let next = try await start(announcer, "答對了")
        finish(nil)
        #expect(try await settled(next))
    }

    @Test("系統沒有回報時，逾時也會返回")
    func timesOut() async throws {
        let announcer = VoiceOverAnnouncer(center: center, post: { _ in }, timeout: { _ in .milliseconds(80) })
        #expect(try await settled(start(announcer, "再試一次")))
    }

    @Test("取消或換下一句時，前一句立刻返回")
    func cancelAndReplace() async throws {
        let announcer = VoiceOverAnnouncer(center: center, post: { _ in }, timeout: { _ in .seconds(30) })
        let first = try await start(announcer, "再試一次")
        let second = try await start(announcer, "答對了")
        #expect(try await settled(first))
        #expect(!second.value)
        announcer.cancel()
        #expect(try await settled(second))
    }
}
