//
//  CalendarMonthTests.swift
//  AppDomainTests
//
//  Created by KiwiComp on 2026-12-24.
//

import AppDomain
import Testing

struct CalendarMonthTests {
    @Test(arguments: [
        (0, 2026, 12), (1, 2027, 1), (13, 2028, 1), (-1, 2026, 11), (-11, 2026, 1),
        (-12, 2025, 12), (-24, 2024, 12),
    ])
    func movesAcrossYears(months: Int, year: Int, month: Int) {
        let december = CalendarMonth(CalendarDay(year: 2026, month: 12, day: 24))

        #expect(
            december.moved(by: months)
                == CalendarMonth(CalendarDay(year: year, month: month, day: 1)))
    }

    @Test func comparesYearThenMonth() {
        let december = CalendarMonth(CalendarDay(year: 2025, month: 12, day: 1))
        let january = CalendarMonth(CalendarDay(year: 2026, month: 1, day: 31))
        let february = CalendarMonth(CalendarDay(year: 2026, month: 2, day: 1))

        #expect([february, december, january].sorted() == [december, january, february])
    }

    @Test func startsOnItsFirstDay() {
        let month = CalendarMonth(CalendarDay(year: 2026, month: 12, day: 24))

        #expect(month.firstDay == CalendarDay(year: 2026, month: 12, day: 1))
    }
}
