//
//  PhotoPicker.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-25.
//

import AppDomain
import PhotosUI
import SwiftUI

extension View {
    /// Opens the camera or the user's photos. Open only one of them at a time.
    ///
    /// - Parameter onPick: Gets a function that loads the photo. It can take a while, since the photo
    ///   may have to be downloaded from iCloud, and it can be called again if it fails. It throws
    ///   `DataError.loadFailed` when the photo cannot be read, and other errors when it does not
    ///   arrive.
    func photoPicker(
        isCameraOpen: Binding<Bool>,
        isLibraryOpen: Binding<Bool>,
        onPick: @escaping (@escaping @Sendable () async throws -> Data) -> Void
    ) -> some View {
        modifier(
            PhotoPicker(isCameraOpen: isCameraOpen, isLibraryOpen: isLibraryOpen, onPick: onPick))
    }
}

private struct PhotoPicker: ViewModifier {
    @Binding var isCameraOpen: Bool
    @Binding var isLibraryOpen: Bool
    let onPick: (@escaping @Sendable () async throws -> Data) -> Void

    @State private var item: PhotosPickerItem?

    func body(content: Content) -> some View {
        content
            .photosPicker(
                isPresented: $isLibraryOpen,
                selection: $item,
                matching: .images,
                // The photo is compressed later, so it does not have to be converted first.
                preferredItemEncoding: .current
            )
            .onChange(of: item) { _, item in
                guard let item else { return }
                // The same photo can then be chosen again.
                self.item = nil
                onPick {
                    guard let photo = try await item.loadTransferable(type: Data.self) else {
                        throw DataError.loadFailed
                    }
                    return photo
                }
            }
            .fullScreenCover(isPresented: $isCameraOpen) {
                CameraView { photo in
                    isCameraOpen = false
                    onPick {
                        // Only the first step. The compressor decides the size and the quality.
                        guard let photo = photo.jpegData(compressionQuality: 1) else {
                            throw DataError.loadFailed
                        }
                        return photo
                    }
                } onCancel: {
                    isCameraOpen = false
                }
                .ignoresSafeArea()
            }
    }
}
