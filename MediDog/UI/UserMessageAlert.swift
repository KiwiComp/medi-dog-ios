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
        case .photoFailed: String(localized: "common.photo_failed.title")
        }
    }

    var text: String {
        switch self {
        case .saveFailed: String(localized: "common.save_failed.text")
        case .changeFailed: String(localized: "common.change_failed.text")
        case .deleteFailed: String(localized: "common.delete_failed.text")
        case .photoFailed: String(localized: "common.photo_failed.text")
        }
    }
}

extension View {
    /// Shows the message in a dialog, where the user can try again or cancel.
    func userMessageAlert(
        _ message: Binding<UserMessage?>,
        onRetry: @escaping () -> Void
    ) -> some View {
        let isPresented = Binding(
            get: { message.wrappedValue != nil },
            set: { if !$0 { message.wrappedValue = nil } }
        )
        return confirmDialog(isPresented: isPresented) {
            if let current = message.wrappedValue {
                ConfirmDialog(title: current.title, text: current.text) {
                    AppButton(title: String(localized: "common.retry")) {
                        message.wrappedValue = nil
                        onRetry()
                    }
                    AppButton(title: String(localized: "common.cancel"), style: .plain) {
                        message.wrappedValue = nil
                    }
                }
            }
        }
    }
}
