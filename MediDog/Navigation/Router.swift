//
//  Router.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import Foundation
import Observation

/// Which tab is selected, which views are open on top of the tabs and which sheet is open.
@MainActor
@Observable
final class Router {
    /// `nil` until it is known where the app starts.
    private(set) var tab: AppTab?
    /// The views that cover the tabs and the tab bar, with the one that the user sees last. The tab
    /// cannot be changed while there is one, so the tabs share the path.
    ///
    /// Only `RootView` sets it directly, for the binding that changes it when the user swipes back.
    var path: [Destination] = []
    /// Only `RootView` sets it directly, for the binding that closes the sheet.
    var sheet: Destination?
    /// The dog that the Expenses tab should show, until the tab has done it.
    private(set) var requestedExpensesDogID: UUID?

    /// Opens the tab that the app starts in. Nothing can be saved in Expenses without a dog.
    func start(hasActiveDog: Bool) {
        guard tab == nil else { return }
        tab = hasActiveDog ? .expenses : .dogs
    }

    func open(_ tab: AppTab) {
        self.tab = tab
    }

    /// Opens Expenses with one dog.
    func openExpenses(dogID: UUID) {
        requestedExpensesDogID = dogID
        open(.expenses)
    }

    func finishExpensesRequest() {
        requestedExpensesDogID = nil
    }

    /// Opens a view on top of the tabs. Does nothing if the user already sees it, as after two quick
    /// taps.
    func open(_ destination: Destination) {
        guard path.last != destination else { return }
        path.append(destination)
    }

    /// Goes back from a view, and from everything that has been opened from it. Does nothing if it
    /// is already closed.
    func close(_ destination: Destination) {
        guard let index = path.lastIndex(of: destination) else { return }
        path.removeSubrange(index...)
    }

    func present(_ destination: Destination) {
        sheet = destination
    }

    func dismissSheet() {
        sheet = nil
    }

    /// Opens the sheet for an expense again after the app has been closed, with the same views below
    /// it as when the user opened it.
    ///
    /// - Parameter expenseID: `nil` for a new expense.
    func reopenExpenseForm(expenseID: UUID?) {
        open(.expenses)
        if let expenseID {
            open(.expense(expenseID))
            present(.editExpense(expenseID))
        } else {
            // The form puts back the dogs that the user had chosen.
            present(.newExpense(dogID: nil))
        }
    }
}
