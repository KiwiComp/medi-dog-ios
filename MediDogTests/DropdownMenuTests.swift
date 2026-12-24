//
//  DropdownMenuTests.swift
//  MediDogTests
//
//  Created by KiwiComp on 2026-12-24.
//

import SwiftUI
import Testing

@testable import MediDog

@MainActor
struct DropdownMenuTests {
    // MARK: Search

    @Test(arguments: [
        ("", ["Bella", "Sigge", "Åke"]),
        ("  ", ["Bella", "Sigge", "Åke"]),
        ("GG", ["Sigge"]),
        (" bel ", ["Bella"]),
        ("åk", ["Åke"]),
        ("Rex", []),
    ])
    func findsTitlesThatContainTheText(query: String, expected: [String]) {
        let options = ["Bella", "Sigge", "Åke"].map { DropdownOption(id: $0, title: $0) }

        #expect(options.matching(query).map(\.title) == expected)
    }

    // MARK: Height

    @Test func growsWithItsOptionsUntilItScrolls() {
        let row = AppControlSize.sm + AppSpacing.xxs

        #expect(menuHeight(options: 2) - menuHeight(options: 1) == row)
        #expect(menuHeight(options: 6) - menuHeight(options: 5) == row)
        // Six and a half rows are shown, so that it shows that there are more.
        #expect(menuHeight(options: 7) - menuHeight(options: 6) < row)
        #expect(menuHeight(options: 8) == menuHeight(options: 7))
    }

    @Test func onlyALongMenuHasASearchField() {
        let field = AppControlSize.sm + AppSpacing.sm

        #expect(menuHeight(options: 8, hasSearch: true) == menuHeight(options: 8))
        #expect(menuHeight(options: 9, hasSearch: true) == menuHeight(options: 9) + field)
    }

    private func menuHeight(options: Int, hasSearch: Bool = false) -> CGFloat {
        let menu = DropdownMenu(
            options: (0..<options).map { DropdownOption(id: $0, title: "Dog \($0)") },
            selection: 0,
            search: hasSearch ? DropdownSearch(placeholder: "Search", noResults: "None") : nil
        ) { _ in }
        return height(of: menu, width: AppWidth.xxl)
    }

    // MARK: Placement

    private let screen = CGSize(width: 390, height: 844)

    @Test func opensBelowTheButtonInLineWithItsLeadingEdge() {
        let button = CGRect(x: 40, y: 100, width: 100, height: 44)

        let placement = placement(button: button)

        #expect(placement.isBelow)
        #expect(placement.x == button.minX)
        #expect(placement.y == button.maxY + AppSpacing.sm)
    }

    @Test func alignsWithTheTrailingEdgeWhenItWouldNotFit() {
        let button = CGRect(x: 250, y: 100, width: 100, height: 44)

        #expect(placement(button: button).x == button.maxX - 240)
    }

    @Test func neverLeavesTheScreen() {
        let button = CGRect(x: 100, y: 100, width: 100, height: 44)

        #expect(placement(menuWidth: 350, button: button).x == AppSpacing.lg)
    }

    @Test func opensAboveWhenThereIsMoreSpaceThere() {
        let button = CGRect(x: 40, y: 700, width: 100, height: 44)

        let placement = placement(button: button)

        #expect(!placement.isBelow)
        #expect(placement.y == button.minY - AppSpacing.sm)
    }

    @Test func staysBelowWhenThereIsEvenLessSpaceAbove() {
        let button = CGRect(x: 40, y: 100, width: 100, height: 44)

        let placement = placement(menuHeight: 2000, button: button)

        #expect(placement.isBelow)
        #expect(placement.y + placement.maxHeight == screen.height - AppSpacing.sm)
    }

    private func placement(
        menuWidth: CGFloat = 240,
        menuHeight: CGFloat = 300,
        button: CGRect
    ) -> DropdownMenuPlacement {
        DropdownMenuPlacement(
            menu: CGSize(width: menuWidth, height: menuHeight), button: button, container: screen)
    }
}
