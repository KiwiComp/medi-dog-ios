//
//  DropdownMenuHost.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import SwiftUI

extension View {
    /// Shows the menu of the `DropdownField` that is open, above everything else in this view. Add
    /// it to the root of the app and of a sheet.
    func dropdownMenuHost() -> some View {
        modifier(DropdownMenuHost())
    }
}

/// An open menu, on its way from its `DropdownField` to the host.
struct OpenDropdownMenu {
    let button: Anchor<CGRect>
    let menu: AnyView
    let close: () -> Void
}

struct OpenDropdownMenuKey: PreferenceKey {
    static var defaultValue: OpenDropdownMenu? { nil }

    static func reduce(value: inout OpenDropdownMenu?, nextValue: () -> OpenDropdownMenu?) {
        value = value ?? nextValue()
    }
}

private struct DropdownMenuHost: ViewModifier {
    @ScaledMetric(relativeTo: .body) private var menuWidth = AppWidth.xxl

    func body(content: Content) -> some View {
        content.overlayPreferenceValue(OpenDropdownMenuKey.self) { open in
            GeometryReader { proxy in
                if let open {
                    ZStack {
                        Color.clear
                            .contentShape(Rectangle())
                            .onTapGesture(perform: open.close)
                            .accessibilityHidden(true)
                        DropdownMenuLayout(button: proxy[open.button], menuWidth: menuWidth) {
                            open.menu
                        }
                    }
                    .accessibilityElement(children: .contain)
                    .accessibilityAddTraits(.isModal)
                    .accessibilityAction(.escape, open.close)
                }
            }
        }
    }
}

private struct DropdownMenuLayout: Layout {
    let button: CGRect
    let menuWidth: CGFloat

    func sizeThatFits(
        proposal: ProposedViewSize, subviews: Subviews, cache: inout Void
    ) -> CGSize {
        proposal.replacingUnspecifiedDimensions()
    }

    func placeSubviews(
        in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Void
    ) {
        guard let menu = subviews.first else { return }
        let width = min(menuWidth, bounds.width - 2 * AppSpacing.lg)
        let height = menu.sizeThatFits(ProposedViewSize(width: width, height: nil)).height
        let placement = DropdownMenuPlacement(
            menu: CGSize(width: width, height: height), button: button, container: bounds.size)
        menu.place(
            at: CGPoint(x: bounds.minX + placement.x, y: bounds.minY + placement.y),
            anchor: placement.isBelow ? .topLeading : .bottomLeading,
            proposal: ProposedViewSize(width: width, height: placement.maxHeight)
        )
    }
}

/// Where a menu goes: below its button, or above it when there is more space there.
struct DropdownMenuPlacement: Equatable {
    /// The leading edge of the menu.
    let x: CGFloat
    /// The top of a menu below the button, or the bottom of one above it.
    let y: CGFloat
    let isBelow: Bool
    /// A menu that is taller than this has to scroll.
    let maxHeight: CGFloat

    init(menu: CGSize, button: CGRect, container: CGSize) {
        let gap = AppSpacing.sm
        // The space that is left when the menu also keeps its distance to the edge.
        let below = container.height - button.maxY - 2 * gap
        let above = button.minY - 2 * gap

        isBelow = menu.height <= below || below >= above
        y = isBelow ? button.maxY + gap : button.minY - gap
        maxHeight = max(isBelow ? below : above, 0)

        // In line with the leading edge of the button, or the trailing edge if it does not fit.
        let fits = button.minX + menu.width <= container.width - AppSpacing.lg
        x = max(fits ? button.minX : button.maxX - menu.width, AppSpacing.lg)
    }
}
