//
//  ExpenseDetailViewModel.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import AppDomain
import Foundation
import Observation

@MainActor
@Observable
final class ExpenseDetailViewModel {
    private(set) var state = ExpenseDetailState.loading
    /// The expense is gone, so there is nothing to show. `state` still has it, so that nothing
    /// changes on the screen while it closes.
    private(set) var isDeleted = false

    private let id: UUID
    private let dogRepository: any DogRepository
    private let expenseRepository: any ExpenseRepository

    init(
        id: UUID,
        dogRepository: any DogRepository,
        expenseRepository: any ExpenseRepository
    ) {
        self.id = id
        self.dogRepository = dogRepository
        self.expenseRepository = expenseRepository
    }

    func observe() async {
        if state == .failed { state = .loading }
        do {
            // The dogs cannot change while the expense is shown, so they are only read once.
            var dogs: [Dog] = []
            for try await current in await dogRepository.observeDogs() {
                dogs = current
                break
            }
            for try await expenses in await expenseRepository.observeExpenses() {
                show(expenses.first { $0.id == id }, dogs: dogs)
            }
        } catch {
            state = .failed
        }
    }

    private func show(_ expense: Expense?, dogs: [Dog]) {
        guard let expense else {
            isDeleted = true
            return
        }
        state = .content(
            ExpenseDetailContent(details: expense.details, dogs: dogs.inDisplayOrder()))
    }
}
