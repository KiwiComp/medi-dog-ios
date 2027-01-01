//
//  ExpenseFormViewModelTests.swift
//  MediDogTests
//
//  Created by KiwiComp on 2026-12-24.
//

import AppDomain
import Foundation
import Testing

@testable import MediDog

@MainActor
struct ExpenseFormViewModelTests {
    private let bella = Dog.example("Bella", order: 1)
    private let sigge = Dog.example("Sigge", order: 2)
    private let molly = Dog.example("Molly", order: 0, isArchived: true)
    /// 24 December 2026, at noon in GMT.
    private let now = Date(timeIntervalSince1970: 1_798_113_600)
    private let photo = Data("Photo".utf8)
    private let otherPhoto = Data("Another photo".utf8)

    // MARK: Loading

    @Test func aNewExpenseIsFromTodayAndForTheDogThatWasShown() async {
        let viewModel = viewModel(.new(dogID: sigge.id))
        #expect(viewModel.state == .loading)

        await viewModel.load()

        #expect(viewModel.state == .editing(dogs: [bella, sigge]))
        #expect(viewModel.draft.dogIDs == [sigge.id])
        #expect(viewModel.draft.date == CalendarDay(year: 2026, month: 12, day: 24))
        #expect(viewModel.draft.category == nil)
        #expect(!viewModel.canSave)
    }

    @Test func theUserChoosesTheDogsWhenAllWereShown() async {
        let viewModel = viewModel(.new(dogID: nil))

        await viewModel.load()

        #expect(viewModel.draft.dogIDs.isEmpty)
    }

    @Test func aNewExpenseIsNeverForAnArchivedDog() async {
        let viewModel = viewModel(.new(dogID: molly.id))

        await viewModel.load()

        #expect(viewModel.draft.dogIDs.isEmpty)
        #expect(viewModel.state == .editing(dogs: [bella, sigge]))
    }

    @Test func aSavedExpenseIsLoadedWithItsDogs() async {
        let expense = Expense.example(
            "Checkup", dog: molly, sharedWith: [sigge], month: 10, amount: 640)
        let viewModel = viewModel(.edit(expense.id), FakeExpenseRepository([expense]))

        await viewModel.load()

        #expect(viewModel.state == .editing(dogs: [bella, sigge, molly]))
        #expect(viewModel.draft.details(today: viewModel.today) == expense.details)
        #expect(viewModel.canSave)
    }

    @Test func loadingAgainKeepsWhatTheUserHasTyped() async {
        let expense = Expense.example("Checkup", dog: bella)
        let viewModel = viewModel(.edit(expense.id), FakeExpenseRepository([expense]))
        await viewModel.load()

        viewModel.draft.note = "Vaccine"
        await viewModel.load()

        #expect(viewModel.draft.note == "Vaccine")
    }

    @Test func canBeLoadedAgainAfterAFailure() async {
        let expense = Expense.example("Checkup", dog: bella)
        let repository = FakeExpenseRepository([expense])
        repository.error = .loadFailed
        let viewModel = viewModel(.edit(expense.id), repository)

        await viewModel.load()
        #expect(viewModel.state == .failed)

        repository.error = nil
        await viewModel.load()
        #expect(viewModel.draft.note == "Checkup")
    }

    @Test func anExpenseThatIsGoneCannotBeEdited() async {
        let viewModel = viewModel(.edit(UUID()))

        await viewModel.load()

        #expect(viewModel.state == .failed)
        #expect(!viewModel.canSave)
    }

    // MARK: Saving

    @Test func addsAnExpense() async {
        let repository = FakeExpenseRepository()
        let viewModel = viewModel(.new(dogID: bella.id), repository)
        await viewModel.load()

        viewModel.draft.amount = "349,50"
        #expect(!viewModel.canSave)
        viewModel.draft.category = .food
        #expect(viewModel.canSave)
        viewModel.draft.toggleDog(id: sigge.id)
        await viewModel.save()

        #expect(
            repository.expenses.map(\.details) == [
                ExpenseDetails(
                    amount: 349.5,
                    category: .food,
                    dogIDs: [bella.id, sigge.id],
                    date: CalendarDay(year: 2026, month: 12, day: 24)
                )
            ]
        )
        #expect(viewModel.isSaved)
        #expect(!viewModel.canSave)
    }

    @Test func changesAnExpense() async {
        let expense = Expense.example("Checkup", dog: bella)
        let repository = FakeExpenseRepository([.example("Other", dog: bella), expense])
        let viewModel = viewModel(.edit(expense.id), repository)
        await viewModel.load()

        viewModel.draft.note = "Vaccine"
        viewModel.draft.dogIDs = [sigge.id]
        await viewModel.save()

        #expect(repository.expenses.map(\.details.note) == ["Other", "Vaccine"])
        #expect(repository.expenses[1].details.dogIDs == [sigge.id])
        #expect(viewModel.isSaved)
    }

    @Test func anExpenseWithoutADogCannotBeSaved() async {
        let expense = Expense.example("Checkup", dog: bella)
        let repository = FakeExpenseRepository([expense])
        let viewModel = viewModel(.edit(expense.id), repository)
        await viewModel.load()
        #expect(viewModel.canSave)

        viewModel.draft.toggleDog(id: bella.id)
        await viewModel.save()

        #expect(!viewModel.canSave)
        #expect(repository.numberOfChanges == 0)
    }

    @Test func aFailedSaveKeepsTheDraftAndCanBeTriedAgain() async {
        let repository = FakeExpenseRepository()
        let viewModel = viewModel(.new(dogID: bella.id), repository)
        await viewModel.load()
        viewModel.draft.amount = "95"
        viewModel.draft.category = .vet

        repository.error = .saveFailed
        await viewModel.save()
        #expect(viewModel.message == .saveFailed)
        #expect(!viewModel.isSaved)
        #expect(viewModel.draft.amount == "95")

        repository.error = nil
        await viewModel.retry()
        #expect(viewModel.isSaved)
        #expect(repository.expenses.count == 1)
    }

    @Test func saysWhenTheStorageIsFull() async {
        let expense = Expense.example("Checkup", dog: bella)
        let repository = FakeExpenseRepository([expense])
        let unsaved = FakeUnsavedExpenseRepository()
        let viewModel = viewModel(.edit(expense.id), repository, unsaved: unsaved)
        await viewModel.load()
        repository.error = .storageFull
        unsaved.error = .storageFull

        for action in [viewModel.save, viewModel.delete, viewModel.openSettings] {
            viewModel.message = nil
            await action()
            #expect(viewModel.message == .storageFull)
        }
        #expect(!viewModel.isInSettings)

        unsaved.error = nil
        await viewModel.retry()
        #expect(viewModel.isInSettings)
    }

    @Test func aDoubleTapSavesOnce() async {
        let repository = FakeExpenseRepository()
        let viewModel = viewModel(.new(dogID: bella.id), repository)
        await viewModel.load()
        viewModel.draft.amount = "95"
        viewModel.draft.category = .vet

        repository.duringNextChange = {
            #expect(!viewModel.canSave)
            await viewModel.save()
        }
        await viewModel.save()
        await viewModel.save()

        #expect(repository.numberOfChanges == 1)
    }

    // MARK: Deleting

    @Test func deletesOnlyTheExpense() async {
        let expense = Expense.example("Checkup", dog: bella)
        let repository = FakeExpenseRepository([.example("Other", dog: bella), expense])
        let viewModel = viewModel(.edit(expense.id), repository)
        await viewModel.load()

        await viewModel.delete()

        #expect(repository.expenses.map(\.details.note) == ["Other"])
        #expect(viewModel.isDeleted)
        #expect(!viewModel.isSaved)
        #expect(!viewModel.canSave)
    }

    /// Trying again must delete the expense and not save it.
    @Test func aFailedDeletionCanBeTriedAgain() async {
        let expense = Expense.example("Checkup", dog: bella)
        let repository = FakeExpenseRepository([expense])
        let viewModel = viewModel(.edit(expense.id), repository)
        await viewModel.load()

        repository.error = .saveFailed
        await viewModel.delete()
        #expect(viewModel.message == .deleteFailed)
        #expect(!viewModel.isDeleted)
        #expect(repository.expenses.count == 1)

        repository.error = nil
        await viewModel.retry()
        #expect(viewModel.isDeleted)
        #expect(!viewModel.isSaved)
        #expect(repository.expenses.isEmpty)
    }

    // MARK: Taking a photo

    @Test(arguments: [true, false])
    func theFirstAnswerDecidesWhetherTheCameraOpens(answer: Bool) async {
        let viewModel = viewModel(
            .new(dogID: bella.id),
            camera: FakeCameraPermission(currentAccess: .notAsked, answer: answer)
        )
        #expect(!viewModel.isCameraOpen)

        await viewModel.takePhoto()

        #expect(viewModel.isCameraOpen == answer)
        // The user has just said no, and does not have to be told why there is no camera.
        #expect(viewModel.cameraProblem == nil)
    }

    /// The answer is the opposite of the access, so the test fails if the user is asked again.
    @Test func opensTheCameraWhenItIsAllowed() async {
        let viewModel = viewModel(
            .new(dogID: bella.id),
            camera: FakeCameraPermission(currentAccess: .allowed, answer: false)
        )
        #expect(!viewModel.isCameraOpen)

        await viewModel.takePhoto()

        #expect(viewModel.isCameraOpen)
        #expect(viewModel.cameraProblem == nil)
    }

    /// The answer is the opposite of the access, so the test fails if the user is asked again.
    @Test(arguments: [(CameraAccess.denied, CameraProblem.turnedOff), (.restricted, .restricted)])
    func saysWhyTheCameraCannotBeUsed(access: CameraAccess, problem: CameraProblem) async {
        let viewModel = viewModel(
            .new(dogID: bella.id),
            camera: FakeCameraPermission(currentAccess: access, answer: true)
        )
        #expect(viewModel.cameraProblem == nil)

        await viewModel.takePhoto()

        #expect(viewModel.cameraProblem == problem)
        #expect(!viewModel.isCameraOpen)
    }

    // MARK: Opening the phone's settings

    @Test func theDraftIsKeptWhenTheSettingsOpen() async {
        let expense = Expense.example("Checkup", dog: bella)
        let repository = FakeExpenseRepository([expense])
        let unsaved = FakeUnsavedExpenseRepository()
        let viewModel = viewModel(.edit(expense.id), repository, unsaved: unsaved)
        await viewModel.load()
        viewModel.draft.note = "Vaccine"
        #expect(!viewModel.isInSettings)

        await viewModel.openSettings()

        #expect(viewModel.isInSettings)
        #expect(unsaved.expense?.expenseID == expense.id)
        #expect(unsaved.expense?.note == "Vaccine")
        // The user has not saved the expense itself.
        #expect(repository.numberOfChanges == 0)
        #expect(!viewModel.isSaved)
    }

    /// Otherwise everything would be lost if the user turned on the camera.
    @Test func theSettingsDoNotOpenUntilTheDraftIsKept() async {
        let unsaved = FakeUnsavedExpenseRepository()
        let viewModel = viewModel(.new(dogID: bella.id), unsaved: unsaved)
        await viewModel.load()
        viewModel.draft.amount = "349,"

        unsaved.error = .saveFailed
        await viewModel.openSettings()
        #expect(viewModel.message == .saveFailed)
        #expect(!viewModel.isInSettings)
        #expect(viewModel.draft.amount == "349,")

        unsaved.error = nil
        await viewModel.retry()
        #expect(viewModel.isInSettings)
        #expect(unsaved.expense?.amount == "349,")
    }

    @Test func theDraftIsNotKeptWhenTheUserIsBack() async {
        let unsaved = FakeUnsavedExpenseRepository()
        let viewModel = viewModel(.new(dogID: bella.id), unsaved: unsaved)
        await viewModel.load()
        viewModel.draft.amount = "349,"
        await viewModel.openSettings()
        #expect(unsaved.expense != nil)

        await viewModel.returnFromSettings()

        #expect(unsaved.expense == nil)
        #expect(!viewModel.isInSettings)
        #expect(viewModel.draft.amount == "349,")
    }

    /// The app also becomes active when it starts, and that can be before the draft is put back.
    @Test func startingTheAppIsNotTheSameAsComingBack() async {
        let unsaved = FakeUnsavedExpenseRepository(unsavedExpense(nil))
        let viewModel = viewModel(.new(dogID: nil), unsaved: unsaved)

        await viewModel.returnFromSettings()

        #expect(unsaved.expense == unsavedExpense(nil))
    }

    // MARK: Putting back the draft

    @Test func aNewExpenseIsPutBackOnce() async {
        let unsaved = FakeUnsavedExpenseRepository(unsavedExpense(nil))
        let first = viewModel(.new(dogID: bella.id), unsaved: unsaved)

        await first.load()

        #expect(first.draft.unsavedExpense(expenseID: nil) == unsavedExpense(nil))
        #expect(first.state == .editing(dogs: [bella, sigge]))
        #expect(unsaved.expense == nil)

        let second = viewModel(.new(dogID: bella.id), unsaved: unsaved)
        await second.load()
        #expect(second.draft.amount.isEmpty)
        #expect(second.draft.dogIDs == [bella.id])
    }

    @Test func aSavedExpenseIsPutBackWithTheChanges() async {
        let expense = Expense.example("Checkup", dog: molly, sharedWith: [bella], amount: 640)
        let repository = FakeExpenseRepository([expense])
        let unsaved = FakeUnsavedExpenseRepository(unsavedExpense(expense.id))
        let viewModel = viewModel(.edit(expense.id), repository, unsaved: unsaved)

        await viewModel.load()

        #expect(
            viewModel.draft.unsavedExpense(expenseID: expense.id) == unsavedExpense(expense.id))
        // Molly is archived and no longer in the draft, but the user can change their mind.
        #expect(viewModel.state == .editing(dogs: [bella, sigge, molly]))
        #expect(unsaved.expense == nil)
        await viewModel.save()
        #expect(repository.expenses.map(\.id) == [expense.id])
        #expect(repository.expenses.first?.details.note == "Unsaved")
    }

    @Test(arguments: [(true, false), (false, true), (false, false)])
    func aDraftIsNotPutBackInAnotherExpense(isNew: Bool, isDraftNew: Bool) async {
        let expense = Expense.example("Checkup", dog: bella)
        let kept = unsavedExpense(isDraftNew ? nil : UUID())
        let unsaved = FakeUnsavedExpenseRepository(kept)
        let viewModel = viewModel(
            isNew ? .new(dogID: nil) : .edit(expense.id),
            FakeExpenseRepository([expense]),
            unsaved: unsaved
        )

        await viewModel.load()

        #expect(viewModel.draft.note == (isNew ? "" : "Checkup"))
        #expect(unsaved.expense == kept)
    }

    @Test func aDraftIsStillThereWhenItsExpenseCannotBeLoaded() async {
        let expense = Expense.example("Checkup", dog: bella)
        let repository = FakeExpenseRepository([expense])
        let unsaved = FakeUnsavedExpenseRepository(unsavedExpense(expense.id))
        let viewModel = viewModel(.edit(expense.id), repository, unsaved: unsaved)

        repository.error = .loadFailed
        await viewModel.load()
        #expect(viewModel.state == .failed)
        #expect(unsaved.expense != nil)

        repository.error = nil
        await viewModel.load()
        #expect(viewModel.draft.note == "Unsaved")
    }

    /// Otherwise the form would open with an error every time the app starts.
    @Test func aDraftIsRemovedWhenItsExpenseIsGone() async {
        let id = UUID()
        let unsaved = FakeUnsavedExpenseRepository(unsavedExpense(id))
        let viewModel = viewModel(.edit(id), unsaved: unsaved)

        await viewModel.load()

        #expect(viewModel.state == .failed)
        #expect(unsaved.expense == nil)
    }

    @Test func theFormCanBeUsedWhenTheDraftCannotBeRead() async {
        let expense = Expense.example("Checkup", dog: bella)
        let unsaved = FakeUnsavedExpenseRepository(unsavedExpense(expense.id))
        unsaved.error = .loadFailed
        let viewModel = viewModel(
            .edit(expense.id), FakeExpenseRepository([expense]), unsaved: unsaved)

        await viewModel.load()

        #expect(viewModel.draft.note == "Checkup")
        #expect(viewModel.canSave)
        #expect(viewModel.message == nil)
    }

    private func unsavedExpense(_ expenseID: UUID?) -> UnsavedExpense {
        UnsavedExpense(
            expenseID: expenseID,
            amount: "349,50",
            category: .vet,
            dogIDs: [sigge.id],
            date: CalendarDay(year: 2026, month: 12, day: 20),
            note: "Unsaved"
        )
    }

    // MARK: Receipts

    @Test func aReceiptIsCompressedAndSavedWithTheExpense() async throws {
        let repository = FakeExpenseRepository()
        let viewModel = viewModel(.new(dogID: bella.id), repository)
        await viewModel.load()
        viewModel.draft.amount = "95"
        viewModel.draft.category = .vet

        await viewModel.addReceipt { [photo] in photo }

        #expect(viewModel.draft.receipt == FakePhotoCompressor.compressed(photo))
        #expect(repository.numberOfChanges == 0)
        await viewModel.save()
        let expense = try #require(repository.expenses.first)
        #expect(expense.hasReceipt)
        #expect(repository.receipts[expense.id] == FakePhotoCompressor.compressed(photo))
    }

    /// Otherwise the expense would be saved without the receipt.
    @Test func nothingCanBeSavedWhileAReceiptIsBeingAdded() async {
        let repository = FakeExpenseRepository()
        let viewModel = viewModel(.new(dogID: bella.id), repository)
        await viewModel.load()
        viewModel.draft.amount = "95"
        viewModel.draft.category = .vet
        #expect(viewModel.canSave)
        #expect(!viewModel.isAddingReceipt)

        await viewModel.addReceipt { [photo, otherPhoto] in
            #expect(await viewModel.isAddingReceipt)
            #expect(await !viewModel.canSave)
            await viewModel.save()
            await viewModel.addReceipt { otherPhoto }
            return photo
        }

        #expect(repository.numberOfChanges == 0)
        #expect(viewModel.draft.receipt == FakePhotoCompressor.compressed(photo))
        #expect(!viewModel.isAddingReceipt)
        #expect(viewModel.canSave)
    }

    @Test func aPhotoThatCannotBeDownloadedCanBeTriedAgain() async {
        let loader = PhotoLoader(photo)
        let viewModel = viewModel(.new(dogID: bella.id))
        await viewModel.load()
        viewModel.draft.note = "Food"

        loader.error = URLError(.notConnectedToInternet)
        await viewModel.addReceipt { try await loader.load() }
        #expect(viewModel.message == .photoNotLoaded)
        #expect(viewModel.draft.receipt == nil)
        #expect(viewModel.draft.note == "Food")
        #expect(!viewModel.isAddingReceipt)

        loader.error = nil
        await viewModel.retry()
        #expect(viewModel.draft.receipt == FakePhotoCompressor.compressed(photo))
        #expect(!viewModel.isLibraryOpen)
    }

    /// The same photo would fail again, both when it is loaded and when it is compressed.
    @Test(arguments: [true, false])
    func anotherPhotoIsChosenWhenOneCannotBeRead(isLoading: Bool) async {
        let compressor = FakePhotoCompressor()
        let loader = PhotoLoader(photo)
        let viewModel = viewModel(.new(dogID: bella.id), compressor: compressor)
        await viewModel.load()
        loader.error = isLoading ? DataError.loadFailed : nil
        compressor.error = isLoading ? nil : .loadFailed

        await viewModel.addReceipt { try await loader.load() }
        #expect(viewModel.message == .photoUnreadable)
        #expect(viewModel.draft.receipt == nil)
        #expect(!viewModel.isAddingReceipt)
        #expect(!viewModel.isLibraryOpen)

        await viewModel.retry()
        #expect(viewModel.isLibraryOpen)
        #expect(viewModel.draft.receipt == nil)
    }

    /// The user does not have to wait for a slow download.
    @Test(arguments: [true, false])
    func aReceiptCanBeRemovedWhileItIsBeingAdded(arrivesLater: Bool) async throws {
        let repository = FakeExpenseRepository()
        let viewModel = viewModel(.new(dogID: bella.id), repository)
        await viewModel.load()
        viewModel.draft.amount = "95"
        viewModel.draft.category = .vet

        await viewModel.addReceipt { [photo] in
            #expect(await !viewModel.canSave)
            await viewModel.removeReceipt()
            #expect(await !viewModel.isAddingReceipt)
            #expect(await viewModel.canSave)
            if !arrivesLater { throw DataError.loadFailed }
            return photo
        }

        #expect(viewModel.draft.receipt == nil)
        #expect(viewModel.message == nil)
        await viewModel.save()
        #expect(try #require(repository.expenses.first).hasReceipt == false)
    }

    @Test func aRemovedReceiptDoesNotReplaceTheNextOne() async {
        let viewModel = viewModel(.new(dogID: bella.id))
        await viewModel.load()

        await viewModel.addReceipt { [photo, otherPhoto] in
            await viewModel.removeReceipt()
            await viewModel.addReceipt { otherPhoto }
            return photo
        }

        #expect(viewModel.draft.receipt == FakePhotoCompressor.compressed(otherPhoto))
        #expect(!viewModel.isAddingReceipt)
    }

    /// The time limit makes the test fail instead of waiting forever if the download is not stopped.
    @Test(.timeLimit(.minutes(1)))
    func aDownloadThatTakesTooLongIsStoppedAndCanBeTriedAgain() async {
        let timer = FakeTimer()
        timer.isTimeUp = true
        let viewModel = viewModel(.new(dogID: bella.id), timer: timer)
        await viewModel.load()
        viewModel.draft.amount = "95"
        viewModel.draft.category = .vet

        await viewModel.addReceipt { [photo] in
            if await timer.isTimeUp { await waitUntilCancelled() }
            return photo
        }
        #expect(timer.limits == [.seconds(30)])
        #expect(viewModel.message == .photoNotLoaded)
        #expect(viewModel.draft.receipt == nil)
        #expect(!viewModel.isAddingReceipt)
        #expect(viewModel.canSave)

        timer.isTimeUp = false
        await viewModel.retry()
        #expect(viewModel.draft.receipt == FakePhotoCompressor.compressed(photo))
    }

    @Test func aSavedReceiptIsLoadedAndKept() async {
        let (expense, repository) = savedReceipt()
        let viewModel = viewModel(.edit(expense.id), repository)
        #expect(!viewModel.hasSavedReceipt)

        await viewModel.load()
        #expect(viewModel.draft.receipt == photo)
        #expect(viewModel.hasSavedReceipt)

        await viewModel.save()
        #expect(repository.receiptChanges == [.keep])
    }

    @Test func aSavedReceiptIsRemovedWhenTheExpenseIsSaved() async {
        let (expense, repository) = savedReceipt()
        let viewModel = viewModel(.edit(expense.id), repository)
        await viewModel.load()

        viewModel.removeReceipt()
        #expect(viewModel.draft.receipt == nil)
        #expect(repository.receipts[expense.id] == photo)
        // It is still there if the expense is deleted instead.
        #expect(viewModel.hasSavedReceipt)

        await viewModel.save()
        #expect(repository.receiptChanges == [.remove])
        #expect(repository.expenses.first?.hasReceipt == false)
    }

    @Test func aSavedReceiptCanBeReplaced() async {
        let (expense, repository) = savedReceipt()
        let viewModel = viewModel(.edit(expense.id), repository)
        await viewModel.load()

        viewModel.removeReceipt()
        await viewModel.addReceipt { [otherPhoto] in otherPhoto }
        await viewModel.save()

        #expect(repository.receipts[expense.id] == FakePhotoCompressor.compressed(otherPhoto))
    }

    /// The form would say that there is no receipt.
    @Test func anExpenseCannotBeEditedWhenItsReceiptCannotBeRead() async {
        let (expense, repository) = savedReceipt()
        repository.receiptError = .loadFailed
        let viewModel = viewModel(.edit(expense.id), repository)

        await viewModel.load()
        #expect(viewModel.state == .failed)

        repository.receiptError = nil
        await viewModel.load()
        #expect(viewModel.draft.receipt == photo)
    }

    private func savedReceipt() -> (Expense, FakeExpenseRepository) {
        var expense = Expense.example("Checkup", dog: bella)
        expense.hasReceipt = true
        let repository = FakeExpenseRepository([expense])
        repository.receipts = [expense.id: photo]
        return (expense, repository)
    }

    private func viewModel(
        _ mode: ExpenseFormMode,
        _ repository: FakeExpenseRepository = FakeExpenseRepository(),
        unsaved: FakeUnsavedExpenseRepository = FakeUnsavedExpenseRepository(),
        compressor: FakePhotoCompressor = FakePhotoCompressor(),
        camera: FakeCameraPermission = FakeCameraPermission(),
        timer: FakeTimer = FakeTimer()
    ) -> ExpenseFormViewModel {
        let now = now
        return ExpenseFormViewModel(
            dogRepository: FakeDogRepository([sigge, molly, bella]),
            expenseRepository: repository,
            unsavedExpenseRepository: unsaved,
            photoCompressor: compressor,
            cameraPermission: camera,
            mode: mode,
            now: { now },
            wait: { try await timer.wait($0) },
            locale: Locale(identifier: "sv_SE")
        )
    }
}
