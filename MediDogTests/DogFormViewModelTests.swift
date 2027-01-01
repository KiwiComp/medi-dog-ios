//
//  DogFormViewModelTests.swift
//  MediDogTests
//
//  Created by KiwiComp on 2026-12-24.
//

import AppDomain
import Foundation
import Testing

@testable import MediDog

@MainActor
struct DogFormViewModelTests {
    private let doris = Dog.example(
        "Doris",
        details: DogDetails(
            name: "Doris",
            birthDate: CalendarDay(year: 2020, month: 5, day: 14),
            weight: 12.5,
            face: .curly
        )
    )

    // MARK: New dog

    @Test func aNewDogIsSaved() async {
        let repository = FakeDogRepository()
        let viewModel = viewModel(repository, .new)
        #expect(viewModel.state == .editing)
        #expect(!viewModel.canSave)

        viewModel.draft.name = " Bella "
        viewModel.draft.weight = "24,5"
        viewModel.draft.birthDate = CalendarDay(year: 2021, month: 1, day: 2)
        viewModel.draft.face = .long
        #expect(viewModel.canSave)
        #expect(!viewModel.isSaved)
        await viewModel.save()

        #expect(viewModel.isSaved)
        let expected = DogDetails(
            name: "Bella",
            birthDate: CalendarDay(year: 2021, month: 1, day: 2),
            weight: 24.5,
            face: .long
        )
        #expect(repository.dogs.map(\.details) == [expected])
    }

    @Test func nothingIsSavedUntilTheBirthDateIsAnswered() async {
        let repository = FakeDogRepository()
        let viewModel = viewModel(repository, .new)
        viewModel.draft.name = "Bella"

        #expect(!viewModel.canSave)
        await viewModel.save()
        #expect(repository.dogs.isEmpty)
        #expect(!viewModel.isSaved)

        viewModel.draft.isBirthDateUnknown = true
        await viewModel.save()
        #expect(repository.dogs.count == 1)
        #expect(viewModel.isSaved)
    }

    @Test func tappingSaveTwiceSavesOnce() async {
        let repository = FakeDogRepository()
        let viewModel = viewModel(repository, .new)
        viewModel.draft.name = "Bella"
        viewModel.draft.isBirthDateUnknown = true

        repository.duringNextChange = {
            #expect(!viewModel.canSave)
            await viewModel.save()
        }
        await viewModel.save()
        await viewModel.save()

        #expect(repository.dogs.count == 1)
    }

    /// It is already 25 December in GMT, but not west of it. The scheme sets `TZ` to New York.
    @Test func aBirthDateCanBeTodayWhereTheUserIsButNotTomorrow() throws {
        let now = Date(timeIntervalSince1970: 1_798_164_000)
        let today = CalendarDay(year: 2026, month: 12, day: 24)
        try #require(
            CalendarDay(now, timeZone: .current) == today,
            "The scheme must set TZ to New York for the tests."
        )
        let viewModel = viewModel(FakeDogRepository(), .new, now: now)
        viewModel.draft.name = "Bella"

        viewModel.draft.birthDate = today
        #expect(viewModel.canSave)

        viewModel.draft.birthDate = CalendarDay(year: 2026, month: 12, day: 25)
        #expect(!viewModel.canSave)
    }

    // MARK: Edit

    @Test func anExistingDogIsLoadedAndChanged() async {
        let repository = FakeDogRepository([doris])
        let viewModel = viewModel(repository, .edit(doris.id))
        #expect(viewModel.state == .loading)

        await viewModel.load()
        #expect(viewModel.state == .editing)
        #expect(viewModel.draft == DogDraft(doris.details, locale: Self.swedish))

        viewModel.draft.name = "Dorothea"
        await viewModel.save()

        var expected = doris.details
        expected.name = "Dorothea"
        #expect(repository.dogs.map(\.details) == [expected])
        #expect(viewModel.isSaved)
    }

    @Test func loadingAgainKeepsWhatTheUserHasTyped() async {
        let viewModel = viewModel(FakeDogRepository([doris]), .edit(doris.id))
        await viewModel.load()

        viewModel.draft.name = "Dorothea"
        await viewModel.load()

        #expect(viewModel.draft.name == "Dorothea")
    }

    @Test func aDogCanBeLoadedAgainAfterAFailure() async {
        let repository = FakeDogRepository([doris])
        repository.error = .loadFailed
        let viewModel = viewModel(repository, .edit(doris.id))

        await viewModel.load()
        #expect(viewModel.state == .failed)

        repository.error = nil
        await viewModel.load()
        #expect(viewModel.state == .editing)
        #expect(viewModel.draft.name == "Doris")
    }

    @Test func aDogThatIsGoneCannotBeLoaded() async {
        let viewModel = viewModel(FakeDogRepository(), .edit(doris.id))

        await viewModel.load()

        #expect(viewModel.state == .failed)
    }

    // MARK: Failed save

    @Test func saysWhenTheStorageIsFull() async {
        let repository = FakeDogRepository([doris])
        let viewModel = viewModel(repository, .edit(doris.id))
        await viewModel.load()

        repository.error = .storageFull
        await viewModel.save()

        #expect(viewModel.message == .storageFull)
        #expect(!viewModel.isSaved)
    }

    @Test func aFailedSaveKeepsTheFormAndCanBeTriedAgain() async {
        let repository = FakeDogRepository([doris])
        let viewModel = viewModel(repository, .edit(doris.id))
        await viewModel.load()
        viewModel.draft.name = "Dorothea"

        repository.error = .saveFailed
        await viewModel.save()
        #expect(viewModel.message == .saveFailed)
        #expect(!viewModel.isSaved)
        #expect(viewModel.draft.name == "Dorothea")
        #expect(viewModel.canSave)

        repository.error = nil
        await viewModel.save()
        #expect(viewModel.isSaved)
        #expect(repository.dogs[0].details.name == "Dorothea")
    }

    // MARK: Weight

    @Test func minusAndPlusChangeTheWeight() async {
        let viewModel = viewModel(FakeDogRepository([doris]), .edit(doris.id))
        await viewModel.load()
        #expect(viewModel.draft.weight == "12,5")

        viewModel.increaseWeight()
        #expect(viewModel.draft.weight == "13")
        viewModel.decreaseWeight()
        viewModel.decreaseWeight()
        #expect(viewModel.draft.weight == "12")
    }

    @Test func minusDoesNothingWithoutAWeight() {
        let viewModel = viewModel(FakeDogRepository(), .new)

        viewModel.decreaseWeight()
        #expect(viewModel.draft.weight == "")

        viewModel.increaseWeight()
        #expect(viewModel.draft.weight == "0,5")
    }

    private static let swedish = Locale(identifier: "sv_SE")

    /// - Parameter now: 24 December 2026, if nothing else is given.
    private func viewModel(
        _ repository: FakeDogRepository,
        _ mode: DogFormMode,
        now: Date = Date(timeIntervalSince1970: 1_798_113_600)
    ) -> DogFormViewModel {
        DogFormViewModel(
            repository: repository, mode: mode, now: { now }, locale: Self.swedish)
    }
}
