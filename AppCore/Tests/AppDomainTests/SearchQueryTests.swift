//
//  SearchQueryTests.swift
//  AppDomainTests
//
//  Created by KiwiComp on 2026-12-25.
//

import AppDomain
import Foundation
import Testing

struct SearchQueryTests {
    @Test(arguments: [
        ("", ["Bella", "Sigge", "Åke"]),
        ("  ", ["Bella", "Sigge", "Åke"]),
        ("GG", ["Sigge"]),
        (" bel ", ["Bella"]),
        ("åk", ["Åke"]),
        ("ak", ["Åke"]),
        ("Rex", []),
    ])
    func findsTitlesThatContainTheText(text: String, expected: [String]) {
        let query = SearchQuery(text, locale: Locale(identifier: "sv_SE"))

        #expect(["Bella", "Sigge", "Åke"].filter(query.matches) == expected)
    }

    /// In Turkish, I is the capital letter of ı and not of i.
    @Test(arguments: [("en_US", true), ("tr_TR", false)])
    func followsTheLanguageWhenItIgnoresCase(locale: String, expected: Bool) {
        let query = SearchQuery("IRIS", locale: Locale(identifier: locale))

        #expect(query.matches("iris") == expected)
    }
}
