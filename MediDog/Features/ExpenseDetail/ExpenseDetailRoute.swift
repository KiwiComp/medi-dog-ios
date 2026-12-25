//
//  ExpenseDetailRoute.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import AppDomain
import SwiftUI

/// Shows an expense, on top of the tabs.
struct ExpenseDetailRoute: View {
    @State private var viewModel: ExpenseDetailViewModel
    @State private var attempt = 0
    @State private var isReceiptOpen = false
    private let onBack: () -> Void
    private let onEdit: () -> Void
    private let onDeleted: () -> Void

    init(
        id: UUID,
        dogRepository: any DogRepository,
        expenseRepository: any ExpenseRepository,
        onBack: @escaping () -> Void,
        onEdit: @escaping () -> Void,
        onDeleted: @escaping () -> Void
    ) {
        self.viewModel = ExpenseDetailViewModel(
            id: id,
            dogRepository: dogRepository,
            expenseRepository: expenseRepository
        )
        self.onBack = onBack
        self.onEdit = onEdit
        self.onDeleted = onDeleted
    }

    var body: some View {
        ExpenseDetailScreen(
            state: viewModel.state,
            onBack: onBack,
            onOpenReceipt: { isReceiptOpen = true },
            onRetryReceipt: { Task { await viewModel.loadReceipt() } },
            onEdit: onEdit,
            onRetry: { attempt += 1 }
        )
        .task(id: attempt) { await viewModel.observe() }
        .onChange(of: viewModel.isDeleted) { _, isDeleted in
            if isDeleted { onDeleted() }
        }
        .fullScreenCover(isPresented: $isReceiptOpen) {
            if case .photo(let photo) = viewModel.receipt {
                ReceiptViewer(photo: photo) { isReceiptOpen = false }
            }
        }
    }
}
