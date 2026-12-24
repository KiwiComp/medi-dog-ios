//
//  DogText.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import AppDomain
import Foundation

extension DogAge {
    var text: String {
        switch self {
        case .underAMonth: String(localized: "common.age.under_a_month")
        case .months(let months): String(localized: "common.age.months \(months)")
        case .years(let years): String(localized: "common.age.years \(years)")
        }
    }
}

extension CalendarDay {
    /// The day with a short month and a year, such as "14 May 2020".
    var text: String { text(.dateTime.day().month(.abbreviated).year()) }

    /// Only the name of the month, such as "May".
    var monthName: String { text(.dateTime.month(.wide)) }

    private func text(_ format: Date.FormatStyle) -> String {
        var format = format
        // The day starts in GMT, so in another time zone it could be the day before.
        format.timeZone = .gmt
        format.calendar = Calendar(identifier: .gregorian)
        return startInGMT.formatted(format)
    }
}
