//
//  EmptyMessage.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import SwiftUI

/// Says that there is nothing to show, and what the user can do about it. It is centered in the
/// space it is given. A button for it goes in the `ActionBar` below.
struct EmptyMessage: View {
    let title: String
    /// `nil` when the title says it all, as in a month without expenses.
    var text: String? = nil

    var body: some View {
        VStack(spacing: AppSpacing.sm) {
            Text(title)
                .appFont(.title)
                .foregroundStyle(AppColor.text)
                .accessibilityAddTraits(.isHeader)
            if let text {
                Text(text)
                    .appFont(.body)
                    .lineSpacing(AppSpacing.xs)
                    .foregroundStyle(AppColor.textSecondary)
            }
        }
        .multilineTextAlignment(.center)
        .padding(.horizontal, AppSpacing.xl)
        .padding(.vertical, AppSpacing.md)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#if DEBUG
    /// `EmptyMessage` in the surface it usually has, for previews.
    struct EmptyMessageStates: View {
        var body: some View {
            VStack(spacing: AppSpacing.xl) {
                InsetPanel {
                    EmptyMessage(
                        title: "No medications yet",
                        text: "Add the first one, and you will see the doses here."
                    )
                }
                InsetPanel {
                    EmptyMessage(title: "No expenses in December")
                }
            }
            .padding(AppSpacing.xl)
            .background(AppColor.background)
        }
    }

    #Preview("Light") {
        EmptyMessageStates()
            .preferredColorScheme(.light)
    }

    #Preview("Dark") {
        EmptyMessageStates()
            .preferredColorScheme(.dark)
    }

    #Preview("Large text") {
        EmptyMessageStates()
            .dynamicTypeSize(.accessibility3)
    }
#endif
