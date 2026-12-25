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

    @Test(arguments: [true, false])
    func aPhotoThatCannotBeOpenedCanBeTriedAgain(isLoading: Bool) async {
        let compressor = FakePhotoCompressor()
        let loader = PhotoLoader(photo)
        let viewModel = viewModel(.new(dogID: bella.id), compressor: compressor)
        await viewModel.load()
        viewModel.draft.note = "Food"
        loader.error = isLoading ? .loadFailed : nil
        compressor.error = isLoading ? nil : .loadFailed

        await viewModel.addReceipt { try await loader.load() }
        #expect(viewModel.message == .photoFailed)
        #expect(viewModel.draft.receipt == nil)
        #expect(viewModel.draft.note == "Food")
        #expect(!viewModel.isAddingReceipt)

        loader.error = nil
        compressor.error = nil
        await viewModel.retry()
        #expect(viewModel.draft.receipt == FakePhotoCompressor.compressed(photo))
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
        #expect(viewModel.message == .photoFailed)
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
        compressor: FakePhotoCompressor = FakePhotoCompressor(),
        timer: FakeTimer = FakeTimer()
    ) -> ExpenseFormViewModel {
        let now = now
        return ExpenseFormViewModel(
            dogRepository: FakeDogRepository([sigge, molly, bella]),
            expenseRepository: repository,
            photoCompressor: compressor,
            mode: mode,
            now: { now },
            wait: { try await timer.wait($0) },
            locale: Locale(identifier: "sv_SE")
        )
    }
}
