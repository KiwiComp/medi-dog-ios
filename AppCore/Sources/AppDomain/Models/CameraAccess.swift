//
//  CameraAccess.swift
//  AppDomain
//
//  Created by KiwiComp on 2026-12-27.
//

/// Whether the app may use the camera.
public enum CameraAccess: Sendable {
    /// The user has not been asked yet.
    case notAsked
    case allowed
    /// The user has said no, and can change it in the phone's settings.
    case denied
    /// The user cannot allow it, for example because of Screen Time.
    case restricted
}
