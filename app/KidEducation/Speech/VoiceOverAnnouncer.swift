import UIKit

/// 請 VoiceOver 念一句，念完才返回，後面的題目才不會和它疊在一起。
@MainActor
final class VoiceOverAnnouncer {
    private let center: NotificationCenter
    private let post: @MainActor (NSAttributedString) -> Void
    private let timeout: @MainActor (String) -> Duration
    private var text: String?
    private var continuation: CheckedContinuation<Void, Never>?
    private var timer: Task<Void, Never>?
    private var token = 0
    /// 還沒念完就被換掉的句子，它們的通知可能晚到。過了期限就不再等。
    private var abandoned: [(text: String, deadline: ContinuousClock.Instant)] = []

    /// 參數只給測試換掉；VoiceOver 在模擬器上打不開。
    init(center: NotificationCenter = .default,
         post: @escaping @MainActor (NSAttributedString) -> Void = { UIAccessibility.post(notification: .announcement, argument: $0) },
         timeout: @escaping @MainActor (String) -> Duration = VoiceOverAnnouncer.defaultTimeout) {
        self.center = center
        self.post = post
        self.timeout = timeout
        center.addObserver(self, selector: #selector(didFinish(_:)),
                           name: UIAccessibility.announcementDidFinishNotification, object: nil)
    }

    /// 念完、被打斷、逾時或 `cancel()` 都會返回。
    func announce(_ text: String) async {
        cancel()
        token += 1
        let mine = token
        self.text = text
        await withCheckedContinuation { continuation in
            self.continuation = continuation
            timer = Task { [weak self, limit = timeout(text)] in
                try? await Task.sleep(for: limit)
                guard !Task.isCancelled else { return }
                self?.abandoned = []
                self?.finish(mine)
            }
            // 高優先：孩子剛點的卡片名稱不會把它蓋掉。
            post(NSAttributedString(string: text, attributes: [
                .accessibilitySpeechAnnouncementPriority: UIAccessibilityPriority.high,
            ]))
        }
    }

    func cancel() {
        if let text { abandoned.append((text, .now + timeout(text))) }
        finish(token)
    }

    /// 系統沒有回報時的保險，比一般念完的時間長一點。
    static func defaultTimeout(_ text: String) -> Duration {
        .milliseconds(1500 + text.count * 300)
    }

    /// 系統在主執行緒發這個通知。
    @objc private func didFinish(_ notification: Notification) {
        let value = notification.userInfo?[UIAccessibility.announcementStringValueUserInfoKey]
        let finished = (value as? NSAttributedString)?.string ?? value as? String
        // 上一句的遲來通知不能結束這一句；同一句重念時文字一樣，所以先扣掉被換掉的那幾次。
        abandoned.removeAll { $0.deadline < .now }
        if let index = abandoned.firstIndex(where: { finished == nil || $0.text == finished }) {
            abandoned.remove(at: index)
            return
        }
        if let finished, finished != text { return }
        finish(token)
    }

    private func finish(_ id: Int) {
        guard id == token, let continuation else { return }
        timer?.cancel()
        timer = nil
        text = nil
        self.continuation = nil
        continuation.resume()
    }
}
