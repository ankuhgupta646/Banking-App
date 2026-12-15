import Foundation

protocol UserServicing {
    func fetchCustomer() async throws -> Customer
}

enum UserServiceError: LocalizedError {
    case invalidURL
    case invalidResponse
    case httpStatusCode(Int)
    case emptyData

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The customer service URL is invalid."
        case .invalidResponse:
            return "The server returned an invalid response."
        case .httpStatusCode(let code):
            return "Customer API returned HTTP status code \(code)."
        case .emptyData:
            return "The customer API returned an empty list."
        }
    }
}

struct UserService: UserServicing {
    private let url: URL
    private let session: URLSession

    init(
        url: URL = URL(string: "https://jsonplaceholder.typicode.com/users")!,
        session: URLSession = .shared
    ) {
        self.url = url
        self.session = session
    }

    func fetchCustomer() async throws -> Customer {
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.timeoutInterval = 20
        request.cachePolicy = .reloadIgnoringLocalCacheData

        let (data, response) = try await session.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw UserServiceError.invalidResponse
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            print("Customer API HTTP status:", httpResponse.statusCode)
            throw UserServiceError.httpStatusCode(httpResponse.statusCode)
        }

        let customers = try JSONDecoder().decode([Customer].self, from: data)
        guard let firstCustomer = customers.first else {
            throw UserServiceError.emptyData
        }

        return firstCustomer
    }
}
