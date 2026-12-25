//
//  AppShadow.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-23.
//

import SwiftUI

/// A shadow from the design, made of outer and inner parts. Use it with `appSurface`, or with
/// `appShadow` around an icon.
struct AppShadow {
    struct Part {
        let color: Color
        let radius: CGFloat
        let x: CGFloat
        let y: CGFloat
        /// How much larger than the surface the shape that casts an outer part is.
        var spread: CGFloat = 0
    }

    var outer: [Part] = []
    var inner: [Part] = []

    /// This shadow with the parts of another one added.
    func adding(_ other: AppShadow) -> AppShadow {
        AppShadow(outer: outer + other.outer, inner: inner + other.inner)
    }

    static let raisedSmall = AppShadow(outer: [
        Part(color: Color(light: 0xABABAF, dark: 0x101012), radius: 3.5, x: 3, y: 3),
        Part(color: Color(light: 0xEDEDEE, dark: 0x3C3C40), radius: 2.5, x: -2, y: -2),
    ])

    static let raised = AppShadow(outer: [
        Part(color: Color(light: 0xB0B0B4, dark: 0x101012), radius: 4.5, x: 4, y: 4),
        Part(color: Color(light: 0xFAFAFB, dark: 0x323235), radius: 4.5, x: -4, y: -4),
    ])

    static let raisedLarge = AppShadow(outer: [
        Part(color: Color(light: 0xB8B8BC, dark: 0x141416), radius: 9, x: 8, y: 8),
        Part(color: Color(light: 0xFAFAFB, dark: 0x323235), radius: 8, x: -7, y: -7),
    ])

    static let card = AppShadow(
        outer: [
            Part(color: Color(light: 0xB8B8BC, dark: 0x141416), radius: 11, x: 10, y: 10),
            Part(color: Color(light: 0xFAFAFB, dark: 0x323235), radius: 9, x: -8, y: -8),
        ],
        inner: [
            Part(color: Color(light: 0xF7F7F8, dark: 0x48484C), radius: 0.5, x: 1, y: 1)
        ]
    )

    static let insetSmall = AppShadow(inner: [
        Part(color: Color(light: 0xB4B4B8, dark: 0x0E0E10), radius: 2.5, x: 3, y: 3),
        Part(color: Color(light: 0xF5F5F6, dark: 0x2B2B2E), radius: 2.5, x: -3, y: -3),
    ])

    static let inset = AppShadow(inner: [
        Part(color: Color(light: 0xB9B9BD, dark: 0x0E0E10), radius: 4.5, x: 5, y: 5),
        Part(color: Color(light: 0xF7F7F8, dark: 0x2B2B2E), radius: 4.5, x: -5, y: -5),
    ])

    static let insetLarge = AppShadow(inner: [
        Part(color: Color(light: 0xBDBDC1, dark: 0x0E0E10), radius: 6, x: 6, y: 6),
        Part(color: Color(light: 0xF6F6F7, dark: 0x2B2B2E), radius: 6, x: -6, y: -6),
    ])

    static let sheet = AppShadow(
        outer: [
            Part(
                color: Color(light: 0x1B1B1D, lightOpacity: 0.28, dark: 0x000000, darkOpacity: 0.5),
                radius: 15, x: 0, y: -12)
        ],
        inner: [
            Part(color: Color(light: 0xF9F9FA, dark: 0x48484C), radius: 0.5, x: 1, y: 2)
        ]
    )

    static let popup = AppShadow(
        outer: [
            Part(
                color: Color(light: 0x1B1B1D, lightOpacity: 0.36, dark: 0x000000, darkOpacity: 0.6),
                radius: 18, x: 0, y: 16)
        ],
        inner: [
            Part(color: Color(light: 0xFFFFFF, dark: 0x48484C), radius: 0.5, x: 1, y: 1)
        ]
    )

    /// Added to the surface's own shadow with `adding(_:)`.
    static let errorGlow = AppShadow(outer: [
        Part(
            color: Color(light: 0xCE4A18, lightOpacity: 0.38, dark: 0xFF7038, darkOpacity: 0.45),
            radius: 4.5, x: 0, y: 0, spread: 1)
    ])

    /// Around an icon, with `appShadow(_:)`.
    static let paper = AppShadow(outer: [
        Part(color: Color(light: 0x8E8E94, dark: 0x101012), radius: 1, x: 1, y: 1)
    ])
}

extension View {
    /// Puts the outer parts of a shadow around what the view draws, such as an icon. Their spread is
    /// not used, since the view has no shape that can grow.
    func appShadow(_ shadow: AppShadow) -> some View {
        background {
            ForEach(shadow.outer.indices, id: \.self) { index in
                let part = shadow.outer[index]
                self.shadow(color: part.color, radius: part.radius, x: part.x, y: part.y)
            }
        }
    }

    /// Puts a surface with the given shape, fill and shadow behind the view.
    func appSurface(
        _ shape: some InsettableShape,
        fill: some ShapeStyle,
        shadow: AppShadow
    ) -> some View {
        background {
            ZStack {
                ForEach(shadow.outer.indices, id: \.self) { index in
                    let part = shadow.outer[index]
                    shape
                        .inset(by: -part.spread)
                        .fill(fill)
                        .shadow(color: part.color, radius: part.radius, x: part.x, y: part.y)
                }
                shape.fill(
                    shadow.inner.reduce(AnyShapeStyle(fill)) { style, part in
                        AnyShapeStyle(
                            style.shadow(
                                .inner(color: part.color, radius: part.radius, x: part.x, y: part.y)
                            )
                        )
                    }
                )
            }
        }
    }
}
