//
//  ScreenLayout.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import SwiftUI

/// What the screens have in common: the margins, and an `ActionBar` that stays at the bottom. The
/// content fills the height. It only scrolls when it does not fit, as on a small iPhone or with
/// large text.
struct ScreenLayout<Content: View, Bar: View>: View {
    /// Not `nil` when the last view in the content is a list in a `ScrollView` of its own. What is
    /// above the list stays in place while the list has at least this height. With less space than
    /// that, and with the largest texts, everything scrolls together.
    var minListHeight: CGFloat? = nil
    /// `false` when the screen covers the tab bar, so that the `ActionBar` is at the bottom of the
    /// device.
    var isAboveTabBar = true
    @ViewBuilder let content: Content
    @ViewBuilder let bar: Bar

    @State private var isScrolled = false
    @Environment(\.dynamicTypeSize) private var textSize

    var body: some View {
        VStack(spacing: 0) {
            GeometryReader { proxy in
                ScrollView {
                    stack(height: proxy.size.height - AppSpacing.lg)
                        .padding(.horizontal, AppSpacing.sm)
                        .padding(.bottom, AppSpacing.lg)
                        .onGeometryChange(for: Bool.self) {
                            $0.frame(in: .scrollView).minY < 0
                        } action: {
                            isScrolled = $0
                        }
                }
                .scrollBounceBehavior(.basedOnSize)
                .scrollIndicators(.hidden)
                .overlay(alignment: .top) { statusBarBackground }
            }
            bar
                .padding(.horizontal, AppSpacing.sm)
                .padding(.bottom, isAboveTabBar ? AppSpacing.lg : AppSpacing.xxl)
        }
        .ignoresSafeArea(.container, edges: isAboveTabBar ? [] : .bottom)
    }

    /// Hides what has scrolled up behind the clock. Not there from the start, since the shadow of the
    /// top card reaches that far.
    private var statusBarBackground: some View {
        Color.clear
            .frame(height: 0)
            .background(AppColor.background, ignoresSafeAreaEdges: .top)
            .opacity(isScrolled ? 1 : 0)
    }

    @ViewBuilder
    private func stack(height: CGFloat) -> some View {
        if let minListHeight {
            ListScreenStack(
                height: height,
                minListHeight: textSize.isAccessibilitySize ? .infinity : minListHeight
            ) { content }
        } else {
            VStack(spacing: AppSpacing.lg) { content }
                .frame(minHeight: height)
        }
    }
}

extension ScreenLayout where Bar == EmptyView {
    init(@ViewBuilder content: () -> Content) {
        self.init(content: content, bar: { EmptyView() })
    }
}

/// A column where the last view is a list. The list gets the height that is left, and scrolls by
/// itself. If that is too little, it gets the height of all its rows, and the column is taller than
/// the screen.
struct ListScreenStack: Layout {
    /// The height that there is space for.
    let height: CGFloat
    /// A list that is shorter than this only needs its own height.
    let minListHeight: CGFloat

    func sizeThatFits(
        proposal: ProposedViewSize, subviews: Subviews, cache: inout Void
    ) -> CGSize {
        let width = proposal.replacingUnspecifiedDimensions().width
        let heights = heights(of: subviews, width: width)
        return CGSize(width: width, height: heights.reduce(0, +) + spacing(subviews.count))
    }

    func placeSubviews(
        in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Void
    ) {
        var y = bounds.minY
        for (subview, height) in zip(subviews, heights(of: subviews, width: bounds.width)) {
            subview.place(
                at: CGPoint(x: bounds.minX, y: y),
                proposal: ProposedViewSize(width: bounds.width, height: height)
            )
            y += height + AppSpacing.lg
        }
    }

    private func heights(of subviews: Subviews, width: CGFloat) -> [CGFloat] {
        var heights = subviews.map {
            $0.sizeThatFits(ProposedViewSize(width: width, height: nil)).height
        }
        guard let list = heights.popLast() else { return [] }
        let left = height - heights.reduce(0, +) - spacing(subviews.count)
        return heights + [left >= min(minListHeight, list) ? left : list]
    }

    private func spacing(_ count: Int) -> CGFloat {
        AppSpacing.lg * CGFloat(max(count - 1, 0))
    }
}
