import SwiftUI

/// 主要按鈕：亮橘厚紙，放在畫面下方拇指碰得到的地方。`secondary` 是草綠（例如「再玩一次」）。兩種都用深色字。
struct PrimaryButton: View {
    let title: String
    var systemImage: String?
    var secondary = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label {
                Text(title).font(PaperCutTheme.font(.title2))
            } icon: {
                if let systemImage { Image(systemName: systemImage) }
            }
            .font(.title2.bold())
            .frame(maxWidth: .infinity, minHeight: Theme.touch)
        }
        .buttonStyle(PaperButtonStyle(shape: RoundedRectangle(cornerRadius: Theme.buttonRadius),
                                      face: secondary ? PaperCutTheme.green : PaperCutTheme.orange,
                                      edge: secondary ? PaperCutTheme.greenEdge : PaperCutTheme.orangeEdge))
        .padding(.bottom, PaperCutTheme.buttonDepth)
    }
}

/// 選項卡的狀態：一般、停用（變淡）、正確答案（加粗框）。
enum OptionState: Equatable {
    case normal
    case disabled
    case correct
}

/// 厚卡紙卡片：一律有看得見的邊框；正確答案加粗；正在播聲音時換底色並加聲波圖示（不和答案混淆）。
struct CardChrome: ViewModifier {
    var state: OptionState = .normal
    var isHighlighted = false
    /// 還不能點時變淡一層，和二階的卡片一樣。
    var dimmed = false

    func body(content: Content) -> some View {
        content
            .background {
                PaperSheet(shape: RoundedRectangle(cornerRadius: Theme.cardRadius),
                           face: isHighlighted ? Theme.speaking : PaperCutTheme.card)
            }
            .overlay(RoundedRectangle(cornerRadius: Theme.cardRadius)
                .stroke(state == .correct ? Theme.ink : Theme.cardStroke, lineWidth: state == .correct ? 4 : 2))
            .overlay(alignment: .topTrailing) {
                if isHighlighted {
                    // 圖示固定大小：跟著系統字級放大會蓋到卡片上的動物。
                    Image(systemName: "speaker.wave.2.fill").font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(Theme.ink).padding(8)
                        .accessibilityHidden(true)
                }
            }
            .compositingGroup()
            .opacity(state == .disabled ? 0.35 : dimmed ? Theme.waitingOpacity : 1)
            // 變淡時墊一張不透明的紙，背景的雲和山丘才不會透出來。
            .background(dimmed ? PaperCutTheme.card : .clear, in: RoundedRectangle(cornerRadius: Theme.cardRadius))
    }
}

/// 停用時不自動變淡。`.plain` 會自己再淡一層，卡片就看不清楚；要不要變淡由各畫面決定。
struct OptionButtonStyle: ButtonStyle {
    /// 按住時的透明度；1 是不變。
    var pressedOpacity: Double = 1

    func makeBody(configuration: Configuration) -> some View {
        configuration.label.contentShape(Rectangle())
            .opacity(configuration.isPressed ? pressedOpacity : 1)
    }
}

/// 吉祥物「點點」（學習夥伴）：珊瑚色圓機器人、胸前愛心燈。Asset Catalog 讀不到時退回幾何暫代圖。
struct DianDian: View {
    enum Pose {
        case normal
        case cheer

        var assetKey: String {
            switch self {
            case .normal: "char_diandian"
            case .cheer: "char_diandian_cheer"
            }
        }
    }

    var pose: Pose = .normal
    var size: CGFloat = 52

    var body: some View {
        Group {
            if let image = ArtResources.image(named: pose.assetKey) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
            } else {
                DrawnDianDian(size: size)
            }
        }
        .accessibilityIgnoresInvertColors()
        .frame(width: size, height: size)
        .accessibilityElement(children: .ignore)
        .accessibilityAddTraits(.isImage)
        .accessibilityLabel("點點")
    }
}

private struct DrawnDianDian: View {
    let size: CGFloat

    var body: some View {
        ZStack {
            Circle().fill(Theme.diandian)
            HStack(spacing: size * 0.22) {
                Circle().fill(Theme.ink).frame(width: size * 0.12)
                Circle().fill(Theme.ink).frame(width: size * 0.12)
            }
            .offset(y: -size * 0.08)
            Image(systemName: "heart.fill")
                .font(.system(size: size * 0.2))
                .foregroundStyle(.white)
                .offset(y: size * 0.24)
        }
        .frame(width: size, height: size)
    }
}

/// 一句話顯示在點點旁白框裡；`showMascot = false` 時只畫對話框（例如完成慶祝頁上方已有大幅點點歡呼圖）。
struct SpeechBubble: View {
    let text: String
    var isSpeaking = false
    var showMascot = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        HStack(alignment: typeSize.isAccessibilitySize ? .top : .center, spacing: 12) {
            if showMascot {
                DianDian(size: 52)
                    .accessibilityHidden(true)
                    .scaleEffect(isSpeaking && !reduceMotion ? 1.08 : 1)
            }
            Text(text)
                .font(PaperCutTheme.font(.title2))
                .foregroundStyle(Theme.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .background {
                    PaperSheet(shape: RoundedRectangle(cornerRadius: Theme.cardRadius), face: PaperCutTheme.plate)
                }
                .overlay(RoundedRectangle(cornerRadius: Theme.cardRadius)
                    .stroke(Theme.action, lineWidth: isSpeaking ? 4 : 1.5))
        }
        .animation(reduceMotion ? nil : .easeOut(duration: 0.25), value: isSpeaking)
        .accessibilityElement(children: .combine)
    }
}

/// 60pt 的小圖示按鈕（🔊、重聽等）。
struct IconButton: View {
    let systemImage: String
    let label: String
    var size: CGFloat = Theme.touch
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.title2)
                .frame(width: size, height: size)
        }
        .buttonStyle(PaperButtonStyle(shape: Circle(), face: PaperCutTheme.card, edge: Theme.cardStroke, depth: 3))
        .accessibilityLabel(label)
    }
}
