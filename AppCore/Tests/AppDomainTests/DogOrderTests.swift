//
//  DogOrderTests.swift
//  AppDomainTests
//
//  Created by KiwiComp on 2026-12-24.
//

import AppDomain
import Foundation
import Testing

struct DogOrderTests {
    @Test func dogsAreInTheOrderTheyWereAddedWithArchivedLast() {
        let dogs = [
            dog("Molly", added: 1, isArchived: true),
            dog("Sigge", added: 3),
            dog("Svea", added: 0, isArchived: true),
            dog("Bella", added: 2),
        ]

        #expect(dogs.inDisplayOrder().map(\.details.name) == ["Bella", "Sigge", "Svea", "Molly"])
    }

    private func dog(_ name: String, added: TimeInterval, isArchived: Bool = false) -> Dog {
        let date = Date(timeIntervalSinceReferenceDate: added)
        return Dog(
            details: DogDetails(name: name),
            createdAt: date,
            archivedDate: isArchived ? date : nil,
            updatedAt: date
        )
    }
}
