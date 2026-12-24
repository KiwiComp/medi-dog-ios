//
//  DogTextTests.swift
//  MediDogTests
//
//  Created by KiwiComp on 2026-12-24.
//

import AppDomain
import Foundation
import Testing

@testable import MediDog

struct DogTextTests {
    @Test func agesHaveTexts() {
        let texts = [DogAge.underAMonth, .months(1), .months(11), .years(1), .years(12)].map(\.text)

        #expect(Set(texts).count == texts.count)
        #expect(texts.allSatisfy { !$0.contains("common.") })
        #expect(texts[2].contains("11"))
        #expect(texts[4].contains("12"))
    }

    /// A wrong day is only shown west of GMT, so the scheme sets `TZ` to New York for the tests.
    @Test(arguments: [(1, 1), (12, 31)])
    func aDayIsShownAsTheSameDay(month: Int, day: Int) throws {
        try #require(
            TimeZone.current.secondsFromGMT() < 0,
            "The scheme must set TZ to New York for the tests."
        )

        let text = CalendarDay(year: 2020, month: month, day: day).text

        #expect(text.contains("2020"))
        #expect(text.contains("\(day)"))
    }
}
