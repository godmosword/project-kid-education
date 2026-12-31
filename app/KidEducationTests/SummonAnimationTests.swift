import Testing
@testable import KidEducation

@Suite("召喚演出分支")
struct SummonAnimationTests {
    @Test("減少動態效果時只淡入，不依貼紙類型彈跳")
    func reduceMotionUsesFade() {
        for motion in SummonMotion.allCases {
            #expect(SummonAnimation.kind(reduceMotion: true, motion: motion) == .fade)
        }
        #expect(SummonAnimation.fade.duration <= 0.3)
    }

    @Test("一般情況依貼紙類型演出，長度約 1 秒")
    func normalMotionPlaysAssignedAnimation() {
        #expect(SummonAnimation.kind(reduceMotion: false, motion: .drive) == .play(.drive))
        #expect(SummonAnimation.kind(reduceMotion: false, motion: .bounce) == .play(.bounce))
        #expect(SummonAnimation.kind(reduceMotion: false, motion: .pop) == .play(.pop))
        #expect(SummonAnimation.kind(reduceMotion: false, motion: .fly) == .play(.fly))
        #expect(SummonAnimation.play(.drive).duration <= 1.2)
    }
}
