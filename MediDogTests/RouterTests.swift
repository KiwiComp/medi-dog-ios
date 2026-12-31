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

    @Test func opensAViewOnTopOfTheTabAndGoesBack() {
        let router = Router()
        let id = UUID()
        router.open(.expenses)
        #expect(router.path == [])

        router.open(.expense(id))
        #expect(router.path == [.expense(id)])
        #expect(router.sheet == nil)

        router.close(.expense(id))
        #expect(router.path == [])
        #expect(router.tab == .expenses)
    }

    /// Two quick taps on a row would otherwise open the same expense twice.
    @Test func theSameViewIsOnlyOpenedOnce() {
        let router = Router()
        let id = UUID()
        let other = UUID()

        router.open(.expense(id))
        router.open(.expense(id))
        #expect(router.path == [.expense(id)])

        router.open(.expense(other))
        #expect(router.path == [.expense(id), .expense(other)])
    }

    /// Both the detail view and the sheet above it notice that an expense has been deleted.
    @Test func closingAViewTwiceKeepsTheOnesBelowIt() {
        let router = Router()
        let id = UUID()
        let other = UUID()
        router.open(.expense(other))
        router.open(.expense(id))

        router.close(.expense(id))
        router.close(.expense(id))

        #expect(router.path == [.expense(other)])
    }

    @Test func closingAViewAlsoClosesWhatWasOpenedFromIt() {
        let router = Router()
        let id = UUID()
        router.open(.expense(id))
        router.open(.expense(UUID()))

        router.close(.expense(id))

        #expect(router.path == [])
    }

    @Test func closingASheetGoesBackToTheViewBelowIt() {
        let router = Router()
        let id = UUID()
        router.open(.expense(id))
        router.present(.editExpense(id))
        #expect(router.sheet == .editExpense(id))
        #expect(router.path == [.expense(id)])

        router.dismissSheet()

        #expect(router.sheet == nil)
        #expect(router.path == [.expense(id)])
    }

    @Test func reopensTheFormForANewExpense() {
        let router = Router()
        router.start(hasActiveDog: false)
        #expect(router.tab == .dogs)
        #expect(router.sheet == nil)

        router.reopenExpenseForm(expenseID: nil)

        #expect(router.tab == .expenses)
        #expect(router.path == [])
        #expect(router.sheet == .newExpense(dogID: nil))
    }

    @Test func reopensTheFormForASavedExpenseAboveItsDetailView() {
        let router = Router()
        let id = UUID()
        router.start(hasActiveDog: false)
        #expect(router.tab == .dogs)
        #expect(router.path == [])

        router.reopenExpenseForm(expenseID: id)
        #expect(router.tab == .expenses)
        #expect(router.sheet == .editExpense(id))

        router.dismissSheet()
        #expect(router.path == [.expense(id)])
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
