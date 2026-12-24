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

    /// The day without a year, such as "14 May".
    var dayAndMonth: String { text(.dateTime.day().month(.abbreviated)) }

    /// The day with its weekday, such as "Thu 14 May". The year is added if it is not this year.
    func weekdayText(today: CalendarDay) -> String {
        let format = Date.FormatStyle.dateTime.weekday(.abbreviated).day().month(.abbreviated)
        return text(year == today.year ? format : format.year())
    }

    /// Only the name of the month, such as "May".
    var monthName: String { text(.dateTime.month(.wide)) }

    private func text(_ format: Date.FormatStyle) -> String {
        var format = format
        // The day starts in GMT, so in another time zone it could be the day before.
        format.timeZone = .gmt
        format.calendar = Calendar(identifier: .gregorian)
        // Some languages add a period to a short name, such as "dec." in Swedish.
        return startInGMT.formatted(format).replacing(".", with: "")
    }
}

extension CalendarMonth {
    /// Only the name, as it is written in a sentence.
    var name: String { firstDay.monthName }

    /// The name on its own. Some languages write it in lowercase in a sentence.
    var title: String { name.prefix(1).localizedUppercase + name.dropFirst() }
}

extension DropdownOption {
    /// A dog to choose, with a note if it is archived.
    init(_ dog: Dog, id: ID) {
        self.init(
            id: id,
            title: dog.details.name,
            note: dog.isArchived ? String(localized: "common.dog.archived") : nil
        )
    }
}

extension DropdownSearch {
    static var dogs: DropdownSearch {
        DropdownSearch(
            placeholder: String(localized: "common.dog.search"),
            noResults: String(localized: "common.dog.search.no_results")
        )
    }
}
