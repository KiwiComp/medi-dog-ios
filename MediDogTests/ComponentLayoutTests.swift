//
//  ComponentLayoutTests.swift
//  MediDogTests
//
//  Created by KiwiComp on 2026-12-24.
//

import SwiftUI
import Testing

@testable import MediDog

/// Sizes that other parts of the layout depend on.
@MainActor
struct ComponentLayoutTests {
    @Test func aTopCardIsAsTallWithoutAPicker() {
        let withPicker = TopCard(title: "Dogs") {
            DropdownField(
                title: "Switch dog",
                options: [DropdownOption(id: 0, title: "Bella")],
                selection: 0
            ) { _ in }
        } content: {
            EmptyView()
        }

        #expect(height(of: TopCard(title: "Dogs")) == height(of: withPicker))
    }

    @Test func anInfoBarKeepsItsHeightWhenItsButtonsChange() {
        let icons = InfoBar(label: "Born", value: "14 May 2020") {
            IconButton(icon: .pencil, label: "Edit") {}
            IconButton(icon: .archive, label: "Archive") {}
        }
        let restore = InfoBar(label: "Born", value: "Unknown") {
            AppButton(title: "Restore", size: .small) {}
        }

        #expect(height(of: icons) == height(of: restore))
        #expect(height(of: icons) >= AppControlSize.lg)
    }

    @Test func aDropdownFieldGrowsWithItsTitleUpToALimit() {
        func width(_ title: String) -> CGFloat {
            size(
                of: DropdownField(
                    title: title,
                    options: [DropdownOption(id: 0, title: title)],
                    selection: 0
                ) { _ in }
            ).width
        }

        #expect(width("Bo") < width("Switch dog"))
        #expect(width("Switch dog") < width("Bartholomew the Great"))
        #expect(width("Bartholomew the Great") <= AppWidth.xl)
    }

    @Test(arguments: [true, false])
    func aListRowHasTheSameHeightWhenItIsDisabled(isDisabled: Bool) {
        let row = ListRow(label: "Next up", value: "Coming soon") {}.disabled(isDisabled)

        #expect(height(of: row) == AppControlSize.row)
        #expect(height(of: row, textSize: .accessibility3) > AppControlSize.row)
    }
}
