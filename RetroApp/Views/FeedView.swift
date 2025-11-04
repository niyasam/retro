import SwiftUI

struct FeedView: View {
    @StateObject private var viewModel = FeedViewModel()

    var body: some View {
        NavigationView {
            ScrollView {
                LazyVStack(spacing: 16) {
                    ForEach(viewModel.posts) { post in
                        PostCard(post: post)
                    }
                }
                .padding()
            }
            .navigationTitle("Feed")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    NavigationLink(destination: CreatePostView()) {
                        Image(systemName: "plus")
                    }
                }
            }
            .refreshable {
                await viewModel.loadFeed()
            }
            .task {
                await viewModel.loadFeed()
            }
        }
    }
}

struct PostCard: View {
    let post: Post

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Author info
            HStack {
                Circle()
                    .fill(Color.gray.opacity(0.3))
                    .frame(width: 40, height: 40)
                    .overlay(
                        Text(post.author?.displayName.prefix(1).uppercased() ?? "?")
                            .font(.headline)
                    )

                VStack(alignment: .leading) {
                    Text(post.author?.displayName ?? "Unknown")
                        .font(.headline)
                    Text(post.createdAt, style: .relative)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                Spacer()
            }

            // Content
            if let text = post.textContent {
                Text(text)
                    .font(.body)
            }

            if let mediaUrl = post.mediaUrl {
                AsyncImage(url: URL(string: mediaUrl)) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    Rectangle()
                        .fill(Color.gray.opacity(0.2))
                        .aspectRatio(16/9, contentMode: .fit)
                }
                .cornerRadius(12)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
    }
}

@MainActor
class FeedViewModel: ObservableObject {
    @Published var posts: [Post] = []
    private let supabase = SupabaseService.shared.client

    func loadFeed() async {
        guard let currentUserId = AuthService.shared.currentUser?.id else { return }

        do {
            // Get all users in network
            let networkService = PaperclipService()
            let connections = try await networkService.getNetworkConnections(for: currentUserId)
            let visibleUserIds = connections.map { $0.visibleUserId }

            // Get posts from network (chronological order)
            let response: [Post] = try await supabase
                .from("posts")
                .select(
                    """
                    *,
                    author:users!user_id(*)
                    """
                )
                .in("user_id", values: visibleUserIds.map { $0.uuidString })
                .order("created_at", ascending: false)
                .execute()
                .value

            posts = response
        } catch {
            print("Error loading feed: \(error)")
        }
    }
}
