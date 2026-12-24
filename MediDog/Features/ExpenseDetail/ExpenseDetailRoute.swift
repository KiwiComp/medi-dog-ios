//
//  ExpenseDetailRoute.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import AppDomain
import SwiftUI

/// The sheet that shows an expense.
struct ExpenseDetailRoute: View {
    @State private var viewModel: ExpenseDetailViewModel
    @State private var attempt = 0
    private let onEdit: () -> Void
    private let onDeleted: () -> Void

    init(
        id: UUID,
        dogRepository: any DogRepository,
        expenseRepository: any ExpenseRepository,
        onEdit: @escaping () -> Void,
        onDeleted: @escaping () -> Void
    ) {
        self.viewModel = ExpenseDetailViewModel(
            id: id, dogRepository: dogRepository, expenseRepository: expenseRepository)
        self.onEdit = onEdit
        self.onDeleted = onDeleted
    }

    var body: some View {
        ExpenseDetailScreen(
            state: viewModel.state,
            onEdit: onEdit,
            onRetry: { attempt += 1 }
        )
        .task(id: attempt) { await viewModel.observe() }
        .onChange(of: viewModel.isDeleted) { _, isDeleted in
            if isDeleted { onDeleted() }
        }
    }
}
