import Foundation
import SwiftUI

@MainActor
final class HomeViewModel: ObservableObject {

    enum State: Equatable {
        case idle
        case loading
        case loaded(Customer)
        case failed(String)
    }

    @Published private(set) var state: State = .idle

    private let userService: UserServicing
    private var isFetching = false

    init(userService: UserServicing) {
        self.userService = userService
    }

    func loadCustomer() async {
        guard state == .idle else { return }
        await fetchCustomer()
    }

    /// Used by Pull to Refresh and the Try Again button.
    func refresh() async {
        await fetchCustomer()
    }

    private func fetchCustomer() async {
        // Prevent the initial .task and pull-to-refresh from starting
        // overlapping requests.
        guard !isFetching else { return }

        isFetching = true
        defer { isFetching = false }

        let previousState = state

        // FIX 1: If customer data is already on screen, do NOT swap it for the
        // "Loading…" spinner. Changing the view hierarchy in the middle of a
        // pull-to-refresh makes SwiftUI cancel the refreshable task, which made
        // URLSession throw URLError.cancelled (-999) and showed the error text.
        // The system pull-to-refresh spinner already tells the user it's loading.
        if case .loaded = previousState {
            // keep showing the current customer
        } else {
            state = .loading
        }

        // FIX 2: Run the request in its own (unstructured) Task so that SwiftUI
        // cancelling `.refreshable` / `.task` (view update, tab switch, etc.)
        // does not cancel the network call itself.
        let result = await Task<Result<Customer, Error>, Never> {
            do {
                return .success(try await self.userService.fetchCustomer())
            } catch {
                return .failure(error)
            }
        }.value

        switch result {
        case .success(let customer):
            state = .loaded(customer)

        case .failure(let error):
            // FIX 3: A cancelled request is not a real failure - never show
            // the error message for it, just go back to what was on screen.
            if Self.isCancellation(error) {
                state = (previousState == .loading) ? .idle : previousState
                return
            }
            // Keep the underlying error in the Xcode console for debugging.
            print("Customer fetch failed: \(String(reflecting: error))")
            state = .failed("Unable to load customer details. Please try again.")
        }
    }

    private static func isCancellation(_ error: Error) -> Bool {
        if error is CancellationError { return true }
        if let urlError = error as? URLError, urlError.code == .cancelled { return true }
        return (error as NSError).domain == NSURLErrorDomain
            && (error as NSError).code == NSURLErrorCancelled
    }
}
