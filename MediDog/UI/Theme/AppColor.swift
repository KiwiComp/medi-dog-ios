//
//  AppColor.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-23.
//

import SwiftUI
import UIKit

/// The app's colors. Each one switches between its light and dark value by itself.
enum AppColor {
    // Surfaces
    static let background = Color(light: 0xDEDEE0, dark: 0x252527)
    static let raised = Color(light: 0xE4E4E6, dark: 0x37373A)
    static let selected = Color(light: 0xEBEBED, dark: 0x414145)
    static let popup = Color(light: 0xECECEE, dark: 0x38383B)
    static let inset = Color(light: 0xD9D9DB, dark: 0x1D1D1F)
    static let panel = Color(light: 0xCDCDD0, dark: 0x1A1A1C)
    static let highlight = Color(light: 0xD6D6D9, dark: 0x4C4C51)
    static let primary = Color(light: 0x1B1B1D, dark: 0xC6C6CB)
    static let danger = Color(light: 0x9A2F0D, dark: 0xB5401A)
    static let missed = Color(light: 0xB93C14, dark: 0xC8451A)
    static let bar = Color(light: 0x2A2A2D, dark: 0xB4B4BA)
    static let paper = Color(light: 0xFBFBF9, dark: 0xBDBDC2)

    // Text and lines
    static let text = Color(light: 0x1B1B1D, dark: 0xDEDEE2)
    static let textSecondary = Color(light: 0x4A4A4F, dark: 0xB2B2B7)
    static let textMuted = Color(light: 0x5A5A5F, dark: 0xA2A2A7)
    static let disabled = Color(light: 0xA2A2A7, dark: 0x5E5E63)
    static let onPrimary = Color(light: 0xF6F6F7, dark: 0x1B1B1D)
    static let onDanger = Color(light: 0xFFFFFF, dark: 0xFFFFFF)
    static let onTile = Color(light: 0xF4F4F5, dark: 0xDEDEE2)
    static let error = Color(light: 0x9A2F0D, dark: 0xFF8F66)
    static let onPaper = Color(light: 0x5A5A5F, dark: 0x37373A)
    static let line = Color(light: 0xB4B4B9, dark: 0x48484C)
    static let handle = Color(light: 0xA4A4A9, dark: 0x6A6A6F)

    /// Behind sheets and questions.
    static let scrim = Color(light: 0x1B1B1D, lightOpacity: 0.42, dark: 0x000000, darkOpacity: 0.55)

    // Gradients. The points give the same direction as the design's 145° and 160° on a square.
    static let card = LinearGradient(
        colors: [
            Color(light: 0xE6E6E8, dark: 0x323235),
            Color(light: 0xD9D9DB, dark: 0x29292B),
        ],
        startPoint: UnitPoint(x: 0.1, y: -0.07),
        endPoint: UnitPoint(x: 0.9, y: 1.07)
    )
    static let tile = LinearGradient(
        stops: [
            Gradient.Stop(color: Color(light: 0x57575B, dark: 0x707075), location: 0),
            Gradient.Stop(color: Color(light: 0x202022, dark: 0x3E3E42), location: 0.7),
        ],
        startPoint: UnitPoint(x: 0.28, y: -0.1),
        endPoint: UnitPoint(x: 0.72, y: 1.1)
    )
}

extension Color {
    /// A color from two `0xRRGGBB` values that follows the light or dark appearance.
    init(light: UInt32, lightOpacity: Double = 1, dark: UInt32, darkOpacity: Double = 1) {
        self.init(
            uiColor: UIColor { traits in
                traits.userInterfaceStyle == .dark
                    ? UIColor(hex: dark, opacity: darkOpacity)
                    : UIColor(hex: light, opacity: lightOpacity)
            }
        )
    }
}

extension UIColor {
    fileprivate convenience init(hex: UInt32, opacity: Double) {
        self.init(
            red: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: opacity
        )
    }
}
