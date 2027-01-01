//
//  MoneyInput.swift
//  AppDomain
//
//  Created by KiwiComp on 2026-12-24.
//

import Foundation

/// What the user has typed as an amount in Swedish kronor.
public struct MoneyInput: Equatable, Sendable {
    /// `nil` when nothing is typed and when there is an error.
    public let amount: Decimal?
    /// The text is not a number, has more than two decimals or is outside the limits.
    public let isError: Bool

    private static let maximum = Decimal(999_999_999) / 100

    /// - Parameter text: As in `DogWeightInput`, and with spaces between the thousands.
    public init(text: String) {
        let text = DecimalText(text.filter { !$0.isWhitespace })
        amount = text.wholeNumber.flatMap { $0 > 0 && $0 <= Self.maximum ? $0 : nil }
        isError = !text.isEmpty && amount == nil
    }

    /// The text without what can never be part of an amount, such as letters and spaces. Use it when
    /// the text changes.
    public static func filtered(_ text: String) -> String {
        DecimalText.filtered(text)
    }

    /// An amount the way the user would type it, without a currency.
    public static func text(for amount: Decimal, locale: Locale) -> String {
        amount.formatted(.number.grouping(.never).precision(.fractionLength(2)).locale(locale))
    }
}
