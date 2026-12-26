# BarNest

用 Swift、AppKit 和 SwiftUI 编写的 macOS 菜单栏应用，支持 macOS 14 及以上版本。

## 运行

用 Xcode 26 或更高版本打开 `BarNest.xcodeproj`，选择 My Mac，按 ⌘R 运行。项目无需第三方依赖。

- 单击菜单栏的鸟巢图标，打开或聚焦设置窗口。
- 按 ⌘W 关闭设置，应用继续在菜单栏运行。
- 右键单击图标，选择“退出 BarNest”。设置窗口处于前台时也可以按 ⌘Q。

## 开发

设置页暂时留空，后续可直接在 [SettingsView.swift](BarNest/SettingsView.swift) 中添加控件。
[AppDelegate.swift](BarNest/AppDelegate.swift) 负责管理菜单栏图标和设置窗口。

菜单栏使用 [单色 SVG](BarNest/Assets.xcassets/StatusIcon.imageset/StatusIcon.svg)，颜色由系统适配。Finder 中的应用图标可用 Icon Composer 编辑 [AppIcon.icon](BarNest/AppIcon.icon)。
