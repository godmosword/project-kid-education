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

/// 選項卡的狀態：一般、停用（選錯後變淡）、正確答案（✓）、孩子選的（沒有對錯時）。
enum OptionState: Equatable {
    case normal
    case disabled
    case correct
    case chosen
}

/// 厚卡紙卡片：一律有看得見的邊框；正確答案加粗；正在播聲音時換底色並加聲波圖示（不和答案混淆）。
struct CardChrome: ViewModifier {
    var state: OptionState = .normal
    var isHighlighted = false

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
            .opacity(state == .disabled ? 0.35 : 1)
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

/// 卡上的標記：✓ 只給正確答案；沒有對錯時標「你選的」。
struct OptionMark: View {
    let state: OptionState

    var body: some View {
        switch state {
        case .correct:
            Image(systemName: "checkmark.circle.fill").font(.title2).foregroundStyle(Theme.ink)
                .accessibilityLabel("答案")
        case .chosen:
            Text("你選的").font(PaperCutTheme.font(.headline)).foregroundStyle(Theme.ink)
                .padding(.horizontal, 10).padding(.vertical, 4)
                .background(Theme.neutralRetry, in: Capsule())
        default:
            EmptyView()
        }
    }
}

/// 一張選項卡：圖＋文字＋標記。最大字級時整列直排、撐滿寬度。
struct OptionCard: View {
    let option: Option
    var state: OptionState = .normal
    var isHighlighted = false
    /// 一列排三張的小卡（沙盒反應）：最小 88，不是 140。
    var compact = false
    let onSelect: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Button(action: onSelect) {
            VStack(spacing: 8) {
                if option.image != nil { ArtView(key: option.image, size: 56) }
                Text(option.label.zhHant)
                    .font(PaperCutTheme.font(.title2))
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                OptionMark(state: state)
            }
            .padding(12)
            .frame(minWidth: compact ? 88 : Theme.optionCard, maxWidth: typeSize.isAccessibilitySize || compact ? .infinity : nil,
                   minHeight: compact ? 88 : Theme.optionCard)
            .modifier(CardChrome(state: state, isHighlighted: isHighlighted))
        }
        .buttonStyle(.plain)
        .disabled(state == .disabled)
        .accessibilityLabel(option.a11yLabel.map { "\(option.label.zhHant)，\($0)" } ?? option.label.zhHant)
        .accessibilityAddTraits(state == .correct || state == .chosen ? .isSelected : [])
        .accessibilityIdentifier("option.\(option.id)")
    }
}

/// 有聲音的選項（第 1 關）：一整列，圖、字、重聽鈕在同一個框裡。
/// 聲音播過之後，把聲音裡的話寫在卡上（CRITICAL-9：沒有語音也看得到）。
struct SoundOptionRow: View {
    let option: Option
    let state: OptionState
    let heard: Bool
    let isHighlighted: Bool
    let onSelect: () -> Void
    let onPlay: () -> Void

    var body: some View {
        HStack(spacing: 8) {
            Button(action: onSelect) {
                HStack(spacing: 12) {
                    if option.image != nil { ArtView(key: option.image, size: 48) }
                    VStack(alignment: .leading, spacing: 4) {
                        Text(option.label.zhHant).font(PaperCutTheme.font(.title2)).foregroundStyle(Theme.ink)
                        if heard, let script = option.soundScript {
                            Text("「\(script)」").font(PaperCutTheme.font(.title3)).foregroundStyle(Theme.ink)
                        }
                    }
                    Spacer(minLength: 0)
                    OptionMark(state: state)
                }
                .frame(maxWidth: .infinity, minHeight: Theme.touch, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(state == .disabled)
            .accessibilityLabel(option.a11yLabel.map { "\(option.label.zhHant)，\($0)" } ?? option.label.zhHant)
            .accessibilityAddTraits(state == .correct || state == .chosen ? .isSelected : [])
            .accessibilityIdentifier("option.\(option.id)")
            IconButton(systemImage: "play.circle.fill", label: "再聽一次\(option.label.zhHant)", action: onPlay)
                .disabled(state == .disabled)
                .accessibilityIdentifier("option.\(option.id).play")
        }
        .padding(12)
        .modifier(CardChrome(state: state, isHighlighted: isHighlighted))
    }
}

/// 一排選項：iPhone 直向放不下時自動改成直排；最大字級時一律整列直排。
struct OptionGrid<Card: View>: View {
    let options: [Option]
    let card: (Option) -> Card
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if typeSize.isAccessibilitySize {
            VStack(spacing: 12) { ForEach(options, id: \.id, content: card) }
        } else {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 12) { ForEach(options, id: \.id, content: card) }
                LazyVGrid(columns: [GridItem(.adaptive(minimum: Theme.optionCard), spacing: 12)], spacing: 12) {
                    ForEach(options, id: \.id, content: card)
                }
            }
        }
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
