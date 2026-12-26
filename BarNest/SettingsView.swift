import SwiftUI

struct SettingsView: View {
    let model: MenuBarApps
    let chooseFile: () -> Void
    @State private var search = ""

    private var filtered: [MenuBarApp] {
        search.isEmpty ? model.apps : model.apps.filter { $0.name.localizedStandardContains(search) }
    }

    var body: some View {
        VStack(spacing: 0) {
            LaunchAtLoginToggle()
            Divider()
            if model.hasAccess {
                appList
            } else {
                accessPrompt
                    .frame(maxHeight: .infinity)
            }
        }
        .frame(width: 550, height: 575)
    }

    private var accessPrompt: some View {
        VStack(spacing: 14) {
            Image(nsImage: NSApp.applicationIconImage)
                .resizable()
                .frame(width: 84, height: 84)
            Text("选择菜单栏应用")
                .font(.title2.bold())
            Text("从系统设置的“允许在菜单栏显示”列表中，\n选择要放入 BarNest 的应用。")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .lineSpacing(3)
            if #available(macOS 26, *) {
                VStack(spacing: 7) {
                    Text("请在打开的文件夹中选择")
                        .foregroundStyle(.secondary)
                    Text(ControlCenterList.fileName)
                        .font(.system(.body, design: .monospaced))
                        .textSelection(.enabled)
                }
                .padding(.vertical, 12)
                .padding(.horizontal, 22)
                .background(.quaternary.opacity(0.45), in: RoundedRectangle(cornerRadius: 10))
                .padding(.vertical, 6)
                if let message = model.readError {
                    Text(message).foregroundStyle(.red).font(.callout)
                }
                Button("选择配置文件…", action: chooseFile)
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .keyboardShortcut(.defaultAction)
                Label("只读访问，不会修改系统菜单栏", systemImage: "lock")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                Text("系统菜单栏应用列表需要 macOS 26 或更高版本。")
            }
        }
    }

    private var appList: some View {
        let results = filtered
        return VStack(spacing: 14) {
            HStack {
                Text("菜单栏应用").font(.title2.bold())
                Spacer()
                HStack(spacing: 6) {
                    Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                    TextField("搜索应用", text: $search)
                        .textFieldStyle(.plain)
                    if !search.isEmpty {
                        Button { search = "" } label: {
                            Image(systemName: "xmark.circle.fill")
                        }
                        .buttonStyle(.plain)
                        .foregroundStyle(.secondary)
                        .accessibilityLabel("清除搜索")
                    }
                }
                .padding(.horizontal, 9)
                .frame(width: 156, height: 28)
                .background(.quaternary.opacity(0.5), in: Capsule())
                Button { model.refresh() } label: {
                    Image(systemName: "arrow.clockwise")
                }
                .buttonStyle(.borderless)
                .help("重新读取系统菜单栏列表")
                .accessibilityLabel("刷新应用列表")
            }
            if let message = model.readError {
                HStack {
                    Text(message)
                    Button("重新选择…", action: chooseFile)
                }
                .font(.callout)
            }
            ScrollView {
                LazyVStack(spacing: 0) {
                    ForEach(results) { app in
                        if app.id != results.first?.id { Divider().padding(.leading, 55) }
                        appRow(app)
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .overlay {
                if results.isEmpty {
                    Text(search.isEmpty ? "系统列表中暂无应用" : "没有匹配的应用")
                        .foregroundStyle(.secondary)
                }
            }
            .background(Color(nsColor: .controlBackgroundColor))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(.quaternary))
            HStack {
                Text("已选择 \(model.selectedCount) / \(model.apps.count) 个")
                    .fontWeight(.medium)
                Spacer()
                Text("仅显示运行中的应用，选择会自动保存。")
                    .foregroundStyle(.secondary)
            }
            .font(.callout)
        }
        .padding(20)
    }

    private func appRow(_ app: MenuBarApp) -> some View {
        Toggle(isOn: Binding(
            get: { model.selected.contains(app.id) },
            set: { model.setSelected(app, $0) }
        )) {
            HStack(spacing: 10) {
                Image(nsImage: app.icon).resizable().frame(width: 32, height: 32)
                Text(app.name).lineLimit(1)
                Spacer()
                if model.isRunning(app) {
                    Text("运行中").font(.caption).foregroundStyle(.secondary)
                }
            }
            .padding(.trailing, 6)
        }
        .toggleStyle(.switch)
        .help(app.id)
        .accessibilityLabel(app.name)
        .padding(.horizontal, 14)
        .frame(height: 49)
    }
}
