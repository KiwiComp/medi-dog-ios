//
//  PressedButtonStyle.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import SwiftUI

/// Fades the button's label while the finger is down. What the label looks like is up to the
/// button, so every button in the app responds to a tap in the same way.
struct PressedButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            // Fades the surface, its shadow and the text as one picture.
            .compositingGroup()
            .opacity(configuration.isPressed ? AppOpacity.pressed : 1)
    }
}

extension ButtonStyle where Self == PressedButtonStyle {
    static var pressed: PressedButtonStyle { PressedButtonStyle() }
}
