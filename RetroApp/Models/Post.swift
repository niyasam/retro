import Foundation

enum PostContentType: String, Codable {
    case text
    case image
    case video
}

struct Post: Codable, Identifiable {
    let id: UUID
    let userId: UUID
    let contentType: PostContentType
    let textContent: String?
    let mediaUrl: String?
    let createdAt: Date
    var author: User?

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case contentType = "content_type"
        case textContent = "text_content"
        case mediaUrl = "media_url"
        case createdAt = "created_at"
    }
}
