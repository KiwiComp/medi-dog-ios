//
//  AVCameraPermission.swift
//  AppData
//
//  Created by KiwiComp on 2026-12-27.
//

import AVFoundation
import AppDomain

/// The permission in iOS. AVFoundation calls it video, also when the camera only takes photos.
struct AVCameraPermission: CameraPermission {
    func access() -> CameraAccess {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .notDetermined: .notAsked
        case .authorized: .allowed
        case .denied: .denied
        case .restricted: .restricted
        // A status that Apple adds later. The camera is only opened when it is known to be allowed.
        @unknown default: .denied
        }
    }

    func requestAccess() async -> Bool {
        await AVCaptureDevice.requestAccess(for: .video)
    }
}
