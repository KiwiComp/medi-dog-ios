//
//  BottomSheet.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import SwiftUI
import UIKit

/// The content of a sheet: a handle, a title or a large value, the content and an `ActionBar`. The
/// content scrolls between the title and the bar when it does not fit.
///
/// Show it with `sheet`. The user closes it by dragging it down. It always has the full height,
/// because iOS 26 makes lower sheets smaller and leaves a gap between them and the screen edges.
///
/// A tap outside the fields and buttons closes the keyboard, since the number pad has no key for it.
struct BottomSheet<Content: View, Buttons: View>: View {
    private enum Heading {
        case title(String)
        case value(name: String, value: String, detail: String)
    }

    private let heading: Heading
    private let content: Content
    private let buttons: Buttons

    init(
        title: String,
        @ViewBuilder content: () -> Content,
        @ViewBuilder buttons: () -> Buttons
    ) {
        heading = .title(title)
        self.content = content()
        self.buttons = buttons()
    }

    /// For looking at something: its name above a `HeadlineValue`, instead of a title.
    init(
        name: String,
        value: String,
        detail: String,
        @ViewBuilder content: () -> Content,
        @ViewBuilder buttons: () -> Buttons
    ) {
        heading = .value(name: name, value: value, detail: detail)
        self.content = content()
        self.buttons = buttons()
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            ScrollView {
                content
                    .padding(.horizontal, AppSpacing.xl)
                    .padding(.top, AppSpacing.lg)
            }
            // Not a part of the content, so that a field with the focus gets this space below it
            // when the keyboard is open.
            .safeAreaPadding(.bottom, AppSpacing.lg)
            .scrollBounceBehavior(.basedOnSize)
            .scrollDismissesKeyboard(.interactively)
            ActionBar { buttons }
                .padding(.horizontal, AppSpacing.xl)
                .padding(.bottom, AppSpacing.xxl)
        }
        .contentShape(Rectangle())
        .onTapGesture { UIApplication.shared.closeKeyboard() }
        .ignoresSafeArea(.container, edges: .bottom)
        .dropdownMenuHost()
        .presentationDetents([.large])
        .presentationDragIndicator(.hidden)
        .presentationCornerRadius(AppRadius.xl)
        .presentationBackground {
            Rectangle().fill(AppColor.card)
        }
    }

    private var header: some View {
        VStack(spacing: AppSpacing.lg) {
            Capsule()
                .fill(AppColor.handle)
                .frame(width: AppTileSize.sm, height: AppSpacing.xs)
                .accessibilityHidden(true)
            switch heading {
            case .title(let title):
                headingText(title)
                    .appFont(.heading)
            case .value(let name, let value, let detail):
                VStack(spacing: AppSpacing.xs) {
                    headingText(name)
                        .appFont(.body, weight: .medium)
                    // An amount must never be cut off, so it gets smaller instead.
                    HeadlineValue(value: value, detail: detail)
                        .minimumScaleFactor(0.5)
                }
            }
        }
        .padding(.top, AppSpacing.sm)
        .padding(.horizontal, AppSpacing.xl)
    }

    private func headingText(_ text: String) -> some View {
        Text(text)
            .foregroundStyle(AppColor.text)
            .padding(.leading, AppSpacing.sm)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }
}

extension UIApplication {
    /// Closes the keyboard, whichever field has the focus.
    func closeKeyboard() {
        sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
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

    #Preview("Large value") {
        AppColor.background
            .ignoresSafeArea()
            .sheet(isPresented: .constant(true)) {
                BottomSheet(name: "Checkup and vaccine", value: "1,450.00", detail: "kronor") {
                    InfoBar(values: [InfoBarValue(label: "Category", value: "Vet")])
                } buttons: {
                    AppButton(title: "Edit") {}
                }
            }
    }
#endif
