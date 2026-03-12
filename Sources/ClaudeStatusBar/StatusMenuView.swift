import SwiftUI
import ServiceManagement

struct StatusMenuView: View {
    @ObservedObject var service: StatusService
    @State private var launchAtLogin = (SMAppService.mainApp.status == .enabled)

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header
            HStack(spacing: 8) {
                Circle()
                    .fill(headerColor)
                    .frame(width: 10, height: 10)
                Text(service.overallDescription)
                    .font(.system(size: 13, weight: .semibold))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)

            Divider()

            // Components list
            if service.components.isEmpty {
                Text("Loading components...")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
            } else {
                ForEach(service.components) { component in
                    ComponentRow(component: component)
                }
            }

            Divider()

            // Footer
            VStack(alignment: .leading, spacing: 2) {
                if let lastChecked = service.lastChecked {
                    TimelineView(.periodic(from: .now, by: 1)) { _ in
                        Text("Last checked: \(relativeTime(lastChecked))")
                            .font(.system(size: 11))
                            .foregroundColor(.secondary)
                    }
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)

            Divider()

            // Actions
            Group {
                Button("Open Status Page") {
                    dismissMenu()
                    NSWorkspace.shared.open(URL(string: "https://status.claude.com")!)
                }
                .buttonStyle(MenuButtonStyle())

                Button {
                    Task { await service.refresh() }
                } label: {
                    HStack {
                        Text("Refresh Now")
                        Spacer()
                        if service.isRefreshing {
                            ProgressView().controlSize(.small)
                        }
                    }
                }
                .buttonStyle(MenuButtonStyle())
                .disabled(service.isRefreshing)

                Toggle("Launch at Login", isOn: $launchAtLogin)
                    .toggleStyle(MenuToggleStyle())
                    .onChange(of: launchAtLogin) { _, enabled in
                        do {
                            if enabled {
                                try SMAppService.mainApp.register()
                            } else {
                                try SMAppService.mainApp.unregister()
                            }
                        } catch {
                            launchAtLogin = !enabled
                        }
                    }

                Button("Quit") {
                    NSApplication.shared.terminate(nil)
                }
                .buttonStyle(MenuButtonStyle())
            }
            .padding(.bottom, 4)
        }
        .frame(width: 260)
    }

    private func dismissMenu() {
        NSApp.keyWindow?.close()
    }

    private var headerColor: Color {
        switch service.appStatus {
        case .operational: return .green
        case .degraded: return Color(red: 0xC0/255.0, green: 0x39/255.0, blue: 0x2B/255.0)
        case .loading, .error: return .gray
        }
    }

    private func relativeTime(_ date: Date) -> String {
        let seconds = Int(-date.timeIntervalSinceNow)
        if seconds < 60 { return "\(seconds)s ago" }
        let minutes = seconds / 60
        if minutes < 60 { return "\(minutes)m ago" }
        return "\(minutes / 60)h ago"
    }
}

struct ComponentRow: View {
    let component: Component

    var body: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(statusColor)
                .frame(width: 8, height: 8)
            Text(component.name)
                .font(.system(size: 12))
                .frame(maxWidth: .infinity, alignment: .leading)
            Text(displayStatus)
                .font(.system(size: 11))
                .foregroundColor(.secondary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 4)
    }

    private var statusColor: Color {
        switch component.status {
        case "operational": return .green
        case "degraded_performance": return .yellow
        case "partial_outage": return .orange
        case "major_outage": return Color(red: 0xC0/255.0, green: 0x39/255.0, blue: 0x2B/255.0)
        case "under_maintenance": return .blue
        default: return .gray
        }
    }

    private var displayStatus: String {
        switch component.status {
        case "operational": return "Operational"
        case "degraded_performance": return "Degraded"
        case "partial_outage": return "Partial Outage"
        case "major_outage": return "Major Outage"
        case "under_maintenance": return "Maintenance"
        default: return component.status.capitalized
        }
    }
}

struct MenuToggleStyle: ToggleStyle {
    @State private var isHovered = false

    func makeBody(configuration: Configuration) -> some View {
        HStack {
            configuration.label
                .font(.system(size: 13))
                .frame(maxWidth: .infinity, alignment: .leading)
            if configuration.isOn {
                Image(systemName: "checkmark")
                    .font(.system(size: 11, weight: .semibold))
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 5)
        .background(isHovered ? Color.accentColor.opacity(0.15) : Color.clear)
        .onHover { isHovered = $0 }
        .onTapGesture { configuration.isOn.toggle() }
    }
}

struct MenuButtonStyle: ButtonStyle {
    @State private var isHovered = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 13))
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 12)
            .padding(.vertical, 5)
            .background(isHovered || configuration.isPressed ? Color.accentColor.opacity(0.15) : Color.clear)
            .onHover { isHovered = $0 }
    }
}
