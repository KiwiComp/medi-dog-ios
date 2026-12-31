//
//  FakeUnsavedExpenseRepository.swift
//  MediDogTests
//
//  Created by KiwiComp on 2026-12-28.
//

import AppDomain

/// Keeps the unsaved expense in memory. Give the same one to a new ViewModel to test what happens
/// when the app has been closed in between.
@MainActor
final class FakeUnsavedExpenseRepository: UnsavedExpenseRepository {
    var expense: UnsavedExpense?
    /// Makes every call throw.
    var error: DataError?

    init(_ expense: UnsavedExpense? = nil) {
        self.expense = expense
    }

    @MainActor func unsavedExpense() async throws -> UnsavedExpense? {
        if let error { throw error }
        return expense
    }

    @MainActor func saveUnsavedExpense(_ expense: UnsavedExpense) async throws {
        if let error { throw error }
        self.expense = expense
    }

    @MainActor func deleteUnsavedExpense() async throws {
        if let error { throw error }
        expense = nil
    }
}
