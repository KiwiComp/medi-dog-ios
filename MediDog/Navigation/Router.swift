//
//  Router.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import Observation

/// Which tab is selected and which sheet is open. No screen is pushed on top of another one yet, so
/// there is no path.
@MainActor
@Observable
final class Router {
    /// Dogs is the only tab that is built.
    private(set) var tab = AppTab.dogs
    /// Only `RootView` sets it directly, for the binding that closes the sheet.
    var sheet: Destination?

    func open(_ tab: AppTab) {
        self.tab = tab
    }

    func present(_ destination: Destination) {
        sheet = destination
    }

    func dismissSheet() {
        sheet = nil
    }
}
