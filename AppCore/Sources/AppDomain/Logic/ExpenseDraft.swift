//
//  ExpenseDraft.swift
//  AppDomain
//
//  Created by KiwiComp on 2026-12-24.
//

import Foundation

/// An expense while the user is filling in or changing it.
public struct ExpenseDraft: Equatable, Sendable {
    /// The amount as it is typed.
    public var amount = ""
    /// `nil` until the user has chosen one. It is never suggested.
    public var category: ExpenseCategory?
    /// Empty until the user has chosen one, unless it is clear which dog it is.
    public var dogIDs: Set<UUID>
    public var date: CalendarDay
    public var note = ""
    /// The photo of the receipt. `nil` when there is none.
    public var receipt: Data?

    /// The date that is already saved. It can be later than today if the clock has been changed.
    private let savedDate: CalendarDay?
    private let savedReceipt: Data?

    public init(date: CalendarDay, dogIDs: Set<UUID> = []) {
        self.date = date
        self.dogIDs = dogIDs
        savedDate = nil
        savedReceipt = nil
    }

    /// - Parameter receipt: The photo that is already saved, if there is one.
    public init(_ details: ExpenseDetails, receipt: Data?, locale: Locale) {
        amount = MoneyInput.text(for: details.amount, locale: locale)
        category = details.category
        dogIDs = details.dogIDs
        date = details.date
        note = details.note
        self.receipt = receipt
        savedDate = details.date
        savedReceipt = receipt
    }

    public var amountInput: MoneyInput { MoneyInput(text: amount) }

    /// What to do with the receipt when an expense that already exists is saved.
    public var receiptChange: ReceiptChange {
        if receipt == savedReceipt { return .keep }
        return receipt.map(ReceiptChange.replace) ?? .remove
    }

    /// Adds a dog, or removes it if it is already chosen.
    public mutating func toggleDog(id: UUID) {
        dogIDs.formSymmetricDifference([id])
    }

    /// Chooses all active dogs and no other dogs, or none if that is already the choice.
    public mutating func toggleAllDogs(in dogs: some Sequence<Dog>) {
        let activeIDs = dogs.activeIDs
        dogIDs = dogIDs == activeIDs ? [] : activeIDs
    }

    /// The last day that can be chosen.
    public func lastDate(today: CalendarDay) -> CalendarDay {
        max(today, savedDate ?? today)
    }

    /// What to save, or `nil` when something is missing or wrong.
    public func details(today: CalendarDay) -> ExpenseDetails? {
        guard let amount = amountInput.amount, let category, !dogIDs.isEmpty,
            date <= lastDate(today: today)
        else { return nil }
        return ExpenseDetails(
            amount: amount,
            category: category,
            dogIDs: dogIDs,
            date: date,
            note: note.trimmingCharacters(in: .whitespacesAndNewlines)
        )
    }

    /// What to keep if the app is closed before the expense is saved, whatever is missing or wrong.
    ///
    /// - Parameter expenseID: The expense that is being changed, or `nil` for a new one.
    public func unsavedExpense(expenseID: UUID?) -> UnsavedExpense {
        UnsavedExpense(
            expenseID: expenseID,
            amount: amount,
            category: category,
            dogIDs: dogIDs,
            date: date,
            note: note
        )
    }

    /// Puts back what the user had filled in. Use it on a draft of the same expense, which knows what
    /// is already saved.
    public mutating func restore(_ expense: UnsavedExpense) {
        amount = expense.amount
        category = expense.category
        dogIDs = expense.dogIDs
        date = expense.date
        note = expense.note
        // The form had no receipt, so a saved one had been removed.
        receipt = nil
    }
}
