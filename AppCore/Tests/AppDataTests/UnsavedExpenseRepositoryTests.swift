//
//  UnsavedExpenseRepositoryTests.swift
//  AppDataTests
//
//  Created by KiwiComp on 2026-12-27.
//

import AppDomain
import Foundation
import Testing

@testable import AppData

struct UnsavedExpenseRepositoryTests {
    /// Not created from the start. Every test has its own.
    private let folder = URL.temporaryDirectory.appending(path: UUID().uuidString)
    private var url: URL { folder.appending(path: "UnsavedExpense.json") }

    /// A new one every time, as when the app has been closed in between.
    private var repository: FileUnsavedExpenseRepository { FileUnsavedExpenseRepository(url: url) }

    private static let filledIn = UnsavedExpense(
        expenseID: UUID(),
        amount: "349,",
        category: .food,
        dogIDs: [UUID(), UUID()],
        date: CalendarDay(year: 2026, month: 12, day: 31),
        note: " Tugg "
    )
    private static let empty = UnsavedExpense(
        expenseID: nil,
        amount: "",
        category: nil,
        dogIDs: [],
        date: CalendarDay(year: 2027, month: 1, day: 1),
        note: ""
    )

    @Test(arguments: [filledIn, empty])
    func isTheSameAfterTheAppHasBeenClosed(expense: UnsavedExpense) async throws {
        defer { removeFolder() }
        #expect(try await repository.unsavedExpense() == nil)

        try await repository.saveUnsavedExpense(expense)

        #expect(try await repository.unsavedExpense() == expense)
    }

    @Test func thereIsOnlyTheLastOne() async throws {
        defer { removeFolder() }
        try await repository.saveUnsavedExpense(Self.filledIn)

        try await repository.saveUnsavedExpense(Self.empty)
        #expect(try await repository.unsavedExpense() == Self.empty)

        try await repository.deleteUnsavedExpense()
        #expect(try await repository.unsavedExpense() == nil)
    }

    @Test func nothingHappensWhenThereIsNoneToDelete() async throws {
        await #expect(throws: Never.self) { try await repository.deleteUnsavedExpense() }
    }

    @Test func aDamagedFileIsTheSameAsNoneAndCanBeReplaced() async throws {
        defer { removeFolder() }
        try await repository.saveUnsavedExpense(Self.filledIn)
        let half = try Data(contentsOf: url).prefix(20)
        try half.write(to: url)

        #expect(try await repository.unsavedExpense() == nil)

        try await repository.saveUnsavedExpense(Self.filledIn)
        #expect(try await repository.unsavedExpense() == Self.filledIn)
    }

    /// Another version of the app can have saved it.
    @Test func aCategoryThatDoesNotExistHasToBeChosenAgain() async throws {
        defer { removeFolder() }
        try await repository.saveUnsavedExpense(Self.filledIn)
        let content = try String(contentsOf: url, encoding: .utf8)
        #expect(content.contains("\"food\""))

        try content.replacing("\"food\"", with: "\"grooming\"")
            .write(to: url, atomically: true, encoding: .utf8)

        let expense = try #require(try await repository.unsavedExpense())
        #expect(expense.category == nil)
        #expect(expense.amount == Self.filledIn.amount)
    }

    /// There is a folder where the file should be, so it can neither be read nor written.
    @Test func aFailureIsNotTheSameAsNone() async throws {
        defer { removeFolder() }
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)

        await #expect(throws: DataError.loadFailed) { try await repository.unsavedExpense() }
        await #expect(throws: DataError.saveFailed) {
            try await repository.saveUnsavedExpense(Self.filledIn)
        }
    }

    private func removeFolder() {
        try? FileManager.default.removeItem(at: folder)
    }
}
