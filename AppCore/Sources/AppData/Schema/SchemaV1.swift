//
//  SchemaV1.swift
//  AppData
//
//  Created by KiwiComp on 2026-12-24.
//

import Foundation
import SwiftData

typealias DogEntity = SchemaV1.DogEntity
typealias ExpenseEntity = SchemaV1.ExpenseEntity

enum SchemaV1: VersionedSchema {
    static let versionIdentifier = Schema.Version(1, 0, 0)

    static var models: [any PersistentModel.Type] { [DogEntity.self, ExpenseEntity.self] }
}

extension SchemaV1 {
    @Model
    final class DogEntity {
        var id: UUID = UUID()
        var name: String = ""
        /// The start of the day in GMT, so that the day is the same in every time zone.
        var birthDate: Date?
        /// In kilograms.
        var weight: Decimal?
        /// The raw value of a `DogFace`.
        var face: String = "floppy"
        var createdAt: Date = Date.distantPast
        var archivedDate: Date?
        var updatedAt: Date = Date.distantPast
        @Relationship(inverse: \ExpenseEntity.dogs) var expenses: [ExpenseEntity]?

        init(id: UUID, createdAt: Date) {
            self.id = id
            self.createdAt = createdAt
        }
    }

    @Model
    final class ExpenseEntity {
        var id: UUID = UUID()
        /// In Swedish kronor.
        var amount: Decimal = Decimal.zero
        /// The raw value of an `ExpenseCategory`.
        var category: String = "other"
        /// The start of the day in GMT, so that the day is the same in every time zone.
        var date: Date = Date.distantPast
        var note: String = ""
        /// The photo of the receipt as a JPEG. Stored in a file of its own.
        @Attribute(.externalStorage) var receiptPhoto: Data?
        var createdAt: Date = Date.distantPast
        var updatedAt: Date = Date.distantPast
        /// The dogs that share the expense.
        var dogs: [DogEntity]?

        init(id: UUID, createdAt: Date) {
            self.id = id
            self.createdAt = createdAt
        }
    }
}
