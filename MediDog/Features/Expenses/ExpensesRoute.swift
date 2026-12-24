//
//  ExpensesRoute.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import AppDomain
import SwiftUI

struct ExpensesRoute: View {
    @State private var viewModel: ExpensesViewModel
    @State private var attempt = 0
    @Environment(\.scenePhase) private var scenePhase
    private let requestedDogID: UUID?
    private let onShowedDog: () -> Void
    private let onNewDog: () -> Void
    private let onNewExpense: (UUID?) -> Void
    private let onOpenExpense: (UUID) -> Void

    /// - Parameter requestedDogID: A dog that the user has asked to see the expenses of, somewhere
    ///   else in the app. It is shown once, and then `onShowedDog` is called.
    init(
        dogRepository: any DogRepository,
        expenseRepository: any ExpenseRepository,
        now: @escaping () -> Date,
        requestedDogID: UUID?,
        onShowedDog: @escaping () -> Void,
        onNewDog: @escaping () -> Void,
        onNewExpense: @escaping (UUID?) -> Void,
        onOpenExpense: @escaping (UUID) -> Void
    ) {
        self.viewModel = ExpensesViewModel(
            dogRepository: dogRepository, expenseRepository: expenseRepository, now: now)
        self.requestedDogID = requestedDogID
        self.onShowedDog = onShowedDog
        self.onNewDog = onNewDog
        self.onNewExpense = onNewExpense
        self.onOpenExpense = onOpenExpense
    }

    var body: some View {
        ExpensesScreen(
            state: viewModel.state,
            onSelectDog: { viewModel.select(dogID: $0) },
            onPreviousMonth: { viewModel.showPreviousMonth() },
            onNextMonth: { viewModel.showNextMonth() },
            onCurrentMonth: { viewModel.showCurrentMonth() },
            onNewDog: onNewDog,
            onNewExpense: onNewExpense,
            onOpenExpense: onOpenExpense,
            onRetry: { attempt += 1 }
        )
        .task(id: attempt) { await viewModel.observe() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { viewModel.refreshToday() }
        }
        .onChange(of: requestedDogID, initial: true) { _, dogID in
            guard let dogID else { return }
            viewModel.showCurrentMonth(dogID: dogID)
            onShowedDog()
        }
    }
}
