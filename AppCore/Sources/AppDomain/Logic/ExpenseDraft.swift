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

    /// The date that is already saved. It can be later than today if the clock has been changed.
    private let savedDate: CalendarDay?

    public init(date: CalendarDay, dogIDs: Set<UUID> = []) {
        self.date = date
        self.dogIDs = dogIDs
        savedDate = nil
    }

    public init(_ details: ExpenseDetails, locale: Locale) {
        amount = MoneyInput.text(for: details.amount, locale: locale)
        category = details.category
        dogIDs = details.dogIDs
        date = details.date
        note = details.note
        savedDate = details.date
    }

    public var amountInput: MoneyInput { MoneyInput(text: amount) }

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
}
