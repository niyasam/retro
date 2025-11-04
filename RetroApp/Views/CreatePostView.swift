import SwiftUI
import PhotosUI

struct CreatePostView: View {
    @Environment(\.dismiss) var dismiss
    @State private var textContent = ""
    @State private var selectedImage: PhotosPickerItem?
    @State private var selectedImageData: Data?
    @State private var isPosting = false

    var body: some View {
        NavigationView {
            VStack(spacing: 16) {
                TextEditor(text: $textContent)
                    .frame(minHeight: 150)
                    .padding(8)
                    .background(Color(.systemGray6))
                    .cornerRadius(12)

                if let imageData = selectedImageData,
                   let uiImage = UIImage(data: imageData) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(maxHeight: 200)
                        .cornerRadius(12)
                        .clipped()
                }

                PhotosPicker(selection: $selectedImage, matching: .images) {
                    Label("Add Photo", systemImage: "photo")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue.opacity(0.1))
                        .foregroundColor(.blue)
                        .cornerRadius(12)
                }

                Spacer()
            }
            .padding()
            .navigationTitle("New Post")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Post") {
                        Task {
                            await createPost()
                        }
                    }
                    .disabled(textContent.isEmpty || isPosting)
                }
            }
            .onChange(of: selectedImage) { newItem in
                Task {
                    if let data = try? await newItem?.loadTransferable(type: Data.self) {
                        selectedImageData = data
                    }
                }
            }
        }
    }

    private func createPost() async {
        guard let currentUserId = AuthService.shared.currentUser?.id else { return }
        isPosting = true

        do {
            let supabase = SupabaseService.shared.client
            var mediaUrl: String?

            // Upload image if selected
            if let imageData = selectedImageData {
                let fileName = "\(UUID().uuidString).jpg"
                let filePath = try await supabase.storage
                    .from("posts")
                    .upload(
                        path: fileName,
                        file: imageData,
                        options: FileOptions(contentType: "image/jpeg")
                    )

                mediaUrl = supabase.storage
                    .from("posts")
                    .getPublicURL(path: fileName)
            }

            let post = Post(
                id: UUID(),
                userId: currentUserId,
                contentType: mediaUrl != nil ? .image : .text,
                textContent: textContent,
                mediaUrl: mediaUrl,
                createdAt: Date()
            )

            try await supabase
                .from("posts")
                .insert(post)
                .execute()

            dismiss()
        } catch {
            print("Error creating post: \(error)")
        }

        isPosting = false
    }
}
