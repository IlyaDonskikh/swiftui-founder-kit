import XCTest

@MainActor
final class NotesUITests: XCTestCase {
    func testCreateEditAndDelete() {
        let app = launch(empty: true)
        let add = app.buttons["notes.new"]
        XCTAssertTrue(add.wait(for: \.isEnabled, toEqual: true, timeout: 8))
        screenshot(app, "Empty notebook")
        add.tap()
        let save = app.buttons["editor.save"]
        XCTAssertTrue(save.waitForExistence(timeout: 5))
        XCTAssertFalse(save.isEnabled)
        let title = app.descendants(matching: .any)["editor.title"].firstMatch
        title.tap()
        title.typeText("Launch plan")
        save.tap()

        let note = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", "Launch plan")).firstMatch
        XCTAssertTrue(note.wait(for: \.isHittable, toEqual: true, timeout: 5))
        note.tap()
        let body = app.descendants(matching: .any)["editor.body"].firstMatch
        XCTAssertTrue(body.waitForExistence(timeout: 5))
        body.tap()
        body.typeText("Invite Maya")
        save.tap()
        XCTAssertTrue(note.wait(for: \.isHittable, toEqual: true, timeout: 5))
        XCTAssertTrue(note.label.contains("Invite Maya"))
        note.swipeLeft()
        app.buttons["Delete"].firstMatch.tap()
        let confirm = app.alerts.buttons["Delete"]
        XCTAssertTrue(confirm.waitForExistence(timeout: 5))
        confirm.tap()
        XCTAssertTrue(app.buttons["Create a note"].waitForExistence(timeout: 5))
    }

    func testSearchAndClear() {
        let app = launch()
        let search = app.textFields["notes.search"]
        XCTAssertTrue(search.waitForExistence(timeout: 8))
        screenshot(app, "Notebook")
        search.tap()
        search.typeText("greenhouse")
        XCTAssertTrue(app.staticTexts["Sunday walk"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.staticTexts["The first ten users"].exists)
        app.buttons["Clear search"].tap()
        XCTAssertTrue(app.staticTexts["The first ten users"].waitForExistence(timeout: 5))
    }

    func testSpanishExample() {
        let app = launch(language: "es")
        XCTAssertTrue(app.staticTexts["Los primeros diez usuarios"].waitForExistence(timeout: 8))
        screenshot(app, "Spanish notebook")
    }

    private func launch(empty: Bool = false, language: String = "en") -> XCUIApplication {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["-ui-testing", "-AppleLanguages", "(\(language))",
                               "-AppleLocale", language == "es" ? "es_ES" : "en_US"]
        if empty { app.launchArguments.append("-empty-notebook") }
        app.launch()
        return app
    }

    private func screenshot(_ app: XCUIApplication, _ name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
