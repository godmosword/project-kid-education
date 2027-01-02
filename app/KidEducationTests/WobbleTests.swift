import SwiftUI
import Testing
@testable import KidEducation

/// 提示的卡片輕晃後要回到原位。
@MainActor
struct WobbleTests {
    @Test func wobbleEndsWhereItStarted() {
        let timeline = KeyframeTimeline(initialValue: CGFloat.zero) { Wobble.track }
        #expect(abs(timeline.value(time: 0.09) + 8) < 0.01)
        #expect(abs(timeline.value(time: timeline.duration)) < 0.01)
    }
}
