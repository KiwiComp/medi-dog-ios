//
//  AppButtonTests.swift
//  MediDogTests
//
//  Created by KiwiComp on 2026-12-24.
//

import SwiftUI
import Testing

@testable import MediDog

@MainActor
struct AppButtonTests {
    // MARK: Layout

    @Test func regularFillsTheWidth() {
        #expect(size(of: button(size: .regular), width: 300) == CGSize(width: 300, height: 52))
    }

    @Test func smallIsAsWideAsItsText() {
        let short = size(of: button("OK", size: .small))
        let long = size(of: button("Restore the dog", size: .small))

        #expect(short.height == 44)
        #expect(long.height == 44)
        #expect(short.width < long.width)
        #expect(long.width < 360)
    }

    @Test func tallHasAFixedSizeWithAShortText() {
        #expect(size(of: button("Today", size: .tall)) == CGSize(width: 104, height: 60))
    }

    @Test func iconIsPlacedNextToTheText() {
        let textOnly = size(of: button("Time", size: .small))
        let withIcon = size(of: AppButton(title: "Time", icon: .plusSmall, size: .small) {})

        #expect(withIcon.height == textOnly.height)
        #expect(withIcon.width == textOnly.width + AppIconSize.sm + AppSpacing.sm)
    }

    @Test(arguments: AppButton.Size.allCases)
    func longTextWraps(buttonSize: AppButton.Size) {
        let oneLine = height(of: button("Save", size: buttonSize))
        let title = String(repeating: "Save all changes ", count: 8)

        #expect(height(of: button(title, size: buttonSize)) > oneLine)
    }

    @Test(arguments: AppButton.Size.allCases)
    func growsWithTheTextSize(buttonSize: AppButton.Size) {
        let button = button("Save", size: buttonSize)

        #expect(height(of: button, textSize: .accessibility5) > height(of: button))
    }

    @Test func errorDoesNotMoveAnything() {
        let valid = AppButton(title: "08:00", style: .raised) {}
        let invalid = AppButton(title: "08:00", style: .raised, error: "Same time twice") {}

        #expect(size(of: invalid) == size(of: valid))
    }

    // MARK: Appearance

    @Test(arguments: [AppButton.Style.primary, .inset, .raised, .danger])
    func disabledButtonsWithASurfaceLookTheSame(style: AppButton.Style) {
        let disabled = AppButtonAppearance(style: style, isEnabled: false)

        #expect(disabled != AppButtonAppearance(style: style, isEnabled: true))
        #expect(disabled.surface == .outline)
        #expect(disabled.text == AppColor.textMuted)
    }

    /// Otherwise the user cannot see which buttons can be tapped.
    @Test(arguments: AppButton.Style.allCases)
    func noEnabledButtonLooksDisabled(style: AppButton.Style) {
        let enabled = AppButtonAppearance(style: style, isEnabled: true)

        #expect(enabled.surface != .outline)
        #expect(enabled.text != AppColor.textMuted)
    }

    @Test(arguments: [AppButton.Style.plain, .plainDanger, .link])
    func disabledButtonsWithoutASurfaceStillHaveNone(style: AppButton.Style) {
        let disabled = AppButtonAppearance(style: style, isEnabled: false)

        #expect(disabled != AppButtonAppearance(style: style, isEnabled: true))
        #expect(disabled.surface == nil)
        #expect(disabled.text == AppColor.textMuted)
    }

    // MARK: Drawing

    @Test(arguments: AppButton.Size.allCases, ColorScheme.allCases)
    func disabledButtonIsDrawnAsAnOutline(
        buttonSize: AppButton.Size,
        colorScheme: ColorScheme
    ) throws {
        let button = button(size: buttonSize)
        let enabled = try RenderedView(button, colorScheme: colorScheme)
        let disabled = try RenderedView(button.disabled(true), colorScheme: colorScheme)

        let middle = disabled.size.width / 2
        let background = disabled.pixel(x: middle, y: -RenderedView.margin)

        #expect(enabled.pixel(x: middle, y: 4) != background)
        #expect(disabled.pixel(x: middle, y: 0.5) != background)
        // Between the outline and the text, and right outside the outline.
        #expect(disabled.pixel(x: middle, y: 4) == background)
        #expect(disabled.pixel(x: middle, y: -2) == background)
    }

    @Test(arguments: [AppButton.Style.primary, .inset, .raised, .danger], ColorScheme.allCases)
    func errorGlowsAroundTheButton(style: AppButton.Style, colorScheme: ColorScheme) throws {
        let valid = try RenderedView(
            AppButton(title: "08:00", style: style) {},
            colorScheme: colorScheme
        )
        let invalid = try RenderedView(
            AppButton(title: "08:00", style: style, error: "Same time twice") {},
            colorScheme: colorScheme
        )

        let middle = CGPoint(x: valid.size.width / 2, y: valid.size.height / 2)
        for (x, y) in [
            (middle.x, -2),
            (middle.x, valid.size.height + 2),
            (-2, middle.y),
            (valid.size.width + 2, middle.y),
        ] {
            #expect(!valid.pixel(x: x, y: y).isReddish)
            #expect(invalid.pixel(x: x, y: y).isReddish)
        }
    }

    private func button(_ title: String = "Save", size: AppButton.Size) -> AppButton {
        AppButton(title: title, size: size) {}
    }
}
