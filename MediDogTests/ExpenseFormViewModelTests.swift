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

    private func viewModel(
        _ mode: ExpenseFormMode,
        _ repository: FakeExpenseRepository = FakeExpenseRepository()
    ) -> ExpenseFormViewModel {
        let now = now
        return ExpenseFormViewModel(
            dogRepository: FakeDogRepository([sigge, molly, bella]),
            expenseRepository: repository,
            mode: mode,
            now: { now },
            locale: Locale(identifier: "sv_SE")
        )
    }
}
