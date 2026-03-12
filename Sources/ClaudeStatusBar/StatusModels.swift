import Foundation

struct StatusResponse: Codable {
    let page: Page
    let status: StatusDetail
}

struct Page: Codable {
    let id: String
    let name: String
    let url: String
    let updatedAt: String

    enum CodingKeys: String, CodingKey {
        case id, name, url
        case updatedAt = "updated_at"
    }
}

struct StatusDetail: Codable {
    let indicator: String
    let description: String
}

struct ComponentsResponse: Codable {
    let components: [Component]
}

struct Component: Codable, Identifiable {
    let id: String
    let name: String
    let status: String
    let description: String?
}

// Components we care about for icon color determination
let monitoredComponentNames = ["claude.ai", "Claude API", "Claude Code", "Console"]
