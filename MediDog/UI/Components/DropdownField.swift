//
//  DropdownField.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import SwiftUI
import UIKit

/// The button that opens a `DropdownMenu`. The menu is shown by the nearest `dropdownMenuHost`.
///
/// It closes the keyboard, so that there is space for the menu.
struct DropdownField<ID: Hashable>: View {
    enum Size {
        /// As wide as its title, up to a limit. For choosing the dog that a tab is about.
        case small
        /// Fills the width, in a form. The title is muted until something is selected.
        case regular
    }

    let title: String
    /// Shown before the title.
    var icon: AppIcon? = nil
    /// What is chosen, such as "Dog". Read by VoiceOver before the title, when the title does not
    /// say it.
    var label: String? = nil
    var size = Size.small
    let options: [DropdownOption<ID>]
    let selections: Set<ID>
    /// For choosing several options. The menu then stays open until the user taps outside it.
    var staysOpen = false
    var search: DropdownSearch? = nil
    /// Called for every tap on an option, also one that is already selected.
    let onSelect: (ID) -> Void

    @State private var isOpen = false
    @ScaledMetric(relativeTo: .body) private var maxWidth = AppWidth.xl

    var body: some View {
        Button {
            UIApplication.shared.closeKeyboard()
            isOpen.toggle()
        } label: {
            switch size {
            case .small:
                content
                    .frame(minHeight: AppControlSize.sm)
                    .limitedSize(maxWidth: maxWidth)
                    .appSurface(Capsule(), fill: AppColor.raised, shadow: .raisedSmall)
                    .contentShape(Capsule())
            case .regular:
                content
                    .frame(minHeight: AppControlSize.md)
                    .appSurface(Capsule(), fill: AppColor.raised, shadow: .raised)
                    .contentShape(Capsule())
            }
        }
        .buttonStyle(.pressed)
        .accessibilityLabel(label ?? title)
        .accessibilityValue(label == nil ? "" : title)
        .anchorPreference(key: OpenDropdownMenuKey.self, value: .bounds) { button in
            isOpen
                ? OpenDropdownMenu(button: button, menu: AnyView(menu), close: close)
                : nil
        }
    }

    private var content: some View {
        HStack(spacing: AppSpacing.sm) {
            if let icon {
                Image(icon.resource)
                    .accessibilityHidden(true)
            }
            Text(title)
                .appFont(.body, weight: .medium)
                .lineLimit(1)
                .frame(maxWidth: size == .regular ? .infinity : nil, alignment: .leading)
            Image(AppIcon.chevronUpDown.resource)
                .accessibilityHidden(true)
        }
        .foregroundStyle(isMuted ? AppColor.textMuted : AppColor.text)
        .padding(.leading, AppSpacing.lg)
        .padding(.trailing, AppSpacing.md)
    }

    /// Never animated. The tap on an option brings an animation, and the menu would then be invisible
    /// but still take the next tap, which could choose another option.
    private func close() {
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction) { isOpen = false }
    }

    private var isMuted: Bool { size == .regular && selections.isEmpty }

    private var menu: some View {
        DropdownMenu(options: options, selections: selections, search: search) { id in
            if !staysOpen { close() }
            onSelect(id)
        }
    }
}

extension DropdownField {
    /// A field for choosing one option.
    init(
        title: String,
        icon: AppIcon? = nil,
        label: String? = nil,
        size: Size = .small,
        options: [DropdownOption<ID>],
        selection: ID?,
        search: DropdownSearch? = nil,
        onSelect: @escaping (ID) -> Void
    ) {
        self.init(
            title: title,
            icon: icon,
            label: label,
            size: size,
            options: options,
            selections: selection.map { [$0] } ?? [],
            search: search,
            onSelect: onSelect
        )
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
                HStack(spacing: AppSpacing.md) {
                    field("Accessories", icon: .accessory, size: .regular)
                    field("Bartholomew the Great", size: .regular)
                }
                field("Choose", size: .regular, selection: nil)
            }
            .padding(AppSpacing.xl)
            .frame(maxWidth: .infinity)
            .background(AppColor.background)
        }

        private func field(
            _ title: String,
            icon: AppIcon? = nil,
            size: DropdownField<Int>.Size = .small,
            selection: Int? = 0
        ) -> some View {
            DropdownField(
                title: title,
                icon: icon,
                size: size,
                options: [DropdownOption(id: 0, title: "Bella")],
                selection: selection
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

    #Preview("Several, interactive") {
        @Previewable @State var names: Set = ["Bella"]
        DropdownField(
            title: names.isEmpty ? "Choose" : names.sorted().joined(separator: ", "),
            size: .regular,
            options: DropdownMenuStates.names.prefix(3).map { DropdownOption(id: $0, title: $0) },
            selections: names,
            staysOpen: true
        ) { names.formSymmetricDifference([$0]) }
        .padding(AppSpacing.xl)
        .frame(maxHeight: .infinity, alignment: .top)
        .background(AppColor.background)
        .dropdownMenuHost()
    }
#endif
