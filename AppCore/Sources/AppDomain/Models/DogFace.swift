//
//  DogFace.swift
//  AppDomain
//
//  Created by KiwiComp on 2026-12-24.
//

/// The drawn face that the user picks for a dog, named after its ears.
///
/// The raw value is stored, so it must never change.
public enum DogFace: String, CaseIterable, Sendable {
    case floppy
    case pointed
    case folded
    case curly
    case long
    case large

    /// The face a number of steps ahead, or back if it is negative. Starts over after the last one.
    public func moved(by steps: Int) -> DogFace {
        let faces = Self.allCases
        let index = (faces.firstIndex(of: self) ?? 0) + steps % faces.count
        return faces[(index + faces.count) % faces.count]
    }
}
