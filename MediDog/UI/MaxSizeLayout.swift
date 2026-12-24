//
//  MaxSizeLayout.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import SwiftUI

/// Keeps a view as large as it wants to be, up to a limit. `frame(maxWidth:)` would instead make it
/// grow to the limit whenever there is space.
private struct MaxSizeLayout: Layout {
    let maxWidth: CGFloat
    let maxHeight: CGFloat

    func sizeThatFits(
        proposal: ProposedViewSize, subviews: Subviews, cache: inout Void
    ) -> CGSize {
        subviews.first?.sizeThatFits(limited(proposal)) ?? .zero
    }

    func placeSubviews(
        in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Void
    ) {
        subviews.first?.place(at: bounds.origin, proposal: ProposedViewSize(bounds.size))
    }

    private func limited(_ proposal: ProposedViewSize) -> ProposedViewSize {
        ProposedViewSize(
            width: min(proposal.width ?? .infinity, maxWidth),
            height: min(proposal.height ?? .infinity, maxHeight)
        )
    }
}

extension View {
    /// Limits the size without making the view larger than it wants to be.
    func limitedSize(maxWidth: CGFloat = .infinity, maxHeight: CGFloat = .infinity) -> some View {
        MaxSizeLayout(maxWidth: maxWidth, maxHeight: maxHeight) { self }
    }
}
