//
//  DogDraftTests.swift
//  AppDomainTests
//
//  Created by KiwiComp on 2026-12-24.
//

import AppDomain
import Foundation
import Testing

struct DogDraftTests {
    private static let today = CalendarDay(year: 2026, month: 12, day: 24)
    private static let locale = Locale(identifier: "sv_SE")

    @Test func filledInDraftGivesTheDetails() {
        var draft = DogDraft()
        draft.name = "  Bella "
        draft.weight = "24,5"
        draft.birthDate = CalendarDay(year: 2020, month: 5, day: 14)
        draft.face = .long

        #expect(
            draft.details(today: Self.today)
                == DogDetails(
                    name: "Bella",
                    birthDate: CalendarDay(year: 2020, month: 5, day: 14),
                    weight: Decimal(string: "24.5"),
                    face: .long
                )
        )
    }

    @Test func onlyANameAndAnUnknownBirthDateAreEnough() {
        var draft = DogDraft()
        draft.name = "Bella"
        draft.isBirthDateUnknown = true

        #expect(draft.details(today: Self.today) == DogDetails(name: "Bella"))
    }

    @Test(arguments: ["", "   "])
    func nameIsRequired(name: String) {
        var draft = Self.valid
        #expect(draft.details(today: Self.today) != nil)

        draft.name = name

        #expect(draft.details(today: Self.today) == nil)
    }

    @Test func wrongWeightCannotBeSaved() {
        var draft = Self.valid
        draft.weight = "151"

        #expect(draft.details(today: Self.today) == nil)
    }

    @Test func birthDateMustBeAnswered() {
        var draft = Self.valid
        draft.birthDate = nil

        #expect(draft.birthDateStatus(today: Self.today) == .missing)
        #expect(draft.details(today: Self.today) == nil)
    }

    @Test func birthDateCanBeTodayButNotTomorrow() {
        var draft = Self.valid
        draft.birthDate = Self.today
        #expect(draft.birthDateStatus(today: Self.today) == .known(.underAMonth))
        #expect(draft.details(today: Self.today) != nil)

        draft.birthDate = CalendarDay(year: 2026, month: 12, day: 25)

        #expect(draft.birthDateStatus(today: Self.today) == .inTheFuture)
        #expect(draft.details(today: Self.today) == nil)
    }

    @Test func unknownBirthDateIsNotSavedButRemembered() {
        var draft = Self.valid
        draft.isBirthDateUnknown = true
        #expect(draft.birthDateStatus(today: Self.today) == .unknown)
        #expect(draft.details(today: Self.today)?.birthDate == nil)

        draft.isBirthDateUnknown = false

        #expect(draft.details(today: Self.today)?.birthDate == Self.valid.birthDate)
    }

    @Test(arguments: [
        DogDetails(
            name: "Bella",
            birthDate: CalendarDay(year: 2020, month: 5, day: 14),
            weight: 18.25,
            face: .curly
        ),
        DogDetails(name: "Sigge"),
    ])
    func savedDogIsUnchangedWhenNothingIsEdited(details: DogDetails) {
        let draft = DogDraft(details, locale: Self.locale)

        #expect(draft.details(today: Self.today) == details)
    }

    private static let valid: DogDraft = {
        var draft = DogDraft()
        draft.name = "Bella"
        draft.birthDate = CalendarDay(year: 2020, month: 5, day: 14)
        return draft
    }()
}
