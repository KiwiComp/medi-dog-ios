//
//  DogChoice.swift
//  AppDomain
//
//  Created by KiwiComp on 2026-12-24.
//

import Foundation

extension Sequence<Dog> {
    /// The dogs that something can be saved for, in the order they are shown.
    ///
    /// - Parameter savedIDs: The dogs that it already belongs to, which are kept even if they are
    ///   archived.
    public func choosable(savedIDs: Set<UUID> = []) -> [Dog] {
        filter { !$0.isArchived || savedIDs.contains($0.id) }.inDisplayOrder()
    }

    /// Whether these are all the active dogs and no other dogs. Never for a single dog.
    public func areAllDogs(_ ids: Set<UUID>) -> Bool {
        ids.count > 1 && ids == activeIDs
    }

    /// The dog that is chosen from the start for something new: the one the user has filtered on, or
    /// the only one there is. Never an archived dog. `nil` when the user has to choose.
    public func preselectedID(filterID: UUID?) -> UUID? {
        let activeIDs = activeIDs
        if let filterID, activeIDs.contains(filterID) { return filterID }
        return activeIDs.count == 1 ? activeIDs.first : nil
    }

    var activeIDs: Set<UUID> { Set(filter { !$0.isArchived }.map(\.id)) }
}
