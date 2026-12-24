//
//  InfoBar.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import SwiftUI

/// A label and a value, with buttons at the trailing edge.
struct InfoBar<Buttons: View>: View {
    let label: String
    let value: String
    @ViewBuilder let buttons: Buttons

    var body: some View {
        HStack(spacing: AppSpacing.sm) {
            VStack(alignment: .leading, spacing: AppSpacing.xxs) {
                Text(label)
                    .appFont(.caption)
                    .foregroundStyle(AppColor.textSecondary)
                Text(value)
                    .appFont(.body, weight: .medium)
                    .foregroundStyle(AppColor.text)
            }
            .lineLimit(1)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .combine)
            buttons
        }
        .padding(.leading, AppSpacing.xl)
        .padding(.trailing, AppSpacing.sm)
        .padding(.vertical, AppSpacing.sm)
        .frame(minHeight: AppControlSize.lg)
        .background(AppColor.panel, in: Capsule())
    }
}

#if DEBUG
    /// `InfoBar` with different buttons, for previews.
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
            }
            .padding(AppSpacing.xl)
            .background(AppColor.background)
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
