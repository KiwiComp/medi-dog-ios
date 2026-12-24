//
//  DogCardTests.swift
//  MediDogTests
//
//  Created by KiwiComp on 2026-12-24.
//

import AppDomain
import SwiftUI
import Testing

@testable import MediDog

@MainActor
struct DogCardTests {
    private let states = [(true, false), (false, false), (false, true), (true, true)]

    @Test func hasTheSameSizeInEveryState() {
        let sizes = states.map { isSelected, isArchived in
            size(of: card(isSelected: isSelected, isArchived: isArchived))
        }

        #expect(sizes[0].width == AppTileSize.lg)
        #expect(sizes.allSatisfy { $0 == sizes[0] })
    }

    @Test func aLongNameOrNoDetailDoesNotChangeTheSize() {
        let normal = size(of: card())

        #expect(size(of: card(name: "Bartholomew the Great")) == normal)
        // The empty line is a fraction of a point lower.
        #expect(abs(size(of: card(detail: "")).height - normal.height) < 1)
    }

    @Test(arguments: ColorScheme.allCases)
    func onlyTheSelectedDogStandsOut(colorScheme: ColorScheme) throws {
        // Close to the bottom of the tile, below the face.
        func brightness(isSelected: Bool, isArchived: Bool) throws -> Int {
            let image = try RenderedView(
                card(isSelected: isSelected, isArchived: isArchived), colorScheme: colorScheme)
            return image.pixel(x: AppTileSize.lg / 2, y: AppTileSize.lg - 14).brightness
        }
        let selected = try brightness(isSelected: true, isArchived: false)
        let normal = try brightness(isSelected: false, isArchived: false)
        let archived = try brightness(isSelected: false, isArchived: true)

        #expect(try brightness(isSelected: true, isArchived: true) == selected)
        #expect(abs(selected - normal) > 15)
        #expect(normal != archived)
    }

    private func card(
        name: String = "Bella",
        detail: String = "6 years",
        isSelected: Bool = false,
        isArchived: Bool = false
    ) -> DogCard {
        DogCard(
            name: name,
            detail: detail,
            face: .floppy,
            isSelected: isSelected,
            isArchived: isArchived
        ) {}
    }
}
