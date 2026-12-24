//
//  HeadlineValue.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import SwiftUI

/// A large value with a short text after it, such as a name and an age.
struct HeadlineValue: View {
    /// Is cut off when it does not fit.
    let value: String
    /// Is always shown in full.
    let detail: String

    @Environment(\.dynamicTypeSize) private var textSize

    var body: some View {
        layout {
            Text(value)
                .appFont(.display)
                .lineLimit(1)
            if !detail.isEmpty {
                Text(detail)
                    .appFont(.body)
                    .layoutPriority(1)
            }
        }
        .foregroundStyle(AppColor.text)
        .padding(.horizontal, AppSpacing.sm)
        .padding(.bottom, AppSpacing.xxs)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    /// The largest texts do not fit next to each other.
    private var layout: AnyLayout {
        textSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: AppSpacing.sm))
    }
}

#if DEBUG
    /// Every state of `HeadlineValue`, for previews.
    struct HeadlineValueStates: View {
        var body: some View {
            VStack(spacing: AppSpacing.xxl) {
                HeadlineValue(value: "Bella", detail: "6 years, 24.5 kg")
                HeadlineValue(value: "Bartholomew the Great", detail: "6 years, 24.5 kg")
                HeadlineValue(value: "Sigge", detail: "")
            }
            .padding(AppSpacing.xl)
            .background(AppColor.background)
        }
    }

    #Preview("Light") {
        HeadlineValueStates()
            .preferredColorScheme(.light)
    }

    #Preview("Dark") {
        HeadlineValueStates()
            .preferredColorScheme(.dark)
    }

    #Preview("Large text") {
        HeadlineValueStates()
            .dynamicTypeSize(.accessibility3)
    }
#endif
