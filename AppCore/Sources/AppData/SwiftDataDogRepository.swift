//
//  SwiftDataDogRepository.swift
//  AppData
//
//  Created by KiwiComp on 2026-12-24.
//

import AppDomain
import Foundation
import SwiftData

struct SwiftDataDogRepository: DogRepository {
    let database: Database
    let now: @Sendable () -> Date

    func observeDogs() async -> AsyncThrowingStream<[Dog], any Error> {
        await database.observe { context in
            try context.fetch(FetchDescriptor<DogEntity>()).map { $0.toDog() }
        }
    }

    func dog(id: UUID) async throws -> Dog? {
        try await database.read { context in
            try context.fetch(Self.descriptor(id: id)).first?.toDog()
        }
    }

    func addDog(_ details: DogDetails) async throws {
        let now = now()
        try await database.write { context in
            let entity = DogEntity(id: UUID(), createdAt: now)
            entity.update(with: details)
            entity.updatedAt = now
            context.insert(entity)
        }
    }

    func updateDog(id: UUID, details: DogDetails) async throws {
        try await change(id: id) { entity, _ in entity.update(with: details) }
    }

    func archiveDog(id: UUID) async throws {
        try await change(id: id) { entity, now in entity.archivedDate = now }
    }

    func restoreDog(id: UUID) async throws {
        try await change(id: id) { entity, _ in entity.archivedDate = nil }
    }

    private func change(
        id: UUID,
        _ body: @escaping @Sendable (DogEntity, Date) -> Void
    ) async throws {
        let now = now()
        try await database.write { context in
            guard let entity = try context.fetch(Self.descriptor(id: id)).first else {
                throw DataError.saveFailed
            }
            body(entity, now)
            entity.updatedAt = now
        }
    }

    private static func descriptor(id: UUID) -> FetchDescriptor<DogEntity> {
        FetchDescriptor(predicate: #Predicate { $0.id == id })
    }
}

extension DogEntity {
    fileprivate func update(with details: DogDetails) {
        name = details.name
        birthDate = details.birthDate?.startInGMT
        weight = details.weight
        face = details.face.rawValue
    }

    fileprivate func toDog() -> Dog {
        Dog(
            id: id,
            details: DogDetails(
                name: name,
                birthDate: birthDate.map { CalendarDay($0, timeZone: .gmt) },
                weight: weight,
                // A newer version of the app can have stored a face that this one does not have.
                face: DogFace(rawValue: face) ?? .floppy
            ),
            createdAt: createdAt,
            archivedDate: archivedDate,
            updatedAt: updatedAt
        )
    }
}
