//
//  ExpenseTotalsTests.swift
//  AppDomainTests
//
//  Created by KiwiComp on 2026-12-24.
//

import AppDomain
import Foundation
import Testing

struct ExpenseTotalsTests {
    private static let december = CalendarMonth(CalendarDay(year: 2026, month: 12, day: 1))
    private static let bella = UUID()
    private static let sigge = UUID()
    private static let molly = UUID()

    @Test func addsUpTheMonthAndEachCategory() throws {
        let totals = try totals([
            expense("689.50", .food), expense("1450", .vet), expense("389", .food),
        ])

        #expect(try totals.amount == decimal("2528.50"))
        #expect(totals.categories.map(\.category) == [.vet, .food])
        #expect(try totals.categories.map(\.amount) == [decimal("1450"), decimal("1078.50")])
    }

    @Test func theCategoriesAreInTheOrderTheyAreShown() throws {
        let expenses = try ExpenseCategory.allCases.reversed().map { try expense("10", $0) }

        #expect(totals(expenses).categories.map(\.category) == ExpenseCategory.allCases)
    }

    @Test func aMonthWithoutExpensesCostsNothing() throws {
        let totals = try totals([expense("100", .food, year: 2026, month: 11, day: 30)])

        #expect(totals.amount == 0)
        #expect(totals.categories.isEmpty)
    }

    @Test func onlyTheDaysOfTheMonthAreCounted() throws {
        let totals = try totals([
            expense("1", .food, year: 2026, month: 11, day: 30),
            expense("10", .food, year: 2026, month: 12, day: 1),
            expense("100", .food, year: 2026, month: 12, day: 31),
            expense("1000", .food, year: 2027, month: 1, day: 1),
            expense("10000", .food, year: 2025, month: 12, day: 15),
        ])

        #expect(totals.amount == 110)
    }

    /// With `Double`, ten times 0.10 is not exactly 1.
    @Test func decimalsAreExact() throws {
        let totals = try totals((0..<10).map { _ in try expense("0.10", .other) })

        #expect(totals.amount == 1)
        #expect(totals.categories.map(\.amount) == [1])
    }

    // MARK: Dogs

    @Test func aDogHasOnlyItsOwnExpenses() throws {
        let expenses = [
            try expense("100", .food, dogIDs: [Self.bella]),
            try expense("250", .vet, dogIDs: [Self.sigge]),
        ]

        #expect(totals(expenses).amount == 350)
        #expect(totals(expenses, dogID: Self.sigge).amount == 250)
        #expect(totals(expenses, dogID: Self.sigge).categories.map(\.category) == [.vet])
        #expect(totals(expenses, dogID: Self.molly).categories.isEmpty)
    }

    @Test func aDogHasItsPartOfASharedExpense() throws {
        let expenses = [
            try expense("800", .food, dogIDs: [Self.bella, Self.sigge]),
            try expense("50", .food, dogIDs: [Self.bella]),
        ]

        #expect(totals(expenses, dogID: Self.bella).amount == 450)
        #expect(totals(expenses, dogID: Self.sigge).amount == 400)
        #expect(totals(expenses).amount == 850)
    }

    /// The amounts cannot be split evenly.
    @Test(arguments: ["0.01", "100", "349.95", "9999999.99"])
    func theDogsAddUpToTheTotal(amount: String) throws {
        let dogIDs = [Self.bella, Self.sigge, Self.molly]
        let expenses = [
            try expense(amount, .food, dogIDs: Set(dogIDs)),
            try expense(amount, .vet, dogIDs: [Self.bella, Self.molly]),
            try expense(amount, .food, dogIDs: [Self.sigge]),
        ]
        let all = totals(expenses)
        let dogs = dogIDs.map { expenses.totals(month: Self.december, dogID: $0) }

        #expect(try all.amount == decimal(amount) * 3)
        #expect(dogs.map(\.amount).reduce(0, +) == all.amount)
        for total in all.categories {
            let parts = dogs.flatMap(\.categories).filter { $0.category == total.category }
            #expect(parts.map(\.amount).reduce(0, +) == total.amount)
        }
    }

    // MARK: Fractions

    @Test func theFractionIsComparedWithTheLargestCategory() throws {
        let totals = try totals([
            expense("50", .vet), expense("200", .food), expense("100", .other),
        ])

        #expect(totals.categories.map(\.fraction) == [0.25, 1, 0.5])
    }

    /// One of the dogs has the only öre, and the other one has nothing.
    @Test func aCategoryWhereTheDogHasNothingIsStillThere() throws {
        let expenses = [try expense("0.01", .food, dogIDs: [Self.bella, Self.sigge])]
        let dogs = [Self.bella, Self.sigge].map {
            expenses.totals(month: Self.december, dogID: $0)
        }

        #expect(dogs.allSatisfy { $0.categories.map(\.category) == [.food] })
        #expect(dogs.map(\.amount).min() == 0)
        #expect(dogs.flatMap(\.categories).map(\.fraction).sorted() == [0, 1])
    }

    private func totals(_ expenses: [Expense], dogID: UUID? = nil) -> ExpenseTotals {
        expenses.totals(month: Self.december, dogID: dogID)
    }

    private func expense(
        _ amount: String,
        _ category: ExpenseCategory,
        dogIDs: Set<UUID> = [bella],
        year: Int = 2026,
        month: Int = 12,
        day: Int = 24
    ) throws -> Expense {
        Expense(
            details: ExpenseDetails(
                amount: try decimal(amount),
                category: category,
                dogIDs: dogIDs,
                date: CalendarDay(year: year, month: month, day: day)
            ),
            createdAt: .distantPast,
            updatedAt: .distantPast
        )
    }

    private func decimal(_ text: String) throws -> Decimal {
        try #require(Decimal(string: text))
    }
}
