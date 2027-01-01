//
//  DataLayer.swift
//  AppData
//
//  Created by KiwiComp on 2026-12-24.
//

import AppDomain
import Foundation
import OSLog
import SwiftData

/// Opens the store and builds everything in `AppData` that the app uses.
public struct DataLayer: Sendable {
    public let dogRepository: any DogRepository
    public let expenseRepository: any ExpenseRepository
    public let unsavedExpenseRepository: any UnsavedExpenseRepository
    public let photoCompressor: any PhotoCompressor
    public let cameraPermission: any CameraPermission

    /// Throws when the store cannot be opened. Nothing in it is deleted or replaced.
    public init() throws {
        try self.init(configuration: ModelConfiguration(), now: { Date() })
    }

    init(configuration: ModelConfiguration, now: @escaping @Sendable () -> Date) throws {
        let container: ModelContainer
        do {
            container = try ModelContainer(
                for: Schema(versionedSchema: SchemaV1.self),
                migrationPlan: AppMigrationPlan.self,
                configurations: configuration
            )
        } catch {
            Logger(subsystem: "AppData", category: "DataLayer")
                .error("The store could not be opened: \(error)")
            throw DataError.loadFailed
        }
        let database = Database(modelContainer: container)
        dogRepository = SwiftDataDogRepository(database: database, now: now)
        expenseRepository = SwiftDataExpenseRepository(
            database: database,
            now: now,
            requireSpace: { [url = configuration.url] in try StorageSpace.require($0, near: url) }
        )
        unsavedExpenseRepository = FileUnsavedExpenseRepository(
            url: .applicationSupportDirectory.appending(path: "UnsavedExpense.json"))
        photoCompressor = ImageIOPhotoCompressor()
        cameraPermission = AVCameraPermission()
    }
}
