import Foundation

/// App 內的預錄音檔。注音和音節的檔名讀課程資料的 `audio_key`，旁白是 `guide_` 加代號。
struct BundledAudioFiles: Sendable {
    private let directory: URL?
    private let subdirectory: URL?

    init(bundle: Bundle = .main) {
        directory = bundle.resourceURL
        subdirectory = bundle.resourceURL?.appendingPathComponent("Audio", isDirectory: true)
    }

    /// 沒有這個檔案時是 nil。
    func url(forKey key: String) -> URL? {
        guard PronunciationAudioKey.isValid(key) else { return nil }
        return [directory, subdirectory].compactMap { $0?.appendingPathComponent("\(key).m4a") }
            .first { FileManager.default.fileExists(atPath: $0.path) }
    }

    /// 固定旁白的音檔；內容不是固定旁白時是 nil。
    func url(for line: SpeechLine) -> URL? {
        GuideLine.allCases.first { $0.text == line.text }.flatMap { url(forKey: PronunciationAudioKey.guide($0)) }
    }

    /// 目前的內容會播到的全部音檔。不能用 `canPlay` 檢查缺檔：有系統語音可以退時，它也說可以播。
    static func requiredKeys(catalog: ZhuyinCatalog, episodes: EpisodeCatalog) -> Set<String> {
        let speech = ZhuyinSpeechText(catalog: catalog)
        var keys = Set(GuideLine.allCases.map { PronunciationAudioKey.guide($0) })
        for episode in episodes.index.episodes.compactMap({ episodes.episode(id: $0) }) {
            for round in episode.findCar.rounds {
                switch round.prompt {
                case .symbol: keys.formUnion([speech.audioKey(for: .symbol(round.target))].compactMap { $0 })
                case .word: keys.formUnion([episode.word(id: round.target)?.audioKey].compactMap { $0 })
                // 開頭音是一整句旁白，用系統語音念，沒有音檔。
                case .initial: break
                }
            }
            for round in episode.mergeCars?.rounds ?? [] {
                keys.formUnion([episode.syllable(id: round.syllable)?.audioKey].compactMap { $0 })
            }
        }
        return keys
    }

    func missing(from keys: Set<String>) -> [String] {
        keys.filter { url(forKey: $0) == nil }.sorted()
    }
}
