//
//  ExpenseList.swift
//  AppDomain
//
//  Created by KiwiComp on 2026-12-24.
//

import Foundation

extension Sequence<Expense> {
    /// The expenses of a month, with the latest day first and the one that was added last first
    /// within a day.
    ///
    /// - Parameter dogID: `nil` for all dogs.
    public func inDisplayOrder(month: CalendarMonth, dogID: UUID?) -> [Expense] {
        filter { $0.isIn(month, dogID: dogID) }.sorted { first, second in
            if first.details.date != second.details.date {
                return first.details.date > second.details.date
            }
            if first.createdAt != second.createdAt { return first.createdAt > second.createdAt }
            // Keeps the order the same every time, if two were added at the same moment.
            return first.id.uuidString < second.id.uuidString
        }
    }

    /// How many expenses a dog has in a month, with those that it shares with other dogs.
    public func count(month: CalendarMonth, dogID: UUID) -> Int {
        reduce(0) { $0 + ($1.isIn(month, dogID: dogID) ? 1 : 0) }
    }

    /// The expense that has been added or saved again since an earlier list. `nil` when expenses have
    /// only been deleted.
    public func saved(since earlier: [Expense]) -> Expense? {
        let dates = Dictionary(earlier.map { ($0.id, $0.updatedAt) }) { first, _ in first }
        return filter { dates[$0.id] != $0.updatedAt }.max { $0.updatedAt < $1.updatedAt }
    }
}

extension Expense {
    fileprivate func isIn(_ month: CalendarMonth, dogID: UUID?) -> Bool {
        CalendarMonth(details.date) == month && (dogID.map(details.dogIDs.contains) ?? true)
    }
}
