import Foundation

@MainActor
final class LoginViewModel: ObservableObject {
    @Published var username = ""
    @Published var password = ""
    @Published private(set) var errorMessage: String?

    private let authService: AuthServicing

    init(authService: AuthServicing) {
        self.authService = authService
    }

    func login(onSuccess: () -> Void) {
        switch authService.login(username: username, password: password) {
        case .success:
            errorMessage = nil
            password = ""
            onSuccess()
        case .failure(let error):
            errorMessage = error.localizedDescription
        }
    }
}
