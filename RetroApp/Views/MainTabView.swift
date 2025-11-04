import SwiftUI

struct MainTabView: View {
    var body: some View {
        TabView {
            FeedView()
                .tabItem {
                    Label("Feed", systemImage: "newspaper")
                }

            PaperclipView()
                .tabItem {
                    Label("Paperclip", systemImage: "paperclip")
                }

            NetworkView()
                .tabItem {
                    Label("Network", systemImage: "person.3")
                }

            ProfileView()
                .tabItem {
                    Label("Profile", systemImage: "person.circle")
                }
        }
    }
}
