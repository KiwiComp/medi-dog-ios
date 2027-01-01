//
//  SwiftDataExpenseRepository.swift
//  AppData
//
//  Created by KiwiComp on 2026-12-24.
//

import AppDomain
import Foundation
import SwiftData

struct SwiftDataExpenseRepository: ExpenseRepository {
    let database: Database
    let now: @Sendable () -> Date
    /// Throws when there is no room for this many bytes.
    let requireSpace: @Sendable (Int) throws -> Void

    func observeExpenses() async -> AsyncThrowingStream<[Expense], any Error> {
        await database.observe { context in
            var descriptor = FetchDescriptor<ExpenseEntity>()
            descriptor.relationshipKeyPathsForPrefetching = [\.dogs]
            // Asks the store instead of the entities, so that no photo is loaded for the list.
            let idsWithReceipt = Set(
                try context.fetchIdentifiers(
                    FetchDescriptor<ExpenseEntity>(predicate: #Predicate { $0.receiptPhoto != nil })
                )
            )
            return try context.fetch(descriptor).compactMap {
                $0.toExpense(hasReceipt: idsWithReceipt.contains($0.persistentModelID))
            }
        }
    }

    func expense(id: UUID) async throws -> Expense? {
        try await database.read { context in
            let entity = try context.fetch(Self.descriptor(id: id)).first
            return entity?.toExpense(hasReceipt: entity?.receiptPhoto != nil)
        }
    }

    func receiptPhoto(expenseID: UUID) async throws -> Data? {
        try await database.read { context in
            try context.fetch(Self.descriptor(id: expenseID)).first?.receiptPhoto
        }
    }

    func addExpense(_ details: ExpenseDetails, receipt: Data?) async throws {
        let now = now()
        try await database.write { context in
            let dogs = try Self.dogs(ids: details.dogIDs, in: context)
            if let receipt { try requireSpace(for: receipt) }
            let entity = ExpenseEntity(id: UUID(), createdAt: now)
            context.insert(entity)
            entity.update(with: details, dogs: dogs)
            entity.receiptPhoto = receipt
            entity.updatedAt = now
        }
    }

    func updateExpense(id: UUID, details: ExpenseDetails, receipt: ReceiptChange) async throws {
        let now = now()
        try await database.write { context in
            guard let entity = try context.fetch(Self.descriptor(id: id)).first else {
                throw DataError.saveFailed
            }
            let dogs = try Self.dogs(ids: details.dogIDs, in: context)
            if case .replace(let photo) = receipt { try requireSpace(for: photo) }
            entity.update(with: details, dogs: dogs)
            switch receipt {
            case .keep: break
            case .remove: entity.receiptPhoto = nil
            case .replace(let photo): entity.receiptPhoto = photo
            }
            entity.updatedAt = now
        }
    }

    func deleteExpense(id: UUID) async throws {
        try await database.write { context in
            for entity in try context.fetch(Self.descriptor(id: id)) {
                context.delete(entity)
            }
        }
    }

    /// Call it before a photo is saved. Core Data writes the photo to a file, and when there is no
    /// room for it, it closes the app instead of throwing an error.
    private func requireSpace(for photo: Data) throws {
        // Core Data can need two copies of the photo for a while, and the database grows too.
        try requireSpace(2 * photo.count + 1_000_000)
    }

    private static func descriptor(id: UUID) -> FetchDescriptor<ExpenseEntity> {
        FetchDescriptor(predicate: #Predicate { $0.id == id })
    }

    /// Every expense belongs to a dog, so nothing is saved without one or if one of them is gone.
    private static func dogs(ids: Set<UUID>, in context: ModelContext) throws -> [DogEntity] {
        let ids = Array(ids)
        let descriptor = FetchDescriptor<DogEntity>(predicate: #Predicate { ids.contains($0.id) })
        let dogs = try context.fetch(descriptor)
        guard !dogs.isEmpty, dogs.count == ids.count else { throw DataError.saveFailed }
        return dogs
    }
}

extension ExpenseEntity {
    fileprivate func update(with details: ExpenseDetails, dogs: [DogEntity]) {
        amount = details.amount
        category = details.category.rawValue
        date = details.date.startInGMT
        note = details.note
        self.dogs = dogs
    }

    /// `nil` when the dogs are missing. It can only be so with iCloud sync, until one of them arrives.
    fileprivate func toExpense(hasReceipt: Bool) -> Expense? {
        guard let dogs, !dogs.isEmpty else { return nil }
        return Expense(
            id: id,
            details: ExpenseDetails(
                amount: amount,
                // A newer version of the app can have stored a category that this one does not have.
                category: ExpenseCategory(rawValue: category) ?? .other,
                dogIDs: Set(dogs.map(\.id)),
                date: CalendarDay(date, timeZone: .gmt),
                note: note
            ),
            hasReceipt: hasReceipt,
            createdAt: createdAt,
            updatedAt: updatedAt
        )
    }
}
