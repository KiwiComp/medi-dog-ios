//
//  FileUnsavedExpenseRepository.swift
//  AppData
//
//  Created by KiwiComp on 2026-12-27.
//

import AppDomain
import Foundation
import OSLog

/// Uses a file of its own instead of the store, since an unsaved expense must not be synced to the
/// user's other devices.
struct FileUnsavedExpenseRepository: UnsavedExpenseRepository {
    let url: URL

    private let logger = Logger(subsystem: "AppData", category: "UnsavedExpense")

    func unsavedExpense() async throws -> UnsavedExpense? {
        let data: Data
        do {
            data = try Data(contentsOf: url)
        } catch CocoaError.fileReadNoSuchFile {
            return nil
        } catch {
            logger.error("The unsaved expense could not be read: \(error)")
            throw DataError.loadFailed
        }
        do {
            return try JSONDecoder().decode(StoredUnsavedExpense.self, from: data)
                .toUnsavedExpense()
        } catch {
            // Trying again would not help, so it is the same as if there was none.
            logger.error("The unsaved expense is damaged: \(error)")
            return nil
        }
    }

    func saveUnsavedExpense(_ expense: UnsavedExpense) async throws {
        do {
            let data = try JSONEncoder().encode(StoredUnsavedExpense(expense))
            // iOS does not create the folder for the app.
            try FileManager.default.createDirectory(
                at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            // Never leaves half a file, even if the app is closed in the middle.
            try data.write(to: url, options: .atomic)
        } catch {
            logger.error("The unsaved expense could not be saved: \(error)")
            throw DataError(savingFailedWith: error)
        }
    }

    func deleteUnsavedExpense() async throws {
        do {
            try FileManager.default.removeItem(at: url)
        } catch CocoaError.fileNoSuchFile {
            return
        } catch {
            logger.error("The unsaved expense could not be deleted: \(error)")
            throw DataError.saveFailed
        }
    }
}

/// The content of the file.
private struct StoredUnsavedExpense: Codable {
    let expenseID: UUID?
    let amount: String
    /// The raw value of an `ExpenseCategory`.
    let category: String?
    let dogIDs: Set<UUID>
    /// The start of the day in GMT, so that the day is the same in every time zone.
    let date: Date
    let note: String
}

extension StoredUnsavedExpense {
    fileprivate init(_ expense: UnsavedExpense) {
        expenseID = expense.expenseID
        amount = expense.amount
        category = expense.category?.rawValue
        dogIDs = expense.dogIDs
        date = expense.date.startInGMT
        note = expense.note
    }

    fileprivate func toUnsavedExpense() -> UnsavedExpense {
        UnsavedExpense(
            expenseID: expenseID,
            amount: amount,
            category: category.flatMap(ExpenseCategory.init(rawValue:)),
            dogIDs: dogIDs,
            date: CalendarDay(date, timeZone: .gmt),
            note: note
        )
    }
}
