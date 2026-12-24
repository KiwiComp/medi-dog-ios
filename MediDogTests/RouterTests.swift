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
    @Test func startsInDogs() {
        let router = Router()

        #expect(router.tab == .dogs)
        #expect(router.sheet == nil)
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
}
