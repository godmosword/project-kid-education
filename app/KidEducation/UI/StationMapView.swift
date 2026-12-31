import SwiftUI

/// 地圖上的一站，對應 `content/episodes/` 的一集。
struct Station: Identifiable, Hashable {
    let id: String
    let number: Int
    /// 這站要學的注音，寫在站牌上。
    let glyphs: [String]
    let findCarDone: Bool
    /// 這站沒有合體時是 nil。
    let mergeCarsDone: Bool?

    var isDone: Bool { findCarDone && mergeCarsDone != false }

    /// VoiceOver 唸一整句，不唸注音字形。
    var spokenLabel: String {
        var parts = ["第 \(number) 站", findCarDone ? "找注音已完成" : "找注音還沒玩"]
        if let mergeCarsDone { parts.append(mergeCarsDone ? "合體已完成" : "合體還沒玩") }
        return parts.joined(separator: "，")
    }
}

/// 打開 App 的第一個畫面：一條小路和幾塊站牌，全部都能點。第一個沒玩完的站標「玩這站」。
struct StationMapView: View {
    let stations: [Station]
    let speaker: any LineSpeaker
    let onOpen: (String) -> Void
    let onParentGuide: () -> Void
    let onStickerBook: () -> Void
    @Environment(\.scenePhase) private var scenePhase

    private var current: Station? { stations.first { !$0.isDone } }
    private var title: GuideLine { current == nil ? .mapAllDone : .mapPick }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(spacing: 24) {
                    mapActions
                    if current == nil { Bunting() }
                    Text(title.text)
                        .font(PaperCutTheme.font(.title))
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.center)
                        .accessibilityAddTraits(.isHeader)
                        .accessibilityIdentifier("stationmap.title")
                    signs
                    // Grok 的品牌準則要求標示來源；不是按鈕，也沒有連結。
                    Text("插圖：Created with Grok")
                        .font(PaperCutTheme.fixedFont(size: 17))
                        .foregroundStyle(Theme.ink)
                        .accessibilityIdentifier("stationmap.credit")
                }
                .padding(.horizontal, 32)
                .padding(.vertical, 16)
                .frame(maxWidth: 480)
                .frame(maxWidth: .infinity)
            }
            // 站數多或字很大時才捲得動；放得下就不會移動。
            .onAppear { if let current { proxy.scrollTo(current.id, anchor: .center) } }
        }
        // 站牌捲到最上面時不和時鐘、電量疊在一起。
        .safeAreaInset(edge: .top, spacing: 0) { Color.clear.frame(height: 0).background(PaperCutTheme.base) }
        .background { PaperBackground(scene: .map) }
        .task { await speaker.say(title) }
        .onChange(of: scenePhase) { _, phase in
            if phase != .active { speaker.stop() }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("stationmap.home")
    }

    /// 貼紙簿給孩子，沒有家長閘。「給大人」仍是內文字級、石板灰外框。跟著內容捲動，才不會蓋到站牌。
    private var mapActions: some View {
        HStack(alignment: .center, spacing: 12) {
            stickerBookButton
            Spacer(minLength: 8)
            parentButton
        }
        .padding(.bottom, -16)
    }

    private var stickerBookButton: some View {
        Button(action: onStickerBook) {
            StickerBookIcon()
        }
        .buttonStyle(PaperButtonStyle(shape: RoundedRectangle(cornerRadius: 18),
                                      face: PaperCutTheme.card, edge: PaperCutTheme.greenEdge, depth: 3))
        .accessibilityLabel(StickerBookCopy.openLabel)
        .accessibilityHint(StickerBookCopy.openHint)
        .accessibilityIdentifier("stickerbook.open")
    }

    /// 給家長的入口：內文字級、石板灰外框，不用遊戲按鈕的亮橘。
    private var parentButton: some View {
        Button(action: onParentGuide) {
            Text("給大人")
                .font(PaperCutTheme.font(.body))
                .padding(.horizontal, 14)
                .frame(minWidth: Theme.touch, minHeight: Theme.touch)
        }
        .buttonStyle(PaperButtonStyle(shape: Capsule(), face: PaperCutTheme.card, edge: Theme.parent, depth: 3))
        .accessibilityHint("給家長的說明和隱私權政策")
        .accessibilityIdentifier("parent.open")
    }

    private var signs: some View {
        VStack(spacing: 36) {
            ForEach(stations) { station in
                Button { onOpen(station.id) } label: {
                    StationSign(station: station, isCurrent: station == current)
                }
                .buttonStyle(PaperButtonStyle(shape: RoundedRectangle(cornerRadius: Theme.cardRadius),
                                              face: PaperCutTheme.card, edge: PaperCutTheme.signEdge,
                                              touchOutset: CGSize(width: 16, height: 22)))
                .anchorPreference(key: SignCenters.self, value: .center) { [$0] }
                .frame(maxWidth: .infinity, alignment: station.number.isMultiple(of: 2) ? .trailing : .leading)
                .accessibilityLabel(station.spokenLabel)
                .accessibilityValue(station == current ? "玩這站" : "")
                .accessibilityIdentifier("station.\(station.id)")
            }
        }
        .padding(.top, 12)
        .backgroundPreferenceValue(SignCenters.self) { centers in
            GeometryReader { geometry in
                Trail(points: centers.map { geometry[$0] })
            }
            .accessibilityHidden(true)
        }
    }
}

/// 站牌的中心點，由上到下，小路照這個順序連起來。
private struct SignCenters: PreferenceKey {
    static var defaultValue: [Anchor<CGPoint>] { [] }

    static func reduce(value: inout [Anchor<CGPoint>], nextValue: () -> [Anchor<CGPoint>]) {
        value += nextValue()
    }
}

/// 站牌：站號、注音、兩個玩法的完成標記。注音和標記是固定字級，大字級時站牌不會變高。
private struct StationSign: View {
    let station: Station
    let isCurrent: Bool

    var body: some View {
        VStack(spacing: 6) {
            HStack(spacing: 6) {
                ForEach(Array(station.glyphs.enumerated()), id: \.offset) { _, glyph in
                    Text(glyph).font(PaperCutTheme.fixedFont(size: 38))
                }
            }
            HStack(spacing: 10) {
                mark("ear.fill", done: station.findCarDone)
                if let done = station.mergeCarsDone { mark("link", done: done) }
            }
        }
        .foregroundStyle(Theme.ink)
        .padding(.horizontal, 16)
        .frame(minWidth: 204, minHeight: 116)
        .overlay {
            if isCurrent {
                RoundedRectangle(cornerRadius: Theme.cardRadius).stroke(Theme.action, lineWidth: 5)
            }
        }
        .overlay(alignment: .topLeading) {
            Text("\(station.number)")
                .font(PaperCutTheme.fixedFont(size: 22))
                .frame(width: 40, height: 40)
                .background(PaperCutTheme.orange, in: Circle())
                .overlay(Circle().strokeBorder(PaperCutTheme.orangeEdge, lineWidth: 2))
                .offset(x: -16, y: -18)
        }
        .overlay(alignment: .topTrailing) {
            if isCurrent {
                HStack(spacing: 4) {
                    Image(systemName: "hand.point.down.fill").font(.system(size: 18, weight: .bold))
                    Text("玩這站").font(PaperCutTheme.fixedFont(size: 18))
                }
                .padding(.horizontal, 10)
                .frame(height: 36)
                .background(PaperCutTheme.orange, in: Capsule())
                .overlay(Capsule().strokeBorder(PaperCutTheme.orangeEdge, lineWidth: 2))
                .offset(x: 10, y: -22)
            }
        }
    }

    /// 玩過：黃底加 ✓；還沒玩：只有圖示。不做成按鈕的樣子，免得孩子以為要點它。
    private func mark(_ systemImage: String, done: Bool) -> some View {
        HStack(spacing: 4) {
            Image(systemName: systemImage)
            if done { Image(systemName: "checkmark") }
        }
        .font(.system(size: 18, weight: .bold))
        .opacity(done ? 1 : 0.6)
        .padding(.horizontal, 10)
        .frame(height: 30)
        .background(done ? PaperCutTheme.yellow : .clear, in: Capsule())
    }
}

/// 站和站之間的小路，加一條縫線。
private struct Trail: View {
    let points: [CGPoint]

    var body: some View {
        let path = Path { path in
            guard let first = points.first else { return }
            path.move(to: first)
            for (from, to) in zip(points, points.dropFirst()) {
                let middle = (from.y + to.y) / 2
                path.addCurve(to: to, control1: CGPoint(x: from.x, y: middle), control2: CGPoint(x: to.x, y: middle))
            }
        }
        ZStack {
            path.stroke(PaperCutTheme.trail, style: StrokeStyle(lineWidth: 26, lineCap: .round))
            path.stroke(PaperCutTheme.trailStitch, style: StrokeStyle(lineWidth: 2.5, dash: [9, 9]))
        }
    }
}
