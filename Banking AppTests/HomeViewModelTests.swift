import XCTest
@testable import Banking_App

private enum StubUserServiceError: Error {
    case expectedFailure
}

@MainActor
private final class FakeUserService: UserServicing {
    private var results: [Result<Customer, StubUserServiceError>]
    private(set) var callCount = 0

    init(results: [Result<Customer, StubUserServiceError>]) {
        self.results = results
    }

    func fetchCustomer() async throws -> Customer {
        callCount += 1
        guard !results.isEmpty else {
            throw StubUserServiceError.expectedFailure
        }
        return try results.removeFirst().get()
    }
}

@MainActor
private final class StateSpyUserService: UserServicing {
    private let customer: Customer
    var currentState: (() -> HomeViewModel.State)?
    private(set) var statesSeenDuringFetch: [HomeViewModel.State] = []

    init(customer: Customer) { self.customer = customer }

    func fetchCustomer() async throws -> Customer {
        if let currentState { statesSeenDuringFetch.append(currentState()) }
        return customer
    }
}

private struct CancelledUserService: UserServicing {
    func fetchCustomer() async throws -> Customer {
        throw URLError(.cancelled)
    }
}

@MainActor
final class HomeViewModelTests: XCTestCase {

    private let customer = Customer(
        id: 1,
        name: "Leanne Graham",
        username: "Bret",
        email: "leanne@example.com"
    )

    func testInitialLoadUpdatesLoadedState() async {
        let service = FakeUserService(results: [.success(
            Customer(id: 1, name: "Leanne Graham",
                     username: "Bret", email: "leanne@example.com")
        )])
        let viewModel = HomeViewModel(userService: service)

        await viewModel.loadCustomer()

        XCTAssertEqual(viewModel.state, .loaded(customer))
        XCTAssertEqual(service.callCount, 1)
    }

    func testRefreshCallsServiceAndUpdatesCustomer() async {
        let refreshedCustomer = Customer(
            id: 2,
            name: "Ervin Howell",
            username: "Antonette",
            email: "ervin@example.com"
        )
        let service = FakeUserService(results: [
            .success(customer),
            .success(refreshedCustomer)
        ])
        let viewModel = HomeViewModel(userService: service)

        await viewModel.loadCustomer()
        await viewModel.refresh()

        XCTAssertEqual(viewModel.state, .loaded(refreshedCustomer))
        XCTAssertEqual(service.callCount, 2)
    }

    func testRefreshFailureShowsFailedState() async {
        let service = FakeUserService(results: [
            .success(customer),
            .failure(.expectedFailure)
        ])
        let viewModel = HomeViewModel(userService: service)

        await viewModel.loadCustomer()
        await viewModel.refresh()

        XCTAssertEqual(
            viewModel.state,
            .failed("Unable to load customer details. Please try again.")
        )
        XCTAssertEqual(service.callCount, 2)
    }

    func testRetryAfterRefreshFailureLoadsCustomer() async {
        let service = FakeUserService(results: [
            .failure(.expectedFailure),
            .success(customer)
        ])
        let viewModel = HomeViewModel(userService: service)

        await viewModel.refresh()
        XCTAssertEqual(
            viewModel.state,
            .failed("Unable to load customer details. Please try again.")
        )

        await viewModel.refresh()

        XCTAssertEqual(viewModel.state, .loaded(customer))
        XCTAssertEqual(service.callCount, 2)
    }

    func testInitialLoadDoesNotFetchAgainWhenAlreadyLoaded() async {
        let service = FakeUserService(results: [.success(customer)])
        let viewModel = HomeViewModel(userService: service)

        await viewModel.loadCustomer()
        await viewModel.loadCustomer()

        XCTAssertEqual(service.callCount, 1)
        XCTAssertEqual(viewModel.state, .loaded(customer))
    }

    func testCancelledRequestDoesNotShowError() async {
        // A cancelled request (URLError -999) must not show the error message.
        let cancelledViewModel = HomeViewModel(userService: CancelledUserService())
        await cancelledViewModel.refresh()

        XCTAssertEqual(cancelledViewModel.state, .idle)
    }

    /// Regression test for the pull-to-refresh bug: the loaded customer must stay
    /// on screen during a refresh (no .loading swap), otherwise SwiftUI cancels
    /// the refreshable task and the request fails with -999.
    func testRefreshKeepsLoadedStateWhileFetching() async {
        let spy = StateSpyUserService(customer: customer)
        let viewModel = HomeViewModel(userService: spy)
        spy.currentState = { viewModel.state }

        await viewModel.loadCustomer()
        await viewModel.refresh()

        XCTAssertEqual(spy.statesSeenDuringFetch, [.loading, .loaded(customer)])
        XCTAssertEqual(viewModel.state, .loaded(customer))
    }
}
