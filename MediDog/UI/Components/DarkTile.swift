//
//  DarkTile.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import AppDomain
import SwiftUI

/// A dark square with a picture in the middle.
struct DarkTile<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        content
            .frame(width: AppTileSize.lg, height: AppTileSize.lg)
            .appSurface(
                RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous),
                fill: AppColor.tile,
                shadow: .raisedLarge
            )
    }
}

#if DEBUG
    /// `DarkTile` for previews.
    struct DarkTileStates: View {
        var body: some View {
            DarkTile { DogFaceView(face: .floppy, style: .selected) }
                .padding(AppSpacing.xxxl)
                .frame(maxWidth: .infinity)
                .background(AppColor.background)
        }
    }

    #Preview("Light") {
        DarkTileStates()
            .preferredColorScheme(.light)
    }

    #Preview("Dark") {
        DarkTileStates()
            .preferredColorScheme(.dark)
    }
#endif
