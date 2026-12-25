//
//  ImageIOPhotoCompressor.swift
//  AppData
//
//  Created by KiwiComp on 2026-12-25.
//

import AppDomain
import CoreGraphics
import Foundation
import ImageIO
import OSLog
import UniformTypeIdentifiers

struct ImageIOPhotoCompressor: PhotoCompressor {
    private let logger = Logger(subsystem: "AppData", category: "PhotoCompressor")

    // Takes a while for a large photo, so it must not run on the main actor when that is the caller.
    @concurrent func compress(_ photo: Data, to limits: PhotoLimits) async throws -> Data {
        guard let image = image(from: photo, maxSide: limits.maxSide),
            let jpeg = jpeg(from: image, quality: limits.quality)
        else {
            logger.error("A photo of \(photo.count) bytes could not be compressed")
            throw DataError.loadFailed
        }
        return jpeg
    }

    private func image(from photo: Data, maxSide: Int) -> CGImage? {
        let sourceOptions: [CFString: Any] = [kCGImageSourceShouldCache: false]
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            // Turns the photo, since the JPEG has no metadata that says how it was taken.
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: maxSide,
        ]
        guard
            let source = CGImageSourceCreateWithData(
                photo as CFData, sourceOptions as CFDictionary)
        else { return nil }
        return CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary)
    }

    private func jpeg(from image: CGImage, quality: Double) -> Data? {
        let jpeg = NSMutableData()
        guard
            let destination = CGImageDestinationCreateWithData(
                jpeg, UTType.jpeg.identifier as CFString, 1, nil)
        else { return nil }
        let options: [CFString: Any] = [
            kCGImageDestinationLossyCompressionQuality: quality,
            // A JPEG cannot be transparent, and the text of a digital receipt is black.
            kCGImageDestinationBackgroundColor: CGColor(gray: 1, alpha: 1),
        ]
        CGImageDestinationAddImage(destination, image, options as CFDictionary)
        return CGImageDestinationFinalize(destination) ? jpeg as Data : nil
    }
}
