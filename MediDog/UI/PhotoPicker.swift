//
//  PhotoPicker.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-25.
//

import PhotosUI
import SwiftUI

/// Where the user gets a photo from.
enum PhotoSource {
    case camera
    case library
}

extension View {
    /// Opens the camera or the user's photos while `source` has a value.
    ///
    /// - Parameter onPick: Gets a function that loads the photo. It can take a while, since the photo
    ///   may have to be downloaded from iCloud, and it can be called again if it fails.
    func photoPicker(
        source: Binding<PhotoSource?>,
        onPick: @escaping (@escaping @Sendable () async throws -> Data) -> Void
    ) -> some View {
        modifier(PhotoPicker(source: source, onPick: onPick))
    }
}

private struct PhotoPicker: ViewModifier {
    private struct UnreadablePhoto: Error {}

    @Binding var source: PhotoSource?
    let onPick: (@escaping @Sendable () async throws -> Data) -> Void

    @State private var item: PhotosPickerItem?

    func body(content: Content) -> some View {
        content
            .photosPicker(
                isPresented: isOpen(.library),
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
                        throw UnreadablePhoto()
                    }
                    return photo
                }
            }
            .fullScreenCover(isPresented: isOpen(.camera)) {
                CameraView { photo in
                    source = nil
                    onPick {
                        // Only the first step. The compressor decides the size and the quality.
                        guard let photo = photo.jpegData(compressionQuality: 1) else {
                            throw UnreadablePhoto()
                        }
                        return photo
                    }
                } onCancel: {
                    source = nil
                }
                .ignoresSafeArea()
            }
    }

    private func isOpen(_ source: PhotoSource) -> Binding<Bool> {
        Binding(
            get: { self.source == source },
            set: { if !$0, self.source == source { self.source = nil } }
        )
    }
}
