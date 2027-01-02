import AVFAudio
import Foundation
import Observation

/// 裝置上有沒有中文（台灣）語音。旁白和發音共用同一份，家長裝好語音後不用重開 App。
@MainActor
@Observable
final class ChineseVoice {
    private(set) var isInstalled: Bool
    @ObservationIgnored private let lookup: @MainActor () -> Bool

    /// 參數只給測試換掉；預設查系統已安裝的語音，不觸發下載。
    init(center: NotificationCenter = .default, lookup: @escaping @MainActor () -> Bool = ChineseVoice.systemLookup) {
        self.lookup = lookup
        isInstalled = lookup()
        // 這個物件和 App 一樣久，不必移除；測試裡先消失時 self 是 nil，什麼都不做。
        center.addObserver(forName: AVSpeechSynthesizer.availableVoicesDidChangeNotification, object: nil,
                           queue: .main) { [weak self] _ in
            MainActor.assumeIsolated { self?.refresh() }
        }
    }

    /// 每次要發音前呼叫。系統的通知可能晚到，所以上次查不到時再查一次；已經有語音就不重查。
    func refreshIfMissing() {
        if !isInstalled { refresh() }
    }

    private func refresh() {
        let found = lookup()
        if found != isInstalled { isInstalled = found }
    }

    static func systemLookup() -> Bool {
        AVSpeechSynthesisVoice.speechVoices().contains { $0.language == "zh-TW" }
    }
}
