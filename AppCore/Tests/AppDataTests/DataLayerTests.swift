//
//  DataLayerTests.swift
//  AppDataTests
//
//  Created by KiwiComp on 2026-12-24.
//

import AppDomain
import Foundation
import SwiftData
import Testing

@testable import AppData

// The time limit makes a test fail instead of waiting forever if no update arrives.
@Suite(.timeLimit(.minutes(1)))
struct DataLayerTests {
    @Test func dogsAreStillThereWhenTheStoreIsOpenedAgain() async throws {
        let folder = URL.temporaryDirectory.appending(path: UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let store = folder.appending(path: "Test.store")
        let details = DogDetails(
            name: "Bella",
            birthDate: CalendarDay(year: 2020, month: 5, day: 14),
            weight: Decimal(string: "24.5"),
            face: .large
        )

        #expect(try await dogs(in: dataLayer(store)).isEmpty)
        try await dataLayer(store).dogRepository.addDog(details)

        #expect(try await dogs(in: dataLayer(store)).map(\.details) == [details])
    }

    @Test func expensesAreStillThereWhenTheStoreIsOpenedAgain() async throws {
        let folder = URL.temporaryDirectory.appending(path: UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let store = folder.appending(path: "Test.store")
        for name in ["Bella", "Sigge"] {
            try await dataLayer(store).dogRepository.addDog(DogDetails(name: name))
        }
        let dogIDs = Set(try await dogs(in: dataLayer(store)).map(\.id))
        #expect(dogIDs.count == 2)
        // Amounts that are easy to get wrong if they are stored as something else than decimals.
        let saved = ["0.01", "349.95", "9999999.99"].compactMap { Decimal(string: $0) }.map {
            ExpenseDetails(
                amount: $0, category: .vet, dogIDs: dogIDs,
                date: CalendarDay(year: 2026, month: 12, day: 31), note: "Kontroll")
        }

        for details in saved {
            try await dataLayer(store).expenseRepository.addExpense(details, receipt: nil)
        }

        var updates = try await dataLayer(store).expenseRepository.observeExpenses()
            .makeAsyncIterator()
        let expenses = try #require(try await updates.next()).map(\.details)
        #expect(expenses.sorted { $0.amount < $1.amount } == saved)
    }

    @Test func aReceiptIsStillThereWhenTheStoreIsOpenedAgain() async throws {
        let folder = URL.temporaryDirectory.appending(path: UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let store = folder.appending(path: "Test.store")
        try await dataLayer(store).dogRepository.addDog(DogDetails(name: "Bella"))
        let dogIDs = Set(try await dogs(in: dataLayer(store)).map(\.id))
        let details = ExpenseDetails(
            amount: 95, category: .vet, dogIDs: dogIDs,
            date: CalendarDay(year: 2026, month: 12, day: 31))
        // As large as a real photo, since small data is stored in another way than large data.
        let photo = Data((0..<1_000_000).map { UInt8(truncatingIfNeeded: $0 / 7) })

        try await dataLayer(store).expenseRepository.addExpense(details, receipt: photo)

        let repository = try dataLayer(store).expenseRepository
        var updates = await repository.observeExpenses().makeAsyncIterator()
        let expense = try #require(try await updates.next()?.first)
        #expect(expense.hasReceipt)
        #expect(try await repository.receiptPhoto(expenseID: expense.id) == photo)
    }

    @Test func storeThatCannotBeOpenedIsLeftAsItIs() throws {
        let store = URL.temporaryDirectory.appending(path: "\(UUID().uuidString).store")
        let content = Data("Not a database".utf8)
        try content.write(to: store)
        defer { try? FileManager.default.removeItem(at: store) }

        #expect(throws: DataError.loadFailed) { try dataLayer(store) }

        #expect(try Data(contentsOf: store) == content)
    }

    private func dataLayer(_ store: URL) throws -> DataLayer {
        try DataLayer(configuration: ModelConfiguration(url: store), now: { Date() })
    }

    private func dogs(in dataLayer: DataLayer) async throws -> [Dog] {
        var updates = await dataLayer.dogRepository.observeDogs().makeAsyncIterator()
        return try #require(try await updates.next())
    }
}
