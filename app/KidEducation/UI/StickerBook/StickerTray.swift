import SwiftUI

/// 下方收納列：只列出已收集、還沒擺上營地的貼紙。
struct StickerTray: View {
    let stickerIDs: [String]
    let selectedID: String?
    let isEmptyBook: Bool
    let reduceMotion: Bool
    let onSelect: (String) -> Void
    let onPlace: (String) -> Void
    let onTrayTap: () -> Void
    let onDragChanged: (String, CGPoint) -> Void
    let onDragEnded: (String, CGPoint) -> Void
    let onDragCancelled: () -> Void

    var body: some View {
        VStack(spacing: 8) {
            if isEmptyBook {
                Text(StickerBookCopy.emptyHint)
                    .font(PaperCutTheme.font(.title3))
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 16)
                    .padding(.top, 14)
                    .accessibilityIdentifier("stickerbook.empty")
            }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(stickerIDs, id: \.self) { stickerID in
                        traySticker(stickerID)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .frame(minHeight: Theme.touch + 16)
            }
            .scrollBounceBehavior(.basedOnSize, axes: .horizontal)
            .clipShape(RoundedRectangle(cornerRadius: 22))
        }
        .frame(maxWidth: .infinity)
        .background {
            PaperSheet(shape: RoundedRectangle(cornerRadius: 22), face: PaperCutTheme.plate, edge: PaperCutTheme.edge, depth: 4)
        }
        .overlay(RoundedRectangle(cornerRadius: 22).strokeBorder(Theme.cardStroke, lineWidth: 2))
        .contentShape(RoundedRectangle(cornerRadius: 22))
        .onTapGesture(perform: onTrayTap)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(StickerBookCopy.trayLabel)
        .accessibilityHint(StickerBookCopy.trayHint)
        .accessibilityIdentifier("stickerbook.tray")
        .accessibilityAction(named: StickerBookCopy.returnAction, onTrayTap)
    }

    private func traySticker(_ stickerID: String) -> some View {
        let selected = selectedID == stickerID
        return StickerArtwork(stickerID: stickerID, size: StickerBookLayout.trayStickerSize)
            .padding(6)
            .background {
                RoundedRectangle(cornerRadius: 16)
                    .fill(selected ? Theme.speaking : PaperCutTheme.card)
            }
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .strokeBorder(selected ? Theme.ink : Theme.cardStroke, lineWidth: selected ? 4 : 2)
            )
            .scaleEffect(selected && !reduceMotion ? 1.06 : 1)
            .frame(minWidth: Theme.touch, minHeight: Theme.touch)
            .contentShape(RoundedRectangle(cornerRadius: 16))
            .overlay { dragLayer(stickerID) }
            .onTapGesture { onSelect(stickerID) }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(StickerBookCopy.stickerName(stickerID))
            .accessibilityHint(StickerBookCopy.trayHint(for: stickerID))
            .accessibilityAddTraits(.isButton)
            .accessibilityIdentifier("sticker.tray.\(stickerID)")
            .accessibilityAction(.default) { onSelect(stickerID) }
            .accessibilityAction(named: StickerBookCopy.placeAction) { onPlace(stickerID) }
    }

    /// 蓋在貼紙上接手勢的透明層；把貼紙裡的位置換成整個貼紙簿的位置。
    private func dragLayer(_ stickerID: String) -> some View {
        GeometryReader { geometry in
            let origin = geometry.frame(in: .named("stickerBook")).origin
            StickerTrayPan(
                onChanged: { onDragChanged(stickerID, CGPoint(x: origin.x + $0.x, y: origin.y + $0.y)) },
                onEnded: { onDragEnded(stickerID, CGPoint(x: origin.x + $0.x, y: origin.y + $0.y)) },
                onCancelled: onDragCancelled
            )
        }
    }
}
