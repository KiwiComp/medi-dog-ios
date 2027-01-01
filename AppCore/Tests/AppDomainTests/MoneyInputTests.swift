//
//  MoneyInputTests.swift
//  AppDomainTests
//
//  Created by KiwiComp on 2026-12-24.
//

import AppDomain
import Foundation
import Testing

struct MoneyInputTests {
    @Test(arguments: [
        ("349,50", "349.5"), ("349.50", "349.5"), ("349,5", "349.5"), ("1450", "1450"),
        ("0,01", "0.01"), (" 8 ", "8"), ("1 450,00", "1450"), ("1\u{00A0}450", "1450"),
        ("9999999,99", "9999999.99"), ("٣٤٩٫٥٠", "349.5"), ("125,", "125"), ("125.", "125"),
    ])
    func readsAnAmount(text: String, expected: String) throws {
        let amount = try #require(Decimal(string: expected))
        let input = MoneyInput(text: text)

        #expect(input.amount == amount)
        #expect(!input.isError)
    }

    @Test(arguments: ["", "  "])
    func noTextIsNotAnError(text: String) {
        let input = MoneyInput(text: text)

        #expect(input.amount == nil)
        #expect(!input.isError)
    }

    @Test(arguments: [
        "0", "0,00", "10000000", "349,505", "1,450.00", "3,4,5", "-5", "fem", ",5", "5 kr",
        ",", "3,4,", "1,450.",
    ])
    func otherTextIsAnError(text: String) {
        let input = MoneyInput(text: text)

        #expect(input.amount == nil)
        #expect(input.isError)
    }

    @Test(arguments: [
        ("12a5", "125"), ("349,50 kr", "349,50"), ("SEK 1 450.00", "1450.00"), ("fem", ""),
        ("1 450,00", "1450,00"), ("1\u{00A0}450", "1450"),
        ("👍5²", "5"),
    ])
    func removesWhatCannotBePartOfAnAmount(text: String, expected: String) {
        #expect(MoneyInput.filtered(text) == expected)
    }

    /// Without the wrong character, it would be another amount than the user meant.
    @Test(arguments: ["3,4,5", "349,505", "1,450.00"])
    func keepsWhatIsAnErrorInsteadOfChangingTheAmount(text: String) {
        #expect(MoneyInput.filtered(text) == text)
        #expect(MoneyInput(text: text).isError)
    }

    @Test(arguments: [("-5", "5"), ("\u{2212}5", "5")])
    func minusSignsAreRemoved(text: String, expected: String) {
        #expect(MoneyInput.filtered(text) == expected)
    }

    @Test(arguments: ["", "125,", "349,50", "1450,00", "٣٤٩٫٥٠"])
    func keepsAnAmount(text: String) {
        #expect(MoneyInput.filtered(text) == text)
    }

    @Test(arguments: [("sv_SE", "1450,50"), ("en_US", "1450.50")])
    func textAlwaysHasTwoDecimals(locale: String, expected: String) throws {
        let amount = try #require(Decimal(string: "1450.5"))
        let text = MoneyInput.text(for: amount, locale: Locale(identifier: locale))

        #expect(text == expected)
        #expect(MoneyInput(text: text).amount == amount)
    }
}
