//
//  ScreenLayout.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import SwiftUI

/// What the screens in the tabs have in common: the margins, and an `ActionBar` that stays at the
/// bottom. The content fills the height. It only scrolls when it does not fit, as on a small iPhone
/// or with large text.
struct ScreenLayout<Content: View, Bar: View>: View {
    /// The content has a list in a `ScrollView` of its own, and what is above the list stays in
    /// place. With the largest texts there is no space for that, so everything scrolls together.
    var hasScrollingList = false
    @ViewBuilder let content: Content
    @ViewBuilder let bar: Bar

    @Environment(\.dynamicTypeSize) private var textSize

    var body: some View {
        VStack(spacing: 0) {
            if hasScrollingList && !textSize.isAccessibilitySize {
                stack
                    .frame(maxHeight: .infinity)
            } else {
                GeometryReader { proxy in
                    ScrollView {
                        stack
                            .frame(minHeight: proxy.size.height)
                    }
                    .scrollBounceBehavior(.basedOnSize)
                    .scrollIndicators(.hidden)
                }
            }
            bar
                .padding(.horizontal, AppSpacing.sm)
                .padding(.bottom, AppSpacing.lg)
        }
    }

    private var stack: some View {
        VStack(spacing: AppSpacing.lg) { content }
            .padding(.horizontal, AppSpacing.sm)
            .padding(.bottom, AppSpacing.lg)
    }
}

extension ScreenLayout where Bar == EmptyView {
    init(@ViewBuilder content: () -> Content) {
        self.init(content: content, bar: { EmptyView() })
    }
}
