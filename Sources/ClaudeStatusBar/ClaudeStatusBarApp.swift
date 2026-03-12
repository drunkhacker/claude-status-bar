import SwiftUI

@main
struct ClaudeStatusBarApp: App {
    @StateObject private var service = StatusService()

    var body: some Scene {
        MenuBarExtra {
            StatusMenuView(service: service)
        } label: {
            let icon = MenuBarIconProvider.makeIcon(status: service.appStatus)
            Image(nsImage: icon)
        }
        .menuBarExtraStyle(.window)
    }
}
