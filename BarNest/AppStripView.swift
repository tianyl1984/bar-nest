import SwiftUI

struct AppStripView: View {
    let model: MenuBarApps
    let maximumWidth: CGFloat
    let open: (MenuBarApp) -> Void
    @State private var hoveredID: String?

    private let buttonSize: CGFloat = 34
    private let spacing: CGFloat = 2
    private let inset: CGFloat = 5

    var body: some View {
        let apps = model.visible
        let width = CGFloat(apps.count) * (buttonSize + spacing) - spacing + inset * 2
        Group {
            if apps.isEmpty {
                Text(emptyMessage)
                    .foregroundStyle(.secondary)
                    .font(.callout)
                    .padding(.horizontal, 12)
                    .fixedSize()
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: spacing) {
                        ForEach(apps) { app in
                            Button { open(app) } label: {
                                Image(nsImage: app.icon)
                                    .resizable()
                                    .frame(width: 26, height: 26)
                                    .frame(width: buttonSize, height: buttonSize)
                                    .background(.primary.opacity(hoveredID == app.id ? 0.09 : 0),
                                                in: RoundedRectangle(cornerRadius: 8))
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .background(AppNameTip(name: hoveredID == app.id ? app.name : nil))
                            .onHover { inside in
                                if inside {
                                    hoveredID = app.id
                                } else if hoveredID == app.id {
                                    hoveredID = nil
                                }
                            }
                            .accessibilityLabel(app.name)
                        }
                    }
                    .padding(.horizontal, inset)
                }
                .frame(width: min(maximumWidth, width))
            }
        }
        .frame(height: buttonSize + inset * 2)
    }

    private var emptyMessage: String {
        if model.readError != nil { return "请右键打开设置，重新读取应用列表" }
        return model.selectedCount == 0 ? "右键点按鸟巢，在设置中选择应用" : "已选应用均未运行"
    }
}
