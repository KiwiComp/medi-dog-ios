//
//  CalendarMonth.swift
//  AppDomain
//
//  Created by KiwiComp on 2026-12-24.
//

/// A month in a certain year, in the Gregorian calendar.
public struct CalendarMonth: Hashable, Sendable {
    public let year: Int
    /// 1 to 12.
    public let month: Int

    /// The month that a day is in.
    public init(_ day: CalendarDay) {
        year = day.year
        month = day.month
    }

    public var firstDay: CalendarDay { CalendarDay(year: year, month: month, day: 1) }

    /// The month a number of months ahead, or back if it is negative.
    public func moved(by months: Int) -> CalendarMonth {
        let index = year * 12 + month - 1 + months
        return CalendarMonth(CalendarDay(year: index / 12, month: index % 12 + 1, day: 1))
    }
}

extension CalendarMonth: Comparable {
    public static func < (lhs: CalendarMonth, rhs: CalendarMonth) -> Bool {
        (lhs.year, lhs.month) < (rhs.year, rhs.month)
    }
}
