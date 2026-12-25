//
//  ExpenseShareTests.swift
//  AppDomainTests
//
//  Created by KiwiComp on 2026-12-24.
//

import AppDomain
import Foundation
import Testing

struct ExpenseShareTests {
    @Test func theOnlyDogHasTheWholeAmount() {
        #expect(shares("349.95", dogs: 1) == ["349.95"])
    }

    @Test func anEvenAmountIsSplitEqually() {
        #expect(shares("800", dogs: 2) == ["400", "400"])
    }

    @Test func theOreThatAreLeftGoToOneDogEach() {
        #expect(shares("100", dogs: 3) == ["33.34", "33.33", "33.33"])
        #expect(shares("0.05", dogs: 3) == ["0.02", "0.02", "0.01"])
        #expect(shares("0.01", dogs: 2) == ["0.01", "0"])
    }

    @Test(arguments: ["0.01", "0.99", "349.95", "1000", "9999999.99"], 1...7)
    func theSharesAddUpToTheAmount(amount: String, dogs: Int) throws {
        let amount = try #require(Decimal(string: amount))
        let details = details(amount, dogs: dogs)

        let shares = details.dogIDs.compactMap { details.share(dogID: $0) }

        #expect(shares.count == dogs)
        #expect(shares.reduce(0, +) == amount)
    }

    @Test func aDogHasTheSameShareEveryTime() throws {
        let details = details(100, dogs: 3)
        let copy = ExpenseDetails(
            amount: 100, category: .food, dogIDs: Set(details.dogIDs.reversed()),
            date: details.date)

        for id in details.dogIDs {
            #expect(details.share(dogID: id) == copy.share(dogID: id))
        }
    }

    @Test func aDogThatTheExpenseIsNotForHasNoShare() {
        #expect(details(100, dogs: 2).share(dogID: UUID()) == nil)
    }

    @Test func theAmountIsWholeForAllDogsAndAPartForOne() throws {
        let details = details(800, dogs: 2)
        let dogID = try #require(details.dogIDs.first)

        #expect(details.amount(dogID: nil) == 800)
        #expect(details.amount(dogID: dogID) == 400)
        #expect(details.amount(dogID: UUID()) == 0)
    }

    @Test(arguments: [
        ("349.95", 1, "349.95", true),
        ("689.50", 2, "344.75", true),
        ("0.03", 3, "0.01", true),
        ("1200", 7, "171.43", false),
        ("100", 3, "33.33", false),
        ("0.01", 2, "0.01", false),
    ])
    func theAmountPerDogIsRoundedWhenItCannotBeSplitEvenly(
        amount: String, dogs: Int, expected: String, isEven: Bool
    ) throws {
        let details = details(try #require(Decimal(string: amount)), dogs: dogs)

        #expect(details.amountPerDog == Decimal(string: expected))
        #expect(details.isSplitEvenly == isEven)
    }

    /// The largest first.
    private func shares(_ amount: String, dogs: Int) -> [String] {
        let details = details(Decimal(string: amount) ?? 0, dogs: dogs)
        return details.dogIDs.compactMap { details.share(dogID: $0) }
            .sorted(by: >)
            .map { "\($0)" }
    }

    private func details(_ amount: Decimal, dogs: Int) -> ExpenseDetails {
        ExpenseDetails(
            amount: amount,
            category: .food,
            dogIDs: Set((0..<dogs).map { _ in UUID() }),
            date: CalendarDay(year: 2026, month: 12, day: 24)
        )
    }
}
