import SwiftUI

struct AccountDetailView: View {
    let account: BankAccount

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Image(systemName: "building.columns.fill")
                .font(.system(size: 42))
                .foregroundStyle(.indigo)
            Text(account.type).font(.largeTitle.bold())
            LabeledContent("Account number", value: account.maskedNumber)
            LabeledContent("Available balance", value: account.balance)
            Spacer()
        }
        .padding()
        .navigationTitle("Account Details")
        .navigationBarTitleDisplayMode(.inline)
    }
}
