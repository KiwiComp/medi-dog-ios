//
//  DogFaceView.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import AppDomain
import SwiftUI

/// A dog's face, without a surface behind it. Only the ears differ between the faces.
struct DogFaceView: View {
    /// The side of the drawings.
    private static let side: CGFloat = 86

    let face: DogFace
    let style: DogFaceStyle
    /// The size compared with the drawings, which are made for the largest tile.
    var scale: CGFloat = 1

    var body: some View {
        ZStack {
            Image(face.ears).resizable().foregroundStyle(style.ears)
            Image(.DogFace.head).resizable().foregroundStyle(style.head)
            Image(.DogFace.muzzle).resizable().foregroundStyle(style.muzzle)
            Image(.DogFace.features).resizable()
        }
        .frame(width: Self.side * scale, height: Self.side * scale)
        .accessibilityElement()
        .accessibilityLabel(Text(face.name))
        .accessibilityAddTraits(.isImage)
    }
}

extension DogFace {
    var ears: ImageResource {
        switch self {
        case .floppy: .DogFace.earsFloppy
        case .pointed: .DogFace.earsPointed
        case .folded: .DogFace.earsFolded
        case .curly: .DogFace.earsCurly
        case .long: .DogFace.earsLong
        case .large: .DogFace.earsLarge
        }
    }

    /// What VoiceOver reads.
    var name: LocalizedStringResource {
        switch self {
        case .floppy: "dog_face.floppy"
        case .pointed: "dog_face.pointed"
        case .folded: "dog_face.folded"
        case .curly: "dog_face.curly"
        case .long: "dog_face.long"
        case .large: "dog_face.large"
        }
    }
}
