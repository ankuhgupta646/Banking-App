import SwiftUI

struct LoginView: View {
    @StateObject private var viewModel: LoginViewModel
    let onLogin: () -> Void

    init(authService: AuthServicing, onLogin: @escaping () -> Void) {
        _viewModel = StateObject(wrappedValue: LoginViewModel(authService: authService))
        self.onLogin = onLogin
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 22) {
                Spacer()
                Image(systemName: "building.columns.circle.fill")
                    .font(.system(size: 70))
                    .foregroundStyle(.indigo)
                Text("Welcome back")
                    .font(.largeTitle.bold())
                Text("Sign in to your account")
                    .foregroundStyle(.secondary)

                VStack(spacing: 14) {
                    TextField("Username", text: $viewModel.username)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .textContentType(.username)
                        .accessibilityLabel("Username")
                        .accessibilityIdentifier("login.username")
                        .textFieldStyle(.roundedBorder)

                    SecureField("Password", text: $viewModel.password)
                        .textContentType(.password)
                        .accessibilityLabel("Password")
                        .accessibilityIdentifier("login.password")
                        .textFieldStyle(.roundedBorder)
                }

                if let error = viewModel.errorMessage {
                    Text(error)
                        .font(.footnote)
                        .foregroundStyle(.red)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .accessibilityIdentifier("login.error")
                }

                Button {
                    viewModel.login(onSuccess: onLogin)
                } label: {
                    Text("Login")
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.indigo)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .accessibilityHint("Signs in using the demo credentials")
                .accessibilityIdentifier("login.submit")

                Text("Demo: testuser / Password123")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
            }
            .padding(24)
            .background(Color(uiColor: .systemGroupedBackground))
        }
    }
}
