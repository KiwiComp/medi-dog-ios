//
//  TabBar.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import SwiftUI

/// The tabs at the bottom of the app. The tabs share the width equally.
struct TabBar<ID: Hashable>: View {
    struct Item: Identifiable {
        let id: ID
        let title: String
        let icon: AppIcon
        /// Shown while the tab is selected.
        let selectedIcon: AppIcon
    }

    let items: [Item]
    let selection: ID
    let onSelect: (ID) -> Void

    var body: some View {
        HStack(alignment: .top, spacing: AppSpacing.xs) {
            ForEach(items) { item in
                let isSelected = item.id == selection
                Button {
                    onSelect(item.id)
                } label: {
                    VStack(spacing: AppSpacing.xs) {
                        Image((isSelected ? item.selectedIcon : item.icon).resource)
                            .accessibilityHidden(true)
                        Text(item.title)
                            .appFont(.caption, weight: isSelected ? .semibold : .regular)
                            .lineLimit(1)
                            // The four names have to share the width, however large the text is.
                            .minimumScaleFactor(0.4)
                    }
                    .foregroundStyle(isSelected ? AppColor.text : AppColor.textSecondary)
                    .frame(maxWidth: .infinity, minHeight: AppControlSize.sm)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.pressed)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isTabBar)
    }
}

#if DEBUG
    /// `TabBar` for previews.
    struct TabBarStates: View {
        @State private var selection = 3

        var body: some View {
            TabBar(
                items: [
                    TabBar.Item(
                        id: 0, title: "Medication", icon: .medicine, selectedIcon: .medicineFill),
                    TabBar.Item(
                        id: 1, title: "Expenses", icon: .receipt, selectedIcon: .receiptFill),
                    TabBar.Item(
                        id: 2, title: "Calendar", icon: .calendar, selectedIcon: .calendarFill),
                    TabBar.Item(id: 3, title: "Dogs", icon: .dogs, selectedIcon: .dogs),
                ],
                selection: selection
            ) { selection = $0 }
            .padding(AppSpacing.xl)
            .background(AppColor.background)
        }
    }

    #Preview("Light") {
        TabBarStates()
            .preferredColorScheme(.light)
    }

    #Preview("Dark") {
        TabBarStates()
            .preferredColorScheme(.dark)
    }

    #Preview("Large text") {
        TabBarStates()
            .dynamicTypeSize(.accessibility3)
    }
#endif
