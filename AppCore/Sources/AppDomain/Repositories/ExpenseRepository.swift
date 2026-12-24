//
//  ExpenseRepository.swift
//  AppDomain
//
//  Created by KiwiComp on 2026-12-24.
//

import Foundation

public protocol ExpenseRepository: Sendable {
    /// The expenses of all dogs, also the archived ones, in no particular order.
    func observeExpenses() async -> AsyncThrowingStream<[Expense], any Error>
    /// `nil` if there is no such expense.
    func expense(id: UUID) async throws -> Expense?
    func addExpense(_ details: ExpenseDetails) async throws
    func updateExpense(id: UUID, details: ExpenseDetails) async throws
    func deleteExpense(id: UUID) async throws
}
