//
//  DogAgeTests.swift
//  AppDomainTests
//
//  Created by KiwiComp on 2026-12-24.
//

import AppDomain
import Testing

struct DogAgeTests {
    private static let today = CalendarDay(year: 2026, month: 12, day: 24)

    @Test(arguments: [
        (CalendarDay(year: 2026, month: 12, day: 24), DogAge.underAMonth),
        (CalendarDay(year: 2026, month: 11, day: 25), .underAMonth),
        (CalendarDay(year: 2026, month: 11, day: 24), .months(1)),
        (CalendarDay(year: 2025, month: 12, day: 25), .months(11)),
        (CalendarDay(year: 2025, month: 12, day: 24), .years(1)),
        (CalendarDay(year: 2020, month: 5, day: 14), .years(6)),
    ])
    func ageIsCountedInWholeMonthsAndYears(birthDate: CalendarDay, age: DogAge) {
        #expect(DogAge(birthDate: birthDate, today: Self.today) == age)
    }

    @Test func dogBornOnALeapDayTurnsOneOnTheFirstOfMarch() {
        let leapDay = CalendarDay(year: 2024, month: 2, day: 29)
        let before = CalendarDay(year: 2025, month: 2, day: 28)
        let after = CalendarDay(year: 2025, month: 3, day: 1)

        #expect(DogAge(birthDate: leapDay, today: before) == .months(11))
        #expect(DogAge(birthDate: leapDay, today: after) == .years(1))
    }

    @Test func dogBornInTheFutureHasNoAge() {
        let tomorrow = CalendarDay(year: 2026, month: 12, day: 25)

        #expect(DogAge(birthDate: tomorrow, today: Self.today) == nil)
    }
}
