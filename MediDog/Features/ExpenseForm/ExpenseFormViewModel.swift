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

/// Why the user cannot take a photo.
enum CameraProblem {
    /// The user can turn on the camera in the phone's settings.
    case turnedOff
    /// The user cannot turn it on.
    case restricted
}

@MainActor
@Observable
final class ExpenseFormViewModel {
    private enum Action {
        case save
        case delete
        case openSettings
        /// Has the function that loads the photo.
        case addReceipt(@Sendable () async throws -> Data)
        case choosePhoto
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
    var isCameraOpen = false
    var isLibraryOpen = false
    /// Has a value while the user is told about it.
    var cameraProblem: CameraProblem?
    /// The draft is kept, and the user is in the phone's settings or on the way there.
    private(set) var isInSettings = false

    /// Loads the photo that is being added. A photo from any other download is not wanted any more.
    private var download: Task<Data, any Error>?
    private var isChanging = false
    private var failedAction: Action?
    private let mode: ExpenseFormMode
    private let dogRepository: any DogRepository
    private let expenseRepository: any ExpenseRepository
    private let unsavedExpenseRepository: any UnsavedExpenseRepository
    private let photoCompressor: any PhotoCompressor
    private let cameraPermission: any CameraPermission
    private let now: () -> Date
    private let wait: (Duration) async throws -> Void
    private let locale: Locale

    init(
        dogRepository: any DogRepository,
        expenseRepository: any ExpenseRepository,
        unsavedExpenseRepository: any UnsavedExpenseRepository,
        photoCompressor: any PhotoCompressor,
        cameraPermission: any CameraPermission,
        mode: ExpenseFormMode,
        now: @escaping () -> Date,
        wait: @escaping (Duration) async throws -> Void,
        locale: Locale
    ) {
        self.dogRepository = dogRepository
        self.expenseRepository = expenseRepository
        self.unsavedExpenseRepository = unsavedExpenseRepository
        self.photoCompressor = photoCompressor
        self.cameraPermission = cameraPermission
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

    /// Loads the dogs and the expense once, so that they never replace what the user has typed. Then
    /// puts back what the user had filled in, if the app was closed before it was saved.
    func load() async {
        if case .editing = state { return }
        state = .loading
        do {
            var dogs: [Dog] = []
            for try await current in await dogRepository.observeDogs() {
                dogs = current
                break
            }
            let unsaved = await loadUnsavedExpense()
            switch mode {
            case .new(let dogID):
                if let id = dogs.preselectedID(filterID: dogID) { draft.dogIDs = [id] }
            case .edit(let id):
                guard let expense = try await expenseRepository.expense(id: id) else {
                    // There is nothing to put it back in.
                    if unsaved != nil { await deleteUnsavedExpense() }
                    state = .failed
                    return
                }
                let receipt =
                    expense.hasReceipt
                    ? try await expenseRepository.receiptPhoto(expenseID: id) : nil
                draft = ExpenseDraft(expense.details, receipt: receipt, locale: locale)
                hasSavedReceipt = expense.hasReceipt
            }
            // Before the draft is put back, since the user can have removed a dog that is archived.
            let choosableDogs = dogs.choosable(savedIDs: isNew ? [] : draft.dogIDs)
            if let unsaved {
                draft.restore(unsaved)
                await deleteUnsavedExpense()
            }
            state = .editing(dogs: choosableDogs)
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

    /// Opens the camera if the app may use it. The first time, iOS asks the user. Nothing more
    /// happens if the answer is no, since the user has just said so.
    func takePhoto() async {
        switch cameraPermission.access() {
        case .notAsked: isCameraOpen = await cameraPermission.requestAccess()
        case .allowed: isCameraOpen = true
        case .denied: cameraProblem = .turnedOff
        case .restricted: cameraProblem = .restricted
        }
    }

    /// Keeps the draft, so that the user can leave for the phone's settings. iOS closes the app if
    /// the camera is turned on there.
    func openSettings() async {
        guard !isBusy else { return }
        await perform(.openSettings, failure: .saveFailed) {
            try await unsavedExpenseRepository.saveUnsavedExpense(
                draft.unsavedExpense(expenseID: expenseID))
            isInSettings = true
        }
    }

    /// The app was not closed, so the form still has everything.
    func returnFromSettings() async {
        guard isInSettings else { return }
        isInSettings = false
        await deleteUnsavedExpense()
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
            // The network is slow or missing.
            failToAdd(from: download, message: .photoNotLoaded, action: .addReceipt(load))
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
            // A photo that cannot be read gives a `DataError`, and trying again would not help.
            if error is DataError {
                failToAdd(from: download, message: .photoUnreadable, action: .choosePhoto)
            } else {
                failToAdd(from: download, message: .photoNotLoaded, action: .addReceipt(load))
            }
        }
    }

    /// Removes the receipt from the draft, or stops adding one.
    func removeReceipt() {
        stopDownload()
        draft.receipt = nil
    }

    /// Repeats what the message is about, or lets the user choose another photo.
    func retry() async {
        switch failedAction {
        case .save: await save()
        case .delete: await delete()
        case .openSettings: await openSettings()
        case .addReceipt(let load): await addReceipt(load)
        case .choosePhoto: isLibraryOpen = true
        case nil: break
        }
    }

    private func failToAdd(
        from download: Task<Data, any Error>, message: UserMessage, action: Action
    ) {
        guard self.download == download else { return }
        stopDownload()
        failedAction = action
        self.message = message
    }

    private func stopDownload() {
        download?.cancel()
        download = nil
    }

    /// `nil` for a new expense.
    private var expenseID: UUID? {
        if case .edit(let id) = mode { id } else { nil }
    }

    /// What the user had filled in about this expense when the app was closed.
    private func loadUnsavedExpense() async -> UnsavedExpense? {
        // The form can be used even if this fails, and then it is kept until the next time.
        let unsaved = try? await unsavedExpenseRepository.unsavedExpense()
        return unsaved?.expenseID == expenseID ? unsaved : nil
    }

    private func deleteUnsavedExpense() async {
        // Nothing is lost if this fails. It is only put back once more.
        try? await unsavedExpenseRepository.deleteUnsavedExpense()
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
            message = error.isStorageFull ? .storageFull : failure
        }
    }
}
