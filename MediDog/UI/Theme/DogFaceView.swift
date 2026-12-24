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
    let face: DogFace
    let style: DogFaceStyle

    var body: some View {
        ZStack {
            Image(face.ears).foregroundStyle(style.ears)
            Image(.DogFace.head).foregroundStyle(style.head)
            Image(.DogFace.muzzle).foregroundStyle(style.muzzle)
            Image(.DogFace.features)
        }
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
