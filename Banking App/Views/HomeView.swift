import SwiftUI

struct HomeView: View {
    @StateObject private var viewModel: HomeViewModel

    init(viewModel: HomeViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text("Account Summary")
                        .font(.largeTitle.bold())

                    customerSection

                    Text("Your accounts")
                        .font(.title2.bold())

                    ForEach(BankAccount.samples) { account in
                        NavigationLink {
                            AccountDetailView(account: account)
                        } label: {
                            AccountCard(account: account)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding()
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .navigationTitle("Home")
            .navigationBarTitleDisplayMode(.inline)
            .refreshable { await viewModel.refresh() }
            .task { await viewModel.loadCustomer() }
        }
    }

    @ViewBuilder
    private var customerSection: some View {
        switch viewModel.state {
        case .idle, .loading:
            HStack {
                ProgressView()
                Text("Loading customer information…")
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(.background, in: RoundedRectangle(cornerRadius: 14))
        case .loaded(let customer):
            VStack(alignment: .leading, spacing: 8) {
                Text("Good day, \(customer.name)")
                    .font(.title3.bold())
                Label(customer.username, systemImage: "person")
                Label(customer.email, systemImage: "envelope")
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(.background, in: RoundedRectangle(cornerRadius: 14))
        case .failed(let message):
            VStack(alignment: .leading, spacing: 10) {
                Text(message).foregroundStyle(.red)
                Button("Try Again") { Task { await viewModel.refresh() } }
                    .buttonStyle(.borderedProminent)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(.background, in: RoundedRectangle(cornerRadius: 14))
        }
    }
}

private struct AccountCard: View {
    let account: BankAccount

    var body: some View {
        HStack {
            Image(systemName: account.type == "Credit Card" ? "creditcard" : "building.columns")
                .font(.title2)
                .foregroundStyle(.indigo)
                .frame(width: 44, height: 44)
                .background(Color.indigo.opacity(0.1), in: RoundedRectangle(cornerRadius: 10))
            VStack(alignment: .leading, spacing: 5) {
                Text(account.type).font(.headline)
                Text(account.maskedNumber).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 5) {
                Text(account.balance).font(.headline)
                Text("Available").font(.caption).foregroundStyle(.secondary)
            }
        }
        .padding()
        .background(.background, in: RoundedRectangle(cornerRadius: 14))
    }
}
