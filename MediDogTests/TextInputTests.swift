//
//  TextInputTests.swift
//  MediDogTests
//
//  Created by KiwiComp on 2026-12-23.
//

import SwiftUI
import Testing

@testable import MediDog

@MainActor
struct TextInputTests {
    // MARK: When the error is shown

    @Test func errorIsHiddenBeforeTheFieldIsLeft() {
        let visibility = ErrorVisibility()

        #expect(visibility.message(for: "Required", showsError: false) == nil)
    }

    @Test func errorIsShownWhenAskedFor() {
        let visibility = ErrorVisibility()

        #expect(visibility.message(for: "Required", showsError: true) == "Required")
    }

    @Test func errorIsShownAfterLeavingAnInvalidField() {
        var visibility = ErrorVisibility()

        visibility.leaveField(hasError: true)

        #expect(visibility.message(for: "Required", showsError: false) == "Required")
    }

    @Test func leavingAValidFieldDoesNotShowALaterError() {
        var visibility = ErrorVisibility()

        visibility.leaveField(hasError: false)

        #expect(visibility.message(for: "Required", showsError: false) == nil)
    }

    @Test func errorStaysHiddenAfterTheValueHasBeenValid() {
        var visibility = ErrorVisibility()
        visibility.leaveField(hasError: true)

        visibility.becomeValid()

        #expect(visibility.message(for: "Required", showsError: false) == nil)
    }

    // MARK: Layout

    @Test func isAtLeastAsTallAsAControl() {
        #expect(height(of: field()) > AppControlSize.md)
    }

    @Test func untouchedFieldDoesNotShowItsError() {
        #expect(height(of: field(error: "Required")) == height(of: field()))
    }

    @Test func reservedRowKeepsTheHeightWhenTheErrorAppears() {
        let valid = height(of: field(canFail: true))

        #expect(height(of: field(error: "Required", showsError: true, canFail: true)) == valid)
    }

    @Test func reservedRowTakesSpace() {
        #expect(height(of: field(canFail: true)) > height(of: field()))
    }

    @Test func errorAddsARowWhenNoneIsReserved() {
        let valid = height(of: field())

        #expect(height(of: field(error: "Required", showsError: true)) > valid)
    }

    private func field(
        error: String? = nil,
        showsError: Bool = false,
        canFail: Bool = false
    ) -> TextInput {
        TextInput(
            label: "Amount",
            text: .constant(""),
            error: error,
            showsError: showsError,
            canFail: canFail
        )
    }
}
