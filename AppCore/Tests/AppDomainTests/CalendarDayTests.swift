//
//  CalendarDayTests.swift
//  AppDomainTests
//
//  Created by KiwiComp on 2026-12-24.
//

import AppDomain
import Foundation
import Testing

struct CalendarDayTests {
    @Test(arguments: [
        (CalendarDay(year: 2027, month: 2, day: 31), 28),
        (CalendarDay(year: 2028, month: 2, day: 31), 29),
        (CalendarDay(year: 2000, month: 2, day: 31), 29),
        (CalendarDay(year: 1900, month: 2, day: 31), 28),
        (CalendarDay(year: 2026, month: 4, day: 31), 30),
        (CalendarDay(year: 2026, month: 12, day: 31), 31),
    ])
    func dayFollowsTheMonth(day: CalendarDay, expected: Int) {
        #expect(day.day == expected)
    }

    /// 23:30 on 31 December in GMT is already the next year in Stockholm.
    @Test func dayDependsOnTheTimeZone() throws {
        let date = CalendarDay(year: 2026, month: 12, day: 31).startInGMT
            .addingTimeInterval(23.5 * 60 * 60)
        let stockholm = try #require(TimeZone(identifier: "Europe/Stockholm"))

        #expect(CalendarDay(date, timeZone: .gmt) == CalendarDay(year: 2026, month: 12, day: 31))
        #expect(CalendarDay(date, timeZone: stockholm) == CalendarDay(year: 2027, month: 1, day: 1))
    }

    @Test(arguments: 1...12)
    func startInGMTGivesTheSameDayBack(month: Int) {
        let day = CalendarDay(year: 2028, month: month, day: 31)

        #expect(CalendarDay(day.startInGMT, timeZone: .gmt) == day)
    }

    @Test(arguments: [
        (1, CalendarDay(year: 2027, month: 1, day: 1)),
        (-31, CalendarDay(year: 2026, month: 11, day: 30)),
        (0, CalendarDay(year: 2026, month: 12, day: 31)),
        (365 + 60, CalendarDay(year: 2028, month: 2, day: 29)),
    ])
    func movesAcrossMonthsAndYears(days: Int, expected: CalendarDay) {
        #expect(CalendarDay(year: 2026, month: 12, day: 31).moved(by: days) == expected)
    }

    @Test func comparesYearThenMonthThenDay() {
        let days = [
            CalendarDay(year: 2025, month: 12, day: 31),
            CalendarDay(year: 2026, month: 1, day: 30),
            CalendarDay(year: 2026, month: 2, day: 1),
            CalendarDay(year: 2026, month: 2, day: 2),
        ]

        #expect(days.reversed().sorted() == days)
    }
}
