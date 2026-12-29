import AVFAudio
import Foundation
import Testing
@testable import KidEducation

/// 由測試決定什麼時候播完的假音檔。
@MainActor
private final class FakePlayback: FilePlayback {
    let duration: TimeInterval
    let starts: Bool
    var onFinish: ((Bool) -> Void)?
    private(set) var stopped = false

    init(duration: TimeInterval = 60, starts: Bool = true) {
        self.duration = duration
        self.starts = starts
    }

    func play() -> Bool { starts }
    func stop() { stopped = true }
}

@MainActor
private final class Outcomes {
    var values: [AudioFilePlayer.Outcome] = []
}

private struct OpenError: Error {}

@MainActor
private func wait(until condition: () -> Bool) async throws {
    for _ in 0..<100 where !condition() { try await Task.sleep(for: .milliseconds(10)) }
    #expect(condition())
}

@MainActor
@Suite("播放一個音檔")
struct AudioFilePlayerTests {
    private let url = URL(fileURLWithPath: "/tmp/zhuyin_b.m4a")
    private let outcomes = Outcomes()

    private func start(_ player: AudioFilePlayer) async throws {
        Task { outcomes.values.append(await player.play(url)) }
        try await Task.sleep(for: .milliseconds(30))
    }

    @Test("播完、解碼失敗、系統拒絕播放、打不開")
    func outcomesAreReported() async throws {
        let normal = FakePlayback(), broken = FakePlayback()
        var queue: [FakePlayback] = [normal, broken, FakePlayback(starts: false)]
        let player = AudioFilePlayer { _ in
            guard !queue.isEmpty else { throw OpenError() }
            return queue.removeFirst()
        }
        try await start(player)
        #expect(outcomes.values.isEmpty)
        normal.onFinish?(true)
        try await wait { outcomes.values == [.finished] }
        try await start(player)
        broken.onFinish?(false)
        try await wait { outcomes.values == [.finished, .failed] }
        #expect(await player.play(url) == .failed)
        #expect(await player.play(url) == .failed)
    }

    @Test("舊音檔遲來的結束通知，不會停掉新的音檔")
    func staleFinishIsIgnored() async throws {
        let old = FakePlayback(), new = FakePlayback()
        var queue = [old, new]
        let player = AudioFilePlayer { _ in queue.removeFirst() }
        try await start(player)
        let late = old.onFinish
        try await start(player)
        try await wait { outcomes.values == [.stopped] }
        #expect(old.stopped)
        late?(true)
        try await Task.sleep(for: .milliseconds(30))
        #expect(!new.stopped)
        #expect(outcomes.values == [.stopped])
        new.onFinish?(true)
        try await wait { outcomes.values == [.stopped, .finished] }
    }

    @Test("系統沒有回報播完時，過一會兒也會返回")
    func timesOut() async throws {
        let player = AudioFilePlayer(grace: .milliseconds(50)) { _ in FakePlayback(duration: 0.05) }
        #expect(await player.play(url) == .finished)
    }

    @Test("沒有在播時停止，什麼都不會發生")
    func stopWhenIdle() {
        AudioFilePlayer { _ in throw OpenError() }.stop()
    }
}

@MainActor
@Suite("App 內的預錄音檔")
struct BundledAudioTests {
    /// 只有音檔的暫時 bundle。`keys` 的內容不是真的音檔。
    private func withBundle(_ keys: [String], _ body: (Bundle, URL) async throws -> Void) async throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent("audio-\(UUID().uuidString).bundle")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        for key in keys { try Data("not audio".utf8).write(to: folder.appendingPathComponent("\(key).m4a")) }
        try await body(try #require(Bundle(url: folder)), folder)
    }

    private func requiredKeys() throws -> Set<String> {
        BundledAudioFiles.requiredKeys(catalog: try RepoContent.catalog(), episodes: try RepoContent.episodes())
    }

    @Test("需要的音檔：37 個注音、39 個音節，加上每一句固定旁白")
    func requiredKeysCoverContent() throws {
        let keys = try requiredKeys()
        #expect(keys.filter { $0.hasPrefix("zhuyin_") }.count == 37)
        #expect(keys.filter { $0.hasPrefix("syllable_") }.count == 39)
        #expect(keys.filter { $0.hasPrefix("guide_") }.count == GuideLine.allCases.count)
        #expect(keys.count == 76 + GuideLine.allCases.count)
        #expect(keys.allSatisfy(PronunciationAudioKey.isValid))
    }

    @Test("少任何一個音檔都找得出來")
    func missingFileIsReported() async throws {
        let keys = try requiredKeys()
        for absent in ["zhuyin_b", "syllable_ba1", "guide_find_intro"] {
            try await withBundle(keys.subtracting([absent]).sorted()) { bundle, _ in
                #expect(BundledAudioFiles(bundle: bundle).missing(from: keys) == [absent])
            }
        }
    }

    /// 還用系統語音時不檢查；改成預錄音檔的那一刻，缺檔或隱私文字沒改都會擋下來。
    @Test("改用預錄音檔時，App 內一個都不能少，隱私文字也要跟著改", .enabled(if: PronunciationSettings.provider == .bundledAudio))
    func shippedAudioIsComplete() throws {
        let files = BundledAudioFiles()
        let keys = try requiredKeys()
        #expect(files.missing(from: keys) == [])
        for key in keys {
            let url = try #require(files.url(forKey: key))
            #expect(try AVFilePlayback(url: url).duration > 0.1, "\(key)")
        }
        let privacy = ParentGuide.privacy.flatMap(\.paragraphs).joined()
        #expect(!privacy.contains("不是真人錄音"))
        #expect(!privacy.contains("裝置內建的語音合成"))
    }

    @Test("音檔壞掉時，用系統語音念原本的項目，不是念檔名")
    func brokenFileFallsBackToItem() async throws {
        try await withBundle(["zhuyin_b"]) { bundle, _ in
            let fallback = MockPronunciationProvider()
            fallback.available = false
            let provider = BundledAudioProvider(speech: ZhuyinSpeechText(catalog: try RepoContent.catalog()),
                                                fallback: fallback, bundle: bundle)
            #expect(provider.canPlay(.symbol("sym_b")))
            #expect(!provider.canPlay(.symbol("sym_h")))
            await provider.play(.symbol("sym_b"))
            await provider.play(.symbol("sym_h"))
            #expect(fallback.played == [.symbol("sym_b"), .symbol("sym_h")])
        }
    }

    @Test("音檔播得出來時不用系統語音；停止後也不會補念")
    func playedFileSkipsFallback() async throws {
        try await withBundle(["zhuyin_b"]) { bundle, _ in
            let fallback = MockPronunciationProvider()
            var playbacks: [FakePlayback] = []
            let player = AudioFilePlayer { _ in
                playbacks.append(FakePlayback())
                return playbacks[playbacks.count - 1]
            }
            let provider = BundledAudioProvider(speech: ZhuyinSpeechText(catalog: try RepoContent.catalog()),
                                                fallback: fallback, bundle: bundle, player: player)
            let done = Outcomes()
            for index in 0..<2 {
                Task {
                    await provider.play(.symbol("sym_b"))
                    done.values.append(.finished)
                }
                try await wait { playbacks.count == index + 1 }
                if index == 0 { playbacks[index].onFinish?(true) } else { provider.stop() }
                try await wait { done.values.count == index + 1 }
            }
            #expect(fallback.played.isEmpty)
        }
    }

    @Test("旁白照文字找音檔；不是固定旁白就沒有")
    func guideLinesFindTheirFiles() async throws {
        try await withBundle(["guide_try_again"]) { bundle, folder in
            let files = BundledAudioFiles(bundle: bundle)
            #expect(files.url(for: SpeechLine(.tryAgain))?.lastPathComponent == "guide_try_again.m4a")
            #expect(files.url(for: SpeechLine(.correct)) == nil)
            #expect(files.url(for: SpeechLine(text: "別的句子", role: .narrator)) == nil)
            #expect(files.url(forKey: "../secret") == nil)

            let audio = folder.appendingPathComponent("Audio")
            try FileManager.default.createDirectory(at: audio, withIntermediateDirectories: true)
            try Data("x".utf8).write(to: audio.appendingPathComponent("guide_correct.m4a"))
            #expect(files.url(for: SpeechLine(.correct)) != nil)
        }
    }

    @Test("固定旁白的文字和代號都不重複")
    func guideLinesAreUnique() {
        #expect(Set(GuideLine.allCases.map(\.text)).count == GuideLine.allCases.count)
    }

    @Test("真的音檔打得開，壞掉的打不開")
    func opensRealFile() throws {
        let folder = FileManager.default.temporaryDirectory
        let good = folder.appendingPathComponent("\(UUID().uuidString).m4a")
        let bad = folder.appendingPathComponent("\(UUID().uuidString).m4a")
        defer { [good, bad].forEach { try? FileManager.default.removeItem(at: $0) } }
        try Self.writeTone(to: good)
        try Data("not audio".utf8).write(to: bad)
        #expect(try AVFilePlayback(url: good).duration > 0.2)
        #expect(throws: (any Error).self) { try AVFilePlayback(url: bad) }
    }

    /// 0.3 秒的 AAC 測試音，放進暫存資料夾，不進 App。
    private static func writeTone(to url: URL) throws {
        let settings: [String: Any] = [AVFormatIDKey: kAudioFormatMPEG4AAC, AVSampleRateKey: 44_100, AVNumberOfChannelsKey: 1]
        let file = try AVAudioFile(forWriting: url, settings: settings)
        let frames = AVAudioFrameCount(44_100 * 0.3)
        let buffer = try #require(AVAudioPCMBuffer(pcmFormat: file.processingFormat, frameCapacity: frames))
        buffer.frameLength = frames
        let samples = try #require(buffer.floatChannelData)
        for index in 0..<Int(frames) { samples[0][index] = sin(Float(index) * 0.06) * 0.2 }
        try file.write(from: buffer)
    }
}
