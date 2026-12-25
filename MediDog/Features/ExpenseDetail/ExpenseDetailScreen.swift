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
    let onBack: () -> Void
    let onOpenReceipt: () -> Void
    let onRetryReceipt: () -> Void
    let onEdit: () -> Void
    let onRetry: () -> Void

    @Environment(\.dynamicTypeSize) private var textSize

    var body: some View {
        ScreenLayout(minListHeight: 2 * AppTileSize.lg, isAboveTabBar: false) {
            switch state {
            case .loading:
                // Reading an expense takes no time that the user notices. The card has its height
                // from the start, so that nothing moves.
                topCard(name: " ", amount: " ", category: " ", date: " ")
                Color.clear
            case .content(let content):
                topCard(
                    name: content.details.title,
                    amount: content.details.amountText,
                    category: content.details.category.name,
                    date: content.details.date.text
                )
                dogsAndReceipt(content)
            case .failed:
                TopCard(
                    name: String(localized: "common.tab.expenses"),
                    backLabel: backLabel,
                    onBack: onBack
                ) {
                    EmptyView()
                }
                InsetPanel {
                    EmptyMessage(
                        title: String(localized: "common.expenses_failed.title"),
                        text: String(localized: "common.expenses_failed.text")
                    )
                }
            }
        } bar: {
            ActionBar {
                if state == .failed {
                    AppButton(title: String(localized: "common.retry"), action: onRetry)
                } else {
                    AppButton(title: String(localized: "expense_detail.edit"), action: onEdit)
                        .disabled(state == .loading)
                }
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityAction(.escape, onBack)
    }

    private var backLabel: String { String(localized: "expense_detail.back") }

    private func topCard(
        name: String, amount: String, category: String, date: String
    ) -> some View {
        TopCard(name: name, backLabel: backLabel, onBack: onBack) {
            // An amount must never be cut off, so it gets smaller instead.
            HeadlineValue(value: amount, detail: String(localized: "common.kronor"))
                .minimumScaleFactor(0.5)
            InfoBar(values: [
                InfoBarValue(label: String(localized: "common.expense.category"), value: category),
                InfoBarValue(label: String(localized: "common.expense.date"), value: date),
            ])
        }
    }

    private func dogsAndReceipt(_ content: ExpenseDetailContent) -> some View {
        ScrollView {
            VStack(spacing: AppSpacing.lg) {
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
            .padding(.horizontal, AppSpacing.sm)
            .padding(.top, AppSpacing.lg)
            .padding(.bottom, AppSpacing.xxl)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollIndicators(.hidden)
        // Reaches the edges of the screen, the card and the bar, so that it does not cut off the
        // shadows and what scrolls disappears behind them.
        .padding(.horizontal, -AppSpacing.sm)
        .padding(.vertical, -AppSpacing.lg)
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
            ExpenseDetailScreen(
                state: state,
                onBack: {},
                onOpenReceipt: {},
                onRetryReceipt: {},
                onEdit: {},
                onRetry: {}
            )
            .background(AppColor.background)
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
