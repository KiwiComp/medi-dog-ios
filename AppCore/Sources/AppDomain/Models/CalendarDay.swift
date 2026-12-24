//
//  CalendarDay.swift
//  AppDomain
//
//  Created by KiwiComp on 2026-12-24.
//

import Foundation

/// A day without a time, such as a birth date. It is the same day in every time zone.
///
/// Always in the Gregorian calendar, whatever calendar the device uses.
public struct CalendarDay: Hashable, Sendable {
    public let year: Int
    /// 1 to 12.
    public let month: Int
    /// 1 to the number of days in the month.
    public let day: Int

    /// A part outside its range gets the nearest value it can have, so 31 February becomes the last
    /// day of February.
    public init(year: Int, month: Int, day: Int) {
        self.year = year
        self.month = min(max(month, 1), 12)
        self.day = min(max(day, 1), Self.numberOfDays(inMonth: self.month, year: year))
    }

    /// The day it is at the given moment in the given time zone.
    public init(_ date: Date, timeZone: TimeZone) {
        let parts = Self.calendar(timeZone).dateComponents([.year, .month, .day], from: date)
        self.init(year: parts.year ?? 1, month: parts.month ?? 1, day: parts.day ?? 1)
    }

    /// The moment the day starts in GMT. Read and format it in GMT too, or it can become another
    /// day.
    public var startInGMT: Date {
        let parts = DateComponents(year: year, month: month, day: day)
        // Every part is within its range, so there is always a date.
        return Self.calendar(.gmt).date(from: parts) ?? .distantPast
    }

    /// The day a number of days ahead, or back if it is negative.
    public func moved(by days: Int) -> CalendarDay {
        let date = Self.calendar(.gmt).date(byAdding: .day, value: days, to: startInGMT)
        // There is always a date, since every day in this calendar has a day after it.
        return date.map { CalendarDay($0, timeZone: .gmt) } ?? self
    }

    /// - Parameter month: 1 to 12.
    public static func numberOfDays(inMonth month: Int, year: Int) -> Int {
        switch month {
        case 2:
            let isLeapYear = year.isMultiple(of: 4) && !year.isMultiple(of: 100)
            return isLeapYear || year.isMultiple(of: 400) ? 29 : 28
        case 4, 6, 9, 11:
            return 30
        default:
            return 31
        }
    }

    private static func calendar(_ timeZone: TimeZone) -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        return calendar
    }
}

extension CalendarDay: Comparable {
    public static func < (lhs: CalendarDay, rhs: CalendarDay) -> Bool {
        (lhs.year, lhs.month, lhs.day) < (rhs.year, rhs.month, rhs.day)
    }
}
