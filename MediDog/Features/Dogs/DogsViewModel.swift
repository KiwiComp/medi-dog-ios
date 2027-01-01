//
//  DogsViewModel.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import AppDomain
import Foundation
import Observation

@MainActor
@Observable
final class DogsViewModel {
    private enum Change {
        case archive(UUID)
        case restore(UUID)
    }

    private(set) var state = DogsState.loading
    var message: UserMessage?

    /// `nil` until they have been read. The dogs are shown before that.
    private var expenses: [Expense]?
    private var failedChange: Change?
    private let repository: any DogRepository
    private let expenseRepository: any ExpenseRepository
    private let now: () -> Date

    init(
        repository: any DogRepository,
        expenseRepository: any ExpenseRepository,
        now: @escaping () -> Date
    ) {
        self.repository = repository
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
            state = .failed
        }
    }

    private func observeDogs() async throws {
        for try await dogs in await repository.observeDogs() {
            let dogs = dogs.inDisplayOrder()
            state = .content(
                DogsContent(
                    dogs: dogs, selectedID: selection(in: dogs), today: today, expenses: expenses))
        }
    }

    private func observeExpenses() async throws {
        for try await expenses in await expenseRepository.observeExpenses() {
            self.expenses = expenses
            guard case .content(var content) = state else { continue }
            content.expenses = expenses
            state = .content(content)
        }
    }

    /// Updates the ages and the month, in case it has become another day while the app was in the background.
    func refreshToday() {
        guard case .content(var content) = state else { return }
        content.today = today
        state = .content(content)
    }

    func select(id: UUID) {
        guard case .content(var content) = state else { return }
        content.selectedID = id
        state = .content(content)
    }

    func archive(id: UUID) async {
        await perform(.archive(id))
    }

    func restore(id: UUID) async {
        await perform(.restore(id))
    }

    /// Repeats the change that the message is about.
    func retry() async {
        guard let failedChange else { return }
        await perform(failedChange)
    }

    private func perform(_ change: Change) async {
        failedChange = nil
        do {
            switch change {
            case .archive(let id): try await repository.archiveDog(id: id)
            case .restore(let id): try await repository.restoreDog(id: id)
            }
        } catch {
            failedChange = change
            message = error.isStorageFull ? .storageFull : .changeFailed
        }
    }

    /// The dog to show when the dogs have changed: a new one, or the same as before unless it has
    /// just been archived and there is an active dog to show instead.
    private func selection(in dogs: [Dog]) -> UUID? {
        guard case .content(let previous) = state, let selected = previous.selected else {
            return dogs.first?.id
        }
        let knownIDs = Set(previous.dogs.map(\.id))
        if let added = dogs.first(where: { !knownIDs.contains($0.id) }) { return added.id }

        guard let current = dogs.first(where: { $0.id == selected.id }) else {
            return dogs.first?.id
        }
        let wasJustArchived = current.isArchived && !selected.isArchived
        let firstActive = dogs.first { !$0.isArchived }
        return wasJustArchived ? firstActive?.id ?? current.id : current.id
    }

    private var today: CalendarDay { CalendarDay(now(), timeZone: .autoupdatingCurrent) }
}
