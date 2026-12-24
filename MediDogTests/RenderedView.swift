//
//  RenderedView.swift
//  MediDogTests
//
//  Created by KiwiComp on 2026-12-24.
//

import SwiftUI
import Testing

@testable import MediDog

/// A view drawn as an image on the app's background, so that a test can check what the user sees.
///
/// All positions are in points, from the top left corner of the view. What is drawn around the view,
/// such as a shadow, is found at positions up to `margin` points outside it.
@MainActor
struct RenderedView {
    struct Pixel: Equatable {
        let red: Int
        let green: Int
        let blue: Int

        /// The grays in the design have about as much red as blue.
        var isReddish: Bool { red - blue > 10 }

        var brightness: Int { (red + green + blue) / 3 }
    }

    static let margin: CGFloat = 20
    private static let scale: CGFloat = 3

    let size: CGSize
    private let bytes: [UInt8]
    private let pixelsPerRow: Int

    /// - Parameter width: The width the view is offered. It can choose to be narrower.
    init(_ view: some View, width: CGFloat = 160, colorScheme: ColorScheme = .light) throws {
        let renderer = ImageRenderer(
            content:
                view
                .padding(Self.margin)
                .background(AppColor.background)
                .dynamicTypeSize(.large)
                .environment(\.colorScheme, colorScheme)
        )
        renderer.proposedSize = ProposedViewSize(width: width + 2 * Self.margin, height: nil)
        renderer.scale = Self.scale
        let image = try #require(renderer.cgImage)

        let colorSpace = try #require(CGColorSpace(name: CGColorSpace.sRGB))
        let context = try #require(
            CGContext(
                data: nil,
                width: image.width,
                height: image.height,
                bitsPerComponent: 8,
                bytesPerRow: image.width * 4,
                space: colorSpace,
                bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
            )
        )
        context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
        let data = try #require(context.data)

        bytes = Array(UnsafeRawBufferPointer(start: data, count: image.width * image.height * 4))
        pixelsPerRow = image.width
        size = CGSize(
            width: CGFloat(image.width) / Self.scale - 2 * Self.margin,
            height: CGFloat(image.height) / Self.scale - 2 * Self.margin
        )
    }

    func pixel(x: CGFloat, y: CGFloat) -> Pixel {
        let column = Int((x + Self.margin) * Self.scale)
        let row = Int((y + Self.margin) * Self.scale)
        let index = (row * pixelsPerRow + column) * 4
        return Pixel(
            red: Int(bytes[index]),
            green: Int(bytes[index + 1]),
            blue: Int(bytes[index + 2])
        )
    }

    /// The difference between the brightest and the darkest pixel in the area.
    func contrast(in area: CGRect) -> Int {
        var brightness: [Int] = []
        for y in stride(from: area.minY, to: area.maxY, by: 1 / Self.scale) {
            for x in stride(from: area.minX, to: area.maxX, by: 1 / Self.scale) {
                brightness.append(pixel(x: x, y: y).brightness)
            }
        }
        return (brightness.max() ?? 0) - (brightness.min() ?? 0)
    }
}
