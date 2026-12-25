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
    private enum Action {
        case save
        case delete
        /// Has the function that loads the photo.
        case addReceipt(@Sendable () async throws -> Data)
    }

    /// iOS can try for several minutes without a network.
    private static let longestDownload = Duration.seconds(30)

    private(set) var state = ExpenseFormState.loading
    var draft: ExpenseDraft
    /// Whether the expense has a receipt now, whatever the draft says.
    private(set) var hasSavedReceipt = false
    private(set) var isSaved = false
    private(set) var isDeleted = false
    var message: UserMessage?

    /// Loads the photo that is being added. A photo from any other download is not wanted any more.
    private var download: Task<Data, any Error>?
    private var isChanging = false
    private var failedAction: Action?
    private let mode: ExpenseFormMode
    private let dogRepository: any DogRepository
    private let expenseRepository: any ExpenseRepository
    private let photoCompressor: any PhotoCompressor
    private let now: () -> Date
    private let wait: (Duration) async throws -> Void
    private let locale: Locale

    init(
        dogRepository: any DogRepository,
        expenseRepository: any ExpenseRepository,
        photoCompressor: any PhotoCompressor,
        mode: ExpenseFormMode,
        now: @escaping () -> Date,
        wait: @escaping (Duration) async throws -> Void,
        locale: Locale
    ) {
        self.dogRepository = dogRepository
        self.expenseRepository = expenseRepository
        self.photoCompressor = photoCompressor
        self.mode = mode
        self.now = now
        self.wait = wait
        self.locale = locale
        draft = ExpenseDraft(date: CalendarDay(now(), timeZone: .autoupdatingCurrent))
    }

    var isNew: Bool {
        if case .new = mode { true } else { false }
    }

    var today: CalendarDay { CalendarDay(now(), timeZone: .autoupdatingCurrent) }

    /// A photo has been chosen, but it is not in the draft yet.
    var isAddingReceipt: Bool { download != nil }

    var canSave: Bool { !isBusy && !isAddingReceipt && draft.details(today: today) != nil }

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
                let receipt =
                    expense.hasReceipt
                    ? try await expenseRepository.receiptPhoto(expenseID: id) : nil
                draft = ExpenseDraft(expense.details, receipt: receipt, locale: locale)
                hasSavedReceipt = expense.hasReceipt
            }
            state = .editing(dogs: dogs.choosable(savedIDs: isNew ? [] : draft.dogIDs))
        } catch {
            state = .failed
        }
    }

    func save() async {
        guard canSave, let details = draft.details(today: today) else { return }
        await perform(.save, failure: .saveFailed) {
            switch mode {
            case .new:
                try await expenseRepository.addExpense(details, receipt: draft.receipt)
            case .edit(let id):
                try await expenseRepository.updateExpense(
                    id: id, details: details, receipt: draft.receiptChange)
            }
            isSaved = true
        }
    }

    func delete() async {
        guard !isBusy, case .edit(let id) = mode else { return }
        await perform(.delete, failure: .deleteFailed) {
            try await expenseRepository.deleteExpense(id: id)
            isDeleted = true
        }
    }

    /// Adds a photo to the draft. It is not saved until the expense is. Stops if the photo takes too
    /// long to load.
    ///
    /// - Parameter load: Can take a while, and is called again if the user tries again.
    func addReceipt(_ load: @escaping @Sendable () async throws -> Data) async {
        guard !isBusy, !isAddingReceipt else { return }
        let download = Task { try await load() }
        self.download = download
        failedAction = nil
        let timer = Task {
            try await wait(Self.longestDownload)
            try Task.checkCancellation()
            failToAdd(load, from: download)
        }
        do {
            let photo = try await download.value
            timer.cancel()
            let receipt = try await photoCompressor.compress(photo, to: .receipt)
            guard self.download == download else { return }
            draft.receipt = receipt
            self.download = nil
        } catch {
            timer.cancel()
            failToAdd(load, from: download)
        }
    }

    /// Removes the receipt from the draft, or stops adding one.
    func removeReceipt() {
        stopDownload()
        draft.receipt = nil
    }

    /// Repeats what the message is about.
    func retry() async {
        switch failedAction {
        case .save: await save()
        case .delete: await delete()
        case .addReceipt(let load): await addReceipt(load)
        case nil: break
        }
    }

    private func failToAdd(
        _ load: @escaping @Sendable () async throws -> Data,
        from download: Task<Data, any Error>
    ) {
        guard self.download == download else { return }
        stopDownload()
        failedAction = .addReceipt(load)
        message = .photoFailed
    }

    private func stopDownload() {
        download?.cancel()
        download = nil
    }

    private var isBusy: Bool { isChanging || isSaved || isDeleted }

    private func perform(
        _ action: Action,
        failure: UserMessage,
        _ body: () async throws -> Void
    ) async {
        isChanging = true
        defer { isChanging = false }
        failedAction = nil
        do {
            try await body()
        } catch {
            failedAction = action
            message = failure
        }
    }
}
