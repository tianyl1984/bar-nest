import Foundation

enum ControlCenterList {
    static let fileName = "group.com.apple.controlcenter.plist"

    enum ReadError: Error {
        case invalidList
        case wrongFile
    }

    // 控制中心将应用位置和对应的配置交替存放在内嵌的二进制 plist 中。
    static func identifiers(in data: Data) throws -> Set<String> {
        let root = try PropertyListSerialization.propertyList(from: data, format: nil)
        guard let preferences = root as? [String: Any],
              let tracked = preferences["trackedApplications"] else { throw ReadError.invalidList }

        let contents: Any
        if let nested = tracked as? Data {
            contents = try PropertyListSerialization.propertyList(from: nested, format: nil)
        } else {
            contents = tracked
        }
        guard let entries = contents as? [[String: Any]] else { throw ReadError.invalidList }

        var result = Set<String>()
        for entry in entries {
            // 保留在系统菜单栏里已关闭的应用。BarNest 的开关独立于 isAllowed。
            let location = entry["location"] as? [String: Any] ?? entry
            if let bundleID = (location["bundle"] as? [String: String])?["_0"], !bundleID.isEmpty {
                result.insert(bundleID)
            } else if let binary = location["adhocBinary"] as? [String: Any],
                      let value = binary["_0"] as? [String: String],
                      let relative = value["relative"],
                      let url = URL(string: relative), url.isFileURL, url.path.hasPrefix("/") {
                result.insert(url.path)
            }
        }
        guard entries.isEmpty || !result.isEmpty else { throw ReadError.invalidList }
        return result
    }
}
