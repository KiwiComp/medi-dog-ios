//
//  IconButtonTests.swift
//  MediDogTests
//
//  Created by KiwiComp on 2026-12-24.
//

import SwiftUI
import Testing

@testable import MediDog

@MainActor
struct IconButtonTests {
    @Test(arguments: [DynamicTypeSize.large, .accessibility5], [true, false])
    func isAlwaysTheSameSize(textSize: DynamicTypeSize, hasSurface: Bool) {
        let button = IconButton(icon: .pencil, label: "Edit", hasSurface: hasSurface) {}

        #expect(size(of: button, textSize: textSize) == CGSize(width: 44, height: 44))
    }

    @Test(arguments: [true, false], ColorScheme.allCases)
    func disabledIconFades(hasSurface: Bool, colorScheme: ColorScheme) throws {
        let button = IconButton(icon: .pencil, label: "Edit", hasSurface: hasSurface) {}
        let icon = CGRect(x: 12, y: 12, width: 20, height: 20)

        let enabled = try RenderedView(button, colorScheme: colorScheme).contrast(in: icon)
        let disabled = try RenderedView(button.disabled(true), colorScheme: colorScheme)
            .contrast(in: icon)

        #expect(disabled > 0)
        #expect(disabled < enabled / 2)
    }
}
