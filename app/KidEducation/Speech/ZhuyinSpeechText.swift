import Foundation

/// 注音符號 → 系統語音要念的文字。不把單獨的「ㄅ」直接丟給語音引擎。
struct ZhuyinSpeechText: Sendable {
    let catalog: ZhuyinCatalog
    /// 車車小遊戲的詞：audio_key → tts_text。
    var words: [String: String] = [:]
    /// 車車小遊戲的音節：audio_key → tts_text。
    var syllables: [String: String] = [:]

    func text(for item: PronunciationItem) -> String? {
        switch item {
        case .symbol(let value):
            if let symbol = catalog.symbol(id: value) ?? catalog.symbol(glyph: value) {
                return symbol.ttsText
            }
            return nil
        case .tone(let tone):
            return catalog.tones.first { $0.tone == tone }?.ttsText
        case .compound(let id):
            return catalog.compound(id: id)?.ttsText
        case .syllable(let id):
            return syllables[id] ?? catalog.compound(id: id)?.ttsText
        case .word(let value):
            return words[value] ?? (value.hasPrefix("word_") ? nil : value)
        }
    }

    func audioKey(for item: PronunciationItem) -> String? {
        switch item {
        case .symbol(let value):
            return (catalog.symbol(id: value) ?? catalog.symbol(glyph: value))?.audioKey
        case .tone(let tone):
            return catalog.tones.first { $0.tone == tone }?.audioKey
        case .compound(let id):
            return catalog.compound(id: id)?.audioKey
        case .syllable(let id):
            return id.hasPrefix("syllable_") ? id : "syllable_\(id)"
        case .word(let value):
            return value.hasPrefix("word_") ? value : PronunciationAudioKey.word(value)
        }
    }
}
