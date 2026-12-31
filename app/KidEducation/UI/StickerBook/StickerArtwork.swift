import SwiftUI

/// 紙雕貼紙：圖本身不加字，白色描邊由程式畫。
struct StickerArtwork: View {
    let stickerID: String
    var size: CGFloat = StickerBookLayout.campStickerSize

    var body: some View {
        Image(stickerID)
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
            .accessibilityIgnoresInvertColors()
            .shadow(color: .white, radius: 0, x: 1.5, y: 0)
            .shadow(color: .white, radius: 0, x: -1.5, y: 0)
            .shadow(color: .white, radius: 0, x: 0, y: 1.5)
            .shadow(color: .white, radius: 0, x: 0, y: -1.5)
            .shadow(color: .black.opacity(0.12), radius: 3, y: 2)
    }
}

/// 地圖上的貼紙簿圖示：一本小簿子，右上角貼一張小貼紙。不用字也看得出是貼紙簿。
struct StickerBookIcon: View {
    var body: some View {
        ZStack(alignment: .topTrailing) {
            RoundedRectangle(cornerRadius: 7)
                .fill(PaperCutTheme.card)
                .overlay(RoundedRectangle(cornerRadius: 7).strokeBorder(Theme.ink.opacity(0.55), lineWidth: 2))
                .overlay(alignment: .leading) {
                    Rectangle()
                        .fill(PaperCutTheme.orange)
                        .frame(width: 7)
                        .clipShape(RoundedRectangle(cornerRadius: 3))
                }
                .frame(width: 30, height: 34)
            RoundedRectangle(cornerRadius: 4)
                .fill(PaperCutTheme.yellow)
                .overlay(RoundedRectangle(cornerRadius: 4).strokeBorder(PaperCutTheme.orangeEdge, lineWidth: 1.5))
                .frame(width: 16, height: 16)
                .rotationEffect(.degrees(12))
                .offset(x: 6, y: -5)
        }
        .frame(width: Theme.touch, height: Theme.touch)
        .accessibilityHidden(true)
    }
}
