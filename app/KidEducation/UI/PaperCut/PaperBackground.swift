import SwiftUI
import UIKit

/// 整頁的紙底：暖米白、剪紙風景，最上面加很淡的紙紋。紙紋由程式畫一小塊再拼接，不需要圖檔。
struct PaperBackground: View {
    let scene: PaperScene

    var body: some View {
        PaperCutTheme.base
            .overlay { PaperScenery(scene: scene) }
            .overlay {
                Image(uiImage: PaperGrain.tile)
                    .resizable(resizingMode: .tile)
            }
            .ignoresSafeArea()
            .accessibilityHidden(true)
    }
}

@MainActor
enum PaperGrain {
    /// 128pt 的紙紋。亂數種子固定，每次畫面都一樣；越界的纖維會繞到對邊，拼接時看不到接縫。
    static let tile: UIImage = {
        let side: CGFloat = 128
        var random = SeededRandom(state: 0x5EED)
        return UIGraphicsImageRenderer(size: CGSize(width: side, height: side)).image { context in
            let cg = context.cgContext
            cg.setLineCap(.round)
            for _ in 0..<150 {
                let x = CGFloat.random(in: 0..<side, using: &random)
                let y = CGFloat.random(in: 0..<side, using: &random)
                let angle = CGFloat.random(in: 0..<(2 * .pi), using: &random)
                let length = CGFloat.random(in: 1...7, using: &random)
                let alpha = CGFloat.random(in: 0.02...0.07, using: &random)
                cg.setStrokeColor(UIColor(red: 0.55, green: 0.43, blue: 0.28, alpha: alpha).cgColor)
                cg.setLineWidth(CGFloat.random(in: 0.5...1.2, using: &random))
                for dx in [-side, 0, side] {
                    for dy in [-side, 0, side] {
                        cg.move(to: CGPoint(x: x + dx, y: y + dy))
                        cg.addLine(to: CGPoint(x: x + dx + cos(angle) * length, y: y + dy + sin(angle) * length))
                    }
                }
                cg.strokePath()
            }
        }
    }()
}

/// SplitMix64：只用來畫固定的紙紋。
private struct SeededRandom: RandomNumberGenerator {
    var state: UInt64

    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
}
