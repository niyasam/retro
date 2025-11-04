import Foundation
import Supabase
import Combine

@MainActor
class AuthService: ObservableObject {
    static let shared = AuthService()

    @Published var isAuthenticated = false
    @Published var currentUser: User?

    private let supabase = SupabaseService.shared.client

    private init() {
        Task {
            await checkAuthentication()
        }
    }

    func checkAuthentication() async {
        do {
            let session = try await supabase.auth.session
            isAuthenticated = session.user != nil
            if isAuthenticated {
                await loadCurrentUser()
            }
        } catch {
            isAuthenticated = false
        }
    }

    func signUp(email: String, password: String, username: String, displayName: String) async throws {
        let response = try await supabase.auth.signUp(
            email: email,
            password: password
        )

        // Create user profile
        let user = User(
            id: response.user.id,
            username: username,
            displayName: displayName,
            bio: nil,
            avatarUrl: nil,
            createdAt: Date()
        )

        try await supabase
            .from("users")
            .insert(user)
            .execute()

        isAuthenticated = true
        currentUser = user
    }

    func signIn(email: String, password: String) async throws {
        try await supabase.auth.signIn(
            email: email,
            password: password
        )
        isAuthenticated = true
        await loadCurrentUser()
    }

    func signOut() async throws {
        try await supabase.auth.signOut()
        isAuthenticated = false
        currentUser = nil
    }

    private func loadCurrentUser() async {
        do {
            let session = try await supabase.auth.session
            let response: [User] = try await supabase
                .from("users")
                .select()
                .eq("id", value: session.user.id.uuidString)
                .execute()
                .value

            currentUser = response.first
        } catch {
            print("Error loading user: \(error)")
        }
    }
}
