//
//  ListRow.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import SwiftUI

/// A row that opens something. Turn it off with `disabled` when it leads nowhere, and let the value
/// say why.
struct ListRow: View {
    private let content: ListRowContent
    private let action: () -> Void

    /// A label above its value.
    init(label: String, value: String, action: @escaping () -> Void) {
        content = .labeled(label: label, value: value)
        self.action = action
    }

    /// Something that happened on a day and cost an amount.
    ///
    /// - Parameter day: The day of the month.
    init(
        day: String,
        title: String,
        detail: String,
        amount: String,
        action: @escaping () -> Void
    ) {
        content = .dated(day: day, title: title, detail: detail, amount: amount)
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            ListRowLabel(content: content)
        }
        .buttonStyle(.pressed)
    }
}

private enum ListRowContent {
    case labeled(label: String, value: String)
    case dated(day: String, title: String, detail: String, amount: String)
}

/// What `ListRow` looks like. A view of its own, so that it can read if the row is enabled.
private struct ListRowLabel: View {
    let content: ListRowContent

    @ScaledMetric(relativeTo: .title3) private var dayWidth = AppWidth.sm
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        HStack(spacing: AppSpacing.md) {
            switch content {
            case .labeled(let label, let value):
                lines {
                    caption(label)
                    strong(value)
                }
            case .dated(let day, let title, let detail, let amount):
                strong(day, font: .title)
                    .frame(minWidth: dayWidth, alignment: .leading)
                lines {
                    strong(title)
                    caption(detail)
                }
                strong(amount)
                    // The title is cut off first when there is not space for both.
                    .layoutPriority(1)
            }
            Image(AppIcon.chevronRight.resource)
                .foregroundStyle(isEnabled ? AppColor.text : AppColor.disabled)
                .accessibilityHidden(true)
        }
        .lineLimit(1)
        .padding(.horizontal, AppSpacing.md)
        .padding(.vertical, AppSpacing.sm)
        .frame(minHeight: AppControlSize.row)
        .contentShape(Rectangle())
    }

    private func lines(@ViewBuilder texts: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: AppSpacing.xxs) { texts() }
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func caption(_ text: String) -> some View {
        Text(text)
            .appFont(.caption)
            .foregroundStyle(isEnabled ? AppColor.textSecondary : AppColor.textMuted)
    }

    private func strong(_ text: String, font: AppFont = .body) -> some View {
        Text(text)
            .appFont(font, weight: .medium)
            .foregroundStyle(isEnabled ? AppColor.text : AppColor.textMuted)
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
                    ListRow(
                        day: "18", title: "Checkup and vaccine", detail: "Bella, vet",
                        amount: "1,450.00"
                    ) {}
                    ListRow(day: "3", title: "Leash", detail: "Accessories", amount: "149.00") {}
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
