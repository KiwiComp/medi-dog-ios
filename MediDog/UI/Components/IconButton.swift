//
//  IconButton.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import SwiftUI

/// A button with only an icon. Turn it off with `disabled`.
///
/// Use `PairButton` for two buttons next to each other that do the opposite of each other.
struct IconButton: View {
    enum Style: CaseIterable {
        /// Round, on a surface of its own.
        case raised
        /// Only the icon, for a button that is part of a row.
        case plain
        /// Larger and with rounded corners. Needs an icon in the size `AppIconSize.xl`.
        case square
    }

    let icon: AppIcon
    /// What the button does, such as "Edit profile". Read by VoiceOver.
    let label: String
    var style = Style.raised
    /// Repeats the action while the button is held down, for minus and plus.
    var repeatsWhileHeld = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            IconButtonLabel(icon: icon, style: style)
        }
        .buttonStyle(.pressed)
        .repeatsAction(whileHeld: repeatsWhileHeld)
        .accessibilityLabel(label)
    }
}

/// What `IconButton` looks like. Used on its own when the button is only a part of something larger
/// that is tapped.
struct IconButtonLabel: View {
    let icon: AppIcon
    var style = IconButton.Style.raised

    var body: some View {
        switch style {
        case .raised:
            content(side: AppControlSize.sm, shape: Circle())
                .appSurface(Circle(), fill: AppColor.raised, shadow: .raisedSmall)
        case .plain:
            content(side: AppControlSize.sm, shape: Circle())
        case .square:
            let shape = RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
            content(side: AppTileSize.md, shape: shape)
                .appSurface(shape, fill: AppColor.card, shadow: .raised)
        }
    }

    private func content(side: CGFloat, shape: some Shape) -> some View {
        ButtonIcon(icon: icon)
            .frame(width: side, height: side)
            .contentShape(shape)
    }
}

/// The icon in `IconButton` and `PairButton`. It changes color when the button cannot be tapped,
/// while the surface around it stays the same.
struct ButtonIcon: View {
    let icon: AppIcon

    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        Image(icon.resource)
            .foregroundStyle(isEnabled ? AppColor.text : AppColor.disabled)
    }
}

extension View {
    /// Leaves out `buttonRepeatBehavior` when the button does not repeat. In a scroll view, every
    /// value of it, also `.disabled`, makes SwiftUI warn that `onChange(of: ButtonInteractionPhase)`
    /// tried to update multiple times per frame.
    @ViewBuilder
    func repeatsAction(whileHeld repeats: Bool) -> some View {
        if repeats {
            buttonRepeatBehavior(.enabled)
        } else {
            self
        }
    }
}

#if DEBUG
    /// Every state of `IconButton`, for previews.
    struct IconButtonStates: View {
        var body: some View {
            VStack(alignment: .leading, spacing: AppSpacing.xxl) {
                state("With a surface") {
                    IconButton(icon: .pencil, label: "Edit") {}
                    IconButton(icon: .minus, label: "Decrease") {}
                    IconButton(icon: .plus, label: "Increase") {}
                    IconButton(icon: .archive, label: "Archive") {}
                }
                state("Without a surface") {
                    IconButton(icon: .pencil, label: "Edit", style: .plain) {}
                }
                state("Square") {
                    IconButton(icon: .cameraLarge, label: "Take photo", style: .square) {}
                    IconButton(icon: .photoLarge, label: "Choose photo", style: .square) {}
                }
                state("Disabled") {
                    IconButton(icon: .minus, label: "Decrease") {}
                    IconButton(icon: .pencil, label: "Edit", style: .plain) {}
                    IconButton(icon: .cameraLarge, label: "Take photo", style: .square) {}
                }
                .disabled(true)
            }
            .padding(AppSpacing.xl)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AppColor.background)
        }

        private func state(
            _ name: String,
            @ViewBuilder buttons: () -> some View
        ) -> some View {
            VStack(alignment: .leading, spacing: AppSpacing.md) {
                Text(verbatim: name)
                    .appFont(.caption, weight: .medium)
                    .foregroundStyle(AppColor.textSecondary)
                HStack(spacing: AppSpacing.lg) { buttons() }
            }
        }
    }

    #Preview("Light") {
        IconButtonStates()
            .preferredColorScheme(.light)
    }

    #Preview("Dark") {
        IconButtonStates()
            .preferredColorScheme(.dark)
    }

    #Preview("Large text") {
        IconButtonStates()
            .dynamicTypeSize(.accessibility3)
    }

    /// Hold plus down to see the number keep changing. The pencil only counts once for each tap.
    #Preview("Interactive") {
        @Previewable @State var count = 0
        VStack(spacing: AppSpacing.lg) {
            Text(verbatim: "\(count)")
                .appFont(.display)
                .foregroundStyle(AppColor.text)
            HStack(spacing: AppSpacing.lg) {
                IconButton(icon: .plus, label: "Increase", repeatsWhileHeld: true) { count += 1 }
                IconButton(icon: .pencil, label: "Edit") { count += 1 }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppColor.background)
    }
#endif
