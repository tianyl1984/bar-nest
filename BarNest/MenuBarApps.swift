import AppKit
import Observation

struct MenuBarApp: Identifiable {
    let id: String
    let name: String
    let icon: NSImage
}

@MainActor
@Observable
final class MenuBarApps {
    private let access: ControlCenterAccess
    private let selectionKey = "selectedMenuBarApps"
    private let defaults: UserDefaults
    private var observation: NSKeyValueObservation?
    private var running: [String: NSRunningApplication] = [:]

    private(set) var apps: [MenuBarApp] = []
    private(set) var selected: Set<String>
    private(set) var hasAccess = false
    private(set) var readError: String?

    var selectedCount: Int {
        apps.count { selected.contains($0.id) }
    }

    var visible: [MenuBarApp] {
        apps.filter { selected.contains($0.id) && isRunning($0) }
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        access = ControlCenterAccess(defaults: defaults)
        selected = Set(defaults.stringArray(forKey: selectionKey) ?? [])
        updateRunning()
        observation = NSWorkspace.shared.observe(\.runningApplications) { [weak self] _, _ in
            Task { @MainActor in self?.updateRunning() }
        }
    }

    func updateRunning() {
        var current: [String: NSRunningApplication] = [:]
        for app in NSWorkspace.shared.runningApplications where !app.isTerminated && app != .current {
            if let id = app.bundleIdentifier { current[id] = app }
            if let path = app.executableURL?.path { current[path] = app }
        }
        running = current
    }

    func isRunning(_ app: MenuBarApp) -> Bool {
        running[app.id] != nil
    }

    func setSelected(_ app: MenuBarApp, _ enabled: Bool) {
        if enabled {
            selected.insert(app.id)
        } else {
            selected.remove(app.id)
        }
        defaults.set(selected.sorted(), forKey: selectionKey)
    }

    func open(_ app: MenuBarApp) {
        guard selected.contains(app.id), let process = running[app.id], !process.isTerminated else { return }
        guard let url = process.bundleURL, url.pathExtension == "app" else {
            process.activate(options: [.activateAllWindows])
            return
        }
        let configuration = NSWorkspace.OpenConfiguration()
        configuration.createsNewApplicationInstance = false
        configuration.activates = true
        NSWorkspace.shared.openApplication(at: url, configuration: configuration) { _, error in
            if error != nil {
                Task { @MainActor in process.activate(options: [.activateAllWindows]) }
            }
        }
    }

    func chooseFile(in window: NSWindow) async {
        if let url = await access.chooseFile(in: window) {
            refresh(selectedFile: url)
        }
    }

    func refresh(selectedFile: URL? = nil) {
        do {
            guard let ids = try access.read(selectedFile: selectedFile) else { return }
            let ownID = Bundle.main.bundleIdentifier
            let ownPath = Bundle.main.executableURL?.path
            apps = ids.filter { $0 != ownID && $0 != ownPath }
                .map(makeApp)
                .sorted {
                    let order = $0.name.localizedStandardCompare($1.name)
                    return order == .orderedSame ? $0.id < $1.id : order == .orderedAscending
                }
            hasAccess = true
            readError = nil
        } catch ControlCenterList.ReadError.wrongFile {
            readError = "请选择 \(ControlCenterList.fileName)。"
        } catch ControlCenterList.ReadError.invalidList {
            readError = "未找到可识别的菜单栏应用列表，请检查配置文件。"
        } catch {
            readError = "无法读取菜单栏应用列表，请重新选择配置文件。"
        }
    }

    private func makeApp(id: String) -> MenuBarApp {
        let workspace = NSWorkspace.shared
        let process = running[id]
        let url = id.hasPrefix("/") ? URL(filePath: id)
            : process?.bundleURL ?? workspace.urlForApplication(withBundleIdentifier: id)
        let fileName = url.map { FileManager.default.displayName(atPath: $0.path) }
        let name = fileName ?? process?.localizedName ?? id
        let icon = process?.icon ?? url.map { workspace.icon(forFile: $0.path) }
            ?? workspace.icon(for: .applicationBundle)
        return MenuBarApp(id: id, name: name.hasSuffix(".app") ? String(name.dropLast(4)) : name, icon: icon)
    }
}
