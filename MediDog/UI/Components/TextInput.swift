//
//  TextInput.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-23.
//

import SwiftUI
import UIKit

/// A one-line text field with a label. An error is shown once the user has left the field while it
/// was invalid, or when `showsError` is true, and disappears as soon as `error` is `nil`.
struct TextInput: View {
    private let label: String
    @Binding private var text: String
    private let placeholder: String
    private let error: String?
    private let showsError: Bool
    private let canFail: Bool
    private let keyboard: UIKeyboardType

    @FocusState private var isFocused: Bool
    @State private var errorVisibility = ErrorVisibility()

    /// - Parameter showsError: Shows the error even if the user has not left the field, for example
    ///   after an attempt to save the form.
    /// - Parameter canFail: Reserves the error row also when there is no error, so that nothing
    ///   moves when one appears.
    init(
        label: String,
        text: Binding<String>,
        placeholder: String = "",
        error: String? = nil,
        showsError: Bool = false,
        canFail: Bool = false,
        keyboard: UIKeyboardType = .default
    ) {
        self.label = label
        _text = text
        self.placeholder = placeholder
        self.error = error
        self.showsError = showsError
        self.canFail = canFail
        self.keyboard = keyboard
    }

    var body: some View {
        TextInputLayout(
            label: label,
            text: $text,
            placeholder: placeholder,
            message: errorVisibility.message(for: error, showsError: showsError),
            canFail: canFail,
            keyboard: keyboard,
            isFocused: $isFocused
        )
        .onChange(of: isFocused) { _, isFocused in
            if !isFocused { errorVisibility.leaveField(hasError: error != nil) }
        }
        .onChange(of: error == nil) { _, isValid in
            if isValid { errorVisibility.becomeValid() }
        }
    }
}

/// The rule for when `TextInput` shows its error.
struct ErrorVisibility {
    private var wasLeftInvalid = false

    mutating func leaveField(hasError: Bool) {
        wasLeftInvalid = hasError
    }

    mutating func becomeValid() {
        wasLeftInvalid = false
    }

    func message(for error: String?, showsError: Bool) -> String? {
        wasLeftInvalid || showsError ? error : nil
    }
}

/// What `TextInput` looks like, without the rule for when an error is shown.
private struct TextInputLayout: View {
    let label: String
    @Binding var text: String
    let placeholder: String
    let message: String?
    let canFail: Bool
    let keyboard: UIKeyboardType
    let isFocused: FocusState<Bool>.Binding

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            FieldHeader(label: label)
                .padding(.bottom, AppSpacing.sm)
                .accessibilityHidden(true)
            TextField(
                text: $text,
                prompt: Text(placeholder).foregroundStyle(AppColor.textMuted)
            ) {
                Text(label)
            }
            .focused(isFocused)
            .keyboardType(keyboard)
            .appFont(.body, weight: .medium)
            .foregroundStyle(AppColor.text)
            .tint(AppColor.text)
            .padding(.horizontal, AppSpacing.xl)
            .frame(maxWidth: .infinity, minHeight: AppControlSize.md)
            .appSurface(
                Capsule(),
                fill: AppColor.inset,
                shadow: message == nil ? .inset : .inset.adding(.errorGlow)
            )
            if canFail || message != nil {
                InlineError(message: message)
                    .padding(.top, AppSpacing.xs)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture { isFocused.wrappedValue = true }
    }
}

#if DEBUG
    /// Every state of `TextInput`, for previews.
    struct TextInputStates: View {
        var body: some View {
            VStack(spacing: AppSpacing.xxl) {
                TextInputExample(label: "Note, optional", placeholder: "What did you buy?")
                TextInputExample(label: "Medicine", text: "Heart pill")
                TextInputExample(label: "Medicine, active", text: "Heart", isActive: true)
                TextInputExample(
                    label: "Amount in kronor",
                    text: "0",
                    message: "Enter an amount above zero.",
                    canFail: true
                )
                TextInputExample(label: "Reserved error row", canFail: true)
                TextInputExample(
                    label: "Error without a reserved row",
                    text: "0",
                    message: "Enter an amount above zero."
                )
                TextInputExample(label: "Next field")
            }
            .padding(AppSpacing.xl)
            .background(AppColor.background)
        }
    }

    private struct TextInputExample: View {
        let label: String
        @State var text = ""
        var placeholder = ""
        var message: String? = nil
        var canFail = false
        var isActive = false

        @FocusState private var isFocused: Bool

        var body: some View {
            TextInputLayout(
                label: label,
                text: $text,
                placeholder: placeholder,
                message: message,
                canFail: canFail,
                keyboard: .default,
                isFocused: $isFocused
            )
            .onAppear { isFocused = isActive }
        }
    }

    #Preview("Light") {
        ScrollView { TextInputStates() }
            .background(AppColor.background)
            .preferredColorScheme(.light)
    }

    #Preview("Dark") {
        ScrollView { TextInputStates() }
            .background(AppColor.background)
            .preferredColorScheme(.dark)
    }

    /// The real component: type something, clear the field and leave it to see the error, or tap
    /// Save without touching it.
    #Preview("Interactive") {
        @Previewable @State var amount = ""
        @Previewable @State var note = ""
        @Previewable @State var hasTriedToSave = false
        VStack(spacing: AppSpacing.lg) {
            TextInput(
                label: "Amount in kronor",
                text: $amount,
                error: amount.isEmpty ? "Enter an amount above zero." : nil,
                showsError: hasTriedToSave,
                canFail: true,
                keyboard: .decimalPad
            )
            TextInput(label: "Note, optional", text: $note, placeholder: "What did you buy?")
            Button {
                hasTriedToSave = true
            } label: {
                Text(verbatim: "Save")
            }
        }
        .padding(AppSpacing.xl)
        .frame(maxHeight: .infinity)
        .background(AppColor.background)
    }
#endif
