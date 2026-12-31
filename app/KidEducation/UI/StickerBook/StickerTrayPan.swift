import SwiftUI
import UIKit

/// 收納列貼紙的拖曳：往上是拿起貼紙，橫滑留給收納列捲動。
/// SwiftUI 的 `DragGesture` 不分方向，會把整列的橫滑都搶走，貼紙一多就看不到後面的，所以改用 UIKit 手勢先看方向。
struct StickerTrayPan: UIViewRepresentable {
    /// 位置都是貼紙畫面裡的座標。
    let onChanged: (CGPoint) -> Void
    let onEnded: (CGPoint) -> Void
    /// 被系統打斷（來電、切到背景）：放回收納列，不擺放。
    let onCancelled: () -> Void

    /// 收納列不用捲動時，任何方向都能拿起貼紙；要捲動時，往上多過往旁邊才算。
    static func picksUp(velocity: CGPoint, trayScrolls: Bool) -> Bool {
        !trayScrolls || -velocity.y > abs(velocity.x)
    }

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        let pan = UIPanGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handlePan(_:)))
        pan.maximumNumberOfTouches = 1
        pan.delegate = context.coordinator
        view.addGestureRecognizer(pan)
        return view
    }

    func updateUIView(_ view: UIView, context: Context) { context.coordinator.parent = self }

    @MainActor
    final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        var parent: StickerTrayPan

        init(_ parent: StickerTrayPan) { self.parent = parent }

        @objc func handlePan(_ pan: UIPanGestureRecognizer) {
            let location = pan.location(in: pan.view)
            switch pan.state {
            case .began, .changed: parent.onChanged(location)
            case .ended: parent.onEnded(location)
            case .cancelled, .failed: parent.onCancelled()
            default: break
            }
        }

        func gestureRecognizerShouldBegin(_ recognizer: UIGestureRecognizer) -> Bool {
            guard let pan = recognizer as? UIPanGestureRecognizer else { return true }
            return StickerTrayPan.picksUp(velocity: pan.velocity(in: pan.view), trayScrolls: trayScrolls(around: pan.view))
        }

        /// 找不到外層捲動畫面時當成要捲動，寧可保住橫滑。
        private func trayScrolls(around view: UIView?) -> Bool {
            var ancestor = view?.superview
            while let current = ancestor {
                if let scroll = current as? UIScrollView { return scroll.contentSize.width > scroll.bounds.width + 1 }
                ancestor = current.superview
            }
            return true
        }
    }
}
