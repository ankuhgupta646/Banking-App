import XCTest

final class Banking_AppUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    private func launchToLoginScreen() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments.append("-ui-testing-reset-session")
        app.launch()
        XCTAssertTrue(app.textFields["login.username"].waitForExistence(timeout: 5),
                      "Login screen should appear after the splash screen.")
        return app
    }

    @MainActor
    func testLoginScreenDisplaysRequiredControls() {
        let app = launchToLoginScreen()

        XCTAssertTrue(app.textFields["login.username"].exists)
        XCTAssertTrue(app.secureTextFields["login.password"].exists)
        XCTAssertTrue(app.buttons["login.submit"].exists)
    }

    @MainActor
    func testLoginShowsErrorForInvalidCredentials() {
        let app = launchToLoginScreen()

        let username = app.textFields["login.username"]
        username.tap()
        username.typeText("wronguser")

        let password = app.secureTextFields["login.password"]
        password.tap()
        password.typeText("wrongpassword")

        app.buttons["login.submit"].tap()

        let errorText = app.staticTexts["login.error"]
        XCTAssertTrue(errorText.waitForExistence(timeout: 3))
        XCTAssertEqual(errorText.label, "Incorrect username or password.")
    }

    @MainActor
    func testValidLoginOpensHomeScreen() {
        let app = launchToLoginScreen()

        let username = app.textFields["login.username"]
        username.tap()
        username.typeText("testuser")

        let password = app.secureTextFields["login.password"]
        password.tap()
        password.typeText("Password123")

        app.buttons["login.submit"].tap()

        XCTAssertTrue(app.staticTexts["Account Summary"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.tabBars.buttons["Home"].exists)
    }
}
