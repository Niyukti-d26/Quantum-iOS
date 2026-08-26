import SwiftUI

#if !TESTING
@main
struct QuantumApp: App {
    @StateObject private var authService = AuthenticationService.shared
    @StateObject private var progressService = LearningProgressService.shared

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environmentObject(authService)
                .environmentObject(progressService)
        }
    }
}
#endif
