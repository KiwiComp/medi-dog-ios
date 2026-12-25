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
    /// The photo of the receipt. `nil` if there is no receipt, or no such expense.
    func receiptPhoto(expenseID: UUID) async throws -> Data?
    /// - Parameter receipt: The photo of the receipt, if there is one.
    func addExpense(_ details: ExpenseDetails, receipt: Data?) async throws
    func updateExpense(id: UUID, details: ExpenseDetails, receipt: ReceiptChange) async throws
    /// Also deletes the receipt.
    func deleteExpense(id: UUID) async throws
}
