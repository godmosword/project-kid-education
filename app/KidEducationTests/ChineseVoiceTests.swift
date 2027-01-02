import AVFAudio
import Foundation
import Observation
import Testing
@testable import KidEducation

/// 假的系統語音清單：改 `installed` 就像家長裝好或移除了語音。
@MainActor
private final class FakeVoices {
    var installed = false
    private(set) var lookups = 0
    let center = NotificationCenter()

    func makeVoice() -> ChineseVoice {
        ChineseVoice(center: center) {
            self.lookups += 1
            return self.installed
        }
    }
}

@MainActor
@Suite("裝好中文語音不用重開 App")
struct ChineseVoiceTests {
    @Test("查不到時每次都再查，查到之後不重查")
    func refreshesOnlyWhileMissing() {
        let voices = FakeVoices()
        let voice = voices.makeVoice()
        #expect(!voice.isInstalled)
        voice.refreshIfMissing()
        #expect(!voice.isInstalled)
        voices.installed = true
        voice.refreshIfMissing()
        #expect(voice.isInstalled)
        let count = voices.lookups
        voice.refreshIfMissing()
        #expect(voices.lookups == count)
    }

    @Test("系統通知語音清單改變時重查")
    func refreshesOnNotification() async throws {
        let voices = FakeVoices()
        let voice = voices.makeVoice()
        voices.installed = true
        voices.center.post(name: AVSpeechSynthesizer.availableVoicesDidChangeNotification, object: nil)
        for _ in 0..<100 where !voice.isInstalled { try await Task.sleep(for: .milliseconds(20)) }
        #expect(voice.isInstalled)
    }

    @Test("旁白補查到語音後，發音也能用")
    func narratorAndPronunciationShareState() async throws {
        let voices = FakeVoices()
        let voice = voices.makeVoice()
        let narrator = Narrator(voice: voice)
        let system = SystemTTSProvider(speech: ZhuyinSpeechText(catalog: try RepoContent.catalog()), voice: voice)
        #expect(!system.canPlay(.symbol("sym_b")))
        voices.installed = true
        await narrator.speak([], userInitiated: true) { _ in }
        #expect(system.canPlay(.symbol("sym_b")))
    }

    @Test("回到 App 重唸題目時補查，文字題目換回聽音題目，畫面會收到通知")
    func resumeSwitchesBackToListening() async throws {
        let voices = FakeVoices()
        let system = SystemTTSProvider(speech: ZhuyinSpeechText(catalog: try RepoContent.catalog()), voice: voices.makeVoice())
        let store = GameStore(episode: try #require(try RepoContent.episodes().episode(id: "ep_06")),
                              catalog: try RepoContent.catalog(), pronunciation: system, speaker: ImmediateSpeaker())
        store.start()
        for _ in 0..<100 where store.isPlaying { try await Task.sleep(for: .milliseconds(20)) }
        #expect(store.promptText == "找出ㄅ")
        store.pause()

        voices.installed = true
        await confirmation("畫面要重畫") { changed in
            withObservationTracking { _ = store.needsVoice } onChange: { changed() }
            store.resume()
            for _ in 0..<100 where store.needsVoice { try? await Task.sleep(for: .milliseconds(20)) }
        }
        #expect(!store.needsVoice)
        #expect(store.promptText == "聽一聽，找注音")
        store.close()
    }
}
