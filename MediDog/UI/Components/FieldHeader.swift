//
//  FieldHeader.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-23.
//

import SwiftUI

/// The row above a field: its label, and an optional note at the trailing edge.
struct FieldHeader: View {
    let label: String
    var note: String? = nil
    var isError = false

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: AppSpacing.sm) {
            Text(label)
                .appFont(.caption, weight: .medium)
                .foregroundStyle(AppColor.textSecondary)
            Spacer(minLength: 0)
            if let note {
                Text(note)
                    .appFont(.caption, weight: .semibold)
                    .foregroundStyle(isError ? AppColor.error : AppColor.text)
                    .multilineTextAlignment(.trailing)
            }
        }
        .padding(.horizontal, AppSpacing.sm)
        .frame(maxWidth: .infinity)
    }
}

#if DEBUG
    /// Every state of `FieldHeader`, for previews.
    struct FieldHeaderStates: View {
        var body: some View {
            VStack(spacing: AppSpacing.xxl) {
                FieldHeader(label: "Category")
                FieldHeader(label: "Date", note: "Tue, in 20 days")
                FieldHeader(label: "Times each day", note: "Same time twice", isError: true)
            }
            .padding(AppSpacing.xl)
            .background(AppColor.background)
        }
    }

    #Preview("Light") {
        FieldHeaderStates()
            .preferredColorScheme(.light)
    }

    #Preview("Dark") {
        FieldHeaderStates()
            .preferredColorScheme(.dark)
    }
#endif
