//
//  ThemeTests.swift
//  MediDogTests
//
//  Created by KiwiComp on 2026-12-23.
//

import CoreText
import SwiftUI
import Testing
import UIKit

@testable import MediDog

@MainActor
struct ThemeTests {
    /// A missing font file would silently give the system font.
    @Test func archivoIsLoaded() {
        let font = AppFont.body.ctFont(size: 16, weight: .regular)

        #expect(CTFontCopyFamilyName(font) as String == "Archivo")
    }

    @Test(arguments: [AppFont.Weight.medium, .semibold])
    func weightChangesTheGlyphs(weight: AppFont.Weight) {
        let regular = textWidth(AppFont.body.ctFont(size: 16, weight: .regular))

        #expect(textWidth(AppFont.body.ctFont(size: 16, weight: weight)) > regular)
    }

    @Test(arguments: [AppFont.title, .heading])
    func widthAxisChangesTheGlyphs(style: AppFont) {
        let normal = textWidth(AppFont.body.ctFont(size: 16, weight: .regular))

        #expect(textWidth(style.ctFont(size: 16, weight: .regular)) > normal)
    }

    @Test func colorsFollowTheAppearance() {
        #expect(hex(AppColor.inset, .light) == "D9D9DB")
        #expect(hex(AppColor.inset, .dark) == "1D1D1F")
    }

    private func textWidth(_ font: CTFont) -> Double {
        let text = NSAttributedString(
            string: "Hjärttablett 2 831,50",
            attributes: [NSAttributedString.Key(kCTFontAttributeName as String): font]
        )
        return CTLineGetTypographicBounds(CTLineCreateWithAttributedString(text), nil, nil, nil)
    }

    private func hex(_ color: Color, _ style: UIUserInterfaceStyle) -> String {
        let resolved = UIColor(color).resolvedColor(
            with: UITraitCollection(userInterfaceStyle: style)
        )
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        resolved.getRed(&red, green: &green, blue: &blue, alpha: nil)
        return [red, green, blue]
            .map { String(format: "%02X", Int(($0 * 255).rounded())) }
            .joined()
    }
}
