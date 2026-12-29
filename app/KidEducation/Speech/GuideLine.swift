import Foundation

/// App 會念出來的每一句固定旁白。集中在這裡，錄音稿和預錄音檔才不會漏句；改字等於要重錄。
enum GuideLine: String, CaseIterable, Sendable {
    case mapPick = "map_pick"
    case mapAllDone = "map_all_done"
    case findIntro = "find_intro"
    case mergeIntro = "merge_intro"
    case correct
    case tryAgain = "try_again"
    case leftFirst = "left_first"
    case gameDone = "game_done"
    case nextMerge = "next_merge"
    case nextStation = "next_station"
    case nextMap = "next_map"
    case nextAgain = "next_again"
    case holdToExit = "hold_to_exit"

    var text: String {
        switch self {
        case .mapPick: "選一站出發"
        case .mapAllDone: "全部完成了"
        case .findIntro: "聽一聽，找注音"
        case .mergeIntro: "聽一聽，把注音合起來"
        case .correct: "答對了"
        case .tryAgain: "再試一次"
        case .leftFirst: "先點左邊這張"
        case .gameDone: "這一局完成了，你真棒"
        // 孩子看不懂按鈕上的字，所以說位置和顏色；有兩顆按鈕時，往前走的一律是上面橘色那顆。
        // 只說顏色不夠：橘色和綠色一樣亮，紅綠色弱的孩子分不出來。
        case .nextMerge: "按上面橘色的按鈕，玩合體"
        case .nextStation: "按上面橘色的按鈕，去下一站"
        case .nextMap: "按上面橘色的按鈕，回地圖"
        case .nextAgain: "按橘色按鈕，再玩一次"
        case .holdToExit: "按住不放"
        }
    }
}

extension SpeechLine {
    init(_ guide: GuideLine) {
        self.init(text: guide.text, role: .narrator)
    }
}

extension LineSpeaker {
    /// 念固定旁白，不需要逐句進度。
    func say(_ lines: GuideLine..., userInitiated: Bool = false) async {
        await speak(lines.map { SpeechLine($0) }, userInitiated: userInitiated) { _ in }
    }
}
