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

    /// What each dog's part of the amount is. Empty for a single dog, which has all of it.
    var shares: [InfoBarValue] {
        guard details.dogIDs.count > 1 else { return [] }
        return dogs.compactMap { dog in
            details.share(dogID: dog.id).map {
                InfoBarValue(label: dog.details.name, value: $0.amountText)
            }
        }
    }
}

struct ExpenseDetailScreen: View {
    let state: ExpenseDetailState
    let onEdit: () -> Void
    let onRetry: () -> Void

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
                detail: String(localized: "expense_detail.kronor")
            ) {
                VStack(spacing: AppSpacing.md) {
                    InfoBar(values: [
                        InfoBarValue(
                            label: String(localized: "common.expense.category"),
                            value: content.details.category.name
                        ),
                        InfoBarValue(
                            label: String(localized: "common.expense.date"),
                            value: content.details.date.text
                        ),
                        InfoBarValue(
                            label: content.details.dogIDs.count > 1
                                ? String(localized: "common.expense.dogs")
                                : String(localized: "common.expense.dog"),
                            // The names of several dogs are shown with their parts below.
                            value: content.dogs.title(
                                ids: content.details.dogIDs, isShort: true)
                        ),
                    ])
                    shares(content.shares)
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

    /// No more than three next to each other, so that the amounts fit.
    private func shares(_ shares: [InfoBarValue]) -> some View {
        ForEach(Array(stride(from: 0, to: shares.count, by: 3)), id: \.self) { start in
            InfoBar(values: Array(shares[start..<min(start + 3, shares.count)]))
        }
    }

    private var editButton: some View {
        AppButton(title: String(localized: "expense_detail.edit"), action: onEdit)
    }
}

#if DEBUG
    private struct ExpenseDetailScreenPreview: View {
        let state: ExpenseDetailState

        var body: some View {
            AppColor.background
                .ignoresSafeArea()
                .sheet(isPresented: .constant(true)) {
                    ExpenseDetailScreen(state: state, onEdit: {}, onRetry: {})
                }
        }
    }

    extension ExpenseDetailState {
        fileprivate static func example(
            note: String = "Checkup and vaccine",
            category: ExpenseCategory = .vet,
            dogs names: [String] = ["Bella"]
        ) -> ExpenseDetailState {
            let dogs = names.map { name in
                Dog(
                    details: DogDetails(name: name),
                    createdAt: .distantPast,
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
                    dogs: dogs
                )
            )
        }
    }

    #Preview("Light") {
        ExpenseDetailScreenPreview(state: .example())
            .preferredColorScheme(.light)
    }

    #Preview("Dark") {
        ExpenseDetailScreenPreview(state: .example())
            .preferredColorScheme(.dark)
    }

    #Preview("Large text") {
        ExpenseDetailScreenPreview(state: .example())
            .dynamicTypeSize(.accessibility3)
    }

    #Preview("Long name, no note") {
        ExpenseDetailScreenPreview(
            state: .example(note: "", category: .accessories, dogs: ["Bartholomew the Great"]))
    }

    #Preview("Two dogs") {
        ExpenseDetailScreenPreview(state: .example(category: .food, dogs: ["Bella", "Sigge"]))
    }

    #Preview("Four dogs") {
        ExpenseDetailScreenPreview(
            state: .example(category: .food, dogs: ["Bella", "Sigge", "Molly", "Ajax"]))
    }

    #Preview("Loading") {
        ExpenseDetailScreenPreview(state: .loading)
    }

    #Preview("Failed") {
        ExpenseDetailScreenPreview(state: .failed)
    }
#endif
