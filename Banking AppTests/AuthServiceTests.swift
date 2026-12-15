import XCTest
@testable import Banking_App

final class AuthServiceTests: XCTestCase {
    private let sut = MockAuthService()

    func testValidCredentialsSucceed() {
        let result = sut.login(username: "testuser", password: "Password123")
        XCTAssertNoThrow(try result.get())
    }

    func testInvalidCredentialsReturnError() {
        let result = sut.login(username: "wrong", password: "password")
        guard case .failure(let error) = result else {
            XCTFail("Expected invalidCredentials error")
            return
        }
        XCTAssertEqual(error, .invalidCredentials)
    }

    func testEmptyFieldsReturnError() {
        let result = sut.login(username: "", password: "")
        guard case .failure(let error) = result else {
            XCTFail("Expected emptyFields error")
            return
        }
        XCTAssertEqual(error, .emptyFields)
    }

    func testWhitespaceUsernameReturnsEmptyFieldsError() {
        let result = sut.login(username: "   ", password: "Password123")
        guard case .failure(let error) = result else {
            XCTFail("Expected emptyFields error")
            return
        }
        XCTAssertEqual(error, .emptyFields)
    }
}
