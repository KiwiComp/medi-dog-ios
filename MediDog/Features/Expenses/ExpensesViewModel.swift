//
//  ExpensesViewModel.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import AppDomain
import Foundation
import Observation

@MainActor
@Observable
final class ExpensesViewModel {
    private(set) var state = ExpensesState.loading

    /// `nil` until they have been read.
    private var dogs: [Dog]?
    /// `nil` until they have been read.
    private var expenses: [Expense]?
    /// `nil` for all dogs.
    private var dogID: UUID?
    /// `nil` for the current month, so that it changes when a new month begins.
    private var chosenMonth: CalendarMonth?

    private let dogRepository: any DogRepository
    private let expenseRepository: any ExpenseRepository
    private let now: () -> Date

    init(
        dogRepository: any DogRepository,
        expenseRepository: any ExpenseRepository,
        now: @escaping () -> Date
    ) {
        self.dogRepository = dogRepository
        self.expenseRepository = expenseRepository
        self.now = now
    }

    func observe() async {
        if state == .failed { state = .loading }
        do {
            try await withThrowingTaskGroup(of: Void.self) { group in
                group.addTask { try await self.observeDogs() }
                group.addTask { try await self.observeExpenses() }
                // Leaves the group, which stops the other one, as soon as one of them fails.
                for try await _ in group {}
            }
        } catch {
            dogs = nil
            expenses = nil
            state = .failed
        }
    }

    /// Shows the new month, in case it has begun while the app was in the background.
    func refreshToday() {
        showContent()
    }

    /// - Parameter dogID: `nil` for all dogs.
    func select(dogID: UUID?) {
        self.dogID = dogID
        showContent()
    }

    /// Shows what a dog has cost this month.
    func showCurrentMonth(dogID: UUID) {
        self.dogID = dogID
        chosenMonth = nil
        showContent()
    }

    func showCurrentMonth() {
        chosenMonth = nil
        showContent()
    }

    func showPreviousMonth() {
        chosenMonth = month.moved(by: -1)
        showContent()
    }

    func showNextMonth() {
        guard month < lastMonth else { return }
        chosenMonth = month.moved(by: 1)
        showContent()
    }

    private func observeDogs() async throws {
        for try await dogs in await dogRepository.observeDogs() {
            show(dogs: dogs)
        }
    }

    private func observeExpenses() async throws {
        for try await expenses in await expenseRepository.observeExpenses() {
            show(expenses: expenses)
        }
    }

    /// Goes back to all dogs when the one that was shown has just been archived.
    private func show(dogs: [Dog]) {
        let previous = self.dogs?.first { $0.id == dogID }
        let current = dogs.first { $0.id == dogID }
        let wasJustArchived = current?.isArchived == true && previous?.isArchived == false
        if current == nil || wasJustArchived { dogID = nil }
        self.dogs = dogs
        showContent()
    }

    /// Goes to an expense that has just been saved, so that the user sees it in the list.
    private func show(expenses: [Expense]) {
        if let saved = self.expenses.flatMap({ expenses.saved(since: $0) }) {
            chosenMonth = CalendarMonth(saved.details.date)
            let dogIDs = saved.details.dogIDs
            if let dogID, !dogIDs.contains(dogID) {
                self.dogID = dogIDs.count == 1 ? dogIDs.first : nil
            }
        }
        self.expenses = expenses
        showContent()
    }

    private func showContent() {
        if chosenMonth == currentMonth { chosenMonth = nil }
        guard let dogs, let expenses else { return }
        state = .content(
            ExpensesContent(
                dogs: dogs.inDisplayOrder(),
                dogID: dogID,
                month: month,
                isCurrentMonth: chosenMonth == nil,
                hasNextMonth: month < lastMonth,
                expenses: expenses.inDisplayOrder(month: month, dogID: dogID),
                totals: expenses.totals(month: month, dogID: dogID)
            )
        )
    }

    private var month: CalendarMonth { chosenMonth ?? currentMonth }

    /// The current month, or a later one that has an expense because the clock has been changed.
    private var lastMonth: CalendarMonth {
        let latest = expenses?.map { CalendarMonth($0.details.date) }.max()
        return max(currentMonth, latest ?? currentMonth)
    }

    private var currentMonth: CalendarMonth {
        CalendarMonth(CalendarDay(now(), timeZone: .autoupdatingCurrent))
    }
}
