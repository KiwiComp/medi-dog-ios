//
//  DropdownField.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import SwiftUI

/// The small button that opens a `DropdownMenu`, for choosing a dog. The menu is shown by the
/// nearest `dropdownMenuHost`.
struct DropdownField<ID: Hashable>: View {
    let title: String
    let options: [DropdownOption<ID>]
    let selection: ID?
    var search: DropdownSearch? = nil
    let onSelect: (ID) -> Void

    @State private var isOpen = false
    @ScaledMetric(relativeTo: .body) private var maxWidth = AppWidth.xl

    var body: some View {
        Button {
            isOpen.toggle()
        } label: {
            HStack(spacing: AppSpacing.sm) {
                Text(title)
                    .appFont(.body, weight: .medium)
                    .lineLimit(1)
                Image(AppIcon.chevronUpDown.resource)
                    .accessibilityHidden(true)
            }
            .foregroundStyle(AppColor.text)
            .padding(.leading, AppSpacing.lg)
            .padding(.trailing, AppSpacing.md)
            .frame(minHeight: AppControlSize.sm)
            .limitedSize(maxWidth: maxWidth)
            .appSurface(Capsule(), fill: AppColor.raised, shadow: .raisedSmall)
            .contentShape(Capsule())
        }
        .buttonStyle(.pressed)
        .anchorPreference(key: OpenDropdownMenuKey.self, value: .bounds) { button in
            isOpen
                ? OpenDropdownMenu(button: button, menu: AnyView(menu), close: { isOpen = false })
                : nil
        }
    }

    private var menu: some View {
        DropdownMenu(options: options, selection: selection, search: search) { id in
            isOpen = false
            onSelect(id)
        }
    }
}

#if DEBUG
    /// Every state of `DropdownField`, for previews. It looks the same while its menu is open.
    struct DropdownFieldStates: View {
        var body: some View {
            VStack(spacing: AppSpacing.xxl) {
                field("Switch dog")
                field("Bella")
                field("Bartholomew the Great")
            }
            .padding(AppSpacing.xl)
            .frame(maxWidth: .infinity)
            .background(AppColor.background)
        }

        private func field(_ title: String) -> some View {
            DropdownField(
                title: title,
                options: [DropdownOption(id: 0, title: "Bella")],
                selection: 0
            ) { _ in }
        }
    }

    #Preview("Light") {
        DropdownFieldStates()
            .preferredColorScheme(.light)
    }

    #Preview("Dark") {
        DropdownFieldStates()
            .preferredColorScheme(.dark)
    }

    #Preview("Large text") {
        DropdownFieldStates()
            .dynamicTypeSize(.accessibility3)
    }

    /// The menu opens below the first field and above the last one. Search for something that is not
    /// there to see the text about it.
    #Preview("Interactive") {
        @Previewable @State var name = "Bella"
        let field = DropdownField(
            title: name,
            options: DropdownMenuStates.names.map { DropdownOption(id: $0, title: $0) },
            selection: name,
            search: DropdownSearch(placeholder: "Search dogs", noResults: "No dog with that name.")
        ) { name = $0 }
        VStack {
            field.frame(maxWidth: .infinity, alignment: .trailing)
            Spacer()
            field.frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(AppSpacing.xl)
        .background(AppColor.background)
        .dropdownMenuHost()
    }
#endif
