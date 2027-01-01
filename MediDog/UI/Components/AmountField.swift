//
//  AmountField.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import SwiftUI

/// A number that can be typed, or changed with minus and plus. The label is inside the field. An
/// error is shown once the user has left the field, as in `TextInput`.
struct AmountField: View {
    let label: String
    @Binding var text: String
    let placeholder: String
    let error: String?
    /// Removes what must not be in the text, such as letters, as soon as it is typed or pasted.
    let filter: (String) -> String
    let decreaseLabel: String
    let increaseLabel: String
    /// `nil` when the number cannot be lower.
    let onDecrease: (() -> Void)?
    /// `nil` when the number cannot be higher.
    let onIncrease: (() -> Void)?

    @FocusState private var isFocused: Bool
    @State private var errorVisibility = ErrorVisibility()

    var body: some View {
        AmountFieldLayout(
            label: label,
            text: $text,
            placeholder: placeholder,
            message: errorVisibility.message(for: error, showsError: false),
            decrease: PairButton.Side(label: decreaseLabel, isEnabled: onDecrease != nil) {
                onDecrease?()
            },
            increase: PairButton.Side(label: increaseLabel, isEnabled: onIncrease != nil) {
                onIncrease?()
            },
            isFocused: $isFocused
        )
        // After the change and not in the binding, since the text field would otherwise still show a
        // letter that is removed.
        .onChange(of: text) { _, newText in
            let filtered = filter(newText)
            if filtered != newText { text = filtered }
        }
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

/// What `AmountField` looks like, without the rule for when an error is shown.
private struct AmountFieldLayout: View {
    let label: String
    @Binding var text: String
    let placeholder: String
    let message: String?
    let decrease: PairButton.Side
    let increase: PairButton.Side
    let isFocused: FocusState<Bool>.Binding

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.xs) {
            HStack(spacing: AppSpacing.sm) {
                VStack(alignment: .leading, spacing: AppSpacing.xxs) {
                    Text(label)
                        .appFont(.caption)
                        .foregroundStyle(AppColor.textSecondary)
                        .accessibilityHidden(true)
                    TextField(
                        text: $text,
                        prompt: Text(placeholder).foregroundStyle(AppColor.textMuted)
                    ) {
                        Text(label)
                    }
                    .focused(isFocused)
                    .keyboardType(.decimalPad)
                    .appFont(.title)
                    .foregroundStyle(AppColor.text)
                    .tint(AppColor.text)
                    // VoiceOver does not get the label from a text field that has a prompt.
                    .accessibilityLabel(label)
                }
                .contentShape(Rectangle())
                .onTapGesture { isFocused.wrappedValue = true }
                PairButton(kind: .decreaseIncrease, leading: decrease, trailing: increase)
            }
            .padding(.leading, AppSpacing.xl)
            .padding(.trailing, AppSpacing.sm)
            .padding(.vertical, AppSpacing.sm)
            .frame(minHeight: AppControlSize.lg)
            .appSurface(
                Capsule(),
                fill: AppColor.panel,
                shadow: message == nil ? AppShadow() : .errorGlow
            )
            InlineError(message: message)
        }
    }
}

#if DEBUG
    /// Every state of `AmountField`, for previews.
    struct AmountFieldStates: View {
        var body: some View {
            VStack(spacing: AppSpacing.xxl) {
                AmountFieldExample(text: "", canDecrease: false)
                AmountFieldExample(text: "12.5")
                AmountFieldExample(text: "150", canIncrease: false)
                AmountFieldExample(
                    text: "12.5.5",
                    message: "Enter the weight in kilograms, for example 12.5."
                )
            }
            .padding(AppSpacing.xl)
            .background(AppColor.background)
        }
    }

    private struct AmountFieldExample: View {
        @State var text: String
        var message: String? = nil
        var canDecrease = true
        var canIncrease = true

        @FocusState private var isFocused: Bool

        var body: some View {
            AmountFieldLayout(
                label: "Weight in kilograms, optional",
                text: $text,
                placeholder: "0.0",
                message: message,
                decrease: PairButton.Side(label: "Decrease", isEnabled: canDecrease) {},
                increase: PairButton.Side(label: "Increase", isEnabled: canIncrease) {},
                isFocused: $isFocused
            )
        }
    }

    #Preview("Light") {
        AmountFieldStates()
            .preferredColorScheme(.light)
    }

    #Preview("Dark") {
        AmountFieldStates()
            .preferredColorScheme(.dark)
    }

    #Preview("Large text") {
        ScrollView { AmountFieldStates() }
            .background(AppColor.background)
            .dynamicTypeSize(.accessibility3)
    }
#endif
