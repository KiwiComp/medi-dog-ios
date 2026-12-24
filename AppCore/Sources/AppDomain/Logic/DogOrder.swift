//
//  DogOrder.swift
//  AppDomain
//
//  Created by KiwiComp on 2026-12-24.
//

import Foundation

extension Sequence<Dog> {
    /// In the order they were added, with the archived ones last.
    public func inDisplayOrder() -> [Dog] {
        sorted { first, second in
            if first.isArchived != second.isArchived { return second.isArchived }
            if first.createdAt != second.createdAt { return first.createdAt < second.createdAt }
            // Keeps the order the same every time, if two dogs were added at the same moment.
            return first.id.uuidString < second.id.uuidString
        }
    }
}
