//
//  DogImageTests.swift
//  MediDogTests
//
//  Created by KiwiComp on 2026-12-25.
//

import AppDomain
import SwiftUI
import Testing

@testable import MediDog

@MainActor
struct DogImageTests {
    @Test func everyStateHasTheSameSize() {
        for appearance in DogImage.Appearance.allCases {
            #expect(side(of: DogImage(face: .floppy, appearance: appearance)) == AppTileSize.lg)
        }
        for isArchived in [true, false] {
            #expect(side(of: DogImage(small: .floppy, isArchived: isArchived)) == AppTileSize.md)
        }
    }

    /// The same places in the face, as parts of the side: an ear, the head, the nose and the muzzle.
    @Test(arguments: [true, false])
    func theFaceIsAsLargeOnTheTileInBothSizes(isArchived: Bool) throws {
        let large = try RenderedView(
            DogImage(face: .floppy, appearance: isArchived ? .archived : .normal))
        let small = try RenderedView(DogImage(small: .floppy, isArchived: isArchived))
        let places = [(0.23, 0.45), (0.5, 0.35), (0.5, 0.6), (0.5, 0.72)]

        func brightness(_ image: RenderedView) -> [Int] {
            places.map { x, y in
                image.pixel(x: x * image.size.width, y: y * image.size.height).brightness
            }
        }

        #expect(Set(brightness(large)).count == places.count)
        #expect(zip(brightness(large), brightness(small)).allSatisfy { abs($0 - $1) < 5 })
    }

    private func side(of image: DogImage) -> CGFloat? {
        let size = size(of: image)
        return size.width == size.height ? size.width : nil
    }
}
