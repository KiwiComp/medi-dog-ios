//
//  DogFaceTests.swift
//  AppDomainTests
//
//  Created by KiwiComp on 2026-12-24.
//

import AppDomain
import Testing

struct DogFaceTests {
    @Test(arguments: [
        (DogFace.floppy, 1, DogFace.pointed),
        (.floppy, -1, .large),
        (.large, 1, .floppy),
        (.folded, 0, .folded),
        (.floppy, -7, .large),
        (.large, 13, .floppy),
    ])
    func facesStartOverAtBothEnds(face: DogFace, steps: Int, expected: DogFace) {
        #expect(face.moved(by: steps) == expected)
    }

    /// The values are stored, so a dog would lose its face if one of them changed.
    @Test func storedValuesDoNotChange() {
        #expect(
            DogFace.allCases.map(\.rawValue)
                == ["floppy", "pointed", "folded", "curly", "long", "large"])
    }
}
