//
//  StorageError.swift
//  AppData
//
//  Created by KiwiComp on 2026-12-31.
//

import AppDomain
import Foundation

extension DataError {
    /// What to tell the app when something could not be saved.
    init(savingFailedWith error: any Error) {
        self = Self.isStorageFull(error as NSError) ? .storageFull : .saveFailed
    }

    /// SwiftData passes on the error from SQLite, and a file gives an error from Cocoa.
    private static func isStorageFull(_ error: NSError) -> Bool {
        switch error.domain {
        // SQLITE_FULL. The name of the domain is only declared in Core Data.
        case "NSSQLiteErrorDomain": error.code == 13
        case NSCocoaErrorDomain: error.code == CocoaError.fileWriteOutOfSpace.rawValue
        default: false
        }
    }
}
