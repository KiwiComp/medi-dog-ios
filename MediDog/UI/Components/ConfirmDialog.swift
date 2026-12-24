//
//  ConfirmDialog.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import SwiftUI

/// A question or a message with two or three `AppButton`. The last one is always a way out, in the
/// style `plain`. Show it with `confirmDialog`.
struct ConfirmDialog<Buttons: View>: View {
    let title: String
    let text: String
    @ViewBuilder let buttons: Buttons

    var body: some View {
        VStack(spacing: AppSpacing.xl) {
            VStack(spacing: AppSpacing.md) {
                Text(title)
                    .appFont(.title)
                    .foregroundStyle(AppColor.text)
                    .accessibilityAddTraits(.isHeader)
                Text(text)
                    .appFont(.body)
                    .foregroundStyle(AppColor.textSecondary)
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            VStack(spacing: AppSpacing.md) { buttons }
        }
        .padding(.top, AppSpacing.xxl)
        .padding(.horizontal, AppSpacing.lg)
        .padding(.bottom, AppSpacing.md)
        .frame(maxWidth: .infinity)
        .appSurface(
            RoundedRectangle(cornerRadius: AppRadius.xl, style: .continuous),
            fill: AppColor.popup,
            shadow: .popup
        )
    }
}

extension View {
    /// Shows a `ConfirmDialog` above the whole screen, also above a sheet. Only its buttons close
    /// it, so that the user does not cancel by mistake.
    func confirmDialog(
        isPresented: Binding<Bool>,
        @ViewBuilder dialog: @escaping () -> some View
    ) -> some View {
        fullScreenCover(isPresented: isPresented) {
            ConfirmDialogCover(dialog: dialog)
        }
        // The dialog fades in by itself, instead of sliding up with its dark background.
        .transaction(value: isPresented.wrappedValue) { $0.disablesAnimations = true }
    }
}

private struct ConfirmDialogCover<Dialog: View>: View {
    @ViewBuilder let dialog: () -> Dialog

    @State private var isVisible = false

    var body: some View {
        ViewThatFits(in: .vertical) {
            dialog().padding(AppSpacing.lg)
            ScrollView { dialog().padding(AppSpacing.lg) }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
        .ignoresSafeArea(.container, edges: .bottom)
        .background(AppColor.scrim, ignoresSafeAreaEdges: .all)
        .opacity(isVisible ? 1 : 0)
        .presentationBackground(.clear)
        .onAppear {
            withAnimation(.easeOut(duration: 0.2)) { isVisible = true }
        }
    }
}

#if DEBUG
    /// Every state of `ConfirmDialog`, for previews.
    struct ConfirmDialogStates: View {
        var body: some View {
            VStack(spacing: AppSpacing.xxxl) {
                ConfirmDialog(
                    title: "Couldn't save",
                    text: "What you entered is still here. Try again."
                ) {
                    AppButton(title: "Try again") {}
                    AppButton(title: "Cancel", style: .plain) {}
                }
                ConfirmDialog(title: "What should change?", text: "The event repeats.") {
                    AppButton(title: "Only this one", style: .raised) {}
                    AppButton(title: "This and all upcoming", style: .raised) {}
                    AppButton(title: "Cancel", style: .plain) {}
                }
            }
            .padding(AppSpacing.lg)
            .background(AppColor.background)
        }
    }

    #Preview("Light") {
        ConfirmDialogStates()
            .preferredColorScheme(.light)
    }

    #Preview("Dark") {
        ConfirmDialogStates()
            .preferredColorScheme(.dark)
    }

    #Preview("Large text") {
        ScrollView { ConfirmDialogStates() }
            .background(AppColor.background)
            .dynamicTypeSize(.accessibility3)
    }
#endif
