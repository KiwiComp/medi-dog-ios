//
//  MoneyField.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import SwiftUI

/// A large field for an amount of money, with the label inside it. An error is shown once the user
/// has left the field, as in `TextInput`.
struct MoneyField: View {
    let label: String
    @Binding var text: String
    let placeholder: String
    let error: String?
    /// Removes what must not be in the text, such as letters, as soon as it is typed or pasted.
    let filter: (String) -> String

    @FocusState private var isFocused: Bool
    @State private var errorVisibility = ErrorVisibility()

    var body: some View {
        MoneyFieldLayout(
            label: label,
            text: $text,
            placeholder: placeholder,
            filter: filter,
            message: errorVisibility.message(for: error, showsError: false),
            isFocused: $isFocused
        )
        .onChange(of: isFocused) { _, isFocused in
            if !isFocused { errorVisibility.leaveField(hasError: error != nil) }
        }
        .onChange(of: error == nil) { _, isValid in
            if isValid {
                errorVisibility.becomeValid()
            } else if !isFocused {
                // Text that was pasted can arrive just after the user has left the field.
                errorVisibility.leaveField(hasError: true)
            }
        }
    }
}

/// What `MoneyField` looks like, without the rule for when an error is shown.
private struct MoneyFieldLayout: View {
    let label: String
    @Binding var text: String
    let placeholder: String
    let filter: (String) -> String
    let message: String?
    let isFocused: FocusState<Bool>.Binding

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.xs) {
            VStack(alignment: .leading, spacing: AppSpacing.xxs) {
                Text(label)
                    .appFont(.caption)
                    .foregroundStyle(AppColor.textSecondary)
                    .accessibilityHidden(true)
                // A text field is a little taller while it is edited. This keeps the height, so that
                // nothing below the field moves.
                Text(verbatim: " ")
                    .frame(maxWidth: .infinity)
                    .accessibilityHidden(true)
                    .overlay { field }
                    .appFont(.display)
            }
            .padding(.horizontal, AppSpacing.xl)
            .padding(.vertical, AppSpacing.md)
            .appSurface(
                RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous),
                fill: AppColor.panel,
                shadow: message == nil ? AppShadow() : .errorGlow
            )
            .contentShape(Rectangle())
            .onTapGesture { isFocused.wrappedValue = true }
            InlineError(message: message)
        }
    }

    private var field: some View {
        NumberTextField(
            label: label,
            text: $text,
            placeholder: placeholder,
            filter: filter,
            style: .display
        )
        .focused(isFocused)
    }
}

#if DEBUG
    /// Every state of `MoneyField`, for previews.
    struct MoneyFieldStates: View {
        var body: some View {
            VStack(spacing: AppSpacing.xxl) {
                MoneyFieldExample(text: "")
                MoneyFieldExample(text: "349.50")
                MoneyFieldExample(
                    text: "0", message: "Enter an amount above zero, for example 349.50.")
            }
            .padding(AppSpacing.xl)
            .background(AppColor.background)
        }
    }

    private struct MoneyFieldExample: View {
        @State var text: String
        var message: String? = nil

        @FocusState private var isFocused: Bool

        var body: some View {
            MoneyFieldLayout(
                label: "Amount in kronor",
                text: $text,
                placeholder: "0.00",
                filter: { $0 },
                message: message,
                isFocused: $isFocused
            )
        }
    }

    #Preview("Light") {
        MoneyFieldStates()
            .preferredColorScheme(.light)
    }

    #Preview("Dark") {
        MoneyFieldStates()
            .preferredColorScheme(.dark)
    }

    #Preview("Large text") {
        ScrollView { MoneyFieldStates() }
            .background(AppColor.background)
            .dynamicTypeSize(.accessibility3)
    }
#endif
