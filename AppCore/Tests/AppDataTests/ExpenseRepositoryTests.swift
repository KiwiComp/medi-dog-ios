//
//  ExpenseRepositoryTests.swift
//  AppDataTests
//
//  Created by KiwiComp on 2026-12-24.
//

import AppDomain
import Foundation
import Testing

@testable import AppData

// The time limit makes a test fail instead of waiting forever if no update arrives.
@Suite(.timeLimit(.minutes(1)))
struct ExpenseRepositoryTests {
    private let clock = TestClock()
    private let database: Database
    private let dogRepository: any DogRepository
    private let repository: any ExpenseRepository

    init() throws {
        let clock = clock
        database = Database(modelContainer: try TestStore.container(for: ExpenseEntity.self))
        dogRepository = SwiftDataDogRepository(database: database, now: { clock.now })
        // A store in memory has no volume where the free space could be checked.
        repository = SwiftDataExpenseRepository(
            database: database, now: { clock.now }, requireSpace: { _ in })
    }

    @Test func addedExpenseReachesAnActiveObservation() async throws {
        let details = details(dogIDs: [try await addDog("Bella")])
        var updates = await repository.observeExpenses().makeAsyncIterator()
        #expect(try await updates.next() == [])

        try await repository.addExpense(details, receipt: nil)

        let expenses = try #require(try await updates.next())
        #expect(expenses.map(\.details) == [details])
        #expect(expenses.first?.createdAt == clock.now)
        #expect(expenses.first?.updatedAt == clock.now)
    }

    @Test(arguments: ExpenseCategory.allCases)
    func everyCategoryIsStored(category: ExpenseCategory) async throws {
        var details = details(dogIDs: [try await addDog("Bella")])
        details.category = category

        try await repository.addExpense(details, receipt: nil)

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
        try await repository.updateExpense(id: expense.id, details: changed, receipt: .keep)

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
        try await repository.addExpense(details(dogIDs: [dogID]), receipt: nil)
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
        try await repository.addExpense(details(dogIDs: [sigge, molly]), receipt: nil)

        #expect(expense.details.dogIDs == [bella, sigge])
        #expect(
            Set(try await expenses().map(\.details.dogIDs)) == [[bella, sigge], [sigge, molly]])
    }

    @Test func theDogsOfAnExpenseCanBeChanged() async throws {
        let bella = try await addDog("Bella")
        let sigge = try await addDog("Sigge")
        let expense = try await addExpense(dogIDs: [bella])
        let other = details(dogIDs: [bella, sigge])
        try await repository.addExpense(other, receipt: nil)

        for dogIDs: Set<UUID> in [[bella, sigge], [sigge], [bella]] {
            try await repository.updateExpense(
                id: expense.id, details: details(dogIDs: dogIDs), receipt: .keep)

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
        try await repository.updateExpense(id: expense.id, details: changed, receipt: .keep)
        #expect(try await expenses().map(\.details) == [changed])
    }

    @Test func anExpenseWithoutADogIsNotSaved() async throws {
        let expense = try await addExpense(dogIDs: [try await addDog("Bella")])

        await #expect(throws: DataError.saveFailed) {
            try await repository.addExpense(details(dogIDs: [UUID()]), receipt: nil)
        }
        await #expect(throws: DataError.saveFailed) {
            try await repository.updateExpense(
                id: expense.id, details: details(dogIDs: [UUID()]), receipt: .keep)
        }

        #expect(try await expenses() == [expense])
    }

    @Test func anExpenseIsNotSavedIfOneOfItsDogsIsGone() async throws {
        let dogID = try await addDog("Bella")
        let expense = try await addExpense(dogIDs: [dogID])

        for dogIDs: Set<UUID> in [[dogID, UUID()], []] {
            await #expect(throws: DataError.saveFailed) {
                try await repository.addExpense(details(dogIDs: dogIDs), receipt: nil)
            }
            await #expect(throws: DataError.saveFailed) {
                try await repository.updateExpense(
                    id: expense.id, details: details(dogIDs: dogIDs), receipt: .keep)
            }
        }

        #expect(try await expenses() == [expense])
    }

    @Test func changingAnUnknownExpenseFailsAndChangesNothing() async throws {
        let dogID = try await addDog("Bella")
        let expense = try await addExpense(dogIDs: [dogID])

        await #expect(throws: DataError.saveFailed) {
            try await repository.updateExpense(
                id: UUID(), details: details(dogIDs: [dogID]), receipt: .keep)
        }

        #expect(try await expenses() == [expense])
    }

    // MARK: Receipts

    private static let photo = Data("Photo".utf8)
    private static let otherPhoto = Data("Another photo".utf8)

    @Test func aReceiptIsSavedWithTheExpense() async throws {
        let dogID = try await addDog("Bella")
        try await repository.addExpense(details(dogIDs: [dogID]), receipt: nil)
        let without = try #require(try await expenses().first)

        try await repository.addExpense(details(dogIDs: [dogID]), receipt: Self.photo)

        let with = try #require(try await expenses().first { $0.id != without.id })
        #expect(with.hasReceipt)
        #expect(try await repository.expense(id: with.id) == with)
        #expect(try await repository.receiptPhoto(expenseID: with.id) == Self.photo)
        #expect(!without.hasReceipt)
        #expect(try await expenses().contains(without))
        #expect(try await repository.expense(id: without.id) == without)
        #expect(try await repository.receiptPhoto(expenseID: without.id) == nil)
    }

    @Test func aReceiptThatIsAddedLaterReachesAnActiveObservation() async throws {
        let expense = try await addExpense(dogIDs: [try await addDog("Bella")])
        var updates = await repository.observeExpenses().makeAsyncIterator()
        #expect(try await updates.next() == [expense])
        clock.advance()

        try await repository.updateExpense(
            id: expense.id, details: expense.details, receipt: .replace(Self.photo))

        var expected = expense
        expected.hasReceipt = true
        expected.updatedAt = clock.now
        #expect(expected.updatedAt != expense.updatedAt)
        #expect(try await updates.next() == [expected])
        #expect(try await repository.receiptPhoto(expenseID: expense.id) == Self.photo)
    }

    /// The photo is loaded again when `updatedAt` changes.
    @Test(
        arguments: [
            (.replace(otherPhoto), otherPhoto),
            (.remove, nil),
            (.keep, photo),
        ] as [(ReceiptChange, Data?)]
    )
    func aReceiptCanBeChanged(change: ReceiptChange, expected: Data?) async throws {
        let expense = try await addExpense(
            dogIDs: [try await addDog("Bella")], receipt: Self.photo)
        var updates = await repository.observeExpenses().makeAsyncIterator()
        #expect(try await updates.next()?.first?.hasReceipt == true)
        var changed = expense.details
        changed.note = "Changed"
        clock.advance()

        try await repository.updateExpense(id: expense.id, details: changed, receipt: change)

        let updated = try #require(try await updates.next()?.first)
        #expect(updated.details == changed)
        #expect(updated.hasReceipt == (expected != nil))
        #expect(updated.updatedAt == clock.now)
        #expect(updated.updatedAt != expense.updatedAt)
        #expect(try await repository.receiptPhoto(expenseID: expense.id) == expected)
    }

    @Test func aFailedChangeKeepsTheReceipt() async throws {
        let expense = try await addExpense(
            dogIDs: [try await addDog("Bella")], receipt: Self.photo)

        for receipt in [ReceiptChange.remove, .replace(Self.otherPhoto)] {
            await #expect(throws: DataError.saveFailed) {
                try await repository.updateExpense(
                    id: expense.id, details: details(dogIDs: [UUID()]), receipt: receipt)
            }
        }

        #expect(try await expenses() == [expense])
        #expect(try await repository.receiptPhoto(expenseID: expense.id) == Self.photo)
    }

    /// Core Data would close the app if it tried to save the photo.
    @Test func nothingIsSavedWhenThereIsNoRoomForTheReceipt() async throws {
        let expense = try await addExpense(
            dogIDs: [try await addDog("Bella")], receipt: Self.photo)
        var changed = expense.details
        changed.note = "Changed"
        // There is room for the photo, but not for everything that is written with it.
        let full = SwiftDataExpenseRepository(
            database: database,
            now: { .distantFuture },
            requireSpace: { byteCount in
                if byteCount > Self.otherPhoto.count { throw CocoaError(.fileWriteOutOfSpace) }
            }
        )

        await #expect(throws: DataError.storageFull) {
            try await full.addExpense(changed, receipt: Self.otherPhoto)
        }
        await #expect(throws: DataError.storageFull) {
            try await full.updateExpense(
                id: expense.id, details: changed, receipt: .replace(Self.otherPhoto))
        }
        #expect(try await expenses() == [expense])
        #expect(try await repository.receiptPhoto(expenseID: expense.id) == Self.photo)

        // No photo is written, so the rest can still be saved.
        try await full.updateExpense(id: expense.id, details: changed, receipt: .keep)
        #expect(try await expenses().map(\.details) == [changed])
    }

    @Test func aReceiptIsDeletedWithItsExpense() async throws {
        let expense = try await addExpense(
            dogIDs: [try await addDog("Bella")], receipt: Self.photo)
        #expect(try await repository.receiptPhoto(expenseID: expense.id) != nil)

        try await repository.deleteExpense(id: expense.id)

        #expect(try await repository.receiptPhoto(expenseID: expense.id) == nil)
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

    private func addExpense(dogIDs: Set<UUID>, receipt: Data? = nil) async throws -> Expense {
        try await repository.addExpense(details(dogIDs: dogIDs), receipt: receipt)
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
