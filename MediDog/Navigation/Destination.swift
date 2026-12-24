//
//  Destination.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import Foundation

/// What can be opened from a tab.
enum Destination: Hashable, Identifiable {
    case newDog
    case editDog(UUID)
    /// Has the dog that the expense is probably for, if it is known.
    case newExpense(dogID: UUID?)
    case expense(UUID)
    case editExpense(UUID)

    var id: Self { self }
}
