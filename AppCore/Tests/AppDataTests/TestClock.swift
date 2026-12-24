//
//  TestClock.swift
//  AppDataTests
//
//  Created by KiwiComp on 2026-12-24.
//

import Foundation
import OSLog

/// A time that only changes when the test says so.
final class TestClock: Sendable {
    private let time = OSAllocatedUnfairLock(
        initialState: Date(timeIntervalSinceReferenceDate: 820_000_000)
    )

    var now: Date { time.withLock { $0 } }

    func advance() {
        time.withLock { $0 += 60 }
    }
}
