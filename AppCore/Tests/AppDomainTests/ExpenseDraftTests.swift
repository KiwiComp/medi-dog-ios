//
//  ExpenseDraftTests.swift
//  AppDomainTests
//
//  Created by KiwiComp on 2026-12-24.
//

import AppDomain
import Foundation
import Testing

struct ExpenseDraftTests {
    private static let today = CalendarDay(year: 2026, month: 12, day: 24)
    private static let locale = Locale(identifier: "sv_SE")
    private static let dogID = UUID()

    @Test func filledInDraftGivesTheDetails() {
        var draft = ExpenseDraft(date: Self.today, dogIDs: [Self.dogID])
        draft.amount = "349,50"
        draft.category = .food
        draft.date = CalendarDay(year: 2026, month: 12, day: 23)
        draft.note = "  Tuggben "

        #expect(
            draft.details(today: Self.today)
                == ExpenseDetails(
                    amount: 349.5,
                    category: .food,
                    dogIDs: [Self.dogID],
                    date: CalendarDay(year: 2026, month: 12, day: 23),
                    note: "Tuggben"
                )
        )
    }

    @Test func aNoteIsNotNeeded() {
        #expect(Self.valid.details(today: Self.today)?.note == "")
    }

    @Test(arguments: ["", "0", "fem", "10000000"])
    func anAmountIsRequired(amount: String) {
        var draft = Self.valid
        #expect(draft.details(today: Self.today) != nil)

        draft.amount = amount

        #expect(draft.details(today: Self.today) == nil)
    }

    @Test func aCategoryIsRequiredAndNeverSuggested() {
        #expect(ExpenseDraft(date: Self.today, dogIDs: [Self.dogID]).category == nil)

        var draft = Self.valid
        draft.category = nil

        #expect(draft.details(today: Self.today) == nil)
    }

    @Test func aDogIsRequiredAndSeveralCanBeChosen() {
        var draft = Self.valid
        let otherID = UUID()

        draft.toggleDog(id: otherID)
        #expect(draft.details(today: Self.today)?.dogIDs == [Self.dogID, otherID])

        draft.toggleDog(id: Self.dogID)
        #expect(draft.details(today: Self.today)?.dogIDs == [otherID])

        draft.toggleDog(id: otherID)
        #expect(draft.details(today: Self.today) == nil)
    }

    @Test func allDogsAreTheActiveOnes() {
        let bella = Self.dog()
        let sigge = Self.dog()
        let molly = Self.dog(isArchived: true)
        let dogs = [bella, sigge, molly]
        var draft = ExpenseDraft(date: Self.today, dogIDs: [bella.id, molly.id])

        draft.toggleAllDogs(in: dogs)
        #expect(draft.dogIDs == [bella.id, sigge.id])

        draft.toggleAllDogs(in: dogs)
        #expect(draft.dogIDs.isEmpty)

        draft.toggleAllDogs(in: dogs)
        #expect(draft.dogIDs == [bella.id, sigge.id])
    }

    @Test func theDateCanBeTodayButNotTomorrow() {
        var draft = Self.valid
        draft.date = Self.today
        #expect(draft.details(today: Self.today) != nil)

        draft.date = Self.today.moved(by: 1)

        #expect(draft.lastDate(today: Self.today) == Self.today)
        #expect(draft.details(today: Self.today) == nil)
    }

    /// The clock can have been changed, or the user can have travelled west.
    @Test func aSavedDateLaterThanTodayIsKeptButCannotBeMovedAhead() {
        let tomorrow = Self.today.moved(by: 1)
        var draft = ExpenseDraft(
            ExpenseDetails(amount: 5, category: .vet, dogIDs: [Self.dogID], date: tomorrow),
            receipt: nil,
            locale: Self.locale
        )
        #expect(draft.lastDate(today: Self.today) == tomorrow)
        #expect(draft.details(today: Self.today)?.date == tomorrow)

        draft.date = tomorrow.moved(by: 1)

        #expect(draft.details(today: Self.today) == nil)
    }

    @Test func savedExpenseIsUnchangedWhenNothingIsEdited() {
        let details = ExpenseDetails(
            amount: 1450.25,
            category: .accessories,
            dogIDs: [Self.dogID, UUID()],
            date: CalendarDay(year: 2026, month: 10, day: 27),
            note: "Regntäcke"
        )

        let draft = ExpenseDraft(details, receipt: nil, locale: Self.locale)

        #expect(draft.amount == "1450,25")
        #expect(draft.details(today: Self.today) == details)
    }

    // MARK: Receipt

    private static let photo = Data("Photo".utf8)
    private static let otherPhoto = Data("Another photo".utf8)

    @Test(arguments: [photo, nil])
    func aSavedReceiptCanBeReplacedOrRemoved(saved: Data?) throws {
        var draft = ExpenseDraft(
            try #require(Self.valid.details(today: Self.today)),
            receipt: saved,
            locale: Self.locale
        )
        #expect(draft.receipt == saved)
        #expect(draft.receiptChange == .keep)

        draft.receipt = Self.otherPhoto
        #expect(draft.receiptChange == .replace(Self.otherPhoto))

        draft.receipt = nil
        #expect(draft.receiptChange == (saved == nil ? .keep : .remove))

        draft.receipt = saved
        #expect(draft.receiptChange == .keep)
    }

    @Test func aReceiptIsNotNeeded() {
        #expect(Self.valid.receipt == nil)
        #expect(Self.valid.details(today: Self.today) != nil)
    }

    // MARK: Unsaved expense

    /// The app starts the next day, with the only dog chosen from the start.
    @Test func aNewExpenseIsPutBackAsItWasTyped() {
        var draft = ExpenseDraft(date: Self.today)
        draft.amount = "349,"
        draft.category = .food
        draft.dogIDs = [Self.dogID, UUID()]
        draft.date = Self.today.moved(by: -1)
        draft.note = " Tugg "
        let unsaved = draft.unsavedExpense(expenseID: nil)
        #expect(unsaved.expenseID == nil)

        var restored = ExpenseDraft(date: Self.today.moved(by: 1), dogIDs: [Self.dogID])
        #expect(restored != draft)
        restored.restore(unsaved)

        #expect(restored == draft)
    }

    /// The values that are saved must not come back.
    @Test func whatWasRemovedFromASavedExpenseIsStillRemoved() throws {
        var details = try #require(Self.valid.details(today: Self.today))
        details.note = "Tuggben"
        let saved = ExpenseDraft(details, receipt: Self.photo, locale: Self.locale)
        var draft = saved
        draft.amount = ""
        draft.dogIDs = []
        draft.note = ""
        draft.receipt = nil
        let expenseID = UUID()
        let unsaved = draft.unsavedExpense(expenseID: expenseID)
        #expect(unsaved.expenseID == expenseID)

        var restored = saved
        #expect(restored != draft)
        restored.restore(unsaved)

        #expect(restored == draft)
        #expect(restored.receiptChange == .remove)
    }

    /// Otherwise the user could not save the expense after the app has been closed.
    @Test func aSavedDateLaterThanTodayIsStillAllowed() {
        let tomorrow = Self.today.moved(by: 1)
        let saved = ExpenseDraft(
            ExpenseDetails(amount: 5, category: .vet, dogIDs: [Self.dogID], date: tomorrow),
            receipt: nil,
            locale: Self.locale
        )
        var draft = saved
        draft.amount = "10"

        var restored = saved
        restored.restore(draft.unsavedExpense(expenseID: UUID()))

        let details = restored.details(today: Self.today)
        #expect(details?.amount == 10)
        #expect(details?.date == tomorrow)
        #expect(restored.receiptChange == .keep)
    }

    private static func dog(isArchived: Bool = false) -> Dog {
        Dog(
            details: DogDetails(name: "Dog"),
            createdAt: .distantPast,
            archivedDate: isArchived ? .distantPast : nil,
            updatedAt: .distantPast
        )
    }

    private static let valid: ExpenseDraft = {
        var draft = ExpenseDraft(date: today, dogIDs: [dogID])
        draft.amount = "349,50"
        draft.category = .food
        return draft
    }()
}
