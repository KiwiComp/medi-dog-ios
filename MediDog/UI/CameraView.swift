//
//  CameraView.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-25.
//

import SwiftUI
import UIKit

/// The camera in iOS, for one photo that the user takes and approves. The photo is not saved in
/// Photos. Open it only when the app may use the camera, since the picture is black otherwise.
struct CameraView: UIViewControllerRepresentable {
    /// `false` when the device has no camera.
    static var isAvailable: Bool { UIImagePickerController.isSourceTypeAvailable(.camera) }

    let onPhoto: (UIImage) -> Void
    let onCancel: () -> Void

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let controller = UIImagePickerController()
        controller.sourceType = .camera
        controller.delegate = context.coordinator
        return controller
    }

    func updateUIViewController(_ controller: UIImagePickerController, context: Context) {
        context.coordinator.view = self
    }

    func makeCoordinator() -> Coordinator { Coordinator(view: self) }

    final class Coordinator: NSObject, UIImagePickerControllerDelegate,
        UINavigationControllerDelegate
    {
        var view: CameraView

        init(view: CameraView) {
            self.view = view
        }

        func imagePickerController(
            _ picker: UIImagePickerController,
            didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]
        ) {
            if let photo = info[.originalImage] as? UIImage {
                view.onPhoto(photo)
            } else {
                view.onCancel()
            }
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            view.onCancel()
        }
    }
}
