//
//  BottomSheet.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import SwiftUI
import UIKit

/// The content of a sheet: a handle, a title, the form and an `ActionBar`. The content scrolls
/// between the title and the bar when it does not fit.
///
/// Show it with `sheet`. The user closes it by dragging it down. It always has the full height,
/// because iOS 26 makes lower sheets smaller and leaves a gap between them and the screen edges.
///
/// A tap outside the fields and buttons closes the keyboard, since the number pad has no key for it.
struct BottomSheet<Content: View, Buttons: View>: View {
    let title: String
    @ViewBuilder let content: Content
    @ViewBuilder let buttons: Buttons

    var body: some View {
        VStack(spacing: 0) {
            header
            ScrollView {
                content
                    .padding(.horizontal, AppSpacing.xl)
                    .padding(.vertical, AppSpacing.lg)
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollDismissesKeyboard(.interactively)
            ActionBar { buttons }
                .padding(.horizontal, AppSpacing.xl)
                .padding(.bottom, AppSpacing.xxl)
        }
        .contentShape(Rectangle())
        .onTapGesture(perform: closeKeyboard)
        .ignoresSafeArea(.container, edges: .bottom)
        .dropdownMenuHost()
        .presentationDetents([.large])
        .presentationDragIndicator(.hidden)
        .presentationCornerRadius(AppRadius.xl)
        .presentationBackground {
            Rectangle().fill(AppColor.card)
        }
    }

    /// The sheet does not know which field has the focus.
    private func closeKeyboard() {
        UIApplication.shared.sendAction(
            #selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }

    private var header: some View {
        VStack(spacing: AppSpacing.lg) {
            Capsule()
                .fill(AppColor.handle)
                .frame(width: AppTileSize.sm, height: AppSpacing.xs)
                .accessibilityHidden(true)
            Text(title)
                .appFont(.heading)
                .foregroundStyle(AppColor.text)
                .padding(.leading, AppSpacing.sm)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityAddTraits(.isHeader)
        }
        .padding(.top, AppSpacing.sm)
        .padding(.horizontal, AppSpacing.xl)
    }
}

#if DEBUG
    /// An example of a `BottomSheet`, for previews.
    private struct BottomSheetExample: View {
        @State private var isOpen = true
        @State private var name = ""

        var body: some View {
            AppButton(title: "Open") { isOpen = true }
                .padding(AppSpacing.xl)
                .frame(maxHeight: .infinity)
                .background(AppColor.background)
                .sheet(isPresented: $isOpen) {
                    BottomSheet(title: "New dog") {
                        TextInput(label: "Name", text: $name)
                    } buttons: {
                        AppButton(title: "Add dog") { isOpen = false }
                    }
                }
        }
    }

    #Preview("Light") {
        BottomSheetExample()
            .preferredColorScheme(.light)
    }

    #Preview("Dark") {
        BottomSheetExample()
            .preferredColorScheme(.dark)
    }

    #Preview("Large text") {
        BottomSheetExample()
            .dynamicTypeSize(.accessibility3)
    }
#endif
