//
//  PhotoCompressor.swift
//  AppDomain
//
//  Created by KiwiComp on 2026-12-25.
//

import Foundation

/// Makes a photo small enough to store.
public protocol PhotoCompressor: Sendable {
    /// The photo as a JPEG that is turned the right way up. It has no metadata, such as where it was
    /// taken.
    ///
    /// Throws `DataError.loadFailed` when the data is not an image.
    func compress(_ photo: Data, to limits: PhotoLimits) async throws -> Data
}

public struct PhotoLimits: Equatable, Sendable {
    /// The longest side in pixels. A smaller photo keeps its size.
    public let maxSide: Int
    /// From 0 to 1, where 1 is the best quality and the largest file.
    public let quality: Double

    public init(maxSide: Int, quality: Double) {
        self.maxSide = maxSide
        self.quality = quality
    }

    /// The small print on a receipt can still be read when it is shown three times as large.
    public static let receipt = PhotoLimits(maxSide: 3000, quality: 0.7)
}
