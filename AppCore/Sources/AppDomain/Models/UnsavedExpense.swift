//
//  UnsavedExpense.swift
//  AppDomain
//
//  Created by KiwiComp on 2026-12-27.
//

import Foundation

/// What the user had filled in about an expense, but not saved, when the app was closed.
///
/// There is no receipt in it. It is only kept when the user leaves the form to turn on the camera,
/// and the form has no receipt then.
public struct UnsavedExpense: Equatable, Sendable {
    /// The expense that the user was changing, or `nil` for a new one.
    public let expenseID: UUID?
    /// The amount as it was typed.
    public let amount: String
    /// `nil` if the user had not chosen one.
    public let category: ExpenseCategory?
    /// Empty if the user had not chosen one.
    public let dogIDs: Set<UUID>
    public let date: CalendarDay
    public let note: String

    public init(
        expenseID: UUID?,
        amount: String,
        category: ExpenseCategory?,
        dogIDs: Set<UUID>,
        date: CalendarDay,
        note: String
    ) {
        self.expenseID = expenseID
        self.amount = amount
        self.category = category
        self.dogIDs = dogIDs
        self.date = date
        self.note = note
    }
}
