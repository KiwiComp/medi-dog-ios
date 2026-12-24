//
//  AppButton.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import SwiftUI

/// A button with a text, and sometimes an icon before it. Turn it off with `disabled`.
struct AppButton: View {
    enum Style: CaseIterable {
        /// Saves or confirms.
        case primary
        /// Adds something or declines.
        case inset
        /// One of several equal choices.
        case raised
        /// Deletes.
        case danger
        /// Only the text.
        case plain
        /// Only the text, for something that deletes.
        case plainDanger
        /// Only the text, underlined.
        case link
    }

    enum Size: CaseIterable {
        /// Fills the width.
        case regular
        /// As wide as its text.
        case small
        /// Stands next to a wheel. Two of them with `AppSpacing.md` between are as tall as the wheel.
        case tall
    }

    let title: String
    var icon: AppIcon? = nil
    var style = Style.primary
    var size = Size.regular
    /// Adds a glow around the surface and is read by VoiceOver. The text itself is shown elsewhere,
    /// for example in a `FieldHeader`.
    var error: String? = nil
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            AppButtonLabel(
                title: title,
                icon: icon,
                style: style,
                size: size,
                hasError: error != nil
            )
        }
        .buttonStyle(.pressed)
        .accessibilityValue(error ?? "")
    }
}

/// The colors and surface of an `AppButton`.
struct AppButtonAppearance: Equatable {
    enum Surface {
        case primary
        case inset
        case raised
        case danger
        /// Only an outline, for a button that cannot be tapped. No other button may use it, so that
        /// the two are never mixed up.
        case outline

        var fill: Color {
            switch self {
            case .primary: AppColor.primary
            case .inset: AppColor.inset
            case .raised: AppColor.raised
            case .danger: AppColor.danger
            case .outline: .clear
            }
        }

        var shadow: AppShadow {
            switch self {
            case .primary, .danger, .outline: AppShadow()
            case .inset: .inset
            case .raised: .raisedSmall
            }
        }
    }

    /// `nil` when the button is only a text.
    let surface: Surface?
    let text: Color

    init(style: AppButton.Style, isEnabled: Bool) {
        let surface: Surface?
        let text: Color
        switch style {
        case .primary: (surface, text) = (.primary, AppColor.onPrimary)
        case .inset: (surface, text) = (.inset, AppColor.text)
        case .raised: (surface, text) = (.raised, AppColor.text)
        case .danger: (surface, text) = (.danger, AppColor.onDanger)
        case .plain, .link: (surface, text) = (nil, AppColor.text)
        case .plainDanger: (surface, text) = (nil, AppColor.error)
        }
        // Every button that cannot be tapped looks the same, whatever its style is.
        self.surface = isEnabled || surface == nil ? surface : .outline
        self.text = isEnabled ? text : AppColor.textMuted
    }
}

/// What `AppButton` looks like. A view of its own, so that it can read if the button is enabled.
private struct AppButtonLabel: View {
    let title: String
    let icon: AppIcon?
    let style: AppButton.Style
    let size: AppButton.Size
    let hasError: Bool

    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        let appearance = AppButtonAppearance(style: style, isEnabled: isEnabled)
        let content = content(color: appearance.text)
        if let surface = appearance.surface {
            switch size {
            case .regular, .small:
                add(surface, to: content, shape: Capsule())
            case .tall:
                add(
                    surface,
                    to: content,
                    shape: RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous)
                )
            }
        } else {
            content
        }
    }

    private func add(
        _ surface: AppButtonAppearance.Surface,
        to content: some View,
        shape: some InsettableShape
    ) -> some View {
        content
            .appSurface(
                shape,
                fill: surface.fill,
                shadow: hasError ? surface.shadow.adding(.errorGlow) : surface.shadow
            )
            .overlay {
                if surface == .outline {
                    shape.strokeBorder(AppColor.line)
                }
            }
    }

    private func content(color: Color) -> some View {
        HStack(spacing: AppSpacing.sm) {
            if let icon {
                Image(icon.resource)
                    .accessibilityHidden(true)
            }
            Text(title)
                .underline(style == .link)
                .multilineTextAlignment(.center)
        }
        .appFont(.body, weight: .medium)
        .foregroundStyle(color)
        .padding(.horizontal, size == .small ? AppSpacing.xl : AppSpacing.sm)
        .padding(.vertical, AppSpacing.sm)
        .frame(
            minWidth: size == .tall ? AppWidth.lg : nil,
            maxWidth: size == .regular ? .infinity : nil,
            minHeight: minHeight
        )
        .contentShape(Rectangle())
    }

    private var minHeight: CGFloat {
        switch size {
        case .regular: AppControlSize.md
        case .small: AppControlSize.sm
        case .tall: AppControlSize.lg
        }
    }
}

#if DEBUG
    /// Every style, size and state of `AppButton`, for previews. Only the pressed state is missing,
    /// since it needs a finger. It is in the interactive preview.
    struct AppButtonStates: View {
        var body: some View {
            VStack(alignment: .leading, spacing: AppSpacing.xxxl) {
                section("Styles") {
                    ForEach(AppButton.Style.allCases, id: \.self) { style in
                        AppButtonExample(
                            title: style.example.title,
                            note: style.example.note,
                            style: style
                        )
                    }
                }
                section(
                    "Disabled",
                    note: "Every style with a surface gets only an outline, which no enabled "
                        + "button has. The others are still only a text. The text is muted in "
                        + "all of them."
                ) {
                    ForEach(AppButton.Style.allCases, id: \.self) { style in
                        AppButtonExample(
                            title: style.example.title,
                            style: style,
                            isDisabled: true
                        )
                    }
                }
                section("Sizes") {
                    ForEach(AppButton.Size.allCases, id: \.self) { size in
                        AppButtonExample(
                            title: size.example.title,
                            note: size.example.note,
                            size: size
                        )
                    }
                }
                section("Content") {
                    AppButtonExample(
                        title: "New expense",
                        note: "The icon stands before the text.",
                        icon: .plus,
                        style: .inset
                    )
                    AppButtonExample(
                        title: "Save the changes to this and all upcoming events",
                        note: "A long text wraps instead of being cut off."
                    )
                }
                section("Times", note: "The screen decides how wide these are.") {
                    AppButtonExample(
                        title: "08:00",
                        note: "A time.",
                        style: .raised,
                        width: AppWidth.md
                    )
                    AppButtonExample(
                        title: "20:00",
                        note: "The time whose wheel is open.",
                        width: AppWidth.md
                    )
                    AppButtonExample(
                        title: "Time",
                        note: "Adds a time.",
                        icon: .plusSmall,
                        style: .inset,
                        width: AppWidth.md
                    )
                }
                section(
                    "Error",
                    note: "The button only adds a glow. The text of the error is in the "
                        + "FieldHeader above it."
                ) {
                    FieldHeader(label: "Times each day", note: "Same time twice", isError: true)
                    AppButtonExample(
                        title: "08:00",
                        style: .raised,
                        error: "Same time twice",
                        width: AppWidth.md
                    )
                    AppButtonExample(
                        title: "08:00",
                        error: "Same time twice",
                        width: AppWidth.md
                    )
                }
            }
            .padding(AppSpacing.xl)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AppColor.background)
        }

        private func section(
            _ name: String,
            note: String? = nil,
            @ViewBuilder examples: () -> some View
        ) -> some View {
            VStack(alignment: .leading, spacing: AppSpacing.xl) {
                VStack(alignment: .leading, spacing: AppSpacing.xs) {
                    Text(verbatim: name)
                        .appFont(.title)
                        .foregroundStyle(AppColor.text)
                    if let note {
                        Text(verbatim: note)
                            .appFont(.caption)
                            .foregroundStyle(AppColor.textSecondary)
                    }
                }
                examples()
            }
        }
    }

    /// One button under its caption. The first line of the caption is made from the same values as
    /// the button, so that it always says what is shown.
    private struct AppButtonExample: View {
        let title: String
        var note: String? = nil
        var icon: AppIcon? = nil
        var style = AppButton.Style.primary
        var size = AppButton.Size.regular
        var error: String? = nil
        var isDisabled = false
        /// The width a screen would give the button.
        var width: CGFloat? = nil

        var body: some View {
            VStack(alignment: .leading, spacing: AppSpacing.sm) {
                VStack(alignment: .leading, spacing: AppSpacing.xxs) {
                    Text(verbatim: values)
                        .appFont(.caption, weight: .semibold)
                        .foregroundStyle(AppColor.text)
                    if let note {
                        Text(verbatim: note)
                            .appFont(.caption)
                            .foregroundStyle(AppColor.textSecondary)
                    }
                }
                AppButton(title: title, icon: icon, style: style, size: size, error: error) {}
                    .disabled(isDisabled)
                    .frame(width: width)
            }
        }

        private var values: String {
            var values = ["\(style)", "\(size)"]
            if icon != nil { values.append("icon") }
            if isDisabled { values.append("disabled") }
            if error != nil { values.append("error") }
            if let width { values.append("\(Int(width)) wide") }
            return values.joined(separator: ", ")
        }
    }

    extension AppButton.Style {
        fileprivate var example: (title: String, note: String) {
            switch self {
            case .primary: ("Save expense", "Saves or confirms.")
            case .inset: ("New expense", "Adds something or declines.")
            case .raised: ("Only this one", "One of several equal choices.")
            case .danger: ("Delete", "Deletes.")
            case .plain: ("Cancel", "Only the text.")
            case .plainDanger: ("Delete expense", "Only the text, for something that deletes.")
            case .link: ("Today", "Only the text, underlined.")
            }
        }
    }

    extension AppButton.Size {
        fileprivate var example: (title: String, note: String) {
            switch self {
            case .regular: ("Save expense", "Fills the width.")
            case .small: ("Restore", "As wide as its text.")
            case .tall: ("End date", "Stands next to a wheel.")
            }
        }
    }

    #Preview("Light") {
        ScrollView { AppButtonStates() }
            .background(AppColor.background)
            .preferredColorScheme(.light)
    }

    #Preview("Dark") {
        ScrollView { AppButtonStates() }
            .background(AppColor.background)
            .preferredColorScheme(.dark)
    }

    #Preview("Large text") {
        ScrollView { AppButtonStates() }
            .background(AppColor.background)
            .dynamicTypeSize(.accessibility3)
    }

    #Preview("Interactive") {
        @Previewable @State var isFilledIn = false
        @Previewable @State var saves = 0
        VStack(alignment: .leading, spacing: AppSpacing.lg) {
            Text(verbatim: "Hold a button down to see it fade. It counts when you let go.")
                .appFont(.caption)
                .foregroundStyle(AppColor.textSecondary)
            Text(verbatim: "Saved: \(saves)")
                .appFont(.title)
            Toggle(isOn: $isFilledIn) {
                Text(verbatim: "Filled in, so that Save expense is enabled").appFont(.body)
            }
            AppButton(title: "Save expense") { saves += 1 }
                .disabled(!isFilledIn)
            AppButton(title: "Set saved to 0", style: .raised) { saves = 0 }
        }
        .foregroundStyle(AppColor.text)
        .padding(AppSpacing.xl)
        .frame(maxHeight: .infinity)
        .background(AppColor.background)
    }
#endif
