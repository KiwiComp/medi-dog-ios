//
//  ExpenseListTests.swift
//  AppDomainTests
//
//  Created by KiwiComp on 2026-12-24.
//

import AppDomain
import Foundation
import Testing

struct ExpenseListTests {
    private static let december = CalendarMonth(CalendarDay(year: 2026, month: 12, day: 1))
    private static let bella = UUID()
    private static let sigge = UUID()

    @Test func onlyTheMonthIsShown() {
        let expenses = [
            expense("Before", CalendarDay(year: 2026, month: 11, day: 30)),
            expense("First", CalendarDay(year: 2026, month: 12, day: 1)),
            expense("Last", CalendarDay(year: 2026, month: 12, day: 31)),
            expense("After", CalendarDay(year: 2027, month: 1, day: 1)),
            expense("A year ago", CalendarDay(year: 2025, month: 12, day: 15)),
        ]

        #expect(notes(expenses, dogID: nil) == ["Last", "First"])
    }

    @Test func onlyTheFilteredDogIsShown() {
        let day = CalendarDay(year: 2026, month: 12, day: 1)
        let expenses = [expense("Bella", day), expense("Sigge", day, dogIDs: [Self.sigge])]

        #expect(notes(expenses, dogID: nil).count == 2)
        #expect(notes(expenses, dogID: Self.sigge) == ["Sigge"])
        #expect(notes(expenses, dogID: UUID()).isEmpty)
    }

    @Test func aSharedExpenseIsShownForEachOfItsDogs() {
        let expenses = [
            expense(
                "Shared", CalendarDay(year: 2026, month: 12, day: 1),
                dogIDs: [Self.bella, Self.sigge])
        ]

        for dogID in [nil, Self.bella, Self.sigge] {
            #expect(notes(expenses, dogID: dogID) == ["Shared"])
        }
        #expect(notes(expenses, dogID: UUID()).isEmpty)
        #expect(expenses.count(month: Self.december, dogID: Self.bella) == 1)
        #expect(expenses.count(month: Self.december, dogID: Self.sigge) == 1)
    }

    @Test func theLatestDayIsFirstAndThenTheOneAddedLast() {
        let third = CalendarDay(year: 2026, month: 12, day: 3)
        let expenses = [
            expense("Added first", third, added: 1),
            expense("Another day", CalendarDay(year: 2026, month: 12, day: 2), added: 9),
            expense("Added last", third, added: 3),
            expense("Added second", third, added: 2),
        ]

        #expect(
            notes(expenses, dogID: nil)
                == ["Added last", "Added second", "Added first", "Another day"])
    }

    @Test func countsTheExpensesOfADogInAMonth() {
        let day = CalendarDay(year: 2026, month: 12, day: 1)
        let expenses = [
            expense("1", day), expense("2", day), expense("3", day, dogIDs: [Self.sigge]),
            expense("4", CalendarDay(year: 2026, month: 11, day: 30)),
        ]

        #expect(expenses.count(month: Self.december, dogID: Self.bella) == 2)
        #expect(expenses.count(month: Self.december, dogID: Self.sigge) == 1)
        #expect(expenses.count(month: Self.december, dogID: UUID()) == 0)
    }

    @Test func findsTheExpenseThatWasSaved() {
        let day = CalendarDay(year: 2026, month: 12, day: 1)
        let old = expense("Old", day, added: 1)
        let added = expense("Added", day, added: 2)
        var changed = old
        changed.updatedAt = Date(timeIntervalSinceReferenceDate: 3)

        #expect([old, added].saved(since: [old]) == added)
        #expect([changed, added].saved(since: [old, added]) == changed)
        #expect([old, added].saved(since: [old, added]) == nil)
        #expect([old].saved(since: [old, added]) == nil)
    }

    private func notes(_ expenses: [Expense], dogID: UUID?) -> [String] {
        expenses.inDisplayOrder(month: Self.december, dogID: dogID).map(\.details.note)
    }

    private func expense(
        _ note: String, _ day: CalendarDay, dogIDs: Set<UUID> = [bella], added: TimeInterval = 0
    ) -> Expense {
        let date = Date(timeIntervalSinceReferenceDate: added)
        return Expense(
            details: ExpenseDetails(
                amount: 100, category: .food, dogIDs: dogIDs, date: day, note: note),
            createdAt: date,
            updatedAt: date
        )
    }
}
