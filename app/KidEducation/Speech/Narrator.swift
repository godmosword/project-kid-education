import AVFAudio
import UIKit

/// 念到哪裡：第幾句開始了、目前這句念到哪個字（一起說逐字亮起用）。
enum SpeechProgress: Equatable, Sendable {
    case line(Int)
    case word(NSRange)
}

/// 念句子的介面：畫面狀態只依賴這個，測試可換成假的。
@MainActor
protocol LineSpeaker: AnyObject {
    /// 依序念完一批；念完、失敗、被取消或逾時都會返回（CRITICAL-7）。
    /// `progress(.line(i))` 在第 i 句開始前呼叫；`userInitiated` 是孩子自己按的（🔊、一起說、重念）。
    func speak(_ lines: [SpeechLine], userInitiated: Bool, progress: @escaping (SpeechProgress) -> Void) async
    func stop()
}

/// 念旁白：給了 `files` 而且有音檔就播音檔，其他用系統語音念。
/// 只播放、不錄音，不需要任何權限。
@MainActor
final class Narrator: NSObject, LineSpeaker, AVSpeechSynthesizerDelegate {
    private struct Pending {
        let continuation: CheckedContinuation<Void, Never>
        let timer: Task<Void, Never>
    }

    private let synthesizer = AVSpeechSynthesizer()
    private let announcer = VoiceOverAnnouncer()
    private var pending: [ObjectIdentifier: Pending] = [:]
    private var generation = 0
    private var progress: ((SpeechProgress) -> Void)?
    /// 裝置沒有中文語音時只顯示文字，不叫系統下載語音。
    private var hasChineseVoice: Bool { voice.isInstalled }
    private let voice: ChineseVoice
    private let files: BundledAudioFiles?
    private let player = AudioFilePlayer()

    /// `files` 是 nil 時一律用系統語音。
    init(files: BundledAudioFiles? = nil, voice: ChineseVoice? = nil) {
        self.files = files
        self.voice = voice ?? ChineseVoice()
        super.init()
        synthesizer.delegate = self
        // 只播放：靜音開關開著也聽得到；不會要求麥克風
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .spokenAudio)
        try? AVAudioSession.sharedInstance().setActive(true)
    }

    func speak(_ lines: [SpeechLine], userInitiated: Bool, progress: @escaping (SpeechProgress) -> Void) async {
        stop()
        voice.refreshIfMissing()
        let mine = generation
        // VoiceOver 開著時，自動旁白改請 VoiceOver 念（避免兩個聲音搶話）；孩子自己按的仍用系統語音念
        let voiceOver = UIAccessibility.isVoiceOverRunning
        guard lines.contains(where: canSpeak), userInitiated || !voiceOver else {
            // CRITICAL-9：念不出來就整段字立刻都在畫面上，不用閱讀時間把「下一步」藏起來
            lines.indices.forEach { progress(.line($0)) }
            if voiceOver, !lines.isEmpty {
                await announcer.announce(lines.map(\.text).joined(separator: "，"))
            }
            return
        }
        self.progress = progress
        for (index, line) in lines.enumerated() {
            guard mine == generation else { return }
            progress(.line(index))
            if let url = files?.url(for: line), await player.play(url) != .failed { continue }
            guard mine == generation else { return }
            if hasChineseVoice { await speakOne(line) }
        }
        if mine == generation { self.progress = nil }
    }

    /// 孩子一有動作就停止旁白；等待中的句子全部算結束。
    func stop() {
        generation += 1
        progress = nil
        announcer.cancel()
        synthesizer.stopSpeaking(at: .immediate)
        player.stop()
        for id in Array(pending.keys) { finish(id) }
    }

    private func canSpeak(_ line: SpeechLine) -> Bool {
        hasChineseVoice || files?.url(for: line) != nil
    }

    private func speakOne(_ line: SpeechLine) async {
        let utterance = AVSpeechUtterance(string: line.text)
        utterance.voice = AVSpeechSynthesisVoice(language: "zh-TW")
        let (rate, pitch) = Self.voice(for: line.role)
        utterance.rate = rate
        utterance.pitchMultiplier = pitch
        utterance.preUtteranceDelay = line.pauseBefore
        utterance.postUtteranceDelay = line.pauseAfter
        let id = ObjectIdentifier(utterance)
        let timeout = Self.timeoutMilliseconds(line)
        await withCheckedContinuation { continuation in
            let timer = Task { [weak self] in
                try? await Task.sleep(for: .milliseconds(timeout))
                guard !Task.isCancelled else { return }
                self?.finish(id)
            }
            pending[id] = Pending(continuation: continuation, timer: timer)
            synthesizer.speak(utterance)
        }
    }

    private func finish(_ id: ObjectIdentifier) {
        guard let entry = pending.removeValue(forKey: id) else { return }
        entry.timer.cancel()
        entry.continuation.resume()
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        let id = ObjectIdentifier(utterance)
        Task { @MainActor in self.finish(id) }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        let id = ObjectIdentifier(utterance)
        Task { @MainActor in self.finish(id) }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, willSpeakRangeOfSpeechString characterRange: NSRange,
                                       utterance: AVSpeechUtterance) {
        let id = ObjectIdentifier(utterance)
        Task { @MainActor in
            guard self.pending[id] != nil else { return }
            self.progress?(.word(characterRange))
        }
    }

    static func voice(for role: VoiceRole) -> (rate: Float, pitch: Float) {
        switch role {
        case .narrator: (0.42, 1.0)
        case .pronunciation: (0.38, 1.0)
        }
    }

    /// 語音引擎沒有回報時的保險：大約是正常念完時間的 3 倍。
    static func timeoutMilliseconds(_ line: SpeechLine) -> Int {
        Int(Double(line.text.count) * 280 * 3 + (line.pauseBefore + line.pauseAfter) * 1000) + 2000
    }
}
