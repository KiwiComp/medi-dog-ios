//
//  FormatTests.swift
//  MediDogTests
//
//  Created by KiwiComp on 2026-12-31.
//

import AppDomain
import Foundation
import Testing

@testable import MediDog

/// The exact texts in the languages of the app. The scheme runs the tests in English, and `/verify`
/// also runs them in Swedish.
struct FormatTests {
    private struct Expected {
        let amount: String
        let currency: String
        let weight: String
        let date: String
        let dayAndMonth: String
        let weekday: String
        let weekdayAndYear: String
        let month: String
    }

    private static let texts = [
        "en_US": Expected(
            amount: "1,450.50",
            currency: "SEK 1,450.50",
            weight: "24.5 kg",
            date: "Dec 9, 2026",
            dayAndMonth: "Dec 9",
            weekday: "Wed, Dec 9",
            weekdayAndYear: "Wed, Dec 9, 2026",
            month: "December"
        ),
        "sv_SE": Expected(
            amount: "1 450,50",
            currency: "1 450,50 kr",
            weight: "24,5 kg",
            date: "9 dec 2026",
            dayAndMonth: "9 dec",
            weekday: "ons 9 dec",
            weekdayAndYear: "ons 9 dec 2026",
            month: "December"
        ),
    ]

    private let expected: Expected
    private let day = CalendarDay(year: 2026, month: 12, day: 9)

    init() throws {
        expected = try #require(
            Self.texts[Locale.current.identifier],
            "Run the tests in English (US) or Swedish (Sweden)."
        )
    }

    @Test func amounts() throws {
        let amount = try #require(Decimal(string: "1450.5"))

        #expect(withPlainSpaces(amount.amountText) == expected.amount)
        #expect(withPlainSpaces(amount.currencyText) == expected.currency)
    }

    @Test func weights() throws {
        let weight = try #require(Decimal(string: "24.5"))

        #expect(String(localized: "dogs.weight \(weight.formatted())") == expected.weight)
    }

    @Test func dates() {
        let sameYear = CalendarDay(year: 2026, month: 12, day: 31)
        let nextYear = CalendarDay(year: 2027, month: 1, day: 1)

        #expect(day.text == expected.date)
        #expect(day.dayAndMonth == expected.dayAndMonth)
        #expect(day.weekdayText(today: sameYear) == expected.weekday)
        #expect(day.weekdayText(today: nextYear) == expected.weekdayAndYear)
        #expect(CalendarMonth(day).title == expected.month)
    }

    /// Numbers have spaces that do not break the line, which look the same in a failed test.
    private func withPlainSpaces(_ text: String) -> String {
        String(text.map { $0.isWhitespace ? " " : $0 })
    }
}
