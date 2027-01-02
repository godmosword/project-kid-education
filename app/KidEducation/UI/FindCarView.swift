import SwiftUI

/// 一階：聽聲音找注音（舊題型是找車車）。2–3 張超大卡，只點擊。
struct FindCarView: View {
    let store: GameStore
    /// 有值時在喇叭旁邊放「玩合體」；離底部的「下一個」遠一點，減少誤觸。
    var onMerge: (() -> Void)?
    let focus: AccessibilityFocusState<GameFocus?>.Binding

    var body: some View {
        VStack(spacing: 12) {
            heading
            PaperListenButton(isPlaying: store.isPlaying, action: store.replay)
                .frame(maxWidth: .infinity)
                .overlay(alignment: .trailing) {
                    if let onMerge { mergeButton(onMerge) }
                }
            options
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("findcar.home")
    }

    /// 回饋直接換掉題目文字，不另外佔位置，小螢幕也放得下（和二階一樣）。
    @ViewBuilder private var heading: some View {
        Text(store.feedback ?? store.promptText)
            .font(PaperCutTheme.font(.title))
            .foregroundStyle(Theme.ink)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, minHeight: 44)
            .accessibilityAddTraits(.isHeader)
            .accessibilityIdentifier(store.feedback == nil ? "findcar.prompt" : "feedback")
            .accessibilityFocused(focus, equals: .prompt)
        if store.needsVoice {
            Text("聽不到聲音？請大人在「設定」安裝中文（台灣）語音")
                .font(PaperCutTheme.font(.body))
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
        }
    }

    @ViewBuilder private var options: some View {
        let ids = store.round.options
        if store.round.prompt != .symbol {
            VStack(spacing: ids.count == 3 ? 8 : 12) {
                ForEach(ids, id: \.self) { optionButton($0) }
            }
        } else {
            VStack(spacing: 12) {
                HStack(spacing: 12) {
                    ForEach(ids.prefix(2), id: \.self) { optionButton($0) }
                }
                // 注音是固定字級，輔助使用字級也維持上二下一；改直排反而會把第三張擠出小螢幕。
                // 第三張放在下面中間，和上面的卡片一樣寬：內容區最寬 700，左右各留 20。
                if ids.count == 3 {
                    optionButton(ids[2])
                        .containerRelativeFrame(.horizontal) { width, _ in (min(width, 700) - 40 - 12) / 2 }
                }
            }
        }
    }

    private func mergeButton(_ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 2) {
                Image(systemName: "link").font(.title2.bold())
                Text("玩合體").font(PaperCutTheme.font(.headline))
            }
            .frame(width: 84, height: 72)
        }
        .buttonStyle(PaperButtonStyle(shape: RoundedRectangle(cornerRadius: Theme.cardRadius),
                                      face: PaperCutTheme.green, edge: PaperCutTheme.greenEdge))
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .accessibilityIdentifier("game.toMerge")
    }

    private func optionButton(_ id: String) -> some View {
        let hinting = store.visibleHint == id
        // 語音還在唸時點了沒有作用，先變淡，孩子才不會以為壞掉；答對後由 `state` 決定濃淡。
        let waiting = store.inputLocked && store.outcome == nil
        // 喇叭只亮在答對的卡：答錯後唸的是正解，亮在點錯的卡上會讓孩子配錯音。
        let speaking = store.selected == id && store.outcome != nil && store.isPlaying
        return Button { store.select(id) } label: {
            face(of: id)
                .modifier(CardChrome(state: state(for: id), isHighlighted: speaking,
                                     dimmed: waiting))
                .overlay { if hinting { HintMark() } }
                .modifier(Wobble(count: store.hintCounts[id] ?? 0))
        }
        .buttonStyle(OptionButtonStyle())
        .disabled(store.outcome != nil || waiting)
        .accessibilityLabel(name(of: id))
        .accessibilityValue(hinting ? "點這個" : "")
        .accessibilityIdentifier("option.\(id)")
    }

    @ViewBuilder private func face(of id: String) -> some View {
        if store.round.prompt == .symbol {
            VStack(spacing: 2) {
                // 動物只看卡片的位置，和答案無關；VoiceOver 只唸注音。
                Image(animal(of: id))
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: .infinity)
                    .accessibilityIgnoresInvertColors()
                    .accessibilityHidden(true)
                Text(store.glyph(of: id))
                    .font(PaperCutTheme.fixedFont(size: 60))
                    .foregroundStyle(Theme.ink)
                    .frame(height: 66)
            }
            .padding(.top, 8)
            .padding(.bottom, 4)
            .frame(maxWidth: .infinity)
            .containerRelativeFrame(.vertical) { height, _ in cardHeight(in: height) }
        } else {
            let compact = store.round.options.count == 3
            CarPlaceholderView(characterID: id, plate: name(of: id), highlighted: store.selected == id && store.outcome != nil,
                               compact: compact)
                .frame(maxWidth: .infinity, minHeight: compact ? 112 : 168)
        }
    }

    private func animal(of id: String) -> String {
        let index = store.round.options.firstIndex(of: id) ?? 0
        return ArtResources.cardAnimals[index % ArtResources.cardAnimals.count]
    }

    /// 上下兩排卡片用掉剩下的高度：扣掉題目 44、喇叭 88、間距 36、上下留白 24。
    /// 缺中文語音時多一段提示，改用最小高度；小螢幕仍要捲一點。
    private func cardHeight(in height: CGFloat) -> CGFloat {
        if store.needsVoice { return Theme.optionCard }
        return min(max((height - 192) / 2, Theme.optionCard), 200)
    }

    /// 找注音唸發音字（玻），不唸字形；找車車是車牌上的詞。
    private func name(of id: String) -> String {
        if store.round.prompt == .symbol { return store.spokenName(of: id) }
        let character = store.episode.character(id: id)
        return store.episode.word(id: character?.vehicleWord ?? "")?.text ?? character?.name ?? id
    }

    private func state(for id: String) -> OptionState {
        switch store.outcome {
        case .success(let selected)?:
            return selected == id ? .correct : .disabled
        default:
            return .normal
        }
    }
}

/// 答錯後指出正解：粗框加手指。不靠動畫，減少動態效果時也看得到。
private struct HintMark: View {
    var body: some View {
        RoundedRectangle(cornerRadius: Theme.cardRadius)
            .stroke(Theme.action, lineWidth: 5)
            .overlay(alignment: .topLeading) {
                Image(systemName: "hand.point.down.fill")
                    .font(.system(size: 26, weight: .bold))
                    .foregroundStyle(Theme.action)
                    .padding(8)
            }
            .accessibilityHidden(true)
    }
}
