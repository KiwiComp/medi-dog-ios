//
//  ExpenseTextTests.swift
//  MediDogTests
//
//  Created by KiwiComp on 2026-12-24.
//

import AppDomain
import Foundation
import Testing
import UIKit

@testable import MediDog

struct ExpenseTextTests {
    /// A text that is missing in the String Catalog is shown as its key.
    @Test func everyCategoryHasItsOwnNameAndIcon() {
        let names = ExpenseCategory.allCases.map(\.name)
        let icons = ExpenseCategory.allCases.map(\.icon)

        #expect(Set(names).count == names.count)
        #expect(names.allSatisfy { !$0.contains("expense_category.") })
        #expect(icons.indices.allSatisfy { icons.firstIndex(of: icons[$0]) == $0 })
    }

    @Test(arguments: ExpenseCategory.allCases)
    func everyCategoryHasItsIconInTwoSizes(category: ExpenseCategory) {
        let size = UIImage(resource: category.icon.resource).size
        let smallSize = UIImage(resource: category.smallIcon.resource).size

        #expect(size == CGSize(width: AppIconSize.lg, height: AppIconSize.lg))
        #expect(smallSize == CGSize(width: AppIconSize.sm, height: AppIconSize.sm))
    }

    @Test func theCategoryIsTheTitleWithoutANote() {
        var details = ExpenseDetails(
            amount: 1450,
            category: .vet,
            dogIDs: [UUID()],
            date: CalendarDay(year: 2026, month: 12, day: 24),
            note: "Checkup"
        )
        #expect(details.title == "Checkup")

        details.note = ""
        #expect(details.title == ExpenseCategory.vet.name)
    }

    @Test(arguments: ["1450", "349.5", "0.01"])
    func anAmountAlwaysHasTwoDecimals(amount: String) throws {
        let details = ExpenseDetails(
            amount: try #require(Decimal(string: amount)),
            category: .vet,
            dogIDs: [UUID()],
            date: CalendarDay(year: 2026, month: 12, day: 24)
        )

        let separator = Locale.current.decimalSeparator ?? "."
        let parts = details.amountText.components(separatedBy: separator)
        #expect(parts.count == 2)
        #expect(parts.last?.count == 2)
    }

    // MARK: Dogs

    private let bella = Dog.example("Bella", order: 1)
    private let sigge = Dog.example("Sigge", order: 2)
    private let ajax = Dog.example("Ajax", order: 3)
    private let molly = Dog.example("Molly", order: 0, isArchived: true)

    @Test func oneDogIsNamed() {
        let dogs = [bella, sigge]

        #expect(dogs.title(ids: [sigge.id]) == "Sigge")
        #expect(dogs.title(ids: [sigge.id], isShort: true) == "Sigge")
        #expect([bella].title(ids: [bella.id]) == "Bella")
    }

    @Test func twoDogsAreNamedInTheOrderTheyAreShown() {
        let dogs = [ajax, molly, sigge, bella]
        let active = dogs.title(ids: [sigge.id, bella.id])
        let archived = dogs.title(ids: [molly.id, bella.id])

        #expect(active == String(localized: "common.dog.two \("Bella") \("Sigge")"))
        #expect(archived == String(localized: "common.dog.two \("Bella") \("Molly")"))
        #expect(active.hasPrefix("Bella") && active.hasSuffix("Sigge"))
    }

    @Test func moreDogsAreCounted() {
        let dogs = [bella, sigge, ajax, molly]
        let two = dogs.title(ids: [bella.id, sigge.id], isShort: true)
        let three = dogs.title(ids: [bella.id, sigge.id, molly.id])

        #expect(two == String(localized: "common.dog.count \(2)"))
        #expect(two.contains("2") && !two.contains("common."))
        #expect(three.contains("3"))
    }

    @Test func allActiveDogsAreCalledAllDogs() {
        let all = String(localized: "common.dog.all")
        #expect(all != "common.dog.all")

        #expect([bella, sigge, molly].title(ids: [bella.id, sigge.id]) == all)
        #expect([bella, sigge, molly].title(ids: [bella.id, sigge.id], isShort: true) == all)
        // A dog has been added since the expense was saved.
        #expect([bella, sigge, ajax].title(ids: [bella.id, sigge.id]) != all)
    }

    // MARK: Months and numbers

    /// The month in the text is the one that is shown, not the current one.
    @Test func theTextOfAnEmptyMonthNamesTheMonth() {
        let texts = (1...12).map { month in
            let month = CalendarMonth(CalendarDay(year: 2026, month: month, day: 1))
            let text = String(localized: "expenses.empty_month \(month.name)")
            #expect(text.contains(month.name))
            #expect(!text.contains("expenses."))
            return text
        }

        #expect(Set(texts).count == 12)
    }

    /// The currency is Swedish kronor in every region, with two decimals.
    @Test func anAmountCanHaveItsCurrency() {
        let text = Decimal(1450).currencyText

        #expect(text != Decimal(1450).amountText)
        #expect(text.contains(Decimal(1450).amountText))
        #expect(text.contains("SEK") || text.contains("kr"))
    }
}
