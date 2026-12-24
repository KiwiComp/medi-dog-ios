//
//  ActionBar.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import SwiftUI

/// The bar at the bottom of a screen or a sheet, with one or two `AppButton`. The most important
/// one is last.
struct ActionBar<Buttons: View>: View {
    @ViewBuilder let buttons: Buttons

    var body: some View {
        HStack(spacing: AppSpacing.sm) { buttons }
            .padding(AppSpacing.sm)
            .frame(maxWidth: .infinity)
            .appSurface(Capsule(), fill: AppColor.card, shadow: .raisedLarge)
    }
}

#if DEBUG
    /// Every state of `ActionBar`, for previews.
    struct ActionBarStates: View {
        var body: some View {
            VStack(spacing: AppSpacing.xxxl) {
                ActionBar { AppButton(title: "New dog", icon: .plus, style: .inset) {} }
                ActionBar {
                    AppButton(title: "Skip", style: .inset) {}
                    AppButton(title: "Give") {}
                }
                ActionBar { AppButton(title: "Add dog") {}.disabled(true) }
            }
            .padding(AppSpacing.xl)
            .background(AppColor.background)
        }
    }

    #Preview("Light") {
        ActionBarStates()
            .preferredColorScheme(.light)
    }

    #Preview("Dark") {
        ActionBarStates()
            .preferredColorScheme(.dark)
    }

    #Preview("Large text") {
        ActionBarStates()
            .dynamicTypeSize(.accessibility3)
    }
#endif
