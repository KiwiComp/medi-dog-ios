//
//  DecimalText.swift
//  AppDomain
//
//  Created by KiwiComp on 2026-12-24.
//

import Foundation

/// A number that the user has typed, with at most two decimals.
struct DecimalText {
    /// The number that the text starts with, even if the rest is wrong.
    let number: Decimal?
    /// The number, or `nil` if there is something else in the text too.
    let wholeNumber: Decimal?
    let isEmpty: Bool

    /// - Parameter text: Can have the digits of any language, and a comma, a period or an Arabic
    ///   decimal separator before the decimals. The decimals can be missing, as in "125,".
    init(_ text: String) {
        let text = Self.withLatinDigits(text.trimmingCharacters(in: .whitespacesAndNewlines))
        let match = text.prefixMatch(of: /[0-9]+(\.[0-9]{0,2})?/)?.output.0

        number = match.flatMap {
            Decimal(string: String($0), locale: Locale(identifier: "en_US_POSIX"))
        }
        wholeNumber = match?.count == text.count ? number : nil
        isEmpty = text.isEmpty
    }

    /// The text without what can never be part of a number, such as letters and minus signs, so
    /// that everything left can be read as a number or is a mistake the user can see.
    ///
    /// Spaces are removed too, so that a space typed between the thousands does not stay in the text.
    static func filtered(_ text: String) -> String {
        var result = ""
        result.unicodeScalars.append(
            contentsOf: text.unicodeScalars.filter { scalar in
                scalar.properties.numericType == .decimal
                    || ",.٫".unicodeScalars.contains(scalar)
            }
        )
        return result
    }

    /// The same text with the digits 0 to 9 and a period, such as "12.5" for "١٢٫٥".
    private static func withLatinDigits(_ text: String) -> String {
        text.unicodeScalars.reduce(into: "") { result, scalar in
            let properties = scalar.properties
            if properties.numericType == .decimal, let digit = properties.numericValue {
                result += String(Int(digit))
            } else if scalar == "," || scalar == "٫" {
                result += "."
            } else {
                result.unicodeScalars.append(scalar)
            }
        }
    }
}
