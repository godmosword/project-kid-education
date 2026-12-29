import Foundation

/// 播 App 內的預錄音檔；沒有這個檔案或播不出來時，改用系統語音念同一個項目。
@MainActor
final class BundledAudioProvider: PronunciationProvider {
    private let speech: ZhuyinSpeechText
    private let fallback: any PronunciationProvider
    private let files: BundledAudioFiles
    private let player: AudioFilePlayer
    private var generation = 0

    init(speech: ZhuyinSpeechText, fallback: any PronunciationProvider, bundle: Bundle = .main,
         player: AudioFilePlayer? = nil) {
        self.speech = speech
        self.fallback = fallback
        files = BundledAudioFiles(bundle: bundle)
        self.player = player ?? AudioFilePlayer()
    }

    func play(_ item: PronunciationItem) async {
        stop()
        let mine = generation
        if let url = audioURL(for: item), await player.play(url) != .failed { return }
        guard mine == generation else { return }
        await fallback.play(item)
    }

    func stop() {
        generation += 1
        player.stop()
        fallback.stop()
    }

    func canPlay(_ item: PronunciationItem) -> Bool {
        audioURL(for: item) != nil || fallback.canPlay(item)
    }

    private func audioURL(for item: PronunciationItem) -> URL? {
        speech.audioKey(for: item).flatMap(files.url(forKey:))
    }
}
