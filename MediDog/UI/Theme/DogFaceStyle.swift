//
//  DogFaceStyle.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import SwiftUI

/// The colors of a dog's face. The eyes, nose tip and mouth always have the same color.
struct DogFaceStyle {
    let ears: Color
    let head: Color
    let muzzle: Color

    /// On a dark tile.
    static let selected = DogFaceStyle(
        ears: Color(light: 0x8B8B90, dark: 0x8B8B90),
        head: Color(light: 0xD6D6D9, dark: 0xBDBDC2),
        muzzle: Color(light: 0xF6F6F7, dark: 0xD4D4D8)
    )

    /// On a raised surface.
    static let normal = DogFaceStyle(
        ears: Color(light: 0x5C5C61, dark: 0x77777C),
        head: Color(light: 0xABABB0, dark: 0xA9A9AE),
        muzzle: Color(light: 0xE9E9EB, dark: 0xDEDEE0)
    )

    /// On an inset surface.
    static let archived = DogFaceStyle(
        ears: Color(light: 0xA6A6AB, dark: 0x5A5A5F),
        head: Color(light: 0xC6C6CA, dark: 0x77777C),
        muzzle: Color(light: 0xDEDEE0, dark: 0x8B8B90)
    )
}
