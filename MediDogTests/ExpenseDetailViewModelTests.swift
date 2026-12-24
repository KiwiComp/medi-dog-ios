//
//  ExpenseDetailViewModelTests.swift
//  MediDogTests
//
//  Created by KiwiComp on 2026-12-24.
//

import AppDomain
import Foundation
import Testing

@testable import MediDog

@MainActor
struct ExpenseDetailViewModelTests {
    private let bella = Dog.example("Bella", order: 1)
    private let sigge = Dog.example("Sigge", order: 2)
    private let molly = Dog.example("Molly", order: 0, isArchived: true)
    /// In the order they are shown.
    private var dogs: [Dog] { [bella, sigge, molly] }

    @Test func showsTheExpenseAndTheDogs() async {
        let expense = Expense.example("Checkup", dog: molly)
        let viewModel = viewModel(
            expense, FakeExpenseRepository([.example("Other", dog: bella), expense]))
        #expect(viewModel.state == .loading)

        await viewModel.observe()

        #expect(
            viewModel.state
                == .content(ExpenseDetailContent(details: expense.details, dogs: dogs)))
        #expect(!viewModel.isDeleted)
    }

    @Test func showsWhatHasBeenChanged() async {
        let expense = Expense.example("Checkup", dog: molly)
        var changed = expense
        changed.details = Expense.example("Vaccine", dog: bella).details
        let repository = FakeExpenseRepository([expense])
        repository.laterExpenses = [[changed]]
        let viewModel = viewModel(expense, repository)

        await viewModel.observe()

        #expect(
            viewModel.state
                == .content(ExpenseDetailContent(details: changed.details, dogs: dogs)))
    }

    @Test func aDeletedExpenseIsStillShownWhileTheSheetCloses() async {
        let expense = Expense.example("Checkup", dog: bella)
        let repository = FakeExpenseRepository([expense])
        let viewModel = viewModel(expense, repository)
        await viewModel.observe()
        let shown = viewModel.state
        #expect(!viewModel.isDeleted)

        repository.expenses = []
        await viewModel.observe()

        #expect(viewModel.isDeleted)
        #expect(viewModel.state == shown)
    }

    @Test(arguments: [true, false])
    func canBeLoadedAgainWhenEitherPartHasFailed(isDogs: Bool) async {
        let expense = Expense.example("Checkup", dog: bella)
        let dogRepository = FakeDogRepository([bella])
        let expenseRepository = FakeExpenseRepository([expense])
        let viewModel = ExpenseDetailViewModel(
            id: expense.id, dogRepository: dogRepository, expenseRepository: expenseRepository)
        dogRepository.error = isDogs ? .loadFailed : nil
        expenseRepository.error = isDogs ? nil : .loadFailed

        await viewModel.observe()
        #expect(viewModel.state == .failed)

        dogRepository.error = nil
        expenseRepository.error = nil
        await viewModel.observe()
        #expect(
            viewModel.state
                == .content(ExpenseDetailContent(details: expense.details, dogs: [bella])))
    }

    // MARK: Shares

    @Test func aSharedExpenseShowsThePartOfEachDog() {
        let expense = Expense.example(dog: molly, sharedWith: [bella], amount: 800)

        let shares = ExpenseDetailContent(details: expense.details, dogs: dogs).shares

        #expect(shares.map(\.label) == ["Bella", "Molly"])
        #expect(shares.map(\.value) == [Decimal(400).amountText, Decimal(400).amountText])
    }

    @Test func dogsWithTheSameNameHaveTheirOwnParts() {
        let other = Dog.example("Bella", order: 3)
        let expense = Expense.example(
            dog: bella, sharedWith: [other], amount: Decimal(3) / 100)

        let shares = ExpenseDetailContent(details: expense.details, dogs: [bella, other]).shares

        #expect(shares.map(\.label) == ["Bella", "Bella"])
        #expect(
            Set(shares.map(\.value))
                == [(Decimal(1) / 100).amountText, (Decimal(2) / 100).amountText])
    }

    @Test func theOnlyDogHasNoPart() {
        let expense = Expense.example(dog: bella, amount: 800)

        #expect(ExpenseDetailContent(details: expense.details, dogs: dogs).shares.isEmpty)
    }

    private func viewModel(
        _ expense: Expense, _ repository: FakeExpenseRepository
    ) -> ExpenseDetailViewModel {
        ExpenseDetailViewModel(
            id: expense.id,
            dogRepository: FakeDogRepository([sigge, molly, bella]),
            expenseRepository: repository
        )
    }
}
