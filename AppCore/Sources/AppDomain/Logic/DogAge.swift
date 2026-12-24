//
//  DogAge.swift
//  AppDomain
//
//  Created by KiwiComp on 2026-12-24.
//

/// How old a dog is, as precisely as it is shown.
public enum DogAge: Equatable, Sendable {
    case underAMonth
    /// 1 to 11.
    case months(Int)
    case years(Int)

    /// `nil` when the birth date is in the future.
    public init?(birthDate: CalendarDay, today: CalendarDay) {
        guard birthDate <= today else { return nil }
        var months = (today.year - birthDate.year) * 12 + today.month - birthDate.month
        // The last month is not over until the day of the birth date.
        if today.day < birthDate.day { months -= 1 }

        switch months {
        case ..<1: self = .underAMonth
        case ..<12: self = .months(months)
        default: self = .years(months / 12)
        }
    }
}
