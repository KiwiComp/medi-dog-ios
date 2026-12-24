//
//  DogsScreen.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import AppDomain
import SwiftUI

enum DogsState: Equatable {
    case loading
    case content(DogsContent)
    case failed
}

struct DogsContent: Equatable {
    /// In the order they are shown, with archived dogs last.
    var dogs: [Dog]
    /// `nil` only when there are no dogs.
    var selectedID: UUID?
    var today: CalendarDay
    /// `nil` until they have been read.
    var expenses: [Expense]? = nil

    var selected: Dog? { dogs.first { $0.id == selectedID } }

    /// How many expenses the selected dog has this month. `nil` until it is known.
    var numberOfExpenses: Int? {
        guard let selectedID else { return nil }
        return expenses?.count(month: CalendarMonth(today), dogID: selectedID)
    }
}

struct DogsScreen: View {
    let state: DogsState
    let onSelectDog: (UUID) -> Void
    let onNewDog: () -> Void
    let onEditDog: (UUID) -> Void
    let onArchiveDog: (UUID) -> Void
    let onRestoreDog: (UUID) -> Void
    let onOpenExpenses: (UUID) -> Void
    let onRetry: () -> Void

    var body: some View {
        ScreenLayout {
            switch state {
            case .loading:
                title
                InsetPanel {
                    ProgressView()
                        .tint(AppColor.textSecondary)
                        .frame(maxHeight: .infinity)
                }
            case .content(let content):
                if let dog = content.selected {
                    topCard(dog, content: content)
                    DogStrip(content: content, onSelectDog: onSelectDog)
                    DogShortcuts(
                        dog: dog,
                        today: content.today,
                        numberOfExpenses: content.numberOfExpenses
                    ) { onOpenExpenses(dog.id) }
                } else {
                    title
                    message("dogs.empty.title", "dogs.empty.text")
                }
            case .failed:
                title
                message("common.dogs_failed.title", "common.dogs_failed.text")
            }
        } bar: {
            switch state {
            case .loading, .content:
                ActionBar {
                    AppButton(
                        title: String(localized: "common.dog.new"),
                        icon: .plus,
                        style: .inset,
                        action: onNewDog
                    )
                }
            case .failed:
                ActionBar {
                    AppButton(title: String(localized: "common.retry"), action: onRetry)
                }
            }
        }
    }

    private var title: some View {
        TopCard(title: String(localized: "common.tab.dogs"))
    }

    private func message(
        _ title: LocalizedStringResource,
        _ text: LocalizedStringResource
    ) -> some View {
        InsetPanel {
            EmptyMessage(title: String(localized: title), text: String(localized: text))
        }
    }

    private func topCard(_ dog: Dog, content: DogsContent) -> some View {
        TopCard(title: String(localized: "common.tab.dogs")) {
            DropdownField(
                title: String(localized: "dogs.switch"),
                options: content.dogs.map { DropdownOption($0, id: $0.id) },
                selection: dog.id,
                search: .dogs,
                onSelect: onSelectDog
            )
        } content: {
            HeadlineValue(value: dog.details.name, detail: dog.summary(today: content.today))
            InfoBar(
                label: String(localized: "dogs.born"),
                value: dog.details.birthDate?.text ?? String(localized: "dogs.born.unknown")
            ) {
                if dog.isArchived {
                    AppButton(title: String(localized: "dogs.restore"), size: .small) {
                        onRestoreDog(dog.id)
                    }
                } else {
                    IconButton(icon: .pencil, label: String(localized: "dogs.edit")) {
                        onEditDog(dog.id)
                    }
                    IconButton(icon: .archive, label: String(localized: "dogs.archive")) {
                        onArchiveDog(dog.id)
                    }
                }
            }
        }
    }
}

/// A row with all dogs that scrolls sideways.
private struct DogStrip: View {
    let content: DogsContent
    let onSelectDog: (UUID) -> Void

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal) {
                HStack(alignment: .top, spacing: AppSpacing.md) {
                    ForEach(content.dogs) { dog in
                        DogCard(
                            name: dog.details.name,
                            detail: dog.status(today: content.today),
                            face: dog.details.face,
                            isSelected: dog.id == content.selectedID,
                            isArchived: dog.isArchived
                        ) { onSelectDog(dog.id) }
                    }
                }
            }
            .contentMargins(.horizontal, AppSpacing.sm, for: .scrollContent)
            .scrollIndicators(.hidden)
            // The shadows of the cards are outside the row.
            .scrollClipDisabled()
            .onChange(of: content.selectedID) { _, id in
                // An optional id does not match the id of any card.
                guard let id else { return }
                withAnimation { proxy.scrollTo(id, anchor: .center) }
            }
        }
        // Reaches the edges of the screen, so that cards do not disappear before them.
        .padding(.horizontal, -AppSpacing.sm)
    }
}

/// The way to the dog's expenses, medications and next event. Only the expenses are built yet.
private struct DogShortcuts: View {
    let dog: Dog
    let today: CalendarDay
    let numberOfExpenses: Int?
    let onOpenExpenses: () -> Void

    var body: some View {
        InsetPanel {
            VStack(spacing: 0) {
                Spacer(minLength: 0)
                ListRow(label: expensesLabel, value: expensesValue, action: onOpenExpenses)
                Spacer(minLength: 0)
                ForEach(comingLabels, id: \.self) { label in
                    ListRow(label: label, value: String(localized: "dogs.shortcut.coming_soon")) {}
                        .disabled(true)
                    Spacer(minLength: 0)
                }
            }
            .padding(AppSpacing.xs)
        }
    }

    private var expensesLabel: String {
        dog.isArchived
            ? String(localized: "common.tab.expenses")
            : String(localized: "dogs.shortcut.expenses \(today.monthName)")
    }

    private var expensesValue: String {
        if dog.isArchived { return String(localized: "dogs.shortcut.history") }
        return switch numberOfExpenses {
        // A space keeps the height of the row.
        case nil: " "
        case 0: String(localized: "dogs.shortcut.no_expenses")
        case let number?: String(localized: "dogs.shortcut.expense_count \(number)")
        }
    }

    private var comingLabels: [String] {
        [
            String(localized: "dogs.shortcut.medications"),
            dog.isArchived
                ? String(localized: "common.tab.calendar")
                : String(localized: "dogs.shortcut.next_event"),
        ]
    }
}

extension Dog {
    /// The age, or that the dog is archived. Empty when the age is not known.
    fileprivate func status(today: CalendarDay) -> String {
        if isArchived { return String(localized: "common.dog.archived") }
        return details.birthDate.flatMap { DogAge(birthDate: $0, today: today)?.text } ?? ""
    }

    /// The age and the weight, or that the dog is archived.
    fileprivate func summary(today: CalendarDay) -> String {
        if isArchived { return status(today: today) }
        let weight = details.weight.map { String(localized: "dogs.weight \($0.formatted())") }
        return [status(today: today), weight ?? ""].filter { !$0.isEmpty }.joined(separator: ", ")
    }
}

#if DEBUG
    private struct DogsScreenPreview: View {
        let state: DogsState

        var body: some View {
            DogsScreen(
                state: state,
                onSelectDog: { _ in },
                onNewDog: {},
                onEditDog: { _ in },
                onArchiveDog: { _ in },
                onRestoreDog: { _ in },
                onOpenExpenses: { _ in },
                onRetry: {}
            )
            .background(AppColor.background)
        }
    }

    extension DogsState {
        fileprivate static func example(selected: Int) -> DogsState {
            let details = [
                DogDetails(
                    name: "Bella", birthDate: CalendarDay(year: 2020, month: 5, day: 14),
                    weight: 24.5),
                DogDetails(name: "Sigge", face: .pointed),
                DogDetails(
                    name: "Molly", birthDate: CalendarDay(year: 2015, month: 3, day: 8), weight: 18,
                    face: .folded),
            ]
            let dogs = details.map { details in
                Dog(
                    details: details,
                    createdAt: .distantPast,
                    archivedDate: details.name == "Molly" ? .distantPast : nil,
                    updatedAt: .distantPast
                )
            }
            return .content(
                DogsContent(
                    dogs: dogs,
                    selectedID: dogs[selected].id,
                    today: CalendarDay(year: 2026, month: 12, day: 24),
                    expenses: [
                        Expense(
                            details: ExpenseDetails(
                                amount: 149,
                                category: .accessories,
                                dogIDs: [dogs[0].id],
                                date: CalendarDay(year: 2026, month: 12, day: 3)
                            ),
                            createdAt: .distantPast,
                            updatedAt: .distantPast
                        )
                    ]
                )
            )
        }

        fileprivate static let empty = DogsState.content(
            DogsContent(dogs: [], today: CalendarDay(year: 2026, month: 12, day: 24)))
    }

    #Preview("Light") {
        DogsScreenPreview(state: .example(selected: 0))
            .preferredColorScheme(.light)
    }

    #Preview("Dark") {
        DogsScreenPreview(state: .example(selected: 0))
            .preferredColorScheme(.dark)
    }

    #Preview("Large text") {
        DogsScreenPreview(state: .example(selected: 0))
            .dynamicTypeSize(.accessibility3)
    }

    #Preview("No birth date") {
        DogsScreenPreview(state: .example(selected: 1))
    }

    #Preview("Archived") {
        DogsScreenPreview(state: .example(selected: 2))
    }

    #Preview("No dogs") {
        DogsScreenPreview(state: .empty)
    }

    #Preview("Loading") {
        DogsScreenPreview(state: .loading)
    }

    #Preview("Failed") {
        DogsScreenPreview(state: .failed)
    }
#endif
