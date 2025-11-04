import Foundation

struct Paperclip: Codable, Identifiable {
    let id: UUID
    let userId: UUID
    let connectedUserId: UUID
    let createdAt: Date
    var connectedUser: User?

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case connectedUserId = "connected_user_id"
        case createdAt = "created_at"
    }
}

// Network connection with degree tracking
struct NetworkConnection: Codable, Identifiable {
    let id: UUID
    let userId: UUID
    let visibleUserId: UUID
    let degree: Int  // 1 = direct paperclip, 2 = friend of friend, etc.
    var visibleUser: User?

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case visibleUserId = "visible_user_id"
        case degree
    }
}
