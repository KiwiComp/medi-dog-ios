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

    func observeExpenses() async -> AsyncThrowingStream<[Expense], any Error> {
        await database.observe { context in
            var descriptor = FetchDescriptor<ExpenseEntity>()
            descriptor.relationshipKeyPathsForPrefetching = [\.dogs]
            return try context.fetch(descriptor).compactMap { $0.toExpense() }
        }
    }

    func expense(id: UUID) async throws -> Expense? {
        try await database.read { context in
            try context.fetch(Self.descriptor(id: id)).first?.toExpense()
        }
    }

    func addExpense(_ details: ExpenseDetails) async throws {
        let now = now()
        try await database.write { context in
            let dogs = try Self.dogs(ids: details.dogIDs, in: context)
            let entity = ExpenseEntity(id: UUID(), createdAt: now)
            context.insert(entity)
            entity.update(with: details, dogs: dogs)
            entity.updatedAt = now
        }
    }

    func updateExpense(id: UUID, details: ExpenseDetails) async throws {
        let now = now()
        try await database.write { context in
            guard let entity = try context.fetch(Self.descriptor(id: id)).first else {
                throw DataError.saveFailed
            }
            entity.update(with: details, dogs: try Self.dogs(ids: details.dogIDs, in: context))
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
    fileprivate func toExpense() -> Expense? {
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
            createdAt: createdAt,
            updatedAt: updatedAt
        )
    }
}
