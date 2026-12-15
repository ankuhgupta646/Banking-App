import SwiftUI

struct AppRootView: View {

    @AppStorage("isAuthenticated")
    private var isAuthenticated = false

    @State private var showSplash = true

    private let authService = MockAuthService()
    private let userService = UserService()

    var body: some View {
        Group {
    if isAuthenticated {
                MainTabView(userService: userService) {
                    isAuthenticated = false
                }
            } else {
                LoginView(authService: authService) {
                    isAuthenticated = true
                }
            }
        }
        .task {
            if ProcessInfo.processInfo.arguments.contains("-ui-testing-reset-session") {
                isAuthenticated = false
            }
            try? await Task.sleep(for: .seconds(2))
            showSplash = false
        }
    }
}
