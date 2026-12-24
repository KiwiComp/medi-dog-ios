//
//  InsetPanel.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import SwiftUI

/// A sunken surface that other parts lie in. The content has its own margins.
struct InsetPanel<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: AppRadius.lg, style: .continuous)
        content
            .frame(maxWidth: .infinity)
            .clipShape(shape)
            .appSurface(shape, fill: AppColor.inset, shadow: .insetLarge)
    }
}

#if DEBUG
    /// `InsetPanel` for previews.
    struct InsetPanelStates: View {
        var body: some View {
            InsetPanel {
                Text(verbatim: "Content")
                    .appFont(.body)
                    .foregroundStyle(AppColor.text)
                    .padding(AppSpacing.xxxl)
            }
            .padding(AppSpacing.xl)
            .background(AppColor.background)
        }
    }

    #Preview("Light") {
        InsetPanelStates()
            .preferredColorScheme(.light)
    }

    #Preview("Dark") {
        InsetPanelStates()
            .preferredColorScheme(.dark)
    }
#endif
