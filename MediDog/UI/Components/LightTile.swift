//
//  LightTile.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-25.
//

import SwiftUI

/// A small light square with an icon in the middle, to the left in a row.
///
/// VoiceOver does not read the icon, so the row has to say what it means.
struct LightTile: View {
    /// It has the size `AppIconSize.lg`.
    let icon: AppIcon

    var body: some View {
        Image(icon.resource)
            .foregroundStyle(AppColor.text)
            .frame(width: AppTileSize.sm, height: AppTileSize.sm)
            .appSurface(
                RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous),
                fill: AppColor.card,
                shadow: .raisedSmall
            )
            .accessibilityHidden(true)
    }
}

#if DEBUG
    /// `LightTile` for previews.
    struct LightTileStates: View {
        var body: some View {
            HStack(spacing: AppSpacing.xl) {
                LightTile(icon: .food)
                LightTile(icon: .accessory)
            }
            .padding(AppSpacing.xxxl)
            .frame(maxWidth: .infinity)
            .background(AppColor.inset)
        }
    }

    #Preview("Light") {
        LightTileStates()
            .preferredColorScheme(.light)
    }

    #Preview("Dark") {
        LightTileStates()
            .preferredColorScheme(.dark)
    }
#endif
