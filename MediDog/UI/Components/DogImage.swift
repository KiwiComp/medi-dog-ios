//
//  DogImage.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import AppDomain
import SwiftUI

/// A dog's face on a square. Its state never changes its size.
struct DogImage: View {
    enum Appearance: CaseIterable {
        case selected
        case normal
        case archived
    }

    private let face: DogFace
    private let appearance: Appearance
    private let isSmall: Bool

    init(face: DogFace, appearance: Appearance) {
        self.face = face
        self.appearance = appearance
        isSmall = false
    }

    /// The small size, for several dogs that cannot be selected.
    init(small face: DogFace, isArchived: Bool) {
        self.face = face
        appearance = isArchived ? .archived : .normal
        isSmall = true
    }

    var body: some View {
        switch appearance {
        case .selected:
            DarkTile { DogFaceView(face: face, style: .selected) }
        case .normal:
            tile(style: .normal, fill: AppColor.card, shadow: isSmall ? .raised : .raisedLarge)
        case .archived:
            tile(
                style: .archived, fill: AppColor.inset, shadow: isSmall ? .inset : .insetLarge)
        }
    }

    private func tile(
        style: DogFaceStyle,
        fill: some ShapeStyle,
        shadow: AppShadow
    ) -> some View {
        let side = isSmall ? AppTileSize.md : AppTileSize.lg
        // The face takes as much of the tile in both sizes.
        return DogFaceView(face: face, style: style, scale: side / AppTileSize.lg)
            .frame(width: side, height: side)
            .appSurface(
                RoundedRectangle(
                    cornerRadius: isSmall ? AppRadius.md : AppRadius.lg, style: .continuous),
                fill: fill,
                shadow: shadow
            )
    }
}

#if DEBUG
    /// Every state of `DogImage`, for previews.
    struct DogImageStates: View {
        var body: some View {
            VStack(spacing: AppSpacing.xxxl) {
                HStack(spacing: AppSpacing.md) {
                    DogImage(face: .floppy, appearance: .selected)
                    DogImage(face: .pointed, appearance: .normal)
                    DogImage(face: .folded, appearance: .archived)
                }
                HStack(spacing: AppSpacing.md) {
                    DogImage(small: .pointed, isArchived: false)
                    DogImage(small: .folded, isArchived: true)
                }
            }
            .padding(.vertical, AppSpacing.xxxl)
            .frame(maxWidth: .infinity)
            .background(AppColor.background)
        }
    }

    #Preview("Light") {
        DogImageStates()
            .preferredColorScheme(.light)
    }

    #Preview("Dark") {
        DogImageStates()
            .preferredColorScheme(.dark)
    }
#endif
