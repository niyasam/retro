import SwiftUI

@main
struct RetroApp: App {
    @StateObject private var authService = AuthService.shared

    var body: some Scene {
        WindowGroup {
            if authService.isAuthenticated {
                MainTabView()
            } else {
                AuthView()
            }
        }
    }
}
