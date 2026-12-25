//
//  AppFont.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-23.
//

import CoreText
import SwiftUI

/// A text style in Archivo that follows the text size set in iOS. Use it with `appFont`.
struct AppFont {
    enum Weight: CGFloat {
        case regular = 400
        case medium = 500
        case semibold = 600
    }

    /// The size in points at the default text size.
    let size: CGFloat
    /// The value on the font's width axis: 100 is normal, 112 SemiExpanded and 125 Expanded.
    let width: CGFloat
    /// The weight used when no other is asked for.
    let weight: Weight
    /// The system text style whose scaling this style follows.
    let textStyle: Font.TextStyle

    static let caption = AppFont(size: 13, width: 100, weight: .regular, textStyle: .footnote)
    static let body = AppFont(size: 16, width: 100, weight: .regular, textStyle: .body)
    static let title = AppFont(size: 20, width: 112, weight: .medium, textStyle: .title3)
    static let heading = AppFont(size: 26, width: 125, weight: .regular, textStyle: .title)
    static let display = AppFont(size: 36, width: 125, weight: .regular, textStyle: .largeTitle)

    /// The variable font in `Resources/Fonts`, under the name of its default instance.
    private static let fontName = "Archivo-SemiBold"

    fileprivate func ctFont(size: CGFloat, weight: Weight) -> CTFont {
        let variations = [
            Self.axis("wght"): weight.rawValue,
            Self.axis("wdth"): width,
        ]
        let attributes: [CFString: Any] = [
            kCTFontNameAttribute: Self.fontName,
            kCTFontVariationAttribute: variations,
        ]
        let descriptor = CTFontDescriptorCreateWithAttributes(attributes as CFDictionary)
        return CTFontCreateWithFontDescriptor(descriptor, size, nil)
    }

    /// Core Text identifies a variation axis by its four-letter tag read as a number.
    private static func axis(_ tag: String) -> Int {
        tag.utf8.reduce(0) { $0 << 8 | Int($1) }
    }
}

private struct AppFontModifier: ViewModifier {
    @ScaledMetric private var size: CGFloat
    private let style: AppFont
    private let weight: AppFont.Weight

    init(style: AppFont, weight: AppFont.Weight) {
        _size = ScaledMetric(wrappedValue: style.size, relativeTo: style.textStyle)
        self.style = style
        self.weight = weight
    }

    func body(content: Content) -> some View {
        content.font(Font(style.ctFont(size: size, weight: weight)))
    }
}

extension View {
    /// Sets the font to one of the app's text styles, optionally in another weight.
    func appFont(_ style: AppFont, weight: AppFont.Weight? = nil) -> some View {
        modifier(AppFontModifier(style: style, weight: weight ?? style.weight))
    }
}
