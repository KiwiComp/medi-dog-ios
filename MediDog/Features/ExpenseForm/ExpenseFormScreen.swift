//
//  ExpenseFormScreen.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import AppDomain
import SwiftUI
import UIKit

enum ExpenseFormState: Equatable {
    case loading
    /// The dogs that can be chosen, in the order they are shown.
    case editing(dogs: [Dog])
    case failed
}

struct ExpenseFormScreen: View {
    let state: ExpenseFormState
    let isNew: Bool
    @Binding var draft: ExpenseDraft
    @Binding var isDatePickerOpen: Bool
    let today: CalendarDay
    /// A photo has been chosen, but it is not in the draft yet.
    let isAddingReceipt: Bool
    /// `false` when the device has no camera.
    let canTakePhoto: Bool
    let canSave: Bool
    let onTakePhoto: () -> Void
    let onChoosePhoto: () -> Void
    /// The user does not want the receipt, or does not want to wait for it.
    let onRemoveReceipt: () -> Void
    let onOpenReceipt: () -> Void
    let onSave: () -> Void
    let onDelete: () -> Void
    let onRetry: () -> Void

    @Environment(\.dynamicTypeSize) private var textSize

    var body: some View {
        BottomSheet(title: title) {
            switch state {
            case .loading:
                // Takes its space while the expense is loading, so that nothing moves.
                form(dogs: [])
                    .opacity(0)
                    .disabled(true)
            case .editing(let dogs):
                form(dogs: dogs)
            case .failed:
                InsetPanel {
                    EmptyMessage(
                        title: String(localized: "common.expenses_failed.title"),
                        text: String(localized: "common.expenses_failed.text")
                    )
                }
            }
        } buttons: {
            if state == .failed {
                AppButton(title: String(localized: "common.retry"), action: onRetry)
            } else {
                AppButton(title: saveTitle, action: onSave)
                    .disabled(!canSave)
            }
        }
    }

    private var title: String {
        isNew
            ? String(localized: "expense_form.title.new")
            : String(localized: "expense_form.title.edit")
    }

    private var saveTitle: String {
        isNew
            ? String(localized: "expense_form.save.new")
            : String(localized: "expense_form.save.edit")
    }

    private func form(dogs: [Dog]) -> some View {
        VStack(spacing: AppSpacing.lg) {
            // The empty row for the error of the amount is part of the space between these two.
            VStack(spacing: AppSpacing.sm) {
                amount
                categoryAndDog(dogs)
            }
            date
            TextInput(
                label: String(localized: "expense_form.note"),
                text: $draft.note,
                placeholder: String(localized: "expense_form.note.placeholder")
            )
            .submitLabel(.done)
            // TextInput does not give VoiceOver its label.
            .accessibilityLabel(String(localized: "expense_form.note"))
            receipt
            if !isNew {
                AppButton(
                    title: String(localized: "expense_form.delete"),
                    style: .plainDanger,
                    size: .small,
                    action: onDelete
                )
                .padding(.vertical, -AppSpacing.sm)
            }
        }
    }

    private var amount: some View {
        MoneyField(
            label: String(localized: "expense_form.amount"),
            text: $draft.amount,
            placeholder: Self.format(0),
            error: draft.amountInput.isError
                ? String(localized: "expense_form.amount.error \(Self.format(349.5))") : nil,
            filter: MoneyInput.filtered
        )
    }

    private static func format(_ amount: Double) -> String {
        amount.formatted(.number.precision(.fractionLength(2)))
    }

    /// The largest texts do not fit next to each other.
    @ViewBuilder
    private func categoryAndDog(_ dogs: [Dog]) -> some View {
        if textSize.isAccessibilitySize {
            category
            dog(dogs)
        } else {
            ProportionalColumns(widths: [1.4, 1], spacing: AppSpacing.md) {
                category
                dog(dogs)
            }
        }
    }

    private var category: some View {
        let label = String(localized: "common.expense.category")
        return dropdown(label) {
            DropdownField(
                title: draft.category?.name ?? String(localized: "expense_form.choose"),
                icon: draft.category?.icon,
                label: label,
                size: .regular,
                options: ExpenseCategory.allCases.map {
                    DropdownOption(id: $0, title: $0.name, icon: $0.icon)
                },
                selection: draft.category
            ) { draft.category = $0 }
        }
    }

    @ViewBuilder
    private func dog(_ dogs: [Dog]) -> some View {
        let title =
            draft.dogIDs.isEmpty
            ? String(localized: "expense_form.choose")
            : dogs.title(ids: draft.dogIDs, isShort: true)
        if dogs.count > 1 {
            let label = String(localized: "expense_form.dogs")
            dropdown(label) {
                DropdownField<UUID?>(
                    title: title,
                    label: label,
                    size: .regular,
                    options: dogOptions(dogs),
                    selections: dogSelections(dogs),
                    staysOpen: true,
                    search: .dogs
                ) { id in
                    if let id { draft.toggleDog(id: id) } else { draft.toggleAllDogs(in: dogs) }
                }
            }
        } else {
            let label = String(localized: "common.expense.dog")
            dropdown(label) {
                DropdownField(
                    title: title,
                    label: label,
                    size: .regular,
                    options: dogs.map { DropdownOption($0, id: $0.id) },
                    selection: draft.dogIDs.first
                ) { draft.dogIDs = [$0] }
            }
        }
    }

    /// The dogs, after an option for all of them, which has no id.
    private func dogOptions(_ dogs: [Dog]) -> [DropdownOption<UUID?>] {
        let options = dogs.map { DropdownOption<UUID?>($0, id: $0.id) }
        guard dogs.filter({ !$0.isArchived }).count > 1 else { return options }
        return [DropdownOption(id: nil, title: String(localized: "common.dog.all"))] + options
    }

    private func dogSelections(_ dogs: [Dog]) -> Set<UUID?> {
        let selections = Set<UUID?>(draft.dogIDs)
        return dogs.areAllDogs(draft.dogIDs) ? selections.union([nil]) : selections
    }

    private func dropdown(_ label: String, field: () -> some View) -> some View {
        VStack(spacing: AppSpacing.sm) {
            // The field has the same label for VoiceOver.
            FieldHeader(label: label)
                .accessibilityHidden(true)
            field()
        }
    }

    private var date: some View {
        let lastDate = draft.lastDate(today: today)
        return VStack(spacing: AppSpacing.sm) {
            InfoBar(
                label: String(localized: "common.expense.date"),
                value: dateText,
                onTap: {
                    UIApplication.shared.closeKeyboard()
                    withAnimation { isDatePickerOpen.toggle() }
                },
                buttons: {
                    PairButton(
                        kind: .previousNext,
                        leading: PairButton.Side(
                            label: String(localized: "expense_form.date.previous")
                        ) { draft.date = draft.date.moved(by: -1) },
                        trailing: PairButton.Side(
                            label: String(localized: "expense_form.date.next"),
                            isEnabled: draft.date < lastDate
                        ) { draft.date = draft.date.moved(by: 1) }
                    )
                }
            )
            if isDatePickerOpen {
                WheelPicker(
                    date: Binding(
                        get: { draft.date },
                        set: { draft.date = $0 ?? draft.date }
                    ),
                    startDate: today,
                    years: min(today.year - 40, draft.date.year)...lastDate.year,
                    lastDate: lastDate
                )
            }
        }
    }

    private var receipt: some View {
        ReceiptPreview(
            content: isAddingReceipt ? .loading : draft.receipt.map { .photo($0) } ?? .empty,
            editing: ReceiptPreview.Editing(
                canTakePhoto: canTakePhoto,
                onTakePhoto: {
                    UIApplication.shared.closeKeyboard()
                    onTakePhoto()
                },
                onChoosePhoto: {
                    UIApplication.shared.closeKeyboard()
                    onChoosePhoto()
                },
                onRemove: onRemoveReceipt
            ),
            onOpen: {
                UIApplication.shared.closeKeyboard()
                onOpenReceipt()
            }
        )
    }

    private var dateText: String {
        if draft.date == today {
            return String(localized: "expense_form.date.today \(draft.date.dayAndMonth)")
        }
        if draft.date == today.moved(by: -1) {
            return String(localized: "expense_form.date.yesterday \(draft.date.dayAndMonth)")
        }
        return draft.date.weekdayText(today: today)
    }
}

#if DEBUG
    private struct ExpenseFormScreenPreview: View {
        var state = ExpenseFormState.editing(dogs: Self.dogs)
        var isNew = true
        @State var draft = ExpenseDraft(date: Self.today)
        @State var isDatePickerOpen = false
        var isAddingReceipt = false

        var body: some View {
            AppColor.background
                .ignoresSafeArea()
                .sheet(isPresented: .constant(true)) {
                    ExpenseFormScreen(
                        state: state,
                        isNew: isNew,
                        draft: $draft,
                        isDatePickerOpen: $isDatePickerOpen,
                        today: Self.today,
                        isAddingReceipt: isAddingReceipt,
                        canTakePhoto: true,
                        canSave: draft.details(today: Self.today) != nil,
                        onTakePhoto: {},
                        onChoosePhoto: {},
                        onRemoveReceipt: {},
                        onOpenReceipt: {},
                        onSave: {},
                        onDelete: {},
                        onRetry: {}
                    )
                }
        }

        static let today = CalendarDay(year: 2026, month: 12, day: 24)
        static let dogs = ["Bella", "Sigge"].map {
            Dog(
                details: DogDetails(name: $0), createdAt: .distantPast, archivedDate: nil,
                updatedAt: .distantPast)
        }

        static func filledIn(
            day: Int = 23, isShared: Bool = false, receipt: Data? = nil
        ) -> ExpenseDraft {
            ExpenseDraft(
                ExpenseDetails(
                    amount: 349.5,
                    category: .food,
                    dogIDs: Set(dogs.prefix(isShared ? 2 : 1).map(\.id)),
                    date: CalendarDay(year: 2026, month: 12, day: day),
                    note: "Chew bones"
                ),
                receipt: receipt,
                locale: .current
            )
        }
    }

    #Preview("New, light") {
        ExpenseFormScreenPreview()
            .preferredColorScheme(.light)
    }

    #Preview("New, dark") {
        ExpenseFormScreenPreview()
            .preferredColorScheme(.dark)
    }

    #Preview("Edit") {
        ExpenseFormScreenPreview(isNew: false, draft: ExpenseFormScreenPreview.filledIn())
    }

    #Preview("With receipt, light") {
        ExpenseFormScreenPreview(
            isNew: false, draft: ExpenseFormScreenPreview.filledIn(receipt: .exampleReceipt)
        )
        .preferredColorScheme(.light)
    }

    #Preview("With receipt, dark") {
        ExpenseFormScreenPreview(
            isNew: false, draft: ExpenseFormScreenPreview.filledIn(receipt: .exampleReceipt)
        )
        .preferredColorScheme(.dark)
    }

    #Preview("Adding receipt") {
        ExpenseFormScreenPreview(
            draft: ExpenseFormScreenPreview.filledIn(), isAddingReceipt: true)
    }

    #Preview("All dogs") {
        ExpenseFormScreenPreview(
            isNew: false, draft: ExpenseFormScreenPreview.filledIn(isShared: true))
    }

    #Preview("Date wheel") {
        ExpenseFormScreenPreview(
            draft: ExpenseFormScreenPreview.filledIn(day: 18), isDatePickerOpen: true)
    }

    #Preview("Loading") {
        ExpenseFormScreenPreview(state: .loading, isNew: false)
    }

    #Preview("Failed") {
        ExpenseFormScreenPreview(state: .failed, isNew: false)
    }

    #Preview("Large text") {
        ExpenseFormScreenPreview(isNew: false, draft: ExpenseFormScreenPreview.filledIn())
            .dynamicTypeSize(.accessibility3)
    }
#endif
