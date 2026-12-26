import AppKit
import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private lazy var statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    private lazy var model = MenuBarApps()
    private let popover = NSPopover()
    private var clickMonitors: [Any] = []

    private lazy var settingsWindow: NSWindow = {
        let view = SettingsView(model: model) { [weak self] in
            guard let self else { return }
            Task { await self.model.chooseFile(in: self.settingsWindow) }
        }
        let controller = NSHostingController(rootView: view)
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
        // 初次启动时靠近控制中心，避免图标被屏幕刘海遮挡。用户拖动后以系统记录的位置为准。
        UserDefaults.standard.register(defaults: ["NSStatusItem Preferred Position BarNest": 250])
        statusItem.autosaveName = "BarNest"
        guard let button = statusItem.button else { return }
        button.image = .statusIcon
        button.toolTip = "BarNest · 右键打开设置"
        button.setAccessibilityLabel("BarNest 应用栏")
        button.target = self
        button.action = #selector(handleStatusClick)
        button.sendAction(on: [.leftMouseUp, .rightMouseUp])
        popover.delegate = self
        popover.behavior = .transient
        popover.animates = false
        model.refresh()
    }

    @objc private func handleStatusClick(_ sender: NSStatusBarButton) {
        if let event = NSApp.currentEvent,
           event.type == .rightMouseUp || event.modifierFlags.contains(.control) {
            popover.close()
            NSMenu.popUpContextMenu(makeAppMenu(), with: event, for: sender)
        } else if popover.isShown {
            popover.close()
        } else {
            showAppStrip(at: sender)
        }
    }

    private func showAppStrip(at button: NSStatusBarButton) {
        model.updateRunning()
        let width = button.window?.screen?.visibleFrame.width ?? 800
        let strip = AppStripView(model: model, maximumWidth: width - 40) { [weak self] app in
            self?.popover.close()
            self?.model.open(app)
        }
        let controller = NSHostingController(rootView: strip)
        controller.sizingOptions = [.preferredContentSize]
        popover.contentViewController = controller
        popover.contentSize = controller.view.fittingSize
        popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
    }

    @objc private func showSettings() {
        popover.close()
        model.refresh()
        settingsWindow.makeKeyAndOrderFront(nil)
        // 点击菜单栏图标时，前台应用可能仍持有焦点，普通 activate() 无法保证切换。
        NSApp.activate(ignoringOtherApps: true)
    }

    private func makeAppMenu() -> NSMenu {
        let menu = NSMenu()
        menu.addItem(withTitle: "设置…", action: #selector(showSettings), keyEquivalent: ",").target = self
        menu.addItem(.separator())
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

extension AppDelegate: NSPopoverDelegate {
    func popoverDidShow(_ notification: Notification) {
        // 菜单栏应用可能一直处于后台，点击其他应用时不一定触发失去焦点事件。
        let clicks: NSEvent.EventTypeMask = [.leftMouseDown, .rightMouseDown, .otherMouseDown]
        let global = NSEvent.addGlobalMonitorForEvents(matching: clicks) { [weak self] _ in
            guard let self, statusItem.button?.window?.frame.contains(NSEvent.mouseLocation) != true else { return }
            popover.close()
        }
        let local = NSEvent.addLocalMonitorForEvents(matching: clicks) { [weak self] event in
            if let self, event.window !== popover.contentViewController?.view.window,
               event.window !== statusItem.button?.window {
                popover.close()
            }
            return event
        }
        clickMonitors = [global, local].compactMap { $0 }
    }

    func popoverDidClose(_ notification: Notification) {
        clickMonitors.forEach(NSEvent.removeMonitor)
        clickMonitors.removeAll()
    }
}
