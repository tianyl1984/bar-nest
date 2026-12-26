import SwiftUI

// 系统工具提示在非活跃应用中不会稳定出现。用不抢焦点的子窗口显示名称。
struct AppNameTip: NSViewRepresentable {
    let name: String?

    func makeNSView(context: Context) -> NSView { NSView() }

    func makeCoordinator() -> Coordinator { Coordinator() }

    func updateNSView(_ view: NSView, context: Context) {
        if let name {
            context.coordinator.show(name, below: view)
        } else {
            context.coordinator.hide()
        }
    }

    static func dismantleNSView(_ view: NSView, coordinator: Coordinator) {
        coordinator.hide()
    }

    @MainActor
    final class Coordinator {
        private var panel: NSPanel?

        func show(_ name: String, below view: NSView) {
            guard panel == nil, let window = view.window, let screen = window.screen else { return }
            let label = NSHostingView(rootView:
                Text(name)
                    .font(.callout)
                    .lineLimit(1)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 4)
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 7))
            )
            let anchor = window.convertToScreen(view.convert(view.bounds, to: nil))
            let bounds = screen.visibleFrame.insetBy(dx: 6, dy: 0)
            let size = label.fittingSize
            let width = min(size.width, bounds.width)
            let x = min(max(anchor.midX - width / 2, bounds.minX), bounds.maxX - width)
            let frame = NSRect(x: x, y: anchor.minY - size.height - 11, width: width, height: size.height)
            let tip = NSPanel(contentRect: frame, styleMask: [.borderless, .nonactivatingPanel],
                              backing: .buffered, defer: false)
            tip.isOpaque = false
            tip.backgroundColor = .clear
            tip.ignoresMouseEvents = true
            tip.hidesOnDeactivate = false
            tip.hasShadow = true
            tip.contentView = label
            window.addChildWindow(tip, ordered: .above)
            panel = tip
        }

        func hide() {
            guard let panel else { return }
            panel.parent?.removeChildWindow(panel)
            panel.orderOut(nil)
            self.panel = nil
        }
    }
}
