import Foundation

enum LoginError: LocalizedError, Equatable {
    case emptyFields
    case invalidCredentials

    var errorDescription: String? {
        switch self {
        case .emptyFields: return "Please enter both username and password."
        case .invalidCredentials: return "Incorrect username or password."
        }
    }
    
}

protocol AuthServicing {
    func login(username: String, password: String) -> Result<Void, LoginError>
}

struct MockAuthService: AuthServicing {
    func login(username: String, password: String) -> Result<Void, LoginError> {
        guard !username.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              !password.isEmpty else {
            return .failure(.emptyFields)
        }
        guard username == "testuser", password == "Password123" else {
            return .failure(.invalidCredentials)
        }
        return .success(())
    }
}
