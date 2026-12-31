//
//  UnsavedExpenseRepository.swift
//  AppDomain
//
//  Created by KiwiComp on 2026-12-27.
//

/// Keeps what the user has filled in when iOS closes the app, which it does when a permission is
/// changed in the phone's settings. There is never more than one unsaved expense.
public protocol UnsavedExpenseRepository: Sendable {
    /// `nil` if there is none.
    func unsavedExpense() async throws -> UnsavedExpense?
    /// Replaces the one that is already there.
    func saveUnsavedExpense(_ expense: UnsavedExpense) async throws
    /// Does nothing if there is none.
    func deleteUnsavedExpense() async throws
}
