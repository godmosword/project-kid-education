import AVFAudio
import OSLog

/// 一個音檔的一次播放。每次播放各有自己的物件，舊的結束通知才不會算到新的頭上。
@MainActor
protocol FilePlayback: AnyObject {
    var duration: TimeInterval { get }
    /// 參數是有沒有正常播完；解碼失敗是 false。
    var onFinish: ((Bool) -> Void)? { get set }
    /// 開始播放；系統拒絕時回傳 false。
    func play() -> Bool
    func stop()
}

/// 依序播放 App 內的音檔，同時只播一個。
@MainActor
final class AudioFilePlayer {
    enum Outcome: Equatable {
        case finished
        /// 被 `stop()` 或下一個音檔取代。
        case stopped
        /// 打不開、不能播或解碼失敗，呼叫端要改用系統語音。
        case failed
    }

    private struct Current {
        let playback: any FilePlayback
        let continuation: CheckedContinuation<Outcome, Never>
        let timer: Task<Void, Never>
    }

    private static let log = Logger(subsystem: "com.godmosword.kideducation", category: "audio")
    private let open: @MainActor (URL) throws -> any FilePlayback
    /// 播完沒有收到通知（例如來電打斷）時，多等這麼久就當作播完，畫面才不會一直鎖著。
    private let grace: Duration
    private var current: Current?

    /// 參數只給測試換掉。
    init(grace: Duration = .seconds(2),
         open: @escaping @MainActor (URL) throws -> any FilePlayback = { try AVFilePlayback(url: $0) }) {
        self.grace = grace
        self.open = open
    }

    func play(_ url: URL) async -> Outcome {
        stop()
        let playback: any FilePlayback
        do {
            playback = try open(url)
        } catch {
            Self.log.error("打不開音檔 \(url.lastPathComponent, privacy: .public)：\(error.localizedDescription, privacy: .public)")
            return .failed
        }
        return await withCheckedContinuation { continuation in
            let limit = Duration.seconds(playback.duration) + grace
            let timer = Task { [weak self, weak playback] in
                try? await Task.sleep(for: limit)
                guard !Task.isCancelled, let playback else { return }
                self?.finish(playback, .finished)
            }
            current = Current(playback: playback, continuation: continuation, timer: timer)
            playback.onFinish = { [weak self, weak playback] played in
                guard let playback else { return }
                self?.finish(playback, played ? .finished : .failed)
            }
            if !playback.play() { finish(playback, .failed) }
        }
    }

    func stop() {
        if let current { finish(current.playback, .stopped) }
    }

    private func finish(_ playback: any FilePlayback, _ outcome: Outcome) {
        guard let entry = current, entry.playback === playback else { return }
        current = nil
        entry.timer.cancel()
        playback.onFinish = nil
        playback.stop()
        entry.continuation.resume(returning: outcome)
    }
}

/// 用 AVAudioPlayer 播放一個檔案。
@MainActor
final class AVFilePlayback: NSObject, FilePlayback, AVAudioPlayerDelegate {
    private let player: AVAudioPlayer
    var onFinish: ((Bool) -> Void)?

    init(url: URL) throws {
        player = try AVAudioPlayer(contentsOf: url)
        super.init()
        player.delegate = self
    }

    var duration: TimeInterval { player.duration }
    func play() -> Bool { player.play() }
    func stop() { player.stop() }

    nonisolated func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        Task { @MainActor in self.onFinish?(flag) }
    }

    nonisolated func audioPlayerDecodeErrorDidOccur(_ player: AVAudioPlayer, error: (any Error)?) {
        Task { @MainActor in self.onFinish?(false) }
    }
}
