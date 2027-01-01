//
//  AmountFieldTests.swift
//  MediDogTests
//
//  Created by KiwiComp on 2026-12-24.
//

import SwiftUI
import Testing

@testable import MediDog

@MainActor
struct AmountFieldTests {
    @Test func isATallControlWithARowForTheError() {
        let error = height(of: InlineError(message: nil))

        #expect(height(of: field(text: "12.5")) >= AppControlSize.lg + AppSpacing.xs + error)
    }

    @Test(arguments: ["", "12.5"])
    func anErrorIsHiddenUntilTheFieldIsLeft(text: String) throws {
        let valid = try RenderedView(field(text: text), width: 300)
        let invalid = try RenderedView(field(text: text, error: "Enter a weight"), width: 300)

        #expect(invalid.size == valid.size)
        for y in stride(from: 0, to: invalid.size.height, by: 1) {
            #expect(!invalid.pixel(x: -2, y: y).isReddish)
        }
    }

    @Test func aSideWithoutAnActionFades() throws {
        // The middle of minus and plus, from the trailing edge.
        let plus = CGRect(x: 300 - 8 - 22 - 8, y: AppControlSize.lg / 2 - 8, width: 16, height: 16)
        let minus = plus.offsetBy(dx: -44, dy: 0)

        let both = try RenderedView(field(text: "12.5"), width: 300)
        let onlyPlus = try RenderedView(field(text: "", canDecrease: false), width: 300)

        #expect(onlyPlus.contrast(in: minus) < both.contrast(in: minus))
        #expect(onlyPlus.contrast(in: plus) == both.contrast(in: plus))
    }

    private func field(
        text: String,
        error: String? = nil,
        canDecrease: Bool = true
    ) -> AmountField {
        AmountField(
            label: "Weight",
            text: .constant(text),
            placeholder: "0.0",
            error: error,
            filter: { $0 },
            decreaseLabel: "Decrease",
            increaseLabel: "Increase",
            onDecrease: canDecrease ? {} : nil,
            onIncrease: {}
        )
    }
}
