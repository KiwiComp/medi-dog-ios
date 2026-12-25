//
//  PhotoCompressorTests.swift
//  AppDataTests
//
//  Created by KiwiComp on 2026-12-25.
//

import AppDomain
import CoreGraphics
import Foundation
import ImageIO
import Testing
import UniformTypeIdentifiers

@testable import AppData

struct PhotoCompressorTests {
    private let compressor = ImageIOPhotoCompressor()
    private let limits = PhotoLimits(maxSide: 300, quality: 0.7)

    @Test func aLargePhotoIsMadeSmaller() async throws {
        let photo = try photo(width: 400, height: 600)

        let compressed = try await compressor.compress(photo, to: limits)

        let image = try TestImage(compressed)
        #expect(image.type == UTType.jpeg.identifier)
        #expect(image.size == CGSize(width: 200, height: 300))
        #expect(compressed.count < photo.count)
    }

    @Test func aSmallPhotoKeepsItsSize() async throws {
        let photo = try photo(width: 100, height: 200)

        let image = try TestImage(try await compressor.compress(photo, to: limits))

        #expect(image.type == UTType.jpeg.identifier)
        #expect(image.size == CGSize(width: 100, height: 200))
    }

    /// The camera stores a photo lying down, with a note about how to turn it.
    @Test func aPhotoIsTurnedTheRightWayUp() async throws {
        let turned = [
            kCGImagePropertyOrientation: CGImagePropertyOrientation.right.rawValue
        ]
        let photo = try photo(width: 200, height: 100, properties: turned)
        #expect(try TestImage(photo).size == CGSize(width: 200, height: 100))

        let image = try TestImage(try await compressor.compress(photo, to: limits))

        #expect(image.size == CGSize(width: 100, height: 200))
        #expect([nil, 1].contains(image.properties[kCGImagePropertyOrientation] as? Int))
        // The left half of the photo is dark, and it is now the upper half.
        #expect(image.brightness(x: 0.5, y: 0.1) < 100)
        #expect(image.brightness(x: 0.5, y: 0.9) > 200)
    }

    @Test func thePlaceWhereAPhotoWasTakenIsRemoved() async throws {
        let place = [
            kCGImagePropertyGPSDictionary: [
                kCGImagePropertyGPSLatitude: 59.33, kCGImagePropertyGPSLatitudeRef: "N",
            ]
        ]
        let photo = try photo(width: 100, height: 100, properties: place)
        #expect(try TestImage(photo).properties[kCGImagePropertyGPSDictionary] != nil)

        let image = try TestImage(try await compressor.compress(photo, to: limits))

        #expect(image.properties[kCGImagePropertyGPSDictionary] == nil)
    }

    /// A digital receipt can have black text on a transparent background.
    @Test func aTransparentBackgroundBecomesWhite() async throws {
        let clear = CGColor(gray: 0, alpha: 0)
        let photo = try photo(width: 100, height: 100, type: .png, background: clear)

        let image = try TestImage(try await compressor.compress(photo, to: limits))

        #expect(image.brightness(x: 0.1, y: 0.5) < 100)
        #expect(image.brightness(x: 0.9, y: 0.5) > 200)
    }

    @Test(arguments: [Data(), Data("Not a photo".utf8)])
    func dataThatIsNotAPhotoIsRejected(data: Data) async {
        await #expect(throws: DataError.loadFailed) {
            try await compressor.compress(data, to: limits)
        }
    }

    /// The left half is black, and the right half has the color of the background.
    private func photo(
        width: Int,
        height: Int,
        type: UTType = .jpeg,
        background: CGColor = CGColor(gray: 1, alpha: 1),
        properties: [CFString: Any] = [:]
    ) throws -> Data {
        let context = try #require(CGContext.sRGB(width: width, height: height))
        context.setFillColor(background)
        context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        context.setFillColor(CGColor(gray: 0, alpha: 1))
        context.fill(CGRect(x: 0, y: 0, width: width / 2, height: height))
        let image = try #require(context.makeImage())
        let data = NSMutableData()
        let destination = try #require(
            CGImageDestinationCreateWithData(data, type.identifier as CFString, 1, nil))
        CGImageDestinationAddImage(destination, image, properties as CFDictionary)
        try #require(CGImageDestinationFinalize(destination))
        return data as Data
    }
}

/// An image file that has been read, to check what is in it.
private struct TestImage {
    let type: String?
    let properties: [CFString: Any]
    /// In pixels, before the image is turned.
    let size: CGSize
    private let context: CGContext

    init(_ data: Data) throws {
        let source = try #require(CGImageSourceCreateWithData(data as CFData, nil))
        let image = try #require(CGImageSourceCreateImageAtIndex(source, 0, nil))
        type = CGImageSourceGetType(source) as String?
        properties = try #require(
            CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any])
        size = CGSize(width: image.width, height: image.height)
        context = try #require(CGContext.sRGB(width: image.width, height: image.height))
        context.draw(image, in: CGRect(origin: .zero, size: size))
    }

    /// From 0 to 255. The position is a part of the size, from the top left corner.
    func brightness(x: Double, y: Double) -> Int {
        guard let data = context.data else { return -1 }
        let column = Int(x * size.width)
        let row = Int(y * size.height)
        let offset = row * context.bytesPerRow + column * 4
        return Int(data.load(fromByteOffset: offset, as: UInt8.self))
    }
}

extension CGContext {
    fileprivate static func sRGB(width: Int, height: Int) -> CGContext? {
        guard let colorSpace = CGColorSpace(name: CGColorSpace.sRGB) else { return nil }
        return CGContext(
            data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
            space: colorSpace, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
    }
}
