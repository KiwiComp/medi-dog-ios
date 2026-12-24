//
//  Router.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import Foundation
import Observation

/// Which tab is selected and which sheets are open. No screen is pushed on top of another one yet,
/// so there is no path.
@MainActor
@Observable
final class Router {
    /// `nil` until it is known where the app starts.
    private(set) var tab: AppTab?
    /// Only `RootView` sets it directly, for the binding that closes the sheet.
    var sheet: Destination? {
        didSet {
            // Nothing can be above a sheet that is closed.
            if sheet == nil { upperSheet = nil }
        }
    }
    /// A sheet above `sheet`. Only `RootView` sets it directly, as above.
    var upperSheet: Destination?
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

    func present(_ destination: Destination) {
        sheet = destination
    }

    /// Opens a sheet above the one that is open. The user comes back to the first one.
    func presentAbove(_ destination: Destination) {
        upperSheet = destination
    }

    /// Closes the sheet that the user sees.
    func dismissSheet() {
        if upperSheet != nil {
            upperSheet = nil
        } else {
            sheet = nil
        }
    }

    func dismissAllSheets() {
        sheet = nil
    }
}
