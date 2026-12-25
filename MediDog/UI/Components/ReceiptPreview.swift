//
//  ReceiptPreview.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-25.
//

import SwiftUI

/// The upper part of a receipt, which opens in full screen with a tap. In a form, it also has the
/// buttons that add and remove the photo.
struct ReceiptPreview: View {
    enum Content: Equatable {
        case empty
        /// The photo is being read, or is on its way from iCloud.
        case loading
        case photo(Data)
        /// There is a photo, but it could not be read.
        case failed
    }

    /// What the user can do in a form.
    struct Editing {
        /// `false` when the device has no camera.
        let canTakePhoto: Bool
        let onTakePhoto: () -> Void
        let onChoosePhoto: () -> Void
        /// The photo can also be removed while it is on its way.
        let onRemove: () -> Void
    }

    let content: Content
    /// `nil` where the receipt is only shown.
    var editing: Editing?
    let onOpen: () -> Void
    /// Reads a photo again that could not be read. A form has the photo already.
    var onRetry: (() -> Void)?

    var body: some View {
        switch content {
        case .empty:
            panel(String(localized: "receipt_preview.none")) {
                if let editing {
                    HStack(spacing: AppSpacing.xxxl) {
                        IconButton(
                            icon: .cameraLarge,
                            label: String(localized: "receipt_preview.take_photo"),
                            style: .square,
                            action: editing.onTakePhoto
                        )
                        .disabled(!editing.canTakePhoto)
                        IconButton(
                            icon: .photoLarge,
                            label: String(localized: "receipt_preview.choose_photo"),
                            style: .square,
                            action: editing.onChoosePhoto
                        )
                    }
                }
            }
        case .loading:
            surface {
                ProgressView()
                    .tint(AppColor.onTile)
            }
            .overlay(alignment: .bottomLeading) { removeButton }
        case .photo(let photo):
            Button(action: onOpen) {
                surface(alignment: .top) {
                    ReceiptImage(photo: photo, width: AppWidth.xxl)
                        .frame(width: AppWidth.xxl)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, AppSpacing.xxl)
                }
                .overlay(alignment: .bottomTrailing) {
                    IconButtonLabel(icon: .expand)
                        .padding(AppSpacing.md)
                }
            }
            .buttonStyle(.pressed)
            .accessibilityLabel(String(localized: "receipt_preview.open"))
            // Otherwise VoiceOver reads the button on top of the receipt first.
            .accessibilitySortPriority(1)
            .overlay(alignment: .bottomLeading) { removeButton }
            .accessibilityElement(children: .contain)
        case .failed:
            panel(String(localized: "receipt_preview.failed")) {
                if let onRetry {
                    AppButton(
                        title: String(localized: "common.retry"),
                        style: .raised,
                        size: .small,
                        action: onRetry
                    )
                }
            }
        }
    }

    @ViewBuilder
    private var removeButton: some View {
        if let editing {
            AppButton(
                title: String(localized: "receipt_preview.remove"),
                style: .raised,
                size: .small,
                action: editing.onRemove
            )
            .padding(AppSpacing.md)
        }
    }

    private func surface(
        alignment: Alignment = .center,
        @ViewBuilder content: () -> some View
    ) -> some View {
        let shape = RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous)
        return Color.clear
            .aspectRatio(4 / 3, contentMode: .fit)
            .overlay(alignment: alignment, content: content)
            .clipShape(shape)
            .contentShape(shape)
            .appSurface(shape, fill: AppColor.tile, shadow: .raisedLarge)
    }

    private func panel(_ text: String, @ViewBuilder buttons: () -> some View) -> some View {
        InsetPanel {
            VStack(spacing: AppSpacing.xxl) {
                Text(text)
                    .appFont(.body, weight: .medium)
                    .foregroundStyle(AppColor.text)
                    .multilineTextAlignment(.center)
                buttons()
            }
            .padding(.horizontal, AppSpacing.xl)
            .padding(.vertical, AppSpacing.xxxl)
        }
    }
}

#if DEBUG
    /// Every state of `ReceiptPreview`, for previews.
    struct ReceiptPreviewStates: View {
        var body: some View {
            VStack(spacing: AppSpacing.xxl) {
                shown(.photo(.exampleReceipt))
                shown(.empty)
                shown(.loading)
                shown(.failed)
                edited(.photo(.exampleReceipt))
                edited(.empty)
                edited(.empty, canTakePhoto: false)
                edited(.loading)
            }
            .padding(AppSpacing.xl)
            .background(AppColor.background)
        }

        private func shown(_ content: ReceiptPreview.Content) -> some View {
            ReceiptPreview(content: content, onOpen: {}, onRetry: {})
        }

        private func edited(
            _ content: ReceiptPreview.Content, canTakePhoto: Bool = true
        ) -> some View {
            ReceiptPreview(
                content: content,
                editing: ReceiptPreview.Editing(
                    canTakePhoto: canTakePhoto,
                    onTakePhoto: {},
                    onChoosePhoto: {},
                    onRemove: {}
                ),
                onOpen: {}
            )
        }
    }

    #Preview("Light") {
        ScrollView { ReceiptPreviewStates() }
            .background(AppColor.background)
            .preferredColorScheme(.light)
    }

    #Preview("Dark") {
        ScrollView { ReceiptPreviewStates() }
            .background(AppColor.background)
            .preferredColorScheme(.dark)
    }

    #Preview("Large text") {
        ScrollView { ReceiptPreviewStates() }
            .background(AppColor.background)
            .dynamicTypeSize(.accessibility3)
    }
#endif
