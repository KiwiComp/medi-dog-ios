//
//  WheelPickerTests.swift
//  MediDogTests
//
//  Created by KiwiComp on 2026-12-24.
//

import AppDomain
import SwiftUI
import Testing

@testable import MediDog

struct WheelPickerTests {
    @Test func anEndlessWheelStartsOver() {
        let rows = WheelRows(values: Array(1...12), isEndless: true)

        #expect(rows.count > 12)
        #expect(rows.value(at: 0) == 1)
        #expect(rows.value(at: 11) == 12)
        #expect(rows.value(at: 12) == 1)
        #expect(rows.value(at: rows.count - 1) == 12)
    }

    @Test func aWheelWithAnEndShowsEveryValueOnce() {
        let rows = WheelRows(values: [2024, 2025, 2026], isEndless: false)

        #expect((0..<rows.count).map(rows.value) == [2024, 2025, 2026])
    }

    @Test(arguments: [(1, 60, 60), (12, 60, 59), (2, 60, 61), (1, 0, 0), (12, 0, 11)])
    func findsTheClosestRowWithAValue(value: Int, near other: Int, expected: Int) {
        let rows = WheelRows(values: Array(1...12), isEndless: true)

        #expect(rows.row(of: value, near: other) == expected)
    }

    /// A birth date in a year without a row once became the first year of the wheel.
    @Test(arguments: [1900, 2027])
    func aMissingValueHasNoRow(value: Int) {
        let rows = WheelRows(values: [2025, 2026], isEndless: false)

        #expect(rows.row(of: 2026, near: 1) == 1)
        #expect(rows.row(of: value, near: 1) == nil)
    }

    /// Editing a dog once moved the birth date to today's day, since the wheels are there before the
    /// dog is loaded.
    @Test func anotherMonthOrYearKeepsTheDayOfTheDate() {
        let birthDate = CalendarDay(year: 2020, month: 5, day: 14)
        var month = ChosenDay()
        var year = ChosenDay()

        let june = month.select(month: 6, from: birthDate)
        let nextYear = year.select(year: 2021, from: birthDate)

        #expect(june == CalendarDay(year: 2020, month: 6, day: 14))
        #expect(nextYear == CalendarDay(year: 2021, month: 5, day: 14))
    }

    @Test func theDayComesBackAfterAShorterMonth() {
        var chosenDay = ChosenDay()

        let february = chosenDay.select(month: 2, from: CalendarDay(year: 2027, month: 1, day: 31))
        #expect(february == CalendarDay(year: 2027, month: 2, day: 28))
        let leapYear = chosenDay.select(year: 2028, from: february)
        #expect(leapYear == CalendarDay(year: 2028, month: 2, day: 29))
        let march = chosenDay.select(month: 3, from: leapYear)
        #expect(march == CalendarDay(year: 2028, month: 3, day: 31))
    }

    @Test func aNewDayReplacesTheOneBefore() {
        var chosenDay = ChosenDay()

        let february = chosenDay.select(month: 2, from: CalendarDay(year: 2027, month: 1, day: 31))
        let tenth = chosenDay.select(day: 10, from: february)
        #expect(tenth == CalendarDay(year: 2027, month: 2, day: 10))

        #expect(
            chosenDay.select(month: 3, from: tenth) == CalendarDay(year: 2027, month: 3, day: 10))
    }

    @MainActor
    @Test func isThreeRowsTallAndTallerWithLargeText() {
        let picker = WheelPicker(
            date: .constant(nil),
            startDate: CalendarDay(year: 2026, month: 12, day: 24),
            years: 1986...2026
        )

        #expect(height(of: picker) == 3 * AppControlSize.sm)
        #expect(height(of: picker, textSize: .accessibility3) > 3 * AppControlSize.sm)
    }
}
