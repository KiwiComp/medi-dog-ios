//
//  ExpenseDetailScreen.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import AppDomain
import SwiftUI

enum ExpenseDetailState: Equatable {
    case loading
    case content(ExpenseDetailContent)
    case failed
}

struct ExpenseDetailContent: Equatable {
    var details: ExpenseDetails
    /// All dogs, in the order they are shown.
    var dogs: [Dog]
    var receipt = ExpenseReceipt.missing

    /// The dogs that the expense is for, in the order they are shown.
    var expenseDogs: [Dog] { dogs.filter { details.dogIDs.contains($0.id) } }

    /// How many dogs share the expense.
    var dogsLabel: String {
        let count = details.dogIDs.count
        return count > 1
            ? String(localized: "expense_detail.shared \(count)")
            : String(localized: "common.expense.dog")
    }

    /// Such as "SEK 344.75 per dog", or `nil` for a single dog, which has the whole amount.
    var amountPerDog: String? {
        guard details.dogIDs.count > 1 else { return nil }
        let amount = details.amountPerDog.currencyText
        return details.isSplitEvenly
            ? String(localized: "expense_detail.per_dog \(amount)")
            : String(localized: "expense_detail.per_dog.about \(amount)")
    }
}

/// The receipt is loaded after the rest of the expense, since a photo is large.
enum ExpenseReceipt: Equatable {
    case missing
    case loading
    case photo(Data)
    /// There is a photo, but it could not be read.
    case failed
}

struct ExpenseDetailScreen: View {
    let state: ExpenseDetailState
    let onOpenReceipt: () -> Void
    let onRetryReceipt: () -> Void
    let onEdit: () -> Void
    let onRetry: () -> Void

    @Environment(\.dynamicTypeSize) private var textSize

    var body: some View {
        switch state {
        case .loading:
            // Reading an expense takes no time that the user notices.
            BottomSheet(name: " ", value: " ", detail: "") {
                EmptyView()
            } buttons: {
                editButton.disabled(true)
            }
        case .content(let content):
            BottomSheet(
                name: content.details.title,
                value: content.details.amountText,
                detail: String(localized: "common.kronor")
            ) {
                VStack(spacing: AppSpacing.lg) {
                    InfoBar(values: [
                        InfoBarValue(
                            label: String(localized: "common.expense.category"),
                            value: content.details.category.name
                        ),
                        InfoBarValue(
                            label: String(localized: "common.expense.date"),
                            value: content.details.date.text
                        ),
                    ])
                    VStack(spacing: AppSpacing.md) {
                        FieldHeader(label: content.dogsLabel, note: content.amountPerDog)
                        dogs(content.expenseDogs)
                    }
                    ReceiptPreview(
                        content: content.receipt.previewContent,
                        onOpen: onOpenReceipt,
                        onRetry: onRetryReceipt
                    )
                }
            } buttons: {
                editButton
            }
        case .failed:
            BottomSheet(title: String(localized: "common.tab.expenses")) {
                InsetPanel {
                    EmptyMessage(
                        title: String(localized: "common.expenses_failed.title"),
                        text: String(localized: "common.expenses_failed.text")
                    )
                }
            } buttons: {
                AppButton(title: String(localized: "common.retry"), action: onRetry)
            }
        }
    }

    private func dogs(_ dogs: [Dog]) -> some View {
        let column = GridItem(.flexible(minimum: 0), spacing: AppSpacing.sm, alignment: .top)
        // With the largest texts, only a few letters of a name fit in a fourth of the width.
        let columns = Array(repeating: column, count: textSize.isAccessibilitySize ? 2 : 4)
        return LazyVGrid(columns: columns, spacing: AppSpacing.lg) {
            ForEach(dogs) { dog in
                VStack(spacing: AppSpacing.sm) {
                    DogImage(small: dog.details.face, isArchived: dog.isArchived)
                        .accessibilityHidden(true)
                    Text(dog.details.name)
                        .appFont(.caption, weight: .medium)
                        .foregroundStyle(AppColor.text)
                        .lineLimit(1)
                }
            }
        }
    }

    private var editButton: some View {
        AppButton(title: String(localized: "expense_detail.edit"), action: onEdit)
    }
}

extension ExpenseReceipt {
    fileprivate var previewContent: ReceiptPreview.Content {
        switch self {
        case .missing: .empty
        case .loading: .loading
        case .photo(let photo): .photo(photo)
        case .failed: .failed
        }
    }
}

#if DEBUG
    private struct ExpenseDetailScreenPreview: View {
        let state: ExpenseDetailState

        var body: some View {
            AppColor.background
                .ignoresSafeArea()
                .sheet(isPresented: .constant(true)) {
                    ExpenseDetailScreen(
                        state: state,
                        onOpenReceipt: {},
                        onRetryReceipt: {},
                        onEdit: {},
                        onRetry: {}
                    )
                }
        }
    }

    extension ExpenseDetailState {
        /// The last dog is archived if there are more than two.
        fileprivate static func example(
            note: String = "Checkup and vaccine",
            category: ExpenseCategory = .vet,
            dogs names: [String] = ["Bella"],
            receipt: ExpenseReceipt = .missing
        ) -> ExpenseDetailState {
            let dogs = names.enumerated().map { index, name in
                Dog(
                    details: DogDetails(name: name, face: DogFace.floppy.moved(by: index)),
                    createdAt: .distantPast,
                    archivedDate: index > 1 && index == names.count - 1 ? .distantPast : nil,
                    updatedAt: .distantPast
                )
            }
            return .content(
                ExpenseDetailContent(
                    details: ExpenseDetails(
                        amount: 1450,
                        category: category,
                        dogIDs: Set(dogs.map(\.id)),
                        date: CalendarDay(year: 2026, month: 12, day: 18),
                        note: note
                    ),
                    dogs: dogs,
                    receipt: receipt
                )
            )
        }
    }

    private let sevenDogs = ["Bella", "Sigge", "Ajax", "Doris", "Elsa", "Bartholomew", "Molly"]

    #Preview("Light") {
        ExpenseDetailScreenPreview(state: .example(category: .food, dogs: sevenDogs))
            .preferredColorScheme(.light)
    }

    #Preview("Dark") {
        ExpenseDetailScreenPreview(state: .example(category: .food, dogs: sevenDogs))
            .preferredColorScheme(.dark)
    }

    #Preview("Large text") {
        ExpenseDetailScreenPreview(state: .example(category: .food, dogs: sevenDogs))
            .dynamicTypeSize(.accessibility3)
    }

    #Preview("With receipt, light") {
        ExpenseDetailScreenPreview(state: .example(receipt: .photo(.exampleReceipt)))
            .preferredColorScheme(.light)
    }

    #Preview("With receipt, dark") {
        ExpenseDetailScreenPreview(state: .example(receipt: .photo(.exampleReceipt)))
            .preferredColorScheme(.dark)
    }

    #Preview("Loading receipt") {
        ExpenseDetailScreenPreview(state: .example(receipt: .loading))
    }

    #Preview("Receipt failed") {
        ExpenseDetailScreenPreview(state: .example(receipt: .failed))
    }

    #Preview("One dog") {
        ExpenseDetailScreenPreview(state: .example())
    }

    #Preview("Long name, no note") {
        ExpenseDetailScreenPreview(
            state: .example(note: "", category: .accessories, dogs: ["Bartholomew the Great"]))
    }

    #Preview("Two dogs") {
        ExpenseDetailScreenPreview(state: .example(category: .food, dogs: ["Bella", "Sigge"]))
    }

    #Preview("Loading") {
        ExpenseDetailScreenPreview(state: .loading)
    }

    #Preview("Failed") {
        ExpenseDetailScreenPreview(state: .failed)
    }
#endif
