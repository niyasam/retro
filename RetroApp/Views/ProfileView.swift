import SwiftUI

struct ProfileView: View {
    @StateObject private var authService = AuthService.shared

    var body: some View {
        NavigationView {
            if let user = authService.currentUser {
                ScrollView {
                    VStack(spacing: 24) {
                        // Avatar
                        Circle()
                            .fill(Color.gray.opacity(0.3))
                            .frame(width: 100, height: 100)
                            .overlay(
                                Text(user.displayName.prefix(1).uppercased())
                                    .font(.system(size: 48, weight: .semibold))
                            )

                        VStack(spacing: 8) {
                            Text(user.displayName)
                                .font(.title)
                                .fontWeight(.bold)

                            Text("@\(user.username)")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }

                        if let bio = user.bio {
                            Text(bio)
                                .font(.body)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal)
                        }

                        Divider()
                            .padding(.vertical)

                        // Sign out button
                        Button(action: {
                            Task {
                                try? await authService.signOut()
                            }
                        }) {
                            Text("Sign Out")
                                .foregroundColor(.red)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.red.opacity(0.1))
                                .cornerRadius(12)
                        }
                        .padding(.horizontal)
                    }
                    .padding()
                }
                .navigationTitle("Profile")
            }
        }
    }
}

struct UserProfileView: View {
    let userId: UUID
    @State private var user: User?
    @State private var canPaperclip = false

    var body: some View {
        ScrollView {
            if let user = user {
                VStack(spacing: 24) {
                    Circle()
                        .fill(Color.gray.opacity(0.3))
                        .frame(width: 100, height: 100)
                        .overlay(
                            Text(user.displayName.prefix(1).uppercased())
                                .font(.system(size: 48, weight: .semibold))
                        )

                    VStack(spacing: 8) {
                        Text(user.displayName)
                            .font(.title)
                            .fontWeight(.bold)

                        Text("@\(user.username)")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }

                    if let bio = user.bio {
                        Text(bio)
                            .font(.body)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }

                    if canPaperclip {
                        Button(action: {
                            // TODO: Navigate to paperclip view
                        }) {
                            Label("Paperclip", systemImage: "paperclip")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.blue)
                                .foregroundColor(.white)
                                .cornerRadius(12)
                        }
                        .padding(.horizontal)
                    }
                }
                .padding()
            } else {
                ProgressView()
            }
        }
        .navigationTitle("Profile")
        .task {
            await loadUser()
        }
    }

    private func loadUser() async {
        do {
            let supabase = SupabaseService.shared.client
            let response: [User] = try await supabase
                .from("users")
                .select()
                .eq("id", value: userId.uuidString)
                .execute()
                .value

            user = response.first
        } catch {
            print("Error loading user: \(error)")
        }
    }
}
