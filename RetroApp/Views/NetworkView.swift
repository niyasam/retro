import SwiftUI

struct NetworkView: View {
    @StateObject private var viewModel = NetworkViewModel()

    var body: some View {
        NavigationView {
            List {
                ForEach(viewModel.connections) { connection in
                    NavigationLink(destination: UserProfileView(userId: connection.visibleUserId)) {
                        HStack {
                            Circle()
                                .fill(Color.gray.opacity(0.3))
                                .frame(width: 50, height: 50)
                                .overlay(
                                    Text(connection.visibleUser?.displayName.prefix(1).uppercased() ?? "?")
                                        .font(.headline)
                                )

                            VStack(alignment: .leading) {
                                Text(connection.visibleUser?.displayName ?? "Unknown")
                                    .font(.headline)
                                Text(connection.visibleUser?.username ?? "")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }

                            Spacer()

                            // Degree badge
                            Text("\(connection.degree)°")
                                .font(.caption)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color.blue.opacity(0.2))
                                .foregroundColor(.blue)
                                .cornerRadius(8)
                        }
                    }
                }
            }
            .navigationTitle("Network")
            .refreshable {
                await viewModel.loadNetwork()
            }
            .task {
                await viewModel.loadNetwork()
            }
        }
    }
}

@MainActor
class NetworkViewModel: ObservableObject {
    @Published var connections: [NetworkConnection] = []

    func loadNetwork() async {
        guard let currentUserId = AuthService.shared.currentUser?.id else { return }

        do {
            let paperclipService = PaperclipService()
            connections = try await paperclipService.getNetworkConnections(for: currentUserId)
        } catch {
            print("Error loading network: \(error)")
        }
    }
}
