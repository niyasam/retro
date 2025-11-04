import SwiftUI

struct PaperclipView: View {
    @StateObject private var nfcService: NFCService
    @State private var showingSuccess = false
    @State private var connectedUsername = ""

    init() {
        let userId = AuthService.shared.currentUser?.id ?? UUID()
        _nfcService = StateObject(wrappedValue: NFCService(currentUserId: userId))
    }

    var body: some View {
        NavigationView {
            VStack(spacing: 32) {
                Spacer()

                // Paperclip Icon
                Image(systemName: "paperclip")
                    .font(.system(size: 120))
                    .foregroundColor(nfcService.isScanning ? .blue : .gray)
                    .rotationEffect(.degrees(nfcService.isScanning ? 360 : 0))
                    .animation(
                        nfcService.isScanning ?
                            .linear(duration: 2).repeatForever(autoreverses: false) :
                            .default,
                        value: nfcService.isScanning
                    )

                VStack(spacing: 12) {
                    Text(nfcService.isScanning ? "Hold phones together" : "Ready to paperclip")
                        .font(.title2)
                        .fontWeight(.semibold)

                    Text("Touch phones with a friend to connect")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }

                if let error = nfcService.errorMessage {
                    Text(error)
                        .font(.caption)
                        .foregroundColor(.red)
                        .padding()
                }

                Button(action: {
                    if nfcService.isScanning {
                        nfcService.stopSession()
                    } else {
                        nfcService.startPaperclipSession()
                    }
                }) {
                    Text(nfcService.isScanning ? "Cancel" : "Start Paperclip")
                        .fontWeight(.semibold)
                        .frame(maxWidth: 200)
                        .padding()
                        .background(nfcService.isScanning ? Color.red : Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                }

                Spacer()
            }
            .navigationTitle("Paperclip")
            .onChange(of: nfcService.detectedUserId) { userId in
                if let userId = userId {
                    Task {
                        await createConnection(with: userId)
                    }
                }
            }
            .alert("Paperclip Successful!", isPresented: $showingSuccess) {
                Button("OK", role: .cancel) { }
            } message: {
                Text("You're now connected with \(connectedUsername)")
            }
        }
    }

    private func createConnection(with userId: UUID) async {
        guard let currentUserId = AuthService.shared.currentUser?.id else { return }

        do {
            let paperclipService = PaperclipService()
            try await paperclipService.createPaperclip(
                userId: currentUserId,
                connectedUserId: userId
            )

            // Get the connected user's info
            let supabase = SupabaseService.shared.client
            let response: [User] = try await supabase
                .from("users")
                .select()
                .eq("id", value: userId.uuidString)
                .execute()
                .value

            if let user = response.first {
                connectedUsername = user.displayName
                showingSuccess = true
            }

            nfcService.stopSession()
        } catch {
            print("Error creating paperclip: \(error)")
        }
    }
}
