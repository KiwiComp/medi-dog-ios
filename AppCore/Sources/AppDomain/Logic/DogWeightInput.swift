//
//  DogWeightInput.swift
//  AppDomain
//
//  Created by KiwiComp on 2026-12-24.
//

import Foundation

/// What the user has typed as a dog's weight in kilograms.
public struct DogWeightInput: Equatable, Sendable {
    /// `nil` when nothing is typed, since the weight is optional, and when there is an error.
    public let weight: Decimal?
    /// The text is not a number, has more than two decimals or is outside the limits.
    public let isError: Bool
    /// The number that the text starts with, even if the rest is wrong. Minus and plus change it.
    private let number: Decimal?

    private static let maximum: Decimal = 150
    /// How much minus and plus change the weight. Also the lowest weight they give.
    private static let step: Decimal = 0.5

    /// - Parameter text: Can have the digits of any language, and a comma, a period or an Arabic
    ///   decimal separator before the decimals. The decimals can be missing, as in "12,".
    public init(text: String) {
        let text = DecimalText(text)
        number = text.number
        weight = text.wholeNumber.flatMap { $0 > 0 && $0 <= Self.maximum ? $0 : nil }
        isError = !text.isEmpty && weight == nil
    }

    /// The weight after minus, or `nil` when it cannot be lower.
    public var decreased: Decimal? {
        guard let number, number > Self.step else { return nil }
        return min(max(number - Self.step, Self.step), Self.maximum)
    }

    /// The weight after plus, or `nil` when it cannot be higher.
    public var increased: Decimal? {
        let number = number ?? 0
        return number < Self.maximum ? min(number + Self.step, Self.maximum) : nil
    }

    /// The text without what can never be part of a weight, such as letters and spaces. Use it when
    /// the text changes.
    public static func filtered(_ text: String) -> String {
        DecimalText.filtered(text)
    }

    /// A weight the way the user would type it, without a unit.
    public static func text(for weight: Decimal, locale: Locale) -> String {
        weight.formatted(
            .number.grouping(.never).precision(.fractionLength(0...2)).locale(locale)
        )
    }
}
