import AppKit
import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private lazy var statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)

    private lazy var settingsWindow: NSWindow = {
        let controller = NSHostingController(rootView: SettingsView())
        let window = NSWindow(contentViewController: controller)
        window.title = "BarNest 设置"
        window.styleMask = [.titled, .closable, .miniaturizable]
        window.isReleasedWhenClosed = false
        window.setContentSize(controller.view.fittingSize)
        window.center()
        installKeyboardShortcuts(for: window)
        return window
    }()

    func applicationDidFinishLaunching(_ notification: Notification) {
        guard let button = statusItem.button else { return }
        button.image = .statusIcon
        button.toolTip = "BarNest"
        button.setAccessibilityLabel("BarNest 设置")
        button.target = self
        button.action = #selector(handleStatusClick)
        button.sendAction(on: [.leftMouseUp, .rightMouseUp])
    }

    @objc private func handleStatusClick(_ sender: NSStatusBarButton) {
        if let event = NSApp.currentEvent,
           event.type == .rightMouseUp || event.modifierFlags.contains(.control) {
            NSMenu.popUpContextMenu(makeAppMenu(), with: event, for: sender)
            return
        }

        settingsWindow.makeKeyAndOrderFront(nil)
        // 点击菜单栏图标时，前台应用可能仍持有焦点，普通 activate() 无法保证切换。
        NSApp.activate(ignoringOtherApps: true)
    }

    private func makeAppMenu() -> NSMenu {
        let menu = NSMenu()
        menu.addItem(withTitle: "退出 BarNest", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        return menu
    }

    private func installKeyboardShortcuts(for window: NSWindow) {
        let appMenu = makeAppMenu()
        appMenu.insertItem(
            withTitle: "关闭窗口",
            action: #selector(NSWindow.performClose(_:)),
            keyEquivalent: "w",
            at: 0
        ).target = window

        let mainMenu = NSMenu()
        mainMenu.addItem(withTitle: "BarNest", action: nil, keyEquivalent: "").submenu = appMenu
        NSApp.mainMenu = mainMenu
    }
}
