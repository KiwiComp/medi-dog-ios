//
//  DogsRoute.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import AppDomain
import SwiftUI

struct DogsRoute: View {
    @State private var viewModel: DogsViewModel
    @State private var attempt = 0
    @Environment(\.scenePhase) private var scenePhase
    private let onNewDog: () -> Void
    private let onEditDog: (UUID) -> Void
    private let onOpenExpenses: (UUID) -> Void

    init(
        repository: any DogRepository,
        expenseRepository: any ExpenseRepository,
        now: @escaping () -> Date,
        onNewDog: @escaping () -> Void,
        onEditDog: @escaping (UUID) -> Void,
        onOpenExpenses: @escaping (UUID) -> Void
    ) {
        self.viewModel = DogsViewModel(
            repository: repository, expenseRepository: expenseRepository, now: now)
        self.onNewDog = onNewDog
        self.onEditDog = onEditDog
        self.onOpenExpenses = onOpenExpenses
    }

    var body: some View {
        DogsScreen(
            state: viewModel.state,
            onSelectDog: { viewModel.select(id: $0) },
            onNewDog: onNewDog,
            onEditDog: onEditDog,
            onArchiveDog: { id in Task { await viewModel.archive(id: id) } },
            onRestoreDog: { id in Task { await viewModel.restore(id: id) } },
            onOpenExpenses: onOpenExpenses,
            onRetry: { attempt += 1 }
        )
        .task(id: attempt) { await viewModel.observe() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { viewModel.refreshToday() }
        }
        .userMessageAlert($viewModel.message) { Task { await viewModel.retry() } }
    }
}
