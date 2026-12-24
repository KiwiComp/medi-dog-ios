//
//  DogDraft.swift
//  AppDomain
//
//  Created by KiwiComp on 2026-12-24.
//

import Foundation

/// A dog while the user is filling in or changing it.
public struct DogDraft: Equatable, Sendable {
    public enum BirthDateStatus: Equatable, Sendable {
        /// The user has not answered yet. No date is suggested, so that a wrong one is not saved.
        case missing
        case unknown
        case inTheFuture
        case known(DogAge)
    }

    public var name = ""
    /// The weight as it is typed.
    public var weight = ""
    /// `nil` until the user has chosen one. Kept when it is marked as unknown, in case the user
    /// changes their mind.
    public var birthDate: CalendarDay?
    public var isBirthDateUnknown = false
    public var face = DogFace.floppy

    public init() {}

    public init(_ details: DogDetails, locale: Locale) {
        name = details.name
        weight = details.weight.map { DogWeightInput.text(for: $0, locale: locale) } ?? ""
        birthDate = details.birthDate
        isBirthDateUnknown = details.birthDate == nil
        face = details.face
    }

    public var weightInput: DogWeightInput { DogWeightInput(text: weight) }

    public func birthDateStatus(today: CalendarDay) -> BirthDateStatus {
        if isBirthDateUnknown { return .unknown }
        guard let birthDate else { return .missing }
        guard let age = DogAge(birthDate: birthDate, today: today) else { return .inTheFuture }
        return .known(age)
    }

    /// What to save, or `nil` when something is missing or wrong.
    public func details(today: CalendarDay) -> DogDetails? {
        let name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty, !weightInput.isError else { return nil }
        switch birthDateStatus(today: today) {
        case .missing, .inTheFuture: return nil
        case .unknown, .known: break
        }
        return DogDetails(
            name: name,
            birthDate: isBirthDateUnknown ? nil : birthDate,
            weight: weightInput.weight,
            face: face
        )
    }
}
