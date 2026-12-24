//
//  StartupFailedView.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import SwiftUI

/// Shown instead of the whole app when the store cannot be opened.
struct StartupFailedView: View {
    let onRetry: () -> Void

    var body: some View {
        ScreenLayout {
            InsetPanel {
                EmptyMessage(
                    title: String(localized: "startup.failed.title"),
                    text: String(localized: "startup.failed.text")
                )
            }
        } bar: {
            ActionBar {
                AppButton(title: String(localized: "common.retry"), action: onRetry)
            }
        }
        .background(AppColor.background)
    }
}

#Preview("Light") {
    StartupFailedView {}
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    StartupFailedView {}
        .preferredColorScheme(.dark)
}

#Preview("Large text") {
    StartupFailedView {}
        .dynamicTypeSize(.accessibility3)
}
