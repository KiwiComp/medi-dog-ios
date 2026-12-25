//
//  ExpenseTotals.swift
//  AppDomain
//
//  Created by KiwiComp on 2026-12-24.
//

import Foundation

/// What the expenses of a month cost together, in Swedish kronor.
public struct ExpenseTotals: Equatable, Sendable {
    public let amount: Decimal
    /// Only the categories that have an expense, in the order they are shown.
    public let categories: [CategoryTotal]

    fileprivate init(_ amounts: [ExpenseCategory: Decimal]) {
        let largest = amounts.values.max() ?? 0
        amount = amounts.values.reduce(0, +)
        categories = ExpenseCategory.allCases.compactMap { category in
            amounts[category].map { amount in
                CategoryTotal(
                    category: category,
                    amount: amount,
                    // A dog's part of a very small amount can be nothing.
                    fraction: largest > 0
                        ? NSDecimalNumber(decimal: amount / largest).doubleValue : 0
                )
            }
        }
    }
}

public struct CategoryTotal: Equatable, Sendable {
    public let category: ExpenseCategory
    public let amount: Decimal
    /// The size compared with the largest category, from 0 to 1.
    public let fraction: Double

    public init(category: ExpenseCategory, amount: Decimal, fraction: Double) {
        self.category = category
        self.amount = amount
        self.fraction = fraction
    }
}

extension Sequence<Expense> {
    /// - Parameter dogID: Counts only the dog's part of each expense. `nil` for all dogs.
    public func totals(month: CalendarMonth, dogID: UUID?) -> ExpenseTotals {
        var amounts: [ExpenseCategory: Decimal] = [:]
        for expense in self where expense.isIn(month, dogID: dogID) {
            amounts[expense.details.category, default: 0] += expense.details.amount(dogID: dogID)
        }
        return ExpenseTotals(amounts)
    }
}
