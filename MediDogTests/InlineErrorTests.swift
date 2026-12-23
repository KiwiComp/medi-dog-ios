//
//  InlineErrorTests.swift
//  MediDogTests
//
//  Created by KiwiComp on 2026-12-23.
//

import SwiftUI
import Testing

@testable import MediDog

@MainActor
struct InlineErrorTests {
    @Test(arguments: [DynamicTypeSize.large, .accessibility3])
    func emptyRowTakesTheSpaceOfOneLine(textSize: DynamicTypeSize) {
        let empty = height(of: InlineError(message: nil), textSize: textSize)

        #expect(empty > 0)
        #expect(height(of: InlineError(message: "Required"), textSize: textSize) == empty)
    }

    @Test func longMessageWraps() {
        let oneLine = height(of: InlineError(message: "Required"))
        let message = String(repeating: "Enter an amount above zero. ", count: 4)

        #expect(height(of: InlineError(message: message)) > oneLine)
    }
}
