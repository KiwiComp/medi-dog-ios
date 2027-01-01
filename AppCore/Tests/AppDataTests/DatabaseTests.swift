//
//  DatabaseTests.swift
//  AppDataTests
//
//  Created by KiwiComp on 2026-12-23.
//

import AppDomain
import CoreData
import Foundation
import SwiftData
import Testing
@testable import AppData

@Model
final class TestItem {
    var name: String = ""

    init(name: String) {
        self.name = name
    }
}

struct DatabaseTests {
    private struct TestError: Error {}

    private let database: Database

    init() throws {
        database = Database(modelContainer: try TestStore.container(for: TestItem.self))
    }

    // The time limit makes the test fail instead of waiting forever if no update arrives.
    @Test(.timeLimit(.minutes(1)))
    func writeReachesActiveObservation() async throws {
        var updates = await database.observe(Self.fetchNames).makeAsyncIterator()
        #expect(try await updates.next() == [])

        try await database.write { $0.insert(TestItem(name: "First")) }

        #expect(try await updates.next() == ["First"])
    }

    @Test
    func failedWriteChangesNothing() async throws {
        try await database.write { $0.insert(TestItem(name: "Original")) }

        await #expect(throws: DataError.saveFailed) {
            try await database.write { context in
                for item in try context.fetch(FetchDescriptor<TestItem>()) {
                    item.name = "Changed"
                }
                context.insert(TestItem(name: "Added"))
                throw TestError()
            }
        }

        #expect(try await database.read(Self.fetchNames) == ["Original"])
    }

    /// The error from SwiftData, and the one from the file system.
    @Test(arguments: [
        NSError(domain: NSSQLiteErrorDomain, code: 13),
        NSError(domain: NSCocoaErrorDomain, code: NSFileWriteOutOfSpaceError),
    ])
    func aFullStorageHasItsOwnErrorAndChangesNothing(error: NSError) async throws {
        try await database.write { $0.insert(TestItem(name: "Original")) }

        await #expect(throws: DataError.storageFull) {
            try await database.write { context in
                context.insert(TestItem(name: "Added"))
                throw error
            }
        }

        #expect(try await database.read(Self.fetchNames) == ["Original"])
    }

    /// The same codes mean something else in another domain.
    @Test(arguments: [
        NSError(domain: NSSQLiteErrorDomain, code: 10),
        NSError(domain: NSCocoaErrorDomain, code: 13),
        NSError(domain: NSPOSIXErrorDomain, code: 13),
    ])
    func otherErrorsAreNotAFullStorage(error: NSError) async throws {
        await #expect(throws: DataError.saveFailed) {
            try await database.write { _ in throw error }
        }
    }

    @Test
    func failedReadThrowsLoadFailed() async throws {
        await #expect(throws: DataError.loadFailed) {
            try await database.read { _ in throw TestError() }
        }
    }

    @Sendable
    private static func fetchNames(in context: ModelContext) throws -> [String] {
        let descriptor = FetchDescriptor<TestItem>(sortBy: [SortDescriptor(\.name)])
        return try context.fetch(descriptor).map(\.name)
    }
}
