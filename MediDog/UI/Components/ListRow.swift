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

    /// Something that cost an amount.
    ///
    /// - Parameters:
    ///   - icon: Shown on a light tile. It has the size `AppIconSize.lg`.
    ///   - hasReceipt: Shows a small receipt after the detail.
    ///   - accessibilityLabel: What VoiceOver reads for the whole row, since it cannot read the icons.
    init(
        icon: AppIcon,
        title: String,
        detail: String,
        hasReceipt: Bool,
        amount: String,
        accessibilityLabel: String,
        action: @escaping () -> Void
    ) {
        content = .cost(
            icon: icon, title: title, detail: detail, hasReceipt: hasReceipt, amount: amount,
            accessibilityLabel: accessibilityLabel)
        self.action = action
    }

    var body: some View {
        let button = Button(action: action) {
            ListRowLabel(content: content)
        }
        .buttonStyle(.pressed)

        switch content {
        case .labeled: button
        case .cost(_, _, _, _, _, let accessibilityLabel):
            button.accessibilityLabel(accessibilityLabel)
        }
    }
}

private enum ListRowContent {
    case labeled(label: String, value: String)
    case cost(
        icon: AppIcon, title: String, detail: String, hasReceipt: Bool, amount: String,
        accessibilityLabel: String)

    var hasTile: Bool {
        switch self {
        case .labeled: false
        case .cost: true
        }
    }
}

/// What `ListRow` looks like. A view of its own, so that it can read if the row is enabled.
private struct ListRowLabel: View {
    let content: ListRowContent

    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        HStack(spacing: AppSpacing.md) {
            switch content {
            case .labeled(let label, let value):
                lines {
                    caption(label)
                    strong(value)
                }
            case .cost(let icon, let title, let detail, let hasReceipt, let amount, _):
                LightTile(icon: icon)
                lines {
                    strong(title)
                    HStack(spacing: AppSpacing.xs) {
                        caption(detail)
                        if hasReceipt { ReceiptMark() }
                    }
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
        .padding(.leading, content.hasTile ? AppSpacing.sm : AppSpacing.md)
        .padding(.trailing, AppSpacing.md)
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

    private func strong(_ text: String) -> some View {
        Text(text)
            .appFont(.body, weight: .medium)
            .foregroundStyle(isEnabled ? AppColor.text : AppColor.textMuted)
    }
}

/// A small sheet of paper, which says that there is a receipt.
private struct ReceiptMark: View {
    var body: some View {
        Image(AppIcon.receiptPaper.resource)
            .foregroundStyle(AppColor.paper)
            .appShadow(.paper)
            .overlay {
                Image(AppIcon.receiptPaperLines.resource)
                    .foregroundStyle(AppColor.onPaper)
            }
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
                    cost(.food, "Dry food 12 kg", "Dec 21, Bella", hasReceipt: true)
                    cost(.accessory, "Leash", "Dec 3", hasReceipt: false)
                    cost(
                        .vet, "Checkup and vaccine at the clinic",
                        "Dec 18, Bartholomew the Great and Bella", hasReceipt: true)
                }
                .padding(.horizontal, AppSpacing.xs)
            }
            .padding(AppSpacing.xl)
            .background(AppColor.background)
        }

        private func cost(
            _ icon: AppIcon,
            _ title: String,
            _ detail: String,
            hasReceipt: Bool
        ) -> some View {
            ListRow(
                icon: icon, title: title, detail: detail, hasReceipt: hasReceipt,
                amount: "1,450.00", accessibilityLabel: title
            ) {}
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
