//
//  TestStore.swift
//  AppDataTests
//
//  Created by KiwiComp on 2026-12-26.
//

import Foundation
import SwiftData

@testable import AppData

/// Opens the stores that the tests use, one at a time. Tests run in parallel, and Core Data can
/// crash when several stores are opened at the same time.
enum TestStore {
    private static let lock = NSLock()

    static func dataLayer(
        configuration: ModelConfiguration = ModelConfiguration(isStoredInMemoryOnly: true),
        now: @escaping @Sendable () -> Date = { Date() }
    ) throws -> DataLayer {
        try lock.withLock { try DataLayer(configuration: configuration, now: now) }
    }

    static func container(for model: any PersistentModel.Type) throws -> ModelContainer {
        try lock.withLock {
            try ModelContainer(
                for: model,
                configurations: ModelConfiguration(isStoredInMemoryOnly: true)
            )
        }
    }
}
