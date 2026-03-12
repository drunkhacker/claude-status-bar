import Foundation
import Combine

enum AppStatus {
    case loading
    case operational
    case degraded
    case error(String)
}

@MainActor
final class StatusService: ObservableObject {
    @Published var appStatus: AppStatus = .loading
    @Published var overallDescription: String = "Loading..."
    @Published var components: [Component] = []
    @Published var lastChecked: Date? = nil
    @Published var isRefreshing = false

    private var timer: Timer?
    private let statusURL = URL(string: "https://status.claude.com/api/v2/status.json")!
    private let componentsURL = URL(string: "https://status.claude.com/api/v2/components.json")!

    init() {
        Task {
            await refresh()
        }
        startTimer()
    }

    func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { [weak self] _ in
            Task { [weak self] in
                await self?.refresh()
            }
        }
    }

    func refresh() async {
        guard !isRefreshing else { return }
        isRefreshing = true
        defer { isRefreshing = false }
        do {
            async let statusData = URLSession.shared.data(from: statusURL)
            async let componentsData = URLSession.shared.data(from: componentsURL)

            let (sd, _) = try await statusData
            let (cd, _) = try await componentsData

            let decoder = JSONDecoder()
            let statusResponse = try decoder.decode(StatusResponse.self, from: sd)
            let componentsResponse = try decoder.decode(ComponentsResponse.self, from: cd)

            self.overallDescription = statusResponse.status.description
            self.components = componentsResponse.components
            self.lastChecked = Date()

            // Determine icon status based on monitored components only
            let monitored = componentsResponse.components.filter { component in
                monitoredComponentNames.contains(component.name)
            }

            let allOperational = monitored.allSatisfy { $0.status == "operational" }
            self.appStatus = allOperational ? .operational : .degraded

        } catch {
            self.appStatus = .error(error.localizedDescription)
            self.overallDescription = "Unable to fetch status"
        }
    }

    deinit {
        timer?.invalidate()
    }
}
