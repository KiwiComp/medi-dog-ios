//
//  ReceiptTests.swift
//  MediDogTests
//
//  Created by KiwiComp on 2026-12-25.
//

import SwiftUI
import Testing
import UIKit

@testable import MediDog

@MainActor
struct ReceiptTests {
    // MARK: Zoom

    @Test func theButtonsGoFromStepToStep() {
        var zoom = ReceiptZoom()
        #expect(zoom.previous == nil)
        var steps = [zoom.scale]

        while let next = zoom.next, steps.count < 10 {
            zoom.scale = next
            steps.append(next)
        }
        #expect(steps == [1, 1.5, 2, 3])

        while let previous = zoom.previous, steps.count < 20 {
            zoom.scale = previous
            steps.append(previous)
        }
        #expect(steps == [1, 1.5, 2, 3, 2, 1.5, 1])
    }

    /// The last two look like a step to the user, who would not see a change to exactly that step.
    @Test(arguments: [(1.7, 1.5, 2.0), (1.4999, 1, 2), (2.001, 1.5, 3)])
    func theButtonsWorkAfterPinching(scale: Double, previous: Double, next: Double) {
        let zoom = ReceiptZoom(scale: scale)

        #expect(zoom.previous == previous)
        #expect(zoom.next == next)
    }

    @Test func theZoomIsShownInWholePercents() {
        #expect(ReceiptZoom(scale: 1.5).text.contains("150"))
        #expect(ReceiptZoom(scale: 1.704).text.contains("170"))
        #expect(ReceiptZoom(scale: 1.704).text.contains("%"))
    }

    // MARK: Preview

    /// The buttons are always next to each other, also on the smallest iPhone.
    @Test(arguments: [320, 400], [DynamicTypeSize.large, .xxxLarge])
    func onlyTheTextGrowsWithoutAReceipt(width: CGFloat, textSize: DynamicTypeSize) {
        let text = height(
            of: Text("receipt_preview.none").appFont(.body, weight: .medium),
            width: width, textSize: textSize)

        let shown = height(of: preview(.empty), width: width, textSize: textSize)
        let edited = height(
            of: preview(.empty, isEditing: true), width: width, textSize: textSize)

        #expect(abs(shown - text - 2 * AppSpacing.xxxl) < 1)
        #expect(abs(edited - shown - (AppSpacing.xxl + AppTileSize.md)) < 1)
    }

    /// Nothing below it moves when the photo has been downloaded.
    @Test(arguments: [DynamicTypeSize.large, .accessibility5])
    func aPhotoTakesTheSameSpaceWhileItIsLoading(textSize: DynamicTypeSize) {
        let width: CGFloat = 320

        for content in [ReceiptPreview.Content.loading, .photo(.exampleReceipt)] {
            for isEditing in [true, false] {
                let preview = preview(content, isEditing: isEditing)
                #expect(height(of: preview, width: width, textSize: textSize) == width * 3 / 4)
            }
        }
    }

    // MARK: Decoding

    @Test func aPhotoIsDecodedJustLargeEnough() async throws {
        let full = try #require(await UIImage.decoded(.exampleReceipt))
        let width = full.size.width
        #expect(full.size.height > width)

        let small = try #require(await UIImage.decoded(.exampleReceipt, width: width / 4))
        let unchanged = try #require(await UIImage.decoded(.exampleReceipt, width: width * 2))

        #expect(small.size.width == width / 4)
        #expect(small.size.height == full.size.height / 4)
        #expect(unchanged.size == full.size)
    }

    @Test func dataThatIsNotAPhotoIsNotDecoded() async {
        #expect(await UIImage.decoded(Data("Not a photo".utf8)) == nil)
    }

    // MARK: Access

    /// iOS closes the app when it opens the camera without this text.
    @Test(arguments: ["en", "sv"])
    func iOSCanSayWhyTheCameraIsUsed(language: String) throws {
        let key = "NSCameraUsageDescription"
        #expect(Bundle.main.object(forInfoDictionaryKey: key) != nil)
        let path = try #require(Bundle.main.path(forResource: language, ofType: "lproj"))
        let bundle = try #require(Bundle(path: path))

        let text = bundle.localizedString(forKey: key, value: nil, table: "InfoPlist")

        #expect(text != key)
        #expect(!text.isEmpty)
    }

    private func preview(
        _ content: ReceiptPreview.Content, isEditing: Bool = false
    ) -> some View {
        let editing = ReceiptPreview.Editing(
            canTakePhoto: true, onTakePhoto: {}, onChoosePhoto: {}, onRemove: {})
        return ReceiptPreview(content: content, editing: isEditing ? editing : nil, onOpen: {})
    }
}
