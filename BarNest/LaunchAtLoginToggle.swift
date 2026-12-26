import ServiceManagement
import SwiftUI

struct LaunchAtLoginToggle: View {
    @State private var status = SMAppService.mainApp.status
    @State private var errorMessage: String?

    var body: some View {
        HStack(spacing: 10) {
            Image(nsImage: NSApp.applicationIconImage)
                .resizable()
                .frame(width: 32, height: 32)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 3) {
                Text("开机自动启动").fontWeight(.medium)
                Text(status == .requiresApproval
                     ? "请在系统设置的“登录项”中允许 BarNest。"
                     : "登录 Mac 后，BarNest 会自动在菜单栏运行。")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            if status == .requiresApproval {
                Button("打开登录项…") {
                    SMAppService.openSystemSettingsLoginItems()
                }
            }
            Toggle("开机自动启动", isOn: Binding(
                get: { status == .enabled },
                set: setEnabled
            ))
            .labelsHidden()
            .toggleStyle(.switch)
            .disabled(status == .requiresApproval)
        }
        .padding(.horizontal, 34)
        .frame(height: 64)
        .onReceive(NotificationCenter.default.publisher(for: NSWindow.didBecomeKeyNotification)) { _ in
            status = SMAppService.mainApp.status
        }
        .alert("无法更改开机自动启动设置", isPresented: Binding(
            get: { errorMessage != nil },
            set: { if !$0 { errorMessage = nil } }
        )) {
            Button("打开登录项…") { SMAppService.openSystemSettingsLoginItems() }
            Button("取消", role: .cancel) {}
        } message: {
            Text(errorMessage ?? "")
        }
    }

    private func setEnabled(_ enabled: Bool) {
        let service = SMAppService.mainApp
        do {
            if enabled {
                try service.register()
            } else {
                try service.unregister()
            }
        } catch {
            errorMessage = error.localizedDescription
        }
        status = service.status
    }
}
