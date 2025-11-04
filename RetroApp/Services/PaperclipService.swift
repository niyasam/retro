import Foundation
import Supabase

class PaperclipService {
    private let supabase = SupabaseService.shared.client

    // Create a paperclip connection between two users
    func createPaperclip(userId: UUID, connectedUserId: UUID) async throws {
        // Create bidirectional connection
        let paperclips = [
            ["user_id": userId.uuidString, "connected_user_id": connectedUserId.uuidString],
            ["user_id": connectedUserId.uuidString, "connected_user_id": userId.uuidString]
        ]

        try await supabase
            .from("paperclips")
            .insert(paperclips)
            .execute()

        // Rebuild network graph for both users
        try await rebuildNetworkGraph(for: userId)
        try await rebuildNetworkGraph(for: connectedUserId)
    }

    // Get all direct paperclips for a user
    func getPaperclips(for userId: UUID) async throws -> [Paperclip] {
        let response: [Paperclip] = try await supabase
            .from("paperclips")
            .select(
                """
                *,
                connected_user:users!connected_user_id(*)
                """
            )
            .eq("user_id", value: userId.uuidString)
            .execute()
            .value

        return response
    }

    // Get all users visible in network (including degrees of separation)
    func getNetworkConnections(for userId: UUID) async throws -> [NetworkConnection] {
        let response: [NetworkConnection] = try await supabase
            .from("network_graph")
            .select(
                """
                *,
                visible_user:users!visible_user_id(*)
                """
            )
            .eq("user_id", value: userId.uuidString)
            .execute()
            .value

        return response
    }

    // Rebuild network graph using breadth-first search
    private func rebuildNetworkGraph(for userId: UUID) async throws {
        // Delete existing network graph entries
        try await supabase
            .from("network_graph")
            .delete()
            .eq("user_id", value: userId.uuidString)
            .execute()

        var visited = Set<UUID>()
        var queue: [(UUID, Int)] = [(userId, 0)]
        var connections: [[String: Any]] = []

        while !queue.isEmpty {
            let (currentId, degree) = queue.removeFirst()

            if visited.contains(currentId) {
                continue
            }
            visited.insert(currentId)

            // Add to network graph (skip self)
            if currentId != userId {
                connections.append([
                    "user_id": userId.uuidString,
                    "visible_user_id": currentId.uuidString,
                    "degree": degree
                ])
            }

            // Get direct paperclips
            let paperclips: [Paperclip] = try await supabase
                .from("paperclips")
                .select()
                .eq("user_id", value: currentId.uuidString)
                .execute()
                .value

            // Add connected users to queue
            for paperclip in paperclips {
                if !visited.contains(paperclip.connectedUserId) {
                    queue.append((paperclip.connectedUserId, degree + 1))
                }
            }
        }

        // Insert all connections
        if !connections.isEmpty {
            try await supabase
                .from("network_graph")
                .insert(connections)
                .execute()
        }
    }
}
