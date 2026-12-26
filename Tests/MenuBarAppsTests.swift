import AppKit

// 独立运行，使用临时文件和临时偏好域，不读取用户的控制中心配置。
@main
struct MenuBarAppsTests {
    static func plist(_ object: Any) throws -> Data {
        try PropertyListSerialization.data(fromPropertyList: object, format: .binary, options: 0)
    }

    @MainActor
    static func main() throws {
        let suite = "BarNestTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(suite)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer {
            defaults.removePersistentDomain(forName: suite)
            try? FileManager.default.removeItem(at: folder)
        }

        let bundle = ["bundle": ["_0": "com.apple.finder"]]
        let helper = ["bundle": ["_0": "example.helper"]]
        let binary = ["adhocBinary": ["_0": ["relative": "file:///tmp/Bar%20Nest/example"]]]
        let records: [Any] = [
            bundle, ["location": bundle, "isAllowed": false, "menuItemLocations": [helper]],
            binary, ["location": binary, "isAllowed": true]
        ]
        let data = try plist(["trackedApplications": plist(records)])
        let ids = try ControlCenterList.identifiers(in: data)
        precondition(ids == ["com.apple.finder", "/tmp/Bar Nest/example"])
        let empty = try ControlCenterList.identifiers(in: plist(["trackedApplications": plist([])]))
        precondition(empty.isEmpty)
        let unknown = try plist(["trackedApplications": plist([["unrecognized": true]])])
        precondition((try? ControlCenterList.identifiers(in: unknown)) == nil)
        precondition((try? ControlCenterList.identifiers(in: Data())) == nil)

        let file = folder.appendingPathComponent(ControlCenterList.fileName)
        try data.write(to: file)
        let first = MenuBarApps(defaults: defaults)
        first.refresh(selectedFile: file)
        precondition(first.apps.count == 2 && first.visible.isEmpty)
        for app in first.apps { first.setSelected(app, true) }

        let restored = MenuBarApps(defaults: defaults)
        restored.refresh()
        precondition(restored.selected == ids && restored.selectedCount == 2)
        let finderRunning = !NSRunningApplication.runningApplications(withBundleIdentifier: "com.apple.finder").isEmpty
        precondition(restored.visible.map(\.id) == (finderRunning ? ["com.apple.finder"] : []))
        for app in restored.apps { restored.setSelected(app, false) }
        precondition(restored.visible.isEmpty && MenuBarApps(defaults: defaults).selected.isEmpty)
        let unchanged = try Data(contentsOf: file)
        precondition(unchanged == data)
        print("MenuBarApps tests passed")
    }
}
