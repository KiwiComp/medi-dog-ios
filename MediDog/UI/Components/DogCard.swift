//
//  DogCard.swift
//  MediDog
//
//  Created by KiwiComp on 2026-12-24.
//

import AppDomain
import SwiftUI

/// A dog to choose, with its face, its name and a detail such as its age.
struct DogCard: View {
    let name: String
    /// The age, or that the dog is archived.
    let detail: String
    let face: DogFace
    let isSelected: Bool
    let isArchived: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: AppSpacing.sm) {
                DogImage(face: face, appearance: appearance)
                    .accessibilityHidden(true)
                VStack(spacing: AppSpacing.xxs) {
                    Text(name)
                        .appFont(.body, weight: isSelected ? .semibold : .medium)
                        .foregroundStyle(AppColor.text)
                    Text(detail)
                        .appFont(.caption)
                        .foregroundStyle(AppColor.textSecondary)
                }
                .lineLimit(1)
            }
            .frame(width: AppTileSize.lg)
            .contentShape(Rectangle())
        }
        .buttonStyle(.pressed)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var appearance: DogImage.Appearance {
        if isSelected { return .selected }
        return isArchived ? .archived : .normal
    }
}

#if DEBUG
    /// Every state of `DogCard`, for previews.
    struct DogCardStates: View {
        var body: some View {
            VStack(spacing: AppSpacing.xxl) {
                HStack(alignment: .top, spacing: AppSpacing.md) {
                    card("Bella", "6 years", .floppy, isSelected: true)
                    card("Sigge", "3 years", .pointed)
                    card("Molly", "Archived", .folded, isArchived: true)
                }
                HStack(alignment: .top, spacing: AppSpacing.md) {
                    card("Molly", "Archived", .folded, isSelected: true, isArchived: true)
                    card("Bartholomew the Great", "Under a month", .curly)
                    card("No age", "", .long)
                }
            }
            .padding(.vertical, AppSpacing.xxxl)
            .frame(maxWidth: .infinity)
            .background(AppColor.background)
        }

        private func card(
            _ name: String,
            _ detail: String,
            _ face: DogFace,
            isSelected: Bool = false,
            isArchived: Bool = false
        ) -> some View {
            DogCard(
                name: name,
                detail: detail,
                face: face,
                isSelected: isSelected,
                isArchived: isArchived
            ) {}
        }
    }

    #Preview("Light") {
        DogCardStates()
            .preferredColorScheme(.light)
    }

    #Preview("Dark") {
        DogCardStates()
            .preferredColorScheme(.dark)
    }

    #Preview("Large text") {
        DogCardStates()
            .dynamicTypeSize(.accessibility3)
    }
#endif
