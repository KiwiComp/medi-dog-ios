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
