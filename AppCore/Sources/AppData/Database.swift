//
//  Database.swift
//  AppData
//
//  Created by KiwiComp on 2026-12-23.
//

import AppDomain
import Foundation
import OSLog
import SwiftData

@ModelActor
actor Database {
    private var observers: [UUID: @Sendable (ModelContext) -> Void] = [:]
    private let logger = Logger(subsystem: "AppData", category: "Database")

    func read<Value: Sendable>(
        _ body: @Sendable (ModelContext) throws -> Value
    ) throws -> Value {
        do {
            return try body(modelContext)
        } catch {
            logger.error("Read failed: \(error)")
            throw DataError.loadFailed
        }
    }

    func write<Value: Sendable>(
        _ body: @Sendable (ModelContext) throws -> Value
    ) throws -> Value {
        let result: Value
        do {
            result = try body(modelContext)
            try modelContext.save()
        } catch {
            modelContext.rollback()
            logger.error("Write failed: \(error)")
            throw DataError(savingFailedWith: error)
        }
        for notify in observers.values {
            notify(modelContext)
        }
        return result
    }

    func observe<Value: Sendable>(
        _ fetch: @escaping @Sendable (ModelContext) throws -> Value
    ) -> AsyncThrowingStream<Value, any Error> {
        let (stream, continuation) = AsyncThrowingStream<Value, any Error>
            .makeStream(bufferingPolicy: .bufferingNewest(1))
        let id = UUID()
        let logger = self.logger

        let notify: @Sendable (ModelContext) -> Void = { context in
            do {
                continuation.yield(try fetch(context))
            } catch {
                logger.error("Observation failed: \(error)")
                continuation.finish(throwing: DataError.loadFailed)
            }
        }
        continuation.onTermination = { _ in
            Task { await self.removeObserver(id) }
        }
        observers[id] = notify
        notify(modelContext)
        return stream
    }

    private func removeObserver(_ id: UUID) {
        observers[id] = nil
    }
}
