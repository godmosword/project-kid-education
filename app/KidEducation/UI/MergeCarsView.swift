import SwiftUI

/// 二階「注音合體」：左邊狐狸拿聲母、右邊小熊拿韻母，先左後右各點一下。
struct MergeCarsView: View {
    let store: MergeStore
    let stationTitle: String
    let onPlayAgain: () -> Void
    /// 長按 X：回地圖。
    let onExit: () -> Void
    /// 完成頁的主按鈕：下一站，最後一站是回地圖。
    let onNext: () -> Void
    var onCelebrate: () -> Void = {}
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    @AccessibilityFocusState private var focus: GameFocus?
    /// VoiceOver 焦點已經處理過的題號。-1 是還沒有：第 1 題也要移到題目，否則焦點會停在最前面的 X，點兩下就離開了。
    @State private var handledRound = -1

    var body: some View {
        VStack(spacing: 0) {
            GameTopBar(current: store.phase == .celebrate ? store.roundCount : store.roundIndex,
                       total: store.roundCount, onExit: onExit, onExitHint: store.sayExitHint,
                       onReplay: store.phase == .celebrate ? nil : { store.replay() })
            ScrollView {
                content
                    .padding(.horizontal, 20)
                    .padding(.vertical, 8)
                    .frame(maxWidth: 700)
                    .frame(maxWidth: .infinity)
            }
            bottomBar
        }
        .background { PaperBackground(scene: .game) }
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.25), value: store.roundIndex)
        .onAppear {
            handledRound = -1
            store.start()
            if store.phase == .celebrate { onCelebrate() }
        }
        .onChange(of: store.phase) { _, phase in
            if phase == .celebrate { onCelebrate() }
        }
        .onChange(of: store.isPlaying) { _, playing in
            guard !playing, let target = GameFocus.afterSpeech(phase: store.phase, round: store.roundIndex,
                                                               handledRound: handledRound, isMerged: store.isMerged)
            else { return }
            handledRound = store.roundIndex
            focus = target
        }
        .onDisappear { store.pause() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { store.resume() } else { store.pause() }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("merge.classroom")
    }

    @ViewBuilder private var content: some View {
        switch store.phase {
        case .play:
            VStack(spacing: 12) {
                heading
                if store.needsVoice, !store.isMerged {
                    InstallVoiceHint().accessibilitySortPriority(4)
                }
                // 沒有語音時大喇叭按了沒聲音，位置讓給提示，小螢幕才放得下兩張卡；頂列仍可按。
                if !typeSize.isAccessibilitySize, !store.needsVoice { listenButton }
                if store.isMerged { result } else { cars }
            }
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("merge.home")
        case .celebrate:
            CelebrationView(
                stars: store.starsEarned,
                title: stationTitle,
                learnedGlyphs: [store.glyph(of: store.round.initialCar), store.glyph(of: store.round.finalCar)],
                focus: $focus
            )
        }
    }

    /// 回饋直接換掉題目文字，不另外佔位置，小螢幕也放得下。
    /// 大字級的題目是兩行、回饋只有一行，所以作答中一律留著題目的高度，卡片才不會上下跳。
    private var heading: some View {
        ZStack {
            if !store.isMerged {
                headingText(store.promptText).hidden().accessibilityHidden(true)
            }
            headingText(store.feedback ?? store.promptText)
                .accessibilityLabel(store.spokenFeedback ?? store.spokenPrompt)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier(store.feedback == nil ? "merge.prompt" : "feedback")
                .accessibilityFocused($focus, equals: .prompt)
                .accessibilitySortPriority(5)
        }
    }

    private func headingText(_ text: String) -> some View {
        Text(text)
            .font(PaperCutTheme.font(.title))
            .foregroundStyle(Theme.ink)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, minHeight: 44)
    }

    private var listenButton: some View {
        PaperListenButton(isPlaying: store.isPlaying, action: store.replay)
            .accessibilitySortPriority(4)
    }

    private var cars: some View {
        HStack(spacing: 16) {
            Button(action: store.selectInitial) {
                card(.initial, store.round.initialCar, mark: store.initialSelected ? .selected : .yourTurn)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("左邊的注音，\(store.spokenName(of: store.round.initialCar))")
            .accessibilityAddTraits(store.initialSelected ? .isSelected : [])
            .accessibilityIdentifier("merge.initial.\(store.round.initialCar)")
            .accessibilitySortPriority(3)
            VStack(spacing: 16) {
                ForEach(Array(store.finals.enumerated()), id: \.element) { index, car in
                    Button { store.selectFinal(car) } label: {
                        card(.final, car, mark: store.finalsAreNext ? .yourTurn : .none, dimmed: store.finalsLocked)
                    }
                    .buttonStyle(OptionButtonStyle(pressedOpacity: 0.8))
                    .disabled(store.finalsLocked)
                    .accessibilityLabel("右邊的注音，\(store.spokenName(of: car))")
                    .accessibilityIdentifier("merge.final.\(car)")
                    .accessibilitySortPriority(Double(2 - index))
                }
            }
        }
        .accessibilityElement(children: .contain)
    }

    private func card(_ animal: MergeAnimal, _ car: String, mark: MergeCardMark, dimmed: Bool = false) -> some View {
        let small = typeSize.isAccessibilitySize
        return MergeAnimalFace(animal: animal, glyph: store.glyph(of: car), animalHeight: small ? 32 : 64)
            .padding(small ? 4 : 10)
            .frame(maxWidth: .infinity, minHeight: small ? 96 : Theme.optionCard)
            .modifier(MergeCardChrome(mark: mark, dimmed: dimmed))
            .modifier(Wobble(count: store.wobbles[car] ?? 0))
    }

    private var result: some View {
        let summoning = store.summonStickerID != nil
        let compact = typeSize.isAccessibilitySize
        return VStack(spacing: summoning ? 4 : 8) {
            MergedAnimalsView(
                initial: store.glyph(of: store.round.initialCar),
                final: store.glyph(of: store.round.finalCar),
                height: summoning ? (compact ? 84 : 108) : 150
            )
            Text(store.syllable?.zhuyin ?? "")
                .font(PaperCutTheme.fixedFont(size: summoning ? (compact ? 40 : 52) : 72))
                .foregroundStyle(Theme.ink)
            if let word = store.word {
                Text(word.text).font(PaperCutTheme.font(.title)).foregroundStyle(Theme.ink)
            }
            if let stickerID = store.summonStickerID, let entry = store.summonEntry {
                SummonView(
                    stickerID: stickerID,
                    motion: entry.motion,
                    height: compact ? 80 : 112
                )
            }
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(store.resultLabel)
        .accessibilityIdentifier("merge.result")
        .accessibilityFocused($focus, equals: .result)
    }

    @ViewBuilder private var bottomBar: some View {
        VStack(spacing: 8) {
            if store.phase == .celebrate {
                CelebrationButtons(
                    next: .init(title: store.hasNextStation ? "下一站" : "回地圖",
                                systemImage: store.hasNextStation ? "arrow.right" : "map.fill",
                                id: "merge.next", action: onNext),
                    again: .init(title: "再玩合體", systemImage: "arrow.clockwise", id: "merge.playAgain", action: onPlayAgain)
                )
            } else if store.canAdvance {
                PrimaryButton(title: store.roundIndex + 1 == store.roundCount ? "完成" : "下一個",
                              systemImage: "arrow.right", action: store.advance)
                    .accessibilityIdentifier("unit.next")
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 12)
        .frame(minHeight: Theme.touch + 24)
    }
}

private enum MergeCardMark {
    case none, yourTurn, selected
}

/// 「輪到我」是虛線粗框加手指，「已選」是實線粗框加箭頭。兩者都不靠動畫，也不借用答對與播放中的樣式。
private struct MergeCardChrome: ViewModifier {
    let mark: MergeCardMark
    /// 還不能點時變淡一層。
    var dimmed = false

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: Theme.cardRadius)
        content
            .background { PaperSheet(shape: shape, face: mark == .selected ? Theme.neutralRetry : PaperCutTheme.card) }
            .overlay {
                switch mark {
                case .none: shape.stroke(Theme.cardStroke, lineWidth: 2)
                case .yourTurn: shape.stroke(Theme.action, style: StrokeStyle(lineWidth: 4, dash: [10, 6]))
                case .selected: shape.stroke(Theme.action, lineWidth: 5)
                }
            }
            .overlay(alignment: .topTrailing) {
                if mark != .none {
                    Image(systemName: mark == .yourTurn ? "hand.point.up.left.fill" : "arrow.right.circle.fill")
                        .font(.system(size: 26, weight: .bold))
                        .foregroundStyle(Theme.action)
                        .padding(6)
                        .accessibilityHidden(true)
                }
            }
            .compositingGroup()
            .opacity(dimmed ? Theme.waitingOpacity : 1)
            // 變淡時墊一張不透明的紙，背景的雲和山丘才不會透出來。
            .background(PaperCutTheme.card, in: shape)
            .contentShape(shape)
    }
}

/// 次數一變就左右輕晃一次；減少動態效果時不動。
struct Wobble: ViewModifier {
    let count: Int
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        if reduceMotion {
            content
        } else {
            content.keyframeAnimator(initialValue: CGFloat.zero, trigger: count) { view, x in
                view.offset(x: x)
            } keyframes: { _ in
                Self.track
            }
        }
    }

    /// 最後一格用線性，時間到剛好回到 0；彈簧只給 0.2 秒會停在半路，卡片就偏左。
    nonisolated static var track: KeyframeTrack<CGFloat, CGFloat, some KeyframeTrackContent<CGFloat>> {
        KeyframeTrack {
            LinearKeyframe(-8, duration: 0.09)
            LinearKeyframe(8, duration: 0.14)
            LinearKeyframe(-5, duration: 0.12)
            LinearKeyframe(0, duration: 0.12)
        }
    }
}
