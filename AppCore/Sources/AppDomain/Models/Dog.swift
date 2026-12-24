//
//  Dog.swift
//  AppDomain
//
//  Created by KiwiComp on 2026-12-24.
//

import Foundation

public struct Dog: Identifiable, Equatable, Sendable {
    public let id: UUID
    public var details: DogDetails
    /// When the dog was added. The dogs are shown in this order.
    public var createdAt: Date
    /// `nil` for an active dog.
    public var archivedDate: Date?
    public var updatedAt: Date

    public var isArchived: Bool { archivedDate != nil }

    public init(
        id: UUID = UUID(),
        details: DogDetails,
        createdAt: Date,
        archivedDate: Date? = nil,
        updatedAt: Date
    ) {
        self.id = id
        self.details = details
        self.createdAt = createdAt
        self.archivedDate = archivedDate
        self.updatedAt = updatedAt
    }
}

/// What the user fills in about a dog.
public struct DogDetails: Equatable, Sendable {
    public var name: String
    /// `nil` when the user does not know it.
    public var birthDate: CalendarDay?
    /// In kilograms.
    public var weight: Decimal?
    public var face: DogFace

    public init(
        name: String,
        birthDate: CalendarDay? = nil,
        weight: Decimal? = nil,
        face: DogFace = .floppy
    ) {
        self.name = name
        self.birthDate = birthDate
        self.weight = weight
        self.face = face
    }
}
