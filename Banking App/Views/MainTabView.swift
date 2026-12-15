import SwiftUI

struct MainTabView: View {
    let userService: UserServicing
    let onLogout: () -> Void

    var body: some View {
        TabView {
            HomeView(viewModel: HomeViewModel(userService: userService))
                .tabItem { Label("Home", systemImage: "house.fill") }

            PlaceholderView(title: "Payments", symbol: "arrow.left.arrow.right",
                            message: "Your payments will appear here.")
                .tabItem { Label("Payments", systemImage: "arrow.left.arrow.right") }

            PlaceholderView(title: "Cards", symbol: "creditcard.fill",
                            message: "Manage your cards here.")
                .tabItem { Label("Cards", systemImage: "creditcard.fill") }

            ProfileView(userService: userService, onLogout: onLogout)
                .tabItem { Label("Profile", systemImage: "person.crop.circle") }
        }
        .tint(.indigo)
    }
}
