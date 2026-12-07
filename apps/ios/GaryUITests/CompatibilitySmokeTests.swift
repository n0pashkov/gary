import XCTest

/// Run against the fake server bound to the NetBird overlay address by ios18.yml.
final class CompatibilitySmokeTests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
        try XCTSkipUnless(fakeIsUp("http://100.64.0.2:7517/v1/health"), "the fake gary serve is not running")
    }

    @MainActor
    func testManualPairingConnectsOverTheNetBirdOverlayAddress() throws {
        try XCTSkipUnless(fakeIsUp("http://100.64.0.2:7517/v1/health"), "the overlay fake gary serve is not running")
        let app = XCUIApplication()
        app.launch()

        let address = app.textFields["connect.address"]
        XCTAssertTrue(address.waitForExistence(timeout: 10))
        address.tap()
        address.typeText("http://100.64.0.2:7517")
        let token = app.secureTextFields["connect.token"]
        token.tap()
        token.typeText("ci-fake-token")
        app.buttons["connect.go"].tap()
        XCTAssertTrue(composer(in: app).waitForExistence(timeout: 20), "the bearer-authenticated HTTP pairing did not open a chat")
    }

    @MainActor
    func testTheModelAndReasoningPickersLoad() throws {
        let app = launch("-garySession", "s-tools")
        let choices = app.descendants(matching: .any).matching(identifier: "choice-chip").firstMatch
        XCTAssertTrue(choices.waitForExistence(timeout: 10))
        choices.tap()
        XCTAssertTrue(app.navigationBars["This chat"].waitForExistence(timeout: 5))
        app.swipeUp()

        let model = app.buttons["model-claude/claude-sonnet-5-5"]
        XCTAssertTrue(model.waitForExistence(timeout: 15))
        model.tap()

        XCTAssertTrue(choices.waitForExistence(timeout: 10))
        choices.tap()
        XCTAssertTrue(app.navigationBars["This chat"].waitForExistence(timeout: 5))
        let effort = app.buttons["effort-high"]
        for _ in 0..<4 where !effort.exists {
            app.swipeUp()
        }
        XCTAssertTrue(effort.waitForExistence(timeout: 5))
        effort.tap()
        XCTAssertTrue(composer(in: app).exists)
    }

    @MainActor
    func testApprovalCompletesAStreamingTurn() throws {
        let app = launch("-garySession", "s-live")
        let approve = app.buttons["approve"]
        XCTAssertTrue(approve.waitForExistence(timeout: 30), "the approval did not arrive in the live SSE stream")
        approve.tap()

        let answer = app.staticTexts.containing(NSPredicate(format: "label CONTAINS %@", "23.4 GB freed"))
            .firstMatch
        XCTAssertTrue(answer.waitForExistence(timeout: 15), "the approval did not resume and finish the turn")
    }

    @MainActor
    func testMemoryPageLoadsFromTheFakeServer() throws {
        let app = launch("-garyPage", "memory-list")
        XCTAssertTrue(app.textFields["memory-search"].waitForExistence(timeout: 15))
        let memory = app.staticTexts.containing(NSPredicate(format: "label CONTAINS %@", "Jellyfin"))
            .firstMatch
        XCTAssertTrue(memory.waitForExistence(timeout: 10))
    }

    @MainActor
    func testMemoryGraphLoadsAllMemoriesFromTheFakeServer() throws {
        let app = launch("-garyPage", "memory")
        let count = app.descendants(matching: .any)
            .matching(NSPredicate(format: "label CONTAINS %@", "memories"))
            .firstMatch
        XCTAssertTrue(count.waitForExistence(timeout: 15), "the full memory graph did not load")
    }

    @MainActor
    private func launch(_ arguments: String...) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-garyURL", "http://100.64.0.2:7517", "-garyToken", "ci-fake-token"] + arguments
        app.launch()
        return app
    }

    @MainActor
    private func composer(in app: XCUIApplication) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: "composer").firstMatch
    }

    private func fakeIsUp(_ address: String) -> Bool {
        guard let url = URL(string: address), let data = try? Data(contentsOf: url) else { return false }
        return String(decoding: data, as: UTF8.self).contains("\"ok\"")
    }
}
