//
//  PairButtonTests.swift
//  MediDogTests
//
//  Created by KiwiComp on 2026-12-24.
//

import SwiftUI
import Testing

@testable import MediDog

@MainActor
struct PairButtonTests {
    @Test(arguments: [DynamicTypeSize.large, .accessibility5])
    func isTwiceAsWideAsItIsTall(textSize: DynamicTypeSize) {
        #expect(size(of: button(.small), textSize: textSize) == CGSize(width: 88, height: 44))
        #expect(size(of: button(.large), textSize: textSize) == CGSize(width: 104, height: 52))
    }

    @Test(arguments: [PairButton.Kind.previousNext, .decreaseIncrease], PairButton.Size.allCases)
    func onlyTheDisabledSideFades(kind: PairButton.Kind, buttonSize: PairButton.Size) throws {
        let enabled = try RenderedView(button(buttonSize, kind: kind))
        let leadingOff = try RenderedView(button(buttonSize, kind: kind, leadingIsEnabled: false))
        let trailingOff = try RenderedView(button(buttonSize, kind: kind, trailingIsEnabled: false))

        let height = enabled.size.height
        let leading = CGRect(x: height / 2 - 10, y: height / 2 - 10, width: 20, height: 20)
        let trailing = leading.offsetBy(dx: height, dy: 0)

        #expect(leadingOff.contrast(in: leading) > 0)
        #expect(leadingOff.contrast(in: leading) < enabled.contrast(in: leading) / 2)
        #expect(leadingOff.contrast(in: trailing) == enabled.contrast(in: trailing))

        #expect(trailingOff.contrast(in: trailing) > 0)
        #expect(trailingOff.contrast(in: trailing) < enabled.contrast(in: trailing) / 2)
        #expect(trailingOff.contrast(in: leading) == enabled.contrast(in: leading))
    }

    // MARK: Shape

    @Test(arguments: [
        CGRect(x: 0, y: 0, width: 104, height: 52),
        CGRect(x: 10, y: 20, width: 88, height: 44),
    ])
    func shapeFillsItsFrame(frame: CGRect) {
        let bounds = PairButtonShape().path(in: frame).boundingRect

        #expect(abs(bounds.minX - frame.minX) < 0.1)
        #expect(abs(bounds.minY - frame.minY) < 0.1)
        #expect(abs(bounds.width - frame.width) < 0.1)
        #expect(abs(bounds.height - frame.height) < 0.1)
    }

    @Test func shapeIsNarrowerInTheMiddle() {
        let path = PairButtonShape().path(in: CGRect(x: 0, y: 0, width: 104, height: 52))

        // Close to the top and bottom edges: inside both circles, but outside the middle.
        for y in [4.0, 48.0] {
            #expect(path.contains(CGPoint(x: 26, y: y)))
            #expect(!path.contains(CGPoint(x: 52, y: y)))
            #expect(path.contains(CGPoint(x: 78, y: y)))
        }
        #expect(path.contains(CGPoint(x: 52, y: 26)))
    }

    @Test func shapeHasRoundEnds() {
        let path = PairButtonShape().path(in: CGRect(x: 0, y: 0, width: 104, height: 52))

        #expect(path.contains(CGPoint(x: 1, y: 26)))
        #expect(path.contains(CGPoint(x: 103, y: 26)))
        #expect(!path.contains(CGPoint(x: 3, y: 3)))
        #expect(!path.contains(CGPoint(x: 101, y: 49)))
    }

    @Test func insetMakesTheShapeSmaller() {
        let frame = CGRect(x: 0, y: 0, width: 104, height: 52)
        let bounds = PairButtonShape().inset(by: 2).path(in: frame).boundingRect

        #expect(abs(bounds.width - 100) < 0.1)
        #expect(abs(bounds.height - 48) < 0.1)
    }

    private func button(
        _ size: PairButton.Size,
        kind: PairButton.Kind = .previousNext,
        leadingIsEnabled: Bool = true,
        trailingIsEnabled: Bool = true
    ) -> PairButton {
        PairButton(
            kind: kind,
            size: size,
            leading: PairButton.Side(label: "Previous", isEnabled: leadingIsEnabled) {},
            trailing: PairButton.Side(label: "Next", isEnabled: trailingIsEnabled) {}
        )
    }
}
