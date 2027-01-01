import XCTest

final class TaskFlowUITests: XCTestCase {
    func testCreateBoardCardAndComment() throws {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.segmentedControls.firstMatch.waitForExistence(timeout: 5))
        app.segmentedControls.firstMatch.buttons["Create Account"].tap()
        app.textFields["auth.name"].tap()
        app.textFields["auth.name"].typeText("UI Tester")
        app.textFields["auth.email"].tap()
        app.textFields["auth.email"].typeText("ui-\(UUID().uuidString.prefix(8))@example.com")
        app.secureTextFields["auth.password"].tap()
        app.secureTextFields["auth.password"].typeText("taskflow-test-password")
        app.buttons["auth.submit"].tap()

        let boardsTab = app.tabBars.buttons["Boards"]
        XCTAssertTrue(boardsTab.waitForExistence(timeout: 5))
        boardsTab.tap()
        app.buttons["boards.create"].tap()
        let boardName = app.alerts.textFields.firstMatch
        XCTAssertTrue(boardName.waitForExistence(timeout: 3))
        boardName.tap()
        boardName.typeText("UI Test Board")
        app.alerts.buttons["Create"].tap()
        app.staticTexts["UI Test Board"].tap()

        let addCardButton = app.buttons.matching(identifier: NSPredicate(format: "identifier BEGINSWITH %@", "column.addCard.")).firstMatch
        XCTAssertTrue(addCardButton.waitForExistence(timeout: 5))
        addCardButton.tap()
        let cardTitle = app.alerts.textFields.firstMatch
        cardTitle.tap()
        cardTitle.typeText("Write UI test")
        app.alerts.buttons["Add"].tap()

        let openCard = app.buttons.matching(identifier: NSPredicate(format: "identifier BEGINSWITH %@", "card.open.")).firstMatch
        XCTAssertTrue(openCard.waitForExistence(timeout: 5))
        openCard.tap()
        let commentField = app.descendants(matching: .any)["card.comment.input"]
        XCTAssertTrue(commentField.waitForExistence(timeout: 3))
        commentField.tap()
        commentField.typeText("Comment from the UI test")
        app.buttons["Post comment"].tap()
        app.buttons["card.save"].tap()

        let savedCard = app.buttons.matching(identifier: NSPredicate(format: "identifier BEGINSWITH %@", "card.open.")).firstMatch
        XCTAssertTrue(savedCard.waitForExistence(timeout: 3))
        savedCard.tap()
        XCTAssertTrue(app.staticTexts["Comment from the UI test"].waitForExistence(timeout: 3))
        app.buttons["Close"].tap()
    }
}
