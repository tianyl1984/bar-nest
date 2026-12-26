# BarNest

用 Swift、AppKit 和 SwiftUI 编写的 macOS 菜单栏应用。点击鸟巢图标，在菜单栏下方展开一行正在运行的常用应用。

## 运行与配置

用 Xcode 26 或更高版本打开 `BarNest.xcodeproj`，选择 My Mac，按 ⌘R 运行。工程的最低部署版本为 macOS 14，读取「允许在菜单栏显示」列表需要 macOS 26 或更高版本。

1. 右键点按鸟巢，选择「设置…」。也可以按住 Control 点按。
2. 首次使用时，点「选择配置文件…」，在系统文件选择器中选择 `group.com.apple.controlcenter.plist`，点「读取列表」。如果没有自动定位，可按 ⇧⌘G 输入下方路径。
3. 在列表中搜索应用，打开希望放入 BarNest 的应用开关。选择会自动保存。按 ⌘W 关闭设置。
4. 左键点按鸟巢展开图标栏。将鼠标移到图标上查看应用名称，点击图标打开应用。点按图标栏外部或再次点按鸟巢即可收起。应用退出时，其图标自动消失。
5. 右键选择「退出 BarNest」即可退出。

需要随系统启动时，在设置顶部打开「开机自动启动」。下次登录 Mac 时，BarNest 会在菜单栏运行。该开关直接管理 macOS 登录项，无需先授权读取应用列表。如果系统要求批准，点「打开登录项…」前往系统设置。

```text
~/Library/Group Containers/group.com.apple.controlcenter/Library/Preferences/group.com.apple.controlcenter.plist
```

BarNest 通过 App Sandbox 的只读授权读取「系统设置 → 菜单栏 → 允许在菜单栏显示」列表，排除自身。系统中关闭显示的应用也可以加入 BarNest。选择和文件授权保存在本机，BarNest 不会修改系统菜单栏的显示开关。

每次打开设置时会重新读取列表，也可点击刷新按钮。控制中心的文件格式由 macOS 管理，系统升级或授权失效后可能需要重新选择文件。

## 开发与验证

- `AppDelegate.swift` 管理菜单栏、弹出面板和设置窗口。
- `LaunchAtLoginToggle.swift` 通过 `SMAppService.mainApp` 管理登录项，在设置窗口重新获得焦点时同步系统状态。
- `ControlCenterAccess.swift` 负责只读授权，`ControlCenterList.swift` 解析应用标识和独立可执行文件路径。
- `MenuBarApps.swift` 保存选择并监听进程变化，`SettingsView.swift` 和 `AppStripView.swift` 分别显示设置列表和图标栏。
- 菜单栏图标位于 `Assets.xcassets/StatusIcon.imageset/`，Finder 图标可用 Icon Composer 打开 `AppIcon.icon` 编辑。

在仓库根目录运行以下命令，使用临时配置验证列表解析、选择持久化和运行状态过滤。

```sh
mkdir -p build
swiftc -swift-version 6 BarNest/ControlCenter*.swift BarNest/MenuBarApps.swift \
  Tests/MenuBarAppsTests.swift -o build/MenuBarAppsTests
build/MenuBarAppsTests
```

在未锁屏的 Mac 上检查右键设置是否置前。选中一个已启动和一个未启动的应用，确认图标栏只显示运行项。保持面板展开，启动并退出后者，检查图标是否随之增减。重启 BarNest 确认选择保留。
