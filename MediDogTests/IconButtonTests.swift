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
    @Test(arguments: [DynamicTypeSize.large, .accessibility5], IconButton.Style.allCases)
    func isAlwaysTheSameSize(textSize: DynamicTypeSize, style: IconButton.Style) {
        let button = IconButton(icon: .pencil, label: "Edit", style: style) {}
        let side = side(of: style)

        #expect(size(of: button, textSize: textSize) == CGSize(width: side, height: side))
    }

    @Test(arguments: IconButton.Style.allCases, ColorScheme.allCases)
    func disabledIconFades(style: IconButton.Style, colorScheme: ColorScheme) throws {
        let button = IconButton(icon: .pencil, label: "Edit", style: style) {}
        let start = (side(of: style) - 20) / 2
        let icon = CGRect(x: start, y: start, width: 20, height: 20)

        let enabled = try RenderedView(button, colorScheme: colorScheme).contrast(in: icon)
        let disabled = try RenderedView(button.disabled(true), colorScheme: colorScheme)
            .contrast(in: icon)

        #expect(disabled > 0)
        #expect(disabled < enabled / 2)
    }

    private func side(of style: IconButton.Style) -> CGFloat { style == .square ? 64 : 44 }
}
