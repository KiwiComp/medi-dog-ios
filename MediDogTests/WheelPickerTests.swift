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

    /// The form for an expense has buttons for the day before and after, next to the wheels. The day
    /// that was chosen with a wheel before them once came back.
    @Test func aDateChangedOutsideTheWheelsKeepsItsDay() {
        let start = CalendarDay(year: 2026, month: 12, day: 24)
        var afterDay = ChosenDay()
        var afterMonth = ChosenDay()

        let fifteenth = afterDay.select(day: 15, from: start)
        #expect(fifteenth == CalendarDay(year: 2026, month: 12, day: 15))
        #expect(
            afterDay.select(month: 11, from: fifteenth.moved(by: 2))
                == CalendarDay(year: 2026, month: 11, day: 17))

        let november = afterMonth.select(month: 11, from: start)
        #expect(november == CalendarDay(year: 2026, month: 11, day: 24))
        #expect(
            afterMonth.select(year: 2025, from: november.moved(by: -3))
                == CalendarDay(year: 2025, month: 11, day: 21))
    }

    // MARK: Last date

    @Test func aDateIsNeverLaterThanTheLastOne() {
        let last = CalendarDay(year: 2026, month: 3, day: 5)
        var day = ChosenDay()
        var month = ChosenDay()
        var year = ChosenDay()

        #expect(day.select(day: 6, from: last, last: last) == last)
        #expect(day.select(day: 4, from: last, last: last) == last.moved(by: -1))
        let february = CalendarDay(year: 2026, month: 2, day: 20)
        #expect(month.select(month: 3, from: february, last: last) == last)
        let earlier = CalendarDay(year: 2025, month: 11, day: 20)
        #expect(year.select(year: 2026, from: earlier, last: last) == last)
    }

    @Test func aDayThatWasNotAllowedDoesNotComeBack() {
        let last = CalendarDay(year: 2026, month: 12, day: 24)
        var chosenDay = ChosenDay()

        let limited = chosenDay.select(day: 28, from: last, last: last)
        let november = chosenDay.select(month: 11, from: limited, last: last)

        #expect(november == CalendarDay(year: 2026, month: 11, day: 24))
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
