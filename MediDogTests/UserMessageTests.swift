//
//  UserMessageTests.swift
//  MediDogTests
//
//  Created by KiwiComp on 2026-12-24.
//

import Testing

@testable import MediDog

struct UserMessageTests {
    /// A text that is missing in the String Catalog is shown as its key.
    @Test(arguments: UserMessage.allCases)
    func hasATitleATextAndAButton(message: UserMessage) {
        for text in [message.title, message.text, message.action] {
            #expect(!text.isEmpty)
            #expect(!text.contains("common."))
        }
    }

    @Test func aPhotoThatCannotBeReadIsNotTriedAgain() {
        #expect(UserMessage.photoUnreadable.action != UserMessage.photoNotLoaded.action)
    }

    @Test func onlyAFormSaysThatTheTextIsStillThere() {
        #expect(UserMessage.saveFailed.text != UserMessage.changeFailed.text)
    }
}
