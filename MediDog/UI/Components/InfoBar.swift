//
//  InfoBar.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import SwiftUI

/// A label and what it stands for, in an `InfoBar`.
struct InfoBarValue {
    let label: String
    let value: String
}

/// A label and a value, with buttons at the trailing edge. Or several values without buttons.
struct InfoBar<Buttons: View>: View {
    private let values: [InfoBarValue]
    private let isLarge: Bool
    private let onTap: (() -> Void)?
    private let trailingPadding: CGFloat
    private let buttons: Buttons

    /// - Parameter isLarge: For a value that is the most important one on the screen, such as the
    ///   month that is shown.
    /// - Parameter onTap: Makes the value a button that opens a way to change it.
    init(
        label: String,
        value: String,
        isLarge: Bool = false,
        onTap: (() -> Void)? = nil,
        @ViewBuilder buttons: () -> Buttons
    ) {
        values = [InfoBarValue(label: label, value: value)]
        self.isLarge = isLarge
        self.onTap = onTap
        trailingPadding = AppSpacing.sm
        self.buttons = buttons()
    }

    var body: some View {
        HStack(spacing: AppSpacing.sm) {
            if let onTap {
                Button(action: onTap) {
                    content
                        .frame(minHeight: AppControlSize.sm)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.pressed)
            } else {
                content
            }
            buttons
        }
        .padding(.leading, AppSpacing.xl)
        .padding(.trailing, trailingPadding)
        .padding(.vertical, AppSpacing.sm)
        .frame(minHeight: AppControlSize.lg)
        .background(AppColor.panel, in: Capsule())
    }

    private var content: some View {
        HStack(spacing: 0) {
            // Two values can have the same label, such as two dogs with the same name.
            ForEach(Array(values.enumerated()), id: \.offset) { _, item in
                VStack(alignment: .leading, spacing: AppSpacing.xxs) {
                    Text(item.label)
                        .appFont(.caption)
                        .foregroundStyle(AppColor.textSecondary)
                    HStack(spacing: AppSpacing.sm) {
                        Text(item.value)
                            .appFont(isLarge ? .title : .body, weight: .medium)
                        if onTap != nil {
                            Image(AppIcon.chevronUpDown.resource)
                                .accessibilityHidden(true)
                        }
                    }
                    .foregroundStyle(AppColor.text)
                }
                .lineLimit(1)
                .accessibilityElement(children: .combine)
                // Shares the space that is left, so that a long value gets more space.
                Spacer(minLength: values.count > 1 ? AppSpacing.lg : 0)
            }
        }
    }
}

extension InfoBar where Buttons == EmptyView {
    /// Several values next to each other.
    init(values: [InfoBarValue]) {
        self.values = values
        isLarge = false
        onTap = nil
        // The last value also has a space after it.
        trailingPadding = AppSpacing.xs
        buttons = EmptyView()
    }
}

#if DEBUG
    /// Every state of `InfoBar`, for previews.
    struct InfoBarStates: View {
        var body: some View {
            VStack(spacing: AppSpacing.xxl) {
                InfoBar(label: "Born", value: "14 May 2020") {
                    IconButton(icon: .pencil, label: "Edit") {}
                    IconButton(icon: .archive, label: "Archive") {}
                }
                InfoBar(label: "Born", value: "Unknown") {
                    AppButton(title: "Restore", size: .small) {}
                }
                InfoBar(label: "2026", value: "November", isLarge: true) {
                    AppButton(title: "Today", style: .link, size: .small) {}
                    pair
                }
                InfoBar(label: "Date", value: "Today, Dec 24", onTap: {}, buttons: { pair })
                InfoBar(values: [
                    InfoBarValue(label: "Category", value: "Accessories"),
                    InfoBarValue(label: "Date", value: "Dec 24, 2026"),
                    InfoBarValue(label: "Dog", value: "Bella"),
                ])
            }
            .padding(AppSpacing.xl)
            .background(AppColor.background)
        }

        private var pair: some View {
            PairButton(
                kind: .previousNext,
                leading: PairButton.Side(label: "Previous") {},
                trailing: PairButton.Side(label: "Next", isEnabled: false) {}
            )
        }
    }

    #Preview("Light") {
        InfoBarStates()
            .preferredColorScheme(.light)
    }

    #Preview("Dark") {
        InfoBarStates()
            .preferredColorScheme(.dark)
    }

    #Preview("Large text") {
        InfoBarStates()
            .dynamicTypeSize(.accessibility3)
    }
#endif
