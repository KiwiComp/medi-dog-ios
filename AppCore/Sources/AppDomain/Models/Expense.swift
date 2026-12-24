//
//  Expense.swift
//  AppDomain
//
//  Created by KiwiComp on 2026-12-24.
//

import Foundation

public struct Expense: Identifiable, Equatable, Sendable {
    public let id: UUID
    public var details: ExpenseDetails
    /// When the expense was added. Expenses from the same day are shown in this order.
    public var createdAt: Date
    public var updatedAt: Date

    public init(
        id: UUID = UUID(),
        details: ExpenseDetails,
        createdAt: Date,
        updatedAt: Date
    ) {
        self.id = id
        self.details = details
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

/// What the user fills in about an expense.
public struct ExpenseDetails: Equatable, Sendable {
    /// In Swedish kronor.
    public var amount: Decimal
    public var category: ExpenseCategory
    /// The dogs that it was bought for. It is never empty, and it stays the same when a dog is added
    /// or archived later.
    public var dogIDs: Set<UUID>
    public var date: CalendarDay
    /// Empty when the user has not written one.
    public var note: String

    public init(
        amount: Decimal,
        category: ExpenseCategory,
        dogIDs: Set<UUID>,
        date: CalendarDay,
        note: String = ""
    ) {
        self.amount = amount
        self.category = category
        self.dogIDs = dogIDs
        self.date = date
        self.note = note
    }

    /// A dog's part of the amount, or `nil` when the expense is not for that dog.
    ///
    /// The amount is split equally. The öre that are left go to one dog each, so that the parts
    /// always add up to the amount.
    public func share(dogID: UUID) -> Decimal? {
        // The same order every time, so that a dog's part never changes.
        let order = dogIDs.sorted { $0.uuidString < $1.uuidString }
        guard let position = order.firstIndex(of: dogID) else { return nil }
        // An amount never has more than two decimals.
        let ore = NSDecimalNumber(decimal: amount * 100).intValue
        let share = ore / order.count + (position < ore % order.count ? 1 : 0)
        return Decimal(share) / 100
    }
}
