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
    private let photo = Data("Photo".utf8)
    private let otherPhoto = Data("Another photo".utf8)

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
            id: expense.id,
            dogRepository: dogRepository,
            expenseRepository: expenseRepository
        )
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

    // MARK: Receipts

    @Test func showsTheReceipt() async {
        let (expense, repository) = savedReceipt()
        let viewModel = viewModel(expense, repository)
        #expect(viewModel.receipt == .missing)

        await viewModel.observe()

        #expect(viewModel.receipt == .photo(photo))
    }

    @Test func theReceiptIsReadAgainOnlyWhenTheExpenseHasBeenSaved() async {
        let (expense, repository) = savedReceipt()
        let viewModel = viewModel(expense, repository)
        var changed = expense
        changed.updatedAt = Date(timeIntervalSince1970: 1)
        repository.laterExpenses = [[expense], [changed]]
        repository.afterReadReceipt = { [otherPhoto] in
            repository.receipts[expense.id] = otherPhoto
        }

        await viewModel.observe()

        #expect(repository.numberOfReadReceipts == 2)
        #expect(viewModel.receipt == .photo(otherPhoto))
    }

    @Test func aRemovedReceiptIsNoLongerShown() async {
        let (expense, repository) = savedReceipt()
        let viewModel = viewModel(expense, repository)
        await viewModel.observe()
        #expect(viewModel.receipt == .photo(photo))

        repository.expenses[0].hasReceipt = false
        await viewModel.observe()

        #expect(viewModel.receipt == .missing)
    }

    @Test func aReceiptThatCannotBeReadCanBeTriedAgain() async {
        let (expense, repository) = savedReceipt()
        repository.receiptError = .loadFailed
        let viewModel = viewModel(expense, repository)

        await viewModel.observe()
        #expect(viewModel.receipt == .failed)
        #expect(viewModel.state != .failed)

        repository.receiptError = nil
        await viewModel.loadReceipt()
        #expect(viewModel.receipt == .photo(photo))
    }

    private func savedReceipt() -> (Expense, FakeExpenseRepository) {
        var expense = Expense.example("Checkup", dog: bella)
        expense.hasReceipt = true
        let repository = FakeExpenseRepository([expense])
        repository.receipts = [expense.id: photo]
        return (expense, repository)
    }

    // MARK: Dogs

    @Test func onlyTheDogsOfTheExpenseAreShown() {
        let expense = Expense.example(dog: molly, sharedWith: [bella])

        let content = ExpenseDetailContent(details: expense.details, dogs: dogs)

        #expect(content.expenseDogs == [bella, molly])
    }

    @Test func dogsWithTheSameNameAreBothShown() {
        let other = Dog.example("Bella", order: 3)
        let expense = Expense.example(dog: bella, sharedWith: [other])

        let content = ExpenseDetailContent(details: expense.details, dogs: [bella, sigge, other])

        #expect(content.expenseDogs == [bella, other])
    }

    @Test func aSharedExpenseSaysWhatItCostsPerDog() {
        let even = Expense.example(dog: bella, sharedWith: [molly], amount: 800)
        let uneven = Expense.example(dog: bella, sharedWith: [sigge, molly], amount: 800)

        let two = ExpenseDetailContent(details: even.details, dogs: dogs)
        let three = ExpenseDetailContent(details: uneven.details, dogs: dogs)

        #expect(two.dogsLabel == String(localized: "expense_detail.shared \(2)"))
        #expect(two.dogsLabel.contains("2") && !two.dogsLabel.contains("expense_detail."))
        #expect(three.dogsLabel.contains("3"))
        let exact = Decimal(400).currencyText
        #expect(two.amountPerDog == String(localized: "expense_detail.per_dog \(exact)"))
        #expect(two.amountPerDog?.contains(exact) == true)
        // It cannot be split evenly.
        let rounded = (Decimal(26667) / 100).currencyText
        #expect(
            three.amountPerDog == String(localized: "expense_detail.per_dog.about \(rounded)"))
        #expect(three.amountPerDog?.contains(rounded) == true)
        #expect(three.amountPerDog?.contains("expense_detail.") == false)
    }

    @Test func theOnlyDogHasTheWholeAmount() {
        let expense = Expense.example(dog: bella, amount: 800)

        let content = ExpenseDetailContent(details: expense.details, dogs: dogs)

        #expect(content.dogsLabel == String(localized: "common.expense.dog"))
        #expect(content.expenseDogs == [bella])
        #expect(content.amountPerDog == nil)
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
