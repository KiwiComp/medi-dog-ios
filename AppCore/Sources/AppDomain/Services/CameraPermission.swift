//
//  CameraPermission.swift
//  AppDomain
//
//  Created by KiwiComp on 2026-12-27.
//

/// The user's permission for the app to use the camera.
public protocol CameraPermission: Sendable {
    /// The access right now. Does not ask the user.
    func access() -> CameraAccess

    /// Asks the user, and waits for the answer. The user is only asked while the access is
    /// `notAsked`. After that, the answer is the same until it is changed in the phone's settings.
    ///
    /// - Returns: `true` when the app may use the camera.
    func requestAccess() async -> Bool
}
