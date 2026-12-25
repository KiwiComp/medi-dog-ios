//
//  ThemeTests.swift
//  MediDogTests
//
//  Created by KiwiComp on 2026-12-23.
//

import SwiftUI
import Testing
import UIKit

@testable import MediDog

@MainActor
struct ThemeTests {
    /// A missing font file, or the wrong name, would silently give another font.
    @Test func archivoIsLoaded() {
        #expect(!UIFont.fontNames(forFamilyName: "Archivo").isEmpty)

        let archivo = Text(Self.text).font(.custom("Archivo-SemiBold", size: AppFont.body.size))

        #expect(textWidth(.body, weight: .semibold) == size(of: archivo).width)
    }

    @Test(arguments: [AppFont.Weight.medium, .semibold])
    func weightChangesTheGlyphs(weight: AppFont.Weight) {
        #expect(textWidth(.body, weight: weight) > textWidth(.body, weight: .regular))
    }

    @Test(arguments: [AppFont.title, .heading])
    func widthAxisChangesTheGlyphs(style: AppFont) {
        // The same size as the body text, so that only the width axis differs.
        let wide = AppFont(
            size: AppFont.body.size, width: style.width, weight: .regular, textStyle: .body)

        #expect(textWidth(wide, weight: .regular) > textWidth(.body, weight: .regular))
    }

    @Test func colorsFollowTheAppearance() {
        #expect(hex(AppColor.inset, .light) == "D9D9DB")
        #expect(hex(AppColor.inset, .dark) == "1D1D1F")
    }

    private static let text = "Hjärttablett 2 831,50"

    private func textWidth(_ style: AppFont, weight: AppFont.Weight) -> CGFloat {
        size(of: Text(Self.text).appFont(style, weight: weight)).width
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
