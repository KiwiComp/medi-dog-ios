//
//  ExpenseRepositoryTests.swift
//  AppDataTests
//
//  Created by KiwiComp on 2026-12-24.
//

import AppDomain
import Foundation
import SwiftData
import Testing

@testable import AppData

// The time limit makes a test fail instead of waiting forever if no update arrives.
@Suite(.timeLimit(.minutes(1)))
struct ExpenseRepositoryTests {
    private let clock = TestClock()
    private let dogRepository: any DogRepository
    private let repository: any ExpenseRepository

    init() throws {
        let clock = clock
        let dataLayer = try DataLayer(
            configuration: ModelConfiguration(isStoredInMemoryOnly: true),
            now: { clock.now }
        )
        dogRepository = dataLayer.dogRepository
        repository = dataLayer.expenseRepository
    }

    @Test func addedExpenseReachesAnActiveObservation() async throws {
        let details = details(dogIDs: [try await addDog("Bella")])
        var updates = await repository.observeExpenses().makeAsyncIterator()
        #expect(try await updates.next() == [])

        try await repository.addExpense(details)

        let expenses = try #require(try await updates.next())
        #expect(expenses.map(\.details) == [details])
        #expect(expenses.first?.createdAt == clock.now)
        #expect(expenses.first?.updatedAt == clock.now)
    }

    @Test(arguments: ExpenseCategory.allCases)
    func everyCategoryIsStored(category: ExpenseCategory) async throws {
        var details = details(dogIDs: [try await addDog("Bella")])
        details.category = category

        try await repository.addExpense(details)

        #expect(try await expenses().map(\.details.category) == [category])
    }

    @Test func updatedExpenseReachesAnActiveObservation() async throws {
        let expense = try await addExpense(dogIDs: [try await addDog("Bella")])
        let otherDogID = try await addDog("Sigge")
        var updates = await repository.observeExpenses().makeAsyncIterator()
        #expect(try await updates.next() == [expense])

        let added = clock.now
        clock.advance()
        let changed = ExpenseDetails(
            amount: 95, category: .vet, dogIDs: [otherDogID],
            date: CalendarDay(year: 2026, month: 11, day: 30))
        try await repository.updateExpense(id: expense.id, details: changed)

        let updated = try #require(try await updates.next()?.first)
        #expect(updated.id == expense.id)
        #expect(updated.details == changed)
        #expect(updated.createdAt == added)
        #expect(updated.updatedAt == clock.now)
        #expect(try await repository.expense(id: expense.id) == updated)
    }

    @Test func onlyTheDeletedExpenseDisappears() async throws {
        let dogID = try await addDog("Bella")
        let first = try await addExpense(dogIDs: [dogID])
        try await repository.addExpense(details(dogIDs: [dogID]))
        var updates = await repository.observeExpenses().makeAsyncIterator()
        #expect(try await updates.next()?.count == 2)

        try await repository.deleteExpense(id: first.id)

        let left = try #require(try await updates.next())
        #expect(left.count == 1)
        #expect(left.first?.id != first.id)
        #expect(try await repository.expense(id: first.id) == nil)
        #expect(try await dogs().map(\.id) == [dogID])
    }

    @Test func severalDogsShareAnExpense() async throws {
        let bella = try await addDog("Bella")
        let sigge = try await addDog("Sigge")
        let molly = try await addDog("Molly")

        let expense = try await addExpense(dogIDs: [bella, sigge])
        try await repository.addExpense(details(dogIDs: [sigge, molly]))

        #expect(expense.details.dogIDs == [bella, sigge])
        #expect(
            Set(try await expenses().map(\.details.dogIDs)) == [[bella, sigge], [sigge, molly]])
    }

    @Test func theDogsOfAnExpenseCanBeChanged() async throws {
        let bella = try await addDog("Bella")
        let sigge = try await addDog("Sigge")
        let expense = try await addExpense(dogIDs: [bella])
        let other = details(dogIDs: [bella, sigge])
        try await repository.addExpense(other)

        for dogIDs: Set<UUID> in [[bella, sigge], [sigge], [bella]] {
            try await repository.updateExpense(id: expense.id, details: details(dogIDs: dogIDs))

            #expect(try await repository.expense(id: expense.id)?.details.dogIDs == dogIDs)
        }

        let left = try #require(try await expenses().first { $0.id != expense.id })
        #expect(left.details == other)
    }

    @Test func aSharedExpenseStaysTheSameWhenTheDogsChange() async throws {
        let bella = try await addDog("Bella")
        let expense = try await addExpense(dogIDs: [bella, try await addDog("Sigge")])

        try await dogRepository.archiveDog(id: bella)
        _ = try await addDog("Molly")

        #expect(try await expenses() == [expense])
    }

    @Test func anArchivedDogKeepsItsExpenses() async throws {
        let dogID = try await addDog("Bella")
        let expense = try await addExpense(dogIDs: [dogID])

        try await dogRepository.archiveDog(id: dogID)

        #expect(try await expenses() == [expense])
        var changed = expense.details
        changed.note = "Changed"
        try await repository.updateExpense(id: expense.id, details: changed)
        #expect(try await expenses().map(\.details) == [changed])
    }

    @Test func anExpenseWithoutADogIsNotSaved() async throws {
        let expense = try await addExpense(dogIDs: [try await addDog("Bella")])

        await #expect(throws: DataError.saveFailed) {
            try await repository.addExpense(details(dogIDs: [UUID()]))
        }
        await #expect(throws: DataError.saveFailed) {
            try await repository.updateExpense(id: expense.id, details: details(dogIDs: [UUID()]))
        }

        #expect(try await expenses() == [expense])
    }

    @Test func anExpenseIsNotSavedIfOneOfItsDogsIsGone() async throws {
        let dogID = try await addDog("Bella")
        let expense = try await addExpense(dogIDs: [dogID])

        for dogIDs: Set<UUID> in [[dogID, UUID()], []] {
            await #expect(throws: DataError.saveFailed) {
                try await repository.addExpense(details(dogIDs: dogIDs))
            }
            await #expect(throws: DataError.saveFailed) {
                try await repository.updateExpense(id: expense.id, details: details(dogIDs: dogIDs))
            }
        }

        #expect(try await expenses() == [expense])
    }

    @Test func changingAnUnknownExpenseFailsAndChangesNothing() async throws {
        let dogID = try await addDog("Bella")
        let expense = try await addExpense(dogIDs: [dogID])

        await #expect(throws: DataError.saveFailed) {
            try await repository.updateExpense(id: UUID(), details: details(dogIDs: [dogID]))
        }

        #expect(try await expenses() == [expense])
    }

    private func details(dogIDs: Set<UUID>) -> ExpenseDetails {
        ExpenseDetails(
            amount: 349.5,
            category: .food,
            dogIDs: dogIDs,
            date: CalendarDay(year: 2026, month: 12, day: 24),
            note: "Tuggben"
        )
    }

    private func addDog(_ name: String) async throws -> UUID {
        try await dogRepository.addDog(DogDetails(name: name))
        return try #require(try await dogs().first { $0.details.name == name }).id
    }

    private func addExpense(dogIDs: Set<UUID>) async throws -> Expense {
        try await repository.addExpense(details(dogIDs: dogIDs))
        return try #require(try await expenses().first)
    }

    private func dogs() async throws -> [Dog] {
        var updates = await dogRepository.observeDogs().makeAsyncIterator()
        return try #require(try await updates.next())
    }

    private func expenses() async throws -> [Expense] {
        var updates = await repository.observeExpenses().makeAsyncIterator()
        return try #require(try await updates.next())
    }
}
