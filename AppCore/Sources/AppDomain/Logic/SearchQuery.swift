//
//  SearchQuery.swift
//  AppDomain
//
//  Created by KiwiComp on 2026-12-25.
//

import Foundation

/// What the user has typed to find something by its title.
public struct SearchQuery {
    private let text: String
    private let locale: Locale

    public init(_ text: String, locale: Locale) {
        self.text = text.trimmingCharacters(in: .whitespacesAndNewlines)
        self.locale = locale
    }

    /// Whether the title contains the text, whatever case and accents it has. Every title matches
    /// when there is no text.
    public func matches(_ title: String) -> Bool {
        guard !text.isEmpty else { return true }
        let options: String.CompareOptions = [.caseInsensitive, .diacriticInsensitive]
        return title.range(of: text, options: options, locale: locale) != nil
    }
}
