import Foundation

struct BankAccount: Identifiable, Equatable {
    let id: UUID
    let type: String
    let maskedNumber: String
    let balance: String

    init(id: UUID = UUID(), type: String, maskedNumber: String, balance: String) {
        self.id = id
        self.type = type
        self.maskedNumber = maskedNumber
        self.balance = balance
    }

    static let samples = [
        BankAccount(type: "Current Account", maskedNumber: "**** 1234", balance: "£5,250.00"),
        BankAccount(type: "Savings Account", maskedNumber: "**** 5678", balance: "£12,750.00"),
        BankAccount(type: "Credit Card", maskedNumber: "**** 9012", balance: "£1,200.00")
    ]
}
