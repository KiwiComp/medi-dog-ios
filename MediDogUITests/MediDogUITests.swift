//
//  MediDogUITests.swift
//  MediDogUITests
//
//  Created by KiwiComp on 2026-12-23.
//

import XCTest

final class MediDogUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    /// Leaves the dog in the simulator, so the name has to be new every time.
    @MainActor
    func testAddedDogIsStillThereAfterRestart() throws {
        let name = "Test \(Int(Date().timeIntervalSince1970))"
        let app = launch()
        let dogs = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", name))

        openDogs(in: app)
        XCTAssertEqual(dogs.count, 0)
        try addDog(name, in: app)
        XCTAssertTrue(dogs.firstMatch.waitForExistence(timeout: 10))

        app.terminate()
        app.launch()
        openDogs(in: app)

        XCTAssertTrue(dogs.firstMatch.waitForExistence(timeout: 10))
    }

    /// Leaves a dog and an expense in the simulator, so their names have to be new every time.
    @MainActor
    func testAddedExpenseIsStillThereAfterRestart() throws {
        let time = Int(Date().timeIntervalSince1970)
        let app = launch()
        let note = "Food \(time)"
        let expenses = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", note))

        openDogs(in: app)
        try addDog("Expense \(time)", in: app)
        // The new dog is selected, and its expenses are opened from there.
        let shortcut = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Expenses in'"))
        XCTAssertTrue(shortcut.firstMatch.waitForExistence(timeout: 10))
        shortcut.firstMatch.tap()
        XCTAssertTrue(app.buttons["New expense"].waitForExistence(timeout: 10))
        XCTAssertEqual(expenses.count, 0)
        app.buttons["New expense"].tap()

        let amount = app.textFields["Amount in kronor"]
        XCTAssertTrue(amount.waitForExistence(timeout: 10))
        XCTAssertFalse(app.buttons["Save expense"].isEnabled)
        amount.tap()
        amount.typeText("349.50")
        app.buttons["Category"].tap()
        app.buttons["Food"].tap()
        let noteField = app.textFields["Note, optional"]
        noteField.tap()
        noteField.typeText(note + "\n")
        XCTAssertTrue(app.buttons["Save expense"].isEnabled)
        app.buttons["Save expense"].tap()
        XCTAssertTrue(expenses.firstMatch.waitForExistence(timeout: 10))

        app.terminate()
        app.launch()

        // There is an active dog, so the app starts in Expenses.
        XCTAssertTrue(expenses.firstMatch.waitForExistence(timeout: 10))
        XCTAssertTrue(expenses.firstMatch.label.contains("349.50"))

        // The expense opens on top of the tabs, and the button goes back to them.
        expenses.firstMatch.tap()
        let back = app.buttons["Back to Expenses"]
        XCTAssertTrue(back.waitForExistence(timeout: 10))
        XCTAssertTrue(app.staticTexts[note].exists)
        XCTAssertFalse(app.buttons["New expense"].isHittable)
        back.tap()
        XCTAssertTrue(app.buttons["New expense"].waitForExistence(timeout: 10))
        XCTAssertTrue(back.waitForNonExistence(timeout: 10))
        XCTAssertTrue(app.buttons["New expense"].isHittable)
    }

    @MainActor
    private func launch() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-AppleLanguages", "(en)", "-AppleLocale", "en_US"]
        app.launch()
        return app
    }

    /// The app starts in Expenses if there is an active dog.
    @MainActor
    private func openDogs(in app: XCUIApplication) {
        // A tab is found twice, as a tab and as the button inside it.
        let tab = app.buttons["Dogs"].firstMatch
        XCTAssertTrue(tab.waitForExistence(timeout: 10))
        tab.tap()
        XCTAssertTrue(app.buttons["New dog"].waitForExistence(timeout: 10))
    }

    @MainActor
    private func addDog(_ name: String, in app: XCUIApplication) throws {
        // Without an active dog, the hidden Expenses tab has the same button, which is also found.
        let newDog = app.buttons.matching(identifier: "New dog").allElementsBoundByIndex
        try XCTUnwrap(newDog.first { $0.isHittable }).tap()
        let nameField = app.textFields["Name"]
        XCTAssertTrue(nameField.waitForExistence(timeout: 10))
        XCTAssertFalse(app.buttons["Add dog"].isEnabled)
        nameField.tap()
        nameField.typeText(name + "\n")
        app.switches["I don’t know the birth date"].switches.firstMatch.tap()
        XCTAssertTrue(app.buttons["Add dog"].isEnabled)
        app.buttons["Add dog"].tap()
    }
}
