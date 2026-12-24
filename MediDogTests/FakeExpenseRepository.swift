//
//  FakeExpenseRepository.swift
//  MediDogTests
//
//  Created by KiwiComp on 2026-12-24.
//

import AppDomain
import Foundation

/// Keeps expenses in memory. An observation gives the expenses, and then `laterExpenses`, and ends,
/// so that a test can wait for it. Observe again to get the changes.
@MainActor
final class FakeExpenseRepository: ExpenseRepository {
    var expenses: [Expense]
    /// The updates that the same observation gives after `expenses`.
    var laterExpenses: [[Expense]] = []
    /// Makes every call throw.
    var error: DataError?
    /// Runs once, in the middle of the next change.
    var duringNextChange: (() async -> Void)?
    private(set) var numberOfChanges = 0

    init(_ expenses: [Expense] = []) {
        self.expenses = expenses
    }

    @MainActor func observeExpenses() async -> AsyncThrowingStream<[Expense], any Error> {
        AsyncThrowingStream { continuation in
            if let error {
                continuation.finish(throwing: error)
            } else {
                for expenses in [expenses] + laterExpenses { continuation.yield(expenses) }
                continuation.finish()
            }
        }
    }

    @MainActor func expense(id: UUID) async throws -> Expense? {
        if let error { throw error }
        return expenses.first { $0.id == id }
    }

    @MainActor func addExpense(_ details: ExpenseDetails) async throws {
        try await change { time in
            expenses.append(Expense(details: details, createdAt: time, updatedAt: time))
        }
    }

    @MainActor func updateExpense(id: UUID, details: ExpenseDetails) async throws {
        try await change { time in
            guard let index = expenses.firstIndex(where: { $0.id == id }) else {
                throw DataError.saveFailed
            }
            expenses[index].details = details
            expenses[index].updatedAt = time
        }
    }

    @MainActor func deleteExpense(id: UUID) async throws {
        try await change { _ in expenses.removeAll { $0.id == id } }
    }

    /// Every change gets a later time than the one before.
    private func change(_ update: (Date) throws -> Void) async throws {
        let duringChange = duringNextChange
        duringNextChange = nil
        await duringChange?()
        if let error { throw error }
        numberOfChanges += 1
        try update(Date(timeIntervalSince1970: Double(numberOfChanges)))
    }
}

extension Expense {
    static func example(
        _ note: String = "",
        dog: Dog,
        sharedWith others: [Dog] = [],
        year: Int = 2026,
        month: Int = 12,
        day: Int = 1,
        amount: Decimal = 100,
        category: ExpenseCategory = .food
    ) -> Expense {
        Expense(
            details: ExpenseDetails(
                amount: amount,
                category: category,
                dogIDs: Set(([dog] + others).map(\.id)),
                date: CalendarDay(year: year, month: month, day: day),
                note: note
            ),
            createdAt: .distantPast,
            updatedAt: .distantPast
        )
    }
}
