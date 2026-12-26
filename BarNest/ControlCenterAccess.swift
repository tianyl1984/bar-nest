import AppKit
import UniformTypeIdentifiers

@MainActor
struct ControlCenterAccess {
    private let bookmarkKey = "controlCenterBookmark"
    let defaults: UserDefaults

    // 沙盒内的 NSHomeDirectory 指向应用容器，文件选择器需要用户的实际主目录。
    private var directory: URL? {
        guard let path = getpwuid(getuid())?.pointee.pw_dir else { return nil }
        let home = String(cString: path)
        return URL(filePath: home, directoryHint: .isDirectory)
            .appending(path: "Library/Group Containers/group.com.apple.controlcenter/Library/Preferences")
    }

    func chooseFile(in window: NSWindow) async -> URL? {
        let panel = NSOpenPanel()
        panel.directoryURL = directory
        panel.allowedContentTypes = [.propertyList]
        panel.nameFieldStringValue = ControlCenterList.fileName
        panel.prompt = "读取列表"
        panel.message = "请选择 \(ControlCenterList.fileName)，仅用于读取菜单栏应用。"
        guard await panel.beginSheetModal(for: window) == .OK else { return nil }
        return panel.url
    }

    func read(selectedFile: URL? = nil) throws -> Set<String>? {
        var stale = false
        let url: URL
        if let selectedFile {
            guard selectedFile.lastPathComponent == ControlCenterList.fileName else {
                throw ControlCenterList.ReadError.wrongFile
            }
            url = selectedFile
        } else if let bookmark = defaults.data(forKey: bookmarkKey) {
            url = try URL(
                resolvingBookmarkData: bookmark,
                options: [.withSecurityScope, .withoutUI],
                bookmarkDataIsStale: &stale
            )
        } else {
            return nil
        }

        let accessing = url.startAccessingSecurityScopedResource()
        defer { if accessing { url.stopAccessingSecurityScopedResource() } }
        let identifiers = try ControlCenterList.identifiers(in: Data(contentsOf: url))
        if selectedFile != nil || stale {
            let bookmark = try url.bookmarkData(options: [.withSecurityScope, .securityScopeAllowOnlyReadAccess])
            defaults.set(bookmark, forKey: bookmarkKey)
        }
        return identifiers
    }
}
