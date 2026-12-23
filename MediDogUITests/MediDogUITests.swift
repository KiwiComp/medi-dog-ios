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

    @MainActor
    func testLaunchShowsEmptyDogList() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-AppleLanguages", "(en)"]
        app.launch()

        XCTAssertTrue(app.staticTexts["No dogs yet"].waitForExistence(timeout: 10))
    }
}
