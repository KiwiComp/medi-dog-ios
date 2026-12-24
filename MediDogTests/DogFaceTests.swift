//
//  DogFaceTests.swift
//  MediDogTests
//
//  Created by KiwiComp on 2026-12-24.
//

import AppDomain
import SwiftUI
import Testing

@testable import MediDog

struct DogFaceTests {
    /// Two faces that were mixed up would still build.
    @Test(arguments: DogFace.allCases)
    func earsAndNameBelongToTheFace(face: DogFace) {
        let ears = "DogFace/ears\("\(face)".capitalized)"

        #expect(face.ears == ImageResource(name: ears, bundle: .main))
        #expect(face.name.key == "dog_face.\(face)")
    }
}
