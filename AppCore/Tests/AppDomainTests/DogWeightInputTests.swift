//
//  DogWeightInputTests.swift
//  AppDomainTests
//
//  Created by KiwiComp on 2026-12-24.
//

import AppDomain
import Foundation
import Testing

struct DogWeightInputTests {
    /// What is typed, and the weight after minus and after plus.
    private static let steps: [(String, String?, String?)] = [
        ("", nil, "0.5"),
        ("0", nil, "0.5"),
        ("0,3", nil, "0.8"),
        ("0,5", nil, "1"),
        ("0,75", "0.5", "1.25"),
        ("12,25", "11.75", "12.75"),
        ("149,8", "149.3", "150"),
        ("150", "149.5", nil),
        ("1000", "150", nil),
        // The number that the text starts with is the one that changes.
        ("12,5,5", "12", "13"),
        ("tolv", nil, "0.5"),
        ("٠٫٥", nil, "1"),
        ("12,", "11.5", "12.5"),
    ]

    @Test(arguments: [
        ("12,5", "12.5"), ("12.5", "12.5"), ("0,01", "0.01"), ("150", "150"), (" 8 ", "8"),
        ("24,25", "24.25"), ("١٢٫٥", "12.5"), ("۱۲٫۵", "12.5"), ("१२.५", "12.5"),
        ("12,", "12"), ("12.", "12"),
    ])
    func readsTheDigitsAndSeparatorsOfOtherLanguages(text: String, expected: String) throws {
        let weight = try #require(Decimal(string: expected))
        let input = DogWeightInput(text: text)

        #expect(input.weight == weight)
        #expect(!input.isError)
    }

    @Test(arguments: ["", "  "])
    func noTextIsNotAnError(text: String) {
        let input = DogWeightInput(text: text)

        #expect(input.weight == nil)
        #expect(!input.isError)
    }

    @Test(arguments: [
        "0", "0,0", "150,01", "151", "1000",
        "12,5,5", "12,555", "1 200", "-5", "tolv", ",5", "١٥١", "١٢٫٥٫٥", "5²",
    ])
    func otherTextIsAnError(text: String) {
        let input = DogWeightInput(text: text)

        #expect(input.weight == nil)
        #expect(input.isError)
    }

    @Test(arguments: [
        ("12a5", "125"), ("24,5 kg", "24,5"), (" 8 ", "8"), ("tolv", ""), ("12,", "12,"),
        ("1 2,5", "12,5"),
        ("-5", "5"), ("12,5,5", "12,5,5"), ("१२.५", "१२.५"),
    ])
    func removesWhatCannotBePartOfAWeight(text: String, expected: String) {
        #expect(DogWeightInput.filtered(text) == expected)
    }

    @Test(arguments: steps)
    func minusAndPlusStayWithinTheLimits(
        text: String, decreased: String?, increased: String?
    ) {
        let input = DogWeightInput(text: text)

        #expect(input.decreased == decreased.flatMap { Decimal(string: $0) })
        #expect(input.increased == increased.flatMap { Decimal(string: $0) })
    }

    @Test(arguments: [("sv_SE", "24,5"), ("en_US", "24.5"), ("sv_SE@numbers=arab", "٢٤٫٥")])
    func textHasTheDigitsAndSeparatorOfTheLocale(locale: String, expected: String) throws {
        let weight = try #require(Decimal(string: "24.5"))
        let text = DogWeightInput.text(for: weight, locale: Locale(identifier: locale))

        #expect(text == expected)
        #expect(DogWeightInput(text: text).weight == weight)
    }
}
