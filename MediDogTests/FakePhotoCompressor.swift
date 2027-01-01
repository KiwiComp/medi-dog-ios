//
//  FakePhotoCompressor.swift
//  MediDogTests
//
//  Created by KiwiComp on 2026-12-25.
//

import AppDomain
import Foundation

/// Marks a photo instead of compressing it, so that a test can see that it was done.
@MainActor
final class FakePhotoCompressor: PhotoCompressor {
    /// Makes every call throw.
    var error: DataError?

    nonisolated static func compressed(_ photo: Data) -> Data { Data("Compressed ".utf8) + photo }

    @MainActor func compress(_ photo: Data, to limits: PhotoLimits) async throws -> Data {
        if let error { throw error }
        return Self.compressed(photo)
    }
}

/// A photo that the user has chosen. It can fail, as when it cannot be downloaded from iCloud.
@MainActor
final class PhotoLoader {
    var error: (any Error)?
    private let photo: Data

    init(_ photo: Data) {
        self.photo = photo
    }

    func load() throws -> Data {
        if let error { throw error }
        return photo
    }
}

/// Decides when the time is up, so that a test does not have to wait.
@MainActor
final class FakeTimer {
    var isTimeUp = false
    /// How long the calls have asked to wait.
    private(set) var limits: [Duration] = []

    func wait(_ limit: Duration) async throws {
        limits.append(limit)
        if isTimeUp { return }
        await waitUntilCancelled()
        throw CancellationError()
    }
}

/// Never ends on its own, like a download without a network.
func waitUntilCancelled() async {
    let nothing = AsyncStream<Void> { _ in }
    for await _ in nothing {}
}
