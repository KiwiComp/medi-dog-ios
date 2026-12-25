//
//  ExpensesScreen.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import AppDomain
import SwiftUI

enum ExpensesState: Equatable {
    case loading
    case content(ExpensesContent)
    case failed
}

struct ExpensesContent: Equatable {
    /// In the order they are shown, with archived dogs last.
    var dogs: [Dog]
    /// The dog whose expenses are shown. `nil` for all dogs.
    var dogID: UUID?
    var month: CalendarMonth
    var isCurrentMonth: Bool
    var hasNextMonth: Bool
    /// The expenses of the month, in the order they are shown.
    var expenses: [Expense]
    /// What they cost. Only the dog's part when one dog is shown.
    var totals: ExpenseTotals

    /// An expense can only be added for an active dog.
    var hasActiveDog: Bool { dogs.contains { !$0.isArchived } }

    func dogName(id: UUID?) -> String? { dogs.first { $0.id == id }?.details.name }

    /// The day. After it, which dogs the expense is for when all dogs are shown, or the whole amount
    /// when the dog that is shown only has a part of it.
    func detail(_ details: ExpenseDetails) -> String {
        let day = details.date.dayAndMonth
        if dogID == nil {
            let title = dogs.title(ids: details.dogIDs)
            // The name of a dog keeps its capital letter in the middle of the text.
            let isAllDogs = dogs.areAllDogs(details.dogIDs)
            return "\(day), \(isAllDogs ? title.localizedLowercase : title)"
        }
        if details.dogIDs.count > 1 {
            return String(localized: "expenses.share \(day) \(details.amountText)")
        }
        return day
    }

    /// What VoiceOver reads for an expense, with words for the icons of the category and the receipt.
    func accessibilityLabel(_ expense: Expense) -> String {
        let details = expense.details
        let amount = details.amount(dogID: dogID).amountText
        var parts = [details.title, "\(amount) \(String(localized: "common.kronor"))"]
        // Without a note, the title is already the category.
        if !details.note.isEmpty { parts.append(details.category.name) }
        parts.append(detail(details))
        if expense.hasReceipt { parts.append(String(localized: "expenses.receipt")) }
        return parts.joined(separator: ", ")
    }
}

struct ExpensesScreen: View {
    let state: ExpensesState
    /// `nil` for all dogs.
    let onSelectDog: (UUID?) -> Void
    let onPreviousMonth: () -> Void
    let onNextMonth: () -> Void
    let onCurrentMonth: () -> Void
    let onNewDog: () -> Void
    /// Has the dog that is shown, or `nil` when it is all dogs.
    let onNewExpense: (UUID?) -> Void
    let onOpenExpense: (UUID) -> Void
    let onRetry: () -> Void

    @ScaledMetric(relativeTo: .body) private var rowHeight = AppControlSize.row

    var body: some View {
        ScreenLayout(minListHeight: 2 * (rowHeight + AppSpacing.sm)) {
            switch state {
            case .loading:
                title
                InsetPanel {
                    ProgressView()
                        .tint(AppColor.textSecondary)
                        .frame(maxHeight: .infinity)
                }
            case .content(let content) where content.dogs.isEmpty:
                title
                message("expenses.no_dogs.title", "expenses.no_dogs.text")
            case .content(let content):
                topCard(content)
                if !content.totals.categories.isEmpty {
                    CategoryBars(categories: content.totals.categories)
                }
                ExpenseList(content: content, onOpenExpense: onOpenExpense)
            case .failed:
                title
                message("common.expenses_failed.title", "common.expenses_failed.text")
            }
        } bar: {
            ActionBar {
                switch state {
                case .loading:
                    newExpense(dogID: nil)
                case .content(let content) where content.hasActiveDog:
                    newExpense(dogID: content.dogID)
                case .content:
                    AppButton(
                        title: String(localized: "common.dog.new"),
                        icon: .plus,
                        style: .inset,
                        action: onNewDog
                    )
                case .failed:
                    AppButton(title: String(localized: "common.retry"), action: onRetry)
                }
            }
        }
    }

    private var title: some View {
        TopCard(title: String(localized: "common.tab.expenses"))
    }

    private func message(
        _ title: LocalizedStringResource,
        _ text: LocalizedStringResource
    ) -> some View {
        InsetPanel {
            EmptyMessage(title: String(localized: title), text: String(localized: text))
        }
    }

    private func newExpense(dogID: UUID?) -> some View {
        AppButton(title: String(localized: "expenses.new"), icon: .plus, style: .inset) {
            onNewExpense(dogID)
        }
    }

    private func topCard(_ content: ExpensesContent) -> some View {
        TopCard(title: String(localized: "common.tab.expenses")) {
            DropdownField<UUID?>(
                title: content.dogName(id: content.dogID) ?? allDogs,
                label: String(localized: "expenses.filter"),
                options: [DropdownOption(id: nil, title: allDogs)]
                    + content.dogs.map { DropdownOption($0, id: $0.id) },
                selection: .some(content.dogID),
                search: .dogs,
                onSelect: onSelectDog
            )
        } content: {
            // An amount must never be cut off, so it gets smaller instead.
            HeadlineValue(
                value: content.totals.amount.amountText,
                detail: String(localized: "common.kronor")
            )
            .minimumScaleFactor(0.5)
            InfoBar(
                label: String(content.month.year),
                value: content.month.title,
                isLarge: true
            ) {
                if !content.isCurrentMonth {
                    AppButton(
                        title: String(localized: "expenses.month.current"),
                        style: .link,
                        size: .small,
                        action: onCurrentMonth
                    )
                }
                PairButton(
                    kind: .previousNext,
                    leading: PairButton.Side(
                        label: String(localized: "expenses.month.previous"),
                        action: onPreviousMonth
                    ),
                    trailing: PairButton.Side(
                        label: String(localized: "expenses.month.next"),
                        isEnabled: content.hasNextMonth,
                        action: onNextMonth
                    )
                )
            }
        }
    }

    private var allDogs: String { String(localized: "common.dog.all") }
}

private struct ExpenseList: View {
    let content: ExpensesContent
    let onOpenExpense: (UUID) -> Void

    var body: some View {
        InsetPanel {
            if content.expenses.isEmpty {
                EmptyMessage(
                    title: String(localized: "expenses.empty_month \(content.month.name)"))
            } else {
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(content.expenses) { expense in
                            ListRow(
                                icon: expense.details.category.icon,
                                title: expense.details.title,
                                detail: content.detail(expense.details),
                                hasReceipt: expense.hasReceipt,
                                amount: expense.details.amount(dogID: content.dogID).amountText,
                                accessibilityLabel: content.accessibilityLabel(expense)
                            ) { onOpenExpense(expense.id) }
                        }
                    }
                    .padding(.horizontal, AppSpacing.xs)
                    .padding(.vertical, AppSpacing.sm)
                }
                .scrollBounceBehavior(.basedOnSize)
                .scrollIndicators(.hidden)
                .frame(maxHeight: .infinity)
                // Another list starts at the top.
                .id(content.dogID)
                .id(content.month)
            }
        }
    }
}

#if DEBUG
    private struct ExpensesScreenPreview: View {
        let state: ExpensesState

        var body: some View {
            ExpensesScreen(
                state: state,
                onSelectDog: { _ in },
                onPreviousMonth: {},
                onNextMonth: {},
                onCurrentMonth: {},
                onNewDog: {},
                onNewExpense: { _ in },
                onOpenExpense: { _ in },
                onRetry: {}
            )
            .background(AppColor.background)
            .dropdownMenuHost()
        }
    }

    extension ExpensesState {
        /// - Parameter dog: The position of the dog that is shown, or `nil` for all dogs.
        fileprivate static func example(
            dog: Int? = nil,
            numberOfExpenses: Int = 5,
            isCurrentMonth: Bool = true,
            hasOnlyArchivedDogs: Bool = false
        ) -> ExpensesState {
            let dogs = ["Bella", "Sigge"].map { name in
                Dog(
                    details: DogDetails(name: name),
                    createdAt: .distantPast,
                    archivedDate: hasOnlyArchivedDogs ? .distantPast : nil,
                    updatedAt: .distantPast
                )
            }
            let examples: [(note: String, category: ExpenseCategory, amount: Decimal)] = [
                ("Dry food 12 kg", .food, 689.5), ("Checkup and vaccine", .vet, 1450),
                ("Allergy tablets", .medicine, 214), ("", .accessories, 149),
                ("Insurance", .insurance, 329),
            ]
            let month = CalendarMonth(
                CalendarDay(year: 2026, month: isCurrentMonth ? 12 : 11, day: 1))
            let expenses = (0..<numberOfExpenses).map { index in
                let example = examples[index % examples.count]
                return Expense(
                    details: ExpenseDetails(
                        amount: example.amount,
                        category: example.category,
                        // The first one is for both dogs.
                        dogIDs: index == 0
                            ? Set(dogs.map(\.id)) : [dogs[dog ?? index % 2].id],
                        date: CalendarDay(year: 2026, month: month.month, day: 24 - index),
                        note: example.note
                    ),
                    hasReceipt: index < 2,
                    createdAt: .distantPast,
                    updatedAt: .distantPast
                )
            }
            return .content(
                ExpensesContent(
                    dogs: dogs,
                    dogID: dog.map { dogs[$0].id },
                    month: month,
                    isCurrentMonth: isCurrentMonth,
                    hasNextMonth: !isCurrentMonth,
                    expenses: expenses,
                    totals: expenses.totals(month: month, dogID: dog.map { dogs[$0].id })
                )
            )
        }

        fileprivate static let noDogs = ExpensesState.content(
            ExpensesContent(
                dogs: [],
                month: CalendarMonth(CalendarDay(year: 2026, month: 12, day: 1)),
                isCurrentMonth: true,
                hasNextMonth: false,
                expenses: [],
                totals: [Expense]().totals(
                    month: CalendarMonth(CalendarDay(year: 2026, month: 12, day: 1)), dogID: nil)
            )
        )
    }

    #Preview("Light") {
        ExpensesScreenPreview(state: .example())
            .preferredColorScheme(.light)
    }

    #Preview("Dark") {
        ExpensesScreenPreview(state: .example())
            .preferredColorScheme(.dark)
    }

    #Preview("Large text") {
        ExpensesScreenPreview(state: .example())
            .dynamicTypeSize(.accessibility3)
    }

    #Preview("One dog, many expenses") {
        ExpensesScreenPreview(state: .example(dog: 0, numberOfExpenses: 20))
    }

    #Preview("Earlier month, empty") {
        ExpensesScreenPreview(state: .example(numberOfExpenses: 0, isCurrentMonth: false))
    }

    #Preview("Only archived dogs") {
        ExpensesScreenPreview(state: .example(hasOnlyArchivedDogs: true))
    }

    #Preview("No dogs") {
        ExpensesScreenPreview(state: .noDogs)
    }

    #Preview("Loading") {
        ExpensesScreenPreview(state: .loading)
    }

    #Preview("Failed") {
        ExpensesScreenPreview(state: .failed)
    }
#endif
