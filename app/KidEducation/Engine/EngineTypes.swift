import Foundation

/// 誰在說（決定語速、音高）。
enum VoiceRole: Equatable, Sendable {
    case narrator
    case pronunciation
}

/// 一句要念的話。
struct SpeechLine: Equatable, Sendable {
    let text: String
    let role: VoiceRole
    var pauseAfter: Double = 0.4
    var pauseBefore: Double = 0
}

enum AnswerOutcome: Equatable, Sendable {
    case success(selected: String)
}
