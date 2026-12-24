//
//  FakeDogRepository.swift
//  MediDogTests
//
//  Created by KiwiComp on 2026-12-24.
//

import AppDomain
import Foundation

/// Keeps dogs in memory. An observation gives the dogs, and then `laterDogs`, and ends, so that a
/// test can wait for it. Observe again to get the changes.
@MainActor
final class FakeDogRepository: DogRepository {
    var dogs: [Dog]
    /// The updates that the same observation gives after `dogs`.
    var laterDogs: [[Dog]] = []
    /// Makes every call throw.
    var error: DataError?
    /// Runs once, in the middle of the next change.
    var duringNextChange: (() async -> Void)?
    private(set) var numberOfChanges = 0

    init(_ dogs: [Dog] = []) {
        self.dogs = dogs
    }

    @MainActor func observeDogs() async -> AsyncThrowingStream<[Dog], any Error> {
        AsyncThrowingStream { continuation in
            if let error {
                continuation.finish(throwing: error)
            } else {
                for dogs in [dogs] + laterDogs { continuation.yield(dogs) }
                continuation.finish()
            }
        }
    }

    @MainActor func dog(id: UUID) async throws -> Dog? {
        if let error { throw error }
        return dogs.first { $0.id == id }
    }

    @MainActor func addDog(_ details: DogDetails) async throws {
        try await change {
            dogs.append(.example(details.name, details: details, order: dogs.count))
        }
    }

    @MainActor func updateDog(id: UUID, details: DogDetails) async throws {
        try await change(id) { $0.details = details }
    }

    @MainActor func archiveDog(id: UUID) async throws {
        try await change(id) { $0.archivedDate = .distantPast }
    }

    @MainActor func restoreDog(id: UUID) async throws {
        try await change(id) { $0.archivedDate = nil }
    }

    private func change(_ id: UUID, _ update: (inout Dog) -> Void) async throws {
        try await change {
            guard let index = dogs.firstIndex(where: { $0.id == id }) else {
                throw DataError.saveFailed
            }
            update(&dogs[index])
        }
    }

    private func change(_ update: () throws -> Void) async throws {
        let duringChange = duringNextChange
        duringNextChange = nil
        await duringChange?()
        if let error { throw error }
        numberOfChanges += 1
        try update()
    }
}

extension Dog {
    /// - Parameter order: Dogs are shown from the lowest to the highest.
    static func example(
        _ name: String,
        details: DogDetails? = nil,
        order: Int = 0,
        isArchived: Bool = false
    ) -> Dog {
        Dog(
            details: details ?? DogDetails(name: name),
            createdAt: Date(timeIntervalSince1970: Double(order)),
            archivedDate: isArchived ? .distantPast : nil,
            updatedAt: .distantPast
        )
    }
}
