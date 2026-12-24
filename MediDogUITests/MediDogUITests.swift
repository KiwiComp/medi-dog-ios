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
        let app = XCUIApplication()
        app.launchArguments = ["-AppleLanguages", "(en)", "-AppleLocale", "en_US"]
        app.launch()
        let dogs = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", name))

        XCTAssertTrue(app.buttons["New dog"].waitForExistence(timeout: 10))
        XCTAssertEqual(dogs.count, 0)
        app.buttons["New dog"].tap()

        let nameField = app.textFields["Name"]
        XCTAssertTrue(nameField.waitForExistence(timeout: 10))
        XCTAssertFalse(app.buttons["Add dog"].isEnabled)
        nameField.tap()
        nameField.typeText(name + "\n")
        app.switches["I don’t know the birth date"].switches.firstMatch.tap()
        XCTAssertTrue(app.buttons["Add dog"].isEnabled)
        app.buttons["Add dog"].tap()
        XCTAssertTrue(dogs.firstMatch.waitForExistence(timeout: 10))

        app.terminate()
        app.launch()

        XCTAssertTrue(dogs.firstMatch.waitForExistence(timeout: 10))
    }
}
