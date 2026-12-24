//
//  DogChoiceTests.swift
//  AppDomainTests
//
//  Created by KiwiComp on 2026-12-24.
//

import AppDomain
import Foundation
import Testing

struct DogChoiceTests {
    private let bella = dog("Bella", added: 1)
    private let sigge = dog("Sigge", added: 2)
    private let molly = dog("Molly", added: 0, isArchived: true)

    @Test func archivedDogsCannotBeChosen() {
        #expect([sigge, molly, bella].choosable() == [bella, sigge])
    }

    @Test func somethingSavedKeepsItsArchivedDogs() {
        let dogs = [sigge, molly, bella]

        #expect(dogs.choosable(savedIDs: [molly.id, bella.id]) == [bella, sigge, molly])
        #expect(dogs.choosable(savedIDs: [bella.id]) == [bella, sigge])
    }

    @Test func allDogsAreAllTheActiveOnesAndNoOthers() {
        let dogs = [bella, sigge, molly]

        #expect(dogs.areAllDogs([bella.id, sigge.id]))
        #expect(!dogs.areAllDogs([bella.id]))
        #expect(!dogs.areAllDogs([bella.id, molly.id]))
        #expect(!dogs.areAllDogs([bella.id, sigge.id, molly.id]))
        #expect(!dogs.areAllDogs([]))
    }

    @Test func aSingleDogIsNotAllDogs() {
        #expect(![bella, molly].areAllDogs([bella.id]))
        #expect(![Dog]().areAllDogs([]))
    }

    @Test func theFilteredDogIsPreselected() {
        #expect([bella, sigge, molly].preselectedID(filterID: sigge.id) == sigge.id)
    }

    @Test func theUserChoosesBetweenSeveralDogs() {
        #expect([bella, sigge].preselectedID(filterID: nil) == nil)
        #expect([Dog]().preselectedID(filterID: nil) == nil)
    }

    @Test func theOnlyActiveDogIsPreselected() {
        #expect([molly, bella].preselectedID(filterID: nil) == bella.id)
    }

    @Test func anArchivedDogIsNeverPreselected() {
        #expect([molly].preselectedID(filterID: nil) == nil)
        #expect([molly].preselectedID(filterID: molly.id) == nil)
        #expect([molly, bella].preselectedID(filterID: molly.id) == bella.id)
        #expect([molly, bella, sigge].preselectedID(filterID: molly.id) == nil)
    }

    private static func dog(
        _ name: String, added: TimeInterval, isArchived: Bool = false
    ) -> Dog {
        let date = Date(timeIntervalSinceReferenceDate: added)
        return Dog(
            details: DogDetails(name: name),
            createdAt: date,
            archivedDate: isArchived ? date : nil,
            updatedAt: date
        )
    }
}
