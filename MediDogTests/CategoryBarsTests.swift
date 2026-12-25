//
//  CategoryBarsTests.swift
//  MediDogTests
//
//  Created by KiwiComp on 2026-12-24.
//

import AppDomain
import SwiftUI
import Testing

@testable import MediDog

@MainActor
struct CategoryBarsTests {
    private static let width: CGFloat = 360

    @Test func theLengthsAreInProportion() throws {
        let lengths = try bars([1, 0.5, 0.25]).map(\.length)

        #expect(lengths[0] > 100)
        #expect(abs(lengths[1] - lengths[0] / 2) < 1)
        #expect(abs(lengths[2] - lengths[0] / 4) < 1)
    }

    @Test(arguments: [0, 0.001])
    func aBarIsNeverShorterThanItIsHigh(fraction: Double) throws {
        let lengths = try bars([1, fraction]).map(\.length)

        #expect(abs(lengths[1] - (AppSpacing.lg - 2 * AppSpacing.xs)) < 1)
    }

    /// The names of the categories have different lengths.
    @Test func allBarsStartAtTheSamePlace() throws {
        let starts = try bars([1, 0.5, 0.25]).map(\.start)

        #expect(starts[0] > AppSpacing.sm + AppIconSize.sm + AppSpacing.sm)
        #expect(starts.allSatisfy { abs($0 - starts[0]) < 1 })
    }

    @Test func aRowHasTheSameHeightForEveryNumberOfCategories() {
        let one = height(of: CategoryBars(categories: totals([1])))
        let three = height(of: CategoryBars(categories: totals([1, 0.5, 0.25])))

        #expect(one > 0)
        #expect(three == 3 * one + 2 * AppSpacing.lg)
    }

    @Test func theBarIsBelowTheTextWithTheLargestTexts() {
        let bars = CategoryBars(categories: totals([1]))

        #expect(
            height(of: bars, textSize: .accessibility3)
                > height(of: bars, textSize: .xxxLarge) + AppSpacing.lg)
    }

    /// The amounts are the same, so that only the fractions make a difference.
    private func totals(_ fractions: [Double]) -> [CategoryTotal] {
        zip(ExpenseCategory.allCases, fractions).map {
            CategoryTotal(category: $0, amount: 100, fraction: $1)
        }
    }

    /// The longest dark line through the middle of each row, after the icon. The texts have only
    /// short ones.
    private func bars(_ fractions: [Double]) throws -> [(start: CGFloat, length: CGFloat)] {
        let view = try RenderedView(
            CategoryBars(categories: totals(fractions)), width: Self.width)
        let rowHeight =
            (view.size.height - AppSpacing.lg * CGFloat(fractions.count - 1))
            / CGFloat(fractions.count)
        let step: CGFloat = 1 / 3

        return fractions.indices.map { index in
            let y = rowHeight / 2 + CGFloat(index) * (rowHeight + AppSpacing.lg)
            var longest = (start: CGFloat.zero, length: CGFloat.zero)
            var length: CGFloat = 0
            for x in stride(from: AppSpacing.sm + AppIconSize.sm, to: view.size.width, by: step) {
                length = view.pixel(x: x, y: y).brightness < 80 ? length + step : 0
                if length > longest.length { longest = (x + step - length, length) }
            }
            return longest
        }
    }
}
