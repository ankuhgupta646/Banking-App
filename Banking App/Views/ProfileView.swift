import SwiftUI

struct ProfileView: View {
    let userService: UserServicing
    let onLogout: () -> Void
    @State private var customer: Customer?
    @State private var isLoading = true

    var body: some View {
        NavigationStack {
            List {
                if let customer {
                    LabeledContent("Name", value: customer.name)
                    LabeledContent("Username", value: customer.username)
                    LabeledContent("Email", value: customer.email)
                } else if isLoading {
                    ProgressView("Loading profile…")
                } else {
                    Text("Profile information is unavailable.")
                        .foregroundStyle(.secondary)
                }

                Section {
                    Button("Log Out", role: .destructive, action: onLogout)
                }
            }
            .navigationTitle("Profile")
            .task {
                guard customer == nil else { return }
                do {
                    customer = try await userService.fetchCustomer()
                } catch {
                    customer = nil
                }
                isLoading = false
            }
        }
    }
}
