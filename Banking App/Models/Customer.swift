import Foundation

struct Customer: Decodable, Equatable {
    let id: Int
    let name: String
    let username: String
    let email: String
}
