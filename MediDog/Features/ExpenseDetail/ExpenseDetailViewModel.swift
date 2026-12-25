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

    /// When the expense was saved, for the photo that is shown. The photo can only be another one if
    /// the expense has been saved again.
    private var receiptDate: Date?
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

    var receipt: ExpenseReceipt {
        if case .content(let content) = state { content.receipt } else { .missing }
    }

    func observe() async {
        if state == .failed { state = .loading }
        receiptDate = nil
        do {
            // The dogs cannot change while the expense is shown, so they are only read once.
            var dogs: [Dog] = []
            for try await current in await dogRepository.observeDogs() {
                dogs = current
                break
            }
            for try await expenses in await expenseRepository.observeExpenses() {
                await show(expenses.first { $0.id == id }, dogs: dogs)
            }
        } catch {
            state = .failed
        }
    }

    /// Reads the photo. One that is already shown stays until the new one is there.
    func loadReceipt() async {
        let isShown = if case .photo = receipt { true } else { false }
        if !isShown { show(.loading) }
        do {
            let photo = try await expenseRepository.receiptPhoto(expenseID: id)
            show(photo.map { .photo($0) } ?? .missing)
        } catch {
            show(.failed)
        }
    }

    private func show(_ expense: Expense?, dogs: [Dog]) async {
        guard let expense else {
            isDeleted = true
            return
        }
        let isNewReceipt = expense.hasReceipt && expense.updatedAt != receiptDate
        receiptDate = expense.hasReceipt ? expense.updatedAt : nil
        state = .content(
            ExpenseDetailContent(
                details: expense.details,
                dogs: dogs.inDisplayOrder(),
                receipt: expense.hasReceipt ? receipt : .missing
            )
        )
        if isNewReceipt { await loadReceipt() }
    }

    private func show(_ receipt: ExpenseReceipt) {
        guard case .content(var content) = state else { return }
        content.receipt = receipt
        state = .content(content)
    }
}
