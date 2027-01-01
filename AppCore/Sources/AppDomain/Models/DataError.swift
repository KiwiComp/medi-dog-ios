//
//  DataError.swift
//  AppDomain
//
//  Created by KiwiComp on 2026-12-23.
//

public enum DataError: Error {
    case loadFailed
    case saveFailed
    /// Nothing was saved, and trying again does not help until the user has made room.
    case storageFull
}

extension Error {
    /// The user has to free up space on the device.
    public var isStorageFull: Bool { self as? DataError == .storageFull }
}
