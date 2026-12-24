//
//  PairButton.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import SwiftUI

/// Two buttons in one shape that do the opposite of each other.
struct PairButton: View {
    enum Kind {
        case previousNext
        /// Repeats the action while a side is held down.
        case decreaseIncrease
    }

    enum Size: CaseIterable {
        case small
        case large
    }

    struct Side {
        /// What the side does, such as "Previous month". Read by VoiceOver.
        let label: String
        var isEnabled = true
        let action: () -> Void
    }

    let kind: Kind
    var size = Size.small
    /// Previous or decrease.
    let leading: Side
    /// Next or increase.
    let trailing: Side

    var body: some View {
        HStack(spacing: 0) {
            button(leading, icon: kind == .previousNext ? .previous : .minus)
            button(trailing, icon: kind == .previousNext ? .next : .plus)
        }
        .appSurface(
            PairButtonShape(),
            fill: AppColor.raised,
            shadow: size == .small ? .raisedSmall : .raised
        )
    }

    private func button(_ side: Side, icon: AppIcon) -> some View {
        Button(action: side.action) {
            ButtonIcon(icon: icon)
                .frame(width: height, height: height)
                .contentShape(Rectangle())
        }
        .buttonStyle(.pressed)
        .buttonRepeatBehavior(kind == .decreaseIncrease ? .enabled : .disabled)
        .disabled(!side.isEnabled)
        .accessibilityLabel(side.label)
    }

    /// Each side is as wide as it is tall.
    private var height: CGFloat {
        size == .small ? AppControlSize.sm : AppControlSize.md
    }
}

/// Two circles that flow together in the middle.
struct PairButtonShape: InsettableShape {
    /// The size the shape is drawn in. It is scaled to the size it is given.
    private static let drawing = CGSize(width: 104, height: 52)

    private var inset: CGFloat = 0

    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 26, y: 0))
        path.addCurve(
            to: CGPoint(x: 52, y: 9),
            control1: CGPoint(x: 43, y: 0),
            control2: CGPoint(x: 43, y: 9)
        )
        path.addCurve(
            to: CGPoint(x: 78, y: 0),
            control1: CGPoint(x: 61, y: 9),
            control2: CGPoint(x: 61, y: 0)
        )
        path.addArc(
            center: CGPoint(x: 78, y: 26),
            radius: 26,
            startAngle: .degrees(-90),
            endAngle: .degrees(90),
            clockwise: false
        )
        path.addCurve(
            to: CGPoint(x: 52, y: 43),
            control1: CGPoint(x: 61, y: 52),
            control2: CGPoint(x: 61, y: 43)
        )
        path.addCurve(
            to: CGPoint(x: 26, y: 52),
            control1: CGPoint(x: 43, y: 43),
            control2: CGPoint(x: 43, y: 52)
        )
        path.addArc(
            center: CGPoint(x: 26, y: 26),
            radius: 26,
            startAngle: .degrees(90),
            endAngle: .degrees(270),
            clockwise: false
        )
        path.closeSubpath()

        let target = rect.insetBy(dx: inset, dy: inset)
        return path.applying(
            CGAffineTransform(translationX: target.minX, y: target.minY)
                .scaledBy(
                    x: target.width / Self.drawing.width,
                    y: target.height / Self.drawing.height
                )
        )
    }

    func inset(by amount: CGFloat) -> PairButtonShape {
        var shape = self
        shape.inset += amount
        return shape
    }
}

#if DEBUG
    /// Every state of `PairButton`, for previews.
    struct PairButtonStates: View {
        var body: some View {
            VStack(alignment: .leading, spacing: AppSpacing.xxl) {
                state("Large") { pair(.previousNext, size: .large) }
                state("Small, previous and next") { pair(.previousNext) }
                state("Small, decrease and increase") { pair(.decreaseIncrease) }
                state("One side disabled") {
                    pair(.previousNext, isTrailingEnabled: false)
                }
            }
            .padding(AppSpacing.xl)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AppColor.background)
        }

        private func state(
            _ name: String,
            @ViewBuilder button: () -> some View
        ) -> some View {
            VStack(alignment: .leading, spacing: AppSpacing.md) {
                Text(verbatim: name)
                    .appFont(.caption, weight: .medium)
                    .foregroundStyle(AppColor.textSecondary)
                button()
            }
        }

        private func pair(
            _ kind: PairButton.Kind,
            size: PairButton.Size = .small,
            isTrailingEnabled: Bool = true
        ) -> some View {
            PairButton(
                kind: kind,
                size: size,
                leading: PairButton.Side(label: "Previous") {},
                trailing: PairButton.Side(label: "Next", isEnabled: isTrailingEnabled) {}
            )
        }
    }

    #Preview("Light") {
        PairButtonStates()
            .preferredColorScheme(.light)
    }

    #Preview("Dark") {
        PairButtonStates()
            .preferredColorScheme(.dark)
    }

    #Preview("Large text") {
        PairButtonStates()
            .dynamicTypeSize(.accessibility3)
    }

    /// Minus and plus keep changing the number while held down, and minus turns off at zero. The
    /// arrows change it once for each tap.
    #Preview("Interactive") {
        @Previewable @State var count = 5
        VStack(spacing: AppSpacing.lg) {
            Text(verbatim: "\(count)")
                .appFont(.display)
                .foregroundStyle(AppColor.text)
            PairButton(
                kind: .decreaseIncrease,
                leading: PairButton.Side(label: "Decrease", isEnabled: count > 0) { count -= 1 },
                trailing: PairButton.Side(label: "Increase") { count += 1 }
            )
            PairButton(
                kind: .previousNext,
                size: .large,
                leading: PairButton.Side(label: "Previous", isEnabled: count > 0) { count -= 1 },
                trailing: PairButton.Side(label: "Next") { count += 1 }
            )
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppColor.background)
    }
#endif
