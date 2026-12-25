//
//  ExpensesViewModelTests.swift
//  MediDogTests
//
//  Created by KiwiComp on 2026-12-24.
//

import AppDomain
import Foundation
import Testing

@testable import MediDog

@MainActor
struct ExpensesViewModelTests {
    private let bella = Dog.example("Bella", order: 1)
    private let sigge = Dog.example("Sigge", order: 2)
    private let molly = Dog.example("Molly", order: 0, isArchived: true)
    /// 24 December 2026, at noon in GMT.
    private let now = Date(timeIntervalSince1970: 1_798_113_600)

    // MARK: Loading

    @Test func startsWithAllDogsInTheCurrentMonth() async {
        let viewModel = viewModel(
            dogs: [sigge, molly, bella],
            expenses: [
                .example("November", dog: bella, month: 11), .example("First", dog: bella, day: 1),
                .example("Latest", dog: sigge, day: 24),
            ]
        )
        #expect(viewModel.state == .loading)

        await viewModel.observe()

        #expect(viewModel.content?.dogs == [bella, sigge, molly])
        #expect(viewModel.content?.dogID == nil)
        #expect(viewModel.month == Self.month(12))
        #expect(viewModel.content?.isCurrentMonth == true)
        #expect(viewModel.notes == ["Latest", "First"])
    }

    @Test func thereIsContentWithoutDogs() async {
        let viewModel = viewModel(dogs: [], expenses: [])

        await viewModel.observe()

        #expect(viewModel.content?.dogs == [])
        #expect(viewModel.content?.hasActiveDog == false)
    }

    @Test func anExpenseNeedsAnActiveDog() async {
        let archived = viewModel(dogs: [molly], expenses: [])
        let both = viewModel(dogs: [molly, bella], expenses: [])

        await archived.observe()
        await both.observe()

        #expect(archived.content?.hasActiveDog == false)
        #expect(both.content?.hasActiveDog == true)
    }

    @Test(arguments: [true, false])
    func canBeLoadedAgainWhenEitherPartHasFailed(isDogs: Bool) async {
        let dogRepository = FakeDogRepository([bella])
        let expenseRepository = FakeExpenseRepository([.example("Food", dog: bella)])
        let viewModel = viewModel(dogRepository, expenseRepository)
        dogRepository.error = isDogs ? .loadFailed : nil
        expenseRepository.error = isDogs ? nil : .loadFailed

        await viewModel.observe()
        #expect(viewModel.state == .failed)

        dogRepository.error = nil
        expenseRepository.error = nil
        await viewModel.observe()
        #expect(viewModel.notes == ["Food"])
    }

    // MARK: Dog

    @Test func showsOneDogAndThenAllAgain() async {
        let viewModel = viewModel(
            dogs: [bella, sigge],
            expenses: [.example("Bella", dog: bella, day: 2), .example("Sigge", dog: sigge)]
        )
        await viewModel.observe()

        viewModel.select(dogID: sigge.id)
        #expect(viewModel.notes == ["Sigge"])

        viewModel.select(dogID: nil)
        #expect(viewModel.notes == ["Bella", "Sigge"])
    }

    @Test func archivingTheDogThatIsShownGoesBackToAllDogs() async {
        let dogRepository = FakeDogRepository([bella, sigge])
        let viewModel = viewModel(dogRepository, FakeExpenseRepository())
        await viewModel.observe()
        viewModel.select(dogID: bella.id)

        try? await dogRepository.archiveDog(id: sigge.id)
        await viewModel.observe()
        #expect(viewModel.content?.dogID == bella.id)

        try? await dogRepository.archiveDog(id: bella.id)
        await viewModel.observe()
        #expect(viewModel.content?.dogID == nil)
    }

    @Test func aDogThatWasAlreadyArchivedStaysShown() async {
        let dogRepository = FakeDogRepository([bella, molly])
        let viewModel = viewModel(dogRepository, FakeExpenseRepository())
        await viewModel.observe()
        viewModel.select(dogID: molly.id)

        dogRepository.dogs[0].details.name = "Belle"
        await viewModel.observe()

        #expect(viewModel.content?.dogs.first?.details.name == "Belle")
        #expect(viewModel.content?.dogID == molly.id)
    }

    @Test func theShortcutShowsTheDogInTheCurrentMonth() async {
        let viewModel = viewModel(
            dogs: [bella, sigge],
            expenses: [.example("Bella", dog: bella), .example("Sigge", dog: sigge)]
        )
        await viewModel.observe()
        viewModel.showPreviousMonth()

        viewModel.showCurrentMonth(dogID: sigge.id)

        #expect(viewModel.month == Self.month(12))
        #expect(viewModel.notes == ["Sigge"])
    }

    /// The tab is not read yet when the app has just started.
    @Test func theShortcutWorksBeforeAnythingIsRead() async {
        let viewModel = viewModel(
            dogs: [bella, sigge],
            expenses: [.example("Bella", dog: bella), .example("Sigge", dog: sigge)]
        )

        viewModel.showCurrentMonth(dogID: sigge.id)
        await viewModel.observe()

        #expect(viewModel.notes == ["Sigge"])
    }

    // MARK: Month

    @Test func goesBackAndForwardButNotPastTheCurrentMonth() async {
        let viewModel = viewModel(
            dogs: [bella], expenses: [.example("November", dog: bella, month: 11)])
        await viewModel.observe()
        #expect(viewModel.content?.hasNextMonth == false)

        viewModel.showPreviousMonth()
        #expect(viewModel.month == Self.month(11))
        #expect(viewModel.notes == ["November"])
        #expect(viewModel.content?.isCurrentMonth == false)
        #expect(viewModel.content?.hasNextMonth == true)

        viewModel.showNextMonth()
        #expect(viewModel.month == Self.month(12))
        #expect(viewModel.content?.isCurrentMonth == true)

        viewModel.showNextMonth()
        #expect(viewModel.month == Self.month(12))
    }

    @Test func todayGoesDirectlyToTheCurrentMonth() async {
        let viewModel = viewModel(dogs: [bella], expenses: [])
        await viewModel.observe()
        for _ in 1...14 { viewModel.showPreviousMonth() }
        #expect(viewModel.month == Self.month(10, year: 2025))

        viewModel.showCurrentMonth()

        #expect(viewModel.month == Self.month(12))
        #expect(viewModel.content?.isCurrentMonth == true)
    }

    /// The clock can have been wrong when the expense was saved.
    @Test func aLaterMonthWithAnExpenseCanBeReached() async {
        let viewModel = viewModel(
            dogs: [bella], expenses: [.example("Later", dog: bella, year: 2027, month: 1)])
        await viewModel.observe()
        #expect(viewModel.content?.hasNextMonth == true)

        viewModel.showNextMonth()

        #expect(viewModel.notes == ["Later"])
        #expect(viewModel.content?.hasNextMonth == false)
    }

    @Test func aNewMonthIsShownOnlyIfTheCurrentOneWasShown() async {
        var now = now
        let viewModel = ExpensesViewModel(
            dogRepository: FakeDogRepository([bella]),
            expenseRepository: FakeExpenseRepository(),
            now: { now }
        )
        await viewModel.observe()
        let tenDays: TimeInterval = 10 * 24 * 60 * 60

        now += tenDays
        viewModel.refreshToday()
        #expect(viewModel.month == Self.month(1, year: 2027))

        viewModel.showPreviousMonth()
        now += 4 * tenDays
        viewModel.refreshToday()
        #expect(viewModel.month == Self.month(12))
        #expect(viewModel.content?.isCurrentMonth == false)
    }

    // MARK: Changes

    @Test func anAddedExpenseIsShownInItsMonth() async throws {
        let repository = FakeExpenseRepository([.example("Old", dog: bella)])
        let viewModel = viewModel(FakeDogRepository([bella, sigge]), repository)
        await viewModel.observe()

        try await repository.addExpense(
            Expense.example("Added", dog: sigge, month: 10).details, receipt: nil)
        await viewModel.observe()

        #expect(viewModel.month == Self.month(10))
        #expect(viewModel.content?.dogID == nil)
        #expect(viewModel.notes == ["Added"])
    }

    @Test func aChangedExpenseIsShownForItsDogWhenOneDogIsShown() async throws {
        let expense = Expense.example("Food", dog: bella)
        let repository = FakeExpenseRepository([expense])
        let viewModel = viewModel(FakeDogRepository([bella, sigge]), repository)
        await viewModel.observe()
        viewModel.select(dogID: bella.id)

        try await repository.updateExpense(
            id: expense.id, details: Expense.example("Moved", dog: sigge, month: 9).details,
            receipt: .keep)
        await viewModel.observe()

        #expect(viewModel.month == Self.month(9))
        #expect(viewModel.content?.dogID == sigge.id)
        #expect(viewModel.notes == ["Moved"])
    }

    @Test func deletingStaysInTheSameMonth() async throws {
        let expense = Expense.example("Food", dog: bella, month: 11)
        let repository = FakeExpenseRepository([expense, .example("Other", dog: bella)])
        let viewModel = viewModel(FakeDogRepository([bella]), repository)
        await viewModel.observe()
        viewModel.showPreviousMonth()
        #expect(viewModel.notes == ["Food"])

        try await repository.deleteExpense(id: expense.id)
        await viewModel.observe()

        #expect(viewModel.month == Self.month(11))
        #expect(viewModel.notes == [])
    }

    private static func month(_ month: Int, year: Int = 2026) -> CalendarMonth {
        CalendarMonth(CalendarDay(year: year, month: month, day: 1))
    }

    /// The dog that is shown stays if the expense is for it. Otherwise it changes to the only dog of
    /// the expense, or to all dogs.
    @Test func afterASaveADogOfTheExpenseIsShown() async throws {
        let repository = FakeExpenseRepository()
        let viewModel = viewModel(FakeDogRepository([bella, sigge, molly]), repository)
        await viewModel.observe()
        let steps: [(expense: Expense, shown: UUID?)] = [
            (.example(dog: bella, sharedWith: [sigge]), bella.id),
            (.example(dog: sigge), sigge.id),
            (.example(dog: bella, sharedWith: [molly]), nil),
        ]
        viewModel.select(dogID: bella.id)

        for step in steps {
            try await repository.addExpense(step.expense.details, receipt: nil)
            await viewModel.observe()

            #expect(viewModel.content?.dogID == step.shown)
        }
    }

    // MARK: Totals

    @Test func theTotalsFollowTheMonthAndTheDog() async {
        let viewModel = viewModel(
            dogs: [bella, sigge],
            expenses: [
                .example(dog: bella, sharedWith: [sigge], amount: 800),
                .example(dog: bella, amount: 50, category: .vet),
                .example(dog: sigge, month: 11, amount: 300),
            ]
        )
        await viewModel.observe()
        #expect(viewModel.content?.totals.amount == 850)
        #expect(viewModel.content?.totals.categories.map(\.category) == [.vet, .food])

        viewModel.select(dogID: sigge.id)
        #expect(viewModel.content?.totals.amount == 400)
        #expect(viewModel.content?.totals.categories.map(\.category) == [.food])

        viewModel.showPreviousMonth()
        #expect(viewModel.content?.totals.amount == 300)

        viewModel.showPreviousMonth()
        #expect(viewModel.content?.totals.amount == 0)
        #expect(viewModel.content?.totals.categories.isEmpty == true)
    }

    @Test func theTotalsChangeWithTheExpenses() async throws {
        let expense = Expense.example(dog: bella, amount: 200)
        let repository = FakeExpenseRepository([expense])
        let viewModel = viewModel(FakeDogRepository([bella]), repository)
        await viewModel.observe()
        #expect(viewModel.content?.totals.amount == 200)

        try await repository.addExpense(
            Expense.example(dog: bella, amount: 49.5, category: .vet).details, receipt: nil)
        await viewModel.observe()
        #expect(viewModel.content?.totals.amount == 249.5)

        try await repository.deleteExpense(id: expense.id)
        await viewModel.observe()
        #expect(viewModel.content?.totals.amount == 49.5)
        #expect(viewModel.content?.totals.categories.map(\.category) == [.vet])
    }

    /// Old totals must not change when a dog is archived.
    @Test func anArchivedDogIsStillCountedInAllDogs() async throws {
        let dogRepository = FakeDogRepository([bella, sigge])
        let viewModel = viewModel(
            dogRepository,
            FakeExpenseRepository([
                .example(dog: bella, amount: 100), .example(dog: sigge, amount: 20),
            ])
        )
        await viewModel.observe()
        #expect(viewModel.content?.totals.amount == 120)

        try await dogRepository.archiveDog(id: sigge.id)
        await viewModel.observe()

        #expect(viewModel.content?.dogs.last?.isArchived == true)
        #expect(viewModel.content?.totals.amount == 120)
    }

    // MARK: Shared expenses

    @Test func aDogHasItsPartOfASharedExpense() async throws {
        let expense = Expense.example(dog: bella, sharedWith: [sigge], amount: 800)
        let viewModel = viewModel(dogs: [bella, sigge], expenses: [expense])
        await viewModel.observe()

        viewModel.select(dogID: sigge.id)

        let content = try #require(viewModel.content)
        let detail = content.detail(expense.details)
        #expect(content.expenses == [expense])
        #expect(detail.hasPrefix(expense.details.date.dayAndMonth))
        #expect(detail.contains(Decimal(800).amountText))
        #expect(!detail.contains("expenses."))
        #expect(content.accessibilityLabel(expense).contains(Decimal(400).amountText))
    }

    @Test func anExpenseForOneDogHasTheWholeAmount() async throws {
        let expense = Expense.example(dog: bella, amount: 800, category: .vet)
        let viewModel = viewModel(dogs: [bella, sigge], expenses: [expense])
        await viewModel.observe()

        viewModel.select(dogID: bella.id)

        let content = try #require(viewModel.content)
        #expect(content.detail(expense.details) == expense.details.date.dayAndMonth)
        #expect(content.accessibilityLabel(expense).contains(Decimal(800).amountText))
    }

    // MARK: Rows

    @Test func aRowHasTheDayAndTheDogsWhenAllDogsAreShown() async throws {
        let ajax = Dog.example("Ajax", order: 3)
        let rex = Dog.example("Rex", order: 4)
        let viewModel = viewModel(dogs: [bella, sigge, ajax, rex], expenses: [])
        await viewModel.observe()
        let content = try #require(viewModel.content)
        let day = CalendarDay(year: 2026, month: 12, day: 21).dayAndMonth
        let two = String(localized: "common.dog.two \("Bella") \("Sigge")")
        let three = String(localized: "common.dog.count \(3)")
        let all = String(localized: "common.dog.all").localizedLowercase

        func detail(_ others: [Dog]) -> String {
            content.detail(Expense.example(dog: bella, sharedWith: others, day: 21).details)
        }

        #expect(day.contains("21"))
        #expect(detail([]) == "\(day), Bella")
        #expect(detail([sigge]) == "\(day), \(two)")
        #expect(detail([sigge, ajax]) == "\(day), \(three)")
        #expect(detail([sigge, ajax, rex]) == "\(day), \(all)")
    }

    /// The icons say this to those who see them.
    @Test(arguments: [true, false])
    func voiceOverReadsTheCategoryAndTheReceipt(isOneDog: Bool) async throws {
        let expense = Expense.example("Dry food", dog: bella, amount: 800, category: .food)
        var withReceipt = expense
        withReceipt.hasReceipt = true
        let viewModel = viewModel(dogs: [bella, sigge], expenses: [expense])
        await viewModel.observe()
        if isOneDog { viewModel.select(dogID: bella.id) }
        let content = try #require(viewModel.content)

        let label = content.accessibilityLabel(expense)
        let receipt = String(localized: "expenses.receipt")

        #expect(receipt != "expenses.receipt")
        #expect(label.hasPrefix("Dry food, \(Decimal(800).amountText)"))
        #expect(label.contains(", \(ExpenseCategory.food.name), "))
        #expect(label.hasSuffix(content.detail(expense.details)))
        #expect(content.accessibilityLabel(withReceipt) == "\(label), \(receipt)")
    }

    /// Without a note, the category is already the title of the row.
    @Test func voiceOverReadsTheCategoryOnlyOnce() async throws {
        let expense = Expense.example(dog: bella, category: .insurance)
        let viewModel = viewModel(dogs: [bella], expenses: [expense])
        await viewModel.observe()

        let label = try #require(viewModel.content).accessibilityLabel(expense)

        #expect(label.components(separatedBy: ExpenseCategory.insurance.name).count == 2)
    }

    private func viewModel(dogs: [Dog], expenses: [Expense]) -> ExpensesViewModel {
        viewModel(FakeDogRepository(dogs), FakeExpenseRepository(expenses))
    }

    private func viewModel(
        _ dogRepository: FakeDogRepository,
        _ expenseRepository: FakeExpenseRepository
    ) -> ExpensesViewModel {
        let now = now
        return ExpensesViewModel(
            dogRepository: dogRepository, expenseRepository: expenseRepository, now: { now })
    }
}

extension ExpensesViewModel {
    fileprivate var content: ExpensesContent? {
        if case .content(let content) = state { content } else { nil }
    }

    fileprivate var month: CalendarMonth? { content?.month }
    fileprivate var notes: [String]? { content?.expenses.map(\.details.note) }
}
