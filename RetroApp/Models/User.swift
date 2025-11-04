import Foundation

struct User: Codable, Identifiable {
    let id: UUID
    var username: String
    var displayName: String
    var bio: String?
    var avatarUrl: String?
    var createdAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case username
        case displayName = "display_name"
        case bio
        case avatarUrl = "avatar_url"
        case createdAt = "created_at"
    }
}
