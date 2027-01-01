//
//  DogsViewModelTests.swift
//  MediDogTests
//
//  Created by KiwiComp on 2026-12-24.
//

import AppDomain
import Foundation
import Testing

@testable import MediDog

@MainActor
struct DogsViewModelTests {
    private let bella = Dog.example("Bella", order: 1)
    private let sigge = Dog.example("Sigge", order: 2)
    private let molly = Dog.example("Molly", order: 0, isArchived: true)

    // MARK: Loading

    @Test func showsTheDogsInOrderWithTheFirstActiveOneSelected() async {
        let viewModel = viewModel(FakeDogRepository([sigge, molly, bella]))
        #expect(viewModel.state == .loading)

        await viewModel.observe()

        #expect(viewModel.names == ["Bella", "Sigge", "Molly"])
        #expect(viewModel.selectedName == "Bella")
    }

    @Test func nothingIsSelectedWithoutDogs() async {
        let viewModel = viewModel(FakeDogRepository())

        await viewModel.observe()

        #expect(viewModel.names == [])
        #expect(viewModel.selectedName == nil)
    }

    @Test func anArchivedDogIsSelectedWhenThereIsNoActiveOne() async {
        let viewModel = viewModel(FakeDogRepository([molly]))

        await viewModel.observe()

        #expect(viewModel.selectedName == "Molly")
    }

    @Test func dogsCanBeLoadedAgainAfterAFailure() async {
        let repository = FakeDogRepository([bella])
        repository.error = .loadFailed
        let viewModel = viewModel(repository)

        await viewModel.observe()
        #expect(viewModel.state == .failed)

        repository.error = nil
        await viewModel.observe()
        #expect(viewModel.names == ["Bella"])
    }

    @Test func everyUpdateOfAnObservationIsShown() async {
        let repository = FakeDogRepository([bella])
        repository.laterDogs = [[bella, sigge], [bella, sigge, molly]]
        let viewModel = viewModel(repository)

        await viewModel.observe()

        #expect(viewModel.names == ["Bella", "Sigge", "Molly"])
        // The last dog that was added. Bella would be selected if only the last update was shown.
        #expect(viewModel.selectedName == "Molly")
    }

    // MARK: Selection

    @Test func theSelectedDogStaysSelected() async {
        let repository = FakeDogRepository([bella, sigge])
        let viewModel = viewModel(repository)
        await viewModel.observe()

        viewModel.select(id: sigge.id)
        #expect(viewModel.selectedName == "Sigge")

        repository.dogs[1].details.name = "Sigvard"
        await viewModel.observe()
        #expect(viewModel.selectedName == "Sigvard")
    }

    @Test func aNewDogBecomesSelected() async {
        let repository = FakeDogRepository([bella])
        let viewModel = viewModel(repository)
        await viewModel.observe()

        repository.dogs.append(sigge)
        await viewModel.observe()

        #expect(viewModel.selectedName == "Sigge")
    }

    @Test func theFirstDogBecomesSelected() async {
        let repository = FakeDogRepository()
        let viewModel = viewModel(repository)
        await viewModel.observe()

        repository.dogs = [bella]
        await viewModel.observe()

        #expect(viewModel.selectedName == "Bella")
    }

    // MARK: Archive and restore

    @Test func archivingSelectsTheNextActiveDog() async {
        let viewModel = viewModel(FakeDogRepository([bella, sigge]))
        await viewModel.observe()

        await viewModel.archive(id: bella.id)
        await viewModel.observe()

        #expect(viewModel.names == ["Sigge", "Bella"])
        #expect(viewModel.selectedName == "Sigge")
        #expect(viewModel.message == nil)
    }

    @Test func theOnlyDogStaysSelectedWhenItIsArchived() async {
        let viewModel = viewModel(FakeDogRepository([bella]))
        await viewModel.observe()

        await viewModel.archive(id: bella.id)
        await viewModel.observe()

        #expect(viewModel.selected?.isArchived == true)
        #expect(viewModel.selectedName == "Bella")
    }

    /// The dog that was archived first was once selected instead.
    @Test func theLastActiveDogStaysSelectedWhenItIsArchived() async {
        let viewModel = viewModel(FakeDogRepository([molly, bella]))
        await viewModel.observe()
        #expect(viewModel.selected?.isArchived == false)

        await viewModel.archive(id: bella.id)
        await viewModel.observe()

        #expect(viewModel.names == ["Molly", "Bella"])
        #expect(viewModel.selected?.isArchived == true)
        #expect(viewModel.selectedName == "Bella")
    }

    @Test func aRestoredDogStaysSelected() async {
        let viewModel = viewModel(FakeDogRepository([bella, molly]))
        await viewModel.observe()
        viewModel.select(id: molly.id)
        #expect(viewModel.selected?.isArchived == true)

        await viewModel.restore(id: molly.id)
        await viewModel.observe()

        #expect(viewModel.selected?.isArchived == false)
        #expect(viewModel.selectedName == "Molly")
    }

    @Test func aFailedArchiveCanBeTriedAgain() async {
        let repository = FakeDogRepository([bella])
        let viewModel = viewModel(repository)
        await viewModel.observe()

        repository.error = .saveFailed
        await viewModel.archive(id: bella.id)
        #expect(viewModel.message == .changeFailed)
        #expect(viewModel.selected?.isArchived == false)

        repository.error = nil
        await viewModel.retry()
        #expect(repository.dogs[0].isArchived)
    }

    @Test func saysWhenTheStorageIsFull() async {
        let repository = FakeDogRepository([bella])
        let viewModel = viewModel(repository)
        await viewModel.observe()

        repository.error = .storageFull
        await viewModel.archive(id: bella.id)

        #expect(viewModel.message == .storageFull)
        #expect(viewModel.selected?.isArchived == false)
    }

    @Test func aFailedRestoreCanBeTriedAgain() async {
        let repository = FakeDogRepository([molly])
        let viewModel = viewModel(repository)
        await viewModel.observe()

        repository.error = .saveFailed
        await viewModel.restore(id: molly.id)
        #expect(viewModel.message == .changeFailed)
        #expect(repository.dogs[0].isArchived)

        repository.error = nil
        await viewModel.retry()
        #expect(!repository.dogs[0].isArchived)
    }

    @Test func nothingIsRepeatedAfterASuccess() async {
        let repository = FakeDogRepository([bella])
        let viewModel = viewModel(repository)

        await viewModel.archive(id: bella.id)
        #expect(repository.numberOfChanges == 1)
        await viewModel.retry()

        #expect(repository.numberOfChanges == 1)
    }

    // MARK: Today

    @Test func todayIsUpdated() async {
        var now = Date(timeIntervalSince1970: 0)
        let viewModel = DogsViewModel(
            repository: FakeDogRepository([bella]),
            expenseRepository: FakeExpenseRepository(),
            now: { now }
        )
        await viewModel.observe()
        let before = viewModel.content?.today

        now += 3 * 24 * 60 * 60
        #expect(viewModel.content?.today == before)
        viewModel.refreshToday()

        #expect(viewModel.content?.today == CalendarDay(now, timeZone: .autoupdatingCurrent))
        #expect(viewModel.content?.today != before)
        #expect(viewModel.selectedName == "Bella")
    }

    // MARK: Expenses

    @Test func countsTheExpensesOfTheSelectedDogThisMonth() async {
        // 24 December 2026, at noon in GMT.
        var now = Date(timeIntervalSince1970: 1_798_113_600)
        let viewModel = DogsViewModel(
            repository: FakeDogRepository([bella, sigge]),
            expenseRepository: FakeExpenseRepository([
                .example(dog: bella, day: 1, amount: 200), .example(dog: bella, day: 24),
                .example(dog: bella, month: 11),
                .example(dog: sigge, sharedWith: [bella], amount: 80),
            ]),
            now: { now }
        )

        await viewModel.observe()
        #expect(viewModel.content?.totals?.amount == 340)

        viewModel.select(id: sigge.id)
        #expect(viewModel.content?.totals?.amount == 40)

        now += 10 * 24 * 60 * 60
        viewModel.refreshToday()
        #expect(viewModel.content?.totals?.categories.isEmpty == true)
    }

    @Test func aNewExpenseIsCounted() async throws {
        let expenseRepository = FakeExpenseRepository()
        let viewModel = viewModel(FakeDogRepository([bella]), expenseRepository)
        await viewModel.observe()
        #expect(viewModel.content?.totals?.amount == 0)

        // The month of the start of 1970, west of GMT.
        try await expenseRepository.addExpense(
            Expense.example(dog: bella, year: 1969, month: 12, day: 31).details, receipt: nil)
        await viewModel.observe()

        #expect(viewModel.content?.totals?.amount == 100)
    }

    @Test func canBeLoadedAgainWhenTheExpensesHaveFailed() async {
        let expenseRepository = FakeExpenseRepository()
        expenseRepository.error = .loadFailed
        let viewModel = viewModel(FakeDogRepository([bella]), expenseRepository)

        await viewModel.observe()
        #expect(viewModel.state == .failed)

        expenseRepository.error = nil
        await viewModel.observe()
        #expect(viewModel.names == ["Bella"])
    }

    private func viewModel(
        _ repository: FakeDogRepository,
        _ expenseRepository: FakeExpenseRepository = FakeExpenseRepository()
    ) -> DogsViewModel {
        DogsViewModel(
            repository: repository,
            expenseRepository: expenseRepository,
            now: { Date(timeIntervalSince1970: 0) }
        )
    }
}

extension DogsViewModel {
    fileprivate var content: DogsContent? {
        if case .content(let content) = state { content } else { nil }
    }

    fileprivate var names: [String]? { content?.dogs.map(\.details.name) }
    fileprivate var selected: Dog? { content?.selected }
    fileprivate var selectedName: String? { selected?.details.name }
}
