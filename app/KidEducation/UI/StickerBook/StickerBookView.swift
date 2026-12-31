import SwiftUI

/// 貼紙簿／探險營地：上方營地、下方收納列。點選放置與拖曳都能擺。
struct StickerBookView: View {
    @Bindable var store: StickerStore
    let onExit: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.forceReduceMotion) private var forceReduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var selectedID: String?
    @State private var drag: DragSession?
    @State private var campFrame = CGRect.zero
    @State private var trayFrame = CGRect.zero

    private var reduceMotionOn: Bool { reduceMotion || forceReduceMotion }

    var body: some View {
        GeometryReader { geometry in
            let trayHeight = trayMinHeight(in: geometry.size)
            VStack(spacing: 10) {
                topBar
                camp
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .frame(minHeight: 220)
                StickerTray(
                    stickerIDs: store.tray,
                    selectedID: selectedID,
                    isEmptyBook: store.data.collected.isEmpty,
                    reduceMotion: reduceMotionOn,
                    onSelect: selectTraySticker,
                    onPlace: { stickerID in
                        selectedID = stickerID
                        placeSelectedAtCenter(campSize: campFrame.size)
                    },
                    onTrayTap: handleTrayTap,
                    onDragChanged: { stickerID, location in
                        beginDrag(stickerID, at: location, fromTray: true)
                    },
                    onDragEnded: { stickerID, location in
                        finishDrag(stickerID, at: location, fromTray: true)
                    },
                    onDragCancelled: cancelDrag
                )
                .frame(minHeight: trayHeight)
                .background(frameReader { trayFrame = $0 })
            }
            .padding(.horizontal, 12)
            .padding(.bottom, 10)
            .coordinateSpace(name: "stickerBook")
            .overlay { dragPreview }
        }
        .background { PaperBackground(scene: .map) }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("stickerbook.home")
    }

    /// 點一下就離開：擺放位置隨時存好，誤觸也不會遺失，不必像遊戲關卡那樣長按。
    private var closeButton: some View {
        Button(action: onExit) {
            Image(systemName: "xmark")
                .font(.title2.bold())
                .frame(width: Theme.touch, height: Theme.touch)
        }
        .buttonStyle(PaperButtonStyle(shape: Circle(), face: PaperCutTheme.card, edge: Theme.cardStroke, depth: 3))
        .accessibilityLabel(StickerBookCopy.closeLabel)
        .accessibilityHint(StickerBookCopy.closeHint)
        .accessibilityIdentifier("stickerbook.close")
    }

    private var topBar: some View {
        HStack {
            closeButton
            Spacer()
        }
        .padding(.top, 4)
    }

    private var camp: some View {
        GeometryReader { geometry in
            let size = geometry.size
            ZStack {
                StickerCampScenery()
                Color.clear
                    .contentShape(Rectangle())
                    .gesture(
                        SpatialTapGesture().onEnded { event in
                            handleCampTap(event.location, campSize: size)
                        }
                    )
                    .accessibilityElement()
                    .accessibilityLabel(StickerBookCopy.campLabel)
                    .accessibilityHint(StickerBookCopy.campHint)
                    .accessibilityIdentifier("stickerbook.camp")
                    .accessibilityAddTraits(.isButton)
                    .accessibilityAction(.default) { placeSelectedAtCenter(campSize: size) }
                ForEach(store.data.placements, id: \.stickerID) { placement in
                    placedSticker(placement, campSize: size)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 24))
            .overlay(RoundedRectangle(cornerRadius: 24).strokeBorder(PaperCutTheme.signEdge, lineWidth: 3))
            .background(frameReader { campFrame = $0 })
        }
    }

    private func placedSticker(_ placement: StickerPlacement, campSize: CGSize) -> some View {
        let selected = selectedID == placement.stickerID
        let dragging = drag?.stickerID == placement.stickerID
        let point = StickerBookLayout.displayPoint(x: placement.x, y: placement.y, campSize: campSize)
        return StickerArtwork(stickerID: placement.stickerID)
            .padding(4)
            .overlay {
                if selected {
                    RoundedRectangle(cornerRadius: 14)
                        .strokeBorder(Theme.ink, lineWidth: 4)
                }
            }
            .scaleEffect(selected && !reduceMotionOn ? 1.06 : 1)
            .frame(minWidth: Theme.touch, minHeight: Theme.touch)
            .contentShape(Rectangle())
            .opacity(dragging ? 0.2 : 1)
            .position(point)
            .onTapGesture { selectPlacedSticker(placement.stickerID) }
            .gesture(placedDrag(placement.stickerID))
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(StickerBookCopy.stickerName(placement.stickerID))
            .accessibilityHint(StickerBookCopy.placedHint(for: placement.stickerID))
            .accessibilityAddTraits(.isButton)
            .accessibilityIdentifier("sticker.placed.\(placement.stickerID)")
            .accessibilityAction(.default) { selectPlacedSticker(placement.stickerID) }
            .accessibilityAction(named: StickerBookCopy.returnAction) {
                _ = store.returnToTray(placement.stickerID)
                if selectedID == placement.stickerID { selectedID = nil }
            }
            .accessibilityAction(named: StickerBookCopy.moveLeft) {
                nudge(placement.stickerID, dx: -StickerBookLayout.moveStep, dy: 0, campSize: campSize)
            }
            .accessibilityAction(named: StickerBookCopy.moveRight) {
                nudge(placement.stickerID, dx: StickerBookLayout.moveStep, dy: 0, campSize: campSize)
            }
            .accessibilityAction(named: StickerBookCopy.moveUp) {
                nudge(placement.stickerID, dx: 0, dy: -StickerBookLayout.moveStep, campSize: campSize)
            }
            .accessibilityAction(named: StickerBookCopy.moveDown) {
                nudge(placement.stickerID, dx: 0, dy: StickerBookLayout.moveStep, campSize: campSize)
            }
            .accessibilityAdjustableAction { direction in
                switch direction {
                case .increment:
                    nudge(placement.stickerID, dx: StickerBookLayout.moveStep, dy: 0, campSize: campSize)
                case .decrement:
                    nudge(placement.stickerID, dx: -StickerBookLayout.moveStep, dy: 0, campSize: campSize)
                @unknown default:
                    break
                }
            }
    }

    @ViewBuilder private var dragPreview: some View {
        if let drag {
            StickerArtwork(stickerID: drag.stickerID)
                .position(drag.location)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }

    private func trayMinHeight(in size: CGSize) -> CGFloat {
        typeSize.isAccessibilitySize ? 132 : 108
    }

    private func selectTraySticker(_ stickerID: String) {
        selectedID = selectedID == stickerID ? nil : stickerID
    }

    private func selectPlacedSticker(_ stickerID: String) {
        selectedID = selectedID == stickerID ? nil : stickerID
    }

    private func handleCampTap(_ location: CGPoint, campSize: CGSize) {
        guard let selectedID else { return }
        guard let point = StickerBookLayout.relativePoint(location: location, campSize: campSize) else { return }
        if store.placement(for: selectedID) == nil {
            _ = store.place(selectedID, x: point.x, y: point.y)
        } else {
            _ = store.move(selectedID, x: point.x, y: point.y)
        }
        self.selectedID = nil
    }

    private func handleTrayTap() {
        guard let selectedID, store.placement(for: selectedID) != nil else { return }
        _ = store.returnToTray(selectedID)
        self.selectedID = nil
    }

    private func placeSelectedAtCenter(campSize: CGSize) {
        guard let selectedID else { return }
        let point = StickerBookLayout.center(campSize: campSize)
        if store.placement(for: selectedID) == nil {
            _ = store.place(selectedID, x: point.x, y: point.y)
        } else {
            _ = store.move(selectedID, x: point.x, y: point.y)
        }
        self.selectedID = nil
    }

    private func nudge(_ stickerID: String, dx: Double, dy: Double, campSize: CGSize) {
        guard let placement = store.placement(for: stickerID) else { return }
        let next = StickerBookLayout.nudged(x: placement.x, y: placement.y, dx: dx, dy: dy, campSize: campSize)
        _ = store.move(stickerID, x: next.x, y: next.y)
    }

    private func placedDrag(_ stickerID: String) -> some Gesture {
        DragGesture(minimumDistance: StickerBookLayout.dragSlop, coordinateSpace: .named("stickerBook"))
            .onChanged { value in beginDrag(stickerID, at: value.location, fromTray: false) }
            .onEnded { value in finishDrag(stickerID, at: value.location, fromTray: false) }
    }

    private func beginDrag(_ stickerID: String, at location: CGPoint, fromTray: Bool) {
        selectedID = stickerID
        drag = DragSession(stickerID: stickerID, location: location, fromTray: fromTray)
    }

    private func cancelDrag() {
        drag = nil
        selectedID = nil
    }

    private func finishDrag(_ stickerID: String, at location: CGPoint, fromTray: Bool) {
        defer { cancelDrag() }
        if trayFrame.contains(location) {
            if store.placement(for: stickerID) != nil {
                _ = store.returnToTray(stickerID)
            }
            return
        }
        guard campFrame.contains(location) else { return }
        let local = CGPoint(x: location.x - campFrame.minX, y: location.y - campFrame.minY)
        guard let point = StickerBookLayout.relativePoint(location: local, campSize: campFrame.size) else { return }
        if fromTray || store.placement(for: stickerID) == nil {
            _ = store.place(stickerID, x: point.x, y: point.y)
        } else {
            _ = store.move(stickerID, x: point.x, y: point.y)
        }
    }

    private func frameReader(_ assign: @escaping (CGRect) -> Void) -> some View {
        GeometryReader { geometry in
            Color.clear
                .preference(key: FramePreference.self, value: geometry.frame(in: .named("stickerBook")))
        }
        .onPreferenceChange(FramePreference.self, perform: assign)
    }
}

private struct DragSession: Equatable {
    var stickerID: String
    var location: CGPoint
    var fromTray: Bool
}

private struct FramePreference: PreferenceKey {
    static var defaultValue: CGRect { .zero }

    static func reduce(value: inout CGRect, nextValue: () -> CGRect) {
        value = nextValue()
    }
}
