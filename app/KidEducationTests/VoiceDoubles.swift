import Foundation
@testable import KidEducation

/// 旁白和發音照先後順序記在同一份清單，用來確認誰先誰後。
@MainActor
final class VoiceLog {
    enum Entry: Equatable {
        case line(String)
        case sound(PronunciationItem)
    }

    var entries: [Entry] = []

    static func lines(_ guides: GuideLine...) -> [Entry] { guides.map { .line($0.text) } }
}

/// `held` 是 true 時，念到一半停住，直到 `stop()`。
@MainActor
final class LoggingSpeaker: LineSpeaker {
    let log: VoiceLog
    var held = false
    private var waiting: [CheckedContinuation<Void, Never>] = []

    init(_ log: VoiceLog) { self.log = log }

    func speak(_ lines: [SpeechLine], userInitiated: Bool, progress: @escaping (SpeechProgress) -> Void) async {
        log.entries += lines.map { .line($0.text) }
        if held { await withCheckedContinuation { waiting.append($0) } }
    }

    func stop() {
        waiting.forEach { $0.resume() }
        waiting = []
    }
}

@MainActor
final class LoggingPronunciation: PronunciationProvider {
    let log: VoiceLog
    var held = false
    private var waiting: [CheckedContinuation<Void, Never>] = []

    init(_ log: VoiceLog) { self.log = log }

    func play(_ item: PronunciationItem) async {
        log.entries.append(.sound(item))
        if held { await withCheckedContinuation { waiting.append($0) } }
    }

    func stop() {
        waiting.forEach { $0.resume() }
        waiting = []
    }

    func canPlay(_ item: PronunciationItem) -> Bool { true }
}
