//
//  FakeCameraPermission.swift
//  MediDogTests
//
//  Created by KiwiComp on 2026-12-27.
//

import AppDomain

/// Has the same access all the time, whatever the user answers.
struct FakeCameraPermission: CameraPermission {
    var currentAccess = CameraAccess.notAsked
    /// What the user says when iOS asks.
    var answer = false

    func access() -> CameraAccess { currentAccess }

    func requestAccess() async -> Bool { answer }
}
