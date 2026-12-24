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
    @ViewBuilder let content: Content
    @ViewBuilder let bar: Bar

    var body: some View {
        VStack(spacing: 0) {
            GeometryReader { proxy in
                ScrollView {
                    VStack(spacing: AppSpacing.lg) { content }
                        .padding(.horizontal, AppSpacing.xl)
                        .padding(.bottom, AppSpacing.lg)
                        .frame(minHeight: proxy.size.height)
                }
                .scrollBounceBehavior(.basedOnSize)
                .scrollIndicators(.hidden)
            }
            bar
                .padding(.horizontal, AppSpacing.xl)
                .padding(.bottom, AppSpacing.lg)
        }
    }
}

extension ScreenLayout where Bar == EmptyView {
    init(@ViewBuilder content: () -> Content) {
        self.init(content: content, bar: { EmptyView() })
    }
}
