//
//  UserMessageAlert.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import SwiftUI

extension UserMessage {
    var title: String {
        switch self {
        case .saveFailed, .changeFailed: String(localized: "common.save_failed.title")
        case .deleteFailed: String(localized: "common.delete_failed.title")
        case .storageFull: String(localized: "common.storage_full.title")
        case .photoNotLoaded: String(localized: "common.photo_not_loaded.title")
        case .photoUnreadable: String(localized: "common.photo_unreadable.title")
        }
    }

    var text: String {
        switch self {
        case .saveFailed: String(localized: "common.save_failed.text")
        case .changeFailed: String(localized: "common.change_failed.text")
        case .deleteFailed: String(localized: "common.delete_failed.text")
        case .storageFull: String(localized: "common.storage_full.text")
        case .photoNotLoaded: String(localized: "common.photo_not_loaded.text")
        case .photoUnreadable: String(localized: "common.photo_unreadable.text")
        }
    }

    /// The button for what the user can do about it.
    var action: String {
        switch self {
        case .saveFailed, .changeFailed, .deleteFailed, .storageFull, .photoNotLoaded:
            String(localized: "common.retry")
        case .photoUnreadable: String(localized: "common.photo_unreadable.choose")
        }
    }
}

extension View {
    /// Shows the message in a dialog, where the user can do something about it or cancel.
    func userMessageAlert(
        _ message: Binding<UserMessage?>,
        onAction: @escaping () -> Void
    ) -> some View {
        let isPresented = Binding(
            get: { message.wrappedValue != nil },
            set: { if !$0 { message.wrappedValue = nil } }
        )
        return confirmDialog(isPresented: isPresented) {
            if let current = message.wrappedValue {
                ConfirmDialog(title: current.title, text: current.text) {
                    AppButton(title: current.action) {
                        message.wrappedValue = nil
                        onAction()
                    }
                    AppButton(title: String(localized: "common.cancel"), style: .plain) {
                        message.wrappedValue = nil
                    }
                }
            }
        }
    }
}

#if DEBUG
    private struct UserMessageAlertPreview: View {
        let message: UserMessage

        var body: some View {
            AppColor.background
                .ignoresSafeArea()
                .userMessageAlert(.constant(message)) {}
        }
    }

    #Preview("Storage full, light") {
        UserMessageAlertPreview(message: .storageFull)
            .preferredColorScheme(.light)
    }

    #Preview("Storage full, dark") {
        UserMessageAlertPreview(message: .storageFull)
            .preferredColorScheme(.dark)
    }

    #Preview("Photo not loaded") {
        UserMessageAlertPreview(message: .photoNotLoaded)
    }

    #Preview("Photo unreadable") {
        UserMessageAlertPreview(message: .photoUnreadable)
    }

    #Preview("Large text") {
        UserMessageAlertPreview(message: .photoUnreadable)
            .dynamicTypeSize(.accessibility3)
    }
#endif
