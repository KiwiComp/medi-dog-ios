//
//  InlineError.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-23.
//

import SwiftUI

/// An error message under a field. It takes up one line even without a message, so that nothing
/// moves when one appears.
struct InlineError: View {
    let message: String?

    var body: some View {
        ZStack(alignment: .topLeading) {
            // Reserves the height of one line at the current text size.
            Text(verbatim: " ")
                .accessibilityHidden(true)
            if let message {
                Text(message)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .appFont(.caption, weight: .semibold)
        .foregroundStyle(AppColor.error)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, AppSpacing.sm)
        .task(id: message) {
            if let message {
                AccessibilityNotification.Announcement(message).post()
            }
        }
    }
}

#if DEBUG
    /// Every state of `InlineError`, for previews. The lines show the space the empty row takes.
    struct InlineErrorStates: View {
        var body: some View {
            VStack(spacing: 0) {
                state("One line", message: "Enter an amount above zero.")
                state(
                    "Several lines",
                    message: "Enter an amount above zero, for example 349.50 or 1 200."
                )
                state("No message", message: nil)
                AppColor.line.frame(height: AppSpacing.xxs)
            }
            .padding(AppSpacing.xl)
            .background(AppColor.background)
        }

        private func state(_ name: String, message: String?) -> some View {
            VStack(alignment: .leading, spacing: AppSpacing.xs) {
                AppColor.line.frame(height: AppSpacing.xxs)
                Text(verbatim: name)
                    .appFont(.caption)
                    .foregroundStyle(AppColor.textSecondary)
                InlineError(message: message)
            }
            .padding(.bottom, AppSpacing.lg)
        }
    }

    #Preview("Light") {
        InlineErrorStates()
            .preferredColorScheme(.light)
    }

    #Preview("Dark") {
        InlineErrorStates()
            .preferredColorScheme(.dark)
    }
#endif
