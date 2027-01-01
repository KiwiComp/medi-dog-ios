//
//  UserMessage.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

/// Something that went wrong while the user was doing something. `UI` turns it into text.
enum UserMessage: Equatable, CaseIterable {
    /// A form could not be saved. What the user typed is still there.
    case saveFailed
    /// A change that was made directly on a screen could not be saved.
    case changeFailed
    /// An expense could not be deleted.
    case deleteFailed
    /// Nothing can be saved until the user has freed up space on the phone.
    case storageFull
    /// A photo could not be downloaded, for example from iCloud without a network.
    case photoNotLoaded
    /// A photo is damaged or of an unknown kind, so the user has to choose another one.
    case photoUnreadable
}
