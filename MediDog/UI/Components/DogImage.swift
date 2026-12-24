//
//  DogImage.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import AppDomain
import SwiftUI

/// A dog's face on a square. It has the same size in every state.
struct DogImage: View {
    enum Appearance: CaseIterable {
        case selected
        case normal
        case archived
    }

    let face: DogFace
    let appearance: Appearance

    var body: some View {
        switch appearance {
        case .selected:
            DarkTile { DogFaceView(face: face, style: .selected) }
        case .normal:
            tile(style: .normal, fill: AppColor.card, shadow: .raisedLarge)
        case .archived:
            tile(style: .archived, fill: AppColor.inset, shadow: .insetLarge)
        }
    }

    private func tile(
        style: DogFaceStyle,
        fill: some ShapeStyle,
        shadow: AppShadow
    ) -> some View {
        DogFaceView(face: face, style: style)
            .frame(width: AppTileSize.lg, height: AppTileSize.lg)
            .appSurface(
                RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous),
                fill: fill,
                shadow: shadow
            )
    }
}

#if DEBUG
    /// Every state of `DogImage`, for previews.
    struct DogImageStates: View {
        var body: some View {
            HStack(spacing: AppSpacing.md) {
                DogImage(face: .floppy, appearance: .selected)
                DogImage(face: .pointed, appearance: .normal)
                DogImage(face: .folded, appearance: .archived)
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
