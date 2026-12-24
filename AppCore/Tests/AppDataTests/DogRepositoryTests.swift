//
//  DogRepositoryTests.swift
//  AppDataTests
//
//  Created by KiwiComp on 2026-12-24.
//

import AppDomain
import Foundation
import OSLog
import SwiftData
import Testing

@testable import AppData

// The time limit makes a test fail instead of waiting forever if no update arrives.
@Suite(.timeLimit(.minutes(1)))
struct DogRepositoryTests {
    private static let details = DogDetails(
        name: "Bella",
        birthDate: CalendarDay(year: 2020, month: 5, day: 14),
        weight: Decimal(string: "24.5"),
        face: .curly
    )

    private let clock = TestClock()
    private let repository: any DogRepository

    init() throws {
        let clock = clock
        repository = try DataLayer(
            configuration: ModelConfiguration(isStoredInMemoryOnly: true),
            now: { clock.now }
        ).dogRepository
    }

    @Test func addedDogReachesAnActiveObservation() async throws {
        var updates = await repository.observeDogs().makeAsyncIterator()
        #expect(try await updates.next() == [])

        try await repository.addDog(Self.details)

        let dogs = try #require(try await updates.next())
        #expect(dogs.map(\.details) == [Self.details])
        #expect(dogs.first?.createdAt == clock.now)
        #expect(dogs.first?.updatedAt == clock.now)
        #expect(dogs.first?.isArchived == false)
    }

    @Test func dogWithOnlyANameIsStored() async throws {
        try await repository.addDog(DogDetails(name: "Sigge"))

        #expect(try await dogs().map(\.details) == [DogDetails(name: "Sigge")])
    }

    @Test func updatedDogReachesAnActiveObservation() async throws {
        let dog = try await addDog()
        var updates = await repository.observeDogs().makeAsyncIterator()
        #expect(try await updates.next() == [dog])

        let added = clock.now
        clock.advance()
        let changed = DogDetails(name: "Bella B", face: .long)
        try await repository.updateDog(id: dog.id, details: changed)

        let updated = try #require(try await updates.next()?.first)
        #expect(updated.id == dog.id)
        #expect(updated.details == changed)
        #expect(updated.createdAt == added)
        #expect(updated.updatedAt == clock.now)
    }

    @Test func archivedDogKeepsItsDetailsAndCanBeRestored() async throws {
        let dog = try await addDog()
        var updates = await repository.observeDogs().makeAsyncIterator()
        #expect(try await updates.next()?.first?.archivedDate == nil)

        clock.advance()
        try await repository.archiveDog(id: dog.id)

        let archived = try #require(try await updates.next()?.first)
        #expect(archived.archivedDate == clock.now)
        #expect(archived.updatedAt == clock.now)
        #expect(archived.details == dog.details)

        clock.advance()
        try await repository.restoreDog(id: dog.id)

        let restored = try #require(try await updates.next()?.first)
        #expect(restored.archivedDate == nil)
        #expect(restored.updatedAt == clock.now)
        #expect(restored.details == dog.details)
    }

    @Test func changeOnlyAffectsTheChosenDog() async throws {
        let bella = try await addDog()
        try await repository.addDog(DogDetails(name: "Sigge"))
        let sigge = try #require(try await dogs().first { $0.id != bella.id })

        try await repository.archiveDog(id: bella.id)

        #expect(try await repository.dog(id: bella.id)?.isArchived == true)
        #expect(try await repository.dog(id: sigge.id) == sigge)
    }

    @Test func changingAnUnknownDogFailsAndChangesNothing() async throws {
        let dog = try await addDog()

        await #expect(throws: DataError.saveFailed) {
            try await repository.updateDog(id: UUID(), details: DogDetails(name: "Other"))
        }

        #expect(try await dogs() == [dog])
        #expect(try await repository.dog(id: UUID()) == nil)
    }

    private func addDog() async throws -> Dog {
        try await repository.addDog(Self.details)
        return try #require(try await dogs().first)
    }

    private func dogs() async throws -> [Dog] {
        var updates = await repository.observeDogs().makeAsyncIterator()
        return try #require(try await updates.next())
    }
}

/// A time that only changes when the test says so.
private final class TestClock: Sendable {
    private let time = OSAllocatedUnfairLock(
        initialState: Date(timeIntervalSinceReferenceDate: 820_000_000)
    )

    var now: Date { time.withLock { $0 } }

    func advance() {
        time.withLock { $0 += 60 }
    }
}
