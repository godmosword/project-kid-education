import SwiftUI

struct ProgressDots: View {
    let current: Int
    let total: Int

    var body: some View {
        HStack(spacing: 6) {
            ForEach(0..<total, id: \.self) { index in
                Capsule().fill(index <= current ? Theme.ink : Theme.neutralRetry).frame(width: 18, height: 8)
            }
        }
        .accessibilityElement()
        .accessibilityLabel("第 \(current + 1) 關，共 \(total) 關")
    }
}

struct HoldToExitButton: View {
    let action: () -> Void
    /// 沒按滿就放手：畫面顯示「按住不放」，同時請外面念出來。
    let onShortPress: () -> Void
    var identifier = "unit.exit"
    @State private var holding = false
    @State private var showHint = false
    /// 這次按壓已經按滿、離開了。放手時就不用再教「按住不放」。
    @State private var completed = false
    @State private var hintToken = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            PaperSheet(shape: Circle(), edge: Theme.cardStroke, depth: 3)
            Circle().strokeBorder(Theme.cardStroke, lineWidth: 2)
            Circle()
                .trim(from: 0, to: holding ? 1 : 0)
                .stroke(Theme.ink, lineWidth: 4)
                .rotationEffect(.degrees(-90))
                .animation(holding ? .linear(duration: 1.5) : (reduceMotion ? nil : .easeOut(duration: 0.2)), value: holding)
            Image(systemName: "xmark").font(.title2.bold()).foregroundStyle(Theme.ink)
        }
        .frame(width: Theme.touch, height: Theme.touch)
        .contentShape(Circle())
        .onLongPressGesture(minimumDuration: 1.5, maximumDistance: 80, perform: complete) { pressing in
            holding = pressing
            if pressing { completed = false } else if !completed { flashHint() }
        }
        .overlay(alignment: .leading) {
            if showHint {
                Text(GuideLine.holdToExit.text)
                    .font(PaperCutTheme.font(.headline))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 10).padding(.vertical, 6)
                    .background(Theme.ink, in: Capsule())
                    .fixedSize()
                    // 放在 X 右邊，只蓋到進度點；放下面會和題目的字疊在一起。
                    .offset(x: Theme.touch + 8)
                    .accessibilityHidden(true)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("離開")
        .accessibilityHint("馬上回地圖")
        .accessibilityAddTraits(.isButton)
        .accessibilityIdentifier(identifier)
        // 長按是防止手指誤觸；VoiceOver、切換控制要先選到再啟動，直接離開就好。
        .accessibilityAction(.default, action)
    }

    /// 按滿和放手的通知先後不一定，兩種順序都不留提示；離開後按鈕還在畫面上，提示會蓋到下一個畫面的題目。
    private func complete() {
        completed = true
        hintToken += 1
        showHint = false
        action()
    }

    private func flashHint() {
        hintToken += 1
        let token = hintToken
        showHint = true
        onShortPress()
        Task {
            try? await Task.sleep(for: .seconds(2))
            if token == hintToken { showHint = false }
        }
    }
}
