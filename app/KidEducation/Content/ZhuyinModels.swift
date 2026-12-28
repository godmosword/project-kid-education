import Foundation

enum ZhuyinGroup: String, Codable, Sendable {
    case initial, medial, final
}

struct ZhuyinSymbol: Codable, Hashable, Sendable {
    let id: String
    let symbol: String
    let group: ZhuyinGroup
    let audioKey: String
    let ttsText: String
    let exampleWord: String

    enum CodingKeys: String, CodingKey {
        case id, symbol, group
        case audioKey = "audio_key"
        case ttsText = "tts_text"
        case exampleWord = "example_word"
    }
}

struct ZhuyinTone: Codable, Hashable, Sendable {
    let id: String
    let tone: Int
    let mark: String
    let audioKey: String
    let ttsText: String
    let exampleWord: String

    enum CodingKeys: String, CodingKey {
        case id, tone, mark
        case audioKey = "audio_key"
        case ttsText = "tts_text"
        case exampleWord = "example_word"
    }
}

struct ZhuyinCompound: Codable, Hashable, Sendable {
    let id: String
    let text: String
    let parts: [String]
    let audioKey: String
    let ttsText: String
    let exampleWord: String

    enum CodingKeys: String, CodingKey {
        case id, text, parts
        case audioKey = "audio_key"
        case ttsText = "tts_text"
        case exampleWord = "example_word"
    }
}

struct ZhuyinCatalog: Codable, Hashable, Sendable {
    let kind: String
    let schemaVersion: String
    let symbols: [ZhuyinSymbol]
    let tones: [ZhuyinTone]
    let compounds: [ZhuyinCompound]

    enum CodingKeys: String, CodingKey {
        case kind
        case schemaVersion = "schema_version"
        case symbols, tones, compounds
    }

    func symbol(id: String) -> ZhuyinSymbol? { symbols.first { $0.id == id } }
    func symbol(glyph: String) -> ZhuyinSymbol? { symbols.first { $0.symbol == glyph } }
    func tone(id: String) -> ZhuyinTone? { tones.first { $0.id == id } }
    func compound(id: String) -> ZhuyinCompound? { compounds.first { $0.id == id } }
}
