//
//  CategoryBars.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import AppDomain
import SwiftUI

/// What each category costs, with its icon and a bar that compares it with the largest one.
struct CategoryBars: View {
    let categories: [CategoryTotal]

    @Environment(\.dynamicTypeSize) private var textSize

    var body: some View {
        VStack(spacing: AppSpacing.lg) {
            ForEach(categories, id: \.category) { total in
                row(total)
                    .accessibilityElement(children: .combine)
            }
        }
        .lineLimit(1)
        // An amount must never be cut off, so it gets smaller instead.
        .minimumScaleFactor(0.5)
        .foregroundStyle(AppColor.text)
        .padding(.horizontal, AppSpacing.sm)
    }

    @ViewBuilder
    private func row(_ total: CategoryTotal) -> some View {
        // The largest texts leave no space for a bar between them.
        if textSize.isAccessibilitySize {
            VStack(spacing: AppSpacing.xs) {
                HStack(spacing: AppSpacing.md) {
                    name(total)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    amount(total)
                        .layoutPriority(1)
                }
                CategoryBar(fraction: total.fraction)
            }
        } else {
            HStack(spacing: AppSpacing.md) {
                column(.leading) { name($0) }
                    .overlay(alignment: .leading) { name(total) }
                CategoryBar(fraction: total.fraction)
                column(.trailing) { amount($0) }
                    .overlay(alignment: .trailing) { amount(total) }
            }
        }
    }

    /// As wide as the widest text in the column, so that all bars start and end at the same place.
    private func column(
        _ alignment: Alignment,
        text: @escaping (CategoryTotal) -> some View
    ) -> some View {
        ZStack(alignment: alignment) {
            ForEach(categories, id: \.category) { text($0) }
        }
        .hidden()
    }

    private func name(_ total: CategoryTotal) -> some View {
        HStack(spacing: AppSpacing.sm) {
            Image(total.category.smallIcon.resource)
                .accessibilityHidden(true)
            Text(total.category.name)
                .appFont(.caption)
        }
    }

    private func amount(_ total: CategoryTotal) -> some View {
        Text(total.amount.amountText)
            .monospacedDigit()
            .appFont(.caption, weight: .medium)
    }
}

private struct CategoryBar: View {
    let fraction: Double

    var body: some View {
        GeometryReader { proxy in
            Capsule()
                .fill(AppColor.bar)
                // Never shorter than it is high, so that it can always be seen.
                .frame(width: max(proxy.size.width * fraction, proxy.size.height))
        }
        .padding(AppSpacing.xs)
        .frame(height: AppSpacing.lg)
        .appSurface(Capsule(), fill: AppColor.inset, shadow: .insetSmall)
    }
}

#if DEBUG
    /// `CategoryBars` with all categories and with a single one, for previews.
    struct CategoryBarsStates: View {
        var body: some View {
            VStack(spacing: AppSpacing.xxxl) {
                CategoryBars(categories: [
                    CategoryTotal(category: .vet, amount: 1450, fraction: 1),
                    CategoryTotal(category: .food, amount: 1078.5, fraction: 0.744),
                    CategoryTotal(category: .insurance, amount: 618, fraction: 0.426),
                    CategoryTotal(category: .medicine, amount: 278, fraction: 0.192),
                    CategoryTotal(category: .accessories, amount: 1, fraction: 0.001),
                    CategoryTotal(category: .other, amount: 450, fraction: 0.31),
                ])
                CategoryBars(categories: [
                    CategoryTotal(category: .food, amount: 9_999_999, fraction: 1)
                ])
            }
            .padding(AppSpacing.xl)
            .background(AppColor.background)
        }
    }

    #Preview("Light") {
        CategoryBarsStates()
            .preferredColorScheme(.light)
    }

    #Preview("Dark") {
        CategoryBarsStates()
            .preferredColorScheme(.dark)
    }

    #Preview("Large text") {
        CategoryBarsStates()
            .dynamicTypeSize(.accessibility3)
    }
#endif
