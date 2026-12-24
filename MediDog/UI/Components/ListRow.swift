//
//  ListRow.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import SwiftUI

/// A row that opens something, with a label above its value. Turn it off with `disabled` when it
/// leads nowhere, and let the value say why.
struct ListRow: View {
    let label: String
    let value: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ListRowLabel(label: label, value: value)
        }
        .buttonStyle(.pressed)
    }
}

/// What `ListRow` looks like. A view of its own, so that it can read if the row is enabled.
private struct ListRowLabel: View {
    let label: String
    let value: String

    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        HStack(spacing: AppSpacing.md) {
            VStack(alignment: .leading, spacing: AppSpacing.xxs) {
                Text(label)
                    .appFont(.caption)
                    .foregroundStyle(isEnabled ? AppColor.textSecondary : AppColor.textMuted)
                Text(value)
                    .appFont(.body, weight: .medium)
                    .foregroundStyle(isEnabled ? AppColor.text : AppColor.textMuted)
            }
            .lineLimit(1)
            .frame(maxWidth: .infinity, alignment: .leading)
            Image(AppIcon.chevronRight.resource)
                .foregroundStyle(isEnabled ? AppColor.text : AppColor.disabled)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, AppSpacing.md)
        .padding(.vertical, AppSpacing.sm)
        .frame(minHeight: AppControlSize.row)
        .contentShape(Rectangle())
    }
}

#if DEBUG
    /// Every state of `ListRow`, for previews.
    struct ListRowStates: View {
        var body: some View {
            InsetPanel {
                VStack(spacing: 0) {
                    ListRow(label: "Medications", value: "2 ongoing, 1 dose left today") {}
                    ListRow(label: "Next up", value: "Coming soon") {}
                        .disabled(true)
                }
                .padding(.horizontal, AppSpacing.xs)
            }
            .padding(AppSpacing.xl)
            .background(AppColor.background)
        }
    }

    #Preview("Light") {
        ListRowStates()
            .preferredColorScheme(.light)
    }

    #Preview("Dark") {
        ListRowStates()
            .preferredColorScheme(.dark)
    }

    #Preview("Large text") {
        ListRowStates()
            .dynamicTypeSize(.accessibility3)
    }
#endif
