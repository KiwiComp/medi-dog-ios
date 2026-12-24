//
//  DropdownMenu.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import SwiftUI

struct DropdownOption<ID: Hashable>: Identifiable {
    let id: ID
    let title: String
    /// Shown muted after the title, which also becomes muted. For a dog that is archived.
    var note: String? = nil
    /// Shown before the title. For an expense category.
    var icon: AppIcon? = nil
}

/// The texts of the search field in a `DropdownMenu`.
struct DropdownSearch {
    let placeholder: String
    let noResults: String
}

/// The list that a `DropdownField` opens.
struct DropdownMenu<ID: Hashable>: View {
    let options: [DropdownOption<ID>]
    let selections: Set<ID>
    /// Adds a search field when there are more than eight options.
    var search: DropdownSearch? = nil
    let onSelect: (ID) -> Void

    @State private var query = ""
    @FocusState private var isSearching: Bool
    @State private var rowHeight = AppControlSize.sm

    var body: some View {
        let matches = options.matching(query)
        VStack(spacing: AppSpacing.sm) {
            if let search, options.count > 8 {
                searchField(search)
            }
            if matches.isEmpty, let search {
                Text(search.noResults)
                    .appFont(.caption)
                    .foregroundStyle(AppColor.textSecondary)
                    .padding(.horizontal, AppSpacing.md)
                    .padding(.vertical, AppSpacing.sm)
                    .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                ViewThatFits(in: .vertical) {
                    rows(matches)
                    ScrollView { rows(matches) }
                        .scrollIndicators(.hidden)
                }
                .limitedSize(maxHeight: maxListHeight)
            }
        }
        .padding(AppSpacing.sm)
        .appSurface(
            RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous),
            fill: AppColor.popup,
            shadow: .popup
        )
    }

    /// Six and a half rows, so that it shows that there are more.
    private var maxListHeight: CGFloat { 6.5 * rowHeight + 6 * AppSpacing.xxs }

    private func searchField(_ search: DropdownSearch) -> some View {
        TextField(
            text: $query,
            prompt: Text(search.placeholder).foregroundStyle(AppColor.textMuted)
        ) {
            Text(search.placeholder)
        }
        .focused($isSearching)
        .autocorrectionDisabled()
        .appFont(.body, weight: .medium)
        .foregroundStyle(AppColor.text)
        .tint(AppColor.text)
        .padding(.horizontal, AppSpacing.lg)
        .frame(minHeight: AppControlSize.sm)
        .appSurface(Capsule(), fill: AppColor.inset, shadow: .inset)
        .contentShape(Capsule())
        .onTapGesture { isSearching = true }
    }

    private func rows(_ options: [DropdownOption<ID>]) -> some View {
        VStack(spacing: AppSpacing.xxs) {
            ForEach(options) { option in
                Button {
                    onSelect(option.id)
                } label: {
                    DropdownMenuRow(
                        title: option.title,
                        note: option.note,
                        icon: option.icon,
                        isSelected: selections.contains(option.id)
                    )
                }
                .buttonStyle(.pressed)
                .accessibilityAddTraits(selections.contains(option.id) ? .isSelected : [])
                .onGeometryChange(for: CGFloat.self, of: \.size.height) { rowHeight = $0 }
            }
        }
    }
}

extension DropdownMenu {
    /// A menu with at most one selected option.
    init(
        options: [DropdownOption<ID>],
        selection: ID?,
        search: DropdownSearch? = nil,
        onSelect: @escaping (ID) -> Void
    ) {
        self.init(
            options: options,
            selections: selection.map { [$0] } ?? [],
            search: search,
            onSelect: onSelect
        )
    }
}

extension Array {
    /// The options whose title contains the text, whatever case it has. All of them without a text.
    func matching<ID>(_ query: String) -> [DropdownOption<ID>] where Element == DropdownOption<ID> {
        let query = query.trimmingCharacters(in: .whitespacesAndNewlines)
        return query.isEmpty ? self : filter { $0.title.localizedStandardContains(query) }
    }
}

private struct DropdownMenuRow: View {
    let title: String
    let note: String?
    let icon: AppIcon?
    let isSelected: Bool

    var body: some View {
        HStack(spacing: AppSpacing.sm) {
            if let icon {
                Image(icon.resource)
                    .accessibilityHidden(true)
            }
            Text(title)
                .appFont(.body, weight: isSelected ? .semibold : .medium)
                .frame(maxWidth: .infinity, alignment: .leading)
            if let note {
                Text(note)
                    .appFont(.caption)
                    .layoutPriority(1)
            }
            if isSelected {
                Image(AppIcon.check.resource)
                    .accessibilityHidden(true)
            }
        }
        .lineLimit(1)
        .foregroundStyle(note == nil ? AppColor.text : AppColor.textMuted)
        .padding(.horizontal, AppSpacing.md)
        .frame(minHeight: AppControlSize.sm)
        .background {
            if isSelected {
                RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                    .fill(AppColor.highlight)
            }
        }
        .contentShape(Rectangle())
    }
}

#if DEBUG
    /// Every state of `DropdownMenu`, for previews. The state without results needs a search, so it
    /// is in the interactive preview of `DropdownField`.
    struct DropdownMenuStates: View {
        static let names = [
            "Bella", "Sigge", "Ajax", "Doris", "Elsa", "Frasse", "Gizmo", "Harry", "Iris",
        ]

        var body: some View {
            VStack(spacing: AppSpacing.xxxl) {
                DropdownMenu(
                    options: [
                        DropdownOption(id: 0, title: "Bella"),
                        DropdownOption(id: 1, title: "Molly", note: "Archived"),
                        DropdownOption(id: 2, title: "Svea", note: "Archived"),
                    ],
                    selection: 2
                ) { _ in }
                DropdownMenu(
                    options: [
                        DropdownOption(id: 0, title: "Vet", icon: .vet),
                        DropdownOption(id: 1, title: "Food", icon: .food),
                    ],
                    selection: 1
                ) { _ in }
                DropdownMenu(
                    options: [
                        DropdownOption(id: 0, title: "All dogs"),
                        DropdownOption(id: 1, title: "Bella"),
                        DropdownOption(id: 2, title: "Sigge"),
                        DropdownOption(id: 3, title: "Molly", note: "Archived"),
                    ],
                    selections: [1, 3]
                ) { _ in }
                DropdownMenu(
                    options: Self.names.map { DropdownOption(id: $0, title: $0) },
                    selection: "Bella",
                    search: DropdownSearch(
                        placeholder: "Search dogs", noResults: "No dog with that name.")
                ) { _ in }
            }
            .frame(width: AppWidth.xxl)
            .padding(AppSpacing.xxxl)
            .frame(maxWidth: .infinity)
            .background(AppColor.background)
        }
    }

    #Preview("Light") {
        ScrollView { DropdownMenuStates() }
            .background(AppColor.background)
            .preferredColorScheme(.light)
    }

    #Preview("Dark") {
        ScrollView { DropdownMenuStates() }
            .background(AppColor.background)
            .preferredColorScheme(.dark)
    }

    #Preview("Large text") {
        ScrollView { DropdownMenuStates() }
            .background(AppColor.background)
            .dynamicTypeSize(.accessibility3)
    }
#endif
