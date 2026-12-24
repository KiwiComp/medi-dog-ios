//
//  RouterTests.swift
//  MediDogTests
//
//  Created by KiwiComp on 2026-12-24.
//

import Foundation
import Testing

@testable import MediDog

@MainActor
struct RouterTests {
    @Test(arguments: [(true, AppTab.expenses), (false, .dogs)])
    func startsInExpensesWhenThereIsAnActiveDog(hasActiveDog: Bool, expected: AppTab) {
        let router = Router()
        #expect(router.tab == nil)
        #expect(router.sheet == nil)

        router.start(hasActiveDog: hasActiveDog)

        #expect(router.tab == expected)
    }

    @Test func startingAgainDoesNotChangeTheTab() {
        let router = Router()
        router.start(hasActiveDog: true)
        router.open(.calendar)

        router.start(hasActiveDog: true)

        #expect(router.tab == .calendar)
    }

    @Test(arguments: [AppTab.medication, .expenses, .calendar])
    func opensAnotherTab(tab: AppTab) {
        let router = Router()

        router.open(tab)
        #expect(router.tab == tab)

        router.open(.dogs)
        #expect(router.tab == .dogs)
    }

    @Test func presentsAndDismissesASheet() {
        let router = Router()
        let id = UUID()

        router.present(.editDog(id))
        #expect(router.sheet == .editDog(id))

        router.present(.newDog)
        #expect(router.sheet == .newDog)

        router.dismissSheet()
        #expect(router.sheet == nil)
    }

    @Test func aSheetAboveAnotherIsClosedFirst() {
        let router = Router()
        let id = UUID()
        router.present(.expense(id))

        router.presentAbove(.editExpense(id))
        #expect(router.sheet == .expense(id))
        #expect(router.upperSheet == .editExpense(id))

        router.dismissSheet()
        #expect(router.sheet == .expense(id))
        #expect(router.upperSheet == nil)

        router.dismissSheet()
        #expect(router.sheet == nil)
    }

    @Test func allSheetsCanBeClosedTogether() {
        let router = Router()
        router.present(.expense(UUID()))
        router.presentAbove(.editExpense(UUID()))

        router.dismissAllSheets()

        #expect(router.sheet == nil)
        #expect(router.upperSheet == nil)
    }

    /// The sheet above would otherwise be there the next time that a sheet is opened.
    @Test func draggingDownTheLowerSheetAlsoClosesTheOneAbove() {
        let router = Router()
        router.present(.expense(UUID()))
        router.presentAbove(.editExpense(UUID()))

        router.sheet = nil

        #expect(router.upperSheet == nil)
    }

    @Test func opensTheExpensesOfADogOnce() {
        let router = Router()
        let id = UUID()
        router.start(hasActiveDog: false)

        router.openExpenses(dogID: id)
        #expect(router.tab == .expenses)
        #expect(router.requestedExpensesDogID == id)

        router.finishExpensesRequest()
        #expect(router.tab == .expenses)
        #expect(router.requestedExpensesDogID == nil)
    }
}
