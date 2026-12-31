import SwiftUI

/// 召喚演出的姿勢。時間全部加總不超過 1.2 秒，也不閃爍。
struct SummonPose: Equatable {
    var scale: CGFloat = 1
    var x: CGFloat = 0
    var y: CGFloat = 0
    var opacity: CGFloat = 1
}

/// Debug 測試可強制走減少動態效果；正式執行仍看系統設定。
private struct ForceReduceMotionKey: EnvironmentKey {
    static let defaultValue = false
}

extension EnvironmentValues {
    var forceReduceMotion: Bool {
        get { self[ForceReduceMotionKey.self] }
        set { self[ForceReduceMotionKey.self] = newValue }
    }
}

/// 減少動態效果時只淡入；否則依貼紙類型做約 1 秒的輕快演出。
enum SummonAnimation: Equatable {
    case fade
    case play(SummonMotion)

    static func kind(reduceMotion: Bool, motion: SummonMotion) -> SummonAnimation {
        reduceMotion ? .fade : .play(motion)
    }

    var duration: TimeInterval {
        switch self {
        case .fade: 0.28
        case .play: 1.0
        }
    }
}

/// 依 `SummonAnimation` 播放 SwiftUI 原生动畫。
struct SummonAnimator: ViewModifier {
    let animation: SummonAnimation
    let play: Bool

    func body(content: Content) -> some View {
        switch animation {
        case .fade:
            content
                .opacity(play ? 1 : 0)
                .animation(.easeOut(duration: animation.duration), value: play)
        case .play(.drive):
            content.modifier(DriveSummonMotion(play: play))
        case .play(.fly):
            content.modifier(FlySummonMotion(play: play))
        case .play(.bounce):
            content.modifier(BounceSummonMotion(play: play))
        case .play(.pop):
            content.modifier(PopSummonMotion(play: play))
        }
    }
}

private struct DriveSummonMotion: ViewModifier {
    let play: Bool

    func body(content: Content) -> some View {
        content.keyframeAnimator(initialValue: SummonPose(scale: 0.3, opacity: 0), trigger: play) { view, pose in
            poseView(view, pose)
        } keyframes: { _ in
            KeyframeTrack(\.opacity) {
                LinearKeyframe(1, duration: 0.12)
                LinearKeyframe(1, duration: 0.88)
            }
            KeyframeTrack(\.scale) {
                CubicKeyframe(1.12, duration: 0.28)
                CubicKeyframe(1.0, duration: 0.16)
                CubicKeyframe(1.0, duration: 0.56)
            }
            KeyframeTrack(\.x) {
                LinearKeyframe(0, duration: 0.44)
                CubicKeyframe(-28, duration: 0.18)
                CubicKeyframe(28, duration: 0.22)
                CubicKeyframe(0, duration: 0.16)
            }
            KeyframeTrack(\.y) {
                LinearKeyframe(0, duration: 1.0)
            }
        }
    }
}

private struct FlySummonMotion: ViewModifier {
    let play: Bool

    func body(content: Content) -> some View {
        content.keyframeAnimator(initialValue: SummonPose(scale: 0.3, opacity: 0), trigger: play) { view, pose in
            poseView(view, pose)
        } keyframes: { _ in
            KeyframeTrack(\.opacity) {
                LinearKeyframe(1, duration: 0.12)
                LinearKeyframe(1, duration: 0.88)
            }
            KeyframeTrack(\.scale) {
                CubicKeyframe(1.12, duration: 0.28)
                CubicKeyframe(1.0, duration: 0.16)
                CubicKeyframe(1.0, duration: 0.56)
            }
            KeyframeTrack(\.x) {
                LinearKeyframe(0, duration: 0.44)
                CubicKeyframe(22, duration: 0.28)
                CubicKeyframe(0, duration: 0.28)
            }
            KeyframeTrack(\.y) {
                LinearKeyframe(0, duration: 0.44)
                CubicKeyframe(-18, duration: 0.28)
                CubicKeyframe(0, duration: 0.28)
            }
        }
    }
}

private struct BounceSummonMotion: ViewModifier {
    let play: Bool

    func body(content: Content) -> some View {
        content.keyframeAnimator(initialValue: SummonPose(scale: 0.3, opacity: 0), trigger: play) { view, pose in
            poseView(view, pose)
        } keyframes: { _ in
            KeyframeTrack(\.opacity) {
                LinearKeyframe(1, duration: 0.12)
                LinearKeyframe(1, duration: 0.88)
            }
            KeyframeTrack(\.scale) {
                CubicKeyframe(1.12, duration: 0.28)
                CubicKeyframe(1.0, duration: 0.16)
                CubicKeyframe(1.0, duration: 0.56)
            }
            KeyframeTrack(\.x) {
                LinearKeyframe(0, duration: 1.0)
            }
            KeyframeTrack(\.y) {
                LinearKeyframe(0, duration: 0.44)
                CubicKeyframe(-16, duration: 0.18)
                CubicKeyframe(0, duration: 0.16)
                CubicKeyframe(-8, duration: 0.12)
                CubicKeyframe(0, duration: 0.10)
            }
        }
    }
}

private struct PopSummonMotion: ViewModifier {
    let play: Bool

    func body(content: Content) -> some View {
        content.keyframeAnimator(initialValue: SummonPose(scale: 0.3, opacity: 0), trigger: play) { view, pose in
            poseView(view, pose)
        } keyframes: { _ in
            KeyframeTrack(\.opacity) {
                LinearKeyframe(1, duration: 0.12)
                LinearKeyframe(1, duration: 0.88)
            }
            KeyframeTrack(\.scale) {
                CubicKeyframe(1.12, duration: 0.28)
                CubicKeyframe(1.0, duration: 0.16)
                CubicKeyframe(1.0, duration: 0.56)
            }
            KeyframeTrack(\.x) {
                LinearKeyframe(0, duration: 1.0)
            }
            KeyframeTrack(\.y) {
                LinearKeyframe(0, duration: 0.44)
                CubicKeyframe(-10, duration: 0.16)
                SpringKeyframe(0, duration: 0.40)
            }
        }
    }
}

private func poseView(_ view: some View, _ pose: SummonPose) -> some View {
    view
        .scaleEffect(pose.scale)
        .offset(x: pose.x, y: pose.y)
        .opacity(pose.opacity)
}
