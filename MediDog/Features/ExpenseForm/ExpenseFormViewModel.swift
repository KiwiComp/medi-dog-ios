//
//  ExpenseFormViewModel.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import AppDomain
import Foundation
import Observation

enum ExpenseFormMode: Equatable {
    /// The dog is the one that the list was filtered on, or `nil` for all dogs.
    case new(dogID: UUID?)
    case edit(UUID)
}

@MainActor
@Observable
final class ExpenseFormViewModel {
    private enum Change {
        case save
        case delete
    }

    private(set) var state = ExpenseFormState.loading
    var draft: ExpenseDraft
    private(set) var isSaved = false
    private(set) var isDeleted = false
    var message: UserMessage?

    private var isChanging = false
    private var failedChange: Change?
    private let mode: ExpenseFormMode
    private let dogRepository: any DogRepository
    private let expenseRepository: any ExpenseRepository
    private let now: () -> Date
    private let locale: Locale

    init(
        dogRepository: any DogRepository,
        expenseRepository: any ExpenseRepository,
        mode: ExpenseFormMode,
        now: @escaping () -> Date,
        locale: Locale
    ) {
        self.dogRepository = dogRepository
        self.expenseRepository = expenseRepository
        self.mode = mode
        self.now = now
        self.locale = locale
        draft = ExpenseDraft(date: CalendarDay(now(), timeZone: .autoupdatingCurrent))
    }

    var isNew: Bool {
        if case .new = mode { true } else { false }
    }

    var today: CalendarDay { CalendarDay(now(), timeZone: .autoupdatingCurrent) }

    var canSave: Bool { !isBusy && draft.details(today: today) != nil }

    /// Loads the dogs and the expense once, so that they never replace what the user has typed.
    func load() async {
        if case .editing = state { return }
        state = .loading
        do {
            var dogs: [Dog] = []
            for try await current in await dogRepository.observeDogs() {
                dogs = current
                break
            }
            switch mode {
            case .new(let dogID):
                if let id = dogs.preselectedID(filterID: dogID) { draft.dogIDs = [id] }
            case .edit(let id):
                guard let expense = try await expenseRepository.expense(id: id) else {
                    state = .failed
                    return
                }
                draft = ExpenseDraft(expense.details, locale: locale)
            }
            state = .editing(dogs: dogs.choosable(savedIDs: isNew ? [] : draft.dogIDs))
        } catch {
            state = .failed
        }
    }

    func save() async {
        guard canSave, let details = draft.details(today: today) else { return }
        await perform(.save) {
            switch mode {
            case .new: try await expenseRepository.addExpense(details)
            case .edit(let id): try await expenseRepository.updateExpense(id: id, details: details)
            }
            isSaved = true
        }
    }

    func delete() async {
        guard !isBusy, case .edit(let id) = mode else { return }
        await perform(.delete) {
            try await expenseRepository.deleteExpense(id: id)
            isDeleted = true
        }
    }

    /// Repeats what the message is about.
    func retry() async {
        switch failedChange {
        case .save: await save()
        case .delete: await delete()
        case nil: break
        }
    }

    private var isBusy: Bool { isChanging || isSaved || isDeleted }

    private func perform(_ change: Change, _ body: () async throws -> Void) async {
        isChanging = true
        defer { isChanging = false }
        failedChange = nil
        do {
            try await body()
        } catch {
            failedChange = change
            message = change == .save ? .saveFailed : .deleteFailed
        }
    }
}
